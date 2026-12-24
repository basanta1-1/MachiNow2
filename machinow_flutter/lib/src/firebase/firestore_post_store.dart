import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../data/post_store.dart';
import '../domain/shop_post.dart';

/// Feed posts shared through Firestore. Likes and "seen" stay on the phone.
///
/// The rules only let anyone read posts younger than 24 hours, so the query
/// asks for exactly that (a minute less, to allow for a slow phone clock).
class FirestorePostStore extends PostStore {
  FirestorePostStore(super.prefs, this._db, {required Future<void> ready, super.clock})
    : _now = clock ?? DateTime.now {
    ready.then((_) {
      if (!_changes.isClosed) _listen();
    });
  }

  static const collection = 'posts';

  final FirebaseFirestore _db;
  final DateTime Function() _now;
  final _changes = StreamController<void>.broadcast();
  StreamSubscription<Object?>? _subscription;
  List<ShopPost> _live = const [];

  @override
  Stream<void> get changes => _changes.stream;

  Query<Map<String, dynamic>> get _recent {
    final since = _now().subtract(ShopPost.lifetime - const Duration(minutes: 1));
    return _db.collection(collection).where('createdAt', isGreaterThan: Timestamp.fromDate(since));
  }

  void _listen() {
    _subscription = _recent.snapshots().listen(
      _onSnapshot,
      onError: (Object e) => debugPrint('Posts could not be read: $e'),
    );
  }

  @override
  Future<void> refresh() async {
    _onSnapshot(
      await _recent
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 10)),
    );
  }

  @override
  List<ShopPost> get all => _live;

  void _onSnapshot(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final posts = <ShopPost>[];
    for (final doc in snapshot.docs) {
      final data = doc.data();
      final created = data['createdAt'];
      final post = ShopPost.fromJson({
        'id': doc.id,
        'restaurantId': data['restaurantId'],
        'kind': data['kind'],
        'text': data['text'],
        // A post just written here has no server time yet.
        'createdAt': (created is Timestamp ? created.toDate() : _now()).toIso8601String(),
        'hasPhoto': data['hasPhoto'] == true,
      });
      if (post != null) posts.add(post);
    }
    posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _live = List.unmodifiable(posts);
    _changes.add(null);
  }

  @override
  Future<void> add(ShopPost post) => _db.collection(collection).doc(post.id).set({
    'restaurantId': post.restaurantId,
    'kind': post.kind.name,
    'text': post.text,
    'createdAt': FieldValue.serverTimestamp(),
    'hasPhoto': post.hasPhoto,
  });

  @override
  Future<void> remove(String postId) => _db.collection(collection).doc(postId).delete();

  /// The live app has no sample posts.
  @override
  Future<void> restoreSamples({String? keepRestaurantId}) async {}

  void dispose() {
    _subscription?.cancel();
    _changes.close();
  }
}
