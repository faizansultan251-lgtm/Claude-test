import 'package:flutter/material.dart';

/// Brew design language — "espresso midnight".
///
/// A deep, dark canvas with warm amber/gold light, soft glass surfaces and
/// dimensional shadows. Every color in the app comes from here.
abstract final class BrewColors {
  // Canvas
  static const Color ink = Color(0xFF0C0A12);
  static const Color inkRaised = Color(0xFF15121F);
  static const Color inkFloating = Color(0xFF1D1830);

  // Warm accent — the "coffee" light
  static const Color amber = Color(0xFFFFB35C);
  static const Color gold = Color(0xFFF6D365);
  static const Color ember = Color(0xFFFF7E5F);

  // Cool accents
  static const Color violet = Color(0xFF9D7BFF);
  static const Color blue = Color(0xFF5CA8FF);
  static const Color mint = Color(0xFF52E5B8);
  static const Color rose = Color(0xFFFF6B9C);

  // Text
  static const Color textPrimary = Color(0xFFF4F0FF);
  static const Color textSecondary = Color(0xFFA79FC2);
  static const Color textFaint = Color(0xFF6E6788);

  static const LinearGradient sunrise = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [ember, amber, gold],
  );

  static const LinearGradient nebula = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [violet, blue],
  );

  static const LinearGradient glassEdge = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x66FFFFFF), Color(0x11FFFFFF), Color(0x22FFFFFF)],
  );
}

abstract final class BrewTheme {
  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: BrewColors.amber,
      onPrimary: Color(0xFF241505),
      secondary: BrewColors.violet,
      onSecondary: Colors.white,
      surface: BrewColors.ink,
      onSurface: BrewColors.textPrimary,
      error: BrewColors.rose,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: BrewColors.ink,
      splashFactory: InkSparkle.splashFactory,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: BrewColors.textPrimary,
        displayColor: BrewColors.textPrimary,
        fontFamily: 'Roboto',
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        hintStyle: const TextStyle(color: BrewColors.textFaint),
        labelStyle: const TextStyle(color: BrewColors.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: BrewColors.amber, width: 1.6),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: BrewColors.inkFloating,
        contentTextStyle: const TextStyle(color: BrewColors.textPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

/// Motion constants so the whole app animates with one voice.
abstract final class BrewMotion {
  static const Duration fast = Duration(milliseconds: 220);
  static const Duration medium = Duration(milliseconds: 420);
  static const Duration slow = Duration(milliseconds: 700);
  static const Curve spring = Curves.easeOutBack;
  static const Curve glide = Curves.easeOutCubic;
  static const Curve settle = Curves.easeOutQuint;
}
