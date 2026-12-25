import 'package:flutter/material.dart';

/// "Temple Gold & Celestial Indigo" Material 3 design system crafted
/// specifically for crisp Telugu script (*vattulu* / *gunintalu*) legibility
/// across both Light (Warm Alabaster & Kumkuma) and Dark (Starlit Indigo & Diya Gold) modes.
class PanchangamTheme {
  const PanchangamTheme._();

  // Brand & Semantic Palette
  static const Color kumkuma = Color(0xFFC6411A); // Rich vermilion saffron
  static const Color turmericGold = Color(0xFFD4941A); // Temple brass/turmeric gold
  static const Color diyaGlow = Color(0xFFF5B942); // Dark-mode luminous gold
  static const Color deepIndigo = Color(0xFF171E38); // Celestial night
  static const Color auspiciousGreen = Color(0xFF15803D);
  static const Color auspiciousGreenDark = Color(0xFF4ADE80);
  static const Color cautionAmber = Color(0xFFB45309);
  static const Color cautionAmberDark = Color(0xFFFBBF24);
  static const Color nationalGreen = Color(0xFF0F766E);
  static const Color stateIndigo = Color(0xFF4338CA);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: kumkuma,
      brightness: Brightness.light,
      primary: kumkuma,
      secondary: turmericGold,
      tertiary: stateIndigo,
      surface: const Color(0xFFFBF8F3),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF7F2EA),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFEAE0D0), width: 1),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFFF7F2EA),
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: kumkuma.withValues(alpha: 0.14),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        elevation: 2,
      ),
      textTheme: _teluguSafeTextTheme(ThemeData.light().textTheme),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: diyaGlow,
      brightness: Brightness.dark,
      primary: diyaGlow,
      secondary: const Color(0xFFF9734B),
      tertiary: const Color(0xFF818CF8),
      surface: const Color(0xFF141826),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF0C101B),
      cardTheme: CardThemeData(
        color: const Color(0xFF161C2E),
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFF252E47), width: 1),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFF0C101B),
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF131828),
        indicatorColor: diyaGlow.withValues(alpha: 0.18),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        elevation: 2,
      ),
      textTheme: _teluguSafeTextTheme(ThemeData.dark().textTheme),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  /// Ensures generous vertical line height (`1.45+`) so stacked Telugu *vattulu*
  /// and vowel signs never clip across Android/iOS/macOS font engines.
  static TextTheme _teluguSafeTextTheme(TextTheme base) => base.copyWith(
        headlineMedium: base.headlineMedium?.copyWith(height: 1.4, fontWeight: FontWeight.w700),
        headlineSmall: base.headlineSmall?.copyWith(height: 1.42, fontWeight: FontWeight.w700),
        titleLarge: base.titleLarge?.copyWith(height: 1.44, fontWeight: FontWeight.w700),
        titleMedium: base.titleMedium?.copyWith(height: 1.45, fontWeight: FontWeight.w600),
        titleSmall: base.titleSmall?.copyWith(height: 1.45, fontWeight: FontWeight.w600),
        bodyLarge: base.bodyLarge?.copyWith(height: 1.48),
        bodyMedium: base.bodyMedium?.copyWith(height: 1.48),
        bodySmall: base.bodySmall?.copyWith(height: 1.45),
        labelLarge: base.labelLarge?.copyWith(height: 1.38, fontWeight: FontWeight.w600),
        labelMedium: base.labelMedium?.copyWith(height: 1.38),
      );
}
