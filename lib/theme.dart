import 'package:flutter/material.dart';

/// Спокійний режим: менше стрибків, сплесків і звуків.
final calmEffects = ValueNotifier<bool>(false);

class AppColors {
  static const cream = Color(0xFFFFF8EF);
  static const night = Color(0xFF1A1625);
  static const ink = Color(0xFF3D3450);
  static const coral = Color(0xFFFF7A59);
  static const teal = Color(0xFF12A594);
  static const grape = Color(0xFF9B5DE5);
  static const sky = Color(0xFF4EA8DE);

  static const vowelColors = <String, Color>{
    'а': Color(0xFFFF6B6B),
    'о': Color(0xFFFFA94D),
    'у': Color(0xFFFFD43B),
    'и': Color(0xFF69DB7C),
    'і': Color(0xFF4DABF7),
    'е': Color(0xFF9775FA),
  };

  static Color paperOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light ? cream : const Color(0xFF2A2438);

  static Color inkOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light ? ink : Colors.white;
}

class AppTheme {
  static ThemeData light({bool calm = false}) => _build(Brightness.light, calm);
  static ThemeData dark({bool calm = false}) => _build(Brightness.dark, calm);

  static ThemeData _build(Brightness b, bool calm) {
    const seed = AppColors.coral;
    final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: b);
    final darkSurface = b == Brightness.dark ? const Color(0xFF1A1625) : null;
    final darkContainer = b == Brightness.dark ? const Color(0xFF252033) : null;

    final base = ThemeData(
      colorScheme: scheme.copyWith(
        surface: darkSurface ?? scheme.surface,
        surfaceContainer: darkContainer ?? scheme.surfaceContainer,
      ),
    );
    final ink = b == Brightness.light ? AppColors.ink : Colors.white;

    return base.copyWith(
      scaffoldBackgroundColor: b == Brightness.light ? AppColors.cream : AppColors.night,
      textTheme: base.textTheme.apply(fontFamily: 'Nunito'),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(AppColors.coral.withValues(alpha: 0.65)),
        trackColor: WidgetStatePropertyAll(ink.withValues(alpha: 0.06)),
        thickness: const WidgetStatePropertyAll(8),
        radius: const Radius.circular(8),
        thumbVisibility: const WidgetStatePropertyAll(true),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: (b == Brightness.light ? AppColors.cream : AppColors.night)
            .withValues(alpha: 0.95),
        foregroundColor: ink,
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 2,
        titleTextStyle: TextStyle(
          fontFamily: 'Nunito',
          fontSize: 22,
          fontWeight: FontWeight.w900,
          color: ink,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: b == Brightness.light
            ? Colors.white.withValues(alpha: 0.7)
            : AppColors.night.withValues(alpha: 0.6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.coral.withValues(alpha: b == Brightness.light ? 0.15 : 0.25),
        labelStyle: TextStyle(color: ink, fontWeight: FontWeight.w700),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
      ),
      splashFactory: calm ? NoSplash.splashFactory : InkSplash.splashFactory,
      pageTransitionsTheme: calm
          ? const PageTransitionsTheme(builders: {
              TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
              TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
              TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
              TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
              TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
            })
          : null,
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.coral,
        thumbColor: AppColors.coral,
        inactiveTrackColor: ink.withValues(alpha: 0.15),
      ),
    );
  }
}
