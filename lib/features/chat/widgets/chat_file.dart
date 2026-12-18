import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mime/mime.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sinai/features/chat/chat_sounds.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/api/chats_api.dart';
import 'package:sinai/api/media_url.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/features/chat/models/chat_message_model.dart';
import 'package:sinai/features/chat/widgets/pdf_viewer_screen.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/color_theme.dart';

/// The most a file may weigh; the server refuses bigger ones too.
const maxFileBytes = 5 << 20;

/// Lets the user pick any file and sends it into [chatCode] at once, as a
/// reply to [replyTo] when set; it comes back into the chat as a message.
Future<void> sendFile(String chatCode, {String? replyTo}) async {
  final PlatformFile? file;
  try {
    file = await FilePicker.pickFile(type: FileType.any);
  } catch (e) {
    debugPrint('Picking a file failed: $e');
    showToast(l10n.couldNotSendFile, kind: ToastKind.error);
    return;
  }
  if (file == null) return;
  try {
    final size = await file.length();
    if (size != null && size > maxFileBytes) {
      showToast(l10n.fileTooBig, kind: ToastKind.error);
      return;
    }
    final bytes = await file.readAsBytes();
    await sendFileBytes(chatCode, file.name, bytes, replyTo: replyTo);
  } catch (e) {
    debugPrint('Sending the file failed: $e');
    showToast(l10n.couldNotSendFile, kind: ToastKind.error);
  }
}

/// Uploads [bytes] as the file [name] and posts it into [chatCode]; false
/// (after telling the user) when it is too big. Throws when it fails.
Future<bool> sendFileBytes(
  String chatCode,
  String name,
  Uint8List bytes, {
  String? replyTo,
}) async {
  if (bytes.length > maxFileBytes) {
    showToast(l10n.fileTooBig, kind: ToastKind.error);
    return false;
  }
  showToast(l10n.sendingFile);
  final type = lookupMimeType(name, headerBytes: bytes.take(32).toList()) ??
      'application/octet-stream';
  final key = await ChatsApi.instance.upload(
    chatCode,
    kind: 'file',
    contentType: type.split(';').first.trim().toLowerCase(),
    bytes: bytes,
  );
  await ApiClient.instance.post(
    '/v1/chats/${chatCode.toUpperCase()}/messages',
    {
      'fileUrl': key,
      'fileName': name,
      'fileSize': bytes.length,
      if (replyTo != null) 'replyTo': replyTo,
    },
  );
  ChatSounds.instance.messageSent();
  return true;
}

/// Opens a file of the chat: a PDF in the app's own viewer, anything else
/// downloaded (once) and handed to an app that opens it.
Future<void> openChatFile(BuildContext context, MessageFile file) async {
  if (file.name.toLowerCase().endsWith('.pdf')) {
    return PdfViewerScreen.open(context, file);
  }
  try {
    final local = await downloadChatFile(file);
    final result = await OpenFilex.open(local.path);
    if (result.type != ResultType.done) {
      showToast(l10n.couldNotOpenFile, kind: ToastKind.error);
    }
  } catch (e) {
    debugPrint('Opening the file failed: $e');
    showToast(l10n.couldNotOpenFile, kind: ToastKind.error);
  }
}

/// The file in the app's cache, downloaded the first time (kept by its
/// address, so it opens at once the next time).
Future<File> downloadChatFile(MessageFile file) async {
  final dir = await getTemporaryDirectory();
  final name = file.name.replaceAll(RegExp(r'[/\\]'), '_');
  final folder = Directory(
    '${dir.path}/files/${file.url.hashCode.toUnsigned(32)}',
  );
  final local = File('${folder.path}/$name');
  if (await local.exists()) return local;
  final res = await http.get(Uri.parse(mediaUrl(file.url).url));
  if (res.statusCode != 200) throw HttpException('${res.statusCode}');
  await folder.create(recursive: true);
  await local.writeAsBytes(res.bodyBytes);
  return local;
}

/// The icon and color of a file, by its extension.
(IconData, Color) fileLook(String name) {
  final dot = name.lastIndexOf('.');
  final ext = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  return switch (ext) {
    'pdf' => (AppIcons.pdf, const Color(0xFFE5484D)),
    'doc' || 'docx' || 'odt' || 'rtf' || 'txt' || 'pages' => (
        Icons.description_rounded,
        const Color(0xFF2B7DE9),
      ),
    'xls' || 'xlsx' || 'csv' || 'ods' || 'numbers' => (
        Icons.table_chart_rounded,
        const Color(0xFF1F9D55),
      ),
    'ppt' || 'pptx' || 'odp' || 'key' => (
        Icons.slideshow_rounded,
        const Color(0xFFE8772E),
      ),
    'zip' || 'rar' || '7z' || 'tar' || 'gz' => (
        Icons.folder_zip_rounded,
        const Color(0xFF8B5CF6),
      ),
    'mp3' || 'wav' || 'm4a' || 'aac' || 'ogg' || 'flac' || 'opus' => (
        Icons.audio_file_rounded,
        const Color(0xFFDB2777),
      ),
    'mp4' || 'mov' || 'mkv' || 'webm' || 'avi' || '3gp' => (
        Icons.video_file_rounded,
        const Color(0xFF0EA5E9),
      ),
    'jpg' || 'jpeg' || 'png' || 'gif' || 'webp' || 'heic' || 'bmp' => (
        Icons.image_rounded,
        const Color(0xFF0ABAB5),
      ),
    'apk' => (Icons.android_rounded, const Color(0xFF3DDC84)),
    _ => (AppIcons.file, const Color(0xFF64748B)),
  };
}

/// "340 KB", "1.2 MB".
String fileSizeText(int bytes) {
  if (bytes < 1 << 20) {
    return l10n.sizeKb('${(bytes / 1024).ceil()}');
  }
  final mb = bytes / (1 << 20);
  return l10n.sizeMb(mb >= 10 ? '${mb.round()}' : mb.toStringAsFixed(1));
}

/// A file in the chat: its icon, name and size; a tap opens it (a PDF in
/// the app's own viewer).
class FileBubble extends StatefulWidget {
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
  State<FileBubble> createState() => _FileBubbleState();
}

class _FileBubbleState extends State<FileBubble> {
  /// Downloading it to open.
  bool _opening = false;

  Future<void> _open() async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      await openChatFile(context, widget.file);
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final file = widget.file;
    final size = file.size;
    final (icon, tint) = fileLook(file.name);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _open,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        padding: const EdgeInsets.fromLTRB(10, 10, 12, 8),
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: widget.radius,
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
                color: tint.withAlpha(30),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _opening
                  ? SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: tint,
                      ),
                    )
                  : Icon(icon, size: 24, color: tint),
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
                      widget.meta,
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
