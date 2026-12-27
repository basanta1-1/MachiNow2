import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../domain/restaurant.dart';
import '../../text/texts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/noren.dart';

/// The one place to go to right now, on its own large noren. Only for seats
/// the shop confirmed lately.
class NearestFreeCard extends StatelessWidget {
  const NearestFreeCard({
    super.key,
    required this.restaurant,
    required this.distanceMeters,
    required this.now,
    required this.onTap,
    this.photo,
  });

  final Restaurant restaurant;
  final double distanceMeters;
  final DateTime now;
  final VoidCallback onTap;
  final Uint8List? photo;

  @override
  Widget build(BuildContext context) {
    final r = restaurant;
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final (cloth, ink) = norenColors(r.id);
    final body = text.bodyMedium?.copyWith(color: ink, fontWeight: FontWeight.w500);
    final note = confirmedText(l10n, r, now);
    // With very large text the words need the room.
    final showPicture = MediaQuery.textScalerOf(context).scale(10) <= 15;
    final screen = MediaQuery.sizeOf(context).width;
    final wide = screen >= 760;
    final pictureSize = screen < 360 ? 128.0 : 176.0;
    return Semantics(
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: NorenCloth(
            color: cloth,
            strips: 36,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (showPicture)
                  Positioned(
                    // A drawn plate hangs over the slits and, on a phone, runs
                    // off the screen; a photo keeps to the cloth.
                    right: photo != null ? 8 : (wide ? Insets.xxl : -44),
                    top: photo != null ? 6 : (wide ? 18 : 34),
                    bottom: photo != null ? 0 : null,
                    child: ExcludeSemantics(child: _picture(context, pictureSize)),
                  ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    Insets.xl,
                    Insets.xl,
                    showPicture ? pictureSize - 40 : Insets.xl,
                    Insets.xs,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.homeNearestFree, style: body),
                      const SizedBox(height: Insets.xs),
                      Text(
                        statusHeadline(context, r, now),
                        style: text.displaySmall?.copyWith(color: ink),
                      ),
                      if (note != null) Text(note, style: body),
                      const SizedBox(height: Insets.lg),
                      Text(r.name, style: text.titleLarge?.copyWith(color: ink)),
                      Text(
                        [
                          if (r.isDemo) l10n.demoTag,
                          shortWalkText(l10n, distanceMeters),
                          r.area,
                        ].join(' · '),
                        style: body,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _picture(BuildContext context, double size) {
    final bytes = photo;
    if (bytes == null) return DishPicture(dishPictureOf(restaurant), size: size);
    final pixels = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return Image(
      image: ResizeImage(MemoryImage(bytes), width: pixels),
      width: size - 44,
      fit: BoxFit.cover,
    );
  }
}
