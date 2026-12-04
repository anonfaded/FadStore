import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/providers/core_providers.dart';
import '../data/catalog_cache.dart';
import '../data/catalog_repository_impl.dart';
import '../data/manifest_catalog_source.dart';
import '../domain/catalog_models.dart';
import '../domain/catalog_repository.dart';

final catalogCacheProvider = Provider<CatalogCache>((ref) {
  return CatalogCache(ref.watch(sharedPreferencesProvider));
});

final manifestCatalogSourceProvider = Provider<ManifestCatalogSource>((ref) {
  return ManifestCatalogSource(
    dio: ref.watch(dioProvider),
    url: AppConfig.manifestUrl,
  );
});

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return CatalogRepositoryImpl(
    source: ref.watch(manifestCatalogSourceProvider),
    cache: ref.watch(catalogCacheProvider),
  );
});

final catalogRefreshingProvider = NotifierProvider<CatalogRefreshing, bool>(
  CatalogRefreshing.new,
);

class CatalogRefreshing extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final catalogProvider =
    AsyncNotifierProvider<CatalogController, CatalogSnapshot>(
      CatalogController.new,
    );

class CatalogController extends AsyncNotifier<CatalogSnapshot> {
  @override
  Future<CatalogSnapshot> build() {
    return ref.watch(catalogRepositoryProvider).load();
  }

  Future<void> refresh() async {
    final repository = ref.read(catalogRepositoryProvider);
    final refreshing = ref.read(catalogRefreshingProvider.notifier);
    if (!state.hasValue) {
      state = const AsyncLoading<CatalogSnapshot>();
    }
    refreshing.set(true);
    try {
      state = await AsyncValue.guard(() => repository.load(forceRefresh: true));
    } finally {
      refreshing.set(false);
    }
  }

  Future<void> clearCacheAndRefresh() async {
    await ref.read(catalogRepositoryProvider).clearCache();
    await refresh();
  }
}
