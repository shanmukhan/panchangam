import 'dart:io';
import 'dart:typed_data';

import 'spk_byte_source.dart';

final class _RandomAccessFileSpkByteSource implements SpkByteSource {
  const _RandomAccessFileSpkByteSource(this._raf);

  final RandomAccessFile _raf;

  @override
  void readIntoSync(int byteOffset, Uint8List buffer) {
    _raf.setPositionSync(byteOffset);
    final n = _raf.readIntoSync(buffer);
    if (n < buffer.length) {
      throw FormatException(
        'Unexpected EOF reading SPK at offset $byteOffset (wanted ${buffer.length}, got $n).',
      );
    }
  }

  @override
  void closeSync() => _raf.closeSync();
}

SpkByteSource openFileSpkByteSourceImpl(String filePath) {
  final file = File(filePath);
  if (!file.existsSync()) {
    throw FileSystemException('SPK kernel not found', filePath);
  }
  return _RandomAccessFileSpkByteSource(file.openSync(mode: FileMode.read));
}
