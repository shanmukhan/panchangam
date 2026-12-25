import 'dart:math' as math;

/// Supported celestial bodies for Panchangam computations.
enum CelestialBody {
  sun,
  moon,
}

/// Thrown when a requested Julian Date lies outside the loaded ephemeris kernel range.
class EphemerisOutOfRangeException implements Exception {
  const EphemerisOutOfRangeException({
    required this.requestedJdTt,
    required this.minJdTt,
    required this.maxJdTt,
  });

  final double requestedJdTt;
  final double minJdTt;
  final double maxJdTt;

  @override
  String toString() =>
      'EphemerisOutOfRangeException: JD TT $requestedJdTt is outside '
      'supported DE440s range [$minJdTt, $maxJdTt] (1849-12-26 .. 2150-01-22).';
}

/// Metadata & coverage bounds of an active ephemeris kernel.
class EphemerisKernelInfo {
  const EphemerisKernelInfo({
    required this.engineId,
    required this.engineVersion,
    required this.kernelName,
    required this.kernelSha256,
    required this.minJdTt,
    required this.maxJdTt,
  });

  final String engineId;
  final String engineVersion;
  final String kernelName;
  final String kernelSha256;
  final double minJdTt;
  final double maxJdTt;
}

/// Apparent geocentric state of a celestial body in both true ecliptic of date
/// and true equator of date frames, plus Earth rotation & time-scale provenance.
class GeocentricBodyState {
  const GeocentricBodyState({
    required this.body,
    required this.jdTt,
    required this.jdUt1,
    required this.deltaTSeconds,
    required this.deltaTUncertaintySeconds,
    required this.eclipticLongitudeDeg,
    required this.eclipticLatitudeDeg,
    required this.distanceKm,
    required this.longitudeSpeedDegPerDay,
    required this.rightAscensionDeg,
    required this.declinationDeg,
    required this.trueEqXKm,
    required this.trueEqYKm,
    required this.trueEqZKm,
    required this.trueObliquityDeg,
    required this.gastDeg,
    required this.deltaPsiArcsec,
    required this.deltaEpsArcsec,
  });

  final CelestialBody body;
  final double jdTt;
  final double jdUt1;
  final double deltaTSeconds;
  final double deltaTUncertaintySeconds;

  /// Apparent geocentric longitude in true ecliptic & equinox of date [0, 360).
  final double eclipticLongitudeDeg;

  /// Apparent geocentric latitude in true ecliptic of date [-90, +90].
  final double eclipticLatitudeDeg;

  /// Apparent light-time-corrected geocentric distance in km.
  final double distanceKm;

  /// Instantaneous apparent ecliptic longitude rate in deg/day.
  final double longitudeSpeedDegPerDay;

  /// Apparent right ascension in true equator & equinox of date [0, 360).
  final double rightAscensionDeg;

  /// Apparent declination in true equator of date [-90, +90].
  final double declinationDeg;

  /// Geocentric apparent position vector in true equator & equinox of date (km).
  final double trueEqXKm;
  final double trueEqYKm;
  final double trueEqZKm;

  /// True obliquity of the ecliptic ε = ε_A + Δε (degrees).
  final double trueObliquityDeg;

  /// Greenwich Apparent Sidereal Time (degrees in [0, 360)).
  final double gastDeg;

  /// Nutation in longitude Δψ (arcseconds).
  final double deltaPsiArcsec;

  /// Nutation in obliquity Δε (arcseconds).
  final double deltaEpsArcsec;
}

/// Narrow pure-Dart contract for geocentric ephemeris & Earth rotation evaluation.
///
/// All Panchangam logic, Ayanamsa conversion, horizon solving, and root finding
/// live strictly above this interface so alternative kernels or test doubles are
/// clean drop-ins with zero global state.
abstract interface class EphemerisEngine {
  EphemerisKernelInfo get kernelInfo;

  /// Evaluates apparent geocentric state at Terrestrial Time [jdTt].
  /// Throws [EphemerisOutOfRangeException] outside [kernelInfo]'s bounds.
  GeocentricBodyState computeState(
    CelestialBody body,
    double jdTt, {
    bool computeSpeed = true,
  });

  /// Converts a UT1 Julian Date to TT Julian Date using the engine's ΔT model.
  double ut1ToTt(double jdUt1);

  /// Converts a TT Julian Date to UT1 Julian Date.
  double ttToUt1(double jdTt);

  /// Converts a UTC [DateTime] to UT1 Julian Date (with UTC ≈ UT1 to < 0.9 s).
  double utcDateTimeToJdUt1(DateTime utc);

  /// Converts a UT1 Julian Date to UTC [DateTime] (millisecond precision).
  DateTime jdUt1ToUtcDateTime(double jdUt1);

  /// Releases underlying file handles.
  void close();
}

/// Angle & Julian Day utilities shared across astronomy modules.
class AstroMath {
  const AstroMath._();

  static const double degToRad = math.pi / 180.0;
  static const double radToDeg = 180.0 / math.pi;
  static const double arcsecToRad = math.pi / (180.0 * 3600.0);
  static const double radToArcsec = (180.0 * 3600.0) / math.pi;
  static const double jdUnixEpoch = 2440587.5; // 1970-01-01T00:00:00Z
  static const double jdJ2000 = 2451545.0; // 2000-01-01T12:00:00 TT
  static const double secondsPerDay = 86400.0;

  /// Normalizes an angle in degrees strictly to [0, 360).
  static double norm360(double deg) {
    final r = deg % 360.0;
    final pos = r < 0.0 ? r + 360.0 : r;
    return pos >= 360.0 ? 0.0 : pos;
  }

  /// Normalizes a signed angular difference to [-180, +180).
  static double wrapSigned180(double deg) {
    final r = (deg + 180.0) % 360.0;
    return (r < 0.0 ? r + 360.0 : r) - 180.0;
  }

  /// Converts UTC [DateTime] to Julian Date.
  static double dateTimeToJd(DateTime dt) {
    final utc = dt.toUtc();
    return jdUnixEpoch + utc.millisecondsSinceEpoch / (secondsPerDay * 1000.0);
  }

  /// Converts Julian Date to UTC [DateTime] rounded to nearest millisecond.
  static DateTime jdToDateTimeUtc(double jd) {
    final ms = ((jd - jdUnixEpoch) * secondsPerDay * 1000.0).round();
    return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
  }
}
