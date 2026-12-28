import '../domain/shop_post.dart';

/// Made-up posts for the sample restaurants, so the Feed has something to
/// show in the preview. Dated relative to [now] so they're always fresh.
List<ShopPost> samplePosts(DateTime now) {
  ShopPost post(String id, String shop, PostKind kind, String text, int minutesAgo) => ShopPost(
    id: 'sample-post-$id',
    restaurantId: shop,
    kind: kind,
    text: text,
    createdAt: now.subtract(Duration(minutes: minutesAgo)),
  );
  return [
    post(
      '1',
      'sample-1',
      PostKind.special,
      'Butter chicken + cheese naan set ¥1,100 today only.',
      12,
    ),
    post(
      '2',
      'sample-2',
      PostKind.newDish,
      'Jhol momo: spicy tomato soup momo. First 20 plates get a free lassi.',
      40,
    ),
    post(
      '3',
      'sample-6',
      PostKind.offer,
      'Student lunch: show your student ID, dal bhat set ¥800 until 15:00.',
      95,
    ),
    post(
      '4',
      'sample-7',
      PostKind.special,
      'Hyderabadi mutton biryani is back this weekend. Halal, as always.',
      180,
    ),
    post(
      '5',
      'sample-4',
      PostKind.news,
      'Open late tonight until 23:30. Momo and curry, come hungry!',
      300,
    ),
  ];
}
