import 'dart:math' as math;

import 'package:timezone/timezone.dart' as tz;

import '../../domain/entities/convention_registry.dart';
import '../../domain/entities/geo_location.dart';
import '../../domain/entities/panchangam_entities.dart';
import '../astronomy/ayanamsa_spec.dart';
import '../astronomy/ephemeris_engine.dart';
import '../astronomy/horizon_solver.dart';
import '../astronomy/root_finder.dart';
import '../data/telugu_master_data.dart';
import '../lunar_calendar/amanta_month_resolver.dart';
import '../lunar_calendar/ayana_ruthuvu_resolver.dart';
import '../lunar_calendar/samvatsara_calculator.dart';
import 'gregorian_metrics.dart';

/// Core pure-Dart Panchangam calculator combining DE440s ephemeris, WGS-84
/// horizon events, Pancha Angas, Telugu Amanta calendar, and Samvatsara logic.
class PanchangamCalculator {
  PanchangamCalculator(this._engine)
      : _horizonSolver = HorizonSolver(_engine),
        _monthResolver = AmantaMonthResolver(_engine) {
    _samvatsaraCalculator = SamvatsaraCalculator(_engine, _monthResolver);
  }

  final EphemerisEngine _engine;
  final HorizonSolver _horizonSolver;
  final AmantaMonthResolver _monthResolver;
  late final SamvatsaraCalculator _samvatsaraCalculator;

  EphemerisEngine get engine => _engine;
  HorizonSolver get horizonSolver => _horizonSolver;
  AmantaMonthResolver get monthResolver => _monthResolver;
  SamvatsaraCalculator get samvatsaraCalculator => _samvatsaraCalculator;

  /// Computes the complete astronomical & calendrical [DailyPanchangam] for
  /// Gregorian civil date `(year, month, day)` at [location] under [config].
  ///
  /// Muhurthams, Festivals, and Government Holidays may be populated by
  /// downstream Phase 3 engines or attached directly via [DailyPanchangam.copyWith].
  DailyPanchangam computeDay({
    required int year,
    required int month,
    required int day,
    required GeoLocation location,
    CalculationConfig config = const CalculationConfig(),
    bool includeNextSyzygies = true,
  }) {
    final tzLoc = tz.getLocation(location.timezoneId);
    final civilStartLocal = tz.TZDateTime(tzLoc, year, month, day);
    final civilNextLocal = tz.TZDateTime(tzLoc, year, month, day + 1);
    final civilPrevLocal = tz.TZDateTime(tzLoc, year, month, day - 1);

    final civilStartUtc = civilStartLocal.toUtc();
    final civilNextUtc = civilNextLocal.toUtc();
    final civilPrevUtc = civilPrevLocal.toUtc();

    final w0 = _engine.utcDateTimeToJdUt1(civilStartUtc);
    final w1 = _engine.utcDateTimeToJdUt1(civilNextUtc);
    final wPrev = _engine.utcDateTimeToJdUt1(civilPrevUtc);

    // 1. Local Sunrise, Sunset, Next Sunrise, Previous Sunset, Moonrise, Moonset.
    final sunToday = _horizonSolver.computeSunRiseSet(
      windowStartJdUt1: w0,
      windowEndJdUt1: w1,
      latitudeDeg: location.latitude,
      longitudeDeg: location.longitude,
      convention: config.sunriseConvention,
      elevationM: location.elevationM,
      applyElevationDip: config.applyElevationDip,
    );
    final sunTomorrow = _horizonSolver.computeSunRiseSet(
      windowStartJdUt1: w1,
      windowEndJdUt1: w1 + 1.0,
      latitudeDeg: location.latitude,
      longitudeDeg: location.longitude,
      convention: config.sunriseConvention,
      elevationM: location.elevationM,
      applyElevationDip: config.applyElevationDip,
    );
    final moonToday = _horizonSolver.computeMoonRiseSet(
      windowStartJdUt1: w0,
      windowEndJdUt1: w1,
      latitudeDeg: location.latitude,
      longitudeDeg: location.longitude,
      elevationM: location.elevationM,
      applyElevationDip: config.applyElevationDip,
    );

    // Savana day anchor: Sunrise(D) -> Sunrise(D+1).
    // On polar days without Sunrise, fall back cleanly to 06:00 local civil clock.
    final srTodayJdUt1 = sunToday.rise.jdUt1 ?? (w0 + 0.25);
    final ssTodayJdUt1 = sunToday.set.jdUt1 ?? (w0 + 0.75);
    final srTomorrowJdUt1 = sunTomorrow.rise.jdUt1 ?? (w1 + 0.25);

    final srTodayJdTt = _engine.ut1ToTt(srTodayJdUt1);
    final ssTodayJdTt = _engine.ut1ToTt(ssTodayJdUt1);
    final srTomorrowJdTt = _engine.ut1ToTt(srTomorrowJdUt1);
    final srTodayUtc = _engine.jdUt1ToUtcDateTime(srTodayJdUt1);
    final srTomorrowUtc = _engine.jdUt1ToUtcDateTime(srTomorrowJdUt1);

    final Duration? dinamana = (sunToday.rise.hasEvent && sunToday.set.hasEvent)
        ? sunToday.set.utcDateTime!.difference(sunToday.rise.utcDateTime!)
        : null;
    final Duration? ratrimana =
        (sunToday.set.hasEvent && sunTomorrow.rise.hasEvent)
            ? sunTomorrow.rise.utcDateTime!.difference(sunToday.set.utcDateTime!)
            : null;

    // 2. Solar & Lunar states at Sunrise.
    final sunSr = _engine.computeState(CelestialBody.sun, srTodayJdTt);
    final moonSr = _engine.computeState(CelestialBody.moon, srTodayJdTt);
    final ayanamsa = config.ayanamsaSpec;

    final ayanDeg = ayanamsa.computeDegrees(
      srTodayJdTt,
      deltaPsiArcsec: sunSr.deltaPsiArcsec,
    );
    final sunSidLon = AstroMath.norm360(sunSr.eclipticLongitudeDeg - ayanDeg);
    final moonSidLon = AstroMath.norm360(moonSr.eclipticLongitudeDeg - ayanDeg);

    final sunRashiIdx = ((sunSidLon / 30.0).floor() % 12) + 1;
    final moonRashiIdx = ((moonSidLon / 30.0).floor() % 12) + 1;
    final sunRashi = TeluguMasterData.rashis[sunRashiIdx - 1];
    final moonRashi = TeluguMasterData.rashis[moonRashiIdx - 1];

    // 3. Pancha Angas across Savana day [SR(D), SR(D+1)).
    final tithis = _computeTithiSpans(
      srTodayJdTt: srTodayJdTt,
      srTomorrowJdTt: srTomorrowJdTt,
      srTodayUtc: srTodayUtc,
      srTomorrowUtc: srTomorrowUtc,
      civilNextUtc: civilNextUtc,
    );
    final nakshatras = _computeNakshatraSpans(
      srTodayJdTt: srTodayJdTt,
      srTomorrowJdTt: srTomorrowJdTt,
      srTodayUtc: srTodayUtc,
      srTomorrowUtc: srTomorrowUtc,
      civilNextUtc: civilNextUtc,
      ayanamsa: ayanamsa,
    );
    final padas = _computePadaSpans(
      srTodayJdTt: srTodayJdTt,
      srTomorrowJdTt: srTomorrowJdTt,
      srTodayUtc: srTodayUtc,
      srTomorrowUtc: srTomorrowUtc,
      civilNextUtc: civilNextUtc,
      ayanamsa: ayanamsa,
    );
    final yogas = _computeYogaSpans(
      srTodayJdTt: srTodayJdTt,
      srTomorrowJdTt: srTomorrowJdTt,
      srTodayUtc: srTodayUtc,
      srTomorrowUtc: srTomorrowUtc,
      civilNextUtc: civilNextUtc,
      ayanamsa: ayanamsa,
    );
    final karanas = _computeKaranaSpans(
      srTodayJdTt: srTodayJdTt,
      srTomorrowJdTt: srTomorrowJdTt,
      srTodayUtc: srTodayUtc,
      srTomorrowUtc: srTomorrowUtc,
      civilNextUtc: civilNextUtc,
    );

    // 4. Determine DayLabelPolicy evaluation instant (UDAYA / MADHYAHNA / MAJORITY).
    final double labelJdTt;
    switch (config.dayLabelPolicy) {
      case DayLabelPolicy.udaya:
        labelJdTt = srTodayJdTt;
      case DayLabelPolicy.madhyahna:
        labelJdTt = 0.5 * (srTodayJdTt + ssTodayJdTt);
      case DayLabelPolicy.majorityOfDaytime:
        // Pick the Tithi with largest overlap over [srTodayUtc, ssTodayUtc].
        final ssTodayUtc = _engine.jdUt1ToUtcDateTime(ssTodayJdUt1);
        var bestSpan = tithis.first;
        var bestOverlapMs = -1;
        for (final span in tithis) {
          final s = span.startUtc.isAfter(srTodayUtc) ? span.startUtc : srTodayUtc;
          final e = span.endUtc.isBefore(ssTodayUtc) ? span.endUtc : ssTodayUtc;
          final overlap = e.difference(s).inMilliseconds;
          if (overlap > bestOverlapMs) {
            bestOverlapMs = overlap;
            bestSpan = span;
          }
        }
        final midUtc = bestSpan.startUtc.add(
          Duration(milliseconds: bestSpan.totalDuration.inMilliseconds ~/ 2),
        );
        labelJdTt = _engine.ut1ToTt(_engine.utcDateTimeToJdUt1(midUtc));
    }

    // 5. Telugu Amanta Month, Samvatsara, Ayana & Ruthuvu at labelJdTt.
    final lunationAtLabel = _monthResolver.resolveForInstant(labelJdTt, ayanamsa);
    final labelElong = _elongationDeg(labelJdTt);
    final labelTithiIdx = ((labelElong / 12.0).floor() % 30) + 1;
    final labelTithiMeta = TeluguMasterData.tithiInfo(labelTithiIdx);

    final (displayMonthIdx, displayMonthTe, displayMonthEn) =
        _monthResolver.applyMonthNaming(
      amanta: lunationAtLabel,
      paksha: labelTithiMeta.paksha,
      monthNaming: config.monthNaming,
    );

    final samvatsara = _samvatsaraCalculator.resolveForInstant(
      jdTt: labelJdTt,
      gregorianYear: year,
      ayanamsa: ayanamsa,
    );

    // Detect intra-day New Moon / Month / Samvatsara rollover (e.g., Ugadi 2026 Kshaya Pratipada!).
    String? intraDayNoteTe;
    String? intraDayNoteEn;
    var borderline = BorderlineFlags.none;

    if (lunationAtLabel.isBorderline) {
      borderline |= BorderlineFlags.sankramanaNearNewMoon;
    }
    if (sunSr.deltaTUncertaintySeconds > 5.0) {
      borderline |= BorderlineFlags.highDeltaTUncertainty;
    }

    // Check if any Tithi boundary lies within 2 minutes of Sunrise.
    for (final t in tithis) {
      if ((t.startUtc.difference(srTodayUtc).inSeconds).abs() <= 120 ||
          (t.endUtc.difference(srTodayUtc).inSeconds).abs() <= 120) {
        borderline |= BorderlineFlags.tithiNearSunrise;
      }
      if (t.isKshaya) {
        borderline |= BorderlineFlags.kshayaTithiDay;
      }
    }

    // Check if a New Moon occurs inside today's Savana day [srTodayJdTt, srTomorrowJdTt).
    if (lunationAtLabel.endNewMoonJdTt >= srTodayJdTt &&
        lunationAtLabel.endNewMoonJdTt < srTomorrowJdTt) {
      final nextLun = _monthResolver.resolveForInstant(
        lunationAtLabel.endNewMoonJdTt + 0.01,
        ayanamsa,
      );
      final nextSamv = _samvatsaraCalculator.resolveForInstant(
        jdTt: lunationAtLabel.endNewMoonJdTt + 0.01,
        gregorianYear: year,
        ayanamsa: ayanamsa,
      );
      final nmLocal = tz.TZDateTime.from(
        _engine.jdUt1ToUtcDateTime(_engine.ttToUt1(lunationAtLabel.endNewMoonJdTt)),
        tzLoc,
      );
      final hh = nmLocal.hour.toString().padLeft(2, '0');
      final mm = nmLocal.minute.toString().padLeft(2, '0');
      final nextMasaTe = nextLun.isAdhikaMasam ? 'అధిక ${nextLun.monthTe}' : nextLun.monthTe;
      final nextMasaEn = nextLun.isAdhikaMasam ? 'Adhika ${nextLun.monthEn}' : nextLun.monthEn;
      final samvChanged = nextSamv.cycleIndex != samvatsara.cycleIndex;
      intraDayNoteTe = samvChanged
          ? '$hh:$mm తర్వాత $nextMasaTe శుక్ల పాడ్యమి · శ్రీ ${nextSamv.nameTe} నామ సంవత్సరం ఆరంభం'
          : '$hh:$mm తర్వాత $nextMasaTe శుక్ల పాడ్యమి ఆరంభం';
      intraDayNoteEn = samvChanged
          ? 'After $hh:$mm: $nextMasaEn Shukla Padyami · Sri ${nextSamv.nameEn} Nama Samvatsaram begins'
          : 'After $hh:$mm: $nextMasaEn Shukla Padyami begins';
    }

    final ayana = AyanaRuthuvuResolver.resolveAyana(
      sunSiderealLonDeg: sunSidLon,
      sunTropicalLonDeg: sunSr.eclipticLongitudeDeg,
      scheme: config.ayanaScheme,
    );
    final ruthuvu = AyanaRuthuvuResolver.resolveRuthuvu(
      teluguMonthIndex1To12: displayMonthIdx,
      sunSiderealLonDeg: sunSidLon,
      sunTropicalLonDeg: sunSr.eclipticLongitudeDeg,
      scheme: config.ruthuvuScheme,
    );

    final english = GregorianMetrics.compute(year, month, day);
    final vaaram = TeluguMasterData.vaarams[english.weekdayIso - 1];

    // 6. Solar Sankramana inside civil day [w0, w1).
    final (sankUtc, sankRashiIdx) = _findSankramanaOnDay(
      startJdTt: _engine.ut1ToTt(w0),
      endJdTt: _engine.ut1ToTt(w1),
      ayanamsa: ayanamsa,
    );
    final sankMeta =
        sankRashiIdx != null ? TeluguMasterData.rashis[sankRashiIdx - 1] : null;

    // 7. Moon illumination, waxing/waning, synodic age, and Next Pournami / Amavasya.
    final elongSr = AstroMath.norm360(
      moonSr.eclipticLongitudeDeg - sunSr.eclipticLongitudeDeg,
    );
    // True phase angle cosine via ecliptic lat/lon (more accurate near syzygy than longitude alone).
    final cosPsi = math.cos(moonSr.eclipticLatitudeDeg * AstroMath.degToRad) *
        math.cos(elongSr * AstroMath.degToRad);
    final illumPct = ((1.0 - cosPsi) * 50.0).clamp(0.0, 100.0);
    final isWaxing = elongSr < 180.0;
    final synodicAgeDays = srTodayJdTt - lunationAtLabel.startNewMoonJdTt;

    DateTime? nextPournamiStart;
    DateTime? nextPournamiEnd;
    DateTime? nextAmavasyaStart;
    DateTime? nextAmavasyaEnd;
    if (includeNextSyzygies) {
      final (ps, pe) = _findNextTithiInterval(srTodayJdTt, 15);
      final (as_, ae) = _findNextTithiInterval(srTodayJdTt, 30);
      nextPournamiStart = ps;
      nextPournamiEnd = pe;
      nextAmavasyaStart = as_;
      nextAmavasyaEnd = ae;
    }

    // Pournami / Amavasya day flag: true if Tithi 15 or 30 is active during this Savana day.
    final isPournami = tithis.any((t) => t.index == 15);
    final isAmavasya = tithis.any((t) => t.index == 30);

    // Note: keep previous day sunset helper accessible via computePreviousSunsetUtc if needed.
    assert(wPrev < w0);

    final telugu = TeluguCalendarInfo(
      samvatsaraIndex: samvatsara.cycleIndex,
      samvatsaraTe: samvatsara.nameTe,
      samvatsaraEn: samvatsara.nameEn,
      shakaYear: samvatsara.shakaYear,
      teluguMonthIndex: displayMonthIdx,
      teluguMonthTe: displayMonthTe,
      teluguMonthEn: displayMonthEn,
      secondaryTeluguMonthIndex: lunationAtLabel.secondaryMonthIndex,
      secondaryTeluguMonthTe: lunationAtLabel.secondaryMonthTe,
      secondaryTeluguMonthEn: lunationAtLabel.secondaryMonthEn,
      isAdhikaMasam: lunationAtLabel.isAdhikaMasam,
      isKshayaMasam: lunationAtLabel.isKshayaMasam,
      paksha: labelTithiMeta.paksha,
      pakshaTe: labelTithiMeta.pakshaTe,
      pakshaEn: labelTithiMeta.pakshaEn,
      udayaTithiIndex: labelTithiIdx,
      udayaTithiTe: labelTithiMeta.nameTe,
      udayaTithiEn: labelTithiMeta.nameEn,
      udayaTithiAbbrevTe: labelTithiMeta.abbrevTe,
      ayanaIndex: ayana.index,
      ayanaTe: ayana.te,
      ayanaEn: ayana.en,
      ruthuvuIndex: ruthuvu.index,
      ruthuvuTe: ruthuvu.te,
      ruthuvuEn: ruthuvu.en,
      savanaWeekdayIso: english.weekdayIso,
      vaaramTe: vaaram.te,
      vaaramSanskritTe: vaaram.sanskritTe,
      vaaramEn: vaaram.en,
      vaaramAbbrevTe: vaaram.abbrevTe,
      intraDayTransitionNoteTe: intraDayNoteTe,
      intraDayTransitionNoteEn: intraDayNoteEn,
    );

    final astronomy = AstronomyDetails(
      sunSiderealLonDeg: sunSidLon,
      moonSiderealLonDeg: moonSidLon,
      sunTropicalLonDeg: sunSr.eclipticLongitudeDeg,
      sunRashiIndex: sunRashiIdx,
      sunRashiTe: sunRashi.$1,
      sunRashiEn: sunRashi.$2,
      moonRashiIndex: moonRashiIdx,
      moonRashiTe: moonRashi.$1,
      moonRashiEn: moonRashi.$2,
      ayanamsaDeg: ayanDeg,
      ayanamsaSpecId: ayanamsa.id,
      moonIlluminationPercent: illumPct,
      isWaxingMoon: isWaxing,
      synodicAgeDays: synodicAgeDays.clamp(0.0, 29.6),
      sunrise: sunToday.rise,
      sunset: sunToday.set,
      moonrise: moonToday.rise,
      moonset: moonToday.set,
      dinamana: dinamana,
      ratrimana: ratrimana,
      sankramanaOnDateUtc: sankUtc,
      sankramanaRashiIndex: sankRashiIdx,
      sankramanaNameTe: sankMeta?.$3,
      sankramanaNameEn: sankMeta?.$4,
      nextPournamiStartUtc: nextPournamiStart,
      nextPournamiEndUtc: nextPournamiEnd,
      nextAmavasyaStartUtc: nextAmavasyaStart,
      nextAmavasyaEndUtc: nextAmavasyaEnd,
      deltaTSeconds: sunSr.deltaTSeconds,
      deltaTUncertaintySeconds: sunSr.deltaTUncertaintySeconds,
      engineId: _engine.kernelInfo.engineId,
      engineVersion: _engine.kernelInfo.engineVersion,
    );

    return DailyPanchangam(
      englishCalendar: english,
      teluguCalendar: telugu,
      location: location,
      config: config,
      astronomy: astronomy,
      tithis: tithis,
      nakshatras: nakshatras,
      padas: padas,
      yogas: yogas,
      karanas: karanas,
      muhurthams: const [],
      festivals: const [],
      holidays: const [],
      isPournami: isPournami,
      isAmavasya: isAmavasya,
      borderlineFlags: borderline,
      calculatedAtUtc: DateTime.now().toUtc(),
    );
  }

  /// Helper exposing previous day's Sunset for proportional Brahma Muhurtham (`SS(D-1)`).
  DateTime? computePreviousDaySunsetUtc({
    required int year,
    required int month,
    required int day,
    required GeoLocation location,
    required CalculationConfig config,
  }) {
    final tzLoc = tz.getLocation(location.timezoneId);
    final prevStart = tz.TZDateTime(tzLoc, year, month, day - 1).toUtc();
    final curStart = tz.TZDateTime(tzLoc, year, month, day).toUtc();
    final sunPrev = _horizonSolver.computeSunRiseSet(
      windowStartJdUt1: _engine.utcDateTimeToJdUt1(prevStart),
      windowEndJdUt1: _engine.utcDateTimeToJdUt1(curStart),
      latitudeDeg: location.latitude,
      longitudeDeg: location.longitude,
      convention: config.sunriseConvention,
      elevationM: location.elevationM,
      applyElevationDip: config.applyElevationDip,
    );
    return sunPrev.set.utcDateTime;
  }

  // ---- Generic Anga Span Engine ----

  List<AngaSpan> _computeTithiSpans({
    required double srTodayJdTt,
    required double srTomorrowJdTt,
    required DateTime srTodayUtc,
    required DateTime srTomorrowUtc,
    required DateTime civilNextUtc,
  }) {
    return _solveSequentialSpans(
      angleFn: _elongationDeg,
      divisions: 30,
      srTodayJdTt: srTodayJdTt,
      srTomorrowJdTt: srTomorrowJdTt,
      maxSpanDays: 1.5,
      stepDays: 1.0 / 12.0, // 2 hours
      builder: (idx1Based, startUtc, endUtc) {
        final info = TeluguMasterData.tithiInfo(idx1Based);
        final isKshaya = startUtc.isAfter(srTodayUtc) && endUtc.isBefore(srTomorrowUtc);
        final isVriddhi = startUtc.isBefore(srTodayUtc) && endUtc.isAfter(srTomorrowUtc);
        return AngaSpan(
          index: idx1Based,
          nameTe: info.nameTe,
          nameEn: info.nameEn,
          abbrevTe: info.abbrevTe,
          paksha: info.paksha,
          pakshaTe: info.pakshaTe,
          pakshaEn: info.pakshaEn,
          startUtc: startUtc,
          endUtc: endUtc,
          continuesFromPreviousDay: startUtc.isBefore(srTodayUtc),
          spansIntoNextDay: endUtc.isAfter(srTomorrowUtc),
          crossesCivilMidnight: !endUtc.isBefore(civilNextUtc),
          isKshaya: isKshaya,
          isVriddhi: isVriddhi,
        );
      },
    );
  }

  List<AngaSpan> _computeNakshatraSpans({
    required double srTodayJdTt,
    required double srTomorrowJdTt,
    required DateTime srTodayUtc,
    required DateTime srTomorrowUtc,
    required DateTime civilNextUtc,
    required AyanamsaSpec ayanamsa,
  }) {
    return _solveSequentialSpans(
      angleFn: (jd) => _moonSiderealDeg(jd, ayanamsa),
      divisions: 27,
      srTodayJdTt: srTodayJdTt,
      srTomorrowJdTt: srTomorrowJdTt,
      maxSpanDays: 1.5,
      stepDays: 1.0 / 12.0,
      builder: (idx1Based, startUtc, endUtc) {
        final entry = TeluguMasterData.nakshatras[idx1Based - 1];
        return AngaSpan(
          index: idx1Based,
          nameTe: entry.$1,
          nameEn: entry.$2,
          startUtc: startUtc,
          endUtc: endUtc,
          continuesFromPreviousDay: startUtc.isBefore(srTodayUtc),
          spansIntoNextDay: endUtc.isAfter(srTomorrowUtc),
          crossesCivilMidnight: !endUtc.isBefore(civilNextUtc),
        );
      },
    );
  }

  List<AngaSpan> _computePadaSpans({
    required double srTodayJdTt,
    required double srTomorrowJdTt,
    required DateTime srTodayUtc,
    required DateTime srTomorrowUtc,
    required DateTime civilNextUtc,
    required AyanamsaSpec ayanamsa,
  }) {
    return _solveSequentialSpans(
      angleFn: (jd) => _moonSiderealDeg(jd, ayanamsa),
      divisions: 108,
      srTodayJdTt: srTodayJdTt,
      srTomorrowJdTt: srTomorrowJdTt,
      maxSpanDays: 0.6,
      stepDays: 1.0 / 24.0, // 1 hour (min Pada ~5.2 hours)
      builder: (idx1To108, startUtc, endUtc) {
        final nakIdx = ((idx1To108 - 1) ~/ 4) + 1;
        final pada = ((idx1To108 - 1) % 4) + 1;
        final entry = TeluguMasterData.nakshatras[nakIdx - 1];
        return AngaSpan(
          index: nakIdx,
          pada: pada,
          nameTe: '${entry.$1} · పాదం $pada',
          nameEn: '${entry.$2} · Pada $pada',
          startUtc: startUtc,
          endUtc: endUtc,
          continuesFromPreviousDay: startUtc.isBefore(srTodayUtc),
          spansIntoNextDay: endUtc.isAfter(srTomorrowUtc),
          crossesCivilMidnight: !endUtc.isBefore(civilNextUtc),
        );
      },
    );
  }

  List<AngaSpan> _computeYogaSpans({
    required double srTodayJdTt,
    required double srTomorrowJdTt,
    required DateTime srTodayUtc,
    required DateTime srTomorrowUtc,
    required DateTime civilNextUtc,
    required AyanamsaSpec ayanamsa,
  }) {
    return _solveSequentialSpans(
      angleFn: (jd) => _yogaSumDeg(jd, ayanamsa),
      divisions: 27,
      srTodayJdTt: srTodayJdTt,
      srTomorrowJdTt: srTomorrowJdTt,
      maxSpanDays: 1.5,
      stepDays: 1.0 / 12.0,
      builder: (idx1Based, startUtc, endUtc) {
        final entry = TeluguMasterData.yogas[idx1Based - 1];
        return AngaSpan(
          index: idx1Based,
          nameTe: entry.$1,
          nameEn: entry.$2,
          auspiciousness: entry.$3,
          startUtc: startUtc,
          endUtc: endUtc,
          continuesFromPreviousDay: startUtc.isBefore(srTodayUtc),
          spansIntoNextDay: endUtc.isAfter(srTomorrowUtc),
          crossesCivilMidnight: !endUtc.isBefore(civilNextUtc),
        );
      },
    );
  }

  List<AngaSpan> _computeKaranaSpans({
    required double srTodayJdTt,
    required double srTomorrowJdTt,
    required DateTime srTodayUtc,
    required DateTime srTomorrowUtc,
    required DateTime civilNextUtc,
  }) {
    return _solveSequentialSpans(
      angleFn: _elongationDeg,
      divisions: 60,
      srTodayJdTt: srTodayJdTt,
      srTomorrowJdTt: srTomorrowJdTt,
      maxSpanDays: 0.9,
      stepDays: 1.0 / 16.0, // 1.5 hours (min Karana ~9.9 hours)
      builder: (halfIdx1To60, startUtc, endUtc) {
        final kType = TeluguMasterData.karanaTypeFromHalfTithi(halfIdx1To60);
        final entry = TeluguMasterData.karanas[kType - 1];
        return AngaSpan(
          index: kType,
          karanaHalfIndex: halfIdx1To60,
          nameTe: entry.$1,
          nameEn: entry.$2,
          startUtc: startUtc,
          endUtc: endUtc,
          continuesFromPreviousDay: startUtc.isBefore(srTodayUtc),
          spansIntoNextDay: endUtc.isAfter(srTomorrowUtc),
          crossesCivilMidnight: !endUtc.isBefore(civilNextUtc),
        );
      },
    );
  }

  /// Solves all contiguous `[start, end)` Anga spans intersecting `[srTodayJdTt, srTomorrowJdTt)`.
  List<AngaSpan> _solveSequentialSpans({
    required double Function(double jdTt) angleFn,
    required int divisions,
    required double srTodayJdTt,
    required double srTomorrowJdTt,
    required double maxSpanDays,
    required double stepDays,
    required AngaSpan Function(int index1Based, DateTime startUtc, DateTime endUtc) builder,
  }) {
    final stepDeg = 360.0 / divisions;
    final startAngle = angleFn(srTodayJdTt);
    var curIdx0 = (startAngle / stepDeg).floor() % divisions;

    // Find start time of the span active at srTodayJdTt (search backward up to maxSpanDays).
    final startTargetDeg = AstroMath.norm360(curIdx0 * stepDeg);
    final backRoots = CircularRootFinder.findUpwardCrossings(
      angleDegFn: angleFn,
      targetDeg: startTargetDeg,
      startJd: srTodayJdTt - maxSpanDays,
      endJd: srTodayJdTt + 1e-6,
      stepDays: stepDays,
    );
    var curStartJdTt = backRoots.isNotEmpty ? backRoots.last : srTodayJdTt - maxSpanDays;

    final spans = <AngaSpan>[];
    for (var guard = 0; guard < 12; guard++) {
      final endTargetDeg = AstroMath.norm360(((curIdx0 + 1) % divisions) * stepDeg);
      final fwdRoots = CircularRootFinder.findUpwardCrossings(
        angleDegFn: angleFn,
        targetDeg: endTargetDeg,
        startJd: curStartJdTt + 1e-4,
        endJd: curStartJdTt + maxSpanDays,
        stepDays: stepDays,
      );
      final curEndJdTt = fwdRoots.isNotEmpty ? fwdRoots.first : curStartJdTt + maxSpanDays;

      final startUtc = _engine.jdUt1ToUtcDateTime(_engine.ttToUt1(curStartJdTt));
      final endUtc = _engine.jdUt1ToUtcDateTime(_engine.ttToUt1(curEndJdTt));
      spans.add(builder(curIdx0 + 1, startUtc, endUtc));

      if (curEndJdTt >= srTomorrowJdTt) break;
      curStartJdTt = curEndJdTt;
      curIdx0 = (curIdx0 + 1) % divisions;
    }

    return spans;
  }

  (DateTime?, int?) _findSankramanaOnDay({
    required double startJdTt,
    required double endJdTt,
    required AyanamsaSpec ayanamsa,
  }) {
    final s0 = _sunSiderealDeg(startJdTt, ayanamsa);
    final s1 = _sunSiderealDeg(endJdTt, ayanamsa);
    final r0 = (s0 / 30.0).floor() % 12;
    final r1 = (s1 / 30.0).floor() % 12;
    if (r0 == r1) return (null, null);

    final targetDeg = r1 * 30.0;
    final roots = CircularRootFinder.findUpwardCrossings(
      angleDegFn: (jd) => _sunSiderealDeg(jd, ayanamsa),
      targetDeg: targetDeg,
      startJd: startJdTt,
      endJd: endJdTt,
      stepDays: 0.25,
    );
    if (roots.isEmpty) return (null, null);
    return (_engine.jdUt1ToUtcDateTime(_engine.ttToUt1(roots.first)), r1 + 1);
  }

  (DateTime?, DateTime?) _findNextTithiInterval(double fromJdTt, int targetTithi1To30) {
    final startDeg = (targetTithi1To30 - 1) * 12.0;
    final endDeg = AstroMath.norm360(targetTithi1To30 * 12.0);
    final curElong = _elongationDeg(fromJdTt);

    // Days until endDeg (if currently inside targetTithi, finds current interval; else next).
    var deltaToEnd = AstroMath.norm360(endDeg - curElong);
    if (deltaToEnd < 0.01) deltaToEnd += 360.0;
    final approxEnd = fromJdTt + (deltaToEnd / 360.0) * 29.530589;

    final endRoots = CircularRootFinder.findUpwardCrossings(
      angleDegFn: _elongationDeg,
      targetDeg: endDeg,
      startJd: approxEnd - 2.5,
      endJd: approxEnd + 2.5,
      stepDays: 0.25,
    );
    if (endRoots.isEmpty) return (null, null);
    final endJd = endRoots.first;

    final startRoots = CircularRootFinder.findUpwardCrossings(
      angleDegFn: _elongationDeg,
      targetDeg: startDeg,
      startJd: endJd - 1.5,
      endJd: endJd,
      stepDays: 0.125,
    );
    if (startRoots.isEmpty) return (null, null);
    return (
      _engine.jdUt1ToUtcDateTime(_engine.ttToUt1(startRoots.last)),
      _engine.jdUt1ToUtcDateTime(_engine.ttToUt1(endJd)),
    );
  }

  double _elongationDeg(double jdTt) {
    final s = _engine.computeState(CelestialBody.sun, jdTt, computeSpeed: false);
    final m = _engine.computeState(CelestialBody.moon, jdTt, computeSpeed: false);
    return AstroMath.norm360(m.eclipticLongitudeDeg - s.eclipticLongitudeDeg);
  }

  double _sunSiderealDeg(double jdTt, AyanamsaSpec ayanamsa) {
    final s = _engine.computeState(CelestialBody.sun, jdTt, computeSpeed: false);
    return ayanamsa.toSiderealLongitude(
      s.eclipticLongitudeDeg,
      jdTt,
      deltaPsiArcsec: s.deltaPsiArcsec,
    );
  }

  double _moonSiderealDeg(double jdTt, AyanamsaSpec ayanamsa) {
    final m = _engine.computeState(CelestialBody.moon, jdTt, computeSpeed: false);
    return ayanamsa.toSiderealLongitude(
      m.eclipticLongitudeDeg,
      jdTt,
      deltaPsiArcsec: m.deltaPsiArcsec,
    );
  }

  double _yogaSumDeg(double jdTt, AyanamsaSpec ayanamsa) {
    final s = _engine.computeState(CelestialBody.sun, jdTt, computeSpeed: false);
    final m = _engine.computeState(CelestialBody.moon, jdTt, computeSpeed: false);
    final ayan = ayanamsa.computeDegrees(jdTt, deltaPsiArcsec: s.deltaPsiArcsec);
    final sSid = AstroMath.norm360(s.eclipticLongitudeDeg - ayan);
    final mSid = AstroMath.norm360(m.eclipticLongitudeDeg - ayan);
    return AstroMath.norm360(sSid + mSid);
  }
}
