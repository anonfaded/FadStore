import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/platform/package_models.dart';
import '../../../core/platform/platform_providers.dart';
import '../../catalog/domain/catalog_models.dart';
import '../../catalog/presentation/catalog_providers.dart';

final installedAppsProvider =
    AsyncNotifierProvider<
      InstalledAppsController,
      Map<String, InstalledPackage>
    >(InstalledAppsController.new);

class InstalledAppsController
    extends AsyncNotifier<Map<String, InstalledPackage>> {
  @override
  Future<Map<String, InstalledPackage>> build() async {
    final catalog = await ref.watch(catalogProvider.future);
    return _loadFor(catalog);
  }

  Future<Map<String, InstalledPackage>> _loadFor(
    CatalogSnapshot catalog,
  ) async {
    final bridge = ref.read(packageBridgeProvider);
    if (!bridge.isAndroid) return const {};

    final packages = catalog.apps
        .where((app) => app.isAndroid && app.packageName.isNotEmpty)
        .map((app) => app.packageName)
        .toSet()
        .toList(growable: false);
    if (packages.isEmpty) return const {};

    return bridge.installedVersions(packages);
  }

  Future<void> refresh() async {
    final catalog = await ref.read(catalogProvider.future);
    state = await AsyncValue.guard(() => _loadFor(catalog));
  }
}
