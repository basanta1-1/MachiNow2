import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/app_info.dart';
import 'package:machinow/src/data/photo_store.dart';
import 'package:machinow/src/data/report_store.dart';
import 'package:machinow/src/domain/areas.dart';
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
    await state.setNotify(saved.id, on: true);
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

  test('delete my data clears saved places and settings but keeps the shop', () async {
    final state = await makeState(prefs: {'my_restaurant_id': 'shop1'});
    await state.setSaved('r1', on: true);
    await state.setNotify('r1', on: true);
    await state.setTheme('dark');
    await state.deleteCustomerData();
    expect(state.savedIds, isEmpty);
    expect(state.isNotifying('r1'), isFalse);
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

  testWidgets('every cuisine has a drawing in the app', (tester) async {
    for (final tag in cuisineTags) {
      final picture = await rootBundle.load('assets/dishes/${dishPicture([tag])}.png');
      expect(picture.lengthInBytes, greaterThan(0), reason: tag);
    }
  });

  test('a phone can report a shop only once', () async {
    final state = await makeState();
    expect(await state.reportRestaurant('r1', ReportReason.fake), isTrue);
    expect(await state.reportRestaurant('r1', ReportReason.other, note: 'Closed'), isFalse);
    expect(state.hasReported('r1'), isTrue);
    expect(state.hasReported('r2'), isFalse);
    state.dispose();
  });

  test('phone numbers and Google Maps links are checked', () {
    expect(isValidPhone('03-1234-5678'), isTrue);
    expect(isValidPhone('+81 90 1234 5678'), isTrue);
    expect(isValidPhone('12345'), isFalse);
    expect(isValidPhone('call me maybe'), isFalse);
    expect(isGoogleMapsLink('https://maps.app.goo.gl/AbCd123'), isTrue);
    expect(isGoogleMapsLink('https://www.google.com/maps/place/Spice+Garden'), isTrue);
    expect(isGoogleMapsLink('https://goo.gl/maps/xyz'), isTrue);
    expect(isGoogleMapsLink('http://maps.app.goo.gl/AbCd123'), isFalse);
    expect(isGoogleMapsLink('https://evil.example/maps'), isFalse);
    expect(isGoogleMapsLink('https://www.google.com/search?q=x'), isFalse);
    expect(isGoogleMapsLink('javascript:alert(1)'), isFalse);
  });

  test('new shops start pending, hidden from customers, until approved', () async {
    final state = await makeState();
    const shop = Restaurant(
      id: 'mine',
      name: 'New Curry',
      area: 'Ebisu',
      latitude: 35.65,
      longitude: 139.71,
      phone: '03-1111-2222',
    );
    await state.saveMyRestaurant(shop);
    await Future<void>.delayed(Duration.zero);
    expect(state.myRestaurant!.review, ReviewStatus.pending);
    expect(state.nearbyRestaurants(query: 'New Curry'), isEmpty);
    expect(state.pendingShops.map((r) => r.id), contains('mine'));

    await state.rejectShop('mine');
    await Future<void>.delayed(Duration.zero);
    expect(state.myRestaurant!.review, ReviewStatus.rejected);
    // Saving again after a rejection sends it back for review.
    await state.saveMyRestaurant(state.myRestaurant!.copyWith(phone: '03-3333-4444'));
    await Future<void>.delayed(Duration.zero);
    expect(state.myRestaurant!.review, ReviewStatus.pending);

    await state.approveShop('mine');
    await Future<void>.delayed(Duration.zero);
    expect(state.nearbyRestaurants(query: 'New Curry').single.isVerified, isTrue);
    state.dispose();
  });

  test('review status survives saving and old data stays visible', () {
    const r = Restaurant(
      id: 'x',
      name: 'A',
      area: 'B',
      latitude: 0,
      longitude: 0,
      review: ReviewStatus.pending,
      phone: '03-1111-2222',
      mapsUrl: 'https://maps.app.goo.gl/a',
    );
    final back = Restaurant.fromJson(r.toJson());
    expect(
      [back.review, back.phone, back.mapsUrl],
      [ReviewStatus.pending, '03-1111-2222', 'https://maps.app.goo.gl/a'],
    );
    expect(Restaurant.fromJson({'id': 'old'}).review, ReviewStatus.approved);
    expect(Restaurant.fromJson({'id': 'odd', 'review': 'hacked'}).review, ReviewStatus.pending);
  });

  test('shop names cannot carry links', () {
    expect(containsLink('Spice Garden'), isFalse);
    expect(containsLink('スパイスガーデン 渋谷店'), isFalse);
    expect(containsLink('Free food at evil.com'), isTrue);
    expect(containsLink('see https://x.y'), isTrue);
    expect(containsLink('www.example'), isTrue);
  });

  test('editing name, place or contact of an approved shop sends it back for review', () async {
    final state = await makeState();
    const shop = Restaurant(
      id: 'mine',
      name: 'Curry Ya',
      area: 'Ebisu',
      latitude: 35.65,
      longitude: 139.71,
      phone: '03-1111-2222',
    );
    await state.saveMyRestaurant(shop);
    await Future<void>.delayed(Duration.zero);
    expect(state.myRestaurant!.createdAt, isNotNull);
    await state.approveShop('mine');
    await Future<void>.delayed(Duration.zero);

    await state.saveMyRestaurant(state.myRestaurant!.copyWith(seats: 30));
    await Future<void>.delayed(Duration.zero);
    expect(state.myRestaurant!.isApproved, isTrue, reason: 'seats are not checked');

    await state.saveMyRestaurant(state.myRestaurant!.copyWith(name: 'Totally Different'));
    await Future<void>.delayed(Duration.zero);
    expect(state.myRestaurant!.review, ReviewStatus.pending);
    expect(state.myRestaurant!.isVerified, isFalse);
    state.dispose();
  });

  test('"Something else" needs a note; notes refuse links and reach the inbox', () async {
    final state = await makeState();
    expect(() => state.reportRestaurant('r1', ReportReason.other), throwsArgumentError);
    expect(
      () => state.reportRestaurant('r1', ReportReason.other, note: 'see scam.example.com'),
      throwsArgumentError,
    );
    expect(
      () => state.reportRestaurant('r1', ReportReason.fake, note: 'x' * (ReportStore.maxNote + 1)),
      throwsArgumentError,
    );
    expect(state.hasReported('r1'), isFalse);
    expect(
      await state.reportRestaurant('r1', ReportReason.other, note: '  Closed\n\n\n\nlast month  '),
      isTrue,
    );
    final report = state.shopReports.single;
    expect(report.note, 'Closed\n\nlast month');
    expect(state.reportedShops.single.shopId, 'r1');
    state.dispose();
  });

  test('cleanReportNote drops hidden control and direction characters', () {
    expect(cleanReportNote('a\u202Eb\u0007c\r\nd'), 'abc\nd');
    expect(checkReportNote(ReportReason.fake, ''), isNull);
    expect(checkReportNote(ReportReason.other, '   '), ReportNoteProblem.missing);
    expect(checkReportNote(ReportReason.other, 'go to www.bad'), ReportNoteProblem.hasLink);
  });

  test('admin can warn, dismiss and delete; the owner sees and clears a warning', () async {
    final state = await makeState(prefs: {'role': 'owner'});
    final shopId = state.nearbyRestaurants().first.id;
    await state.reportRestaurant(shopId, ReportReason.wrongStatus);
    expect(() => state.warnShop(shopId, 'visit https://x.io'), throwsArgumentError);

    await state.warnShop(shopId, 'Please keep seats up to date.');
    await state.warnShop(shopId, 'Second time: seats are still wrong.');
    final warning = state.warningFor(shopId)!;
    expect(warning.count, 2);
    expect(warning.message, 'Second time: seats are still wrong.');
    expect(warning.seenAt, isNull);

    await state.dismissShopReports(shopId);
    expect(state.shopReports, isEmpty);

    await state.setCheckPhoto(shopId, CheckPhoto.permit, Uint8List.fromList([1, 2, 3]));
    await state.deleteShop(shopId);
    await Future<void>.delayed(Duration.zero);
    expect(state.checkPhoto(shopId, CheckPhoto.permit), isNull);
    expect(state.restaurantById(shopId), isNull);
    expect(state.warningFor(shopId), isNull);
    state.dispose();
  });

  test('only the admin can moderate', () async {
    final state = await makeState(isAdmin: false);
    final shopId = state.nearbyRestaurants().first.id;
    await state.warnShop(shopId, 'Hi');
    await state.deleteShop(shopId);
    expect(state.warningFor(shopId), isNull);
    expect(state.restaurantById(shopId), isNotNull);
    state.dispose();
  });

  test('area suggestions match English, kanji and kana starts', () {
    expect(suggestAreas('ita').map((a) => a.en), contains('Itabashi'));
    expect(suggestAreas('ITA').first.en, 'Itabashi');
    expect(suggestAreas('板').map((a) => a.en), contains('Itabashi'));
    expect(suggestAreas('いた').map((a) => a.en), contains('Itabashi'));
    expect(suggestAreas('shin okubo').map((a) => a.en), contains('Shin-Okubo'));
    expect(suggestAreas(''), isEmpty);
    expect(suggestAreas('s').length, lessThanOrEqualTo(6));
  });

  test('delete my data also forgets reports', () async {
    final state = await makeState();
    await state.reportRestaurant('r1', ReportReason.fake);
    await state.deleteCustomerData();
    expect(state.hasReported('r1'), isFalse);
    state.dispose();
  });
}
