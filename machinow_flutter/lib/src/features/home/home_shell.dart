import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../domain/restaurant.dart';
import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../customer/customer_view.dart';
import '../customer/saved_view.dart';
import '../settings/settings_view.dart';
import '../staff/staff_view.dart';

/// The app's frame: the current tab and the bottom bar. Also shows
/// "seats free now" alerts for saved restaurants.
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
            onPressed: () => openRestaurant(context, state, restaurant.id),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => Scaffold(
        body: SafeArea(
          bottom: false,
          child: switch (state.tab) {
            AppTab.explore => CustomerView(state: state),
            AppTab.saved => SavedView(state: state),
            AppTab.shop => Column(
              children: [
                _TabTitle(l10n.navShop),
                Expanded(child: StaffView(state: state)),
              ],
            ),
            AppTab.settings => SettingsView(state: state),
          },
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: state.tab.index,
          onDestinationSelected: (i) => state.selectTab(AppTab.values[i]),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.explore_outlined),
              selectedIcon: const Icon(Icons.explore_rounded),
              label: l10n.navExplore,
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: state.followedIds.isNotEmpty,
                label: Text('${state.followedIds.length}'),
                backgroundColor: AppColors.hotPink,
                child: const Icon(Icons.favorite_border_rounded),
              ),
              selectedIcon: const Icon(Icons.favorite_rounded),
              label: l10n.navSaved,
            ),
            NavigationDestination(
              icon: const Icon(Icons.storefront_outlined),
              selectedIcon: const Icon(Icons.storefront_rounded),
              label: l10n.navShop,
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings_rounded),
              label: l10n.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}

class _TabTitle extends StatelessWidget {
  const _TabTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.xl, Insets.lg, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(text, style: Theme.of(context).textTheme.headlineSmall),
      ),
    );
  }
}
