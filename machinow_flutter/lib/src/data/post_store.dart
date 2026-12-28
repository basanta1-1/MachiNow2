import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/shop_post.dart';
import 'sample_posts.dart';

/// Feed posts and which ones this phone liked.
///
/// Kept on this phone in the offline preview. The live app uses
/// [FirestorePostStore].
class PostStore {
  PostStore(this._prefs, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const _key = 'shop_posts_v1';
  static const _likedKey = 'liked_posts';
  static const _seenKey = 'seen_posts';
  static const maxSeen = 500;

  final SharedPreferences _prefs;
  final DateTime Function() _clock;
  List<ShopPost>? _cache;

  /// Fires when posts change from somewhere else (the live server).
  Stream<void> get changes => const Stream.empty();

  /// Reads the posts again. Nothing to do when they live on this phone.
  Future<void> refresh() async {}

  /// Every stored post, newest first. Sample posts are added on first use.
  List<ShopPost> get all {
    final cached = _cache;
    if (cached != null) return cached;
    final raw = _prefs.getString(_key);
    if (raw == null) return _cache = samplePosts(_clock());
    try {
      final decoded = jsonDecode(raw);
      final posts = decoded is List
          ? decoded.map(ShopPost.fromJson).whereType<ShopPost>().toList()
          : <ShopPost>[];
      return _cache = _sorted(posts);
    } on FormatException {
      return _cache = const [];
    }
  }

  /// A shop's own posts that nobody can see any more.
  Future<List<ShopPost>> expiredOf(String restaurantId) async => [
    for (final p in all)
      if (p.restaurantId == restaurantId && !p.isLiveAt(_clock())) p,
  ];

  Future<void> add(ShopPost post) => _save([post, ...all]);

  Future<void> remove(String postId) => _save(all.where((p) => p.id != postId).toList());

  Future<void> restoreSamples({String? keepRestaurantId}) async {
    final own = all.where((p) => p.restaurantId == keepRestaurantId);
    await _save([...samplePosts(_clock()), ...own]);
  }

  /// Likes were removed; this clears what older versions kept on the phone.
  Future<void> clearLikes() async {
    await _prefs.remove(_likedKey);
    await _prefs.remove(_seenKey);
  }

  /// Posts watched in the story viewer, so watched stories move to the end.
  Set<String> get seenIds => {...?_prefs.getStringList(_seenKey)};

  Future<void> markSeen(String postId) async {
    final ids = _prefs.getStringList(_seenKey) ?? const <String>[];
    if (ids.contains(postId)) return;
    final next = [...ids, postId];
    await _prefs.setStringList(
      _seenKey,
      next.length > maxSeen ? next.sublist(next.length - maxSeen) : next,
    );
  }

  /// Drops expired posts as it saves, so storage never grows without limit.
  Future<void> _save(List<ShopPost> posts) async {
    final now = _clock();
    final live = _sorted(posts.where((p) => p.isLiveAt(now)).toList());
    _cache = live;
    await _prefs.setString(_key, jsonEncode([for (final p in live) p.toJson()]));
  }

  static List<ShopPost> _sorted(List<ShopPost> posts) =>
      posts..sort((a, b) => b.createdAt.compareTo(a.createdAt));
}
