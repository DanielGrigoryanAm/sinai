import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/api/media_url.dart';
import 'package:sinai/features/chat/widgets/edge_tab.dart';
import 'package:sinai/theme/color_theme.dart';

/// Round avatar: the photo when there is one, otherwise the first letter
/// of [title] on a grey circle, or when [glass] on a circle of the notch's
/// glass, the letter coloured by the name (the same name, the same colour).
class ChatAvatar extends StatelessWidget {
  const ChatAvatar({
    super.key,
    required this.title,
    this.photoUrl,
    this.size = 56,
    this.glass = false,
  });

  final String title;
  final String? photoUrl;
  final double size;
  final bool glass;

  @override
  Widget build(BuildContext context) {
    final trimmed = title.trim();
    final initial =
        trimmed.isEmpty ? '#' : trimmed.characters.first.toUpperCase();
    final letter = Center(
      child: Text(
        initial,
        style: context.textTheme.titleSmall.copyWith(
          fontSize: size * 0.34,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF6B7080),
        ),
      ),
    );
    final url = photoUrl;

    if (glass && (url == null || url.isEmpty)) {
      // The notch's clear glass (its tint and rim), the letter in the
      // chat's own colour.
      return SizedBox.square(
        dimension: size,
        child: GlassShape(
          shape: const _CircleShape(),
          shadow: false,
          // The list behind is plain: the blur showed just its colour,
          // made more saturated, at the cost of a pass over the screen per
          // row on every frame. That colour is laid under the tint instead.
          blur: 0,
          child: ColoredBox(
            color: Glass.saturated(context.colorTheme.backgroundPrimary),
            child: ColoredBox(
              color: Glass.tint(Colors.white, opacity: Glass.opacity + 0.1),
              child: Center(
                child: Text(
                  initial,
                  style: context.textTheme.titleSmall.copyWith(
                    fontSize: size * 0.38,
                    fontWeight: FontWeight.w700,
                    color: _letterColors[_shadeOf(trimmed)],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    // The photo is clipped to a circle by itself and the white ring is
    // drawn over it, so a photo's square corners never show at the edge.
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Color(0xFFECEDF2),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      foregroundDecoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: ClipOval(
        child: url == null || url.isEmpty
            ? letter
            : CachedNetworkImage(
                imageUrl: mediaUrl(url).url,
                cacheKey: mediaUrl(url).cacheKey,
                fit: BoxFit.cover,
                width: size,
                height: size,
                memCacheWidth:
                    (size * MediaQuery.devicePixelRatioOf(context)).round(),
                placeholder: (_, __) => letter,
                errorWidget: (_, __, ___) => letter,
              ),
      ),
    );
  }
}

/// The colour of [title]'s letter avatar, for things that go with it (a
/// sender's name in a group).
Color avatarColorFor(String title) => _letterColors[_shadeOf(title.trim())];

/// The colours of letters on glass avatars.
const _letterColors = <Color>[
  Color(0xFFE0584A), // red
  Color(0xFFE07B2A), // orange
  Color(0xFF7D6AE6), // violet
  Color(0xFF46A23F), // green
  Color(0xFF22A797), // teal
  Color(0xFF3A8FD0), // blue
  Color(0xFFDC5C82), // pink
];

/// The same chat name always gets the same tint, on every phone.
int _shadeOf(String title) {
  var h = 0;
  for (final c in title.toLowerCase().runes) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return h % _letterColors.length;
}

class _CircleShape extends CustomClipper<Path> {
  const _CircleShape();

  @override
  Path getClip(Size size) => Path()..addOval(Offset.zero & size);

  @override
  bool shouldReclip(_CircleShape oldClipper) => false;
}
