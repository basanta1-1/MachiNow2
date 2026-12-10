/// Phone notifications for "seats free now" alerts.
///
/// Today the app shows these alerts inside the app only (see
/// `AppState.seatAlerts`), because all data is on this phone.
///
/// With Firebase, add a `FirebasePushNotifications` that:
/// 1. asks the phone for notification permission,
/// 2. subscribes to the FCM topic `seats-free-<restaurantId>` on [follow],
/// 3. unsubscribes on [unfollow].
/// A Cloud Function then sends to that topic when a restaurant's status turns
/// to Seats free (use the same rule as `becameSeatsFree`).
abstract interface class PushNotifications {
  Future<void> follow(String restaurantId);
  Future<void> unfollow(String restaurantId);
}

/// Used until Firebase is set up: does nothing.
class NoPushNotifications implements PushNotifications {
  const NoPushNotifications();

  @override
  Future<void> follow(String restaurantId) async {}

  @override
  Future<void> unfollow(String restaurantId) async {}
}
