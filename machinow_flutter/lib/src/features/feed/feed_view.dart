import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/link.dart';

import '../../domain/restaurant.dart';
import '../../domain/shop_post.dart';
import '../../data/insights_store.dart';
import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/actions.dart';
import '../../widgets/common.dart';
import '../../widgets/shop_avatar.dart';
import '../customer/customer_view.dart';
import '../settings/settings_view.dart';
import 'story_viewer.dart';

/// The Feed: today's specials and live "seats free" moments, Instagram
/// style. Saved shops come first; then everything nearby, nearest first.
class FeedView extends StatelessWidget {
  const FeedView({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = state.feed();
    final stories = state.shopsWithPostsToday();
    final hasSaved = entries.isNotEmpty && entries.first.fromSaved;
    final firstNearby = entries.indexWhere((e) => !e.fromSaved);

    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.lg, Insets.lg, Insets.sm),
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
            SliverToBoxAdapter(child: _EmptyFeed(state: state))
          else
            SliverPadding(
              padding: const EdgeInsets.only(bottom: Insets.xxl),
              sliver: SliverList.builder(
                itemCount: entries.length,
                itemBuilder: (context, i) {
                  final card = FeedCard(state: state, entry: entries[i]);
                  final label = i == 0 && hasSaved
                      ? l10n.feedFromSaved
                      : i == firstNearby
                      ? l10n.feedNearby
                      : null;
                  if (label == null) return card;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.lg, Insets.lg, 0),
                        child: SectionLabel(label),
                      ),
                      card,
                    ],
                  );
                },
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
          height: 100,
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
                        shopId: r.id,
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
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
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

/// One post: header, big picture, like / share / directions / save, caption.
class FeedCard extends StatelessWidget {
  const FeedCard({super.key, required this.state, required this.entry});

  final AppState state;
  final FeedEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final r = entry.restaurant;
    final post = entry.post;
    final now = state.now;
    final distance = shortDistanceText(
      l10n,
      state.distanceTo(r),
      fromCustomer: state.usingRealLocation,
    );
    void open() => openRestaurant(context, state, r.id);
    final hasStory = state.todaysPostsOf(r.id).isNotEmpty;
    if (post == null) return _SeatsFreeCard(state: state, entry: entry, hasStory: hasStory);

    return Padding(
      padding: const EdgeInsets.only(top: Insets.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(Insets.lg, 0, Insets.xs, Insets.sm),
            child: Row(
              children: [
                ShopAvatar(
                  shopId: r.id,
                  cuisines: r.cuisines,
                  photo: state.photoOf(r.id),
                  ring: hasStory,
                  seen: hasStory && !state.hasUnseenStory(r),
                  semanticLabel: hasStory ? l10n.storyOpen : null,
                  onTap: hasStory ? () => openStories(context, state, r) : open,
                ),
                const SizedBox(width: Insets.md),
                Expanded(
                  child: GestureDetector(
                    onTap: open,
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                        Text(
                          '${r.area} · $distance · ${formatAgo(l10n, entry.at, now)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: palette.inkMuted, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                ),
                StatusPill(r.statusAt(now)),
                PopupMenuButton<void>(
                  tooltip: l10n.moreOptions,
                  icon: const Icon(Icons.more_horiz_rounded),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      onTap: () => RestaurantActions.report(context, state, r),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.flag_outlined),
                        title: Text(l10n.reportShop),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Picture. Double-tap to like, like Instagram.
          GestureDetector(
            onTap: open,
            onDoubleTap: state.isLiked(post.id) ? null : () => state.toggleLike(post.id),
            child: AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RestaurantCover(
                    shopId: r.id,
                    cuisines: r.cuisines,
                    photo: state.postPhoto(post) ?? state.photoOf(r.id),
                    pictureSize: 190,
                  ),
                  Positioned(left: Insets.md, bottom: Insets.md, child: PostKindLabel(post.kind)),
                ],
              ),
            ),
          ),
          // Actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.xs),
            child: Row(
              children: [
                _LikeButton(state: state, post: post),
                IconButton(
                  tooltip: l10n.share,
                  onPressed: () => RestaurantActions.shareRestaurant(context, state, r),
                  icon: const Icon(Icons.send_rounded),
                ),
                Link(
                  uri: state.directionsTo(r),
                  target: LinkTarget.blank,
                  builder: (context, followLink) => IconButton(
                    tooltip: l10n.directions,
                    onPressed: () {
                      state.recordInsight(r.id, InsightKind.directions);
                      followLink?.call();
                    },
                    icon: const Icon(Icons.directions_rounded),
                  ),
                ),
                const Spacer(),
                _SaveIcon(state: state, restaurant: r),
              ],
            ),
          ),
          // Caption
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${r.name}  ',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  TextSpan(text: post.text),
                ],
              ),
              style: const TextStyle(fontSize: 15, height: 1.35),
            ),
          ),
          const SizedBox(height: Insets.md),
          Divider(height: 1, color: palette.line),
        ],
      ),
    );
  }
}

/// Automatic card when a shop turns to Seats free: small, so it doesn't
/// crowd out real posts.
class _SeatsFreeCard extends StatelessWidget {
  const _SeatsFreeCard({required this.state, required this.entry, required this.hasStory});

  final AppState state;
  final FeedEntry entry;
  final bool hasStory;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = entry.restaurant;
    final style = StatusStyle.of(context, LiveStatus.seatsFree);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.md, Insets.lg, 0),
      child: Material(
        color: style.background,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Corners.md)),
        child: InkWell(
          customBorder: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Corners.md)),
          onTap: () => openRestaurant(context, state, r.id),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Insets.md, Insets.md, Insets.xs, Insets.md),
            child: Row(
              children: [
                ShopAvatar(
                  shopId: r.id,
                  cuisines: r.cuisines,
                  photo: state.photoOf(r.id),
                  size: 48,
                  ring: hasStory,
                  seen: hasStory && !state.hasUnseenStory(r),
                  semanticLabel: hasStory ? l10n.storyOpen : null,
                  onTap: hasStory ? () => openStories(context, state, r) : null,
                ),
                const SizedBox(width: Insets.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                      ),
                      Text(
                        l10n.feedSeatsFreeCaption,
                        style: TextStyle(color: style.foreground, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${shortDistanceText(l10n, state.distanceTo(r), fromCustomer: state.usingRealLocation)} · '
                        '${formatAgo(l10n, entry.at, state.now)}',
                        style: TextStyle(color: context.palette.inkMuted, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                Link(
                  uri: state.directionsTo(r),
                  target: LinkTarget.blank,
                  builder: (context, followLink) => IconButton(
                    tooltip: l10n.directions,
                    onPressed: () {
                      state.recordInsight(r.id, InsightKind.directions);
                      followLink?.call();
                    },
                    icon: Icon(Icons.directions_rounded, color: style.foreground),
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

class _LikeButton extends StatelessWidget {
  const _LikeButton({required this.state, required this.post});

  final AppState state;
  final ShopPost post;

  @override
  Widget build(BuildContext context) {
    final liked = state.isLiked(post.id);
    final count = state.likeCount(post);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          toggled: liked,
          child: IconButton(
            tooltip: context.l10n.feedLike,
            onPressed: () => state.toggleLike(post.id),
            icon: Icon(
              liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: liked ? context.palette.brand : null,
            ),
          ),
        ),
        if (count > 0)
          Padding(
            padding: const EdgeInsets.only(right: Insets.xs),
            child: Text('$count', style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
      ],
    );
  }
}

class _SaveIcon extends StatelessWidget {
  const _SaveIcon({required this.state, required this.restaurant});

  final AppState state;
  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    final saved = state.isSaved(restaurant.id);
    return Semantics(
      toggled: saved,
      child: IconButton(
        tooltip: saved ? context.l10n.unsaveTooltip : context.l10n.saveTooltip,
        onPressed: () => RestaurantActions.toggleSave(context, state, restaurant),
        icon: Icon(
          saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          color: saved ? context.palette.brand : null,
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
