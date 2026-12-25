import 'dart:collection';
import 'dart:typed_data';

import 'spk_byte_source.dart';

/// 3D Cartesian position & velocity state vector in km and km/s (ICRS/BCRS).
class CartesianState {
  const CartesianState(
    this.x,
    this.y,
    this.z,
    this.vx,
    this.vy,
    this.vz,
  );

  final double x;
  final double y;
  final double z;
  final double vx;
  final double vy;
  final double vz;

  CartesianState operator +(CartesianState other) => CartesianState(
        x + other.x,
        y + other.y,
        z + other.z,
        vx + other.vx,
        vy + other.vy,
        vz + other.vz,
      );

  CartesianState operator -(CartesianState other) => CartesianState(
        x - other.x,
        y - other.y,
        z - other.z,
        vx - other.vx,
        vy - other.vy,
        vz - other.vz,
      );
}

/// Metadata for one NAIF SPK Type-2 (Chebyshev position-only) segment.
class SpkType2Segment {
  const SpkType2Segment({
    required this.target,
    required this.center,
    required this.frame,
    required this.dataType,
    required this.startSec,
    required this.endSec,
    required this.startWord,
    required this.endWord,
    required this.initSec,
    required this.intervalLengthSec,
    required this.rsize,
    required this.recordCount,
    required this.coeffCount,
  });

  final int target;
  final int center;
  final int frame;
  final int dataType;
  final double startSec;
  final double endSec;
  final int startWord;
  final int endWord;
  final double initSec;
  final double intervalLengthSec;
  final int rsize;
  final int recordCount;
  final int coeffCount;
}

/// Pure-Dart random-access NAIF DAF / SPK Type-2 binary reader.
///
/// Works seamlessly across Native (`RandomAccessFile` via [openSync], keeping
/// RAM footprint ~20 KB) and Flutter Web ([fromBytes] over [Uint8List]).
class SpkReader {
  SpkReader._(
    this._source,
    this._endian,
    this._segments,
    this._minTdbSec,
    this._maxTdbSec,
  );

  final SpkByteSource _source;
  final Endian _endian;
  final Map<(int, int), SpkType2Segment> _segments;
  final double _minTdbSec;
  final double _maxTdbSec;

  // Bounded LRU cache keyed by (target, center, recordIndex) -> Float64List of rsize doubles.
  static const int _maxCachedRecords = 128;
  final LinkedHashMap<(int, int, int), Float64List> _recordCache =
      LinkedHashMap<(int, int, int), Float64List>();

  // Scratch buffers for Chebyshev evaluation (zero allocation in hot loop).
  final Float64List _tPoly = Float64List(32);
  final Float64List _dtPoly = Float64List(32);

  /// Earliest TDB seconds past J2000.0 covered across Sun/EMB/Earth/Moon segments.
  double get minTdbSeconds => _minTdbSec;

  /// Latest TDB seconds past J2000.0 covered across Sun/EMB/Earth/Moon segments.
  double get maxTdbSeconds => _maxTdbSec;

  /// Opens a local `.bsp` SPK file for synchronous random-access reads (`dart:io`).
  static SpkReader openSync(String filePath) =>
      fromByteSource(openFileSpkByteSource(filePath));

  /// Opens an in-memory `.bsp` SPK byte buffer (Flutter Web / tests).
  static SpkReader fromBytes(Uint8List bytes) =>
      fromByteSource(InMemorySpkByteSource(bytes));

  /// Parses DAF/SPK segment directories from any [SpkByteSource].
  static SpkReader fromByteSource(SpkByteSource source) {
    try {
      final header = Uint8List(1024);
      source.readIntoSync(0, header);

      final idWord = String.fromCharCodes(header.sublist(0, 8)).trim();
      if (!idWord.startsWith('DAF/SPK')) {
        throw FormatException('Unsupported DAF ID word: "$idWord" (expected DAF/SPK).');
      }

      // Binary format marker at byte offset 88..96: "LTL-IEEE" or "BIG-IEEE".
      final locFmt = String.fromCharCodes(header.sublist(88, 96)).trim();
      final endian = switch (locFmt) {
        'LTL-IEEE' => Endian.little,
        'BIG-IEEE' => Endian.big,
        _ => Endian.little,
      };

      final bd = ByteData.sublistView(header);
      final nd = bd.getInt32(8, endian);
      final ni = bd.getInt32(12, endian);
      final fward = bd.getInt32(76, endian);

      if (nd != 2 || ni != 6) {
        throw FormatException('Unexpected SPK summary format ND=$nd, NI=$ni (expected 2, 6).');
      }

      final summaryBytes = (nd + ((ni + 1) ~/ 2)) * 8;
      final segments = <(int, int), SpkType2Segment>{};

      var recordNum = fward;
      final recBuf = Uint8List(1024);
      final footerBuf = Uint8List(32);

      while (recordNum > 0) {
        source.readIntoSync((recordNum - 1) * 1024, recBuf);
        final rbd = ByteData.sublistView(recBuf);
        final nextRec = rbd.getFloat64(0, endian).round();
        final nsum = rbd.getFloat64(16, endian).round();

        for (var i = 0; i < nsum; i++) {
          final off = 24 + i * summaryBytes;
          if (off + summaryBytes > 1024) break;
          final startSec = rbd.getFloat64(off, endian);
          final endSec = rbd.getFloat64(off + 8, endian);
          final target = rbd.getInt32(off + 16, endian);
          final center = rbd.getInt32(off + 20, endian);
          final frame = rbd.getInt32(off + 24, endian);
          final dataType = rbd.getInt32(off + 28, endian);
          final startWord = rbd.getInt32(off + 32, endian);
          final endWord = rbd.getInt32(off + 36, endian);

          if (dataType != 2) continue;

          final footerOffsetBytes = (endWord - 4) * 8;
          source.readIntoSync(footerOffsetBytes, footerBuf);
          final fbd = ByteData.sublistView(footerBuf);
          final initSec = fbd.getFloat64(0, endian);
          final intlenSec = fbd.getFloat64(8, endian);
          final rsize = fbd.getFloat64(16, endian).round();
          final recCount = fbd.getFloat64(24, endian).round();
          final coeffCount = (rsize - 2) ~/ 3;

          segments[(target, center)] = SpkType2Segment(
            target: target,
            center: center,
            frame: frame,
            dataType: dataType,
            startSec: startSec,
            endSec: endSec,
            startWord: startWord,
            endWord: endWord,
            initSec: initSec,
            intervalLengthSec: intlenSec,
            rsize: rsize,
            recordCount: recCount,
            coeffCount: coeffCount,
          );
        }
        recordNum = nextRec;
      }

      const requiredKeys = <(int, int)>[(10, 0), (3, 0), (399, 3), (301, 3)];
      var minSec = double.negativeInfinity;
      var maxSec = double.infinity;
      for (final key in requiredKeys) {
        final seg = segments[key];
        if (seg == null) {
          throw FormatException('Required SPK segment target=${key.$1} center=${key.$2} missing.');
        }
        if (seg.startSec > minSec) minSec = seg.startSec;
        if (seg.endSec < maxSec) maxSec = seg.endSec;
      }

      return SpkReader._(source, endian, segments, minSec, maxSec);
    } catch (_) {
      source.closeSync();
      rethrow;
    }
  }

  /// Evaluates position (km) and velocity (km/s) for [target] wrt [center]
  /// at [tdbSec] seconds past J2000.0 TDB.
  CartesianState evalState(int target, int center, double tdbSec) {
    final seg = _segments[(target, center)];
    if (seg == null) {
      throw StateError('SPK segment ($target, $center) not loaded.');
    }
    var idx = ((tdbSec - seg.initSec) / seg.intervalLengthSec).floor();
    if (idx < 0) idx = 0;
    if (idx >= seg.recordCount) idx = seg.recordCount - 1;

    final rec = _getRecord(seg, idx);
    final mid = rec[0];
    final radius = rec[1];
    final tau = (tdbSec - mid) / radius;
    final n = seg.coeffCount;

    _tPoly[0] = 1.0;
    _tPoly[1] = tau;
    _dtPoly[0] = 0.0;
    _dtPoly[1] = 1.0;
    final twoTau = 2.0 * tau;
    for (var k = 2; k < n; k++) {
      _tPoly[k] = twoTau * _tPoly[k - 1] - _tPoly[k - 2];
      _dtPoly[k] = 2.0 * _tPoly[k - 1] + twoTau * _dtPoly[k - 1] - _dtPoly[k - 2];
    }

    var x = 0.0;
    var y = 0.0;
    var z = 0.0;
    var vx = 0.0;
    var vy = 0.0;
    var vz = 0.0;

    const offX = 2;
    final offY = 2 + n;
    final offZ = 2 + 2 * n;

    for (var k = n - 1; k >= 0; k--) {
      final tk = _tPoly[k];
      final dtk = _dtPoly[k];
      final cx = rec[offX + k];
      final cy = rec[offY + k];
      final cz = rec[offZ + k];
      x += cx * tk;
      y += cy * tk;
      z += cz * tk;
      vx += cx * dtk;
      vy += cy * dtk;
      vz += cz * dtk;
    }

    final invRadius = 1.0 / radius;
    return CartesianState(x, y, z, vx * invRadius, vy * invRadius, vz * invRadius);
  }

  Float64List _getRecord(SpkType2Segment seg, int idx) {
    final key = (seg.target, seg.center, idx);
    final cached = _recordCache.remove(key);
    if (cached != null) {
      _recordCache[key] = cached;
      return cached;
    }

    final byteOffset = ((seg.startWord - 1) + idx * seg.rsize) * 8;
    final raw = Uint8List(seg.rsize * 8);
    _source.readIntoSync(byteOffset, raw);

    final bd = ByteData.sublistView(raw);
    final list = Float64List(seg.rsize);
    for (var i = 0; i < seg.rsize; i++) {
      list[i] = bd.getFloat64(i * 8, _endian);
    }

    if (_recordCache.length >= _maxCachedRecords) {
      _recordCache.remove(_recordCache.keys.first);
    }
    _recordCache[key] = list;
    return list;
  }

  void close() {
    _recordCache.clear();
    _source.closeSync();
  }
}
