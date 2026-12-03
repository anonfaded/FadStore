import 'package:fadstore/app/theme.dart';
import 'package:fadstore/core/platform/package_bridge.dart';
import 'package:fadstore/core/platform/package_models.dart';
import 'package:fadstore/core/platform/platform_providers.dart';
import 'package:fadstore/features/catalog/domain/catalog_models.dart';
import 'package:fadstore/features/catalog/presentation/catalog_providers.dart';
import 'package:fadstore/features/catalog/presentation/home_screen.dart';
import 'package:fadstore/features/catalog/presentation/widgets/app_card.dart';
import 'package:fadstore/features/install/presentation/installed_providers.dart';
import 'package:fadstore/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeBridge extends PackageBridge {
  _FakeBridge({required this.android});

  final bool android;

  @override
  bool get isAndroid => android;

  @override
  Future<List<String>> deviceAbis() async => const ['arm64-v8a'];

  @override
  Future<Map<String, InstalledPackage>> installedVersions(
    Iterable<String> packages,
  ) async {
    return const {};
  }
}

class _EmptyInstalled extends InstalledAppsController {
  @override
  Future<Map<String, InstalledPackage>> build() async => const {};
}

class _FakeCatalog extends CatalogController {
  _FakeCatalog(this.snapshot);

  final CatalogSnapshot snapshot;

  @override
  Future<CatalogSnapshot> build() async => snapshot;
}

CatalogApp _sampleApp() {
  return const CatalogApp(
    id: 'sample',
    packageName: 'com.fadseclab.sample',
    name: 'Sample App',
    summary: 'Sample summary',
    description: 'Sample description',
    category: 'Utilities',
    versionName: '1.0.0',
    versionCode: 10,
    platforms: ['android'],
    variants: [
      AppVariant(
        platform: 'android',
        abi: 'universal',
        url: 'https://example.com/sample.apk',
        sizeBytes: 1024,
        format: 'apk',
      ),
    ],
  );
}

CatalogSnapshot _snapshot() {
  return CatalogSnapshot(
    store: const StoreInfo(name: 'FadStore', maintenance: false, message: ''),
    apps: [_sampleApp()],
    fetchedAt: DateTime.utc(2026, 12, 3),
  );
}

Widget _wrap(Widget child, {required _FakeBridge bridge}) {
  return ProviderScope(
    overrides: [
      packageBridgeProvider.overrideWithValue(bridge),
      installedAppsProvider.overrideWith(_EmptyInstalled.new),
    ],
    child: MaterialApp(
      theme: AppTheme.dark,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

void main() {
  testWidgets('app card renders and responds to taps', (tester) async {
    tester.view.physicalSize = const Size(900, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    var tapped = false;
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Center(
            child: SizedBox(
              width: 520,
              child: AppCard(app: _sampleApp(), onTap: () => tapped = true),
            ),
          ),
        ),
        bridge: _FakeBridge(android: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sample App'), findsOneWidget);
    expect(find.text('View'), findsOneWidget);

    await tester.tap(find.text('Sample App'));
    await tester.pump();
    expect(tapped, isTrue);

    await tester.tap(find.text('View'));
    await tester.pump();
    expect(tapped, isTrue);
  });

  testWidgets('home renders the catalog and platform filters', (tester) async {
    tester.view.physicalSize = const Size(1100, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          packageBridgeProvider.overrideWithValue(_FakeBridge(android: true)),
          installedAppsProvider.overrideWith(_EmptyInstalled.new),
          catalogProvider.overrideWith(() => _FakeCatalog(_snapshot())),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: HomeScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('FadStore'), findsWidgets);
    expect(find.text('All apps'), findsOneWidget);
    expect(find.text('Sample App'), findsWidgets);
    expect(find.text('All platforms'), findsOneWidget);
    expect(find.text('Android'), findsWidgets);
  });
}
