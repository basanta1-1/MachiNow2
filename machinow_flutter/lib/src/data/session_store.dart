import 'package:shared_preferences/shared_preferences.dart';

/// Small per-phone settings: the customer's display name and which restaurant
/// this phone manages.
///
/// Not a real account. Real sign-in (email, Google, Apple, LINE) needs a
/// server and comes with Firebase Auth.
class SessionStore {
  SessionStore(this._prefs);

  static const _customerNameKey = 'customer_name';
  static const _myRestaurantKey = 'my_restaurant_id';
  static const maxCustomerNameLength = 40;

  final SharedPreferences _prefs;

  String? get customerName => _prefs.getString(_customerNameKey);

  Future<void> setCustomerName(String? name) async {
    final cleaned = name?.trim() ?? '';
    if (cleaned.isEmpty) {
      await _prefs.remove(_customerNameKey);
      return;
    }
    final limited = cleaned.length > maxCustomerNameLength
        ? cleaned.substring(0, maxCustomerNameLength)
        : cleaned;
    await _prefs.setString(_customerNameKey, limited);
  }

  String? get myRestaurantId => _prefs.getString(_myRestaurantKey);

  Future<void> setMyRestaurantId(String id) => _prefs.setString(_myRestaurantKey, id);
}
