import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../domain/restaurant.dart';
import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../customer/customer_view.dart';
import '../customer/saved_view.dart';
import '../feed/feed_view.dart';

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
          // With a button it would stay for good, long after the seats are gone.
          persist: false,
          content: Row(
            children: [
              Icon(Icons.notifications_active_rounded, color: context.palette.canvas),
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
            AppTab.feed => ReadableWidth(child: FeedView(state: state)),
            AppTab.saved => ReadableWidth(child: SavedView(state: state)),
          },
        ),
        bottomNavigationBar: HomeTabs(
          current: state.tab,
          onSelect: state.selectTab,
          tabs: {
            AppTab.explore: (l10n.navExplore, 0),
            AppTab.feed: (l10n.navFeed, 0),
            AppTab.saved: (l10n.navSaved, state.savedBadgeCount),
          },
        ),
      ),
    );
  }
}

/// The bottom bar: words, with a line over the current one.
class HomeTabs extends StatelessWidget {
  const HomeTabs({super.key, required this.current, required this.onSelect, required this.tabs});

  final AppTab current;
  final ValueChanged<AppTab> onSelect;

  /// Name and number of news per tab.
  final Map<AppTab, (String, int)> tabs;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: palette.canvas,
      shape: Border(top: BorderSide(color: palette.line)),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Row(
              children: [
                for (final MapEntry(key: tab, value: (label, news)) in tabs.entries)
                  Expanded(child: _tab(context, tab, label, news)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, AppTab tab, String label, int news) {
    final palette = context.palette;
    final selected = tab == current;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: () => onSelect(tab),
        child: Center(
          heightFactor: 1,
          child: Container(
            padding: const EdgeInsets.only(top: 14, bottom: 4),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: selected ? palette.brand : Colors.transparent, width: 3),
              ),
            ),
            child: Badge(
              isLabelVisible: news > 0,
              label: Text('$news'),
              backgroundColor: palette.brand,
              textColor: palette.onBrand,
              textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              largeSize: 20,
              offset: const Offset(14, -6),
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? palette.ink : palette.inkMuted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
