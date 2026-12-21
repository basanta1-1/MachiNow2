import 'package:material_ui/material_ui.dart';

import '../../data/report_store.dart';
import '../../domain/restaurant.dart';
import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/actions.dart';
import '../../widgets/common.dart';

/// Admin: every report about one shop, and what to do about it: warn the
/// owner, hide the shop until it is reviewed again, delete it, or dismiss the
/// reports when the shop is fine.
class ReportedShopScreen extends StatelessWidget {
  const ReportedShopScreen({super.key, required this.state, required this.shopId});

  final AppState state;
  final String shopId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.inboxShopReports)),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final shop = state.restaurantById(shopId);
          final reports = [
            for (final r in state.shopReports)
              if (r.restaurantId == shopId) r,
          ];
          final warning = state.warningFor(shopId);
          return ListView(
            padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.lg, Insets.lg, Insets.xxl),
            children: [
              _ShopHeader(shop: shop, reportCount: reports.length),
              if (warning != null) ...[
                const SizedBox(height: Insets.md),
                _WarningSummary(state: state, warning: warning),
              ],
              const SizedBox(height: Insets.lg),
              if (shop != null) ...[
                FilledButton.icon(
                  onPressed: () => _warn(context, reports),
                  icon: const Icon(Icons.warning_amber_rounded),
                  label: Text(l10n.modWarnOwner),
                ),
                const SizedBox(height: Insets.sm),
                if (shop.review == ReviewStatus.approved)
                  OutlinedButton.icon(
                    onPressed: () => _hide(context, shop),
                    icon: const Icon(Icons.visibility_off_rounded),
                    label: Text(l10n.modHide),
                  ),
              ],
              if (reports.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: () => _dismiss(context),
                  icon: const Icon(Icons.done_all_rounded),
                  label: Text(l10n.modDismiss),
                ),
              if (shop != null)
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
                  onPressed: () => _delete(context, shop),
                  icon: const Icon(Icons.delete_forever_rounded),
                  label: Text(l10n.modDelete),
                ),
              const SizedBox(height: Insets.lg),
              if (reports.isNotEmpty) SectionLabel(l10n.modReportsLabel(reports.length)),
              for (final r in reports) ...[
                _ReportCard(state: state, report: r),
                const SizedBox(height: Insets.sm),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _warn(BuildContext context, List<ShopReport> reports) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final message = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _WarnSheet(initial: _suggestedWarning(l10n, reports)),
    );
    if (message == null) return;
    String result;
    try {
      await state.warnShop(shopId, message);
      result = l10n.modWarnSent;
    } on Exception {
      result = l10n.sendFailed;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(result)));
  }

  Future<void> _hide(BuildContext context, Restaurant shop) async {
    final l10n = context.l10n;
    final ok = await _confirm(
      context,
      l10n.modHideTitle(shop.name),
      l10n.modHideBody,
      l10n.modHide,
    );
    if (!ok || !context.mounted) return;
    await _run(context, () => state.hideShop(shopId), l10n.modHidden);
  }

  Future<void> _dismiss(BuildContext context) async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final done = await _run(context, () => state.dismissShopReports(shopId), l10n.modDismissed);
    if (done) navigator.pop();
  }

  Future<void> _delete(BuildContext context, Restaurant shop) async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final ok = await _confirm(
      context,
      l10n.modDeleteTitle(shop.name),
      l10n.modDeleteBody,
      l10n.modDelete,
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final done = await _run(context, () => state.deleteShop(shopId), l10n.modDeleted);
    if (done) navigator.pop();
  }

  /// Runs [action], then says [success] or that it failed.
  Future<bool> _run(BuildContext context, Future<void> Function() action, String success) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.sendFailed;
    var done = true;
    try {
      await action();
    } on Exception {
      done = false;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(done ? success : failed)));
    return done;
  }

  static Future<bool> _confirm(
    BuildContext context,
    String title,
    String body,
    String action, {
    bool destructive = false,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error)
                : null,
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok ?? false;
  }
}

/// A starting text for the warning, from the most common reason.
String _suggestedWarning(AppLocalizations l10n, List<ShopReport> reports) {
  final counts = <ReportReason, int>{};
  for (final r in reports) {
    counts[r.reason] = (counts[r.reason] ?? 0) + 1;
  }
  final top = counts.entries.fold<MapEntry<ReportReason, int>?>(
    null,
    (best, e) => best == null || e.value > best.value ? e : best,
  );
  return switch (top?.key) {
    ReportReason.fake => l10n.modSuggestFake,
    ReportReason.wrongPlace => l10n.modSuggestWrongPlace,
    ReportReason.wrongStatus => l10n.modSuggestWrongStatus,
    ReportReason.other || null => l10n.modSuggestOther,
  };
}

class _ShopHeader extends StatelessWidget {
  const _ShopHeader({required this.shop, required this.reportCount});

  final Restaurant? shop;
  final int reportCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final flagged = reportCount >= reportsToFlag;
    final shop = this.shop;
    return Panel(
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: palette.brandSoft,
            child: const Icon(Icons.storefront_rounded, color: AppColors.brand),
          ),
          const SizedBox(width: Insets.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shop?.name ?? l10n.inboxUnknownShop,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                ),
                if (shop != null)
                  Text(
                    [
                      shop.area,
                      if (shop.review != ReviewStatus.approved) l10n.modHiddenTag,
                    ].where((t) => t.isNotEmpty).join(' · '),
                    style: TextStyle(color: palette.inkMuted),
                  ),
              ],
            ),
          ),
          Tag(
            l10n.modReportCount(reportCount),
            icon: Icons.flag_rounded,
            color: flagged ? Theme.of(context).colorScheme.error : null,
            background: flagged ? Theme.of(context).colorScheme.errorContainer : null,
          ),
        ],
      ),
    );
  }
}

class _WarningSummary extends StatelessWidget {
  const _WarningSummary({required this.state, required this.warning});

  final AppState state;
  final ShopWarning warning;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, size: 18, color: palette.brandDark),
              const SizedBox(width: Insets.sm),
              Expanded(
                child: Text(
                  l10n.modWarnedTimes(warning.count),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                warning.seenAt == null ? l10n.modWarningUnseen : l10n.modWarningSeen,
                style: TextStyle(color: palette.inkFaint, fontSize: 12.5),
              ),
            ],
          ),
          const SizedBox(height: Insets.xs),
          Text(
            '${formatAgo(l10n, warning.createdAt, state.now)} · ${warning.message}',
            style: TextStyle(color: palette.inkMuted, height: 1.35),
          ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.state, required this.report});

  final AppState state;
  final ShopReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    return Panel(
      padding: const EdgeInsets.all(Insets.md + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(reportReasonIcon(report.reason), size: 20, color: palette.inkMuted),
          const SizedBox(width: Insets.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reportReasonLabel(l10n, report.reason),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (report.note.isNotEmpty) ...[
                  const SizedBox(height: Insets.xs),
                  // Plain text on purpose: a note is never turned into a link.
                  SelectableText(report.note, style: TextStyle(color: palette.ink, height: 1.35)),
                ],
              ],
            ),
          ),
          const SizedBox(width: Insets.sm),
          Text(
            formatAgo(l10n, report.createdAt, state.now),
            style: TextStyle(color: palette.inkFaint, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}

/// The admin writes (or edits the suggested) warning to the owner.
class _WarnSheet extends StatefulWidget {
  const _WarnSheet({required this.initial});

  final String initial;

  @override
  State<_WarnSheet> createState() => _WarnSheetState();
}

class _WarnSheetState extends State<_WarnSheet> {
  late final _text = TextEditingController(text: widget.initial);
  ReportNoteProblem? _problem;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    final problem = checkWarningMessage(_text.text);
    if (problem != null) {
      setState(() => _problem = problem);
      return;
    }
    Navigator.pop(context, cleanReportNote(_text.text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Insets.xl, 0, Insets.xl, Insets.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.modWarnOwner,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: Insets.xs),
              Text(l10n.modWarnHelp, style: TextStyle(color: context.palette.inkMuted)),
              const SizedBox(height: Insets.lg),
              TextField(
                controller: _text,
                maxLength: ReportStore.maxNote,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) {
                  if (_problem != null) setState(() => _problem = null);
                },
                decoration: InputDecoration(
                  labelText: l10n.modWarnLabel,
                  alignLabelWithHint: true,
                  errorText: switch (_problem) {
                    ReportNoteProblem.missing => l10n.modWarnEmpty,
                    ReportNoteProblem.tooLong => l10n.reportNoteTooLong,
                    ReportNoteProblem.hasLink => l10n.reportNoteHasLink,
                    null => null,
                  },
                ),
              ),
              const SizedBox(height: Insets.md),
              FilledButton.icon(
                onPressed: _send,
                icon: const Icon(Icons.send_rounded),
                label: Text(l10n.modWarnSend),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
