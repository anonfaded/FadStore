import 'package:material_ui/material_ui.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';

import '../../core/config/app_config.dart';

/// The Android download QR: black data modules, theme-red patterns.
class AppQrCode extends StatelessWidget {
  const AppQrCode({
    super.key,
    this.size = 176,
    this.data = AppConfig.androidDownloadUrl,
    this.image,
  });

  final double size;
  final String data;
  final ImageProvider? image;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: size + 20,
      height: size + 20,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: PrettyQrView.data(
        data: data,
        errorCorrectLevel: QrErrorCorrectLevel.H,
        decoration: PrettyQrDecoration(
          // ignore: experimental_member_use
          shape: PrettyQrShape.custom(
            const PrettyQrSmoothSymbol(color: Colors.black),
            finderPattern: PrettyQrSmoothSymbol(color: scheme.primary),
            alignmentPatterns: PrettyQrSmoothSymbol(color: scheme.primary),
          ),
          background: Colors.white,
          quietZone: PrettyQrQuietZone.zero,
          image: PrettyQrDecorationImage(
            image: image ?? const AssetImage('assets/branding/app_icon_qr.png'),
            scale: image == null ? 0.25 : 0.22,
          ),
        ),
      ),
    );
  }
}
