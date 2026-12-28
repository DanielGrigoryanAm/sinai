import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sinai/common/toast.dart';
import 'package:flutter/services.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/api/chat_watch.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/features/chat/widgets/watch_chat.dart';
import 'package:sinai/features/chat/widgets/youtube_search_sheet.dart';
import 'package:sinai/features/start_chat/bloc/chat_bloc.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'package:sinai/l10n/l10n.dart';

/// The YouTube video id in a link or text, if any.
String? youtubeId(String text) {
  final match = RegExp(
    r'(?:youtube\.com/(?:watch\?(?:\S*&)?v=|shorts/|live/|embed/)|youtu\.be/)'
    r'([A-Za-z0-9_-]{11})',
    caseSensitive: false,
  ).firstMatch(text);
  return match?.group(1);
}

/// A video's time as YouTube writes it: 4:05, or 1:32:05 past an hour.
String videoTime(int seconds) {
  String two(int n) => n.toString().padLeft(2, '0');
  final h = seconds ~/ 3600, m = seconds ~/ 60 % 60, s = two(seconds % 60);
  return h > 0 ? '$h:${two(m)}:$s' : '$m:$s';
}

/// What a chat is watching together: a video, whether it plays, and where
/// it was at a moment of the server's clock. Everyone's player follows it.
class WatchState {
  const WatchState({
    required this.videoId,
    required this.playing,
    required this.position,
    required this.at,
    required this.serverOffset,
    this.rate = 1,
  });

  final String videoId;
  final bool playing;

  /// Playback speed, the same for everyone: 1 normal.
  final double rate;

  /// Seconds into the video at [at].
  final double position;

  /// The server's clock (ms) when [position] was taken.
  final int at;

  /// Server clock minus this phone's, so a wrong phone clock doesn't
  /// throw the video off.
  final int serverOffset;

  static WatchState? fromChat(Map<String, dynamic>? chat) {
    final watch = chat?['watch'];
    if (watch is! Map) return null;
    final videoId = watch['videoId'];
    if (videoId is! String || videoId.isEmpty) return null;
    final serverTime = (chat!['serverTime'] as num?)?.toInt();
    final receivedAt = (chat['receivedAt'] as num?)?.toInt();
    return WatchState(
      videoId: videoId,
      playing: watch['playing'] == true,
      position: (watch['position'] as num?)?.toDouble() ?? 0,
      at: (watch['at'] as num?)?.toInt() ?? 0,
      rate: ((watch['rate'] as num?)?.toDouble() ?? 1).clamp(0.25, 2.0),
      serverOffset: serverTime == null || receivedAt == null
          ? 0
          : serverTime - receivedAt,
    );
  }

  /// Where the video should be right now.
  double get now {
    if (!playing) return position;
    final serverNow = DateTime.now().millisecondsSinceEpoch + serverOffset;
    return position + math.max(0, serverNow - at) / 1000 * rate;
  }
}

/// Writes what the chat watches; the backend stamps the time.
abstract final class WatchStore {
  static String _path(String chat) => '/v1/chats/${chat.toUpperCase()}';

  static Future<void> set(
    String chat, {
    required String videoId,
    required bool playing,
    required double position,
    double rate = 1,
  }) =>
      ApiClient.instance.patch(_path(chat), {
        'watch': {
          'videoId': videoId,
          'playing': playing,
          'position': position,
          // Left out at normal speed: servers before speeds refuse it.
          if (rate != 1) 'rate': rate,
        },
      });

  /// The speeds offered, in the order a tap steps through them.
  static const rates = [1.0, 1.25, 1.5, 2.0, 0.5, 0.75];

  /// Ends watching for everyone.
  static Future<void> stop(String chat) =>
      ApiClient.instance.patch(_path(chat), {'watch': <String, dynamic>{}});
}

/// Videos pause on this phone while it is true, e.g. while recording a
/// voice message, and the shared one catches up with the chat after.
final videoHold = ValueNotifier<bool>(false);

/// Asks the open chat's notch to show the video, e.g. after "Watch
/// together" under a link.
final watchOpenRequests = ValueNotifier<String?>(null);

/// Starts watching [videoId] in [chat] for everyone and opens the player.
Future<void> watchTogether(String chat, String videoId) async {
  _startedHere.add('${chat.toUpperCase()}/$videoId');
  await WatchStore.set(chat, videoId: videoId, playing: true, position: 0);
  watchOpenRequests.value = chat.toUpperCase();
}

/// Videos this phone started (chat/videoId) whose player hasn't shown a
/// frame yet: once it does, the chat's clock starts from 0:00 again, so
/// the seconds the player took to load don't cut off the start.
final _startedHere = <String>{};

/// One player per chat, moved between the notch and full screen rather
/// than built anew there: a new one would load the video from the start.
final _players = <String, (String, GlobalKey<_WatchPlayerState>)>{};

/// The chat's player, wherever it is shown now.
_WatchPlayerState? _livePlayer(String chat) =>
    _players[chat.toUpperCase()]?.$2.currentState;

GlobalKey<_WatchPlayerState> _playerKey(String chat, String videoId) {
  final code = chat.toUpperCase();
  final known = _players[code];
  if (known != null && known.$1 == videoId) return known.$2;
  final key = GlobalKey<_WatchPlayerState>();
  _players[code] = (videoId, key);
  return key;
}

/// The notch's YouTube panel: the ways to start a video, or the shared player.
class WatchPanel extends StatelessWidget {
  const WatchPanel({
    super.key,
    required this.chatCode,
    required this.chat,
    required this.width,
  });

  final String chatCode;
  final Map<String, dynamic>? chat;
  final double width;

  @override
  Widget build(BuildContext context) {
    final state = WatchState.fromChat(chat);
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: state == null
            ? WatchStartButtons(
                key: const ValueKey('start'),
                chatCode: chatCode,
              )
            : _WatchPlayer(
                key: _playerKey(chatCode, state.videoId),
                chatCode: chatCode,
                state: state,
                width: width,
              ),
      ),
    );
  }
}

const _clipboard = MethodChannel('sinai/clipboard');

/// The copied link or text. On iOS a copied link may be only a URL, which
/// Flutter's clipboard doesn't read, so the app asks iOS itself.
Future<String?> _clipboardLink() async {
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    try {
      final link = await _clipboard.invokeMethod<String>('link');
      if (link != null) return link;
    } catch (_) {}
  }
  return (await Clipboard.getData(Clipboard.kTextPlain))?.text;
}

/// The ways to start a video, when the chat watches nothing: paste a
/// copied link, or search YouTube. Under the YouTube icon of the notch's
/// menu, and in the notch's panel after a video stops.
class WatchStartButtons extends StatelessWidget {
  const WatchStartButtons({super.key, required this.chatCode, this.onStarted});

  final String chatCode;

  /// The pasted video started for everyone (a found one asks for the
  /// player itself, see [watchTogether]).
  final VoidCallback? onStarted;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PasteLinkButton(chatCode: chatCode, onStarted: onStarted),
            _StartButton(
              icon: AppIcons.search,
              label: l10n.search,
              color: const Color(0xFFF08A24),
              onTap: () => showYoutubeSearch(context, chatCode),
            ),
          ],
        ),
      );
}

/// A round button the size of the notch menu's icons, its name under it.
class _StartButton extends StatelessWidget {
  const _StartButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.busy = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: busy ? null : onTap,
        child: SizedBox(
          // Two fill a line of four icons.
          width: 84,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color.alphaBlend(color.withAlpha(32), Colors.white),
                ),
                child: busy
                    ? SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: color,
                        ),
                      )
                    : Icon(icon, size: 20, color: color),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: context.colorTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
}

/// Starts the copied link. The clipboard is read only when the user taps
/// it: reading it unasked makes iOS ask permission every time.
class _PasteLinkButton extends StatefulWidget {
  const _PasteLinkButton({required this.chatCode, this.onStarted});

  final String chatCode;
  final VoidCallback? onStarted;

  @override
  State<_PasteLinkButton> createState() => _PasteLinkButtonState();
}

class _PasteLinkButtonState extends State<_PasteLinkButton> {
  bool _busy = false;

  /// Usually the link was just copied in the YouTube app: reads it and
  /// starts it for everyone.
  Future<void> _paste() async {
    final id = youtubeId(await _clipboardLink() ?? '');
    if (!mounted) return;
    if (id == null) {
      showToast(l10n.copyYoutubeFirst);
      return;
    }
    setState(() => _busy = true);
    try {
      await WatchStore.set(widget.chatCode,
          videoId: id, playing: true, position: 0);
      widget.onStarted?.call();
    } catch (e) {
      debugPrint('Starting the video failed: $e');
      if (mounted) {
        showToast(l10n.couldNotStartVideo, kind: ToastKind.error);
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => _StartButton(
        icon: AppIcons.copy,
        label: l10n.paste,
        color: const Color(0xFFFF0000),
        busy: _busy,
        onTap: _paste,
      );
}

/// The shared player. YouTube's own controls are hidden: play, pause and
/// seeking go through these buttons to everyone, and the player only
/// follows the chat's state, nudged back whenever it drifts.
class _WatchPlayer extends StatefulWidget {
  const _WatchPlayer({
    super.key,
    required this.chatCode,
    required this.state,
    required this.width,
    this.fullscreen = false,
  });

  final String chatCode;
  final WatchState state;
  final double width;

  /// Fills a landscape screen, controls under the video.
  final bool fullscreen;

  @override
  State<_WatchPlayer> createState() => _WatchPlayerState();
}

class _WatchPlayerState extends State<_WatchPlayer> {
  late final YoutubePlayerController _player = YoutubePlayerController(
    params: YoutubePlayerParams(
      // Taps on the video don't reach YouTube: they would pause it for
      // this phone only, out of step with everyone.
      pointerEvents: PointerEvents.none,
      showControls: false,
      showFullscreenButton: false,
      strictRelatedVideos: true,
      playsInline: true,
      // Subtitles are off until this phone turns them on, see
      // [_toggleCaptions], then in the app's language when there is one.
      enableCaption: false,
      captionLanguage: LocaleStore.instance.locale.languageCode,
    ),
  );

  /// This phone shows subtitles (each phone picks for itself).
  bool _captions = false;

  /// Keeps the video's web view as the player moves between layouts.
  final _view = GlobalKey();

  StreamSubscription<YoutubeVideoState>? _progress;
  Timer? _drift;
  double _seconds = 0;
  double _duration = 0;

  /// The player refused to start on its own (phones need a tap for sound).
  /// The phone wouldn't start the video by itself: "Tap to join".
  final _needsTap = ValueNotifier(false);

  /// Our cover over the video until it first shows a frame: black, the
  /// video's picture and, when it is to play, a small spinner. Instead of
  /// the web view's empty page and YouTube's own title screen.
  final _cover = ValueNotifier(true);
  StreamSubscription<YoutubePlayerValue>? _coverWatch;

  /// Black over the video while it moves between the notch and full
  /// screen, so the move and the turn of the screen aren't seen.
  final _curtain = ValueNotifier(false);
  Timer? _curtainTimer;

  /// Fades the video to black; done once it is black.
  Future<void> curtainIn() async {
    _curtainTimer?.cancel();
    if (_curtain.value) return;
    _curtain.value = true;
    await Future<void>.delayed(_curtainFade);
  }

  /// Fades the video back in after [delay].
  void curtainOut([Duration delay = Duration.zero]) {
    _curtainTimer?.cancel();
    _curtainTimer = Timer(delay, () {
      if (mounted) _curtain.value = false;
    });
  }

  static const _curtainFade = Duration(milliseconds: 200);

  /// The state whose end this phone already reported.
  int? _endedAt;

  /// Dragging the seek bar: it shows the finger, not the video.
  double? _seeking;

  @override
  void initState() {
    super.initState();
    final s = widget.state;
    if (s.playing) {
      _player.loadVideoById(videoId: s.videoId, startSeconds: s.now);
    } else {
      _player.cueVideoById(videoId: s.videoId, startSeconds: s.now);
    }
    _progress = _player.videoStateStream.listen((v) {
      if (!mounted) return;
      setState(() => _seconds = v.position.inMilliseconds / 1000);
    });
    _drift = Timer.periodic(const Duration(seconds: 2), (_) => _follow());
    videoHold.addListener(_onHold);
    _coverWatch = _player.stream.listen((v) {
      final shown = v.playerState == PlayerState.playing ||
          v.playerState == PlayerState.paused ||
          v.playerState == PlayerState.ended;
      if (shown) {
        _cover.value = false;
        _coverWatch?.cancel();
        _restartIfStartedHere();
      }
    });
  }

  /// The first frame of a video this phone started: everyone from 0:00,
  /// unless someone has moved it since (paused, seeked).
  void _restartIfStartedHere() {
    final s = widget.state;
    final started =
        _startedHere.remove('${widget.chatCode.toUpperCase()}/${s.videoId}');
    if (!started || !s.playing || s.position != 0 || s.now > 30) return;
    _player.seekTo(seconds: 0, allowSeekAhead: true);
    if (mounted) setState(() => _seconds = 0);
    _send(playing: true, position: 0).catchError((Object _) {});
  }

  /// Paused only here while held; back in step with the chat after.
  void _onHold() => videoHold.value ? _player.pauseVideo() : _follow();

  @override
  void didUpdateWidget(_WatchPlayer old) {
    super.didUpdateWidget(old);
    if (old.state.at != widget.state.at) _follow();
    // Moved between the notch and full screen (it came black): shown
    // again once the screen has turned, or the full screen faded away.
    if (old.fullscreen != widget.fullscreen) {
      _curtain.value = true;
      curtainOut(Duration(milliseconds: widget.fullscreen ? 800 : 380));
    }
  }

  /// Brings the player to the chat's state: playing or paused, and at the
  /// right second if it is more than a moment off.
  Future<void> _follow() async {
    if (videoHold.value) return;
    final s = widget.state;
    final player = _player.value.playerState;
    if (_duration == 0) {
      final d = await _player.duration;
      if (mounted && d > 0) setState(() => _duration = d);
    }
    final target = s.now;
    // The video ended: back to the start, paused, for everyone, instead of
    // chasing a moment past its end. Sent once per state.
    final ended = s.playing &&
        (player == PlayerState.ended ||
            (_duration > 0 && target >= _duration - 0.5));
    if (ended) {
      if (_endedAt != s.at) {
        _endedAt = s.at;
        await _player.pauseVideo();
        await _player.seekTo(seconds: 0, allowSeekAhead: true);
        if (mounted) setState(() => _seconds = 0);
        await _send(playing: false, position: 0);
      }
      return;
    }
    final current = await _player.currentTime;
    if ((current - target).abs() > 1.5 && _seeking == null) {
      await _player.seekTo(seconds: target, allowSeekAhead: true);
    }
    if (s.playing && player != PlayerState.playing) {
      await _player.playVideo();
      // Still not playing after asking: the phone wants a tap.
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && widget.state.playing) {
          // Not while the player page is still loading (unknown): that
          // is our spinner's time, not a tap's.
          final state = _player.value.playerState;
          final stuck = state != PlayerState.playing &&
              state != PlayerState.buffering &&
              state != PlayerState.unknown;
          _needsTap.value = stuck;
        }
      });
    } else if (!s.playing && player == PlayerState.playing) {
      await _player.pauseVideo();
    }
    if (s.playing && _player.value.playerState == PlayerState.playing) {
      _needsTap.value = false;
    }
    if (_player.value.playbackRate != s.rate) {
      await _player.setPlaybackRate(s.rate);
    }
  }

  Future<void> _send({
    required bool playing,
    required double position,
    double? rate,
  }) =>
      WatchStore.set(widget.chatCode,
              videoId: widget.state.videoId,
              playing: playing,
              position: position,
              rate: rate ?? widget.state.rate)
          .catchError((Object e) => debugPrint('Watch update failed: $e'));

  void _togglePlay() {
    final playing = !widget.state.playing;
    // Play after the end starts the video again.
    final atEnd = _duration > 0 && _seconds >= _duration - 1;
    final position = playing && atEnd ? 0.0 : _seconds;
    if (position != _seconds) {
      _player.seekTo(seconds: position, allowSeekAhead: true);
    }
    // Shown at once; everyone else follows when the chat updates.
    playing ? _player.playVideo() : _player.pauseVideo();
    _send(playing: playing, position: position);
  }

  void _seek(double to) {
    final position = to.clamp(0, _duration > 0 ? _duration : to).toDouble();
    _player.seekTo(seconds: position, allowSeekAhead: true);
    setState(() => _seconds = position);
    _send(playing: widget.state.playing, position: position);
  }

  /// Ten seconds back or forward, as YouTube's double tap.
  void _skip(double by) => _seek(math.max(0, _seconds + by));

  /// The next speed, for everyone, from where the video is now.
  void _nextRate() {
    const rates = WatchStore.rates;
    final i = rates.indexOf(widget.state.rate);
    final rate = rates[(i + 1) % rates.length];
    _player.setPlaybackRate(rate);
    _send(playing: widget.state.playing, position: _seconds, rate: rate);
  }

  /// Turns YouTube's subtitles on or off on this phone: the track in the
  /// app's language if the video has one, else its first. Videos without
  /// any say so.
  Future<void> _toggleCaptions() async {
    final web = _player.webViewController;
    if (_captions) {
      setState(() => _captions = false);
      await web.runJavaScript("player.unloadModule('captions');");
      return;
    }
    setState(() => _captions = true);
    await web.runJavaScript("player.loadModule('captions');");
    final lang = LocaleStore.instance.locale.languageCode;
    // The track list comes a moment after the module loads.
    for (var i = 0; i < 6; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!mounted || !_captions) return;
      final Object found;
      try {
        found = await web.runJavaScriptReturningResult(
          "(function(l){var t=player.getOption('captions','tracklist')||[];"
          "if(!t.length)return 0;"
          "var m=t.filter(function(x){return (x.languageCode||'')"
          ".indexOf(l)==0;})[0]||t[0];"
          "player.setOption('captions','track',"
          "{languageCode:m.languageCode});return t.length;})('$lang')",
        );
      } catch (_) {
        continue;
      }
      if ((num.tryParse(found.toString().replaceAll('"', '')) ?? 0) > 0) {
        return;
      }
    }
    if (!mounted || !_captions) return;
    setState(() => _captions = false);
    await web.runJavaScript("player.unloadModule('captions');");
    showToast(l10n.noSubtitles);
  }

  @override
  void dispose() {
    videoHold.removeListener(_onHold);
    _progress?.cancel();
    _drift?.cancel();
    _player.close();
    _needsTap.dispose();
    _coverWatch?.cancel();
    _cover.dispose();
    _curtainTimer?.cancel();
    _curtain.dispose();
    super.dispose();
  }

  static String _time(double s) => videoTime(s.isFinite ? s.floor() : 0);

  /// The seek bar with the times on its sides.
  Widget _seekBar(Color text) {
    final shown = _seeking ?? _seconds;
    return Row(
      children: [
        Text(_time(shown), style: TextStyle(fontSize: 12, color: text)),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
            ),
            child: Slider(
              value: _duration > 0 ? shown.clamp(0, _duration) : 0,
              max: _duration > 0 ? _duration : 1,
              activeColor: const Color(0xFFFF0000),
              onChanged:
                  _duration > 0 ? (v) => setState(() => _seeking = v) : null,
              onChangeEnd: (v) {
                setState(() => _seeking = null);
                _seek(v);
              },
            ),
          ),
        ),
        Text(_time(_duration), style: TextStyle(fontSize: 12, color: text)),
      ],
    );
  }

  /// Every button under the video takes this, so the row fits the
  /// notch's narrowest player.
  static const _button = BoxConstraints.tightFor(width: 40, height: 40);

  /// Back 10 s, play/pause, forward 10 s.
  List<Widget> _playButtons(Color text) {
    final playing = widget.state.playing;
    return [
      IconButton(
        padding: EdgeInsets.zero,
        constraints: _button,
        tooltip: l10n.back10Seconds,
        onPressed: () => _skip(-10),
        icon: Icon(AppIcons.replay10, size: 24, color: text),
      ),
      IconButton(
        padding: EdgeInsets.zero,
        constraints: _button,
        tooltip: playing ? l10n.pause : l10n.play,
        onPressed: _togglePlay,
        icon: PlayPauseIcon(playing: playing, color: text, size: 22),
      ),
      IconButton(
        padding: EdgeInsets.zero,
        constraints: _button,
        tooltip: l10n.forward10Seconds,
        onPressed: () => _skip(10),
        icon: Icon(AppIcons.forward10, size: 24, color: text),
      ),
    ];
  }

  /// The speed (tap for the next one) and the subtitles switch.
  List<Widget> _optionButtons(Color text) {
    final rate = widget.state.rate;
    final label = '${rate == rate.roundToDouble() ? rate.toInt() : rate}×';
    return [
      Tooltip(
        message: l10n.playbackSpeed,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _nextRate,
          child: Container(
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: rate == 1 ? text : const Color(0xFFFF0000),
              ),
            ),
          ),
        ),
      ),
      IconButton(
        padding: EdgeInsets.zero,
        constraints: _button,
        tooltip: l10n.subtitles,
        onPressed: _toggleCaptions,
        icon: Icon(
          _captions ? AppIcons.subtitlesOn : AppIcons.subtitlesOff,
          size: 22,
          color: _captions ? const Color(0xFFFF0000) : text,
        ),
      ),
    ];
  }

  /// Another video instead of this one: the notch's menu, with the search
  /// under YouTube, isn't there while the chat watches something. By the
  /// seek bar, as the row of buttons has no room for it in the narrowest player.
  Widget _searchButton(Color text) => Tooltip(
        message: l10n.search,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => showYoutubeSearch(context, widget.chatCode),
          child: SizedBox(
            width: 34,
            height: 40,
            child: Align(
              alignment: Alignment.centerRight,
              child: Icon(AppIcons.search, size: 20, color: text),
            ),
          ),
        ),
      );

  Widget _closeButton(Color text) => widget.fullscreen
      ? IconButton(
          padding: EdgeInsets.zero,
          constraints: _button,
          tooltip: l10n.exitFullScreen,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Icon(AppIcons.close, size: 18, color: text),
        )
      : IconButton(
          padding: EdgeInsets.zero,
          constraints: _button,
          tooltip: l10n.stopWatching,
          onPressed: () =>
              WatchStore.stop(widget.chatCode).catchError((Object _) {}),
          icon: Icon(AppIcons.close, size: 18, color: text),
        );

  /// Under the video: the seek bar, then the buttons, the play ones in
  /// the middle. Sideways, where height is short, all in one row.
  Widget _controls(Color text) {
    // One row needs about 400: narrower (a moment while the screen
    // turns), the notch's two rows, which shrink rather than overflow.
    if (widget.fullscreen && widget.width >= 400) {
      return Row(
        children: [
          ..._playButtons(text),
          Expanded(child: _seekBar(text)),
          ..._optionButtons(text),
          _closeButton(text),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: _seekBar(text)),
            _searchButton(text),
          ],
        ),
        // The play buttons in the middle; the sides shrink rather than
        // overflow when the player is narrow.
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(children: _optionButtons(text)),
                ),
              ),
            ),
            ..._playButtons(text),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _closeButton(text),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// The video. On phones the plugin draws it in the app's overlay, above
  /// every screen, so anything laid over it must go in through
  /// `controlsBuilder`: put beside it in a Stack, it would stay under it.
  Widget _video() => YoutubePlayer(
        key: _view,
        controller: _player,
        aspectRatio: 16 / 9,
        // Full screen is ours (WatchFullscreen), with our controls.
        autoFullScreen: false,
        enableFullScreenOnVerticalDrag: false,
        // Clear, not the theme's pale surface: the plugin's own loading
        // layer lies above ours and, until the player page answers (some
        // seconds), has no picture, only this color. Our cover under it
        // shows the picture and the spinner meanwhile.
        backgroundColor: Colors.transparent,
        controlsBuilder: (context, _) => _onVideo(),
      );

  /// Over the video: our cover while it loads, "Tap to join" when the
  /// phone wants a tap, and the curtain for moves.
  Widget _onVideo() => Stack(
        fit: StackFit.expand,
        children: [
          ValueListenableBuilder<bool>(
            valueListenable: _cover,
            builder: (context, covered, _) => IgnorePointer(
              child: AnimatedOpacity(
                opacity: covered ? 1 : 0,
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOut,
                child: _coverPicture(),
              ),
            ),
          ),
          ValueListenableBuilder<bool>(
            valueListenable: _needsTap,
            builder: (context, needsTap, _) => !needsTap
                ? const SizedBox.shrink()
                : Center(
                    child: GestureDetector(
                      onTap: () {
                        _player.playVideo();
                        _needsTap.value = false;
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(170),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          l10n.tapToJoin,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
          ValueListenableBuilder<bool>(
            valueListenable: _curtain,
            builder: (context, black, _) => IgnorePointer(
              ignoring: !black,
              child: AnimatedOpacity(
                opacity: black ? 1 : 0,
                duration: _curtainFade,
                child: const ColoredBox(color: Colors.black),
              ),
            ),
          ),
        ],
      );

  /// Black, the video's picture fading in as it arrives (the same one the
  /// plugin shows first, so it is loaded once), a spinner when it plays.
  Widget _coverPicture() => Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: Colors.black),
          Image.network(
            YoutubePlayerController.getThumbnail(
              videoId: widget.state.videoId,
              quality: ThumbnailQuality.high,
            ),
            fit: BoxFit.cover,
            frameBuilder: (_, child, frame, sync) => sync
                ? child
                : AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: const Duration(milliseconds: 250),
                    child: child,
                  ),
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
          if (widget.state.playing)
            const Center(
              child: SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    if (widget.fullscreen) {
      // Controls under the video, not over it: iOS draws the video's web
      // view above anything laid on top of it.
      return Column(
        children: [
          Expanded(child: Center(child: _video())),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: _controls(Colors.white),
            ),
          ),
        ],
      );
    }
    return SizedBox(
      width: widget.width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(borderRadius: BorderRadius.circular(10), child: _video()),
          _controls(context.colorTheme.textSecondary),
        ],
      ),
    );
  }
}

/// The shared video on the whole screen, turned sideways. It follows the
/// chat's state like the small player, so it carries on where that was.
class WatchFullscreen extends StatefulWidget {
  const WatchFullscreen({
    super.key,
    required this.chatCode,
    required this.initial,
    required this.onTakeOver,
    required this.onHandBack,
    this.bloc,
    this.canWrite = true,
  });

  final String chatCode;

  /// Called once the black screen is in, in the frame it takes the player:
  /// the caller stops showing its own then.
  final VoidCallback onTakeOver;

  /// The chat's messages, for the chat beside the video; none, no chat.
  final ChatBloc? bloc;

  /// Whether the chat there has a field (a guest only reads).
  final bool canWrite;

  /// The chat as the notch last saw it, so the player moves over at once
  /// instead of waiting for the chat to load.
  final Map<String, dynamic>? initial;

  /// Called the moment the player leaves full screen, in the same frame,
  /// so the notch takes it back without it being rebuilt.
  final VoidCallback onHandBack;

  /// Opens it: the small video fades to black, the black screen fades in
  /// over the chat, takes the player ([onTakeOver]: the caller stops
  /// showing its own in that frame) and turns sideways, then the video
  /// fades in. Leaving goes the same way back, ending in [onHandBack].
  static Future<void> open(
    BuildContext context,
    String chatCode, {
    required Map<String, dynamic>? chat,
    required VoidCallback onTakeOver,
    required VoidCallback onHandBack,
    ChatBloc? bloc,
    bool canWrite = true,
  }) async {
    final navigator = Navigator.of(context);
    await _livePlayer(chatCode)?.curtainIn();
    await navigator.push(PageRouteBuilder<void>(
      opaque: false,
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, __, ___) => WatchFullscreen(
        chatCode: chatCode,
        initial: chat,
        onTakeOver: onTakeOver,
        onHandBack: onHandBack,
        bloc: bloc,
        canWrite: canWrite,
      ),
      transitionsBuilder: (_, animation, __, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      ),
    ));
  }

  @override
  State<WatchFullscreen> createState() => _WatchFullscreenState();
}

class _WatchFullscreenState extends State<WatchFullscreen> {
  late final Stream<Map<String, dynamic>?> _chat = watchChat(widget.chatCode);

  bool _leaving = false;

  late final WatchChat? _talk = widget.bloc == null
      ? null
      : WatchChat(widget.bloc!, onChange: () {
          if (mounted) setState(() {});
        });

  /// The chat button and the newest message, in the screen's top corners.
  /// The plugin draws the video in the app's overlay above every screen,
  /// so they go in an overlay entry of their own, above it.
  OverlayEntry? _corners;

  void _showCorners() {
    final talk = _talk;
    if (talk == null || _corners != null || !mounted || _leaving) return;
    _corners = OverlayEntry(
      builder: (context) => ListenableBuilder(
        listenable: talk,
        builder: (context, _) {
          final pad = MediaQuery.paddingOf(context);
          // Into the corners: the side insets are for the camera cutout,
          // which sits in the middle of the side, not at the top.
          // Material: outside a screen, text has no style of its own and
          // shows the yellow "unstyled" underline.
          return Material(
            type: MaterialType.transparency,
            child: Stack(
              children: [
                Positioned(
                  top: math.max(8, pad.top) + 12,
                  left: math.max(14, pad.left - 40) + 12,
                  child: _chatToast(talk),
                ),
                if (!talk.panel)
                  Positioned(
                    top: math.max(6, pad.top) + 12,
                    right: math.max(8, pad.right - 44) + 12,
                    child: _chatButton(talk),
                  ),
              ],
            ),
          );
        },
      ),
    );
    Overlay.of(context, rootOverlay: true).insert(_corners!);
  }

  void _hideCorners() {
    _corners?.remove();
    _corners?.dispose();
    _corners = null;
  }

  /// At the screen's top right corner: the chat button with its count.
  /// Hidden while the chat is open (it has its own close).
  Widget _chatButton(WatchChat talk) => DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(30),
          shape: BoxShape.circle,
        ),
        child: WatchChatButton(
          unread: talk.unread,
          open: talk.panel,
          onPressed: talk.togglePanel,
        ),
      );

  /// At the screen's top left corner: the newest message for a moment.
  Widget _chatToast(WatchChat talk) {
    final toast = talk.toast;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, -0.4),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: toast == null
          ? const SizedBox.shrink()
          : WatchChatToast(
              key: ValueKey(toast.id),
              message: toast,
              onTap: talk.togglePanel,
              onDismiss: talk.dismissToast,
            ),
    );
  }

  /// The player is here (taken once the black screen is in).
  bool _taken = false;
  Animation<double>? _routeIn;

  void _takeOver() {
    if (_taken || _leaving || !mounted) return;
    setState(() => _taken = true);
    widget.onTakeOver();
  }

  void _onRouteIn(AnimationStatus status) {
    if (status == AnimationStatus.completed) _takeOver();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_routeIn != null) return;
    _routeIn = ModalRoute.of(context)?.animation;
    final route = _routeIn;
    if (route == null || route.isCompleted) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _takeOver());
    } else {
      route.addStatusListener(_onRouteIn);
    }
  }

  /// The player went back to the notch; only black is left here.
  bool _handedBack = false;

  void _handBack() {
    if (_handedBack || !_taken) return;
    setState(() => _handedBack = true);
    widget.onHandBack();
  }

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    // Turned sideways once the screen has faded in, not during it, so the
    // two movements don't fight.
    Future.delayed(const Duration(milliseconds: 380), () {
      if (!mounted || _leaving) return;
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      // Once turned: in the corners of the sideways screen.
      Future.delayed(const Duration(milliseconds: 400), _showCorners);
    });
  }

  /// Turns upright first, then fades back to the chat.
  Future<void> _leave() async {
    if (_leaving) return;
    // The chat panel goes first: upright, it would leave the video no room.
    setState(() => _leaving = true);
    _hideCorners();
    await _livePlayer(widget.chatCode)?.curtainIn();
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    _handBack();
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _routeIn?.removeStatusListener(_onRouteIn);
    _hideCorners();
    _talk?.dispose();
    if (!_handedBack) widget.onHandBack();
    // Left before taking the player: the notch's is still black.
    if (!_taken) _livePlayer(widget.chatCode)?.curtainOut();
    // Back to portrait, as the rest of the app; freeing all orientations
    // here would turn the screen sideways again for a moment.
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Back gesture or the close button: turn upright, then leave.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: StreamBuilder<Map<String, dynamic>?>(
          stream: _chat,
          initialData: widget.initial,
          builder: (context, snapshot) {
            final state = WatchState.fromChat(snapshot.data);
            if (snapshot.hasData && state == null) {
              // Someone stopped watching: back to the chat.
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _leave();
              });
            }
            if (_handedBack || !_taken) return const SizedBox.expand();
            if (state == null) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            }
            final talk = _talk;
            final player = LayoutBuilder(
              builder: (context, box) => _WatchPlayer(
                key: _playerKey(widget.chatCode, state.videoId),
                chatCode: widget.chatCode,
                state: state,
                width: box.maxWidth,
                fullscreen: true,
              ),
            );
            if (talk == null) return player;
            // The chat beside the video, not over it; only sideways and
            // with room left for the video (not while turning upright).
            return LayoutBuilder(
              builder: (context, box) {
                final side = (box.maxWidth * 0.36).clamp(240.0, 360.0);
                final room = !_leaving &&
                    box.maxWidth > box.maxHeight &&
                    box.maxWidth - side >= 400;
                return Row(
                  children: [
                    Expanded(child: player),
                    if (talk.panel && room)
                      SizedBox(
                        width: side,
                        child: WatchChatPanel(
                          bloc: talk.bloc,
                          chatCode: widget.chatCode,
                          canWrite: widget.canWrite,
                          onClose: talk.togglePanel,
                        ),
                      ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
