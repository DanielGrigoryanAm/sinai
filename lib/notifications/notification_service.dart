import 'dart:async';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/api/chats_api.dart';
import 'package:sinai/features/call/system_call.dart';

/// Registers this device for push notifications and opens the right chat
/// when the user taps one.
///
/// The device token goes to the backend (`PUT /v1/devices`), which sends
/// the pushes.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  /// Called with the chat code (and name, when known) of a tapped
  /// notification.
  void Function(String chatCode, String? chatName)? onOpenChat;

  bool _initialized = false;

  /// Safe to call repeatedly; only the first call sets up, later ones
  /// point the token at the account signed in now (after signing out and
  /// in again, it was taken off the old one). Never throws: the app must
  /// keep working without notifications.
  Future<void> init() async {
    if (_initialized) return addTokenToCurrentUser();
    _initialized = true;

    // Calls ring with notifications turned off too.
    if (Platform.isIOS) {
      SystemCall.events.listen((event) {
        if (event is CallEventActionDidUpdateDevicePushTokenVoip) {
          unawaited(_saveCallToken());
        }
      });
      unawaited(_saveCallToken());
    }

    try {
      final messaging = FirebaseMessaging.instance;

      // Shows the system permission prompt on Android 13+ and iOS.
      final settings = await messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;

      // Listening comes before the token: without one yet (an iPhone still
      // waiting for Apple's), it arrives here, and taps work regardless.
      messaging.onTokenRefresh.listen(_saveToken);

      // Tapped while the app was in the background.
      FirebaseMessaging.onMessageOpenedApp.listen(_openChatFrom);

      // Tapped while the app was closed, which is what launched it.
      final initial = await messaging.getInitialMessage();
      if (initial != null) unawaited(_openChatFrom(initial));

      if (!await _appleTokenReady(messaging)) return;
      final token = await messaging.getToken();
      if (token != null) await _saveToken(token);
    } catch (e) {
      debugPrint('Push notifications are unavailable: $e');
    }
  }

  /// On iOS, waits up to 10 seconds for Apple's push token: Firebase
  /// refuses to give its own before that, and on a first start Apple's
  /// comes a moment after the permission.
  Future<bool> _appleTokenReady(FirebaseMessaging messaging) async {
    if (!Platform.isIOS) return true;
    for (var i = 0; i < 20; i++) {
      if (await messaging.getAPNSToken() != null) return true;
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    return false;
  }

  /// Points this phone's notifications at the signed-in account, e.g.
  /// after switching to another account by phone number.
  Future<void> addTokenToCurrentUser() async {
    await _saveCallToken();
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) await _saveToken(token);
    } catch (e) {
      debugPrint('Could not attach the push token: $e');
    }
  }

  /// Throws this phone's push token away at Firebase, on sign-out: if
  /// the backend still has it (signed out offline), its pushes go
  /// nowhere and it forgets it. A new token comes with the next sign-in.
  Future<void> discardToken() async {
    try {
      await FirebaseMessaging.instance.deleteToken();
    } catch (e) {
      debugPrint('Could not discard the push token: $e');
    }
  }

  /// Stops this phone from getting the signed-in account's notifications.
  /// Called before signing in to another account, while the current one
  /// may still be edited.
  Future<void> removeTokenFromCurrentUser() async {
    try {
      if (await callToken() case final token?) {
        await ApiClient.instance.delete('/v1/devices/$token');
      }
    } catch (e) {
      debugPrint('Could not detach the call token: $e');
    }
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await ApiClient.instance
            .delete('/v1/devices/${Uri.encodeComponent(token)}');
      }
    } catch (e) {
      debugPrint('Could not detach the push token: $e');
    }
  }

  /// An iPhone's second token, for pushes that ring it (AppDelegate.swift);
  /// null elsewhere, or when there is none yet.
  static Future<String?> callToken() async {
    if (!Platform.isIOS) return null;
    final token = await FlutterCallkitIncoming.getDevicePushTokenVoIP();
    return token == null || token.isEmpty ? null : token;
  }

  Future<void> _saveCallToken() async {
    try {
      final token = await callToken();
      if (token != null) await _saveToken(token, platform: 'ios-voip');
    } catch (e) {
      debugPrint('Could not save the call token: $e');
    }
  }

  Future<void> _saveToken(String token, {String? platform}) async {
    try {
      await ApiClient.instance.put('/v1/devices', {
        'token': token,
        'platform': platform ?? (Platform.isIOS ? 'ios' : 'android'),
      });
    } catch (e) {
      debugPrint('Could not save the push token: $e');
    }
  }

  Future<void> _openChatFrom(RemoteMessage message) async {
    final chatCode = message.data['chatCode'];
    if (chatCode is! String || chatCode.isEmpty) return;
    // The message the push carries is put in the chat first, so it opens
    // with it.
    if (message.data['message'] case final String raw) {
      await ChatsApi.instance.addToCache(chatCode, [raw]);
    }

    final chatName = message.data['chatName'];
    onOpenChat?.call(
      chatCode,
      chatName is String && chatName.isNotEmpty ? chatName : null,
    );
  }
}
