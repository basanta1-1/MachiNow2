import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/link.dart';

import '../../domain/formatters.dart';
import '../../domain/restaurant.dart';
import '../../domain/shop_time.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/actions.dart';
import '../../domain/shop_post.dart';
import '../../widgets/common.dart';
import '../../widgets/noren.dart';
import 'directions_button.dart';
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

  static const _wideFrom = 760.0;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final top = [
      _Answer(restaurant: r, state: state),
      const SizedBox(height: Insets.lg),
      _Facts(restaurant: r, state: state),
      const SizedBox(height: Insets.lg),
      _Actions(restaurant: r, state: state),
    ];
    final sections = _sections(context);
    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            children: [
              _bar(context),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < _wideFrom) {
                      return ListView(
                        padding: const EdgeInsets.fromLTRB(
                          Insets.lg,
                          Insets.sm,
                          Insets.lg,
                          Insets.xxl,
                        ),
                        children: [...top, ...sections],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 392,
                          child: ListView(
                            primary: false,
                            padding: const EdgeInsets.all(Insets.lg),
                            children: top,
                          ),
                        ),
                        Expanded(
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(Insets.lg, 0, Insets.lg, Insets.xxl),
                            children: sections,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bar(BuildContext context) {
    final r = restaurant;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Insets.xs, vertical: Insets.xs),
      child: Row(
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const Spacer(),
          IconButton(
            tooltip: l10n.share,
            onPressed: () => RestaurantActions.shareRestaurant(context, state, r),
            icon: const Icon(Icons.ios_share_rounded),
          ),
          SaveButton(
            shopName: r.name,
            saved: state.isSaved(r.id),
            onPressed: () => RestaurantActions.toggleSave(context, state, r),
          ),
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
              if (state.isAdmin)
                PopupMenuItem(
                  onTap: () => _setDemo(context, on: !r.isDemo),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.science_outlined),
                    title: Text(r.isDemo ? l10n.adminUnmarkDemo : l10n.adminMarkDemo),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Everything below the answer, most useful first, a line between each.
  List<Widget> _sections(BuildContext context) {
    final r = restaurant;
    final now = state.now;
    final posts = state.todaysPostsOf(r.id);
    return [
      if (!r.hasJoined) ...[
        const SizedBox(height: Insets.xl),
        _InviteCard(restaurant: r, state: state),
      ],
      if (posts.isNotEmpty)
        InfoSection(
          title: context.l10n.detailToday,
          child: _Today(state: state, restaurant: r, posts: posts),
        ),
      if (r.menuLines.isNotEmpty)
        InfoSection(
          title: context.l10n.infoMenu,
          child: ShopMenu(lines: r.menuLines),
        ),
      if (r.busyHours.isNotEmpty)
        InfoSection(
          title: context.l10n.usuallyBusy,
          child: _BusyHours(hours: r.busyHours, now: now),
        ),
      InfoSection(
        title: context.l10n.infoVisit,
        child: VisitInfo(restaurant: r, now: now),
      ),
      const SizedBox(height: Insets.lg),
      _TrustNote(restaurant: r, now: now),
    ];
  }
}

/// The top of the page, on the shop's sign: can I eat here now, how sure is
/// that, and which shop is it.
class _Answer extends StatelessWidget {
  const _Answer({required this.restaurant, required this.state});

  final Restaurant restaurant;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final l10n = context.l10n;
    final now = state.now;
    final text = Theme.of(context).textTheme;
    final answer = r.answerAt(now);
    final live = answer != Answer.unsure;
    final ink = ShopSign.inkOn(context, answer);
    final body = text.bodyMedium?.copyWith(color: ink);
    final photo = state.photoOf(r.id);
    final note = confirmedText(l10n, r, now);
    final large = MediaQuery.textScalerOf(context).scale(10) > 15;
    return ShopSign(
      answer: answer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Insets.xl, Insets.xl, Insets.lg, Insets.lg),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    statusHeadline(context, r, now),
                    style: text.displaySmall?.copyWith(color: ink),
                  ),
                  if (note != null) Text(note, style: body),
                  if (live && r.countsSeats && r.peopleWaiting > 0)
                    Text(l10n.peopleWaitingNow(r.peopleWaiting), style: body),
                  if (live && r.waitNotPosted) Text(l10n.askAtDoor, style: body),
                  const SizedBox(height: Insets.lg),
                  Semantics(
                    header: true,
                    child: Text(r.name, style: text.headlineSmall?.copyWith(color: ink)),
                  ),
                  if (r.isDemo) Text(l10n.demoTag, style: body),
                ],
              ),
            ),
            if (!large) ...[
              const SizedBox(width: Insets.sm),
              ExcludeSemantics(child: ShopPicture(r, photo: photo, size: 120)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Where, how much, what, and until when: two or three plain lines.
class _Facts extends StatelessWidget {
  const _Facts({required this.restaurant, required this.state});

  final Restaurant restaurant;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final closes = r.closesAt(state.now);
    final walk = shortWalkText(l10n, state.distanceTo(r));
    final food = {
      if (r.specialDish.isNotEmpty) r.specialDish,
      for (final c in r.cuisines) cuisineName(context, c),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          [
            state.usingRealLocation
                ? walk
                : '$walk${context.isJapanese ? '、' : ' '}${l10n.fromShibuyaStation}',
            r.area,
          ].join(' · '),
          style: text.bodyLarge,
        ),
        Text(
          [
            if (closes != null) l10n.openUntil(formatClock(closes)),
            if (r.priceLevel > 0) priceDescription(l10n, r.priceLevel),
          ].join(' · '),
          style: text.bodyLarge,
        ),
        Text(food.join(' · '), style: text.bodyLarge?.copyWith(color: context.palette.inkMuted)),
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

/// Directions, and the alert for free seats. When nobody confirmed the seats
/// lately and the shop shows its number, calling first comes before both.
class _Actions extends StatelessWidget {
  const _Actions({required this.restaurant, required this.state});

  final Restaurant restaurant;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final l10n = context.l10n;
    final palette = context.palette;
    final notifying = state.isNotifying(r.id);
    final callFirst =
        r.answerAt(state.now) == Answer.unsure && r.showPhone && isValidPhone(r.phone);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (callFirst) ...[
          Link(
            uri: phoneLink(r),
            builder: (context, call) => FilledButton.icon(
              onPressed: call,
              icon: const Icon(Icons.call_rounded),
              label: Text(l10n.call),
            ),
          ),
          const SizedBox(height: Insets.md),
        ],
        Row(
          children: [
            Expanded(
              child: DirectionsButton(
                state: state,
                restaurant: r,
                filled: !callFirst,
                style: callFirst
                    ? OutlinedButton.styleFrom(minimumSize: const Size(0, 52))
                    : FilledButton.styleFrom(minimumSize: const Size(0, 52)),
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
                          backgroundColor: palette.brandSoft,
                          foregroundColor: palette.brandDark,
                          side: BorderSide(color: palette.brandSoft),
                        )
                      : OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
                  icon: Icon(
                    notifying
                        ? Icons.notifications_active_rounded
                        : Icons.notifications_none_rounded,
                  ),
                  label: Text(notifying ? l10n.notifyOn : l10n.notifyMe),
                ),
              ),
            ],
          ],
        ),
        if (notifying) ...[
          const SizedBox(height: Insets.sm),
          Text(
            l10n.notifyNote,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.inkMuted),
          ),
        ],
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
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.busyAt(formatHours(hours)), style: text.bodyLarge),
        if (bestTimeText(context.l10n, hours, now) case final hint?)
          Text(hint, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: Insets.md),
        // Says the same as the sentence above.
        ExcludeSemantics(child: _bars(context)),
        const SizedBox(height: Insets.sm),
        Text(
          context.l10n.busyLegendSource,
          style: text.bodySmall?.copyWith(color: context.palette.inkMuted),
        ),
      ],
    );
  }

  Widget _bars(BuildContext context) {
    final palette = context.palette;
    final small = Theme.of(context).textTheme.bodySmall;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var h = _firstHour; h <= _lastHour; h++)
          Expanded(
            child: Column(
              children: [
                Container(
                  height: hours.contains(h) ? 36 : 12,
                  margin: const EdgeInsets.symmetric(horizontal: 1.5),
                  color: h == currentHour
                      ? palette.brand
                      : hours.contains(h)
                      ? palette.inkMuted
                      : palette.line,
                ),
                const SizedBox(height: Insets.xs),
                // Wider than its bar, so it may run over the empty ones beside.
                SizedBox(
                  height: 22,
                  child: OverflowBox(
                    maxWidth: 48,
                    child: Text(
                      h == currentHour
                          ? context.l10n.busyLegendNow
                          : h % 3 == 0 && (h - currentHour).abs() > 1
                          ? '$h'
                          : '',
                      maxLines: 1,
                      softWrap: false,
                      textScaler: TextScaler.noScaling,
                      style: small?.copyWith(
                        color: h == currentHour ? palette.brandDark : palette.inkMuted,
                        fontWeight: h == currentHour ? FontWeight.w700 : null,
                      ),
                    ),
                  ),
                ),
              ],
            ),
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
    final text = [
      restaurant.hasJoined
          ? context.l10n.trustJoined(formatAgo(context.l10n, restaurant.updatedAt, now))
          : context.l10n.trustNotJoined,
      if (restaurant.isDemo) context.l10n.demoNote,
    ].join(' ');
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

/// The shop's posts from the last 24 hours, newest first. Tapping one plays
/// them full screen, like stories.
class _Today extends StatelessWidget {
  const _Today({required this.state, required this.restaurant, required this.posts});

  final AppState state;
  final Restaurant restaurant;
  final List<ShopPost> posts;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final post in posts.reversed)
          Semantics(
            button: true,
            child: InkWell(
              onTap: () => openStories(context, state, restaurant, showShopButton: false),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Insets.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${postKindLabel(l10n, post.kind)} · '
                            '${formatAgo(l10n, post.createdAt, state.now)}',
                            style: text.bodySmall?.copyWith(color: context.palette.brandDark),
                          ),
                          Text(post.text, style: text.bodyLarge),
                        ],
                      ),
                    ),
                    if (state.postPhoto(post) case final photo?) ...[
                      const SizedBox(width: Insets.md),
                      ShopPicture(restaurant, photo: photo, size: 72),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
