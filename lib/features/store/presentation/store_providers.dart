import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/providers/core_providers.dart';
import '../data/store_cache.dart';
import '../data/store_repository_impl.dart';
import '../data/manifest_store_source.dart';
import '../domain/store_models.dart';
import '../domain/store_repository.dart';

final storeCacheProvider = Provider<StoreCache>((ref) {
  return StoreCache(ref.watch(sharedPreferencesProvider));
});

final manifestStoreSourceProvider = Provider<ManifestStoreSource>((ref) {
  return ManifestStoreSource(
    dio: ref.watch(dioProvider),
    url: AppConfig.manifestUrl,
  );
});

final storeRepositoryProvider = Provider<StoreRepository>((ref) {
  return StoreRepositoryImpl(
    source: ref.watch(manifestStoreSourceProvider),
    cache: ref.watch(storeCacheProvider),
  );
});

final storeRefreshingProvider = NotifierProvider<StoreRefreshing, bool>(
  StoreRefreshing.new,
);

class StoreRefreshing extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

/// Shared search text. The web header owns the field; the store filters by it.
final storeSearchProvider = NotifierProvider<StoreSearch, String>(
  StoreSearch.new,
);

class StoreSearch extends Notifier<String> {
  @override
  String build() => '';

  void update(String value) => state = value;

  void clear() => state = '';
}

final storeCategoryProvider = NotifierProvider<StoreCategory, String?>(
  StoreCategory.new,
);

class StoreCategory extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? value) => state = value;
}

final storePlatformProvider = NotifierProvider<StorePlatform, String?>(
  StorePlatform.new,
);

class StorePlatform extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? value) => state = value;
}

final storeProvider = AsyncNotifierProvider<StoreController, StoreSnapshot>(
  StoreController.new,
);

class StoreController extends AsyncNotifier<StoreSnapshot> {
  @override
  Future<StoreSnapshot> build() {
    return ref.watch(storeRepositoryProvider).load();
  }

  Future<void> refresh() async {
    final repository = ref.read(storeRepositoryProvider);
    final refreshing = ref.read(storeRefreshingProvider.notifier);
    if (!state.hasValue) {
      state = const AsyncLoading<StoreSnapshot>();
    }
    refreshing.set(true);
    try {
      state = await AsyncValue.guard(() => repository.load(forceRefresh: true));
    } finally {
      refreshing.set(false);
    }
  }

  Future<void> clearCacheAndRefresh() async {
    await ref.read(storeRepositoryProvider).clearCache();
    await refresh();
  }
}
