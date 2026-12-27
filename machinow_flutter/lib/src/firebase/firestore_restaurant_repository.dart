import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../data/restaurant_repository.dart';
import '../domain/restaurant.dart';
import '../services/account_service.dart';

/// Restaurants shared through Cloud Firestore, so every phone sees the same
/// live status.
///
/// Each shop's document id is its owner's account id, so one account runs one
/// shop and the rules can check ownership without an extra field. Customers
/// only ever read approved shops; the owner also sees their own (pending)
/// shop, and the admin sees everything.
class FirestoreRestaurantRepository implements RestaurantRepository {
  FirestoreRestaurantRepository(this._db, this._account, {required this._ready});

  static const collection = 'restaurants';

  final FirebaseFirestore _db;
  final AccountService _account;

  /// The guest sign-in. Reading before it would read everything twice.
  final Future<void> _ready;

  CollectionReference<Map<String, dynamic>> get _shops => _db.collection(collection);

  @override
  Stream<List<Restaurant>> watchAll() {
    late final StreamController<List<Restaurant>> controller;
    final subscriptions = <StreamSubscription<Object?>>[];
    StreamSubscription<void>? accountChanges;
    var approved = <String, Restaurant>{};
    Restaurant? own;
    String? watchingKey;
    // Nothing is sent until the server has answered, so screens can tell
    // "still loading" from "no shop yet".
    var listReady = false;
    var ownReady = false;

    void emit() {
      if (controller.isClosed || !listReady || !ownReady) return;
      controller.add(List.unmodifiable({...approved, if (own != null) own!.id: own!}.values));
    }

    void onError(Object error) {
      // Offline or refused: show what we have rather than load forever.
      debugPrint('Restaurants could not be read: $error');
      listReady = true;
      ownReady = true;
      emit();
    }

    Future<void> resubscribe() async {
      final uid = _account.uid;
      final admin = _account.isAdmin;
      final key = '$uid/$admin';
      if (key == watchingKey) return;
      watchingKey = key;
      for (final s in subscriptions) {
        await s.cancel();
      }
      subscriptions.clear();
      approved = {};
      own = null;
      listReady = false;
      ownReady = uid == null || admin;

      final query = admin ? _shops : _shops.where('review', isEqualTo: ReviewStatus.approved.name);
      subscriptions.add(
        query.snapshots().listen((snapshot) {
          final shops = snapshot.docs.map((doc) => _read(doc.id, doc.data())).nonNulls;
          approved = {for (final r in shops) r.id: r};
          listReady = true;
          emit();
        }, onError: onError),
      );
      if (uid != null && !admin) {
        subscriptions.add(
          _shops.doc(uid).snapshots().listen((doc) {
            final data = doc.data();
            own = data == null ? null : _read(doc.id, data);
            ownReady = true;
            emit();
          }, onError: onError),
        );
      }
    }

    controller = StreamController<List<Restaurant>>(
      onListen: () async {
        await _ready;
        if (controller.isClosed || !controller.hasListener) return;
        accountChanges = _account.changes.listen((_) => resubscribe());
        await resubscribe();
      },
      onCancel: () async {
        await accountChanges?.cancel();
        for (final s in subscriptions) {
          await s.cancel();
        }
      },
    );
    return controller.stream;
  }

  @override
  Future<void> upsert(Restaurant restaurant) => _shops.doc(restaurant.id).set(restaurant.toJson());

  @override
  Future<void> remove(String id) => _shops.doc(id).delete();

  /// The live app has no sample restaurants.
  @override
  Future<void> restoreSamples({String? keepId}) async {}

  @override
  void dispose() {}

  /// Unreadable documents are skipped, never fatal.
  static Restaurant? _read(String id, Map<String, dynamic> data) {
    try {
      return Restaurant.fromJson({...wholeNumbersAsInt(data), 'id': id});
    } catch (e) {
      debugPrint('Skipping unreadable restaurant $id: $e');
      return null;
    }
  }
}

/// On the web, Firestore numbers can arrive as doubles even when they were
/// saved as whole numbers. The app's JSON reader expects ints for counts and
/// times, so whole doubles are turned back into ints.
@visibleForTesting
Map<String, Object?> wholeNumbersAsInt(Map<String, dynamic> data) {
  Object? fix(Object? value) => switch (value) {
    final double d when d.isFinite && d == d.truncateToDouble() && d.abs() < 1e15 => d.toInt(),
    final List<Object?> list => [for (final v in list) fix(v)],
    _ => value,
  };
  return {for (final e in data.entries) e.key: fix(e.value)};
}
