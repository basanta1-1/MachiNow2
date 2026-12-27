import 'package:flutter/foundation.dart';

/// Links that open a map app. Plain https links: no API key, no cost, and they
/// open the Google Maps / Apple Maps app when it is installed.
abstract final class MapsLinks {
  /// Directions from wherever the phone is to the restaurant. Without
  /// [walking], the map app picks how to get there (train, car, on foot).
  static Uri googleDirections(double latitude, double longitude, {bool walking = false}) =>
      Uri.https('www.google.com', '/maps/dir/', {
        'api': '1',
        'destination': '$latitude,$longitude',
        if (walking) 'travelmode': 'walking',
      });

  /// Apple Maps directions (nicer on iPhone).
  static Uri appleDirections(double latitude, double longitude, {bool walking = false}) =>
      Uri.https('maps.apple.com', '/', {
        'daddr': '$latitude,$longitude',
        if (walking) 'dirflg': 'w',
      });

  /// Apple Maps on iPhone, Google Maps everywhere else.
  static Uri directions(
    double latitude,
    double longitude, {
    bool walking = false,
    TargetPlatform? platform,
  }) => (platform ?? defaultTargetPlatform) == TargetPlatform.iOS && !kIsWeb
      ? appleDirections(latitude, longitude, walking: walking)
      : googleDirections(latitude, longitude, walking: walking);
}
