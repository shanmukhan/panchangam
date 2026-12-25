import 'dart:async';
import 'dart:typed_data';

import 'package:timezone/data/latest_all.dart' as tzdata;

import '../../domain/entities/convention_registry.dart';
import '../../domain/entities/geo_location.dart';
import '../../domain/entities/panchangam_entities.dart';
import 'calculation_isolate.dart';
import 'de440s_engine.dart';
import 'panchangam_worker_core.dart';

/// Flutter Web worker implementation backed by an in-memory [DE440sSpkEngine].
///
/// Yields to the browser event loop before computation so loading states and
/// animations render smoothly before evaluating Chebyshev polynomials (~5–15 ms
/// per day in V8/JS).
final class _WebCalculationWorker implements CalculationIsolate {
  _WebCalculationWorker(this._core);

  final PanchangamWorkerCore _core;

  static Future<CalculationIsolate> spawn({
    String? de440sPath,
    Uint8List? de440sBytes,
  }) async {
    if (de440sBytes == null) {
      throw ArgumentError('Web worker requires in-memory de440sBytes.');
    }
    tzdata.initializeTimeZones();
    final engine = DE440sSpkEngine.openFromBytes(de440sBytes);
    return _WebCalculationWorker(PanchangamWorkerCore(engine));
  }

  @override
  Future<DailyPanchangam> computeFullDay({
    required int year,
    required int month,
    required int day,
    required GeoLocation location,
    required CalculationConfig config,
  }) async {
    await Future<void>.delayed(Duration.zero);
    return _core.computeFullDaySync(
      year: year,
      month: month,
      day: day,
      location: location,
      config: config,
    );
  }

  @override
  Future<List<MonthlyDaySummary>> computeMonthSummaries({
    required int year,
    required int month,
    required GeoLocation location,
    required CalculationConfig config,
    required Set<String> nationalHolidayDates,
    required Set<String> stateHolidayDates,
  }) async {
    await Future<void>.delayed(Duration.zero);
    return _core.computeMonthSummariesSync(
      year: year,
      month: month,
      location: location,
      config: config,
      nationalHolidayDates: nationalHolidayDates,
      stateHolidayDates: stateHolidayDates,
    );
  }

  @override
  Future<List<FestivalOccurrence>> computeYearFestivals({
    required int year,
    required GeoLocation location,
    required CalculationConfig config,
    bool includeMonthly = false,
  }) async {
    await Future<void>.delayed(Duration.zero);
    return _core.computeYearFestivalsSync(
      year: year,
      location: location,
      config: config,
      includeMonthly: includeMonthly,
    );
  }

  @override
  void dispose() => _core.close();
}

Future<CalculationIsolate> spawnPlatformWorker({
  String? de440sPath,
  Uint8List? de440sBytes,
}) =>
    _WebCalculationWorker.spawn(
      de440sPath: de440sPath,
      de440sBytes: de440sBytes,
    );
