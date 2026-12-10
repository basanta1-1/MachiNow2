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
  static const _languageKey = 'language_code';
  static const _followedKey = 'followed_restaurant_ids';
  static const maxCustomerNameLength = 40;
  static const maxFollowed = 50;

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

  /// Restaurants the customer wants a "seats free" alert for.
  Set<String> get followedIds => {...?_prefs.getStringList(_followedKey)};

  Future<void> setFollowed(String id, {required bool follow}) {
    final ids = followedIds;
    follow ? ids.add(id) : ids.remove(id);
    final limited = ids.length > maxFollowed ? ids.skip(ids.length - maxFollowed) : ids;
    return _prefs.setStringList(_followedKey, limited.toList());
  }

  /// 'en' or 'ja' when the user picked a language; null = follow the phone.
  String? get languageCode => _prefs.getString(_languageKey);

  Future<void> setLanguageCode(String code) => _prefs.setString(_languageKey, code);

  String? get myRestaurantId => _prefs.getString(_myRestaurantKey);

  Future<void> setMyRestaurantId(String id) => _prefs.setString(_myRestaurantKey, id);
}
