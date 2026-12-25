import 'dart:typed_data';

import 'ephemeris_loader_web.dart'
    if (dart.library.io) 'ephemeris_loader_io.dart' as platform_loader;

/// Platform-neutral handle to the verified NASA JPL `de440s.bsp` kernel:
/// either a local filesystem [filePath] (Android/iOS/Desktop) or an in-memory
/// [bytes] buffer (Flutter Web).
class EphemerisKernelHandle {
  const EphemerisKernelHandle({this.filePath, this.bytes});

  final String? filePath;
  final Uint8List? bytes;
}

/// Cross-platform loader and SHA-256 verifier for `assets/ephemeris/de440s.bsp`.
class EphemerisAssetLoader {
  const EphemerisAssetLoader._();

  static const String assetKey = 'assets/ephemeris/de440s.bsp';

  /// Loads and SHA-256 verifies `de440s.bsp` for the active platform.
  static Future<EphemerisKernelHandle> loadKernel({
    String? overrideLocalPath,
  }) =>
      platform_loader.loadPlatformKernel(overrideLocalPath: overrideLocalPath);
}
