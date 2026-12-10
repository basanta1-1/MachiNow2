import 'package:machinow/src/data/local_restaurant_repository.dart';
import 'package:machinow/src/data/session_store.dart';
import 'package:machinow/src/services/location_service.dart';
import 'package:machinow/src/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

final testNow = DateTime(2026, 12, 10, 12, 30);

/// Location that answers instantly, so tests never touch real GPS.
class FakeLocation extends LocationService {
  const FakeLocation([this.result = (point: shibuyaStation, problem: null)]);

  final LocationResult result;

  @override
  Future<LocationResult> currentPosition({required bool precise}) async => result;

  @override
  Future<void> openSettings() async {}
}

Future<AppState> makeState({
  Map<String, Object> prefs = const {},
  LocationService location = const FakeLocation(),
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final sharedPrefs = await SharedPreferences.getInstance();
  final state = AppState(
    repository: LocalRestaurantRepository(sharedPrefs, clock: () => testNow),
    session: SessionStore(sharedPrefs),
    location: location,
    clock: () => testNow,
  );
  // Let the repository emit its first list.
  await Future<void>.delayed(Duration.zero);
  return state;
}
