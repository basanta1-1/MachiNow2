import 'package:material_ui/material_ui.dart';

import '../../domain/formatters.dart';
import '../../domain/restaurant.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'setup_screen.dart';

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
              title: const Text(
                'Count seats exactly',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('Optional. Use − / + instead of the three buttons.'),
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
                label: const Text('Undo last tap'),
              ),
            ),
            const SizedBox(width: Insets.md),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _openSetup(context),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit setup'),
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
              Text('Show customers you have seats', style: textTheme.headlineSmall),
              const SizedBox(height: Insets.sm),
              const Text(
                'Set up once, then a single tap tells nearby customers if you have seats free, '
                'are getting busy or are full.',
                style: TextStyle(color: AppColors.inkMuted, fontSize: 16, height: 1.4),
              ),
              const SizedBox(height: Insets.xl),
              for (final (icon, text) in const [
                (Icons.touch_app_outlined, 'One tap to update, from any phone at the counter'),
                (Icons.lock_outline_rounded, 'Only your staff can change your status'),
                (Icons.schedule_rounded, 'Post a wait time so people know before they walk over'),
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
                child: FilledButton(
                  onPressed: onStart,
                  child: const Text('Set up your restaurant'),
                ),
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
                r.isOpen ? 'Open' : 'Closed',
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
              const Text('Customers see ', style: TextStyle(color: AppColors.inkMuted)),
              Flexible(child: StatusPill(status)),
            ],
          ),
          const SizedBox(height: Insets.sm),
          Text(
            'Last update ${formatAgo(r.updatedAt, state.now)}',
            style: const TextStyle(color: AppColors.inkFaint, fontSize: 13),
          ),
          if (!r.isVerified) ...[
            const SizedBox(height: Insets.md),
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.verified_outlined, size: 18, color: AppColors.inkMuted),
                SizedBox(width: Insets.sm),
                Expanded(
                  child: Text(
                    'Not verified yet. When MachiNow launches we check each restaurant once, '
                    'and verified ones get a blue badge customers trust.',
                    style: TextStyle(color: AppColors.inkMuted, fontSize: 13, height: 1.35),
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
              child: const Text(
                'No update for over 3 hours, so customers see "Not updated lately". '
                'Tap a button below to go live again.',
                style: TextStyle(color: Color(0xFF6B4E00), height: 1.35),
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
                          QuickLevel.seatsFree => 'Seats free',
                          QuickLevel.gettingBusy => 'Getting busy',
                          QuickLevel.full => 'Full',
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
          const Padding(
            padding: EdgeInsets.fromLTRB(Insets.xs, Insets.xs, 0, Insets.xs),
            child: SectionLabel('How is it right now?'),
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
          const SectionLabel('Exact counts'),
          _Counter(
            label: 'Seats taken',
            value: '${r.seatsTaken} / ${r.seats}',
            hint: r.seatsOpen == 0 ? 'All seats taken' : '${plural(r.seatsOpen, 'seat')} open',
            onMinus: r.seatsTaken > 0
                ? () => state.updateMyRestaurant((c) => c.withSeatsTakenChangedBy(-1))
                : null,
            onPlus: r.seatsTaken < r.seats
                ? () => state.updateMyRestaurant((c) => c.withSeatsTakenChangedBy(1))
                : null,
          ),
          const Divider(height: Insets.xl),
          _Counter(
            label: 'People waiting',
            value: '${r.peopleWaiting}',
            hint: 'Count people, not groups',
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
        roundButton(Icons.remove_rounded, onMinus, '$label minus one'),
        const SizedBox(width: Insets.md),
        roundButton(Icons.add_rounded, onPlus, '$label plus one'),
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
          const SectionLabel('Wait time (optional)'),
          Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              for (final minutes in _choices)
                ChoiceChip(
                  label: Text(minutes == 0 ? 'Not sure' : formatWait(minutes)),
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
