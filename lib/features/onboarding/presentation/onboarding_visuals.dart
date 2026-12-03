import 'package:material_ui/material_ui.dart';

import '../../../app/design_tokens.dart';
import '../../../shared/widgets/brand_mark.dart';

typedef PlatformSpec = ({IconData icon, String label});

/// The catalog in one picture: the FadStore icon with its platforms around it.
class PlatformOrbit extends StatelessWidget {
  const PlatformOrbit({super.key, required this.platforms});

  final List<PlatformSpec> platforms;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const width = 280.0;
    const height = 226.0;
    const center = Offset(width / 2, height / 2);
    const badge = 42.0;

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          Center(
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    scheme.primary.withValues(alpha: 0.2),
                    scheme.primary.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          const Center(child: BrandMark(size: 96)),
          for (var i = 0; i < platforms.length; i++)
            _badge(context, platforms[i], _slot(i, center, badge)),
        ],
      ),
    );
  }

  Offset _slot(int index, Offset center, double badge) {
    switch (index) {
      case 0:
        return Offset(center.dx - badge / 2, 2);
      case 1:
        return Offset(center.dx + 112 - badge / 2, center.dy - badge / 2);
      case 2:
        return Offset(center.dx - badge / 2, 182);
      default:
        return Offset(center.dx - 112 - badge / 2, center.dy - badge / 2);
    }
  }

  Widget _badge(BuildContext context, PlatformSpec spec, Offset position) {
    final scheme = Theme.of(context).colorScheme;
    return Positioned(
      left: position.dx,
      top: position.dy,
      child: Semantics(
        image: true,
        label: spec.label,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Icon(spec.icon, size: 21, color: scheme.onSurface),
        ),
      ),
    );
  }
}

/// Three privacy switches, shown off.
class PrivacyPanel extends StatelessWidget {
  const PrivacyPanel({
    super.key,
    required this.noTrackers,
    required this.noDataSharing,
    required this.noAds,
  });

  final String noTrackers;
  final String noDataSharing;
  final String noAds;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final success =
        Theme.of(context).extension<AppPalette>()?.success ?? scheme.primary;
    final rows = [
      (Icons.visibility_off_outlined, noTrackers),
      (Icons.cloud_off_outlined, noDataSharing),
      (Icons.campaign_outlined, noAds),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.shield_outlined, size: 23, color: scheme.primary),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < rows.length; i++) ...[
            SizedBox(
              height: 46,
              child: Row(
                children: [
                  Icon(rows[i].$1, size: 18, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      rows[i].$2,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Icon(Icons.check_circle_rounded, size: 16, color: success),
                ],
              ),
            ),
            if (i != rows.length - 1)
              Divider(height: 1, color: scheme.outlineVariant),
          ],
        ],
      ),
    );
  }
}

/// The final confirmation mark.
class ReadyCheck extends StatelessWidget {
  const ReadyCheck({super.key, required this.ready});

  final bool ready;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: 124,
        height: 124,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: scheme.primary.withValues(alpha: 0.12),
          border: Border.all(color: scheme.primary.withValues(alpha: 0.35)),
        ),
        child: Icon(
          ready ? Icons.check_rounded : Icons.tune_rounded,
          size: 54,
          color: scheme.primary,
        ),
      ),
    );
  }
}
