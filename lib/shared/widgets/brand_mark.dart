import 'package:material_ui/material_ui.dart';

/// The real FadStore launcher icon, clipped to the same squircle used across
/// the app. Reusing the installed icon keeps the brand consistent everywhere.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'FadStore',
      image: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.24),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Image.asset(
            'assets/branding/app_icon.png',
            width: size,
            height: size,
            fit: BoxFit.cover,
            cacheWidth: (size * 3).round(),
            filterQuality: FilterQuality.medium,
          ),
        ),
      ),
    );
  }
}
