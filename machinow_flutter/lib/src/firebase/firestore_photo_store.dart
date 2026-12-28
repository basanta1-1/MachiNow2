import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../data/photo_store.dart';
import '../domain/image_header.dart';

/// Photos shared through Firestore (the free plan has no Cloud Storage, so
/// small JPEGs are kept as text inside documents).
///
/// - Cover photos (key = shop id) and post photos (key `post-<id>`) go to
///   `photos/{key}`, readable by everyone using the app.
/// - Permit and storefront photos (keys `permit-<shop>`, `storefront-<shop>`)
///   go to `shopChecks/{shop}`, readable only by that owner and the admin.
///
/// Photos load when first asked for; the app redraws when one arrives.
class FirestorePhotoStore extends PhotoStore {
  FirestorePhotoStore(super.prefs, this._db, this._ownerUid);

  /// Fits a Firestore document with room to spare once base64-encoded.
  static const maxLiveBytes = 350 * 1024;
  static const _checkKinds = ['permit', 'storefront'];

  final FirebaseFirestore _db;

  /// The signed-in owner; the rules only let them change their own photos.
  final String? Function() _ownerUid;
  final _photos = <String, Uint8List?>{};
  final _loading = <String>{};
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  static ({String kind, String shopId})? _checkKey(String key) {
    for (final kind in _checkKinds) {
      if (key.startsWith('$kind-')) return (kind: kind, shopId: key.substring(kind.length + 1));
    }
    return null;
  }

  @override
  Uint8List? photoOf(String key) {
    if (_photos.containsKey(key)) return _photos[key];
    _load(key);
    return null;
  }

  Future<void> _load(String key) async {
    final check = _checkKey(key);
    final loadKey = check == null ? key : 'checks-${check.shopId}';
    if (!_loading.add(loadKey)) return;
    try {
      if (check == null) {
        final doc = await _db.collection('photos').doc(key).get();
        _photos[key] = _decode(doc.data()?['data']);
      } else {
        final doc = await _db.collection('shopChecks').doc(check.shopId).get();
        for (final kind in _checkKinds) {
          _photos['$kind-${check.shopId}'] = _decode(doc.data()?[kind]);
        }
      }
    } on FirebaseException catch (e) {
      // Not allowed (someone else's check photos) or offline: show none.
      debugPrint('Photo $key not loaded: ${e.code}');
      _photos[key] = null;
      // Without a connection or a sign-in yet, it may work later.
      if (e.code != 'permission-denied' || _ownerUid() == null) {
        Timer(const Duration(minutes: 1), () => _photos.remove(key));
      }
    } finally {
      _loading.remove(loadKey);
    }
    if (!_changes.isClosed) _changes.add(null);
  }

  static Uint8List? _decode(Object? value) {
    if (value is! String || value.isEmpty) return null;
    try {
      final bytes = base64Decode(value);
      return isSafePhoto(bytes) ? bytes : null;
    } on FormatException {
      return null;
    }
  }

  @override
  Future<bool> setPhoto(String key, Uint8List bytes) async {
    if (bytes.isEmpty || bytes.length > maxLiveBytes || !isSafePhoto(bytes)) return false;
    final encoded = base64Encode(bytes);
    final check = _checkKey(key);
    try {
      if (check == null) {
        await _db.collection('photos').doc(key).set({'data': encoded, 'owner': _ownerUid()});
      } else {
        await _db.collection('shopChecks').doc(check.shopId).set({
          check.kind: encoded,
        }, SetOptions(merge: true));
      }
    } on FirebaseException catch (e) {
      debugPrint('Photo $key not saved: ${e.code}');
      return false;
    }
    _photos[key] = bytes;
    _changes.add(null);
    return true;
  }

  @override
  Future<void> removeCheckPhotos(String shopId) async {
    try {
      await _db.collection('shopChecks').doc(shopId).delete();
    } on FirebaseException catch (e) {
      debugPrint('Check photos of $shopId not removed: ${e.code}');
    }
    for (final kind in _checkKinds) {
      _photos['$kind-$shopId'] = null;
    }
    _changes.add(null);
  }

  @override
  Future<void> removePhoto(String key) async {
    final check = _checkKey(key);
    try {
      if (check == null) {
        await _db.collection('photos').doc(key).delete();
      } else {
        await _db.collection('shopChecks').doc(check.shopId).update({
          check.kind: FieldValue.delete(),
        });
      }
    } on FirebaseException catch (e) {
      debugPrint('Photo $key not removed: ${e.code}');
    }
    _photos[key] = null;
    _changes.add(null);
  }
}
