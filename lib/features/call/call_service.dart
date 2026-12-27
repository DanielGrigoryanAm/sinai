import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:sinai/common/screen_awake.dart';
import 'package:sinai/features/call/ringtones.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/api/api_config.dart';
import 'package:sinai/api/chats_api.dart';
import 'package:sinai/api/live_socket.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/features/call/call_log.dart';
import 'package:sinai/features/call/system_call.dart';
import 'package:sinai/features/chat/widgets/watch_together.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/notifications/notification_service.dart';

/// Where a call is.
enum CallPhase {
  /// Ours, ringing on the other phone.
  outgoing,

  /// Theirs, ringing here.
  incoming,

  /// Answered; the phones are finding a way to each other.
  connecting,

  /// Talking.
  active,

  /// Over; shown for a moment before the call screen goes away.
  ended,
}

/// The call on this phone, as the call screen shows it.
@immutable
class CallState {
  const CallState({
    required this.id,
    required this.chat,
    required this.peerName,
    this.peerPhoto,
    required this.video,
    required this.outgoing,
    required this.phase,
    this.connectedAt,
    this.muted = false,
    this.speaker = false,
    this.camera = false,
    this.frontCamera = true,
    this.remoteVideo = false,
    this.reconnecting = false,
    this.endText,
  });

  final String id;
  final String chat;
  final String peerName;
  final String? peerPhoto;
  final bool video;

  /// This phone rang the other one.
  final bool outgoing;
  final CallPhase phase;

  /// When the voices first met: the call's timer starts here.
  final DateTime? connectedAt;
  final bool muted;
  final bool speaker;

  /// Our camera is on and sent.
  final bool camera;

  /// The camera in use is the front one (its preview is mirrored).
  final bool frontCamera;

  /// The other side's camera is on: their video shows instead of the photo.
  final bool remoteVideo;

  /// The connection dropped (e.g. Wi-Fi to mobile data) and is being found
  /// again.
  final bool reconnecting;

  /// Why it ended, e.g. "Declined", while [phase] is ended.
  final String? endText;

  CallState copyWith({
    String? peerName,
    String? peerPhoto,
    CallPhase? phase,
    DateTime? connectedAt,
    bool? muted,
    bool? speaker,
    bool? camera,
    bool? frontCamera,
    bool? remoteVideo,
    bool? reconnecting,
    String? endText,
  }) =>
      CallState(
        id: id,
        chat: chat,
        peerName: peerName ?? this.peerName,
        peerPhoto: peerPhoto ?? this.peerPhoto,
        video: video,
        outgoing: outgoing,
        phase: phase ?? this.phase,
        connectedAt: connectedAt ?? this.connectedAt,
        muted: muted ?? this.muted,
        speaker: speaker ?? this.speaker,
        camera: camera ?? this.camera,
        frontCamera: frontCamera ?? this.frontCamera,
        remoteVideo: remoteVideo ?? this.remoteVideo,
        reconnecting: reconnecting ?? this.reconnecting,
        endText: endText ?? this.endText,
      );
}

/// One-to-one calls over WebRTC. The backend rings the other phone and
/// passes the WebRTC signals (`/v1/calls`, `call.*` socket events); the
/// voice itself goes straight between the phones, or through our TURN
/// server when they can't reach each other.
///
/// Who does what: the caller makes the offer once the call is answered;
/// the callee answers it. ICE candidates are sent in small batches.
///
/// Video: the camera's track joins the voice's stream. The first time a
/// side turns its camera on during a call, it offers again (either side
/// may); later it is only switched on and off, and a `media` signal tells
/// the other side to show the video or the photo.
class CallService {
  CallService([ApiClient? api]) : _api = api ?? ApiClient.instance {
    state.addListener(_keepScreenOn);
  }

  /// The screen stays on through a video call (pictures on either side),
  /// from ringing to the end; a voice call leaves it to the phone (and
  /// the proximity sensor at the ear).
  void _keepScreenOn() {
    final call = state.value;
    final on = call != null &&
        call.phase != CallPhase.ended &&
        (call.video || call.camera || call.remoteVideo);
    on ? ScreenAwake.hold('call') : ScreenAwake.release('call');
  }

  static final instance = CallService();

  final ApiClient _api;

  /// The current call; null when there is none.
  final state = ValueNotifier<CallState?>(null);

  /// The call screen is folded into a bar, so the chat can be used.
  final minimized = ValueNotifier<bool>(false);

  bool get busy => state.value != null && state.value!.phase != CallPhase.ended;

  StreamSubscription<LiveEvent>? _events;
  List<Map<String, dynamic>> _iceServers = const [];
  RTCPeerConnection? _pc;
  MediaStream? _local;

  /// Our camera while it is open, and what sends it once connected.
  MediaStream? _camera;
  RTCRtpSender? _videoSender;

  /// Our camera's picture, and theirs.
  final localVideo = RTCVideoRenderer();
  final remoteVideo = RTCVideoRenderer();

  /// The offer that came before this phone was ready for it.
  RTCSessionDescription? _pendingOffer;

  /// Their video as it came (onTrack), to attach the renderer to again
  /// if no picture shows; and the check that looks for that.
  MediaStream? _remoteStream;
  MediaStreamTrack? _remoteTrack;
  Timer? _frameCheck;

  /// Candidates from the other side that came before its description.
  final _pendingRemote = <RTCIceCandidate>[];
  bool _remoteSet = false;

  /// Our candidates, gathered for one request.
  final _outgoingIce = <Map<String, dynamic>>[];
  Timer? _iceFlush;
  Timer? _alive;
  Timer? _ring;
  Timer? _connectTimeout;

  /// The phones' own line, beside the voice: "bye" when one hangs up, so
  /// the other knows even when the backend doesn't (e.g. it restarted).
  RTCDataChannel? _control;

  /// The connection is lost: found again by an ICE restart, or given up.
  Timer? _reconnect;
  Timer? _giveUp;

  /// The backend forgot the call (restarted) while the phones still talk.
  bool _serverLost = false;

  /// "bye" went out on the control line just now.
  bool _saidBye = false;

  /// Native helpers: ringtone, ringback, proximity (`MainActivity.kt`,
  /// `AppDelegate.swift`).
  static const _native = MethodChannel('sinai/ringtone');
  bool _ringback = false;

  /// Where the ringback is playing: from the speaker or at the ear.
  bool _ringbackSpeaker = false;
  bool _proximity = false;

  /// Calls answered on the system screen and then let go of there.
  final _leftSystem = <String>{};

  /// Calls answered on the system screen that the app is taking over.
  final _takingSystem = <String>{};

  static bool get _ios => defaultTargetPlatform == TargetPlatform.iOS;

  static bool get _onScreen => switch (WidgetsBinding.instance.lifecycleState) {
        AppLifecycleState.resumed || AppLifecycleState.inactive => true,
        _ => false,
      };

  /// iPhones: the call ringing on the system screen, watched from here, so
  /// that it stops when the caller gives up or another phone answers.
  String? _systemRing;
  Timer? _systemRingCheck;

  /// A video call answered while the app wasn't on screen (a locked
  /// iPhone): the camera opens once it is, and the call is connected.
  bool _cameraLater = false;

  /// The ongoing-call notification and its foreground service (Android),
  /// which keep the microphone and camera on in the background.
  void _ongoing(bool on) => unawaited(_ongoingAsync(on));

  Future<void> _ongoingAsync(bool on) async {
    final s = state.value;
    if (!on || s == null) {
      await _native.invokeMethod('ongoingStop').catchError((_) {});
      return;
    }
    // With what's needed to end the call if the app is swiped away
    // (OngoingCallService.onTaskRemoved); sent again with each alive, so
    // the token stays current.
    final token = await _api.accessToken().catchError((_) => null);
    await _native.invokeMethod('ongoingStart', {
      'name': s.peerName,
      'video': s.camera,
      'endUrl': ApiConfig.uri('/v1/calls/${s.id}/end').toString(),
      'token': token,
    }).catchError((_) {});
  }

  /// The user pressed Speaker in this call: their choice, not headphones.
  bool _speakerChosen = false;

  Future<void> _applyRoute() async {
    final s = state.value;
    if (s == null) return;
    _log('sound: ${s.speaker ? 'speaker' : 'earpiece/headphones'}');
    await (!s.speaker
            ? Helper.setSpeakerphoneOn(false)
            : _speakerChosen
                ? Helper.setSpeakerphoneOn(true)
                // A video call starts on the speaker unless headphones are in.
                : Helper.setSpeakerphoneOnButPreferBluetooth())
        .catchError((_) {});
  }

  /// Starts listening for calls; once, at app start.
  void start() {
    if (_events != null) return;
    WidgetsBinding.instance.addObserver(_Lifecycle(this));
    _events = LiveSocket.instance.events.listen(_onEvent);
    state.addListener(_followState);
    unawaited(localVideo.initialize());
    unawaited(remoteVideo.initialize());
    // The system call screen (app was closed or in the background).
    SystemCall.events.listen(
      _onSystemEvent,
      onError: (Object e) => debugPrint('System call event: $e'),
    );
    unawaited(SystemCall.setUp());
    unawaited(_takeAnsweredSystemCall());
  }

  // The system call screen

  void _onSystemEvent(CallEvent? event) {
    if (event != null && busy) _log('system: ${event.eventName}');
    switch (event) {
      case CallEventActionCallIncoming(:final callKitParams) when _ios:
        _watchSystemRing(callKitParams);
      // Comes for calls long over too: the plugin's timer isn't stopped.
      case CallEventActionCallTimeout(:final id)
          when _ios && SystemCall.callId(id).toLowerCase() == _systemRing:
        _unwatchSystemRing();
        if (!busy) LiveSocket.instance.closeIfHidden();
      // The system screen's Mute button, or the echo of ours.
      case CallEventActionCallToggleMute(:final id, :final isMuted) when _ios:
        final s = state.value;
        if (s != null &&
            SystemCall.callId(id).toLowerCase() == s.id &&
            s.muted != isMuted) {
          toggleMute();
        }
      case CallEventActionCallAccept(:final callKitParams):
        unawaited(_acceptFromSystem(callKitParams));
      case CallEventActionCallDecline(:final callKitParams):
        final id = callKitParams.extra?['callId'];
        if (id == state.value?.id && state.value?.phase == CallPhase.incoming) {
          _end(l10n.declined);
        }
        if (_ios) {
          _unwatchSystemRing();
          if (!busy) LiveSocket.instance.closeIfHidden();
        }
        unawaited(SystemCall.decline(callKitParams));
      case CallEventActionCallEnded(:final callKitParams):
        // Hung up from the system's call screen, unless it is us letting
        // go of it after answering there.
        final id = SystemCall.callId(callKitParams.id);
        if (_leftSystem.contains(id)) break;
        if (busy && id == state.value?.id) unawaited(hangUp());
      default:
        break;
    }
  }

  /// The app was opened by answering on the system screen.
  Future<void> _takeAnsweredSystemCall() async {
    try {
      final calls = await FlutterCallkitIncoming.activeCalls();
      for (final c in calls) {
        if (c.isAccepted && c.extra?['declineToken'] != null) {
          await _acceptFromSystem(c);
          return;
        }
        // The push started the app, and it still rings.
        if (_ios && c.extra?['declineToken'] != null) _watchSystemRing(c);
      }
    } catch (_) {}
  }

  /// An iPhone rings on the system screen. The push that it stopped can't
  /// be sent there, so while it rings the socket is kept open, even with
  /// the app closed, and the backend is asked too. The phone is asked as
  /// well whether it was answered: should that event get lost, the caller
  /// would hear it ring on while this phone shows the call as taken.
  void _watchSystemRing(CallKitParams params) {
    final id = params.extra?['callId'];
    if (id is! String || id.isEmpty || _systemRing == id) return;
    // The app had begun to ring by itself: the system screen takes over.
    if (state.value?.id == id && state.value?.phase == CallPhase.incoming) {
      _stopRinging();
      _finish();
    }
    _systemRing = id;
    LiveSocket.instance
      ..keepOpen = true
      ..start();
    _systemRingCheck?.cancel();
    var ticks = 0;
    _systemRingCheck = Timer.periodic(const Duration(seconds: 1), (timer) {
      // The backend ends an unanswered call after 45 s.
      if (_systemRing != id || ++ticks > 60) {
        timer.cancel();
        return;
      }
      unawaited(_checkSystemAnswer(id));
      if (ticks % 3 == 0) unawaited(_checkSystemRing(id));
    });
    unawaited(_checkSystemRing(id));
  }

  Future<void> _checkSystemAnswer(String id) async {
    final call = await SystemCall.active(id);
    if (call == null || !call.isAccepted || _systemRing != id) return;
    await _acceptFromSystem(call);
  }

  Future<void> _checkSystemRing(String id) async {
    try {
      final res = await _api.get('/v1/calls/current') as Map<String, dynamic>;
      final call = res['call'] as Map<String, dynamic>?;
      if (call?['id'] != id) {
        await _systemRingOver(id);
      } else if (call?['status'] != 'ringing') {
        await _systemRingOver(id, answered: true);
      }
    } catch (_) {
      // Offline, or not signed in yet: asked again.
    }
  }

  /// It stopped ringing, not by this phone.
  Future<void> _systemRingOver(String id, {bool answered = false}) async {
    if (_systemRing != id) return; // answered or declined here meanwhile
    _unwatchSystemRing();
    await SystemCall.stopRinging(id, answered: answered);
    if (!busy) LiveSocket.instance.closeIfHidden();
  }

  void _unwatchSystemRing() {
    _systemRing = null;
    _systemRingCheck?.cancel();
    _systemRingCheck = null;
  }

  /// Answered on the system screen: the app takes the call over.
  Future<void> _acceptFromSystem(CallKitParams params) async {
    final extra = params.extra ?? const {};
    final id = extra['callId'] as String?;
    final chat = extra['chat'] as String?;
    if (id == null || chat == null) return;
    // Both the event and the start-up check report the same answer; only
    // the first one takes it.
    if (!_takingSystem.add(id)) return;
    if (state.value?.id == id && state.value?.phase != CallPhase.incoming) {
      return; // taken already
    }
    _unwatchSystemRing();
    if (!_ios) {
      // Answered on a locked phone: the app comes up over the lock screen
      // first. Hidden behind it, Android wouldn't let it use the microphone
      // or start its call service.
      _overLock(true);
      await _waitVisible();
      // Another app screen opened for the answer takes the call: an older
      // one, still alive in the background, answering too would be turned
      // away by the backend and end the call on its side (2026-12-21).
      if (!_onScreen && !await SystemCall.isLatestScreen()) {
        debugPrint('Answered call $id left to the newer app screen');
        _takingSystem.remove(id);
        if (!busy) _overLock(false);
        return;
      }
      // Out of the Telecom call before the microphone opens: inside it the
      // system owns the sound and the speaker can't be used. (On iPhones it
      // stays CallKit's, see [SystemCall].)
      _leftSystem.add(id);
      await SystemCall.end(id);
    }
    if (state.value?.id != id) {
      if (busy) return;
      _begin(CallState(
        id: id,
        chat: chat,
        peerName: '${extra['callerName'] ?? ''}',
        video: extra['video'] == true,
        outgoing: false,
        phase: CallPhase.incoming,
      ));
      unawaited(_fillPeer(null));
    }
    await accept(fromSystem: true);
    // On a locked phone the camera may have opened while Android still
    // took the app for hidden, and give no picture: open it once more.
    if (!_ios && (state.value?.camera ?? false)) {
      Future.delayed(const Duration(seconds: 2), _restartCamera);
    }
  }

  // What the user does

  /// Rings the other person of a chat of two.
  Future<void> call(String chat, {bool video = false}) async {
    if (busy) {
      showToast(l10n.alreadyInCall, kind: ToastKind.error);
      return;
    }
    try {
      final res = await _api.post(
        '/v1/chats/${chat.toUpperCase()}/calls',
        {'video': video},
      ) as Map<String, dynamic>;
      final call = res['call'] as Map<String, dynamic>;
      _takeIce(res);
      _ownAudio();
      // At once: the answer may come any moment.
      _begin(CallState(
        id: call['id'] as String,
        chat: chat.toUpperCase(),
        peerName: '',
        video: video,
        outgoing: true,
        phase: CallPhase.outgoing,
      ));
      unawaited(_fillPeer(call['calleeId'] as String));
      // Asks for the microphone now, while it rings, not after the answer;
      // a video call shows our camera meanwhile.
      final id = call['id'] as String;
      await _openMicrophone();
      if (!await _still(id)) return;
      if (video) await _openCamera();
      if (!await _still(id)) return;
      // The ongoing-call notification keeps the microphone working if the
      // app goes to the background; started once the microphone is ours,
      // since Android fixes what its service may use at the start.
      _ongoing(true);
    } on ApiException catch (e) {
      showToast(
        switch (e.code) {
          'busy' => l10n.theyInAnotherCall,
          'in_call' => l10n.alreadyInCall,
          _ => e.status == 400 ? l10n.callsOnlyForTwo : l10n.couldNotCall,
        },
        kind: ToastKind.error,
      );
    } catch (e) {
      // E.g. no microphone access.
      _log('could not start: $e');
      showToast(l10n.couldNotCallMic, kind: ToastKind.error);
      if (state.value != null) {
        await hangUp();
        _finish();
      }
    }
  }

  /// Answers the call ringing here. [fromSystem]: answered on the system
  /// screen (only noted in the call log).
  Future<void> accept({bool fromSystem = false}) async {
    final s = state.value;
    if (s == null || s.phase != CallPhase.incoming) return;
    _log('accept${fromSystem ? ' (system screen)' : ''}, socket '
        '${LiveSocket.instance.connected.value ? 'up' : 'down'}');
    _stopRinging();
    if (!fromSystem) _ownAudio();
    state.value = s.copyWith(phase: CallPhase.connecting);
    try {
      // The caller sends its offer as soon as we answer, over the socket:
      // it must be up first (the app may have just been opened).
      await _socketUp();
      if (!await _still(s.id)) return;
      final res =
          await _api.post('/v1/calls/${s.id}/accept') as Map<String, dynamic>;
      _takeIce(res);
      await _openMicrophone();
      if (!await _still(s.id)) return;
      if (s.video) {
        // iOS gives no camera to an app that isn't on screen.
        _cameraLater = _ios && !_onScreen;
        if (!_cameraLater) await _openCamera();
      }
      if (!await _still(s.id)) return;
      _ongoing(true);
      await _createConnection();
      if (!await _still(s.id)) return;
      // The offer may have come while this phone got ready.
      if (_pendingOffer case final offer?) {
        _pendingOffer = null;
        await _answer(offer);
      }
      _startAlive();
    } catch (e) {
      _log('could not answer: $e');
      // Hung up by the caller a moment before: not a connection problem.
      _end(e is ApiException && e.isNotFound
          ? l10n.callEnded
          : l10n.couldNotConnect);
    }
  }

  /// This call isn't CallKit's: WebRTC turns the sound on by itself.
  void _ownAudio() {
    if (_ios) unawaited(_native.invokeMethod('ownAudio').catchError((_) {}));
  }

  Future<void> _openLateCamera() async {
    final s = state.value;
    if (!_cameraLater ||
        s == null ||
        s.phase != CallPhase.active ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    _cameraLater = false;
    if (!s.camera) await toggleCamera();
  }

  Future<void> _socketUp() async {
    final socket = LiveSocket.instance;
    socket.start();
    if (socket.connected.value) return;
    final up = Completer<void>();
    void check() {
      if (socket.connected.value && !up.isCompleted) up.complete();
    }

    socket.connected.addListener(check);
    try {
      await up.future.timeout(const Duration(seconds: 6));
    } catch (_) {
      // Answer anyway; the offer may still come.
    } finally {
      socket.connected.removeListener(check);
    }
  }

  /// Hangs up, cancels or declines, whatever the call is at.
  Future<void> hangUp() async {
    final s = state.value;
    if (s == null) return;
    if (s.phase == CallPhase.ended) {
      _finish();
      return;
    }
    unawaited(_api.post('/v1/calls/${s.id}/end').catchError((_) => null));
    _sayBye();
    _end(switch (s.phase) {
      CallPhase.incoming => l10n.declined,
      CallPhase.outgoing => l10n.canceled,
      _ => l10n.callEnded,
    });
  }

  void toggleMute() {
    final s = state.value;
    if (s == null) return;
    final muted = !s.muted;
    for (final track in _local?.getAudioTracks() ?? <MediaStreamTrack>[]) {
      track.enabled = !muted;
    }
    state.value = s.copyWith(muted: muted);
    if (_ios) {
      // The system screen shows it too, when this is its call.
      unawaited(SystemCall.active(s.id).then((call) async {
        if (call != null) {
          await FlutterCallkitIncoming.muteCall(call.id, isMuted: muted);
        }
      }).catchError((Object _) {}));
    }
  }

  /// Turns our camera on or off. The first time in a call it offers the
  /// connection again, so the video has a way to the other side.
  Future<void> toggleCamera() async {
    final s = state.value;
    if (s == null || s.phase == CallPhase.ended) return;
    _log('camera ${s.camera ? 'off' : 'on'}');
    _cameraLater = false;
    if (s.camera) {
      // Really closed (not just muted): opened again fresh when turned on,
      // which also brings back a camera Android stopped meanwhile.
      state.value = s.copyWith(camera: false);
      unawaited(_signal('media', {'video': false}).catchError((_) {}));
      await _videoSender?.replaceTrack(null).catchError((_) {});
      await _closeCamera();
      return;
    }
    if (!await _openCamera()) return;
    if (_videoSender != null) {
      await _videoSender!
          .replaceTrack(_camera?.getVideoTracks().firstOrNull)
          .catchError((Object e) => _log('camera swap failed: $e'));
    }
    // Video sounds better from the speaker.
    if (!(state.value?.speaker ?? true)) await toggleSpeaker();
    // The background service may now use the camera too.
    _ongoing(true);
    final pc = _pc;
    if (pc != null && _videoSender == null) {
      await _sendCamera(pc);
      await _offer();
    }
    unawaited(_signal('media', {'video': true}).catchError((_) {}));
  }

  Future<void> _closeCamera() async {
    final camera = _camera;
    _camera = null;
    localVideo.srcObject = null;
    try {
      for (final t in camera?.getTracks() ?? <MediaStreamTrack>[]) {
        await t.stop();
      }
      await camera?.dispose();
    } catch (_) {}
  }

  /// Opens the camera again, in place, e.g. when the app is back on screen
  /// (Android stops the camera of apps that aren't): the other side gets
  /// the new picture without the connection being offered again.
  Future<void> _restartCamera() async {
    final s = state.value;
    if (s == null || !s.camera || s.phase == CallPhase.ended) return;
    _log('restarting camera');
    final front = s.frontCamera;
    await _videoSender?.replaceTrack(null).catchError((_) {});
    await _closeCamera();
    if (!await _openCamera()) return;
    if (!front) await flipCamera();
    await _videoSender
        ?.replaceTrack(_camera?.getVideoTracks().firstOrNull)
        .catchError((Object e) => _log('camera swap failed: $e'));
  }

  /// Front camera to back and back.
  Future<void> flipCamera() async {
    final track = _camera?.getVideoTracks().firstOrNull;
    final s = state.value;
    if (track == null || s == null) return;
    try {
      await Helper.switchCamera(track);
      state.value = state.value?.copyWith(frontCamera: !s.frontCamera);
    } catch (e) {
      _log('could not switch camera: $e');
    }
  }

  Future<void> toggleSpeaker() async {
    final s = state.value;
    if (s == null) return;
    final speaker = !s.speaker;
    _speakerChosen = true;
    state.value = state.value?.copyWith(speaker: speaker);
    await _applyRoute();
  }

  // Events from the backend

  void _onEvent(LiveEvent e) {
    if (e.type == LiveEvent.reconnected) {
      unawaited(_recheck());
      return;
    }
    if (!e.type.startsWith('call.') || e.data is! Map) return;
    final data = (e.data as Map).cast<String, dynamic>();
    final id = data['id'] as String?;
    switch (e.type) {
      case 'call.incoming':
        unawaited(_incoming(data));
      case 'call.accepted' when _systemRing != null && id == _systemRing:
        unawaited(_systemRingOver(id!, answered: true));
      case 'call.ended' when _systemRing != null && id == _systemRing:
        unawaited(_systemRingOver(id!));
      case 'call.accepted' when id == state.value?.id:
        unawaited(_accepted());
      case 'call.signal' when id == state.value?.id:
        unawaited(_onSignal(data['kind'] as String?, data['data']));
      case 'call.ended' when id == state.value?.id:
        _end(_endText(data['reason'] as String?));
    }
  }

  Future<void> _incoming(Map<String, dynamic> call) async {
    if (busy) return; // the backend wouldn't ring a busy phone anyway
    // Already ringing on the system screen (the push came first): that
    // screen answers it.
    final id = call['id'] as String;
    if (await SystemCall.active(id) != null) return;
    // An iPhone rings there with the app open too; its push may be a
    // moment behind. Should it not come, the app rings by itself.
    if (_ios && await _callToken() != null) {
      for (var i = 0; i < 8; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
        if (busy || _systemRing == id || await SystemCall.active(id) != null) {
          return;
        }
      }
      // Still ringing after that wait?
      final res = await _api
          .get('/v1/calls/current')
          .catchError((Object _) => null) as Map<String, dynamic>?;
      final now = res?['call'] as Map<String, dynamic>?;
      if (now?['id'] != id || now?['status'] != 'ringing') return;
    }
    if (busy) return;
    _begin(CallState(
      id: call['id'] as String,
      chat: call['chat'] as String,
      peerName: '',
      video: call['video'] == true,
      outgoing: false,
      phase: CallPhase.incoming,
    ));
    unawaited(_fillPeer(call['callerId'] as String));
    _startRinging();
  }

  Future<String?> _callToken() =>
      NotificationService.callToken().catchError((Object _) => null);

  /// The phone's own ringtone and a buzz until answered. Android plays the
  /// user's ringtone in a loop (silent mode silences it); iOS has only
  /// short system sounds here, so one repeats (only when CallKit doesn't ring).
  void _startRinging() {
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    if (!ios) {
      unawaited(_native.invokeMethod('start', {
        'ringtone': Ringtones.instance.value,
      }).catchError((_) {}));
    }
    var tick = 0;
    void beat() {
      HapticFeedback.heavyImpact();
      Future.delayed(
          const Duration(milliseconds: 180), HapticFeedback.heavyImpact);
      if (ios && tick % 2 == 0) {
        unawaited(_native.invokeMethod('start').catchError((_) {}));
      }
      tick++;
    }

    beat();
    _ring = Timer.periodic(const Duration(milliseconds: 1500), (_) => beat());
  }

  void _stopRinging() {
    _ring?.cancel();
    _ring = null;
    unawaited(_native.invokeMethod('stop').catchError((_) {}));
  }

  /// Our call was answered, here or on another of the callee's phones.
  Future<void> _accepted() async {
    final s = state.value;
    if (s == null) return;
    _log('answered (event)');
    if (!s.outgoing) {
      // Answered on another phone of ours: this one stops ringing.
      if (s.phase == CallPhase.incoming) {
        _end(l10n.answeredElsewhere, quiet: true);
      }
      return;
    }
    state.value = s.copyWith(phase: CallPhase.connecting);
    try {
      await _openMicrophone();
      if (!await _still(s.id)) return;
      await _createConnection();
      if (!await _still(s.id)) return;
      await _offer();
      _startAlive();
    } catch (e) {
      _log('could not connect: $e');
      unawaited(hangUp());
    }
  }

  Future<void> _onSignal(String? kind, Object? data) async {
    if (kind != 'ice') _log('got $kind');
    try {
      switch (kind) {
        case 'offer':
          final offer = _description(data);
          if (_pc == null) {
            _pendingOffer = offer;
          } else {
            await _answer(offer);
          }
        case 'answer':
          await _pc?.setRemoteDescription(_description(data));
          await _remoteReady();
        case 'media':
          final video = (data as Map?)?['video'] == true;
          state.value = state.value?.copyWith(remoteVideo: video);
        case 'ice':
          _log('got ${(data as List?)?.length ?? 0} candidates'
              '${_remoteSet ? '' : ' (held)'}');
          for (final c in data ?? const []) {
            final m = (c as Map).cast<String, dynamic>();
            final candidate = RTCIceCandidate(
              m['candidate'] as String?,
              m['sdpMid'] as String?,
              (m['sdpMLineIndex'] as num?)?.toInt(),
            );
            if (_remoteSet && _pc != null) {
              await _pc!.addCandidate(candidate);
            } else {
              _pendingRemote.add(candidate);
            }
          }
      }
    } catch (e) {
      _log('bad signal $kind: $e');
    }
  }

  // WebRTC

  Future<void> _openMicrophone() async {
    if (_local != null) return;
    _local = await navigator.mediaDevices.getUserMedia({
      'audio': {
        'echoCancellation': true,
        'noiseSuppression': true,
        'autoGainControl': true,
      },
      'video': false,
    });
    // The earpiece, as in a phone call (or headphones when connected); a
    // video call uses the speaker unless headphones are connected.
    final speaker = state.value?.video ?? false;
    await (speaker
            ? Helper.setSpeakerphoneOnButPreferBluetooth()
            : Helper.setSpeakerphoneOn(false))
        .catchError((_) {});
    state.value = state.value?.copyWith(speaker: speaker);
  }

  /// Opens the front camera and shows it; false when it can't be had.
  Future<bool> _openCamera() async {
    if (_camera != null) return true;
    _log('opening camera');
    try {
      _camera = await navigator.mediaDevices.getUserMedia({
        'audio': false,
        'video': {
          'facingMode': 'user',
          'width': 640,
          'height': 480,
          'frameRate': 24,
        },
      });
    } catch (e) {
      _log('no camera: $e');
      showToast(l10n.allowCameraForVideo, kind: ToastKind.error);
      return false;
    }
    localVideo.srcObject = _camera;
    state.value = state.value?.copyWith(camera: true, frontCamera: true);
    return true;
  }

  /// Adds the camera to the connection, in the voice's stream.
  Future<void> _sendCamera(RTCPeerConnection pc) async {
    final track = _camera?.getVideoTracks().firstOrNull;
    if (track == null || _videoSender != null) return;
    _videoSender = await pc.addTrack(track, _local!);
  }

  /// Offers the connection: first by the caller, again by whoever adds
  /// the camera later.
  Future<void> _offer() async {
    _log('making offer');
    final offer = await _pc!.createOffer({});
    await _pc!.setLocalDescription(offer);
    await _signal('offer', offer.toMap());
  }

  /// The connection being made, so a second ask waits for it rather than
  /// making another (_pc is set only at the end).
  Future<void>? _creating;

  Future<void> _createConnection() {
    if (_pc != null) return Future.value();
    return _creating ??= _makeConnection().whenComplete(() => _creating = null);
  }

  Future<void> _makeConnection() async {
    final pc = await createPeerConnection({
      'iceServers': _iceServers,
      'sdpSemantics': 'unified-plan',
    });
    // Listened to before anything else, and the connection is ours (_pc)
    // only once it is whole: an offer that comes meanwhile waits in
    // _pendingOffer. Answered on a half-made connection, its video track
    // came before onTrack was set and the callee saw black.
    pc.onIceConnectionState = (s) => _log('ice: ${s.name}');
    pc.onSignalingState = (s) => _log('signaling: ${s.name}');
    pc.onTrack = (event) {
      _log('track: ${event.track.kind}, ${event.streams.length} streams');
      if (event.track.kind != 'video' || event.streams.isEmpty) return;
      _remoteStream = event.streams.first;
      _remoteTrack = event.track;
      unawaited(_showRemote());
      state.value = state.value?.copyWith(remoteVideo: true);
    };
    pc.onIceCandidate = (c) {
      if (c.candidate == null) return;
      _outgoingIce.add(Map<String, dynamic>.from(c.toMap() as Map));
      _iceFlush ??= Timer(const Duration(milliseconds: 150), _flushIce);
    };
    pc.onConnectionState = _onConnectionState;
    for (final track in _local?.getTracks() ?? <MediaStreamTrack>[]) {
      await pc.addTrack(track, _local!);
    }
    await _sendCamera(pc);
    // Made the same on both sides (negotiated, id 0), so it needs no
    // signalling of its own; it rides in the first offer.
    _control = await pc.createDataChannel(
      'control',
      RTCDataChannelInit()
        ..negotiated = true
        ..id = 0,
    );
    _control!.onMessage = (message) {
      if (message.text != 'bye') return;
      // Also tells the backend, in case the other phone's request didn't
      // get there; otherwise both stay "in a call" until it times out.
      final id = state.value?.id;
      if (id != null) {
        unawaited(_api.post('/v1/calls/$id/end').catchError((_) => null));
      }
      _end(l10n.callEnded);
    };
    _pc = pc;
    // The other side's voice plays by itself on phones; only video needs a
    // renderer (onTrack above).
    // Nobody heard in 30 s after answering: give up.
    _connectTimeout = Timer(const Duration(seconds: 30), () {
      if (state.value?.phase == CallPhase.connecting) {
        unawaited(_api
            .post('/v1/calls/${state.value!.id}/end')
            .catchError((_) => null));
        _end(l10n.couldNotConnect);
      }
    });
  }

  /// Points the renderer at their video track itself, not only the
  /// stream: Android then takes the track registered when it came, which
  /// stays valid, rather than looking the stream up.
  Future<void> _showRemote() async {
    final stream = _remoteStream;
    final track = _remoteTrack;
    if (stream == null || track == null) return;
    try {
      await remoteVideo.setSrcObject(stream: stream, trackId: track.id);
    } catch (e) {
      _log('remote video attach failed: $e');
      remoteVideo.srcObject = stream;
    }
  }

  /// A few seconds after connecting: what video goes each way, for the
  /// call log; and if theirs comes but no picture has shown, the renderer
  /// is attached again.
  Future<void> _checkFrames() async {
    final pc = _pc;
    final call = state.value;
    if (pc == null || call == null || call.phase == CallPhase.ended) return;
    num? decoded, received, sent;
    try {
      for (final r in await pc.getStats()) {
        if (r.values['kind'] != 'video' && r.values['mediaType'] != 'video') {
          continue;
        }
        if (r.type == 'inbound-rtp') {
          decoded = r.values['framesDecoded'] as num?;
          received = r.values['framesReceived'] as num?;
        } else if (r.type == 'outbound-rtp') {
          sent = r.values['framesSent'] as num?;
        }
      }
    } catch (e) {
      _log('stats failed: $e');
    }
    final shown = remoteVideo.value.width > 0;
    _log('video: sent $sent, received $received, decoded $decoded, '
        '${call.remoteVideo ? (shown ? 'shown' : 'NOT shown') : 'none'}');
    if (call.remoteVideo && !shown && (decoded ?? 0) > 0) {
      _log('reattaching remote video');
      await _showRemote();
    }
  }

  void _onConnectionState(RTCPeerConnectionState s) {
    _log('connection: ${s.name}');
    final call = state.value;
    if (call == null || call.phase == CallPhase.ended) return;
    switch (s) {
      case RTCPeerConnectionState.RTCPeerConnectionStateConnected:
        _frameCheck?.cancel();
        if (call.video || call.camera || call.remoteVideo) {
          _frameCheck = Timer(const Duration(seconds: 4), _checkFrames);
        }
        _connectTimeout?.cancel();
        _reconnect?.cancel();
        _giveUp?.cancel();
        _giveUp = null;
        // The sound route is set again now that WebRTC's audio is up: set
        // before, it may not have taken (a video call starting on the
        // earpiece).
        unawaited(_applyRoute());
        if (call.phase != CallPhase.active || call.reconnecting) {
          state.value = call.copyWith(
            phase: CallPhase.active,
            connectedAt: call.connectedAt ?? DateTime.now(),
            reconnecting: false,
          );
          unawaited(_openLateCamera());
        }
      // A network change (Wi-Fi to mobile data, a tunnel): try to find
      // each other again before giving up.
      case RTCPeerConnectionState.RTCPeerConnectionStateDisconnected:
        if (call.phase == CallPhase.active) {
          _reconnect?.cancel();
          _reconnect = Timer(const Duration(seconds: 3), _restartIce);
          _lost();
        }
      case RTCPeerConnectionState.RTCPeerConnectionStateFailed:
        if (call.phase == CallPhase.active) {
          _reconnect?.cancel();
          unawaited(_restartIce());
          _lost();
        } else {
          unawaited(
              _api.post('/v1/calls/${call.id}/end').catchError((_) => null));
          _end(l10n.connectionLost);
        }
      default:
        break;
    }
  }

  /// Shows "Reconnecting…" and ends the call if 20 s pass without a way.
  void _lost() {
    final call = state.value;
    if (call == null) return;
    state.value = call.copyWith(reconnecting: true);
    _giveUp ??= Timer(const Duration(seconds: 20), () {
      final now = state.value;
      if (now == null || !now.reconnecting) return;
      unawaited(_api.post('/v1/calls/${now.id}/end').catchError((_) => null));
      _end(l10n.connectionLost);
    });
  }

  /// The caller offers again with fresh ICE (new addresses after a network
  /// change); the callee answers as usual. Only one side does it, so the
  /// two offers never cross.
  Future<void> _restartIce() async {
    _log('ICE restart');
    final call = state.value;
    final pc = _pc;
    // Without the backend there is no way to send the new offer.
    if (call == null || pc == null || !call.outgoing || _serverLost) return;
    try {
      await pc.restartIce();
      await _offer();
    } catch (e) {
      _log('ICE restart failed: $e');
    }
  }

  /// Tells the other phone, over the phones' own line, that we hung up.
  void _sayBye() {
    final control = _control;
    if (control?.state != RTCDataChannelState.RTCDataChannelOpen) return;
    _saidBye = true;
    unawaited(control!.send(RTCDataChannelMessage('bye')).catchError((_) {}));
  }

  Future<void> _answer(RTCSessionDescription offer) async {
    _log('answering offer');
    await _pc!.setRemoteDescription(offer);
    await _remoteReady();
    final answer = await _pc!.createAnswer({});
    await _pc!.setLocalDescription(answer);
    await _signal('answer', answer.toMap());
  }

  /// The other side's description is set: its early candidates can go in.
  Future<void> _remoteReady() async {
    _remoteSet = true;
    final early = List.of(_pendingRemote);
    _pendingRemote.clear();
    for (final c in early) {
      await _pc?.addCandidate(c);
    }
  }

  void _flushIce() {
    _iceFlush = null;
    if (_outgoingIce.isEmpty) return;
    final batch = List.of(_outgoingIce);
    _outgoingIce.clear();
    unawaited(_signal('ice', batch).catchError((_) {}));
  }

  Future<void> _signal(String kind, Object data) async {
    final id = state.value?.id;
    if (id == null) return;
    await _api.post('/v1/calls/$id/signal', {'kind': kind, 'data': data});
  }

  static RTCSessionDescription _description(Object? data) {
    final m = (data as Map).cast<String, dynamic>();
    return RTCSessionDescription(m['sdp'] as String?, m['type'] as String?);
  }

  // Bookkeeping

  void _log(String line) => CallLog.instance.add(line);

  /// Over the lock screen while a call is on (see MainActivity.kt).
  void _overLock(bool on) => unawaited(
      _native.invokeMethod('overLockScreen', {'on': on}).catchError((_) {}));

  /// Waits (up to 3 s) until the app is on screen.
  Future<void> _waitVisible() async {
    for (var i = 0; i < 30; i++) {
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    _log('app not on screen after 3 s');
  }

  void _begin(CallState s) {
    CallLog.instance.begin(
      s.id,
      '${s.outgoing ? 'outgoing' : 'incoming'} ${s.video ? 'video' : 'voice'} '
      'call, chat ${s.chat}',
    );
    state.value = s;
    minimized.value = false;
    _overLock(true);
    // The chat's message field may still hold focus with the keyboard
    // hidden; the window changing (call service, lock screen, proximity)
    // would bring the keyboard back up under the call.
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(SystemChannels.textInput
        .invokeMethod<void>('TextInput.hide')
        .catchError((_) {}));
    // Videos pause; the socket stays up when the app goes to background.
    videoHold.value = true;
    LiveSocket.instance.keepOpen = true;
  }

  void _startAlive() {
    _alive?.cancel();
    _alive = Timer.periodic(const Duration(seconds: 15), (_) {
      final id = state.value?.id;
      if (id == null) return;
      _ongoing(true); // a fresh token for the swipe-away case
      _api.post('/v1/calls/$id/alive').catchError((Object e) {
        if (e is ApiException && e.isNotFound) _serverForgot();
        return null;
      });
    });
  }

  /// The backend has no such call. Normally it ended; but if the phones
  /// are talking, the backend restarted (it keeps calls in memory): the
  /// call goes on without it, and ends by "bye" or a lost connection.
  void _serverForgot() {
    final s = state.value;
    _log('backend has no such call (phase ${s?.phase.name})');
    if (s == null || s.phase == CallPhase.ended) return;
    if (s.phase == CallPhase.active) {
      _serverLost = true;
      _alive?.cancel();
      return;
    }
    _end(l10n.callEnded);
  }

  void _takeIce(Map<String, dynamic> res) {
    _iceServers = [
      for (final s in (res['iceServers'] as List? ?? const []))
        (s as Map).cast<String, dynamic>(),
    ];
  }

  /// After the socket was away: is our call still on?
  Future<void> _recheck() async {
    try {
      final res = await _api.get('/v1/calls/current') as Map<String, dynamic>;
      final call = res['call'] as Map<String, dynamic>?;
      final mine = state.value;
      if (mine != null &&
          mine.phase != CallPhase.ended &&
          call?['id'] != mine.id) {
        _serverForgot();
      } else if (mine != null &&
          mine.outgoing &&
          mine.phase == CallPhase.outgoing &&
          call?['status'] == 'active') {
        // Answered while our socket was away: the event was missed.
        await _accepted();
      } else if (mine == null &&
          call != null &&
          call['status'] == 'ringing' &&
          call['calleeId'] == _api.userId) {
        await _incoming(call);
      }
    } catch (_) {}
  }

  /// Puts the other person's name and photo, from the chat, on the call.
  /// [userId] null: the member who isn't us.
  Future<void> _fillPeer(String? userId) async {
    final s = state.value;
    if (s == null) return;
    try {
      final c = await ChatsApi.instance.chat(s.chat);
      for (final m in (c['members'] as List? ?? const [])) {
        if (userId == null
            ? m['userId'] == _api.userId
            : m['userId'] != userId) {
          continue;
        }
        final now = state.value;
        if (now == null || now.id != s.id) return;
        state.value = now.copyWith(
          peerName: ((m['name'] as String?) ?? '').trim(),
          peerPhoto: ChatsApi.fileUrl(m['photoUrl']),
        );
      }
    } catch (_) {}
  }

  static String _endText(String? reason) => switch (reason) {
        'declined' => l10n.declined,
        'canceled' => l10n.canceled,
        'missed' => l10n.noAnswer,
        'lost' => l10n.connectionLost,
        _ => l10n.callEnded,
      };

  /// The ringback from where the call's sound goes now: the speaker when
  /// it is on (a video call starts there), else the earpiece.
  void _startRingback() {
    _ringbackSpeaker = state.value?.speaker ?? false;
    unawaited(_native.invokeMethod('ringback', {
      'speaker': _ringbackSpeaker,
    }).catchError((_) {}));
  }

  /// Ringback for the caller while it rings; the screen goes dark at the
  /// ear in a voice call (not on the speaker or with the camera on).
  void _followState() {
    final s = state.value;
    final ringback = s != null && s.outgoing && s.phase == CallPhase.outgoing;
    if (ringback != _ringback) {
      _ringback = ringback;
      if (ringback) {
        _startRingback();
      } else {
        unawaited(_native.invokeMethod('stopRingback').catchError((_) {}));
      }
    } else if (ringback && s.speaker != _ringbackSpeaker) {
      // Speaker pressed (or a video call moving to it) while it rings: a
      // tone already playing doesn't follow, so it starts again where the
      // sound goes now, once the new route has taken.
      _ringbackSpeaker = s.speaker;
      Future<void>.delayed(const Duration(milliseconds: 300), () {
        if (_ringback) _startRingback();
      });
    }
    final proximity = s != null &&
        !s.speaker &&
        !s.camera &&
        (s.phase == CallPhase.outgoing ||
            s.phase == CallPhase.connecting ||
            s.phase == CallPhase.active);
    if (proximity != _proximity) {
      _proximity = proximity;
      unawaited(_native
          .invokeMethod('proximity', {'on': proximity}).catchError((_) {}));
    }
  }

  /// Stops everything; the screen shows [text] for a moment, unless quiet.
  void _end(String text, {bool quiet = false}) {
    final s = state.value;
    if (s == null || s.phase == CallPhase.ended) return;
    _log(
        'end: $text (was ${s.phase.name}${s.reconnecting ? ', reconnecting' : ''})');
    unawaited(CallLog.instance.flush());
    unawaited(_cleanUp());
    unawaited(SystemCall.end(s.id));
    _ongoing(false);
    _overLock(false);
    if (quiet) {
      _finish();
      return;
    }
    state.value = s.copyWith(phase: CallPhase.ended, endText: text);
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (state.value?.id == s.id && state.value?.phase == CallPhase.ended) {
        _finish();
      }
    });
  }

  void _finish() {
    state.value = null;
    minimized.value = false;
  }

  Future<void> _cleanUp() async {
    _stopRinging();
    _alive?.cancel();
    _iceFlush?.cancel();
    _iceFlush = null;
    _connectTimeout?.cancel();
    _reconnect?.cancel();
    _giveUp?.cancel();
    _giveUp = null;
    _serverLost = false;
    _speakerChosen = false;
    _cameraLater = false;
    _outgoingIce.clear();
    _pendingRemote.clear();
    _pendingOffer = null;
    _frameCheck?.cancel();
    _frameCheck = null;
    _remoteStream = null;
    _remoteTrack = null;
    _remoteSet = false;
    videoHold.value = false;
    if (_ios) {
      LiveSocket.instance.closeIfHidden();
    } else {
      LiveSocket.instance.keepOpen = false;
    }
    await _releaseMedia();
    await Helper.setSpeakerphoneOn(false).catchError((_) {});
  }

  /// Closes the microphone, the camera and the connection.
  Future<void> _releaseMedia() async {
    final pc = _pc;
    final local = _local;
    final camera = _camera;
    final control = _control;
    final saidBye = _saidBye;
    _pc = null;
    _local = null;
    _camera = null;
    _control = null;
    _videoSender = null;
    _saidBye = false;
    localVideo.srcObject = null;
    remoteVideo.srcObject = null;
    try {
      for (final stream in [local, camera]) {
        for (final t in stream?.getTracks() ?? <MediaStreamTrack>[]) {
          await t.stop();
        }
        await stream?.dispose();
      }
      // Lets the "bye" leave before the line closes under it.
      if (saidBye) {
        await Future<void>.delayed(const Duration(milliseconds: 400));
      }
      await control?.close();
      await pc?.close();
    } catch (_) {}
  }

  /// After an await in a call's setup: is that call still going on? If it
  /// ended meanwhile (hung up while the microphone was opening), what the
  /// await opened is closed again, so nothing stays on.
  Future<bool> _still(String id) async {
    final s = state.value;
    if (s != null && s.id == id && s.phase != CallPhase.ended) return true;
    if (!busy) await _releaseMedia();
    return false;
  }
}

/// Brings the camera back when the app returns to the screen during a
/// video call: answered on a locked phone, or back from another app.
class _Lifecycle with WidgetsBindingObserver {
  _Lifecycle(this.calls);

  final CallService calls;
  bool _away = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(calls._openLateCamera());
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _away = true;
    } else if (state == AppLifecycleState.resumed && _away) {
      _away = false;
      unawaited(calls._restartCamera());
    }
  }
}
