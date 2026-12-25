import 'dart:collection';
import 'dart:convert';

import 'package:drift/drift.dart';

import '../../calculation/astronomy/ayanamsa_spec.dart';
import '../../calculation/astronomy/calculation_isolate.dart';
import '../../calculation/astronomy/de440s_engine.dart';
import '../../calculation/astronomy/horizon_solver.dart';
import '../../domain/entities/convention_registry.dart';
import '../../domain/entities/geo_location.dart';
import '../../domain/entities/panchangam_entities.dart';
import '../database/app_database.dart' hide FestivalOccurrence;

/// User-facing app preferences snapshot backed by Drift `user_preferences`.
class AppPreferencesState {
  const AppPreferencesState({
    required this.languageMode,
    required this.activeLocationId,
    required this.stateHolidayScope,
    required this.calculationConfig,
    required this.themeMode,
    required this.use24hFormat,
    required this.notificationsEnabled,
  });

  final LanguageDisplayMode languageMode;
  final int activeLocationId;
  final StateHolidayScope stateHolidayScope;
  final CalculationConfig calculationConfig;
  final String themeMode; // 'SYSTEM' | 'LIGHT' | 'DARK'
  final bool use24hFormat;
  final bool notificationsEnabled;

  AppPreferencesState copyWith({
    LanguageDisplayMode? languageMode,
    int? activeLocationId,
    StateHolidayScope? stateHolidayScope,
    CalculationConfig? calculationConfig,
    String? themeMode,
    bool? use24hFormat,
    bool? notificationsEnabled,
  }) =>
      AppPreferencesState(
        languageMode: languageMode ?? this.languageMode,
        activeLocationId: activeLocationId ?? this.activeLocationId,
        stateHolidayScope: stateHolidayScope ?? this.stateHolidayScope,
        calculationConfig: calculationConfig ?? this.calculationConfig,
        themeMode: themeMode ?? this.themeMode,
        use24hFormat: use24hFormat ?? this.use24hFormat,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      );
}

/// Unified Repository coordinating the background [CalculationIsolate],
/// bounded in-memory LRU cache, and Drift SQLite persistence (`day_cache`,
/// `calculation_profiles`, `locations`, `user_preferences`, `national_holidays`,
/// `state_holidays`).
class PanchangamRepository {
  PanchangamRepository({
    required AppDatabase db,
    required CalculationIsolate worker,
  })  : _db = db, // ignore: prefer_initializing_formals
        _worker = worker; // ignore: prefer_initializing_formals

  final AppDatabase _db;
  final CalculationIsolate _worker;

  // Fast Tier-1 in-memory LRU caches (zero-jank swipes across adjacent days & months).
  static const int _maxDayCache = 90;
  static const int _maxMonthCache = 18;
  final LinkedHashMap<String, DailyPanchangam> _dayMemoryCache = LinkedHashMap();
  final LinkedHashMap<String, List<MonthlyDaySummary>> _monthMemoryCache = LinkedHashMap();
  final Map<String, List<FestivalOccurrence>> _yearFestivalsCache = {};

  /// Computes or retrieves a complete [DailyPanchangam] (including Muhurthams,
  /// Festivals, and India/TG/AP Government Holidays) off the UI thread.
  Future<DailyPanchangam> getDailyPanchangam({
    required DateTime date,
    required GeoLocation location,
    required CalculationConfig config,
    required StateHolidayScope stateScope,
  }) async {
    final iso = _isoDate(date);
    final profileKey = config.buildProfileKey(
      engineId: DE440sSpkEngine.engineIdConst,
      engineVersion: DE440sSpkEngine.engineVersionConst,
      latitude: location.latitude,
      longitude: location.longitude,
      elevationM: location.elevationM,
      timezoneId: location.timezoneId,
    );
    final memKey = '$profileKey|${stateScope.code}|$iso';

    final memHit = _dayMemoryCache.remove(memKey);
    if (memHit != null) {
      _dayMemoryCache[memKey] = memHit;
      return memHit;
    }

    final computed = await _worker.computeFullDay(
      year: date.year,
      month: date.month,
      day: date.day,
      location: location,
      config: config,
    );
    final holidays = await getHolidaysForDate(
      isoDate: iso,
      stateScope: stateScope,
    );
    final full = computed.copyWith(holidays: holidays);

    // Store in Tier-1 memory cache.
    if (_dayMemoryCache.length >= _maxDayCache) {
      _dayMemoryCache.remove(_dayMemoryCache.keys.first);
    }
    _dayMemoryCache[memKey] = full;

    // Persist summary metadata into Drift SQLite `calculation_profiles` + `day_cache`.
    await _persistDaySummary(full, profileKey);

    return full;
  }

  /// Computes or retrieves 28–31 [MonthlyDaySummary] items for Monthly/Yearly grids.
  Future<List<MonthlyDaySummary>> getMonthSummaries({
    required int year,
    required int month,
    required GeoLocation location,
    required CalculationConfig config,
    required StateHolidayScope stateScope,
  }) async {
    final profileKey = config.buildProfileKey(
      engineId: DE440sSpkEngine.engineIdConst,
      engineVersion: DE440sSpkEngine.engineVersionConst,
      latitude: location.latitude,
      longitude: location.longitude,
      elevationM: location.elevationM,
      timezoneId: location.timezoneId,
    );
    final key = '$profileKey|${stateScope.code}|$year-$month';
    final cached = _monthMemoryCache.remove(key);
    if (cached != null) {
      _monthMemoryCache[key] = cached;
      return cached;
    }

    final yearHolidays = await getHolidaysForYear(year: year, stateScope: stateScope);
    final natDates = <String>{};
    final stateDates = <String>{};
    for (final h in yearHolidays) {
      if (h.stateCode == null) {
        natDates.add(h.holidayDateIso);
      } else {
        stateDates.add(h.holidayDateIso);
      }
    }

    final summaries = await _worker.computeMonthSummaries(
      year: year,
      month: month,
      location: location,
      config: config,
      nationalHolidayDates: natDates,
      stateHolidayDates: stateDates,
    );

    if (_monthMemoryCache.length >= _maxMonthCache) {
      _monthMemoryCache.remove(_monthMemoryCache.keys.first);
    }
    _monthMemoryCache[key] = summaries;
    return summaries;
  }

  /// Computes all astronomical Telugu festivals for Gregorian [year].
  Future<List<FestivalOccurrence>> getFestivalsForYear({
    required int year,
    required GeoLocation location,
    required CalculationConfig config,
    bool includeMonthly = false,
  }) async {
    final profileKey = config.buildProfileKey(
      engineId: DE440sSpkEngine.engineIdConst,
      engineVersion: DE440sSpkEngine.engineVersionConst,
      latitude: location.latitude,
      longitude: location.longitude,
      elevationM: location.elevationM,
      timezoneId: location.timezoneId,
    );
    final key = '$profileKey|$year|$includeMonthly';
    final cached = _yearFestivalsCache[key];
    if (cached != null) return cached;

    final list = await _worker.computeYearFestivals(
      year: year,
      location: location,
      config: config,
      includeMonthly: includeMonthly,
    );
    _yearFestivalsCache[key] = list;
    return list;
  }

  // ---- Holidays (India Central + Telangana + Andhra Pradesh) ----

  Future<List<GovernmentHoliday>> getHolidaysForDate({
    required String isoDate,
    required StateHolidayScope stateScope,
    bool onlyVerifiedPrimary = false,
  }) async {
    final natQuery = _db.select(_db.nationalHolidays)
      ..where((t) => t.holidayDate.equals(isoDate));
    final natRows = await natQuery.get();

    final stateQuery = _db.select(_db.stateHolidays)
      ..where((t) => t.holidayDate.equals(isoDate));
    if (stateScope == StateHolidayScope.telangana) {
      stateQuery.where((t) => t.stateCode.equals('TG'));
    } else if (stateScope == StateHolidayScope.andhraPradesh) {
      stateQuery.where((t) => t.stateCode.equals('AP'));
    }
    final stateRows = await stateQuery.get();

    final list = <GovernmentHoliday>[
      for (final r in natRows)
        if (!onlyVerifiedPrimary || r.verificationStatus == 'VERIFIED_PRIMARY')
          GovernmentHoliday(
            holidayDateIso: r.holidayDate,
            nameEn: r.nameEn,
            nameTe: r.nameTe,
            category: r.category,
            regionScope: r.regionScope,
            notificationSource: r.notificationSource,
            sourceUrl: r.sourceUrl,
            verificationStatus: r.verificationStatus,
            isMoonSightingDependent: r.isMoonSightingDependent,
          ),
      for (final r in stateRows)
        if (!onlyVerifiedPrimary || r.verificationStatus == 'VERIFIED_PRIMARY')
          GovernmentHoliday(
            holidayDateIso: r.holidayDate,
            nameEn: r.nameEn,
            nameTe: r.nameTe,
            category: r.category,
            regionScope: r.stateName,
            stateCode: r.stateCode,
            notificationSource: r.notificationSource,
            sourceUrl: r.sourceUrl,
            verificationStatus: r.verificationStatus,
            isMoonSightingDependent: r.isMoonSightingDependent,
          ),
    ];
    return list;
  }

  Future<List<GovernmentHoliday>> getHolidaysForYear({
    required int year,
    required StateHolidayScope stateScope,
    bool onlyVerifiedPrimary = false,
  }) async {
    final natRows = await (_db.select(_db.nationalHolidays)
          ..where((t) => t.notificationYear.equals(year))
          ..orderBy([(t) => OrderingTerm.asc(t.holidayDate)]))
        .get();

    final stateQuery = _db.select(_db.stateHolidays)
      ..where((t) => t.notificationYear.equals(year))
      ..orderBy([(t) => OrderingTerm.asc(t.holidayDate)]);
    if (stateScope == StateHolidayScope.telangana) {
      stateQuery.where((t) => t.stateCode.equals('TG'));
    } else if (stateScope == StateHolidayScope.andhraPradesh) {
      stateQuery.where((t) => t.stateCode.equals('AP'));
    }
    final stateRows = await stateQuery.get();

    final list = <GovernmentHoliday>[
      for (final r in natRows)
        if (!onlyVerifiedPrimary || r.verificationStatus == 'VERIFIED_PRIMARY')
          GovernmentHoliday(
            holidayDateIso: r.holidayDate,
            nameEn: r.nameEn,
            nameTe: r.nameTe,
            category: r.category,
            regionScope: r.regionScope,
            notificationSource: r.notificationSource,
            sourceUrl: r.sourceUrl,
            verificationStatus: r.verificationStatus,
            isMoonSightingDependent: r.isMoonSightingDependent,
          ),
      for (final r in stateRows)
        if (!onlyVerifiedPrimary || r.verificationStatus == 'VERIFIED_PRIMARY')
          GovernmentHoliday(
            holidayDateIso: r.holidayDate,
            nameEn: r.nameEn,
            nameTe: r.nameTe,
            category: r.category,
            regionScope: r.stateName,
            stateCode: r.stateCode,
            notificationSource: r.notificationSource,
            sourceUrl: r.sourceUrl,
            verificationStatus: r.verificationStatus,
            isMoonSightingDependent: r.isMoonSightingDependent,
          ),
    ];
    list.sort((a, b) => a.holidayDateIso.compareTo(b.holidayDateIso));
    return list;
  }

  // ---- Locations ----

  Future<List<GeoLocation>> getAllLocations() async {
    final rows = await (_db.select(_db.locations)
          ..orderBy([
            (t) => OrderingTerm.desc(t.isFavorite),
            (t) => OrderingTerm.asc(t.cityNameEn),
          ]))
        .get();
    return [for (final r in rows) _mapLocation(r)];
  }

  Future<GeoLocation> getLocationById(int id) async {
    final row = await (_db.select(_db.locations)
          ..where((t) => t.locationId.equals(id)))
        .getSingleOrNull();
    return row != null ? _mapLocation(row) : GeoLocation.hyderabad;
  }

  Future<GeoLocation> addCustomLocation({
    required String cityNameEn,
    required String cityNameTe,
    required String stateRegionEn,
    required String countryCode,
    required double latitude,
    required double longitude,
    required double elevationM,
    required String timezoneId,
  }) async {
    final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    final id = await _db.into(_db.locations).insert(
          LocationsCompanion.insert(
            cityNameEn: cityNameEn,
            cityNameTe: cityNameTe.isEmpty ? cityNameEn : cityNameTe,
            stateRegionEn: stateRegionEn,
            stateRegionTe: stateRegionEn,
            countryCode: countryCode,
            latitude: latitude,
            longitude: longitude,
            elevationM: Value(elevationM),
            timezoneId: timezoneId,
            isBuiltin: const Value(false),
            isFavorite: const Value(true),
            createdAtUtcMs: nowMs,
          ),
        );
    return getLocationById(id);
  }

  Future<void> toggleFavoriteLocation(int locationId, bool isFavorite) async {
    await (_db.update(_db.locations)
          ..where((t) => t.locationId.equals(locationId)))
        .write(LocationsCompanion(isFavorite: Value(isFavorite)));
  }

  Future<void> deleteCustomLocation(int locationId) async {
    // Safe even if calculation_profiles reference locationId (ON DELETE SET NULL).
    await (_db.delete(_db.locations)
          ..where((t) => t.locationId.equals(locationId) & t.isBuiltin.equals(false)))
        .go();
  }

  // ---- User Preferences ----

  Future<AppPreferencesState> loadPreferences() async {
    final row = await (_db.select(_db.userPreferences)
          ..where((t) => t.singletonId.equals(1)))
        .getSingleOrNull();
    if (row == null) {
      return AppPreferencesState(
        languageMode: LanguageDisplayMode.bilingual,
        activeLocationId: GeoLocation.hyderabad.id,
        stateHolidayScope: StateHolidayScope.both,
        calculationConfig: const CalculationConfig(),
        themeMode: 'SYSTEM',
        use24hFormat: false,
        notificationsEnabled: false,
      );
    }
    return AppPreferencesState(
      languageMode: LanguageDisplayMode.byCode(row.languageMode),
      activeLocationId: row.activeLocationId,
      stateHolidayScope: StateHolidayScope.byCode(row.selectedStateCode),
      calculationConfig: CalculationConfig(
        ayanamsaSpec: AyanamsaSpec.byId(row.ayanamsaSpecId),
        sunriseConvention: SunriseConvention.byId(row.sunriseConvention),
        applyElevationDip: row.observerElevationDipEnabled,
        dayLabelPolicy: DayLabelPolicy.byId(row.dayLabelPolicy),
        monthNaming: MonthNaming.byId(row.monthNaming),
        samvatsaraScheme: SamvatsaraScheme.byId(row.samvatsaraScheme),
        ayanaScheme: AyanaScheme.byId(row.ayanaScheme),
        ruthuvuScheme: RuthuvuScheme.byId(row.ruthuvuScheme),
        festivalTradition: FestivalTradition.byId(row.festivalTradition),
        sankrantiRulePack: SankrantiRulePack.byId(row.sankrantiRulePack),
      ),
      themeMode: row.themeMode,
      use24hFormat: row.use24hFormat,
      notificationsEnabled: row.notificationsEnabled,
    );
  }

  Future<void> savePreferences(AppPreferencesState prefs) async {
    final cfg = prefs.calculationConfig;
    await _db.into(_db.userPreferences).insertOnConflictUpdate(
          UserPreferencesCompanion.insert(
            singletonId: const Value(1),
            languageMode: Value(prefs.languageMode.code),
            activeLocationId: prefs.activeLocationId,
            selectedStateCode: Value(prefs.stateHolidayScope.code),
            ayanamsaSpecId: Value(cfg.ayanamsaSpec.id),
            sunriseConvention: Value(cfg.sunriseConvention.id),
            observerElevationDipEnabled: Value(cfg.applyElevationDip),
            dayLabelPolicy: Value(cfg.dayLabelPolicy.id),
            monthNaming: Value(cfg.monthNaming.id),
            samvatsaraScheme: Value(cfg.samvatsaraScheme.id),
            ayanaScheme: Value(cfg.ayanaScheme.id),
            ruthuvuScheme: Value(cfg.ruthuvuScheme.id),
            festivalTradition: Value(cfg.festivalTradition.id),
            sankrantiRulePack: Value(cfg.sankrantiRulePack.id),
            themeMode: Value(prefs.themeMode),
            use24hFormat: Value(prefs.use24hFormat),
            notificationsEnabled: Value(prefs.notificationsEnabled),
            updatedAtUtcMs: DateTime.now().toUtc().millisecondsSinceEpoch,
          ),
        );
  }

  // ---- Internal SQLite Day Cache Persistence ----

  Future<void> _persistDaySummary(DailyPanchangam day, String profileKey) async {
    final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    final profile = await (_db.select(_db.calculationProfiles)
          ..where((t) => t.profileKey.equals(profileKey)))
        .getSingleOrNull();

    final int profileId;
    if (profile != null) {
      profileId = profile.profileId;
    } else {
      final cfg = day.config;
      profileId = await _db.into(_db.calculationProfiles).insert(
            CalculationProfilesCompanion.insert(
              profileKey: profileKey,
              engineId: day.astronomy.engineId,
              engineVersion: day.astronomy.engineVersion,
              ayanamsaSpecId: cfg.ayanamsaSpec.id,
              sunriseConvention: cfg.sunriseConvention.id,
              observerElevationMUsed: Value(cfg.applyElevationDip ? day.location.elevationM : 0.0),
              dayLabelPolicy: cfg.dayLabelPolicy.id,
              monthNaming: cfg.monthNaming.id,
              samvatsaraScheme: cfg.samvatsaraScheme.id,
              ayanaScheme: cfg.ayanaScheme.id,
              ruthuvuScheme: cfg.ruthuvuScheme.id,
              festivalTradition: cfg.festivalTradition.id,
              locationId: Value(day.location.id),
              latitude: day.location.latitude,
              longitude: day.location.longitude,
              timezoneId: day.location.timezoneId,
              tzdataVersion: cfg.tzdataVersion,
              createdAtUtcMs: nowMs,
            ),
          );
    }

    final summaryJson = jsonEncode({
      'iso': day.englishCalendar.isoDate,
      'samvatsara': day.teluguCalendar.samvatsaraEn,
      'masa': day.teluguCalendar.fullMasaEn,
      'tithi': day.teluguCalendar.udayaTithiEn,
      'nakshatra': day.nakshatras.isNotEmpty ? day.nakshatras.first.nameEn : '',
    });

    await _db.into(_db.dayCache).insertOnConflictUpdate(
          DayCacheCompanion.insert(
            profileId: profileId,
            gregorianDate: day.englishCalendar.isoDate,
            epochDay: day.englishCalendar.epochDay,
            samvatsaraIndex: day.teluguCalendar.samvatsaraIndex,
            teluguMonthIndex: day.teluguCalendar.teluguMonthIndex,
            secondaryTeluguMonthIndex: Value(day.teluguCalendar.secondaryTeluguMonthIndex),
            isAdhikaMasam: day.teluguCalendar.isAdhikaMasam,
            isKshayaMasam: day.teluguCalendar.isKshayaMasam,
            udayaTithiIndex: day.teluguCalendar.udayaTithiIndex,
            udayaNakshatraIndex: day.nakshatras.isNotEmpty ? day.nakshatras.first.index : 1,
            isPournami: day.isPournami,
            isAmavasya: day.isAmavasya,
            sankramanaRashiIndex: Value(day.astronomy.sankramanaRashiIndex),
            sunriseUtcMs: Value(day.astronomy.sunrise.utcDateTime?.millisecondsSinceEpoch),
            sunsetUtcMs: Value(day.astronomy.sunset.utcDateTime?.millisecondsSinceEpoch),
            borderlineFlags: Value(day.borderlineFlags),
            deltaTUncertaintyS: Value(day.astronomy.deltaTUncertaintySeconds),
            payloadJson: summaryJson,
            calculatedAtUtcMs: nowMs,
          ),
        );
  }

  static GeoLocation _mapLocation(Location row) => GeoLocation(
        id: row.locationId,
        cityNameEn: row.cityNameEn,
        cityNameTe: row.cityNameTe,
        stateRegionEn: row.stateRegionEn,
        stateRegionTe: row.stateRegionTe,
        countryCode: row.countryCode,
        latitude: row.latitude,
        longitude: row.longitude,
        elevationM: row.elevationM,
        timezoneId: row.timezoneId,
        isBuiltin: row.isBuiltin,
        isFavorite: row.isFavorite,
      );

  static String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
