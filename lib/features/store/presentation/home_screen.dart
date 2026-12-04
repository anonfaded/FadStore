import 'package:animations/animations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/design_tokens.dart';
import '../../../core/config/app_config.dart';
import '../../../app/transitions.dart';
import '../../../core/extensions/l10n.dart';
import '../../../shared/widgets/app_icon.dart';
import '../../../shared/widgets/brand_mark.dart';
import '../../../shared/widgets/motion.dart';
import '../../../shared/widgets/site_footer.dart';
import '../../../shared/widgets/states.dart';
import '../domain/store_models.dart';
import 'platform_labels.dart';
import 'store_providers.dart';
import 'teaser_home.dart';
import 'widgets/app_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _searchOpen = false;
  DateTime? _lastBack;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _openSearch() {
    setState(() => _searchOpen = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
  }

  void _closeSearch() {
    _searchController.clear();
    _searchFocus.unfocus();
    ref.read(storeSearchProvider.notifier).clear();
    setState(() {
      _searchOpen = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb && AppConfig.isTeaser) {
      return const TeaserHome();
    }
    final store = ref.watch(storeProvider);

    return PopScope(
      canPop: kIsWeb,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !kIsWeb) _handleBack(context);
      },
      child: PageTransitionSwitcher(
        duration: AppMotion.duration(context, AppMotion.normal),
        transitionBuilder: fadeThroughTransition,
        child: store.when(
          skipLoadingOnRefresh: true,
          skipLoadingOnReload: true,
          loading: () => const _HomeSkeleton(key: ValueKey('home-loading')),
          error: (error, stack) => ErrorState(
            key: const ValueKey('home-error'),
            message: error.toString().replaceFirst('StoreException: ', ''),
            onRetry: () => ref.read(storeProvider.notifier).refresh(),
          ),
          data: (snapshot) {
            return KeyedSubtree(
              key: const ValueKey('home-data'),
              child: _buildStore(context, snapshot),
            );
          },
        ),
      ),
    );
  }

  void _handleBack(BuildContext context) {
    if (_searchOpen) {
      _closeSearch();
      return;
    }
    final now = DateTime.now();
    if (_lastBack != null &&
        now.difference(_lastBack!) < const Duration(seconds: 2)) {
      SystemNavigator.pop();
      return;
    }
    _lastBack = now;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.exitConfirm)));
  }

  Widget _buildStore(BuildContext context, StoreSnapshot snapshot) {
    final query = ref.watch(storeSearchProvider);
    final platformFilter = ref.watch(storePlatformProvider);
    final categoryFilter = ref.watch(storeCategoryProvider);
    if (snapshot.store.maintenance) {
      return _Maintenance(snapshot: snapshot);
    }

    final apps = snapshot.apps;
    const platformOrder = ['android', 'ios', 'windows', 'macos', 'linux'];
    final availablePlatforms = platformOrder
        .where(
          (platform) => apps.any((app) => app.platforms.contains(platform)),
        )
        .toList(growable: false);
    final selectedPlatform =
        platformFilter != null && availablePlatforms.contains(platformFilter)
        ? platformFilter
        : null;

    final platformApps = selectedPlatform == null
        ? apps
        : apps
              .where((app) => app.platforms.contains(selectedPlatform))
              .toList(growable: false);

    final selectedCategory = categoryFilter;
    final categoryValues = <String>{};
    for (final app in platformApps) {
      if (app.category.trim().isNotEmpty) categoryValues.add(app.category);
    }
    final sortedCategories = categoryValues.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    final filtered = platformApps
        .where((app) {
          if (selectedCategory != null &&
              app.category.toLowerCase() != selectedCategory.toLowerCase()) {
            return false;
          }
          final needle = query.trim().toLowerCase();
          if (needle.isEmpty) return true;
          return app.name.toLowerCase().contains(needle) ||
              app.summary.toLowerCase().contains(needle) ||
              app.description.toLowerCase().contains(needle) ||
              app.category.toLowerCase().contains(needle);
        })
        .toList(growable: false);

    final featured = _featuredApp(platformApps);

    return RefreshIndicator(
      onRefresh: () => ref.read(storeProvider.notifier).refresh(),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: _PageWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: kIsWeb ? 24 : 18),
                  if (kIsWeb)
                    _StoreIntro(
                      isRefreshing: ref.watch(storeRefreshingProvider),
                      onRefresh: () =>
                          ref.read(storeProvider.notifier).refresh(),
                    )
                  else
                    _Header(
                      isRefreshing: ref.watch(storeRefreshingProvider),
                      showBrand: true,
                      availablePlatforms: availablePlatforms,
                      selectedPlatform: selectedPlatform,
                      onPlatformSelected: (value) {
                        ref.read(storePlatformProvider.notifier).set(value);
                        final category = ref.read(storeCategoryProvider);
                        if (category != null) {
                          final nextApps = value == null
                              ? apps
                              : apps.where(
                                  (app) => app.platforms.contains(value),
                                );
                          if (!nextApps.any(
                            (app) => app.category == category,
                          )) {
                            ref.read(storeCategoryProvider.notifier).set(null);
                          }
                        }
                      },
                      searchOpen: _searchOpen,
                      searchController: _searchController,
                      searchFocus: _searchFocus,
                      onSearch: _openSearch,
                      onCloseSearch: _closeSearch,
                      onQueryChanged: ref
                          .read(storeSearchProvider.notifier)
                          .update,
                      onRefresh: () =>
                          ref.read(storeProvider.notifier).refresh(),
                    ),
                  if (kIsWeb && AppConfig.isTeaser) ...[
                    const SizedBox(height: 12),
                    const _TeaserNotice(),
                  ],
                  if (snapshot.isOffline) ...[
                    const SizedBox(height: 14),
                    const _OfflineBadge(),
                  ],
                  AnimatedSize(
                    duration: AppMotion.duration(context, AppMotion.normal),
                    curve: AppMotion.emphasizedCurve,
                    alignment: Alignment.topCenter,
                    child:
                        _searchOpen ||
                            query.trim().isNotEmpty ||
                            featured == null
                        ? const SizedBox(width: double.infinity)
                        : Padding(
                            padding: const EdgeInsets.only(top: 18),
                            child: _Featured(
                              app: featured,
                              onTap: () => context.push('/app/${featured.id}'),
                            ),
                          ),
                  ),
                  if (!kIsWeb && sortedCategories.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _CategoryChip(
                            label: context.l10n.all,
                            icon: Icons.apps_rounded,
                            selected: selectedCategory == null,
                            onSelected: () => ref
                                .read(storeCategoryProvider.notifier)
                                .set(null),
                          ),
                          for (final category in sortedCategories) ...[
                            const SizedBox(width: 8),
                            _CategoryChip(
                              label: category,
                              icon: categoryIcon(category),
                              selected: selectedCategory == category,
                              onSelected: () => ref
                                  .read(storeCategoryProvider.notifier)
                                  .set(category),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          query.trim().isEmpty
                              ? context.l10n.allApps
                              : context.l10n.searchResults,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      Text(
                        context.l10n.appsCount(filtered.length),
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (filtered.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 56),
                      child: EmptyState(
                        icon: Icons.search_off_rounded,
                        title: query.trim().isNotEmpty
                            ? context.l10n.noAppsMatch
                            : selectedCategory != null
                            ? context.l10n.noAppsInCategory
                            : context.l10n.noAppsMatch,
                        message: query.trim().isNotEmpty
                            ? context.l10n.noAppsMatchBody
                            : selectedCategory != null
                            ? context.l10n.noAppsInCategoryBody
                            : context.l10n.noAppsMatchBody,
                      ),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 640 ? 2 : 1;
                        final cardWidth =
                            (constraints.maxWidth - (columns - 1) * 12) /
                            columns;
                        final extent = cardWidth < 440 ? 200.0 : 150.0;
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filtered.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                mainAxisExtent: extent,
                              ),
                          itemBuilder: (context, index) {
                            final app = filtered[index];
                            return AppCard(
                              app: app,
                              onTap: () => context.push('/app/${app.id}'),
                            );
                          },
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
          if (kIsWeb) const SliverToBoxAdapter(child: SizedBox(height: 56)),
          if (kIsWeb)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: const SiteFooter(),
              ),
            )
          else
            const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ),
    );
  }

  StoreApp? _featuredApp(List<StoreApp> apps) {
    if (apps.isEmpty) return null;
    for (final app in apps) {
      if (app.bannerUrl != null) return app;
    }
    return apps.first;
  }
}

class _StoreIntro extends StatelessWidget {
  const _StoreIntro({required this.isRefreshing, required this.onRefresh});

  final bool isRefreshing;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.navStore,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                context.l10n.storeIntro,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: scheme.onSurface, height: 1.45),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        IconButton(
          tooltip: context.l10n.refreshStore,
          onPressed: isRefreshing ? null : onRefresh,
          icon: isRefreshing
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh_rounded),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.isRefreshing,
    required this.showBrand,
    required this.availablePlatforms,
    required this.selectedPlatform,
    required this.onPlatformSelected,
    required this.searchOpen,
    required this.searchController,
    required this.searchFocus,
    required this.onSearch,
    required this.onCloseSearch,
    required this.onQueryChanged,
    required this.onRefresh,
  });

  final bool isRefreshing;
  final bool showBrand;
  final List<String> availablePlatforms;
  final String? selectedPlatform;
  final ValueChanged<String?> onPlatformSelected;
  final bool searchOpen;
  final TextEditingController searchController;
  final FocusNode searchFocus;
  final VoidCallback onSearch;
  final VoidCallback onCloseSearch;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: showBrand ? 64 : 52,
      child: AnimatedSwitcher(
        duration: AppMotion.duration(context, AppMotion.normal),
        switchInCurve: AppMotion.emphasizedCurve,
        switchOutCurve: AppMotion.curve,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1).animate(animation),
              alignment: Alignment.centerRight,
              child: child,
            ),
          );
        },
        child: searchOpen
            ? TextField(
                key: const ValueKey('search-field'),
                controller: searchController,
                focusNode: searchFocus,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onChanged: onQueryChanged,
                decoration: InputDecoration(
                  hintText: context.l10n.searchApps,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: IconButton(
                    tooltip: context.l10n.close,
                    onPressed: onCloseSearch,
                    icon: const Icon(Icons.close_rounded),
                  ),
                  filled: true,
                  fillColor: scheme.surfaceContainerLow,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: scheme.outlineVariant),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: scheme.outlineVariant),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: scheme.primary, width: 1.4),
                  ),
                ),
              )
            : Row(
                key: const ValueKey('normal-header'),
                children: [
                  if (showBrand) ...[
                    const BrandMark(size: 42),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            context.l10n.appTitle,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          _PlatformMenu(
                            available: availablePlatforms,
                            selected: selectedPlatform,
                            onSelected: onPlatformSelected,
                          ),
                        ],
                      ),
                    ),
                  ] else
                    Expanded(
                      child: Text(
                        context.l10n.navStore,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                  IconButton(
                    tooltip: context.l10n.searchApps,
                    onPressed: onSearch,
                    icon: const Icon(Icons.search_rounded),
                  ),
                  IconButton(
                    tooltip: context.l10n.refreshStore,
                    onPressed: isRefreshing ? null : onRefresh,
                    icon: isRefreshing
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
      ),
    );
  }
}

class _TeaserNotice extends StatelessWidget {
  const _TeaserNotice();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.32)),
      ),
      child: Row(
        children: [
          Icon(Icons.rocket_launch_rounded, size: 18, color: scheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.l10n.teaserNotice,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurface, height: 1.4),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              context.l10n.teaserLabel,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.onPrimary,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OfflineBadge extends ConsumerWidget {
  const _OfflineBadge();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final refreshing = ref.watch(storeRefreshingProvider);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.sync_problem_rounded,
            size: 14,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              context.l10n.offlineStore,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 2),
          TextButton(
            onPressed: refreshing
                ? null
                : () => ref.read(storeProvider.notifier).refresh(),
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              minimumSize: const Size(0, 32),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: refreshing
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(context.l10n.retry),
          ),
        ],
      ),
    );
  }
}

class _Featured extends StatelessWidget {
  const _Featured({required this.app, required this.onTap});

  final StoreApp app;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<AppPalette>()!;
    return HoverLift(
      scale: 1.006,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 236,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppBanner(app: app, height: 236, radius: AppRadius.xl),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        palette.overlayTop,
                        palette.overlayMid,
                        palette.overlayBottom,
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 18,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: palette.brand,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                context.l10n.featured.toUpperCase(),
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: palette.onOverlay,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1,
                                    ),
                              ),
                            ),
                            const SizedBox(height: 9),
                            Text(
                              app.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(color: palette.onOverlay),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              app.summary.isEmpty
                                  ? app.description
                                  : app.summary,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: palette.onOverlayMuted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: palette.overlayCircle,
                          shape: BoxShape.circle,
                          border: Border.all(color: palette.overlayBorder),
                        ),
                        child: Icon(
                          Icons.chevron_right_rounded,
                          color: palette.onOverlay,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlatformMenu extends StatelessWidget {
  const _PlatformMenu({
    required this.available,
    required this.selected,
    required this.onSelected,
  });

  static const String _allValue = '__all_platforms__';

  final List<String> available;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final label = selected == null
        ? l10n.allPlatforms
        : platformLabel(context, selected!);
    final icon = selected == null
        ? Icons.devices_rounded
        : platformIcon(selected!);

    return PopupMenuButton<String>(
      tooltip: l10n.allPlatforms,
      onSelected: (value) => onSelected(value == _allValue ? null : value),
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          value: _allValue,
          child: Row(
            children: [
              const Icon(Icons.devices_rounded, size: 18),
              const SizedBox(width: 10),
              Text(l10n.allPlatforms),
              if (selected == null) ...[
                const Spacer(),
                Icon(Icons.check_rounded, size: 18, color: scheme.primary),
              ],
            ],
          ),
        ),
        for (final platform in available)
          PopupMenuItem<String>(
            value: platform,
            child: Row(
              children: [
                Icon(platformIcon(platform), size: 18),
                const SizedBox(width: 10),
                Text(platformLabel(context, platform)),
                if (selected == platform) ...[
                  const Spacer(),
                  Icon(Icons.check_rounded, size: 18, color: scheme.primary),
                ],
              ],
            ),
          ),
      ],
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: scheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 16,
            color: scheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ChoiceChip(
      avatar: icon == null
          ? null
          : Icon(
              icon,
              size: 14,
              color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
            ),
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: scheme.primary,
      side: BorderSide(
        color: selected ? scheme.primary : scheme.outlineVariant,
      ),
      labelStyle: TextStyle(
        color: selected ? scheme.onPrimary : scheme.onSurface,
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      visualDensity: VisualDensity.compact,
      onSelected: (_) => onSelected(),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 36),
      children: [
        _PageWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 18),
              const Row(
                children: [
                  ShimmerBox(width: 42, height: 42, radius: 12),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShimmerBox(width: 140, height: 18),
                        SizedBox(height: 8),
                        ShimmerBox(width: 220, height: 12),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const ShimmerBox(height: 236, radius: 24),
              const SizedBox(height: 22),
              const ShimmerBox(height: 52, radius: 16),
              const SizedBox(height: 14),
              const Row(
                children: [
                  ShimmerBox(width: 110, height: 34, radius: 99),
                  SizedBox(width: 8),
                  ShimmerBox(width: 90, height: 34, radius: 99),
                  SizedBox(width: 8),
                  ShimmerBox(width: 90, height: 34, radius: 99),
                ],
              ),
              const SizedBox(height: 22),
              const ShimmerBox(width: 120, height: 20),
              const SizedBox(height: 12),
              for (var i = 0; i < 4; i++)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      ShimmerBox(width: 64, height: 64, radius: 16),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ShimmerBox(width: 160, height: 16),
                            SizedBox(height: 8),
                            ShimmerBox(height: 12),
                            SizedBox(height: 6),
                            ShimmerBox(width: 220, height: 12),
                          ],
                        ),
                      ),
                      SizedBox(width: 12),
                      ShimmerBox(width: 92, height: 36, radius: 99),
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

class _Maintenance extends ConsumerWidget {
  const _Maintenance({required this.snapshot});

  final StoreSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () => ref.read(storeProvider.notifier).refresh(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.sizeOf(context).height * 0.12),
          _PageWidth(
            child: EmptyState(
              icon: Icons.construction_rounded,
              title: context.l10n.maintenanceTitle,
              message: snapshot.store.message.isEmpty
                  ? context.l10n.maintenanceBody
                  : snapshot.store.message,
              action: FilledButton.icon(
                onPressed: () => ref.read(storeProvider.notifier).refresh(),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(context.l10n.checkAgain),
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
            constraints: const BoxConstraints(maxWidth: 1180),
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
