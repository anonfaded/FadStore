import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/platform/package_models.dart';
import '../../../core/platform/platform_providers.dart';
import '../../store/domain/store_models.dart';
import '../../store/presentation/store_providers.dart';

final installedAppsProvider =
    AsyncNotifierProvider<
      InstalledAppsController,
      Map<String, InstalledPackage>
    >(InstalledAppsController.new);

class InstalledAppsController
    extends AsyncNotifier<Map<String, InstalledPackage>> {
  @override
  Future<Map<String, InstalledPackage>> build() async {
    final store = await ref.watch(storeProvider.future);
    return _loadFor(store);
  }

  Future<Map<String, InstalledPackage>> _loadFor(StoreSnapshot store) async {
    final bridge = ref.read(packageBridgeProvider);
    if (!bridge.isAndroid) return const {};

    final packages = store.apps
        .where((app) => app.isAndroid && app.packageName.isNotEmpty)
        .map((app) => app.packageName)
        .toSet()
        .toList(growable: false);
    if (packages.isEmpty) return const {};

    return bridge.installedVersions(packages);
  }

  Future<void> refresh() async {
    final store = await ref.read(storeProvider.future);
    state = await AsyncValue.guard(() => _loadFor(store));
  }
}
