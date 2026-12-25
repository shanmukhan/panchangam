import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:timezone/data/latest_all.dart' as tzdata;

import '../../domain/entities/convention_registry.dart';
import '../../domain/entities/geo_location.dart';
import '../../domain/entities/panchangam_entities.dart';
import 'calculation_isolate.dart';
import 'de440s_engine.dart';
import 'panchangam_worker_core.dart';

final class _NativeCalculationIsolate implements CalculationIsolate {
  _NativeCalculationIsolate(this._isolate, this._workerPort, this._receivePort);

  final Isolate _isolate;
  final SendPort _workerPort;
  final ReceivePort _receivePort;
  final Map<int, Completer<Object?>> _pending = {};
  int _nextId = 1;

  static Future<CalculationIsolate> spawn({
    String? de440sPath,
    Uint8List? de440sBytes,
  }) async {
    if (de440sPath == null && de440sBytes == null) {
      throw ArgumentError('Provide either de440sPath or de440sBytes');
    }
    final initPort = ReceivePort();
    final isolate = await Isolate.spawn(
      _workerEntry,
      (initPort.sendPort, de440sPath, de440sBytes),
    );
    final workerPort = await initPort.first as SendPort;
    initPort.close();

    final responsePort = ReceivePort();
    final instance =
        _NativeCalculationIsolate(isolate, workerPort, responsePort);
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

  @override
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

  @override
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

  @override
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

  @override
  void dispose() {
    _workerPort.send((-1, _receivePort.sendPort, const {'op': 'close'}));
    _receivePort.close();
    _isolate.kill(priority: Isolate.beforeNextEvent);
  }

  static void _workerEntry((SendPort, String?, Uint8List?) args) {
    final (initPort, bspPath, bspBytes) = args;
    tzdata.initializeTimeZones();
    final engine = bspPath != null
        ? DE440sSpkEngine.openSync(bspPath)
        : DE440sSpkEngine.openFromBytes(bspBytes!);
    final core = PanchangamWorkerCore(engine);

    final inbox = ReceivePort();
    initPort.send(inbox.sendPort);

    inbox.listen((dynamic raw) {
      if (raw is! (int, SendPort, Map<String, Object?>)) return;
      final (id, replyTo, req) = raw;
      final op = req['op'] as String?;
      if (op == 'close') {
        core.close();
        inbox.close();
        return;
      }

      try {
        switch (op) {
          case 'day':
            replyTo.send((
              id,
              true,
              core.computeFullDaySync(
                year: req['year']! as int,
                month: req['month']! as int,
                day: req['day']! as int,
                location: req['location']! as GeoLocation,
                config: req['config']! as CalculationConfig,
              ),
            ));
          case 'month':
            replyTo.send((
              id,
              true,
              core.computeMonthSummariesSync(
                year: req['year']! as int,
                month: req['month']! as int,
                location: req['location']! as GeoLocation,
                config: req['config']! as CalculationConfig,
                nationalHolidayDates: req['natDates']! as Set<String>,
                stateHolidayDates: req['stateDates']! as Set<String>,
              ),
            ));
          case 'year_festivals':
            replyTo.send((
              id,
              true,
              core.computeYearFestivalsSync(
                year: req['year']! as int,
                location: req['location']! as GeoLocation,
                config: req['config']! as CalculationConfig,
                includeMonthly: req['includeMonthly']! as bool,
              ),
            ));
          default:
            replyTo.send((id, false, 'Unknown worker op: $op'));
        }
      } catch (e, st) {
        replyTo.send((id, false, '$e\n$st'));
      }
    });
  }
}

Future<CalculationIsolate> spawnPlatformWorker({
  String? de440sPath,
  Uint8List? de440sBytes,
}) =>
    _NativeCalculationIsolate.spawn(
      de440sPath: de440sPath,
      de440sBytes: de440sBytes,
    );
