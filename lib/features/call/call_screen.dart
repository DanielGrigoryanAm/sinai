import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/chat_avatar.dart';
import 'package:sinai/features/call/call_service.dart';
import 'package:sinai/l10n/l10n.dart';

/// Lays the call over the whole app: full screen, or folded into a bar at
/// the top so the chats can be used meanwhile. Sits above the navigator,
/// like the update gate: no Tooltip or text fields in here (no Overlay).
class CallLayer extends StatelessWidget {
  const CallLayer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final calls = CallService.instance;
    return ValueListenableBuilder<CallState?>(
      valueListenable: calls.state,
      child: child,
      builder: (context, call, child) => ValueListenableBuilder<bool>(
        valueListenable: calls.minimized,
        child: child,
        builder: (context, minimized, child) {
          final folded =
              call != null && minimized && call.phase != CallPhase.incoming;
          // A video call folds into a small window with the other person's
          // picture instead of the bar, so they stay in sight.
          final window =
              folded && (call.video || call.remoteVideo || call.camera);
          final bar = folded && !window;
          final statusBar = MediaQuery.paddingOf(context).top;
          return Stack(
            children: [
              Padding(
                // The bar (status bar included) pushes the app down rather
                // than cover its top.
                padding: EdgeInsets.only(
                  top: bar ? statusBar + _CallBar.height : 0,
                ),
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: bar,
                  // Dark status bar icons for the app's light screens:
                  // the call screen's white ones must not stay after it.
                  // Screens with their own style still set it inside.
                  child: AnnotatedRegion<SystemUiOverlayStyle>(
                    value: SystemUiOverlayStyle.dark,
                    child: child!,
                  ),
                ),
              ),
              if (window)
                Positioned.fill(child: _CallWindow(call: call))
              else if (bar)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  // White status bar icons on the green.
                  child: AnnotatedRegion<SystemUiOverlayStyle>(
                    value: SystemUiOverlayStyle.light,
                    child: _CallBar(call: call),
                  ),
                )
              else if (call != null)
                // Takes the focus while shown, so no field behind it keeps
                // it (and its keyboard).
                Positioned.fill(
                  child: FocusScope(
                    autofocus: true,
                    child: _CallScreen(call: call),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

const _background = Color(0xFF16181F);
const _green = Color(0xFF2FB463);
const _red = Color(0xFFE5484D);

/// "Calling…", "02:13" and the like, under the name.
String _statusText(CallState call, DateTime now) => switch (call.phase) {
      CallPhase.outgoing => l10n.ringing,
      CallPhase.incoming => call.video ? l10n.videoIncoming : l10n.callIncoming,
      CallPhase.connecting => l10n.connecting,
      CallPhase.active => call.reconnecting
          ? l10n.reconnecting
          : _duration(now.difference(call.connectedAt ?? now)),
      CallPhase.ended => call.endText ?? l10n.callEnded,
    };

String _duration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:$m:$s' : '$m:$s';
}

/// Redraws its child every second, for the call's timer.
class _Ticker extends StatefulWidget {
  const _Ticker({required this.builder});

  final Widget Function(BuildContext context, DateTime now) builder;

  @override
  State<_Ticker> createState() => _TickerState();
}

class _TickerState extends State<_Ticker> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, DateTime.now());
}

class _CallScreen extends StatefulWidget {
  const _CallScreen({required this.call});

  final CallState call;

  @override
  State<_CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<_CallScreen> {
  /// The buttons at the bottom hidden by a tap on the video, so it can be
  /// seen whole; another tap brings them back.
  bool _buttonsHidden = false;

  CallState get call => widget.call;

  @override
  Widget build(BuildContext context) {
    final calls = CallService.instance;
    final padding = MediaQuery.paddingOf(context);
    final name = call.peerName.isEmpty ? ' ' : call.peerName;
    final over = call.phase == CallPhase.ended;

    // Their video fills the screen; ours does until theirs comes, then
    // moves to a small window.
    final theirs = call.remoteVideo && !over;
    final ours = call.camera && !over;
    final Widget? backdrop = theirs
        ? RTCVideoView(
            calls.remoteVideo,
            objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
          )
        : ours
            ? RTCVideoView(
                calls.localVideo,
                mirror: call.frontCamera,
                objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
              )
            : null;

    // Only over a picture, and only while the call goes on: ringing and
    // its end always show their buttons.
    final canHide = backdrop != null &&
        call.phase != CallPhase.incoming &&
        call.phase != CallPhase.ended;
    final hidden = _buttonsHidden && canHide;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Material(
        color: _background,
        child: GestureDetector(
          // A tap on the picture, not on a button: hides or shows them.
          behavior: HitTestBehavior.translucent,
          onTap: canHide
              ? () => setState(() => _buttonsHidden = !_buttonsHidden)
              : null,
          child: Stack(
            children: [
              if (backdrop != null) ...[
                Positioned.fill(child: backdrop),
                // Keeps the name readable over the picture.
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withAlpha(120),
                            Colors.transparent,
                          ],
                          stops: const [0, 0.25],
                        ),
                      ),
                    ),
                  ),
                ),
                // And the buttons; goes with them.
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: hidden ? 0 : 1,
                      duration: const Duration(milliseconds: 200),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withAlpha(150),
                            ],
                            stops: const [0.65, 1],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              if (theirs && ours)
                Positioned(
                  top: padding.top + 12,
                  right: 16,
                  width: 104,
                  height: 148,
                  child: GestureDetector(
                    onTap: calls.flipCamera,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: RTCVideoView(
                        calls.localVideo,
                        mirror: call.frontCamera,
                        objectFit:
                            RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                    24, padding.top + 8, 24, padding.bottom + 32),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: call.phase == CallPhase.incoming || over
                          ? const SizedBox(height: 44)
                          : _RoundButton(
                              icon: Icons.keyboard_arrow_down_rounded,
                              size: 44,
                              color: Colors.white.withAlpha(24),
                              onTap: () => calls.minimized.value = true,
                            ),
                    ),
                    if (backdrop == null) ...[
                      const Spacer(flex: 2),
                      ChatAvatar(
                        title: call.peerName,
                        photoUrl: call.peerPhoto,
                        size: 112,
                      ),
                      const SizedBox(height: 20),
                    ] else
                      const SizedBox(height: 4),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: backdrop == null ? 26 : 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _Ticker(
                      builder: (context, now) => Text(
                        _statusText(call, now),
                        style: TextStyle(
                          color: Colors.white.withAlpha(190),
                          fontSize: 16,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const Spacer(flex: 3),
                    if (call.phase == CallPhase.incoming)
                      _incomingButtons(calls)
                    else
                      IgnorePointer(
                        ignoring: hidden,
                        child: AnimatedOpacity(
                          opacity: hidden ? 0 : 1,
                          duration: const Duration(milliseconds: 200),
                          child: _callButtons(calls, over),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _incomingButtons(CallService calls) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _LabeledButton(
            label: l10n.decline,
            child: _RoundButton(
              icon: Icons.call_end_rounded,
              color: _red,
              onTap: calls.hangUp,
            ),
          ),
          _LabeledButton(
            label: l10n.accept,
            child: _RoundButton(
              icon: call.video ? Icons.videocam_rounded : Icons.call_rounded,
              color: _green,
              onTap: calls.accept,
            ),
          ),
        ],
      );

  Widget _callButtons(CallService calls, bool over) {
    Widget toggle(String label, IconData icon, bool on, VoidCallback action) =>
        _LabeledButton(
          label: label,
          child: _RoundButton(
            icon: icon,
            size: 60,
            color: on ? Colors.white : Colors.white.withAlpha(36),
            iconColor: on ? _background : Colors.white,
            onTap: over ? null : action,
          ),
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            toggle(
              l10n.mute,
              call.muted ? Icons.mic_off_rounded : Icons.mic_rounded,
              call.muted,
              calls.toggleMute,
            ),
            toggle(
              l10n.camera,
              call.camera ? Icons.videocam_rounded : Icons.videocam_off_rounded,
              call.camera,
              calls.toggleCamera,
            ),
            if (call.camera)
              toggle(
                l10n.flip,
                Icons.flip_camera_ios_rounded,
                false,
                calls.flipCamera,
              ),
            toggle(
              l10n.speaker,
              Icons.volume_up_rounded,
              call.speaker,
              calls.toggleSpeaker,
            ),
          ],
        ),
        const SizedBox(height: 28),
        _LabeledButton(
          label: over ? l10n.close : l10n.end,
          child: _RoundButton(
            icon: over ? AppIcons.close : Icons.call_end_rounded,
            color: _red,
            onTap: calls.hangUp,
          ),
        ),
      ],
    );
  }
}

/// The call folded into a green bar above the app; a tap opens it again.
class _CallBar extends StatelessWidget {
  const _CallBar({required this.call});

  static const height = 36.0;

  final CallState call;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    // Above the navigator there is no Material: without one the text
    // gets the yellow underlined debug style.
    return GestureDetector(
      onTap: () => CallService.instance.minimized.value = false,
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          height: top + height,
          padding: EdgeInsets.only(top: top, left: 16, right: 16),
          color: call.phase == CallPhase.ended ? _red : _green,
          alignment: Alignment.center,
          child: _Ticker(
            builder: (context, now) => Text(
              '${call.peerName.isEmpty ? l10n.call : call.peerName} · ${_statusText(call, now)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A video call folded into a small window over the app: the other
/// person's picture (or photo, while their camera is off), the time, and
/// mute and end buttons. Dragged anywhere, it settles in the nearest
/// corner; a tap opens the call again. Above the navigator, like the bar.
class _CallWindow extends StatefulWidget {
  const _CallWindow({required this.call});

  final CallState call;

  static const width = 112.0;
  static const height = 168.0;
  static const margin = 12.0;

  @override
  State<_CallWindow> createState() => _CallWindowState();
}

class _CallWindowState extends State<_CallWindow> {
  /// The corner it sits in: right/left, top/bottom. Starts top right,
  /// clear of the chat's field and send button.
  bool _right = true;
  bool _top = true;

  /// Where it is while dragged (top-left), null when settled.
  Offset? _drag;

  Rect _area(BuildContext context) {
    final media = MediaQuery.of(context);
    final pad = media.padding;
    // Above the keyboard, and below the status bar and app bar's top.
    return Rect.fromLTRB(
      pad.left + _CallWindow.margin,
      pad.top + 56,
      media.size.width - pad.right - _CallWindow.margin,
      media.size.height -
          math.max(pad.bottom, media.viewInsets.bottom) -
          _CallWindow.margin -
          72,
    );
  }

  Offset _corner(Rect area) => Offset(
        _right ? area.right - _CallWindow.width : area.left,
        _top ? area.top : area.bottom - _CallWindow.height,
      );

  @override
  Widget build(BuildContext context) {
    final call = widget.call;
    final calls = CallService.instance;
    final area = _area(context);
    final at = _drag ?? _corner(area);
    final over = call.phase == CallPhase.ended;

    final Widget picture = call.remoteVideo && !over
        ? RTCVideoView(
            calls.remoteVideo,
            objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
          )
        : Center(
            child: ChatAvatar(
              title: call.peerName,
              photoUrl: call.peerPhoto,
              size: 56,
            ),
          );

    Widget small(IconData icon, Color color, VoidCallback? onTap) =>
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            alignment: Alignment.center,
            child: Icon(icon, color: Colors.white, size: 18),
          ),
        );

    return Stack(
      children: [
        AnimatedPositioned(
          duration:
              _drag == null ? const Duration(milliseconds: 220) : Duration.zero,
          curve: Curves.easeOutCubic,
          left: at.dx,
          top: at.dy,
          width: _CallWindow.width,
          height: _CallWindow.height,
          child: GestureDetector(
            onTap: () => calls.minimized.value = false,
            onPanStart: (_) => setState(() => _drag = at),
            onPanUpdate: (d) => setState(() => _drag = _drag! + d.delta),
            onPanEnd: (d) {
              // Thrown or let go: the corner it heads for.
              final end = _drag! +
                  d.velocity.pixelsPerSecond * 0.12 +
                  const Offset(_CallWindow.width, _CallWindow.height) / 2;
              setState(() {
                _right = end.dx > area.center.dx;
                _top = end.dy < area.center.dy;
                _drag = null;
              });
            },
            child: Material(
              type: MaterialType.transparency,
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: _background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: over ? _red : Colors.white.withAlpha(60),
                    width: over ? 2 : 1,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x55000000),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned.fill(child: picture),
                    // Keeps the time and buttons readable over the picture.
                    const Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0x66000000),
                                Colors.transparent,
                                Colors.transparent,
                                Color(0x88000000),
                              ],
                              stops: [0, 0.25, 0.6, 1],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 6,
                      left: 8,
                      right: 8,
                      child: _Ticker(
                        builder: (context, now) => Text(
                          _statusText(call, now),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 8,
                      right: 8,
                      bottom: 8,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          small(
                            call.muted
                                ? Icons.mic_off_rounded
                                : Icons.mic_rounded,
                            call.muted
                                ? Colors.white.withAlpha(110)
                                : Colors.white.withAlpha(40),
                            over ? null : calls.toggleMute,
                          ),
                          small(
                            over ? AppIcons.close : Icons.call_end_rounded,
                            _red,
                            calls.hangUp,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LabeledButton extends StatelessWidget {
  const _LabeledButton({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          const SizedBox(height: 8),
          // Four labels share the row; a long one ("Altoparlante") shrinks
          // instead of pushing the others.
          SizedBox(
            width: 84,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style:
                    TextStyle(color: Colors.white.withAlpha(200), fontSize: 13),
              ),
            ),
          ),
        ],
      );
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.color,
    required this.onTap,
    this.iconColor = Colors.white,
    this.size = 68,
  });

  final IconData icon;
  final Color color;
  final Color iconColor;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          alignment: Alignment.center,
          child: Icon(icon, color: iconColor, size: size * 0.45),
        ),
      );
}
