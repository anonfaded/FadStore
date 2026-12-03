import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/extensions/l10n.dart';
import '../features/account/presentation/account_screen.dart';
import '../features/app_detail/presentation/app_detail_screen.dart';
import '../features/onboarding/presentation/onboarding_providers.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import 'page_transitions.dart';
import '../features/catalog/presentation/home_screen.dart';
import '../features/library/presentation/library_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/shell/presentation/app_shell.dart';
import '../features/updates/presentation/updates_screen.dart';
import '../shared/widgets/back_to_home.dart';
import '../shared/widgets/swipe_back.dart';
import '../shared/widgets/states.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final onboardingDone = ref.watch(onboardingCompletedProvider);
  return _buildRouter(onboardingDone: onboardingDone);
});

GoRouter _buildRouter({required bool onboardingDone}) {
  return GoRouter(
    initialLocation: (kIsWeb || onboardingDone) ? '/' : '/onboarding',
    redirect: (context, state) {
      final atOnboarding = state.matchedLocation == '/onboarding';
      final replay = state.uri.queryParameters['replay'] == '1';
      if (kIsWeb && atOnboarding) return '/';
      if (!kIsWeb && !onboardingDone && !atOnboarding) return '/onboarding';
      if (!kIsWeb && onboardingDone && atOnboarding && !replay) return '/';
      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                name: 'store',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/updates',
                name: 'updates',
                builder: (context, state) =>
                    const BackToHome(child: UpdatesScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/library',
                name: 'library',
                builder: (context, state) =>
                    const BackToHome(child: LibraryScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/account',
                name: 'account',
                builder: (context, state) =>
                    const BackToHome(child: AccountScreen()),
                routes: [
                  GoRoute(
                    path: 'settings',
                    name: 'settings',
                    builder: (context, state) =>
                        const SwipeBack(child: SettingsScreen()),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/settings',
        redirect: (context, state) => '/account/settings',
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => OnboardingScreen(
          replay: state.uri.queryParameters['replay'] == '1',
        ),
      ),
      GoRoute(
        path: '/app/:id',
        name: 'app',
        pageBuilder: (context, state) {
          return fadeSlidePage(
            state: state,
            child: AppDetailScreen(appId: state.pathParameters['id'] ?? ''),
          );
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: EmptyState(
        icon: Icons.explore_off_rounded,
        title: context.l10n.pageNotFound,
        message: state.uri.toString(),
        action: FilledButton(
          onPressed: () => context.go('/'),
          child: Text(context.l10n.backToStore),
        ),
      ),
    ),
  );
}
