import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../data/insights_store.dart';
import '../data/report_store.dart';
import '../data/support_store.dart';
import '../services/account_service.dart';

/// Watches an admin-only collection while the signed-in person is admin.
class _AdminFeed {
  _AdminFeed(this._account, this._query, this._onDocs);

  final AccountService _account;
  final Query<Map<String, dynamic>> _query;
  final void Function(List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) _onDocs;
  StreamSubscription<Object?>? _docs;
  bool _watching = false;

  void start() {
    // Lives as long as the app; the account stream never closes before it.
    _account.changes.listen((_) => _sync());
    _sync();
  }

  void _sync() {
    final admin = _account.isAdmin;
    if (admin == _watching) return;
    _watching = admin;
    _docs?.cancel();
    _docs = null;
    if (!admin) {
      _onDocs(const []);
      return;
    }
    _docs = _query.snapshots().listen(
      (snapshot) => _onDocs(snapshot.docs),
      onError: (Object e) => debugPrint('Admin list not readable: $e'),
    );
  }
}

DateTime _time(Object? value) => value is Timestamp ? value.toDate() : DateTime.now();

String _text(Object? value, int max) {
  final t = value is String ? value.trim() : '';
  return t.length > max ? t.substring(0, max) : t;
}

/// "Report a problem" messages go to the `support` collection. Only the admin
/// can read them; the inbox updates live.
class FirestoreSupportStore extends SupportStore {
  FirestoreSupportStore(super.prefs, this._db, this._account) {
    _feed = _AdminFeed(
      _account,
      _db.collection('support').orderBy('createdAt', descending: true).limit(100),
      (docs) {
        _inbox = [
          for (final doc in docs)
            SupportMessage(
              id: doc.id,
              topic: SupportTopic.values.asNameMap()[doc.data()['topic']] ?? SupportTopic.other,
              text: _text(doc.data()['text'], SupportMessage.maxText),
              contact: _text(doc.data()['contact'], SupportMessage.maxContact),
              role: _text(doc.data()['role'], 20),
              device: _text(doc.data()['device'], 40),
              appVersion: _text(doc.data()['appVersion'], 20),
              createdAt: _time(doc.data()['createdAt']),
            ),
        ];
        _changes.add(null);
      },
    )..start();
  }

  final FirebaseFirestore _db;
  final AccountService _account;
  late final _AdminFeed _feed;
  final _changes = StreamController<void>.broadcast();
  List<SupportMessage> _inbox = const [];

  @override
  Stream<void> get changes => _changes.stream;

  @override
  List<SupportMessage> get all => _inbox;

  @override
  Future<void> add(SupportMessage message) async {
    await _db.collection('support').doc(message.id).set({
      'uid': _account.uid,
      'role': message.role,
      'topic': message.topic.name,
      'text': message.text,
      'contact': message.contact,
      'device': message.device,
      'appVersion': message.appVersion,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> remove(String id) => _db.collection('support').doc(id).delete();

  @visibleForTesting
  bool get watching => _feed._watching;
}

/// Shop reports go to the `reports` collection (admin-only). This phone still
/// remembers what it reported, so one phone reports a shop once.
///
/// Warnings live in `warnings/{shop}`: the admin sees all of them, an owner
/// only their own.
class FirestoreReportStore extends ReportStore {
  FirestoreReportStore(super.prefs, this._db, this._account) {
    _AdminFeed(
      _account,
      _db.collection('reports').orderBy('createdAt', descending: true).limit(200),
      (docs) {
        _inbox = [
          for (final doc in docs)
            (
              id: doc.id,
              restaurantId: _text(doc.data()['targetId'], 64),
              reason: ReportReason.values.asNameMap()[doc.data()['reason']] ?? ReportReason.other,
              note: _text(doc.data()['note'], ReportStore.maxNote),
              createdAt: _time(doc.data()['createdAt']),
            ),
        ];
        _changes.add(null);
      },
    ).start();
    _AdminFeed(_account, _db.collection('warnings').limit(500), (docs) {
      _adminWarnings = {for (final doc in docs) doc.id: _warning(doc.data())};
      _changes.add(null);
    }).start();
    _account.changes.listen((_) => _watchOwnWarning());
    _watchOwnWarning();
  }

  final FirebaseFirestore _db;
  final AccountService _account;
  final _changes = StreamController<void>.broadcast();
  List<ShopReport> _inbox = const [];
  Map<String, ShopWarning> _adminWarnings = const {};
  StreamSubscription<Object?>? _ownWarningDocs;
  String? _ownWarningUid;
  ShopWarning? _ownWarning;

  static ShopWarning _warning(Map<String, dynamic> d) => (
    message: _text(d['message'], ReportStore.maxNote),
    // Whole numbers arrive as doubles in some browsers.
    count: switch (d['count']) {
      final num n => n.toInt(),
      _ => 1,
    },
    createdAt: _time(d['createdAt']),
    seenAt: d['seenAt'] is Timestamp ? (d['seenAt'] as Timestamp).toDate() : null,
  );

  /// A signed-in owner watches their own warning; guests have none to read.
  void _watchOwnWarning() {
    final uid = _account.provider == null || _account.isAdmin ? null : _account.uid;
    if (uid == _ownWarningUid) return;
    _ownWarningUid = uid;
    _ownWarningDocs?.cancel();
    _ownWarningDocs = null;
    _ownWarning = null;
    _changes.add(null);
    if (uid == null) return;
    _ownWarningDocs = _db.collection('warnings').doc(uid).snapshots().listen((doc) {
      final data = doc.data();
      _ownWarning = data == null ? null : _warning(data);
      _changes.add(null);
    }, onError: (Object e) => debugPrint('Warning not readable: $e'));
  }

  @override
  Stream<void> get changes => _changes.stream;

  @override
  List<ShopReport> get inbox => _inbox;

  @override
  ShopWarning? warningFor(String shopId) =>
      shopId == _ownWarningUid ? _ownWarning : _adminWarnings[shopId];

  @override
  Future<bool> report(String restaurantId, ReportReason reason, {String note = ''}) async {
    if (checkReportNote(reason, note) case final problem?) {
      throw ArgumentError.value(problem, 'note');
    }
    if (reportedIds.contains(restaurantId)) return false;
    final cleaned = cleanReportNote(note);
    // The guest sign-in has not worked yet, for want of a connection.
    if (_account.uid == null) throw Exception('not signed in');
    // Sent first, remembered after: a report that failed can be sent again.
    // One per account and shop: the id says so, and the rules check it.
    try {
      await _db.collection('reports').doc('${_account.uid}_$restaurantId').set({
        'reporterUid': _account.uid,
        'targetId': restaurantId,
        'reason': reason.name,
        if (cleaned.isNotEmpty) 'note': cleaned,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      if (e.code != 'permission-denied') rethrow;
      // Already there, from before this phone's data was cleared.
      await rememberReported(restaurantId, reason);
      return false;
    }
    await rememberReported(restaurantId, reason);
    return true;
  }

  @override
  Future<void> dismissReports(String shopId) async {
    final ids = [
      for (final r in _inbox)
        if (r.restaurantId == shopId) r.id,
    ];
    for (var start = 0; start < ids.length; start += 400) {
      final batch = _db.batch();
      for (final id in ids.skip(start).take(400)) {
        batch.delete(_db.collection('reports').doc(id));
      }
      await batch.commit();
    }
  }

  @override
  Future<void> warn(String shopId, String message) async {
    if (checkWarningMessage(message) case final problem?) {
      throw ArgumentError.value(problem, 'message');
    }
    await _db.collection('warnings').doc(shopId).set({
      'message': cleanReportNote(message),
      'count': (_adminWarnings[shopId]?.count ?? 0) + 1,
      'createdAt': FieldValue.serverTimestamp(),
      'seenAt': null,
    });
  }

  @override
  Future<void> markWarningSeen(String shopId) async {
    if (_ownWarning?.seenAt != null) return;
    await _db.collection('warnings').doc(shopId).update({'seenAt': FieldValue.serverTimestamp()});
  }

  @override
  Future<void> forgetShop(String shopId) async {
    await dismissReports(shopId);
    await _db.collection('warnings').doc(shopId).delete();
  }
}

/// Owner insights counted on the server: every customer's phone adds one to
/// `insights/{shop}/days/{yyyy-mm-dd}`, and the owner reads the totals.
class FirestoreInsightsStore extends InsightsStore {
  FirestoreInsightsStore(super.prefs, this._db, {super.clock}) : _now = clock ?? DateTime.now;

  final FirebaseFirestore _db;
  final DateTime Function() _now;
  final _changes = StreamController<void>.broadcast();

  /// Day documents per shop, refreshed at most once a minute.
  final _days = <String, Map<String, Map<String, int>>>{};
  final _loadedAt = <String, DateTime>{};
  final _loading = <String>{};

  static const _maxDays = 30;

  @override
  Stream<void> get changes => _changes.stream;

  static String day(DateTime t) =>
      '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

  CollectionReference<Map<String, dynamic>> _daysOf(String shopId) =>
      _db.collection('insights').doc(shopId).collection('days');

  @override
  Future<void> record(String restaurantId, InsightKind kind) async {
    try {
      await _daysOf(restaurantId)
          .doc(day(_now()))
          .set({kind.name: FieldValue.increment(1)}, SetOptions(merge: true));
    } on FirebaseException catch (e) {
      // Counting is best effort: never bother the customer about it.
      debugPrint('Insight not counted: ${e.code}');
    }
  }

  @override
  Map<InsightKind, int> totals(String restaurantId, {int days = 1}) {
    final loaded = _loadedAt[restaurantId];
    if (loaded == null || _now().difference(loaded) > const Duration(minutes: 1)) {
      _load(restaurantId);
    }
    final byDay = _days[restaurantId] ?? const {};
    final now = _now();
    final result = {for (final kind in InsightKind.values) kind: 0};
    for (var i = 0; i < days; i++) {
      final counts = byDay[day(now.subtract(Duration(days: i)))];
      if (counts == null) continue;
      for (final kind in InsightKind.values) {
        result[kind] = result[kind]! + (counts[kind.name] ?? 0);
      }
    }
    return result;
  }

  Future<void> _load(String shopId) async {
    if (!_loading.add(shopId)) return;
    _loadedAt[shopId] = _now();
    try {
      final since = day(_now().subtract(const Duration(days: _maxDays)));
      final snapshot = await _daysOf(shopId)
          .where(FieldPath.documentId, isGreaterThanOrEqualTo: since)
          .get();
      _days[shopId] = {
        for (final doc in snapshot.docs)
          doc.id: {
            for (final e in doc.data().entries)
              if (e.value is num) e.key: (e.value as num).toInt(),
          },
      };
      _changes.add(null);
    } on FirebaseException catch (e) {
      debugPrint('Insights not loaded: ${e.code}');
    } finally {
      _loading.remove(shopId);
    }
  }
}
