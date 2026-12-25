import 'package:flutter_test/flutter_test.dart';
import 'package:panchangam/calculation/astronomy/ayanamsa_spec.dart';
import 'package:panchangam/calculation/astronomy/calculation_isolate.dart';
import 'package:panchangam/calculation/astronomy/de440s_engine.dart';
import 'package:panchangam/calculation/data/telugu_master_data.dart';
import 'package:panchangam/calculation/festival_rules/festival_nirnaya_engine.dart';
import 'package:panchangam/calculation/lunar_calendar/samvatsara_calculator.dart';
import 'package:panchangam/calculation/muhurtham/muhurtham_calculator.dart';
import 'package:panchangam/calculation/panchangam/panchangam_calculator.dart';
import 'package:panchangam/domain/entities/convention_registry.dart';
import 'package:panchangam/domain/entities/geo_location.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

void main() {
  const bspPath = 'assets/ephemeris/de440s.bsp';

  late DE440sSpkEngine engine;
  late PanchangamCalculator calc;
  late FestivalNirnayaEngine festEngine;

  setUpAll(() {
    tzdata.initializeTimeZones();
    engine = DE440sSpkEngine.openSync(bspPath);
    calc = PanchangamCalculator(engine);
    festEngine = FestivalNirnayaEngine(calc);
  });

  tearDownAll(() {
    engine.close();
  });

  group('Phase 2: Ugadi 2026 Kshaya Pratipada, Samvatsara & Amanta Calendar', () {
    test('Ugadi 2026 (2026-03-19 Hyderabad): Kshaya Pratipada handled without Chaitra Amavasya bug', () {
      const hyd = GeoLocation.hyderabad;
      const cfg = CalculationConfig();

      final mar18 = calc.computeDay(year: 2026, month: 3, day: 18, location: hyd, config: cfg);
      final mar19 = calc.computeDay(year: 2026, month: 3, day: 19, location: hyd, config: cfg);
      final mar20 = calc.computeDay(year: 2026, month: 3, day: 20, location: hyd, config: cfg);

      // Samvatsara rollover: Vishwavasu (39) -> Parabhava (40)
      expect(mar18.teluguCalendar.samvatsaraIndex, equals(39));
      expect(mar18.teluguCalendar.samvatsaraEn, equals('Vishwavasu'));
      expect(mar20.teluguCalendar.samvatsaraIndex, equals(40));
      expect(mar20.teluguCalendar.samvatsaraEn, equals('Parabhava'));
      expect(mar20.teluguCalendar.teluguMonthIndex, equals(1)); // Chaitram
      expect(mar20.teluguCalendar.udayaTithiIndex, equals(2)); // Shukla Vidiya (Pratipada was Kshaya!)

      // On Mar 19 at Sunrise (UDAYA policy), it is Phalguna Amavasya (NEVER "Chaitra Amavasya"!)
      expect(mar19.teluguCalendar.teluguMonthIndex, equals(12)); // Phalgunam
      expect(mar19.teluguCalendar.udayaTithiIndex, equals(30)); // Amavasya
      expect(mar19.teluguCalendar.intraDayTransitionNoteEn, contains('Chaitram'));
      expect(mar19.teluguCalendar.intraDayTransitionNoteEn, contains('Parabhava'));

      // Pratipada span on Mar 19 is marked Kshaya (starts ~06:53:28 IST, ends ~04:52:48 IST next day)
      final p1 = mar19.tithis.firstWhere((t) => t.index == 1);
      expect(p1.isKshaya, isTrue);

      // Ugadi festival MUST resolve to 2026-03-19!
      final fests19 = festEngine.computeFestivalsForDay(
        today: mar19,
        yesterday: mar18,
        tomorrow: mar20,
        location: hyd,
        config: cfg,
      );
      expect(fests19.any((f) => f.festivalCode == 'UGADI'), isTrue);

      // Ugadi must NOT fire on Mar 20
      final fests20 = festEngine.computeFestivalsForDay(
        today: mar20,
        yesterday: mar19,
        location: hyd,
        config: cfg,
      );
      expect(fests20.any((f) => f.festivalCode == 'UGADI'), isFalse);
    });

    test('Adhika Jyeshtha 2026 & Nija Jyeshtha 2026 (verifies corrected Amanta formula)', () {
      const hyd = GeoLocation.hyderabad;
      const cfg = CalculationConfig();

      final adhika = calc.computeDay(year: 2026, month: 5, day: 25, location: hyd, config: cfg);
      expect(adhika.teluguCalendar.teluguMonthIndex, equals(3)); // Jyeshtham
      expect(adhika.teluguCalendar.teluguMonthEn, equals('Jyeshtham'));
      expect(adhika.teluguCalendar.isAdhikaMasam, isTrue);
      expect(adhika.teluguCalendar.isKshayaMasam, isFalse);

      final nija = calc.computeDay(year: 2026, month: 6, day: 25, location: hyd, config: cfg);
      expect(nija.teluguCalendar.teluguMonthIndex, equals(3)); // Nija Jyeshtham
      expect(nija.teluguCalendar.isAdhikaMasam, isFalse);
    });

    test('Historical Kshaya Masam 1982-1983 detected with dual Yugma month metadata', () {
      const hyd = GeoLocation.hyderabad;
      const cfg = CalculationConfig();

      // In 1982-1983 (Shaka 1904), the lunation Jan 14 - Feb 13, 1983 contained BOTH
      // Makara Sankramana (Jan 14) and Kumbha Sankramana (Feb 13) -> Kshaya Masam!
      var foundKshaya = false;
      for (var d = 15; d <= 31; d++) {
        final day = calc.computeDay(
          year: 1983,
          month: 1,
          day: d,
          location: hyd,
          config: cfg,
          includeNextSyzygies: false,
        );
        if (day.teluguCalendar.isKshayaMasam) {
          foundKshaya = true;
          expect(day.teluguCalendar.secondaryTeluguMonthIndex, isNotNull);
          break;
        }
      }
      expect(foundKshaya, isTrue, reason: '1983-01 lunation is a famous historical Kshaya Masam');
    });

    test('60-Year Samvatsara arithmetic anchors and 60->1 wrap', () {
      expect(SamvatsaraCalculator.fromUgadiYear(1987).cycleIndex, equals(1)); // Prabhava
      expect(SamvatsaraCalculator.fromUgadiYear(2025).cycleIndex, equals(39)); // Vishwavasu
      expect(SamvatsaraCalculator.fromUgadiYear(2026).cycleIndex, equals(40)); // Parabhava
      expect(SamvatsaraCalculator.fromUgadiYear(2046).cycleIndex, equals(60)); // Akshaya
      expect(SamvatsaraCalculator.fromUgadiYear(2047).cycleIndex, equals(1)); // Prabhava
    });

    test('Tithi & Karana transitions are Ayanamsa-invariant; Karana 60 half-tithi mapping valid', () {
      const hyd = GeoLocation.hyderabad;
      final lahiri = calc.computeDay(
        year: 2026,
        month: 8,
        day: 15,
        location: hyd,
        config: const CalculationConfig(ayanamsaSpec: AyanamsaSpec.lahiriTrue),
        includeNextSyzygies: false,
      );
      final raman = calc.computeDay(
        year: 2026,
        month: 8,
        day: 15,
        location: hyd,
        config: const CalculationConfig(ayanamsaSpec: AyanamsaSpec.raman),
        includeNextSyzygies: false,
      );

      expect(lahiri.tithis.first.index, equals(raman.tithis.first.index));
      expect(
        lahiri.tithis.first.endUtc.difference(raman.tithis.first.endUtc).inMilliseconds.abs(),
        lessThan(100),
      );

      // Verify full 60 half-tithi Karana mapping.
      expect(TeluguMasterData.karanaTypeFromHalfTithi(1), equals(11)); // Kimstughna
      expect(TeluguMasterData.karanaTypeFromHalfTithi(2), equals(1)); // Bava
      expect(TeluguMasterData.karanaTypeFromHalfTithi(57), equals(7)); // Vishti
      expect(TeluguMasterData.karanaTypeFromHalfTithi(58), equals(8)); // Shakuni
      expect(TeluguMasterData.karanaTypeFromHalfTithi(59), equals(9)); // Chatushpada
      expect(TeluguMasterData.karanaTypeFromHalfTithi(60), equals(10)); // Nagava
    });
  });

  group('Phase 3: Muhurthams, Makara Sankranti Rule Packs & Major Festivals', () {
    test('Makara Sankranti 2026 supports both Telugu Punya Kala (Jan 15) and Sunset Cutoff (Jan 14)', () {
      const hyd = GeoLocation.hyderabad;
      const punyaCfg = CalculationConfig(sankrantiRulePack: SankrantiRulePack.teluguPunyaKala);
      const sunsetCfg = CalculationConfig(sankrantiRulePack: SankrantiRulePack.sunsetCutoff);

      final jan14P = calc.computeDay(year: 2026, month: 1, day: 14, location: hyd, config: punyaCfg, includeNextSyzygies: false);
      final jan15P = calc.computeDay(year: 2026, month: 1, day: 15, location: hyd, config: punyaCfg, includeNextSyzygies: false);
      expect(jan14P.astronomy.sankramanaRashiIndex, equals(10)); // Makara Sankramana on Jan 14 afternoon

      final f14P = festEngine.computeFestivalsForDay(today: jan14P, location: hyd, config: punyaCfg);
      final f15P = festEngine.computeFestivalsForDay(today: jan15P, location: hyd, config: punyaCfg);
      expect(f14P.any((f) => f.festivalCode == 'BHOGI'), isTrue);
      expect(f15P.any((f) => f.festivalCode == 'MAKARA_SANKRANTI'), isTrue);

      final jan14S = calc.computeDay(year: 2026, month: 1, day: 14, location: hyd, config: sunsetCfg, includeNextSyzygies: false);
      final f14S = festEngine.computeFestivalsForDay(today: jan14S, location: hyd, config: sunsetCfg);
      expect(f14S.any((f) => f.festivalCode == 'MAKARA_SANKRANTI'), isTrue);
    });

    test('Full year 2026 major Telugu festivals resolve cleanly', () {
      const hyd = GeoLocation.hyderabad;
      const cfg = CalculationConfig();
      final fests2026 = festEngine.computeFestivalsForYear(
        year: 2026,
        location: hyd,
        config: cfg,
      );

      final byCode = {for (final f in fests2026) f.festivalCode: f.observanceDateIso};
      // ignore: avoid_print
      print('2026 Major Telugu Festivals (Hyderabad): $byCode');

      expect(byCode['UGADI'], equals('2026-03-19'));
      expect(byCode['MAHA_SHIVARATRI'], isNotNull);
      expect(byCode['SRI_RAMA_NAVAMI'], isNotNull);
      expect(byCode['VINAYAKA_CHAVITHI'], isNotNull);
      expect(byCode['VIJAYADASHAMI'], isNotNull);
      expect(byCode['DEEPAVALI'], isNotNull);
      expect(byCode['KARTHIKA_POURNAMI'], isNotNull);
      expect(byCode['ATLA_TADDI'], isNotNull);
      expect(byCode['VARALAKSHMI_VRATAM'], isNotNull);
    });

    test('MuhurthamCalculator computes all daily windows + Tuesday night Durmuhurtham + Abhijit Wed note', () {
      const hyd = GeoLocation.hyderabad;
      const cfg = CalculationConfig();
      // 2026-03-24 is a Tuesday; 2026-03-25 is a Wednesday.
      final tue = calc.computeDay(year: 2026, month: 3, day: 24, location: hyd, config: cfg, includeNextSyzygies: false);
      final tuePrevSs = calc.computePreviousDaySunsetUtc(year: 2026, month: 3, day: 24, location: hyd, config: cfg);
      final tueMuh = MuhurthamCalculator.computeForDay(day: tue, previousDaySunsetUtc: tuePrevSs);

      expect(tueMuh.any((m) => m.id == 'brahma_muhurtham'), isTrue);
      expect(tueMuh.any((m) => m.id == 'rahu_kalam'), isTrue);
      expect(tueMuh.any((m) => m.id == 'yamagandam'), isTrue);
      expect(tueMuh.any((m) => m.id == 'gulika_kalam'), isTrue);
      expect(tueMuh.any((m) => m.id == 'durmuhurtham_night'), isTrue);
      expect(tueMuh.any((m) => m.id == 'pradosha_kalam'), isTrue);
      expect(tueMuh.any((m) => m.id == 'nishita_kalam'), isTrue);

      final wed = calc.computeDay(year: 2026, month: 3, day: 25, location: hyd, config: cfg, includeNextSyzygies: false);
      final wedMuh = MuhurthamCalculator.computeForDay(day: wed);
      final wedAbhijit = wedMuh.firstWhere((m) => m.id == 'abhijit_muhurtham');
      expect(wedAbhijit.isAuspicious, isFalse);
    });

    test('Multi-city Sunrise gradient (Visakhapatnam -> Hyderabad -> Bengaluru) & Dallas diaspora DST', () {
      const cfg = CalculationConfig();
      final vizag = GeoLocation.builtinCities.firstWhere((c) => c.cityNameEn == 'Visakhapatnam');
      const hyd = GeoLocation.hyderabad;
      final blr = GeoLocation.builtinCities.firstWhere((c) => c.cityNameEn == 'Bengaluru');
      final dallas = GeoLocation.builtinCities.firstWhere((c) => c.cityNameEn == 'Dallas');

      final dVizag = calc.computeDay(year: 2026, month: 3, day: 21, location: vizag, config: cfg, includeNextSyzygies: false);
      final dHyd = calc.computeDay(year: 2026, month: 3, day: 21, location: hyd, config: cfg, includeNextSyzygies: false);
      final dBlr = calc.computeDay(year: 2026, month: 3, day: 21, location: blr, config: cfg, includeNextSyzygies: false);
      final dDallas = calc.computeDay(year: 2026, month: 6, day: 21, location: dallas, config: cfg, includeNextSyzygies: false);

      // Easternmost city (Visakhapatnam 83.2°E) sees sunrise earlier than Hyderabad (78.5°E) and Bengaluru (77.6°E).
      expect(dVizag.astronomy.sunrise.utcDateTime!.isBefore(dHyd.astronomy.sunrise.utcDateTime!), isTrue);
      expect(dHyd.astronomy.sunrise.utcDateTime!.isBefore(dBlr.astronomy.sunrise.utcDateTime!), isTrue);
      expect(dDallas.astronomy.sunrise.hasEvent, isTrue);
    });

    test('CalculationIsolate computes full day and 31-day March 2026 month grid cleanly off main thread', () async {
      final worker = await CalculationIsolate.spawn(de440sPath: bspPath);
      try {
        final swDay = Stopwatch()..start();
        final fullDay = await worker.computeFullDay(
          year: 2026,
          month: 3,
          day: 19,
          location: GeoLocation.hyderabad,
          config: const CalculationConfig(),
        );
        swDay.stop();

        final swMonth = Stopwatch()..start();
        final month = await worker.computeMonthSummaries(
          year: 2026,
          month: 3,
          location: GeoLocation.hyderabad,
          config: const CalculationConfig(),
          nationalHolidayDates: const {'2026-01-26', '2026-08-15', '2026-10-02'},
          stateHolidayDates: const {},
        );
        swMonth.stop();

        // ignore: avoid_print
        print(
          'ISOLATE BENCHMARK (JIT VM): Full Day=${swDay.elapsedMilliseconds} ms | '
          '31-day Month Grid=${swMonth.elapsedMilliseconds} ms',
        );

        expect(fullDay.festivals.any((f) => f.festivalCode == 'UGADI'), isTrue);
        expect(fullDay.muhurthams, isNotEmpty);
        expect(month.length, equals(31));
        expect(month[18].hasFestival, isTrue); // March 19 = Ugadi
      } finally {
        worker.dispose();
      }
    });
  });
}
