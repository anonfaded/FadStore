import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/platform/download_path.dart';
import '../../../core/platform/package_bridge.dart';
import '../../../core/platform/package_models.dart';
import '../../../core/platform/platform_providers.dart';
import '../../../core/providers/core_providers.dart';
import '../../catalog/domain/catalog_models.dart';
import 'installed_providers.dart';

enum InstallPhase { downloading, verifying, installing, awaitingUser, error }

enum InstallProblem {
  noAndroidBuild,
  permission,
  noCompatibleBuild,
  packageMismatch,
  olderBuild,
  signerMismatch,
  timeout,
  connection,
  server,
  downloadFailed,
  installerRejected,
  uninstallFailed,
  launchFailed,
  noDownload,
  browserFailed,
}

class InstallFailure implements Exception {
  const InstallFailure(this.problem, {this.detail});

  final InstallProblem problem;
  final String? detail;
}

@immutable
class InstallTaskState {
  const InstallTaskState({
    required this.phase,
    this.progress = 0,
    this.problem,
    this.detail,
  });

  final InstallPhase phase;
  final double progress;
  final InstallProblem? problem;
  final String? detail;

  bool get isBusy => phase != InstallPhase.error;
}

final installControllerProvider =
    NotifierProvider<InstallController, Map<String, InstallTaskState>>(
      InstallController.new,
    );

class InstallController extends Notifier<Map<String, InstallTaskState>> {
  final Map<String, CancelToken> _cancelTokens = {};
  final Map<String, int> _lastPercent = {};

  @override
  Map<String, InstallTaskState> build() => const {};

  Future<void> install(
    CatalogApp app, {
    String? downloadingText,
    String? installingText,
  }) async {
    final bridge = ref.read(packageBridgeProvider);
    if (!bridge.isAndroid) {
      await downloadInBrowser(app);
      return;
    }
    if (state[app.id]?.isBusy == true) return;

    if (app.androidVariants.isEmpty) {
      _update(
        app.id,
        const InstallTaskState(
          phase: InstallPhase.error,
          problem: InstallProblem.noAndroidBuild,
        ),
      );
      return;
    }

    final canInstall = await bridge.canInstallPackages();
    if (!canInstall) {
      await bridge.openInstallSettings();
      _update(
        app.id,
        const InstallTaskState(
          phase: InstallPhase.error,
          problem: InstallProblem.permission,
        ),
      );
      return;
    }

    final before = (await bridge.installedVersions([
      app.packageName,
    ]))[app.packageName];
    final abis = await bridge.deviceAbis();
    final variant = app.variantForAbis(abis);
    if (variant == null) {
      _update(
        app.id,
        const InstallTaskState(
          phase: InstallPhase.error,
          problem: InstallProblem.noCompatibleBuild,
        ),
      );
      return;
    }

    final cancelToken = CancelToken();
    _cancelTokens[app.id] = cancelToken;
    _lastPercent.remove(app.id);
    var keepNotification = false;

    try {
      final directory = await fadStoreDownloadDirectory();
      final safeName = '${app.id}-${app.versionName}-${variant.abi}.apk'
          .replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
      final path = '$directory/$safeName';

      _update(
        app.id,
        const InstallTaskState(phase: InstallPhase.downloading, progress: 0),
      );
      await _startNotification(bridge, app.name, downloadingText ?? '');

      await ref
          .read(dioProvider)
          .download(
            variant.url,
            path,
            cancelToken: cancelToken,
            onReceiveProgress: (received, total) {
              if (total <= 0) return;
              final percent = (received * 100 / total).clamp(0, 100).toDouble();
              final bucket = percent.floor();
              if (_lastPercent[app.id] == bucket) return;
              _lastPercent[app.id] = bucket;
              _update(
                app.id,
                InstallTaskState(
                  phase: InstallPhase.downloading,
                  progress: percent,
                ),
              );
              if (bucket % 5 == 0) {
                _updateNotification(
                  bridge,
                  app.name,
                  '${downloadingText ?? ''} $bucket%'.trim(),
                  bucket,
                );
              }
            },
          );

      _update(app.id, const InstallTaskState(phase: InstallPhase.verifying));
      _updateNotification(
        bridge,
        app.name,
        installingText ?? downloadingText ?? '',
        100,
      );

      final info = await bridge.inspectApk(path);
      if (info.packageName != app.packageName) {
        throw const InstallFailure(InstallProblem.packageMismatch);
      }
      if (app.versionCode > 0 && info.versionCode < app.versionCode) {
        throw const InstallFailure(InstallProblem.olderBuild);
      }
      final pinned = app.signingCertSha256;
      if (pinned != null &&
          info.signerSha256 != null &&
          !_sameHex(pinned, info.signerSha256!)) {
        throw const InstallFailure(InstallProblem.signerMismatch);
      }

      _update(app.id, const InstallTaskState(phase: InstallPhase.installing));
      _updateNotification(
        bridge,
        app.name,
        installingText ?? downloadingText ?? '',
        -1,
      );

      await bridge.installApk(
        path: path,
        packageName: app.packageName,
        versionCode: app.versionCode,
        sha256: variant.sha256,
        signerSha256: pinned,
      );

      keepNotification = true;
      _update(app.id, const InstallTaskState(phase: InstallPhase.awaitingUser));

      unawaited(_awaitInstall(app, before, bridge));
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) {
        _remove(app.id);
      } else {
        _update(
          app.id,
          InstallTaskState(
            phase: InstallPhase.error,
            problem: _problemFor(error).problem,
            detail: _problemFor(error).detail,
          ),
        );
      }
    } on InstallFailure catch (failure) {
      _update(
        app.id,
        InstallTaskState(
          phase: InstallPhase.error,
          problem: failure.problem,
          detail: failure.detail,
        ),
      );
    } on PlatformException {
      _update(
        app.id,
        const InstallTaskState(
          phase: InstallPhase.error,
          problem: InstallProblem.installerRejected,
        ),
      );
    } catch (error) {
      _update(
        app.id,
        InstallTaskState(
          phase: InstallPhase.error,
          problem: InstallProblem.downloadFailed,
          detail: error.toString(),
        ),
      );
    } finally {
      _cancelTokens.remove(app.id);
      if (!keepNotification) await _stopNotification(bridge);
    }
  }

  Future<void> _awaitInstall(
    CatalogApp app,
    InstalledPackage? before,
    PackageBridge bridge,
  ) async {
    for (var attempt = 0; attempt < 120; attempt++) {
      await Future<void>.delayed(const Duration(seconds: 1));
      final after = (await bridge.installedVersions([
        app.packageName,
      ]))[app.packageName];
      if (after != null && _isNewer(after, before)) {
        _remove(app.id);
        await _stopNotification(bridge);
        await ref.read(installedAppsProvider.notifier).refresh();
        return;
      }
    }
    _remove(app.id);
    await _stopNotification(bridge);
    await ref.read(installedAppsProvider.notifier).refresh();
  }

  Future<void> uninstall(CatalogApp app) async {
    final bridge = ref.read(packageBridgeProvider);
    if (!bridge.isAndroid) return;
    try {
      await bridge.uninstallApp(app.packageName);
      for (var attempt = 0; attempt < 45; attempt++) {
        await Future<void>.delayed(const Duration(seconds: 1));
        final installed = await bridge.installedVersions([app.packageName]);
        if (!installed.containsKey(app.packageName)) {
          await ref.read(installedAppsProvider.notifier).refresh();
          return;
        }
      }
    } on PlatformException {
      _update(
        app.id,
        const InstallTaskState(
          phase: InstallPhase.error,
          problem: InstallProblem.uninstallFailed,
        ),
      );
    }
  }

  Future<void> launch(CatalogApp app) async {
    final bridge = ref.read(packageBridgeProvider);
    if (!bridge.isAndroid) return;
    try {
      await bridge.launchApp(app.packageName);
    } on PlatformException {
      _update(
        app.id,
        const InstallTaskState(
          phase: InstallPhase.error,
          problem: InstallProblem.launchFailed,
        ),
      );
    }
  }

  Future<void> downloadInBrowser(CatalogApp app, {AppVariant? variant}) async {
    final selected =
        variant ??
        app.defaultVariantForPlatform(_webPlatform) ??
        _firstVariant(app);
    if (selected == null) {
      _update(
        app.id,
        const InstallTaskState(
          phase: InstallPhase.error,
          problem: InstallProblem.noDownload,
        ),
      );
      return;
    }

    final launched = await launchUrl(
      Uri.parse(selected.url),
      mode: LaunchMode.externalApplication,
    );
    if (!launched) {
      _update(
        app.id,
        const InstallTaskState(
          phase: InstallPhase.error,
          problem: InstallProblem.browserFailed,
        ),
      );
    }
  }

  void cancel(String appId) {
    _cancelTokens.remove(appId)?.cancel('Cancelled by the user.');
    _lastPercent.remove(appId);
    _remove(appId);
  }

  void dismissError(String appId) {
    if (state[appId]?.phase == InstallPhase.error) _remove(appId);
  }

  AppVariant? _firstVariant(CatalogApp app) {
    if (app.variants.isEmpty) return null;
    return app.variants.first;
  }

  String get _webPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.windows:
        return 'windows';
      case TargetPlatform.macOS:
        return 'macos';
      case TargetPlatform.linux:
        return 'linux';
      case TargetPlatform.android:
        return 'android';
      default:
        return 'linux';
    }
  }

  bool _isNewer(InstalledPackage after, InstalledPackage? before) {
    if (before == null) return true;
    if (after.versionCode > before.versionCode) return true;
    if (after.versionCode < before.versionCode) return false;
    return after.versionName != before.versionName;
  }

  bool _sameHex(String left, String right) {
    String normalize(String value) => value
        .replaceFirst(RegExp('^sha256:', caseSensitive: false), '')
        .replaceAll(':', '')
        .trim()
        .toLowerCase();
    return normalize(left) == normalize(right);
  }

  InstallFailure _problemFor(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return const InstallFailure(InstallProblem.timeout);
      case DioExceptionType.connectionError:
        return const InstallFailure(InstallProblem.connection);
      case DioExceptionType.badResponse:
        return InstallFailure(
          InstallProblem.server,
          detail: '${error.response?.statusCode ?? '?'}',
        );
      default:
        return const InstallFailure(InstallProblem.downloadFailed);
    }
  }

  Future<void> _startNotification(
    PackageBridge bridge,
    String title,
    String text,
  ) async {
    try {
      await bridge.startDownloadNotification(title: title, text: text);
    } catch (_) {
      // Notifications are best-effort; never block an install.
    }
  }

  void _updateNotification(
    PackageBridge bridge,
    String title,
    String text,
    int progress,
  ) {
    unawaited(() async {
      try {
        await bridge.updateDownloadNotification(
          title: title,
          text: text,
          progress: progress,
        );
      } catch (_) {
        // Best effort.
      }
    }());
  }

  Future<void> _stopNotification(PackageBridge bridge) async {
    try {
      await bridge.stopDownloadNotification();
    } catch (_) {
      // Best effort.
    }
  }

  void _update(String appId, InstallTaskState next) {
    state = {...state, appId: next};
  }

  void _remove(String appId) {
    if (!state.containsKey(appId)) return;
    final next = Map<String, InstallTaskState>.of(state)..remove(appId);
    state = next;
  }
}
