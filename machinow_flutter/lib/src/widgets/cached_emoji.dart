import 'dart:async';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// An emoji drawn once into a bitmap and then reused.
///
/// Color emoji glyphs are expensive to draw, and on the web every scrolled
/// frame redraws them. A bitmap is just copied, which keeps fast scrolling
/// smooth, especially in Safari on iPhone.
class CachedEmoji extends StatefulWidget {
  const CachedEmoji(this.emoji, {super.key, required this.size});

  final String emoji;
  final double size;

  static final Map<String, Future<ui.Image>> _cache = {};

  static Future<ui.Image> _render(
    String emoji,
    double logicalSize,
    double ratio,
  ) {
    final key = '$emoji@${(logicalSize * ratio).round()}';
    return _cache.putIfAbsent(key, () {
      final pixels = logicalSize * ratio;
      final painter = TextPainter(
        text: TextSpan(
          text: emoji,
          style: TextStyle(
            fontSize: pixels * 0.82,
            height: 1,
            fontFamily: 'AppEmoji',
            fontFamilyFallback: appFontFallback,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      painter.paint(
        canvas,
        Offset((pixels - painter.width) / 2, (pixels - painter.height) / 2),
      );
      painter.dispose();
      final side = pixels.ceil();
      return recorder.endRecording().toImage(side, side);
    });
  }

  @override
  State<CachedEmoji> createState() => _CachedEmojiState();
}

class _CachedEmojiState extends State<CachedEmoji> {
  ui.Image? _image;
  Future<ui.Image>? _pending;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  @override
  void didUpdateWidget(CachedEmoji old) {
    super.didUpdateWidget(old);
    if (old.emoji != widget.emoji || old.size != widget.size) _load();
  }

  void _load() {
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final future = CachedEmoji._render(widget.emoji, widget.size, ratio);
    if (identical(future, _pending)) return;
    _pending = future;
    unawaited(
      future.then((image) {
        if (mounted && identical(future, _pending))
          setState(() => _image = image);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: widget.size,
      child: _image == null
          ? null
          : RawImage(
              image: _image,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
            ),
    );
  }
}
