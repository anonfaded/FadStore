/// Central, compile-time-overridable configuration for FadStore.
///
/// There is one catalog source: the manifest at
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

  static String get manifestUrl =>
      _manifestUrlOverride.isEmpty ? defaultManifestUrl : _manifestUrlOverride;

  static const String githubUrl = 'https://github.com/anonfaded/FadStore';
  static const String issuesUrl =
      'https://github.com/anonfaded/FadStore/issues';
  static const String developerUrl = 'https://github.com/anonfaded';
  static const String supportEmail = 'contact@fadseclab.com';
  static const String privacyUrl = 'https://fadseclab.com/privacy';
  static const String termsUrl = 'https://fadseclab.com/terms';

  static const String userAgent = 'FadStore/$version (+$websiteUrl)';
}
