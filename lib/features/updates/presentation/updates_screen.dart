import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/l10n.dart';
import '../../../core/platform/platform_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/version.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/states.dart';
import '../../catalog/domain/catalog_models.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../../install/presentation/app_action_button.dart';
import '../../install/presentation/installed_providers.dart';
import 'updates_providers.dart';

class UpdatesScreen extends ConsumerWidget {
  const UpdatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bridge = ref.watch(packageBridgeProvider);
    final catalog = ref.watch(catalogProvider);
    final installed = ref.watch(installedAppsProvider);
    final updates = ref.watch(updatesProvider);

    if (!bridge.isAndroid) {
      return EmptyState(
        icon: Icons.system_update_alt_rounded,
        title: context.l10n.updatesAndroidOnly,
        message: context.l10n.updatesAndroidOnlyBody,
      );
    }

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

    return RefreshIndicator(
      onRefresh: () => _refresh(ref),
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
                            context.l10n.updatesTitle,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            updates.isEmpty
                                ? context.l10n.noNewerBuilds
                                : context.l10n.updatesAvailable(updates.length),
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
                      tooltip: context.l10n.checkForUpdates,
                      onPressed: () => _refresh(ref),
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                if (updates.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: EmptyState(
                      icon: Icons.check_circle_outline_rounded,
                      title: context.l10n.allAppsUpToDate,
                      message: context.l10n.newReleasesHere,
                    ),
                  )
                else
                  for (final app in updates)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _UpdateRow(app: app),
                    ),
                if (updates.isEmpty)
                  Align(
                    alignment: Alignment.center,
                    child: TextButton(
                      onPressed: () => context.go('/'),
                      child: Text(context.l10n.browseStore),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _refresh(WidgetRef ref) async {
    await ref.read(catalogProvider.notifier).refresh();
    await ref.read(installedAppsProvider.notifier).refresh();
  }
}

class _UpdateRow extends ConsumerWidget {
  const _UpdateRow({required this.app});

  final CatalogApp app;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final installed = ref.watch(
      installedAppsProvider.select((state) => state.value?[app.packageName]),
    );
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
                      ? context.l10n.versionLabel(app.versionName)
                      : context.l10n.installedToLatest(
                          installedVersionLabel(installed),
                          app.versionName,
                        ),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                if (app.resolvedSizeBytes != null)
                  Text(
                    formatBytes(app.resolvedSizeBytes),
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          AppActionButton(app: app, compact: true),
        ],
      ),
    );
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
