import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// What customers did with a shop.
enum InsightKind { view, directions, share, save }

/// Counts per shop per day, for the owner's "Your shop today" panel.
///
/// Preview: counted on this phone only. With Firebase each tap adds to a
/// counter on the server (batched, one write per tap at most), and the owner
/// sees everyone's taps.
class InsightsStore {
  InsightsStore(this._prefs, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const _key = 'insights_v1';

  /// Older counts are dropped so storage stays small.
  static const keepDays = 30;

  final SharedPreferences _prefs;
  final DateTime Function() _clock;

  /// Fires when counts arrive from somewhere else (the live server).
  Stream<void> get changes => const Stream.empty();

  static String _day(DateTime t) =>
      '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

  Map<String, int> _load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      return {
        for (final e in decoded.entries)
          if (e.key is String && e.value is int) e.key as String: e.value as int,
      };
    } on FormatException {
      return {};
    }
  }

  Future<void> record(String restaurantId, InsightKind kind) async {
    final now = _clock();
    final cutoff = _day(now.subtract(const Duration(days: keepDays)));
    final counts = _load()..removeWhere((key, _) => key.split('|')[1].compareTo(cutoff) < 0);
    final key = '$restaurantId|${_day(now)}|${kind.name}';
    counts[key] = (counts[key] ?? 0) + 1;
    await _prefs.setString(_key, jsonEncode(counts));
  }

  /// Totals for the last [days] days, today included.
  Map<InsightKind, int> totals(String restaurantId, {int days = 1}) {
    final now = _clock();
    final wanted = {for (var i = 0; i < days; i++) _day(now.subtract(Duration(days: i)))};
    final result = {for (final kind in InsightKind.values) kind: 0};
    for (final e in _load().entries) {
      final parts = e.key.split('|');
      if (parts.length != 3 || parts[0] != restaurantId || !wanted.contains(parts[1])) continue;
      final kind = InsightKind.values.asNameMap()[parts[2]];
      if (kind != null) result[kind] = result[kind]! + e.value;
    }
    return result;
  }
}
