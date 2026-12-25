import 'ephemeris_engine.dart';

/// Whether sidereal longitude subtracts the mean (nutation-free) or true
/// (mean + Δψ) ayanamsa from true tropical apparent longitude.
enum AyanamsaNutationMode {
  /// λ_sidereal = λ_true − ayanamsa_mean (carries Δψ oscillation on sidereal λ).
  mean,

  /// λ_sidereal = λ_true − (ayanamsa_mean + Δψ) (nutation cancels; matches Swiss Ephemeris SEFLG_SIDEREAL).
  trueAyanamsa,
}

/// Versioned, self-documenting Ayanamsa specification.
///
/// 1 arcsecond of ayanamsa difference shifts Solar Sankramana by ~24.4 seconds.
/// Every Panchangam calculation result stores [id] for full provenance.
class AyanamsaSpec {
  const AyanamsaSpec({
    required this.id,
    required this.displayNameEn,
    required this.displayNameTe,
    required this.epochJdTt,
    required this.valueAtEpochArcsec,
    required this.nutationMode,
    required this.sourceCitation,
  });

  final String id;
  final String displayNameEn;
  final String displayNameTe;

  /// Reference epoch in JD TT (typically J2000.0 = 2451545.0).
  final double epochJdTt;

  /// Mean ayanamsa value at [epochJdTt] in arcseconds.
  final double valueAtEpochArcsec;

  final AyanamsaNutationMode nutationMode;
  final String sourceCitation;

  /// Computes ayanamsa angle in degrees at [jdTt] using IAU 2006 general
  /// precession in longitude p_A(T) (Capitaine et al. 2003 / IERS 2010),
  /// optionally adding nutation in longitude [deltaPsiArcsec] for true mode.
  double computeDegrees(double jdTt, {required double deltaPsiArcsec}) {
    final t = (jdTt - epochJdTt) / 36525.0;
    // IAU 2006 general precession in longitude p_A(T) in arcseconds:
    final pArcsec = 5028.796195 * t +
        1.1054348 * t * t +
        0.00007964 * t * t * t -
        0.000023857 * t * t * t * t -
        0.0000000383 * t * t * t * t * t;
    final meanArcsec = valueAtEpochArcsec + pArcsec;
    final totalArcsec = nutationMode == AyanamsaNutationMode.trueAyanamsa
        ? meanArcsec + deltaPsiArcsec
        : meanArcsec;
    return totalArcsec / 3600.0;
  }

  /// Converts apparent tropical longitude to sidereal longitude [0, 360).
  double toSiderealLongitude(
    double tropicalLonDeg,
    double jdTt, {
    required double deltaPsiArcsec,
  }) {
    final ayan = computeDegrees(jdTt, deltaPsiArcsec: deltaPsiArcsec);
    return AstroMath.norm360(tropicalLonDeg - ayan);
  }

  // ---- Standard Versioned Ayanamsa Specifications ----

  /// Lahiri / Chitrapaksha (True Ayanamsa — nutation-cancelled sidereal frame,
  /// matches Rashtriya Panchang / Swiss Ephemeris SE_SIDM_LAHIRI).
  static const lahiriTrue = AyanamsaSpec(
    id: 'LAHIRI_TRUE@1',
    displayNameEn: 'Lahiri / Chitrapaksha (True)',
    displayNameTe: 'లహిరి / చిత్రాపక్ష (ట్రూ)',
    epochJdTt: AstroMath.jdJ2000,
    valueAtEpochArcsec: 85885.5324, // 23° 51' 25.5324" at J2000.0
    nutationMode: AyanamsaNutationMode.trueAyanamsa,
    sourceCitation: 'Indian Astronomical Ephemeris / Rashtriya Panchang (J2000.0 anchor + IAU 2006 p_A + Δψ)',
  );

  /// Lahiri / Chitrapaksha (Mean Ayanamsa).
  static const lahiriMean = AyanamsaSpec(
    id: 'LAHIRI_MEAN@1',
    displayNameEn: 'Lahiri / Chitrapaksha (Mean)',
    displayNameTe: 'లహిరి / చిత్రాపక్ష (మీన్)',
    epochJdTt: AstroMath.jdJ2000,
    valueAtEpochArcsec: 85885.5324,
    nutationMode: AyanamsaNutationMode.mean,
    sourceCitation: 'Indian Astronomical Ephemeris / Rashtriya Panchang (J2000.0 anchor + IAU 2006 p_A, mean)',
  );

  /// Lahiri ICRC (Calendar Reform Committee 1955 anchor).
  static const lahiriIcrc = AyanamsaSpec(
    id: 'LAHIRI_ICRC@1',
    displayNameEn: 'Lahiri ICRC',
    displayNameTe: 'లహిరి (ICRC)',
    epochJdTt: AstroMath.jdJ2000,
    valueAtEpochArcsec: 85884.876, // 23.856910° at J2000.0
    nutationMode: AyanamsaNutationMode.trueAyanamsa,
    sourceCitation: 'Report of the Calendar Reform Committee (1955) ICRC epoch anchor',
  );

  /// True Chitrapaksha (Spica / Chitra fixed at 180°00'00").
  static const trueCitra = AyanamsaSpec(
    id: 'TRUE_CITRA@1',
    displayNameEn: 'True Chitrapaksha (Spica 180°)',
    displayNameTe: 'ట్రూ చిత్రాపక్ష',
    epochJdTt: AstroMath.jdJ2000,
    valueAtEpochArcsec: 85828.889, // 23.841358° at J2000.0
    nutationMode: AyanamsaNutationMode.trueAyanamsa,
    sourceCitation: 'Spica (α Virginis) fixed at 180° sidereal longitude (J2000.0 anchor)',
  );

  /// Krishnamurti (KP) Ayanamsa.
  static const krishnamurti = AyanamsaSpec(
    id: 'KP@1',
    displayNameEn: 'Krishnamurti (KP)',
    displayNameTe: 'కృష్ణమూర్తి (KP)',
    epochJdTt: AstroMath.jdJ2000,
    valueAtEpochArcsec: 85591.195, // 23.775332° at J2000.0
    nutationMode: AyanamsaNutationMode.trueAyanamsa,
    sourceCitation: 'K.S. Krishnamurti standard epoch anchor (J2000.0)',
  );

  /// B.V. Raman Ayanamsa.
  static const raman = AyanamsaSpec(
    id: 'RAMAN@1',
    displayNameEn: 'B.V. Raman',
    displayNameTe: 'బి.వి. రామన్',
    epochJdTt: AstroMath.jdJ2000,
    valueAtEpochArcsec: 80684.334, // 22.412315° at J2000.0
    nutationMode: AyanamsaNutationMode.trueAyanamsa,
    sourceCitation: 'B.V. Raman standard epoch anchor (J2000.0)',
  );

  /// Surya Siddhanta mean epoch anchor.
  static const suryaSiddhanta = AyanamsaSpec(
    id: 'SURYA_SIDDHANTA@1',
    displayNameEn: 'Surya Siddhanta',
    displayNameTe: 'సూర్య సిద్ధాంతం',
    epochJdTt: AstroMath.jdJ2000,
    valueAtEpochArcsec: 86576.0, // ~24.0489° at J2000.0
    nutationMode: AyanamsaNutationMode.mean,
    sourceCitation: 'Surya Siddhanta traditional epoch anchor (499 CE vernal equinox)',
  );

  static const List<AyanamsaSpec> all = [
    lahiriTrue,
    lahiriMean,
    lahiriIcrc,
    trueCitra,
    krishnamurti,
    raman,
    suryaSiddhanta,
  ];

  static AyanamsaSpec byId(String id) =>
      all.firstWhere((spec) => spec.id == id, orElse: () => lahiriTrue);
}
