import 'dart:collection';
import 'dart:io';
import 'dart:typed_data';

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
/// Implements the public NASA/JPL NAIF DAF & SPK Type-2 specification:
///   - Reads only segment directory headers at open (~2 KB).
///   - Evaluates individual Chebyshev records via [RandomAccessFile] with a
///     bounded in-memory LRU cache (~64 records ≈ 20 KB), never loading the
///     32.7 MB `de440s.bsp` kernel into RAM (Spike 0 Gate G5).
class SpkReader {
  SpkReader._(
    this._raf,
    this._endian,
    this._segments,
    this._minTdbSec,
    this._maxTdbSec,
  );

  final RandomAccessFile _raf;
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

  /// Opens a local `.bsp` SPK file for synchronous random-access reads.
  static SpkReader openSync(String filePath) {
    final file = File(filePath);
    if (!file.existsSync()) {
      throw FileSystemException('SPK kernel not found', filePath);
    }
    final raf = file.openSync(mode: FileMode.read);
    try {
      final header = Uint8List(1024);
      final readBytes = raf.readIntoSync(header);
      if (readBytes < 1024) {
        throw const FormatException('Invalid DAF/SPK file: shorter than 1024 bytes.');
      }

      final idWord = String.fromCharCodes(header.sublist(0, 8)).trim();
      if (!idWord.startsWith('DAF/SPK')) {
        throw FormatException('Unsupported DAF ID word: "$idWord" (expected DAF/SPK).');
      }

      // Binary format marker at byte offset 88..96: "LTL-IEEE" or "BIG-IEEE".
      final locFmt = String.fromCharCodes(header.sublist(88, 96)).trim();
      final endian = switch (locFmt) {
        'LTL-IEEE' => Endian.little,
        'BIG-IEEE' => Endian.big,
        _ => Endian.little, // Older DAF files default to host/little on modern systems.
      };

      final bd = ByteData.sublistView(header);
      final nd = bd.getInt32(8, endian);
      final ni = bd.getInt32(12, endian);
      final fward = bd.getInt32(76, endian);

      if (nd != 2 || ni != 6) {
        throw FormatException('Unexpected SPK summary format ND=$nd, NI=$ni (expected 2, 6).');
      }

      // Summary size in 8-byte double words: ND + ceil(NI / 2) = 2 + 3 = 5 words = 40 bytes.
      final summaryBytes = (nd + ((ni + 1) ~/ 2)) * 8;
      final segments = <(int, int), SpkType2Segment>{};

      var recordNum = fward;
      final recBuf = Uint8List(1024);
      final footerBuf = Uint8List(32);

      while (recordNum > 0) {
        raf.setPositionSync((recordNum - 1) * 1024);
        final n = raf.readIntoSync(recBuf);
        if (n < 1024) break;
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

          // Read the 4-double Type-2 directory footer at the end of the segment.
          final footerOffsetBytes = (endWord - 4) * 8;
          raf.setPositionSync(footerOffsetBytes);
          raf.readIntoSync(footerBuf);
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

      // Compute shared coverage bounds across the 4 required Panchangam segments:
      // Sun (10 wrt 0), EMB (3 wrt 0), Earth (399 wrt 3), Moon (301 wrt 3).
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

      return SpkReader._(raf, endian, segments, minSec, maxSec);
    } catch (_) {
      raf.closeSync();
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

    // Chebyshev polynomials T_k(tau) and derivatives dT_k/dtau = 2 T_{k-1} + 2*tau*T'_{k-1} - T'_{k-2}.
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

    // Sum from highest order down to 0 for best floating-point conditioning.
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
    _raf.setPositionSync(byteOffset);
    _raf.readIntoSync(raw);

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
    _raf.closeSync();
  }
}
