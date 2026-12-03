import 'package:material_ui/material_ui.dart';

class AppSpacing {
  const AppSpacing._();

  static const double xxs = 4;
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 24;
  static const double xxl = 32;
}

class AppRadius {
  const AppRadius._();

  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
}

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.brand,
    required this.success,
    required this.overlayTop,
    required this.overlayMid,
    required this.overlayBottom,
    required this.onOverlay,
    required this.onOverlayMuted,
    required this.overlayCircle,
    required this.overlayBorder,
    required this.viewerBackground,
    required this.viewerForeground,
  });

  final Color brand;
  final Color success;
  final Color overlayTop;
  final Color overlayMid;
  final Color overlayBottom;
  final Color onOverlay;
  final Color onOverlayMuted;
  final Color overlayCircle;
  final Color overlayBorder;
  final Color viewerBackground;
  final Color viewerForeground;

  static const dark = AppPalette(
    brand: Color(0xFFE41E31),
    success: Color(0xFF6FD08C),
    overlayTop: Color(0x14000000),
    overlayMid: Color(0xCC000000),
    overlayBottom: Color(0xF2000000),
    onOverlay: Color(0xFFFFFFFF),
    onOverlayMuted: Color(0xB3FFFFFF),
    overlayCircle: Color(0x1FFFFFFF),
    overlayBorder: Color(0x2EFFFFFF),
    viewerBackground: Color(0xFF000000),
    viewerForeground: Color(0xFFFFFFFF),
  );

  static final light = dark.copyWith(success: const Color(0xFF1F7A3D));

  @override
  AppPalette copyWith({
    Color? brand,
    Color? success,
    Color? overlayTop,
    Color? overlayMid,
    Color? overlayBottom,
    Color? onOverlay,
    Color? onOverlayMuted,
    Color? overlayCircle,
    Color? overlayBorder,
    Color? viewerBackground,
    Color? viewerForeground,
  }) {
    return AppPalette(
      brand: brand ?? this.brand,
      success: success ?? this.success,
      overlayTop: overlayTop ?? this.overlayTop,
      overlayMid: overlayMid ?? this.overlayMid,
      overlayBottom: overlayBottom ?? this.overlayBottom,
      onOverlay: onOverlay ?? this.onOverlay,
      onOverlayMuted: onOverlayMuted ?? this.onOverlayMuted,
      overlayCircle: overlayCircle ?? this.overlayCircle,
      overlayBorder: overlayBorder ?? this.overlayBorder,
      viewerBackground: viewerBackground ?? this.viewerBackground,
      viewerForeground: viewerForeground ?? this.viewerForeground,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      brand: Color.lerp(brand, other.brand, t) ?? brand,
      success: Color.lerp(success, other.success, t) ?? success,
      overlayTop: Color.lerp(overlayTop, other.overlayTop, t) ?? overlayTop,
      overlayMid: Color.lerp(overlayMid, other.overlayMid, t) ?? overlayMid,
      overlayBottom:
          Color.lerp(overlayBottom, other.overlayBottom, t) ?? overlayBottom,
      onOverlay: Color.lerp(onOverlay, other.onOverlay, t) ?? onOverlay,
      onOverlayMuted:
          Color.lerp(onOverlayMuted, other.onOverlayMuted, t) ?? onOverlayMuted,
      overlayCircle:
          Color.lerp(overlayCircle, other.overlayCircle, t) ?? overlayCircle,
      overlayBorder:
          Color.lerp(overlayBorder, other.overlayBorder, t) ?? overlayBorder,
      viewerBackground:
          Color.lerp(viewerBackground, other.viewerBackground, t) ??
          viewerBackground,
      viewerForeground:
          Color.lerp(viewerForeground, other.viewerForeground, t) ??
          viewerForeground,
    );
  }
}
