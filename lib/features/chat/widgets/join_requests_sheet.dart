import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sinai/api/chats_api.dart';
import 'package:sinai/api/live_socket.dart';
import 'package:sinai/common/app_dialog.dart';
import 'package:sinai/common/app_sheet.dart';
import 'package:sinai/common/chat_avatar.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';

/// Owner and admins of a private group: who asks to join, each with
/// Accept and Decline.
Future<void> showJoinRequests(BuildContext context, String chatCode) =>
    showAppSheet<void>(
      context: context,
      wide: true,
      isScrollControlled: true,
      builder: (_) => _JoinRequestsSheet(chatCode: chatCode),
    );

class _JoinRequestsSheet extends StatefulWidget {
  const _JoinRequestsSheet({required this.chatCode});

  final String chatCode;

  @override
  State<_JoinRequestsSheet> createState() => _JoinRequestsSheetState();
}

class _JoinRequestsSheetState extends State<_JoinRequestsSheet> {
  List<Map<String, dynamic>>? _requests;

  /// Requests being answered, by user id.
  final Set<String> _busy = {};
  StreamSubscription<LiveEvent>? _live;

  @override
  void initState() {
    super.initState();
    _load();
    // Someone asked, took it back, or another admin answered.
    _live = LiveSocket.instance
        .eventsOf(widget.chatCode)
        .where(
            (e) => e.type == 'chat.updated' || e.type == LiveEvent.reconnected)
        .listen((_) => _load());
  }

  @override
  void dispose() {
    _live?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final list = await ChatsApi.instance.joinRequests(widget.chatCode);
      if (mounted) setState(() => _requests = list);
    } catch (e) {
      debugPrint('Loading join requests failed: $e');
      if (mounted) setState(() => _requests ??= const []);
    }
  }

  Future<void> _answer(String uid, String name, bool accept) async {
    setState(() => _busy.add(uid));
    try {
      await ChatsApi.instance
          .answerJoinRequest(widget.chatCode, uid, accept: accept);
      if (accept) showToast(l10n.joinRequestAccepted(name));
      if (mounted) {
        setState(() => _requests?.removeWhere((r) => r['userId'] == uid));
      }
    } catch (e) {
      debugPrint('Answering a join request failed: $e');
      showToast(l10n.checkInternetTryAgain, kind: ToastKind.error);
      await _load();
    }
    if (mounted) setState(() => _busy.remove(uid));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    final requests = _requests;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.joinRequests,
              textAlign: TextAlign.center,
              style: text.titleSmall.copyWith(color: colors.textPrimary),
            ),
            const SizedBox(height: 12),
            if (requests == null)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (requests.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  l10n.noJoinRequests,
                  textAlign: TextAlign.center,
                  style: text.bodyLarge.copyWith(color: colors.textSecondary),
                ),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final r in requests)
                      _RequestRow(
                        name: (r['name'] as String?)?.trim().isNotEmpty == true
                            ? (r['name'] as String).trim()
                            : l10n.noName,
                        photoUrl: ChatsApi.fileUrl(r['photoUrl']),
                        busy: _busy.contains(r['userId']),
                        onAnswer: (name, accept) =>
                            _answer(r['userId'] as String, name, accept),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            DialogButton(
              label: l10n.close,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestRow extends StatelessWidget {
  const _RequestRow({
    required this.name,
    required this.photoUrl,
    required this.busy,
    required this.onAnswer,
  });

  final String name;
  final String? photoUrl;
  final bool busy;
  final void Function(String name, bool accept) onAnswer;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          ChatAvatar(title: name, photoUrl: photoUrl, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodyLarge
                  .copyWith(color: context.colorTheme.textPrimary),
            ),
          ),
          DialogButton(
            label: l10n.decline,
            kind: DialogButtonKind.destructiveSoft,
            compact: true,
            onPressed: busy ? null : () => onAnswer(name, false),
          ),
          const SizedBox(width: 8),
          DialogButton(
            label: l10n.accept,
            kind: DialogButtonKind.soft,
            compact: true,
            loading: busy,
            onPressed: busy ? null : () => onAnswer(name, true),
          ),
        ],
      ),
    );
  }
}
