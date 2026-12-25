import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../../calculation/astronomy/de440s_engine.dart';
import 'ephemeris_asset_loader.dart';

const _channel = MethodChannel(
  'com.telugupanchangam.panchangam/ephemeris_asset',
);

Future<EphemerisKernelHandle> loadPlatformKernel({
  String? overrideLocalPath,
}) async {
  final path = await _ensureLocalDe440sPath(
    overrideLocalPath: overrideLocalPath,
  );
  return EphemerisKernelHandle(filePath: path);
}

Future<String> _ensureLocalDe440sPath({
  String? overrideLocalPath,
}) async {
  if (overrideLocalPath != null && File(overrideLocalPath).existsSync()) {
    await _verifySha256(overrideLocalPath);
    return overrideLocalPath;
  }

  final devFile = File(EphemerisAssetLoader.assetKey);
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
      'assetKey': EphemerisAssetLoader.assetKey,
      'destPath': destPath,
      'expectedSha256': DE440sSpkEngine.expectedDe440sSha256,
    });
    return destPath;
  }

  destFile.parent.createSync(recursive: true);
  final data = await rootBundle.load(EphemerisAssetLoader.assetKey);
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

Future<bool> _matchesExpectedSha(String path) async {
  final digest = await sha256.bind(File(path).openRead()).first;
  return digest.toString().toLowerCase() ==
      DE440sSpkEngine.expectedDe440sSha256;
}

Future<void> _verifySha256(String path) async {
  final digest = await sha256.bind(File(path).openRead()).first;
  final actual = digest.toString().toLowerCase();
  if (actual != DE440sSpkEngine.expectedDe440sSha256) {
    throw StateError(
      'DE440s SHA-256 verification failed at $path: '
      'expected=${DE440sSpkEngine.expectedDe440sSha256}, actual=$actual',
    );
  }
}
