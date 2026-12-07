import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:mime/mime.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/api/chats_api.dart';
import 'package:sinai/common/photo_compress.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/features/chat/forward.dart';
import 'package:sinai/features/chat/widgets/chat_file.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/router/app_router.dart';

/// "Share" from other apps (Android): text, links, photos and files sent
/// to S-Kap land in a chat the user picks, which then opens.
///
/// iOS would need a share extension, which needs a paid developer account.
class ShareIntake {
  ShareIntake._();

  static final instance = ShareIntake._();

  AppRouter? _router;
  StreamSubscription<List<SharedMediaFile>>? _subscription;

  void start(AppRouter router) {
    if (kIsWeb || !Platform.isAndroid || _subscription != null) return;
    _router = router;
    final intents = ReceiveSharingIntent.instance;
    _subscription = intents.getMediaStream().listen(
          _received,
          onError: (Object e) => debugPrint('Share intake failed: $e'),
        );
    intents.getInitialMedia().then((files) {
      intents.reset();
      _received(files);
    }).catchError((Object e) => debugPrint('Share intake failed: $e'));
  }

  Future<void> _received(List<SharedMediaFile> files) async {
    // The app's own invite links come as "url" too: app_links opens them.
    final shared = [
      for (final f in files)
        if (!(f.type == SharedMediaType.url && _isInvite(f.path))) f,
    ];
    if (shared.isEmpty || !ApiClient.instance.isSignedIn) return;

    final context = await _navigatorContext();
    if (context == null || !context.mounted) return;
    final target = await pickChat(context, title: l10n.shareTo);
    if (target == null) return;

    try {
      for (final file in shared) {
        await _send(target.code, file);
      }
      showToast(l10n.sentTo(target.title), kind: ToastKind.success);
    } catch (e) {
      debugPrint('Sending what was shared failed: $e');
      showToast(l10n.couldNotShare, kind: ToastKind.error);
    }
    _router?.push(ChatRoute(chatCode: target.code, chatName: target.title));
  }

  static bool _isInvite(String link) =>
      Uri.tryParse(link)?.host.endsWith('sinaisar.app') ?? false;

  /// The navigator once the app is up (a share can start it).
  Future<BuildContext?> _navigatorContext() async {
    for (var i = 0; i < 40; i++) {
      final context = _router?.navigatorKey.currentContext;
      if (context != null) return context;
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    return null;
  }

  Future<void> _send(String code, SharedMediaFile file) async {
    final api = ChatsApi.instance;
    switch (file.type) {
      case SharedMediaType.text || SharedMediaType.url:
        final text = [
          if ((file.message ?? '').trim().isNotEmpty &&
              file.message!.trim() != file.path.trim())
            file.message!.trim(),
          file.path.trim(),
        ].join('\n');
        if (text.isEmpty) return;
        await api.send(code,
            text: text.length > 4000 ? text.substring(0, 4000) : text);
      case SharedMediaType.image:
        final raw = await File(file.path).readAsBytes();
        final type = file.mimeType ??
            lookupMimeType(file.path, headerBytes: raw.take(32).toList()) ??
            'image/jpeg';
        final photo = await compressPhoto(raw, type);
        int? width, height;
        try {
          final codec = await ui.instantiateImageCodec(photo.bytes);
          final frame = await codec.getNextFrame();
          width = frame.image.width;
          height = frame.image.height;
          frame.image.dispose();
        } catch (_) {}
        final key = await api.upload(
          code,
          kind: 'image',
          contentType: photo.type,
          bytes: photo.bytes,
        );
        await api.send(
          code,
          imageKey: key,
          imageWidth: width,
          imageHeight: height,
        );
      case SharedMediaType.video || SharedMediaType.file:
        final local = File(file.path);
        if (await local.length() > maxFileBytes) {
          showToast(l10n.fileTooBig, kind: ToastKind.error);
          return;
        }
        final name = local.uri.pathSegments.lastOrNull ?? 'file';
        await sendFileBytes(code, name, await local.readAsBytes());
    }
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
