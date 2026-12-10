import 'package:flutter/foundation.dart';

/// Links that open a map app. Plain https links: no API key, no cost, and they
/// open the Google Maps / Apple Maps app when it is installed.
abstract final class MapsLinks {
  /// Walking directions from wherever the phone is to the restaurant.
  static Uri googleDirections(double latitude, double longitude) =>
      Uri.https('www.google.com', '/maps/dir/', {
        'api': '1',
        'destination': '$latitude,$longitude',
        'travelmode': 'walking',
      });

  /// Apple Maps walking directions (nicer on iPhone).
  static Uri appleDirections(double latitude, double longitude) => Uri.https(
    'maps.apple.com',
    '/',
    {'daddr': '$latitude,$longitude', 'dirflg': 'w'},
  );

  /// Apple Maps on iPhone, Google Maps everywhere else.
  static Uri directions(
    double latitude,
    double longitude, {
    TargetPlatform? platform,
  }) => (platform ?? defaultTargetPlatform) == TargetPlatform.iOS && !kIsWeb
      ? appleDirections(latitude, longitude)
      : googleDirections(latitude, longitude);
}
