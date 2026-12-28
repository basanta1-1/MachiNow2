import 'package:cloud_firestore/cloud_firestore.dart';

/// Deletes what belongs to a shop besides the shop itself: posts, cover and
/// post photos, and the daily counts.
///
/// Photos are up to half a megabyte each and a query always reads them whole,
/// so they go a few at a time.
///
/// Goes on when one kind can't be deleted, and throws at the end.
Future<void> deleteShopLeftovers(FirebaseFirestore db, String shopId) async {
  Exception? problem;
  for (final (query, page) in [
    (db.collection('posts').where('restaurantId', isEqualTo: shopId), 200),
    (db.collection('photos').where('owner', isEqualTo: shopId), 10),
    (db.collection('insights').doc(shopId).collection('days') as Query<Map<String, dynamic>>, 200),
  ]) {
    try {
      await _deleteAll(db, query, page);
    } on Exception catch (e) {
      problem ??= e;
    }
  }
  if (problem != null) throw problem;
}

Future<void> _deleteAll(FirebaseFirestore db, Query<Map<String, dynamic>> query, int page) async {
  while (true) {
    final found = await query.limit(page).get(const GetOptions(source: Source.server));
    if (found.docs.isEmpty) return;
    final batch = db.batch();
    for (final doc in found.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
    if (found.docs.length < page) return;
  }
}
