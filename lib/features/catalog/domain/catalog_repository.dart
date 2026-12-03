import 'catalog_models.dart';

class CatalogException implements Exception {
  CatalogException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => 'CatalogException: $message';
}

/// Contract for loading the store catalog. The only implementation today is
/// the manifest source; keeping the boundary explicit makes the domain
/// independent from Dio and SharedPreferences.
abstract class CatalogRepository {
  Future<CatalogSnapshot> load({bool forceRefresh = false});

  Future<void> clearCache();
}
