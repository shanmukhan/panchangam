import 'spk_byte_source.dart';

SpkByteSource openFileSpkByteSourceImpl(String filePath) {
  throw UnsupportedError(
    'Filesystem SPK reads are unavailable on Web; use SpkReader.fromBytes() instead.',
  );
}
