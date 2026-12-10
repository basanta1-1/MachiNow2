import 'package:material_ui/material_ui.dart';

import '../data/report_store.dart';
import '../domain/restaurant.dart';
import '../services/maps_links.dart';
import '../services/share_service.dart';
import '../state/app_state.dart';
import '../text/texts.dart';

/// Actions used from more than one screen, with their snackbars.
abstract final class RestaurantActions {
  /// Saves or un-saves a restaurant. Saving also turns on its seat alerts.
  static Future<void> toggleSave(
    BuildContext context,
    AppState state,
    Restaurant r,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final wasSaved = state.isFollowing(r.id);
    await state.setFollowing(r.id, follow: !wasSaved);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            wasSaved ? l10n.stoppedFollowing(r.name) : l10n.willNotify(r.name),
          ),
        ),
      );
  }

  /// Text a friend gets: live status plus a Google Maps link, which opens on
  /// any phone (the app link comes once MachiNow has its own domain).
  static String shareText(AppLocalizations l10n, Restaurant r, DateTime now) {
    final link = MapsLinks.googleDirections(r.latitude, r.longitude).toString();
    // Generated parameters are in alphabetical order: area, link, name, status.
    return l10n.shareRestaurantText(
      r.area,
      link,
      r.name,
      statusLabel(l10n, r.statusAt(now)),
    );
  }

  static Future<void> shareRestaurant(
    BuildContext context,
    AppState state,
    Restaurant r,
  ) => shareTextAndConfirm(
    context,
    state,
    shareText(context.l10n, r, state.now),
  );

  /// Shares [text]; on the web, where it is copied instead, says so.
  static Future<void> shareTextAndConfirm(
    BuildContext context,
    AppState state,
    String text,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final outcome = await state.share(text);
    if (outcome == ShareOutcome.copied) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.shareCopied)));
    }
  }

  /// Asks why, then files a report. One report per shop per phone.
  static Future<void> report(
    BuildContext context,
    AppState state,
    Restaurant r,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    if (state.hasReported(r.id)) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.reportAlready)));
      return;
    }
    final reason = await showModalBottomSheet<ReportReason>(
      context: context,
      showDragHandle: true,
      builder: (context) => _ReportSheet(restaurantName: r.name),
    );
    if (reason == null) return;
    final filed = await state.reportRestaurant(r.id, reason);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(filed ? l10n.reportThanks : l10n.reportAlready)),
      );
  }
}

class _ReportSheet extends StatefulWidget {
  const _ReportSheet({required this.restaurantName});

  final String restaurantName;

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  ReportReason? _reason;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labels = {
      ReportReason.fake: l10n.reportFake,
      ReportReason.wrongPlace: l10n.reportWrongPlace,
      ReportReason.wrongStatus: l10n.reportWrongStatus,
      ReportReason.other: l10n.reportOther,
    };
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.reportTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(widget.restaurantName),
            const SizedBox(height: 8),
            RadioGroup<ReportReason>(
              groupValue: _reason,
              onChanged: (value) => setState(() => _reason = value),
              child: Column(
                children: [
                  for (final entry in labels.entries)
                    RadioListTile<ReportReason>(
                      contentPadding: EdgeInsets.zero,
                      value: entry.key,
                      title: Text(entry.value),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _reason == null
                  ? null
                  : () => Navigator.pop(context, _reason),
              child: Text(l10n.reportSend),
            ),
          ],
        ),
      ),
    );
  }
}
