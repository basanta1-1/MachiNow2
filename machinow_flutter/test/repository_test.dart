import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/data/local_restaurant_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'corrupt saved data falls back to samples instead of crashing',
    () async {
      SharedPreferences.setMockInitialValues({'restaurants_v1': '{not json'});
      final repo = LocalRestaurantRepository(
        await SharedPreferences.getInstance(),
      );
      final list = await repo.watchAll().first;
      expect(list, isNotEmpty);
      repo.dispose();
    },
  );

  test('unreadable entries are skipped, good ones kept', () async {
    SharedPreferences.setMockInitialValues({
      'restaurants_v1':
          '[{"name":"no id"},{"id":"ok","name":"Good","seats":5}]',
    });
    final repo = LocalRestaurantRepository(
      await SharedPreferences.getInstance(),
    );
    final list = await repo.watchAll().first;
    expect(list.map((r) => r.id), ['ok']);
    repo.dispose();
  });

  test('entries with wrong field types are skipped or cleaned, never fatal', () async {
    SharedPreferences.setMockInitialValues({
      'restaurants_v1':
          '[{"id":"a","cuisines":"Curry"},{"id":"b","name":"Fine","seats":5}]',
    });
    final repo = LocalRestaurantRepository(
      await SharedPreferences.getInstance(),
    );
    final list = await repo.watchAll().first;
    expect(list.map((r) => r.id), ['a', 'b']);
    repo.dispose();
  });
}
