import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/domain/place_filters.dart';
import 'package:machinow/src/domain/restaurant.dart';
import 'package:machinow/src/services/maps_links.dart';
import 'package:machinow/src/state/app_state.dart';

import 'helpers.dart';

void main() {
  group('becameSeatsFree', () {
    final full = Restaurant(
      id: 'r',
      name: 'n',
      area: 'a',
      latitude: 0,
      longitude: 0,
      seats: 10,
      level: QuickLevel.full,
      updatedAt: testNow,
    );

    test('fires when a restaurant turns to Seats free', () {
      expect(becameSeatsFree(full, full.withLevel(QuickLevel.seatsFree), testNow), isTrue);
    });

    test('does not fire again while it stays free', () {
      final free = full.withLevel(QuickLevel.seatsFree);
      expect(becameSeatsFree(free, free, testNow), isFalse);
    });

    test('does not fire for a brand new restaurant', () {
      expect(becameSeatsFree(null, full.withLevel(QuickLevel.seatsFree), testNow), isFalse);
    });
  });

  group('following', () {
    late AppState state;
    setUp(() async => state = await makeState());
    tearDown(() => state.dispose());

    Restaurant shop({QuickLevel level = QuickLevel.full}) => Restaurant(
      id: 'mine',
      name: 'My Momo',
      area: 'Ebisu',
      latitude: 35.65,
      longitude: 139.71,
      seats: 12,
      level: level,
    );

    test('followers get an alert when seats free up, others do not', () async {
      final alerts = <String>[];
      state.seatAlerts.listen((r) => alerts.add(r.name));
      await state.saveMyRestaurant(shop());
      await pumpEventQueue();
      await state.approveShop('mine');
      await pumpEventQueue();

      await state.updateMyRestaurant((r) => r.withLevel(QuickLevel.seatsFree));
      await pumpEventQueue();
      expect(alerts, isEmpty, reason: 'not followed yet');

      await state.setNotify('mine', on: true);
      await state.updateMyRestaurant((r) => r.withLevel(QuickLevel.full));
      await state.updateMyRestaurant((r) => r.withLevel(QuickLevel.seatsFree));
      await pumpEventQueue();
      expect(alerts, ['My Momo']);
    });

    test('the Saved badge counts shops that freed up, and clears when Saved is opened', () async {
      await state.saveMyRestaurant(shop());
      await state.approveShop('mine');
      await state.setSaved('mine', on: true);
      await pumpEventQueue();
      expect(state.savedBadgeCount, 0, reason: 'saving alone is not news');

      await state.updateMyRestaurant((r) => r.withLevel(QuickLevel.seatsFree));
      await pumpEventQueue();
      expect(state.savedBadgeCount, 1);

      state.selectTab(AppTab.saved);
      expect(state.savedBadgeCount, 0);
      state.selectTab(AppTab.explore);
      expect(state.savedBadgeCount, 0, reason: 'stays cleared until something new happens');
    });

    test('no alerts for shops that are not approved', () async {
      final alerts = <String>[];
      state.seatAlerts.listen((r) => alerts.add(r.name));
      await state.saveMyRestaurant(shop());
      await state.setNotify('mine', on: true);
      await state.updateMyRestaurant((r) => r.withLevel(QuickLevel.full));
      await state.updateMyRestaurant((r) => r.withLevel(QuickLevel.seatsFree));
      await pumpEventQueue();
      expect(state.myRestaurant!.isApproved, isFalse);
      expect(alerts, isEmpty);
    });

    test('Saved filter shows only saved restaurants', () async {
      await state.setSaved('sample-2', on: true);
      expect(state.nearbyRestaurants(filters: {PlaceFilter.saved}).map((r) => r.id), ['sample-2']);
      await state.setSaved('sample-2', on: false);
      expect(state.nearbyRestaurants(filters: {PlaceFilter.saved}), isEmpty);
    });
  });

  group('map links', () {
    test('Google Maps walking directions', () {
      final uri = MapsLinks.googleDirections(35.66, 139.7, walking: true);
      expect(
        uri.toString(),
        'https://www.google.com/maps/dir/?api=1&destination=35.66%2C139.7&travelmode=walking',
      );
    });

    test('Apple Maps on iPhone, Google Maps on Android', () {
      expect(MapsLinks.directions(1, 2, platform: TargetPlatform.iOS).host, 'maps.apple.com');
      expect(MapsLinks.directions(1, 2, platform: TargetPlatform.android).host, 'www.google.com');
    });
  });
}
