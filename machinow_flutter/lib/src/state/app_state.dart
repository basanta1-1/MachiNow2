import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../data/photo_store.dart';
import '../data/report_store.dart';
import '../data/restaurant_repository.dart';
import '../data/session_store.dart';
import '../domain/restaurant.dart';
import '../services/location_service.dart';
import '../services/photo_picker.dart';
import '../services/push_notifications.dart';
import '../services/share_service.dart';

/// How the customer list is ordered.
enum SortOrder { nearest, seatsFreeFirst }

/// The tabs in the bottom bar.
enum AppTab { explore, saved, settings }

/// Who is using the app. Picked once on the welcome screen.
enum UserRole { customer, owner }

/// Language and theme. Kept apart from the rest of the state so that only
/// these two settings rebuild the whole app; everything else rebuilds just
/// the screen that shows it.
typedef Appearance = ({String? languageCode, String? theme});

/// What happened when the owner tried to set a cover photo.
enum PhotoResult { saved, cancelled, tooBig, failed }

/// The one place the app's state lives. Screens read from it and call its
/// methods; they never write to storage themselves.
class AppState extends ChangeNotifier {
  AppState({
    required this._repository,
    required this._session,
    required this._photos,
    required this._reports,
    this._location = const LocationService(),
    this._push = const NoPushNotifications(),
    this._share = const ShareService(),
    this._picker = const PhotoPicker(),
    this.isAdmin = const bool.fromEnvironment('MACHINOW_ADMIN_PREVIEW'),
    DateTime Function()? clock,
    Duration tickEvery = const Duration(seconds: 30),
  }) : _clock = clock ?? DateTime.now,
       appearance = ValueNotifier((
         languageCode: _session.languageCode,
         theme: _session.theme,
       )) {
    _subscription = _repository.watchAll().listen((list) {
      _announceSeatsFree(_restaurants, list);
      _restaurants = list;
      notifyListeners();
    });
    // Keeps "updated 3m ago" and the outdated check current.
    _ticker = Timer.periodic(tickEvery, (_) => notifyListeners());
  }

  final RestaurantRepository _repository;
  final SessionStore _session;
  final LocationService _location;
  final PushNotifications _push;
  final PhotoStore _photos;
  final ReportStore _reports;
  final ShareService _share;
  final PhotoPicker _picker;
  final ValueNotifier<Appearance> appearance;

  /// Shows the MachiNow team tools (Review new shops). Off in normal builds,
  /// so other people's phones never see them; the web preview is built with
  /// `--dart-define=MACHINOW_ADMIN_PREVIEW=true` so Basanta can try them.
  /// At launch this comes from the signed-in account's `admin` claim, and
  /// Firestore rules enforce it on the server as well.
  final bool isAdmin;
  final _seatAlerts = StreamController<Restaurant>.broadcast();
  final DateTime Function() _clock;
  late final StreamSubscription<List<Restaurant>> _subscription;
  late final Timer _ticker;

  static const _maxUndoSteps = 20;

  List<Restaurant> _restaurants = const [];
  AppTab tab = AppTab.explore;
  GeoPoint _customerPosition = shibuyaStation;
  bool _usingRealLocation = false;
  final List<Restaurant> _undoStack = [];

  DateTime get now => _clock();
  List<Restaurant> get restaurants => _restaurants;
  GeoPoint get customerPosition => _customerPosition;
  bool get usingRealLocation => _usingRealLocation;
  bool get canUndo => _undoStack.isNotEmpty;

  Restaurant? restaurantById(String id) {
    for (final r in _restaurants) {
      if (r.id == id) return r;
    }
    return null;
  }

  Restaurant? get myRestaurant {
    final id = _session.myRestaurantId;
    return id == null ? null : restaurantById(id);
  }

  /// The language the user picked in the app, or null to follow the phone.
  String? get languageCode => appearance.value.languageCode;

  /// 'light' or 'dark', or null to follow the phone.
  String? get theme => appearance.value.theme;

  Future<void> setLanguage(String? code) async {
    await _session.setLanguageCode(code);
    _refreshAppearance();
  }

  Future<void> setTheme(String? theme) async {
    await _session.setTheme(theme);
    _refreshAppearance();
  }

  void _refreshAppearance() {
    appearance.value = (
      languageCode: _session.languageCode,
      theme: _session.theme,
    );
  }

  /// Null until the user picks on the welcome screen.
  UserRole? get role => switch (_session.role) {
    'customer' => UserRole.customer,
    'owner' => UserRole.owner,
    _ => null,
  };

  Future<void> setRole(UserRole role) async {
    await _session.setRole(role.name);
    tab = AppTab.explore;
    notifyListeners();
  }

  /// Preview only: which sign-in button was used, or null for a guest.
  String? get accountProvider => _session.accountProvider;
  bool get isSignedIn => accountProvider != null;

  /// Preview stand-in for Firebase Auth: remembers the provider and role.
  Future<void> signInPreview(String provider, UserRole role) async {
    await _session.setAccountProvider(provider);
    await setRole(role);
  }

  /// Owners need an account, so logging out takes them back to the welcome
  /// screen. Customers just carry on as guests.
  Future<void> logOut() async {
    await _session.setAccountProvider(null);
    if (role == UserRole.owner) await _session.setRole(null);
    notifyListeners();
  }

  void selectTab(AppTab next) {
    if (tab == next) return;
    tab = next;
    notifyListeners();
  }

  // ---------------------------------------------------------------- settings

  bool get seatAlertsOn => _session.seatAlertsOn;

  Future<void> setSeatAlertsOn(bool on) async {
    await _session.setSeatAlertsOn(on);
    notifyListeners();
  }

  /// "Delete my data": name, saved restaurants, settings. Not the shop.
  Future<void> deleteCustomerData() async {
    for (final id in _session.followedIds) {
      await _push.unfollow(id);
    }
    await _session.clearCustomerData();
    await _reports.clear();
    _refreshAppearance();
    notifyListeners();
  }

  Future<ShareOutcome> share(String text) => _share.share(text);

  /// Customer reports a shop. False if this phone already reported it.
  Future<bool> reportRestaurant(String restaurantId, ReportReason reason) =>
      _reports.report(restaurantId, reason);

  bool hasReported(String restaurantId) =>
      _reports.reportedIds.contains(restaurantId);

  // ---------------------------------------------------------------- customer side

  /// Restaurants matching the search text and filter, nearest first.
  List<Restaurant> nearbyRestaurants({
    String query = '',
    bool seatsFreeOnly = false,
    bool followedOnly = false,
    String? cuisine,
    SortOrder sort = SortOrder.nearest,
  }) {
    final followed = followedOnly ? _session.followedIds : const <String>{};
    final at = now;
    final matches = _restaurants.where((r) {
      if (!r.isApproved) return false;
      if (!r.matchesSearch(query)) return false;
      if (cuisine != null && !r.servesCuisine(cuisine)) return false;
      if (seatsFreeOnly && r.statusAt(at) != LiveStatus.seatsFree) return false;
      if (followedOnly && !followed.contains(r.id)) return false;
      return true;
    }).toList();
    double distance(Restaurant r) => r.distanceMetersFrom(
      _customerPosition.latitude,
      _customerPosition.longitude,
    );
    int byDistance(Restaurant a, Restaurant b) =>
        distance(a).compareTo(distance(b));
    int byStatus(Restaurant a, Restaurant b) =>
        seatsFreeFirstRank(a.statusAt(at))
            .compareTo(seatsFreeFirstRank(b.statusAt(at)));
    matches.sort(switch (sort) {
      SortOrder.nearest => byDistance,
      SortOrder.seatsFreeFirst => (a, b) {
        final status = byStatus(a, b);
        return status != 0 ? status : byDistance(a, b);
      },
    });
    return matches;
  }

  /// Saved restaurants, the ones with seats free first.
  List<Restaurant> savedRestaurants() =>
      nearbyRestaurants(followedOnly: true, sort: SortOrder.seatsFreeFirst);

  int get seatsFreeCount {
    final at = now;
    return _restaurants
        .where((r) => r.isApproved && r.statusAt(at) == LiveStatus.seatsFree)
        .length;
  }

  double distanceTo(Restaurant r) => r.distanceMetersFrom(
    _customerPosition.latitude,
    _customerPosition.longitude,
  );

  bool _triedAutoLocate = false;

  /// Asks for the customer's location once per app launch. After that only
  /// the "Use my location" link asks again, so a "no" is respected.
  Future<void> locateCustomerOnce() async {
    if (_triedAutoLocate || _usingRealLocation) return;
    _triedAutoLocate = true;
    await locateCustomer();
  }

  Future<void> locateCustomer() async {
    final result = await _location.currentPosition(precise: false);
    final point = result.point;
    if (point == null) return;
    _customerPosition = point;
    _usingRealLocation = true;
    notifyListeners();
  }

  Future<void> restoreSampleRestaurants() =>
      _repository.restoreSamples(keepId: _session.myRestaurantId);

  // ---------------------------------------------------------------- seats-free alerts

  /// Followed restaurants that just turned to Seats free. The home screen
  /// shows each one as an in-app alert.
  Stream<Restaurant> get seatAlerts => _seatAlerts.stream;

  bool isFollowing(String restaurantId) =>
      _session.followedIds.contains(restaurantId);

  Set<String> get followedIds => _session.followedIds;

  /// Saved shops customers can actually see (for the tab badge).
  int get savedCount => savedRestaurants().length;

  Future<void> setFollowing(String restaurantId, {required bool follow}) async {
    await _session.setFollowed(restaurantId, follow: follow);
    await (follow ? _push.follow(restaurantId) : _push.unfollow(restaurantId));
    notifyListeners();
  }

  void _announceSeatsFree(List<Restaurant> before, List<Restaurant> after) {
    final followed = _session.followedIds;
    if (followed.isEmpty || !_session.seatAlertsOn) return;
    final previous = {for (final r in before) r.id: r};
    final at = now;
    for (final r in after) {
      if (!r.isApproved) continue;
      if (followed.contains(r.id) && becameSeatsFree(previous[r.id], r, at)) {
        _seatAlerts.add(r);
      }
    }
  }

  // ---------------------------------------------------------------- staff side

  Future<LocationResult> pinHere() => _location.currentPosition(precise: true);

  Future<void> openLocationSettings() => _location.openSettings();

  /// Creates or edits this phone's restaurant (the setup form).
  ///
  /// Editing setup (name, seats, hours) is not a status update, so it keeps
  /// the old update time: an outdated status stays marked as outdated.
  Future<void> saveMyRestaurant(Restaurant restaurant) async {
    final before = restaurantById(restaurant.id);
    final isNew = before == null;
    // New shops, rejected ones saved again, and approved ones whose name,
    // place or contact changed all wait for an admin check.
    final needsReview =
        isNew ||
        restaurant.review == ReviewStatus.rejected ||
        changesCheckedDetails(before, restaurant);
    final toSave = needsReview
        ? restaurant.copyWith(review: ReviewStatus.pending, isVerified: false)
        : restaurant;
    await _repository.upsert(
      isNew ? toSave.copyWith(createdAt: now).touched(now) : toSave,
    );
    await _session.setMyRestaurantId(restaurant.id);
    _undoStack.clear();
    notifyListeners();
  }

  /// Applies one staff tap, remembers the previous state for Undo, and saves.
  Future<void> updateMyRestaurant(
    Restaurant Function(Restaurant current) change,
  ) async {
    final current = myRestaurant;
    if (current == null) return;
    final next = change(current);
    if (identical(next, current)) return;
    _undoStack.add(current);
    if (_undoStack.length > _maxUndoSteps) _undoStack.removeAt(0);
    await _repository.upsert(next.touched(now));
  }

  Future<void> undo() async {
    if (_undoStack.isEmpty) return;
    final previous = _undoStack.removeLast();
    // Undo is a fresh update too: customers should see it as current.
    await _repository.upsert(previous.touched(now));
  }

  // ---------------------------------------------------------------- admin review

  /// Shops waiting for the MachiNow team, oldest sign-up first.
  ///
  /// Preview: anyone can open this from Settings. At launch it is gated by an
  /// admin claim on the account and the data comes from Firestore.
  List<Restaurant> get pendingShops {
    final pending = _restaurants
        .where((r) => r.review == ReviewStatus.pending)
        .toList();
    final epoch = DateTime.fromMillisecondsSinceEpoch(0);
    DateTime signedUp(Restaurant r) => r.createdAt ?? r.updatedAt ?? epoch;
    pending.sort((a, b) => signedUp(a).compareTo(signedUp(b)));
    return pending;
  }

  Future<void> approveShop(String id) async {
    final r = restaurantById(id);
    if (r == null) return;
    await _repository.upsert(
      r.copyWith(review: ReviewStatus.approved, isVerified: true),
    );
  }

  Future<void> rejectShop(String id) async {
    final r = restaurantById(id);
    if (r == null) return;
    await _repository.upsert(
      r.copyWith(review: ReviewStatus.rejected, isVerified: false),
    );
  }

  // ---------------------------------------------------------------- photos

  Uint8List? photoOf(String restaurantId) => _photos.photoOf(restaurantId);

  /// Lets the owner pick a cover photo for their restaurant.
  Future<PhotoResult> pickMyPhoto() async {
    final id = _session.myRestaurantId;
    if (id == null) return PhotoResult.failed;
    final Uint8List? bytes;
    try {
      bytes = await _picker.pick();
    } on Exception {
      return PhotoResult.failed;
    }
    if (bytes == null) return PhotoResult.cancelled;
    return setMyPhoto(bytes);
  }

  Future<PhotoResult> setMyPhoto(Uint8List bytes) async {
    final id = _session.myRestaurantId;
    if (id == null) return PhotoResult.failed;
    final saved = await _photos.setPhoto(id, bytes);
    if (!saved) return PhotoResult.tooBig;
    notifyListeners();
    return PhotoResult.saved;
  }

  Future<void> removeMyPhoto() async {
    final id = _session.myRestaurantId;
    if (id == null) return;
    await _photos.removePhoto(id);
    notifyListeners();
  }

  static String newRestaurantId() {
    final random = math.Random.secure();
    final bytes = List.generate(16, (_) => random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  @override
  void dispose() {
    _ticker.cancel();
    _subscription.cancel();
    _seatAlerts.close();
    appearance.dispose();
    _repository.dispose();
    super.dispose();
  }
}
