import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/domain/areas.dart';
import 'package:machinow/src/domain/formatters.dart';
import 'package:machinow/src/domain/place_filters.dart';
import 'package:machinow/src/domain/restaurant.dart';
import 'package:machinow/src/features/customer/customer_view.dart';
import 'package:machinow/src/features/staff/hours_editor.dart';
import 'package:machinow/src/services/location_service.dart';
import 'package:machinow/src/state/app_state.dart';
import 'package:machinow/src/text/texts.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';
import 'widget_test.dart' show finish, pumpApp;

/// Location that answers when the test says so.
class SlowLocation extends LocationService {
  final answer = Completer<LocationResult>();
  int asked = 0;

  @override
  Future<LocationResult> currentPosition({required bool precise}) {
    asked++;
    return answer.future;
  }
}

Restaurant shop({List<String> cuisines = const [], int price = 0, List<int> hours = const []}) =>
    Restaurant(
      id: 'r',
      name: 'n',
      area: 'a',
      latitude: 0,
      longitude: 0,
      cuisines: cuisines,
      priceLevel: price,
      openHours: hours,
      updatedAt: testNow,
    );

void main() {
  group('filters', () {
    bool matches(Restaurant r, Set<PlaceFilter> filters) =>
        matchesFilters(r, filters, now: testNow, savedIds: const {});

    test('different kinds narrow, dishes widen, diets all count', () {
      final momo = shop(cuisines: ['Momo', 'Halal'], price: 1);
      expect(matches(momo, {PlaceFilter.seatsFree, PlaceFilter.momo}), isTrue);
      expect(matches(momo, {PlaceFilter.seatsFree, PlaceFilter.curry}), isFalse);
      expect(matches(momo, {PlaceFilter.curry, PlaceFilter.momo}), isTrue);
      expect(matches(momo, {PlaceFilter.halal}), isTrue);
      expect(matches(momo, {PlaceFilter.halal, PlaceFilter.vegetarian}), isFalse);
      expect(matches(momo, {PlaceFilter.under1000, PlaceFilter.momo}), isTrue);
      expect(matches(momo, const {}), isTrue);
    });

    test('set meals includes thali; late night means open to 23:00 or later', () {
      expect(matches(shop(cuisines: ['Thali']), {PlaceFilter.setMeals}), isTrue);
      expect(matches(shop(cuisines: ['Set meals']), {PlaceFilter.setMeals}), isTrue);
      expect(matches(shop(hours: [660, 1380]), {PlaceFilter.lateNight}), isTrue);
      expect(matches(shop(hours: [660, 1350]), {PlaceFilter.lateNight}), isFalse);
      expect(matches(shop(), {PlaceFilter.lateNight}), isFalse);
    });

    test('the list knows which tags a search or filter hit', () {
      final r = shop(cuisines: ['Nepali', 'Curry', 'Momo']);
      expect(matchedTags(r, query: 'momos', filters: const {}), {'Momo'});
      expect(matchedTags(r, query: 'カレー', filters: const {}), {'Curry'});
      expect(matchedTags(r, query: '', filters: const {PlaceFilter.nepali}), {'Nepali'});
      expect(matchedTags(r, query: '', filters: const {}), isEmpty);
    });
  });

  group('location', () {
    test('says it is working, asks once for two taps, then uses the answer', () async {
      final location = SlowLocation();
      final state = await makeState(location: location);
      final first = state.locateCustomer();
      final second = state.locateCustomer();
      expect(state.isLocating, isTrue);
      location.answer.complete((point: (latitude: 35.7512, longitude: 139.7092), problem: null));
      expect([await first, await second], [null, null]);
      expect(location.asked, 1);
      expect(state.isLocating, isFalse);
      expect(state.usingRealLocation, isTrue);
      expect(state.customerArea?.en, 'Itabashi');
      state.dispose();
    });

    test('reports why it failed and keeps the fallback', () async {
      final state = await makeState(
        location: const FakeLocation((point: null, problem: LocationProblem.deniedForever)),
      );
      expect(await state.locateCustomer(), LocationProblem.deniedForever);
      expect([state.isLocating, state.usingRealLocation], [false, false]);
      expect(state.customerArea, isNull);
      state.dispose();
    });

    test('walking directions only when we know it is walkable from here', () async {
      final state = await makeState();
      final near = state.restaurantById('sample-1')!;
      final far = near.copyWith(latitude: 35.7512, longitude: 139.7092);
      String? mode(Restaurant r) => state.directionsTo(r).queryParameters['travelmode'];
      expect(mode(near), isNull, reason: 'still measuring from Shibuya Station');
      await state.locateCustomer();
      expect(mode(near), 'walking');
      expect(mode(far), isNull);
      state.dispose();
    });

    test('no walking time for places nobody would walk to', () {
      expect(sensibleWalkMinutes(800), 13);
      expect(sensibleWalkMinutes(11000), isNull);
    });

    test('nearest area, or nothing when far from all of them', () {
      expect(nearestArea(35.6595, 139.7005)?.en, 'Shibuya');
      expect(nearestArea(43.06, 141.35), isNull);
    });
  });

  group('saving and alerts', () {
    test('are independent', () async {
      final state = await makeState();
      await state.setSaved('sample-1', on: true);
      expect([state.isSaved('sample-1'), state.isNotifying('sample-1')], [true, false]);
      await state.setNotify('sample-1', on: true);
      await state.setSaved('sample-1', on: false);
      expect([state.isSaved('sample-1'), state.isNotifying('sample-1')], [false, true]);
      expect(state.alertOnlyRestaurants().single.id, 'sample-1');
      state.dispose();
    });

    test('places saved in 0.8 keep their alerts, new ones start without', () async {
      final state = await makeState(
        prefs: {
          'followed_restaurant_ids': ['sample-1'],
        },
      );
      expect(state.isNotifying('sample-1'), isTrue);
      await state.setSaved('sample-2', on: true);
      expect(state.isNotifying('sample-1'), isTrue);
      expect(state.isNotifying('sample-2'), isFalse);
      state.dispose();
    });
  });

  group('shop page details', () {
    final full = shop(hours: [660, 900, 1020, 1500]).copyWith(
      address: '1-2-3 Oyamacho',
      closedDays: [1],
      menu: 'Chicken momo ¥800\n\nThali set ¥1,200',
      showPhone: true,
      isDemo: true,
    );

    test('survive saving; bad data is dropped', () {
      final back = Restaurant.fromJson(full.toJson());
      expect(back.toJson(), full.toJson());
      expect(back.menuLines, hasLength(2));
      expect(formatOpenHours(back.openHours), '11:00–15:00, 17:00–1:00');
      final odd = Restaurant.fromJson({
        ...full.toJson(),
        'openHours': [900, 660],
        'closedDays': [0, 9, 3],
      });
      expect(odd.openHours, isEmpty);
      expect(odd.closedDays, [3]);
    });

    test('unused fields are not sent, so older server rules accept the shop', () {
      expect(
        shop().toJson().keys,
        isNot(
          anyElement(isIn(['address', 'openHours', 'closedDays', 'menu', 'showPhone', 'isDemo'])),
        ),
      );
    });

    test('a new address needs another check, new hours and menu do not', () {
      expect(changesCheckedDetails(full, full.copyWith(address: 'Elsewhere')), isTrue);
      expect(changesCheckedDetails(full, full.copyWith(menu: 'Momo', openHours: [])), isFalse);
    });

    test('half-filled hours are caught', () {
      expect(const ShopHours().minutes, isEmpty);
      expect(const ShopHours(opens: 660).minutes, isNull);
      expect(const ShopHours(opens: 660, closes: 600).minutes, isNull);
      expect(const ShopHours(opens: 660, closes: 1380).minutes, [660, 1380]);
      expect(const ShopHours(opens: 660, closes: 1380, hasBreak: true).minutes, isNull);
    });

    test('only the admin can label a demo shop', () async {
      final guest = await makeState(isAdmin: false);
      await guest.setDemo('sample-1', on: false);
      expect(guest.restaurantById('sample-1')!.isDemo, isTrue);
      guest.dispose();
    });
  });

  test('the seats badge says taken first, then the total', () {
    final r = shop().copyWith(countsSeats: true, seats: 24, seatsTaken: 8);
    expect(seatsBadge(lookupAppLocalizations(const Locale('en')), r), '8/24 seats taken');
  });

  test('the sort order is remembered', () async {
    final state = await makeState(prefs: {'sort_order': 'seatsFreeFirst'});
    expect(state.sortOrder, SortOrder.seatsFreeFirst);
    await state.deleteCustomerData();
    expect(state.sortOrder, SortOrder.nearest);
    state.dispose();
  });

  testWidgets('"All" and "Seats free" stay on screen while the other filters scroll', (
    tester,
  ) async {
    final state = await pumpApp(tester);
    await tester.drag(find.widgetWithText(FilterChip, 'Under ¥1,000'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ChoiceChip, 'All').hitTestable(), findsOneWidget);
    final seatsFree = find.widgetWithText(FilterChip, 'Seats free');
    expect(seatsFree.hitTestable(), findsOneWidget);

    await tester.tap(seatsFree);
    await tester.ensureVisible(find.widgetWithText(FilterChip, 'Indian'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Indian'));
    await tester.pumpAndSettle();
    expect(find.text('Clear 2 filters'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();
    expect(find.text('Clear 2 filters'), findsNothing);
    await finish(tester, state);
  });

  testWidgets('an empty search can be cleared from the empty message', (tester) async {
    final state = await pumpApp(tester);
    await tester.enterText(find.byType(TextField).first, 'zzzzz');
    await tester.pumpAndSettle();
    expect(find.text('No restaurants match'), findsOneWidget);
    await tester.ensureVisible(find.text('Clear search'));
    await tester.tap(find.text('Clear search'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Spice Garden'), findsOneWidget);
    await finish(tester, state);
  });

  testWidgets('a blocked location is explained', (tester) async {
    final state = await pumpApp(
      tester,
      location: const FakeLocation((point: null, problem: LocationProblem.deniedForever)),
    );
    await tester.tap(find.textContaining('Use my location'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Location is blocked for MachiNow'), findsOneWidget);
    await finish(tester, state);
  });

  testWidgets('the shop page shows hours, menu and what is missing', (tester) async {
    final state = await pumpApp(tester);
    await tester.ensureVisible(find.textContaining('Spice Garden'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Spice Garden'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('¥1,200'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('11:00–15:00, 17:00–22:00'), findsOneWidget);
    expect(find.text('03-0000-0101'), findsOneWidget);
    expect(find.textContaining('Not added by the restaurant yet'), findsNothing);
    await finish(tester, state);
  });

  for (final language in ['en', 'ja']) {
    testWidgets('no overflow on a small phone with large text ($language)', (tester) async {
      final state = await pumpApp(
        tester,
        prefs: {
          'role': 'customer',
          'language_code': language,
          'followed_restaurant_ids': ['sample-1'],
        },
        size: const Size(320, 640),
        textScale: 1.3,
      );
      for (final tab in AppTab.values) {
        state.selectTab(tab);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$tab');
      }
      openRestaurant(tester.element(find.byType(NavigationBar)), state, 'sample-1');
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'restaurant page');
      await finish(tester, state);
    });
  }
}
