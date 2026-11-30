import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/features/chat/widgets/chat_header.dart';
import 'package:sinai/features/chat/widgets/edge_tab.dart';
import 'package:sinai/features/invite/invite_links.dart';
import 'package:sinai/l10n/l10n.dart';

/// The camera on the whole screen, looking for a SinaiSar QR code (a
/// profile's invite link). A person's code opens the chat with them, a
/// chat's code joins it; anything else says it isn't one of ours and
/// keeps looking.
class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const QrScannerScreen()));

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );

  /// A code was taken; later frames are ignored.
  bool _done = false;

  /// The last code that wasn't ours and when it was said, so the same one
  /// in front of the camera doesn't repeat the toast every frame.
  String? _lastWrong;
  DateTime _lastWrongAt = DateTime(0);

  void _onDetect(BarcodeCapture capture) {
    if (_done) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue?.trim();
      if (raw == null || raw.isEmpty) continue;
      final uri = Uri.tryParse(raw);
      if (uri != null && InviteLinks.isInvite(uri)) {
        if (InviteLinks.isOwn(uri)) {
          _sayOnce(raw, l10n.ownQrCode);
          return;
        }
        _done = true;
        HapticFeedback.mediumImpact();
        Navigator.of(context).pop();
        InviteLinks.instance.open(uri);
        return;
      }
      _sayOnce(raw, l10n.notSinaiQr);
      return;
    }
  }

  void _sayOnce(String raw, String message) {
    final now = DateTime.now();
    if (raw == _lastWrong && now.difference(_lastWrongAt).inSeconds < 4) {
      return;
    }
    _lastWrong = raw;
    _lastWrongAt = now;
    HapticFeedback.lightImpact();
    showToast(message);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final width = MediaQuery.sizeOf(context).width;
    final frame = width * 0.68;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            Positioned.fill(
              child: MobileScanner(
                controller: _controller,
                onDetect: _onDetect,
                errorBuilder: (context, error) => _NoCamera(error: error),
              ),
            ),
            // A rounded square to aim with; the rest a little darker.
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(painter: _FramePainter(frame)),
              ),
            ),
            Positioned(
              left: 0,
              top: top +
                  ChatHeader.tabsBottom -
                  EdgeTab.tabHeight -
                  EdgeTab.fillet,
              child: EdgeTab(
                side: EdgeSide.left,
                icon: AppIcons.arrowLeft,
                tooltip: l10n.back,
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ),
            Positioned(
              left: 32,
              right: 32,
              bottom: bottom + 48,
              child: Text(
                l10n.scanQrHint,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  shadows: [Shadow(color: Color(0x99000000), blurRadius: 6)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Darkens around a centred rounded square and draws its corners.
class _FramePainter extends CustomPainter {
  const _FramePainter(this.side);

  final double side;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: side,
      height: side,
    );
    final hole = RRect.fromRectAndRadius(rect, const Radius.circular(24));
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Offset.zero & size),
        Path()..addRRect(hole),
      ),
      Paint()..color = const Color(0x88000000),
    );
    canvas.drawRRect(
      hole,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_FramePainter oldDelegate) => oldDelegate.side != side;
}

/// The camera can't be used: no permission, or none on this device (the
/// simulator).
class _NoCamera extends StatelessWidget {
  const _NoCamera({required this.error});

  final MobileScannerException error;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(AppIcons.camera, color: Colors.white70, size: 36),
              const SizedBox(height: 14),
              Text(
                l10n.noCameraForQr,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
