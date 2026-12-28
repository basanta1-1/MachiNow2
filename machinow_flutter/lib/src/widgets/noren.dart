import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../domain/cuisines.dart';
import '../domain/restaurant.dart';
import '../text/texts.dart';
import '../theme/app_theme.dart';

/// A shop's picture in a list. The cloth hangs out only where free seats are
/// confirmed, so the colour itself is the answer: a busy place is a plain
/// square, a closed or unconfirmed one a bare rod. A photo of the shop replaces
/// the drawn dish.
class Noren extends StatelessWidget {
  const Noren({
    super.key,
    required this.restaurant,
    this.photo,
    required this.answer,
    this.size = 88,
  });

  final Restaurant restaurant;
  final Uint8List? photo;

  final Answer answer;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final unsure = answer == Answer.unsure;
    final bytes = photo;
    final free = answer == Answer.free;
    final pixels = (size * MediaQuery.devicePixelRatioOf(context)).round();
    final picture = bytes != null
        ? Padding(
            padding: EdgeInsets.only(top: answer == Answer.busy ? 0 : _smallRod),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: palette.fill,
                image: DecorationImage(
                  image: ResizeImage(MemoryImage(bytes), width: pixels),
                  fit: BoxFit.cover,
                  opacity: unsure ? 0.5 : 1,
                ),
              ),
              child: const SizedBox.expand(),
            ),
          )
        : Center(
            child: DishPicture(dishPictureOf(restaurant), size: size * 0.8, faded: unsure),
          );
    return SizedBox.square(
      dimension: size,
      child: switch (answer) {
        Answer.busy => ColoredBox(color: palette.fill, child: picture),
        _ => CustomPaint(
          painter: _NorenPainter(
            cloth: free ? AppColors.indigo : null,
            rod: unsure ? palette.inkFaint : palette.ink,
          ),
          child: picture,
        ),
      },
    );
  }
}

const _smallRod = 3.0;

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

/// The large version, with anything on it: the best place on the home screen,
/// the top of a shop's page, and the welcome screen. Text on it takes [inkOn].
class ShopSign extends StatelessWidget {
  const ShopSign({
    super.key,
    required this.answer,
    required this.child,
    this.color = AppColors.indigo,
    this.strips = 32,
  });

  final Answer answer;
  final Widget child;
  final Color color;

  /// How far the strips of the cloth hang below [child].
  final double strips;

  static Color inkOn(BuildContext context, Answer answer) =>
      answer == Answer.free ? AppColors.ivory : context.palette.ink;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return switch (answer) {
      Answer.busy => ColoredBox(color: palette.fill, child: child),
      Answer.free => CustomPaint(
        painter: _NorenPainter(cloth: color, rod: palette.ink, strips: strips),
        child: Padding(
          padding: EdgeInsets.only(bottom: strips),
          child: child,
        ),
      ),
      Answer.unsure => CustomPaint(
        painter: _NorenPainter(cloth: null, rod: palette.inkFaint, strips: 0),
        child: child,
      ),
    };
  }
}

/// The dish a shop is known for: its own special, or its main cuisine.
String dishOf(BuildContext context, Restaurant r) =>
    r.specialDish.isNotEmpty ? r.specialDish : cuisineName(context, signatureTag(r.cuisines));

class _NorenPainter extends CustomPainter {
  const _NorenPainter({required this.cloth, required this.rod, this.strips});

  /// Null draws the bare rod.
  final Color? cloth;
  final Color rod;

  /// Set on a large cloth; a small one is slit for a third of its height.
  final double? strips;

  @override
  void paint(Canvas canvas, Size size) {
    final hanging = strips;
    final large = hanging != null;
    final rodHeight = large ? 6.0 : _smallRod;
    final slit = large ? 4.0 : 2.0;
    final inset = large ? 8.0 : size.width * 0.04;
    final width = size.width - inset * 2;
    if (cloth case final color?) {
      final paint = Paint()..color = color;
      final slitTop = hanging != null ? size.height - hanging : size.height * 0.68;
      // One piece at the top, three strips below: drawn, not cut out, so it
      // needs no clipping while the list scrolls.
      canvas.drawRect(Rect.fromLTWH(inset, 0, width, slitTop), paint);
      final strip = (width - slit * 2) / 3;
      for (var i = 0; i < 3; i++) {
        final left = inset + i * (strip + slit);
        canvas.drawRect(Rect.fromLTRB(left, slitTop - 0.5, left + strip, size.height), paint);
      }
    }
    canvas.drawRRect(
      RRect.fromLTRBR(0, 0, size.width, rodHeight, Radius.circular(rodHeight / 2)),
      Paint()..color = rod,
    );
  }

  @override
  bool shouldRepaint(_NorenPainter old) =>
      old.cloth != cloth || old.rod != rod || old.strips != strips;
}

/// The shop's own photo, or else its drawn dish, on a [ShopSign].
class ShopPicture extends StatelessWidget {
  const ShopPicture(this.restaurant, {super.key, this.photo, required this.size});

  final Restaurant restaurant;
  final Uint8List? photo;
  final double size;

  @override
  Widget build(BuildContext context) {
    final bytes = photo;
    if (bytes == null) return DishPicture(dishPictureOf(restaurant), size: size);
    final pixels = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return Image(
      image: ResizeImage(MemoryImage(bytes), width: pixels),
      width: size,
      height: size,
      fit: BoxFit.cover,
    );
  }
}
