import 'package:material_ui/material_ui.dart';

import '../../domain/cuisines.dart';
import '../../domain/formatters.dart';
import '../../domain/restaurant.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../text/texts.dart';

/// One restaurant in the customer list.
class RestaurantCard extends StatelessWidget {
  const RestaurantCard({
    super.key,
    required this.restaurant,
    required this.distanceMeters,
    required this.now,
    required this.onTap,
  });

  final Restaurant restaurant;
  final double distanceMeters;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final status = r.statusAt(now);
    final isLive = switch (status) {
      LiveStatus.seatsFree || LiveStatus.normal || LiveStatus.busy || LiveStatus.full => true,
      _ => false,
    };
    final highlight = status == LiveStatus.seatsFree;

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Corners.lg),
        side: BorderSide(
          color: highlight
              ? StatusStyle.of(status).foreground.withValues(alpha: 0.35)
              : AppColors.line,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Insets.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: Insets.sm,
                runSpacing: Insets.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Tag(
                    context.l10n.distanceWalk(
                      formatDistance(distanceMeters),
                      walkMinutes(distanceMeters),
                    ),
                    icon: Icons.near_me_outlined,
                    color: AppColors.brandDark,
                    background: AppColors.brandSoft,
                  ),
                  Text(
                    r.priceLevel > 0 ? '${r.area} · ${priceLabel(r.priceLevel)}' : r.area,
                    style: const TextStyle(color: AppColors.inkMuted, fontWeight: FontWeight.w500),
                  ),
                  if (r.hasJoined)
                    Text(
                      '· ${context.l10n.updatedAgo(formatAgo(context.l10n, r.updatedAt, now))}',
                      style: const TextStyle(color: AppColors.inkFaint, fontSize: 13),
                    ),
                ],
              ),
              const SizedBox(height: Insets.md),
              RestaurantName(
                r.name,
                isVerified: r.isVerified,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20),
              ),
              const SizedBox(height: Insets.sm),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [for (final c in r.cuisines) Tag(cuisineName(context, c))],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: Insets.md),
                child: Divider(),
              ),
              Row(
                children: [
                  StatusPill(status),
                  const Spacer(),
                  Flexible(child: _trailing(context, r, status, isLive)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _trailing(BuildContext context, Restaurant r, LiveStatus status, bool isLive) {
    if (status == LiveStatus.noLiveData) {
      return Text(
        context.l10n.notJoinedShort,
        style: const TextStyle(color: AppColors.inkFaint, fontSize: 13),
      );
    }
    if (!isLive) return const SizedBox.shrink();
    final wait = waitText(context.l10n, r);
    if (wait != null) return Tag(wait, icon: Icons.schedule_rounded);
    if (r.countsSeats) return Tag(seatsBadge(context.l10n, r), icon: Icons.event_seat_outlined);
    return const SizedBox.shrink();
  }
}
