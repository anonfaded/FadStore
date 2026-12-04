import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app/design_tokens.dart';
import '../../core/config/app_config.dart';

/// The Android download QR in the app's brand colours and shape language.
class AppQrCode extends StatelessWidget {
  const AppQrCode({super.key, this.size = 176});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brand =
        Theme.of(context).extension<AppPalette>()?.brand ?? scheme.primary;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: brand.withValues(alpha: 0.28)),
      ),
      child: QrImageView(
        data: AppConfig.androidDownloadUrl,
        version: QrVersions.auto,
        size: size,
        padding: EdgeInsets.zero,
        backgroundColor: Colors.white,
        errorCorrectionLevel: QrErrorCorrectLevel.H,
        embeddedImage: const AssetImage('assets/branding/app_icon_qr.png'),
        embeddedImageStyle: QrEmbeddedImageStyle(
          size: Size.square(size * 0.23),
        ),
        eyeStyle: QrEyeStyle(eyeShape: QrEyeShape.circle, color: brand),
        dataModuleStyle: QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.circle,
          color: brand,
        ),
      ),
    );
  }
}
