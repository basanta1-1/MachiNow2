import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/link.dart';

import '../../domain/cuisines.dart';
import '../../domain/formatters.dart';
import '../../domain/restaurant.dart';
import '../../services/maps_links.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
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
        return Scaffold(
          appBar: AppBar(),
          body: r == null
              ? Center(child: Text(context.l10n.noLongerListed))
              : _DetailBody(restaurant: r, state: state),
        );
      },
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.restaurant, required this.state});

  final Restaurant restaurant;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final now = state.now;
    final status = r.statusAt(now);
    final meters = state.distanceTo(r);
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(Insets.lg, 0, Insets.lg, Insets.xxl),
      children: [
        RestaurantName(r.name, isVerified: r.isVerified, style: textTheme.headlineSmall),
        const SizedBox(height: Insets.sm),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [for (final c in r.cuisines) Tag(cuisineName(context, c))],
        ),
        const SizedBox(height: Insets.md),
        Row(
          children: [
            const Icon(Icons.place_outlined, size: 18, color: AppColors.inkMuted),
            const SizedBox(width: Insets.xs),
            Expanded(
              child: Text(
                [
                  r.area,
                  if (r.priceLevel > 0) priceLabel(r.priceLevel),
                  formatDistance(meters),
                  context.l10n.aboutWalk(walkMinutes(meters)),
                ].join(' · '),
                style: const TextStyle(color: AppColors.inkMuted),
              ),
            ),
          ],
        ),
        const SizedBox(height: Insets.lg),
        _Actions(restaurant: r, state: state),
        const SizedBox(height: Insets.xl),
        Panel(
          child: _LiveSection(restaurant: r, status: status),
        ),
        if (r.busyHours.isNotEmpty) ...[
          const SizedBox(height: Insets.lg),
          Panel(
            child: _BusyHours(hours: r.busyHours, now: now),
          ),
        ],
        const SizedBox(height: Insets.lg),
        _TrustNote(restaurant: r, now: now),
      ],
    );
  }
}

/// "Directions" opens the phone's map app; "Notify me" follows the restaurant.
class _Actions extends StatelessWidget {
  const _Actions({required this.restaurant, required this.state});

  final Restaurant restaurant;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final following = state.isFollowing(r.id);
    return Row(
      children: [
        Expanded(
          // A real link (an <a> tag on the web), so it opens the map app or a
          // new tab everywhere, even where pop-ups are blocked.
          child: Link(
            uri: MapsLinks.directions(r.latitude, r.longitude),
            target: LinkTarget.blank,
            builder: (context, followLink) => FilledButton.icon(
              onPressed: followLink,
              icon: const Icon(Icons.directions_walk_rounded),
              label: Text(context.l10n.directions),
            ),
          ),
        ),
        if (r.hasJoined) ...[
          const SizedBox(width: Insets.md),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _toggleFollow(context, following),
              style: following
                  ? OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 52),
                      backgroundColor: AppColors.brandSoft,
                      foregroundColor: AppColors.brandDark,
                      side: const BorderSide(color: AppColors.brandSoft),
                    )
                  : OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
              icon: Icon(
                following ? Icons.notifications_active_rounded : Icons.notifications_none_rounded,
              ),
              label: Text(following ? context.l10n.filterFollowing : context.l10n.notifyMe),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _toggleFollow(BuildContext context, bool following) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    await state.setFollowing(restaurant.id, follow: !following);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            following ? l10n.stoppedFollowing(restaurant.name) : l10n.willNotify(restaurant.name),
          ),
        ),
      );
  }
}

class _LiveSection extends StatelessWidget {
  const _LiveSection({required this.restaurant, required this.status});

  final Restaurant restaurant;
  final LiveStatus status;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final headline = switch (status) {
      LiveStatus.noLiveData => context.l10n.notJoinedLong,
      LiveStatus.closed => context.l10n.closedNow,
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
        Text(label, style: const TextStyle(color: AppColors.inkMuted, fontSize: 13)),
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

  int get currentHour => now.hour;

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
                          color: hours.contains(h) ? AppColors.saffron : AppColors.fill,
                          borderRadius: const BorderRadius.all(Radius.circular(4)),
                          border: h == currentHour
                              ? Border.all(color: AppColors.ink, width: 1.5)
                              : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        h % 3 == 0 ? '$h' : '',
                        style: const TextStyle(fontSize: 11, color: AppColors.inkFaint),
                      ),
                    ],
                  ),
                ),
              ),
          ],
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
        const Icon(Icons.verified_user_outlined, size: 18, color: AppColors.inkMuted),
        const SizedBox(width: Insets.sm),
        Expanded(
          child: Text(text, style: const TextStyle(color: AppColors.inkMuted, height: 1.4)),
        ),
      ],
    );
  }
}
