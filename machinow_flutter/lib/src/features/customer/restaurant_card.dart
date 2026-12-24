import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../domain/restaurant.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/shop_avatar.dart';

/// One restaurant in a list: cover on top, live status on it, details below.
class RestaurantCard extends StatelessWidget {
  const RestaurantCard({
    super.key,
    required this.restaurant,
    required this.distanceMeters,
    required this.fromCustomer,
    required this.now,
    required this.onTap,
    required this.saved,
    required this.onToggleSave,
    this.photo,
    this.onOpenStory,
    this.storySeen = false,
    this.matched = const {},
  });

  static const coverHeight = 136.0;

  final Restaurant restaurant;
  final double distanceMeters;

  /// Measured from the customer, not from the Shibuya Station fallback.
  final bool fromCustomer;
  final DateTime now;
  final VoidCallback onTap;
  final bool saved;
  final VoidCallback onToggleSave;
  final Uint8List? photo;

  /// Set when the shop posted today: shows its picture with a story ring.
  final VoidCallback? onOpenStory;

  /// All of today's posts were watched: grey ring.
  final bool storySeen;

  /// Tags the current search or filters hit: shown first and highlighted.
  final Set<String> matched;

  static const _maxTags = 6;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final palette = context.palette;
    final status = r.statusAt(now);
    final tags = [
      ...r.cuisines.where(matched.contains),
      ...r.cuisines.where((c) => !matched.contains(c)),
    ];
    final highlight = status == LiveStatus.seatsFree;

    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Corners.lg),
        side: BorderSide(
          color: highlight
              ? StatusStyle.of(context, status).foreground.withValues(alpha: 0.45)
              : palette.line,
          width: highlight ? 1.5 : 1,
        ),
      ),
      // No clip layer: the cover rounds its own top corners instead.
      child: InkWell(
        onTap: onTap,
        customBorder: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Corners.lg)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: coverHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RestaurantCover(
                    cuisines: r.cuisines,
                    photo: photo,
                    decorations: false,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(23)),
                  ),
                  Positioned(left: Insets.md, top: Insets.md, child: _StatusOnCover(status)),
                  Positioned(
                    right: Insets.sm,
                    top: Insets.sm,
                    child: SaveButton(saved: saved, onPressed: onToggleSave),
                  ),
                  Positioned(
                    left: Insets.md,
                    // Leaves room for the story picture.
                    right: onOpenStory == null ? Insets.md : 76,
                    bottom: Insets.md,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: _DistanceBadge(
                        distanceText(context.l10n, distanceMeters, fromCustomer: fromCustomer),
                      ),
                    ),
                  ),
                  if (onOpenStory case final openStory?)
                    Positioned(
                      right: Insets.md,
                      bottom: Insets.md,
                      child: ShopAvatar(
                        cuisines: r.cuisines,
                        photo: photo,
                        size: 52,
                        ring: true,
                        seen: storySeen,
                        semanticLabel: context.l10n.storyOpen,
                        onTap: openStory,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.md, Insets.lg, Insets.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      r.area,
                      if (r.priceLevel > 0) priceDescription(context.l10n, r.priceLevel),
                      if (r.hasJoined)
                        context.l10n.updatedAgo(formatAgo(context.l10n, r.updatedAt, now)),
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: palette.inkMuted, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: Insets.md),
                  Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            if (r.isDemo) const DemoTag(),
                            if (r.specialDish.isNotEmpty)
                              Tag(
                                r.specialDish,
                                icon: Icons.star_rounded,
                                color: palette.brandDark,
                                background: palette.brandSoft,
                              ),
                            for (final c in tags.take(_maxTags))
                              if (matched.contains(c))
                                Tag(
                                  cuisineName(context, c),
                                  icon: Icons.check_rounded,
                                  color: palette.brandDark,
                                  background: palette.brandSoft,
                                )
                              else
                                Tag(cuisineName(context, c)),
                            if (tags.length > _maxTags)
                              Tag(context.l10n.moreTags(tags.length - _maxTags)),
                          ],
                        ),
                      ),
                      if (_trailing(context, r, status) case final trailing?) ...[
                        const SizedBox(width: Insets.sm),
                        trailing,
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget? _trailing(BuildContext context, Restaurant r, LiveStatus status) {
    final isLive = switch (status) {
      LiveStatus.seatsFree || LiveStatus.normal || LiveStatus.busy || LiveStatus.full => true,
      _ => false,
    };
    if (!isLive) return null;
    final wait = waitText(context.l10n, r);
    if (wait != null) return Tag(wait, icon: Icons.schedule_rounded);
    if (r.countsSeats) return Tag(seatsBadge(context.l10n, r), icon: Icons.event_seat_outlined);
    return null;
  }
}

/// The status pill, on a solid backing so it reads on any photo.
class _StatusOnCover extends StatelessWidget {
  const _StatusOnCover(this.status);

  final LiveStatus status;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: const BorderRadius.all(Corners.pill),
      ),
      child: StatusPill(status),
    );
  }
}

class _DistanceBadge extends StatelessWidget {
  const _DistanceBadge(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: const BoxDecoration(
        color: Color(0xA6000000),
        borderRadius: BorderRadius.all(Corners.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.near_me_rounded, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Flexible(
            // Shrinks a little rather than cutting off where it is measured from.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
