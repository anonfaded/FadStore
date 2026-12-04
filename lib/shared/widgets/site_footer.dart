import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/extensions/l10n.dart';
import '../../features/store/presentation/store_providers.dart';
import '../links/external_link_dialog.dart';
import '../sheets/get_app_sheet.dart';
import 'brand_mark.dart';

/// Full-width site footer with project and legal links.
class SiteFooter extends ConsumerWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final horizontal = MediaQuery.sizeOf(context).width < 600 ? 16.0 : 28.0;

    return KeyedSubtree(
      child: Container(
        width: double.infinity,
        color: scheme.surfaceContainer,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180, minHeight: 220),
            child: Padding(
              padding: EdgeInsets.fromLTRB(horizontal, 36, horizontal, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 56,
                    runSpacing: 28,
                    crossAxisAlignment: WrapCrossAlignment.start,
                    children: [
                      SizedBox(
                        width: 280,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const BrandMark(size: 34),
                                const SizedBox(width: 10),
                                Text(
                                  l10n.appTitle,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              l10n.footerBlurb,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    height: 1.45,
                                  ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l10n.tagline,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      _FooterColumn(
                        title: l10n.footerExplore,
                        links: [
                          _FooterLink(
                            label: l10n.navStore,
                            icon: Icons.storefront_rounded,
                            onPressed: () {
                              ref.read(storeSearchProvider.notifier).clear();
                              ref
                                  .read(storeCategoryProvider.notifier)
                                  .set(null);
                              ref
                                  .read(storePlatformProvider.notifier)
                                  .set(null);
                              Scrollable.maybeOf(context)?.position.jumpTo(0);
                              context.go('/');
                            },
                          ),
                          _FooterLink(
                            label: l10n.androidApp,
                            icon: Icons.android_rounded,
                            onPressed: () => showGetAppSheet(context),
                          ),
                        ],
                      ),
                      _FooterColumn(
                        title: l10n.footerProject,
                        links: [
                          _FooterLink(
                            label: l10n.sourceCode,
                            icon: Icons.code_rounded,
                            onPressed: () => openExternalLink(
                              context,
                              url: AppConfig.githubUrl,
                              title: l10n.openSourceTitle,
                              icon: Icons.code_rounded,
                            ),
                          ),
                          _FooterLink(
                            label: l10n.reportIssue,
                            icon: Icons.bug_report_outlined,
                            onPressed: () => openExternalLink(
                              context,
                              url: AppConfig.issuesUrl,
                              title: l10n.openIssueTitle,
                              icon: Icons.bug_report_outlined,
                            ),
                          ),
                          _FooterLink(
                            label: l10n.footerContact,
                            icon: Icons.mail_outline_rounded,
                            onPressed: () => openExternalLink(
                              context,
                              url: 'mailto:${AppConfig.supportEmail}',
                              title: l10n.openEmailTitle,
                              icon: Icons.mail_outline_rounded,
                            ),
                          ),
                        ],
                      ),
                      _FooterColumn(
                        title: l10n.communitySupport,
                        links: [
                          _FooterLink(
                            label: l10n.discord,
                            icon: Icons.forum_outlined,
                            onPressed: () => openExternalLink(
                              context,
                              url: AppConfig.discordUrl,
                              title: l10n.openDiscordTitle,
                              icon: Icons.forum_outlined,
                            ),
                          ),
                          _FooterLink(
                            label: l10n.supportOnPatreon,
                            icon: Icons.favorite_outline_rounded,
                            onPressed: () => openExternalLink(
                              context,
                              url: AppConfig.supportUrl,
                              title: l10n.openPatreonTitle,
                              icon: Icons.favorite_outline_rounded,
                            ),
                          ),
                          _FooterLink(
                            label: l10n.fadcamPro,
                            icon: Icons.workspace_premium_outlined,
                            onPressed: () => openExternalLink(
                              context,
                              url: AppConfig.fadcamProUrl,
                              title: l10n.openFadcamProTitle,
                              icon: Icons.workspace_premium_outlined,
                            ),
                          ),
                        ],
                      ),
                      _FooterColumn(
                        title: l10n.footerLegal,
                        links: [
                          _FooterLink(
                            label: l10n.privacy,
                            icon: Icons.privacy_tip_outlined,
                            onPressed: () => openExternalLink(
                              context,
                              url: AppConfig.privacyUrl,
                              title: l10n.openPrivacyTitle,
                              icon: Icons.privacy_tip_outlined,
                            ),
                          ),
                          _FooterLink(
                            label: l10n.terms,
                            icon: Icons.description_outlined,
                            onPressed: () => openExternalLink(
                              context,
                              url: AppConfig.termsUrl,
                              title: l10n.openTermsTitle,
                              icon: Icons.description_outlined,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 4,
                    runSpacing: 2,
                    children: [
                      Text(
                        l10n.footerCopyright,
                        style: _captionStyle(context, scheme),
                      ),
                      Text(
                        l10n.footerLicenseNotice,
                        style: _captionStyle(context, scheme),
                      ),
                      TextButton(
                        onPressed: () => openExternalLink(
                          context,
                          url: AppConfig.licenseUrl,
                          title: l10n.gplLicense,
                          icon: Icons.gavel_rounded,
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: scheme.onSurface,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          minimumSize: const Size(0, 28),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          l10n.gplShort,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: scheme.primary,
                                decoration: TextDecoration.underline,
                                decorationColor: scheme.primary,
                              ),
                        ),
                      ),
                      Text('.', style: _captionStyle(context, scheme)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  TextStyle? _captionStyle(BuildContext context, ColorScheme scheme) {
    return Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: scheme.onSurfaceVariant, height: 1.4);
  }
}

class _FooterColumn extends StatelessWidget {
  const _FooterColumn({required this.title, required this.links});

  final String title;
  final List<_FooterLink> links;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        for (final link in links) link,
      ],
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: TextButton.styleFrom(
        foregroundColor: scheme.onSurface,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        minimumSize: const Size(0, 34),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        overlayColor: scheme.onSurface.withValues(alpha: 0.08),
        textStyle: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}
