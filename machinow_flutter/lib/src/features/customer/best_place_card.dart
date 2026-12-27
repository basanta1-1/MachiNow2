import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../domain/restaurant.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/noren.dart';

/// The home screen's answer: the one place to go to now. The nearest shop with
/// confirmed free seats, on its noren; or, when there is none, the shortest
/// wait a shop posted lately.
class BestPlaceCard extends StatelessWidget {
  const BestPlaceCard({
    super.key,
    required this.restaurant,
    required this.distanceMeters,
    required this.now,
    required this.onTap,
    required this.directions,
    this.photo,
  });

  final Restaurant restaurant;
  final double distanceMeters;
  final DateTime now;
  final VoidCallback onTap;

  /// The button under the words.
  final Widget directions;
  final Uint8List? photo;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final answer = r.answerAt(now);
    final free = answer == Answer.free;
    final ink = ShopSign.inkOn(context, answer);
    final walk = shortWalkText(l10n, distanceMeters);
    final status = statusHeadline(context, r, now);
    final note = confirmedText(l10n, r, now);
    final body = text.bodyMedium?.copyWith(color: ink);
    // With very large text the words need the room.
    final showPicture = MediaQuery.textScalerOf(context).scale(10) <= 15;
    final pictureSize = MediaQuery.sizeOf(context).width < 360 ? 96.0 : 132.0;
    return ShopSign(
      answer: answer,
      child: Material(
        color: Colors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              button: true,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(Insets.xl, Insets.xl, Insets.lg, Insets.md),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              free ? walk : status,
                              style: text.displaySmall?.copyWith(color: ink),
                            ),
                            Text(r.name, style: text.titleLarge?.copyWith(color: ink)),
                            const SizedBox(height: Insets.sm),
                            if (free)
                              Text(status, style: body?.copyWith(fontWeight: FontWeight.w700)),
                            if (note != null) Text(note, style: body),
                            Text(
                              [if (r.isDemo) l10n.demoTag, if (!free) walk, r.area].join(' · '),
                              style: body,
                            ),
                          ],
                        ),
                      ),
                      if (showPicture) ...[
                        const SizedBox(width: Insets.sm),
                        ExcludeSemantics(
                          child: ShopPicture(r, photo: photo, size: pictureSize),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Insets.xl, 0, Insets.lg, Insets.lg),
              child: directions,
            ),
          ],
        ),
      ),
    );
  }
}
