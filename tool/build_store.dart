// Generates the store manifest from store/apps/*/app.json and GitHub
// Releases. Run from the repository root:
//
//   dart run tool/build_store.dart --base-url https://apps.fadseclab.com
//
// CI passes GITHUB_TOKEN so release lookups use the authenticated rate limit.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

const _defaultBaseUrl = 'https://apps.fadseclab.com';
const _defaultOut = 'build/store';
const _defaultApiBase = 'https://api.github.com';
const _releaseCacheTtl = Duration(minutes: 10);

Future<void> main(List<String> args) async {
  final options = _Options.parse(args);
  final root = Directory.current.absolute;
  final storeRoot = Directory('${root.path}/store');
  final appsRoot = Directory('${storeRoot.path}/apps');
  final outRoot = Directory(
    options.out.startsWith('/') ? options.out : '${root.path}/${options.out}',
  );

  if (!storeRoot.existsSync()) {
    _fail('Missing store/ directory. Run from the repository root.');
  }

  final storeConfig = _jsonMap(
    await _readJson(File('${storeRoot.path}/store.json')),
  );

  final appFiles =
      appsRoot
          .listSync()
          .whereType<Directory>()
          .map((dir) => File('${dir.path}/app.json'))
          .where((file) => file.existsSync())
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  if (appFiles.isEmpty) _fail('No store/apps/*/app.json files found.');

  final releaseCache = Directory('${root.path}/.cache/store-releases');

  final ids = <String>{};
  final packages = <String>{};
  final manifestApps = <Map<String, dynamic>>[];

  for (final appFile in appFiles) {
    final appDir = appFile.parent;
    final app = _jsonMap(await _readJson(appFile));
    final id = _requiredString(app, 'id').toLowerCase();
    final package = _requiredString(app, 'package');
    final name = _requiredString(app, 'name');
    final repo = _requiredString(app, 'repo');

    if (!RegExp(r'^[a-z0-9][a-z0-9._-]*$').hasMatch(id)) {
      _fail('$id: id must be lowercase alphanumeric with . _ -');
    }
    if (!RegExp(r'^[a-zA-Z][a-zA-Z0-9_]*(\.[a-zA-Z][a-zA-Z0-9_]*)+$')
        .hasMatch(package)) {
      _fail('$id: invalid package name "$package"');
    }
    if (!ids.add(id)) _fail('Duplicate app id: $id');
    if (!packages.add(package)) _fail('Duplicate package name: $package');

    final release = _jsonMap(app['release']);
    final tag = _string(release['tag'], 'latest');
    final releaseJson = await _fetchRelease(
      repo: repo,
      tag: tag,
      token: options.token,
      apiBase: options.apiBase,
      cache: releaseCache,
      refresh: options.refresh,
      offline: options.offline,
    );
    final releaseTag = _string(releaseJson['tag_name']);
    final publishedAt = _string(releaseJson['published_at']);
    final versionName = _string(app['version_name']).isEmpty
        ? _stripVersionPrefix(releaseTag)
        : _string(app['version_name']);
    final versionCode = _int(app['version_code']);

    final variants = await _resolveVariants(
      id: id,
      release: releaseJson,
      configured: _listMaps(release['assets']),
    );
    if (variants.isEmpty) {
      _fail('$id: no release assets matched. Check release.assets patterns.');
    }

    final icon = await _copyAsset(
      appDir: appDir,
      relative: _optionalString(app['assets'], 'icon'),
      outRoot: outRoot,
      appId: id,
      baseUrl: options.baseUrl,
      isRequired: true,
      label: 'icon',
    );
    final banner = await _copyAsset(
      appDir: appDir,
      relative: _optionalString(app['assets'], 'banner'),
      outRoot: outRoot,
      appId: id,
      baseUrl: options.baseUrl,
      label: 'banner',
    );

    final screenshots = <String>[];
    final screenshotPaths = _stringList(_jsonMap(app['assets'])['screenshots']);
    if (screenshotPaths.length > 16) {
      _fail('$id: at most 16 screenshots are allowed.');
    }
    for (final path in screenshotPaths) {
      final url = await _copyAsset(
        appDir: appDir,
        relative: path,
        outRoot: outRoot,
        appId: id,
        baseUrl: options.baseUrl,
        label: 'screenshot',
      );
      if (url != null) screenshots.add(url);
    }

    final minSdk = _int(app['min_sdk']) > 0
        ? _int(app['min_sdk'])
        : variants
              .map((variant) => variant.minSdk)
              .where((value) => value > 0)
              .fold<int>(0, (a, b) => a == 0 || b < a ? b : a);

    manifestApps.add({
      'id': id,
      'package': package,
      'name': name,
      'summary': _string(app['summary']),
      'description': _string(app['description']),
      'category': _string(app['category'], 'Apps'),
      'platforms': _platforms(app, variants),
      'icon': icon,
      // ignore: use_null_aware_elements
      if (banner != null) 'banner': banner,
      'screenshots': screenshots,
      'version': {
        'name': versionName,
        'code': versionCode,
        'minSdk': minSdk,
        'publishedAt': publishedAt,
      },
      if (_optionalString(app, 'signingCertSha256') != null)
        'signingCertSha256': _normalizeSha256(
          _requiredString(app, 'signingCertSha256'),
          label: '$id signingCertSha256',
        ),
      'variants': variants.map((variant) => variant.toJson()).toList(),
      'changelog': _changelog(app, versionName, publishedAt, releaseJson),
      'features': _stringList(app['features']),
      'permissions': _listMaps(app['permissions']),
      'developer': _jsonMap(app['developer']),
      'links': _jsonMap(app['links']),
      'status': _string(app['status'], 'active'),
    });

    stdout.writeln(
      '  $id: ${variants.length} variant(s), ${screenshots.length} screenshot(s), $versionName',
    );
  }

  final manifest = {
    'schema': 1,
    'generated_at': DateTime.now().toUtc().toIso8601String(),
    'store': {
      'name': _string(storeConfig['name'], 'FadStore'),
      'website': _string(storeConfig['website'], options.baseUrl),
      'maintenance': storeConfig['maintenance'] == true,
      'message': _string(storeConfig['message']),
    },
    'apps': manifestApps,
  };

  final encoded = const JsonEncoder.withIndent('  ').convert(manifest);
  if (utf8.encode(encoded).length > 1 << 20) {
    _fail('Generated manifest exceeds 1 MiB.');
  }

  final v1 = Directory('${outRoot.path}/v1')..createSync(recursive: true);
  final output = File('${v1.path}/index.json');
  await output.writeAsString(encoded);

  stdout.writeln(
    'Built ${manifestApps.length} app(s) -> ${output.path} '
    '(${(utf8.encode(encoded).length / 1024).toStringAsFixed(1)} KiB)',
  );
}

class _ResolvedVariant {
  const _ResolvedVariant({
    required this.platform,
    required this.abi,
    required this.format,
    required this.url,
    required this.size,
    required this.sha256,
    required this.minSdk,
  });

  final String platform;
  final String abi;
  final String format;
  final String url;
  final int size;
  final String sha256;
  final int minSdk;

  Map<String, dynamic> toJson() => {
    'platform': platform,
    'abi': abi,
    if (format.isNotEmpty) 'format': format,
    'url': url,
    'size': size,
    'sha256': sha256,
    if (minSdk > 0) 'minSdk': minSdk,
  };
}

Future<List<_ResolvedVariant>> _resolveVariants({
  required String id,
  required Map<String, dynamic> release,
  required List<Map<String, dynamic>> configured,
}) async {
  final assets = _listMaps(release['assets']);
  final variants = <_ResolvedVariant>[];

  for (final option in configured) {
    final platform = _string(option['platform'], 'android');
    final pattern = _requiredString(option, 'pattern');
    final abi = _string(option['abi'], 'universal');
    final format = _string(
      option['format'],
      platform == 'android' ? 'apk' : '',
    );
    final minSdk = _int(option['minSdk']);

    Map<String, dynamic>? match;
    for (final asset in assets) {
      final name = _string(asset['name']);
      if (_globMatch(pattern, name)) {
        match = asset;
        break;
      }
    }
    if (match == null) {
      _fail('$id: no asset matches "$pattern" in the latest release.');
    }

    final url = _string(match['browser_download_url']);
    final digest = _string(match['digest']);
    if (url.isEmpty) _fail('$id: matched asset has no download URL.');
    if (!url.startsWith('https://')) {
      _fail('$id: asset URL must be HTTPS.');
    }
    if (digest.isEmpty) {
      _fail(
        '$id: asset "${match['name']}" has no sha256 digest. '
        'Re-publish the release with digests or add an explicit checksum.',
      );
    }

    variants.add(
      _ResolvedVariant(
        platform: platform,
        abi: abi,
        format: format,
        url: url,
        size: _int(match['size']),
        sha256: _normalizeSha256(digest, label: '$id asset digest'),
        minSdk: minSdk,
      ),
    );
  }

  return variants;
}

Future<Map<String, dynamic>> _fetchRelease({
  required String repo,
  required String tag,
  required String apiBase,
  required Directory cache,
  required bool refresh,
  required bool offline,
  String? token,
}) async {
  final cacheKey = '${repo}_$tag'.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
  final cacheFile = File('${cache.path}/$cacheKey.json');

  Map<String, dynamic>? stale;
  DateTime? fetchedAt;
  if (cacheFile.existsSync()) {
    try {
      final cached = _jsonMap(jsonDecode(await cacheFile.readAsString()));
      fetchedAt = DateTime.tryParse(_string(cached['fetchedAt']));
      final data = cached['data'];
      if (data is Map) stale = Map<String, dynamic>.from(data);
    } catch (_) {
      // Corrupt cache is ignored and replaced.
    }
  }

  if (!refresh &&
      !offline &&
      stale != null &&
      fetchedAt != null &&
      DateTime.now().difference(fetchedAt) < _releaseCacheTtl) {
    return stale;
  }

  if (offline) {
    if (stale != null) return stale;
    throw StateError('Offline mode: no cached release data for $repo ($tag).');
  }

  final root = apiBase.endsWith('/')
      ? apiBase.substring(0, apiBase.length - 1)
      : apiBase;
  final uri = Uri.parse(
    tag == 'latest'
        ? '$root/repos/$repo/releases/latest'
        : '$root/repos/$repo/releases/tags/${Uri.encodeComponent(tag)}',
  );

  final client = HttpClient();
  try {
    final request = await client.getUrl(uri);
    request.headers.set(
      HttpHeaders.acceptHeader,
      'application/vnd.github+json',
    );
    request.headers.set(HttpHeaders.userAgentHeader, 'FadStore builder');
    if (token != null && token.isNotEmpty) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
    final response = await request.close();
    final body = await utf8.decoder.bind(response).join();
    if (response.statusCode != 200) {
      final remaining = response.headers.value('x-ratelimit-remaining');
      throw StateError(
        'GitHub API ${response.statusCode} for $repo ($tag). '
        'remaining=$remaining body=${body.length > 300 ? body.substring(0, 300) : body}',
      );
    }
    final decoded = jsonDecode(body);
    if (decoded is! Map) {
      throw StateError('GitHub returned a non-object for $repo.');
    }
    final data = Map<String, dynamic>.from(decoded);
    cache.createSync(recursive: true);
    await cacheFile.writeAsString(
      jsonEncode({
        'fetchedAt': DateTime.now().toUtc().toIso8601String(),
        'data': data,
      }),
    );
    return data;
  } catch (error) {
    if (stale != null) {
      stderr.writeln(
        'warning: using cached release for $repo ($tag) after: '
        '${error.toString().split('\n').first}',
      );
      return stale;
    }
    rethrow;
  } finally {
    client.close(force: true);
  }
}

Future<String?> _copyAsset({
  required Directory appDir,
  required String? relative,
  required Directory outRoot,
  required String appId,
  required String baseUrl,
  required String label,
  bool isRequired = false,
}) async {
  if (relative == null || relative.trim().isEmpty) {
    if (isRequired) _fail('$appId: $label is required.');
    return null;
  }
  final clean = relative.trim();
  if (clean.startsWith('/') || clean.contains('..')) {
    _fail('$appId: invalid $label path "$clean".');
  }

  final source = File('${appDir.path}/$clean');
  if (!source.existsSync()) {
    _fail('$appId: missing $label file ${source.path}');
  }

  final bytes = await source.readAsBytes();
  final hash = sha256.convert(bytes).toString().substring(0, 8);
  final name = clean.split('/').last;
  final dot = name.lastIndexOf('.');
  final stem = dot > 0 ? name.substring(0, dot) : name;
  final extension = dot > 0 ? name.substring(dot) : '';
  final outputName = '$stem-$hash$extension';
  final parent = clean.contains('/')
      ? clean.substring(0, clean.lastIndexOf('/'))
      : '';
  final directory = Directory(
    '${outRoot.path}/v1/assets/$appId${parent.isEmpty ? '' : '/$parent'}',
  )..createSync(recursive: true);
  await File('${directory.path}/$outputName').writeAsBytes(bytes);

  final relativeUrl =
      'v1/assets/$appId${parent.isEmpty ? '' : '/$parent'}/$outputName';
  return '$baseUrl/$relativeUrl';
}

List<Map<String, dynamic>> _changelog(
  Map<String, dynamic> app,
  String version,
  String publishedAt,
  Map<String, dynamic> release,
) {
  final configured = _listMaps(app['changelog']);
  if (configured.isNotEmpty) return configured;

  final changes = _releaseNotes(_string(release['body']));
  if (changes.isEmpty) return const [];

  return [
    {
      'version': version,
      'date': publishedAt.length >= 10
          ? publishedAt.substring(0, 10)
          : publishedAt,
      'changes': changes,
    },
  ];
}

List<String> _releaseNotes(String body) {
  var text = body;
  text = text.replaceAll(RegExp(r'<!--[\s\S]*?-->', multiLine: true), '');
  text = text.replaceAll(RegExp(r'!\[[^\]]*\]\([^)]*\)'), '');
  text = text.replaceAllMapped(
    RegExp(r'\[([^\]]+)\]\([^)]*\)'),
    (match) => match.group(1) ?? '',
  );
  text = text.replaceAll(RegExp(r'<[^>]+>'), '');
  text = text.replaceAll(RegExp(r'https?://\S+'), '');
  text = text.replaceAll(RegExp(r'[*_`~]'), '');

  final changes = <String>[];
  for (final rawLine in text.split('\n')) {
    var line = rawLine.trim();
    line = line.replaceFirst(RegExp(r'^[#>*\-\s]+'), '').trim();
    line = line.replaceFirst(RegExp(r'^\[[ xX]\]\s*'), '').trim();
    if (line.isEmpty) continue;
    if (RegExp(r'^[\-=|]+$').hasMatch(line)) continue;
    if (line.startsWith('|')) continue;
    final lower = line.toLowerCase();
    if (lower.contains('apk files')) continue;
    if (lower.contains('supporting development')) continue;
    if (lower.contains('patreon') || lower.contains('discord')) continue;
    changes.add(line);
    if (changes.length == 8) break;
  }
  return changes;
}

List<String> _platforms(
  Map<String, dynamic> app,
  List<_ResolvedVariant> variants,
) {
  final configured = _stringList(app['platforms']);
  if (configured.isNotEmpty) return configured;
  return variants.map((variant) => variant.platform).toSet().toList()..sort();
}

String _normalizeSha256(String value, {required String label}) {
  final normalized = value
      .trim()
      .replaceFirst(RegExp(r'^sha256:', caseSensitive: false), '')
      .replaceAll(':', '')
      .toLowerCase();
  if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(normalized)) {
    _fail('$label must be a 64-character SHA-256 hex digest.');
  }
  return normalized;
}

String _stripVersionPrefix(String tag) {
  final trimmed = tag.trim();
  if (trimmed.startsWith('v') || trimmed.startsWith('V')) {
    return trimmed.substring(1);
  }
  return trimmed;
}

bool _globMatch(String pattern, String value) {
  final escaped = RegExp.escape(pattern)
      .replaceAll(r'\*', '.*')
      .replaceAll(r'\?', '.');
  return RegExp('^$escaped\$').hasMatch(value);
}

Future<dynamic> _readJson(File file) async {
  if (!file.existsSync()) _fail('Missing file: ${file.path}');
  try {
    return jsonDecode(await file.readAsString());
  } on FormatException catch (error) {
    _fail('Invalid JSON in ${file.path}: ${error.message}');
  }
}

String _requiredString(Map<String, dynamic> map, String key) {
  final value = _string(map[key]);
  if (value.trim().isEmpty) {
    _fail('Missing required field "$key".');
  }
  return value.trim();
}

String _string(Object? value, [String fallback = '']) {
  if (value is String) return value;
  if (value == null) return fallback;
  return '$value';
}

String? _optionalString(Object? value, String key) {
  if (value is Map) {
    final nested = value[key];
    final text = _string(nested).trim();
    return text.isEmpty ? null : text;
  }
  return null;
}

int _int(Object? value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

Map<String, dynamic> _jsonMap(Object? value) {
  if (value is Map) return Map<String, dynamic>.from(value);
  return <String, dynamic>{};
}

List<Map<String, dynamic>> _listMaps(Object? value) {
  if (value is! List) return const [];
  return value
      .whereType<Map>()
      .map((entry) => Map<String, dynamic>.from(entry))
      .toList(growable: false);
}

List<String> _stringList(Object? value) {
  if (value is! List) return const [];
  return value
      .map((entry) => _string(entry).trim())
      .where((entry) => entry.isNotEmpty)
      .toList(growable: false);
}

class _Options {
  const _Options({
    required this.out,
    required this.baseUrl,
    required this.apiBase,
    required this.token,
    required this.refresh,
    required this.offline,
  });

  final String out;
  final String baseUrl;
  final String apiBase;
  final String? token;
  final bool refresh;
  final bool offline;

  static _Options parse(List<String> args) {
    var out = _defaultOut;
    var baseUrl = _defaultBaseUrl;
    var apiBase = Platform.environment['GITHUB_API_BASE'] ?? _defaultApiBase;
    var refresh = false;
    var offline = false;
    String? token = Platform.environment['GITHUB_TOKEN'];

    for (var i = 0; i < args.length; i++) {
      final arg = args[i];
      String? takeValue() {
        if (arg.contains('=')) return arg.split('=').skip(1).join('=');
        if (i + 1 < args.length) return args[++i];
        return null;
      }

      if (arg.startsWith('--out')) {
        out = takeValue() ?? out;
      } else if (arg.startsWith('--base-url')) {
        baseUrl = takeValue() ?? baseUrl;
      } else if (arg.startsWith('--api-base')) {
        apiBase = takeValue() ?? apiBase;
      } else if (arg.startsWith('--token')) {
        token = takeValue() ?? token;
      } else if (arg == '--refresh') {
        refresh = true;
      } else if (arg == '--offline') {
        offline = true;
      } else if (arg == '--help' || arg == '-h') {
        stdout.writeln(
          'Usage: dart run tool/build_store.dart '
          '[--out build/store] [--base-url https://apps.fadseclab.com] '
          '[--api-base https://api.github.com] [--token TOKEN] [--refresh] '
          '[--offline]',
        );
        exit(0);
      } else {
        _fail('Unknown argument: $arg');
      }
    }

    if (baseUrl.endsWith('/')) {
      baseUrl = baseUrl.substring(0, baseUrl.length - 1);
    }
    return _Options(
      out: out,
      baseUrl: baseUrl,
      apiBase: apiBase,
      token: token,
      refresh: refresh,
      offline: offline,
    );
  }
}

Never _fail(String message) {
  stderr.writeln('build_store: $message');
  exit(1);
}
