import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/domain/customer_text.dart';
import 'package:machinow/src/domain/restaurant.dart';
import 'package:machinow/src/state/app_state.dart';

import 'helpers.dart';

void main() {
  group('bestTimeHint', () {
    DateTime at(int hour) => DateTime(2026, 12, 10, hour, 15);
    const lunchAndDinner = [12, 13, 18, 19, 20];

    test('busy now: says when it gets quieter', () {
      expect(bestTimeHint(lunchAndDinner, at(12)), 'Usually quieter from 14:00');
      expect(bestTimeHint(lunchAndDinner, at(19)), 'Usually quieter from 21:00');
    });

    test('rush coming up: says go now', () {
      expect(bestTimeHint(lunchAndDinner, at(17)), 'Gets busy at 18:00, go now');
    });

    test('quiet and no rush coming: nothing to say', () {
      expect(bestTimeHint(lunchAndDinner, at(15)), isNull);
      expect(bestTimeHint(const [], at(12)), isNull);
    });

    test('busy until closing: nothing to promise', () {
      expect(bestTimeHint(const [22, 23], at(22)), isNull);
    });
  });

  test('price level and verified survive saving, and bad values are clamped', () {
    const r = Restaurant(
      id: 'x',
      name: 'n',
      area: 'a',
      latitude: 0,
      longitude: 0,
      priceLevel: 2,
      isVerified: true,
    );
    final back = Restaurant.fromJson(r.toJson());
    expect([back.priceLevel, back.isVerified], [2, true]);
    expect(Restaurant.fromJson({'id': 'y', 'priceLevel': 9}).priceLevel, 3);
    expect(Restaurant.fromJson({'id': 'y', 'isVerified': 'yes'}).isVerified, isFalse);
  });

  test('Seats free first puts free restaurants on top, then by distance', () async {
    final state = await makeState();
    final list = state.nearbyRestaurants(sort: SortOrder.seatsFreeFirst);
    final ranks = list.map((r) => seatsFreeFirstRank(r.statusAt(testNow))).toList();
    expect(ranks, [...ranks]..sort());
    expect(list.first.statusAt(testNow), LiveStatus.seatsFree);
    state.dispose();
  });

  test('Halal filter finds halal restaurants', () async {
    final state = await makeState();
    final names = state.nearbyRestaurants(cuisine: 'Halal').map((r) => r.name).toSet();
    expect(names, {'Biryani Palace', 'Kathmandu Dining'});
    state.dispose();
  });
}
