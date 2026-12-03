import 'package:fadstore/features/catalog/domain/catalog_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses platforms, variants and iOS listing links', () {
    final snapshot = CatalogSnapshot.fromManifestJson({
      'schema': 1,
      'generated_at': '2026-12-03T12:00:00Z',
      'store': {
        'name': 'FadStore',
        'maintenance': false,
        'message': '',
        'website': 'https://apps.fadseclab.com',
      },
      'apps': [
        {
          'id': 'sample',
          'package': 'com.fadseclab.sample',
          'name': 'Sample',
          'summary': 'Sample summary',
          'description': 'Sample description',
          'category': 'Utilities',
          'platforms': ['android', 'ios', 'windows'],
          'icon': 'https://example.com/icon.png',
          'banner': 'https://example.com/banner.png',
          'screenshots': ['https://example.com/1.png'],
          'version': {
            'name': '2.1.0',
            'code': 21,
            'minSdk': 26,
            'publishedAt': '2026-12-01T10:00:00Z',
          },
          'links': {
            'ios': 'https://apps.apple.com/example',
            'privacy': 'https://fadseclab.com/privacy',
          },
          'variants': [
            {
              'platform': 'android',
              'abi': 'arm64-v8a',
              'url': 'https://example.com/app-arm64.apk',
              'size': 100,
              'format': 'apk',
              'minSdk': 26,
            },
            {
              'platform': 'android',
              'abi': 'universal',
              'url': 'https://example.com/app-universal.apk',
              'size': 200,
              'format': 'apk',
              'minSdk': 26,
            },
            {
              'platform': 'windows',
              'abi': 'x86_64',
              'url': 'https://example.com/app-setup.exe',
              'size': 300,
              'format': 'exe',
            },
          ],
        },
      ],
    }, fetchedAt: DateTime.utc(2026, 12, 3));

    final app = snapshot.appById('sample');
    expect(app, isNotNull);
    expect(snapshot.store.name, 'FadStore');
    expect(app!.platforms, ['android', 'ios', 'windows']);
    expect(app.hasIos, isTrue);
    expect(app.isDesktop, isTrue);
    expect(app.desktopPlatforms, ['windows']);
    expect(app.iosListingUrl, 'https://apps.apple.com/example');
    expect(app.androidVariants, hasLength(2));
    expect(app.variantForAbis(['arm64-v8a'])!.abi, 'arm64-v8a');
    expect(app.defaultVariantForPlatform('windows')!.format, 'exe');
    expect(app.resolvedSizeBytes, 100);
    expect(app.versionCode, 21);
    expect(app.versionName, '2.1.0');
  });

  test('skips entries without an id, package or name', () {
    final snapshot = CatalogSnapshot.fromManifestJson({
      'apps': [
        {'id': 'empty'},
        {'package': 'com.example', 'name': 'No id'},
        {'id': 'valid', 'package': 'com.example.valid', 'name': 'Valid'},
      ],
    }, fetchedAt: DateTime.utc(2026));
    expect(snapshot.apps, hasLength(1));
    expect(snapshot.apps.single.id, 'valid');
    expect(snapshot.store.maintenance, isFalse);
  });
}
