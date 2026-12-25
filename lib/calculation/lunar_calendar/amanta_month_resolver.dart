import '../../domain/entities/convention_registry.dart';
import '../astronomy/ayanamsa_spec.dart';
import '../astronomy/ephemeris_engine.dart';
import '../astronomy/root_finder.dart';
import '../data/telugu_master_data.dart';

/// Resolved Amanta lunation metadata between consecutive geocentric new moons.
class AmantaLunationInfo {
  const AmantaLunationInfo({
    required this.startNewMoonJdTt,
    required this.endNewMoonJdTt,
    required this.monthIndex,
    required this.monthTe,
    required this.monthEn,
    required this.isAdhikaMasam,
    required this.isKshayaMasam,
    required this.isBorderline,
    this.secondaryMonthIndex,
    this.secondaryMonthTe,
    this.secondaryMonthEn,
  });

  final double startNewMoonJdTt;
  final double endNewMoonJdTt;

  /// 1-based Telugu month index (`1 = Chaitram .. 12 = Phalgunam`).
  final int monthIndex;
  final String monthTe;
  final String monthEn;

  /// Non-null only for dual (*Yugma*) Kshaya Masam lunations.
  final int? secondaryMonthIndex;
  final String? secondaryMonthTe;
  final String? secondaryMonthEn;

  final bool isAdhikaMasam;
  final bool isKshayaMasam;

  /// True when a Solar Sankramana falls within 10 minutes of either bounding New Moon.
  final bool isBorderline;
}

/// Resolves Telugu Amanta lunar months, Adhika Masam, and Kshaya Masam from
/// exact geocentric New Moon brackets and sidereal solar Rashis.
///
/// Formula (Revision 2.1, verified free of off-by-one error):
///   `R_start = floor(λ☉(t_NM_start) / 30°) mod 12`  (0 = Mesha .. 11 = Meena)
///   `R_end   = floor(λ☉(t_NM_end)   / 30°) mod 12`
///   `sankramanaCount = (R_end - R_start) mod 12`
///   - `1` (Nija):   `monthIndex = ((R_start + 1) mod 12) + 1` (1 = Chaitra .. 12 = Phalguna)
///   - `0` (Adhika): `monthIndex = ((R_start + 1) mod 12) + 1`, `isAdhikaMasam = true`
///   - `2` (Kshaya): `primary = ((R_start + 1) mod 12) + 1`, `secondary = ((R_start + 2) mod 12) + 1`
class AmantaMonthResolver {
  AmantaMonthResolver(this._engine);

  final EphemerisEngine _engine;

  // In-memory lunation cache keyed by (ayanamsaId, lunationBucket) so consecutive
  // days in a month/year reuse the exact same New Moon bracket instantaneously!
  final Map<String, List<AmantaLunationInfo>> _cacheByAyanamsa = {};

  static const double _meanSynodicMonthDays = 29.530588861;
  static const double _borderlineMarginDays = 10.0 / 1440.0; // 10 minutes

  /// Resolves the Amanta lunation containing [jdTt].
  AmantaLunationInfo resolveForInstant(double jdTt, AyanamsaSpec ayanamsa) {
    final cached = _cacheByAyanamsa[ayanamsa.id];
    if (cached != null) {
      for (final lun in cached) {
        if (jdTt >= lun.startNewMoonJdTt && jdTt < lun.endNewMoonJdTt) {
          return lun;
        }
      }
    }

    final startNm = findPreviousOrCurrentNewMoon(jdTt);
    final endNm = findNextNewMoon(startNm + 20.0);
    final info = _classifyLunation(startNm, endNm, ayanamsa);

    final list = _cacheByAyanamsa.putIfAbsent(ayanamsa.id, () => []);
    if (list.length > 240) {
      list.removeRange(0, 60);
    }
    list.add(info);
    return info;
  }

  /// Finds the exact geocentric New Moon (Δλ = 0°) immediately before or at [jdTt].
  double findPreviousOrCurrentNewMoon(double jdTt) {
    final elong = _elongationDeg(jdTt);
    // Approximate days elapsed since last New Moon.
    final approxDaysBack = (elong / 360.0) * _meanSynodicMonthDays;
    final approxNm = jdTt - approxDaysBack;
    final roots = CircularRootFinder.findUpwardCrossings(
      angleDegFn: _elongationDeg,
      targetDeg: 0.0,
      startJd: approxNm - 3.0,
      endJd: approxNm + 3.0,
      stepDays: 0.5,
    );
    // Return the latest root <= jdTt (or search one lunation earlier if slightly ahead).
    double? best;
    for (final r in roots) {
      if (r <= jdTt + 1e-8) best = r;
    }
    if (best != null) return best;

    final earlierRoots = CircularRootFinder.findUpwardCrossings(
      angleDegFn: _elongationDeg,
      targetDeg: 0.0,
      startJd: approxNm - _meanSynodicMonthDays - 3.0,
      endJd: approxNm - _meanSynodicMonthDays + 3.0,
      stepDays: 0.5,
    );
    return earlierRoots.last;
  }

  /// Finds the next geocentric New Moon (Δλ = 0°) strictly after [afterJdTt].
  double findNextNewMoon(double afterJdTt) {
    final elong = _elongationDeg(afterJdTt);
    final approxDaysAhead = ((360.0 - elong) / 360.0) * _meanSynodicMonthDays;
    final approxNm = afterJdTt + approxDaysAhead;
    final roots = CircularRootFinder.findUpwardCrossings(
      angleDegFn: _elongationDeg,
      targetDeg: 0.0,
      startJd: approxNm - 3.0,
      endJd: approxNm + 3.0,
      stepDays: 0.5,
    );
    for (final r in roots) {
      if (r > afterJdTt + 1e-6) return r;
    }
    final nextRoots = CircularRootFinder.findUpwardCrossings(
      angleDegFn: _elongationDeg,
      targetDeg: 0.0,
      startJd: approxNm + _meanSynodicMonthDays - 3.0,
      endJd: approxNm + _meanSynodicMonthDays + 3.0,
      stepDays: 0.5,
    );
    return nextRoots.first;
  }

  /// Applies optional Purnimanta display label (only shifts Krishna Paksha +1
  /// on normal months; full Purnimanta Adhika-splitting is future scope).
  (int index, String te, String en) applyMonthNaming({
    required AmantaLunationInfo amanta,
    required String paksha,
    required MonthNaming monthNaming,
  }) {
    if (monthNaming == MonthNaming.purnimanta &&
        paksha == 'KRISHNA' &&
        !amanta.isAdhikaMasam) {
      final idx = (amanta.monthIndex % 12) + 1;
      final m = TeluguMasterData.teluguMonths[idx - 1];
      return (idx, m.$1, m.$2);
    }
    return (amanta.monthIndex, amanta.monthTe, amanta.monthEn);
  }

  AmantaLunationInfo _classifyLunation(
    double startNmJdTt,
    double endNmJdTt,
    AyanamsaSpec ayanamsa,
  ) {
    final rStart = _sunSiderealRashi0Based(startNmJdTt, ayanamsa);
    final rEnd = _sunSiderealRashi0Based(endNmJdTt, ayanamsa);
    final sankramanaCount = (rEnd - rStart + 12) % 12;

    // Check borderline sensitivity: does either New Moon sit within 10 minutes
    // of a 30° Solar Sankramana boundary?
    final startNear = _sunSiderealRashi0Based(startNmJdTt - _borderlineMarginDays, ayanamsa) !=
        _sunSiderealRashi0Based(startNmJdTt + _borderlineMarginDays, ayanamsa);
    final endNear = _sunSiderealRashi0Based(endNmJdTt - _borderlineMarginDays, ayanamsa) !=
        _sunSiderealRashi0Based(endNmJdTt + _borderlineMarginDays, ayanamsa);

    final primaryIdx = ((rStart + 1) % 12) + 1; // 1..12 (1=Chaitra..12=Phalguna)
    final primary = TeluguMasterData.teluguMonths[primaryIdx - 1];

    if (sankramanaCount == 2) {
      final secondaryIdx = ((rStart + 2) % 12) + 1;
      final secondary = TeluguMasterData.teluguMonths[secondaryIdx - 1];
      return AmantaLunationInfo(
        startNewMoonJdTt: startNmJdTt,
        endNewMoonJdTt: endNmJdTt,
        monthIndex: primaryIdx,
        monthTe: primary.$1,
        monthEn: primary.$2,
        secondaryMonthIndex: secondaryIdx,
        secondaryMonthTe: secondary.$1,
        secondaryMonthEn: secondary.$2,
        isAdhikaMasam: false,
        isKshayaMasam: true,
        isBorderline: startNear || endNear,
      );
    }

    return AmantaLunationInfo(
      startNewMoonJdTt: startNmJdTt,
      endNewMoonJdTt: endNmJdTt,
      monthIndex: primaryIdx,
      monthTe: primary.$1,
      monthEn: primary.$2,
      isAdhikaMasam: sankramanaCount == 0,
      isKshayaMasam: false,
      isBorderline: startNear || endNear,
    );
  }

  double _elongationDeg(double jdTt) {
    final s = _engine.computeState(CelestialBody.sun, jdTt, computeSpeed: false);
    final m = _engine.computeState(CelestialBody.moon, jdTt, computeSpeed: false);
    return AstroMath.norm360(m.eclipticLongitudeDeg - s.eclipticLongitudeDeg);
  }

  int _sunSiderealRashi0Based(double jdTt, AyanamsaSpec ayanamsa) {
    final s = _engine.computeState(CelestialBody.sun, jdTt, computeSpeed: false);
    final sid = ayanamsa.toSiderealLongitude(
      s.eclipticLongitudeDeg,
      jdTt,
      deltaPsiArcsec: s.deltaPsiArcsec,
    );
    return (sid / 30.0).floor() % 12;
  }
}
