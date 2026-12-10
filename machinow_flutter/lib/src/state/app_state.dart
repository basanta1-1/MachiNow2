import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../data/restaurant_repository.dart';
import '../data/session_store.dart';
import '../domain/restaurant.dart';
import '../services/location_service.dart';

/// Which side of the app is showing.
enum AppMode { customer, staff }

/// The one place the app's state lives. Screens read from it and call its
/// methods; they never write to storage themselves.
class AppState extends ChangeNotifier {
  AppState({
    required this._repository,
    required this._session,
    this._location = const LocationService(),
    DateTime Function()? clock,
    Duration tickEvery = const Duration(seconds: 30),
  }) : _clock = clock ?? DateTime.now {
    _subscription = _repository.watchAll().listen((list) {
      _restaurants = list;
      notifyListeners();
    });
    // Keeps "updated 3m ago" and the outdated check current.
    _ticker = Timer.periodic(tickEvery, (_) => notifyListeners());
  }

  final RestaurantRepository _repository;
  final SessionStore _session;
  final LocationService _location;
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
    String? cuisine,
  }) {
    final at = now;
    final matches = _restaurants.where((r) {
      if (!r.matchesSearch(query)) return false;
      if (cuisine != null && !r.servesCuisine(cuisine)) return false;
      if (seatsFreeOnly && r.statusAt(at) != LiveStatus.seatsFree) return false;
      return true;
    }).toList();
    double distance(Restaurant r) =>
        r.distanceMetersFrom(_customerPosition.latitude, _customerPosition.longitude);
    matches.sort((a, b) => distance(a).compareTo(distance(b)));
    return matches;
  }

  double distanceTo(Restaurant r) =>
      r.distanceMetersFrom(_customerPosition.latitude, _customerPosition.longitude);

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

  // ---------------------------------------------------------------- staff side

  Future<LocationResult> pinHere() => _location.currentPosition(precise: true);

  Future<void> openLocationSettings() => _location.openSettings();

  /// Creates or edits this phone's restaurant (the setup form).
  Future<void> saveMyRestaurant(Restaurant restaurant) async {
    await _repository.upsert(restaurant.touched(now));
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
    _repository.dispose();
    super.dispose();
  }
}
