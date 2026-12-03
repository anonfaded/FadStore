import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/formatters.dart';
import '../../features/catalog/domain/catalog_models.dart';
import 'motion.dart';

class AppIcon extends StatelessWidget {
  const AppIcon({
    super.key,
    required this.app,
    this.size = 64,
    this.radius = 16,
  });

  final CatalogApp app;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final url = app.iconUrl;
    final fallback = _Fallback(app: app, size: size);
    final cacheWidth = (size * MediaQuery.devicePixelRatioOf(context))
        .clamp(64, 512)
        .round();
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: url == null
          ? fallback
          : CachedNetworkImage(
              imageUrl: url,
              width: size,
              height: size,
              memCacheWidth: cacheWidth,
              fit: BoxFit.cover,
              fadeInDuration: const Duration(milliseconds: 180),
              placeholder: (context, value) =>
                  ShimmerBox(width: size, height: size, radius: 0),
              errorWidget: (context, value, error) => fallback,
            ),
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({required this.app, required this.size});

  final CatalogApp app;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primaryContainer, scheme.surfaceContainerHigh],
        ),
      ),
      child: Text(
        initialsOf(app.name),
        style: TextStyle(
          color: scheme.onPrimaryContainer,
          fontSize: size * 0.32,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class AppBanner extends StatelessWidget {
  const AppBanner({
    super.key,
    required this.app,
    this.height = 200,
    this.radius = 24,
  });

  final CatalogApp app;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final url = app.bannerUrl;
    final scheme = Theme.of(context).colorScheme;
    final cacheWidth =
        (MediaQuery.sizeOf(context).width *
                MediaQuery.devicePixelRatioOf(context))
            .clamp(320, 1600)
            .round();
    final fallback = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primaryContainer, scheme.surfaceContainerHigh],
        ),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: url == null
            ? fallback
            : CachedNetworkImage(
                imageUrl: url,
                memCacheWidth: cacheWidth,
                fit: BoxFit.cover,
                fadeInDuration: const Duration(milliseconds: 180),
                placeholder: (context, value) =>
                    ShimmerBox(height: height, radius: 0),
                errorWidget: (context, value, error) => fallback,
              ),
      ),
    );
  }
}
