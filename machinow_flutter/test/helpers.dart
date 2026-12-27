import 'dart:convert';
import 'dart:typed_data';

import 'package:machinow/src/data/local_restaurant_repository.dart';
import 'package:machinow/src/data/insights_store.dart';
import 'package:machinow/src/data/photo_store.dart';
import 'package:machinow/src/data/post_store.dart';
import 'package:machinow/src/data/report_store.dart';
import 'package:machinow/src/services/photo_picker.dart';
import 'package:machinow/src/data/restaurant_repository.dart';
import 'package:machinow/src/data/session_store.dart';
import 'package:machinow/src/data/support_store.dart';
import 'package:machinow/src/services/account_service.dart';
import 'package:machinow/src/services/location_service.dart';
import 'package:machinow/src/services/share_service.dart';
import 'package:machinow/src/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Thursday 10 December 2026, 21:30 in Tokyo, whatever the computer's time zone.
final testNow = DateTime.utc(2026, 12, 10, 12, 30).toLocal();

/// Location that answers instantly, so tests never touch real GPS.
class FakeLocation extends LocationService {
  const FakeLocation([this.result = (point: shibuyaStation, problem: null)]);

  final LocationResult result;

  @override
  Future<LocationResult> currentPosition({required bool precise}) async => result;

  @override
  bool get canOpenSettings => true;

  @override
  Future<void> openSettings() async {}
}

Future<AppState> makeState({
  Map<String, Object> prefs = const {},
  LocationService location = const FakeLocation(),
  ShareService share = const ShareService(),
  bool isAdmin = true,
  AccountService? account,
  RestaurantRepository? repository,
  PhotoPicker picker = const FakePicker(),
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final sharedPrefs = await SharedPreferences.getInstance();
  final state = AppState(
    repository: repository ?? LocalRestaurantRepository(sharedPrefs, clock: () => testNow),
    session: SessionStore(sharedPrefs),
    photos: PhotoStore(sharedPrefs),
    reports: ReportStore(sharedPrefs),
    posts: PostStore(sharedPrefs, clock: () => testNow),
    insights: InsightsStore(sharedPrefs, clock: () => testNow),
    support: SupportStore(sharedPrefs),
    location: location,
    share: share,
    picker: picker,
    isAdmin: isAdmin,
    account: account,
    clock: () => testNow,
  );
  // Let the repository emit its first list.
  await Future<void>.delayed(Duration.zero);
  return state;
}

/// Records what would have been shared instead of opening a share sheet.
class FakeShare extends ShareService {
  FakeShare();

  final List<String> sent = [];

  @override
  Future<ShareOutcome> share(String text) async {
    sent.add(text);
    return ShareOutcome.shared;
  }
}

/// "Picks" a tiny photo instead of opening the gallery.
class FakePicker extends PhotoPicker {
  const FakePicker();

  @override
  Future<Uint8List?> pick() async => base64Decode(tinyPng);
}

/// A real 1x1 PNG, so photo previews decode in widget tests.
const tinyPng =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGO4GaIFAANhAVi2nTDqAAAAAElFTkSuQmCC';
