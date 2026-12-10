import 'dart:math' as math;

import 'restaurant.dart';

/// A latitude and longitude.
typedef LatLng = ({double latitude, double longitude});

/// Reads the shop's position out of a full Google Maps link.
///
/// Understands the place pin (`!3d35.65!4d139.70`), a query
/// (`?q=35.65,139.70`, `destination=`, `ll=`) and, as a last resort, the map
/// centre (`@35.65,139.70,17z`). Short `maps.app.goo.gl` links hide the
/// position behind a redirect; those return null here and are resolved on the
/// server at launch.
LatLng? coordinatesFromMapsLink(String link) {
  // Only the characters the patterns need are decoded. A full decode throws
  // on a broken escape (for example a link cut off in the middle of a
  // Japanese place name), and a bad link must never break a screen.
  final text = link
      .trim()
      .replaceAll(RegExp('%2C', caseSensitive: false), ',')
      .replaceAll(RegExp('%21'), '!')
      .replaceAll(RegExp('%40'), '@')
      .replaceAll(RegExp('%3D', caseSensitive: false), '=');
  final patterns = [
    RegExp(r'!3d(-?\d{1,2}\.\d+)!4d(-?\d{1,3}\.\d+)'),
    RegExp(r'[?&](?:q|query|destination|ll|daddr)=(-?\d{1,2}\.\d+),\s*(-?\d{1,3}\.\d+)'),
    RegExp(r'@(-?\d{1,2}\.\d+),(-?\d{1,3}\.\d+)'),
  ];
  for (final pattern in patterns) {
    final match = pattern.firstMatch(text);
    if (match == null) continue;
    final latitude = double.tryParse(match[1]!);
    final longitude = double.tryParse(match[2]!);
    if (latitude == null || longitude == null) continue;
    if (latitude.abs() > 90 || longitude.abs() > 180) continue;
    return (latitude: latitude, longitude: longitude);
  }
  return null;
}

/// Drops a `%` escape that was cut off at the end of [text] (`...%E3%8`).
String withoutBrokenEscape(String text) => text.replaceFirst(RegExp(r'%[0-9A-Fa-f]?$'), '');

/// Fits a pasted Google Maps link into [maxLength] characters.
///
/// Links to places with Japanese names can be very long. Cutting them off
/// would lose the pin, so a long link is replaced by a short one that points
/// at the same spot.
String compactMapsLink(String link, {int maxLength = Restaurant.maxMapsUrlLength}) {
  final text = link.trim();
  if (text.length <= maxLength) return withoutBrokenEscape(text);
  final point = coordinatesFromMapsLink(text);
  if (point != null) {
    return 'https://www.google.com/maps/search/?api=1&query=${point.latitude},${point.longitude}';
  }
  return withoutBrokenEscape(text.substring(0, maxLength));
}

/// True for short share links whose position can't be read on the phone.
bool isShortMapsLink(String link) {
  final host = Uri.tryParse(link.trim())?.host.toLowerCase() ?? '';
  return host == 'maps.app.goo.gl' || host == 'goo.gl';
}

/// Straight-line distance in metres.
double metersBetween(LatLng a, LatLng b) {
  const earthRadius = 6371000.0;
  double rad(double degrees) => degrees * math.pi / 180;
  final dLat = rad(b.latitude - a.latitude);
  final dLng = rad(b.longitude - a.longitude);
  final h =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(a.latitude)) * math.cos(rad(b.latitude)) * math.pow(math.sin(dLng / 2), 2);
  return 2 * earthRadius * math.asin(math.min(1, math.sqrt(h)));
}

/// How far the pin may be from the Maps listing before it looks wrong.
/// GUESS: 150 m covers GPS drift indoors and big buildings.
const maxPinDriftMeters = 150.0;

/// Things the admin should look at twice before approving a shop.
enum ReviewFlag {
  noMapsLink,
  pinFarFromMaps,
  shortLinkUnchecked,
  phoneUsedByAnotherShop,
  mobilePhone,
  noPermit,
  noStorefrontPhoto,
  sameNameNearby,
}

/// Red flags for [shop], compared with the other shops in [all].
///
/// None of these proves a shop is fake; they tell the admin where to look.
/// The final check is still a phone call to the number on the Google Maps
/// listing.
List<ReviewFlag> reviewFlags(
  Restaurant shop,
  Iterable<Restaurant> all, {
  required bool hasPermitPhoto,
  required bool hasStorefrontPhoto,
}) {
  final flags = <ReviewFlag>[];
  final link = shop.mapsUrl.trim();
  if (link.isEmpty) {
    flags.add(ReviewFlag.noMapsLink);
  } else {
    final fromLink = coordinatesFromMapsLink(link);
    if (fromLink == null) {
      if (isShortMapsLink(link)) flags.add(ReviewFlag.shortLinkUnchecked);
    } else if (metersBetween(fromLink, (latitude: shop.latitude, longitude: shop.longitude)) >
        maxPinDriftMeters) {
      flags.add(ReviewFlag.pinFarFromMaps);
    }
  }
  final digits = phoneDigits(shop.phone);
  final others = all.where((r) => r.id != shop.id);
  if (digits.isNotEmpty && others.any((r) => phoneDigits(r.phone) == digits)) {
    flags.add(ReviewFlag.phoneUsedByAnotherShop);
  }
  if (isMobileNumber(shop.phone)) flags.add(ReviewFlag.mobilePhone);
  if (shop.permitNumber.trim().isEmpty && !hasPermitPhoto) flags.add(ReviewFlag.noPermit);
  if (!hasStorefrontPhoto) flags.add(ReviewFlag.noStorefrontPhoto);
  final name = shop.name.trim().toLowerCase();
  final here = (latitude: shop.latitude, longitude: shop.longitude);
  if (others.any(
    (r) =>
        r.name.trim().toLowerCase() == name &&
        metersBetween(here, (latitude: r.latitude, longitude: r.longitude)) < 1000,
  )) {
    flags.add(ReviewFlag.sameNameNearby);
  }
  return flags;
}

String phoneDigits(String phone) {
  var digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
  // +81 3-1234-5678 and 03-1234-5678 are the same number.
  if (digits.startsWith('81') && phone.trim().startsWith('+')) digits = '0${digits.substring(2)}';
  return digits;
}

/// Japanese mobile numbers (070, 080, 090). Shops usually list a landline,
/// so a mobile number is worth a call.
bool isMobileNumber(String phone) => RegExp(r'^0[789]0').hasMatch(phoneDigits(phone));
