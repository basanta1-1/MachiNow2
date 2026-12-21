import 'dart:convert';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';

/// Cover photos stored on this phone. The live app uses [FirestorePhotoStore].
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

  /// Fires when a photo arrives from somewhere else (the live server).
  Stream<void> get changes => const Stream.empty();

  Uint8List? photoOf(String key) => _cache.putIfAbsent(key, () {
    final encoded = _prefs.getString('$_prefix$key');
    if (encoded == null) return null;
    try {
      return base64Decode(encoded);
    } on FormatException {
      return null;
    }
  });

  /// Saves [bytes] as the restaurant's photo. Returns false when too big.
  Future<bool> setPhoto(String key, Uint8List bytes) async {
    if (bytes.isEmpty || bytes.length > maxBytes) return false;
    await _prefs.setString('$_prefix$key', base64Encode(bytes));
    _cache[key] = bytes;
    return true;
  }

  Future<void> removePhoto(String key) async {
    await _prefs.remove('$_prefix$key');
    _cache[key] = null;
  }

  /// Removes a shop's private check photos (permit, shop front). Used when
  /// the admin deletes the shop.
  Future<void> removeCheckPhotos(String shopId) async {
    for (final kind in const ['permit', 'storefront']) {
      await removePhoto('$kind-$shopId');
    }
  }
}
