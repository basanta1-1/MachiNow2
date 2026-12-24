import 'package:shared_preferences/shared_preferences.dart';

/// Small per-phone settings: the customer's display name and which restaurant
/// this phone manages.
///
/// Not an account: real sign-in lives in [AccountService].
class SessionStore {
  SessionStore(this._prefs);

  /// Older previews stored a display name; kept only so Delete my data wipes it.
  static const _customerNameKey = 'customer_name';
  static const _myRestaurantKey = 'my_restaurant_id';
  static const _languageKey = 'language_code';
  static const _savedKey = 'followed_restaurant_ids';
  static const _notifyKey = 'notify_restaurant_ids';
  static const _sortKey = 'sort_order';
  static const _themeKey = 'theme';
  static const _seatAlertsKey = 'seat_alerts';
  static const _roleKey = 'role';
  static const _accountKey = 'account_provider';
  static const _headerStyleKey = 'header_style';
  static const _shortcutTipKey = 'tip_shortcuts_dismissed';
  static const maxSaved = 50;

  final SharedPreferences _prefs;

  /// Restaurants the customer hearted.
  Set<String> get savedIds => {...?_prefs.getStringList(_savedKey)};

  /// Restaurants the customer wants a "seats free" alert for.
  ///
  /// Up to 0.8 saving and alerts were one list. Until this one is written for
  /// the first time, everything saved back then keeps its alerts.
  Set<String> get notifyIds => {
    ...?_prefs.getStringList(_notifyKey) ?? _prefs.getStringList(_savedKey),
  };

  Future<void> setSaved(String id, {required bool on}) async {
    if (!_prefs.containsKey(_notifyKey)) {
      await _prefs.setStringList(_notifyKey, notifyIds.toList());
    }
    await _prefs.setStringList(_savedKey, _changed(savedIds, id, on: on));
  }

  Future<void> setNotify(String id, {required bool on}) =>
      _prefs.setStringList(_notifyKey, _changed(notifyIds, id, on: on));

  static List<String> _changed(Set<String> ids, String id, {required bool on}) {
    on ? ids.add(id) : ids.remove(id);
    return ids.skip(ids.length > maxSaved ? ids.length - maxSaved : 0).toList();
  }

  /// How the Explore list is ordered, or null for the default.
  String? get sortOrder => _prefs.getString(_sortKey);

  Future<void> setSortOrder(String order) => _prefs.setString(_sortKey, order);

  /// 'en' or 'ja' when the user picked a language; null = follow the phone.
  String? get languageCode => _prefs.getString(_languageKey);

  Future<void> setLanguageCode(String? code) =>
      code == null ? _prefs.remove(_languageKey) : _prefs.setString(_languageKey, code);

  /// 'light' or 'dark' when the user picked a theme; null = follow the phone.
  String? get theme => _prefs.getString(_themeKey);

  Future<void> setTheme(String? theme) =>
      theme == null ? _prefs.remove(_themeKey) : _prefs.setString(_themeKey, theme);

  /// 'customer' or 'owner', picked on the welcome screen; null = not yet.
  String? get role => _prefs.getString(_roleKey);

  Future<void> setRole(String? role) =>
      role == null ? _prefs.remove(_roleKey) : _prefs.setString(_roleKey, role);

  /// Offline preview only: which sign-in button was tapped
  /// ('Google', 'Apple', 'LINE', 'email').
  String? get accountProvider => _prefs.getString(_accountKey);

  Future<void> setAccountProvider(String? provider) =>
      provider == null ? _prefs.remove(_accountKey) : _prefs.setString(_accountKey, provider);

  /// The look of the Explore header, or null for the default.
  String? get headerStyle => _prefs.getString(_headerStyleKey);

  Future<void> setHeaderStyle(String? style) =>
      style == null ? _prefs.remove(_headerStyleKey) : _prefs.setString(_headerStyleKey, style);

  bool get shortcutTipDismissed => _prefs.getBool(_shortcutTipKey) ?? false;

  Future<void> dismissShortcutTip() => _prefs.setBool(_shortcutTipKey, true);

  /// In-app "seats free" alerts for saved restaurants. On unless turned off.
  bool get seatAlertsOn => _prefs.getBool(_seatAlertsKey) ?? true;

  Future<void> setSeatAlertsOn(bool on) => _prefs.setBool(_seatAlertsKey, on);

  /// Removes everything about the customer. The restaurant this phone runs
  /// is the shop's data, not the customer's, so it stays.
  Future<void> clearCustomerData() async {
    for (final key in [
      _customerNameKey,
      _savedKey,
      _notifyKey,
      _sortKey,
      _languageKey,
      _themeKey,
      _seatAlertsKey,
      _roleKey,
      _accountKey,
      _headerStyleKey,
    ]) {
      await _prefs.remove(key);
    }
  }

  String? get myRestaurantId => _prefs.getString(_myRestaurantKey);

  Future<void> setMyRestaurantId(String id) => _prefs.setString(_myRestaurantKey, id);

  Future<void> forgetMyRestaurant() => _prefs.remove(_myRestaurantKey);
}
