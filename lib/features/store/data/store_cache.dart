import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class CachedStore {
  const CachedStore({
    required this.payload,
    required this.fetchedAt,
    this.etag,
  });

  final Map<String, dynamic> payload;
  final DateTime fetchedAt;
  final String? etag;

  CachedStore withFetchedAt(DateTime value) {
    return CachedStore(payload: payload, fetchedAt: value, etag: etag);
  }
}

class StoreCache {
  StoreCache(this._preferences);

  final SharedPreferences _preferences;

  static const String _key = 'store.manifest.v1';

  CachedStore? read() {
    final raw = _preferences.getString(_key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final payload = decoded['payload'];
      if (payload is! Map) return null;
      final fetchedAt = DateTime.tryParse('${decoded['fetchedAt']}');
      if (fetchedAt == null) return null;
      return CachedStore(
        payload: Map<String, dynamic>.from(payload),
        fetchedAt: fetchedAt,
        etag: decoded['etag'] is String ? decoded['etag'] as String : null,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> write(CachedStore value) async {
    final payload = jsonEncode({
      'etag': value.etag,
      'fetchedAt': value.fetchedAt.toUtc().toIso8601String(),
      'payload': value.payload,
    });
    await _preferences.setString(_key, payload);
  }

  Future<void> touch(DateTime fetchedAt) async {
    final current = read();
    if (current == null) return;
    await write(current.withFetchedAt(fetchedAt));
  }

  Future<void> clear() async {
    await _preferences.remove(_key);
  }
}
