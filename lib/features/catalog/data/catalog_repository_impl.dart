import '../domain/catalog_models.dart';
import '../domain/catalog_repository.dart';
import 'catalog_cache.dart';
import 'manifest_catalog_source.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl({
    required this.source,
    required this.cache,
    this.cacheTtl = const Duration(minutes: 15),
  });

  final ManifestCatalogSource source;
  final CatalogCache cache;
  final Duration cacheTtl;

  @override
  Future<CatalogSnapshot> load({bool forceRefresh = false}) async {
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
        throw CatalogException('The catalog response was empty.');
      }

      final snapshot = CatalogSnapshot.fromManifestJson(
        payload,
        fetchedAt: now,
      );

      await cache.write(
        CachedCatalog(payload: payload, fetchedAt: now, etag: result.etag),
      );

      return snapshot;
    } catch (error) {
      if (cached != null) {
        return _parse(cached, fetchedAt: cached.fetchedAt, isOffline: true);
      }
      if (error is CatalogException) rethrow;
      throw CatalogException('Could not load the store catalog.', cause: error);
    }
  }

  CatalogSnapshot _parse(
    CachedCatalog cached, {
    required DateTime fetchedAt,
    required bool isOffline,
  }) {
    return CatalogSnapshot.fromManifestJson(
      cached.payload,
      fetchedAt: fetchedAt,
      isOffline: isOffline,
    );
  }

  @override
  Future<void> clearCache() => cache.clear();
}
