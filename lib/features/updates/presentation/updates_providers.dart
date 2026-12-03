import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/version.dart';
import '../../catalog/domain/catalog_models.dart';
import '../../catalog/presentation/catalog_providers.dart';
import '../../install/presentation/installed_providers.dart';

final updatesProvider = Provider<List<CatalogApp>>((ref) {
  final catalog = ref.watch(catalogProvider).value;
  final installed = ref.watch(installedAppsProvider).value;
  if (catalog == null || installed == null) return const [];

  final updates = <CatalogApp>[];
  for (final app in catalog.apps) {
    if (!app.isAndroid) continue;
    final local = installed[app.packageName];
    if (local == null) continue;
    if (isUpdateAvailable(app: app, installed: local)) updates.add(app);
  }
  updates.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  return List.unmodifiable(updates);
});

final updatesCountProvider = Provider<int>((ref) {
  return ref.watch(updatesProvider).length;
});
