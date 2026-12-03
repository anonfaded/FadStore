import 'package:material_ui/material_ui.dart';

import '../../core/extensions/l10n.dart';

/// Opens a themed modal sheet that matches the rest of the app.
Future<T?> showAppBottomSheet<T>(
  BuildContext context,
  WidgetBuilder builder,
) async {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      reverseDuration: Duration(milliseconds: 240),
      reverseCurve: Curves.easeInCubic,
    ),
    constraints: const BoxConstraints(maxWidth: 560),
    backgroundColor: Colors.transparent,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    clipBehavior: Clip.antiAlias,
    builder: builder,
  );
}

/// A compact confirmation sheet used for destructive or irreversible actions.
Future<bool> showAppConfirmSheet(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String body,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final result = await showAppBottomSheet<bool>(context, (sheetContext) {
    final scheme = Theme.of(sheetContext).colorScheme;
    return AppSheet(
      icon: icon,
      title: title,
      subtitle: body,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(sheetContext).pop(false),
          child: Text(sheetContext.l10n.cancel),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: () => Navigator.of(sheetContext).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: destructive ? scheme.error : scheme.primary,
            foregroundColor: destructive ? scheme.onError : scheme.onPrimary,
          ),
          child: Text(confirmLabel),
        ),
      ],
    );
  });
  return result ?? false;
}

/// Shared sheet content: icon, title, optional subtitle and an action row.
class AppSheet extends StatelessWidget {
  const AppSheet({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.body,
    required this.actions,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final top = Color.lerp(
      scheme.surface,
      scheme.primary,
      isDark ? 0.28 : 0.12,
    )!;
    final bottom = isDark ? Colors.black : scheme.surfaceContainerLowest;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, scheme.surfaceContainerLow, bottom],
          stops: const [0, 0.45, 1],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: scheme.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            subtitle!,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  height: 1.45,
                                ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              if (body != null) ...[const SizedBox(height: 16), body!],
              const SizedBox(height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: actions),
            ],
          ),
        ),
      ),
    );
  }
}
