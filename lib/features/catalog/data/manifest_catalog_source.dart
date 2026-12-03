import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/config/app_config.dart';
import '../domain/catalog_repository.dart';

class ManifestFetchResult {
  const ManifestFetchResult({
    this.payload,
    this.etag,
    this.notModified = false,
  });

  final Map<String, dynamic>? payload;
  final String? etag;
  final bool notModified;
}

class ManifestCatalogSource {
  ManifestCatalogSource({required this.dio, required this.url});

  final Dio dio;
  final String url;

  static const int maxManifestBytes = 1 << 20; // 1 MiB

  Future<ManifestFetchResult> fetch({String? etag}) async {
    _validateUrl(url);

    final response = await dio.get<dynamic>(
      url,
      options: Options(
        responseType: ResponseType.json,
        headers: {
          'Accept': 'application/json',
          'User-Agent': AppConfig.userAgent,
          if (etag != null && etag.isNotEmpty) 'If-None-Match': etag,
        },
        validateStatus: (status) => status == 200 || status == 304,
      ),
    );

    if (response.statusCode == 304) {
      return ManifestFetchResult(
        etag: response.headers.value('etag') ?? etag,
        notModified: true,
      );
    }

    final data = response.data;
    final Map<String, dynamic> payload;
    if (data is Map) {
      payload = Map<String, dynamic>.from(data);
    } else if (data is String) {
      final decoded = jsonDecode(data);
      if (decoded is! Map) {
        throw CatalogException('The catalog is not a JSON object.');
      }
      payload = Map<String, dynamic>.from(decoded);
    } else {
      throw CatalogException('The catalog response was empty.');
    }

    if (payload['apps'] is! List) {
      throw CatalogException('The catalog is missing its apps list.');
    }

    final encodedSize = utf8.encode(jsonEncode(payload)).length;
    if (encodedSize > maxManifestBytes) {
      throw CatalogException('The catalog exceeds the 1 MiB limit.');
    }

    return ManifestFetchResult(
      payload: payload,
      etag: response.headers.value('etag'),
    );
  }

  void _validateUrl(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasScheme) {
      throw CatalogException('Invalid catalog URL.');
    }
    if (uri.scheme == 'https') return;
    final isLocal =
        uri.host == 'localhost' ||
        uri.host == '127.0.0.1' ||
        uri.host.startsWith('192.168.') ||
        uri.host.startsWith('10.') ||
        uri.host.startsWith('172.16.');
    if (isLocal) return;
    throw CatalogException('The catalog must be served over HTTPS.');
  }
}
