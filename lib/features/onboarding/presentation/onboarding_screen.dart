import 'package:animations/animations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/design_tokens.dart';
import '../../../app/transitions.dart';
import '../../../core/config/app_config.dart';
import '../../../core/extensions/l10n.dart';
import '../../../core/platform/notification_permission_service.dart';
import '../../../core/platform/platform_providers.dart';
import '../../../shared/links/external_link_dialog.dart';
import '../../../shared/widgets/brand_mark.dart';
import '../../../shared/widgets/motion.dart';
import '../../catalog/presentation/platform_labels.dart';
import 'onboarding_providers.dart';
import 'onboarding_visuals.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.replay = false});

  final bool replay;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen>
    with WidgetsBindingObserver {
  static const int _pageCount = 3;

  int _page = 0;
  bool _forward = true;
  bool _notificationsGranted = false;
  bool _notificationsBlocked = false;
  bool _installsGranted = false;
  bool _permissionBusy = false;
  bool _accepted = false;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshPermissions();
  }

  Future<void> _refreshPermissions() async {
    if (!_isAndroid) return;
    final bridge = ref.read(packageBridgeProvider);
    final permissions = ref.read(notificationPermissionProvider);
    final notifications = await permissions.status();
    final installs = await bridge.canInstallPackages();
    if (!mounted) return;
    setState(() {
      _notificationsGranted =
          notifications == NotificationPermissionState.granted;
      _notificationsBlocked =
          notifications == NotificationPermissionState.blocked;
      _installsGranted = installs;
    });
  }

  Future<void> _requestNotifications() async {
    if (_permissionBusy) return;
    setState(() => _permissionBusy = true);
    final permissions = ref.read(notificationPermissionProvider);
    final status = await permissions.request();
    if (status == NotificationPermissionState.blocked) {
      await permissions.openSettings();
    }
    await _refreshPermissions();
    if (mounted) setState(() => _permissionBusy = false);
  }

  Future<void> _enableInstalls() async {
    if (_permissionBusy) return;
    setState(() => _permissionBusy = true);
    await ref.read(packageBridgeProvider).openInstallSettings();
    await _refreshPermissions();
    if (mounted) setState(() => _permissionBusy = false);
  }

  Future<void> _finish() async {
    if (widget.replay) {
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/');
      }
      return;
    }
    await ref.read(onboardingCompletedProvider.notifier).complete();
  }

  void _goTo(int page) {
    if (page == _page) return;
    setState(() {
      _forward = page > _page;
      _page = page;
    });
  }

  Future<void> _next() async {
    if (_page == _pageCount - 1) {
      await HapticFeedback.lightImpact();
      await _finish();
      return;
    }
    await HapticFeedback.selectionClick();
    _goTo(_page + 1);
  }

  Future<void> _back() async {
    if (_page == 0) return;
    await HapticFeedback.selectionClick();
    _goTo(_page - 1);
  }

  void _swipeForward() {
    if (_page == _pageCount - 1) return;
    HapticFeedback.selectionClick();
    _goTo(_page + 1);
  }

  void _swipeBack() {
    if (_page == 0) return;
    HapticFeedback.selectionClick();
    _goTo(_page - 1);
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _page == _pageCount - 1;
    final page = switch (_page) {
      0 => const _CatalogPage(),
      1 => const _PrivacyPage(),
      _ => _ReadyPage(
        isAndroid: _isAndroid,
        notificationsGranted: _notificationsGranted,
        notificationsBlocked: _notificationsBlocked,
        installsGranted: _installsGranted,
        busy: _permissionBusy,
        onNotifications: _requestNotifications,
        onInstalls: _enableInstalls,
      ),
    };

    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  _Header(page: _page, total: _pageCount),
                  _StepProgress(page: _page, total: _pageCount),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onHorizontalDragEnd: (details) {
                        final velocity = details.primaryVelocity ?? 0;
                        if (velocity < -300) _swipeForward();
                        if (velocity > 300) _swipeBack();
                      },
                      child: PageTransitionSwitcher(
                        duration: AppMotion.duration(context, AppMotion.slow),
                        reverse: !_forward,
                        transitionBuilder: sharedAxisHorizontalTransition,
                        child: KeyedSubtree(key: ValueKey(_page), child: page),
                      ),
                    ),
                  ),
                  _Footer(
                    isLast: isLast,
                    showBack: _page > 0,
                    enabled: !isLast || _accepted,
                    consent: isLast
                        ? _ConsentRow(
                            value: _accepted,
                            onChanged: (value) =>
                                setState(() => _accepted = value ?? false),
                            onPrivacy: () => openExternalLink(
                              context,
                              url: AppConfig.privacyUrl,
                              title: context.l10n.openPrivacyTitle,
                              icon: Icons.privacy_tip_outlined,
                            ),
                            onTerms: () => openExternalLink(
                              context,
                              url: AppConfig.termsUrl,
                              title: context.l10n.openTermsTitle,
                              icon: Icons.description_outlined,
                            ),
                          )
                        : null,
                    onBack: _back,
                    onNext: _next,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.page, required this.total});

  final int page;
  final int total;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final step = (page + 1).toString().padLeft(2, '0');
    final count = total.toString().padLeft(2, '0');

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        children: [
          const BrandMark(size: 38),
          const SizedBox(width: 10),
          Text(l10n.appTitle, style: Theme.of(context).textTheme.titleLarge),
          const Spacer(),
          Semantics(
            label: l10n.onboardingStep(page + 1, total),
            child: ExcludeSemantics(
              child: AnimatedSwitcher(
                duration: AppMotion.duration(context, AppMotion.normal),
                switchInCurve: AppMotion.curve,
                child: Text(
                  '$step / $count',
                  key: ValueKey(page),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepProgress extends StatelessWidget {
  const _StepProgress({required this.page, required this.total});

  final int page;
  final int total;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Row(
        children: [
          for (var i = 0; i < total; i++)
            Expanded(
              child: AnimatedContainer(
                duration: AppMotion.duration(context, AppMotion.normal),
                curve: AppMotion.curve,
                height: 4,
                margin: EdgeInsets.only(right: i == total - 1 ? 0 : 6),
                decoration: BoxDecoration(
                  color: i <= page
                      ? scheme.primary
                      : scheme.onSurfaceVariant.withValues(alpha: 0.42),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CatalogPage extends StatelessWidget {
  const _CatalogPage();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _PageBody(
      children: [
        Center(
          child: PlatformOrbit(
            platforms: [
              (
                icon: Icons.android_rounded,
                label: platformLabel(context, 'android'),
              ),
              (
                icon: Icons.desktop_windows_rounded,
                label: platformLabel(context, 'windows'),
              ),
              (
                icon: Icons.terminal_rounded,
                label: platformLabel(context, 'linux'),
              ),
              (
                icon: Icons.laptop_mac_rounded,
                label: platformLabel(context, 'macos'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        Text(
          l10n.onboardingTitleOne,
          textAlign: TextAlign.center,
          style: _titleStyle(context),
        ),
        const SizedBox(height: 10),
        Text(
          kIsWeb ? l10n.onboardingBodyOneWeb : l10n.onboardingBodyOne,
          textAlign: TextAlign.center,
          style: _bodyStyle(context),
        ),
      ],
    );
  }
}

class _PrivacyPage extends StatelessWidget {
  const _PrivacyPage();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _PageBody(
      children: [
        PrivacyPanel(
          noTrackers: l10n.onboardingNoTrackers,
          noDataSharing: l10n.onboardingNoDataSharing,
          noAds: l10n.onboardingNoAds,
        ),
        const SizedBox(height: 28),
        Text(
          l10n.onboardingTitleTwo,
          textAlign: TextAlign.center,
          style: _titleStyle(context),
        ),
        const SizedBox(height: 10),
        Text(
          l10n.onboardingBodyTwo,
          textAlign: TextAlign.center,
          style: _bodyStyle(context),
        ),
      ],
    );
  }
}

class _ReadyPage extends StatelessWidget {
  const _ReadyPage({
    required this.isAndroid,
    required this.notificationsGranted,
    required this.notificationsBlocked,
    required this.installsGranted,
    required this.busy,
    required this.onNotifications,
    required this.onInstalls,
  });

  final bool isAndroid;
  final bool notificationsGranted;
  final bool notificationsBlocked;
  final bool installsGranted;
  final bool busy;
  final VoidCallback onNotifications;
  final VoidCallback onInstalls;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ready = !isAndroid || (notificationsGranted && installsGranted);
    final title = !isAndroid
        ? l10n.onboardingTitleWeb
        : ready
        ? l10n.onboardingTitleReady
        : l10n.onboardingTitleThree;
    final body = !isAndroid
        ? l10n.onboardingBodyWeb
        : ready
        ? l10n.onboardingBodyThreeReady
        : !notificationsGranted && !installsGranted
        ? l10n.onboardingBodyThree
        : installsGranted
        ? l10n.onboardingBodyNotificationsOnly
        : l10n.onboardingBodyInstallOnly;

    return _PageBody(
      children: [
        PageTransitionSwitcher(
          duration: AppMotion.duration(context, AppMotion.normal),
          transitionBuilder: fadeThroughTransition,
          child: ReadyCheck(key: ValueKey(ready), ready: ready),
        ),
        const SizedBox(height: 22),
        PageTransitionSwitcher(
          duration: AppMotion.duration(context, AppMotion.normal),
          transitionBuilder: fadeThroughTransition,
          child: SizedBox(
            key: ValueKey(ready),
            width: double.infinity,
            child: Column(
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: _titleStyle(context),
                ),
                const SizedBox(height: 10),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: _bodyStyle(context),
                ),
              ],
            ),
          ),
        ),
        if (isAndroid) ...[
          const SizedBox(height: 28),
          _PermissionCard(
            icon: Icons.notifications_active_rounded,
            title: l10n.onboardingNotifications,
            body: l10n.onboardingNotificationsBody,
            granted: notificationsGranted,
            actionLabel: notificationsBlocked
                ? l10n.onboardingOpenSettings
                : l10n.onboardingAllow,
            actionIcon: notificationsBlocked
                ? Icons.settings_rounded
                : Icons.chevron_right_rounded,
            onPressed: busy ? null : onNotifications,
          ),
          const SizedBox(height: 10),
          _PermissionCard(
            icon: Icons.install_mobile_rounded,
            title: l10n.onboardingInstalls,
            body: l10n.onboardingInstallsBody,
            granted: installsGranted,
            actionLabel: l10n.onboardingNext,
            actionIcon: Icons.chevron_right_rounded,
            onPressed: busy ? null : onInstalls,
          ),
        ],
      ],
    );
  }
}

class _PageBody extends StatelessWidget {
  const _PageBody({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        );
      },
    );
  }
}

TextStyle? _titleStyle(BuildContext context) {
  return Theme.of(context).textTheme.headlineMedium?.copyWith(
    fontSize: 30,
    height: 1.12,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.8,
  );
}

TextStyle? _bodyStyle(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  return Theme.of(context).textTheme.bodyLarge
      ?.copyWith(color: scheme.onSurfaceVariant, height: 1.5);
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.granted,
    required this.actionLabel,
    required this.actionIcon,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool granted;
  final String actionLabel;
  final IconData actionIcon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final success =
        Theme.of(context).extension<AppPalette>()?.success ?? scheme.primary;

    final status = PageTransitionSwitcher(
      duration: AppMotion.duration(context, AppMotion.normal),
      transitionBuilder: fadeThroughTransition,
      child: granted
          ? Row(
              key: const ValueKey('granted'),
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle_rounded, size: 15, color: success),
                const SizedBox(width: 4),
                Text(
                  context.l10n.onboardingGranted,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: success, fontWeight: FontWeight.w600),
                ),
              ],
            )
          : TextButton(
              key: const ValueKey('action'),
              onPressed: onPressed,
              style: TextButton.styleFrom(
                backgroundColor: scheme.surfaceContainerHigh,
                foregroundColor: scheme.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(actionLabel),
                  const SizedBox(width: 4),
                  Icon(actionIcon, size: 14),
                ],
              ),
            ),
    );

    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: granted
              ? success.withValues(alpha: 0.42)
              : scheme.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: granted ? null : onPressed,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: granted
                      ? success.withValues(alpha: 0.12)
                      : scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  icon,
                  size: 19,
                  color: granted ? success : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      body,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              status,
            ],
          ),
        ),
      ),
    );
  }
}

class _ConsentRow extends StatelessWidget {
  const _ConsentRow({
    required this.value,
    required this.onChanged,
    required this.onPrivacy,
    required this.onTerms,
  });

  final bool value;
  final ValueChanged<bool?> onChanged;
  final VoidCallback onPrivacy;
  final VoidCallback onTerms;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final style = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: scheme.onSurfaceVariant, height: 1.4);

    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 12, 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: value,
                onChanged: (_) => onChanged(!value),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                visualDensity: VisualDensity.compact,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 8),
                  child: Wrap(
                    spacing: 4,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(l10n.onboardingAgree, style: style),
                      _LegalLink(
                        label: l10n.onboardingPrivacyPolicy,
                        onTap: onPrivacy,
                      ),
                      Text(l10n.onboardingAnd, style: style),
                      _LegalLink(
                        label: l10n.onboardingTermsOfService,
                        onTap: onTerms,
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

class _LegalLink extends StatelessWidget {
  const _LegalLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 2),
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: scheme.primary.withValues(alpha: 0.5),
              height: 1.4,
            ),
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.isLast,
    required this.showBack,
    required this.enabled,
    required this.consent,
    required this.onBack,
    required this.onNext,
  });

  final bool isLast;
  final bool showBack;
  final bool enabled;
  final Widget? consent;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (consent != null) ...[consent!, const SizedBox(height: 10)],
          Row(
            children: [
              if (showBack) ...[
                SizedBox(
                  width: 52,
                  height: 52,
                  child: IconButton.outlined(
                    tooltip: context.l10n.back,
                    onPressed: onBack,
                    style: IconButton.styleFrom(
                      side: BorderSide(color: scheme.outlineVariant),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.chevron_left_rounded, size: 24),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: enabled ? onNext : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: scheme.primary,
                      foregroundColor: scheme.onPrimary,
                      disabledBackgroundColor: scheme.surfaceContainerHighest,
                      disabledForegroundColor: scheme.onSurfaceVariant,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          isLast
                              ? context.l10n.onboardingStart
                              : context.l10n.onboardingNext,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                fontSize: 14,
                                color: enabled
                                    ? scheme.onPrimary
                                    : scheme.onSurfaceVariant,
                              ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 22,
                          color: enabled
                              ? scheme.onPrimary
                              : scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
