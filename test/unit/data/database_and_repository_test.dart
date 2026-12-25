import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:panchangam/calculation/astronomy/calculation_isolate.dart';
import 'package:panchangam/data/database/app_database.dart';
import 'package:panchangam/data/repositories/panchangam_repository.dart';
import 'package:panchangam/domain/entities/convention_registry.dart';
import 'package:panchangam/domain/entities/geo_location.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

void main() {
  const bspPath = 'assets/ephemeris/de440s.bsp';

  late AppDatabase db;
  late CalculationIsolate worker;
  late PanchangamRepository repo;

  setUpAll(() async {
    tzdata.initializeTimeZones();
    worker = await CalculationIsolate.spawn(de440sPath: bspPath);
  });

  tearDownAll(() {
    worker.dispose();
  });

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = PanchangamRepository(db: db, worker: worker);
  });

  tearDown(() async {
    await db.close();
  });

  group('Phase 3: Drift SQLite Schema Integrity & Revision 2.1 Fixes', () {
    test('seeds all bilingual master tables, cities (Hyderabad default), and uniform Tuesday abbrev', () async {
      expect((await db.select(db.samvatsaras).get()).length, equals(60));
      expect((await db.select(db.teluguMonths).get()).length, equals(12));
      expect((await db.select(db.tithis).get()).length, equals(30));
      expect((await db.select(db.nakshatras).get()).length, equals(27));
      expect((await db.select(db.yogas).get()).length, equals(27));
      expect((await db.select(db.karanas).get()).length, equals(11));
      expect((await db.select(db.rashis).get()).length, equals(12));

      final vaarams = await db.select(db.vaarams).get();
      expect(vaarams.length, equals(7));
      // F-14 verified: Tuesday uses uniform 1-syllable 'మం'
      final tuesday = vaarams.firstWhere((v) => v.weekdayIso == DateTime.tuesday);
      expect(tuesday.abbrevTe, equals('మం'));

      final locs = await repo.getAllLocations();
      expect(locs.length, equals(GeoLocation.builtinCities.length));
      expect(locs.firstWhere((l) => l.id == 1).cityNameEn, equals('Hyderabad'));
    });

    test('F-08 Fix 1: co-occurring same-date national_holidays do not collide on UNIQUE key', () async {
      final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
      await db.into(db.nationalHolidays).insert(
            NationalHolidaysCompanion.insert(
              holidayDate: '2026-01-14',
              notificationYear: 2026,
              nameEn: 'Makara Sankranti',
              nameTe: 'మకర సంక్రాంతి',
              category: 'CENTRAL_RESTRICTED',
              regionScope: 'ALL_INDIA',
              notificationSource: 'Test DoPT',
              lastUpdatedUtcMs: nowMs,
            ),
          );
      await db.into(db.nationalHolidays).insert(
            NationalHolidaysCompanion.insert(
              holidayDate: '2026-01-14',
              notificationYear: 2026,
              nameEn: 'Pongal',
              nameTe: 'పొంగల్',
              category: 'CENTRAL_RESTRICTED',
              regionScope: 'ALL_INDIA',
              notificationSource: 'Test DoPT',
              lastUpdatedUtcMs: nowMs,
            ),
          );
      final rows = await (db.select(db.nationalHolidays)
            ..where((t) => t.holidayDate.equals('2026-01-14')))
          .get();
      expect(rows.length, equals(2));
    });

    test('F-08 Fix 2: astro_event_cache deduplicates geocentric events via non-null NONE sentinel', () async {
      await db.upsertAstroEvent(
        engineVersion: '1.0.0',
        kind: 'NEW_MOON',
        utcMs: 1773883408000,
        payloadJson: '{"a":1}',
      );
      await db.upsertAstroEvent(
        engineVersion: '1.0.0',
        kind: 'NEW_MOON',
        utcMs: 1773883408000,
        payloadJson: '{"a":2}',
      );
      final rows = await db.select(db.astroEventCache).get();
      expect(rows.length, equals(1));
      expect(rows.first.ayanamsaSpecId, equals('NONE'));
      expect(rows.first.payloadJson, equals('{"a":2}'));
    });

    test('F-08 Fix 3: deleting custom location referenced by calculation_profiles succeeds (ON DELETE SET NULL)', () async {
      final custom = await repo.addCustomLocation(
        cityNameEn: 'My Village',
        cityNameTe: 'మా ఊరు',
        stateRegionEn: 'Andhra Pradesh',
        countryCode: 'IN',
        latitude: 16.80,
        longitude: 81.10,
        elevationM: 20.0,
        timezoneId: 'Asia/Kolkata',
      );
      // Persist day cache & calculation_profile referencing custom.id
      await repo.getDailyPanchangam(
        date: DateTime.utc(2026, 3, 19),
        location: custom,
        config: const CalculationConfig(),
        stateScope: StateHolidayScope.both,
      );
      // Deleting custom location must NOT fail under PRAGMA foreign_keys = ON!
      await repo.deleteCustomLocation(custom.id);
      final profiles = await db.select(db.calculationProfiles).get();
      expect(profiles, isNotEmpty);
      expect(profiles.first.locationId, isNull);
    });

    test('F-07 Fix: supports Telangana (TG), Andhra Pradesh (AP), and BOTH regional holiday filters', () async {
      final tgOnly = await repo.getHolidaysForYear(
        year: 2026,
        stateScope: StateHolidayScope.telangana,
      );
      final apOnly = await repo.getHolidaysForYear(
        year: 2026,
        stateScope: StateHolidayScope.andhraPradesh,
      );
      final both = await repo.getHolidaysForYear(
        year: 2026,
        stateScope: StateHolidayScope.both,
      );

      expect(tgOnly.any((h) => h.stateCode == 'TG'), isTrue);
      expect(tgOnly.any((h) => h.stateCode == 'AP'), isFalse);
      expect(apOnly.any((h) => h.stateCode == 'AP'), isTrue);
      expect(apOnly.any((h) => h.stateCode == 'TG'), isFalse);
      expect(both.any((h) => h.stateCode == 'TG'), isTrue);
      expect(both.any((h) => h.stateCode == 'AP'), isTrue);
    });

    test('Preferences persist and reload cleanly (incl. Smarta/Vaishnava, DayLabelPolicy, StateScope)', () async {
      final initial = await repo.loadPreferences();
      final updated = initial.copyWith(
        languageMode: LanguageDisplayMode.telugu,
        stateHolidayScope: StateHolidayScope.andhraPradesh,
        calculationConfig: initial.calculationConfig.copyWith(
          festivalTradition: FestivalTradition.vaishnava,
          dayLabelPolicy: DayLabelPolicy.madhyahna,
        ),
      );
      await repo.savePreferences(updated);
      final reloaded = await repo.loadPreferences();
      expect(reloaded.languageMode, equals(LanguageDisplayMode.telugu));
      expect(reloaded.stateHolidayScope, equals(StateHolidayScope.andhraPradesh));
      expect(reloaded.calculationConfig.festivalTradition, equals(FestivalTradition.vaishnava));
      expect(reloaded.calculationConfig.dayLabelPolicy, equals(DayLabelPolicy.madhyahna));
    });
  });
}
