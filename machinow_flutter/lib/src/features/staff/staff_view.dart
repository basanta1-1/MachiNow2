import 'package:material_ui/material_ui.dart';

import '../../data/report_store.dart';

import '../../domain/restaurant.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../services/maps_links.dart';
import '../../widgets/actions.dart';
import 'insights_panel.dart';
import 'post_panel.dart';
import 'setup_screen.dart';
import '../../text/texts.dart';

Future<void> _tap(
  BuildContext context,
  AppState state,
  Restaurant Function(Restaurant current) change,
) => _saveTap(context, () => state.updateMyRestaurant(change));

/// Staff must never believe that customers see something they don't.
Future<void> _saveTap(BuildContext context, Future<void> Function() save) =>
    saveWithFeedback(context, save, failed: context.l10n.statusNotSaved);

/// Restaurant side: the live screen staff keep open. One tap updates customers.
class StaffView extends StatelessWidget {
  const StaffView({super.key, required this.state});

  final AppState state;

  void _openSetup(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SetupScreen(state: state, existing: state.myRestaurant),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = state.myRestaurant;
    if (r == null && !state.hasLoaded) {
      return const Center(child: CircularProgressIndicator());
    }
    if (r == null) return _Welcome(onStart: () => _openSetup(context));

    final status = r.statusAt(state.now);
    return ListView(
      padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.lg, Insets.lg, Insets.xxl),
      children: [
        if (state.myUnseenWarning case final warning?) ...[
          _WarningBanner(warning: warning, onAcknowledge: state.acknowledgeMyWarning),
          const SizedBox(height: Insets.lg),
        ],
        if (state.showShortcutTip) ...[
          _ShortcutTip(onDismiss: state.dismissShortcutTip),
          const SizedBox(height: Insets.lg),
        ],
        _PhotoPanel(state: state, restaurant: r),
        const SizedBox(height: Insets.lg),
        _OverviewPanel(state: state, restaurant: r, status: status),
        const SizedBox(height: Insets.md),
        FilledButton.tonalIcon(
          onPressed: () => RestaurantActions.shareTextAndConfirm(
            context,
            state,
            // Generated parameters are alphabetical: link, name, status.
            context.l10n.staffShareText(
              MapsLinks.googleDirections(r.latitude, r.longitude).toString(),
              r.name,
              statusLabel(context.l10n, status),
            ),
          ),
          icon: const Icon(Icons.campaign_rounded),
          label: Text(context.l10n.staffShareStatus),
        ),
        const SizedBox(height: Insets.lg),
        PostPanel(state: state, restaurant: r),
        const SizedBox(height: Insets.lg),
        InsightsPanel(state: state),
        if (r.isOpen) ...[
          const SizedBox(height: Insets.lg),
          if (r.countsSeats)
            _CountsPanel(state: state, restaurant: r)
          else
            _QuickPanel(state: state, restaurant: r),
          if (!r.canSitNow) ...[
            const SizedBox(height: Insets.lg),
            _WaitPanel(state: state, restaurant: r),
          ],
          const SizedBox(height: Insets.lg),
          Panel(
            padding: const EdgeInsets.symmetric(horizontal: Insets.lg, vertical: Insets.xs),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                context.l10n.countSeatsTitle,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(context.l10n.countSeatsSubtitle),
              value: r.countsSeats,
              onChanged: (on) => _tap(context, state, (current) => current.withCountMode(on)),
            ),
          ),
        ],
        const SizedBox(height: Insets.xl),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: state.canUndo ? () => _saveTap(context, state.undo) : null,
                icon: const Icon(Icons.undo_rounded),
                label: Text(context.l10n.undo),
              ),
            ),
            const SizedBox(width: Insets.md),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _openSetup(context),
                icon: const Icon(Icons.edit_outlined),
                label: Text(context.l10n.editSetup),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(Insets.lg),
      children: [
        Panel(
          padding: const EdgeInsets.all(Insets.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BrandMark(size: 56),
              const SizedBox(height: Insets.lg),
              Text(context.l10n.welcomeTitle, style: textTheme.headlineSmall),
              const SizedBox(height: Insets.sm),
              Text(
                context.l10n.welcomeBody,
                style: TextStyle(color: context.palette.inkMuted, fontSize: 16, height: 1.4),
              ),
              const SizedBox(height: Insets.xl),
              for (final (icon, text) in [
                (Icons.touch_app_outlined, context.l10n.welcomePoint1),
                (Icons.lock_outline_rounded, context.l10n.welcomePoint2),
                (Icons.schedule_rounded, context.l10n.welcomePoint3),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: Insets.md),
                  child: Row(
                    children: [
                      Icon(icon, color: context.palette.brand),
                      const SizedBox(width: Insets.md),
                      Expanded(
                        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w500)),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: Insets.md),
              SizedBox(
                width: double.infinity,
                child: FilledButton(onPressed: onStart, child: Text(context.l10n.setUpRestaurant)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The cover photo customers see on the restaurant's card.
class _PhotoPanel extends StatelessWidget {
  const _PhotoPanel({required this.state, required this.restaurant});

  final AppState state;
  final Restaurant restaurant;

  Future<void> _pick(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final result = await state.pickMyPhoto();
    final problem = switch (result) {
      PhotoResult.tooBig => l10n.photoTooBig,
      PhotoResult.failed => l10n.photoFailed,
      PhotoResult.saved || PhotoResult.cancelled => null,
    };
    if (problem != null) messenger.showSnackBar(SnackBar(content: Text(problem)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final photo = state.photoOf(restaurant.id);
    return Panel(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 150,
            child: RestaurantCover(
              shopId: restaurant.id,
              cuisines: restaurant.cuisines,
              photo: photo,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Insets.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  photo == null ? l10n.photoHint : l10n.coverPhoto,
                  style: TextStyle(color: context.palette.inkMuted, height: 1.35),
                ),
                const SizedBox(height: Insets.md),
                Wrap(
                  spacing: Insets.sm,
                  runSpacing: Insets.sm,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _pick(context),
                      style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                      icon: const Icon(Icons.add_a_photo_rounded),
                      label: Text(photo == null ? l10n.photoAdd : l10n.photoChange),
                    ),
                    if (photo != null)
                      OutlinedButton.icon(
                        onPressed: state.removeMyPhoto,
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: Text(l10n.photoRemove),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewPanel extends StatelessWidget {
  const _OverviewPanel({required this.state, required this.restaurant, required this.status});

  final AppState state;
  final Restaurant restaurant;
  final LiveStatus status;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final outsideHours = r.isOpen && !r.isWithinHours(state.now);
    final outdated = r.isOpen && !outsideHours && r.isOutdated(state.now);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  r.name,
                  style: Theme.of(context).textTheme.titleLarge,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                r.isOpen ? context.l10n.open : context.l10n.closed,
                style: TextStyle(fontWeight: FontWeight.w700, color: context.palette.inkMuted),
              ),
              const SizedBox(width: Insets.sm),
              Switch(
                value: r.isOpen,
                onChanged: (open) =>
                    _tap(context, state, (current) => open ? current.opened() : current.closed()),
              ),
            ],
          ),
          const SizedBox(height: Insets.sm),
          Row(
            children: [
              Text(context.l10n.customersSee, style: TextStyle(color: context.palette.inkMuted)),
              Flexible(child: StatusPill(status)),
            ],
          ),
          const SizedBox(height: Insets.sm),
          Text(
            context.l10n.lastUpdate(formatAgo(context.l10n, r.updatedAt, state.now)),
            style: TextStyle(color: context.palette.inkFaint, fontSize: 13),
          ),
          if (!r.isApproved) ...[
            const SizedBox(height: Insets.md),
            _ReviewNote(rejected: r.review == ReviewStatus.rejected),
          ],
          if (outsideHours) ...[
            const SizedBox(height: Insets.md),
            _StatusNote(context.l10n.outsideHoursWarning),
          ],
          if (outdated) ...[
            const SizedBox(height: Insets.md),
            _StatusNote(context.l10n.outdatedWarning),
          ],
        ],
      ),
    );
  }
}

/// Why customers don't see the status the owner picked.
class _StatusNote extends StatelessWidget {
  const _StatusNote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(Insets.md),
    decoration: const BoxDecoration(
      color: Color(0xFFFFF3D3),
      borderRadius: BorderRadius.all(Corners.sm),
    ),
    child: Text(text, style: const TextStyle(color: Color(0xFF6B4E00), height: 1.35)),
  );
}

class _QuickPanel extends StatelessWidget {
  const _QuickPanel({required this.state, required this.restaurant});

  final AppState state;
  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    Widget button(QuickLevel level, LiveStatus look, IconData icon) {
      final style = StatusStyle.of(context, look);
      final selected = restaurant.level == level;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Insets.xs),
          child: Semantics(
            button: true,
            selected: selected,
            child: Material(
              color: selected ? style.foreground : style.background,
              borderRadius: const BorderRadius.all(Corners.md),
              child: InkWell(
                borderRadius: const BorderRadius.all(Corners.md),
                onTap: () => _tap(context, state, (current) => current.withLevel(level)),
                child: SizedBox(
                  height: 96,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        icon,
                        color: selected ? context.palette.canvas : style.foreground,
                        size: 28,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        switch (level) {
                          QuickLevel.seatsFree => context.l10n.levelSeatsFree,
                          QuickLevel.gettingBusy => context.l10n.levelGettingBusy,
                          QuickLevel.full => context.l10n.levelFull,
                        },
                        style: TextStyle(
                          color: selected ? context.palette.canvas : style.foreground,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Panel(
      padding: const EdgeInsets.all(Insets.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Insets.xs, Insets.xs, 0, Insets.xs),
            child: SectionLabel(context.l10n.howIsItNow),
          ),
          Row(
            children: [
              button(QuickLevel.seatsFree, LiveStatus.seatsFree, Icons.event_seat_outlined),
              button(QuickLevel.gettingBusy, LiveStatus.busy, Icons.groups_outlined),
              button(QuickLevel.full, LiveStatus.full, Icons.do_not_disturb_on_outlined),
            ],
          ),
        ],
      ),
    );
  }
}

class _CountsPanel extends StatelessWidget {
  const _CountsPanel({required this.state, required this.restaurant});

  final AppState state;
  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel(context.l10n.exactCounts),
          _Counter(
            label: context.l10n.seatsTaken,
            value: '${r.seatsTaken} / ${r.seats}',
            hint: r.seatsOpen == 0
                ? context.l10n.allSeatsTaken
                : context.l10n.seatsOpenCount(r.seatsOpen),
            onMinus: r.seatsTaken > 0
                ? () => _tap(context, state, (c) => c.withSeatsTakenChangedBy(-1))
                : null,
            onPlus: r.seatsTaken < r.seats
                ? () => _tap(context, state, (c) => c.withSeatsTakenChangedBy(1))
                : null,
          ),
          const Divider(height: Insets.xl),
          _Counter(
            label: context.l10n.peopleWaiting,
            value: '${r.peopleWaiting}',
            hint: context.l10n.countPeopleNotGroups,
            onMinus: r.peopleWaiting > 0
                ? () => _tap(context, state, (c) => c.withPeopleWaitingChangedBy(-1))
                : null,
            onPlus: () => _tap(context, state, (c) => c.withPeopleWaitingChangedBy(1)),
          ),
        ],
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({
    required this.label,
    required this.value,
    required this.hint,
    required this.onMinus,
    required this.onPlus,
  });

  final String label;
  final String value;
  final String hint;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    Widget roundButton(IconData icon, VoidCallback? onPressed, String tooltip) =>
        IconButton.filledTonal(
          tooltip: tooltip,
          onPressed: onPressed,
          iconSize: 28,
          style: IconButton.styleFrom(minimumSize: const Size(56, 56)),
          icon: Icon(icon),
        );

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              Text(hint, style: TextStyle(color: context.palette.inkMuted, fontSize: 13)),
            ],
          ),
        ),
        roundButton(Icons.remove_rounded, onMinus, context.l10n.minusOne(label)),
        const SizedBox(width: Insets.md),
        roundButton(Icons.add_rounded, onPlus, context.l10n.plusOne(label)),
      ],
    );
  }
}

class _WaitPanel extends StatelessWidget {
  const _WaitPanel({required this.state, required this.restaurant});

  static const _choices = [0, 10, 20, 30, 45, 60];

  final AppState state;
  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel(context.l10n.waitTimeOptional),
          Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              for (final minutes in _choices)
                ChoiceChip(
                  label: Text(
                    minutes == 0 ? context.l10n.notSure : formatWait(context.l10n, minutes),
                  ),
                  selected: restaurant.waitMinutes == minutes,
                  showCheckmark: false,
                  onSelected: (_) => _tap(context, state, (c) => c.withWaitMinutes(minutes)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Shown while MachiNow hasn't approved the shop: customers can't see it yet.
class _ReviewNote extends StatelessWidget {
  const _ReviewNote({required this.rejected});

  final bool rejected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Tag(
          rejected ? l10n.notApproved : l10n.pendingReview,
          icon: rejected ? Icons.block_rounded : Icons.hourglass_top_rounded,
          color: rejected ? const Color(0xFFA5281B) : const Color(0xFF7A5800),
          background: rejected ? const Color(0xFFFCE2DF) : const Color(0xFFFFF1CC),
        ),
        const SizedBox(height: Insets.sm),
        Text(
          rejected ? l10n.rejectedBody : l10n.pendingBody,
          style: TextStyle(color: palette.inkMuted, fontSize: 13, height: 1.35),
        ),
      ],
    );
  }
}

/// One-time tip: update from the app icon without opening this screen.
class _ShortcutTip extends StatelessWidget {
  const _ShortcutTip({required this.onDismiss});

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.palette.brandSoft,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Corners.md)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.md, Insets.xs, Insets.md),
        child: Row(
          children: [
            Icon(Icons.touch_app_rounded, color: context.palette.brandDark),
            const SizedBox(width: Insets.md),
            Expanded(
              child: Text(
                context.l10n.tipShortcuts,
                style: TextStyle(color: context.palette.brandDark, height: 1.35),
              ),
            ),
            IconButton(
              tooltip: context.l10n.tipDismiss,
              onPressed: onDismiss,
              icon: Icon(Icons.close_rounded, color: context.palette.brandDark),
            ),
          ],
        ),
      ),
    );
  }
}

/// A warning from the MachiNow team, shown on top until the owner taps
/// "Got it".
class _WarningBanner extends StatelessWidget {
  const _WarningBanner({required this.warning, required this.onAcknowledge});

  final ShopWarning warning;
  final Future<void> Function() onAcknowledge;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.errorContainer,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Corners.lg)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.lg, Insets.lg, Insets.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: scheme.onErrorContainer),
                const SizedBox(width: Insets.sm),
                Expanded(
                  child: Text(
                    l10n.ownerWarningTitle,
                    style: TextStyle(
                      color: scheme.onErrorContainer,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Insets.sm),
            // Plain text: the team's message is never turned into a link.
            Text(warning.message, style: TextStyle(color: scheme.onErrorContainer, height: 1.4)),
            const SizedBox(height: Insets.xs),
            Text(
              l10n.ownerWarningHelp,
              style: TextStyle(color: scheme.onErrorContainer, fontSize: 12.5),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                style: TextButton.styleFrom(foregroundColor: scheme.onErrorContainer),
                onPressed: onAcknowledge,
                child: Text(l10n.ownerWarningOk),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
