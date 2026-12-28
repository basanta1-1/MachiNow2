import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/restaurant_repository.dart';
import '../data/insights_store.dart';
import '../data/report_store.dart';
import '../domain/restaurant.dart';
import '../services/location_service.dart';
import '../services/maps_links.dart';
import '../services/share_service.dart';
import '../state/app_state.dart';
import '../text/texts.dart';
import '../theme/app_theme.dart';

/// How long to wait for the server before saying that a save is still on its
/// way. Offline, Firestore keeps the change and sends it later.
const _slowSave = Duration(seconds: 8);

/// Runs [save] and always tells the person when it did not work: [failed], or
/// that it is still waiting for a connection. Says [done] when it did work.
Future<bool> saveWithFeedback(
  BuildContext context,
  Future<void> Function() save, {
  String? done,
  String? failed,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  void say(String message, {bool problem = false}) {
    if (!messenger.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: Duration(seconds: problem ? 8 : 4),
          content: Text(message),
        ),
      );
  }

  final slow = Timer(_slowSave, () => say(l10n.saveWaiting, problem: true));
  try {
    await save();
    if (done != null) say(done);
    return true;
  } on Exception catch (e) {
    debugPrint('Not saved: $e');
    say(switch (e) {
      ShopChangedException() => l10n.shopChangedMeanwhile,
      StatusChangedException() => l10n.statusChangedMeanwhile,
      _ => failed ?? l10n.setupNotSaved,
    }, problem: true);
    return false;
  } finally {
    slow.cancel();
  }
}

/// Actions used from more than one screen, with their snackbars.
abstract final class RestaurantActions {
  /// Saves or un-saves a restaurant. Alerts are separate: [toggleNotify].
  static Future<void> toggleSave(BuildContext context, AppState state, Restaurant r) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final wasSaved = state.isSaved(r.id);
    await state.setSaved(r.id, on: !wasSaved);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(wasSaved ? l10n.unsavedToast(r.name) : l10n.savedToast(r.name))),
      );
  }

  /// Turns the seats-free alert for a restaurant on or off.
  static Future<void> toggleNotify(BuildContext context, AppState state, Restaurant r) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final wasOn = state.isNotifying(r.id);
    await state.setNotify(r.id, on: !wasOn);
    final mutedInSettings = !wasOn && !state.seatAlertsOn;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            wasOn
                ? l10n.stoppedNotifying(r.name)
                : mutedInSettings
                ? l10n.notifyButOff
                : l10n.willNotify(r.name),
          ),
          persist: false,
          action: mutedInSettings
              ? SnackBarAction(label: l10n.turnOn, onPressed: () => state.setSeatAlertsOn(true))
              : null,
        ),
      );
  }

  /// "Use my location": always ends with a message, whether it worked or not.
  static Future<void> locate(BuildContext context, AppState state) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final japanese = context.isJapanese;
    final problem = await state.locateCustomer();
    final area = state.customerArea;
    final message = switch (problem) {
      null when area != null => l10n.locationFoundNear(japanese ? area.ja : area.en),
      null => l10n.locationFound,
      LocationProblem.deniedForever =>
        state.canOpenLocationSettings ? l10n.locationBlockedApp : l10n.locationBlockedWeb,
      _ when state.usingRealLocation => l10n.locationNotUpdated,
      LocationProblem.denied => l10n.locationDenied,
      LocationProblem.serviceOff => l10n.locServiceOff,
      LocationProblem.unavailable => l10n.locationNotFound,
    };
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: Duration(seconds: problem == null ? 4 : 8),
          content: Text(message),
          persist: false,
          action: problem == LocationProblem.deniedForever && state.canOpenLocationSettings
              ? SnackBarAction(label: l10n.navSettings, onPressed: state.openLocationSettings)
              : null,
        ),
      );
  }

  /// Text a friend gets: live status plus a Google Maps link, which opens on
  /// any phone (the app link comes once MachiNow has its own domain).
  static String shareText(AppLocalizations l10n, Restaurant r, DateTime now) {
    final link = MapsLinks.googleDirections(r.latitude, r.longitude).toString();
    // Generated parameters are in alphabetical order: area, link, name, status.
    return l10n.shareRestaurantText(r.area, link, r.name, statusLabel(l10n, r.statusAt(now)));
  }

  static Future<void> shareRestaurant(BuildContext context, AppState state, Restaurant r) {
    state.recordInsight(r.id, InsightKind.share);
    return shareTextAndConfirm(context, state, shareText(context.l10n, r, state.now));
  }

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

  /// Asks why, then files a report. One report per shop per phone.
  static Future<void> report(BuildContext context, AppState state, Restaurant r) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    if (state.hasReported(r.id)) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.reportAlready)));
      return;
    }
    final picked = await showModalBottomSheet<({ReportReason reason, String note})>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _ReportSheet(restaurantName: r.name),
    );
    if (picked == null) return;
    String message;
    try {
      final filed = await state.reportRestaurant(r.id, picked.reason, note: picked.note);
      message = filed ? l10n.reportThanks : l10n.reportAlready;
    } on Exception {
      message = l10n.sendFailed;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

/// What distances are measured from, in a few words.
String locationLabel(BuildContext context, AppState state) {
  final l10n = context.l10n;
  if (!state.usingRealLocation) return l10n.settingsLocationOff;
  final area = state.customerArea;
  return area == null ? l10n.settingsLocationOn : l10n.youAreNear(areaName(context, area));
}

/// Bottom sheet: pick a reason, optionally say more. "Something else" needs
/// a note, so the admin knows what to check.
class _ReportSheet extends StatefulWidget {
  const _ReportSheet({required this.restaurantName});

  final String restaurantName;

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  final _note = TextEditingController();
  final _noteFocus = FocusNode();
  ReportReason? _reason;
  ReportNoteProblem? _problem;

  @override
  void dispose() {
    _note.dispose();
    _noteFocus.dispose();
    super.dispose();
  }

  void _pick(ReportReason reason) {
    setState(() {
      _reason = reason;
      _problem = null;
    });
    if (reason.needsNote) _noteFocus.requestFocus();
  }

  void _send() {
    final reason = _reason;
    if (reason == null) return;
    final problem = checkReportNote(reason, _note.text);
    if (problem != null) {
      setState(() => _problem = problem);
      _noteFocus.requestFocus();
      return;
    }
    Navigator.pop(context, (reason: reason, note: cleanReportNote(_note.text)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final reason = _reason;
    final error = switch (_problem) {
      ReportNoteProblem.missing => l10n.reportNoteMissing,
      ReportNoteProblem.tooLong => l10n.reportNoteTooLong,
      ReportNoteProblem.hasLink => l10n.reportNoteHasLink,
      null => null,
    };
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Insets.xl, 0, Insets.xl, Insets.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: palette.brandSoft,
                    child: Icon(Icons.flag_rounded, color: context.palette.brand),
                  ),
                  const SizedBox(width: Insets.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.reportTitle,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          widget.restaurantName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: palette.inkMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Insets.lg),
              for (final option in ReportReason.values) ...[
                _ReasonTile(
                  icon: reportReasonIcon(option),
                  label: reportReasonLabel(l10n, option),
                  selected: option == reason,
                  onTap: () => _pick(option),
                ),
                const SizedBox(height: Insets.sm),
              ],
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: reason == null
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(top: Insets.sm),
                        child: TextField(
                          controller: _note,
                          focusNode: _noteFocus,
                          maxLength: ReportStore.maxNote,
                          minLines: 3,
                          maxLines: 5,
                          keyboardType: TextInputType.multiline,
                          textCapitalization: TextCapitalization.sentences,
                          onChanged: (_) {
                            if (_problem != null) setState(() => _problem = null);
                          },
                          decoration: InputDecoration(
                            labelText: reason.needsNote
                                ? l10n.reportNoteRequired
                                : l10n.reportNoteOptional,
                            hintText: l10n.reportNoteHint,
                            hintMaxLines: 2,
                            alignLabelWithHint: true,
                            errorText: error,
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: Insets.sm),
              Row(
                children: [
                  Icon(Icons.lock_outline_rounded, size: 16, color: palette.inkFaint),
                  const SizedBox(width: Insets.xs + 2),
                  Expanded(
                    child: Text(
                      l10n.reportPrivate,
                      style: TextStyle(color: palette.inkFaint, fontSize: 12.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Insets.lg),
              FilledButton.icon(
                onPressed: reason == null ? null : _send,
                icon: const Icon(Icons.send_rounded),
                label: Text(l10n.reportSend),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One reason, as a tappable card that fills in brand colors when picked.
class _ReasonTile extends StatelessWidget {
  const _ReasonTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final accent = selected ? palette.brandDark : palette.inkMuted;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      child: Material(
        color: selected ? palette.brandSoft : palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Corners.md),
          side: BorderSide(
            color: selected ? context.palette.brand : palette.line,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.lg, vertical: Insets.md + 2),
            child: Row(
              children: [
                Icon(icon, size: 22, color: accent),
                const SizedBox(width: Insets.md),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: palette.ink,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                Icon(
                  selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                  size: 22,
                  color: selected ? context.palette.brand : palette.line,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

IconData reportReasonIcon(ReportReason reason) => switch (reason) {
  ReportReason.fake => Icons.storefront_rounded,
  ReportReason.wrongPlace => Icons.wrong_location_rounded,
  ReportReason.wrongStatus => Icons.event_seat_rounded,
  ReportReason.other => Icons.edit_note_rounded,
};

String reportReasonLabel(AppLocalizations l10n, ReportReason reason) => switch (reason) {
  ReportReason.fake => l10n.reportFake,
  ReportReason.wrongPlace => l10n.reportWrongPlace,
  ReportReason.wrongStatus => l10n.reportWrongStatus,
  ReportReason.other => l10n.reportOther,
};
