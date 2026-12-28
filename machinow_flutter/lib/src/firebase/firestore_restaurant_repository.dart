import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../data/restaurant_repository.dart';
import '../domain/restaurant.dart';
import '../services/account_service.dart';
import 'shop_leftovers.dart';

/// Restaurants shared through Cloud Firestore, so every phone sees the same
/// live status.
///
/// Each shop's document id is its owner's account id, so one account runs one
/// shop and the rules can check ownership without an extra field. Customers
/// only ever read approved shops; the owner also sees their own (pending)
/// shop, and the admin sees everything.
///
/// Anyone can read an approved shop's document, so the phone number and permit
/// number live in `shopContacts`, which only the owner and the admin can read.
/// The public document has the phone number only while the owner shows it.
class FirestoreRestaurantRepository implements RestaurantRepository {
  FirestoreRestaurantRepository(this._db, this._account, {required this._ready});

  static const collection = 'restaurants';
  static const contactsCollection = 'shopContacts';
  static const _firstRetry = Duration(seconds: 15);
  static const _lastRetry = Duration(minutes: 5);

  final FirebaseFirestore _db;
  final AccountService _account;

  /// The guest sign-in. Reading before it would read everything twice.
  final Future<void> _ready;

  CollectionReference<Map<String, dynamic>> get _shops => _db.collection(collection);

  CollectionReference<Map<String, dynamic>> get _contactDocs => _db.collection(contactsCollection);

  /// The contact details this account may read, by shop id.
  var _contacts = <String, ShopContact>{};
  final _moves = <String, Future<void>>{};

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
    var contactsReady = false;
    Timer? retry;
    var retryAfter = _firstRetry;
    // Signed in, but the server has not said yet whether there is a shop.
    var ownUnknown = false;
    late final Future<void> Function() resubscribe;

    void emit() {
      if (controller.isClosed || !listReady || !ownReady || !contactsReady) return;
      final shops = {...approved, if (own != null) own!.id: own!};
      controller.add(
        List.unmodifiable([for (final r in shops.values) withContact(r, _contacts[r.id])]),
      );
      if (ownUnknown) {
        controller.addError(const NoConnectionException());
      } else {
        retryAfter = _firstRetry;
      }
    }

    void onError(Object error) {
      debugPrint('Restaurants could not be read: $error');
      if (controller.isClosed) return;
      controller.addError(error);
      // Firestore gives up on a listener that failed.
      retry?.cancel();
      retry = Timer(retryAfter, () {
        watchingKey = null;
        unawaited(resubscribe());
      });
      retryAfter *= 2;
      if (retryAfter > _lastRetry) retryAfter = _lastRetry;
    }

    // Without a connection Firestore answers from its cache, and "nothing" from
    // there only means that this phone has never seen it.
    bool isGuess(SnapshotMetadata metadata, {required bool isEmpty}) =>
        metadata.isFromCache && isEmpty;

    void onContactsError(Object error) {
      debugPrint('Contact details could not be read: $error');
      contactsReady = true;
      emit();
    }

    // Only for shops this account may change: every shop for the admin, else
    // its own.
    void moveOldContacts(Iterable<Restaurant> shops) {
      for (final r in shops) {
        unawaited(_moveOldContact(r));
      }
    }

    resubscribe = () async {
      final uid = _account.uid;
      final admin = _account.isAdmin;
      final key = '$uid/$admin/${_account.provider != null}';
      if (key == watchingKey) return;
      watchingKey = key;
      retry?.cancel();
      for (final s in subscriptions) {
        await s.cancel();
      }
      subscriptions.clear();
      approved = {};
      own = null;
      _contacts = {};
      listReady = false;
      ownUnknown = false;
      // Guests have no shop, so there is nothing private to read.
      final signedIn = _account.provider != null;
      ownReady = uid == null || admin || !signedIn;
      contactsReady = !signedIn;
      var contactsLoaded = false;

      final query = admin ? _shops : _shops.where('review', isEqualTo: ReviewStatus.approved.name);
      subscriptions.add(
        query.snapshots(includeMetadataChanges: true).listen((snapshot) {
          if (!listReady && isGuess(snapshot.metadata, isEmpty: snapshot.docs.isEmpty)) {
            if (!controller.isClosed) controller.addError(const NoConnectionException());
            return;
          }
          final shops = snapshot.docs.map((doc) => _read(doc.id, doc.data())).nonNulls;
          approved = {for (final r in shops) r.id: r};
          listReady = true;
          if (admin && contactsLoaded) moveOldContacts(approved.values);
          emit();
        }, onError: onError),
      );
      if (admin) {
        subscriptions.add(
          _contactDocs.snapshots().listen((snapshot) {
            _contacts = {for (final doc in snapshot.docs) doc.id: ShopContact.fromJson(doc.data())};
            contactsReady = true;
            contactsLoaded = true;
            moveOldContacts(approved.values);
            emit();
          }, onError: onContactsError),
        );
      }
      if (uid != null && signedIn && !admin) {
        subscriptions.add(
          _shops.doc(uid).snapshots(includeMetadataChanges: true).listen((doc) {
            ownUnknown = own == null && isGuess(doc.metadata, isEmpty: !doc.exists);
            final data = doc.data();
            own = data == null ? null : _read(doc.id, data);
            ownReady = true;
            if (own != null && contactsLoaded) moveOldContacts([own!]);
            emit();
          }, onError: onError),
        );
        subscriptions.add(
          _contactDocs.doc(uid).snapshots().listen((doc) {
            final data = doc.data();
            _contacts = {if (data != null) uid: ShopContact.fromJson(data)};
            contactsReady = true;
            contactsLoaded = true;
            if (own != null) moveOldContacts([own!]);
            emit();
          }, onError: onContactsError),
        );
      }
    };

    controller = StreamController<List<Restaurant>>(
      onListen: () async {
        await _ready;
        if (controller.isClosed || !controller.hasListener) return;
        accountChanges = _account.changes.listen((_) => resubscribe());
        await resubscribe();
      },
      onCancel: () async {
        retry?.cancel();
        await accountChanges?.cancel();
        for (final s in subscriptions) {
          await s.cancel();
        }
      },
    );
    return controller.stream;
  }

  /// Both documents change together, so the public one never holds a number
  /// the private one doesn't.
  @override
  Future<void> upsert(Restaurant restaurant) {
    final batch = _db.batch()..set(_shops.doc(restaurant.id), publicShopData(restaurant));
    final contact = ShopContact.of(restaurant);
    // Empty also means "could not be read", so it never replaces a number.
    if (contact.phone.isNotEmpty && contact != _contacts[restaurant.id]) {
      batch.set(_contactDocs.doc(restaurant.id), contact.toJson(), SetOptions(merge: true));
    }
    return batch.commit();
  }

  @override
  Future<void> update(Restaurant before, Restaurant after, {Set<String> always = const {}}) async {
    final id = after.id;
    await _moveOldContact(before);
    final changes = changedFields(before, after, always: always);
    final contact = ShopContact.of(after);
    final batch = _db.batch();
    var empty = true;
    if (changes.isNotEmpty) {
      empty = false;
      batch.update(_shops.doc(id), {
        for (final e in changes.entries) e.key: e.value ?? FieldValue.delete(),
      });
    }
    if (contact.phone.isNotEmpty && contact != ShopContact.of(before)) {
      empty = false;
      batch.set(_contactDocs.doc(id), contact.toJson(), SetOptions(merge: true));
    }
    if (!empty) await batch.commit();
  }

  /// A transaction: a phone with an old copy, or one that was offline for a
  /// while, must not confirm a status that has changed since.
  @override
  Future<void> confirm(Restaurant seen, DateTime at) async {
    await _moveOldContact(seen);
    final shop = _shops.doc(seen.id);
    final confirmed = await _db.runTransaction((transaction) async {
      final data = (await transaction.get(shop)).data();
      final saved = data == null ? null : _read(seen.id, data);
      if (saved == null || !saved.hasSameStatusAs(seen)) return false;
      transaction.update(shop, {'updatedAt': seen.touched(at).toJson()['updatedAt']});
      return true;
    });
    // Thrown out here for the same reason as in [approve].
    if (!confirmed) throw const StatusChangedException();
  }

  @override
  Future<Restaurant?> latest(String id) async {
    final doc = await _shops.doc(id).get(const GetOptions(source: Source.server));
    final data = doc.data();
    final shop = data == null ? null : _read(id, data);
    return shop == null ? null : withContact(shop, _contacts[id]);
  }

  /// A transaction, so an owner's edit can't slip in between the check and
  /// the approval. It needs a connection; offline it fails.
  @override
  Future<void> approve(Restaurant seen) async {
    final id = seen.id;
    await _moveOldContact(seen);
    final approved = await _db.runTransaction((transaction) async {
      final data = (await transaction.get(_shops.doc(id))).data();
      final contact = (await transaction.get(_contactDocs.doc(id))).data();
      final shop = data == null ? null : _read(id, data);
      final saved = shop == null || contact == null
          ? shop
          : withContact(shop, ShopContact.fromJson(contact));
      if (saved == null || changesCheckedDetails(seen, saved)) return false;
      transaction.update(_shops.doc(id), {
        'review': ReviewStatus.approved.name,
        'isVerified': true,
      });
      return true;
    });
    // Thrown out here: on the web, an exception loses its type on its way out
    // of a transaction.
    if (!approved) throw const ShopChangedException();
  }

  @override
  Future<void> remove(String id) async {
    // First, so that pressing Delete again also finishes these.
    try {
      await deleteShopLeftovers(_db, id);
    } on Exception catch (e) {
      // The shop itself must go in any case; nobody sees these without it.
      debugPrint('Posts and photos of $id not all removed: $e');
    }
    final batch = _db.batch()
      ..delete(_shops.doc(id))
      ..delete(_contactDocs.doc(id));
    await batch.commit();
  }

  /// Shops saved before `shopContacts` existed have their numbers in the
  /// public document, and the rules refuse any other change until they have
  /// moved out. Done once per shop and run of the app.
  Future<void> _moveOldContact(Restaurant r) async {
    if (_contacts.containsKey(r.id) || (r.phone.isEmpty && r.permitNumber.isEmpty)) return;
    await (_moves[r.id] ??= _moveContact(r.id));
  }

  Future<void> _moveContact(String id) async {
    try {
      await _db.runTransaction((transaction) async {
        final saved = await transaction.get(_contactDocs.doc(id));
        final data = (await transaction.get(_shops.doc(id))).data();
        final shop = data == null ? null : _read(id, data);
        if (shop == null || saved.exists) return;
        transaction
          ..set(_contactDocs.doc(id), ShopContact.of(shop).toJson())
          ..set(_shops.doc(id), publicShopData(shop));
      });
    } on Exception catch (e) {
      debugPrint('Contact details of $id not moved: $e');
      // The next save tries again.
      unawaited(_moves.remove(id));
    }
  }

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

/// What only the owner and the MachiNow team may read about a shop.
@immutable
class ShopContact {
  const ShopContact({this.phone = '', this.permitNumber = ''});

  ShopContact.of(Restaurant r) : this(phone: r.phone, permitNumber: r.permitNumber);

  factory ShopContact.fromJson(Map<String, dynamic> json) => ShopContact(
    phone: json['phone'] is String ? json['phone'] as String : '',
    permitNumber: json['permitNumber'] is String ? json['permitNumber'] as String : '',
  );

  final String phone;
  final String permitNumber;

  Map<String, Object?> toJson() => {
    'phone': phone,
    if (permitNumber.isNotEmpty) 'permitNumber': permitNumber,
  };

  @override
  bool operator ==(Object other) =>
      other is ShopContact && other.phone == phone && other.permitNumber == permitNumber;

  @override
  int get hashCode => Object.hash(phone, permitNumber);
}

/// The document everyone can read.
Map<String, Object?> publicShopData(Restaurant r) => {
  ...r.toJson(),
  'phone': r.showPhone ? r.phone : '',
  'permitNumber': '',
};

/// The public fields to write when a shop goes from [before] to [after].
Map<String, Object?> changedFields(
  Restaurant before,
  Restaurant after, {
  Set<String> always = const {},
}) => changesBetween(publicShopData(before), publicShopData(after), always: always);

/// The shop with its private details filled back in, for its owner and the
/// admin. Everyone else has no [contact] and gets what the public document has.
Restaurant withContact(Restaurant r, ShopContact? contact) => contact == null
    ? r
    : r.copyWith(
        phone: contact.phone.isEmpty ? r.phone : contact.phone,
        permitNumber: contact.permitNumber.isEmpty ? r.permitNumber : contact.permitNumber,
      );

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
