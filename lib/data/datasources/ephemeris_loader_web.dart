import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';

import '../../calculation/astronomy/de440s_engine.dart';
import 'ephemeris_asset_loader.dart';

Future<EphemerisKernelHandle> loadPlatformKernel({
  String? overrideLocalPath,
}) async {
  final data = await rootBundle.load(EphemerisAssetLoader.assetKey);
  final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  final actual = sha256.convert(bytes).toString().toLowerCase();
  if (actual != DE440sSpkEngine.expectedDe440sSha256) {
    throw StateError(
      'DE440s Web asset SHA-256 verification failed: '
      'expected=${DE440sSpkEngine.expectedDe440sSha256}, actual=$actual',
    );
  }
  return EphemerisKernelHandle(bytes: bytes);
}
