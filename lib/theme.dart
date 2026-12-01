import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const cream = Color(0xFFFFF8EF);
  static const night = Color(0xFF201C2B);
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
}

class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.coral, brightness: b);
    // Material 3 увімкнений за замовчуванням — прапорець useMaterial3 більше не потрібен
    final base = ThemeData(colorScheme: scheme);
    return base.copyWith(
      scaffoldBackgroundColor: b == Brightness.light ? AppColors.cream : AppColors.night,
      textTheme: GoogleFonts.nunitoTextTheme(base.textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.nunito(
          fontSize: 22,
          fontWeight: FontWeight.w900,
          color: b == Brightness.light ? AppColors.ink : Colors.white,
        ),
      ),
    );
  }
}
