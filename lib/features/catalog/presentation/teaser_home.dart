import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/extensions/l10n.dart';
import '../../../shared/links/external_link_dialog.dart';
import '../../../shared/widgets/brand_mark.dart';

/// Web-only coming soon page inside the real app shell.
class TeaserHome extends StatelessWidget {
  const TeaserHome({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 96),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 114).clamp(
                0,
                double.infinity,
              ),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const BrandMark(size: 42),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.appTitle,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            Text(
                              l10n.tagline,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const _ComingSoonCard(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ComingSoonCard extends StatelessWidget {
  const _ComingSoonCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.outlineVariant),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            scheme.primary.withValues(alpha: 0.18),
            scheme.surfaceContainerLow,
          ],
        ),
      ),
      child: Column(
        children: [
          const BrandMark(size: 96),
          const SizedBox(height: 22),
          Text(
            l10n.teaserTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              l10n.comingSoon,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.onPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.teaserBody,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant, height: 1.55),
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              TextButton(
                onPressed: () => openExternalLink(
                  context,
                  url: AppConfig.githubUrl,
                  title: l10n.openSourceTitle,
                  icon: Icons.code_rounded,
                ),
                child: Text(l10n.sourceCode),
              ),
              TextButton(
                onPressed: () => openExternalLink(
                  context,
                  url: AppConfig.privacyUrl,
                  title: l10n.openPrivacyTitle,
                  icon: Icons.privacy_tip_outlined,
                ),
                child: Text(l10n.privacy),
              ),
              TextButton(
                onPressed: () => openExternalLink(
                  context,
                  url: AppConfig.termsUrl,
                  title: l10n.openTermsTitle,
                  icon: Icons.description_outlined,
                ),
                child: Text(l10n.terms),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
