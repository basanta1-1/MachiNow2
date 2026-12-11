import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/data/insights_store.dart';
import 'package:machinow/src/data/support_store.dart';
import 'package:machinow/src/domain/restaurant.dart';
import 'package:machinow/src/domain/shop_checks.dart';
import 'package:machinow/src/services/status_shortcuts.dart';
import 'package:machinow/src/state/app_state.dart';
import 'package:machinow/src/theme/header_styles.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

const _shop = Restaurant(
  id: 'new',
  name: 'Lumbini Kitchen',
  area: 'Shin-Okubo',
  latitude: 35.7010,
  longitude: 139.7000,
  phone: '03-5555-0101',
  mapsUrl:
      'https://www.google.com/maps/place/Lumbini/@35.7011,139.6999,17z/data=!3d35.7010!4d139.7001',
  permitNumber: '第12345号',
  review: ReviewStatus.pending,
);

void main() {
  group('Google Maps links', () {
    test('the place pin is read from full links', () {
      expect(coordinatesFromMapsLink(_shop.mapsUrl), (latitude: 35.7010, longitude: 139.7001));
      expect(
        coordinatesFromMapsLink('https://www.google.com/maps/search/?api=1&query=35.6,139.7'),
        (latitude: 35.6, longitude: 139.7),
      );
      expect(coordinatesFromMapsLink('https://www.google.com/maps/@35.65,139.71,15z'), (
        latitude: 35.65,
        longitude: 139.71,
      ));
    });

    test('short links and junk give no pin', () {
      expect(coordinatesFromMapsLink('https://maps.app.goo.gl/AbCdEf'), isNull);
      expect(isShortMapsLink('https://maps.app.goo.gl/AbCdEf'), isTrue);
      expect(coordinatesFromMapsLink('https://www.google.com/maps/@99.0,139.71,15z'), isNull);
      expect(coordinatesFromMapsLink('hello'), isNull);
    });

    test('distance is about right', () {
      final d = metersBetween(
        (latitude: 35.6580, longitude: 139.7016),
        (latitude: 35.6590, longitude: 139.7016),
      );
      expect(d, closeTo(111, 2));
    });
  });

  group('review flags', () {
    test('a complete, honest sign-up has no flags', () {
      expect(
        reviewFlags(_shop, const [_shop], hasPermitPhoto: true, hasStorefrontPhoto: true),
        isEmpty,
      );
    });

    test('missing proof and odd details are flagged', () {
      final shady = _shop.copyWith(
        phone: '090-1234-5678',
        mapsUrl: '',
        permitNumber: '',
        name: 'Spice Garden',
      );
      const other = Restaurant(
        id: 'other',
        name: 'Spice Garden',
        area: 'Shin-Okubo',
        latitude: 35.7012,
        longitude: 139.7003,
        phone: '+81 90-1234-5678',
      );
      final flags = reviewFlags(
        shady,
        [shady, other],
        hasPermitPhoto: false,
        hasStorefrontPhoto: false,
      );
      expect(
        flags,
        containsAll([
          ReviewFlag.noMapsLink,
          ReviewFlag.mobilePhone,
          ReviewFlag.phoneUsedByAnotherShop,
          ReviewFlag.noPermit,
          ReviewFlag.noStorefrontPhoto,
          ReviewFlag.sameNameNearby,
        ]),
      );
    });

    test('a pin far from the Maps place is flagged', () {
      final far = _shop.copyWith(latitude: 35.71);
      expect(reviewFlags(far, [far], hasPermitPhoto: true, hasStorefrontPhoto: true), [
        ReviewFlag.pinFarFromMaps,
      ]);
    });

    test('+81 numbers match local ones', () {
      expect(phoneDigits('+81 3-5555-0101'), phoneDigits('03-5555-0101'));
    });
  });

  test('special dish and permit survive saving, are searchable, and re-trigger review', () {
    final back = Restaurant.fromJson(_shop.copyWith(specialDish: 'Jhol momo').toJson());
    expect([back.specialDish, back.permitNumber], ['Jhol momo', '第12345号']);
    expect(back.matchesSearch('jhol'), isTrue);
    expect(changesCheckedDetails(_shop, _shop.copyWith(permitNumber: '1')), isTrue);
    expect(changesCheckedDetails(_shop, _shop.copyWith(specialDish: 'Dal')), isFalse);
  });

  test('app-icon shortcuts map to statuses', () {
    expect(StatusShortcuts.levelFor(StatusShortcuts.full), QuickLevel.full);
    expect(StatusShortcuts.levelFor(StatusShortcuts.seatsFree), QuickLevel.seatsFree);
    expect(StatusShortcuts.levelFor('other'), isNull);
  });

  group('with app state', () {
    late AppState state;
    setUp(() async => state = await makeState());
    tearDown(() => state.dispose());

    test('customer actions count for the shop, the owner\'s own taps do not', () async {
      await state.saveMyRestaurant(_shop.copyWith(review: ReviewStatus.approved));
      await pumpEventQueue();
      await state.recordInsight('new', InsightKind.view);
      expect(state.myInsights()[InsightKind.view], 0);

      // Taps on someone else's shop are counted for that shop.
      await state.recordInsight('sample-1', InsightKind.view);
      await state.setFollowing('sample-1', follow: true);
      expect(state.isFollowing('sample-1'), isTrue);
    });

    test('insight totals cover today or the last 7 days', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = InsightsStore(prefs, clock: () => testNow);
      await store.record('x', InsightKind.directions);
      final yesterday = InsightsStore(
        prefs,
        clock: () => testNow.subtract(const Duration(days: 2)),
      );
      await yesterday.record('x', InsightKind.directions);
      expect(store.totals('x')[InsightKind.directions], 1);
      expect(store.totals('x', days: 7)[InsightKind.directions], 2);
    });

    test('watched stories go last; saved shops stay first', () async {
      final before = state.shopsWithPostsToday().map((r) => r.id).toList();
      expect(before.first, 'sample-1', reason: 'nearest');
      for (final post in state.todaysPostsOf('sample-1')) {
        await state.markPostSeen(post.id);
      }
      expect(state.hasUnseenStory(state.restaurantById('sample-1')!), isFalse);
      expect(state.shopsWithPostsToday().last.id, 'sample-1');

      final far = before.last;
      await state.setFollowing(far, follow: true);
      await state.setFollowing('sample-1', follow: true);
      final after = state.shopsWithPostsToday().map((r) => r.id).toList();
      expect(after.take(2), [far, 'sample-1'], reason: 'saved, in the order saved');
    });

    test('help requests are checked and reach the admin inbox', () async {
      expect(await state.sendSupport(SupportTopic.bug, '   '), isFalse);
      expect(await state.sendSupport(SupportTopic.bug, 'x' * 1001), isFalse);
      expect(
        await state.sendSupport(SupportTopic.myShop, 'Pin is wrong', contact: 'line: abc'),
        isTrue,
      );
      final message = state.supportInbox.single;
      expect(
        [message.topic, message.text, message.contact],
        [SupportTopic.myShop, 'Pin is wrong', 'line: abc'],
      );
      expect(message.appVersion, isNotEmpty);
    });

    test('searching momos finds every momo shop, even by special dish', () {
      final ids = state.nearbyRestaurants(query: 'momos').map((r) => r.id).toSet();
      expect(ids, containsAll(['sample-2', 'sample-4', 'sample-6']));
      expect(state.nearbyRestaurants(query: 'jhol').single.id, 'sample-2');
    });

    test('header style is remembered and reset by Delete my data', () async {
      expect(state.headerStyle, HeaderStyle.sunset);
      await state.setHeaderStyle(HeaderStyle.matcha);
      expect(state.headerStyle, HeaderStyle.matcha);
      await state.deleteCustomerData();
      expect(state.headerStyle, HeaderStyle.sunset);
    });

    test('permit and storefront photos are kept for the admin', () async {
      await state.saveMyRestaurant(_shop);
      await pumpEventQueue();
      expect(state.reviewFlagsFor(state.restaurantById('new')!), [ReviewFlag.noStorefrontPhoto]);
      await state.setCheckPhoto('new', CheckPhoto.storefront, Uint8List(8));
      expect(state.checkPhoto('new', CheckPhoto.storefront), isNotNull);
      expect(state.reviewFlagsFor(state.restaurantById('new')!), isEmpty);
    });
  });

  group('broken or very long Maps links', () {
    const cut = 'https://www.google.com/maps/place/%E3%82%A8%E3%83%99%E3%83';
    test('a link cut mid-escape never throws', () {
      expect(coordinatesFromMapsLink(cut), isNull);
      expect(coordinatesFromMapsLink('$cut/@35.6595,139.7005,17z'), isNotNull);
      expect(withoutBrokenEscape('https://x.jp/a%E3%8'), 'https://x.jp/a%E3');
    });

    test('a long place link is shortened without losing the pin', () {
      final long =
          'https://www.google.com/maps/place/${'%E3%82%A8' * 40}/@35.6,139.7,17z/data=!3m1!4b1!4m6!3m5!1s0x0:0x1!8m2!3d35.6595!4d139.7005';
      final short = compactMapsLink(long);
      expect(short.length, lessThanOrEqualTo(Restaurant.maxMapsUrlLength));
      expect(coordinatesFromMapsLink(short), (latitude: 35.6595, longitude: 139.7005));
      expect(compactMapsLink('https://maps.app.goo.gl/abc '), 'https://maps.app.goo.gl/abc');
    });

    test('a saved link that was cut off is cleaned when read', () {
      final r = Restaurant.fromJson({'id': 'x', 'mapsUrl': '$cut%8'});
      expect(r.mapsUrl, cut);
    });
  });
}
