import 'package:animations/animations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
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
import '../../../shared/widgets/fadcam_pro_card.dart';
import '../../../shared/widgets/motion.dart';
import '../../../shared/widgets/site_footer.dart';
import '../../../shared/widgets/states.dart';
import '../../store/domain/store_models.dart';
import '../../store/presentation/store_providers.dart';
import '../../store/presentation/platform_labels.dart';
import '../../install/presentation/app_action_button.dart';
import '../../install/presentation/install_controller.dart';

class AppDetailScreen extends ConsumerWidget {
  const AppDetailScreen({super.key, required this.appId});

  final String appId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(storeProvider);
    final app = store.value?.appById(appId);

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
                _DetailTopBar(app: app, onBack: goBack),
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
        title: Row(
          children: [
            if (app != null) ...[
              AppIcon(app: app, size: 26, radius: 7),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                app?.name ?? context.l10n.appDetails,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: body,
    );
  }
}

class _DetailTopBar extends StatelessWidget {
  const _DetailTopBar({required this.app, required this.onBack});

  final StoreApp? app;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.back,
            onPressed: onBack,
            icon: const Icon(Icons.chevron_left_rounded, size: 22),
          ),
          const SizedBox(width: 2),
          if (app != null) ...[
            AppIcon(app: app!, size: 30, radius: 8),
            const SizedBox(width: 10),
          ] else
            const SizedBox(width: 4),
          Expanded(
            child: Text(
              app?.name ?? l10n.appDetails,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ],
      ),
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
                if (app.bannerUrl != null) ...[
                  _CoverImage(app: app),
                  const SizedBox(height: 18),
                ],
                _Header(app: app),
                const SizedBox(height: 18),
                _QuickFacts(app: app),
                if (app.screenshots.isNotEmpty) ...[
                  const SizedBox(height: 24),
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
                if (app.links['pro'] != null) ...[
                  const SizedBox(height: 26),
                  FadcamProCard(url: app.links['pro']!),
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

class _CoverImage extends StatelessWidget {
  const _CoverImage({required this.app});

  final StoreApp app;

  @override
  Widget build(BuildContext context) {
    final url = app.bannerUrl;
    if (url == null) return const SizedBox.shrink();
    return Semantics(
      button: true,
      label: context.l10n.viewImage,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => _openImagePreview(context, url, aspectRatio: 16 / 9),
          child: AppBanner(app: app, height: 200, radius: 24),
        ),
      ),
    );
  }
}

class _PreviewableIcon extends StatelessWidget {
  const _PreviewableIcon({required this.app});

  final StoreApp app;

  @override
  Widget build(BuildContext context) {
    final icon = Hero(
      tag: app.heroTag,
      transitionOnUserGestures: true,
      child: AppIcon(app: app, size: 84, radius: 20),
    );
    final url = app.iconUrl;
    if (url == null) return icon;
    return Semantics(
      button: true,
      label: context.l10n.viewImage,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => _openImagePreview(context, url, aspectRatio: 1),
          child: icon,
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.app});

  final StoreApp app;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final summary = app.summary.isEmpty ? app.description : app.summary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _PreviewableIcon(app: app),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    app.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    app.developer.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            AppActionButton(
              app: app,
              compact: true,
              showErrors: true,
              preferGet: true,
            ),
          ],
        ),
        if (summary.trim().isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            summary,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurface, height: 1.45),
          ),
        ],
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _Badge(
              icon: app.isAndroid
                  ? Icons.android_rounded
                  : Icons.desktop_windows_rounded,
              label: appPlatformSummary(context, app),
            ),
            if (app.category.trim().isNotEmpty)
              _Badge(icon: Icons.category_outlined, label: app.category),
          ],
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

class _QuickFacts extends StatelessWidget {
  const _QuickFacts({required this.app});

  final StoreApp app;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final facts = <_Fact>[
      _Fact(Icons.new_releases_rounded, l10n.version, app.versionName),
      if (app.resolvedSizeBytes != null)
        _Fact(
          Icons.storage_rounded,
          l10n.size,
          formatBytes(app.resolvedSizeBytes),
        ),
      if (app.publishedAt != null)
        _Fact(
          Icons.update_rounded,
          l10n.updated,
          formatDate(app.publishedAt!.toIso8601String()),
        ),
      if (app.minSdk > 0)
        _Fact(
          Icons.android_rounded,
          l10n.minAndroid,
          l10n.apiLevel(app.minSdk),
        ),
    ];
    if (facts.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 560 ? 2 : facts.length;
        const gap = 18.0;
        final itemWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            border: Border.symmetric(
              horizontal: BorderSide(color: scheme.outlineVariant),
            ),
          ),
          child: Wrap(
            spacing: gap,
            runSpacing: 14,
            children: [
              for (final fact in facts)
                SizedBox(
                  width: itemWidth,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(fact.icon, size: 14, color: scheme.primary),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              fact.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              fact.value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Fact {
  const _Fact(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;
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
            separatorBuilder: (context, index) => const SizedBox(width: 6),
            itemBuilder: (context, index) {
              return MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () =>
                      _openImageViewer(context, app.screenshots, index),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: CachedNetworkImage(
                      imageUrl: app.screenshots[index],
                      width: 160,
                      height: 300,
                      memCacheWidth: 520,
                      fit: BoxFit.cover,
                      placeholder: (context, value) =>
                          const ShimmerBox(width: 160, height: 300, radius: 0),
                      errorWidget: (context, value, error) => Container(
                        width: 160,
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHigh,
                        child: const Icon(Icons.broken_image_outlined),
                      ),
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
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 10.0;
            final columns = constraints.maxWidth >= 560 ? 2 : 1;
            final itemWidth =
                (constraints.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final feature in app.features)
                  SizedBox(
                    width: itemWidth,
                    child: Material(
                      color: scheme.surfaceContainerLow,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: scheme.outlineVariant),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: scheme.primary.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                _featureIcon(feature),
                                size: 18,
                                color: scheme.primary,
                              ),
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 1),
                                child: Text(
                                  feature,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: scheme.onSurface,
                                        height: 1.35,
                                      ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  IconData _featureIcon(String feature) {
    final value = feature.toLowerCase();
    if (value.contains('screen')) return Icons.screen_share_outlined;
    if (value.contains('stream')) return Icons.sensors_rounded;
    if (value.contains('remote')) return Icons.settings_remote_rounded;
    if (value.contains('record') || value.contains('video')) {
      return Icons.videocam_outlined;
    }
    if (value.contains('resolution') ||
        value.contains('bitrate') ||
        value.contains('audio')) {
      return Icons.tune_rounded;
    }
    if (value.contains('privacy') ||
        value.contains('secure') ||
        value.contains('offline')) {
      return Icons.shield_outlined;
    }
    if (value.contains('storage')) return Icons.sd_storage_outlined;
    if (value.contains('notification')) {
      return Icons.notifications_none_rounded;
    }
    if (value.contains('update')) return Icons.system_update_alt_rounded;
    return Icons.check_circle_outline_rounded;
  }
}

class _PlatformAvailability extends StatelessWidget {
  const _PlatformAvailability({required this.app, required this.isAndroid});

  final StoreApp app;
  final bool isAndroid;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final rows = <Widget>[];

    if (app.hasIos) {
      final url = app.iosListingUrl;
      rows.add(
        _PlatformTile(
          icon: Icons.phone_iphone_rounded,
          title: l10n.platformIos,
          subtitle: url == null ? l10n.comingSoon : l10n.getForIos,
          trailingLabel: url == null ? null : l10n.getForIos,
          trailingIcon: Icons.open_in_new_rounded,
          onTap: url == null
              ? null
              : () => openExternalLink(
                  context,
                  url: url,
                  title: l10n.openIosTitle,
                  icon: Icons.phone_iphone_rounded,
                ),
        ),
      );
    }

    if (isAndroid && app.isDesktop) {
      for (final platform in app.desktopPlatforms) {
        final variant = app.defaultVariantForPlatform(platform);
        rows.add(
          _PlatformTile(
            icon: _platformIcon(platform),
            title: platformLabel(context, platform),
            subtitle: variant == null
                ? l10n.desktopBuild
                : variantLabel(context, variant),
            trailingLabel: l10n.openOnWeb,
            trailingIcon: Icons.open_in_new_rounded,
            onTap: () => openExternalLink(
              context,
              url: '${AppConfig.websiteUrl}/app/${app.id}',
              title: l10n.openStorePageTitle,
              icon: Icons.language_rounded,
            ),
          ),
        );
      }
    }

    if (rows.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(l10n.availableOn),
        const SizedBox(height: 10),
        Material(
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: scheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
                rows[i],
              ],
            ],
          ),
        ),
      ],
    );
  }

  IconData _platformIcon(String platform) {
    switch (platform) {
      case 'windows':
        return Icons.desktop_windows_rounded;
      case 'macos':
        return Icons.laptop_mac_rounded;
      case 'linux':
        return Icons.terminal_rounded;
      default:
        return Icons.devices_other_rounded;
    }
  }
}

class _Downloads extends ConsumerWidget {
  const _Downloads({required this.app});

  final StoreApp app;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(l10n.downloads),
        const SizedBox(height: 10),
        Material(
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: scheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < app.variants.length; i++) ...[
                if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
                _PlatformTile(
                  icon: _variantIcon(app.variants[i]),
                  title: variantLabel(context, app.variants[i]),
                  subtitle: formatBytes(app.variants[i].sizeBytes),
                  trailingLabel: l10n.download,
                  trailingIcon: Icons.download_rounded,
                  onTap: () async {
                    final variant = app.variants[i];
                    final confirmed = await confirmExternalLink(
                      context,
                      url: variant.url,
                      title: l10n.openDownloadTitle(app.name),
                      subtitle: l10n.downloadLinkBody,
                      icon: Icons.download_rounded,
                    );
                    if (!confirmed || !context.mounted) return;
                    await ref
                        .read(installControllerProvider.notifier)
                        .downloadInBrowser(app, variant: variant);
                  },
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

class _PlatformTile extends StatelessWidget {
  const _PlatformTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailingLabel,
    this.trailingIcon = Icons.chevron_right_rounded,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? trailingLabel;
  final IconData trailingIcon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 19, color: scheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            if (trailingLabel != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      trailingLabel!,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(trailingIcon, size: 14, color: scheme.primary),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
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
      child: Material(
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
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

void _openImagePreview(
  BuildContext context,
  String url, {
  required double aspectRatio,
}) {
  final scheme = Theme.of(context).colorScheme;
  final palette = Theme.of(context).extension<AppPalette>()!;
  final maxImageHeight = MediaQuery.sizeOf(context).height * 0.62;
  showDialog<void>(
    context: context,
    barrierColor: palette.viewerBackground.withValues(alpha: 0.88),
    builder: (context) {
      return Dialog(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxImageHeight),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AspectRatio(
                      aspectRatio: aspectRatio,
                      child: ColoredBox(
                        color: scheme.surfaceContainerHigh,
                        child: CachedNetworkImage(
                          imageUrl: url,
                          fit: BoxFit.contain,
                          memCacheWidth: 1200,
                          placeholder: (context, value) => const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          errorWidget: (context, value, error) => Icon(
                            Icons.broken_image_outlined,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(context.l10n.close),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void _openImageViewer(
  BuildContext context,
  List<String> urls,
  int initialIndex,
) {
  if (urls.isEmpty) return;
  showDialog<void>(
    context: context,
    barrierColor: Theme.of(context).extension<AppPalette>()!.viewerBackground,
    builder: (context) => _ImageViewer(urls: urls, initialIndex: initialIndex),
  );
}

class _ImageViewer extends StatefulWidget {
  const _ImageViewer({required this.urls, required this.initialIndex});

  final List<String> urls;
  final int initialIndex;

  @override
  State<_ImageViewer> createState() => _ImageViewerState();
}

class _ImageViewerState extends State<_ImageViewer> {
  late final PageController _controller = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;

  bool get _hasMultiple => widget.urls.length > 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _step(int delta) {
    final next = (_index + delta).clamp(0, widget.urls.length - 1);
    if (next == _index) return;
    _controller.animateToPage(
      next,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<AppPalette>()!;
    return Dialog(
      backgroundColor: palette.viewerBackground,
      insetPadding: EdgeInsets.zero,
      child: CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _step(-1),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () => _step(1),
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              Navigator.of(context).pop(),
        },
        child: Focus(
          autofocus: true,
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
              if (_hasMultiple && _index > 0)
                _ViewerArrow(
                  alignment: Alignment.centerLeft,
                  icon: Icons.chevron_left_rounded,
                  tooltip: context.l10n.previousImage,
                  onPressed: () => _step(-1),
                ),
              if (_hasMultiple && _index < widget.urls.length - 1)
                _ViewerArrow(
                  alignment: Alignment.centerRight,
                  icon: Icons.chevron_right_rounded,
                  tooltip: context.l10n.nextImage,
                  onPressed: () => _step(1),
                ),
              Positioned(
                top: 14,
                right: 14,
                child: SafeArea(
                  child: Row(
                    children: [
                      if (_hasMultiple)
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
        ),
      ),
    );
  }
}

class _ViewerArrow extends StatelessWidget {
  const _ViewerArrow({
    required this.alignment,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final Alignment alignment;
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<AppPalette>()!;
    return Align(
      alignment: alignment,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: IconButton(
          tooltip: tooltip,
          onPressed: onPressed,
          icon: Icon(icon),
          color: palette.viewerForeground,
          style: IconButton.styleFrom(
            backgroundColor: palette.overlayCircle,
            minimumSize: const Size(42, 42),
          ),
        ),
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
