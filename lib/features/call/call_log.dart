import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:sinai/api/api_client.dart';

/// What happened during a call on this phone, sent to the backend's log
/// (`POST /v1/calls/log`) a few lines at a time, so a failed call can be
/// looked into afterwards: states, signals and errors only — never voice,
/// video or messages.
class CallLog {
  CallLog._();

  static final instance = CallLog._();

  final _lines = <String>[];
  String _call = '';
  DateTime _started = DateTime.now();
  Timer? _flush;

  /// Starts the log of a new call.
  void begin(String callId, String what) {
    unawaited(flush());
    _call = callId;
    _started = DateTime.now();
    add(what);
  }

  void add(String line) {
    final ms = DateTime.now().difference(_started).inMilliseconds;
    final entry = '+${(ms / 1000).toStringAsFixed(1)}s $line';
    debugPrint('Call log [$_call] $entry');
    _lines.add(entry);
    if (_lines.length > 200) _lines.removeAt(0);
    _flush ??= Timer(const Duration(seconds: 2), () => unawaited(flush()));
  }

  /// Sends what is gathered; also called when the call ends.
  Future<void> flush() async {
    _flush?.cancel();
    _flush = null;
    if (_lines.isEmpty) return;
    final lines = List.of(_lines);
    final call = _call;
    _lines.clear();
    try {
      await ApiClient.instance.post('/v1/calls/log', {
        'call': call,
        'platform': '${Platform.operatingSystem} '
            '${Platform.operatingSystemVersion}',
        'lines': lines,
      });
    } catch (_) {
      // The log is a help, not a must: kept for the next try if small.
      if (_lines.length < 100) _lines.insertAll(0, lines);
    }
  }
}
