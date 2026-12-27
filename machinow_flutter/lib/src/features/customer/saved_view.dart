import 'package:material_ui/material_ui.dart';

import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'customer_view.dart';
import '../settings/settings_view.dart';

/// Saved tab: the restaurants the customer hearted, seats-free ones first.
class SavedView extends StatelessWidget {
  const SavedView({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final saved = state.savedRestaurants();
    final alertsOnly = state.alertOnlyRestaurants();
    final textTheme = Theme.of(context).textTheme;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.xl, Insets.lg, Insets.lg),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(context.l10n.savedTitle, style: textTheme.displaySmall)),
                    SettingsButton(state: state),
                  ],
                ),
                const SizedBox(height: 4),
                Text(context.l10n.savedSubtitle, style: TextStyle(color: context.palette.inkMuted)),
              ],
            ),
          ),
        ),
        if (saved.isEmpty && alertsOnly.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _Empty(onExplore: () => state.selectTab(AppTab.explore)),
          )
        else ...[
          RestaurantRows(state: state, shops: saved),
          if (alertsOnly.isNotEmpty) ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.xl, Insets.lg, 0),
              sliver: SliverToBoxAdapter(child: SectionLabel(context.l10n.savedAlertsOnly)),
            ),
            RestaurantRows(state: state, shops: alertsOnly),
          ],
        ],
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.all(Insets.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(color: palette.brandSoft, shape: BoxShape.circle),
            child: Icon(Icons.favorite_rounded, size: 44, color: context.palette.brand),
          ),
          const SizedBox(height: Insets.lg),
          Text(
            context.l10n.savedEmptyTitle,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: Insets.sm),
          Text(
            context.l10n.savedEmptyBody,
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.inkMuted, height: 1.4),
          ),
          const SizedBox(height: Insets.lg),
          FilledButton.icon(
            onPressed: onExplore,
            icon: const Icon(Icons.explore_rounded),
            label: Text(context.l10n.savedExplore),
          ),
        ],
      ),
    );
  }
}
