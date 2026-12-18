import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sinai/api/api_config.dart';
import 'package:sinai/api/chats_api.dart' show ChatsApi;
import 'package:sinai/l10n/l10n.dart';

/// New-message notifications on Android, shown by the app itself: the
/// backend sends them as data only, so each chat's notification lists its
/// last messages and has Reply and Mark as read buttons, which work
/// without opening the app (a token in the push lets them through).
///
/// iOS keeps the notifications the system shows from the push.
class MessageNotifications {
  MessageNotifications._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static const _channel = 'messages';

  /// The channel of a message sound picked in the profile, and its sound:
  /// a channel's sound can't change once made, so each pick gets a new
  /// channel and the last one goes ([useSound]). None: [_channel], with
  /// the phone's notification sound.
  static const _soundChannelKey = 'message_sound_channel';
  static const _soundUriKey = 'message_sound_uri';
  static const _replyAction = 'reply';
  static const _readAction = 'read';

  /// Lines kept per chat, newest last.
  static const _maxLines = 7;

  /// Called with the chat code (and name) of a tapped notification.
  static void Function(String chatCode, String? chatName)? onOpenChat;

  static bool get _android => !kIsWeb && Platform.isAndroid;

  static Future<void> _init({bool foreground = false}) async {
    if (_ready) return;
    _ready = true;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
      onDidReceiveNotificationResponse: foreground ? _onResponse : null,
      onDidReceiveBackgroundNotificationResponse:
          notificationActionInBackground,
    );
  }

  /// In the app (main isolate): taps open their chat; also the tap that
  /// launched the app.
  static Future<void> start() async {
    if (!_android) return;
    try {
      await _init(foreground: true);
      final launch = await _plugin.getNotificationAppLaunchDetails();
      final response = launch?.notificationResponse;
      if ((launch?.didNotificationLaunchApp ?? false) && response != null) {
        await _onResponse(response);
      }
    } catch (e) {
      debugPrint('Message notifications are unavailable: $e');
    }
  }

  static Future<void> _onResponse(NotificationResponse response) async {
    if (response.actionId == _replyAction || response.actionId == _readAction) {
      return handleAction(response);
    }
    final payload = _payload(response.payload);
    final code = payload?['chatCode'] as String?;
    if (code == null || code.isEmpty) return;
    final name = payload?['chatName'] as String?;
    // The messages this notification lists are put in the chat first, so
    // it opens with them.
    await ChatsApi.instance.addToCache(code, [
      for (final raw
          in await SharedPreferencesAsync().getStringList(_linesKey(code)) ??
              const <String>[])
        if (_payload(raw)?['m'] case final String message) message,
    ]);
    onOpenChat?.call(code, name == null || name.isEmpty ? null : name);
  }

  /// A message push (data only) arrived while the app is in the
  /// background: adds it to its chat's notification.
  static Future<void> show(Map<String, dynamic> data) async {
    if (!_android) return;
    final code = data['chatCode'] as String?;
    if (code == null || code.isEmpty) return;
    await _init();
    final strings = await _strings();
    final chatName = (data['chatName'] as String?) ?? '';
    final direct = data['direct'] == 'true';
    final sender = (data['senderName'] as String?)?.trim();
    final text = (data['text'] as String?) ?? (data['body'] as String?) ?? '';

    final prefs = SharedPreferencesAsync();
    final key = _linesKey(code);
    final lines = [
      for (final raw in await prefs.getStringList(key) ?? const <String>[])
        if (_payload(raw) case final line?) line,
      {
        's': sender == null || sender.isEmpty ? strings.someone : sender,
        't': text,
        'at': DateTime.now().millisecondsSinceEpoch,
        // The message itself, laid into the chat when this is tapped.
        if (data['message'] case final String message) 'm': message,
      },
    ];
    final kept = lines.length > _maxLines
        ? lines.sublist(lines.length - _maxLines)
        : lines;
    await prefs.setStringList(key, [for (final l in kept) jsonEncode(l)]);
    final token = data['replyToken'] as String?;

    final title = chatName.isNotEmpty ? chatName : (sender ?? '');
    final soundChannel = await prefs.getString(_soundChannelKey);
    final soundUri = await prefs.getString(_soundUriKey);
    await _plugin.show(
      id: 0,
      title: title,
      body: direct ? text : '${kept.last['s']}: $text',
      payload:
          jsonEncode({'chatCode': code, 'chatName': chatName, 'token': token}),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          soundChannel ?? _channel,
          strings.messages,
          // Made by [useSound] already; this is for Android 7, which has
          // no channels.
          sound: soundChannel == null || soundUri == null
              ? null
              : UriAndroidNotificationSound(soundUri),
          icon: 'ic_notification',
          color: const Color(0xFF0ABAB5),
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.message,
          tag: code,
          when: kept.last['at'] as int,
          styleInformation: MessagingStyleInformation(
            Person(name: strings.you, key: 'me'),
            conversationTitle: direct ? null : title,
            groupConversation: !direct,
            messages: [
              for (final l in kept)
                Message(
                  '${l['t']}',
                  DateTime.fromMillisecondsSinceEpoch(l['at'] as int),
                  Person(name: '${l['s']}', key: '${l['s']}'),
                ),
            ],
          ),
          actions: token == null
              ? null
              : [
                  AndroidNotificationAction(
                    _replyAction,
                    strings.reply,
                    inputs: [
                      AndroidNotificationActionInput(
                          label: strings.messageHint),
                    ],
                  ),
                  AndroidNotificationAction(_readAction, strings.markAsRead),
                ],
        ),
      ),
    );
  }

  /// The message sound picked in the profile ([uri], or `system` for the
  /// phone's own): a new notification channel with it, the last one
  /// removed. Android only; iPhones play the file the push names.
  static Future<void> useSound(String uri, String title) async {
    if (!_android) return;
    try {
      await _init();
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final prefs = SharedPreferencesAsync();
      final old = await prefs.getString(_soundChannelKey);
      if (old != null) await android?.deleteNotificationChannel(channelId: old);
      if (!uri.startsWith('content://') && !uri.startsWith('file://')) {
        await prefs.remove(_soundChannelKey);
        await prefs.remove(_soundUriKey);
        return;
      }
      final id = 'messages_${DateTime.now().millisecondsSinceEpoch}';
      final strings = await _strings();
      await android?.createNotificationChannel(AndroidNotificationChannel(
        id,
        title.isEmpty ? strings.messages : '${strings.messages} · $title',
        importance: Importance.high,
        playSound: true,
        sound: UriAndroidNotificationSound(uri),
      ));
      await prefs.setString(_soundChannelKey, id);
      await prefs.setString(_soundUriKey, uri);
    } catch (e) {
      debugPrint('Could not set the message sound: $e');
    }
  }

  /// Reply or Mark as read, from the notification: straight to the
  /// backend with the push's token, then the notification goes.
  static Future<void> handleAction(NotificationResponse response) async {
    final payload = _payload(response.payload);
    final code = payload?['chatCode'] as String?;
    final token = payload?['token'] as String?;
    if (code == null || token == null) return;
    try {
      if (response.actionId == _replyAction) {
        final text = response.input?.trim() ?? '';
        if (text.isEmpty) return;
        await _post('/v1/notifications/reply', {
          'token': token,
          'text': text,
          'clientId': 'notif-${DateTime.now().microsecondsSinceEpoch}',
        });
      } else if (response.actionId == _readAction) {
        await _post('/v1/notifications/read', {'token': token});
      }
    } catch (e) {
      debugPrint('Notification action failed: $e');
    }
    await _init();
    await clearChat(code);
  }

  /// The chat was opened (or answered): its notification and kept lines
  /// go.
  static Future<void> clearChat(String code) async {
    if (!_android) return;
    try {
      await _init();
      await _plugin.cancel(id: 0, tag: code.toUpperCase());
      await SharedPreferencesAsync().remove(_linesKey(code));
    } catch (e) {
      debugPrint('Could not clear the notification: $e');
    }
  }

  static String _linesKey(String code) =>
      'notification_lines_${code.toUpperCase()}';

  static Future<void> _post(String path, Map<String, Object?> body) async {
    final res = await http
        .post(
          ApiConfig.uri(path),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 20));
    if (res.statusCode >= 300) throw HttpException('${res.statusCode}');
  }

  static Map<String, dynamic>? _payload(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final v = jsonDecode(raw);
      return v is Map<String, dynamic> ? v : null;
    } catch (_) {
      return null;
    }
  }

  /// The texts in the language picked in the app (saved by
  /// [LocaleStore]), else the phone's: this may run without the app.
  static Future<AppLocalizations> _strings() async {
    try {
      final saved = await SharedPreferences.getInstance()
          .then((p) => p.getString('app_language'));
      if (saved != null && appLanguages.any((l) => l.code == saved)) {
        return lookupAppLocalizations(Locale(saved));
      }
    } catch (_) {}
    return l10n;
  }
}

/// The notification's buttons while the app isn't running.
@pragma('vm:entry-point')
Future<void> notificationActionInBackground(
  NotificationResponse response,
) async {
  DartPluginRegistrant.ensureInitialized();
  await MessageNotifications.handleAction(response);
}
