import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/version.dart';
import '../../store/domain/store_models.dart';
import '../../store/presentation/store_providers.dart';
import '../../install/presentation/installed_providers.dart';

final updatesProvider = Provider<List<StoreApp>>((ref) {
  final store = ref.watch(storeProvider).value;
  final installed = ref.watch(installedAppsProvider).value;
  if (store == null || installed == null) return const [];

  final updates = <StoreApp>[];
  for (final app in store.apps) {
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
