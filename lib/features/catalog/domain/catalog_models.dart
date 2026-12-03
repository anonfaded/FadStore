import 'package:flutter/foundation.dart';

@immutable
class StoreInfo {
  const StoreInfo({
    required this.name,
    required this.maintenance,
    required this.message,
    this.websiteUrl,
  });

  final String name;
  final bool maintenance;
  final String message;
  final String? websiteUrl;

  static const empty = StoreInfo(
    name: 'FadStore',
    maintenance: false,
    message: '',
  );
}

@immutable
class CatalogSnapshot {
  const CatalogSnapshot({
    required this.store,
    required this.apps,
    required this.fetchedAt,
    this.generatedAt,
    this.isOffline = false,
  });

  final StoreInfo store;
  final List<CatalogApp> apps;
  final DateTime fetchedAt;
  final DateTime? generatedAt;

  /// True only when the network refresh failed and this snapshot came from
  /// the verified local cache.
  final bool isOffline;

  CatalogSnapshot copyWith({
    StoreInfo? store,
    List<CatalogApp>? apps,
    DateTime? fetchedAt,
    DateTime? generatedAt,
    bool? isOffline,
  }) {
    return CatalogSnapshot(
      store: store ?? this.store,
      apps: apps ?? this.apps,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      generatedAt: generatedAt ?? this.generatedAt,
      isOffline: isOffline ?? this.isOffline,
    );
  }

  CatalogApp? appById(String id) {
    final needle = id.toLowerCase();
    for (final app in apps) {
      if (app.id.toLowerCase() == needle) return app;
    }
    return null;
  }

  List<String> get categories {
    final values = <String>{};
    for (final app in apps) {
      final category = app.category.trim();
      if (category.isNotEmpty) values.add(category);
    }
    final result = values.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return result;
  }

  List<CatalogApp> search(String query, {String? category}) {
    final needle = query.trim().toLowerCase();
    return apps
        .where((app) {
          if (category != null &&
              category.isNotEmpty &&
              app.category.toLowerCase() != category.toLowerCase()) {
            return false;
          }
          if (needle.isEmpty) return app.isActive;
          final haystack =
              '${app.name} ${app.summary} ${app.description} '
                      '${app.category} ${app.packageName}'
                  .toLowerCase();
          return app.isActive && haystack.contains(needle);
        })
        .toList(growable: false);
  }

  static CatalogSnapshot fromManifestJson(
    Map<String, dynamic> json, {
    required DateTime fetchedAt,
    bool isOffline = false,
  }) {
    final storeJson = json['store'];
    final store = storeJson is Map
        ? StoreInfo(
            name: _string(storeJson['name'], 'FadStore'),
            maintenance: storeJson['maintenance'] == true,
            message: _string(storeJson['message']),
            websiteUrl: _nullableString(storeJson['website']),
          )
        : StoreInfo.empty;

    final apps = <CatalogApp>[];
    final seen = <String>{};
    for (final entry in _list(json['apps'])) {
      final app = CatalogApp.fromManifestJson(entry);
      if (app == null) continue;
      if (!seen.add(app.id)) continue;
      apps.add(app);
    }

    return CatalogSnapshot(
      store: store,
      apps: List.unmodifiable(apps),
      fetchedAt: fetchedAt,
      generatedAt: DateTime.tryParse(_string(json['generated_at'])),
      isOffline: isOffline,
    );
  }
}

@immutable
class CatalogApp {
  const CatalogApp({
    required this.id,
    required this.packageName,
    required this.name,
    required this.summary,
    required this.description,
    required this.category,
    required this.versionName,
    required this.versionCode,
    required this.platforms,
    required this.variants,
    this.minSdk = 0,
    this.sizeBytes,
    this.iconUrl,
    this.bannerUrl,
    this.screenshots = const [],
    this.features = const [],
    this.changelog = const [],
    this.permissions = const [],
    this.developer = const Developer(),
    this.signingCertSha256,
    this.publishedAt,
    this.links = const {},
    this.status = 'active',
  });

  final String id;
  final String packageName;
  final String name;
  final String summary;
  final String description;
  final String category;
  final String versionName;
  final int versionCode;
  final List<String> platforms;
  final List<AppVariant> variants;
  final int minSdk;
  final int? sizeBytes;
  final String? iconUrl;
  final String? bannerUrl;
  final List<String> screenshots;
  final List<String> features;
  final List<ChangelogEntry> changelog;
  final List<AppPermission> permissions;
  final Developer developer;
  final String? signingCertSha256;
  final DateTime? publishedAt;
  final Map<String, String> links;
  final String status;

  bool get isActive => status.toLowerCase() == 'active';
  bool get isAndroid => platforms.contains('android');
  bool get hasIos => platforms.contains('ios');
  bool get isDesktop => desktopPlatforms.isNotEmpty;

  List<String> get desktopPlatforms => platforms
      .where(
        (platform) =>
            platform == 'windows' || platform == 'linux' || platform == 'macos',
      )
      .toList(growable: false);
  String? get iosListingUrl =>
      links['ios'] ?? links['iosListing'] ?? links['appStore'];
  String get heroTag => 'app-icon-$id';

  List<AppVariant> get androidVariants => variantsForPlatform('android');

  List<AppVariant> variantsForPlatform(String platform) => variants
      .where((variant) => variant.platform == platform)
      .toList(growable: false);

  AppVariant? variantForAbis(List<String> abis) {
    final android = androidVariants;
    if (android.isEmpty) return null;

    for (final abi in abis) {
      final normalized = normalizeAbi(abi);
      for (final variant in android) {
        if (normalizeAbi(variant.abi) == normalized) return variant;
      }
    }
    for (final variant in android) {
      if (normalizeAbi(variant.abi) == 'universal') return variant;
    }
    return null;
  }

  AppVariant? get defaultAndroidVariant => defaultVariantForPlatform('android');

  AppVariant? defaultVariantForPlatform(String platform) {
    final values = variantsForPlatform(platform);
    if (values.isEmpty) return null;
    for (final variant in values) {
      if (normalizeAbi(variant.abi) == 'universal') return variant;
    }
    return values.first;
  }

  int? get resolvedSizeBytes {
    if (sizeBytes != null && sizeBytes! > 0) return sizeBytes;
    for (final variant in androidVariants) {
      if (variant.sizeBytes != null && variant.sizeBytes! > 0) {
        return variant.sizeBytes;
      }
    }
    return null;
  }

  static CatalogApp? fromManifestJson(Map<String, dynamic> json) {
    final id = _string(json['id']).trim().toLowerCase();
    final packageName = _string(json['package']).trim();
    final name = _string(json['name']).trim();
    if (id.isEmpty || packageName.isEmpty || name.isEmpty) return null;

    final versionJson = json['version'];
    final version = versionJson is Map
        ? versionJson
        : const <String, dynamic>{};
    final variants = <AppVariant>[];
    for (final entry in _list(json['variants'])) {
      final variant = AppVariant.fromJson(entry);
      if (variant != null) variants.add(variant);
    }

    final permissions = <AppPermission>[];
    for (final entry in _list(json['permissions'])) {
      permissions.add(AppPermission.fromJson(entry));
    }

    final changelog = <ChangelogEntry>[];
    for (final entry in _list(json['changelog'])) {
      changelog.add(ChangelogEntry.fromJson(entry));
    }

    final developerJson = json['developer'];
    final platforms = _stringList(json['platforms']);
    final links = _stringMap(json['links']);

    return CatalogApp(
      id: id,
      packageName: packageName,
      name: name,
      summary: _string(json['summary']),
      description: _string(json['description']),
      category: _string(json['category'], 'Apps'),
      versionName: _string(version['name'], '1.0'),
      versionCode: _int(version['code']),
      platforms: platforms.isEmpty ? const ['android'] : platforms,
      variants: List.unmodifiable(variants),
      minSdk: _int(version['minSdk'], _int(json['min_sdk'])),
      sizeBytes: _nullableInt(json['sizeBytes']),
      iconUrl: _nullableString(json['icon']),
      bannerUrl: _nullableString(json['banner']),
      screenshots: _stringList(json['screenshots']),
      features: _stringList(json['features']),
      changelog: List.unmodifiable(changelog),
      permissions: List.unmodifiable(permissions),
      developer: developerJson is Map
          ? Developer.fromJson(Map<String, dynamic>.from(developerJson))
          : const Developer(),
      signingCertSha256: _nullableString(json['signingCertSha256']),
      publishedAt: DateTime.tryParse(_string(version['publishedAt'])),
      links: links,
      status: _string(json['status'], 'active'),
    );
  }
}

@immutable
class AppVariant {
  const AppVariant({
    required this.platform,
    required this.abi,
    required this.url,
    this.sizeBytes,
    this.sha256,
    this.minSdk = 0,
    this.format,
  });

  final String platform;
  final String abi;
  final String url;
  final int? sizeBytes;
  final String? sha256;
  final int minSdk;
  final String? format;

  static AppVariant? fromJson(Map<String, dynamic> json) {
    final url = _string(json['url']).trim();
    if (url.isEmpty) return null;
    return AppVariant(
      platform: _string(json['platform'], 'android'),
      abi: _string(json['abi'], 'universal'),
      url: url,
      sizeBytes: _nullableInt(json['size']),
      sha256: _nullableString(json['sha256']),
      minSdk: _int(json['minSdk']),
      format: _nullableString(json['format']),
    );
  }
}

@immutable
class ChangelogEntry {
  const ChangelogEntry({
    required this.version,
    required this.date,
    required this.changes,
  });

  final String version;
  final String date;
  final List<String> changes;

  static ChangelogEntry fromJson(Map<String, dynamic> json) {
    return ChangelogEntry(
      version: _string(json['version'], '1.0'),
      date: _string(json['date']),
      changes: _stringList(json['changes']),
    );
  }
}

@immutable
class AppPermission {
  const AppPermission({required this.name, required this.reason});

  final String name;
  final String reason;

  static AppPermission fromJson(Map<String, dynamic> json) {
    return AppPermission(
      name: _string(json['name'], 'Permission'),
      reason: _string(json['reason'], _string(json['description'])),
    );
  }
}

@immutable
class Developer {
  const Developer({
    this.name = 'FadSec Lab',
    this.website = '',
    this.email = '',
    this.privacyPolicy = '',
  });

  final String name;
  final String website;
  final String email;
  final String privacyPolicy;

  static Developer fromJson(Map<String, dynamic> json) {
    return Developer(
      name: _string(json['name'], 'FadSec Lab'),
      website: _string(json['url'], _string(json['website'])),
      email: _string(json['email']),
      privacyPolicy: _string(json['privacyPolicy']),
    );
  }
}

String normalizeAbi(String abi) {
  switch (abi.trim().toLowerCase()) {
    case 'arm64':
    case 'arm64-v8a':
      return 'arm64-v8a';
    case 'armeabi':
    case 'armeabi-v7a':
      return 'armeabi-v7a';
    case 'x86_64':
    case 'x64':
      return 'x86_64';
    case 'x86':
    case 'i386':
      return 'x86';
    default:
      return abi.trim().toLowerCase();
  }
}

// Tolerant parsing helpers. Catalog files are hand-edited and must never crash
// the client over one missing field.
String _string(Object? value, [String fallback = '']) {
  if (value is String) return value;
  if (value == null) return fallback;
  return '$value';
}

String? _nullableString(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

int _int(Object? value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

int? _nullableInt(Object? value) {
  if (value == null) return null;
  final parsed = _int(value, -1);
  return parsed >= 0 ? parsed : null;
}

List<Map<String, dynamic>> _list(Object? value) {
  if (value is! List) return const [];
  return value
      .whereType<Map>()
      .map((entry) => Map<String, dynamic>.from(entry))
      .toList(growable: false);
}

List<String> _stringList(Object? value) {
  if (value is! List) return const [];
  return value
      .map((entry) => '$entry'.trim())
      .where((entry) => entry.isNotEmpty)
      .toList(growable: false);
}

Map<String, String> _stringMap(Object? value) {
  if (value is! Map) return const {};
  final result = <String, String>{};
  value.forEach((key, entry) {
    if (entry != null) result['$key'] = '$entry';
  });
  return result;
}
