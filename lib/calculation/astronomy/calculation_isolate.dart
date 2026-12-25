import 'dart:async';
import 'dart:isolate';

import 'package:timezone/data/latest_all.dart' as tzdata;

import '../../domain/entities/convention_registry.dart';
import '../../domain/entities/geo_location.dart';
import '../../domain/entities/panchangam_entities.dart';
import '../festival_rules/festival_nirnaya_engine.dart';
import '../muhurtham/muhurtham_calculator.dart';
import '../panchangam/panchangam_calculator.dart';
import 'de440s_engine.dart';

/// Long-lived dedicated background Dart [Isolate] owning its own pure-Dart
/// [DE440sSpkEngine], [PanchangamCalculator], and [FestivalNirnayaEngine].
///
/// Guarantees zero UI-thread jank across single-day, 31-day month grid, and
/// 365-day yearly festival computations.
class CalculationIsolate {
  CalculationIsolate._(this._isolate, this._workerPort, this._receivePort);

  final Isolate _isolate;
  final SendPort _workerPort;
  final ReceivePort _receivePort;
  final Map<int, Completer<Object?>> _pending = {};
  int _nextId = 1;

  static Future<CalculationIsolate> spawn({required String de440sPath}) async {
    final initPort = ReceivePort();
    final isolate = await Isolate.spawn(_workerEntry, (initPort.sendPort, de440sPath));
    final workerPort = await initPort.first as SendPort;
    initPort.close();

    final responsePort = ReceivePort();
    final instance = CalculationIsolate._(isolate, workerPort, responsePort);
    responsePort.listen((dynamic message) {
      if (message is (int, bool, Object?)) {
        final (id, ok, payload) = message;
        final completer = instance._pending.remove(id);
        if (completer != null) {
          if (ok) {
            completer.complete(payload);
          } else {
            completer.completeError(StateError(payload.toString()));
          }
        }
      }
    });
    return instance;
  }

  Future<DailyPanchangam> computeFullDay({
    required int year,
    required int month,
    required int day,
    required GeoLocation location,
    required CalculationConfig config,
  }) async {
    final res = await _send({
      'op': 'day',
      'year': year,
      'month': month,
      'day': day,
      'location': location,
      'config': config,
    });
    return res! as DailyPanchangam;
  }

  Future<List<MonthlyDaySummary>> computeMonthSummaries({
    required int year,
    required int month,
    required GeoLocation location,
    required CalculationConfig config,
    required Set<String> nationalHolidayDates,
    required Set<String> stateHolidayDates,
  }) async {
    final res = await _send({
      'op': 'month',
      'year': year,
      'month': month,
      'location': location,
      'config': config,
      'natDates': nationalHolidayDates,
      'stateDates': stateHolidayDates,
    });
    return (res! as List<Object?>).cast<MonthlyDaySummary>();
  }

  Future<List<FestivalOccurrence>> computeYearFestivals({
    required int year,
    required GeoLocation location,
    required CalculationConfig config,
    bool includeMonthly = false,
  }) async {
    final res = await _send({
      'op': 'year_festivals',
      'year': year,
      'location': location,
      'config': config,
      'includeMonthly': includeMonthly,
    });
    return (res! as List<Object?>).cast<FestivalOccurrence>();
  }

  Future<Object?> _send(Map<String, Object?> req) {
    final id = _nextId++;
    final completer = Completer<Object?>();
    _pending[id] = completer;
    _workerPort.send((id, _receivePort.sendPort, req));
    return completer.future;
  }

  void dispose() {
    _workerPort.send((-1, _receivePort.sendPort, const {'op': 'close'}));
    _receivePort.close();
    _isolate.kill(priority: Isolate.beforeNextEvent);
  }

  static void _workerEntry((SendPort, String) args) {
    final (initPort, bspPath) = args;
    tzdata.initializeTimeZones();
    final engine = DE440sSpkEngine.openSync(bspPath);
    final calc = PanchangamCalculator(engine);
    final festEngine = FestivalNirnayaEngine(calc);

    final inbox = ReceivePort();
    initPort.send(inbox.sendPort);

    inbox.listen((dynamic raw) {
      if (raw is! (int, SendPort, Map<String, Object?>)) return;
      final (id, replyTo, req) = raw;
      final op = req['op'] as String?;
      if (op == 'close') {
        engine.close();
        inbox.close();
        return;
      }

      try {
        switch (op) {
          case 'day':
            final year = req['year']! as int;
            final month = req['month']! as int;
            final day = req['day']! as int;
            final loc = req['location']! as GeoLocation;
            final cfg = req['config']! as CalculationConfig;

            final base = calc.computeDay(
              year: year,
              month: month,
              day: day,
              location: loc,
              config: cfg,
            );
            final prevSs = calc.computePreviousDaySunsetUtc(
              year: year,
              month: month,
              day: day,
              location: loc,
              config: cfg,
            );
            final muhurthams = MuhurthamCalculator.computeForDay(
              day: base,
              previousDaySunsetUtc: prevSs,
            );
            final festivals = festEngine.computeFestivalsForDay(
              today: base,
              location: loc,
              config: cfg,
            );
            replyTo.send((
              id,
              true,
              base.copyWith(muhurthams: muhurthams, festivals: festivals),
            ));

          case 'month':
            final year = req['year']! as int;
            final month = req['month']! as int;
            final loc = req['location']! as GeoLocation;
            final cfg = req['config']! as CalculationConfig;
            final natDates = req['natDates']! as Set<String>;
            final stateDates = req['stateDates']! as Set<String>;

            final daysInMonth = DateTime.utc(year, month + 1, 0).day;
            final rawDays = <DailyPanchangam>[];
            // Pad by 1 day on each side for festival tie-breaking without redundant compute.
            final prevDate = DateTime.utc(year, month, 0);
            final nextDate = DateTime.utc(year, month, daysInMonth + 1);
            rawDays.add(
              calc.computeDay(
                year: prevDate.year,
                month: prevDate.month,
                day: prevDate.day,
                location: loc,
                config: cfg,
                includeNextSyzygies: false,
              ),
            );
            for (var d = 1; d <= daysInMonth; d++) {
              rawDays.add(
                calc.computeDay(
                  year: year,
                  month: month,
                  day: d,
                  location: loc,
                  config: cfg,
                  includeNextSyzygies: false,
                ),
              );
            }
            rawDays.add(
              calc.computeDay(
                year: nextDate.year,
                month: nextDate.month,
                day: nextDate.day,
                location: loc,
                config: cfg,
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
                location: loc,
                config: cfg,
              );
              final majorFests = fests.where((f) => f.isMajor).toList();
              final iso = cur.englishCalendar.isoDate;
              summaries.add(
                MonthlyDaySummary(
                  date: DateTime.utc(year, month, i),
                  udayaTithiIndex: cur.teluguCalendar.udayaTithiIndex,
                  udayaTithiAbbrevTe: cur.teluguCalendar.udayaTithiAbbrevTe,
                  teluguMonthIndex: cur.teluguCalendar.teluguMonthIndex,
                  isAdhikaMasam: cur.teluguCalendar.isAdhikaMasam,
                  isPournami: cur.isPournami,
                  isAmavasya: cur.isAmavasya,
                  hasSankramana: cur.hasSankramana,
                  hasFestival: majorFests.isNotEmpty,
                  hasNationalHoliday: natDates.contains(iso),
                  hasStateHoliday: stateDates.contains(iso),
                  primaryFestivalTe: majorFests.isNotEmpty ? majorFests.first.nameTe : null,
                  primaryFestivalEn: majorFests.isNotEmpty ? majorFests.first.nameEn : null,
                ),
              );
            }
            replyTo.send((id, true, summaries));

          case 'year_festivals':
            final year = req['year']! as int;
            final loc = req['location']! as GeoLocation;
            final cfg = req['config']! as CalculationConfig;
            final includeMonthly = req['includeMonthly']! as bool;
            final fests = festEngine.computeFestivalsForYear(
              year: year,
              location: loc,
              config: cfg,
              includeMonthlyObservances: includeMonthly,
            );
            replyTo.send((id, true, fests));

          default:
            replyTo.send((id, false, 'Unknown worker op: $op'));
        }
      } catch (e, st) {
        replyTo.send((id, false, '$e\n$st'));
      }
    });
  }
}
