import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../domain/restaurant.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../../widgets/noren.dart';

/// One restaurant in a list. Answers in the order people ask: are there seats,
/// how sure is that, where is it, what is it. No box; a line separates rows.
class RestaurantRow extends StatelessWidget {
  const RestaurantRow({
    super.key,
    required this.restaurant,
    required this.distanceMeters,
    required this.now,
    required this.onTap,
    required this.saved,
    required this.onToggleSave,
    this.photo,
    this.matched = const {},
  });

  final Restaurant restaurant;
  final double distanceMeters;
  final DateTime now;
  final VoidCallback onTap;
  final bool saved;
  final VoidCallback onToggleSave;
  final Uint8List? photo;

  /// Tags the current search or filters hit, so the list shows why.
  final Set<String> matched;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final palette = context.palette;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final status = r.statusAt(now);
    final muted = text.bodySmall?.copyWith(color: palette.inkMuted);
    final note = confirmedText(l10n, r, now);
    final tags = r.cuisines.where(matched.contains);
    return Semantics(
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Insets.lg, Insets.lg, Insets.lg, Insets.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  statusHeadline(context, r, now),
                                  style: text.titleLarge?.copyWith(
                                    color: StatusStyle.of(context, status).foreground,
                                  ),
                                ),
                                if (note != null) Text(note, style: muted),
                              ],
                            ),
                          ),
                          SaveButton(shopName: r.name, saved: saved, onPressed: onToggleSave),
                        ],
                      ),
                      const SizedBox(height: Insets.xs),
                      Text(r.name, style: text.titleMedium),
                      // Two short lines rather than one that breaks anywhere.
                      Text(
                        [
                          if (tags.isEmpty) dishOf(context, r),
                          for (final t in tags) cuisineName(context, t),
                          shortWalkText(l10n, distanceMeters),
                        ].join(' · '),
                        style: muted,
                      ),
                      Text(
                        [
                          if (r.isDemo) l10n.demoTag,
                          r.area,
                          if (r.priceLevel > 0) priceDescription(l10n, r.priceLevel),
                        ].join(' · '),
                        style: muted,
                      ),
                    ],
                  ),
                ),
                // With very large text the words need the room.
                if (MediaQuery.textScalerOf(context).scale(10) <= 15) ...[
                  const SizedBox(width: Insets.sm),
                  ExcludeSemantics(
                    child: Noren(
                      restaurant: r,
                      photo: photo,
                      size: 112,
                      isOut: status != LiveStatus.closed,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
