import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../domain/restaurant.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../customer/customer_view.dart';
import '../customer/restaurant_detail_screen.dart';
import '../staff/staff_view.dart';
import '../../text/texts.dart';

/// Top of the app: brand header and the Customer / Restaurant staff switch.
/// Also shows "seats free now" alerts for restaurants the customer follows.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.state});

  final AppState state;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final StreamSubscription<Restaurant> _alerts;

  AppState get state => widget.state;

  @override
  void initState() {
    super.initState();
    _alerts = state.seatAlerts.listen(_showSeatsFreeAlert);
  }

  @override
  void dispose() {
    _alerts.cancel();
    super.dispose();
  }

  void _showSeatsFreeAlert(Restaurant restaurant) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 8),
          content: Row(
            children: [
              const Icon(Icons.notifications_active_rounded, color: Colors.white),
              const SizedBox(width: Insets.md),
              Expanded(child: Text(context.l10n.seatAlert(restaurant.name))),
            ],
          ),
          action: SnackBarAction(
            label: context.l10n.seatAlertView,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => RestaurantDetailScreen(state: state, restaurantId: restaurant.id),
              ),
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _Header(state: state),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: switch (state.mode) {
                    AppMode.customer => CustomerView(key: const ValueKey('customer'), state: state),
                    AppMode.staff => StaffView(key: const ValueKey('staff'), state: state),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.md, Insets.lg, Insets.md),
      child: Column(
        children: [
          Row(
            children: [
              const BrandMark(size: 40),
              const SizedBox(width: Insets.md),
              Expanded(
                child: Text(
                  'MachiNow',
                  style: Theme.of(context).textTheme.titleLarge,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: Insets.sm),
              Tag(
                context.l10n.appTagPreview,
                color: AppColors.brandDark,
                background: AppColors.brandSoft,
              ),
              const SizedBox(width: Insets.xs),
              Tooltip(
                message: context.l10n.languageToggleTooltip,
                child: TextButton(
                  onPressed: () => state.setLanguage(context.isJapanese ? 'en' : 'ja'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.ink,
                    minimumSize: const Size(44, 40),
                    padding: const EdgeInsets.symmetric(horizontal: Insets.sm),
                  ),
                  child: Text(context.l10n.languageToggle),
                ),
              ),
            ],
          ),
          const SizedBox(height: Insets.md),
          _ModeSwitch(mode: state.mode, onChanged: state.switchMode),
        ],
      ),
    );
  }
}

/// Two-option switch styled like iOS's segmented control.
class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({required this.mode, required this.onChanged});

  final AppMode mode;
  final ValueChanged<AppMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Insets.xs),
      decoration: const BoxDecoration(
        color: AppColors.fill,
        borderRadius: BorderRadius.all(Corners.md),
      ),
      child: Row(
        children: [
          _segment(AppMode.customer, Icons.explore_outlined, context.l10n.modeCustomer),
          _segment(AppMode.staff, Icons.storefront_outlined, context.l10n.modeStaff),
        ],
      ),
    );
  }

  Widget _segment(AppMode value, IconData icon, String label) {
    final selected = mode == value;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          onTap: () => onChanged(value),
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 44,
            decoration: BoxDecoration(
              color: selected ? AppColors.surface : Colors.transparent,
              borderRadius: const BorderRadius.all(Corners.sm),
              boxShadow: selected
                  ? [const BoxShadow(color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 2))]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: selected ? AppColors.brand : AppColors.inkMuted),
                const SizedBox(width: Insets.sm),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: selected ? AppColors.ink : AppColors.inkMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
