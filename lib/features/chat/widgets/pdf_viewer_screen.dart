import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sinai/api/media_url.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/custom_app_bar.dart';
import 'package:sinai/features/chat/models/chat_message_model.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/color_theme.dart';

/// A PDF from a chat, shown in the app: pages one under another, pinch to
/// zoom, the page number at the bottom; the share button saves it or
/// sends it on.
class PdfViewerScreen extends StatefulWidget {
  const PdfViewerScreen({super.key, required this.file});

  final MessageFile file;

  static Future<void> open(BuildContext context, MessageFile file) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => PdfViewerScreen(file: file)),
      );

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  /// The file on the phone once downloaded; kept for sharing.
  File? _local;
  PdfControllerPinch? _controller;
  bool _failed = false;
  int _page = 1;
  int _pages = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  /// Downloads the file once into the cache (by its address, so it opens
  /// at once the next time) and opens it.
  Future<void> _load() async {
    try {
      final dir = await getTemporaryDirectory();
      final name = widget.file.name.replaceAll(RegExp(r'[/\\]'), '_');
      final folder = Directory(
        '${dir.path}/pdf/${widget.file.url.hashCode.toUnsigned(32)}',
      );
      final local = File('${folder.path}/$name');
      if (!await local.exists()) {
        final res = await http.get(Uri.parse(mediaUrl(widget.file.url).url));
        if (res.statusCode != 200) throw HttpException('${res.statusCode}');
        await folder.create(recursive: true);
        await local.writeAsBytes(res.bodyBytes);
      }
      if (!mounted) return;
      setState(() {
        _local = local;
        _controller = PdfControllerPinch(
          document: PdfDocument.openFile(local.path),
        );
      });
    } catch (e) {
      debugPrint('Opening the PDF failed: $e');
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _share() async {
    final local = _local;
    if (local == null) return;
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(local.path, mimeType: 'application/pdf')],
        sharePositionOrigin:
            box != null ? box.localToGlobal(Offset.zero) & box.size : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final controller = _controller;
    return Scaffold(
      backgroundColor: colors.backgroundPrimary,
      appBar: CustomAppBar(
        showBackButton: true,
        title: widget.file.name,
        actionIcon: _local == null ? null : AppIcons.share,
        actionTooltip: l10n.share,
        onAction: _local == null ? null : _share,
      ),
      body: _failed
          ? Center(
              child: Text(
                l10n.couldNotOpenFile,
                style: TextStyle(color: colors.textSecondary),
              ),
            )
          : controller == null
              ? const Center(child: CircularProgressIndicator())
              : Stack(
                  children: [
                    PdfViewPinch(
                      controller: controller,
                      padding: 10,
                      onDocumentLoaded: (doc) =>
                          setState(() => _pages = doc.pagesCount),
                      onPageChanged: (page) => setState(() => _page = page),
                      onDocumentError: (e) {
                        debugPrint('Showing the PDF failed: $e');
                        setState(() => _failed = true);
                      },
                    ),
                    if (_pages > 1)
                      Positioned(
                        bottom: MediaQuery.paddingOf(context).bottom + 12,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withAlpha(150),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              '$_page / $_pages',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }
}
