import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:sinai/api/youtube_api.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/app_sheet.dart';
import 'package:sinai/common/emoji_text.dart';
import 'package:sinai/common/round_field.dart';
import 'package:sinai/common/state_message.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/features/chat/widgets/edge_tab.dart';
import 'package:sinai/features/chat/widgets/watch_together.dart';
import 'package:sinai/features/chat/widgets/youtube_site_screen.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';

/// Searches all of YouTube, going over to its own site when the day's
/// searches run out; a tap on a video starts it for everyone in the
/// chat and opens the notch's player.
Future<void> showYoutubeSearch(BuildContext context, String chatCode) =>
    showAppSheet<void>(
      context: context,
      wide: true,
      isScrollControlled: true,
      builder: (_) => _YoutubeSearchSheet(chatCode: chatCode),
    );

class _YoutubeSearchSheet extends StatefulWidget {
  const _YoutubeSearchSheet({required this.chatCode});

  final String chatCode;

  @override
  State<_YoutubeSearchSheet> createState() => _YoutubeSearchSheetState();
}

enum _Status { idle, loading, done, failed }

class _YoutubeSearchSheetState extends State<_YoutubeSearchSheet> {
  final _search = TextEditingController();

  _Status _status = _Status.idle;
  List<YoutubeResult> _videos = const [];

  /// Counts the searches, so a slow answer to an older one doesn't replace
  /// a newer one.
  int _asked = 0;

  /// The video being started.
  String? _starting;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Only on the keyboard's Search, never while typing: there are few
  /// searches a day.
  Future<void> _find() async {
    final query = _search.text.trim();
    if (query.isEmpty) return;
    final asked = ++_asked;
    setState(() => _status = _Status.loading);
    try {
      final videos = await YoutubeApi.search(
        query,
        // The phone's region: near enough to where it is.
        country: WidgetsBinding.instance.platformDispatcher.locale.countryCode,
      );
      if (!mounted || asked != _asked) return;
      if (videos == null) {
        showToast(l10n.continueOnYoutube);
        _openSite(query);
        return;
      }
      setState(() {
        _videos = videos;
        _status = _Status.done;
      });
    } catch (e) {
      debugPrint('Searching YouTube failed: $e');
      if (!mounted || asked != _asked) return;
      setState(() => _status = _Status.failed);
    }
  }

  Future<void> _start(YoutubeResult video) async {
    if (_starting != null) return;
    setState(() => _starting = video.videoId);
    try {
      await watchTogether(widget.chatCode, video.videoId);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      debugPrint('Starting the video failed: $e');
      showToast(l10n.couldNotStartVideo, kind: ToastKind.error);
      if (mounted) setState(() => _starting = null);
    }
  }

  /// YouTube's own site instead of this sheet, with the same search.
  void _openSite(String query) {
    Navigator.of(context).pushReplacement(
      YoutubeSiteScreen.route(widget.chatCode, query: query),
    );
  }

  Widget _results() {
    const padding = EdgeInsets.all(24);
    switch (_status) {
      case _Status.loading:
        return const Center(child: CircularProgressIndicator());
      case _Status.idle:
        return StateMessage(
          icon: AppIcons.search,
          title: l10n.searchYoutube,
          subtitle: l10n.searchYoutubeHint,
          padding: padding,
        );
      case _Status.failed:
        return StateMessage(
          icon: AppIcons.offline,
          title: l10n.couldNotLoad,
          subtitle: l10n.checkInternetTryAgain,
          actionLabel: l10n.tryAgain,
          onAction: _find,
          padding: padding,
        );
      case _Status.done when _videos.isEmpty:
        return StateMessage(
          icon: AppIcons.search,
          title: l10n.nothingFound,
          // The site also has what doesn't play in the app, left out here.
          actionLabel: l10n.openYoutube,
          onAction: () => _openSite(_search.text.trim()),
          padding: padding,
        );
      case _Status.done:
        return ListView.builder(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.only(bottom: 12),
          itemCount: _videos.length,
          itemBuilder: (_, i) => _VideoRow(
            video: _videos[i],
            starting: _starting == _videos[i].videoId,
            onTap: () => _start(_videos[i]),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // Always as tall, whatever the list holds; above the keyboard it gets
    // what is left.
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SizedBox(
        height: media.size.height * 0.75,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 4),
            Text(
              l10n.youtubeSite,
              textAlign: TextAlign.center,
              style: context.textTheme.titleSmall
                  .copyWith(color: context.colorTheme.textPrimary),
            ),
            const SizedBox(height: 12),
            RoundField(
              controller: _search,
              hintText: l10n.searchYoutube,
              autofocus: true,
              onSubmitted: (_) => _find(),
            ),
            const SizedBox(height: 8),
            Expanded(child: _results()),
          ],
        ),
      ),
    );
  }
}

class _VideoRow extends StatelessWidget {
  const _VideoRow({
    required this.video,
    required this.starting,
    required this.onTap,
  });

  final YoutubeResult video;
  final bool starting;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final blank = ColoredBox(
      color: colors.backgroundSecondary,
      child: Icon(AppIcons.youtube, color: colors.textSecondary),
    );
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 120,
                height: 68,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: video.thumbnail,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => blank,
                      errorWidget: (_, __, ___) => blank,
                    ),
                    if (starting)
                      const ColoredBox(
                        color: Color(0x88000000),
                        child: Center(
                          child: SizedBox.square(
                            dimension: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      )
                    else
                      Positioned(
                        right: 4,
                        bottom: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: video.live
                                ? const Color(0xE6FF0000)
                                : const Color(0xB3000000),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            video.live
                                ? l10n.liveNow
                                : videoTime(video.duration.inSeconds),
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // As YouTube gives it (its rules forbid changing it); the
                  // sheet's halo would break its emoji into empty boxes.
                  GlassHalo.none(
                    child: Text.rich(
                      TextSpan(children: emojiSpans(video.title)),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodyLarge.copyWith(
                        fontSize: 14,
                        height: 1.25,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        AppIcons.youtube,
                        size: 13,
                        color: Color(0xFFFF0000),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          video.channel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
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
