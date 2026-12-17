import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sinai/features/call/system_call.dart';

/// The calls and the push tokens both listen to the system screen; an
/// answer must reach the calls though the tokens began to listen later.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = 'flutter_callkit_incoming_events';
  const codec = StandardMethodCodec();

  Future<void> answer() =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
        channel,
        codec.encodeSuccessEnvelope({
          'event': CallEventConstants.actionCallAccept,
          'body': {
            'id': '4dfd15fb-67d3-a987-7a28-baf83a5005c9',
            'isAccepted': true,
            'extra': {'callId': '4dfd15fb67d3a9877a28baf83a5005c9'},
          },
        }),
        (_) {},
      );

  setUp(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
          const MethodChannel(channel), (call) async => null));

  test('the plugin gives events only to its last listener', () async {
    final got = <String>[];
    final a = FlutterCallkitIncoming.onEvent.listen((_) => got.add('calls'));
    final b = FlutterCallkitIncoming.onEvent.listen((_) => got.add('tokens'));
    await answer();
    expect(got, ['tokens']);
    await a.cancel();
    await b.cancel();
  });

  test('SystemCall.events gives them to all', () async {
    final got = <String>[];
    SystemCall.events.listen((e) {
      if (e is CallEventActionCallAccept) got.add('calls');
    });
    SystemCall.events.listen((_) => got.add('tokens'));
    await answer();
    expect(got, ['calls', 'tokens']);
  });

  test('nobody listens to the plugin directly', () {
    final direct = [
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            f.readAsStringSync().contains('FlutterCallkitIncoming.onEvent'))
          f.path,
    ];
    expect(direct, ['lib/features/call/system_call.dart']);
  });
}
