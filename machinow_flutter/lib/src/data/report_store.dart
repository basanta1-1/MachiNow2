import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/restaurant.dart';

/// Why a customer reported a shop.
enum ReportReason {
  fake,
  wrongPlace,
  wrongStatus,
  other;

  /// "Something else" means nothing unless the customer says what.
  bool get needsNote => this == other;
}

/// One report, as the admin sees it. [note] is the customer's own words, or ''.
typedef ShopReport = ({
  String id,
  String restaurantId,
  ReportReason reason,
  String note,
  DateTime createdAt,
});

/// A warning the MachiNow team sent a shop owner. [count] is how many
/// warnings the shop has had in all; [seenAt] is null until the owner taps
/// "Got it".
typedef ShopWarning = ({String message, int count, DateTime createdAt, DateTime? seenAt});

/// Shops with this many reports are flagged in the admin inbox.
const reportsToFlag = 3;

/// What is wrong with a report note, if anything.
enum ReportNoteProblem { missing, tooLong, hasLink }

/// Cleans a report note: trims it, drops control characters, and keeps at
/// most one blank line in a row.
String cleanReportNote(String note) => note
    .replaceAll('\r\n', '\n')
    .replaceAll(
      RegExp(r'[\u0000-\u0009\u000B-\u001F\u007F\u200B-\u200F\u202A-\u202E\u2066-\u2069]'),
      '',
    )
    .replaceAll(RegExp(r'\n{3,}'), '\n\n')
    .trim();

/// Null when [note] is fine to send with [reason]. Links are refused so a
/// report can't be used to slip a phishing link into the admin inbox.
/// Null when an admin warning [message] is fine to send. Same rules as a
/// report note, but a message is always needed.
ReportNoteProblem? checkWarningMessage(String message) =>
    checkReportNote(ReportReason.other, message);

ReportNoteProblem? checkReportNote(ReportReason reason, String note) {
  final cleaned = cleanReportNote(note);
  if (cleaned.isEmpty) return reason.needsNote ? ReportNoteProblem.missing : null;
  if (cleaned.length > ReportStore.maxNote) return ReportNoteProblem.tooLong;
  if (containsLink(cleaned)) return ReportNoteProblem.hasLink;
  return null;
}

/// Customer reports about shops ("fake", "wrong place"...) and the admin's
/// answers to them: warnings to the owner, dismissing reports.
///
/// One report per shop per phone. In the offline preview everything stays on
/// this phone (so the admin screens can be tried); the live app uses the
/// admin-only `reports` collection and `warnings/{shop}`
/// ([FirestoreReportStore]).
class ReportStore {
  ReportStore(this._prefs);

  static const _key = 'reported_restaurants';
  static const _inboxKey = 'report_inbox';
  static const _warningsKey = 'shop_warnings';
  static const maxReports = 1000;
  static const _maxInbox = 200;

  /// Longest note a customer (or warning the admin) can write. The server
  /// allows a little more.
  static const maxNote = 300;

  final SharedPreferences _prefs;

  /// Reports from everyone, newest first, for the admin.
  List<ShopReport> get inbox => [
    for (final raw in _prefs.getStringList(_inboxKey) ?? const <String>[]) ?_decodeReport(raw),
  ];

  /// Fires when reports or warnings arrive from somewhere else (the server).
  Stream<void> get changes => const Stream.empty();

  /// The latest warning for [shopId], if it ever had one.
  ShopWarning? warningFor(String shopId) => _localWarnings()[shopId];

  Set<String> get reportedIds => {
    for (final entry in _prefs.getStringList(_key) ?? const <String>[]) entry.split(':').first,
  };

  /// Forgets what this phone reported ("Delete my data").
  Future<void> clear() => _prefs.remove(_key);

  /// Returns false if this phone already reported the shop. Throws
  /// [ArgumentError] if [note] fails [checkReportNote].
  Future<bool> report(String restaurantId, ReportReason reason, {String note = ''}) async {
    if (checkReportNote(reason, note) case final problem?) {
      throw ArgumentError.value(problem, 'note');
    }
    if (reportedIds.contains(restaurantId)) return false;
    final id = 'local-${DateTime.now().microsecondsSinceEpoch}';
    final entry = jsonEncode({
      'id': id,
      'targetId': restaurantId,
      'reason': reason.name,
      'note': cleanReportNote(note),
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    });
    final all = [entry, ...?_prefs.getStringList(_inboxKey)];
    await _prefs.setStringList(_inboxKey, all.take(_maxInbox).toList());
    await rememberReported(restaurantId, reason);
    return true;
  }

  /// Notes on this phone that it reported [restaurantId], so it can't again.
  Future<void> rememberReported(String restaurantId, ReportReason reason) async {
    final entries = [...?_prefs.getStringList(_key), '$restaurantId:${reason.name}'];
    final limited = entries.length > maxReports
        ? entries.sublist(entries.length - maxReports)
        : entries;
    await _prefs.setStringList(_key, limited);
  }

  /// Admin: removes every report about [shopId] (handled, or not a problem).
  Future<void> dismissReports(String shopId) async {
    final kept = [
      for (final raw in _prefs.getStringList(_inboxKey) ?? const <String>[])
        if (_decodeReport(raw)?.restaurantId != shopId) raw,
    ];
    await _prefs.setStringList(_inboxKey, kept);
  }

  /// Admin: sends the owner of [shopId] a warning they see on their shop
  /// screen. Throws [ArgumentError] if [message] fails [checkWarningMessage].
  Future<void> warn(String shopId, String message) async {
    if (checkWarningMessage(message) case final problem?) {
      throw ArgumentError.value(problem, 'message');
    }
    final all = _localWarnings();
    all[shopId] = (
      message: cleanReportNote(message),
      count: (all[shopId]?.count ?? 0) + 1,
      createdAt: DateTime.now(),
      seenAt: null,
    );
    await _saveWarnings(all);
  }

  /// Owner: "Got it" on a warning.
  Future<void> markWarningSeen(String shopId) async {
    final all = _localWarnings();
    final w = all[shopId];
    if (w == null || w.seenAt != null) return;
    all[shopId] = (
      message: w.message,
      count: w.count,
      createdAt: w.createdAt,
      seenAt: DateTime.now(),
    );
    await _saveWarnings(all);
  }

  /// Admin removed the shop: its reports and warnings go too.
  Future<void> forgetShop(String shopId) async {
    await dismissReports(shopId);
    final all = _localWarnings()..remove(shopId);
    await _saveWarnings(all);
  }

  static ShopReport? _decodeReport(String raw) {
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return (
        id: j['id'] as String,
        restaurantId: j['targetId'] as String,
        reason: ReportReason.values.asNameMap()[j['reason']] ?? ReportReason.other,
        note: j['note'] as String? ?? '',
        createdAt: DateTime.fromMillisecondsSinceEpoch(j['createdAt'] as int),
      );
    } on Object {
      return null;
    }
  }

  Map<String, ShopWarning> _localWarnings() {
    final raw = _prefs.getString(_warningsKey);
    if (raw == null) return {};
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final MapEntry(:key, :value) in j.entries)
          key: (
            message: value['message'] as String,
            count: value['count'] as int,
            createdAt: DateTime.fromMillisecondsSinceEpoch(value['createdAt'] as int),
            seenAt: switch (value['seenAt']) {
              final int ms => DateTime.fromMillisecondsSinceEpoch(ms),
              _ => null,
            },
          ),
      };
    } on Object {
      return {};
    }
  }

  Future<void> _saveWarnings(Map<String, ShopWarning> all) => _prefs.setString(
    _warningsKey,
    jsonEncode({
      for (final MapEntry(:key, :value) in all.entries)
        key: {
          'message': value.message,
          'count': value.count,
          'createdAt': value.createdAt.millisecondsSinceEpoch,
          'seenAt': value.seenAt?.millisecondsSinceEpoch,
        },
    }),
  );
}
