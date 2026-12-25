import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panchangam/calculation/astronomy/ayanamsa_spec.dart';
import 'package:panchangam/calculation/astronomy/de440s_engine.dart';
import 'package:panchangam/calculation/astronomy/ephemeris_engine.dart';
import 'package:panchangam/calculation/astronomy/horizon_solver.dart';
import 'package:panchangam/calculation/astronomy/root_finder.dart';

void main() {
  const bspPath = 'assets/ephemeris/de440s.bsp';

  late DE440sSpkEngine engine;
  late HorizonSolver horizonSolver;

  setUpAll(() {
    expect(
      File(bspPath).existsSync(),
      isTrue,
      reason: 'Run tools/venv/bin/python tools/generate_golden_fixtures.py first.',
    );
    engine = DE440sSpkEngine.openSync(bspPath);
    horizonSolver = HorizonSolver(engine);
  });

  tearDownAll(() {
    engine.close();
  });

  group('Spike 0 Gate G5: DE440s Kernel Integrity & Range', () {
    test('de440s.bsp SHA-256 matches official unmodified NAIF digest', () async {
      final digest = await sha256.bind(File(bspPath).openRead()).first;
      expect(digest.toString(), equals(DE440sSpkEngine.expectedDe440sSha256));
    });

    test('throws EphemerisOutOfRangeException outside DE440s bounds', () {
      // 1849-12-20 (JD 2396745) and 2150-02-02 (JD 2506410; DE440s ends 2150-01-22 = JD 2506398.5)
      expect(
        () => engine.computeState(CelestialBody.sun, 2396745.0),
        throwsA(isA<EphemerisOutOfRangeException>()),
      );
      expect(
        () => engine.computeState(CelestialBody.moon, 2506410.0),
        throwsA(isA<EphemerisOutOfRangeException>()),
      );
    });
  });

  group('Spike 0 Gate G1: Apparent Geocentric Position Accuracy (<= 0.05")', () {
    test('2,000 random instants (1900-2100 + boundary edges) vs Skyfield/DE440s', () {
      final lines = File('test/fixtures/golden_positions.csv').readAsLinesSync();
      expect(lines.length, greaterThan(2000));

      var maxSunLonErr = 0.0;
      var maxMoonLonErr = 0.0;
      var maxSunRaErr = 0.0;
      var maxMoonRaErr = 0.0;
      var maxGastErr = 0.0;
      var sumSunLonErr = 0.0;
      var sumMoonLonErr = 0.0;
      var count = 0;

      for (var i = 1; i < lines.length; i++) {
        final cols = lines[i].split(',');
        final jdTt = double.parse(cols[0]);
        final refSunLon = double.parse(cols[3]);
        final refSunRa = double.parse(cols[6]);
        final refMoonLon = double.parse(cols[8]);
        final refMoonRa = double.parse(cols[11]);
        final refGast = double.parse(cols[15]);

        final sun = engine.computeState(CelestialBody.sun, jdTt, computeSpeed: false);
        final moon = engine.computeState(CelestialBody.moon, jdTt, computeSpeed: false);

        final sunLonErr = AstroMath.wrapSigned180(sun.eclipticLongitudeDeg - refSunLon).abs() * 3600.0;
        final moonLonErr = AstroMath.wrapSigned180(moon.eclipticLongitudeDeg - refMoonLon).abs() * 3600.0;
        final sunRaErr = AstroMath.wrapSigned180(sun.rightAscensionDeg - refSunRa).abs() * 3600.0;
        final moonRaErr = AstroMath.wrapSigned180(moon.rightAscensionDeg - refMoonRa).abs() * 3600.0;
        final gastErr = AstroMath.wrapSigned180(sun.gastDeg - refGast).abs() * 3600.0;

        if (sunLonErr > maxSunLonErr) maxSunLonErr = sunLonErr;
        if (moonLonErr > maxMoonLonErr) maxMoonLonErr = moonLonErr;
        if (sunRaErr > maxSunRaErr) maxSunRaErr = sunRaErr;
        if (moonRaErr > maxMoonRaErr) maxMoonRaErr = moonRaErr;
        if (gastErr > maxGastErr) maxGastErr = gastErr;

        sumSunLonErr += sunLonErr;
        sumMoonLonErr += moonLonErr;
        count++;
      }

      // Print measured statistics for transparent Spike 0 scorecard recording.
      // ignore: avoid_print
      print(
        'GATE G1 (n=$count): '
        'Sun λ mean=${(sumSunLonErr / count).toStringAsFixed(4)}", max=${maxSunLonErr.toStringAsFixed(4)}" | '
        'Moon λ mean=${(sumMoonLonErr / count).toStringAsFixed(4)}", max=${maxMoonLonErr.toStringAsFixed(4)}" | '
        'Sun RA max=${maxSunRaErr.toStringAsFixed(4)}" | Moon RA max=${maxMoonRaErr.toStringAsFixed(4)}" | '
        'GAST max=${maxGastErr.toStringAsFixed(4)}"',
      );

      expect(maxSunLonErr, lessThanOrEqualTo(0.05));
      expect(maxMoonLonErr, lessThanOrEqualTo(0.05));
    });
  });

  group('Spike 0 Gate G2: Syzygy & Sankramana Events (<= 2 s)', () {
    test('200 New/Full Moons + Ugadi 2026 + 50 Sankramanas (Lahiri Mean & True)', () {
      final lines = File('test/fixtures/golden_events.csv').readAsLinesSync();
      expect(lines.length, greaterThan(240));

      var maxSyzygyErrSec = 0.0;
      var maxSankramanaErrSec = 0.0;
      var syzygyCount = 0;
      var sankramanaCount = 0;

      for (var i = 1; i < lines.length; i++) {
        final cols = lines[i].split(',');
        final kind = cols[0];
        final specName = cols[1];
        final targetVal = double.parse(cols[2]);
        final refJdTt = double.parse(cols[3]);

        if (kind == 'NEW_MOON' || kind == 'FULL_MOON' || kind == 'TITHI_END') {
          final roots = CircularRootFinder.findUpwardCrossings(
            angleDegFn: (jd) {
              final s = engine.computeState(CelestialBody.sun, jd, computeSpeed: false);
              final m = engine.computeState(CelestialBody.moon, jd, computeSpeed: false);
              return AstroMath.norm360(m.eclipticLongitudeDeg - s.eclipticLongitudeDeg);
            },
            targetDeg: targetVal,
            startJd: refJdTt - 0.5,
            endJd: refJdTt + 0.5,
            stepDays: 0.25,
          );
          expect(roots, hasLength(1), reason: 'Failed to bracket $kind at $refJdTt');
          final errSec = (roots.first - refJdTt).abs() * AstroMath.secondsPerDay;
          if (errSec > maxSyzygyErrSec) maxSyzygyErrSec = errSec;
          syzygyCount++;
        } else if (kind == 'SANKRAMANA') {
          final spec = specName == 'LAHIRI_TRUE'
              ? AyanamsaSpec.lahiriTrue
              : AyanamsaSpec.lahiriMean;
          final targetDeg = (targetVal - 1.0) * 30.0;
          final roots = CircularRootFinder.findUpwardCrossings(
            angleDegFn: (jd) {
              final s = engine.computeState(CelestialBody.sun, jd, computeSpeed: false);
              return spec.toSiderealLongitude(
                s.eclipticLongitudeDeg,
                jd,
                deltaPsiArcsec: s.deltaPsiArcsec,
              );
            },
            targetDeg: targetDeg,
            startJd: refJdTt - 2.0,
            endJd: refJdTt + 2.0,
            stepDays: 1.0,
          );
          expect(roots, hasLength(1), reason: 'Failed to bracket Sankramana $specName R=$targetVal');
          final errSec = (roots.first - refJdTt).abs() * AstroMath.secondsPerDay;
          if (errSec > maxSankramanaErrSec) maxSankramanaErrSec = errSec;
          sankramanaCount++;
        }
      }

      // ignore: avoid_print
      print(
        'GATE G2: Syzygies/Tithi (n=$syzygyCount) max=${maxSyzygyErrSec.toStringAsFixed(4)} s | '
        'Sankramanas (n=$sankramanaCount) max=${maxSankramanaErrSec.toStringAsFixed(4)} s',
      );

      expect(maxSyzygyErrSec, lessThanOrEqualTo(2.0));
      expect(maxSankramanaErrSec, lessThanOrEqualTo(2.0));
    });
  });

  group('Spike 0 Gate G3: Sun & Moon Rise/Set Horizon Accuracy (<= 2 s)', () {
    test('7 cities x 40 dates (Sun 3 conventions + Topocentric Moon)', () {
      final lines = File('test/fixtures/golden_horizon.csv').readAsLinesSync();
      expect(lines.length, greaterThanOrEqualTo(281));

      var maxSunErrSec = 0.0;
      var maxMoonErrSec = 0.0;
      var sunChecked = 0;
      var moonChecked = 0;
      var skippedMoonEvents = 0;

      for (var i = 1; i < lines.length; i++) {
        final cols = lines[i].split(',');
        final lat = double.parse(cols[1]);
        final lon = double.parse(cols[2]);
        final tzOffH = double.parse(cols[3]);
        final dateParts = cols[4].split('-').map(int.parse).toList();
        final utcStart = DateTime.utc(dateParts[0], dateParts[1], dateParts[2])
            .subtract(Duration(minutes: (tzOffH * 60).round()));
        final w0 = engine.utcDateTimeToJdUt1(utcStart);
        final w1 = w0 + 1.0;

        // 1. Sun upper limb std (-0°50')
        final sunU = horizonSolver.computeSunRiseSet(
          windowStartJdUt1: w0,
          windowEndJdUt1: w1,
          latitudeDeg: lat,
          longitudeDeg: lon,
          convention: SunriseConvention.upperLimbStd,
        );
        // 2. Sun centre refracted (-0°34')
        final sunCR = horizonSolver.computeSunRiseSet(
          windowStartJdUt1: w0,
          windowEndJdUt1: w1,
          latitudeDeg: lat,
          longitudeDeg: lon,
          convention: SunriseConvention.centreRefracted,
        );
        // 3. Sun centre geometric (0°)
        final sunCG = horizonSolver.computeSunRiseSet(
          windowStartJdUt1: w0,
          windowEndJdUt1: w1,
          latitudeDeg: lat,
          longitudeDeg: lon,
          convention: SunriseConvention.centreGeometric,
        );

        void checkSun(HorizonEvent ev, String refStr) {
          if (refStr.isEmpty) {
            expect(ev.hasEvent, isFalse);
            return;
          }
          expect(ev.hasEvent, isTrue);
          final err = (ev.jdUt1! - double.parse(refStr)).abs() * AstroMath.secondsPerDay;
          if (err > maxSunErrSec) maxSunErrSec = err;
          sunChecked++;
        }

        checkSun(sunU.rise, cols[5]);
        checkSun(sunU.set, cols[6]);
        checkSun(sunCR.rise, cols[7]);
        checkSun(sunCR.set, cols[8]);
        checkSun(sunCG.rise, cols[9]);
        checkSun(sunCG.set, cols[10]);

        // 4. Moon topocentric upper limb + dynamic radius + 34' refraction
        final moonEv = horizonSolver.computeMoonRiseSet(
          windowStartJdUt1: w0,
          windowEndJdUt1: w1,
          latitudeDeg: lat,
          longitudeDeg: lon,
        );

        void checkMoon(HorizonEvent ev, String refStr) {
          if (refStr.isEmpty) {
            expect(ev.status, equals(HorizonEventStatus.noneOnCivilDay));
            skippedMoonEvents++;
            return;
          }
          expect(ev.hasEvent, isTrue);
          final err = (ev.jdUt1! - double.parse(refStr)).abs() * AstroMath.secondsPerDay;
          if (err > maxMoonErrSec) maxMoonErrSec = err;
          moonChecked++;
        }

        checkMoon(moonEv.rise, cols[11]);
        checkMoon(moonEv.set, cols[12]);
      }

      // ignore: avoid_print
      print(
        'GATE G3: Sun (n=$sunChecked) max=${maxSunErrSec.toStringAsFixed(3)} s | '
        'Moon (n=$moonChecked, skipped=$skippedMoonEvents) max=${maxMoonErrSec.toStringAsFixed(3)} s',
      );

      expect(skippedMoonEvents, greaterThan(0));
      expect(maxSunErrSec, lessThanOrEqualTo(2.0));
      expect(maxMoonErrSec, lessThanOrEqualTo(2.0));
    });

    test('handles high-latitude polar day/night gracefully without crashing', () {
      // Tromso, Norway (69.65° N, 18.96° E) on summer solstice (polar day) & winter solstice (polar night).
      final summerW0 = engine.utcDateTimeToJdUt1(DateTime.utc(2026, 6, 21));
      final summer = horizonSolver.computeSunRiseSet(
        windowStartJdUt1: summerW0,
        windowEndJdUt1: summerW0 + 1.0,
        latitudeDeg: 69.6492,
        longitudeDeg: 18.9553,
      );
      expect(summer.rise.status, equals(HorizonEventStatus.polarContinuousDay));

      final winterW0 = engine.utcDateTimeToJdUt1(DateTime.utc(2026, 12, 21));
      final winter = horizonSolver.computeSunRiseSet(
        windowStartJdUt1: winterW0,
        windowEndJdUt1: winterW0 + 1.0,
        latitudeDeg: 69.6492,
        longitudeDeg: 18.9553,
      );
      expect(winter.rise.status, equals(HorizonEventStatus.polarContinuousNight));
    });
  });

  group('Spike 0 Gate G4 & G6: Speed, Antipodal Safety & Dual-Isolate Isolation', () {
    test('CircularRootFinder never triggers false antipodal root at +/-180 deg', () {
      // Angle increases linearly from 100° to 260° (crosses 180°, never crosses 0°).
      final roots = CircularRootFinder.findUpwardCrossings(
        angleDegFn: (jd) => AstroMath.norm360(100.0 + (jd - 10.0) * 160.0),
        targetDeg: 0.0,
        startJd: 10.0,
        endJd: 11.0,
        stepDays: 0.1,
      );
      expect(roots, isEmpty);
    });

    test('G4 host benchmark: position evaluation speed', () {
      // Warm up
      for (var i = 0; i < 50; i++) {
        engine.computeState(CelestialBody.moon, 2461000.5 + i * 0.01, computeSpeed: false);
      }
      final sw = Stopwatch()..start();
      const n = 2000;
      for (var i = 0; i < n; i++) {
        engine.computeState(CelestialBody.moon, 2461000.5 + i * 0.013, computeSpeed: false);
      }
      sw.stop();
      final usPerCall = sw.elapsedMicroseconds / n;
      // ignore: avoid_print
      print('GATE G4 (JIT test VM): Moon position = ${usPerCall.toStringAsFixed(1)} µs/call (n=$n)');
      // JIT VM budget is generous; AOT release binary runs 2-4x faster.
      expect(usPerCall, lessThan(250.0));
    });

    test('G6 Isolation: two concurrent Dart isolates produce bit-identical results', () async {
      final testJds = List<double>.generate(100, (i) => 2461000.5 + i * 3.17);

      Future<List<double>> worker(List<double> jds) => Isolate.run(() {
            final eng = DE440sSpkEngine.openSync(bspPath);
            try {
              return [
                for (final jd in jds)
                  eng.computeState(CelestialBody.moon, jd, computeSpeed: false).eclipticLongitudeDeg,
              ];
            } finally {
              eng.close();
            }
          });

      final results = await Future.wait([worker(testJds), worker(testJds)]);
      expect(results[0], equals(results[1]));
      expect(results[0].length, equals(testJds.length));
      // Sanity: also verify against main-isolate engine.
      for (var i = 0; i < testJds.length; i++) {
        final mainLon =
            engine.computeState(CelestialBody.moon, testJds[i], computeSpeed: false).eclipticLongitudeDeg;
        expect((results[0][i] - mainLon).abs(), equals(0.0));
      }
    });
  });
}
