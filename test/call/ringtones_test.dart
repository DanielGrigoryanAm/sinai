import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sinai/features/call/ringtones.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('sinai/ringtone');

  setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.android);
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  void answer(Map<String, Object?>? reply) =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (_) async => reply);

  test('a ringtone picked on the phone is saved for the call screens',
      () async {
    SharedPreferences.setMockInitialValues({});
    final store = Ringtones.instance;
    await store.load();
    expect(store.value, Ringtones.system);

    answer({'uri': 'content://media/internal/audio/media/12', 'title': 'Luna'});
    expect(await store.pickFromPhone(), isTrue);
    expect(store.value, 'content://media/internal/audio/media/12');
    expect(store.name, 'Luna');
    expect(store.ownFile, isFalse);
    expect(await Ringtones.instance.saved(),
        'content://media/internal/audio/media/12');
    expect(Ringtones.androidPath(store.value), store.value);
  });

  test('an own file, then back to the phone\'s ringtone', () async {
    SharedPreferences.setMockInitialValues({});
    final store = Ringtones.instance;
    await store.load();

    answer({
      'uri': 'file:///data/user/0/x/files/ringtones/own_1.mp3',
      'title': 'Song'
    });
    expect(await store.pickFile(), isTrue);
    expect(store.ownFile, isTrue);

    // Closed without a pick: nothing changes.
    answer(null);
    expect(await store.pickFile(), isFalse);
    expect(store.name, 'Song');

    await store.useSystem();
    expect(store.value, Ringtones.system);
    expect(Ringtones.androidPath(store.value), 'system_ringtone_default');
  });

  test('anything else saved counts as the phone\'s ringtone', () async {
    SharedPreferences.setMockInitialValues(
        {'flutter.call_ringtone': 'ring_old'});
    await Ringtones.instance.load();
    expect(Ringtones.instance.value, Ringtones.system);
  });

  test('iPhones always ring with the phone\'s ringtone', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    SharedPreferences.setMockInitialValues(
        {'flutter.call_ringtone': 'content://media/internal/audio/media/12'});
    await Ringtones.instance.load();
    expect(Ringtones.instance.value, Ringtones.system);
    expect(await Ringtones.instance.saved(), Ringtones.system);
  });

  test('the message sound is kept apart from the ringtone', () async {
    SharedPreferences.setMockInitialValues({});
    final calls = Ringtones.instance;
    final messages = Ringtones.messages;
    await calls.load();
    await messages.load();

    final asked = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      asked.add(call);
      return {'uri': 'content://media/external/audio/media/7', 'title': 'Ping'};
    });
    expect(await messages.pickFile(), isTrue);
    expect(asked.single.arguments, {'kind': 'message'});
    expect(messages.ownFile, isTrue);
    expect(messages.name, 'Ping');
    expect(calls.value, Ringtones.system);
    expect(await messages.saved(), 'content://media/external/audio/media/7');
  });

  test('iPhones may pick a message sound, not a ringtone', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(Ringtones.instance.canPick, isFalse);
    expect(Ringtones.messages.canPick, isTrue);
    expect(Ringtones.messages.canPickFromPhone, isFalse);
  });
}
