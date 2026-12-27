import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/api/api_config.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// Something that happened on the backend: a new message, a reaction, a
/// read mark, typing, someone coming online...
class LiveEvent {
  const LiveEvent(this.type, this.chat, this.data);

  /// Sent by the socket itself after it connected again: whatever happened
  /// meanwhile was missed, so screens should reload.
  static const reconnected = 'socket.reconnected';

  final String type;
  final String? chat;
  final dynamic data;
}

/// The one live connection to the backend. It connects with the current
/// access token, reconnects by itself with growing pauses when the network
/// drops, and hands every event to [events].
///
/// The backend keeps a socket only as long as the access token it was
/// opened with (plus two minutes), so a fresh token is sent over it as
/// soon as the app has one; otherwise it is closed with
/// [_tokenExpired] and opened again. [_signedOut]: the session was ended
/// (signed out or the account deleted on another phone).
class LiveSocket {
  LiveSocket([ApiClient? api]) : _api = api ?? ApiClient.instance;

  static final instance = LiveSocket();

  final ApiClient _api;
  final _events = StreamController<LiveEvent>.broadcast();

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Timer? _retry;
  Timer? _renew;
  String? _sentToken;

  static const _tokenExpired = 4001;
  static const _signedOut = 4003;

  /// How often a newer access token is looked for, to send it over the
  /// socket; the backend gives a token two minutes after it runs out.
  static const _renewEvery = Duration(minutes: 1);

  /// The socket pings the backend this often and closes itself when a
  /// pong doesn't come before the next ping. Without it a connection that
  /// died quietly (the backend restarted behind its proxy, the phone
  /// changed networks) looks open forever, and nothing comes over it.
  static const _pingEvery = Duration(seconds: 20);

  /// A handshake that hangs gives up after this and tries again.
  static const _connectTimeout = Duration(seconds: 15);

  /// Bumped by every connection attempt and by [stop]: callbacks of an
  /// older attempt or socket see it changed and do nothing.
  int _generation = 0;
  int _failures = 0;
  bool _wanted = false;
  bool _everConnected = false;

  /// Whether the socket is open right now.
  final connected = ValueNotifier<bool>(false);

  /// Kept open in the background while set: during a call, whose signals
  /// come over this socket.
  bool keepOpen = false;

  Stream<LiveEvent> get events => _events.stream;

  /// Events of one chat.
  Stream<LiveEvent> eventsOf(String chat) =>
      events.where((e) => e.chat == chat || e.type == LiveEvent.reconnected);

  /// Closes the socket while the app is in the background and opens it
  /// again on return, so others see the user go offline at once, as with
  /// "last seen" in other messengers.
  void followAppLifecycle() {
    WidgetsBinding.instance.addObserver(_LifecycleObserver(this));
  }

  /// Opens the connection and keeps it open until [stop]. Called again
  /// while it is down (e.g. back from the background), it tries at once
  /// instead of waiting out the pause between tries.
  void start() {
    if (_wanted) {
      if (!connected.value) {
        _failures = 0;
        _connect();
      }
      return;
    }
    _wanted = true;
    _connect();
  }

  /// Closes it, e.g. on sign-out.
  Future<void> stop() async {
    _wanted = false;
    _generation++;
    _retry?.cancel();
    _renew?.cancel();
    final subscription = _subscription, channel = _channel;
    _subscription = null;
    _channel = null;
    connected.value = false;
    await subscription?.cancel();
    await channel?.sink.close();
  }

  /// Closed again after a call that needed it while the app isn't on
  /// screen; else the user would stay online, and get no pushes.
  void closeIfHidden() {
    keepOpen = false;
    switch (WidgetsBinding.instance.lifecycleState) {
      case AppLifecycleState.resumed || AppLifecycleState.inactive:
        break;
      default:
        unawaited(stop());
    }
  }

  /// Tells the others in [chat] that the user is typing; in a direct chat
  /// with [text], what is in the field, which the other person sees live.
  void sendTyping(String chat, {String? text}) => _send({
        'type': 'typing',
        'chat': chat,
        if (text != null) 'text': text,
      });

  /// Tells them the user stopped, so it doesn't linger on their screens.
  void sendTypingStopped(String chat) =>
      _send({'type': 'typing.stop', 'chat': chat});

  void _send(Map<String, String> message) {
    if (connected.value) _channel?.sink.add(jsonEncode(message));
  }

  /// One try. A newer try or [stop] makes this one stale: it then closes
  /// what it opened and leaves the rest to the newer one. Whatever goes
  /// wrong, even getting the token, ends in another try.
  Future<void> _connect() async {
    if (!_wanted) return;
    _retry?.cancel();
    final generation = ++_generation;
    bool current() => _wanted && generation == _generation;
    try {
      final token = await _api.accessToken();
      if (!current()) return;
      if (token == null) {
        _scheduleRetry();
        return;
      }
      final channel = IOWebSocketChannel.connect(
        ApiConfig.socketUri(token),
        pingInterval: _pingEvery,
        connectTimeout: _connectTimeout,
      );
      await channel.ready;
      if (!current()) {
        channel.sink.close();
        return;
      }
      // A socket of an earlier try that is somehow still open.
      _subscription?.cancel();
      _channel?.sink.close();
      _channel = channel;
      _sentToken = token;
      _renew?.cancel();
      _renew = Timer.periodic(_renewEvery, (_) => _sendFreshToken());
      _failures = 0;
      connected.value = true;
      if (_everConnected) {
        _events.add(const LiveEvent(LiveEvent.reconnected, null, null));
      }
      _everConnected = true;
      void closed() {
        if (generation == _generation) _onClosed(channel.closeCode);
      }

      _subscription = channel.stream.listen(
        _onMessage,
        onDone: closed,
        onError: (_) => closed(),
        cancelOnError: true,
      );
    } catch (e) {
      debugPrint('Live socket: could not connect: $e');
      if (current()) _scheduleRetry();
    }
  }

  void _onMessage(dynamic raw) {
    try {
      final json = jsonDecode(raw as String) as Map<String, dynamic>;
      _events.add(LiveEvent(
        json['type'] as String,
        json['chat'] as String?,
        json['data'],
      ));
    } catch (e) {
      debugPrint('Live socket: bad event: $e');
    }
  }

  /// Sends the current access token when it is newer than the one the
  /// socket has, so the backend keeps the socket open.
  Future<void> _sendFreshToken() async {
    final String? token;
    try {
      token = await _api.accessToken();
    } catch (_) {
      return; // Offline: the next minute tries again.
    }
    if (token == null || token == _sentToken || !connected.value) return;
    _channel?.sink.add(jsonEncode({'type': 'auth', 'token': token}));
    _sentToken = token;
  }

  void _onClosed(int? code) {
    debugPrint('Live socket: closed ($code)');
    _renew?.cancel();
    connected.value = false;
    _channel = null;
    _subscription = null;
    if (code == _tokenExpired) {
      // Not a network problem: come back at once with a fresh token.
      _failures = 0;
    } else if (code == _signedOut) {
      debugPrint('Live socket: the session was ended');
    }
    _scheduleRetry();
  }

  /// Waits 1, 2, 4... up to 30 seconds between tries, with some jitter so
  /// phones don't all come back at the same moment after an outage.
  void _scheduleRetry() {
    if (!_wanted) return;
    _retry?.cancel();
    final seconds = math.min(30, 1 << math.min(_failures, 5));
    _failures++;
    final jitter = math.Random().nextInt(1000);
    _retry = Timer(Duration(seconds: seconds, milliseconds: jitter), _connect);
  }
}

class _LifecycleObserver with WidgetsBindingObserver {
  _LifecycleObserver(this.socket);

  final LiveSocket socket;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        socket.start();
      case AppLifecycleState.paused || AppLifecycleState.detached:
        if (!socket.keepOpen) socket.stop();
      case AppLifecycleState.inactive || AppLifecycleState.hidden:
        // Brief: a call banner, the app switcher. Stays connected.
        break;
    }
  }
}
