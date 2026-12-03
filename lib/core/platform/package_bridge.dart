import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package_models.dart';

/// The only Dart object that talks to Android package APIs.
class PackageBridge {
  static const MethodChannel _channel = MethodChannel(
    'com.fadseclab.apps/packages',
  );

  bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<List<String>> deviceAbis() async {
    if (!isAndroid) return const [];
    final result = await _channel.invokeListMethod<String>('deviceAbis');
    return result ?? const [];
  }

  Future<Map<String, InstalledPackage>> installedVersions(
    Iterable<String> packages,
  ) async {
    if (!isAndroid) return const {};
    final result = await _channel.invokeMethod<Map<Object?, Object?>>(
      'installedVersions',
      {'packages': packages.toList(growable: false)},
    );
    if (result == null) return const {};
    final output = <String, InstalledPackage>{};
    for (final value in result.values) {
      if (value is! Map) continue;
      final installed = InstalledPackage.fromMap(value);
      if (installed.packageName.isNotEmpty) {
        output[installed.packageName] = installed;
      }
    }
    return output;
  }

  Future<bool> canInstallPackages() async {
    if (!isAndroid) return false;
    return await _channel.invokeMethod<bool>('canInstallPackages') ?? false;
  }

  Future<bool> openInstallSettings() async {
    if (!isAndroid) return false;
    return await _channel.invokeMethod<bool>('openInstallSettings') ?? false;
  }

  Future<ApkInfo> inspectApk(String path) async {
    final result = await _channel.invokeMethod<Map<Object?, Object?>>(
      'inspectApk',
      {'path': path},
    );
    if (result == null) {
      throw StateError('Could not inspect the downloaded APK.');
    }
    return ApkInfo.fromMap(result);
  }

  Future<bool> installApk({
    required String path,
    required String packageName,
    int versionCode = 0,
    String? sha256,
    String? signerSha256,
  }) async {
    return await _channel.invokeMethod<bool>('installApk', {
          'path': path,
          'packageName': packageName,
          'versionCode': versionCode,
          'sha256': sha256,
          'signerSha256': signerSha256,
        }) ??
        false;
  }

  Future<bool> uninstallApp(String packageName) async {
    return await _channel.invokeMethod<bool>('uninstallApp', {
          'packageName': packageName,
        }) ??
        false;
  }

  Future<bool> launchApp(String packageName) async {
    return await _channel.invokeMethod<bool>('launchApp', {
          'packageName': packageName,
        }) ??
        false;
  }

  Future<void> startDownloadNotification({
    required String title,
    required String text,
  }) async {
    if (!isAndroid) return;
    await _channel.invokeMethod<bool>('startDownloadNotification', {
      'title': title,
      'text': text,
    });
  }

  Future<void> updateDownloadNotification({
    required String title,
    required String text,
    required int progress,
  }) async {
    if (!isAndroid) return;
    await _channel.invokeMethod<bool>('updateDownloadNotification', {
      'title': title,
      'text': text,
      'progress': progress,
    });
  }

  Future<void> stopDownloadNotification() async {
    if (!isAndroid) return;
    await _channel.invokeMethod<bool>('stopDownloadNotification');
  }
}
