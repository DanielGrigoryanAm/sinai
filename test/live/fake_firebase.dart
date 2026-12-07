// Signs test users in the way the app does, with a Firebase ID token, but
// the token comes from a stand-in for Firebase on :9098, as in the
// backend's smoke test. The server must be started with
//   FIREBASE_TEST_CERTS_URL=http://localhost:9098 FIREBASE_PROJECT_ID=sinai-smoke
// The key is made with openssl and kept in the temp folder, so test files
// running side by side (each in its own process) sign with the same key.
import 'dart:convert';
import 'dart:io';

import 'package:sinai/api/api_client.dart';

/// The Firebase project the server must be started with.
const _project = 'sinai-smoke';
// Another port when 9098 is taken (the backend's callbot holds 9097 and
// 9098): --dart-define=FAKE_FIREBASE_PORT=9095, and the server's certs URL
// to match.
const _port = int.fromEnvironment('FAKE_FIREBASE_PORT', defaultValue: 9098);

/// This run's users are new to the server.
final _run = DateTime.now().microsecondsSinceEpoch;

Future<({String key, String cert})>? _keyFiles;
Future<void>? _serving;

/// Signs [client] in with Google as [name], a person new to this run.
Future<void> signInAs(ApiClient client, String name) async {
  final token = await _idToken('live-$_run-$name', name);
  final body = await client
      .postPublic('/v1/auth/firebase', {'idToken': token, 'name': name});
  await client.startSession(body as Map<String, dynamic>);
}

Future<({String key, String cert})> _files() => _keyFiles ??= () async {
      final dir = Directory('${Directory.systemTemp.path}/sinai-live-firebase');
      final key = File('${dir.path}/key.pem');
      final cert = File('${dir.path}/cert.pem');
      if (!cert.existsSync()) {
        // Made aside and moved in whole, so a test file starting at the
        // same time never reads half a key.
        final tmp = await Directory.systemTemp.createTemp('sinai-live-');
        final r = await Process.run('openssl', [
          'req',
          '-x509',
          '-newkey',
          'rsa:2048',
          '-nodes',
          '-days',
          '3650',
          '-subj',
          '/CN=live-test',
          '-keyout',
          '${tmp.path}/key.pem',
          '-out',
          '${tmp.path}/cert.pem',
        ]);
        if (r.exitCode != 0) throw StateError('openssl: ${r.stderr}');
        try {
          await tmp.rename(dir.path);
        } on FileSystemException {
          // Another test file made it first: use that one.
          await tmp.delete(recursive: true);
        }
      }
      return (key: key.path, cert: cert.path);
    }();

/// The key id: the certificate's own, so a server that cached an older
/// key fetches this one instead.
String _kid(String certPem) {
  var h = 0;
  for (final c in certPem.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return 'live-$h';
}

/// Publishes the certificate the way Google does. A test file running at
/// the same time may already serve the same one on the port.
Future<void> _serve(String certPem) => _serving ??= () async {
      try {
        final server =
            await HttpServer.bind(InternetAddress.loopbackIPv4, _port);
        server.listen((req) {
          req.response
            ..headers.contentType = ContentType.json
            ..write(jsonEncode({_kid(certPem): certPem}))
            ..close();
        });
      } on SocketException {
        // Taken by another test file, which serves the same certificate.
      }
    }();

String _b64(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');

Future<String> _idToken(String uid, String name) async {
  final files = await _files();
  final certPem = await File(files.cert).readAsString();
  await _serve(certPem);
  final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
  final header = _b64(utf8.encode(
      jsonEncode({'alg': 'RS256', 'typ': 'JWT', 'kid': _kid(certPem)})));
  final payload = _b64(utf8.encode(jsonEncode({
    'aud': _project,
    'iss': 'https://securetoken.google.com/$_project',
    'sub': uid,
    'name': name,
    'iat': now,
    'exp': now + 3600,
    'auth_time': now,
    'firebase': {'sign_in_provider': 'google.com'},
  })));
  final signing = '$header.$payload';
  final openssl =
      await Process.start('openssl', ['dgst', '-sha256', '-sign', files.key]);
  openssl.stdin.add(utf8.encode(signing));
  await openssl.stdin.close();
  final signature = await openssl.stdout
      .fold<List<int>>([], (all, chunk) => all..addAll(chunk));
  if (await openssl.exitCode != 0) {
    throw StateError('openssl could not sign the token');
  }
  return '$signing.${_b64(signature)}';
}
