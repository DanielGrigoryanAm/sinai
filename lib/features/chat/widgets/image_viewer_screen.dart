import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter/material.dart';
import 'package:sinai/common/toast.dart';
import 'package:gal/gal.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/api/media_url.dart';
import 'package:sinai/l10n/l10n.dart';

/// Full-screen picture with pinch-to-zoom and a button to save it to the
/// device gallery. Opened from a chat it has the chat's other photos on
/// its sides: older to the left, newer to the right.
class ImageViewerScreen extends StatefulWidget {
  const ImageViewerScreen({
    super.key,
    required this.imageUrl,
    this.photos = const [],
    this.loadAll,
  });

  /// The photo shown first.
  final String imageUrl;

  /// The photos to swipe through, newest first, [imageUrl] among them.
  final List<String> photos;

  /// Loads the chat's photos, newest first, to go on past the oldest of
  /// [photos].
  final Future<List<String>> Function()? loadAll;

  @override
  State<ImageViewerScreen> createState() => _ImageViewerScreenState();
}

class _ImageViewerScreenState extends State<ImageViewerScreen> {
  bool _saving = false;

  /// Newest first; older ones are only added at the end, so the page on
  /// screen keeps its number.
  late final List<String> _photos = widget.photos.contains(widget.imageUrl)
      ? [...widget.photos]
      : [widget.imageUrl];
  late int _index = _photos.indexOf(widget.imageUrl);
  late final _pages = PageController(initialPage: _index);

  /// Fingers on the screen, and whether the photo is zoomed in: with two
  /// fingers or a zoomed photo a drag is the photo's, not the pages'.
  int _fingers = 0;
  bool _zoomed = false;
  bool _locked = false;

  @override
  void initState() {
    super.initState();
    _addOlder();
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _addOlder() async {
    final load = widget.loadAll;
    if (load == null) return;
    try {
      final all = await load();
      final last = all.indexOf(_photos.last);
      if (!mounted || last < 0) return;
      setState(() => _photos.addAll(all.skip(last + 1)));
    } catch (_) {
      // Offline: the photos already loaded in the chat are still there.
    }
  }

  void _updateLock() {
    if (!mounted) return;
    final lock = _zoomed || _fingers > 1;
    if (lock == _locked) return;
    // Locked halfway, two pages would stay half shown: wait for the end.
    if (lock &&
        _pages.hasClients &&
        _pages.position.isScrollingNotifier.value) {
      return;
    }
    setState(() => _locked = lock);
  }

  void _countFingers(int change) {
    _fingers = (_fingers + change).clamp(0, 10);
    _updateLock();
  }

  Future<void> _saveToGallery() async {
    if (_saving) return;
    setState(() => _saving = true);

    String message;
    try {
      if (!await Gal.hasPermission() && !await Gal.requestPermission()) {
        message = l10n.allowPhotosToSave;
      } else {
        // Usually already in the cache from being shown.
        final source = mediaUrl(_photos[_index]);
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
      body: Listener(
        onPointerDown: (_) => _countFingers(1),
        onPointerUp: (_) => _countFingers(-1),
        onPointerCancel: (_) => _countFingers(-1),
        child: NotificationListener<ScrollEndNotification>(
          onNotification: (_) {
            WidgetsBinding.instance.addPostFrameCallback((_) => _updateLock());
            return false;
          },
          child: PageView.builder(
            controller: _pages,
            reverse: true,
            // The photos on both sides load ahead.
            allowImplicitScrolling: true,
            physics: _locked ? const NeverScrollableScrollPhysics() : null,
            itemCount: _photos.length,
            onPageChanged: (index) => setState(() => _index = index),
            itemBuilder: (context, index) => _ZoomablePhoto(
              key: ValueKey(_photos[index]),
              imageUrl: _photos[index],
              onZoomed: (zoomed) {
                _zoomed = zoomed;
                _updateLock();
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// One photo over the whole screen. The zoom area is the screen, not the
/// photo's own frame, so a wide photo grows over the black above and below.
class _ZoomablePhoto extends StatefulWidget {
  const _ZoomablePhoto({
    super.key,
    required this.imageUrl,
    required this.onZoomed,
  });

  final String imageUrl;
  final ValueChanged<bool> onZoomed;

  @override
  State<_ZoomablePhoto> createState() => _ZoomablePhotoState();
}

class _ZoomablePhotoState extends State<_ZoomablePhoto> {
  final _zoom = PhotoZoomController();
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    _zoom.addListener(_onZoom);
  }

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  void _onZoom() {
    final zoomed = _zoom.value.getMaxScaleOnAxis() > 1.01;
    if (zoomed == _zoomed) return;
    _zoomed = zoomed;
    widget.onZoomed(zoomed);
  }

  /// Takes the photo's proportions once it is decoded.
  void _measure(ImageProvider provider) {
    if (_zoom.photo != null) return;
    final stream = provider.resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        _zoom.photo = Size(
          info.image.width.toDouble(),
          info.image.height.toDouble(),
        );
        info.dispose();
        stream.removeListener(listener);
      },
      onError: (_, __) => stream.removeListener(listener),
    );
    stream.addListener(listener);
  }

  @override
  Widget build(BuildContext context) {
    final source = mediaUrl(widget.imageUrl);
    return LayoutBuilder(
      builder: (context, constraints) {
        _zoom.view = constraints.biggest;
        return InteractiveViewer(
          transformationController: _zoom,
          minScale: 1,
          maxScale: 5,
          child: SizedBox.expand(
            // Shares the disk cache with the chat bubble, so opening a
            // photo that is already on screen shows it at once.
            child: CachedNetworkImage(
              imageUrl: source.url,
              cacheKey: source.cacheKey,
              fadeInDuration: Duration.zero,
              imageBuilder: (context, provider) {
                _measure(provider);
                return Image(image: provider, fit: BoxFit.contain);
              },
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
        );
      },
    );
  }
}

/// Keeps a zoomed photo in place: on a side where it is smaller than the
/// screen it stays centred, where it is larger its edge can't be pulled
/// inside the screen.
class PhotoZoomController extends TransformationController {
  /// The photo's pixel size; null until it has loaded.
  Size? photo;

  /// The size of the screen it is shown on, whole at zoom 1.
  Size? view;

  @override
  set value(Matrix4 next) {
    final photo = this.photo;
    final view = this.view;
    if (photo == null || view == null || photo.isEmpty || view.isEmpty) {
      super.value = next;
      return;
    }
    final scale = next.getMaxScaleOnAxis();
    final shown = applyBoxFit(BoxFit.contain, photo, view).destination;

    double keep(double offset, double screen, double side) {
      final centred = screen * (1 - scale) / 2;
      final spare = (side * scale - screen) / 2;
      if (spare <= 0) return centred;
      return offset.clamp(centred - spare, centred + spare);
    }

    final at = next.getTranslation();
    super.value = next.clone()
      ..setTranslationRaw(
        keep(at.x, view.width, shown.width),
        keep(at.y, view.height, shown.height),
        0,
      );
  }
}
