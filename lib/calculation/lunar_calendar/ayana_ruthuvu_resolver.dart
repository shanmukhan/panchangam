import '../../domain/entities/convention_registry.dart';
import '../astronomy/ephemeris_engine.dart';
import '../data/telugu_master_data.dart';

/// Resolves Ayana (Uttarayanam / Dakshinayanam) and Ruthuvu (6 Seasons)
/// according to the active Convention Registry settings.
class AyanaRuthuvuResolver {
  const AyanaRuthuvuResolver._();

  /// Returns `(ayanaIndex 1..2, te, en)`.
  static ({int index, String te, String en}) resolveAyana({
    required double sunSiderealLonDeg,
    required double sunTropicalLonDeg,
    required AyanaScheme scheme,
  }) {
    final lon = scheme == AyanaScheme.nirayanaSankramana
        ? AstroMath.norm360(sunSiderealLonDeg)
        : AstroMath.norm360(sunTropicalLonDeg);

    // [270°, 360°) U [0°, 90°) -> Uttarayanam (1); [90°, 270°) -> Dakshinayanam (2).
    final isUttarayana = lon >= 270.0 || lon < 90.0;
    final idx = isUttarayana ? 1 : 2;
    final entry = TeluguMasterData.ayanas[idx - 1];
    return (index: idx, te: entry.$1, en: entry.$2);
  }

  /// Returns `(ruthuvuIndex 1..6, te, en)`.
  static ({int index, String te, String en}) resolveRuthuvu({
    required int teluguMonthIndex1To12,
    required double sunSiderealLonDeg,
    required double sunTropicalLonDeg,
    required RuthuvuScheme scheme,
  }) {
    final int idx;
    switch (scheme) {
      case RuthuvuScheme.lunarTelugu:
        // Chaitra-Vaisakha -> 1 Vasantha .. Magha-Phalguna -> 6 Shishira.
        idx = TeluguMasterData.teluguMonths[teluguMonthIndex1To12.clamp(1, 12) - 1].$3;
      case RuthuvuScheme.solarNirayana:
        // Sidereal Meena–Mesha (330°..30°) -> Vasantha .. Makara–Kumbha (270°..330°) -> Shishira.
        final shifted = AstroMath.norm360(sunSiderealLonDeg + 30.0);
        idx = ((shifted / 60.0).floor() % 6) + 1;
      case RuthuvuScheme.solarSayana:
        // Tropical 330°..30° (or 0°..60° Spring equinox) -> Vasantha per Rashtriya Panchang (0° = Vernal Equinox).
        final lon = AstroMath.norm360(sunTropicalLonDeg);
        idx = ((lon / 60.0).floor() % 6) + 1;
    }

    final entry = TeluguMasterData.ruthuvus[idx - 1];
    return (index: idx, te: entry.$1, en: entry.$2);
  }
}
