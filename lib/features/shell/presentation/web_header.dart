import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/extensions/l10n.dart';
import '../../../shared/links/external_link_dialog.dart';
import '../../../shared/sheets/get_app_sheet.dart';
import '../../../shared/widgets/brand_mark.dart';
import '../../store/presentation/store_providers.dart';

/// The web site header: brand, search, refresh and source code.
///
/// Replaces the Android rail and bottom navigation on web.
class WebHeader extends ConsumerStatefulWidget {
  const WebHeader({super.key, this.showSearch = true, this.onBack});

  final bool showSearch;
  final VoidCallback? onBack;

  @override
  ConsumerState<WebHeader> createState() => _WebHeaderState();
}

class _WebHeaderState extends ConsumerState<WebHeader> {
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
    ref.read(storeSearchProvider.notifier).clear();
    _searchController.clear();
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final query = ref.watch(storeSearchProvider);
    final showSearch = widget.showSearch && !AppConfig.isTeaser;

    ref.listen<String>(storeSearchProvider, (previous, next) {
      if (_searchController.text != next) {
        _searchController.value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: next.length),
        );
      }
    });

    return KeyedSubtree(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 720;
          final veryWide = constraints.maxWidth >= 1000;
          final compact = constraints.maxWidth < 560;
          return Container(
            height: compact ? 60 : 68,
            padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 24),
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
            ),
            child: Row(
              children: [
                if (widget.onBack != null)
                  IconButton(
                    tooltip: l10n.back,
                    onPressed: widget.onBack,
                    icon: const Icon(Icons.arrow_back_rounded, size: 20),
                    visualDensity: VisualDensity.compact,
                  ),
                InkWell(
                  onTap: _goHome,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const BrandMark(size: 34),
                        if (wide) ...[
                          const SizedBox(width: 10),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.appTitle,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                l10n.tagline,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (showSearch) ...[
                  const SizedBox(width: 20),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: SizedBox(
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
                                minWidth: 40,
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
                      ),
                    ),
                  ),
                ] else
                  const Spacer(),
                const SizedBox(width: 2),
                IconButton(
                  tooltip: l10n.sourceCode,
                  onPressed: () => openExternalLink(
                    context,
                    url: AppConfig.githubUrl,
                    title: l10n.openSourceTitle,
                    icon: Icons.code_rounded,
                  ),
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.code_rounded, size: 20),
                ),
                if (!AppConfig.isTeaser) ...[
                  const SizedBox(width: 8),
                  if (veryWide)
                    FilledButton.icon(
                      onPressed: () => showGetAppSheet(context),
                      icon: const Icon(Icons.android_rounded, size: 18),
                      label: Text(l10n.getAppShort),
                      style: FilledButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        minimumSize: const Size(0, 36),
                      ),
                    )
                  else
                    IconButton(
                      tooltip: l10n.getAppTitle,
                      onPressed: () => showGetAppSheet(context),
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.android_rounded, size: 20),
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
