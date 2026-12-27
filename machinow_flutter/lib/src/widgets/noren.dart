import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../domain/cuisines.dart';
import '../domain/restaurant.dart';
import '../text/texts.dart';
import '../theme/app_theme.dart';

/// The cloth a shop hangs over its door: out while it serves, taken in when it
/// is closed. The shop's dish is drawn on it; a photo of the shop replaces it.
class Noren extends StatelessWidget {
  const Noren({
    super.key,
    required this.restaurant,
    this.photo,
    this.isOut = true,
    this.size = 104,
  });

  final Restaurant restaurant;
  final Uint8List? photo;

  /// False for a closed shop: the cloth is grey and has no slits.
  final bool isOut;
  final double size;

  @override
  Widget build(BuildContext context) {
    final bytes = photo;
    if (bytes != null) {
      final pixels = (size * MediaQuery.devicePixelRatioOf(context)).round();
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: context.palette.fill,
          borderRadius: const BorderRadius.all(Corners.sm),
          image: DecorationImage(
            image: ResizeImage(MemoryImage(bytes), width: pixels),
            fit: BoxFit.cover,
          ),
        ),
      );
    }
    final palette = context.palette;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _NorenPainter(
          cloth: isOut ? norenColors(restaurant.id).$1 : palette.fill,
          rod: palette.ink,
          isOut: isOut,
        ),
        child: Padding(
          padding: EdgeInsets.only(top: size * 0.1, bottom: size * 0.08),
          child: Center(
            child: DishPicture(
              dishPictureOf(restaurant),
              size: size * 0.8,
              // Nothing is served now, so the dish steps back too.
              faded: !isOut,
            ),
          ),
        ),
      ),
    );
  }
}

/// One of the drawn dishes in assets/dishes/. Decoration: the words beside it
/// say the same, so screen readers skip it.
class DishPicture extends StatelessWidget {
  const DishPicture(this.name, {super.key, required this.size, this.faded = false});

  final String name;
  final double size;
  final bool faded;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/dishes/$name.png',
    width: size,
    height: size,
    excludeFromSemantics: true,
    filterQuality: FilterQuality.medium,
    opacity: faded ? const AlwaysStoppedAnimation(0.4) : null,
  );
}

String dishPictureOf(Restaurant r) => dishPicture(r.cuisines, specialDish: r.specialDish);

/// A large noren with anything on it: the welcome screen and the nearest place
/// with free seats.
class NorenCloth extends StatelessWidget {
  const NorenCloth({super.key, required this.color, required this.child, this.strips = 96});

  final Color color;

  /// How far the strips hang below [child].
  final double strips;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _NorenPainter(cloth: color, rod: context.palette.ink, isOut: true, strips: strips),
    // The strips hang below what is on the cloth.
    child: Padding(
      padding: EdgeInsets.only(bottom: strips),
      child: child,
    ),
  );
}

/// The dish a shop is known for: its own special, or its main cuisine.
String dishOf(BuildContext context, Restaurant r) =>
    r.specialDish.isNotEmpty ? r.specialDish : cuisineName(context, signatureTag(r.cuisines));

/// Cloth and ink for a shop. Always the same one, so a shop is recognised.
(Color, Color) norenColors(String shopId) {
  const cloths = [
    (AppColors.mustard, AppColors.charcoal),
    (AppColors.indigo, AppColors.ivory),
    (AppColors.clay, AppColors.charcoal),
    (AppColors.sage, AppColors.charcoal),
  ];
  return cloths[shopId.codeUnits.fold(0, (sum, unit) => sum + unit) % cloths.length];
}

class _NorenPainter extends CustomPainter {
  const _NorenPainter({required this.cloth, required this.rod, required this.isOut, this.strips});

  final Color cloth;
  final Color rod;
  final bool isOut;

  /// Set on a large cloth; a small one is slit for a third of its height.
  final double? strips;

  @override
  void paint(Canvas canvas, Size size) {
    final hanging = strips;
    final large = hanging != null;
    final rodHeight = large ? 6.0 : 3.0;
    final slit = large ? 4.0 : 2.0;
    final paint = Paint()..color = cloth;
    final inset = large ? 8.0 : size.width * 0.04;
    final width = size.width - inset * 2;
    if (isOut) {
      final slitTop = hanging != null ? size.height - hanging : size.height * 0.68;
      // One piece at the top, three strips below: drawn, not cut out, so it
      // needs no clipping while the list scrolls.
      canvas.drawRect(Rect.fromLTWH(inset, 0, width, slitTop), paint);
      final strip = (width - slit * 2) / 3;
      for (var i = 0; i < 3; i++) {
        canvas.drawRect(
          Rect.fromLTRB(
            inset + i * (strip + slit),
            slitTop - 0.5,
            inset + i * (strip + slit) + strip,
            size.height,
          ),
          paint,
        );
      }
    } else {
      canvas.drawRect(Rect.fromLTWH(inset, 0, width, size.height), paint);
    }
    canvas.drawRRect(
      RRect.fromLTRBR(0, 0, size.width, rodHeight, Radius.circular(rodHeight / 2)),
      Paint()..color = isOut ? rod : rod.withValues(alpha: 0.35),
    );
  }

  @override
  bool shouldRepaint(_NorenPainter old) =>
      old.cloth != cloth || old.rod != rod || old.isOut != isOut || old.strips != strips;
}
