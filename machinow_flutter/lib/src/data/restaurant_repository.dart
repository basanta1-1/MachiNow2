import '../domain/restaurant.dart';

/// Where restaurants are stored.
///
/// Screens and app state only talk to this interface. Today it is backed by
/// [LocalRestaurantRepository] (this phone only). When the app gets a server,
/// add a `FirestoreRestaurantRepository` with the same methods and swap it in
/// `main.dart`; nothing else has to change.
abstract interface class RestaurantRepository {
  /// Every restaurant, emitted again whenever one changes.
  Stream<List<Restaurant>> watchAll();

  /// Adds a restaurant, or replaces the one with the same id.
  Future<void> upsert(Restaurant restaurant);

  /// Puts the sample restaurants back. The restaurant with [keepId] (this
  /// phone's own shop) is kept as it is.
  Future<void> restoreSamples({String? keepId});

  void dispose();
}
