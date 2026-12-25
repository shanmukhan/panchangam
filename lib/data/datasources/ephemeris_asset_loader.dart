import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../../calculation/astronomy/de440s_engine.dart';

/// Extracts and verifies the unmodified NASA JPL `de440s.bsp` ephemeris file
/// onto local app storage for random-access reads.
///
/// On Android, uses a native `AssetManager` streaming [MethodChannel] (64 KB
/// buffer) so the 32.7 MB file is NEVER loaded into RAM via `rootBundle.load()`
/// (Spike 0 Gate G5). On desktop/iOS, checks local/bundle path first and falls
/// back safely when running tests or desktop previews.
class EphemerisAssetLoader {
  const EphemerisAssetLoader._();

  static const _channel = MethodChannel(
    'com.telugupanchangam.panchangam/ephemeris_asset',
  );

  static const String assetKey = 'assets/ephemeris/de440s.bsp';

  /// Ensures `de440s.bsp` exists at a random-access filesystem path and matches
  /// [DE440sSpkEngine.expectedDe440sSha256].
  static Future<String> ensureLocalDe440sPath({
    String? overrideLocalPath,
  }) async {
    if (overrideLocalPath != null && File(overrideLocalPath).existsSync()) {
      await _verifySha256(overrideLocalPath);
      return overrideLocalPath;
    }

    // Direct workspace path when running desktop/dev builds.
    final devFile = File(assetKey);
    if (!Platform.isAndroid && !Platform.isIOS && devFile.existsSync()) {
      await _verifySha256(devFile.path);
      return devFile.path;
    }

    final supportDir = await getApplicationSupportDirectory();
    final destPath = '${supportDir.path}/ephemeris/de440s.bsp';
    final destFile = File(destPath);

    if (destFile.existsSync()) {
      final ok = await _matchesExpectedSha(destPath);
      if (ok) return destPath;
    }

    if (Platform.isAndroid) {
      await _channel.invokeMethod<String>('extractAssetStreaming', {
        'assetKey': assetKey,
        'destPath': destPath,
        'expectedSha256': DE440sSpkEngine.expectedDe440sSha256,
      });
      return destPath;
    }

    // Desktop / iOS fallback: copy from Flutter asset bundle and verify SHA-256.
    destFile.parent.createSync(recursive: true);
    final data = await rootBundle.load(assetKey);
    final tmp = File('$destPath.tmp');
    await tmp.writeAsBytes(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      flush: true,
    );
    await _verifySha256(tmp.path);
    if (destFile.existsSync()) destFile.deleteSync();
    tmp.renameSync(destPath);
    return destPath;
  }

  static Future<bool> _matchesExpectedSha(String path) async {
    final digest = await sha256.bind(File(path).openRead()).first;
    return digest.toString().toLowerCase() ==
        DE440sSpkEngine.expectedDe440sSha256;
  }

  static Future<void> _verifySha256(String path) async {
    final digest = await sha256.bind(File(path).openRead()).first;
    final actual = digest.toString().toLowerCase();
    if (actual != DE440sSpkEngine.expectedDe440sSha256) {
      throw StateError(
        'DE440s SHA-256 verification failed at $path: '
        'expected=${DE440sSpkEngine.expectedDe440sSha256}, actual=$actual',
      );
    }
  }
}
