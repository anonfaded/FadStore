import 'package:fadstore/core/platform/package_models.dart';
import 'package:fadstore/core/utils/version.dart';
import 'package:fadstore/features/catalog/domain/catalog_models.dart';
import 'package:flutter_test/flutter_test.dart';

CatalogApp appWith({required String versionName, int versionCode = 0}) {
  return CatalogApp(
    id: 'sample',
    packageName: 'com.fadseclab.sample',
    name: 'Sample',
    summary: '',
    description: '',
    category: 'Utilities',
    versionName: versionName,
    versionCode: versionCode,
    platforms: const ['android'],
    variants: const [],
  );
}

InstalledPackage installedWith({
  required String versionName,
  int versionCode = 0,
}) {
  return InstalledPackage(
    packageName: 'com.fadseclab.sample',
    versionCode: versionCode,
    versionName: versionName,
    label: 'Sample',
  );
}

void main() {
  test('version codes win when both sides provide one', () {
    final app = appWith(versionName: '2.0.0', versionCode: 20);
    final installed = installedWith(versionName: '1.9.0', versionCode: 19);
    expect(isUpdateAvailable(app: app, installed: installed), isTrue);

    final current = installedWith(versionName: '2.0.0', versionCode: 20);
    expect(isUpdateAvailable(app: app, installed: current), isFalse);
  });

  test('semver is used when there is no version code', () {
    final app = appWith(versionName: '3.0.1');
    final installed = installedWith(versionName: '3.0.0');
    expect(isUpdateAvailable(app: app, installed: installed), isTrue);
    expect(
      isUpdateAvailable(
        app: app,
        installed: installedWith(versionName: '3.0.1'),
      ),
      isFalse,
    );
  });

  test('a prerelease sorts below the final release', () {
    final app = appWith(versionName: '3.0.1');
    final installed = installedWith(versionName: '3.0.1-beta');
    expect(isUpdateAvailable(app: app, installed: installed), isTrue);
  });

  test('unknown version names fall back to equality', () {
    final app = appWith(versionName: 'build-a');
    final installed = installedWith(versionName: 'build-b');
    expect(isUpdateAvailable(app: app, installed: installed), isTrue);
  });
}
