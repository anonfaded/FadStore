import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/l10n.dart';
import '../domain/store_models.dart';

IconData categoryIcon(String category) {
  switch (category.toLowerCase()) {
    case 'video':
      return Icons.videocam_rounded;
    case 'documents':
      return Icons.description_rounded;
    case 'security':
      return Icons.shield_rounded;
    case 'development':
      return Icons.code_rounded;
    case 'utilities':
      return Icons.build_rounded;
    default:
      return Icons.apps_rounded;
  }
}

IconData platformIcon(String platform) {
  switch (platform.toLowerCase()) {
    case 'android':
      return Icons.android_rounded;
    case 'ios':
      return Icons.phone_iphone_rounded;
    case 'windows':
      return Icons.desktop_windows_rounded;
    case 'linux':
      return Icons.terminal_rounded;
    case 'macos':
      return Icons.laptop_mac_rounded;
    default:
      return Icons.devices_rounded;
  }
}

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

String appPlatformSummary(BuildContext context, StoreApp app) {
  final platforms = app.platforms.isEmpty ? ['android'] : app.platforms;
  return platforms.map((value) => platformLabel(context, value)).join(' · ');
}

String variantLabel(BuildContext context, AppVariant variant) {
  final format = variant.format?.toUpperCase();
  final abi = variant.abi == 'universal' ? '' : ' · ${variant.abi}';
  return '${platformLabel(context, variant.platform)}$abi'
      '${format == null ? '' : ' · $format'}';
}
