import 'package:material_ui/material_ui.dart';

import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/actions.dart';
import 'customer_view.dart';
import 'restaurant_card.dart';

/// Saved tab: the restaurants the customer hearted, seats-free ones first.
class SavedView extends StatelessWidget {
  const SavedView({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final saved = state.savedRestaurants();
    final textTheme = Theme.of(context).textTheme;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            Insets.lg,
            Insets.xl,
            Insets.lg,
            Insets.lg,
          ),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.savedTitle, style: textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(
                  context.l10n.savedSubtitle,
                  style: TextStyle(color: context.palette.inkMuted),
                ),
              ],
            ),
          ),
        ),
        if (saved.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _Empty(onExplore: () => state.selectTab(AppTab.explore)),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              Insets.lg,
              0,
              Insets.lg,
              Insets.xxl,
            ),
            sliver: SliverList.separated(
              itemCount: saved.length,
              separatorBuilder: (_, _) => const SizedBox(height: Insets.lg),
              itemBuilder: (context, i) {
                final r = saved[i];
                return RestaurantCard(
                  key: ValueKey(r.id),
                  restaurant: r,
                  distanceMeters: state.distanceTo(r),
                  now: state.now,
                  photo: state.photoOf(r.id),
                  saved: true,
                  onToggleSave: () =>
                      RestaurantActions.toggleSave(context, state, r),
                  onTap: () => openRestaurant(context, state, r.id),
                );
              },
            ),
          ),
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
            decoration: BoxDecoration(
              color: palette.brandSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_rounded,
              size: 44,
              color: AppColors.hotPink,
            ),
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
