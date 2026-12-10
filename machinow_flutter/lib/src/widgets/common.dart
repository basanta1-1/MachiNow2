import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../domain/cuisines.dart';
import '../domain/restaurant.dart';
import '../theme/app_theme.dart';
import '../text/texts.dart';
import 'cached_emoji.dart';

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
        gradient: AppColors.sunset,
      ),
      child: Icon(
        Icons.ramen_dining_rounded,
        color: Colors.white,
        size: size * 0.58,
      ),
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
        padding: EdgeInsets.symmetric(
          horizontal: large ? 14 : 10,
          vertical: large ? 8 : 5,
        ),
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
              decoration: BoxDecoration(
                color: style.foreground,
                shape: BoxShape.circle,
              ),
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
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// White rounded panel with a hairline border. A [Material], so list tiles
/// and ink splashes inside it draw correctly.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Insets.lg),
  });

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

/// Small uppercase heading above a group of controls.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.sm),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: context.palette.inkMuted,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

/// Restaurant name, with a check badge when MachiNow verified it.
class RestaurantName extends StatelessWidget {
  const RestaurantName(
    this.name, {
    super.key,
    required this.isVerified,
    this.style,
  });

  final String name;
  final bool isVerified;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final size = (style?.fontSize ?? 20) * 0.9;
    return Text.rich(
      TextSpan(
        text: name,
        children: [
          if (isVerified)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsets.only(left: 6),
                child: Tooltip(
                  message: context.l10n.verifiedTooltip,
                  child: Icon(
                    Icons.verified_rounded,
                    size: size,
                    color: AppColors.verified,
                    semanticLabel: context.l10n.verified,
                  ),
                ),
              ),
            ),
        ],
      ),
      style: style,
    );
  }
}

/// A restaurant's cover: the owner's photo, or colorful art for its cuisine.
///
/// Drawn without clip layers (rounded corners come from the decoration) and
/// with the emoji as a cached bitmap: clipping and color-emoji drawing were
/// the costliest parts of each scrolled frame on the web.
class RestaurantCover extends StatelessWidget {
  const RestaurantCover({
    super.key,
    required this.cuisines,
    this.photo,
    this.emojiSize = 56,
    this.borderRadius = BorderRadius.zero,
    this.decorations = true,
  });

  final List<String> cuisines;
  final Uint8List? photo;
  final double emojiSize;
  final BorderRadius borderRadius;

  /// The soft circles. Off in long lists, where they'd need clipping.
  final bool decorations;

  @override
  Widget build(BuildContext context) {
    final bytes = photo;
    if (bytes != null) {
      return LayoutBuilder(
        builder: (context, constraints) {
          // Decode at the size shown, not the photo's full size.
          final ratio = MediaQuery.devicePixelRatioOf(context);
          final width = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : 600.0;
          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              image: DecorationImage(
                image: ResizeImage(
                  MemoryImage(bytes),
                  width: (width * ratio).round(),
                ),
                fit: BoxFit.cover,
              ),
            ),
          );
        },
      );
    }
    final look = restaurantLook(cuisines);
    final art = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(look.from), Color(look.to)],
        ),
      ),
      child: Center(child: CachedEmoji(look.emoji, size: emojiSize * 1.25)),
    );
    if (!decorations) return art;
    return ClipRRect(
      borderRadius: borderRadius,
      child: Stack(
        fit: StackFit.expand,
        children: [
          art,
          Positioned(
            right: -30,
            top: -40,
            child: _Blob(size: emojiSize * 2.6, alpha: 0.16),
          ),
          Positioned(
            left: -20,
            bottom: -50,
            child: _Blob(size: emojiSize * 2, alpha: 0.10),
          ),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.alpha});

  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: alpha),
      ),
    );
  }
}

/// Heart that saves a restaurant (and turns on its seats-free alerts).
class SaveButton extends StatelessWidget {
  const SaveButton({
    super.key,
    required this.saved,
    required this.onPressed,
    this.size = 40,
  });

  final bool saved;
  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      toggled: saved,
      child: Material(
        color: palette.surface,
        shape: const CircleBorder(),
        elevation: 0,
        child: IconButton(
          tooltip: saved
              ? context.l10n.unsaveTooltip
              : context.l10n.saveTooltip,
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
              size: size * 0.52,
              color: saved ? AppColors.hotPink : palette.ink,
            ),
          ),
        ),
      ),
    );
  }
}
