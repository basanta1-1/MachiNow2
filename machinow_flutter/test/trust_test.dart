import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/app.dart';
import 'package:machinow/src/data/local_restaurant_repository.dart';
import 'package:machinow/src/data/restaurant_repository.dart';
import 'package:machinow/src/domain/place_filters.dart';
import 'package:machinow/src/domain/restaurant.dart';
import 'package:machinow/src/firebase/firestore_restaurant_repository.dart';
import 'package:machinow/src/state/app_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// A moment in Tokyo, whatever the computer's own time zone is.
DateTime tokyo(int day, int hour, [int minute = 0]) =>
    DateTime.utc(2026, 12, day, hour, minute).subtract(const Duration(hours: 9)).toLocal();

const lunchAndDinner = [11 * 60, 15 * 60, 17 * 60, 22 * 60];

Restaurant shop({
  List<int> openHours = const [],
  List<int> closedDays = const [],
  DateTime? updatedAt,
  bool isOpen = true,
  ReviewStatus review = ReviewStatus.approved,
}) => Restaurant(
  id: 'mine',
  name: 'My Momo',
  area: 'Ebisu',
  cuisines: const ['Momo'],
  latitude: 35.65,
  longitude: 139.71,
  seats: 12,
  isOpen: isOpen,
  openHours: openHours,
  closedDays: closedDays,
  updatedAt: updatedAt,
  review: review,
);

/// The on-device storage, with a switch that makes every save fail, and a way
/// to change a shop from "another phone".
class TestRepository implements RestaurantRepository {
  TestRepository(this._inner);

  static Future<TestRepository> create(Restaurant mine) async {
    SharedPreferences.setMockInitialValues({});
    final inner = LocalRestaurantRepository(
      await SharedPreferences.getInstance(),
      clock: () => testNow,
    );
    await inner.upsert(mine);
    return TestRepository(inner);
  }

  final LocalRestaurantRepository _inner;
  bool failing = false;

  /// While set, saves wait for it, as they do without a connection.
  Completer<void>? connection;

  Future<void> _guard(Future<void> Function() save) async {
    await connection?.future;
    if (failing) throw Exception('refused');
    await save();
  }

  @override
  Stream<List<Restaurant>> watchAll() => _inner.watchAll();
  @override
  Future<void> upsert(Restaurant r) => _guard(() => _inner.upsert(r));
  @override
  Future<void> update(Restaurant before, Restaurant after, {Set<String> always = const {}}) =>
      _guard(() => _inner.update(before, after, always: always));
  @override
  Future<void> confirm(Restaurant seen, DateTime at) => _guard(() => _inner.confirm(seen, at));
  @override
  Future<Restaurant?> latest(String id) => _inner.latest(id);
  @override
  Future<void> approve(Restaurant seen) => _guard(() => _inner.approve(seen));
  @override
  Future<void> remove(String id) => _inner.remove(id);
  @override
  Future<void> restoreSamples({String? keepId}) => _inner.restoreSamples(keepId: keepId);
  @override
  void dispose() => _inner.dispose();
}

/// A phone that has not heard the latest: it shows [_seen], but saves to the
/// real storage.
class StaleRepository extends TestRepository {
  StaleRepository(TestRepository real, this._seen) : super(real._inner);

  final Restaurant _seen;

  @override
  Stream<List<Restaurant>> watchAll() => Stream.value([_seen]);
}

Future<(AppState, TestRepository)> ownerOf(Restaurant mine) async {
  final repository = await TestRepository.create(mine);
  final state = await makeState(
    prefs: {'role': 'owner', 'account_provider': 'Google', 'my_restaurant_id': 'mine'},
    repository: repository,
  );
  await pumpEventQueue();
  return (state, repository);
}

void main() {
  group('opening hours', () {
    LiveStatus at(DateTime now, {List<int> hours = lunchAndDinner, List<int> closed = const []}) =>
        shop(openHours: hours, closedDays: closed, updatedAt: now).statusAt(now);

    test('a shop outside its opening hours is closed, however fresh its status', () {
      expect(at(tokyo(10, 10, 59)), LiveStatus.closed);
      expect(at(tokyo(10, 11)), LiveStatus.seatsFree);
      expect(at(tokyo(10, 14, 59)), LiveStatus.seatsFree);
      expect(at(tokyo(10, 15)), LiveStatus.closed);
      expect(at(tokyo(10, 17)), LiveStatus.seatsFree);
      expect(at(tokyo(10, 22)), LiveStatus.closed);
    });

    test('closed days are closed, also for a shop that gave no hours', () {
      // 14 December 2026 is a Monday.
      expect(at(tokyo(14, 12), closed: [DateTime.monday]), LiveStatus.closed);
      expect(at(tokyo(15, 12), closed: [DateTime.monday]), LiveStatus.seatsFree);
      expect(at(tokyo(14, 12), hours: [], closed: [DateTime.monday]), LiveStatus.closed);
    });

    test('hours past midnight belong to the evening they started', () {
      const late = [17 * 60, 25 * 60 + 30];
      expect(at(tokyo(15, 1), hours: late), LiveStatus.seatsFree);
      expect(at(tokyo(15, 1, 30), hours: late), LiveStatus.closed);
      // Monday is closed: 1:00 on Tuesday is still Monday night...
      expect(at(tokyo(15, 1), hours: late, closed: [DateTime.monday]), LiveStatus.closed);
      // ...and 1:00 on Monday is still Sunday night.
      expect(at(tokyo(14, 1), hours: late, closed: [DateTime.monday]), LiveStatus.seatsFree);
    });

    test('a shop without hours follows its owner only', () {
      expect(at(tokyo(10, 4), hours: []), LiveStatus.seatsFree);
    });

    test('says when it opens next', () {
      final r = shop(openHours: lunchAndDinner, closedDays: [DateTime.monday]);
      expect(r.nextOpening(tokyo(10, 9)), (minutes: 11 * 60, daysAhead: 0));
      expect(r.nextOpening(tokyo(10, 16)), (minutes: 17 * 60, daysAhead: 0));
      // Sunday 23:00: Monday is closed, so Tuesday.
      expect(r.nextOpening(tokyo(13, 23)), (minutes: 11 * 60, daysAhead: 2));
      expect(shop().nextOpening(tokyo(10, 9)), isNull);
      expect(
        shop(
          openHours: lunchAndDinner,
          closedDays: [1, 2, 3, 4, 5, 6, 7],
        ).nextOpening(tokyo(10, 9)),
        isNull,
      );
    });

    test('a closed shop is not under "Seats free"', () {
      final r = shop(openHours: lunchAndDinner, updatedAt: tokyo(10, 16));
      expect(PlaceFilter.seatsFree.matches(r, now: tokyo(10, 16), savedIds: const {}), isFalse);
    });
  });

  group('saving only what changed', () {
    test('Undo puts back the tap, not the review', () async {
      final (state, repository) = await ownerOf(shop(review: ReviewStatus.pending));
      await state.updateMyRestaurant((r) => r.withLevel(QuickLevel.full));
      await pumpEventQueue();
      // The team approves the shop, and another phone changes the menu.
      final now = state.myRestaurant!;
      await repository.update(
        now,
        now.copyWith(review: ReviewStatus.approved, isVerified: true, menu: 'Momo ¥800'),
      );
      await pumpEventQueue();

      await state.undo();
      await pumpEventQueue();
      final r = state.myRestaurant!;
      expect(r.level, QuickLevel.seatsFree);
      expect(r.review, ReviewStatus.approved);
      expect(r.menu, 'Momo ¥800');
    });

    test('an edit form opened before a change keeps the newer status and review', () async {
      final (state, repository) = await ownerOf(shop(review: ReviewStatus.pending));
      final formOpenedWith = state.myRestaurant!;
      await repository.update(
        formOpenedWith,
        formOpenedWith.copyWith(
          level: QuickLevel.full,
          review: ReviewStatus.approved,
          updatedAt: testNow,
        ),
      );
      await pumpEventQueue();
      await state.saveMyRestaurant(
        formOpenedWith.copyWith(menu: 'Thali ¥900'),
        openedWith: formOpenedWith,
      );
      await pumpEventQueue();
      final r = state.myRestaurant!;
      expect(r.menu, 'Thali ¥900');
      expect(r.level, QuickLevel.full);
      expect(r.review, ReviewStatus.approved);
    });

    test('an edit form keeps answers another phone changed meanwhile', () async {
      final (state, repository) = await ownerOf(shop());
      final formOpenedWith = state.myRestaurant!;
      await repository.update(formOpenedWith, formOpenedWith.copyWith(menu: 'New menu'));
      await pumpEventQueue();
      await state.saveMyRestaurant(formOpenedWith.copyWith(seats: 20), openedWith: formOpenedWith);
      await pumpEventQueue();
      expect([state.myRestaurant!.seats, state.myRestaurant!.menu], [20, 'New menu']);
    });

    test('a tap on a phone with an old copy still decides what customers see', () async {
      final repository = await TestRepository.create(shop());
      // This phone still believes "Full"; the storage says seats are free.
      final stale = shop().withLevel(QuickLevel.full);
      final state = await makeState(
        prefs: {'my_restaurant_id': 'mine'},
        repository: StaleRepository(repository, stale),
      );
      await pumpEventQueue();
      await state.updateMyRestaurant((r) => r.copyWith(level: QuickLevel.full));
      final saved = (await repository.watchAll().first).firstWhere((r) => r.id == 'mine');
      expect(saved.level, QuickLevel.full);
    });

    test('changed details always ask for a new check, also when one is pending', () async {
      final repository = await TestRepository.create(shop());
      final state = await makeState(
        prefs: {'my_restaurant_id': 'mine'},
        repository: StaleRepository(repository, shop(review: ReviewStatus.pending)),
      );
      await pumpEventQueue();
      final mine = state.myRestaurant!;
      await state.saveMyRestaurant(mine.copyWith(name: 'New name'), openedWith: mine);
      final saved = (await repository.watchAll().first).firstWhere((r) => r.id == 'mine');
      expect([saved.name, saved.review], ['New name', ReviewStatus.pending]);
    });

    test('the admin cannot approve details that changed after they looked', () async {
      final seen = shop(review: ReviewStatus.pending);
      final repository = await TestRepository.create(seen.copyWith(name: 'Changed name'));
      final state = await makeState(repository: StaleRepository(repository, seen));
      await pumpEventQueue();
      await expectLater(state.approveShop('mine'), throwsA(isA<ShopChangedException>()));
      final saved = (await repository.watchAll().first).firstWhere((r) => r.id == 'mine');
      expect(saved.review, ReviewStatus.pending);
    });

    test('a status tap sends the status and its time, nothing else', () {
      final before = shop(updatedAt: tokyo(10, 12));
      final after = before.withLevel(QuickLevel.full).touched(tokyo(10, 13));
      expect(changedFields(before, after), {
        'level': 'full',
        'updatedAt': tokyo(10, 13).millisecondsSinceEpoch,
      });
    });

    test('an approval sends the review only', () {
      final before = shop(review: ReviewStatus.pending);
      final after = before.copyWith(review: ReviewStatus.approved, isVerified: true);
      expect(changedFields(before, after), {'review': 'approved', 'isVerified': true});
    });

    test('a field the owner empties is marked for removal', () {
      final before = shop().copyWith(menu: 'Momo ¥800');
      expect(changedFields(before, before.copyWith(menu: '')), {'menu': null});
    });

    test('a private phone number never reaches the public fields', () {
      final before = shop().copyWith(phone: '03-1111-1111');
      expect(changedFields(before, before.copyWith(phone: '03-2222-2222')), isEmpty);
      expect(changedFields(before, before.copyWith(showPhone: true)), {
        'showPhone': true,
        'phone': '03-1111-1111',
      });
    });
  });

  group('failed saves', () {
    test('a failed tap leaves nothing to undo', () async {
      final (state, repository) = await ownerOf(shop());
      repository.failing = true;
      await expectLater(
        state.updateMyRestaurant((r) => r.withLevel(QuickLevel.full)),
        throwsException,
      );
      expect(state.canUndo, isFalse);
    });

    test('a failed Undo can be tried again', () async {
      final (state, repository) = await ownerOf(shop());
      await state.updateMyRestaurant((r) => r.withLevel(QuickLevel.full));
      await pumpEventQueue();
      repository.failing = true;
      await expectLater(state.undo(), throwsException);
      repository.failing = false;
      expect(state.canUndo, isTrue);
      await state.undo();
      await pumpEventQueue();
      expect(state.myRestaurant!.level, QuickLevel.seatsFree);
    });

    Future<TestRepository> pumpOwner(WidgetTester tester, Restaurant mine) async {
      tester.view.physicalSize = const Size(390, 3000) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final (state, repository) = (await tester.runAsync(() => ownerOf(mine)))!;
      await tester.pumpWidget(MachiNowApp(state: state));
      await tester.pumpAndSettle();
      return repository;
    }

    testWidgets('the owner is told when a tap was not saved', (tester) async {
      final repository = await pumpOwner(tester, shop(updatedAt: testNow));
      repository.failing = true;
      await tester.tap(find.text('Full'));
      await tester.pumpAndSettle();
      expect(find.text("Not saved. Customers still see your last status. Try again."), findsOne);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the owner is told when a tap is still waiting, and if it then fails', (
      tester,
    ) async {
      final repository = await pumpOwner(tester, shop(updatedAt: testNow));
      repository
        ..connection = Completer()
        ..failing = true;
      await tester.tap(find.text('Full'));
      await tester.pump(const Duration(seconds: 7));
      expect(find.textContaining('No answer from the server'), findsNothing);
      await tester.pump(const Duration(seconds: 2));
      expect(find.textContaining('No answer from the server'), findsOne);
      repository.connection!.complete();
      await tester.pumpAndSettle();
      expect(find.textContaining('Not saved.'), findsOne);
    });

    testWidgets('the owner is told when customers see Closed because of the hours', (tester) async {
      await pumpOwner(tester, shop(openHours: const [11 * 60, 15 * 60], updatedAt: testNow));
      expect(find.textContaining('outside the opening hours'), findsOne);
    });

    testWidgets('the admin is told when an approval was not saved', (tester) async {
      tester.view.physicalSize = const Size(390, 3000) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final (state, repository) = (await tester.runAsync(
        () => ownerOf(shop(review: ReviewStatus.pending)),
      ))!;
      repository.failing = true;
      await tester.pumpWidget(MachiNowApp(state: state));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Review new shops'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Approve').first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.textContaining('approved'), findsNothing);
      expect(find.textContaining("Couldn't"), findsOne);
    });
  });
}
