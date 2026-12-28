import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/app.dart';
import 'src/data/insights_store.dart';
import 'src/data/local_restaurant_repository.dart';
import 'src/data/photo_store.dart';
import 'src/data/post_store.dart';
import 'src/data/report_store.dart';
import 'src/data/restaurant_repository.dart';
import 'src/data/session_store.dart';
import 'src/data/support_store.dart';
import 'src/firebase/firebase_account_service.dart';
import 'src/firebase/firebase_options.dart';
import 'src/firebase/firestore_live_stores.dart';
import 'src/firebase/firestore_photo_store.dart';
import 'src/firebase/firestore_post_store.dart';
import 'src/firebase/firestore_restaurant_repository.dart';
import 'src/services/account_service.dart';
import 'src/services/server_clock.dart';
import 'src/state/app_state.dart';

/// `--dart-define=MACHINOW_BACKEND=firebase` builds the live app. Without it
/// the app keeps everything on the phone (the preview and the tests).
const _backend = String.fromEnvironment('MACHINOW_BACKEND');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final (prefs, _) = await (
    SharedPreferences.getInstance(),
    _backend == 'firebase'
        ? Firebase.initializeApp(options: MachiNowFirebaseOptions.currentPlatform)
        : Future<void>.value(),
  ).wait;

  AccountService? account;
  FirebaseAccountService? live;
  ServerClock? clock;
  RestaurantRepository repository = LocalRestaurantRepository(prefs);
  var posts = PostStore(prefs);
  var photos = PhotoStore(prefs);
  var support = SupportStore(prefs);
  var reports = ReportStore(prefs);
  var insights = InsightsStore(prefs);
  if (_backend == 'firebase') {
    live = FirebaseAccountService(FirebaseAuth.instance, FirebaseFirestore.instance);
    account = live;
    clock = ServerClock(live.serverTime);
    repository = FirestoreRestaurantRepository(FirebaseFirestore.instance, live, ready: live.ready);
    posts = FirestorePostStore(
      prefs,
      FirebaseFirestore.instance,
      ready: live.ready,
      clock: clock.now,
    );
    photos = FirestorePhotoStore(prefs, FirebaseFirestore.instance, () => live?.uid);
    support = FirestoreSupportStore(prefs, FirebaseFirestore.instance, live);
    reports = FirestoreReportStore(prefs, FirebaseFirestore.instance, live);
    insights = FirestoreInsightsStore(prefs, FirebaseFirestore.instance, clock: clock.now);
  }

  if (account != null) ErrorWidget.builder = _errorCard;

  final state = AppState(
    repository: repository,
    account: account,
    isAdmin: account == null && const bool.fromEnvironment('MACHINOW_ADMIN_PREVIEW'),
    session: SessionStore(prefs),
    photos: photos,
    reports: reports,
    posts: posts,
    insights: insights,
    support: support,
    clock: clock?.now,
  );
  if ((live, clock) case (final account?, final clock?)) {
    Future<void> correct() async {
      final before = clock.now();
      await account.ready;
      await clock.syncIfNeeded();
      // Everything is drawn again twice a minute anyway.
      if (clock.now().difference(before).abs() > const Duration(minutes: 1)) state.refresh();
    }

    unawaited(correct());
    Timer.periodic(const Duration(minutes: 1), (_) => correct());
    AppLifecycleListener(onResume: correct);
  }
  // Japanese screens wait for their font; everyone else sees the app first.
  final language =
      state.languageCode ?? WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  if (language == 'ja') await _japaneseFont(500);
  runApp(MachiNowApp(state: state));
  await WidgetsBinding.instance.endOfFrame;
  // Shop names can be Japanese in any language, but the bold weight is only
  // worth its megabyte on Japanese screens.
  await _japaneseFont(language == 'ja' ? 700 : 500);
}

/// Loads the Japanese font next to the app instead of before it. It is a
/// megabyte, and declaring it under `fonts:` makes the web page stay empty
/// until it has arrived. Text redraws by itself once it is here.
Future<void> _japaneseFont(int weight) async {
  try {
    final font = FontLoader('ZenKakuJP')
      ..addFont(rootBundle.load('assets/fonts/ZenKakuJP-$weight.ttf'));
    await font.load();
  } catch (e) {
    debugPrint('Japanese font not loaded: $e');
  }
}

/// In release builds Flutter paints a part that failed to draw as a plain
/// grey box. The live app shows a short reason instead, so a screenshot is
/// enough to report the problem.
Widget _errorCard(FlutterErrorDetails details) {
  final reason = details.exceptionAsString();
  return Directionality(
    textDirection: TextDirection.ltr,
    child: ColoredBox(
      color: const Color(0xFFFDECEA),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          'This part could not be shown. Please send a screenshot to support.\n'
          '${reason.length > 300 ? reason.substring(0, 300) : reason}',
          style: const TextStyle(color: Color(0xFF7A1C14), fontSize: 12),
        ),
      ),
    ),
  );
}
