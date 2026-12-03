import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/api/chats_api.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/features/chat/models/chat_message_model.dart';
import 'package:sinai/features/chat/widgets/pdf_viewer_screen.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/color_theme.dart';

/// The PDF's color, in its icon.
const _pdfColor = Color(0xFFE5484D);

/// The most a file may weigh; the server refuses bigger ones too.
const _maxBytes = 20 << 20;

/// Lets the user pick a PDF and sends it into [chatCode] at once, as a
/// reply to [replyTo] when set; it comes back into the chat as a message.
Future<void> sendPdf(String chatCode, {String? replyTo}) async {
  final PlatformFile? file;
  try {
    file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
  } catch (e) {
    debugPrint('Picking a file failed: $e');
    showToast(l10n.couldNotSendFile, kind: ToastKind.error);
    return;
  }
  if (file == null) return;
  try {
    final size = await file.length();
    if (size != null && size > _maxBytes) {
      showToast(l10n.fileTooBig, kind: ToastKind.error);
      return;
    }
    showToast(l10n.sendingFile);
    final bytes = await file.readAsBytes();
    if (bytes.length > _maxBytes) {
      showToast(l10n.fileTooBig, kind: ToastKind.error);
      return;
    }
    final key = await ChatsApi.instance.upload(
      chatCode,
      kind: 'file',
      contentType: 'application/pdf',
      bytes: bytes,
    );
    await ApiClient.instance.post(
      '/v1/chats/${chatCode.toUpperCase()}/messages',
      {
        'fileUrl': key,
        'fileName': file.name,
        'fileSize': bytes.length,
        if (replyTo != null) 'replyTo': replyTo,
      },
    );
  } catch (e) {
    debugPrint('Sending the file failed: $e');
    showToast(l10n.couldNotSendFile, kind: ToastKind.error);
  }
}

/// "340 KB", "1.2 MB".
String fileSizeText(int bytes) {
  if (bytes < 1 << 20) {
    return l10n.sizeKb('${(bytes / 1024).ceil()}');
  }
  final mb = bytes / (1 << 20);
  return l10n.sizeMb(mb >= 10 ? '${mb.round()}' : mb.toStringAsFixed(1));
}

/// A file in the chat: the PDF icon, its name and size; a tap opens it in
/// the app's own viewer.
class FileBubble extends StatelessWidget {
  const FileBubble({
    super.key,
    required this.file,
    required this.color,
    required this.radius,
    required this.meta,
  });

  final MessageFile file;
  final Color color;
  final BorderRadius radius;

  /// The time (and ticks) under the name.
  final Widget meta;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final size = file.size;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => PdfViewerScreen.open(context, file),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        padding: const EdgeInsets.fromLTRB(10, 10, 12, 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: radius,
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _pdfColor.withAlpha(30),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(AppIcons.pdf, size: 24, color: _pdfColor),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    file.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (size != null)
                        Text(
                          fileSizeText(size),
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.textSecondary,
                          ),
                        ),
                      const SizedBox(width: 10),
                      meta,
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
