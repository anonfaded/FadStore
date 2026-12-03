import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/design_tokens.dart';
import '../../../core/config/app_config.dart';
import '../../../core/extensions/l10n.dart';
import '../../../core/providers/core_providers.dart';
import '../../../shared/links/external_link_dialog.dart';

final webConsentProvider = NotifierProvider<WebConsentController, bool>(
  WebConsentController.new,
);

class WebConsentController extends Notifier<bool> {
  static const String _key = 'web.terms.accepted.v1';

  @override
  bool build() {
    return ref.watch(sharedPreferencesProvider).getBool(_key) ?? false;
  }

  Future<void> accept() async {
    state = true;
    await ref.read(sharedPreferencesProvider).setBool(_key, true);
  }
}

class WebConsentBanner extends ConsumerWidget {
  const WebConsentBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!kIsWeb || ref.watch(webConsentProvider)) {
      return const SizedBox.shrink();
    }
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final style = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: scheme.onSurface, height: 1.45);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Material(
              color: scheme.surfaceContainerHigh,
              elevation: 10,
              shadowColor: Colors.black.withValues(alpha: 0.45),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                side: BorderSide(color: scheme.outlineVariant),
              ),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          size: 18,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Wrap(
                            spacing: 4,
                            runSpacing: 2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(l10n.webConsentPrefix, style: style),
                              _InlineLink(
                                label: l10n.terms,
                                onTap: () => openExternalLink(
                                  context,
                                  url: AppConfig.termsUrl,
                                  title: l10n.openTermsTitle,
                                  icon: Icons.description_outlined,
                                ),
                              ),
                              Text(l10n.onboardingAnd, style: style),
                              _InlineLink(
                                label: l10n.privacy,
                                onTap: () => openExternalLink(
                                  context,
                                  url: AppConfig.privacyUrl,
                                  title: l10n.openPrivacyTitle,
                                  icon: Icons.privacy_tip_outlined,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        onPressed: () =>
                            ref.read(webConsentProvider.notifier).accept(),
                        child: Text(l10n.webConsentGotIt),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InlineLink extends StatelessWidget {
  const _InlineLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(3),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.underline,
            decorationColor: scheme.primary.withValues(alpha: 0.55),
          ),
        ),
      ),
    );
  }
}
