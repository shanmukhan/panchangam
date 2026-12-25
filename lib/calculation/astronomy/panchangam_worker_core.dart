import '../../domain/entities/convention_registry.dart';
import '../../domain/entities/geo_location.dart';
import '../../domain/entities/panchangam_entities.dart';
import '../festival_rules/festival_nirnaya_engine.dart';
import '../muhurtham/muhurtham_calculator.dart';
import '../panchangam/panchangam_calculator.dart';
import 'de440s_engine.dart';

/// Shared pure-Dart calculation kernel used inside the background `Isolate` on
/// native platforms and the async event-loop worker on Flutter Web.
class PanchangamWorkerCore {
  PanchangamWorkerCore(this.engine)
      : calc = PanchangamCalculator(engine),
        festEngine = FestivalNirnayaEngine(PanchangamCalculator(engine));

  final DE440sSpkEngine engine;
  final PanchangamCalculator calc;
  final FestivalNirnayaEngine festEngine;

  DailyPanchangam computeFullDaySync({
    required int year,
    required int month,
    required int day,
    required GeoLocation location,
    required CalculationConfig config,
  }) {
    final base = calc.computeDay(
      year: year,
      month: month,
      day: day,
      location: location,
      config: config,
    );
    final prevSs = calc.computePreviousDaySunsetUtc(
      year: year,
      month: month,
      day: day,
      location: location,
      config: config,
    );
    final muhurthams = MuhurthamCalculator.computeForDay(
      day: base,
      previousDaySunsetUtc: prevSs,
    );
    final festivals = festEngine.computeFestivalsForDay(
      today: base,
      location: location,
      config: config,
    );
    return base.copyWith(muhurthams: muhurthams, festivals: festivals);
  }

  List<MonthlyDaySummary> computeMonthSummariesSync({
    required int year,
    required int month,
    required GeoLocation location,
    required CalculationConfig config,
    required Set<String> nationalHolidayDates,
    required Set<String> stateHolidayDates,
  }) {
    final daysInMonth = DateTime.utc(year, month + 1, 0).day;
    final rawDays = <DailyPanchangam>[];
    final prevDate = DateTime.utc(year, month, 0);
    final nextDate = DateTime.utc(year, month, daysInMonth + 1);
    rawDays.add(
      calc.computeDay(
        year: prevDate.year,
        month: prevDate.month,
        day: prevDate.day,
        location: location,
        config: config,
        includeNextSyzygies: false,
      ),
    );
    for (var d = 1; d <= daysInMonth; d++) {
      rawDays.add(
        calc.computeDay(
          year: year,
          month: month,
          day: d,
          location: location,
          config: config,
          includeNextSyzygies: false,
        ),
      );
    }
    rawDays.add(
      calc.computeDay(
        year: nextDate.year,
        month: nextDate.month,
        day: nextDate.day,
        location: location,
        config: config,
        includeNextSyzygies: false,
      ),
    );

    final summaries = <MonthlyDaySummary>[];
    for (var i = 1; i <= daysInMonth; i++) {
      final cur = rawDays[i];
      final fests = festEngine.computeFestivalsForDay(
        today: cur,
        yesterday: rawDays[i - 1],
        tomorrow: rawDays[i + 1],
        location: location,
        config: config,
      );
      final majorFests = fests.where((f) => f.isMajor).toList();
      final muhurthams = MuhurthamCalculator.computeForDay(
        day: cur,
        previousDaySunsetUtc: rawDays[i - 1].astronomy.sunset.utcDateTime,
      );
      MuhurthamWindow? varjyam;
      for (final m in muhurthams) {
        if (m.id.startsWith('varjyam')) {
          varjyam = m;
          break;
        }
      }
      final tc = cur.teluguCalendar;
      final primaryTithi = cur.tithis.isNotEmpty ? cur.tithis.first : null;
      final primaryNak =
          cur.nakshatras.isNotEmpty ? cur.nakshatras.first : null;
      final iso = cur.englishCalendar.isoDate;
      summaries.add(
        MonthlyDaySummary(
          date: DateTime.utc(year, month, i),
          udayaTithiIndex: tc.udayaTithiIndex,
          udayaTithiAbbrevTe: tc.udayaTithiAbbrevTe,
          teluguMonthIndex: tc.teluguMonthIndex,
          isAdhikaMasam: tc.isAdhikaMasam,
          isPournami: cur.isPournami,
          isAmavasya: cur.isAmavasya,
          hasSankramana: cur.hasSankramana,
          hasFestival: majorFests.isNotEmpty,
          hasNationalHoliday: nationalHolidayDates.contains(iso),
          hasStateHoliday: stateHolidayDates.contains(iso),
          samvatsaraTe: tc.samvatsaraTe,
          samvatsaraEn: tc.samvatsaraEn,
          pakshaAbbrevTe: tc.paksha == 'SHUKLA' ? 'శు.' : 'బ.',
          pakshaEn: tc.paksha == 'SHUKLA' ? 'Shukla' : 'Krishna',
          udayaTithiTe: tc.udayaTithiTe,
          udayaTithiEn: tc.udayaTithiEn,
          udayaTithiEndUtc: primaryTithi?.endUtc,
          udayaNakshatraTe: primaryNak?.nameTe ?? '',
          udayaNakshatraEn: primaryNak?.nameEn ?? '',
          udayaNakshatraEndUtc: primaryNak?.endUtc,
          varjyamStartUtc: varjyam?.startUtc,
          varjyamEndUtc: varjyam?.endUtc,
          sunriseUtc: cur.astronomy.sunrise.utcDateTime,
          sunsetUtc: cur.astronomy.sunset.utcDateTime,
          sankramanaNameTe: cur.astronomy.sankramanaNameTe,
          sankramanaNameEn: cur.astronomy.sankramanaNameEn,
          primaryFestivalTe:
              majorFests.isNotEmpty ? majorFests.first.nameTe : null,
          primaryFestivalEn:
              majorFests.isNotEmpty ? majorFests.first.nameEn : null,
          allFestivalsTe: [for (final f in fests) f.nameTe],
          allFestivalsEn: [for (final f in fests) f.nameEn],
        ),
      );
    }
    return summaries;
  }

  List<FestivalOccurrence> computeYearFestivalsSync({
    required int year,
    required GeoLocation location,
    required CalculationConfig config,
    required bool includeMonthly,
  }) {
    return festEngine.computeFestivalsForYear(
      year: year,
      location: location,
      config: config,
      includeMonthlyObservances: includeMonthly,
    );
  }

  void close() => engine.close();
}
