import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/domain/restaurant.dart';
import 'package:machinow/src/state/app_state.dart';

import 'helpers.dart';

Restaurant myShop() => const Restaurant(
  id: 'mine',
  name: 'My Momo',
  area: 'Ebisu',
  cuisines: ['Momo'],
  latitude: 35.65,
  longitude: 139.71,
  seats: 12,
);

void main() {
  late AppState state;

  setUp(() async => state = await makeState());
  tearDown(() => state.dispose());

  test('starts with the sample restaurants, nearest first', () {
    final list = state.nearbyRestaurants();
    expect(list, isNotEmpty);
    final distances = list.map(state.distanceTo).toList();
    expect(distances, [...distances]..sort());
  });

  test('filters by cuisine and by seats free', () {
    expect(state.nearbyRestaurants(cuisine: 'Biryani').map((r) => r.name), ['Biryani Palace']);
    final free = state.nearbyRestaurants(seatsFreeOnly: true);
    expect(free.every((r) => r.statusAt(testNow) == LiveStatus.seatsFree), isTrue);
  });

  test('saving a restaurant makes it this phone\'s restaurant', () async {
    await state.saveMyRestaurant(myShop());
    await pumpEventQueue();
    expect(state.myRestaurant?.name, 'My Momo');
    expect(state.myRestaurant?.updatedAt, testNow);
  });

  test('staff taps can be undone step by step', () async {
    await state.saveMyRestaurant(myShop());
    await pumpEventQueue();
    await state.updateMyRestaurant((r) => r.withLevel(QuickLevel.gettingBusy));
    await state.updateMyRestaurant((r) => r.withLevel(QuickLevel.full));
    await pumpEventQueue();
    expect(state.myRestaurant?.level, QuickLevel.full);

    await state.undo();
    await pumpEventQueue();
    expect(state.myRestaurant?.level, QuickLevel.gettingBusy);
    await state.undo();
    await pumpEventQueue();
    expect(state.myRestaurant?.level, QuickLevel.seatsFree);
    expect(state.canUndo, isFalse);
  });

  test('restoring samples keeps this phone\'s own restaurant', () async {
    await state.saveMyRestaurant(myShop());
    await state.restoreSampleRestaurants();
    await pumpEventQueue();
    expect(state.myRestaurant?.name, 'My Momo');
  });

  test('customer name is trimmed and capped', () async {
    await state.signIn('  ${'a' * 100}  ');
    expect(state.customerName!.length, 40);
    await state.signOut();
    expect(state.customerName, isNull);
  });

  test('restaurant ids are random and long enough not to guess', () {
    final a = AppState.newRestaurantId();
    final b = AppState.newRestaurantId();
    expect(a, hasLength(32));
    expect(a, isNot(b));
  });
}
