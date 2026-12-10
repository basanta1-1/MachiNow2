import 'package:material_ui/material_ui.dart';

import '../domain/restaurant.dart';
import '../services/maps_links.dart';
import '../services/share_service.dart';
import '../state/app_state.dart';
import '../text/texts.dart';

/// Actions used from more than one screen, with their snackbars.
abstract final class RestaurantActions {
  /// Saves or un-saves a restaurant. Saving also turns on its seat alerts.
  static Future<void> toggleSave(BuildContext context, AppState state, Restaurant r) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final wasSaved = state.isFollowing(r.id);
    await state.setFollowing(r.id, follow: !wasSaved);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(wasSaved ? l10n.stoppedFollowing(r.name) : l10n.willNotify(r.name))),
      );
  }

  /// Text a friend gets: live status plus a Google Maps link, which opens on
  /// any phone (the app link comes once MachiNow has its own domain).
  static String shareText(AppLocalizations l10n, Restaurant r, DateTime now) {
    final link = MapsLinks.googleDirections(r.latitude, r.longitude).toString();
    // Generated parameters are in alphabetical order: area, link, name, status.
    return l10n.shareRestaurantText(r.area, link, r.name, statusLabel(l10n, r.statusAt(now)));
  }

  static Future<void> shareRestaurant(BuildContext context, AppState state, Restaurant r) =>
      shareTextAndConfirm(context, state, shareText(context.l10n, r, state.now));

  /// Shares [text]; on the web, where it is copied instead, says so.
  static Future<void> shareTextAndConfirm(BuildContext context, AppState state, String text) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final outcome = await state.share(text);
    if (outcome == ShareOutcome.copied) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.shareCopied)));
    }
  }
}
