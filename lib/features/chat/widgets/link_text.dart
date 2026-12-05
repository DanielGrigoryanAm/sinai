import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:sinai/common/emoji_text.dart';
import 'package:sinai/features/chat/models/chat_message_model.dart';
import 'package:url_launcher/url_launcher.dart';

final _urlPattern = RegExp(
  r'(?:https?:\/\/|www\.)[^\s<>"]+[^\s<>".,;:!?)\]]',
  caseSensitive: false,
);

Uri? _toUri(String raw) =>
    Uri.tryParse(raw.toLowerCase().startsWith('www.') ? 'https://$raw' : raw);

/// Links, and "@Name" of the given members (longest names first, so
/// "@Anna Maria" wins over "@Anna").
RegExp _patternFor(List<String> names) {
  final usable = [
    for (final n in names)
      if (n.trim().isNotEmpty) n.trim(),
  ]..sort((a, b) => b.length.compareTo(a.length));
  if (usable.isEmpty) return _urlPattern;
  final key = usable.join('\u0000');
  return _mentionPatterns.putIfAbsent(
    key,
    () => RegExp(
      '${_urlPattern.pattern}|@(?:${usable.map(RegExp.escape).join('|')})',
      caseSensitive: false,
    ),
  );
}

final _mentionPatterns = <String, RegExp>{};

/// First link in [text], if any.
Uri? firstLink(String text) {
  final match = _urlPattern.firstMatch(text);
  return match == null ? null : _toUri(match.group(0)!);
}

Future<void> openLink(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

/// Message text with tappable links.
class LinkText extends StatefulWidget {
  const LinkText(
    this.text, {
    super.key,
    required this.style,
    this.linkColor,
    this.mentions = const [],
    this.mentionColor,
  });

  final String text;
  final TextStyle style;
  final Color? linkColor;

  /// Names of the chat's members: "@Name" in the text shows in bold color.
  final List<String> mentions;
  final Color? mentionColor;

  @override
  State<LinkText> createState() => _LinkTextState();
}

class _LinkTextState extends State<LinkText> {
  final _recognizers = <TapGestureRecognizer>[];

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();

    final pattern = _patternFor(widget.mentions);
    final matches = pattern.allMatches(widget.text).toList();
    if (matches.isEmpty) {
      return Text.rich(
          TextSpan(style: widget.style, children: emojiSpans(widget.text)));
    }

    final spans = <InlineSpan>[];
    var last = 0;
    for (final match in matches) {
      if (match.start > last) {
        spans.addAll(emojiSpans(widget.text.substring(last, match.start)));
      }
      final raw = match.group(0)!;
      if (raw.startsWith('@')) {
        spans.add(TextSpan(
          text: raw,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: widget.mentionColor ??
                widget.linkColor ??
                const Color(0xFF1D5FA8),
          ),
        ));
        last = match.end;
        continue;
      }
      final uri = _toUri(raw);
      final recognizer = TapGestureRecognizer()
        ..onTap = uri == null ? null : () => openLink(uri);
      _recognizers.add(recognizer);
      spans.add(TextSpan(
        text: raw,
        recognizer: recognizer,
        style: TextStyle(
          color: widget.linkColor ?? const Color(0xFF1D5FA8),
          decoration: TextDecoration.underline,
          decorationColor: widget.linkColor ?? const Color(0xFF1D5FA8),
        ),
      ));
      last = match.end;
    }
    if (last < widget.text.length) {
      spans.addAll(emojiSpans(widget.text.substring(last)));
    }
    return Text.rich(TextSpan(style: widget.style, children: spans));
  }
}

/// Card under a message with the site, title and picture of its link.
class LinkPreview extends StatelessWidget {
  const LinkPreview({super.key, required this.card, required this.accent});

  /// What the server read from the page when the message was sent.
  final LinkCard card;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(card.url);
    final site = card.site ?? uri?.host.replaceFirst('www.', '') ?? '';
    return GestureDetector(
      onTap: uri == null ? null : () => openLink(uri),
      child: Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.fromLTRB(10, 6, 8, 8),
        decoration: BoxDecoration(
          color: accent.withAlpha(22),
          borderRadius: BorderRadius.circular(10),
          border: Border(left: BorderSide(color: accent, width: 3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (site.isNotEmpty)
              Text(
                site,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: accent,
                ),
              ),
            if (card.title case final title?)
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1B2030),
                ),
              ),
            if (card.description case final description?)
              Text(
                description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: const Color(0xFF1B2030).withAlpha(170),
                ),
              ),
            if (card.image case final image?)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: image,
                    memCacheWidth:
                        (300 * MediaQuery.devicePixelRatioOf(context)).round(),
                    height: 140,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => const SizedBox.shrink(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
