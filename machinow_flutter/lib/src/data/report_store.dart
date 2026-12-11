import 'package:shared_preferences/shared_preferences.dart';

/// Why a customer reported a shop.
enum ReportReason { fake, wrongPlace, wrongStatus, other }

/// One report, as the admin sees it.
typedef ShopReport = ({String restaurantId, ReportReason reason, DateTime createdAt});

/// Customer reports about shops ("fake", "wrong place"...).
///
/// One report per shop per phone. Kept on this phone in the offline preview;
/// the live app uses the admin-only `reports` collection
/// ([FirestoreReportStore]).
class ReportStore {
  ReportStore(this._prefs);

  static const _key = 'reported_restaurants';
  static const maxReports = 1000;

  final SharedPreferences _prefs;

  /// Reports from everyone, for the admin. Empty in the preview.
  List<ShopReport> get inbox => const [];

  /// Fires when reports arrive from somewhere else (the live server).
  Stream<void> get changes => const Stream.empty();

  Set<String> get reportedIds => {
    for (final entry in _prefs.getStringList(_key) ?? const <String>[]) entry.split(':').first,
  };

  Future<void> clear() => _prefs.remove(_key);

  /// Returns false if this phone already reported the shop.
  Future<bool> report(String restaurantId, ReportReason reason) async {
    if (reportedIds.contains(restaurantId)) return false;
    final entries = [...?_prefs.getStringList(_key), '$restaurantId:${reason.name}'];
    final limited = entries.length > maxReports
        ? entries.sublist(entries.length - maxReports)
        : entries;
    await _prefs.setStringList(_key, limited);
    return true;
  }
}
