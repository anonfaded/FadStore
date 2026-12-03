import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/l10n.dart';
import '../../../shared/sheets/app_sheet.dart';
import '../../../core/platform/package_models.dart';
import '../../../core/platform/platform_providers.dart';
import '../../../core/utils/version.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/states.dart';
import '../../catalog/domain/catalog_models.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../../install/presentation/app_action_button.dart';
import '../../install/presentation/install_controller.dart';
import '../../install/presentation/installed_providers.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bridge = ref.watch(packageBridgeProvider);
    if (!bridge.isAndroid) {
      return EmptyState(
        icon: Icons.devices_rounded,
        title: context.l10n.libraryAndroidOnly,
        message: context.l10n.libraryAndroidOnlyBody,
      );
    }

    final catalog = ref.watch(catalogProvider);
    final installed = ref.watch(installedAppsProvider);

    if (catalog.isLoading &&
        !catalog.hasValue &&
        installed.isLoading &&
        !installed.hasValue) {
      return const LoadingCatalog();
    }

    if (catalog.hasError && !catalog.hasValue) {
      return ErrorState(
        message: catalog.error.toString().replaceFirst(
          'CatalogException: ',
          '',
        ),
        onRetry: () => ref.read(catalogProvider.notifier).refresh(),
      );
    }

    if (installed.hasError && !installed.hasValue) {
      return ErrorState(
        message: context.l10n.couldNotReadInstalledApps,
        onRetry: () => ref.read(installedAppsProvider.notifier).refresh(),
      );
    }

    final snapshot = catalog.value;
    final installedMap = installed.value ?? const {};
    final apps = <CatalogApp>[];
    if (snapshot != null) {
      for (final app in snapshot.apps) {
        if (!app.isAndroid) continue;
        if (installedMap.containsKey(app.packageName)) apps.add(app);
      }
      apps.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(catalogProvider.notifier).refresh();
        await ref.read(installedAppsProvider.notifier).refresh();
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          _PageWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.libraryTitle,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            context.l10n.librarySubtitle,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: context.l10n.refreshInstalled,
                      onPressed: () =>
                          ref.read(installedAppsProvider.notifier).refresh(),
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                if (apps.isEmpty)
                  EmptyState(
                    icon: Icons.apps_rounded,
                    title: context.l10n.noInstalledApps,
                    message: context.l10n.noInstalledAppsBody,
                    action: FilledButton(
                      onPressed: () => context.go('/'),
                      child: Text(context.l10n.browseStore),
                    ),
                  )
                else
                  for (final app in apps)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _LibraryRow(
                        app: app,
                        installed: installedMap[app.packageName],
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LibraryRow extends ConsumerWidget {
  const _LibraryRow({required this.app, required this.installed});

  final CatalogApp app;
  final InstalledPackage? installed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          AppIcon(app: app, size: 54, radius: 14),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  app.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 3),
                Text(
                  installed == null
                      ? context.l10n.installed
                      : context.l10n.installedVersionLabel(
                          installedVersionLabel(installed!),
                        ),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AppActionButton(app: app, compact: true),
          IconButton(
            tooltip: context.l10n.uninstall,
            onPressed: () => _confirmUninstall(context, ref),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmUninstall(BuildContext context, WidgetRef ref) async {
    final confirmed = await showAppConfirmSheet(
      context,
      icon: Icons.delete_outline_rounded,
      title: context.l10n.uninstallTitle(app.name),
      body: context.l10n.uninstallBody,
      confirmLabel: context.l10n.uninstall,
      destructive: true,
    );
    if (confirmed) {
      await ref.read(installControllerProvider.notifier).uninstall(app);
    }
  }
}

class _PageWidth extends StatelessWidget {
  const _PageWidth({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth < 600 ? 16.0 : 28.0;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontal),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
