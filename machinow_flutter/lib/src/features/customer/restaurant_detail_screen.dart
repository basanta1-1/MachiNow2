import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/link.dart';

import '../../domain/formatters.dart';
import '../../domain/restaurant.dart';
import '../../domain/shop_time.dart';
import '../../data/insights_store.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/actions.dart';
import '../../domain/shop_post.dart';
import '../../widgets/common.dart';
import '../../widgets/shop_avatar.dart';
import 'restaurant_info.dart';
import '../feed/story_viewer.dart';
import '../../text/texts.dart';

/// What a customer sees after tapping a restaurant. Read-only by design.
class RestaurantDetailScreen extends StatelessWidget {
  const RestaurantDetailScreen({super.key, required this.state, required this.restaurantId});

  final AppState state;
  final String restaurantId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final r = state.restaurantById(restaurantId);
        // Shops waiting for review (or rejected) are never shown to customers.
        if (r == null || !r.isApproved) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(context.l10n.noLongerListed)),
          );
        }
        return Scaffold(
          body: _DetailBody(restaurant: r, state: state),
        );
      },
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.restaurant, required this.state});

  final Restaurant restaurant;
  final AppState state;

  Future<void> _setDemo(BuildContext context, {required bool on}) =>
      saveWithFeedback(context, () => state.setDemo(restaurant.id, on: on));

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final now = state.now;
    final status = r.statusAt(now);
    final textTheme = Theme.of(context).textTheme;
    final todaysPosts = state.todaysPostsOf(r.id);
    final palette = context.palette;

    Widget circleButton({
      required IconData icon,
      required String tooltip,
      required VoidCallback onPressed,
    }) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: IconButton.filled(
        tooltip: tooltip,
        style: IconButton.styleFrom(backgroundColor: palette.surface, foregroundColor: palette.ink),
        onPressed: onPressed,
        icon: Icon(icon),
      ),
    );

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 240,
          backgroundColor: palette.canvas,
          leading: Padding(
            padding: const EdgeInsets.all(4),
            child: IconButton.filled(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              style: IconButton.styleFrom(
                backgroundColor: palette.surface,
                foregroundColor: palette.ink,
              ),
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
          ),
          actions: [
            circleButton(
              icon: Icons.ios_share_rounded,
              tooltip: context.l10n.share,
              onPressed: () => RestaurantActions.shareRestaurant(context, state, r),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: SaveButton(
                shopName: r.name,
                background: context.palette.surface,
                saved: state.isSaved(r.id),
                onPressed: () => RestaurantActions.toggleSave(context, state, r),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 4, right: Insets.sm),
              child: PopupMenuButton<void>(
                tooltip: context.l10n.moreOptions,
                style: IconButton.styleFrom(
                  backgroundColor: palette.surface,
                  foregroundColor: palette.ink,
                ),
                icon: const Icon(Icons.more_horiz_rounded),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    onTap: () => RestaurantActions.report(context, state, r),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.flag_outlined),
                      title: Text(context.l10n.reportShop),
                    ),
                  ),
                  if (state.isAdmin)
                    PopupMenuItem(
                      onTap: () => _setDemo(context, on: !r.isDemo),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.science_outlined),
                        title: Text(
                          r.isDemo ? context.l10n.adminUnmarkDemo : context.l10n.adminMarkDemo,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: RestaurantCover(
              shopId: r.id,
              cuisines: r.cuisines,
              photo: state.photoOf(r.id),
              pictureSize: 176,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.lg, Insets.lg, Insets.xxl),
          sliver: SliverList.list(
            children: [
              Row(
                children: [
                  if (todaysPosts.isNotEmpty) ...[
                    ShopAvatar(
                      shopId: r.id,
                      cuisines: r.cuisines,
                      photo: state.photoOf(r.id),
                      size: 52,
                      ring: true,
                      seen: !state.hasUnseenStory(r),
                      semanticLabel: context.l10n.storyOpen,
                      onTap: () => openStories(context, state, r, showShopButton: false),
                    ),
                    const SizedBox(width: Insets.md),
                  ],
                  Expanded(child: Text(r.name, style: textTheme.headlineSmall)),
                ],
              ),
              const SizedBox(height: Insets.sm),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (r.specialDish.isNotEmpty)
                    Tag(
                      context.l10n.knownFor(r.specialDish),
                      icon: Icons.star_rounded,
                      color: palette.brandDark,
                      background: palette.brandSoft,
                    ),
                  for (final c in r.cuisines) Tag(cuisineName(context, c)),
                ],
              ),
              const SizedBox(height: Insets.md),
              Row(
                children: [
                  Icon(Icons.place_outlined, size: 18, color: palette.inkMuted),
                  const SizedBox(width: Insets.xs),
                  Expanded(
                    child: Text(
                      [
                        r.area,
                        if (r.priceLevel > 0) priceDescription(context.l10n, r.priceLevel),
                        distanceText(
                          context.l10n,
                          state.distanceTo(r),
                          fromCustomer: state.usingRealLocation,
                        ),
                      ].join(' · '),
                      style: TextStyle(color: palette.inkMuted),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Insets.lg),
              if (r.isDemo) ...[
                Row(
                  children: [
                    const DemoTag(),
                    const SizedBox(width: Insets.sm),
                    Expanded(
                      child: Text(
                        context.l10n.demoNote,
                        style: TextStyle(color: palette.inkMuted, fontSize: 13),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Insets.lg),
              ],
              _Actions(restaurant: r, state: state),
              const SizedBox(height: Insets.xl),
              if (todaysPosts.isNotEmpty) ...[
                _TodaySection(state: state, restaurant: r, posts: todaysPosts),
                const SizedBox(height: Insets.lg),
              ],
              if (!r.hasJoined) ...[
                _InviteCard(restaurant: r, state: state),
                const SizedBox(height: Insets.lg),
              ],
              Panel(
                child: _LiveSection(restaurant: r, status: status, now: now),
              ),
              const SizedBox(height: Insets.lg),
              RestaurantInfo(restaurant: r, now: now),
              if (r.busyHours.isNotEmpty) ...[
                const SizedBox(height: Insets.lg),
                Panel(
                  child: _BusyHours(hours: r.busyHours, now: now),
                ),
              ],
              const SizedBox(height: Insets.lg),
              _TrustNote(restaurant: r, now: now),
            ],
          ),
        ),
      ],
    );
  }
}

/// Growth loop for the shop side: customers invite places that haven't joined.
class _InviteCard extends StatelessWidget {
  const _InviteCard({required this.restaurant, required this.state});

  final Restaurant restaurant;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(Insets.lg),
      decoration: BoxDecoration(
        color: context.palette.brand,
        borderRadius: const BorderRadius.all(Corners.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.inviteTitle,
            style: TextStyle(
              color: context.palette.onBrand,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: Insets.xs),
          Text(
            l10n.inviteBody,
            style: TextStyle(
              color: context.palette.onBrand,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: Insets.md),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: context.palette.onBrand,
              foregroundColor: context.palette.brand,
              minimumSize: const Size(0, 44),
            ),
            onPressed: () => RestaurantActions.shareTextAndConfirm(
              context,
              state,
              l10n.inviteText(restaurant.name),
            ),
            icon: const Icon(Icons.send_rounded),
            label: Text(l10n.inviteButton),
          ),
        ],
      ),
    );
  }
}

/// "Directions" opens the phone's map app; "Notify me" turns on its alert.
class _Actions extends StatelessWidget {
  const _Actions({required this.restaurant, required this.state});

  final Restaurant restaurant;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final notifying = state.isNotifying(r.id);
    final buttons = Row(
      children: [
        Expanded(
          // A real link (an <a> tag on the web), so it opens the map app or a
          // new tab everywhere, even where pop-ups are blocked.
          child: Link(
            uri: state.directionsTo(r),
            target: LinkTarget.blank,
            builder: (context, followLink) => FilledButton.icon(
              onPressed: () {
                state.recordInsight(r.id, InsightKind.directions);
                followLink?.call();
              },
              icon: const Icon(Icons.directions_rounded),
              label: Text(context.l10n.directions),
            ),
          ),
        ),
        if (r.hasJoined) ...[
          const SizedBox(width: Insets.md),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => RestaurantActions.toggleNotify(context, state, r),
              style: notifying
                  ? OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 52),
                      backgroundColor: context.palette.brandSoft,
                      foregroundColor: context.palette.brandDark,
                      side: BorderSide(color: context.palette.brandSoft),
                    )
                  : OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
              icon: Icon(
                notifying ? Icons.notifications_active_rounded : Icons.notifications_none_rounded,
              ),
              label: Text(notifying ? context.l10n.notifyOn : context.l10n.notifyMe),
            ),
          ),
        ],
      ],
    );
    final l10n = context.l10n;
    final small = TextStyle(color: context.palette.inkMuted, fontSize: 13, height: 1.4);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buttons,
        const SizedBox(height: Insets.sm),
        Text(
          [
            kIsWeb ? l10n.directionsNote : l10n.directionsNoteApp,
            if (!state.usingRealLocation) l10n.directionsNoteShibuya,
            if (notifying) l10n.notifyNote,
          ].join(' '),
          style: small,
        ),
        if (!state.usingRealLocation)
          TextButton.icon(
            onPressed: state.isLocating ? null : () => RestaurantActions.locate(context, state),
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            icon: const Icon(Icons.my_location_rounded, size: 18),
            label: Text(state.isLocating ? l10n.locating : l10n.useMyLocation),
          ),
      ],
    );
  }
}

class _LiveSection extends StatelessWidget {
  const _LiveSection({required this.restaurant, required this.status, required this.now});

  final Restaurant restaurant;
  final LiveStatus status;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final headline = switch (status) {
      LiveStatus.noLiveData => context.l10n.notJoinedLong,
      LiveStatus.closed => closedSentence(context, r, now),
      LiveStatus.outdated => context.l10n.outdatedLong,
      _ => seatsSentence(context.l10n, r),
    };
    final wait = waitText(context.l10n, r);
    final isLive =
        status == LiveStatus.seatsFree ||
        status == LiveStatus.normal ||
        status == LiveStatus.busy ||
        status == LiveStatus.full;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(context.l10n.rightNow),
        StatusPill(status, large: true),
        const SizedBox(height: Insets.md),
        Text(headline, style: const TextStyle(fontSize: 16, height: 1.35)),
        if (isLive && (r.countsSeats || wait != null)) ...[
          const SizedBox(height: Insets.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (r.countsSeats) ...[
                Expanded(
                  child: _Metric(
                    label: context.l10n.metricSeatsOpen,
                    value: '${r.seatsOpen}/${r.seats}',
                  ),
                ),
                Expanded(
                  child: _Metric(label: context.l10n.metricWaiting, value: '${r.peopleWaiting}'),
                ),
              ],
              Expanded(
                child: _Metric(
                  label: context.l10n.metricWait,
                  value: wait == null
                      ? context.l10n.metricNone
                      : r.waitNotPosted
                      ? context.l10n.metricAsk
                      : formatWait(context.l10n, r.waitMinutes),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: context.palette.inkMuted, fontSize: 13)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
      ],
    );
  }
}

/// A strip of hours 10:00–23:00, with busy hours filled in.
class _BusyHours extends StatelessWidget {
  const _BusyHours({required this.hours, required this.now});

  static const _firstHour = 10;
  static const _lastHour = 23;

  final List<int> hours;
  final DateTime now;

  int get currentHour => shopTime(now).hour;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(context.l10n.usuallyBusy),
        if (bestTimeText(context.l10n, hours, now) case final hint?) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: Insets.md, vertical: Insets.sm),
            margin: const EdgeInsets.only(bottom: Insets.md),
            decoration: const BoxDecoration(
              color: Color(0xFFFFF3D3),
              borderRadius: BorderRadius.all(Corners.sm),
            ),
            child: Row(
              children: [
                const Icon(Icons.tips_and_updates_outlined, size: 18, color: Color(0xFF8A6400)),
                const SizedBox(width: Insets.sm),
                Expanded(
                  child: Text(
                    hint,
                    style: const TextStyle(color: Color(0xFF6B4E00), fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ],
        Text(formatHours(hours), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        const SizedBox(height: Insets.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var h = _firstHour; h <= _lastHour; h++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1.5),
                  child: Column(
                    children: [
                      Container(
                        height: hours.contains(h) ? 36 : 14,
                        decoration: BoxDecoration(
                          color: hours.contains(h) ? AppColors.mustard : context.palette.fill,
                          borderRadius: const BorderRadius.all(Radius.circular(4)),
                          border: h == currentHour
                              ? Border.all(color: context.palette.ink, width: 1.5)
                              : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        h % 3 == 0 ? '$h' : '',
                        style: TextStyle(fontSize: 11, color: context.palette.inkFaint),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: Insets.sm),
        Wrap(
          spacing: Insets.lg,
          runSpacing: Insets.xs,
          children: [
            _Legend(context.l10n.busyLegendBusy, height: 14, color: AppColors.mustard),
            _Legend(context.l10n.busyLegendQuiet, height: 8, color: context.palette.fill),
            if (currentHour >= _firstHour && currentHour <= _lastHour)
              _Legend(context.l10n.busyLegendNow, height: 14, outlined: true),
          ],
        ),
        const SizedBox(height: Insets.xs),
        Text(
          context.l10n.busyLegendSource,
          style: TextStyle(color: context.palette.inkMuted, fontSize: 12.5),
        ),
      ],
    );
  }
}

/// One line of the chart's key: a small bar and what it means.
class _Legend extends StatelessWidget {
  const _Legend(this.label, {required this.height, this.color, this.outlined = false});

  final String label;
  final double height;
  final Color? color;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.all(Radius.circular(3)),
            border: outlined ? Border.all(color: context.palette.ink, width: 1.5) : null,
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(label, style: TextStyle(color: context.palette.inkMuted, fontSize: 12.5)),
        ),
      ],
    );
  }
}

class _TrustNote extends StatelessWidget {
  const _TrustNote({required this.restaurant, required this.now});

  final Restaurant restaurant;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final text = restaurant.hasJoined
        ? context.l10n.trustJoined(formatAgo(context.l10n, restaurant.updatedAt, now))
        : context.l10n.trustNotJoined;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.verified_user_outlined, size: 18, color: context.palette.inkMuted),
        const SizedBox(width: Insets.sm),
        Expanded(
          child: Text(text, style: TextStyle(color: context.palette.inkMuted, height: 1.4)),
        ),
      ],
    );
  }
}

/// "Today": the shop's posts from the last 24 hours, newest first.
/// Tapping one plays them full screen, like stories.
class _TodaySection extends StatelessWidget {
  const _TodaySection({required this.state, required this.restaurant, required this.posts});

  final AppState state;
  final Restaurant restaurant;
  final List<ShopPost> posts;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Panel(
      padding: const EdgeInsets.symmetric(vertical: Insets.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.sm, Insets.lg, 0),
            child: SectionLabel(l10n.detailToday),
          ),
          for (final post in posts.reversed)
            InkWell(
              onTap: () => openStories(context, state, restaurant, showShopButton: false),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Insets.lg, vertical: Insets.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(child: PostKindLabel(post.kind)),
                        const SizedBox(width: Insets.sm),
                        Text(
                          formatAgo(l10n, post.createdAt, state.now),
                          style: TextStyle(color: context.palette.inkMuted, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: Insets.sm),
                    Text(post.text, style: const TextStyle(fontSize: 15, height: 1.35)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
