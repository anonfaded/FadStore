import 'package:flutter/widgets.dart';

import '../../../core/extensions/l10n.dart';
import '../domain/catalog_models.dart';

String platformLabel(BuildContext context, String platform) {
  switch (platform.toLowerCase()) {
    case 'android':
      return context.l10n.platformAndroid;
    case 'windows':
      return context.l10n.platformWindows;
    case 'linux':
      return context.l10n.platformLinux;
    case 'macos':
      return context.l10n.platformMacos;
    case 'ios':
      return context.l10n.platformIos;
    case 'web':
      return context.l10n.platformWeb;
    default:
      return platform;
  }
}

String appPlatformSummary(BuildContext context, CatalogApp app) {
  final platforms = app.platforms.isEmpty ? ['android'] : app.platforms;
  return platforms.map((value) => platformLabel(context, value)).join(' · ');
}

String variantLabel(BuildContext context, AppVariant variant) {
  final format = variant.format?.toUpperCase();
  final abi = variant.abi == 'universal' ? '' : ' · ${variant.abi}';
  return '${platformLabel(context, variant.platform)}$abi'
      '${format == null ? '' : ' · $format'}';
}
