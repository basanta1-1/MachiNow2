import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/app.dart';
import 'src/data/local_restaurant_repository.dart';
import 'src/data/insights_store.dart';
import 'src/data/photo_store.dart';
import 'src/data/post_store.dart';
import 'src/data/report_store.dart';
import 'src/data/session_store.dart';
import 'src/data/support_store.dart';
import 'src/state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final state = AppState(
    // Swap this line for a server-backed repository when Firebase is added.
    repository: LocalRestaurantRepository(prefs),
    session: SessionStore(prefs),
    photos: PhotoStore(prefs),
    reports: ReportStore(prefs),
    posts: PostStore(prefs),
    insights: InsightsStore(prefs),
    support: SupportStore(prefs),
  );
  runApp(MachiNowApp(state: state));
}
