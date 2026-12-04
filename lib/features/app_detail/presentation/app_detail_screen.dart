import 'package:animations/animations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/design_tokens.dart';
import '../../../app/transitions.dart';
import '../../../core/config/app_config.dart';
import '../../../core/extensions/l10n.dart';
import '../../../core/platform/platform_providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/links/external_link_dialog.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/motion.dart';
import '../../../shared/widgets/site_footer.dart';
import '../../../shared/widgets/states.dart';
import '../../store/domain/store_models.dart';
import '../../store/presentation/store_providers.dart';
import '../../store/presentation/platform_labels.dart';
import '../../install/presentation/app_action_button.dart';
import '../../install/presentation/install_controller.dart';
import '../../shell/presentation/web_header.dart';

class AppDetailScreen extends ConsumerWidget {
  const AppDetailScreen({super.key, required this.appId});

  final String appId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(storeProvider);

    void goBack() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/');
      }
    }

    final body = SafeArea(
      top: false,
      child: PageTransitionSwitcher(
        duration: AppMotion.duration(context, AppMotion.normal),
        transitionBuilder: fadeThroughTransition,
        child: store.when(
          skipLoadingOnRefresh: true,
          skipLoadingOnReload: true,
          loading: () => const LoadingStore(key: ValueKey('detail-loading')),
          error: (error, stack) => ErrorState(
            key: const ValueKey('detail-error'),
            message: error.toString().replaceFirst('StoreException: ', ''),
            onRetry: () => ref.read(storeProvider.notifier).refresh(),
          ),
          data: (snapshot) {
            final app = snapshot.appById(appId);
            if (app == null) {
              return EmptyState(
                key: const ValueKey('detail-not-found'),
                icon: Icons.search_off_rounded,
                title: context.l10n.appNotFound,
                message: context.l10n.appNotFoundBody,
                action: FilledButton(
                  onPressed: () => context.go('/'),
                  child: Text(context.l10n.backToStore),
                ),
              );
            }
            return KeyedSubtree(
              key: ValueKey('detail-${app.id}'),
              child: _DetailBody(app: app),
            );
          },
        ),
      ),
    );

    if (kIsWeb) {
      return Scaffold(
        body: SafeArea(
          bottom: false,
          child: SelectionArea(
            child: Column(
              children: [
                WebHeader(showSearch: false, onBack: goBack),
                Expanded(child: body),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.l10n.back,
          onPressed: goBack,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        title: Text(context.l10n.appDetails),
      ),
      body: body,
    );
  }
}

class _DetailBody extends ConsumerWidget {
  const _DetailBody({required this.app});

  final StoreApp app;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bridge = ref.watch(packageBridgeProvider);
    final isAndroid = bridge.isAndroid;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _PageWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                if (app.bannerUrl != null)
                  AppBanner(app: app, height: 220, radius: 24)
                else
                  _GradientHeader(app: app),
                const SizedBox(height: 18),
                _Header(app: app),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: AppActionButton(app: app, showErrors: true),
                ),
                const SizedBox(height: 18),
                _MetaStrip(app: app),
                if (app.screenshots.isNotEmpty) ...[
                  const SizedBox(height: 26),
                  _ScreenshotStrip(app: app),
                ],
                const SizedBox(height: 26),
                _About(app: app),
                if (app.changelog.isNotEmpty) ...[
                  const SizedBox(height: 26),
                  _Changelog(app: app),
                ],
                if (app.features.isNotEmpty) ...[
                  const SizedBox(height: 26),
                  _Features(app: app),
                ],
                const SizedBox(height: 26),
                const _ReviewsPlaceholder(),
                if (app.hasIos || (isAndroid && app.isDesktop)) ...[
                  const SizedBox(height: 26),
                  _PlatformAvailability(app: app, isAndroid: isAndroid),
                ],
                if (!isAndroid && app.variants.isNotEmpty) ...[
                  const SizedBox(height: 26),
                  _Downloads(app: app),
                ],
                if (app.permissions.isNotEmpty) ...[
                  const SizedBox(height: 26),
                  _Permissions(app: app),
                ],
                const SizedBox(height: 26),
                _Developer(app: app),
              ],
            ),
          ),
        ),
        if (kIsWeb) const SliverToBoxAdapter(child: SizedBox(height: 40)),
        if (kIsWeb)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: const SiteFooter(),
            ),
          )
        else
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
      ],
    );
  }
}

class _GradientHeader extends StatelessWidget {
  const _GradientHeader({required this.app});

  final StoreApp app;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primaryContainer, scheme.surfaceContainerHigh],
        ),
      ),
      alignment: Alignment.center,
      child: AppIcon(app: app, size: 92, radius: 22),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.app});

  final StoreApp app;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Hero(
          tag: app.heroTag,
          transitionOnUserGestures: true,
          child: AppIcon(app: app, size: 84, radius: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(app.name, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(
                app.developer.name,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                app.summary.isEmpty ? app.description : app.summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurface, height: 1.4),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _Badge(
                    icon: app.isAndroid
                        ? Icons.android_rounded
                        : Icons.desktop_windows_rounded,
                    label: appPlatformSummary(context, app),
                  ),
                  if (app.category.trim().isNotEmpty) ...[
                    const SizedBox(width: 8),
                    _Badge(icon: Icons.category_outlined, label: app.category),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: scheme.onSurfaceVariant),
          const SizedBox(width: 5),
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

class _MetaStrip extends StatelessWidget {
  const _MetaStrip({required this.app});

  final StoreApp app;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final items = <Widget>[
      _MetaItem(
        icon: Icons.new_releases_rounded,
        label: context.l10n.version,
        value: app.versionName,
      ),
      if (app.resolvedSizeBytes != null)
        _MetaItem(
          icon: Icons.storage_rounded,
          label: context.l10n.size,
          value: formatBytes(app.resolvedSizeBytes),
        ),
      if (app.publishedAt != null)
        _MetaItem(
          icon: Icons.update_rounded,
          label: context.l10n.updated,
          value: formatDate(app.publishedAt!.toIso8601String()),
        ),
      if (app.minSdk > 0)
        _MetaItem(
          icon: Icons.android_rounded,
          label: context.l10n.minAndroid,
          value: context.l10n.apiLevel(app.minSdk),
        ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 560 ? 2 : items.length;
        const spacing = 14.0;
        final itemWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Wrap(
            spacing: spacing,
            runSpacing: 14,
            children: [
              for (final item in items) SizedBox(width: itemWidth, child: item),
            ],
          ),
        );
      },
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 15, color: scheme.onSurfaceVariant),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(context).textTheme.labelLarge,
                softWrap: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ScreenshotStrip extends ConsumerWidget {
  const _ScreenshotStrip({required this.app});

  final StoreApp app;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(context.l10n.screenshots),
        const SizedBox(height: 10),
        SizedBox(
          height: 300,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: app.screenshots.length,
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () => showDialog<void>(
                  context: context,
                  barrierColor: Theme.of(context)
                      .extension<AppPalette>()!
                      .viewerBackground,
                  builder: (context) => _ScreenshotViewer(
                    urls: app.screenshots,
                    initialIndex: index,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: CachedNetworkImage(
                    imageUrl: app.screenshots[index],
                    width: 150,
                    height: 300,
                    memCacheWidth: 500,
                    fit: BoxFit.cover,
                    placeholder: (context, value) =>
                        const ShimmerBox(width: 150, height: 300, radius: 0),
                    errorWidget: (context, value, error) => Container(
                      width: 150,
                      color: Theme.of(context).colorScheme.surfaceContainerHigh,
                      child: const Icon(Icons.broken_image_outlined),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _About extends StatelessWidget {
  const _About({required this.app});

  final StoreApp app;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(context.l10n.aboutThisApp),
        const SizedBox(height: 10),
        Text(
          app.description,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            height: 1.55,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

class _Changelog extends StatelessWidget {
  const _Changelog({required this.app});

  final StoreApp app;

  @override
  Widget build(BuildContext context) {
    final latest = app.changelog.first;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(context.l10n.whatsNew),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    context.l10n.versionLabel(latest.version),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const Spacer(),
                  if (latest.date.isNotEmpty)
                    Text(
                      formatDate(latest.date),
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              for (final change in latest.changes)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 7),
                        child: Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          change,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurface, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Features extends StatelessWidget {
  const _Features({required this.app});

  final StoreApp app;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(context.l10n.features),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final feature in app.features)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_rounded, size: 14, color: scheme.primary),
                    const SizedBox(width: 6),
                    Text(feature, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _PlatformAvailability extends StatelessWidget {
  const _PlatformAvailability({required this.app, required this.isAndroid});

  final StoreApp app;
  final bool isAndroid;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rows = <Widget>[];

    if (app.hasIos) {
      final url = app.iosListingUrl;
      rows.add(
        ListTile(
          leading: Icon(
            Icons.phone_iphone_rounded,
            color: scheme.onSurfaceVariant,
          ),
          title: Text(context.l10n.platformIos),
          subtitle: Text(
            url == null ? context.l10n.comingSoon : context.l10n.getForIos,
          ),
          trailing: url == null
              ? null
              : TextButton(
                  onPressed: () => openExternalLink(
                    context,
                    url: url,
                    title: context.l10n.openIosTitle,
                    icon: Icons.phone_iphone_rounded,
                  ),
                  child: Text(context.l10n.getForIos),
                ),
        ),
      );
    }

    if (isAndroid && app.isDesktop) {
      for (final platform in app.desktopPlatforms) {
        rows.add(
          ListTile(
            leading: Icon(
              Icons.desktop_windows_rounded,
              color: scheme.onSurfaceVariant,
            ),
            title: Text(platformLabel(context, platform)),
            subtitle: Text(
              app.defaultVariantForPlatform(platform) == null
                  ? context.l10n.desktopBuild
                  : variantLabel(
                      context,
                      app.defaultVariantForPlatform(platform)!,
                    ),
            ),
            trailing: TextButton(
              onPressed: () => openExternalLink(
                context,
                url: '${AppConfig.websiteUrl}/app/${app.id}',
                title: context.l10n.openStorePageTitle,
                icon: Icons.language_rounded,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.l10n.openOnWeb),
                  const SizedBox(width: 4),
                  const Icon(Icons.open_in_new_rounded, size: 14),
                ],
              ),
            ),
          ),
        );
      }
    }

    if (rows.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(context.l10n.availableOn),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
                Material(type: MaterialType.transparency, child: rows[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Downloads extends ConsumerWidget {
  const _Downloads({required this.app});

  final StoreApp app;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(context.l10n.downloads),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            children: [
              for (var i = 0; i < app.variants.length; i++) ...[
                if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
                Material(
                  type: MaterialType.transparency,
                  child: ListTile(
                    dense: true,
                    leading: Icon(
                      _variantIcon(app.variants[i]),
                      color: scheme.onSurfaceVariant,
                    ),
                    title: Text(
                      variantLabel(context, app.variants[i]),
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    subtitle: Text(formatBytes(app.variants[i].sizeBytes)),
                    trailing: IconButton(
                      tooltip: context.l10n.download,
                      onPressed: () async {
                        final confirmed = await confirmExternalLink(
                          context,
                          url: app.variants[i].url,
                          title: context.l10n.openDownloadTitle(app.name),
                          subtitle: context.l10n.downloadLinkBody,
                          icon: Icons.download_rounded,
                        );
                        if (!confirmed || !context.mounted) return;
                        await ref
                            .read(installControllerProvider.notifier)
                            .downloadInBrowser(app, variant: app.variants[i]);
                      },
                      icon: const Icon(Icons.download_rounded),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  IconData _variantIcon(AppVariant variant) {
    switch (variant.platform) {
      case 'android':
        return Icons.android_rounded;
      case 'windows':
        return Icons.desktop_windows_rounded;
      case 'linux':
        return Icons.terminal_rounded;
      case 'macos':
        return Icons.laptop_mac_rounded;
      default:
        return Icons.download_rounded;
    }
  }
}

class _Permissions extends StatelessWidget {
  const _Permissions({required this.app});

  final StoreApp app;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: Container(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16),
          childrenPadding: const EdgeInsets.only(bottom: 8),
          leading: Icon(Icons.shield_outlined, color: scheme.onSurfaceVariant),
          title: Text(
            context.l10n.permissions,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          subtitle: Text(
            context.l10n.permissionsCount(app.permissions.length),
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          children: [
            for (final permission in app.permissions)
              ListTile(
                dense: true,
                title: Text(
                  permission.name,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                subtitle: Text(
                  permission.reason,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurface),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Developer extends StatelessWidget {
  const _Developer({required this.app});

  final StoreApp app;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final buttons = <Widget>[];
    if (app.developer.website.isNotEmpty) {
      buttons.add(
        _LinkButton(
          icon: Icons.language_rounded,
          label: context.l10n.website,
          url: app.developer.website,
          dialogTitle: context.l10n.openWebsiteTitle,
        ),
      );
    }
    if (app.developer.email.isNotEmpty) {
      buttons.add(
        _LinkButton(
          icon: Icons.mail_outline_rounded,
          label: context.l10n.email,
          url: 'mailto:${app.developer.email}',
          dialogTitle: context.l10n.openEmailTitle,
          dialogSubtitle: context.l10n.emailLinkBody,
        ),
      );
    }
    final privacy = app.developer.privacyPolicy.isNotEmpty
        ? app.developer.privacyPolicy
        : app.links['privacy'];
    if (privacy != null && privacy.isNotEmpty) {
      buttons.add(
        _LinkButton(
          icon: Icons.privacy_tip_outlined,
          label: context.l10n.privacy,
          url: privacy,
          dialogTitle: context.l10n.openPrivacyTitle,
        ),
      );
    }
    final terms = app.links['terms'];
    if (terms != null && terms.isNotEmpty) {
      buttons.add(
        _LinkButton(
          icon: Icons.description_outlined,
          label: context.l10n.terms,
          url: terms,
          dialogTitle: context.l10n.openTermsTitle,
        ),
      );
    }
    final source = app.links['source'];
    if (source != null && source.isNotEmpty) {
      buttons.add(
        _LinkButton(
          icon: Icons.code_rounded,
          label: context.l10n.source,
          url: source,
          dialogTitle: context.l10n.openSourceTitle,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(context.l10n.developer),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                app.developer.name,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              if (buttons.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: buttons),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _LinkButton extends StatelessWidget {
  const _LinkButton({
    required this.icon,
    required this.label,
    required this.url,
    required this.dialogTitle,
    this.dialogSubtitle,
  });

  final IconData icon;
  final String label;
  final String url;
  final String dialogTitle;
  final String? dialogSubtitle;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => openExternalLink(
        context,
        url: url,
        title: dialogTitle,
        subtitle: dialogSubtitle,
        icon: icon,
      ),
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 38),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        shape: const StadiumBorder(),
      ),
    );
  }
}

class _ReviewsPlaceholder extends StatelessWidget {
  const _ReviewsPlaceholder();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final muted = scheme.onSurfaceVariant.withValues(alpha: 0.55);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.ratingsReviews,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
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
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '—',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        for (var i = 0; i < 5; i++)
                          Icon(
                            Icons.star_outline_rounded,
                            size: 18,
                            color: muted,
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l10n.noRatingsYet,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (var stars = 5; stars >= 1; stars--)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                children: [
                  SizedBox(
                    width: 12,
                    child: Text(
                      '$stars',
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: 0,
                        minHeight: 5,
                        backgroundColor: scheme.surfaceContainerHighest,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '0',
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Divider(height: 1, color: scheme.outlineVariant),
          const SizedBox(height: 14),
          ExcludeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: scheme.surfaceContainerHighest,
                  child: Icon(
                    Icons.person_rounded,
                    size: 20,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 86,
                            height: 9,
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            width: 34,
                            height: 8,
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          for (var i = 0; i < 5; i++)
                            Icon(
                              Icons.star_outline_rounded,
                              size: 14,
                              color: muted,
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        height: 8,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        width: 190,
                        height: 8,
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.reviewsComingSoonBody,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(title, style: Theme.of(context).textTheme.titleLarge);
  }
}

class _ScreenshotViewer extends StatefulWidget {
  const _ScreenshotViewer({required this.urls, required this.initialIndex});

  final List<String> urls;
  final int initialIndex;

  @override
  State<_ScreenshotViewer> createState() => _ScreenshotViewerState();
}

class _ScreenshotViewerState extends State<_ScreenshotViewer> {
  late final PageController _controller = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<AppPalette>()!;
    return Dialog(
      backgroundColor: palette.viewerBackground,
      insetPadding: EdgeInsets.zero,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.urls.length,
            onPageChanged: (value) => setState(() => _index = value),
            itemBuilder: (context, index) {
              return InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Center(
                  child: CachedNetworkImage(
                    imageUrl: widget.urls[index],
                    memCacheWidth: 1600,
                    fit: BoxFit.contain,
                    placeholder: (context, value) =>
                        const Center(child: CircularProgressIndicator()),
                    errorWidget: (context, value, error) => Icon(
                      Icons.broken_image_outlined,
                      color: palette.viewerForeground,
                    ),
                  ),
                ),
              );
            },
          ),
          Positioned(
            top: 14,
            right: 14,
            child: SafeArea(
              child: Row(
                children: [
                  Text(
                    context.l10n.screenshotCounter(
                      _index + 1,
                      widget.urls.length,
                    ),
                    style: TextStyle(color: palette.onOverlayMuted),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: context.l10n.close,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    color: palette.viewerForeground,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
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
            constraints: const BoxConstraints(maxWidth: 1000),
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
