import 'package:material_ui/material_ui.dart';

import '../domain/restaurant.dart';
import '../theme/app_theme.dart';
import '../text/texts.dart';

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
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.saffron, AppColors.brand],
        ),
      ),
      child: Icon(Icons.ramen_dining_rounded, color: Colors.white, size: size * 0.58),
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
    final style = StatusStyle.of(status);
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
    final fg = color ?? AppColors.inkMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background ?? AppColors.fill,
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

/// White rounded panel with a hairline border. A [Material], so list tiles
/// and ink splashes inside it draw correctly.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(Insets.lg)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Corners.lg),
        side: BorderSide(color: AppColors.line),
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
        style: const TextStyle(
          color: AppColors.inkMuted,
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
  const RestaurantName(this.name, {super.key, required this.isVerified, this.style});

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
