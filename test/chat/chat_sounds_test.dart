import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sinai/features/chat/chat_sounds.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('sinai/sounds');
  final played = <String>[];

  setUp(() {
    played.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      played.add((call.arguments as Map)['asset'] as String);
      return null;
    });
    WidgetsBinding.instance
        .handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });

  test('all off by default', () async {
    SharedPreferences.setMockInitialValues({});
    final s = ChatSounds.instance;
    await s.load();
    s.messageSent();
    s.messageReceived();
    s.startedTyping();
    await Future<void>.delayed(Duration.zero);
    expect(played, isEmpty);
  });

  test('a burst of messages sounds once', () async {
    SharedPreferences.setMockInitialValues({'sound_received': true});
    final s = ChatSounds.instance;
    await s.load();
    s.messageReceived();
    s.messageReceived();
    s.messageReceived();
    await Future<void>.delayed(Duration.zero);
    expect(played, [ChatSounds.receiveAsset]);
  });

  test('turned off stays quiet; turned on plays once', () async {
    SharedPreferences.setMockInitialValues({'sound_sent': true});
    final s = ChatSounds.instance;
    await s.load();
    await s.setSent(false);
    s.messageSent();
    await s.setTyping(true);
    expect(played, [ChatSounds.typingAsset]);
    expect((await SharedPreferences.getInstance()).getBool('sound_sent'),
        isFalse);
  });

  test('silent while the app is in the background', () async {
    SharedPreferences.setMockInitialValues({'sound_sent': true});
    await ChatSounds.instance.load();
    WidgetsBinding.instance
        .handleAppLifecycleStateChanged(AppLifecycleState.paused);
    ChatSounds.instance.messageSent();
    await Future<void>.delayed(Duration.zero);
    expect(played, isEmpty);
  });
}
