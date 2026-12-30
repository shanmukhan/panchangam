import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Standardized 4dp spacing scale used across all Panchangam screens.
class PanchangamSpacing {
  const PanchangamSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Standardized border-radius tokens matching our 3-tier surface hierarchy.
class PanchangamRadii {
  const PanchangamRadii._();

  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double pill = 999;
}

/// Typography utilities for Telugu script + tabular numeric precision.
class PanchangamTypography {
  const PanchangamTypography._();

  static const List<String> teluguFallback = ['NotoSansTelugu'];
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  /// Applies tabular numerals while keeping Telugu fallback intact.
  static TextStyle numeric(TextStyle base) => base.copyWith(
        fontFeatures: tabular,
        fontFamilyFallback: teluguFallback,
      );
}

/// Strongly-typed semantic color tokens for the "Temple Alabaster & Celestial
/// Indigo" 2026 Design System. Eliminates hardcoded hex literals across views
/// and guarantees WCAG AA+ contrast in both Light and Dark themes.
@immutable
class PanchangamColors extends ThemeExtension<PanchangamColors> {
  const PanchangamColors({
    required this.heroGradient,
    required this.heroGold,
    required this.heroBorder,
    required this.heroChipBg,
    required this.auspiciousFg,
    required this.auspiciousBg,
    required this.auspiciousBorder,
    required this.cautionFg,
    required this.cautionBg,
    required this.cautionBorder,
    required this.nationalFg,
    required this.nationalBg,
    required this.nationalBorder,
    required this.stateFg,
    required this.stateBg,
    required this.stateBorder,
    required this.pournamiDisc,
    required this.pournamiGlow,
    required this.amavasyaRing,
    required this.amavasyaFill,
    required this.sundayAccent,
    required this.saturdayAccent,
    required this.festivalDot,
    required this.todayRing,
    required this.todayFill,
    required this.liveBadgeFg,
    required this.liveBadgeBg,
    required this.horizonNorthFg,
    required this.horizonNorthBg,
    required this.horizonSouthFg,
    required this.horizonSouthBg,
    required this.shimmerBase,
    required this.shimmerHighlight,
  });

  final List<Color> heroGradient;
  final Color heroGold;
  final Color heroBorder;
  final Color heroChipBg;

  final Color auspiciousFg;
  final Color auspiciousBg;
  final Color auspiciousBorder;

  final Color cautionFg;
  final Color cautionBg;
  final Color cautionBorder;

  final Color nationalFg;
  final Color nationalBg;
  final Color nationalBorder;

  final Color stateFg;
  final Color stateBg;
  final Color stateBorder;

  final Color pournamiDisc;
  final Color pournamiGlow;
  final Color amavasyaRing;
  final Color amavasyaFill;

  final Color sundayAccent;
  final Color saturdayAccent;
  final Color festivalDot;
  final Color todayRing;
  final Color todayFill;

  final Color liveBadgeFg;
  final Color liveBadgeBg;

  final Color horizonNorthFg;
  final Color horizonNorthBg;
  final Color horizonSouthFg;
  final Color horizonSouthBg;

  final Color shimmerBase;
  final Color shimmerHighlight;

  static const PanchangamColors light = PanchangamColors(
    heroGradient: [
      Color(0xFF171F3C),
      Color(0xFF5D1D1B),
      Color(0xFF9F2E18),
    ],
    heroGold: Color(0xFFFDE6A8),
    heroBorder: Color(0x4DFDE6A8),
    heroChipBg: Color(0x24FFFFFF),
    auspiciousFg: Color(0xFF146C38),
    auspiciousBg: Color(0xFFEAF7EE),
    auspiciousBorder: Color(0xFFBCE4C9),
    cautionFg: Color(0xFFA64408),
    cautionBg: Color(0xFFFEF3E6),
    cautionBorder: Color(0xFFF5D0A6),
    nationalFg: Color(0xFF0D6E66),
    nationalBg: Color(0xFFE6F6F4),
    nationalBorder: Color(0xFFB3E3DD),
    stateFg: Color(0xFF3730A3),
    stateBg: Color(0xFFEEF0FF),
    stateBorder: Color(0xFFC7CEFF),
    pournamiDisc: Color(0xFFD98B14),
    pournamiGlow: Color(0x38F5B942),
    amavasyaRing: Color(0xFF475569),
    amavasyaFill: Color(0xFF1E293B),
    sundayAccent: Color(0xFFC43E1A),
    saturdayAccent: Color(0xFFB87D14),
    festivalDot: Color(0xFFC43E1A),
    todayRing: Color(0xFFC43E1A),
    todayFill: Color(0x1AC43E1A),
    liveBadgeFg: Color(0xFF146C38),
    liveBadgeBg: Color(0xFFDDF5E5),
    horizonNorthFg: Color(0xFF0F766E),
    horizonNorthBg: Color(0xFFE6F6F4),
    horizonSouthFg: Color(0xFFB45309),
    horizonSouthBg: Color(0xFFFEF3E6),
    shimmerBase: Color(0xFFEAE2D6),
    shimmerHighlight: Color(0xFFF8F4EE),
  );

  static const PanchangamColors dark = PanchangamColors(
    heroGradient: [
      Color(0xFF111833),
      Color(0xFF3D1A23),
      Color(0xFF6B2418),
    ],
    heroGold: Color(0xFFFDE6A8),
    heroBorder: Color(0x52F4B840),
    heroChipBg: Color(0x22FFFFFF),
    auspiciousFg: Color(0xFF4ADE80),
    auspiciousBg: Color(0xFF102A22),
    auspiciousBorder: Color(0xFF1D4D3B),
    cautionFg: Color(0xFFFBBF24),
    cautionBg: Color(0xFF282018),
    cautionBorder: Color(0xFF523C1E),
    nationalFg: Color(0xFF2DD4BF),
    nationalBg: Color(0xFF102C2E),
    nationalBorder: Color(0xFF1D5255),
    stateFg: Color(0xFFA5B4FC),
    stateBg: Color(0xFF1C2246),
    stateBorder: Color(0xFF35407A),
    pournamiDisc: Color(0xFFF7C95C),
    pournamiGlow: Color(0x45F7C95C),
    amavasyaRing: Color(0xFF94A3B8),
    amavasyaFill: Color(0xFF0B1020),
    sundayAccent: Color(0xFFF87171),
    saturdayAccent: Color(0xFFF4B840),
    festivalDot: Color(0xFFF4B840),
    todayRing: Color(0xFFF4B840),
    todayFill: Color(0x24F4B840),
    liveBadgeFg: Color(0xFF4ADE80),
    liveBadgeBg: Color(0xFF123326),
    horizonNorthFg: Color(0xFF5EEAD4),
    horizonNorthBg: Color(0xFF102F30),
    horizonSouthFg: Color(0xFFFCD34D),
    horizonSouthBg: Color(0xFF2D2315),
    shimmerBase: Color(0xFF192238),
    shimmerHighlight: Color(0xFF253252),
  );

  @override
  PanchangamColors copyWith({
    List<Color>? heroGradient,
    Color? heroGold,
    Color? heroBorder,
    Color? heroChipBg,
    Color? auspiciousFg,
    Color? auspiciousBg,
    Color? auspiciousBorder,
    Color? cautionFg,
    Color? cautionBg,
    Color? cautionBorder,
    Color? nationalFg,
    Color? nationalBg,
    Color? nationalBorder,
    Color? stateFg,
    Color? stateBg,
    Color? stateBorder,
    Color? pournamiDisc,
    Color? pournamiGlow,
    Color? amavasyaRing,
    Color? amavasyaFill,
    Color? sundayAccent,
    Color? saturdayAccent,
    Color? festivalDot,
    Color? todayRing,
    Color? todayFill,
    Color? liveBadgeFg,
    Color? liveBadgeBg,
    Color? horizonNorthFg,
    Color? horizonNorthBg,
    Color? horizonSouthFg,
    Color? horizonSouthBg,
    Color? shimmerBase,
    Color? shimmerHighlight,
  }) {
    return PanchangamColors(
      heroGradient: heroGradient ?? this.heroGradient,
      heroGold: heroGold ?? this.heroGold,
      heroBorder: heroBorder ?? this.heroBorder,
      heroChipBg: heroChipBg ?? this.heroChipBg,
      auspiciousFg: auspiciousFg ?? this.auspiciousFg,
      auspiciousBg: auspiciousBg ?? this.auspiciousBg,
      auspiciousBorder: auspiciousBorder ?? this.auspiciousBorder,
      cautionFg: cautionFg ?? this.cautionFg,
      cautionBg: cautionBg ?? this.cautionBg,
      cautionBorder: cautionBorder ?? this.cautionBorder,
      nationalFg: nationalFg ?? this.nationalFg,
      nationalBg: nationalBg ?? this.nationalBg,
      nationalBorder: nationalBorder ?? this.nationalBorder,
      stateFg: stateFg ?? this.stateFg,
      stateBg: stateBg ?? this.stateBg,
      stateBorder: stateBorder ?? this.stateBorder,
      pournamiDisc: pournamiDisc ?? this.pournamiDisc,
      pournamiGlow: pournamiGlow ?? this.pournamiGlow,
      amavasyaRing: amavasyaRing ?? this.amavasyaRing,
      amavasyaFill: amavasyaFill ?? this.amavasyaFill,
      sundayAccent: sundayAccent ?? this.sundayAccent,
      saturdayAccent: saturdayAccent ?? this.saturdayAccent,
      festivalDot: festivalDot ?? this.festivalDot,
      todayRing: todayRing ?? this.todayRing,
      todayFill: todayFill ?? this.todayFill,
      liveBadgeFg: liveBadgeFg ?? this.liveBadgeFg,
      liveBadgeBg: liveBadgeBg ?? this.liveBadgeBg,
      horizonNorthFg: horizonNorthFg ?? this.horizonNorthFg,
      horizonNorthBg: horizonNorthBg ?? this.horizonNorthBg,
      horizonSouthFg: horizonSouthFg ?? this.horizonSouthFg,
      horizonSouthBg: horizonSouthBg ?? this.horizonSouthBg,
      shimmerBase: shimmerBase ?? this.shimmerBase,
      shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
    );
  }

  @override
  PanchangamColors lerp(ThemeExtension<PanchangamColors>? other, double t) {
    if (other is! PanchangamColors) return this;
    return PanchangamColors(
      heroGradient: [
        Color.lerp(heroGradient[0], other.heroGradient[0], t)!,
        Color.lerp(heroGradient[1], other.heroGradient[1], t)!,
        Color.lerp(heroGradient[2], other.heroGradient[2], t)!,
      ],
      heroGold: Color.lerp(heroGold, other.heroGold, t)!,
      heroBorder: Color.lerp(heroBorder, other.heroBorder, t)!,
      heroChipBg: Color.lerp(heroChipBg, other.heroChipBg, t)!,
      auspiciousFg: Color.lerp(auspiciousFg, other.auspiciousFg, t)!,
      auspiciousBg: Color.lerp(auspiciousBg, other.auspiciousBg, t)!,
      auspiciousBorder: Color.lerp(auspiciousBorder, other.auspiciousBorder, t)!,
      cautionFg: Color.lerp(cautionFg, other.cautionFg, t)!,
      cautionBg: Color.lerp(cautionBg, other.cautionBg, t)!,
      cautionBorder: Color.lerp(cautionBorder, other.cautionBorder, t)!,
      nationalFg: Color.lerp(nationalFg, other.nationalFg, t)!,
      nationalBg: Color.lerp(nationalBg, other.nationalBg, t)!,
      nationalBorder: Color.lerp(nationalBorder, other.nationalBorder, t)!,
      stateFg: Color.lerp(stateFg, other.stateFg, t)!,
      stateBg: Color.lerp(stateBg, other.stateBg, t)!,
      stateBorder: Color.lerp(stateBorder, other.stateBorder, t)!,
      pournamiDisc: Color.lerp(pournamiDisc, other.pournamiDisc, t)!,
      pournamiGlow: Color.lerp(pournamiGlow, other.pournamiGlow, t)!,
      amavasyaRing: Color.lerp(amavasyaRing, other.amavasyaRing, t)!,
      amavasyaFill: Color.lerp(amavasyaFill, other.amavasyaFill, t)!,
      sundayAccent: Color.lerp(sundayAccent, other.sundayAccent, t)!,
      saturdayAccent: Color.lerp(saturdayAccent, other.saturdayAccent, t)!,
      festivalDot: Color.lerp(festivalDot, other.festivalDot, t)!,
      todayRing: Color.lerp(todayRing, other.todayRing, t)!,
      todayFill: Color.lerp(todayFill, other.todayFill, t)!,
      liveBadgeFg: Color.lerp(liveBadgeFg, other.liveBadgeFg, t)!,
      liveBadgeBg: Color.lerp(liveBadgeBg, other.liveBadgeBg, t)!,
      horizonNorthFg: Color.lerp(horizonNorthFg, other.horizonNorthFg, t)!,
      horizonNorthBg: Color.lerp(horizonNorthBg, other.horizonNorthBg, t)!,
      horizonSouthFg: Color.lerp(horizonSouthFg, other.horizonSouthFg, t)!,
      horizonSouthBg: Color.lerp(horizonSouthBg, other.horizonSouthBg, t)!,
      shimmerBase: Color.lerp(shimmerBase, other.shimmerBase, t)!,
      shimmerHighlight: Color.lerp(shimmerHighlight, other.shimmerHighlight, t)!,
    );
  }
}

extension PanchangamThemeContext on BuildContext {
  PanchangamColors get panchangamColors =>
      Theme.of(this).extension<PanchangamColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? PanchangamColors.dark
          : PanchangamColors.light);
}

/// "Temple Alabaster & Celestial Indigo" Material 3 design system (2026).
///
/// Uses explicit M3 surface-container palettes instead of `ColorScheme.fromSeed`
/// so Dark Mode stays pure midnight-indigo with zero muddy olive-brown bleed,
/// and pairs system Latin typography with offline bundled `NotoSansTelugu`.
class PanchangamTheme {
  const PanchangamTheme._();

  // Brand & Semantic Constants (retained for backwards compatibility)
  static const Color kumkuma = Color(0xFFC43E1A);
  static const Color turmericGold = Color(0xFFB87D14);
  static const Color diyaGlow = Color(0xFFF4B840);
  static const Color deepIndigo = Color(0xFF171E38);
  static const Color auspiciousGreen = Color(0xFF146C38);
  static const Color auspiciousGreenDark = Color(0xFF4ADE80);
  static const Color cautionAmber = Color(0xFFA64408);
  static const Color cautionAmberDark = Color(0xFFFBBF24);
  static const Color nationalGreen = Color(0xFF0D6E66);
  static const Color stateIndigo = Color(0xFF3730A3);

  static SystemUiOverlayStyle systemUiStyle(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness:
          isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    );
  }

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: kumkuma,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFFCE8E0),
      onPrimaryContainer: Color(0xFF6B1B07),
      secondary: turmericGold,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFF7ECD6),
      onSecondaryContainer: Color(0xFF4E3304),
      tertiary: Color(0xFF3B49B8),
      onTertiary: Colors.white,
      tertiaryContainer: Color(0xFFEAEFFF),
      onTertiaryContainer: Color(0xFF1D2670),
      error: Color(0xFFB91C1C),
      onError: Colors.white,
      errorContainer: Color(0xFFFEE2E2),
      onErrorContainer: Color(0xFF7F1D1D),
      surface: Color(0xFFF7F3EC),
      onSurface: Color(0xFF1B1917),
      onSurfaceVariant: Color(0xFF635B52),
      outline: Color(0xFFD5C9B8),
      outlineVariant: Color(0xFFE8DFD1),
      shadow: Color(0x14000000),
      scrim: Color(0x66000000),
      inverseSurface: Color(0xFF231F1C),
      onInverseSurface: Color(0xFFF7F3EC),
      inversePrimary: diyaGlow,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: Colors.white,
      surfaceContainer: Color(0xFFFBF8F3),
      surfaceContainerHigh: Color(0xFFF3ECE2),
      surfaceContainerHighest: Color(0xFFEBE2D5),
    );

    return _buildTheme(
      scheme: scheme,
      tokens: PanchangamColors.light,
      baseTextTheme: ThemeData.light().textTheme,
    );
  }

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: diyaGlow,
      onPrimary: Color(0xFF1E1403),
      primaryContainer: Color(0xFF2E273A),
      onPrimaryContainer: Color(0xFFFDE6A8),
      secondary: Color(0xFFF08A5D),
      onSecondary: Color(0xFF220E04),
      secondaryContainer: Color(0xFF212B45),
      onSecondaryContainer: Color(0xFFE2E8F8),
      tertiary: Color(0xFF8B9BFF),
      onTertiary: Color(0xFF111842),
      tertiaryContainer: Color(0xFF1D2448),
      onTertiaryContainer: Color(0xFFD7DFFF),
      error: Color(0xFFF87171),
      onError: Color(0xFF2E0909),
      errorContainer: Color(0xFF3E1618),
      onErrorContainer: Color(0xFFFECACA),
      surface: Color(0xFF0B0F1A),
      onSurface: Color(0xFFF1F4FA),
      onSurfaceVariant: Color(0xFF9CA7C4),
      outline: Color(0xFF3A466B),
      outlineVariant: Color(0xFF25304D),
      shadow: Color(0x66000000),
      scrim: Color(0x99000000),
      inverseSurface: Color(0xFFEAEFF9),
      onInverseSurface: Color(0xFF121828),
      inversePrimary: kumkuma,
      surfaceContainerLowest: Color(0xFF090D16),
      surfaceContainerLow: Color(0xFF131929),
      surfaceContainer: Color(0xFF182035),
      surfaceContainerHigh: Color(0xFF1E2740),
      surfaceContainerHighest: Color(0xFF26314F),
    );

    return _buildTheme(
      scheme: scheme,
      tokens: PanchangamColors.dark,
      baseTextTheme: ThemeData.dark().textTheme,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme scheme,
    required PanchangamColors tokens,
    required TextTheme baseTextTheme,
  }) {
    final isDark = scheme.brightness == Brightness.dark;
    final textTheme = _teluguSafeTextTheme(baseTextTheme, scheme);

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      extensions: [tokens],
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PanchangamRadii.lg),
          side: BorderSide(color: scheme.outlineVariant, width: 1),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: systemUiStyle(scheme.brightness),
        titleTextStyle: textTheme.titleMedium?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: isDark
            ? scheme.surfaceContainerLow
            : scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primary.withValues(alpha: isDark ? 0.16 : 0.13),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 23,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
            fontFamilyFallback: PanchangamTypography.teluguFallback,
            height: 1.3,
          );
        }),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        elevation: 0,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: isDark
            ? scheme.surfaceContainerLow
            : scheme.surfaceContainerLowest,
        indicatorColor: scheme.primary.withValues(alpha: isDark ? 0.16 : 0.13),
        selectedIconTheme: IconThemeData(color: scheme.primary, size: 23),
        unselectedIconTheme:
            IconThemeData(color: scheme.onSurfaceVariant, size: 22),
        selectedLabelTextStyle: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: scheme.primary,
          fontFamilyFallback: PanchangamTypography.teluguFallback,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: scheme.onSurfaceVariant,
          fontFamilyFallback: PanchangamTypography.teluguFallback,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: scheme.outline,
        dragHandleSize: const Size(40, 4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(PanchangamRadii.xl),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PanchangamRadii.xl),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.primary.withValues(alpha: isDark ? 0.20 : 0.14);
            }
            return scheme.surfaceContainerLow;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.primary;
            }
            return scheme.onSurfaceVariant;
          }),
          side: WidgetStatePropertyAll(
            BorderSide(color: scheme.outlineVariant, width: 1),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(PanchangamRadii.sm),
            ),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              fontFamilyFallback: PanchangamTypography.teluguFallback,
            ),
          ),
          visualDensity: VisualDensity.compact,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        selectedColor: scheme.primary.withValues(alpha: isDark ? 0.22 : 0.15),
        side: BorderSide(color: scheme.outlineVariant),
        labelStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
          fontFamilyFallback: PanchangamTypography.teluguFallback,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PanchangamRadii.sm),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return isDark ? scheme.onPrimary : Colors.white;
          }
          return scheme.onSurfaceVariant;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.primary;
          }
          return scheme.surfaceContainerHighest;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.transparent;
          return scheme.outline;
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PanchangamRadii.sm),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontFamilyFallback: PanchangamTypography.teluguFallback,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: scheme.outlineVariant),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PanchangamRadii.sm),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontFamilyFallback: PanchangamTypography.teluguFallback,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PanchangamRadii.sm),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PanchangamRadii.sm),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PanchangamRadii.sm),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: PanchangamSpacing.md,
          vertical: PanchangamSpacing.sm,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.75),
        thickness: 1,
        space: 1,
      ),
    );
  }

  /// Ensures generous vertical line height (`1.36–1.48`) and bundles
  /// `NotoSansTelugu` fallback across every text style so stacked Telugu
  /// *vattulu* and vowel signs render crisply and never clip.
  static TextTheme _teluguSafeTextTheme(TextTheme base, ColorScheme scheme) {
    TextStyle? tune(
      TextStyle? s, {
      required double height,
      FontWeight? weight,
      double? size,
    }) =>
        s?.copyWith(
          height: height,
          fontWeight: weight ?? s.fontWeight,
          fontSize: size ?? s.fontSize,
          color: scheme.onSurface,
          fontFamilyFallback: PanchangamTypography.teluguFallback,
        );

    return base.copyWith(
      headlineMedium: tune(base.headlineMedium, height: 1.36, weight: FontWeight.w700),
      headlineSmall: tune(base.headlineSmall, height: 1.38, weight: FontWeight.w700, size: 22),
      titleLarge: tune(base.titleLarge, height: 1.40, weight: FontWeight.w700, size: 19),
      titleMedium: tune(base.titleMedium, height: 1.42, weight: FontWeight.w700, size: 16),
      titleSmall: tune(base.titleSmall, height: 1.44, weight: FontWeight.w600, size: 14.5),
      bodyLarge: tune(base.bodyLarge, height: 1.48, size: 15),
      bodyMedium: tune(base.bodyMedium, height: 1.48, size: 14),
      bodySmall: tune(base.bodySmall, height: 1.42, size: 12.5)?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
      labelLarge: tune(base.labelLarge, height: 1.36, weight: FontWeight.w600, size: 13.5),
      labelMedium: tune(base.labelMedium, height: 1.36, weight: FontWeight.w600, size: 12),
      labelSmall: tune(base.labelSmall, height: 1.32, weight: FontWeight.w500, size: 11),
    );
  }
}
