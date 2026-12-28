import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sinai/api/current_user.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/features/chat/models/chat_message_model.dart';
import 'package:sinai/features/start_chat/bloc/chat_bloc.dart';
import 'package:sinai/l10n/l10n.dart';

const _panelColor = Color(0xFF141414);
const _otherBubble = Color(0xFF2C2C2C);
const _myBubble = Color(0xFF0F6E56);
const _nameColor = Color(0xFF5DCAA5);

/// The chat while the video is on the whole screen: the newest message for
/// a moment at the top corner (swiped up or left to put it away), a count
/// on the chat button, and the chat itself in a panel beside the video.
class WatchChat extends ChangeNotifier {
  WatchChat(this.bloc, {required this.onChange}) {
    _last = _newest(bloc.state)?.id;
    _sub = bloc.stream.listen(_onState);
  }

  final ChatBloc bloc;

  /// Something shown has changed: build again.
  final VoidCallback onChange;

  late final StreamSubscription<ChatState> _sub;
  String? _last;
  Timer? _hide;

  bool panel = false;
  int unread = 0;

  /// The message shown at the corner, if any.
  ChatMessage? toast;

  static ChatMessage? _newest(ChatState s) =>
      s is MessagesLoaded && s.messages.isNotEmpty ? s.messages.last : null;

  void _onState(ChatState s) {
    final newest = _newest(s);
    if (newest == null || newest.id == _last) return;
    _last = newest.id;
    // Our own messages (shown at once, then confirmed under a new id)
    // and anything while the chat is open are no news.
    if (panel || newest.senderId == currentUserId()) return;
    unread++;
    _show(newest);
  }

  void _show(ChatMessage m) {
    toast = m;
    _hide?.cancel();
    _hide = Timer(const Duration(seconds: 4), dismissToast);
    _changed();
  }

  void _changed() {
    notifyListeners();
    onChange();
  }

  void dismissToast() {
    _hide?.cancel();
    if (toast == null) return;
    toast = null;
    _changed();
  }

  void togglePanel() {
    panel = !panel;
    unread = 0;
    _hide?.cancel();
    toast = null;
    _changed();
  }

  @override
  void dispose() {
    _hide?.cancel();
    _sub.cancel();
    super.dispose();
  }
}

/// The chat button in the full-screen controls, with the count of
/// messages come while the chat was closed.
class WatchChatButton extends StatelessWidget {
  const WatchChatButton({
    super.key,
    required this.unread,
    required this.open,
    required this.onPressed,
  });

  final int unread;
  final bool open;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: l10n.chat,
        child: _button(),
      );

  // Named by the Semantics above: a tooltip needs a screen's overlay.
  Widget _button() => IconButton(
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 40, height: 40),
        onPressed: onPressed,
        icon: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              AppIcons.chat,
              size: 20,
              color: open ? _nameColor : Colors.white,
            ),
            if (unread > 0)
              Positioned(
                right: -9,
                top: -6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  constraints: const BoxConstraints(minWidth: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE24B4A),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    unread > 99 ? '99+' : '$unread',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
}

/// The newest message at the top corner. A tap opens the chat; a swipe up
/// or to the left puts it away.
class WatchChatToast extends StatefulWidget {
  const WatchChatToast({
    super.key,
    required this.message,
    required this.onTap,
    required this.onDismiss,
  });

  final ChatMessage message;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  @override
  State<WatchChatToast> createState() => _WatchChatToastState();
}

class _WatchChatToastState extends State<WatchChatToast> {
  Offset _drag = Offset.zero;
  bool _dragging = false;
  bool _gone = false;

  void _onUpdate(DragUpdateDetails d) {
    if (_gone) return;
    // Only up and to the left; the other ways it barely moves.
    final next = _drag + d.delta;
    setState(() {
      _dragging = true;
      _drag = Offset(math.min(next.dx, 12), math.min(next.dy, 12));
    });
  }

  void _onEnd(DragEndDetails d) {
    if (_gone) return;
    final v = d.velocity.pixelsPerSecond;
    final left = _drag.dx < -40 || v.dx < -300;
    final up = _drag.dy < -24 || v.dy < -300;
    setState(() {
      _dragging = false;
      if (!left && !up) {
        _drag = Offset.zero;
        return;
      }
      _gone = true;
      // Off the way it was thrown, the stronger way if both.
      _drag = left && (!up || _drag.dx.abs() > _drag.dy.abs())
          ? Offset(-500, _drag.dy)
          : Offset(_drag.dx, -200);
    });
    Future.delayed(const Duration(milliseconds: 200), widget.onDismiss);
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.message;
    return GestureDetector(
      onTap: widget.onTap,
      onPanUpdate: _onUpdate,
      onPanEnd: _onEnd,
      child: AnimatedContainer(
        duration: _dragging ? Duration.zero : const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(_drag.dx, _drag.dy, 0),
        // Narrow, so a long message wraps instead of crossing the video.
        constraints: const BoxConstraints(maxWidth: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: _otherBubble.withAlpha(235),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              m.senderName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: _nameColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              m.previewText,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

/// The chat beside the full-screen video: the latest messages and a field.
class WatchChatPanel extends StatefulWidget {
  const WatchChatPanel({
    super.key,
    required this.bloc,
    required this.chatCode,
    required this.canWrite,
    required this.onClose,
  });

  final ChatBloc bloc;
  final String chatCode;

  /// A guest reads but has no field.
  final bool canWrite;
  final VoidCallback onClose;

  @override
  State<WatchChatPanel> createState() => _WatchChatPanelState();
}

class _WatchChatPanelState extends State<WatchChatPanel> {
  final _text = TextEditingController();

  /// The messages last loaded, kept while the chat reloads.
  List<ChatMessage> _messages = const [];

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    widget.bloc.add(SendMessageEvent(chatCode: widget.chatCode, text: text));
    _text.clear();
  }

  Widget _bubble(ChatMessage m, ChatMessage? before, String? me) {
    final mine = m.senderId == me;
    final named = !mine && before?.senderId != m.senderId;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(top: named ? 8 : 3),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        constraints: const BoxConstraints(maxWidth: 260),
        decoration: BoxDecoration(
          color: mine ? _myBubble : _otherBubble,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (named)
              Text(
                m.senderName,
                style: const TextStyle(
                  color: _nameColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            Text(
              m.previewText,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final me = currentUserId();
    return ColoredBox(
      color: _panelColor,
      child: SafeArea(
        left: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.chat,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.close,
                    onPressed: widget.onClose,
                    icon: const Icon(
                      AppIcons.close,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<ChatBloc, ChatState>(
                bloc: widget.bloc,
                builder: (context, state) {
                  if (state is MessagesLoaded) _messages = state.messages;
                  final all = _messages;
                  final count = math.min(all.length, 100);
                  return ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                    itemCount: count,
                    itemBuilder: (context, i) {
                      final index = all.length - 1 - i;
                      return _bubble(
                        all[index],
                        index > 0 ? all[index - 1] : null,
                        me,
                      );
                    },
                  );
                },
              ),
            ),
            if (widget.canWrite)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 4, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _text,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 14),
                        cursorColor: _nameColor,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        minLines: 1,
                        maxLines: 3,
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: l10n.messageHint,
                          hintStyle: const TextStyle(color: Color(0xFF878787)),
                          filled: true,
                          fillColor: const Color(0xFF1F1F1F),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 9),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.send,
                      onPressed: _send,
                      icon: const Icon(
                        AppIcons.send,
                        size: 20,
                        color: _nameColor,
                      ),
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
