import 'package:flutter_test/flutter_test.dart';
import 'package:machinow/src/domain/restaurant.dart';
import 'package:machinow/src/firebase/firestore_restaurant_repository.dart';

const _shop = Restaurant(
  id: 'owner',
  name: 'Everest Momo',
  area: 'Shibuya',
  latitude: 35.66,
  longitude: 139.7,
  phone: '03-5555-0101',
  permitNumber: '第12345号',
);

void main() {
  test('the public document has no phone or permit number', () {
    final data = publicShopData(_shop);
    expect([data['phone'], data['permitNumber']], ['', '']);
    expect(data.values.join(), isNot(contains('5555')));
  });

  test('the phone number is public only when the owner shows it', () {
    final data = publicShopData(_shop.copyWith(showPhone: true));
    expect([data['phone'], data['permitNumber']], ['03-5555-0101', '']);
  });

  test('owner and admin get the private details back', () {
    final seenByGuest = Restaurant.fromJson(publicShopData(_shop));
    expect(withContact(seenByGuest, null).phone, isEmpty);
    final contact = ShopContact.fromJson(ShopContact.of(_shop).toJson());
    final seenByOwner = withContact(seenByGuest, contact);
    expect([seenByOwner.phone, seenByOwner.permitNumber], [_shop.phone, _shop.permitNumber]);
    expect(changesCheckedDetails(_shop, seenByOwner), isFalse);
  });

  test('an unreadable contact never hides what the document has', () {
    expect(withContact(_shop, ShopContact.fromJson(const {'phone': 3})).phone, _shop.phone);
  });
}
