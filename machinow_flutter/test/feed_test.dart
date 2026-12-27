import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/app.dart';
import 'package:machinow/src/data/photo_store.dart';
import 'package:machinow/src/domain/restaurant.dart';
import 'package:machinow/src/domain/shop_post.dart';
import 'package:machinow/src/features/feed/feed_view.dart';
import 'package:machinow/src/features/feed/story_viewer.dart';
import 'package:machinow/src/widgets/shop_avatar.dart';
import 'package:machinow/src/state/app_state.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

Restaurant myShop() => const Restaurant(
  id: 'mine',
  name: 'My Momo',
  area: 'Ebisu',
  latitude: 35.65,
  longitude: 139.71,
  seats: 12,
  phone: '03-1111-2222',
);

void main() {
  group('post text', () {
    test('needs words, stays short and has no links', () {
      expect(checkPostText('  '), PostProblem.empty);
      expect(checkPostText('a' * 141), PostProblem.tooLong);
      expect(checkPostText('Deal at https://evil.example'), PostProblem.hasLink);
      expect(checkPostText('See bit.ly/abc'), PostProblem.hasLink);
      expect(checkPostText('Momo set ¥900 today 🥟'), isNull);
    });

    test('bad stored posts are dropped, unknown kinds become news', () {
      expect(ShopPost.fromJson({'id': 'x'}), isNull);
      expect(ShopPost.fromJson('nope'), isNull);
      final post = ShopPost.fromJson({
        'id': 'p',
        'restaurantId': 'r',
        'kind': 'weird',
        'text': 'Hello',
        'createdAt': testNow.toIso8601String(),
        'likes': -4,
      });
      expect([post!.kind, post.likes], [PostKind.news, 0]);
      expect(ShopPost.fromJson({...post.toJson(), 'text': 'go to www.x.com'}), isNull);
    });

    test('posts last 24 hours', () {
      final post = ShopPost(
        id: 'p',
        restaurantId: 'r',
        kind: PostKind.special,
        text: 'Hi',
        createdAt: testNow,
      );
      expect(post.isLiveAt(testNow.add(const Duration(hours: 23))), isTrue);
      expect(post.isLiveAt(testNow.add(const Duration(hours: 24))), isFalse);
      expect(post.isLiveAt(testNow.subtract(const Duration(hours: 1))), isFalse);
    });
  });

  group('feed', () {
    late AppState state;
    setUp(() async => state = await makeState());
    tearDown(() => state.dispose());

    test('shows sample posts and seats-free cards from approved shops, nearest first', () {
      final feed = state.feed();
      expect(feed, isNotEmpty);
      expect(feed.every((e) => e.restaurant.isApproved), isTrue);
      expect(feed.any((e) => e.post == null), isTrue, reason: 'automatic seats-free card');
      final distances = [for (final e in feed) state.distanceTo(e.restaurant)];
      expect(distances, orderedEquals([...distances]..sort()));
    });

    test('saved shops come first', () async {
      final far = state.feed().last.restaurant;
      await state.setSaved(far.id, on: true);
      final feed = state.feed();
      expect(feed.first.restaurant.id, far.id);
      expect(feed.first.fromSaved, isTrue);
    });

    test('expired and future posts are hidden', () async {
      state.dispose();
      final old = ShopPost(
        id: 'old',
        restaurantId: 'sample-1',
        kind: PostKind.news,
        text: 'Yesterday',
        createdAt: testNow.subtract(const Duration(hours: 25)),
      );
      state = await makeState(
        prefs: {
          'shop_posts_v1': jsonEncode([old.toJson()]),
        },
      );
      expect(state.feed().where((e) => e.post != null), isEmpty);
    });

    test('likes count once and are wiped with Delete my data', () async {
      final post = state.feed().firstWhere((e) => e.post != null).post!;
      final before = state.likeCount(post);
      await state.toggleLike(post.id);
      expect(state.likeCount(post), before + 1);
      await state.deleteCustomerData();
      expect(state.isLiked(post.id), isFalse);
    });

    test('owners post, up to three at a time, seen only once approved', () async {
      await state.saveMyRestaurant(myShop());
      await pumpEventQueue();
      expect(await state.addMyPost(PostKind.special, 'see www.x.com'), PostProblem.hasLink);
      expect(await state.addMyPost(PostKind.special, 'No photo'), PostProblem.noPhoto);
      expect(
        await state.addMyPost(PostKind.special, 'Huge', photo: Uint8List(PhotoStore.maxBytes + 1)),
        PostProblem.photoTooBig,
      );
      expect(state.myLivePosts, isEmpty);
      expect(await state.addMyPost(PostKind.special, 'Momo ¥500', photo: Uint8List(10)), isNull);
      expect(state.myLivePosts.single.hasPhoto, isTrue);
      expect(state.feed().where((e) => e.restaurant.id == 'mine'), isEmpty);

      await state.approveShop('mine');
      await pumpEventQueue();
      final mine = state.feed().where((e) => e.post?.restaurantId == 'mine');
      expect(mine.single.post!.text, 'Momo ¥500');
      expect(state.postPhoto(mine.single.post!), isNotNull);

      expect(await state.addMyPost(PostKind.offer, 'Two', photo: Uint8List(10)), isNull);
      expect(await state.addMyPost(PostKind.offer, 'Three', photo: Uint8List(10)), isNull);
      expect(
        await state.addMyPost(PostKind.offer, 'Four', photo: Uint8List(10)),
        PostProblem.tooMany,
      );

      await state.deleteMyPost(state.myLivePosts.last.id);
      expect(state.myLivePosts, hasLength(2));
      expect(state.postPhoto(mine.single.post!), isNull);
    });

    test("today's posts: only from visible shops, in story order", () {
      expect(state.todaysPostsOf('sample-1'), hasLength(1));
      expect(state.todaysPostsOf('sample-9'), isEmpty, reason: 'pending shop');
      expect(state.todaysPostsOf('nope'), isEmpty);
      final shops = state.shopsWithPostsToday().map((r) => r.id);
      expect(shops, containsAll(['sample-1', 'sample-2']));
      expect(shops, isNot(contains('sample-3')));
    });

    test('customers without a shop cannot post', () async {
      expect(await state.addMyPost(PostKind.news, 'Hi'), PostProblem.noShop);
    });
  });

  testWidgets('the Today tab shows posts and double-tap likes one', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = (await tester.runAsync(() => makeState(prefs: {'role': 'customer'})))!;
    await tester.pumpWidget(MachiNowApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(find.byType(FeedView), findsOneWidget);
    expect(find.text("Today's posts"), findsOneWidget);

    final caption = find.textContaining('jhol momo', findRichText: true);
    await tester.scrollUntilVisible(caption, 300, scrollable: find.byType(Scrollable).first);
    final card = find.ancestor(of: caption, matching: find.byType(FeedCard));
    final post = tester.widget<FeedCard>(card).entry.post!;
    final picture = find.descendant(of: card, matching: find.byType(AspectRatio));
    await tester.ensureVisible(picture);
    await tester.pumpAndSettle();
    await tester.tap(picture);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(picture);
    await tester.pumpAndSettle();
    expect(state.isLiked(post.id), isTrue);

    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });

  testWidgets('a story ring on Today opens the shop\'s posts full screen', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final state = (await tester.runAsync(() => makeState(prefs: {'role': 'customer'})))!;
    await tester.pumpWidget(MachiNowApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    final rings = find.byWidgetPredicate((w) => w is ShopAvatar && w.ring);
    expect(rings, findsWidgets);
    await tester.tap(rings.first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(StoryViewer), findsOneWidget);
    expect(find.text('See restaurant'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(StoryViewer), findsNothing);

    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });
}
