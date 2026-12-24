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

  static const _timeout = Duration(seconds: 15);

  /// Leaves time to read and answer the permission question.
  static const _promptTimeout = Duration(seconds: 60);

  /// [precise]: true when pinning a restaurant (needs street-level accuracy),
  /// false when sorting the customer list (rough is enough, and kinder to
  /// privacy and battery).
  Future<LocationResult> currentPosition({required bool precise}) async {
    if (kIsWeb) return _fromBrowser(precise: precise);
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
      return (point: (latitude: position.latitude, longitude: position.longitude), problem: null);
    } on Exception catch (e) {
      debugPrint('Location unavailable: $e');
      return (point: null, problem: LocationProblem.unavailable);
    }
  }

  /// Browsers ask for permission as part of reading the position.
  ///
  /// The limit is kept here because geolocator_web passes its own to the
  /// browser in microseconds, which the browser reads as milliseconds: ten
  /// seconds becomes almost three hours and the app waits for ever.
  Future<LocationResult> _fromBrowser({required bool precise}) async {
    LocationResult failed(LocationProblem problem) => (point: null, problem: problem);
    try {
      final before = await _browserPermission();
      if (before == LocationPermission.deniedForever) return failed(LocationProblem.deniedForever);
      final position = await Geolocator.getCurrentPosition(
        locationSettings: WebSettings(
          accuracy: precise ? LocationAccuracy.high : LocationAccuracy.low,
          maximumAge: precise ? Duration.zero : const Duration(minutes: 2),
        ),
      ).timeout(before == LocationPermission.whileInUse ? _timeout : _promptTimeout);
      return (point: (latitude: position.latitude, longitude: position.longitude), problem: null);
    } on PermissionDeniedException {
      // Closing the question is not the same as blocking the site.
      final blocked = await _browserPermission() == LocationPermission.deniedForever;
      return failed(blocked ? LocationProblem.deniedForever : LocationProblem.denied);
    } catch (e) {
      debugPrint('Location unavailable: $e');
      return failed(LocationProblem.unavailable);
    }
  }

  /// Null in browsers that can't say (older Safari).
  Future<LocationPermission?> _browserPermission() async {
    try {
      return await Geolocator.checkPermission().timeout(const Duration(seconds: 3));
    } catch (_) {
      return null;
    }
  }

  /// A web page can't open the browser's settings.
  bool get canOpenSettings => !kIsWeb;

  Future<void> openSettings() => Geolocator.openAppSettings();
}
