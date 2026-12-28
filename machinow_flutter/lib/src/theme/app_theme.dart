import 'package:material_ui/material_ui.dart';

import '../domain/restaurant.dart';

/// Colors that are the same in light and dark mode: the cloths shops hang out
/// (see `widgets/noren.dart`) and the ink on them.
abstract final class AppColors {
  static const charcoal = Color(0xFF211C18);
  static const ivory = Color(0xFFFAF6EE);
  static const mustard = Color(0xFFE9B44C);
  static const indigo = Color(0xFF34496B);
}

/// Colors that change between light and dark mode. Read with `context.palette`.
@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.canvas,
    required this.surface,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.line,
    required this.fill,
    required this.brand,
    required this.onBrand,
    required this.brandSoft,
    required this.brandDark,
    required this.positive,
    required this.danger,
  });

  static const light = Palette(
    canvas: AppColors.ivory,
    surface: Color(0xFFFFFFFF),
    ink: AppColors.charcoal,
    inkMuted: Color(0xFF6A5F56),
    inkFaint: Color(0xFF7A6F65),
    line: Color(0xFFDDD3C4),
    fill: Color(0xFFF0E9DC),
    brand: Color(0xFFB5451F),
    onBrand: Color(0xFFFFFFFF),
    brandSoft: Color(0xFFF6E1D6),
    brandDark: Color(0xFF9E3D1B),
    positive: Color(0xFF1B6B45),
    danger: Color(0xFFA5281B),
  );

  static const dark = Palette(
    canvas: Color(0xFF191512),
    surface: Color(0xFF231E1A),
    ink: Color(0xFFF5EEE3),
    inkMuted: Color(0xFFBDB1A4),
    inkFaint: Color(0xFFA0958A),
    line: Color(0xFF3B332C),
    fill: Color(0xFF2E2722),
    brand: Color(0xFFEB9069),
    onBrand: AppColors.charcoal,
    brandSoft: Color(0xFF43281C),
    brandDark: Color(0xFFF2A583),
    positive: Color(0xFF7FD6A4),
    danger: Color(0xFFF59A8C),
  );

  final Color canvas;
  final Color surface;
  final Color ink;
  final Color inkMuted;
  final Color inkFaint;
  final Color line;
  final Color fill;

  /// Terracotta: main buttons and the mark under what is selected.
  final Color brand;
  final Color onBrand;
  final Color brandSoft;

  /// Terracotta for text and links.
  final Color brandDark;

  /// Good news and approval; refusing and deleting.
  final Color positive;
  final Color danger;

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(Palette? other, double t) => t < 0.5 || other == null ? this : other;
}

extension PaletteContext on BuildContext {
  Palette get palette => Theme.of(this).extension<Palette>() ?? Palette.light;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

/// Spacing and corner sizes, so every screen lines up the same way.
abstract final class Insets {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

abstract final class Corners {
  static const sm = Radius.circular(8);
  static const md = Radius.circular(10);
  static const lg = Radius.circular(12);
  static const pill = Radius.circular(999);
}

/// Colors for each live status, shared by every screen. The words are in
/// `text/texts.dart` (`statusLabel`).
class StatusStyle {
  const StatusStyle(this.foreground, this.background);

  final Color foreground;
  final Color background;

  static StatusStyle of(BuildContext context, LiveStatus status) {
    final p = context.palette;
    final dark = context.isDark;
    StatusStyle tint(int light, int lightBg, int darkFg, int darkBg) => dark
        ? StatusStyle(Color(darkFg), Color(darkBg))
        : StatusStyle(Color(light), Color(lightBg));
    return switch (status) {
      LiveStatus.seatsFree => tint(0xFF1B6B45, 0xFFDDEBDD, 0xFF7FD6A4, 0xFF1B3325),
      LiveStatus.normal => tint(0xFF1B6B45, 0xFFDDEBDD, 0xFF7FD6A4, 0xFF1B3325),
      LiveStatus.busy => tint(0xFF98470C, 0xFFF8E5CF, 0xFFF0B070, 0xFF3D2A18),
      LiveStatus.full => tint(0xFFA5281B, 0xFFF7DDD6, 0xFFF59A8C, 0xFF43201B),
      LiveStatus.closed || LiveStatus.outdated => StatusStyle(p.inkMuted, p.fill),
      LiveStatus.noLiveData => StatusStyle(p.inkMuted, p.fill),
    };
  }
}

/// Zen Kaku Gothic New, drawn in Tokyo for Japanese and Latin together, so
/// both languages look like one app. All fonts are bundled.
const appFont = 'ZenKaku';
const appFontFallback = ['ZenKakuJP', 'PlusJakartaSans', 'AppEmoji'];

/// Built once per brightness. Rebuilding ThemeData on every state change made
/// MaterialApp animate between "different" themes on each tick, a big source
/// of jank on the web.
final lightTheme = buildAppTheme(Brightness.light);
final darkTheme = buildAppTheme(Brightness.dark);

ThemeData buildAppTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? Palette.dark : Palette.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: Palette.light.brand,
    brightness: brightness,
    primary: p.brand,
    onPrimary: p.onBrand,
    surface: p.surface,
    onSurface: p.ink,
  );
  final base = ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    brightness: brightness,
    extensions: [p],
    fontFamily: appFont,
    fontFamilyFallback: appFontFallback,
  );
  final text = base.textTheme.apply(bodyColor: p.ink, displayColor: p.ink);

  OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: const BorderRadius.all(Corners.md),
    borderSide: BorderSide(color: color, width: width),
  );

  return base.copyWith(
    scaffoldBackgroundColor: p.canvas,
    textTheme: text.copyWith(
      // The six sizes of the app; nothing is smaller than 14.
      displaySmall: text.displaySmall?.copyWith(
        fontSize: 30,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
      headlineSmall: text.headlineSmall?.copyWith(
        fontSize: 24,
        height: 1.25,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleLarge: text.titleLarge?.copyWith(fontSize: 20, height: 1.3, fontWeight: FontWeight.w700),
      titleMedium: text.titleMedium?.copyWith(
        fontSize: 17,
        height: 1.35,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: text.bodyLarge?.copyWith(fontSize: 16, height: 1.45, letterSpacing: 0),
      bodyMedium: text.bodyMedium?.copyWith(fontSize: 15, height: 1.45, letterSpacing: 0),
      bodySmall: text.bodySmall?.copyWith(
        fontSize: 14,
        height: 1.4,
        fontWeight: FontWeight.w500,
        letterSpacing: 0,
      ),
      labelLarge: text.labelLarge?.copyWith(fontSize: 15, fontWeight: FontWeight.w700),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: p.canvas,
      foregroundColor: p.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    // Phone-width pages on tablets and desktop; the first page uses all of it.
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        for (final platform in TargetPlatform.values)
          platform: _ReadablePage(base.pageTransitionsTheme.builders[platform]),
      },
    ),
    dividerTheme: DividerThemeData(color: p.line, thickness: 1, space: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.surface,
      hintStyle: TextStyle(color: p.inkFaint),
      contentPadding: const EdgeInsets.symmetric(horizontal: Insets.lg, vertical: 14),
      border: border(p.line),
      enabledBorder: border(p.line),
      focusedBorder: border(p.brand, 1.5),
      errorBorder: border(scheme.error),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 52),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Corners.md)),
        textStyle: const TextStyle(
          fontFamily: appFont,
          fontFamilyFallback: appFontFallback,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 48),
        foregroundColor: p.ink,
        side: BorderSide(color: p.ink),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Corners.md)),
        textStyle: const TextStyle(
          fontFamily: appFont,
          fontFamilyFallback: appFontFallback,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: p.surface,
      selectedColor: p.ink,
      secondarySelectedColor: p.ink,
      side: BorderSide(color: p.line),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Corners.sm)),
      labelStyle: TextStyle(
        fontFamily: appFont,
        fontFamilyFallback: appFontFallback,
        fontWeight: FontWeight.w600,
        color: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected) ? p.canvas : p.ink,
        ),
      ),
      checkmarkColor: p.canvas,
      padding: const EdgeInsets.symmetric(horizontal: Insets.sm, vertical: Insets.xs),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? Colors.white : null,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? const Color(0xFF1B6B45) : null,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: p.ink,
      contentTextStyle: TextStyle(
        fontFamily: appFont,
        fontFamilyFallback: appFontFallback,
        color: p.canvas,
        fontSize: 15,
        height: 1.4,
      ),
      actionTextColor: brightness == Brightness.dark
          ? Palette.light.brandDark
          : Palette.dark.brandDark,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Corners.md)),
    ),
    dialogTheme: DialogThemeData(backgroundColor: p.surface),
    popupMenuTheme: PopupMenuThemeData(color: p.surface),
    listTileTheme: ListTileThemeData(
      iconColor: p.inkMuted,
      subtitleTextStyle: TextStyle(
        fontFamily: appFont,
        fontFamilyFallback: appFontFallback,
        color: p.inkMuted,
        fontSize: 14,
        height: 1.4,
      ),
    ),
  );
}

/// How wide a page of text and forms may get.
const readableWidth = 640.0;

/// Keeps pages opened on top of the first one at a readable width, with the
/// platform's own transition.
class _ReadablePage extends PageTransitionsBuilder {
  const _ReadablePage(this._transition);

  final PageTransitionsBuilder? _transition;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final page = route.isFirst || route is WidePageRoute ? child : ReadableWidth(child: child);
    return (_transition ?? const FadeForwardsPageTransitionsBuilder()).buildTransitions(
      route,
      context,
      animation,
      secondaryAnimation,
      page,
    );
  }
}

/// A page that lays itself out on wide screens instead of being one column.
class WidePageRoute<T> extends MaterialPageRoute<T> {
  WidePageRoute({required super.builder});
}

/// Centres [child] in a column that is comfortable to read.
class ReadableWidth extends StatelessWidget {
  const ReadableWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.palette.canvas,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: readableWidth),
        child: child,
      ),
    ),
  );
}
