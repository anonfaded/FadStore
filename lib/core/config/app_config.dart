import 'package:flutter/foundation.dart';

/// Central, compile-time-overridable configuration for FadStore.
///
/// There is one store source: the manifest at
/// https://apps.fadseclab.com/v1/index.json. No legacy config is read.
///
/// Local / staging override:
///   flutter run --dart-define=FADSTORE_MANIFEST_URL=http://192.168.1.10:8080/v1/index.json
class AppConfig {
  const AppConfig._();

  static const String appName = 'FadStore';
  static const String tagline = 'Privacy today, tomorrow, forever.';
  static const String version = '0.1.0';

  /// Web-only preview mode. The full layout is visible with a coming-soon
  /// notice until the public web release.
  static const bool isTeaser = bool.fromEnvironment('FADSTORE_TEASER');

  static const String websiteUrl = 'https://apps.fadseclab.com';
  static const String webHost = 'apps.fadseclab.com';

  static const String defaultManifestUrl =
      'https://apps.fadseclab.com/v1/index.json';

  static const String _manifestUrlOverride = String.fromEnvironment(
    'FADSTORE_MANIFEST_URL',
  );

  static String get manifestUrl {
    if (_manifestUrlOverride.isNotEmpty) return _manifestUrlOverride;
    if (kIsWeb) {
      // Web always reads the manifest from its own origin. Local dev serves
      // web/v1 from the Flutter dev server; production serves it from Pages.
      return Uri.base.resolve('/v1/index.json').toString();
    }
    return defaultManifestUrl;
  }

  static const String githubUrl = 'https://github.com/anonfaded/FadStore';
  static const String issuesUrl =
      'https://github.com/anonfaded/FadStore/issues';
  static const String licenseUrl =
      'https://github.com/anonfaded/FadStore/blob/main/LICENSE';
  static const String androidDownloadUrl =
      'https://github.com/anonfaded/FadStore/releases/latest';
  static const String developerUrl = 'https://github.com/anonfaded';
  static const String supportEmail = 'contact@fadseclab.com';
  static const String discordUrl = 'https://discord.gg/kvAZvdkuuN';
  static const String supportUrl = 'https://www.patreon.com/cw/Fadedx';
  static const String fadcamProUrl = 'https://www.patreon.com/cw/Fadedx/shop';
  static const String privacyUrl = 'https://fadseclab.com/privacy';
  static const String termsUrl = 'https://fadseclab.com/terms';

  static const String userAgent = 'FadStore/$version (+$websiteUrl)';
}
