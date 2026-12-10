import 'package:material_ui/material_ui.dart';

import '../../domain/restaurant.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'setup_screen.dart';
import '../../text/texts.dart';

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
    if (r == null) return _Welcome(onStart: () => _openSetup(context));

    final status = r.statusAt(state.now);
    return ListView(
      padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.lg, Insets.lg, Insets.xxl),
      children: [
        _OverviewPanel(state: state, restaurant: r, status: status),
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
              onChanged: (on) => state.updateMyRestaurant((current) => current.withCountMode(on)),
            ),
          ),
        ],
        const SizedBox(height: Insets.xl),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: state.canUndo ? state.undo : null,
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
                style: const TextStyle(color: AppColors.inkMuted, fontSize: 16, height: 1.4),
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
                      Icon(icon, color: AppColors.brand),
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

class _OverviewPanel extends StatelessWidget {
  const _OverviewPanel({required this.state, required this.restaurant, required this.status});

  final AppState state;
  final Restaurant restaurant;
  final LiveStatus status;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final outdated = r.isOpen && r.isOutdated(state.now);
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
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.inkMuted),
              ),
              const SizedBox(width: Insets.sm),
              Switch(
                value: r.isOpen,
                onChanged: (open) => state.updateMyRestaurant(
                  (current) => open ? current.opened() : current.closed(),
                ),
              ),
            ],
          ),
          const SizedBox(height: Insets.sm),
          Row(
            children: [
              Text(context.l10n.customersSee, style: const TextStyle(color: AppColors.inkMuted)),
              Flexible(child: StatusPill(status)),
            ],
          ),
          const SizedBox(height: Insets.sm),
          Text(
            context.l10n.lastUpdate(formatAgo(context.l10n, r.updatedAt, state.now)),
            style: const TextStyle(color: AppColors.inkFaint, fontSize: 13),
          ),
          if (!r.isVerified) ...[
            const SizedBox(height: Insets.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.verified_outlined, size: 18, color: AppColors.inkMuted),
                const SizedBox(width: Insets.sm),
                Expanded(
                  child: Text(
                    context.l10n.notVerifiedNote,
                    style: const TextStyle(color: AppColors.inkMuted, fontSize: 13, height: 1.35),
                  ),
                ),
              ],
            ),
          ],
          if (outdated) ...[
            const SizedBox(height: Insets.md),
            Container(
              padding: const EdgeInsets.all(Insets.md),
              decoration: const BoxDecoration(
                color: Color(0xFFFFF3D3),
                borderRadius: BorderRadius.all(Corners.sm),
              ),
              child: Text(
                context.l10n.outdatedWarning,
                style: const TextStyle(color: Color(0xFF6B4E00), height: 1.35),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickPanel extends StatelessWidget {
  const _QuickPanel({required this.state, required this.restaurant});

  final AppState state;
  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    Widget button(QuickLevel level, LiveStatus look, IconData icon) {
      final style = StatusStyle.of(look);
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
                onTap: () => state.updateMyRestaurant((current) => current.withLevel(level)),
                child: SizedBox(
                  height: 96,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, color: selected ? Colors.white : style.foreground, size: 28),
                      const SizedBox(height: 6),
                      Text(
                        switch (level) {
                          QuickLevel.seatsFree => context.l10n.levelSeatsFree,
                          QuickLevel.gettingBusy => context.l10n.levelGettingBusy,
                          QuickLevel.full => context.l10n.levelFull,
                        },
                        style: TextStyle(
                          color: selected ? Colors.white : style.foreground,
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
                ? () => state.updateMyRestaurant((c) => c.withSeatsTakenChangedBy(-1))
                : null,
            onPlus: r.seatsTaken < r.seats
                ? () => state.updateMyRestaurant((c) => c.withSeatsTakenChangedBy(1))
                : null,
          ),
          const Divider(height: Insets.xl),
          _Counter(
            label: context.l10n.peopleWaiting,
            value: '${r.peopleWaiting}',
            hint: context.l10n.countPeopleNotGroups,
            onMinus: r.peopleWaiting > 0
                ? () => state.updateMyRestaurant((c) => c.withPeopleWaitingChangedBy(-1))
                : null,
            onPlus: () => state.updateMyRestaurant((c) => c.withPeopleWaitingChangedBy(1)),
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
              Text(hint, style: const TextStyle(color: AppColors.inkMuted, fontSize: 13)),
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
                  onSelected: (_) => state.updateMyRestaurant((c) => c.withWaitMinutes(minutes)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
