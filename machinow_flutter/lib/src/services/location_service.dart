import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// A point on the map.
typedef GeoPoint = ({double latitude, double longitude});

/// Fallback "you are here" when the phone can't tell us: Shibuya Station.
const GeoPoint shibuyaStation = (latitude: 35.6580, longitude: 139.7016);

/// Why we could not get a location, so screens can say something useful.
enum LocationProblem { serviceOff, denied, deniedForever, unavailable }

typedef LocationResult = ({GeoPoint? point, LocationProblem? problem});

/// Reads the phone's position. Wrapped in a class so tests can swap in a fake.
class LocationService {
  const LocationService();

  static const _timeout = Duration(seconds: 10);

  /// [precise]: true when pinning a restaurant (needs street-level accuracy),
  /// false when sorting the customer list (rough is enough, and kinder to
  /// privacy and battery).
  Future<LocationResult> currentPosition({required bool precise}) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return (point: null, problem: LocationProblem.serviceOff);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        return (point: null, problem: LocationProblem.deniedForever);
      }
      if (permission == LocationPermission.denied) {
        return (point: null, problem: LocationProblem.denied);
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: precise ? LocationAccuracy.high : LocationAccuracy.low,
          timeLimit: _timeout,
        ),
      );
      return (
        point: (latitude: position.latitude, longitude: position.longitude),
        problem: null,
      );
    } on Exception catch (e) {
      debugPrint('Location unavailable: $e');
      return (point: null, problem: LocationProblem.unavailable);
    }
  }

  Future<void> openSettings() => Geolocator.openAppSettings();
}
