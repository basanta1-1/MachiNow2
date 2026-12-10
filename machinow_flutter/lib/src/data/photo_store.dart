import 'dart:convert';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';

/// Cover photos, stored on this phone for now (Firebase Storage later).
///
/// Kept apart from the restaurant list so a staff tap doesn't rewrite a
/// photo, and decoded once: widgets get the same bytes object every time,
/// which lets Flutter's image cache reuse the decoded picture.
class PhotoStore {
  PhotoStore(this._prefs);

  /// Photos are resized before saving; this guards storage if one isn't.
  static const maxBytes = 900 * 1024;
  static const _prefix = 'photo_';

  final SharedPreferences _prefs;
  final Map<String, Uint8List?> _cache = {};

  Uint8List? photoOf(String restaurantId) =>
      _cache.putIfAbsent(restaurantId, () {
        final encoded = _prefs.getString('$_prefix$restaurantId');
        if (encoded == null) return null;
        try {
          return base64Decode(encoded);
        } on FormatException {
          return null;
        }
      });

  /// Saves [bytes] as the restaurant's photo. Returns false when too big.
  Future<bool> setPhoto(String restaurantId, Uint8List bytes) async {
    if (bytes.isEmpty || bytes.length > maxBytes) return false;
    await _prefs.setString('$_prefix$restaurantId', base64Encode(bytes));
    _cache[restaurantId] = bytes;
    return true;
  }

  Future<void> removePhoto(String restaurantId) async {
    await _prefs.remove('$_prefix$restaurantId');
    _cache[restaurantId] = null;
  }
}
