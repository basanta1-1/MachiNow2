import '../domain/restaurant.dart';

/// Where restaurants are stored.
///
/// Screens and app state only talk to this interface. `main.dart` picks
/// [FirestoreRestaurantRepository] for the live app and
/// [LocalRestaurantRepository] for the offline preview and tests.
abstract interface class RestaurantRepository {
  /// Every restaurant, emitted again whenever one changes. An error means the
  /// list can't be read right now; it goes on by itself.
  Stream<List<Restaurant>> watchAll();

  /// Adds a restaurant, or replaces all of the one with the same id.
  Future<void> upsert(Restaurant restaurant);

  /// Saves only what differs between [before] and [after], two versions of the
  /// same restaurant. A status tap, an approval and a menu edit made at the
  /// same time on different phones all survive.
  ///
  /// The fields in [always] are saved even when they look unchanged: [before]
  /// can be older than what the server has.
  Future<void> update(Restaurant before, Restaurant after, {Set<String> always = const {}});

  /// Marks the status as still right at [at], and changes nothing else. Throws
  /// a [StatusChangedException] when it is no longer the one in [seen].
  Future<void> confirm(Restaurant seen, DateTime at);

  /// The restaurant as it is on the server right now, or null when there is
  /// none. Fails without a connection instead of answering with an old copy.
  Future<Restaurant?> latest(String id);

  /// Puts a shop live, as the admin has [seen] it. Throws a
  /// [ShopChangedException] when its checked details have changed since.
  Future<void> approve(Restaurant seen);

  /// Removes a restaurant for good (account deletion).
  Future<void> remove(String id);

  /// Puts the sample restaurants back. The restaurant with [keepId] (this
  /// phone's own shop) is kept as it is.
  Future<void> restoreSamples({String? keepId});

  void dispose();
}

/// The owner changed the shop's name, place or contact while the admin was
/// looking at it, so the new details have not been checked yet.
class ShopChangedException implements Exception {
  const ShopChangedException();
}

/// The server didn't answer, so whether there are any restaurants is unknown.
class NoConnectionException implements Exception {
  const NoConnectionException();
}

/// Another phone changed the shop's status, so there was nothing to confirm.
class StatusChangedException implements Exception {
  const StatusChangedException();
}
