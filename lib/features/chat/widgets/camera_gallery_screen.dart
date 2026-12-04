import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart' as picker;
import 'package:photo_manager/photo_manager.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/l10n/l10n.dart';

/// The camera on the whole screen with the latest photos of the gallery in
/// a strip under it, like WhatsApp's: take a photo, or tick photos in the
/// strip and attach them, or open the whole gallery. Pops with the picked
/// files, or nothing.
class CameraGalleryScreen extends StatefulWidget {
  const CameraGalleryScreen({super.key, required this.room});

  /// How many photos may still be attached.
  final int room;

  static Future<List<XFile>?> open(BuildContext context, {required int room}) =>
      Navigator.of(context).push(
        MaterialPageRoute<List<XFile>>(
          fullscreenDialog: true,
          builder: (_) => CameraGalleryScreen(room: room),
        ),
      );

  @override
  State<CameraGalleryScreen> createState() => _CameraGalleryScreenState();
}

class _CameraGalleryScreenState extends State<CameraGalleryScreen>
    with WidgetsBindingObserver {
  static const _stripCount = 40;
  static const _thumb = 76.0;

  List<CameraDescription> _cameras = const [];
  CameraController? _camera;
  int _cameraIndex = 0;
  bool _noCamera = false;
  FlashMode _flash = FlashMode.off;
  bool _taking = false;

  List<AssetEntity> _recent = const [];
  final _picked = <AssetEntity>[];
  final _thumbs = <String, Future<Uint8List?>>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startCamera();
    _loadRecent();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _camera?.dispose();
    super.dispose();
  }

  // The camera is let go while the app is in the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final camera = _camera;
    if (state == AppLifecycleState.inactive) {
      _camera = null;
      camera?.dispose();
      if (mounted) setState(() {});
    } else if (state == AppLifecycleState.resumed && camera == null) {
      _openCamera();
    }
  }

  Future<void> _startCamera() async {
    try {
      _cameras = await availableCameras();
    } catch (e) {
      debugPrint('No cameras: $e');
    }
    if (_cameras.isEmpty) {
      if (mounted) setState(() => _noCamera = true);
      return;
    }
    final back = _cameras.indexWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
    );
    _cameraIndex = back < 0 ? 0 : back;
    await _openCamera();
  }

  Future<void> _openCamera() async {
    if (_cameras.isEmpty) return;
    // The old camera is let go first: on Android closing it releases every
    // camera of the app, so closed after the new one it left the front
    // camera black.
    final old = _camera;
    if (old != null) {
      setState(() => _camera = null);
      await old.dispose();
    }
    final controller = CameraController(
      _cameras[_cameraIndex],
      ResolutionPreset.high,
      enableAudio: false,
    );
    try {
      await controller.initialize();
    } catch (e) {
      debugPrint('Camera failed: $e');
      await controller.dispose();
      if (mounted) setState(() => _noCamera = true);
      return;
    }
    // A front camera often has no flash: that is no reason to drop it.
    await controller.setFlashMode(_flash).catchError((Object _) {});
    if (!mounted) {
      await controller.dispose();
      return;
    }
    setState(() {
      _camera = controller;
      _noCamera = false;
    });
  }

  bool _flipping = false;

  Future<void> _flip() async {
    if (_cameras.length < 2 || _flipping) return;
    HapticFeedback.selectionClick();
    _flipping = true;
    _cameraIndex = (_cameraIndex + 1) % _cameras.length;
    try {
      await _openCamera();
    } finally {
      _flipping = false;
    }
  }

  Future<void> _toggleFlash() async {
    final next = _flash == FlashMode.off ? FlashMode.auto : FlashMode.off;
    setState(() => _flash = next);
    await _camera?.setFlashMode(next).catchError((Object _) {});
  }

  Future<void> _shoot() async {
    final camera = _camera;
    if (camera == null || _taking || !camera.value.isInitialized) return;
    setState(() => _taking = true);
    try {
      HapticFeedback.mediumImpact();
      final photo = await camera.takePicture();
      if (mounted) Navigator.of(context).pop([photo]);
    } catch (e) {
      debugPrint('Taking a photo failed: $e');
      if (mounted) setState(() => _taking = false);
    }
  }

  /// The latest photos, when the user lets the app see them.
  Future<void> _loadRecent() async {
    try {
      final state = await PhotoManager.requestPermissionExtend(
        requestOption: const PermissionRequestOption(
          androidPermission: AndroidPermission(
            type: RequestType.image,
            mediaLocation: false,
          ),
        ),
      );
      if (!state.hasAccess) return;
      final recent = await PhotoManager.getAssetListPaged(
        page: 0,
        pageCount: _stripCount,
        type: RequestType.image,
      );
      if (mounted) setState(() => _recent = recent);
    } catch (e) {
      debugPrint('Reading the gallery failed: $e');
    }
  }

  void _toggle(AssetEntity asset) {
    HapticFeedback.selectionClick();
    setState(() {
      if (!_picked.remove(asset) && _picked.length < widget.room) {
        _picked.add(asset);
      }
    });
  }

  Future<void> _attachPicked() async {
    final files = <XFile>[];
    for (final asset in _picked) {
      final file = await asset.file;
      if (file != null) files.add(XFile(file.path));
    }
    if (mounted) Navigator.of(context).pop(files);
  }

  /// The system's gallery, for photos further back than the strip.
  Future<void> _openGallery() async {
    final picked = await picker.ImagePicker().pickMultiImage(
      limit: widget.room > 1 ? widget.room : null,
    );
    if (!mounted || picked.isEmpty) return;
    Navigator.of(context).pop([
      for (final p in picked.take(widget.room)) XFile(p.path),
    ]);
  }

  Future<Uint8List?> _thumbOf(AssetEntity asset) => _thumbs.putIfAbsent(
        asset.id,
        () => asset.thumbnailDataWithSize(const ThumbnailSize.square(200)),
      );

  @override
  Widget build(BuildContext context) {
    final camera = _camera;
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (camera != null && camera.value.isInitialized)
            _Preview(controller: camera)
          else if (_noCamera)
            Center(
              child: Text(
                l10n.cameraUnavailable,
                style: const TextStyle(color: Colors.white70, fontSize: 15),
              ),
            ),
          // Close and flash on top.
          Positioned(
            top: pad.top + 8,
            left: 12,
            right: 12,
            child: Row(
              children: [
                _RoundButton(
                  icon: AppIcons.close,
                  onTap: () => Navigator.of(context).pop(),
                ),
                const Spacer(),
                if (camera != null)
                  _RoundButton(
                    icon: _flash == FlashMode.off
                        ? Icons.flash_off_rounded
                        : Icons.flash_auto_rounded,
                    onTap: _toggleFlash,
                  ),
              ],
            ),
          ),
          // The strip of photos and the buttons at the bottom.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.only(top: 10, bottom: pad.bottom + 12),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00000000), Color(0xAA000000)],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_recent.isNotEmpty)
                    SizedBox(
                      height: _thumb,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: _recent.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 6),
                        itemBuilder: (context, i) {
                          final asset = _recent[i];
                          final n = _picked.indexOf(asset);
                          return _Thumb(
                            image: _thumbOf(asset),
                            number: n < 0 ? null : n + 1,
                            size: _thumb,
                            onTap: () => _toggle(asset),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Row(
                      children: [
                        _RoundButton(
                          icon: AppIcons.images,
                          onTap: _openGallery,
                          size: 48,
                        ),
                        const Spacer(),
                        if (_picked.isNotEmpty)
                          _AttachButton(
                            count: _picked.length,
                            onTap: _attachPicked,
                          )
                        else
                          _Shutter(
                            enabled: camera != null && !_taking,
                            onTap: _shoot,
                          ),
                        const Spacer(),
                        if (_cameras.length > 1)
                          _RoundButton(
                            icon: Icons.cameraswitch_rounded,
                            onTap: _flip,
                            size: 48,
                          )
                        else
                          const SizedBox(width: 48),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The camera's picture, filling the screen without being stretched.
class _Preview extends StatelessWidget {
  const _Preview({required this.controller});

  final CameraController controller;

  @override
  Widget build(BuildContext context) {
    // The preview's ratio is landscape; the app is portrait.
    final ratio = 1 / controller.value.aspectRatio;
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: 1000,
          height: 1000 / ratio,
          child: CameraPreview(controller),
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.image,
    required this.number,
    required this.size,
    required this.onTap,
  });

  final Future<Uint8List?> image;

  /// Its place among the ticked photos; null when not ticked.
  final int? number;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final picked = number != null;
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              FutureBuilder<Uint8List?>(
                future: image,
                builder: (context, snap) => snap.data == null
                    ? const ColoredBox(color: Color(0xFF222222))
                    : Image.memory(
                        snap.data!,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                      ),
              ),
              if (picked) ColoredBox(color: Colors.black.withAlpha(70)),
              Positioned(
                top: 5,
                right: 5,
                child: Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: picked
                        ? const Color(0xFF0ABAB5)
                        : Colors.black.withAlpha(60),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: picked
                      ? Text(
                          '$number',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Shutter extends StatelessWidget {
  const _Shutter({required this.enabled, required this.onTap});

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 76,
        height: 76,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 4),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withAlpha(enabled ? 255 : 90),
          ),
        ),
      ),
    );
  }
}

/// Attaches the ticked photos: the send arrow with how many.
class _AttachButton extends StatelessWidget {
  const _AttachButton({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          color: const Color(0xFF0ABAB5),
          borderRadius: BorderRadius.circular(32),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 10),
            const Icon(AppIcons.send, color: Colors.white, size: 22),
          ],
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap, this.size = 42});

  final IconData icon;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withAlpha(90),
        ),
        child: Icon(icon, color: Colors.white, size: size * 0.5),
      ),
    );
  }
}
