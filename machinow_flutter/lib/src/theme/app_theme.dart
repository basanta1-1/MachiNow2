import 'package:material_ui/material_ui.dart';

import '../domain/restaurant.dart';

/// Colors that are the same in light and dark mode.
abstract final class AppColors {
  static const brand = Color(
    0xFFD9542A,
  ); // terracotta, a touch brighter for the new look
  static const saffron = Color(0xFFFFA43A);
  static const hotPink = Color(0xFFFF4D7E);
  static const verified = Color(0xFF2F80ED);

  /// The "sunset" gradient used on the hero header and the main buttons.
  static const sunset = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [saffron, brand, hotPink],
    stops: [0, 0.55, 1],
  );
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
    required this.brandSoft,
    required this.brandDark,
  });

  static const light = Palette(
    canvas: Color(0xFFF7F4EF),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF1F1A17),
    inkMuted: Color(0xFF6B625C),
    inkFaint: Color(0xFF8F857D),
    line: Color(0xFFEAE3DA),
    fill: Color(0xFFF2EEE8),
    brandSoft: Color(0xFFFDE8DF),
    brandDark: Color(0xFF9A3D1C),
  );

  static const dark = Palette(
    canvas: Color(0xFF121010),
    surface: Color(0xFF1D1A18),
    ink: Color(0xFFF6F0EB),
    inkMuted: Color(0xFFB8AEA6),
    inkFaint: Color(0xFF8A807A),
    line: Color(0xFF302B27),
    fill: Color(0xFF292421),
    brandSoft: Color(0xFF3B2219),
    brandDark: Color(0xFFFFB79C),
  );

  final Color canvas;
  final Color surface;
  final Color ink;
  final Color inkMuted;
  final Color inkFaint;
  final Color line;
  final Color fill;
  final Color brandSoft;
  final Color brandDark;

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(Palette? other, double t) =>
      t < 0.5 || other == null ? this : other;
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
  static const sm = Radius.circular(10);
  static const md = Radius.circular(16);
  static const lg = Radius.circular(24);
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
      LiveStatus.seatsFree => tint(
        0xFF1E7A4F,
        0xFFDDF5E8,
        0xFF6EE7A8,
        0xFF12301F,
      ),
      LiveStatus.normal => tint(0xFF8A6400, 0xFFFFF1CC, 0xFFFFD46B, 0xFF33290F),
      LiveStatus.busy => tint(0xFFB4530F, 0xFFFDE8D7, 0xFFFFAD6B, 0xFF3A2414),
      LiveStatus.full => tint(0xFFB42318, 0xFFFCE2DF, 0xFFFF8A80, 0xFF3A1A18),
      LiveStatus.closed ||
      LiveStatus.outdated => StatusStyle(p.inkMuted, p.fill),
      LiveStatus.noLiveData => StatusStyle(p.inkFaint, p.fill),
    };
  }
}

/// Japanese (a bundled subset of Noto Sans JP) and the few emoji the app
/// uses (a bundled subset of Noto Color Emoji), so nothing is downloaded.
const appFontFallback = ['NotoSansJP', 'AppEmoji'];

/// Built once per brightness. Rebuilding ThemeData on every state change made
/// MaterialApp animate between "different" themes on each tick, a big source
/// of jank on the web.
final lightTheme = buildAppTheme(Brightness.light);
final darkTheme = buildAppTheme(Brightness.dark);

ThemeData buildAppTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? Palette.dark : Palette.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.brand,
    brightness: brightness,
    primary: AppColors.brand,
    onPrimary: Colors.white,
    surface: p.surface,
    onSurface: p.ink,
  );
  final base = ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    brightness: brightness,
    extensions: [p],
    fontFamily: 'PlusJakartaSans',
    fontFamilyFallback: appFontFallback,
  );
  final text = base.textTheme.apply(bodyColor: p.ink, displayColor: p.ink);

  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: const BorderRadius.all(Corners.md),
        borderSide: BorderSide(color: color, width: width),
      );

  return base.copyWith(
    scaffoldBackgroundColor: p.canvas,
    textTheme: text.copyWith(
      headlineSmall: text.headlineSmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
      ),
      titleLarge: text.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
      ),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: p.canvas,
      foregroundColor: p.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    dividerTheme: DividerThemeData(color: p.line, thickness: 1, space: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.surface,
      hintStyle: TextStyle(color: p.inkFaint),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Insets.lg,
        vertical: 14,
      ),
      border: border(p.line),
      enabledBorder: border(p.line),
      focusedBorder: border(AppColors.brand, 1.5),
      errorBorder: border(scheme.error),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 52),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Corners.md),
        ),
        textStyle: const TextStyle(
          fontFamily: 'PlusJakartaSans',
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
        side: BorderSide(color: p.line),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Corners.md),
        ),
        textStyle: const TextStyle(
          fontFamily: 'PlusJakartaSans',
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
      shape: const StadiumBorder(),
      labelStyle: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontFamilyFallback: appFontFallback,
        fontWeight: FontWeight.w600,
        color: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected) ? p.canvas : p.ink,
        ),
      ),
      checkmarkColor: p.canvas,
      padding: const EdgeInsets.symmetric(
        horizontal: Insets.sm,
        vertical: Insets.xs,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? Colors.white : null,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? const Color(0xFF1E7A4F)
            : null,
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.surface,
      indicatorColor: p.brandSoft,
      surfaceTintColor: Colors.transparent,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w800
              : FontWeight.w600,
          color: states.contains(WidgetState.selected) ? p.ink : p.inkMuted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? AppColors.brand
              : p.inkMuted,
        ),
      ),
    ),
    dialogTheme: DialogThemeData(backgroundColor: p.surface),
    popupMenuTheme: PopupMenuThemeData(color: p.surface),
    listTileTheme: ListTileThemeData(
      iconColor: p.inkMuted,
      subtitleTextStyle: TextStyle(
        color: p.inkMuted,
        fontSize: 13,
        height: 1.35,
      ),
    ),
  );
}
