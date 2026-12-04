import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/extensions/l10n.dart';
import '../widgets/app_qr_code.dart';
import 'app_sheet.dart';

/// Android download sheet: QR code, copy link and a plain-language download.
Future<void> showGetAppSheet(BuildContext context) async {
  await showAppBottomSheet<void>(context, (sheetContext) {
    final scheme = Theme.of(sheetContext).colorScheme;
    final l10n = sheetContext.l10n;

    return AppSheet(
      icon: Icons.android_rounded,
      title: l10n.getAppTitle,
      subtitle: l10n.getAppBody,
      body: Column(
        children: [
          Center(child: AppQrCode(size: 220)),
          const SizedBox(height: 12),
          Text(
            l10n.scanQr,
            textAlign: TextAlign.center,
            style: Theme.of(sheetContext).textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(
                const ClipboardData(text: AppConfig.androidDownloadUrl),
              );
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
              Uri.parse(AppConfig.androidDownloadUrl),
              mode: LaunchMode.externalApplication,
            );
            if (!launched && sheetContext.mounted) {
              ScaffoldMessenger.of(sheetContext)
                  .showSnackBar(SnackBar(content: Text(l10n.couldNotOpenLink)));
            }
          },
          icon: const Icon(Icons.download_rounded, size: 18),
          label: Text(l10n.downloadApp),
        ),
      ],
    );
  });
}
