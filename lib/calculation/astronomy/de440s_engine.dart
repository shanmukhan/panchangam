import 'dart:math' as math;
import 'dart:typed_data';

import 'ephemeris_engine.dart';
import 'iau_models.dart';
import 'spk_reader.dart';

/// Pure-Dart observatory-grade [EphemerisEngine] over unmodified NASA JPL DE440s.
///
/// Pipeline (zero global state; safe to instantiate in any Dart Isolate):
/// 1. TT → TDB (`TDB − TT` periodic series)
/// 2. SPK Type-2 Chebyshev states (km, km/s) in BCRS/ICRS: Sun(10), EMB(3), Earth(399), Moon(301)
/// 3. BCRS light-time iteration (retarded emission time)
/// 4. Special-relativistic annual aberration (Klioner 2003 / USNO Circ. 179)
/// 5. Solar gravitational light deflection (for Moon)
/// 6. IAU 2006 Fukushima–Williams precession (including ICRS frame bias B)
/// 7. IAU 2000B 77-term nutation → True Ecliptic of Date AND True Equator of Date
/// 8. IAU 2006 ERA / GAST
class DE440sSpkEngine implements EphemerisEngine {
  DE440sSpkEngine._(this._reader, this.kernelInfo);

  static const String engineIdConst = 'DE440S_DART';
  static const String engineVersionConst = '1.0.0+iau2006-2000b';
  static const String expectedDe440sSha256 =
      'c1c7feeab882263fc493a9d5a5b2ddd71b54826cdf65d8d17a76126b260a49f2';

  static const double _cKmPerSec = 299792.458; // exact IAU speed of light
  static const double _gmSunKm3Sec2 = 1.3271244004193938e11; // DE440 solar GM
  static const double _twoGmOverC2Km = 2.0 * _gmSunKm3Sec2 / (_cKmPerSec * _cKmPerSec);

  final SpkReader _reader;

  @override
  final EphemerisKernelInfo kernelInfo;

  /// Opens a local DE440s `.bsp` file via random-access [SpkReader].
  static DE440sSpkEngine openSync(
    String bspFilePath, {
    String kernelSha256 = expectedDe440sSha256,
  }) =>
      _fromReader(SpkReader.openSync(bspFilePath), kernelSha256: kernelSha256);

  /// Opens an in-memory DE440s `.bsp` byte buffer (Flutter Web / in-memory tests).
  static DE440sSpkEngine openFromBytes(
    Uint8List bspBytes, {
    String kernelSha256 = expectedDe440sSha256,
  }) =>
      _fromReader(SpkReader.fromBytes(bspBytes), kernelSha256: kernelSha256);

  static DE440sSpkEngine _fromReader(
    SpkReader reader, {
    required String kernelSha256,
  }) {
    // Keep a small 2-day safety margin inside SPK boundaries for light-time & speed diffs.
    final minJd = AstroMath.jdJ2000 + (reader.minTdbSeconds / AstroMath.secondsPerDay) + 0.05;
    final maxJd = AstroMath.jdJ2000 + (reader.maxTdbSeconds / AstroMath.secondsPerDay) - 0.05;

    final info = EphemerisKernelInfo(
      engineId: engineIdConst,
      engineVersion: '$engineVersionConst+${kernelSha256.substring(0, 12)}',
      kernelName: 'de440s.bsp',
      kernelSha256: kernelSha256,
      minJdTt: minJd,
      maxJdTt: maxJd,
    );
    return DE440sSpkEngine._(reader, info);
  }

  void _checkRange(double jdTt) {
    if (jdTt < kernelInfo.minJdTt || jdTt > kernelInfo.maxJdTt) {
      throw EphemerisOutOfRangeException(
        requestedJdTt: jdTt,
        minJdTt: kernelInfo.minJdTt,
        maxJdTt: kernelInfo.maxJdTt,
      );
    }
  }

  /// Evaluates geocentric apparent vector in ICRS (after light-time, deflection,
  /// and relativistic annual aberration) + geometric light-time distance (km).
  (double, double, double, double) _apparentGeocentricIcrs(
    CelestialBody body,
    double jdTt,
  ) {
    final tdbSec = (jdTt - AstroMath.jdJ2000) * AstroMath.secondsPerDay +
        IauModels.tdbMinusTtSeconds(jdTt);

    // Observer (Earth center) barycentric state at reception time t_obs.
    final emb = _reader.evalState(3, 0, tdbSec);
    final earthWrtEmb = _reader.evalState(399, 3, tdbSec);
    final earthB = emb + earthWrtEmb;

    // Retarded light-time iteration in BCRS.
    var ltSec = body == CelestialBody.sun ? 499.0 : 1.28;
    var dx = 0.0;
    var dy = 0.0;
    var dz = 0.0;
    var distKm = 1.0;

    CartesianState targetB;
    for (var iter = 0; iter < 3; iter++) {
      final tEmit = tdbSec - ltSec;
      if (body == CelestialBody.sun) {
        targetB = _reader.evalState(10, 0, tEmit);
      } else {
        final embEmit = _reader.evalState(3, 0, tEmit);
        final moonWrtEmb = _reader.evalState(301, 3, tEmit);
        targetB = embEmit + moonWrtEmb;
      }
      dx = targetB.x - earthB.x;
      dy = targetB.y - earthB.y;
      dz = targetB.z - earthB.z;
      distKm = math.sqrt(dx * dx + dy * dy + dz * dz);
      ltSec = distKm / _cKmPerSec;
    }

    // Unit astrometric direction u (Earth -> Target at emission).
    var ux = dx / distKm;
    var uy = dy / distKm;
    var uz = dz / distKm;

    // Solar gravitational light deflection for the Moon (negligible for Sun itself).
    if (body == CelestialBody.moon) {
      final sunAtObs = _reader.evalState(10, 0, tdbSec);
      // Vector from Sun to Earth (e) and Sun to Moon (q):
      final ex = earthB.x - sunAtObs.x;
      final ey = earthB.y - sunAtObs.y;
      final ez = earthB.z - sunAtObs.z;
      final eDist = math.sqrt(ex * ex + ey * ey + ez * ez);
      final exh = ex / eDist;
      final eyh = ey / eDist;
      final ezh = ez / eDist;

      final qx = (earthB.x + dx) - sunAtObs.x;
      final qy = (earthB.y + dy) - sunAtObs.y;
      final qz = (earthB.z + dz) - sunAtObs.z;
      final qDist = math.sqrt(qx * qx + qy * qy + qz * qz);
      final qxh = qx / qDist;
      final qyh = qy / qDist;
      final qzh = qz / qDist;

      final uDotQ = ux * qxh + uy * qyh + uz * qzh;
      final uDotE = ux * exh + uy * eyh + uz * ezh;
      final qDotE = qxh * exh + qyh * eyh + qzh * ezh;
      final denom = 1.0 + qDotE;
      if (denom > 1e-6) {
        final factor = _twoGmOverC2Km / (eDist * denom);
        ux += factor * (uDotQ * exh - uDotE * qxh);
        uy += factor * (uDotQ * eyh - uDotE * qyh);
        uz += factor * (uDotQ * ezh - uDotE * qzh);
        final norm = math.sqrt(ux * ux + uy * uy + uz * uz);
        ux /= norm;
        uy /= norm;
        uz /= norm;
      }
    }

    // Special-relativistic annual aberration (Klioner 2003 / USNO Circ. 179).
    final bx = earthB.vx / _cKmPerSec;
    final by = earthB.vy / _cKmPerSec;
    final bz = earthB.vz / _cKmPerSec;
    final beta2 = bx * bx + by * by + bz * bz;
    final invGamma = math.sqrt(1.0 - beta2);
    final bDotU = bx * ux + by * uy + bz * uz;
    final k = bDotU / (1.0 + invGamma);
    final invDenom = 1.0 / (1.0 + bDotU);

    final ax = (invGamma * ux + bx + k * bx) * invDenom;
    final ay = (invGamma * uy + by + k * by) * invDenom;
    final az = (invGamma * uz + bz + k * bz) * invDenom;

    return (ax * distKm, ay * distKm, az * distKm, distKm);
  }

  /// Fast ecliptic longitude only (used for central-difference speed computation).
  double _eclipticLongitudeDegOnly(CelestialBody body, double jdTt) {
    final (x, y, z, _) = _apparentGeocentricIcrs(body, jdTt);
    final (gamb, phib, psib, _) = IauModels.fukushimaWilliams06(jdTt);
    final (dpsi, _) = IauModels.nutationIau2000B(jdTt);

    // True ecliptic & equinox of date: R_z(-(psib + dpsi)) * R_x(phib) * R_z(gamb)
    final (x1, y1, z1) = IauModels.rotZ(x, y, z, gamb);
    final (x2, y2, z2) = IauModels.rotX(x1, y1, z1, phib);
    final (xe, ye, _) = IauModels.rotZ(x2, y2, z2, -(psib + dpsi));
    return AstroMath.norm360(math.atan2(ye, xe) * AstroMath.radToDeg);
  }

  @override
  GeocentricBodyState computeState(
    CelestialBody body,
    double jdTt, {
    bool computeSpeed = true,
  }) {
    _checkRange(jdTt);

    final (deltaT, deltaTUnc) = IauModels.deltaTAndUncertainty(jdTt);
    final jdUt1 = jdTt - deltaT / AstroMath.secondsPerDay;

    final (x, y, z, distKm) = _apparentGeocentricIcrs(body, jdTt);
    final (gamb, phib, psib, epsa) = IauModels.fukushimaWilliams06(jdTt);
    final (dpsi, deps) = IauModels.nutationIau2000B(jdTt);
    final epsTrue = epsa + deps;

    // 1. ICRS -> True Ecliptic & Equinox of Date:
    //    M_ecl = R_z(-(psib + dpsi)) * R_x(phib) * R_z(gamb)
    final (x1, y1, z1) = IauModels.rotZ(x, y, z, gamb);
    final (x2, y2, z2) = IauModels.rotX(x1, y1, z1, phib);
    final (xe, ye, ze) = IauModels.rotZ(x2, y2, z2, -(psib + dpsi));

    final eclLonDeg = AstroMath.norm360(math.atan2(ye, xe) * AstroMath.radToDeg);
    final eclLatDeg =
        math.asin((ze / distKm).clamp(-1.0, 1.0)) * AstroMath.radToDeg;

    // 2. True Ecliptic -> True Equator & Equinox of Date: R_x(-epsTrue)
    final (xq, yq, zq) = IauModels.rotX(xe, ye, ze, -epsTrue);
    final raDeg = AstroMath.norm360(math.atan2(yq, xq) * AstroMath.radToDeg);
    final decDeg =
        math.asin((zq / distKm).clamp(-1.0, 1.0)) * AstroMath.radToDeg;

    // 3. Greenwich Apparent Sidereal Time (GAST):
    final gastDeg = IauModels.gastDegrees(
      jdUt1: jdUt1,
      jdTt: jdTt,
      epsaRad: epsa,
      deltaPsiRad: dpsi,
    );

    // 4. Instantaneous apparent ecliptic longitude rate (deg/day):
    var speedDegPerDay = 0.0;
    if (computeSpeed) {
      const h = 1e-4; // 8.64 seconds
      final lonPlus = _eclipticLongitudeDegOnly(body, jdTt + h);
      final lonMinus = _eclipticLongitudeDegOnly(body, jdTt - h);
      speedDegPerDay = AstroMath.wrapSigned180(lonPlus - lonMinus) / (2.0 * h);
    }

    return GeocentricBodyState(
      body: body,
      jdTt: jdTt,
      jdUt1: jdUt1,
      deltaTSeconds: deltaT,
      deltaTUncertaintySeconds: deltaTUnc,
      eclipticLongitudeDeg: eclLonDeg,
      eclipticLatitudeDeg: eclLatDeg,
      distanceKm: distKm,
      longitudeSpeedDegPerDay: speedDegPerDay,
      rightAscensionDeg: raDeg,
      declinationDeg: decDeg,
      trueEqXKm: xq,
      trueEqYKm: yq,
      trueEqZKm: zq,
      trueObliquityDeg: epsTrue * AstroMath.radToDeg,
      gastDeg: gastDeg,
      deltaPsiArcsec: dpsi * AstroMath.radToArcsec,
      deltaEpsArcsec: deps * AstroMath.radToArcsec,
    );
  }

  @override
  double ut1ToTt(double jdUt1) {
    // Two-step fixed-point iteration solves jdTt = jdUt1 + ΔT(jdTt)/86400 to < 1 µs.
    var jdTt = jdUt1 + IauModels.deltaTAndUncertainty(jdUt1).$1 / AstroMath.secondsPerDay;
    jdTt = jdUt1 + IauModels.deltaTAndUncertainty(jdTt).$1 / AstroMath.secondsPerDay;
    return jdTt;
  }

  @override
  double ttToUt1(double jdTt) {
    final (deltaT, _) = IauModels.deltaTAndUncertainty(jdTt);
    return jdTt - deltaT / AstroMath.secondsPerDay;
  }

  @override
  double utcDateTimeToJdUt1(DateTime utc) => AstroMath.dateTimeToJd(utc);

  @override
  DateTime jdUt1ToUtcDateTime(double jdUt1) => AstroMath.jdToDateTimeUtc(jdUt1);

  @override
  void close() => _reader.close();
}
