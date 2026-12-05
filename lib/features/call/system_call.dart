import 'dart:async';
import 'package:sinai/notifications/message_notifications.dart';
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:http/http.dart' as http;
import 'package:sinai/api/api_config.dart';
import 'package:sinai/features/chat/widgets/alarm_ringer.dart';
import 'package:sinai/l10n/l10n.dart';

/// The phone's own incoming-call screen (`flutter_callkit_incoming`): full
/// screen, even when the app is closed or the phone locked. Only for
/// ringing: an answered call leaves it at once (`CallService`), because
/// while it is a Telecom/CallKit call the system owns the sound and the
/// speaker button does nothing. The ongoing-call notification is the
/// app's own (`OngoingCallService.kt`).
///
/// The backend wakes the phone with a silent push (`type`: `call`,
/// `call.answered`, `call.ended`); while the app is open, the socket and
/// the app's own call screen take over.
abstract final class SystemCall {
  /// CallKit wants a UUID; call ids are 32 hex digits, the same digits.
  static String uuid(String callId) {
    if (callId.length != 32) return callId;
    return '${callId.substring(0, 8)}-${callId.substring(8, 12)}-'
        '${callId.substring(12, 16)}-${callId.substring(16, 20)}-'
        '${callId.substring(20)}';
  }

  /// The call id back from a CallKit id.
  static String callId(String uuid) => uuid.replaceAll('-', '');

  /// Rings with the phone's ringtone over everything, even when locked.
  static Future<void> showIncoming(Map<String, dynamic> data) async {
    final id = data['callId'] as String?;
    if (id == null) return;
    final video = data['video'] == 'true' || data['video'] == true;
    final deadline = int.tryParse('${data['deadline']}');
    final left = deadline == null
        ? 45000
        : deadline - DateTime.now().millisecondsSinceEpoch;
    if (left < 2000) return; // too late, it's about to be missed
    final name = '${data['callerName'] ?? ''}'.trim();
    await FlutterCallkitIncoming.showCallkitIncoming(CallKitParams(
      id: uuid(id),
      nameCaller: name.isEmpty ? 'SinaiSar' : name,
      appName: 'SinaiSar',
      handle: video ? l10n.videoCall : l10n.call,
      type: video ? 1 : 0,
      duration: left,
      missedCallNotification: NotificationParams(
        showNotification: true,
        isShowCallback: false,
        subtitle: l10n.callMissed,
      ),
      callingNotification: NotificationParams(
        showNotification: true,
        isShowCallback: true,
        subtitle: l10n.callInProgress,
        callbackText: l10n.hangUp,
      ),
      extra: {
        'callId': id,
        'chat': data['chat'],
        'video': video,
        'callerName': name,
        'declineToken': data['declineToken'],
      },
      android: AndroidParams(
        isCustomNotification: true,
        isShowLogo: false,
        ringtonePath: 'system_ringtone_default',
        backgroundColor: '#16181F',
        actionColor: '#2FB463',
        textColor: '#FFFFFF',
        incomingCallNotificationChannelName: l10n.incomingCalls,
        missedCallNotificationChannelName: l10n.missedCalls,
        isShowFullLockedScreen: true,
        isImportant: true,
        textAccept: l10n.accept,
        textDecline: l10n.decline,
      ),
    ));
  }

  /// Stops this phone's system ringing for a call, unless it was answered
  /// here (then the app is in the call).
  static Future<void> stopRinging(String callId) async {
    final calls = await FlutterCallkitIncoming.activeCalls();
    for (final c in calls) {
      if (c.id == uuid(callId) && !c.isAccepted) {
        await FlutterCallkitIncoming.endCall(c.id);
      }
    }
  }

  /// Whether the system screen is ringing (or was answered) for a call.
  static Future<CallKitParams?> active(String callId) async {
    try {
      final calls = await FlutterCallkitIncoming.activeCalls();
      for (final c in calls) {
        if (c.id == uuid(callId)) return c;
      }
    } catch (_) {}
    return null;
  }

  /// Ends the system side of a call: its ringing screen, or the Telecom
  /// call it became when answered there.
  static Future<void> end(String callId) =>
      FlutterCallkitIncoming.endCall(uuid(callId)).catchError((Object _) {});

  /// Declines on the backend with the push's token: works without the
  /// app's session, even from the background isolate.
  static Future<void> decline(CallKitParams params) async {
    final extra = params.extra ?? const {};
    final id = extra['callId'] as String?;
    final token = extra['declineToken'] as String?;
    if (id == null || token == null) return;
    try {
      await http.post(
        ApiConfig.uri('/v1/calls/$id/decline'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'token': token}),
      );
    } catch (e) {
      debugPrint('Could not decline: $e');
    }
  }
}

/// Pushes while the app is in the background or closed (a separate
/// isolate). Message pushes show by themselves; calls are handled here.
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  final data = message.data;
  switch (data['type']) {
    case 'call':
      await SystemCall.showIncoming(data);
    case 'alarm':
      await showSystemAlarm(data);
    case 'call.answered' || 'call.ended':
      final id = data['callId'];
      if (id is String) await SystemCall.stopRinging(id);
    // A new message, sent to Android as data only: the app shows it with
    // Reply and Mark as read.
    case null when data['messageId'] != null && data['title'] != null:
      await MessageNotifications.show(data);
  }
}

/// The system call screen's buttons while the app isn't running: decline
/// goes to the backend straight away. (Accept opens the app, which takes
/// the call from there.)
@pragma('vm:entry-point')
Future<void> callkitBackgroundHandler(CallEvent event) async {
  if (event case CallEventActionCallDecline(:final callKitParams)) {
    await SystemCall.decline(callKitParams);
  }
}
