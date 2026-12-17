import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:sinai/api/chats_api.dart';
import 'package:sinai/api/live_socket.dart';
import 'package:sinai/features/chat/widgets/chat_alarm.dart';
import 'package:sinai/features/call/system_call.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/notifications/notification_service.dart';

/// A chat's timer or alarm ringing on this phone.
class RingingAlarm {
  const RingingAlarm({
    required this.id,
    required this.chat,
    required this.timer,
    required this.label,
    this.chatName,
  });

  final String id;
  final String chat;
  final bool timer;
  final String label;
  final String? chatName;
}

/// Rings a chat's timer or alarm while the app is open: the backend's
/// `alarm` event brings up [AlarmLayer] with the phone's ringtone and a
/// buzz until it is turned off (a minute at most).
///
/// With the app closed or in the background the backend's silent push
/// rings Android phones on the system's call screen instead
/// ([showSystemAlarm]); its Accept opens the chat. iPhones get a plain
/// push with a sound.
class AlarmRinger {
  AlarmRinger._();

  static final instance = AlarmRinger._();

  /// The alarm ringing now, if any.
  final ringing = ValueNotifier<RingingAlarm?>(null);

  static const _native = MethodChannel('sinai/ringtone');
  static const _ringFor = Duration(minutes: 1);

  Timer? _beat;
  Timer? _stopAfter;
  StreamSubscription<LiveEvent>? _events;

  void start() {
    if (_events != null) return;
    _events = LiveSocket.instance.events.listen(_onEvent);
    SystemCall.events.listen(_onSystemEvent);
    unawaited(_takeAnsweredSystemAlarm());
  }

  void _onEvent(LiveEvent e) {
    if (e.type != 'alarm' || e.chat == null || e.data is! Map) return;
    // In the background the system screen rings (the push) instead.
    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    final data = e.data as Map;
    unawaited(_ring(RingingAlarm(
      id: '${data['id']}',
      chat: e.chat!,
      timer: data['kind'] == 'timer',
      label: '${data['label'] ?? ''}'.trim(),
    )));
  }

  Future<void> _ring(RingingAlarm alarm) async {
    if (ringing.value?.id == alarm.id) return;
    _stopSound();
    ringing.value = alarm;
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    if (!ios) unawaited(_native.invokeMethod('start').catchError((_) {}));
    var tick = 0;
    void beat() {
      HapticFeedback.heavyImpact();
      Future.delayed(
          const Duration(milliseconds: 180), HapticFeedback.heavyImpact);
      // iOS has only short system sounds here: one repeats.
      if (ios && tick % 2 == 0) {
        unawaited(_native.invokeMethod('start').catchError((_) {}));
      }
      tick++;
    }

    beat();
    _beat = Timer.periodic(const Duration(milliseconds: 1500), (_) => beat());
    _stopAfter = Timer(_ringFor, stop);

    // The chat's name for the screen, when it can be had.
    try {
      final chat = await ChatsApi.instance.chat(alarm.chat);
      final name = '${chat['name'] ?? ''}'.trim();
      if (name.isNotEmpty && ringing.value?.id == alarm.id) {
        ringing.value = RingingAlarm(
          id: alarm.id,
          chat: alarm.chat,
          timer: alarm.timer,
          label: alarm.label,
          chatName: name,
        );
      }
    } catch (_) {}
  }

  void _stopSound() {
    _beat?.cancel();
    _beat = null;
    _stopAfter?.cancel();
    _stopAfter = null;
    unawaited(_native.invokeMethod('stop').catchError((_) {}));
  }

  /// Turns it off on this phone.
  void stop() {
    _stopSound();
    ringing.value = null;
  }

  /// Turns it off and opens its chat.
  void openChat() {
    final alarm = ringing.value;
    stop();
    if (alarm != null) {
      NotificationService.instance.onOpenChat?.call(alarm.chat, alarm.chatName);
    }
  }

  // The system call screen ringing for an alarm

  void _onSystemEvent(CallEvent? event) {
    if (event case CallEventActionCallAccept(:final callKitParams)
        when callKitParams.extra?['alarm'] == true) {
      unawaited(_openFromSystem(callKitParams));
    }
  }

  /// The app was opened by "Open" on the system's alarm screen.
  Future<void> _takeAnsweredSystemAlarm() async {
    try {
      final calls = await FlutterCallkitIncoming.activeCalls();
      for (final c in calls) {
        if (c.isAccepted && c.extra?['alarm'] == true) {
          await _openFromSystem(c);
        }
      }
    } catch (_) {}
  }

  /// "Open" on the system screen: it stops ringing and the chat opens.
  Future<void> _openFromSystem(CallKitParams params) async {
    final chat = params.extra?['chat'];
    unawaited(
        FlutterCallkitIncoming.endCall(params.id).catchError((Object _) {}));
    if (chat is String) {
      final name = params.extra?['chatName'];
      NotificationService.instance.onOpenChat?.call(
        chat,
        name is String && name.isNotEmpty ? name : null,
      );
    }
  }
}

/// Rings an alarm on Android's call screen while the app isn't open (from
/// the background push): the label as the caller, Open and Turn off.
Future<void> showSystemAlarm(Map<String, dynamic> data) async {
  final id = data['alarmId'];
  if (id is! String || id.length != 32) return;
  final until = DateTime.tryParse('${data['until']}');
  final left =
      until == null ? 60000 : until.difference(DateTime.now()).inMilliseconds;
  if (left < 2000) return;
  final timer = data['kind'] == 'timer';
  final label = '${data['label'] ?? ''}'.trim();
  final chatName = '${data['chatName'] ?? ''}'.trim();
  final uuid = '${id.substring(0, 8)}-${id.substring(8, 12)}-'
      '${id.substring(12, 16)}-${id.substring(16, 20)}-${id.substring(20)}';
  await FlutterCallkitIncoming.showCallkitIncoming(CallKitParams(
    id: uuid,
    nameCaller: label.isNotEmpty
        ? label
        : timer
            ? l10n.alarmTimeUp
            : l10n.alarm,
    appName: 'S-Kap',
    handle: [
      timer ? l10n.timer : l10n.alarm,
      if (chatName.isNotEmpty) chatName,
    ].join(' · '),
    type: 0,
    duration: left,
    missedCallNotification: const NotificationParams(showNotification: false),
    extra: {
      'alarm': true,
      'chat': data['chat'],
      'chatName': chatName,
    },
    android: AndroidParams(
      isCustomNotification: true,
      isShowLogo: false,
      ringtonePath: 'system_ringtone_default',
      backgroundColor: '#7C2D12',
      actionColor: '#F97316',
      textColor: '#FFFFFF',
      incomingCallNotificationChannelName: l10n.alarm,
      isShowFullLockedScreen: true,
      isImportant: true,
      textAccept: l10n.alarmOpenChat,
      textDecline: l10n.alarmStop,
    ),
  ));
}

/// Lays a ringing alarm over the whole app: its label big, pulsing rings
/// round the clock, Turn off and Open chat. Sits above the navigator,
/// like the call layer: no Tooltip or text fields in here.
class AlarmLayer extends StatelessWidget {
  const AlarmLayer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<RingingAlarm?>(
      valueListenable: AlarmRinger.instance.ringing,
      child: child,
      builder: (context, alarm, child) => Stack(
        children: [
          child!,
          Positioned.fill(
            child: IgnorePointer(
              ignoring: alarm == null,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: alarm == null
                    ? const SizedBox.shrink()
                    : _AlarmScreen(key: ValueKey(alarm.id), alarm: alarm),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlarmScreen extends StatefulWidget {
  const _AlarmScreen({super.key, required this.alarm});

  final RingingAlarm alarm;

  @override
  State<_AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<_AlarmScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..repeat();

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final alarm = widget.alarm;
    final now = TimeOfDay.now();
    final title = alarm.label.isNotEmpty
        ? alarm.label
        : alarm.timer
            ? l10n.alarmTimeUp
            : l10n.alarm;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Material(
        type: MaterialType.transparency,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFF97316), Color(0xFFB4235A), Color(0xFF3B0D2E)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  Text(
                    '${now.hour.toString().padLeft(2, '0')}:'
                    '${now.minute.toString().padLeft(2, '0')}',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withAlpha(200),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const Spacer(),
                  // Rings spreading from the clock, over and over.
                  SizedBox.square(
                    dimension: 220,
                    child: AnimatedBuilder(
                      animation: _pulse,
                      builder: (context, _) => CustomPaint(
                        painter: _RingsPainter(_pulse.value),
                        child: Center(
                          child: Transform.rotate(
                            // A shake, like a ringing clock.
                            angle: 0.18 *
                                math.sin(_pulse.value * math.pi * 12) *
                                (_pulse.value < 0.35 ? 1 : 0),
                            child: Container(
                              width: 104,
                              height: 104,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withAlpha(40),
                              ),
                              child: Icon(
                                alarm.timer ? Icons.timer_rounded : alarmIcon,
                                size: 56,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 30,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    [
                      alarm.timer ? l10n.timer : l10n.alarm,
                      if (alarm.chatName != null) alarm.chatName!,
                    ].join(' · '),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.white.withAlpha(190),
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: AlarmRinger.instance.stop,
                    child: Container(
                      height: 64,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x40000000),
                            blurRadius: 18,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Text(
                        l10n.alarmStop,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFB4235A),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: AlarmRinger.instance.openChat,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(
                        l10n.alarmOpenChat,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withAlpha(220),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Three rings spreading out and fading, a third of a beat apart.
class _RingsPainter extends CustomPainter {
  _RingsPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final max = size.shortestSide / 2;
    for (var i = 0; i < 3; i++) {
      final p = (t + i / 3) % 1;
      canvas.drawCircle(
        center,
        52 + (max - 52) * p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = Colors.white.withAlpha((120 * (1 - p)).round()),
      );
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) => old.t != t;
}
