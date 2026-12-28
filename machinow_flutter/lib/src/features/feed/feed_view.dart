import 'package:material_ui/material_ui.dart';

import '../../domain/restaurant.dart';
import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/noren.dart';
import '../../widgets/shop_avatar.dart';
import '../customer/customer_view.dart';
import '../settings/settings_view.dart';
import 'story_viewer.dart';

/// Today: what is worth going out for, one line per shop. Shops with
/// confirmed free seats come first. Where seats are is Nearby's job.
class FeedView extends StatelessWidget {
  const FeedView({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = state.feed();
    final stories = state.shopsWithPostsToday();

    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.sm, Insets.lg, Insets.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.feedTitle,
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.feedRefresh,
                        onPressed: () => _refresh(context),
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                      SettingsButton(state: state),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(l10n.feedSubtitle, style: TextStyle(color: context.palette.inkMuted)),
                ],
              ),
            ),
          ),
          if (stories.isNotEmpty)
            SliverToBoxAdapter(
              child: _StoriesRow(state: state, shops: stories),
            ),
          if (entries.isEmpty)
            SliverToBoxAdapter(
              child: state.cannotConnect && state.restaurants.isEmpty
                  ? const CannotConnect()
                  : _EmptyFeed(state: state),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.only(bottom: Insets.xxl),
              sliver: SliverList.builder(
                itemCount: entries.length,
                itemBuilder: (context, i) => FeedCard(state: state, entry: entries[i]),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _refresh(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    String message;
    try {
      await state.refreshFeed();
      message = l10n.feedUpToDate;
    } on Exception {
      message = l10n.feedRefreshFailed;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

/// Round "stories" of shops that posted today. Tap to watch them.
class _StoriesRow extends StatelessWidget {
  const _StoriesRow({required this.state, required this.shops});

  final AppState state;
  final List<Restaurant> shops;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.md, Insets.lg, Insets.sm),
          child: SectionLabel(context.l10n.feedStories),
        ),
        SizedBox(
          height: 80 + MediaQuery.textScalerOf(context).scale(24),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
            itemCount: shops.length,
            separatorBuilder: (_, _) => const SizedBox(width: Insets.md),
            itemBuilder: (context, i) {
              final r = shops[i];
              return GestureDetector(
                onTap: () => openStories(context, state, r),
                child: SizedBox(
                  width: 72,
                  child: Column(
                    children: [
                      ShopAvatar(
                        cuisines: r.cuisines,
                        photo: state.photoOf(r.id),
                        size: 68,
                        ring: true,
                        seen: !state.hasUnseenStory(r),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        r.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// One line of the board: what is on offer, where, and whether there are seats.
class FeedCard extends StatelessWidget {
  const FeedCard({super.key, required this.state, required this.entry});

  final AppState state;
  final FeedEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final (restaurant: r, :post) = entry;
    final now = state.now;
    final answer = r.answerAt(now);
    final note = confirmedText(l10n, r, now);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => openRestaurant(context, state, r.id),
        child: Container(
          padding: const EdgeInsets.all(Insets.lg),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: palette.line)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${postKindLabel(l10n, post.kind)} · ${formatAgo(l10n, post.createdAt, now)}',
                      style: text.bodySmall?.copyWith(color: palette.brandDark),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      post.text,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium,
                    ),
                    const SizedBox(height: Insets.sm),
                    Text(
                      [
                        r.name,
                        shortWalkText(l10n, state.distanceTo(r)),
                        if (r.isDemo) l10n.demoTag,
                      ].join(' · '),
                      style: text.bodyMedium,
                    ),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: statusHeadline(context, r, now),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: answer == Answer.unsure
                                  ? palette.inkMuted
                                  : StatusStyle.of(context, r.statusAt(now)).foreground,
                            ),
                          ),
                          if (note != null) TextSpan(text: ' · $note'),
                        ],
                      ),
                      style: text.bodySmall?.copyWith(color: palette.inkMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Insets.lg),
              ExcludeSemantics(
                child: Noren(
                  restaurant: r,
                  photo: state.postPhoto(post) ?? state.photoOf(r.id),
                  answer: answer,
                  size: 96,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyFeed extends StatelessWidget {
  const _EmptyFeed({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(Insets.lg),
      child: Panel(
        padding: const EdgeInsets.all(Insets.xl),
        child: Column(
          children: [
            Icon(Icons.dynamic_feed_rounded, size: 40, color: context.palette.inkFaint),
            const SizedBox(height: Insets.md),
            Text(
              context.l10n.feedEmptyTitle,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Insets.xs),
            Text(
              context.l10n.feedEmptyBody,
              textAlign: TextAlign.center,
              style: TextStyle(color: context.palette.inkMuted, height: 1.4),
            ),
            const SizedBox(height: Insets.lg),
            FilledButton.icon(
              onPressed: () => state.selectTab(AppTab.explore),
              icon: const Icon(Icons.explore_rounded),
              label: Text(context.l10n.savedExplore),
            ),
          ],
        ),
      ),
    );
  }
}
