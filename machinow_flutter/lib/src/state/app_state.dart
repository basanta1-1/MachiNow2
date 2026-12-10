import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../data/restaurant_repository.dart';
import '../data/session_store.dart';
import '../domain/restaurant.dart';
import '../services/location_service.dart';
import '../services/push_notifications.dart';

/// How the customer list is ordered.
enum SortOrder { nearest, seatsFreeFirst }

/// Which side of the app is showing.
enum AppMode { customer, staff }

/// The one place the app's state lives. Screens read from it and call its
/// methods; they never write to storage themselves.
class AppState extends ChangeNotifier {
  AppState({
    required this._repository,
    required this._session,
    this._location = const LocationService(),
    this._push = const NoPushNotifications(),
    DateTime Function()? clock,
    Duration tickEvery = const Duration(seconds: 30),
  }) : _clock = clock ?? DateTime.now {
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
  final _seatAlerts = StreamController<Restaurant>.broadcast();
  final DateTime Function() _clock;
  late final StreamSubscription<List<Restaurant>> _subscription;
  late final Timer _ticker;

  static const _maxUndoSteps = 20;

  List<Restaurant> _restaurants = const [];
  AppMode mode = AppMode.customer;
  GeoPoint _customerPosition = shibuyaStation;
  bool _usingRealLocation = false;
  final List<Restaurant> _undoStack = [];

  DateTime get now => _clock();
  List<Restaurant> get restaurants => _restaurants;
  GeoPoint get customerPosition => _customerPosition;
  bool get usingRealLocation => _usingRealLocation;
  String? get customerName => _session.customerName;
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
  String? get languageCode => _session.languageCode;

  Future<void> setLanguage(String code) async {
    await _session.setLanguageCode(code);
    notifyListeners();
  }

  void switchMode(AppMode next) {
    if (mode == next) return;
    mode = next;
    notifyListeners();
  }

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
      if (!r.matchesSearch(query)) return false;
      if (cuisine != null && !r.servesCuisine(cuisine)) return false;
      if (seatsFreeOnly && r.statusAt(at) != LiveStatus.seatsFree) return false;
      if (followedOnly && !followed.contains(r.id)) return false;
      return true;
    }).toList();
    double distance(Restaurant r) =>
        r.distanceMetersFrom(_customerPosition.latitude, _customerPosition.longitude);
    int byDistance(Restaurant a, Restaurant b) => distance(a).compareTo(distance(b));
    int byStatus(Restaurant a, Restaurant b) =>
        seatsFreeFirstRank(a.statusAt(at)).compareTo(seatsFreeFirstRank(b.statusAt(at)));
    matches.sort(switch (sort) {
      SortOrder.nearest => byDistance,
      SortOrder.seatsFreeFirst => (a, b) {
        final status = byStatus(a, b);
        return status != 0 ? status : byDistance(a, b);
      },
    });
    return matches;
  }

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

  Future<void> locateCustomer() async {
    final result = await _location.currentPosition(precise: false);
    final point = result.point;
    if (point == null) return;
    _customerPosition = point;
    _usingRealLocation = true;
    notifyListeners();
  }

  Future<void> signIn(String name) async {
    await _session.setCustomerName(name);
    notifyListeners();
  }

  Future<void> signOut() async {
    await _session.setCustomerName(null);
    notifyListeners();
  }

  Future<void> restoreSampleRestaurants() =>
      _repository.restoreSamples(keepId: _session.myRestaurantId);

  // ---------------------------------------------------------------- seats-free alerts

  /// Followed restaurants that just turned to Seats free. The home screen
  /// shows each one as an in-app alert.
  Stream<Restaurant> get seatAlerts => _seatAlerts.stream;

  bool isFollowing(String restaurantId) => _session.followedIds.contains(restaurantId);

  Set<String> get followedIds => _session.followedIds;

  Future<void> setFollowing(String restaurantId, {required bool follow}) async {
    await _session.setFollowed(restaurantId, follow: follow);
    await (follow ? _push.follow(restaurantId) : _push.unfollow(restaurantId));
    notifyListeners();
  }

  void _announceSeatsFree(List<Restaurant> before, List<Restaurant> after) {
    final followed = _session.followedIds;
    if (followed.isEmpty) return;
    final previous = {for (final r in before) r.id: r};
    final at = now;
    for (final r in after) {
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
    final isNew = restaurantById(restaurant.id) == null;
    await _repository.upsert(isNew ? restaurant.touched(now) : restaurant);
    await _session.setMyRestaurantId(restaurant.id);
    _undoStack.clear();
    notifyListeners();
  }

  /// Applies one staff tap, remembers the previous state for Undo, and saves.
  Future<void> updateMyRestaurant(Restaurant Function(Restaurant current) change) async {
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
    _repository.dispose();
    super.dispose();
  }
}
