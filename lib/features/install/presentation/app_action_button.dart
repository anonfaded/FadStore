import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../shared/links/external_link_dialog.dart';
import '../../../core/extensions/l10n.dart';
import '../../../core/platform/platform_providers.dart';
import '../../../core/utils/version.dart';
import '../../../shared/sheets/app_download_sheet.dart';
import '../../../shared/widgets/motion.dart';
import '../../store/domain/store_models.dart';
import 'install_controller.dart';
import 'install_problem_text.dart';
import 'installed_providers.dart';

class AppActionButton extends ConsumerWidget {
  const AppActionButton({
    super.key,
    required this.app,
    this.compact = false,
    this.showErrors = false,
    this.preferGet = false,
  });

  final StoreApp app;
  final bool compact;
  final bool showErrors;

  /// Uses a single "Get" action label on detail pages.
  final bool preferGet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bridge = ref.watch(packageBridgeProvider);
    final task = ref.watch(
      installControllerProvider.select((state) => state[app.id]),
    );
    final installed = ref.watch(
      installedAppsProvider.select((state) => state.value?[app.packageName]),
    );

    final l10n = context.l10n;

    if (showErrors) {
      ref.listen(installControllerProvider.select((state) => state[app.id]), (
        previous,
        next,
      ) {
        if (next?.phase == InstallPhase.error &&
            next?.problem != null &&
            next?.problem != previous?.problem) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(installProblemText(context, next!))),
          );
        }
      });
    }

    final isAndroid = bridge.isAndroid;
    final hasAndroidBuild = app.androidVariants.isNotEmpty;
    final webPlatform = _currentWebPlatform;
    final platformVariant = webPlatform == null
        ? null
        : app.defaultVariantForPlatform(webPlatform);
    final iosUrl = app.iosListingUrl;

    String label;
    bool enabled;
    VoidCallback? onPressed;
    Widget? leading;
    bool loading = false;
    String? disabledTooltip;
    IconData? actionIcon;

    if (!isAndroid) {
      if (webPlatform == 'ios') {
        if (iosUrl != null) {
          label = (compact ? l10n.get : l10n.getForIos).toUpperCase();
          actionIcon = preferGet ? null : Icons.phone_iphone_rounded;
          enabled = true;
          onPressed = () => openExternalLink(
            context,
            url: iosUrl,
            title: l10n.openIosTitle,
            icon: Icons.phone_iphone_rounded,
          );
        } else if (app.hasIos) {
          label = l10n.comingSoon.toUpperCase();
          enabled = false;
        } else {
          label = (compact ? l10n.notAvailableShort : l10n.unavailable)
              .toUpperCase();
          enabled = false;
          disabledTooltip = l10n.notAvailableForPlatform;
        }
      } else if (platformVariant != null) {
        label =
            (preferGet
                    ? l10n.get
                    : compact
                    ? l10n.download
                    : webPlatform == 'android'
                    ? l10n.downloadApk
                    : l10n.download)
                .toUpperCase();
        actionIcon = preferGet ? null : Icons.download_rounded;
        enabled = true;
        onPressed = () => _downloadOrQr(context, ref, app, platformVariant);
      } else if (app.androidVariants.isNotEmpty) {
        label =
            (preferGet
                    ? l10n.get
                    : compact
                    ? l10n.download
                    : l10n.downloadApk)
                .toUpperCase();
        actionIcon = preferGet ? null : Icons.download_rounded;
        enabled = true;
        onPressed = () =>
            _downloadOrQr(context, ref, app, app.defaultAndroidVariant);
      } else if (iosUrl != null) {
        label = (compact ? l10n.get : l10n.getForIos).toUpperCase();
        actionIcon = preferGet ? null : Icons.phone_iphone_rounded;
        enabled = true;
        onPressed = () => openExternalLink(
          context,
          url: iosUrl,
          title: l10n.openIosTitle,
          icon: Icons.phone_iphone_rounded,
        );
      } else {
        label = (compact ? l10n.notAvailableShort : l10n.unavailable)
            .toUpperCase();
        actionIcon = Icons.block_rounded;
        enabled = false;
        disabledTooltip = l10n.notAvailableForPlatform;
      }
    } else if (!app.isAndroid || !hasAndroidBuild) {
      if (iosUrl != null) {
        label = (compact ? l10n.get : l10n.getForIos).toUpperCase();
        actionIcon = preferGet ? null : Icons.phone_iphone_rounded;
        enabled = true;
        onPressed = () => openExternalLink(
          context,
          url: iosUrl,
          title: l10n.openIosTitle,
          icon: Icons.phone_iphone_rounded,
        );
      } else {
        label = (compact ? l10n.view : l10n.viewOnWeb).toUpperCase();
        actionIcon = Icons.language_rounded;
        enabled = true;
        onPressed = () => openExternalLink(
          context,
          url: '${AppConfig.websiteUrl}/app/${app.id}',
          title: l10n.openStorePageTitle,
          icon: Icons.language_rounded,
        );
      }
    } else if (task != null && task.isBusy) {
      switch (task.phase) {
        case InstallPhase.downloading:
          label = '${task.progress.floor()}%';
          break;
        case InstallPhase.verifying:
          label = l10n.verifying.toUpperCase();
          break;
        case InstallPhase.installing:
        case InstallPhase.awaitingUser:
          label = l10n.installing.toUpperCase();
          break;
        case InstallPhase.error:
          label = l10n.retry.toUpperCase();
          break;
      }
      enabled = false;
      onPressed = null;
      loading = task.phase != InstallPhase.downloading;
      if (task.phase == InstallPhase.downloading) {
        leading = SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            value: task.progress <= 0 ? null : task.progress / 100,
            strokeWidth: 2,
          ),
        );
      }
    } else if (task?.phase == InstallPhase.error) {
      label = l10n.retry.toUpperCase();
      actionIcon = Icons.refresh_rounded;
      enabled = true;
      onPressed = () {
        ref.read(installControllerProvider.notifier).dismissError(app.id);
        _install(context, ref, app);
      };
    } else if (installed != null) {
      final update = isUpdateAvailable(app: app, installed: installed);
      label = (update ? l10n.update : l10n.open).toUpperCase();
      actionIcon = update
          ? Icons.system_update_alt_rounded
          : Icons.open_in_new_rounded;
      enabled = true;
      onPressed = () {
        final controller = ref.read(installControllerProvider.notifier);
        if (update) {
          _install(context, ref, app);
        } else {
          controller.launch(app);
        }
      };
    } else {
      label = (preferGet ? l10n.get : l10n.install).toUpperCase();
      actionIcon = preferGet ? null : Icons.download_rounded;
      enabled = true;
      onPressed = () => _install(context, ref, app);
    }

    final height = compact ? 36.0 : 48.0;
    final textStyle = TextStyle(
      fontWeight: FontWeight.w700,
      fontSize: compact ? 12 : 14,
      letterSpacing: 0.4,
    );

    final button = FilledButton(
      onPressed: enabled ? onPressed : null,
      style: FilledButton.styleFrom(
        minimumSize: Size(compact ? 92 : 132, height),
        padding: EdgeInsets.symmetric(horizontal: compact ? 16 : 22),
        shape: const StadiumBorder(),
        textStyle: textStyle,
        disabledBackgroundColor: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest,
        disabledForegroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      child: AnimatedSwitcher(
        duration: AppMotion.duration(context, AppMotion.normal),
        switchInCurve: AppMotion.curve,
        switchOutCurve: Curves.easeInCubic,
        child: Row(
          key: ValueKey(label),
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[leading, const SizedBox(width: 8)],
            if (loading) ...[
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 8),
            ] else if (actionIcon != null) ...[
              Icon(actionIcon, size: compact ? 14 : 18),
              SizedBox(width: compact ? 6 : 8),
            ],
            Text(label),
          ],
        ),
      ),
    );

    if (disabledTooltip == null) return button;
    return Tooltip(message: disabledTooltip, child: button);
  }

  String? get _currentWebPlatform {
    if (!kIsWeb) return null;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'android';
      case TargetPlatform.iOS:
        return 'ios';
      case TargetPlatform.windows:
        return 'windows';
      case TargetPlatform.macOS:
        return 'macos';
      case TargetPlatform.linux:
        return 'linux';
      default:
        return null;
    }
  }

  void _install(BuildContext context, WidgetRef ref, StoreApp app) {
    ref
        .read(installControllerProvider.notifier)
        .install(
          app,
          downloadingText: context.l10n.downloading,
          installingText: context.l10n.installing,
        );
  }

  Future<void> _downloadOrQr(
    BuildContext context,
    WidgetRef ref,
    StoreApp app,
    AppVariant? variant,
  ) async {
    final selected = variant ?? app.defaultAndroidVariant;
    if (selected == null) return;
    if (_isDesktopWeb && selected.platform == 'android') {
      await showAppDownloadSheet(context, app: app, variant: selected);
      return;
    }
    await _download(context, ref, app, selected);
  }

  bool get _isDesktopWeb =>
      kIsWeb &&
      defaultTargetPlatform != TargetPlatform.android &&
      defaultTargetPlatform != TargetPlatform.iOS;

  Future<void> _download(
    BuildContext context,
    WidgetRef ref,
    StoreApp app,
    AppVariant? variant,
  ) async {
    final selected = variant ?? app.defaultAndroidVariant;
    if (selected == null) return;
    final confirmed = await confirmExternalLink(
      context,
      url: selected.url,
      title: context.l10n.openDownloadTitle(app.name),
      subtitle: context.l10n.downloadLinkBody,
      icon: Icons.download_rounded,
    );
    if (!confirmed || !context.mounted) return;
    await ref
        .read(installControllerProvider.notifier)
        .downloadInBrowser(app, variant: selected);
  }
}
