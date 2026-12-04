import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/extensions/l10n.dart';
import '../../legal/presentation/web_consent.dart';
import '../../../shared/widgets/brand_mark.dart';
import '../../install/presentation/installed_providers.dart';
import '../../updates/presentation/updates_providers.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(installedAppsProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 900 && size.height >= 480;
    final extended = size.width >= 1200;
    final updatesCount = ref.watch(updatesCountProvider);
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    final railDestinations = [
      _railDestination(
        icon: Icons.storefront_outlined,
        selectedIcon: Icons.storefront_rounded,
        label: l10n.navStore,
      ),
      _railDestination(
        icon: Icons.system_update_alt_outlined,
        selectedIcon: Icons.system_update_alt_rounded,
        label: l10n.navUpdates,
        badge: updatesCount,
      ),
      _railDestination(
        icon: Icons.apps_outlined,
        selectedIcon: Icons.apps_rounded,
        label: l10n.navLibrary,
      ),
      _railDestination(
        icon: Icons.person_outline_rounded,
        selectedIcon: Icons.person_rounded,
        label: l10n.accountTitle,
      ),
    ];

    final scaffold = Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        bottom: false,
        child: wide
            ? Row(
                children: [
                  NavigationRail(
                    extended: extended,
                    minExtendedWidth: 224,
                    minWidth: 76,
                    groupAlignment: -0.82,
                    labelType: extended
                        ? NavigationRailLabelType.none
                        : NavigationRailLabelType.all,
                    selectedIndex: widget.navigationShell.currentIndex,
                    onDestinationSelected: _goBranch,
                    leading: Padding(
                      padding: EdgeInsets.fromLTRB(
                        extended ? 18 : 0,
                        18,
                        extended ? 18 : 0,
                        26,
                      ),
                      child: _Brand(extended: extended),
                    ),
                    destinations: railDestinations,
                  ),
                  VerticalDivider(width: 1, color: scheme.outlineVariant),
                  Expanded(child: widget.navigationShell),
                ],
              )
            : widget.navigationShell,
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: widget.navigationShell.currentIndex,
              onDestinationSelected: _goBranch,
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.storefront_outlined),
                  selectedIcon: const Icon(Icons.storefront_rounded),
                  label: l10n.navStore,
                ),
                NavigationDestination(
                  icon: _badge(
                    Icon(Icons.system_update_alt_outlined),
                    updatesCount,
                  ),
                  selectedIcon: _badge(
                    const Icon(Icons.system_update_alt_rounded),
                    updatesCount,
                  ),
                  label: l10n.navUpdates,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.apps_outlined),
                  selectedIcon: const Icon(Icons.apps_rounded),
                  label: l10n.navLibrary,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.person_outline_rounded),
                  selectedIcon: const Icon(Icons.person_rounded),
                  label: l10n.accountTitle,
                ),
              ],
            ),
    );

    if (!kIsWeb) return scaffold;
    return Stack(
      children: [
        scaffold,
        const Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: WebConsentBanner(),
        ),
      ],
    );
  }

  void _goBranch(int index) {
    if (kIsWeb && AppConfig.isTeaser && index != 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.teaserComingSoon)));
      return;
    }
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  NavigationRailDestination _railDestination({
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    int badge = 0,
  }) {
    return NavigationRailDestination(
      icon: _badge(Icon(icon), badge),
      selectedIcon: _badge(Icon(selectedIcon), badge),
      label: Text(label),
    );
  }

  Widget _badge(Widget child, int count) {
    if (count <= 0) return child;
    return Badge(label: Text('$count'), child: child);
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.extended});

  final bool extended;

  @override
  Widget build(BuildContext context) {
    const mark = BrandMark(size: 38);
    if (!extended) return mark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 10),
        Text(
          context.l10n.appTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }
}
