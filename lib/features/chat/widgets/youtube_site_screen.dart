import 'package:flutter/material.dart';
import 'package:sinai/api/youtube_api.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/custom_app_bar.dart';
import 'package:sinai/common/state_message.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/features/chat/widgets/watch_together.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

/// The video a YouTube page is about, and whether it is a Short. Null for
/// any other page or site.
({String id, bool short})? videoOfPage(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null || !isYoutubeHost(uri.host)) return null;
  final path = uri.pathSegments;
  final short = path.length > 1 && path.first == 'shorts';
  final id = short || (path.length > 1 && path.first == 'live')
      ? path[1]
      : uri.path == '/watch'
          ? uri.queryParameters['v']
          : null;
  if (id == null || !RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(id)) return null;
  return (id: id, short: short);
}

bool isYoutubeHost(String host) =>
    host == 'youtube.com' || host.endsWith('.youtube.com');

/// YouTube's own mobile site, to search without the limit of
/// [YoutubeApi.search]. Opening a video there starts it for everyone in
/// the chat instead. Shorts open one after another by themselves, so for
/// those a button does it.
class YoutubeSiteScreen extends StatefulWidget {
  const YoutubeSiteScreen({super.key, required this.chatCode, this.query = ''});

  final String chatCode;

  /// Searched for at once; the home page when empty.
  final String query;

  static Route<void> route(String chatCode, {String query = ''}) =>
      MaterialPageRoute<void>(
        builder: (_) => YoutubeSiteScreen(chatCode: chatCode, query: query),
      );

  @override
  State<YoutubeSiteScreen> createState() => _YoutubeSiteScreenState();
}

class _YoutubeSiteScreenState extends State<YoutubeSiteScreen> {
  late final WebViewController _web;

  static const _blank = 'about:blank';

  /// A video is being started: the site is out of sight.
  bool _starting = false;

  /// The site can't be shown: it crashed twice in a row, or there is no
  /// internet.
  bool _failed = false;
  DateTime? _crashedAt;

  /// The Short on screen.
  String? _short;

  @override
  void initState() {
    super.initState();
    // Shorts play in the page: otherwise iOS leaves them black or takes
    // them to its own full screen.
    final params = WebViewPlatform.instance is WebKitWebViewPlatform
        ? WebKitWebViewControllerCreationParams(
            allowsInlineMediaPlayback: true,
            mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
          )
        : const PlatformWebViewControllerCreationParams();
    _web = WebViewController.fromPlatformCreationParams(params)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        // Only YouTube and its consent page: no other site may pass for a
        // part of the app.
        onNavigationRequest: (request) {
          if (!request.isMainFrame || request.url == _blank) {
            return NavigationDecision.navigate;
          }
          final uri = Uri.tryParse(request.url);
          final allowed = uri != null &&
              uri.scheme == 'https' &&
              (isYoutubeHost(uri.host) || uri.host == 'consent.google.com');
          return allowed
              ? NavigationDecision.navigate
              : NavigationDecision.prevent;
        },
        // The site changes pages by itself, without loading them.
        onUrlChange: (change) => _onPage(change.url ?? ''),
        onWebResourceError: _onError,
      ));
    _open();
  }

  /// The page the screen starts with.
  void _open() {
    _web.loadRequest(widget.query.isEmpty
        ? Uri.https('m.youtube.com', '/')
        : Uri.https(
            'm.youtube.com', '/results', {'search_query': widget.query}));
  }

  void _onError(WebResourceError error) {
    if (!mounted) return;
    if (error.errorType == WebResourceErrorType.webContentProcessTerminated) {
      // iOS closed the page (its engine crashed, or memory ran out) and
      // leaves an empty view: load it again, unless it goes on crashing.
      final now = DateTime.now();
      final last = _crashedAt;
      _crashedAt = now;
      if (last == null || now.difference(last) > const Duration(seconds: 15)) {
        _web.reload();
      } else {
        setState(() => _failed = true);
      }
      return;
    }
    // The page itself didn't load. Not every error: a link that was
    // stopped or replaced by another is one too.
    const offline = {
      WebResourceErrorType.hostLookup,
      WebResourceErrorType.connect,
      WebResourceErrorType.timeout,
    };
    // iOS: timed out, no host, can't connect, connection lost, offline.
    const offlineIos = {-1001, -1003, -1004, -1005, -1009};
    if (error.isForMainFrame == true &&
        (offline.contains(error.errorType) ||
            offlineIos.contains(error.errorCode))) {
      setState(() => _failed = true);
    }
  }

  void _retry() {
    _crashedAt = null;
    setState(() => _failed = false);
    _open();
  }

  @override
  void dispose() {
    // The web view outlives the screen for a while: without this a video
    // on the page would keep sounding, over the shared player.
    _web.loadRequest(Uri.parse(_blank));
    super.dispose();
  }

  void _onPage(String url) {
    if (!mounted || _starting) return;
    final video = videoOfPage(url);
    if (video != null && !video.short) {
      _start(video.id, back: true);
    } else if (video?.id != _short) {
      setState(() => _short = video?.id);
    }
  }

  /// Starts [id] for everyone and closes the site, or says why not and
  /// goes [back] to the page before it.
  Future<void> _start(String id, {bool back = false}) async {
    if (_starting) return;
    setState(() => _starting = true);
    try {
      // Its own player is about to start, or plays already.
      _web
          .runJavaScript(
              "document.querySelectorAll('video').forEach((v) => v.pause())")
          .ignore();
      if (await YoutubeApi.playable(id)) {
        await watchTogether(widget.chatCode, id);
        if (mounted) Navigator.of(context).pop();
        return;
      }
      showToast(l10n.videoOnlyOnYoutube);
    } catch (e) {
      debugPrint('Starting the video failed: $e');
      showToast(l10n.couldNotStartVideo, kind: ToastKind.error);
    }
    if (!mounted) return;
    if (back && await _web.canGoBack()) await _web.goBack();
    if (mounted) setState(() => _starting = false);
  }

  /// Back on the site first, then out of it.
  Future<void> _back() async {
    if (!_starting && await _web.canGoBack()) {
      await _web.goBack();
    } else if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _back();
      },
      child: Scaffold(
        backgroundColor: colors.backgroundPrimary,
        appBar: CustomAppBar(
          showBackButton: true,
          onBackPressed: _back,
          title: l10n.youtubeSite,
          actionIcon: AppIcons.close,
          actionTooltip: l10n.close,
          onAction: () => Navigator.of(context).pop(),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              const SizedBox(height: 8),
              Expanded(
                child: _starting
                    ? const Center(child: CircularProgressIndicator())
                    : _failed
                        ? StateMessage(
                            icon: AppIcons.offline,
                            title: l10n.couldNotLoad,
                            subtitle: l10n.checkInternetTryAgain,
                            actionLabel: l10n.tryAgain,
                            onAction: _retry,
                          )
                        : WebViewWidget(controller: _web),
              ),
              // Next to the site, not over it: on iOS it is drawn above
              // everything of Flutter's.
              if (_short case final short? when !_starting && !_failed)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFF0000),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _start(short),
                    icon: const Icon(AppIcons.youtube, size: 18),
                    label: Text(l10n.watchTogether),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
