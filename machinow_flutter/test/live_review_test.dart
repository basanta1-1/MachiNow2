import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/app.dart';
import 'package:machinow/src/data/restaurant_repository.dart';
import 'package:machinow/src/domain/restaurant.dart';
import 'package:machinow/src/firebase/firestore_restaurant_repository.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';
import 'live_backend_test.dart' show FakeAccount;

class FakeRepo implements RestaurantRepository {
  FakeRepo(this.items);
  List<Restaurant> items;
  @override
  Stream<List<Restaurant>> watchAll() async* {
    yield items;
  }

  @override
  Future<void> upsert(Restaurant r) async {}
  @override
  Future<void> update(Restaurant before, Restaurant after, {Set<String> always = const {}}) async {}
  @override
  Future<void> confirm(Restaurant seen, DateTime at) async {}
  @override
  Future<Restaurant?> latest(String id) async => null;
  @override
  Future<void> approve(Restaurant seen) async {}
  @override
  Future<void> remove(String id) async {}
  @override
  Future<void> restoreSamples({String? keepId}) async {}
  @override
  void dispose() {}
}

void main() {
  testWidgets('admin sees a shop sent from another phone', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final firestoreLike = <String, dynamic>{
      'id': 'ownerUid',
      'name': 'Test Momo',
      'area': 'Shinjuku',
      'cuisines': ['momo'],
      'lat': 35.69,
      'lng': 139.70,
      'hasJoined': true,
      'isOpen': true,
      'updatedAt': testNow.millisecondsSinceEpoch.toDouble(),
      'level': 'seatsFree',
      'countsSeats': false,
      'seats': 20.0,
      'seatsTaken': 0.0,
      'peopleWaiting': 0.0,
      'waitMinutes': 0.0,
      'busyHours': <Object?>[],
      'priceLevel': 1.0,
      'isVerified': false,
      'review': 'pending',
      'phone': '03-1234-5678',
      'mapsUrl': '',
      'createdAt': testNow.millisecondsSinceEpoch.toDouble(),
      'specialDish': '',
      'permitNumber': '',
    };
    final shop = Restaurant.fromJson(wholeNumbersAsInt(firestoreLike));
    final account = FakeAccount()
      ..isAdmin = true
      ..provider = 'Google'
      ..email = 'a@b.c';
    final state = await tester.runAsync(
      () => makeState(prefs: {'role': 'customer'}, account: account, repository: FakeRepo([shop])),
    );
    await tester.pumpWidget(MachiNowApp(state: state!));
    await tester.pumpAndSettle();
    expect(state.pendingShops, hasLength(1));
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Review new shops'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review new shops'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Test Momo'), findsOneWidget);
  });
}
