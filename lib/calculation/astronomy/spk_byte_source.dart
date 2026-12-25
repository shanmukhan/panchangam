import 'dart:typed_data';

import 'spk_file_source_stub.dart'
    if (dart.library.io) 'spk_file_source_io.dart' as file_src;

/// Abstract random-access byte source for NAIF DAF/SPK binary kernels.
///
/// Decouples [SpkReader] from `dart:io` so the exact same pure-Dart DE440s
/// Chebyshev engine runs on Android, iOS, macOS, Linux, Windows, AND Web!
abstract interface class SpkByteSource {
  void readIntoSync(int byteOffset, Uint8List buffer);
  void closeSync();
}

/// Zero-copy in-memory [SpkByteSource] backed by a [Uint8List] (used on Flutter Web).
final class InMemorySpkByteSource implements SpkByteSource {
  const InMemorySpkByteSource(this._bytes);

  final Uint8List _bytes;

  @override
  void readIntoSync(int byteOffset, Uint8List buffer) {
    final end = byteOffset + buffer.length;
    if (byteOffset < 0 || end > _bytes.length) {
      throw RangeError(
        'SPK read out of bounds: offset=$byteOffset, len=${buffer.length}, size=${_bytes.length}',
      );
    }
    buffer.setRange(0, buffer.length, _bytes, byteOffset);
  }

  @override
  void closeSync() {
    // Nothing to release for an in-memory Uint8List view.
  }
}

/// Opens a local filesystem `.bsp` file on `dart:io` platforms.
SpkByteSource openFileSpkByteSource(String filePath) =>
    file_src.openFileSpkByteSourceImpl(filePath);
