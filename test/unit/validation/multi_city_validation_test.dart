import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import 'package:panchangam/calculation/astronomy/ayanamsa_spec.dart';
import 'package:panchangam/calculation/astronomy/de440s_engine.dart';
import 'package:panchangam/calculation/astronomy/horizon_solver.dart';
import 'package:panchangam/calculation/festival_rules/festival_nirnaya_engine.dart';
import 'package:panchangam/calculation/panchangam/panchangam_calculator.dart';
import 'package:panchangam/core/utils/panchangam_formatters.dart';
import 'package:panchangam/domain/entities/convention_registry.dart';
import 'package:panchangam/domain/entities/geo_location.dart';

void main() {
  late DE440sSpkEngine engine;
  late PanchangamCalculator calc;
  late FestivalNirnayaEngine festEngine;

  setUpAll(() {
    tzdata.initializeTimeZones();
    engine = DE440sSpkEngine.openSync('assets/ephemeris/de440s.bsp');
    calc = PanchangamCalculator(engine);
    festEngine = FestivalNirnayaEngine(calc);
  });

  tearDownAll(() {
    engine.close();
  });

  test('Phase 6 Multi-City & Convention Spread Validation (2026)', () {
    final cities = [
      GeoLocation.builtinCities.firstWhere((c) => c.cityNameEn == 'Hyderabad'),
      GeoLocation.builtinCities.firstWhere((c) => c.cityNameEn == 'Vijayawada'),
      GeoLocation.builtinCities.firstWhere((c) => c.cityNameEn == 'Visakhapatnam'),
      GeoLocation.builtinCities.firstWhere((c) => c.cityNameEn == 'Chennai'),
      GeoLocation.builtinCities.firstWhere((c) => c.cityNameEn == 'Bengaluru'),
      GeoLocation.builtinCities.firstWhere((c) => c.cityNameEn == 'Dallas'),
    ];

    final keyDates = [
      DateTime.utc(2026, 1, 14),
      DateTime.utc(2026, 1, 15),
      DateTime.utc(2026, 2, 15),
      DateTime.utc(2026, 3, 19),
      DateTime.utc(2026, 5, 20),
      DateTime.utc(2026, 9, 14),
      DateTime.utc(2026, 10, 20),
      DateTime.utc(2026, 11, 8),
    ];

    const defaultCfg = CalculationConfig();

    for (final city in cities) {
      for (final date in keyDates) {
        final day = calc.computeDay(
          year: date.year,
          month: date.month,
          day: date.day,
          location: city,
          config: defaultCfg,
          includeNextSyzygies: false,
        );
        expect(
          day.astronomy.sunrise.hasEvent,
          isTrue,
          reason: '${city.cityNameEn} ${day.englishCalendar.isoDate}',
        );
        expect(day.astronomy.sunset.hasEvent, isTrue);
        expect(day.tithis, isNotEmpty);
        expect(day.nakshatras, isNotEmpty);
        expect(day.yogas, isNotEmpty);
        expect(day.karanas, isNotEmpty);
      }

      final ugadiDay = calc.computeDay(
        year: 2026,
        month: 3,
        day: 19,
        location: city,
        config: defaultCfg,
        includeNextSyzygies: false,
      );
      final srLocal = PanchangamFormatters.formatTime(
        ugadiDay.astronomy.sunrise.utcDateTime!,
        timezoneId: city.timezoneId,
        use24h: true,
      );
      final fests = festEngine.computeFestivalsForYear(
        year: 2026,
        location: city,
        config: defaultCfg,
      );
      final ugadiFest = fests.firstWhere((f) => f.festivalCode == 'UGADI');
      final deepavaliFest =
          fests.firstWhere((f) => f.festivalCode == 'DEEPAVALI');
      final sankrantiFest =
          fests.firstWhere((f) => f.festivalCode == 'MAKARA_SANKRANTI');

      // ignore: avoid_print
      print(
        'CITY=${city.cityNameEn} (${city.timezoneId}) | '
        '2026-03-19 SR=$srLocal | Udaya=${ugadiDay.teluguCalendar.fullMasaEn} ${ugadiDay.teluguCalendar.udayaTithiEn} | '
        'Sankranti=${sankrantiFest.observanceDateIso} | Ugadi=${ugadiFest.observanceDateIso} | Deepavali=${deepavaliFest.observanceDateIso}',
      );
    }

    // Sunrise convention spread check on Hyderabad 2026-03-19
    final hyd = cities.first;
    final srUpper50 = calc
        .computeDay(
          year: 2026,
          month: 3,
          day: 19,
          location: hyd,
          config: const CalculationConfig(
            sunriseConvention: SunriseConvention.upperLimbStd,
          ),
          includeNextSyzygies: false,
        )
        .astronomy
        .sunrise
        .utcDateTime!;
    final srImd47 = calc
        .computeDay(
          year: 2026,
          month: 3,
          day: 19,
          location: hyd,
          config: const CalculationConfig(
            sunriseConvention: SunriseConvention.imdRashtriya47,
          ),
          includeNextSyzygies: false,
        )
        .astronomy
        .sunrise
        .utcDateTime!;
    final srCenterGeo = calc
        .computeDay(
          year: 2026,
          month: 3,
          day: 19,
          location: hyd,
          config: const CalculationConfig(
            sunriseConvention: SunriseConvention.centreGeometric,
          ),
          includeNextSyzygies: false,
        )
        .astronomy
        .sunrise
        .utcDateTime!;

    final diffImdS = srImd47.difference(srUpper50).inSeconds;
    final diffGeoS = srCenterGeo.difference(srUpper50).inSeconds;
    expect(diffImdS, inInclusiveRange(8, 20));
    expect(diffGeoS, inInclusiveRange(180, 240));

    // Ayanamsa spread on Makara Sankramana 2026
    final trueSank = calc
        .computeDay(
          year: 2026,
          month: 1,
          day: 14,
          location: hyd,
          config: const CalculationConfig(ayanamsaSpec: AyanamsaSpec.lahiriTrue),
          includeNextSyzygies: false,
        )
        .astronomy
        .sankramanaOnDateUtc!;
    final meanSank = calc
        .computeDay(
          year: 2026,
          month: 1,
          day: 14,
          location: hyd,
          config: const CalculationConfig(ayanamsaSpec: AyanamsaSpec.lahiriMean),
          includeNextSyzygies: false,
        )
        .astronomy
        .sankramanaOnDateUtc!;
    // ignore: avoid_print
    print(
      'SPREADS (Hyderabad): Sunrise IMD(-47\') vs Std(-50\') = +${diffImdS}s | '
      'CenterGeo(0°) vs Std(-50\') = +${diffGeoS}s | '
      'Makara Sankramana 2026 LAHIRI_TRUE=${trueSank.toIso8601String()} vs LAHIRI_MEAN=${meanSank.toIso8601String()} '
      '(diff=${trueSank.difference(meanSank).inSeconds}s)',
    );
  });
}
