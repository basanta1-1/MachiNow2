import 'package:material_ui/material_ui.dart';

import '../../data/insights_store.dart';
import '../../domain/restaurant.dart';
import '../../domain/shop_post.dart';
import '../../state/app_state.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/shop_avatar.dart';
import '../customer/restaurant_detail_screen.dart';

/// Opens a shop's posts from today full screen, like Instagram stories.
/// Does nothing when the shop has none.
void openStories(
  BuildContext context,
  AppState state,
  Restaurant restaurant, {
  bool showShopButton = true,
}) {
  final posts = state.todaysPostsOf(restaurant.id);
  if (posts.isEmpty) return;
  Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, _, _) => StoryViewer(
        state: state,
        restaurant: restaurant,
        posts: posts,
        showShopButton: showShopButton,
      ),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

/// Full-screen posts: tap the right side for the next one, the left side to
/// go back, hold to pause. Each one moves on by itself after a few seconds.
class StoryViewer extends StatefulWidget {
  const StoryViewer({
    super.key,
    required this.state,
    required this.restaurant,
    required this.posts,
    this.showShopButton = true,
  });

  static const perPost = Duration(seconds: 5);

  final AppState state;
  final Restaurant restaurant;
  final List<ShopPost> posts;

  /// Off when opened from the restaurant's own page.
  final bool showShopButton;

  @override
  State<StoryViewer> createState() => _StoryViewerState();
}

class _StoryViewerState extends State<StoryViewer> with SingleTickerProviderStateMixin {
  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: StoryViewer.perPost,
  )..addStatusListener(_onStatus);
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _progress.forward();
    _markSeen();
  }

  void _markSeen() => widget.state.markPostSeen(widget.posts[_index].id);

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _next();
  }

  void _next() {
    if (_index + 1 >= widget.posts.length) {
      Navigator.of(context).maybePop();
      return;
    }
    setState(() => _index++);
    _markSeen();
    _progress.forward(from: 0);
  }

  void _previous() {
    if (_index > 0) setState(() => _index--);
    _progress.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final r = widget.restaurant;
    final post = widget.posts[_index];
    final l10n = context.l10n;
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTapUp: (details) => details.globalPosition.dx < width / 3 ? _previous() : _next(),
        onLongPressStart: (_) => _progress.stop(),
        onLongPressEnd: (_) => _progress.forward(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            RestaurantCover(
              shopId: r.id,
              cuisines: r.cuisines,
              photo: state.postPhoto(post) ?? state.photoOf(r.id),
              pictureSize: 230,
            ),
            // Shades so white text stays readable on any photo.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x99000000),
                    Color(0x00000000),
                    Color(0x00000000),
                    Color(0xCC000000),
                  ],
                  stops: [0, 0.22, 0.5, 1],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Insets.md, Insets.sm, Insets.md, Insets.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ProgressBars(count: widget.posts.length, index: _index, progress: _progress),
                    const SizedBox(height: Insets.md),
                    Row(
                      children: [
                        ShopAvatar(
                          shopId: r.id,
                          cuisines: r.cuisines,
                          photo: state.photoOf(r.id),
                          size: 36,
                        ),
                        const SizedBox(width: Insets.sm),
                        Expanded(
                          child: Text(
                            '${r.name}  ·  ${formatAgo(l10n, post.createdAt, state.now)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(Icons.close_rounded, color: Colors.white),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Align(alignment: Alignment.centerLeft, child: PostKindLabel(post.kind)),
                    const SizedBox(height: Insets.md),
                    Text(
                      post.text,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: Insets.lg),
                    Row(
                      children: [
                        ListenableBuilder(
                          listenable: state,
                          builder: (context, _) {
                            final liked = state.isLiked(post.id);
                            return IconButton(
                              tooltip: l10n.feedLike,
                              onPressed: () => state.toggleLike(post.id),
                              icon: Icon(
                                liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                color: liked ? context.palette.brand : Colors.white,
                                size: 30,
                              ),
                            );
                          },
                        ),
                        const Spacer(),
                        if (widget.showShopButton)
                          FilledButton.icon(
                            onPressed: () {
                              state.recordInsight(r.id, InsightKind.view);
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      RestaurantDetailScreen(state: state, restaurantId: r.id),
                                ),
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              minimumSize: const Size(0, 44),
                            ),
                            icon: const Icon(Icons.storefront_rounded),
                            label: Text(l10n.storySeeShop),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressBars extends StatelessWidget {
  const _ProgressBars({required this.count, required this.index, required this.progress});

  final int count;
  final int index;
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      builder: (context, _) => Row(
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.all(Corners.pill),
                child: LinearProgressIndicator(
                  value: i < index ? 1 : (i == index ? progress.value : 0),
                  minHeight: 3,
                  backgroundColor: Colors.white.withValues(alpha: 0.35),
                  valueColor: const AlwaysStoppedAnimation(Colors.white),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The gradient label on a post, e.g. "Today's special".
class PostKindLabel extends StatelessWidget {
  const PostKindLabel(this.kind, {super.key});

  final PostKind kind;

  @override
  Widget build(BuildContext context) {
    final icon = switch (kind) {
      PostKind.special => Icons.local_fire_department_rounded,
      PostKind.offer => Icons.sell_rounded,
      PostKind.newDish => Icons.auto_awesome_rounded,
      PostKind.news => Icons.campaign_rounded,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: context.palette.brand,
        borderRadius: const BorderRadius.all(Corners.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: context.palette.onBrand),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              postKindLabel(context.l10n, kind),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: context.palette.onBrand, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
