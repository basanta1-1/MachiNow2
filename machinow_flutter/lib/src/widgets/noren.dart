import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../domain/cuisines.dart';
import '../domain/restaurant.dart';
import '../text/texts.dart';
import '../theme/app_theme.dart';

/// The cloth a shop hangs over its door: out while it serves, taken in when it
/// is closed. In lists it carries the shop's dish; a photo replaces the dish.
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
    final (cloth, ink) = isOut ? norenColors(restaurant.id) : (palette.fill, palette.inkMuted);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _NorenPainter(cloth: cloth, rod: palette.ink, isOut: isOut),
        child: Padding(
          padding: EdgeInsets.fromLTRB(size * 0.12, size * 0.13, size * 0.08, size * 0.32),
          child: Align(
            alignment: Alignment.topLeft,
            child: Text(
              dishOf(context, restaurant),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              // Part of the picture: it keeps its size with large text.
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                color: ink,
                fontSize: size * 0.145,
                height: 1.25,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A large noren with anything on it, used once: on the welcome screen.
class NorenCloth extends StatelessWidget {
  const NorenCloth({super.key, required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _NorenPainter(cloth: color, rod: context.palette.ink, isOut: true, large: true),
    // The strips hang below what is on the cloth.
    child: Padding(
      padding: const EdgeInsets.only(bottom: _largeStrips),
      child: child,
    ),
  );
}

const _largeStrips = 96.0;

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
  const _NorenPainter({
    required this.cloth,
    required this.rod,
    required this.isOut,
    this.large = false,
  });

  final Color cloth;
  final Color rod;
  final bool isOut;
  final bool large;

  @override
  void paint(Canvas canvas, Size size) {
    final rodHeight = large ? 6.0 : 3.0;
    final slit = large ? 4.0 : 2.0;
    final paint = Paint()..color = cloth;
    final inset = large ? 8.0 : size.width * 0.04;
    final width = size.width - inset * 2;
    if (isOut) {
      final slitTop = large ? size.height - _largeStrips : size.height * 0.68;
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
      old.cloth != cloth || old.rod != rod || old.isOut != isOut;
}
