import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/app.dart';
import 'package:machinow/src/data/local_restaurant_repository.dart';
import 'package:machinow/src/domain/cuisines.dart';
import 'package:machinow/src/domain/restaurant.dart';
import 'package:machinow/src/features/customer/customer_view.dart';
import 'package:machinow/src/features/customer/dish_picker.dart';
import 'package:machinow/src/features/customer/best_place_card.dart';
import 'package:machinow/src/features/customer/restaurant_row.dart';
import 'package:machinow/src/features/home/home_shell.dart';
import 'package:machinow/src/services/location_service.dart';
import 'package:machinow/src/state/app_state.dart';
import 'package:machinow/src/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

Restaurant shop(
  String id, {
  Duration age = const Duration(minutes: 2),
  bool counts = false,
  int taken = 0,
  QuickLevel level = QuickLevel.seatsFree,
  int wait = 0,
  bool open = true,
  bool joined = true,
  List<int> hours = const [],
}) => Restaurant(
  id: id,
  name: 'Shop $id',
  area: 'Shibuya',
  cuisines: const ['Momo'],
  latitude: shibuyaStation.latitude,
  longitude: shibuyaStation.longitude,
  seats: 10,
  countsSeats: counts,
  seatsTaken: taken,
  level: level,
  waitMinutes: wait,
  isOpen: open,
  hasJoined: joined,
  openHours: hours,
  updatedAt: joined ? testNow.subtract(age) : null,
);

/// The home screen with only [shops] on it.
Future<AppState> pumpHome(
  WidgetTester tester,
  List<Restaurant> shops, {
  Size size = const Size(390, 2000),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final state = (await tester.runAsync(() async {
    SharedPreferences.setMockInitialValues({});
    final repository = LocalRestaurantRepository(
      await SharedPreferences.getInstance(),
      clock: () => testNow,
    );
    for (final r in await repository.watchAll().first) {
      await repository.remove(r.id);
    }
    for (final r in shops) {
      await repository.upsert(r);
    }
    return makeState(prefs: {'role': 'customer'}, repository: repository);
  }))!;
  addTearDown(state.dispose);
  await tester.pumpWidget(MachiNowApp(state: state));
  await tester.pumpAndSettle();
  return state;
}

Finder inRow(String id, String text) => find.descendant(
  of: find.ancestor(
    of: find.textContaining('Shop $id', findRichText: true),
    matching: find.byWidgetPredicate((w) => w is RestaurantRow || w is BestPlaceCard),
  ),
  matching: find.text(text),
);

void main() {
  testWidgets('the nearest place with confirmed free seats is shown big, once', (tester) async {
    await pumpHome(tester, [
      shop('a', level: QuickLevel.full),
      shop('b', age: const Duration(minutes: 45)),
      shop('c'),
    ]);
    final card = find.byType(BestPlaceCard);
    Finder on(String text) => find.descendant(of: card, matching: find.text(text));
    expect(on('Seats free'), findsOne);
    expect(on('Directions'), findsOne);
    expect(on('Shop c'), findsOne);
    expect(on('Confirmed 2 min ago'), findsOne);
    expect(find.text('Shop c'), findsOne);
    expect(find.byType(RestaurantRow), findsNWidgets(2));

    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(find.text('Directions'), findsOne);
  });

  testWidgets('no big card when free seats are only a guess, or while searching', (tester) async {
    await pumpHome(tester, [shop('a', age: const Duration(minutes: 45)), shop('b', open: false)]);
    expect(find.byType(BestPlaceCard), findsNothing);

    await pumpHome(tester, [shop('a')]);
    expect(find.byType(BestPlaceCard), findsOne);
    await tester.enterText(find.byType(TextField), 'momo');
    await tester.pumpAndSettle();
    expect(find.byType(BestPlaceCard), findsNothing);
    expect(inRow('a', 'Seats free'), findsOne);
  });

  testWidgets('tapping a dish shows only places that serve it', (tester) async {
    await pumpHome(tester, [
      shop('a', level: QuickLevel.full),
      shop('b', level: QuickLevel.full).copyWith(cuisines: ['Biryani']),
    ]);
    final biryani = find.descendant(of: find.byType(DishPicker), matching: find.text('Biryani'));
    await tester.tap(biryani);
    await tester.pumpAndSettle();
    expect(find.byType(RestaurantRow), findsOne);
    expect(find.text('Shop b'), findsOne);
    await tester.tap(biryani);
    await tester.pumpAndSettle();
    expect(find.byType(RestaurantRow), findsNWidgets(2));
  });

  test('the drawing follows the special dish, then the most telling tag', () {
    expect(dishPicture(['Indian', 'Curry'], specialDish: 'Cheese naan'), 'naan');
    expect(dishPicture(['Indian'], specialDish: 'チキンモモ'), 'momo');
    expect(dishPicture(['Indian', 'Curry', 'Tandoori']), 'tandoori');
    expect(dishPicture(['Nepali', 'Dal bhat']), 'thali');
    expect(dishPicture(['Nepali']), 'thali');
    expect(dishPicture([]), 'thali');
  });

  testWidgets('each row answers: seats, how sure, when it opens', (tester) async {
    await pumpHome(tester, [
      shop('a'),
      shop('b', counts: true, taken: 4),
      shop('c', level: QuickLevel.full, wait: 20),
      shop('d', age: const Duration(minutes: 45)),
      shop('e', age: const Duration(hours: 4)),
      shop('f', open: false),
      // It is 21:30 in Tokyo.
      shop('g', hours: const [11 * 60, 15 * 60]),
      shop('h', joined: false),
    ]);
    expect(inRow('a', 'Seats free'), findsOne);
    expect(inRow('a', 'Confirmed 2 min ago'), findsOne);
    expect(inRow('b', '6 seats free'), findsOne);
    expect(inRow('c', 'About 20 min wait'), findsOne);
    expect(inRow('d', '45 min ago, may have changed'), findsOne);
    expect(inRow('e', 'Seats not confirmed'), findsOne);
    expect(inRow('e', 'Last update 4 h ago'), findsOne);
    expect(inRow('f', 'Closed'), findsOne);
    expect(inRow('g', 'Closed, opens Fri 11:00'), findsOne);
    expect(inRow('h', 'No live seat info'), findsOne);
    expect(find.text('2 places have free seats'), findsOne);
  });

  testWidgets('counted seats with a queue are not free, and not "Full" either', (tester) async {
    await pumpHome(tester, [
      shop('a', counts: true, taken: 5).withPeopleWaitingChangedBy(2),
      shop('b', counts: true, taken: 9),
    ]);
    expect(inRow('a', 'Getting busy'), findsOne);
    expect(inRow('b', '1 seat free'), findsOne);
    expect(find.text('1 place has free seats'), findsOne);
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(
      find.descendant(of: find.byType(BestPlaceCard), matching: find.text('Shop b')),
      findsOne,
    );
    expect(top('Open, but busy'), lessThan(top('Shop a')));
  });

  testWidgets('rows still fit with text twice as large on a small phone', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpHome(tester, [
      shop('a', counts: true, taken: 5),
      shop('b', open: false),
    ], size: const Size(320, 1600));
    expect(tester.takeException(), isNull);
  });

  testWidgets('closed and unconfirmed places come after the ones to go to', (tester) async {
    await pumpHome(tester, [
      shop('a', open: false),
      shop('b', age: const Duration(hours: 4)),
      shop('c', level: QuickLevel.full),
    ]);
    double top(String id) =>
        tester.getTopLeft(find.textContaining('Shop $id', findRichText: true)).dy;
    final heading = tester.getTopLeft(find.text('Closed or not confirmed')).dy;
    expect(top('c'), lessThan(heading));
    expect(top('a'), greaterThan(heading));
    expect(top('b'), greaterThan(heading));
    expect(find.text('No confirmed free seats right now'), findsOne);
  });

  testWidgets('"Open now" leaves out closed shops and guesses', (tester) async {
    await pumpHome(tester, [
      shop('a'),
      shop('b', open: false),
      // Old status, but inside its posted hours; and an old one without hours.
      shop('c', age: const Duration(hours: 4), hours: const [17 * 60, 23 * 60]),
      shop('d', age: const Duration(hours: 4)),
    ]);
    await tester.tap(find.text('Open now'));
    await tester.pumpAndSettle();
    expect(find.text('2 places match'), findsOne);
    expect(inRow('a', 'Seats free'), findsOne);
    expect(inRow('c', 'Seats not confirmed'), findsOne);
  });

  test('only a lately confirmed status counts as an answer', () {
    Answer answer(Restaurant r) => r.answerAt(testNow);
    expect(answer(shop('a')), Answer.free);
    expect(answer(shop('a', level: QuickLevel.full)), Answer.busy);
    for (final r in [
      shop('a', age: const Duration(minutes: 31)),
      shop('a', open: false),
      shop('a', joined: false),
    ]) {
      expect(answer(r), Answer.unsure);
    }
  });

  test('the closing time is that of the hours running now', () {
    // testNow is 21:30 in Tokyo.
    int? closes(List<int> hours) => shop('a', hours: hours).closesAt(testNow);
    expect(closes([11 * 60, 15 * 60, 17 * 60, 22 * 60]), 22 * 60);
    expect(closes([17 * 60, 25 * 60]), 25 * 60);
    expect(closes([11 * 60, 15 * 60]), isNull);
    expect(closes([]), isNull);
  });

  testWidgets('a shop page with nothing confirmed says to call first', (tester) async {
    final state = await pumpHome(tester, [
      shop('a', joined: false).copyWith(phone: '03-1234-5678', showPhone: true),
      shop('b'),
    ]);
    openRestaurant(tester.element(find.byType(HomeTabs)), state, 'a');
    await tester.pumpAndSettle();
    expect(find.text('No live seat info'), findsOne);
    expect(find.widgetWithText(FilledButton, 'Call'), findsOne);
    expect(find.widgetWithText(OutlinedButton, 'Directions'), findsOne);
  });

  testWidgets('a full shop page says how many wait, or to ask at the door', (tester) async {
    final state = await pumpHome(tester, [
      shop('a', counts: true, taken: 10).withPeopleWaitingChangedBy(2),
    ]);
    openRestaurant(tester.element(find.byType(HomeTabs)), state, 'a');
    await tester.pumpAndSettle();
    expect(find.text('Full'), findsOne);
    expect(find.text('2 people waiting'), findsOne);
    expect(find.text('Ask at the door'), findsOne);
  });

  testWidgets('a tablet shows the answer beside the list, a phone above it', (tester) async {
    final shops = [shop('a'), shop('b', level: QuickLevel.full)];
    final card = find.byType(BestPlaceCard);
    final row = find.byType(RestaurantRow);
    await pumpHome(tester, shops, size: const Size(834, 1194));
    expect(tester.getTopRight(card).dx, lessThan(tester.getTopLeft(row).dx));
    await pumpHome(tester, shops);
    expect(tester.getBottomLeft(card).dy, lessThan(tester.getTopLeft(row).dy));
  });

  testWidgets('without free seats the card shows the shortest confirmed wait', (tester) async {
    await pumpHome(tester, [
      shop('a', level: QuickLevel.full, wait: 30),
      shop('b', level: QuickLevel.gettingBusy, wait: 10),
      shop('c', level: QuickLevel.full, wait: 5, age: const Duration(minutes: 40)),
    ]);
    final card = find.byType(BestPlaceCard);
    expect(find.descendant(of: card, matching: find.text('About 10 min wait')), findsOne);
    expect(find.text('No confirmed free seats right now'), findsOne);
  });

  for (final (name, p, brightness) in [
    ('light', Palette.light, Brightness.light),
    ('dark', Palette.dark, Brightness.dark),
  ]) {
    testWidgets('text is readable in the $name theme (4.5:1)', (tester) async {
      double contrast(Color a, Color b) {
        final (x, y) = (a.computeLuminance(), b.computeLuminance());
        return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
      }

      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(brightness),
          home: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      );
      final pairs = {
        for (final (n, c) in [
          ('ink', p.ink),
          ('muted', p.inkMuted),
          ('faint', p.inkFaint),
          ('link', p.brandDark),
          for (final s in LiveStatus.values) (s.name, StatusStyle.of(context, s).foreground),
        ]) ...{'$n on canvas': (c, p.canvas), '$n on surface': (c, p.surface)},
        'button': (p.onBrand, p.brand),
        'muted on fill': (p.inkMuted, p.fill),
        for (final s in LiveStatus.values)
          '${s.name} pill': (
            StatusStyle.of(context, s).foreground,
            StatusStyle.of(context, s).background,
          ),
      };
      for (final MapEntry(key: name, value: (a, b)) in pairs.entries) {
        expect(contrast(a, b), greaterThanOrEqualTo(4.5), reason: name);
      }
    });
  }
}
