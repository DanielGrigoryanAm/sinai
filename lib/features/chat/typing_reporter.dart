import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:sinai/api/live_socket.dart';

/// Tells the other participants of a chat that the user is typing, over
/// the live socket.
///
/// The mark is sent again every few seconds while the message field has
/// text, and fades on the other phones without one. Clearing the field,
/// a pause in typing or leaving the chat sends "stopped" so it goes at
/// once.
///
/// With live typing on in a direct chat ([showsText]) the mark carries
/// the text itself, sent at most every [textEvery] as it changes; the
/// other person sees it if they turned live typing on too.
class TypingReporter {
  TypingReporter({
    required this.chatCode,
    required this.controller,
    required this.showsText,
    this.onTextShown,
  }) {
    controller.addListener(_onTextChanged);
  }

  /// How often the typing mark is refreshed while typing continues.
  static const refresh = Duration(seconds: 4);

  /// How often the typed text goes out at most (the server lets a socket
  /// send 40 events in 10 seconds).
  static const textEvery = Duration(milliseconds: 500);

  final String chatCode;
  final TextEditingController controller;

  /// Whether to send what is typed: a direct chat, live typing on.
  final bool Function() showsText;

  /// Called when typed text first goes out (to tell the user once that
  /// it is seen and where to turn it off).
  final VoidCallback? onTextShown;
  bool _toldTextShown = false;

  DateTime? _lastSent;
  bool _marked = false;
  Timer? _idleTimer;

  /// The text last sent, and the send waiting for [textEvery] to pass.
  String? _sentText;
  Timer? _textTimer;

  void _onTextChanged() {
    final text = controller.text;
    if (text.trim().isEmpty) {
      _clear();
      return;
    }
    // Moving the cursor changes nothing the others see.
    if (_marked && text == _sentText) return;

    // Stopped typing without sending: drop the mark after a pause.
    _idleTimer?.cancel();
    _idleTimer = Timer(const Duration(seconds: 6), _clear);

    final now = DateTime.now();
    if (showsText()) {
      final wait = _lastSent == null
          ? Duration.zero
          : textEvery - now.difference(_lastSent!);
      if (wait <= Duration.zero) {
        _sendText();
      } else {
        _textTimer ??= Timer(wait, _sendText);
      }
      return;
    }
    if (_lastSent != null && now.difference(_lastSent!) < refresh) return;
    _lastSent = now;
    _marked = true;
    LiveSocket.instance.sendTyping(chatCode);
  }

  void _sendText() {
    _textTimer?.cancel();
    _textTimer = null;
    final text = controller.text;
    if (text.trim().isEmpty) return;
    _lastSent = DateTime.now();
    _marked = true;
    _sentText = text;
    LiveSocket.instance.sendTyping(chatCode, text: text);
    if (!_toldTextShown) {
      _toldTextShown = true;
      onTextShown?.call();
    }
  }

  void _clear() {
    _idleTimer?.cancel();
    _textTimer?.cancel();
    _textTimer = null;
    _lastSent = null;
    _sentText = null;
    if (!_marked) return;
    _marked = false;
    LiveSocket.instance.sendTypingStopped(chatCode);
  }

  void dispose() {
    controller.removeListener(_onTextChanged);
    _clear();
  }
}
