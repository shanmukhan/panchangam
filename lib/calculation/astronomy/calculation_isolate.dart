import 'dart:typed_data';

import '../../domain/entities/convention_registry.dart';
import '../../domain/entities/geo_location.dart';
import '../../domain/entities/panchangam_entities.dart';
import 'calculation_worker_web.dart'
    if (dart.library.io) 'calculation_worker_io.dart' as platform_worker;

/// Cross-platform background Panchangam computation worker.
///
/// - On Native (`dart:io`): spawns a dedicated long-lived Dart `Isolate` reading
///   `de440s.bsp` via random-access `RandomAccessFile` (~20 KB RAM).
/// - On Web (`js_interop`): runs [DE440sSpkEngine.openFromBytes] asynchronously
///   over the browser-fetched `de440s.bsp` [Uint8List].
abstract interface class CalculationIsolate {
  static Future<CalculationIsolate> spawn({
    String? de440sPath,
    Uint8List? de440sBytes,
  }) =>
      platform_worker.spawnPlatformWorker(
        de440sPath: de440sPath,
        de440sBytes: de440sBytes,
      );

  Future<DailyPanchangam> computeFullDay({
    required int year,
    required int month,
    required int day,
    required GeoLocation location,
    required CalculationConfig config,
  });

  Future<List<MonthlyDaySummary>> computeMonthSummaries({
    required int year,
    required int month,
    required GeoLocation location,
    required CalculationConfig config,
    required Set<String> nationalHolidayDates,
    required Set<String> stateHolidayDates,
  });

  Future<List<FestivalOccurrence>> computeYearFestivals({
    required int year,
    required GeoLocation location,
    required CalculationConfig config,
    bool includeMonthly = false,
  });

  void dispose();
}
