import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Looks for the Explore header, each a colour gradient with a traditional
/// Asian pattern drawn faintly on top. Picked in Settings > Appearance.
enum HeaderStyle {
  /// 夕焼け: the MachiNow sunset, with 青海波 (seigaiha) waves.
  sunset([Color(0xFFFFA43A), Color(0xFFD9542A), Color(0xFFFF4D7E)], HeaderPattern.waves),

  /// 桜: cherry-blossom pinks, with 麻の葉 (asanoha) hemp leaves.
  sakura([Color(0xFFFFB7C9), Color(0xFFF06292), Color(0xFFC2185B)], HeaderPattern.hempLeaf),

  /// 抹茶: matcha greens, with 七宝 (shippō) rings.
  matcha([Color(0xFFB5C97A), Color(0xFF5E8C3A), Color(0xFF2F5D3A)], HeaderPattern.rings),

  /// 藍: Japanese indigo, with seigaiha waves.
  indigo([Color(0xFF4A6FA5), Color(0xFF1E3A5F), Color(0xFF0F1F3A)], HeaderPattern.waves),

  /// Marigold: the festival garlands of Nepal and India, with a mandala.
  marigold([Color(0xFFFFD54F), Color(0xFFFF9800), Color(0xFFD84315)], HeaderPattern.mandala);

  const HeaderStyle(this.colors, this.pattern);

  final List<Color> colors;
  final HeaderPattern pattern;

  static const fallback = HeaderStyle.sunset;

  static HeaderStyle byName(String? name) => values.asNameMap()[name] ?? fallback;

  LinearGradient get gradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: colors,
    stops: const [0, 0.55, 1],
  );
}

enum HeaderPattern { waves, hempLeaf, rings, mandala }

/// The gradient with its pattern. The pattern is painted once and cached
/// (RepaintBoundary), so it costs nothing while scrolling.
class HeaderBackground extends StatelessWidget {
  const HeaderBackground({super.key, required this.style, this.borderRadius, this.child});

  final HeaderStyle style;
  final BorderRadius? borderRadius;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final box = DecoratedBox(
      decoration: BoxDecoration(gradient: style.gradient),
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(child: CustomPaint(painter: PatternPainter(style.pattern))),
          ),
          ?child,
        ],
      ),
    );
    final radius = borderRadius;
    return radius == null ? box : ClipRRect(borderRadius: radius, child: box);
  }
}

/// Draws one of the patterns in faint white.
class PatternPainter extends CustomPainter {
  const PatternPainter(this.pattern, {this.opacity = 0.13});

  final HeaderPattern pattern;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    switch (pattern) {
      case HeaderPattern.waves:
        _waves(canvas, size, paint);
      case HeaderPattern.hempLeaf:
        _hempLeaf(canvas, size, paint);
      case HeaderPattern.rings:
        _rings(canvas, size, paint);
      case HeaderPattern.mandala:
        _mandala(canvas, size, paint);
    }
  }

  /// Seigaiha: rows of overlapping fans of half circles.
  void _waves(Canvas canvas, Size size, Paint paint) {
    const r = 22.0;
    var row = 0;
    for (var y = 0.0; y < size.height + r; y += r / 2, row++) {
      final shift = row.isOdd ? r : 0.0;
      for (var x = -r + shift; x < size.width + r; x += r * 2) {
        for (var k = 1; k <= 3; k++) {
          canvas.drawArc(
            Rect.fromCircle(center: Offset(x, y), radius: r * k / 3),
            math.pi,
            math.pi,
            false,
            paint,
          );
        }
      }
    }
  }

  /// Asanoha: six-pointed hemp-leaf stars on a triangle grid.
  void _hempLeaf(Canvas canvas, Size size, Paint paint) {
    const s = 26.0;
    final h = s * math.sqrt(3) / 2;
    var row = 0;
    for (var y = 0.0; y < size.height + h; y += h, row++) {
      final shift = row.isOdd ? s / 2 : 0.0;
      for (var x = -s + shift; x < size.width + s; x += s) {
        final c = Offset(x, y);
        for (var i = 0; i < 6; i++) {
          final a = math.pi / 3 * i;
          canvas.drawLine(c, c + Offset(math.cos(a), math.sin(a)) * (s / 2), paint);
        }
      }
    }
  }

  /// Shippō: overlapping circles in a grid.
  void _rings(Canvas canvas, Size size, Paint paint) {
    const r = 18.0;
    for (var y = 0.0; y < size.height + r; y += r) {
      for (var x = 0.0; x < size.width + r; x += r) {
        if (((x + y) / r).round().isEven) {
          canvas.drawCircle(Offset(x, y), r * 0.72, paint);
        }
      }
    }
  }

  /// A large mandala in the corner: rings of petals.
  void _mandala(Canvas canvas, Size size, Paint paint) {
    final c = Offset(size.width * 0.92, size.height * 0.1);
    for (var ring = 1; ring <= 6; ring++) {
      final radius = ring * 26.0;
      canvas.drawCircle(c, radius, paint);
      final petals = 8 + ring * 4;
      for (var i = 0; i < petals; i++) {
        final a = 2 * math.pi * i / petals;
        final p = c + Offset(math.cos(a), math.sin(a)) * (radius + 6);
        canvas.drawCircle(p, 4, paint);
      }
    }
  }

  @override
  bool shouldRepaint(PatternPainter old) => old.pattern != pattern || old.opacity != opacity;
}
