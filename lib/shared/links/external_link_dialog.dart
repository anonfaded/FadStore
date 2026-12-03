import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/extensions/l10n.dart';
import '../sheets/app_sheet.dart';

/// Shows a confirmation sheet for an external link. Returns true when the
/// user chooses Open. Copying happens inside the sheet.
Future<bool> confirmExternalLink(
  BuildContext context, {
  required String url,
  required String title,
  String? subtitle,
  IconData icon = Icons.link_rounded,
}) async {
  final l10n = context.l10n;
  final result = await showAppBottomSheet<bool>(context, (sheetContext) {
    final scheme = Theme.of(sheetContext).colorScheme;
    return AppSheet(
      icon: icon,
      title: title,
      subtitle: subtitle ?? l10n.leavingAppBody,
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
        ),
        child: SelectableText(
          url,
          style: Theme.of(sheetContext).textTheme.bodySmall
              ?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
        ),
      ),
      actions: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              tooltip: l10n.copyLink,
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: url));
                if (sheetContext.mounted) {
                  Navigator.of(sheetContext).pop(false);
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(l10n.linkCopied)));
                }
              },
              icon: const Icon(Icons.copy_rounded),
            ),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(sheetContext).pop(false),
          child: Text(l10n.cancel),
        ),
        const SizedBox(width: 8),
        FilledButton.icon(
          onPressed: () => Navigator.of(sheetContext).pop(true),
          icon: const Icon(Icons.open_in_new_rounded, size: 16),
          label: Text(l10n.openLink),
        ),
      ],
    );
  });
  return result ?? false;
}

Future<void> openExternalLink(
  BuildContext context, {
  required String url,
  required String title,
  String? subtitle,
  IconData icon = Icons.link_rounded,
}) async {
  final confirmed = await confirmExternalLink(
    context,
    url: url,
    title: title,
    subtitle: subtitle,
    icon: icon,
  );
  if (!confirmed || !context.mounted) return;

  final launched = await launchUrl(
    Uri.parse(url),
    mode: LaunchMode.externalApplication,
  );
  if (!launched && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.couldNotOpenLink)));
  }
}
