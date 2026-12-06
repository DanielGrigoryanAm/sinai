import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:sinai/api/media_url.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';

/// The top of a profile (one's own or someone else's): the photo across
/// the whole width, under the status bar and the tabs, melting into the
/// page at the bottom, with the name (and a line under it, such as
/// "online") over that. With no photo, a tinted panel with the first
/// letter. [onCameraTap] adds the camera button at the right, for one's
/// own profile; [busy] turns it into a spinner.
class ProfileCover extends StatelessWidget {
  const ProfileCover({
    super.key,
    required this.name,
    this.initial,
    this.nameMuted = false,
    this.subtitle,
    this.subtitleAccent = false,
    this.photoUrl,
    this.busy = false,
    this.onPhotoTap,
    this.onCameraTap,
  });

  final String name;

  /// Where the first letter comes from, when not [name].
  final String? initial;
  final bool nameMuted;
  final String? subtitle;

  /// The subtitle in the accent colour (online).
  final bool subtitleAccent;
  final String? photoUrl;
  final bool busy;
  final VoidCallback? onPhotoTap;
  final VoidCallback? onCameraTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final top = MediaQuery.paddingOf(context).top;
    final height = (width * 0.95).clamp(300.0, 440.0);
    final page = colors.backgroundPrimary;
    final source = (initial ?? name).trim();

    final letter = ColoredBox(
      color: Color.alphaBlend(colors.secondary.withValues(alpha: 0.16), page),
      child: Align(
        alignment: const Alignment(0, 0.1),
        child: Text(
          source.isEmpty ? '?' : source.characters.first.toUpperCase(),
          style: text.titleLarge.copyWith(
            fontSize: height * 0.42,
            fontWeight: FontWeight.w700,
            color: colors.secondary.withValues(alpha: 0.45),
          ),
        ),
      ),
    );
    final url = photoUrl;

    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: onPhotoTap,
            child: url == null || url.isEmpty
                ? letter
                : CachedNetworkImage(
                    imageUrl: mediaUrl(url).url,
                    cacheKey: mediaUrl(url).cacheKey,
                    fit: BoxFit.cover,
                    memCacheWidth:
                        (width * MediaQuery.devicePixelRatioOf(context))
                            .round(),
                    placeholder: (_, __) => letter,
                    errorWidget: (_, __, ___) => letter,
                  ),
          ),
          // A light veil under the status bar and the tabs, so they read
          // over any photo.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: top + 90,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [page.withValues(alpha: 0.6), page.withAlpha(0)],
                  ),
                ),
              ),
            ),
          ),
          // A short fade at the very bottom, into the page.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: height * 0.3,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      page.withAlpha(0),
                      page.withValues(alpha: 0.5),
                      page,
                    ],
                    stops: const [0, 0.6, 1],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: onCameraTap == null ? 20 : 84,
            bottom: 8,
            child: IgnorePointer(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleLarge.copyWith(
                      fontSize: 30,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                      color: nameMuted ? colors.textSecondary : null,
                    ),
                  ),
                  if (subtitle case final subtitle?) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: text.bodyLarge.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: subtitleAccent
                            ? colors.secondary
                            : colors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (onCameraTap != null || busy)
            Positioned(
              right: 20,
              bottom: 10,
              child: GestureDetector(
                onTap: onCameraTap,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: colors.secondary,
                    shape: BoxShape.circle,
                    border: Border.all(color: page, width: 2.5),
                  ),
                  child: Center(
                    child: busy
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            AppIcons.camera,
                            size: 20,
                            color: Colors.white,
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
