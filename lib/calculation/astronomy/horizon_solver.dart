import 'dart:math' as math;

import 'ephemeris_engine.dart';
import 'root_finder.dart';

/// Named solar sunrise/sunset horizon definitions.
enum SunriseConvention {
  /// Standard upper limb with refraction (−0°50′ = −0.8333333°).
  upperLimbStd('UPPER_LIMB_STD', -50.0 / 60.0),

  /// IMD Rashtriya Panchang upper limb (−31′ refraction − 16′ semidiameter = −0°47′).
  imdRashtriya47('IMD_47', -47.0 / 60.0),

  /// Apparent center of solar disc with standard refraction (−0°34′ = −0.5666667°).
  centreRefracted('CENTRE_REFRACTED', -34.0 / 60.0),

  /// Geometric (unrefracted) center of solar disc (0°00′; traditional Siddhantic).
  centreGeometric('CENTRE_GEOMETRIC', 0.0);

  const SunriseConvention(this.id, this.horizonAltitudeDeg);

  final String id;
  final double horizonAltitudeDeg;

  static SunriseConvention byId(String id) =>
      values.firstWhere((e) => e.id == id, orElse: () => upperLimbStd);
}

/// Explicit outcome classification for rise/set horizon queries.
enum HorizonEventStatus {
  /// Normal crossing found within the civil day window.
  normal,

  /// No crossing occurs on this civil day (typical for lunar retardation ~50 min/day).
  noneOnCivilDay,

  /// Body stays continuously above the horizon all day (high-latitude polar day).
  polarContinuousDay,

  /// Body stays continuously below the horizon all day (high-latitude polar night).
  polarContinuousNight,
}

/// Result of a single rise or set calculation.
class HorizonEvent {
  const HorizonEvent({
    required this.status,
    this.jdUt1,
    this.utcDateTime,
  });

  final HorizonEventStatus status;
  final double? jdUt1;
  final DateTime? utcDateTime;

  bool get hasEvent => status == HorizonEventStatus.normal && jdUt1 != null;
}

/// Pair of rise and set events for a civil day.
class DailyHorizonEvents {
  const DailyHorizonEvents({
    required this.rise,
    required this.set,
  });

  final HorizonEvent rise;
  final HorizonEvent set;
}

/// Pure-Dart topocentric horizon crossing solver using WGS-84 ellipsoid
/// geometry, exact lunar horizontal parallax, and dynamic lunar semidiameter.
class HorizonSolver {
  const HorizonSolver(this._engine);

  final EphemerisEngine _engine;

  // WGS-84 ellipsoid constants.
  static const double _wgs84A = 6378.137; // equatorial radius (km)
  static const double _wgs84F = 1.0 / 298.257223563;
  static const double _wgs84E2 = _wgs84F * (2.0 - _wgs84F);

  // Mean physical radius of the Moon (km) for dynamic angular semidiameter.
  static const double _moonRadiusKm = 1737.4;

  // Standard atmospheric refraction at horizon (34 arcminutes in radians).
  static const double _stdRefractionRad = (34.0 / 60.0) * AstroMath.degToRad;

  /// Computes Sun rise and set inside civil window `[windowStartJdUt1, windowEndJdUt1)`.
  ///
  /// [elevationM] defaults to `0.0` (level plateau/almanac horizon); geometric
  /// horizon dip is applied ONLY when [applyElevationDip] is explicitly `true`.
  DailyHorizonEvents computeSunRiseSet({
    required double windowStartJdUt1,
    required double windowEndJdUt1,
    required double latitudeDeg,
    required double longitudeDeg,
    SunriseConvention convention = SunriseConvention.upperLimbStd,
    double elevationM = 0.0,
    bool applyElevationDip = false,
  }) {
    var targetAltDeg = convention.horizonAltitudeDeg;
    if (applyElevationDip && elevationM > 0.0) {
      // Standard geometric horizon dip: Δh ≈ -1.76' * sqrt(elevation_m)
      targetAltDeg -= (1.76 / 60.0) * math.sqrt(elevationM);
    }
    final targetAltRad = targetAltDeg * AstroMath.degToRad;

    double altitudeResidual(double jdUt1) {
      final (altRad, _) = _topocentricAltitudeRad(
        body: CelestialBody.sun,
        jdUt1: jdUt1,
        latitudeDeg: latitudeDeg,
        longitudeDeg: longitudeDeg,
        elevationM: applyElevationDip ? elevationM : 0.0,
      );
      return altRad - targetAltRad;
    }

    return _solveRiseSetWindow(
      residualFn: altitudeResidual,
      windowStartJdUt1: windowStartJdUt1,
      windowEndJdUt1: windowEndJdUt1,
      stepDays: 1.0 / 48.0, // 30-minute scan step
    );
  }

  /// Computes Moon rise and set inside `[windowStartJdUt1, windowEndJdUt1)`
  /// using exact WGS-84 topocentric parallax, dynamic lunar angular radius
  /// `asin(R_moon / d_topo)`, and standard 34′ horizon refraction (matching
  /// Skyfield `almanac.find_risings` / USNO almanac conventions).
  DailyHorizonEvents computeMoonRiseSet({
    required double windowStartJdUt1,
    required double windowEndJdUt1,
    required double latitudeDeg,
    required double longitudeDeg,
    double elevationM = 0.0,
    bool applyElevationDip = false,
  }) {
    final dipRad = (applyElevationDip && elevationM > 0.0)
        ? ((1.76 / 60.0) * math.sqrt(elevationM)) * AstroMath.degToRad
        : 0.0;

    double altitudeResidual(double jdUt1) {
      final (altRad, topoDistKm) = _topocentricAltitudeRad(
        body: CelestialBody.moon,
        jdUt1: jdUt1,
        latitudeDeg: latitudeDeg,
        longitudeDeg: longitudeDeg,
        elevationM: applyElevationDip ? elevationM : 0.0,
      );
      final semiDiamRad = math.asin((_moonRadiusKm / topoDistKm).clamp(-1.0, 1.0));
      final targetRad = -(_stdRefractionRad + semiDiamRad + dipRad);
      return altRad - targetRad;
    }

    return _solveRiseSetWindow(
      residualFn: altitudeResidual,
      windowStartJdUt1: windowStartJdUt1,
      windowEndJdUt1: windowEndJdUt1,
      stepDays: 1.0 / 48.0, // 30-minute scan step
    );
  }

  /// Returns `(topocentricAltitudeRad, topocentricDistanceKm)` in the local
  /// geodetic zenith frame at [jdUt1].
  (double, double) _topocentricAltitudeRad({
    required CelestialBody body,
    required double jdUt1,
    required double latitudeDeg,
    required double longitudeDeg,
    required double elevationM,
  }) {
    final jdTt = _engine.ut1ToTt(jdUt1);
    final state = _engine.computeState(body, jdTt, computeSpeed: false);

    final phi = latitudeDeg * AstroMath.degToRad;
    final sinPhi = math.sin(phi);
    final cosPhi = math.cos(phi);

    // WGS-84 observer geocentric cylindrical coordinates (km) in true equator of date.
    final hKm = elevationM / 1000.0;
    final nPrime = _wgs84A / math.sqrt(1.0 - _wgs84E2 * sinPhi * sinPhi);
    final rhoCosPhiPrime = (nPrime + hKm) * cosPhi;
    final rhoSinPhiPrime = (nPrime * (1.0 - _wgs84E2) + hKm) * sinPhi;

    // Local apparent sidereal time θ = GAST + East longitude.
    final lstRad = AstroMath.norm360(state.gastDeg + longitudeDeg) * AstroMath.degToRad;
    final cosLst = math.cos(lstRad);
    final sinLst = math.sin(lstRad);

    final obsX = rhoCosPhiPrime * cosLst;
    final obsY = rhoCosPhiPrime * sinLst;
    final obsZ = rhoSinPhiPrime;

    // Topocentric position vector in true equator of date (km).
    final dx = state.trueEqXKm - obsX;
    final dy = state.trueEqYKm - obsY;
    final dz = state.trueEqZKm - obsZ;
    final dist = math.sqrt(dx * dx + dy * dy + dz * dz);

    // Local geodetic zenith unit vector in true equator of date.
    final zx = cosPhi * cosLst;
    final zy = cosPhi * sinLst;
    final zz = sinPhi;

    final sinAlt = ((dx * zx + dy * zy + dz * zz) / dist).clamp(-1.0, 1.0);
    return (math.asin(sinAlt), dist);
  }

  DailyHorizonEvents _solveRiseSetWindow({
    required double Function(double jdUt1) residualFn,
    required double windowStartJdUt1,
    required double windowEndJdUt1,
    required double stepDays,
  }) {
    double? riseJd;
    double? setJd;
    var allAbove = true;
    var allBelow = true;

    var t0 = windowStartJdUt1;
    var f0 = residualFn(t0);
    if (f0 < 0.0) allAbove = false;
    if (f0 > 0.0) allBelow = false;

    while (t0 < windowEndJdUt1) {
      final t1 = (t0 + stepDays) < windowEndJdUt1 ? (t0 + stepDays) : windowEndJdUt1;
      final f1 = residualFn(t1);
      if (f1 < 0.0) allAbove = false;
      if (f1 > 0.0) allBelow = false;

      if (riseJd == null && f0 <= 0.0 && f1 > 0.0) {
        riseJd = CircularRootFinder.refineBracket(
          fn: residualFn,
          a: t0,
          b: t1,
          fa: f0,
          fb: f1,
          toleranceDays: 1e-7, // ~8.6 ms
        );
      } else if (setJd == null && f0 >= 0.0 && f1 < 0.0) {
        setJd = CircularRootFinder.refineBracket(
          fn: residualFn,
          a: t0,
          b: t1,
          fa: f0,
          fb: f1,
          toleranceDays: 1e-7,
        );
      }

      t0 = t1;
      f0 = f1;
    }

    HorizonEvent buildEvent(double? jd) {
      if (jd != null) {
        return HorizonEvent(
          status: HorizonEventStatus.normal,
          jdUt1: jd,
          utcDateTime: _engine.jdUt1ToUtcDateTime(jd),
        );
      }
      if (allAbove) {
        return const HorizonEvent(status: HorizonEventStatus.polarContinuousDay);
      }
      if (allBelow) {
        return const HorizonEvent(status: HorizonEventStatus.polarContinuousNight);
      }
      return const HorizonEvent(status: HorizonEventStatus.noneOnCivilDay);
    }

    return DailyHorizonEvents(
      rise: buildEvent(riseJd),
      set: buildEvent(setJd),
    );
  }
}
