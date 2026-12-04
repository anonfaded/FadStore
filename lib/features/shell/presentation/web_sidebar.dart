import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/extensions/l10n.dart';
import '../../../shared/sheets/get_app_sheet.dart';
import '../../../shared/widgets/app_qr_code.dart';
import '../../../shared/widgets/brand_mark.dart';
import '../../../shared/widgets/motion.dart';
import '../../store/domain/store_models.dart';
import '../../store/presentation/platform_labels.dart';
import '../../store/presentation/store_providers.dart';

/// Desktop web sidebar: brand, platform menu, search, category chips and QR.
class WebSidebar extends ConsumerStatefulWidget {
  const WebSidebar({super.key});

  @override
  ConsumerState<WebSidebar> createState() => _WebSidebarState();
}

class _WebSidebarState extends ConsumerState<WebSidebar> {
  static const String _all = '__all_platforms__';

  late final TextEditingController _searchController;
  final FocusNode _searchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(storeSearchProvider),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _goHome() {
    _searchController.clear();
    ref.read(storeSearchProvider.notifier).clear();
    ref.read(storeCategoryProvider.notifier).set(null);
    ref.read(storePlatformProvider.notifier).set(null);
    context.go('/');
  }

  void _selectPlatform(String? platform) {
    ref.read(storePlatformProvider.notifier).set(platform);
    final selected = ref.read(storeCategoryProvider);
    if (selected != null) {
      final apps = ref.read(storeProvider).value?.apps ?? const <StoreApp>[];
      final stillAvailable = apps.any(
        (app) =>
            (platform == null || app.platforms.contains(platform)) &&
            app.category == selected,
      );
      if (!stillAvailable) {
        ref.read(storeCategoryProvider.notifier).set(null);
      }
    }
  }

  void _selectCategory(String? category) {
    ref.read(storeCategoryProvider.notifier).set(category);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final apps = AppConfig.isTeaser
        ? const <StoreApp>[]
        : (ref.watch(storeProvider).value?.apps ?? const <StoreApp>[]);
    final query = ref.watch(storeSearchProvider);
    final platformFilter = ref.watch(storePlatformProvider);
    final categoryFilter = ref.watch(storeCategoryProvider);
    final onAccount = GoRouterState.of(context).matchedLocation
        .startsWith('/account');
    final onStore = GoRouterState.of(context).uri.path == '/';

    const platformOrder = ['android', 'ios', 'windows', 'macos', 'linux'];
    final platforms = platformOrder
        .where(
          (platform) => apps.any((app) => app.platforms.contains(platform)),
        )
        .toList(growable: false);

    final categories = <String>{};
    final platformApps = platformFilter == null
        ? apps
        : apps
              .where((app) => app.platforms.contains(platformFilter))
              .toList(growable: false);
    for (final app in platformApps) {
      if (app.category.trim().isNotEmpty) categories.add(app.category);
    }
    final sortedCategories = categories.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    final platformLabelText = platformFilter == null
        ? l10n.allPlatforms
        : l10n.forPlatform(platformLabel(context, platformFilter));

    ref.listen<String>(storeSearchProvider, (previous, next) {
      if (_searchController.text != next) {
        _searchController.value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: next.length),
        );
      }
    });

    return KeyedSubtree(
      child: Container(
        width: 252,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          border: Border(right: BorderSide(color: scheme.outlineVariant)),
        ),
        child: SafeArea(
          right: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          InkWell(
                            onTap: _goHome,
                            borderRadius: BorderRadius.circular(10),
                            child: const Padding(
                              padding: EdgeInsets.all(2),
                              child: BrandMark(size: 38),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.appTitle,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 1),
                                PopupMenuButton<String>(
                                  tooltip: l10n.allPlatforms,
                                  onSelected: (value) => _selectPlatform(
                                    value == _all ? null : value,
                                  ),
                                  itemBuilder: (context) => [
                                    PopupMenuItem<String>(
                                      value: _all,
                                      child: _PlatformRow(
                                        icon: Icons.devices_rounded,
                                        label: l10n.allPlatforms,
                                        selected: platformFilter == null,
                                      ),
                                    ),
                                    for (final platform in platforms)
                                      PopupMenuItem<String>(
                                        value: platform,
                                        child: _PlatformRow(
                                          icon: platformIcon(platform),
                                          label: platformLabel(
                                            context,
                                            platform,
                                          ),
                                          selected: platformFilter == platform,
                                        ),
                                      ),
                                  ],
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        platformFilter == null
                                            ? Icons.devices_rounded
                                            : platformIcon(platformFilter),
                                        size: 14,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          platformLabelText,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelMedium
                                              ?.copyWith(
                                                color: scheme.onSurfaceVariant,
                                              ),
                                        ),
                                      ),
                                      Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        size: 16,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 40,
                        child: TextField(
                          controller: _searchController,
                          focusNode: _searchFocus,
                          textInputAction: TextInputAction.search,
                          onChanged: ref
                              .read(storeSearchProvider.notifier)
                              .update,
                          decoration: InputDecoration(
                            hintText: l10n.searchApps,
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              size: 20,
                            ),
                            prefixIconConstraints: const BoxConstraints(
                              minWidth: 38,
                              minHeight: 40,
                            ),
                            suffixIcon: query.trim().isEmpty
                                ? null
                                : IconButton(
                                    tooltip: l10n.close,
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () {
                                      _searchController.clear();
                                      ref
                                          .read(storeSearchProvider.notifier)
                                          .clear();
                                    },
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                    ),
                                  ),
                            filled: true,
                            fillColor: scheme.surfaceContainerLow,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 8,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: scheme.outlineVariant,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: scheme.outlineVariant,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: scheme.primary,
                                width: 1.4,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.categories.toUpperCase(),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _SidebarChip(
                            label: l10n.all,
                            icon: Icons.apps_rounded,
                            selected: categoryFilter == null,
                            onTap: () => _selectCategory(null),
                          ),
                          for (final category in sortedCategories)
                            _SidebarChip(
                              label: category,
                              icon: categoryIcon(category),
                              selected: categoryFilter == category,
                              onTap: () => _selectCategory(category),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: _SidebarButton(
                        icon: Icons.storefront_rounded,
                        label: l10n.navStore,
                        selected: onStore,
                        onTap: _goHome,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SidebarButton(
                        icon: Icons.person_rounded,
                        label: l10n.accountTitle,
                        selected: onAccount,
                        onTap: () => context.go('/account'),
                      ),
                    ),
                  ],
                ),
              ),
              if (!AppConfig.isTeaser)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: const _GetAppCard(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlatformRow extends StatelessWidget {
  const _PlatformRow({
    required this.icon,
    required this.label,
    required this.selected,
  });

  final IconData icon;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: scheme.onSurface),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: scheme.onSurface,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
        if (selected)
          Icon(Icons.check_rounded, size: 18, color: scheme.primary),
      ],
    );
  }
}

class _SidebarButton extends StatelessWidget {
  const _SidebarButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(
        icon,
        size: 18,
        color: selected ? scheme.primary : scheme.onSurfaceVariant,
      ),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      style: TextButton.styleFrom(
        backgroundColor: selected
            ? scheme.surfaceContainerHigh
            : Colors.transparent,
        foregroundColor: scheme.onSurface,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        minimumSize: const Size(0, 40),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        alignment: Alignment.center,
      ),
    );
  }
}

class _SidebarChip extends StatelessWidget {
  const _SidebarChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.primary : scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: selected ? scheme.onPrimary : scheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GetAppCard extends StatelessWidget {
  const _GetAppCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    return HoverLift(
      scale: 1.01,
      child: Material(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => showGetAppSheet(context),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              border: Border.all(color: scheme.outlineVariant),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.android_rounded,
                      size: 18,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.getAppCardTitle,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.scanQr,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 10),
                Center(child: AppQrCode(size: 160)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.download_rounded,
                      size: 15,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      l10n.downloadApp,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
