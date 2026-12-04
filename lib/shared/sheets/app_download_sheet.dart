import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/extensions/l10n.dart';
import '../../core/utils/formatters.dart';
import '../../features/store/domain/store_models.dart';
import '../../features/store/presentation/platform_labels.dart';
import '../widgets/app_qr_code.dart';
import 'app_sheet.dart';

/// Web fallback for an Android build: scan the QR or download the APK.
Future<void> showAppDownloadSheet(
  BuildContext context, {
  required StoreApp app,
  required AppVariant variant,
}) async {
  await showAppBottomSheet<void>(context, (sheetContext) {
    final scheme = Theme.of(sheetContext).colorScheme;
    final l10n = sheetContext.l10n;
    final iconUrl = app.iconUrl;

    return AppSheet(
      icon: Icons.android_rounded,
      title: l10n.getAppOnAndroid(app.name),
      subtitle: l10n.scanToInstall,
      body: Column(
        children: [
          Center(
            child: AppQrCode(
              size: 210,
              data: variant.url,
              image: iconUrl == null
                  ? null
                  : CachedNetworkImageProvider(iconUrl),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            [
              variantLabel(sheetContext, variant),
              if (variant.sizeBytes != null) formatBytes(variant.sizeBytes),
            ].join(' · '),
            textAlign: TextAlign.center,
            style: Theme.of(sheetContext).textTheme.labelMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: variant.url));
              if (sheetContext.mounted) {
                ScaffoldMessenger.of(sheetContext)
                    .showSnackBar(SnackBar(content: Text(l10n.linkCopied)));
              }
            },
            icon: const Icon(Icons.link_rounded, size: 18),
            label: Text(l10n.copyDownloadLink),
            style: TextButton.styleFrom(foregroundColor: scheme.onSurface),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(sheetContext).pop(),
          child: Text(l10n.close),
        ),
        const SizedBox(width: 8),
        FilledButton.icon(
          onPressed: () async {
            final launched = await launchUrl(
              Uri.parse(variant.url),
              mode: LaunchMode.externalApplication,
            );
            if (!launched && sheetContext.mounted) {
              ScaffoldMessenger.of(sheetContext)
                  .showSnackBar(SnackBar(content: Text(l10n.couldNotOpenLink)));
            }
          },
          icon: const Icon(Icons.download_rounded, size: 18),
          label: Text(l10n.downloadApk),
        ),
      ],
    );
  });
}
