import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/data/local_restaurant_repository.dart';
import 'package:machinow/src/domain/restaurant.dart';
import 'package:machinow/src/domain/place_filters.dart';
import 'package:machinow/src/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    expect(state.nearbyRestaurants(filters: {PlaceFilter.biryani}).map((r) => r.name), [
      'Biryani Palace',
    ]);
    final free = state.nearbyRestaurants(filters: {PlaceFilter.seatsFree});
    expect(free.every((r) => r.statusAt(testNow) == LiveStatus.seatsFree), isTrue);
  });

  test('saving a restaurant makes it this phone\'s restaurant', () async {
    await state.saveMyRestaurant(myShop());
    await pumpEventQueue();
    expect(state.myRestaurant?.name, 'My Momo');
    expect(state.myRestaurant?.updatedAt, testNow);
  });

  test('editing setup does not make an old status look fresh', () async {
    final old = testNow.subtract(const Duration(hours: 5));
    // The last status tap was 5 hours ago.
    SharedPreferences.setMockInitialValues({});
    final repository = LocalRestaurantRepository(
      await SharedPreferences.getInstance(),
      clock: () => testNow,
    );
    await repository.upsert(myShop().copyWith(updatedAt: old));
    final state = await makeState(prefs: {'my_restaurant_id': 'mine'}, repository: repository);
    addTearDown(state.dispose);
    await pumpEventQueue();
    await state.saveMyRestaurant(state.myRestaurant!.copyWith(name: 'Renamed'));
    await pumpEventQueue();
    expect(state.myRestaurant!.updatedAt, old);
    expect(state.myRestaurant!.statusAt(testNow), LiveStatus.outdated);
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

  test('restaurant ids are random and long enough not to guess', () {
    final a = AppState.newRestaurantId();
    final b = AppState.newRestaurantId();
    expect(a, hasLength(32));
    expect(a, isNot(b));
  });
}
