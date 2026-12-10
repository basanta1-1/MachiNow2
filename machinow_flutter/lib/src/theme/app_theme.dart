import 'package:material_ui/material_ui.dart';

import '../domain/restaurant.dart';

/// Brand colors. Warm and food-like, tuned for contrast on a cream background.
abstract final class AppColors {
  static const brand = Color(0xFFC2532B); // terracotta
  static const brandDark = Color(0xFF9A3D1C);
  static const brandSoft = Color(0xFFFBE9E1);
  static const saffron = Color(0xFFE9A23B);
  static const verified = Color(0xFF1D6FD1);

  static const ink = Color(0xFF1F1A17);
  static const inkMuted = Color(0xFF6B625C);
  static const inkFaint = Color(0xFF9C928A);

  static const canvas = Color(0xFFF7F4EF);
  static const surface = Colors.white;
  static const line = Color(0xFFEAE3DA);
  static const fill = Color(0xFFF2EEE8);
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
  static const md = Radius.circular(14);
  static const lg = Radius.circular(20);
  static const pill = Radius.circular(999);
}

/// Colors for each live status, shared by every screen. The words are in
/// `text/texts.dart` (`statusLabel`).
class StatusStyle {
  const StatusStyle(this.foreground, this.background);

  final Color foreground;
  final Color background;

  static StatusStyle of(LiveStatus status) => switch (status) {
    LiveStatus.seatsFree => const StatusStyle(Color(0xFF1E7A4F), Color(0xFFE2F4EA)),
    LiveStatus.normal => const StatusStyle(Color(0xFF8A6400), Color(0xFFFFF3D3)),
    LiveStatus.busy => const StatusStyle(Color(0xFFB4530F), Color(0xFFFDEBDC)),
    LiveStatus.full => const StatusStyle(Color(0xFFB42318), Color(0xFFFCE4E1)),
    LiveStatus.closed => const StatusStyle(AppColors.inkMuted, AppColors.fill),
    LiveStatus.outdated => const StatusStyle(AppColors.inkMuted, AppColors.fill),
    LiveStatus.noLiveData => const StatusStyle(AppColors.inkFaint, AppColors.fill),
  };
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.brand,
    primary: AppColors.brand,
    onPrimary: Colors.white,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
  );
  final base = ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    fontFamily: 'PlusJakartaSans',
    // Japanese text (kana + common kanji) falls back to a bundled subset of Noto Sans JP.
    fontFamilyFallback: const ['NotoSansJP'],
  );
  final text = base.textTheme.apply(bodyColor: AppColors.ink, displayColor: AppColors.ink);

  OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: const BorderRadius.all(Corners.md),
    borderSide: BorderSide(color: color, width: width),
  );

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.canvas,
    textTheme: text.copyWith(
      headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.4),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.3),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.canvas,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1, space: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      hintStyle: const TextStyle(color: AppColors.inkFaint),
      contentPadding: const EdgeInsets.symmetric(horizontal: Insets.lg, vertical: 14),
      border: border(AppColors.line),
      enabledBorder: border(AppColors.line),
      focusedBorder: border(AppColors.brand, 1.5),
      errorBorder: border(scheme.error),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 52),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Corners.md)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 48),
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.line),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Corners.md)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.ink,
      side: const BorderSide(color: AppColors.line),
      shape: const StadiumBorder(),
      labelStyle: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontFamilyFallback: const ['NotoSansJP'],
        fontWeight: FontWeight.w600,
        color: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected) ? Colors.white : AppColors.ink,
        ),
      ),
      checkmarkColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: Insets.sm, vertical: Insets.xs),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? Colors.white : null,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? const Color(0xFF1E7A4F) : null,
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
