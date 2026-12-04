import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/config/app_config.dart';
import '../../../core/extensions/l10n.dart';
import '../../../core/platform/platform_providers.dart';
import '../../../core/providers/app_info_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/links/external_link_dialog.dart';
import '../../../shared/sheets/app_sheet.dart';
import '../../store/presentation/store_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final store = ref.watch(storeProvider);
    final packageInfo = ref.watch(packageInfoProvider).value;
    final bridge = ref.watch(packageBridgeProvider);
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final lastUpdated = store.value?.fetchedAt;
    final version = packageInfo == null
        ? AppConfig.version
        : '${packageInfo.version}+${packageInfo.buildNumber}';

    return ColoredBox(
      color: scheme.surface,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          _PageWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (context.canPop()) ...[
                      IconButton(
                        tooltip: l10n.back,
                        onPressed: () => context.pop(),
                        icon: const Icon(Icons.chevron_left_rounded),
                      ),
                      const SizedBox(width: 2),
                    ],
                    Text(
                      l10n.accountTitle,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.accountSubtitle,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 22),
                _AccountCard(),
                const SizedBox(height: 26),
                Text(
                  l10n.settingsTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                _SectionLabel(l10n.appearance),
                _Panel(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.theme,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _ThemeChip(
                              label: l10n.dark,
                              value: ThemeMode.dark,
                              selected: themeMode == ThemeMode.dark,
                            ),
                            _ThemeChip(
                              label: l10n.light,
                              value: ThemeMode.light,
                              selected: themeMode == ThemeMode.light,
                            ),
                            _ThemeChip(
                              label: l10n.system,
                              value: ThemeMode.system,
                              selected: themeMode == ThemeMode.system,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                _SectionLabel(l10n.store),
                _Panel(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.schedule_rounded),
                        title: Text(l10n.lastUpdated),
                        subtitle: Text(
                          lastUpdated == null
                              ? l10n.notLoadedYet
                              : formatDateTime(lastUpdated),
                        ),
                        trailing: IconButton(
                          tooltip: l10n.refreshStore,
                          onPressed: () =>
                              ref.read(storeProvider.notifier).refresh(),
                          icon: const Icon(Icons.refresh_rounded),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.cloud_download_outlined),
                        title: Text(l10n.refreshStore),
                        subtitle: Text(l10n.fetchLatestManifest),
                        onTap: () => ref.read(storeProvider.notifier).refresh(),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.delete_outline_rounded),
                        title: Text(l10n.clearSavedStore),
                        subtitle: Text(l10n.clearSavedStoreBody),
                        onTap: () => _clearCache(context, ref),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                _SectionLabel(l10n.installation),
                _Panel(
                  child: Column(
                    children: [
                      if (bridge.isAndroid)
                        ListTile(
                          leading: const Icon(Icons.install_mobile_rounded),
                          title: Text(l10n.unknownAppSources),
                          subtitle: Text(l10n.unknownAppSourcesBody),
                          trailing: TextButton(
                            onPressed: () => bridge.openInstallSettings(),
                            child: Text(l10n.openAction),
                          ),
                        )
                      else
                        ListTile(
                          leading: const Icon(Icons.desktop_windows_rounded),
                          title: Text(l10n.desktopDownloads),
                          subtitle: Text(l10n.desktopDownloadsBody),
                        ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.verified_user_outlined),
                        title: Text(l10n.apkVerification),
                        subtitle: Text(l10n.apkVerificationBody),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                _SectionLabel(l10n.about),
                _Panel(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.info_outline_rounded),
                        title: Text(l10n.appTitle),
                        subtitle: Text(l10n.versionLabel(version)),
                      ),
                      const Divider(height: 1),
                      if (!kIsWeb) ...[
                        ListTile(
                          leading: const Icon(Icons.assignment_outlined),
                          title: Text(l10n.showOnboarding),
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                          ),
                          onTap: () => context.push('/onboarding?replay=1'),
                        ),
                        const Divider(height: 1),
                      ],
                      _LinkTile(
                        icon: Icons.language_rounded,
                        title: l10n.website,
                        url: AppConfig.websiteUrl,
                        dialogTitle: l10n.openWebsiteTitle,
                      ),
                      const Divider(height: 1),
                      _LinkTile(
                        icon: Icons.code_rounded,
                        title: l10n.sourceCode,
                        url: AppConfig.githubUrl,
                        dialogTitle: l10n.openSourceTitle,
                      ),
                      const Divider(height: 1),
                      _LinkTile(
                        icon: Icons.bug_report_outlined,
                        title: l10n.reportIssue,
                        url: AppConfig.issuesUrl,
                        dialogTitle: l10n.openIssueTitle,
                      ),
                      const Divider(height: 1),
                      _LinkTile(
                        icon: Icons.privacy_tip_outlined,
                        title: l10n.privacy,
                        url: AppConfig.privacyUrl,
                        dialogTitle: l10n.openPrivacyTitle,
                      ),
                      const Divider(height: 1),
                      _LinkTile(
                        icon: Icons.description_outlined,
                        title: l10n.terms,
                        url: AppConfig.termsUrl,
                        dialogTitle: l10n.openTermsTitle,
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.description_outlined),
                        title: Text(l10n.license),
                        subtitle: Text(l10n.gplLicense),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Center(
                  child: Text(
                    l10n.tagline,
                    style: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _clearCache(BuildContext context, WidgetRef ref) async {
    final confirmed = await showAppConfirmSheet(
      context,
      icon: Icons.delete_outline_rounded,
      title: context.l10n.clearStoreTitle,
      body: context.l10n.clearStoreBody,
      confirmLabel: context.l10n.clear,
      destructive: true,
    );
    if (!confirmed) return;
    await ref.read(storeProvider.notifier).clearCacheAndRefresh();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.storeReloaded)));
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primary.withValues(alpha: 0.16),
            scheme.surfaceContainerLow,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.surface.withValues(alpha: 0.55),
                  border: Border.all(
                    color: scheme.primary.withValues(alpha: 0.35),
                  ),
                ),
                child: Icon(
                  Icons.person_rounded,
                  size: 30,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.accountCardTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l10n.accountCardBody,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              l10n.comingSoon,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeChip extends ConsumerWidget {
  const _ThemeChip({
    required this.label,
    required this.value,
    required this.selected,
  });

  final String label;
  final ThemeMode value;
  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => ref.read(themeModeProvider.notifier).setMode(value),
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.icon,
    required this.title,
    required this.url,
    required this.dialogTitle,
  });

  final IconData icon;
  final String title;
  final String url;
  final String dialogTitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.open_in_new_rounded, size: 16),
      onTap: () =>
          openExternalLink(context, url: url, title: dialogTitle, icon: icon),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class _PageWidth extends StatelessWidget {
  const _PageWidth({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth < 600 ? 16.0 : 28.0;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontal),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
