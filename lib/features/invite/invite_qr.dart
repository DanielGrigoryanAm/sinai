import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:sinai/theme/color_theme.dart';

/// A QR code of an invite link (a person's or a chat's): a phone camera
/// opens the site, the app's scanner opens the chat.
class InviteQr extends StatelessWidget {
  const InviteQr({
    super.key,
    required this.url,
    required this.size,
    this.semanticLabel,
  });

  final String url;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final color = context.colorTheme.textPrimary;
    return Semantics(
      label: semanticLabel,
      child: SizedBox.square(
        dimension: size,
        child: QrImageView(
          data: url,
          padding: EdgeInsets.zero,
          backgroundColor: Colors.white,
          eyeStyle: QrEyeStyle(eyeShape: QrEyeShape.square, color: color),
          dataModuleStyle: QrDataModuleStyle(
            dataModuleShape: QrDataModuleShape.square,
            color: color,
          ),
        ),
      ),
    );
  }
}
