import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../data/insights_store.dart';
import '../data/photo_store.dart';
import '../data/post_store.dart';
import '../data/report_store.dart';
import '../data/restaurant_repository.dart';
import '../data/session_store.dart';
import '../data/support_store.dart';
import '../app_info.dart';
import '../domain/areas.dart';
import '../domain/formatters.dart';
import '../domain/place_filters.dart';
import '../domain/restaurant.dart';
import '../domain/shop_checks.dart';
import '../domain/shop_post.dart';
import '../services/account_service.dart';
import '../services/location_service.dart';
import '../services/maps_links.dart';
import '../services/photo_picker.dart';
import '../services/push_notifications.dart';
import '../services/share_service.dart';
import '../services/status_shortcuts.dart';

/// How the customer list is ordered.
enum SortOrder { nearest, seatsFreeFirst }

/// The tabs in the bottom bar.
enum AppTab { explore, feed, saved }

/// Who is using the app. Picked once on the welcome screen.
enum UserRole { customer, owner }

/// Language and theme. Kept apart from the rest of the state so that only
/// these two settings rebuild the whole app; everything else rebuilds just
/// the screen that shows it.
typedef Appearance = ({String? languageCode, String? theme});

/// One card in the Feed: a shop's post, or (when [post] is null) an automatic
/// "seats free now" card for a saved shop. [fromSaved] puts it in the top part.
typedef FeedEntry = ({Restaurant restaurant, ShopPost post});

/// Private photos a shop sends for the admin check. Never shown to customers.
enum CheckPhoto { permit, storefront }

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
    required this._posts,
    required this._insights,
    required this._support,
    this._location = const LocationService(),
    this._push = const NoPushNotifications(),
    this._share = const ShareService(),
    this._picker = const PhotoPicker(),
    this._account,
    bool isAdmin = const bool.fromEnvironment('MACHINOW_ADMIN_PREVIEW'),
    DateTime Function()? clock,
    Duration tickEvery = const Duration(seconds: 30),
  }) : _clock = clock ?? DateTime.now,
       _adminPreview = isAdmin,
       appearance = ValueNotifier((languageCode: _session.languageCode, theme: _session.theme)) {
    _waitForAnswer();
    _subscription = _repository.watchAll().listen((list) {
      _announceSeatsFree(_restaurants, list);
      _restaurants = list;
      hasLoaded = true;
      cannotConnect = false;
      _patience?.cancel();
      notifyListeners();
    }, onError: (Object _) => _noAnswer());
    _accountChanges = _account?.changes.listen((_) {
      if (_myShopId case final id? when id != _askedForShop) {
        // Until this account's own shop has arrived, nobody knows if it has one.
        _askedForShop = id;
        if (myRestaurant == null) _waitForAnswer();
      }
      notifyListeners();
    });
    _remoteChanges = [
      _posts.changes.listen((_) => notifyListeners()),
      _photos.changes.listen((_) => notifyListeners()),
      _support.changes.listen((_) => notifyListeners()),
      _reports.changes.listen((_) => notifyListeners()),
      _insights.changes.listen((_) => notifyListeners()),
    ];
    // Keeps "updated 3m ago" and the outdated check current.
    _ticker = Timer.periodic(tickEvery, (_) => notifyListeners());
  }

  final RestaurantRepository _repository;
  final SessionStore _session;
  final LocationService _location;
  final PushNotifications _push;
  final PhotoStore _photos;
  final ReportStore _reports;
  final PostStore _posts;
  final InsightsStore _insights;
  final SupportStore _support;
  final ShareService _share;
  final PhotoPicker _picker;
  final ValueNotifier<Appearance> appearance;

  /// Real accounts (Firebase). Null in the preview and in tests, where
  /// sign-in is only remembered on this phone.
  final AccountService? _account;
  final bool _adminPreview;
  StreamSubscription<void>? _accountChanges;
  late final List<StreamSubscription<void>> _remoteChanges;

  /// True when the app talks to the shared server instead of this phone only.
  bool get isLive => _account != null;

  /// Shows the MachiNow team tools (Review new shops). In the preview this is
  /// the `MACHINOW_ADMIN_PREVIEW` build flag. In the live app it is true only
  /// for team emails, and `firestore.rules` checks the same list on the
  /// server, so changing the app can't unlock anything.
  bool get isAdmin => _account?.isAdmin ?? _adminPreview;
  final _seatAlerts = StreamController<Restaurant>.broadcast();
  final DateTime Function() _clock;
  late final StreamSubscription<List<Restaurant>> _subscription;
  late final Timer _ticker;

  static const _maxUndoSteps = 20;

  List<Restaurant> _restaurants = const [];

  /// False until the first list of restaurants has arrived from storage or
  /// the server, so screens can show a spinner instead of "nothing here".
  bool hasLoaded = false;

  /// True while the server can't be reached and there may be nothing to show
  /// for it. An empty list then doesn't mean "no restaurants".
  bool cannotConnect = false;
  Timer? _patience;
  String? _askedForShop;
  static const _patienceLasts = Duration(seconds: 12);

  void _waitForAnswer() {
    hasLoaded = false;
    cannotConnect = false;
    _patience?.cancel();
    _patience = Timer(_patienceLasts, _noAnswer);
  }

  void _noAnswer() {
    _patience?.cancel();
    if (_disposed) return;
    hasLoaded = true;
    cannotConnect = true;
    notifyListeners();
  }

  AppTab tab = AppTab.explore;
  GeoPoint _customerPosition = shibuyaStation;
  bool _usingRealLocation = false;
  Future<LocationProblem?>? _locating;
  bool _disposed = false;

  /// The shop before and after each staff tap, latest last.
  final List<({Restaurant before, Restaurant after})> _undoStack = [];

  DateTime get now => _clock();

  /// Draws everything again, for when [now] was corrected.
  void refresh() {
    if (!_disposed) notifyListeners();
  }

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

  /// The shop this person runs. In the live app a shop's id is its owner's
  /// account id, so the shop follows the account to any phone.
  String? get _myShopId {
    final account = _account;
    if (account == null) return _session.myRestaurantId;
    return account.provider == null ? null : account.uid;
  }

  /// Id for a shop being set up now.
  String newShopId() => (isLive ? _myShopId : null) ?? newRestaurantId();

  Restaurant? get myRestaurant {
    final id = _myShopId;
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
    appearance.value = (languageCode: _session.languageCode, theme: _session.theme);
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

  /// Which sign-in was used ('Google', 'email', ...), or null for a guest.
  String? get accountProvider => _account == null ? _session.accountProvider : _account.provider;
  bool get isSignedIn => accountProvider != null;

  /// The signed-in email in the live app; null for guests and in the preview.
  String? get accountEmail => _account?.email;

  /// Live only, for a signed-in account: what the team check said.
  String? get adminStatus {
    final account = _account;
    return account != null && account.provider != null ? account.adminStatus : null;
  }

  /// Live sign-in with Google. Throws [SignInException] when it didn't work.
  Future<void> signInWithGoogle(UserRole role) async {
    final account = _account;
    if (account == null) return signInPreview('Google', role);
    await account.signInWithGoogle();
    await setRole(role);
  }

  /// Whether to show "Continue with Apple". The preview shows it everywhere.
  bool get offersApple => _account?.offersApple ?? true;

  /// Live Sign in with Apple (iPhone and Mac apps). Throws [SignInException].
  Future<void> signInWithApple(UserRole role) async {
    final account = _account;
    if (account == null) return signInPreview('Apple', role);
    await account.signInWithApple();
    await setRole(role);
  }

  /// Live sign-in with email and password. Throws [SignInException].
  Future<void> signInWithEmail(
    String email,
    String password,
    UserRole role, {
    required bool createAccount,
  }) async {
    final account = _account;
    if (account == null) return signInPreview('email', role);
    await account.signInWithEmail(email, password, createAccount: createAccount);
    await setRole(role);
  }

  /// Preview stand-in for Firebase Auth: remembers the provider and role.
  Future<void> signInPreview(String provider, UserRole role) async {
    await _session.setAccountProvider(provider);
    await setRole(role);
  }

  /// Owners need an account, so logging out takes them back to the welcome
  /// screen. Customers just carry on as guests.
  Future<void> logOut() async {
    await _session.setAccountProvider(null);
    await _account?.signOut();
    if (role == UserRole.owner) await _session.setRole(null);
    notifyListeners();
  }

  void selectTab(AppTab next) {
    if (tab == next) return;
    tab = next;
    if (next == AppTab.saved) _freshSaved.clear();
    notifyListeners();
  }

  // Settings

  bool get seatAlertsOn => _session.seatAlertsOn;

  Future<void> setSeatAlertsOn(bool on) async {
    await _session.setSeatAlertsOn(on);
    notifyListeners();
  }

  /// "Delete account" for a signed-in owner or admin: removes the shop and
  /// everything stored for it, then the sign-in, then this phone's data.
  /// Throws [SignInException] when the identity check fails.
  Future<void> deleteAccount({String? password}) async {
    final account = _account;
    if (account != null) {
      await account.deleteAccount(password: password);
    } else if (_session.myRestaurantId case final shopId?) {
      await _repository.remove(shopId);
      await _session.forgetMyRestaurant();
    }
    await deleteCustomerData();
    await _session.setAccountProvider(null);
    await _session.setRole(null);
    notifyListeners();
  }

  /// "Delete my data": name, saved restaurants, settings. Not the shop.
  Future<void> deleteCustomerData() async {
    for (final id in _session.notifyIds) {
      await _push.unfollow(id);
    }
    await _session.clearCustomerData();
    await _reports.clear();
    await _posts.clearLikes();
    _refreshAppearance();
    notifyListeners();
  }

  Future<ShareOutcome> share(String text) => _share.share(text);

  /// Customer reports a shop. False if this phone already reported it.
  /// Throws when the report could not be sent (no connection).
  /// [note] is the customer's own words, required for "Something else".
  Future<bool> reportRestaurant(String restaurantId, ReportReason reason, {String note = ''}) =>
      _reports.report(restaurantId, reason, note: note);

  bool hasReported(String restaurantId) => _reports.reportedIds.contains(restaurantId);

  // Customer side

  /// Restaurants matching the search text and every filter, nearest first.
  List<Restaurant> nearbyRestaurants({
    String query = '',
    Set<PlaceFilter> filters = const {},
    SortOrder sort = SortOrder.nearest,
  }) {
    final saved = _session.savedIds;
    final at = now;
    final matches = _restaurants.where((r) {
      if (!r.isApproved) return false;
      return r.matchesSearch(query) && matchesFilters(r, filters, now: at, savedIds: saved);
    }).toList();
    double distance(Restaurant r) =>
        r.distanceMetersFrom(_customerPosition.latitude, _customerPosition.longitude);
    int byDistance(Restaurant a, Restaurant b) => distance(a).compareTo(distance(b));
    int rank(Restaurant r) => r.hasSeatsNow(at) ? 0 : seatsFreeFirstRank(r.statusAt(at));
    int byStatus(Restaurant a, Restaurant b) => rank(a).compareTo(rank(b));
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
      nearbyRestaurants(filters: const {PlaceFilter.saved}, sort: SortOrder.seatsFreeFirst);

  /// Restaurants with alerts on that are not saved, so they can be found and
  /// turned off again.
  List<Restaurant> alertOnlyRestaurants() {
    final saved = _session.savedIds;
    final notify = _session.notifyIds;
    return nearbyRestaurants(sort: SortOrder.seatsFreeFirst)
        .where((r) => notify.contains(r.id) && !saved.contains(r.id))
        .toList();
  }

  /// Filters that at least one listed shop matches. The others are greyed out.
  Set<PlaceFilter> get usefulFilters {
    final saved = _session.savedIds;
    final at = now;
    final listed = _restaurants.where((r) => r.isApproved);
    return {
      for (final f in PlaceFilter.values)
        if (listed.any((r) => f.matches(r, now: at, savedIds: saved))) f,
    };
  }

  /// Places with free seats confirmed a short while ago. The live app leaves
  /// out made-up shops: this number is a promise.
  int get seatsFreeCount => _restaurants.where((r) => r.isApproved && isConfirmedFree(r)).length;

  /// Free seats the shop confirmed lately: what the home screen may promise.
  /// In the live app a made-up shop never counts.
  bool isConfirmedFree(Restaurant r) => r.answerAt(now) == Answer.free && (!isLive || !r.isDemo);

  double distanceTo(Restaurant r) =>
      r.distanceMetersFrom(_customerPosition.latitude, _customerPosition.longitude);

  bool _triedAutoLocate = false;

  /// Asks for the customer's location once per app launch. After that only
  /// the "Use my location" link asks again, so a "no" is respected.
  Future<void> locateCustomerOnce() async {
    if (_triedAutoLocate || _usingRealLocation) return;
    _triedAutoLocate = true;
    await locateCustomer();
  }

  /// True while waiting for the phone or browser to say where we are.
  bool get isLocating => _locating != null;

  /// Measures distances from where the customer is. Returns why it didn't
  /// work, or null when it did. A second call while one is running waits for
  /// the same answer.
  Future<LocationProblem?> locateCustomer() => _locating ??= _locate();

  Future<LocationProblem?> _locate() async {
    // Lets [_locating] be set before the screens redraw.
    await Future<void>.value();
    if (!_disposed) notifyListeners();
    final LocationResult result;
    try {
      result = await _location.currentPosition(precise: false);
    } finally {
      _locating = null;
    }
    if (result.point case final point?) {
      _customerPosition = point;
      _usingRealLocation = true;
    }
    if (!_disposed) notifyListeners();
    return result.point == null ? result.problem ?? LocationProblem.unavailable : null;
  }

  /// The area the customer seems to be in, or null when not known.
  AreaName? get customerArea => _usingRealLocation
      ? nearestArea(_customerPosition.latitude, _customerPosition.longitude)
      : null;

  /// Opens the map app. It always starts from the phone's real position, so
  /// walking is only asked for when we know that is close enough.
  Uri directionsTo(Restaurant r) => MapsLinks.directions(
    r.latitude,
    r.longitude,
    walking: _usingRealLocation && sensibleWalkMinutes(distanceTo(r)) != null,
  );

  Future<void> restoreSampleRestaurants() async {
    await _repository.restoreSamples(keepId: _myShopId);
    await _posts.restoreSamples(keepRestaurantId: _myShopId);
    notifyListeners();
  }

  // Feed

  /// Today's board: the newest post of each shop. Places with confirmed free
  /// seats come first, then saved ones, then the nearest.
  List<FeedEntry> feed() {
    final saved = _session.savedIds;
    int rank(Restaurant r) => isConfirmedFree(r)
        ? 0
        : saved.contains(r.id)
        ? 1
        : 2;
    final entries = [
      for (final r in _restaurants)
        if (todaysPostsOf(r.id).lastOrNull case final post?) (restaurant: r, post: post),
    ];
    return entries..sort((a, b) {
      final byRank = rank(a.restaurant).compareTo(rank(b.restaurant));
      return byRank != 0 ? byRank : distanceTo(a.restaurant).compareTo(distanceTo(b.restaurant));
    });
  }

  /// Asks the server for posts again. Throws when it can't be reached.
  Future<void> refreshFeed() async {
    await _posts.refresh();
    notifyListeners();
  }

  /// A shop's posts from the last 24 hours, oldest first (story order).
  /// Empty for shops customers can't see.
  List<ShopPost> todaysPostsOf(String restaurantId) {
    final r = restaurantById(restaurantId);
    if (r == null || !r.isApproved) return const [];
    final at = now;
    return _posts.all.where((p) => p.restaurantId == restaurantId && p.isLiveAt(at)).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  /// Shops that posted today, for the ring and the Feed's stories row.
  /// Saved shops always come first, in the order they were saved. Then shops
  /// with stories not watched yet, nearest first; watched ones go last.
  List<Restaurant> shopsWithPostsToday() {
    final at = now;
    final posting = {
      for (final p in _posts.all)
        if (p.isLiveAt(at)) p.restaurantId,
    };
    final saved = _session.savedIds.toList();
    final list = nearbyRestaurants().where((r) => posting.contains(r.id)).toList();
    final savedShops = [for (final id in saved) ...list.where((r) => r.id == id)];
    final others = list.where((r) => !saved.contains(r.id));
    return [
      ...savedShops,
      ...others.where(hasUnseenStory),
      ...others.where((r) => !hasUnseenStory(r)),
    ];
  }

  /// False once every post the shop has today was watched.
  bool hasUnseenStory(Restaurant r) {
    final seen = _posts.seenIds;
    return todaysPostsOf(r.id).any((p) => !seen.contains(p.id));
  }

  Future<void> markPostSeen(String postId) async {
    await _posts.markSeen(postId);
    notifyListeners();
  }

  Uint8List? postPhoto(ShopPost post) =>
      post.hasPhoto ? _photos.photoOf(_postPhotoKey(post.id)) : null;

  static String _postPhotoKey(String postId) => 'post-$postId';

  /// This shop's posts that customers can still see, newest first.
  List<ShopPost> get myLivePosts {
    final id = _myShopId;
    if (id == null) return const [];
    final at = now;
    return _posts.all.where((p) => p.restaurantId == id && p.isLiveAt(at)).toList();
  }

  /// Picks a photo (for a post or a shop check). Null if cancelled or it failed.
  Future<Uint8List?> pickPhoto() async {
    try {
      return await _picker.pick();
    } on Exception {
      return null;
    }
  }

  /// Publishes a post for this phone's shop. Null when it worked. A photo
  /// is required.
  Future<PostProblem?> addMyPost(PostKind kind, String text, {Uint8List? photo}) async {
    final shopId = _myShopId;
    final shop = myRestaurant;
    if (shopId == null || shop == null) return PostProblem.noShop;
    // The server only accepts posts from approved shops.
    if (isLive && !shop.isApproved) return PostProblem.notApproved;
    final problem = checkPostText(text);
    if (problem != null) return problem;
    // Every post has a photo: the Feed is a photo feed.
    if (photo == null || photo.isEmpty) return PostProblem.noPhoto;
    if (myLivePosts.length >= ShopPost.maxLivePerShop) return PostProblem.tooMany;
    final id = newRestaurantId();
    if (!await _photos.setPhoto(_postPhotoKey(id), photo)) return PostProblem.photoTooBig;
    const hasPhoto = true;
    await _removeExpiredPosts(shopId);
    try {
      await _posts.add(
        ShopPost(
          id: id,
          restaurantId: shopId,
          kind: kind,
          text: text.trim(),
          createdAt: now,
          hasPhoto: hasPhoto,
        ),
      );
    } on Exception catch (e) {
      debugPrint('Post not sent: $e');
      await _photos.removePhoto(_postPhotoKey(id));
      return PostProblem.notSent;
    }
    notifyListeners();
    return null;
  }

  Future<void> deleteMyPost(String postId) async {
    final mine = myLivePosts.where((p) => p.id == postId);
    if (mine.isEmpty) return;
    if (mine.first.hasPhoto) await _photos.removePhoto(_postPhotoKey(postId));
    await _posts.remove(postId);
    notifyListeners();
  }

  /// Nobody can read a post after 24 hours, so nothing of it is kept.
  Future<void> _removeExpiredPosts(String shopId) async {
    try {
      for (final p in await _posts.expiredOf(shopId)) {
        if (p.hasPhoto) await _photos.removePhoto(_postPhotoKey(p.id));
        await _posts.remove(p.id);
      }
    } on Exception catch (e) {
      // The next post tries again.
      debugPrint('Old posts not removed: $e');
    }
  }

  // Seats-free alerts

  /// Restaurants with alerts on that just turned to Seats free. The home screen
  /// shows each one as an in-app alert.
  Stream<Restaurant> get seatAlerts => _seatAlerts.stream;

  bool isSaved(String restaurantId) => _session.savedIds.contains(restaurantId);

  Set<String> get savedIds => _session.savedIds;

  Future<void> setSaved(String restaurantId, {required bool on}) async {
    await _session.setSaved(restaurantId, on: on);
    if (on) await recordInsight(restaurantId, InsightKind.save);
    notifyListeners();
  }

  bool isNotifying(String restaurantId) => _session.notifyIds.contains(restaurantId);

  /// Turns "tell me when seats are free" on or off. Separate from saving.
  Future<void> setNotify(String restaurantId, {required bool on}) async {
    await _session.setNotify(restaurantId, on: on);
    await (on ? _push.follow(restaurantId) : _push.unfollow(restaurantId));
    notifyListeners();
  }

  /// Saved shops that freed up since the Saved tab was last opened: the
  /// number on the tab. Cleared when the tab is opened.
  final Set<String> _freshSaved = {};

  int get savedBadgeCount => _freshSaved.where(_session.savedIds.contains).length;

  void _announceSeatsFree(List<Restaurant> before, List<Restaurant> after) {
    final saved = _session.savedIds;
    final notify = _session.notifyIds;
    if (saved.isEmpty && notify.isEmpty) return;
    final previous = {for (final r in before) r.id: r};
    final at = now;
    for (final r in after) {
      if (!r.isApproved || (isLive && r.isDemo)) continue;
      if (!saved.contains(r.id) && !notify.contains(r.id)) continue;
      if (!becameSeatsFree(previous[r.id], r, at)) continue;
      if (saved.contains(r.id) && tab != AppTab.saved) _freshSaved.add(r.id);
      if (notify.contains(r.id) && _session.seatAlertsOn) _seatAlerts.add(r);
    }
  }

  // Staff side

  Future<LocationResult> pinHere() => _location.currentPosition(precise: true);

  bool get canOpenLocationSettings => _location.canOpenSettings;

  Future<void> openLocationSettings() => _location.openSettings();

  /// Creates or edits this phone's restaurant (the setup form).
  ///
  /// Editing setup (name, seats, hours) is not a status update, so it keeps
  /// the old update time: an outdated status stays marked as outdated.
  ///
  /// [openedWith] is the shop as the form showed it at first. Only answers that
  /// differ from it are saved, so a form left open undoes nobody's changes.
  Future<void> saveMyRestaurant(Restaurant edited, {Restaurant? openedWith}) async {
    final before = restaurantById(edited.id);
    final isNew = before == null;
    // A form opened before this account's shop had loaded must not replace it.
    if (isNew && isLive && await _repository.latest(edited.id) != null) {
      throw Exception('this account already has a shop');
    }
    final restaurant = isNew || openedWith == null
        ? edited
        : before.withChanges(changesBetween(openedWith.toJson(), edited.toJson()));
    // New shops, rejected ones saved again, and approved ones whose name,
    // place or contact changed all wait for an admin check.
    final needsReview =
        isNew ||
        restaurant.review == ReviewStatus.rejected ||
        changesCheckedDetails(before, restaurant);
    final toSave = needsReview
        ? restaurant.copyWith(review: ReviewStatus.pending, isVerified: false)
        : restaurant;
    await (isNew
        ? _repository.upsert(toSave.copyWith(createdAt: now).touched(now))
        : _repository.update(
            before,
            toSave,
            // Said outright: this phone may not know yet that it was approved.
            always: needsReview ? const {'review', 'isVerified'} : const {},
          ));
    await _session.setMyRestaurantId(restaurant.id);
    _undoStack.clear();
    notifyListeners();
  }

  /// Applies one staff tap, remembers it for Undo, and saves. Throws when it
  /// could not be saved; the tap is then forgotten.
  Future<void> updateMyRestaurant(Restaurant Function(Restaurant current) change) async {
    final current = myRestaurant;
    if (current != null) await _saveTap(current, change);
  }

  /// A status picked on the app icon. The shop on this phone can still be
  /// yesterday's, so the server is asked first. False when it is closed.
  Future<bool> setLevelFromShortcut(QuickLevel level) async {
    final id = _myShopId;
    final shop = id == null ? null : await _repository.latest(id);
    if (shop == null) throw Exception('No shop to update');
    if (!shop.isOpen) return false;
    await _saveTap(shop, (r) => r.copyWith(countsSeats: false).withLevel(level));
    return true;
  }

  Future<void> _saveTap(Restaurant current, Restaurant Function(Restaurant) change) async {
    final next = change(current);
    if (identical(next, current)) return;
    // Remembered before the save, which can take as long as the phone is
    // offline.
    final tap = (before: current, after: next);
    // The same button again says "still so": nothing to undo.
    final repeated = next.hasSameStatusAs(current);
    if (!repeated) _undoStack.add(tap);
    if (_undoStack.length > _maxUndoSteps) _undoStack.removeAt(0);
    try {
      await _repository.update(current, next.touched(now), always: Restaurant.liveFields);
      if (repeated) _forgetTaps();
    } on Exception {
      _undoStack.remove(tap);
      notifyListeners();
      rethrow;
    }
  }

  /// "Still the same": nothing changed, but customers can rely on it again.
  Future<void> confirmMyStatus() async {
    final current = myRestaurant;
    if (current == null) return;
    await _repository.confirm(current, now);
    _forgetTaps();
  }

  /// Staff just vouched for the status. "Undo last tap" would now bring back
  /// an older one and call it fresh.
  void _forgetTaps() {
    _undoStack.clear();
    refresh();
  }

  Future<void> undo() async {
    final current = myRestaurant;
    if (_undoStack.isEmpty || current == null) return;
    final tap = _undoStack.removeLast();
    try {
      // Undo is a fresh update too: customers should see it as current.
      await _repository.update(
        current,
        current.withoutTap(tap.before, tap.after).touched(now),
        always: Restaurant.liveFields,
      );
    } on Exception {
      _undoStack.add(tap);
      notifyListeners();
      rethrow;
    }
  }

  // Admin review

  /// Shops waiting for the MachiNow team, oldest sign-up first.
  ///
  /// Only [isAdmin] accounts see this screen, and firestore.rules only lets
  /// the admin email read pending shops.
  List<Restaurant> get pendingShops => _shopsIn(ReviewStatus.pending);

  /// Rejected or hidden shops, so that a wrong decision can be taken back.
  List<Restaurant> get rejectedShops => _shopsIn(ReviewStatus.rejected);

  List<Restaurant> _shopsIn(ReviewStatus review) {
    final found = _restaurants.where((r) => r.review == review).toList();
    final epoch = DateTime.fromMillisecondsSinceEpoch(0);
    DateTime signedUp(Restaurant r) => r.createdAt ?? r.updatedAt ?? epoch;
    found.sort((a, b) => signedUp(a).compareTo(signedUp(b)));
    return found;
  }

  Future<void> approveShop(String id) async {
    final r = restaurantById(id);
    if (r == null) return;
    await _repository.approve(r);
  }

  /// Admin: labels a made-up shop, so nobody mistakes it for a real one.
  Future<void> setDemo(String id, {required bool on}) async {
    final r = restaurantById(id);
    if (!isAdmin || r == null) return;
    await _repository.update(r, r.copyWith(isDemo: on));
  }

  Future<void> rejectShop(String id) async {
    final r = restaurantById(id);
    if (r == null) return;
    await _repository.update(
      r,
      r.copyWith(review: ReviewStatus.rejected, isVerified: false),
      always: const {'review', 'isVerified'},
    );
  }

  // Photos

  Uint8List? photoOf(String restaurantId) => _photos.photoOf(restaurantId);

  /// Lets the owner pick a cover photo for their restaurant.
  Future<PhotoResult> pickMyPhoto() async {
    final id = _myShopId;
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
    final id = _myShopId;
    if (id == null) return PhotoResult.failed;
    final saved = await _photos.setPhoto(id, bytes);
    if (!saved) return PhotoResult.tooBig;
    notifyListeners();
    return PhotoResult.saved;
  }

  Future<void> removeMyPhoto() async {
    final id = _myShopId;
    if (id == null) return;
    await _photos.removePhoto(id);
    notifyListeners();
  }

  // Shop checks

  static String _checkPhotoKey(String restaurantId, CheckPhoto kind) =>
      '${kind.name}-$restaurantId';

  Uint8List? checkPhoto(String restaurantId, CheckPhoto kind) =>
      _photos.photoOf(_checkPhotoKey(restaurantId, kind));

  /// Saves the permit or storefront photo for the shop being set up.
  Future<bool> setCheckPhoto(String restaurantId, CheckPhoto kind, Uint8List bytes) async {
    final saved = await _photos.setPhoto(_checkPhotoKey(restaurantId, kind), bytes);
    if (saved) notifyListeners();
    return saved;
  }

  /// What the admin should double-check before approving [shop].
  List<ReviewFlag> reviewFlagsFor(Restaurant shop) => reviewFlags(
    shop,
    _restaurants,
    hasPermitPhoto: checkPhoto(shop.id, CheckPhoto.permit) != null,
    hasStorefrontPhoto: checkPhoto(shop.id, CheckPhoto.storefront) != null,
  );

  // Owner insights

  /// Counts a customer action for the owner's insights. The owner's own taps
  /// on their own shop don't count.
  Future<void> recordInsight(String restaurantId, InsightKind kind) async {
    if (restaurantId == _myShopId) return;
    await _insights.record(restaurantId, kind);
  }

  Map<InsightKind, int> myInsights({int days = 1}) {
    final id = _myShopId;
    if (id == null) return {for (final k in InsightKind.values) k: 0};
    return _insights.totals(id, days: days);
  }

  // Help

  /// Sends a help request to the MachiNow team. False if the text is empty
  /// or too long. Throws when it could not be sent (no connection). App
  /// version, role and device are attached for the team.
  Future<bool> sendSupport(SupportTopic topic, String text, {String contact = ''}) async {
    final body = text.trim();
    if (body.isEmpty || body.length > SupportMessage.maxText) return false;
    if (contact.trim().length > SupportMessage.maxContact) return false;
    await _support.add(
      SupportMessage(
        id: newRestaurantId(),
        topic: topic,
        text: body,
        contact: contact.trim(),
        role: role?.name ?? 'new',
        device: kIsWeb ? 'web' : defaultTargetPlatform.name,
        appVersion: appVersion,
        createdAt: now,
      ),
    );
    notifyListeners();
    return true;
  }

  /// Admin inbox, newest first.
  List<SupportMessage> get supportInbox => _support.all;

  /// Admin: removes a message that has been dealt with.
  Future<void> deleteSupport(String id) async {
    if (!isAdmin) return;
    await _support.remove(id);
    notifyListeners();
  }

  /// Shop reports from customers, newest first.
  List<ShopReport> get shopReports => _reports.inbox;

  /// Reports grouped by shop, the most-reported shop first (newest breaks ties).
  List<({String shopId, List<ShopReport> reports})> get reportedShops {
    final byShop = <String, List<ShopReport>>{};
    for (final r in _reports.inbox) {
      (byShop[r.restaurantId] ??= []).add(r);
    }
    final groups = [
      for (final MapEntry(:key, :value) in byShop.entries) (shopId: key, reports: value),
    ];
    groups.sort((a, b) {
      final byCount = b.reports.length.compareTo(a.reports.length);
      if (byCount != 0) return byCount;
      return b.reports.first.createdAt.compareTo(a.reports.first.createdAt);
    });
    return groups;
  }

  /// The team's latest warning to [shopId], for the admin.
  ShopWarning? warningFor(String shopId) => _reports.warningFor(shopId);

  /// The warning the owner still has to read, if any.
  ShopWarning? get myUnseenWarning {
    final id = _myShopId;
    if (id == null) return null;
    final w = _reports.warningFor(id);
    return w == null || w.seenAt != null ? null : w;
  }

  Future<void> acknowledgeMyWarning() async {
    final id = _myShopId;
    if (id == null) return;
    await _reports.markWarningSeen(id);
    notifyListeners();
  }

  /// Admin: warns a shop's owner. Throws [ArgumentError] for a bad message.
  Future<void> warnShop(String shopId, String message) async {
    if (!isAdmin) return;
    await _reports.warn(shopId, message);
    notifyListeners();
  }

  /// Admin: clears the reports about a shop that turned out fine.
  Future<void> dismissShopReports(String shopId) async {
    if (!isAdmin) return;
    await _reports.dismissReports(shopId);
    notifyListeners();
  }

  /// Admin: takes a shop off the app until it passes review again.
  Future<void> hideShop(String shopId) async {
    if (!isAdmin) return;
    await rejectShop(shopId);
  }

  /// Admin: deletes a shop for good, with its cover and permit photos,
  /// reports and warnings. The owner's sign-in stays; a new sign-up goes to review.
  Future<void> deleteShop(String shopId) async {
    if (!isAdmin) return;
    await _repository.remove(shopId);
    try {
      await _photos.removePhoto(shopId);
      await _photos.removeCheckPhotos(shopId);
    } on Exception {
      // Best effort: leftover photos are never shown without their shop.
    }
    await _reports.forgetShop(shopId);
    notifyListeners();
  }

  /// Owner tip about the app-icon shortcuts, until dismissed.
  bool get showShortcutTip => StatusShortcuts.isSupported && !_session.shortcutTipDismissed;

  Future<void> dismissShortcutTip() async {
    await _session.dismissShortcutTip();
    notifyListeners();
  }

  static String newRestaurantId() {
    final random = math.Random.secure();
    final bytes = List.generate(16, (_) => random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker.cancel();
    _patience?.cancel();
    _subscription.cancel();
    _accountChanges?.cancel();
    for (final s in _remoteChanges) {
      s.cancel();
    }
    _seatAlerts.close();
    appearance.dispose();
    _repository.dispose();
    super.dispose();
  }
}
