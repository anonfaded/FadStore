import 'store_models.dart';

class StoreException implements Exception {
  StoreException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => 'StoreException: $message';
}

/// Contract for loading the store store. The only implementation today is
/// the manifest source; keeping the boundary explicit makes the domain
/// independent from Dio and SharedPreferences.
abstract class StoreRepository {
  Future<StoreSnapshot> load({bool forceRefresh = false});

  Future<void> clearCache();
}
