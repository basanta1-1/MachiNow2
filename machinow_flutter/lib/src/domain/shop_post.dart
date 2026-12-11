import 'restaurant.dart';

/// What a shop's post is about. Shown as a small label on the post.
enum PostKind { special, offer, newDish, news }

/// Why a post can't be published.
enum PostProblem { empty, tooLong, hasLink, tooMany, noShop, notApproved, notSent }

/// A short update a restaurant posts to the Feed, like today's special.
///
/// Posts disappear after [lifetime], like stories, so the Feed is always
/// about today. Only the shop's own owner can post (Firestore rules at
/// launch); customers can like, share and report, but not post.
class ShopPost {
  const ShopPost({
    required this.id,
    required this.restaurantId,
    required this.kind,
    required this.text,
    required this.createdAt,
    this.likes = 0,
    this.hasPhoto = false,
  });

  static const maxLength = 140;
  static const lifetime = Duration(hours: 24);

  /// Posts one shop can make per [lifetime]: keeps the Feed from being flooded.
  static const maxLivePerShop = 3;

  final String id;
  final String restaurantId;
  final PostKind kind;
  final String text;
  final DateTime createdAt;

  /// Likes from other people (from the server at launch).
  final int likes;
  final bool hasPhoto;

  /// Shown until 24 hours after posting. A post dated in the future (a phone
  /// with a wrong clock) is not shown either.
  bool isLiveAt(DateTime now) {
    final age = now.difference(createdAt);
    return age < lifetime && age > const Duration(minutes: -5);
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'restaurantId': restaurantId,
    'kind': kind.name,
    'text': text,
    'createdAt': createdAt.toIso8601String(),
    'likes': likes,
    'hasPhoto': hasPhoto,
  };

  /// Null for anything malformed, so one bad entry never breaks the Feed.
  static ShopPost? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final restaurantId = json['restaurantId'];
    final text = json['text'];
    final createdAt = DateTime.tryParse('${json['createdAt']}');
    if (id is! String || restaurantId is! String || text is! String || createdAt == null) {
      return null;
    }
    if (checkPostText(text) != null) return null;
    final likes = json['likes'];
    return ShopPost(
      id: id,
      restaurantId: restaurantId,
      kind: PostKind.values.asNameMap()[json['kind']] ?? PostKind.news,
      text: text.trim(),
      createdAt: createdAt,
      likes: likes is int && likes > 0 ? likes : 0,
      hasPhoto: json['hasPhoto'] == true,
    );
  }
}

/// Null when [text] can be posted. Links are not allowed, so a post can't
/// send customers to a phishing page.
PostProblem? checkPostText(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return PostProblem.empty;
  if (trimmed.runes.length > ShopPost.maxLength) return PostProblem.tooLong;
  if (containsLink(trimmed)) return PostProblem.hasLink;
  return null;
}
