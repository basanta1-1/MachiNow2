import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/app_info.dart';
import 'package:machinow/src/data/photo_store.dart';
import 'package:machinow/src/data/report_store.dart';
import 'package:machinow/src/domain/cuisines.dart';
import 'package:machinow/src/domain/restaurant.dart';
import 'package:machinow/src/state/app_state.dart';

import 'helpers.dart';

void main() {
  test('app version matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('\nversion: $appVersion+'));
  });

  test('theme and language are remembered and can go back to the phone default', () async {
    final state = await makeState();
    await state.setTheme('dark');
    await state.setLanguage('ja');
    expect(state.appearance.value, (languageCode: 'ja', theme: 'dark'));
    await state.setTheme(null);
    expect(state.theme, isNull);
    state.dispose();
  });

  test('turning off seat alerts stops them', () async {
    final state = await makeState();
    final saved = state.restaurants.firstWhere(
      (r) => r.hasJoined && r.level != QuickLevel.seatsFree,
    );
    await state.setFollowing(saved.id, follow: true);
    await state.setSeatAlertsOn(false);
    final alerts = <Restaurant>[];
    final sub = state.seatAlerts.listen(alerts.add);
    // Simulate the restaurant turning seats free.
    await state.restoreSampleRestaurants();
    await Future<void>.delayed(Duration.zero);
    expect(alerts, isEmpty);
    await sub.cancel();
    state.dispose();
  });

  test('delete my data clears name, saved and settings but keeps the shop', () async {
    final state = await makeState(prefs: {'my_restaurant_id': 'shop1'});
    await state.signIn('Aiko');
    await state.setFollowing('r1', follow: true);
    await state.setTheme('dark');
    await state.deleteCustomerData();
    expect(state.customerName, isNull);
    expect(state.followedIds, isEmpty);
    expect(state.theme, isNull);
    expect(state.seatAlertsOn, isTrue);
    state.dispose();
  });

  test('owner photo is stored, too-big photos are refused, and it can be removed', () async {
    final state = await makeState(prefs: {'my_restaurant_id': 'shop1'});
    final photo = Uint8List.fromList(List.filled(1000, 7));
    expect(await state.setMyPhoto(photo), PhotoResult.saved);
    expect(state.photoOf('shop1'), photo);

    final huge = Uint8List(PhotoStore.maxBytes + 1);
    expect(await state.setMyPhoto(huge), PhotoResult.tooBig);
    expect(state.photoOf('shop1'), photo);

    await state.removeMyPhoto();
    expect(state.photoOf('shop1'), isNull);
    state.dispose();
  });

  test('photo without a restaurant on this phone fails safely', () async {
    final state = await makeState();
    expect(await state.setMyPhoto(Uint8List(10)), PhotoResult.failed);
    state.dispose();
  });

  test('every cuisine has its own cover look and an emoji', () {
    for (final tag in cuisineTags) {
      expect(cuisineLook(tag).emoji, isNotEmpty, reason: tag);
    }
    expect(restaurantLook(['Indian', 'Momo']).emoji, '🥟');
    expect(restaurantLook([]).emoji, '🍽');
  });

  test('a phone can report a shop only once', () async {
    final state = await makeState();
    expect(await state.reportRestaurant('r1', ReportReason.fake), isTrue);
    expect(await state.reportRestaurant('r1', ReportReason.other), isFalse);
    expect(state.hasReported('r1'), isTrue);
    expect(state.hasReported('r2'), isFalse);
    state.dispose();
  });
}
