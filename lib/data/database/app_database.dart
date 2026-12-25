import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../../calculation/data/telugu_master_data.dart';
import '../../domain/entities/geo_location.dart';
import '../datasources/holiday_seed_data.dart';

part 'app_database.g.dart';

// ---- Master Bilingual Display Tables (Calculation never reads SQLite) ----

class Samvatsaras extends Table {
  IntColumn get cycleIndex => integer()();
  TextColumn get nameTe => text().unique()();
  TextColumn get nameEn => text().unique()();

  @override
  Set<Column<Object>> get primaryKey => {cycleIndex};
}

class Ruthuvus extends Table {
  IntColumn get ruthuvuIndex => integer()();
  TextColumn get nameTe => text()();
  TextColumn get nameEn => text()();
  TextColumn get seasonMeaningEn => text()();

  @override
  Set<Column<Object>> get primaryKey => {ruthuvuIndex};
}

class Ayanas extends Table {
  IntColumn get ayanaIndex => integer()();
  TextColumn get nameTe => text()();
  TextColumn get nameEn => text()();

  @override
  Set<Column<Object>> get primaryKey => {ayanaIndex};
}

class TeluguMonths extends Table {
  IntColumn get monthIndex => integer()();
  TextColumn get nameTe => text().unique()();
  TextColumn get nameEn => text().unique()();
  IntColumn get ruthuvuIndex => integer().references(Ruthuvus, #ruthuvuIndex)();

  @override
  Set<Column<Object>> get primaryKey => {monthIndex};
}

class Tithis extends Table {
  IntColumn get tithiIndex => integer()();
  TextColumn get paksha => text()();
  IntColumn get pakshaDay => integer()();
  TextColumn get nameTe => text()();
  TextColumn get nameEn => text()();
  TextColumn get abbrevTe => text()();
  TextColumn get tithiClass => text()();

  @override
  Set<Column<Object>> get primaryKey => {tithiIndex};
}

class Nakshatras extends Table {
  IntColumn get nakshatraIndex => integer()();
  TextColumn get nameTe => text().unique()();
  TextColumn get nameEn => text().unique()();
  RealColumn get startDeg => real()();
  RealColumn get endDeg => real()();
  // Nullable read-only display copies (Revision 2.1: calculation owns constants in Dart)
  RealColumn get varjyamOffsetGhatis => real().nullable()();
  RealColumn get varjyamSecondaryOffsetGhatis => real().nullable()();
  RealColumn get amritaOffsetGhatis => real().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {nakshatraIndex};
}

class Yogas extends Table {
  IntColumn get yogaIndex => integer()();
  TextColumn get nameTe => text().unique()();
  TextColumn get nameEn => text().unique()();
  TextColumn get auspiciousness => text()();

  @override
  Set<Column<Object>> get primaryKey => {yogaIndex};
}

class Karanas extends Table {
  IntColumn get karanaIndex => integer()();
  TextColumn get karanaKind => text()();
  IntColumn get charaCycleOrder => integer().nullable()();
  TextColumn get nameTe => text().unique()();
  TextColumn get nameEn => text().unique()();

  @override
  Set<Column<Object>> get primaryKey => {karanaIndex};
}

class Vaarams extends Table {
  IntColumn get weekdayIso => integer()();
  TextColumn get nameTe => text()();
  TextColumn get sanskritNameTe => text()();
  TextColumn get nameEn => text()();
  TextColumn get abbrevTe => text()();
  IntColumn get rahuOctant => integer()();
  IntColumn get yamaOctant => integer()();
  IntColumn get gulikaOctant => integer()();
  TextColumn get durmuhurthamSlotsJson => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {weekdayIso};
}

class Rashis extends Table {
  IntColumn get rashiIndex => integer()();
  TextColumn get nameTe => text().unique()();
  TextColumn get nameEn => text().unique()();
  TextColumn get sankramanaNameTe => text()();
  TextColumn get sankramanaNameEn => text()();
  RealColumn get startDeg => real()();
  RealColumn get endDeg => real()();

  @override
  Set<Column<Object>> get primaryKey => {rashiIndex};
}

// ---- Festivals & Official Government Holidays ----

class FestivalDefinitions extends Table {
  TextColumn get festivalCode => text()();
  TextColumn get nameTe => text()();
  TextColumn get nameEn => text()();
  TextColumn get shortDescTe => text()();
  TextColumn get shortDescEn => text()();
  TextColumn get category => text()();
  TextColumn get regionalApplicability => text()();
  BoolColumn get isMajor => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {festivalCode};
}

class FestivalCalculationRules extends Table {
  IntColumn get ruleId => integer().autoIncrement()();
  TextColumn get festivalCode =>
      text().references(FestivalDefinitions, #festivalCode)();
  TextColumn get calendarConvention => text().withDefault(const Constant('AMANTA'))();
  TextColumn get festivalTradition => text().withDefault(const Constant('ALL'))();
  TextColumn get ruleType => text()();
  IntColumn get targetMonthIndex => integer().nullable()();
  IntColumn get targetTithiIndex => integer().nullable()();
  TextColumn get kalaVyapti => text().nullable()();
  TextColumn get adhikaMasamPolicy => text().withDefault(const Constant('NIJA_ONLY'))();
  TextColumn get extraParamsJson => text().nullable()();
}

class FestivalOccurrences extends Table {
  IntColumn get occurrenceId => integer().autoIncrement()();
  TextColumn get festivalCode => text()();
  IntColumn get profileId => integer().references(CalculationProfiles, #profileId, onDelete: KeyAction.cascade)();
  IntColumn get gregorianYear => integer()();
  TextColumn get observanceDate => text()();
  IntColumn get pujaStartUtcMs => integer().nullable()();
  IntColumn get pujaEndUtcMs => integer().nullable()();
  BoolColumn get isBorderline => boolean().withDefault(const Constant(false))();
  TextColumn get nirnayaExplanation => text()();
  IntColumn get computedAtUtcMs => integer()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {festivalCode, profileId, observanceDate},
      ];
}

class NationalHolidays extends Table {
  IntColumn get holidayId => integer().autoIncrement()();
  TextColumn get holidayDate => text()();
  IntColumn get notificationYear => integer()();
  TextColumn get nameEn => text()();
  TextColumn get nameTe => text()();
  TextColumn get category => text()(); // NATIONAL | CENTRAL_GAZETTED | CENTRAL_RESTRICTED
  TextColumn get regionScope => text()(); // ALL_INDIA | HYDERABAD_CGEWCC
  TextColumn get notificationSource => text()();
  BoolColumn get isMoonSightingDependent => boolean().withDefault(const Constant(false))();
  TextColumn get sourceUrl => text().nullable()();
  IntColumn get sourceRetrievedUtcMs => integer().nullable()();
  TextColumn get verificationStatus => text().withDefault(const Constant('UNVERIFIED'))();
  IntColumn get lastUpdatedUtcMs => integer()();

  // Fixed in Revision 2.1 (F-08): includes nameEn so same-date DoPT holidays never collide!
  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {holidayDate, category, regionScope, nameEn},
      ];
}

class StateHolidays extends Table {
  IntColumn get holidayId => integer().autoIncrement()();
  TextColumn get holidayDate => text()();
  IntColumn get notificationYear => integer()();
  TextColumn get stateCode => text()(); // TG | AP
  TextColumn get stateName => text()();
  TextColumn get nameEn => text()();
  TextColumn get nameTe => text()();
  TextColumn get category => text()(); // STATE_GENERAL | STATE_OPTIONAL | BANK_NI_ACT
  TextColumn get notificationSource => text()();
  BoolColumn get isMoonSightingDependent => boolean().withDefault(const Constant(false))();
  TextColumn get sourceUrl => text().nullable()();
  IntColumn get sourceRetrievedUtcMs => integer().nullable()();
  TextColumn get verificationStatus => text().withDefault(const Constant('UNVERIFIED'))();
  IntColumn get lastUpdatedUtcMs => integer()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {holidayDate, stateCode, category, nameEn},
      ];
}

// ---- Locations, Preferences & Two-Level Astronomical Cache ----

class Locations extends Table {
  IntColumn get locationId => integer().autoIncrement()();
  TextColumn get cityNameEn => text()();
  TextColumn get cityNameTe => text()();
  TextColumn get stateRegionEn => text()();
  TextColumn get stateRegionTe => text()();
  TextColumn get countryCode => text()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  RealColumn get elevationM => real().withDefault(const Constant(0.0))();
  TextColumn get timezoneId => text()();
  BoolColumn get isBuiltin => boolean().withDefault(const Constant(false))();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  IntColumn get createdAtUtcMs => integer()();
}

class UserPreferences extends Table {
  IntColumn get singletonId => integer().withDefault(const Constant(1))();
  TextColumn get languageMode => text().withDefault(const Constant('BOTH'))();
  IntColumn get activeLocationId => integer().references(Locations, #locationId)();
  TextColumn get selectedStateCode => text().withDefault(const Constant('BOTH'))();
  TextColumn get calculationTradition => text().withDefault(const Constant('DRIK_GANITA'))();
  TextColumn get ayanamsaSpecId => text().withDefault(const Constant('LAHIRI_TRUE@1'))();
  TextColumn get sunriseConvention => text().withDefault(const Constant('UPPER_LIMB_STD'))();
  BoolColumn get observerElevationDipEnabled => boolean().withDefault(const Constant(false))();
  TextColumn get dayLabelPolicy => text().withDefault(const Constant('UDAYA'))();
  TextColumn get monthNaming => text().withDefault(const Constant('AMANTA'))();
  TextColumn get samvatsaraScheme => text().withDefault(const Constant('ARITHMETIC_SHAKA'))();
  TextColumn get ayanaScheme => text().withDefault(const Constant('NIRAYANA_SANKRAMANA'))();
  TextColumn get ruthuvuScheme => text().withDefault(const Constant('LUNAR_TELUGU'))();
  TextColumn get festivalTradition => text().withDefault(const Constant('SMARTA'))();
  TextColumn get sankrantiRulePack => text().withDefault(const Constant('TELUGU_PUNYA_KALA@1'))();
  TextColumn get themeMode => text().withDefault(const Constant('SYSTEM'))();
  BoolColumn get use24hFormat => boolean().withDefault(const Constant(false))();
  BoolColumn get notificationsEnabled => boolean().withDefault(const Constant(false))();
  IntColumn get updatedAtUtcMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => {singletonId};
}

class CalculationProfiles extends Table {
  IntColumn get profileId => integer().autoIncrement()();
  TextColumn get profileKey => text().unique()();
  TextColumn get engineId => text()();
  TextColumn get engineVersion => text()();
  TextColumn get ayanamsaSpecId => text()();
  TextColumn get sunriseConvention => text()();
  RealColumn get observerElevationMUsed => real().withDefault(const Constant(0.0))();
  TextColumn get dayLabelPolicy => text()();
  TextColumn get monthNaming => text()();
  TextColumn get samvatsaraScheme => text()();
  TextColumn get ayanaScheme => text()();
  TextColumn get ruthuvuScheme => text()();
  TextColumn get festivalTradition => text()();
  // Fixed in Revision 2.1 (F-08): nullable ON DELETE SET NULL so custom location deletes never fail.
  IntColumn get locationId =>
      integer().nullable().references(Locations, #locationId, onDelete: KeyAction.setNull)();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  TextColumn get timezoneId => text()();
  TextColumn get tzdataVersion => text()();
  IntColumn get createdAtUtcMs => integer()();
}

class AstroEventCache extends Table {
  TextColumn get engineVersion => text()();
  // Fixed in Revision 2.1 (F-08): non-null sentinel 'NONE' for geocentric events (avoids SQLite NULL != NULL).
  TextColumn get ayanamsaSpecId => text().withDefault(const Constant('NONE'))();
  TextColumn get kind => text()(); // NEW_MOON | FULL_MOON | SANKRAMANA
  IntColumn get utcMs => integer()();
  TextColumn get payloadJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {engineVersion, ayanamsaSpecId, kind, utcMs};
}

class DayCache extends Table {
  IntColumn get profileId =>
      integer().references(CalculationProfiles, #profileId, onDelete: KeyAction.cascade)();
  TextColumn get gregorianDate => text()();
  IntColumn get epochDay => integer()();
  IntColumn get samvatsaraIndex => integer()();
  IntColumn get teluguMonthIndex => integer()();
  IntColumn get secondaryTeluguMonthIndex => integer().nullable()();
  BoolColumn get isAdhikaMasam => boolean()();
  BoolColumn get isKshayaMasam => boolean()();
  IntColumn get udayaTithiIndex => integer()();
  IntColumn get udayaNakshatraIndex => integer()();
  BoolColumn get isPournami => boolean()();
  BoolColumn get isAmavasya => boolean()();
  IntColumn get sankramanaRashiIndex => integer().nullable()();
  IntColumn get sunriseUtcMs => integer().nullable()();
  IntColumn get sunsetUtcMs => integer().nullable()();
  IntColumn get borderlineFlags => integer().withDefault(const Constant(0))();
  RealColumn get deltaTUncertaintyS => real().withDefault(const Constant(0.1))();
  TextColumn get payloadJson => text()();
  IntColumn get calculatedAtUtcMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => {profileId, gregorianDate};
}

class DatasetVersions extends Table {
  TextColumn get datasetId => text()();
  TextColumn get schemaVersion => text()();
  TextColumn get contentVersion => text()();
  TextColumn get sha256Hex => text()();
  TextColumn get signatureHex => text().nullable()();
  IntColumn get appliedAtUtcMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => {datasetId};
}

@DriftDatabase(
  tables: [
    Samvatsaras,
    Ruthuvus,
    Ayanas,
    TeluguMonths,
    Tithis,
    Nakshatras,
    Yogas,
    Karanas,
    Vaarams,
    Rashis,
    FestivalDefinitions,
    FestivalCalculationRules,
    FestivalOccurrences,
    NationalHolidays,
    StateHolidays,
    Locations,
    UserPreferences,
    CalculationProfiles,
    AstroEventCache,
    DayCache,
    DatasetVersions,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(
          executor ??
              driftDatabase(
                name: 'telugu_panchangam_v2',
                web: DriftWebOptions(
                  sqlite3Wasm: Uri.parse('sqlite3.wasm?v=3.5.2'),
                  driftWorker: Uri.parse('drift_worker.js?v=2.36.0-r2'),
                ),
              ),
        );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedInitialData();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
          if (!kIsWeb) {
            await customStatement('PRAGMA journal_mode = WAL;');
            await customStatement('PRAGMA synchronous = NORMAL;');
          }
        },
      );

  /// Idempotent transactional seeder populating bilingual master tables,
  /// built-in cities (Hyderabad default), default preferences, and statutory
  /// / regional holiday catalogs.
  Future<void> _seedInitialData() async {
    final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    await transaction(() async {
      // 1. Samvatsaras (60)
      await batch((b) {
        b.insertAllOnConflictUpdate(samvatsaras, [
          for (var i = 0; i < TeluguMasterData.samvatsaras.length; i++)
            SamvatsarasCompanion.insert(
              cycleIndex: Value(i + 1),
              nameTe: TeluguMasterData.samvatsaras[i].$1,
              nameEn: TeluguMasterData.samvatsaras[i].$2,
            ),
        ]);
        // 2. Ruthuvus (6)
        b.insertAllOnConflictUpdate(ruthuvus, [
          for (var i = 0; i < TeluguMasterData.ruthuvus.length; i++)
            RuthuvusCompanion.insert(
              ruthuvuIndex: Value(i + 1),
              nameTe: TeluguMasterData.ruthuvus[i].$1,
              nameEn: TeluguMasterData.ruthuvus[i].$2,
              seasonMeaningEn: TeluguMasterData.ruthuvus[i].$3,
            ),
        ]);
        // 3. Ayanas (2)
        b.insertAllOnConflictUpdate(ayanas, [
          for (var i = 0; i < TeluguMasterData.ayanas.length; i++)
            AyanasCompanion.insert(
              ayanaIndex: Value(i + 1),
              nameTe: TeluguMasterData.ayanas[i].$1,
              nameEn: TeluguMasterData.ayanas[i].$2,
            ),
        ]);
        // 4. Telugu Months (12)
        b.insertAllOnConflictUpdate(teluguMonths, [
          for (var i = 0; i < TeluguMasterData.teluguMonths.length; i++)
            TeluguMonthsCompanion.insert(
              monthIndex: Value(i + 1),
              nameTe: TeluguMasterData.teluguMonths[i].$1,
              nameEn: TeluguMasterData.teluguMonths[i].$2,
              ruthuvuIndex: TeluguMasterData.teluguMonths[i].$3,
            ),
        ]);
        // 5. Tithis (30)
        b.insertAllOnConflictUpdate(tithis, [
          for (var i = 1; i <= 30; i++)
            () {
              final t = TeluguMasterData.tithiInfo(i);
              return TithisCompanion.insert(
                tithiIndex: Value(i),
                paksha: t.paksha,
                pakshaDay: i <= 15 ? i : i - 15,
                nameTe: t.nameTe,
                nameEn: t.nameEn,
                abbrevTe: t.abbrevTe,
                tithiClass: t.tithiClass,
              );
            }(),
        ]);
        // 6. Nakshatras (27)
        b.insertAllOnConflictUpdate(nakshatras, [
          for (var i = 0; i < TeluguMasterData.nakshatras.length; i++)
            NakshatrasCompanion.insert(
              nakshatraIndex: Value(i + 1),
              nameTe: TeluguMasterData.nakshatras[i].$1,
              nameEn: TeluguMasterData.nakshatras[i].$2,
              startDeg: i * 40.0 / 3.0,
              endDeg: (i + 1) * 40.0 / 3.0,
            ),
        ]);
        // 7. Yogas (27)
        b.insertAllOnConflictUpdate(yogas, [
          for (var i = 0; i < TeluguMasterData.yogas.length; i++)
            YogasCompanion.insert(
              yogaIndex: Value(i + 1),
              nameTe: TeluguMasterData.yogas[i].$1,
              nameEn: TeluguMasterData.yogas[i].$2,
              auspiciousness: TeluguMasterData.yogas[i].$3,
            ),
        ]);
        // 8. Karanas (11)
        b.insertAllOnConflictUpdate(karanas, [
          for (var i = 0; i < TeluguMasterData.karanas.length; i++)
            KaranasCompanion.insert(
              karanaIndex: Value(i + 1),
              karanaKind: TeluguMasterData.karanas[i].$3 ? 'CHARA' : 'STHIRA',
              charaCycleOrder: Value(TeluguMasterData.karanas[i].$3 ? i : null),
              nameTe: TeluguMasterData.karanas[i].$1,
              nameEn: TeluguMasterData.karanas[i].$2,
            ),
        ]);
        // 9. Vaarams (7)
        b.insertAllOnConflictUpdate(vaarams, [
          for (var i = 0; i < TeluguMasterData.vaarams.length; i++)
            VaaramsCompanion.insert(
              weekdayIso: Value(i + 1),
              nameTe: TeluguMasterData.vaarams[i].te,
              sanskritNameTe: TeluguMasterData.vaarams[i].sanskritTe,
              nameEn: TeluguMasterData.vaarams[i].en,
              abbrevTe: TeluguMasterData.vaarams[i].abbrevTe,
              rahuOctant: TeluguMasterData.vaarams[i].rahuOctant,
              yamaOctant: TeluguMasterData.vaarams[i].yamaOctant,
              gulikaOctant: TeluguMasterData.vaarams[i].gulikaOctant,
            ),
        ]);
        // 10. Rashis (12)
        b.insertAllOnConflictUpdate(rashis, [
          for (var i = 0; i < TeluguMasterData.rashis.length; i++)
            RashisCompanion.insert(
              rashiIndex: Value(i + 1),
              nameTe: TeluguMasterData.rashis[i].$1,
              nameEn: TeluguMasterData.rashis[i].$2,
              sankramanaNameTe: TeluguMasterData.rashis[i].$3,
              sankramanaNameEn: TeluguMasterData.rashis[i].$4,
              startDeg: i * 30.0,
              endDeg: (i + 1) * 30.0,
            ),
        ]);
        // 11. Built-in Locations (Hyderabad id=1 default)
        b.insertAllOnConflictUpdate(locations, [
          for (final c in GeoLocation.builtinCities)
            LocationsCompanion.insert(
              locationId: Value(c.id),
              cityNameEn: c.cityNameEn,
              cityNameTe: c.cityNameTe,
              stateRegionEn: c.stateRegionEn,
              stateRegionTe: c.stateRegionTe,
              countryCode: c.countryCode,
              latitude: c.latitude,
              longitude: c.longitude,
              elevationM: Value(c.elevationM),
              timezoneId: c.timezoneId,
              isBuiltin: const Value(true),
              isFavorite: Value(c.isFavorite),
              createdAtUtcMs: nowMs,
            ),
        ]);
      });

      // 12. Default User Preferences (singleton_id = 1)
      await into(userPreferences).insertOnConflictUpdate(
        UserPreferencesCompanion.insert(
          singletonId: const Value(1),
          activeLocationId: GeoLocation.hyderabad.id,
          updatedAtUtcMs: nowMs,
        ),
      );

      // 13. Seed Statutory National & Regional Holiday Catalog (strictly tagged with verificationStatus)
      await _seedHolidays(nowMs);

      // 14. Record dataset version provenance
      await into(datasetVersions).insertOnConflictUpdate(
        DatasetVersionsCompanion.insert(
          datasetId: 'master_v2_1',
          schemaVersion: '1',
          contentVersion: '2026.12.25',
          sha256Hex: 'bundled_initial_seed',
          appliedAtUtcMs: nowMs,
        ),
      );
    });
  }

  Future<void> _seedHolidays(int nowMs) async {
    await batch((b) {
      b.insertAll(
        nationalHolidays,
        [
          for (final h in HolidaySeedData.nationalHolidays())
            NationalHolidaysCompanion.insert(
              holidayDate: h.holidayDateIso,
              notificationYear: int.parse(h.holidayDateIso.substring(0, 4)),
              nameEn: h.nameEn,
              nameTe: h.nameTe,
              category: h.category,
              regionScope: h.regionScope,
              notificationSource: h.notificationSource,
              isMoonSightingDependent: Value(h.isMoonSightingDependent),
              sourceUrl: Value(h.sourceUrl),
              sourceRetrievedUtcMs: Value(nowMs),
              verificationStatus: Value(h.verificationStatus),
              lastUpdatedUtcMs: nowMs,
            ),
        ],
        mode: InsertMode.insertOrIgnore,
      );
      b.insertAll(
        stateHolidays,
        [
          for (final h in HolidaySeedData.stateHolidays())
            StateHolidaysCompanion.insert(
              holidayDate: h.holidayDateIso,
              notificationYear: int.parse(h.holidayDateIso.substring(0, 4)),
              stateCode: h.stateCode ?? 'TG',
              stateName: h.stateCode == 'AP' ? 'Andhra Pradesh' : 'Telangana',
              nameEn: h.nameEn,
              nameTe: h.nameTe,
              category: h.category,
              notificationSource: h.notificationSource,
              isMoonSightingDependent: Value(h.isMoonSightingDependent),
              sourceUrl: Value(h.sourceUrl),
              sourceRetrievedUtcMs: Value(nowMs),
              verificationStatus: Value(h.verificationStatus),
              lastUpdatedUtcMs: nowMs,
            ),
        ],
        mode: InsertMode.insertOrIgnore,
      );
    });
  }

  /// Upserts an astronomical geocentric event using non-null `'NONE'` sentinel.
  Future<void> upsertAstroEvent({
    required String engineVersion,
    String ayanamsaSpecId = 'NONE',
    required String kind,
    required int utcMs,
    required String payloadJson,
  }) =>
      into(astroEventCache).insertOnConflictUpdate(
        AstroEventCacheCompanion.insert(
          engineVersion: engineVersion,
          ayanamsaSpecId: Value(ayanamsaSpecId),
          kind: kind,
          utcMs: utcMs,
          payloadJson: payloadJson,
        ),
      );
}
