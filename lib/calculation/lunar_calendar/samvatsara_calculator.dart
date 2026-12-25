import '../astronomy/ayanamsa_spec.dart';
import '../astronomy/ephemeris_engine.dart';
import '../data/telugu_master_data.dart';
import 'amanta_month_resolver.dart';

/// Resolved Telugu 60-year Samvatsara & Shaka year metadata.
class SamvatsaraResult {
  const SamvatsaraResult({
    required this.cycleIndex,
    required this.nameTe,
    required this.nameEn,
    required this.shakaYear,
    required this.ugadiGregorianYear,
  });

  final int cycleIndex; // 1..60 (1=Prabhava .. 40=Parabhava .. 60=Akshaya)
  final String nameTe;
  final String nameEn;
  final int shakaYear;
  final int ugadiGregorianYear;
}

/// Computes the South Indian / Telugu arithmetic 60-year Samvatsara cycle
/// anchored strictly at **Nija (Shuddha) Chaitra Shukla Pratipada (Ugadi)**.
///
/// Formula:
///   `shakaYear = ugadiGregorianYear - 78`
///   `cycleIndex = ((shakaYear + 11) mod 60) + 1`
///
/// Verified anchors:
///   - Post-Ugadi 1987 -> Shaka 1909 -> index 1 (*Prabhava*)
///   - Pre-Ugadi Feb 2026 -> ugadiGregorianYear 2025 -> Shaka 1947 -> index 39 (*Vishwavasu*)
///   - Post-Ugadi Mar 19, 2026 -> ugadiGregorianYear 2026 -> Shaka 1948 -> index 40 (*Parabhava*)
///   - Post-Ugadi 2046 -> index 60 (*Akshaya*); Post-Ugadi 2047 -> index 1 (*Prabhava*)
class SamvatsaraCalculator {
  SamvatsaraCalculator(this._engine, this._monthResolver);

  final EphemerisEngine _engine;
  final AmantaMonthResolver _monthResolver;
  final Map<String, double> _nijaChaitraStartCache = {};

  /// Computes the active Samvatsara at astronomical instant [jdTt].
  SamvatsaraResult resolveForInstant({
    required double jdTt,
    required int gregorianYear,
    required AyanamsaSpec ayanamsa,
  }) {
    final ugadiStartJdTt = nijaChaitraStartJdTt(gregorianYear, ayanamsa);
    final effectiveUgadiYear = jdTt >= ugadiStartJdTt ? gregorianYear : gregorianYear - 1;
    return fromUgadiYear(effectiveUgadiYear);
  }

  /// Pure arithmetic mapping from the Gregorian year of the active Ugadi.
  static SamvatsaraResult fromUgadiYear(int ugadiGregorianYear) {
    final shaka = ugadiGregorianYear - 78;
    // Dart's `%` operator is Euclidean (always non-negative for positive divisor).
    final idx = ((shaka + 11) % 60) + 1;
    final entry = TeluguMasterData.samvatsaras[idx - 1];
    return SamvatsaraResult(
      cycleIndex: idx,
      nameTe: entry.$1,
      nameEn: entry.$2,
      shakaYear: shaka,
      ugadiGregorianYear: ugadiGregorianYear,
    );
  }

  /// Finds the exact JD TT of the New Moon starting **Nija (Shuddha) Chaitra**
  /// in [gregorianYear] (handles rare *Adhika Chaitra* years cleanly per *Dharmasindhu*).
  double nijaChaitraStartJdTt(int gregorianYear, AyanamsaSpec ayanamsa) {
    final key = '${ayanamsa.id}|$gregorianYear';
    final cached = _nijaChaitraStartCache[key];
    if (cached != null) return cached;

    // Nija Chaitra always begins between mid-February and late April.
    var probeJd = _engine.ut1ToTt(
      AstroMath.dateTimeToJd(DateTime.utc(gregorianYear, 3, 1)),
    );

    // Walk up to 4 lunations starting from early March (or step back one if already past Chaitra).
    var lun = _monthResolver.resolveForInstant(probeJd, ayanamsa);
    for (var guard = 0; guard < 6; guard++) {
      if (lun.monthIndex == 1 && !lun.isAdhikaMasam) {
        _nijaChaitraStartCache[key] = lun.startNewMoonJdTt;
        return lun.startNewMoonJdTt;
      }
      if (lun.monthIndex >= 2 && lun.monthIndex <= 6) {
        // Stepped past Chaitra; move backward one lunation.
        probeJd = lun.startNewMoonJdTt - 5.0;
      } else {
        // Still in Magha/Phalguna or Adhika Chaitra; advance to next lunation.
        probeJd = lun.endNewMoonJdTt + 5.0;
      }
      lun = _monthResolver.resolveForInstant(probeJd, ayanamsa);
    }

    _nijaChaitraStartCache[key] = lun.startNewMoonJdTt;
    return lun.startNewMoonJdTt;
  }
}
