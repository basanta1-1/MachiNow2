import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../domain/cuisines.dart';
import '../domain/restaurant.dart';
import '../theme/app_theme.dart';
import '../text/texts.dart';
import 'noren.dart';

/// The app's mark: a warm square with a steaming bowl.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        color: context.palette.brand,
      ),
      child: Icon(Icons.ramen_dining_rounded, color: context.palette.onBrand, size: size * 0.58),
    );
  }
}

/// Colored status label, e.g. a green "Seats free".
class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key, this.large = false});

  final LiveStatus status;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final style = StatusStyle.of(context, status);
    final label = statusLabel(context.l10n, status);
    final dot = large ? 10.0 : 8.0;
    return Semantics(
      label: context.l10n.statusLabel(label),
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: large ? 14 : 10, vertical: large ? 8 : 5),
        decoration: BoxDecoration(
          color: style.background,
          borderRadius: const BorderRadius.all(Corners.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: dot,
              height: dot,
              decoration: BoxDecoration(color: style.foreground, shape: BoxShape.circle),
            ),
            SizedBox(width: large ? 8 : 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: style.foreground,
                  fontWeight: FontWeight.w700,
                  fontSize: large ? 16 : 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small grey tag, e.g. a cuisine or "16/28 seats".
class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.icon, this.color, this.background});

  final String text;
  final IconData? icon;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final fg = color ?? context.palette.inkMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background ?? context.palette.fill,
        borderRadius: const BorderRadius.all(Corners.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 4)],
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: fg, fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Marks a made-up shop.
/// Rounded panel with a hairline border. A [Material], so list tiles
/// and ink splashes inside it draw correctly.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(Insets.lg)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Corners.lg),
        side: BorderSide(color: context.palette.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Heading above a group of controls.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.sm),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

/// A restaurant's cover: the owner's photo, or its drawn dish on a plain ground.
///
/// Drawn without clip layers (rounded corners come from the decoration):
/// clipping was a costly part of each scrolled frame on the web.
class RestaurantCover extends StatelessWidget {
  const RestaurantCover({
    super.key,
    required this.cuisines,
    this.photo,
    this.pictureSize = 120,
    this.borderRadius = BorderRadius.zero,
    this.ground,
  });

  final List<String> cuisines;
  final Uint8List? photo;
  final double pictureSize;
  final BorderRadius borderRadius;

  /// Behind the drawn dish.
  final Color? ground;

  @override
  Widget build(BuildContext context) {
    final bytes = photo;
    if (bytes != null) {
      return LayoutBuilder(
        builder: (context, constraints) {
          // Decode at the size shown, not the photo's full size.
          final ratio = MediaQuery.devicePixelRatioOf(context);
          final width = constraints.maxWidth.isFinite ? constraints.maxWidth : 600.0;
          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              image: DecorationImage(
                image: ResizeImage(MemoryImage(bytes), width: (width * ratio).round()),
                fit: BoxFit.cover,
              ),
            ),
          );
        },
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: borderRadius, color: ground ?? context.palette.fill),
      child: Center(child: DishPicture(dishPicture(cuisines), size: pictureSize)),
    );
  }
}

/// Heart that saves a restaurant to the Saved tab.
class SaveButton extends StatelessWidget {
  const SaveButton({
    super.key,
    required this.shopName,
    required this.saved,
    required this.onPressed,
    this.size = 48,
    this.background = Colors.transparent,
  });

  final String shopName;
  final bool saved;
  final VoidCallback onPressed;
  final double size;

  /// Needed only on top of a photo.
  final Color background;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // One control for screen readers: "Spice Garden, Save".
    return MergeSemantics(
      child: Semantics(
        label: shopName,
        toggled: saved,
        child: Material(
          color: background,
          shape: const CircleBorder(),
          elevation: 0,
          child: IconButton(
            tooltip: saved ? context.l10n.unsaveTooltip : context.l10n.saveTooltip,
            constraints: BoxConstraints.tight(Size.square(size)),
            padding: EdgeInsets.zero,
            onPressed: onPressed,
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Icon(
                saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                key: ValueKey(saved),
                size: 24,
                color: saved ? context.palette.brand : palette.inkMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown instead of an empty list while the server can't be reached.
class CannotConnect extends StatelessWidget {
  const CannotConnect({super.key});

  @override
  Widget build(BuildContext context) {
    final muted = context.palette.inkMuted;
    return Padding(
      padding: const EdgeInsets.all(Insets.xxl),
      child: Column(
        children: [
          Icon(Icons.cloud_off_rounded, size: 40, color: muted),
          const SizedBox(height: Insets.md),
          Text(
            context.l10n.cannotConnectTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: Insets.xs),
          Text(
            context.l10n.cannotConnectBody,
            textAlign: TextAlign.center,
            style: TextStyle(color: muted),
          ),
        ],
      ),
    );
  }
}
