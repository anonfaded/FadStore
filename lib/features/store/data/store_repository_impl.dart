import '../domain/store_models.dart';
import '../domain/store_repository.dart';
import 'store_cache.dart';
import 'manifest_store_source.dart';

class StoreRepositoryImpl implements StoreRepository {
  StoreRepositoryImpl({
    required this.source,
    required this.cache,
    this.cacheTtl = const Duration(minutes: 15),
  });

  final ManifestStoreSource source;
  final StoreCache cache;
  final Duration cacheTtl;

  @override
  Future<StoreSnapshot> load({bool forceRefresh = false}) async {
    final cached = cache.read();
    final now = DateTime.now();

    if (!forceRefresh &&
        cached != null &&
        now.difference(cached.fetchedAt) < cacheTtl) {
      return _parse(cached, fetchedAt: cached.fetchedAt, isOffline: false);
    }

    try {
      final result = await source.fetch(etag: cached?.etag);

      if (result.notModified && cached != null) {
        await cache.touch(now);
        return _parse(cached, fetchedAt: now, isOffline: false);
      }

      final payload = result.payload;
      if (payload == null) {
        throw StoreException('The store response was empty.');
      }

      final snapshot = StoreSnapshot.fromManifestJson(payload, fetchedAt: now);

      await cache.write(
        CachedStore(payload: payload, fetchedAt: now, etag: result.etag),
      );

      return snapshot;
    } catch (error) {
      if (cached != null) {
        return _parse(cached, fetchedAt: cached.fetchedAt, isOffline: true);
      }
      if (error is StoreException) rethrow;
      throw StoreException('Could not load the store.', cause: error);
    }
  }

  StoreSnapshot _parse(
    CachedStore cached, {
    required DateTime fetchedAt,
    required bool isOffline,
  }) {
    return StoreSnapshot.fromManifestJson(
      cached.payload,
      fetchedAt: fetchedAt,
      isOffline: isOffline,
    );
  }

  @override
  Future<void> clearCache() => cache.clear();
}
