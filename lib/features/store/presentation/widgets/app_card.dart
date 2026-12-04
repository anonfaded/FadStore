import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/motion.dart';
import '../../domain/store_models.dart';
import '../platform_labels.dart';

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.app, required this.onTap});

  final StoreApp app;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return KeyedSubtree(
      child: HoverLift(
        scale: 1.012,
        child: Material(
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: scheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 440;
                return Padding(
                  padding: EdgeInsets.all(narrow ? 14 : 16),
                  child: Row(
                    crossAxisAlignment: narrow
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.center,
                    children: [
                      Hero(
                        tag: app.heroTag,
                        transitionOnUserGestures: true,
                        child: AppIcon(
                          app: app,
                          size: narrow ? 58 : 64,
                          radius: narrow ? 14 : 16,
                        ),
                      ),
                      SizedBox(width: narrow ? 12 : 14),
                      Expanded(child: _Info(app: app)),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 22,
                        color: scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.app});

  final StoreApp app;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          app.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 3),
        Text(
          app.summary.isEmpty ? app.description : app.summary,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: scheme.onSurface, height: 1.35),
        ),
        const SizedBox(height: 8),
        _Meta(app: app),
      ],
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.app});

  final StoreApp app;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600);
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _Pill(
          icon: app.isAndroid
              ? Icons.android_rounded
              : Icons.desktop_windows_rounded,
          label: appPlatformSummary(context, app),
        ),
        if (app.category.trim().isNotEmpty)
          Text(app.category, style: labelStyle),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: scheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
