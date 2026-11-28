import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter/material.dart';
import 'package:sinai/common/toast.dart';
import 'package:gal/gal.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/api/media_url.dart';
import 'package:sinai/l10n/l10n.dart';

/// Full-screen picture with pinch-to-zoom and a button to save it to the
/// device gallery.
class ImageViewerScreen extends StatefulWidget {
  const ImageViewerScreen({super.key, required this.imageUrl});

  final String imageUrl;

  @override
  State<ImageViewerScreen> createState() => _ImageViewerScreenState();
}

class _ImageViewerScreenState extends State<ImageViewerScreen> {
  bool _saving = false;

  Future<void> _saveToGallery() async {
    if (_saving) return;
    setState(() => _saving = true);

    String message;
    try {
      if (!await Gal.hasPermission() && !await Gal.requestPermission()) {
        message = l10n.allowPhotosToSave;
      } else {
        // Usually already in the cache from being shown.
        final source = mediaUrl(widget.imageUrl);
        final file = await DefaultCacheManager()
            .getSingleFile(source.url, key: source.cacheKey);
        final bytes = await file.readAsBytes();

        await Gal.putImageBytes(bytes);
        message = l10n.savedToGallery;
      }
    } on GalException catch (e) {
      message = switch (e.type) {
        GalExceptionType.permissionDenied => l10n.allowPhotosToSave,
        GalExceptionType.notEnoughSpace => l10n.notEnoughSpace,
        _ => l10n.couldNotSavePhoto,
      };
    } catch (_) {
      message = l10n.couldNotSavePhoto;
    }

    if (!mounted) return;
    setState(() => _saving = false);
    showToast(message);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          tooltip: l10n.close,
          icon: const Icon(AppIcons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          if (_saving)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: Center(
                child: SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          else
            IconButton(
              tooltip: l10n.saveToGallery,
              icon: const Icon(AppIcons.download),
              onPressed: _saveToGallery,
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 1,
          maxScale: 5,
          // Shares the disk cache with the chat bubble, so opening a
          // photo that is already on screen shows it at once.
          child: CachedNetworkImage(
            imageUrl: mediaUrl(widget.imageUrl).url,
            cacheKey: mediaUrl(widget.imageUrl).cacheKey,
            fit: BoxFit.contain,
            fadeInDuration: Duration.zero,
            placeholder: (context, url) => const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
            errorWidget: (context, url, error) => const Icon(
              AppIcons.brokenImage,
              color: Colors.white54,
              size: 48,
            ),
          ),
        ),
      ),
    );
  }
}
