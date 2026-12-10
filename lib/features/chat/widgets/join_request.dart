import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/api/chats_api.dart';
import 'package:sinai/api/live_socket.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/chat_avatar.dart';
import 'package:sinai/common/custom_button.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';

/// What a guest sees of a private group instead of its messages: the
/// photo, the name, how many are in it, and that it is private.
class PrivateGroupCover extends StatelessWidget {
  const PrivateGroupCover({
    super.key,
    required this.name,
    this.photoUrl,
    this.members,
  });

  final String name;
  final String? photoUrl;
  final int? members;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 0, 32, 140),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ChatAvatar(title: name, photoUrl: photoUrl, size: 96),
            const SizedBox(height: 16),
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.titleLarge.copyWith(color: colors.textPrimary),
            ),
            if (members != null) ...[
              const SizedBox(height: 4),
              Text(
                l10n.membersCount(members!),
                style: text.bodyLarge.copyWith(color: colors.textSecondary),
              ),
            ],
            const SizedBox(height: 20),
            Icon(AppIcons.lock, size: 20, color: colors.textSecondary),
            const SizedBox(height: 8),
            Text(
              l10n.privateGroupGuestHint,
              textAlign: TextAlign.center,
              style: text.bodyLarge.copyWith(
                color: colors.textSecondary,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Where the field is, for a guest of a private group: "Request to
/// join", then "Request sent" with a way to take it back. Accepted (a
/// live event), [onJoined] builds the chat again as a member.
class RequestToJoinBar extends StatefulWidget {
  const RequestToJoinBar({super.key, required this.chatCode, this.onJoined});

  final String chatCode;
  final VoidCallback? onJoined;

  @override
  State<RequestToJoinBar> createState() => _RequestToJoinBarState();
}

class _RequestToJoinBarState extends State<RequestToJoinBar> {
  /// null while loading; then "", "pending" or "declined".
  String? _request;
  bool _busy = false;
  StreamSubscription<LiveEvent>? _live;

  @override
  void initState() {
    super.initState();
    _load();
    _live = LiveSocket.instance.eventsOf(widget.chatCode).listen((e) {
      if (e.type == LiveEvent.reconnected) {
        _load(); // something may have been missed
      } else if (e.type == 'chat.request') {
        final status = (e.data as Map?)?['status'] as String? ?? '';
        if (status == 'accepted') {
          _joined();
        } else if (mounted) {
          setState(() => _request = status);
        }
      }
    });
  }

  @override
  void dispose() {
    _live?.cancel();
    super.dispose();
  }

  void _joined() {
    HapticFeedback.mediumImpact();
    widget.onJoined?.call();
  }

  /// Where the request stands, from the backend.
  Future<void> _load() async {
    try {
      final p = await ChatsApi.instance.groupPreview(widget.chatCode);
      if (!mounted) return;
      if (p['member'] == true) return _joined();
      setState(() => _request = (p['request'] as String?) ?? '');
    } catch (e) {
      debugPrint('Loading the request for ${widget.chatCode} failed: $e');
      if (mounted) setState(() => _request ??= '');
    }
  }

  Future<void> _ask() async {
    setState(() => _busy = true);
    try {
      final p = await ChatsApi.instance.askToJoin(widget.chatCode);
      HapticFeedback.lightImpact();
      if (mounted) setState(() => _request = (p['request'] as String?) ?? '');
    } on ApiException catch (e) {
      if (e.code == 'declined') {
        if (mounted) setState(() => _request = 'declined');
      } else {
        showToast(
          switch (e.code) {
            'removed' => l10n.removedFromChat,
            _ => e.isNotFound ? l10n.chatNotFoundGeneric : e.readable,
          },
          kind: ToastKind.error,
        );
      }
    } catch (e) {
      debugPrint('Asking to join ${widget.chatCode} failed: $e');
      showToast(l10n.checkInternetTryAgain, kind: ToastKind.error);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _cancel() async {
    setState(() => _busy = true);
    try {
      await ChatsApi.instance.cancelJoinRequest(widget.chatCode);
      if (mounted) setState(() => _request = '');
    } catch (e) {
      debugPrint('Taking back the request to ${widget.chatCode} failed: $e');
      showToast(l10n.checkInternetTryAgain, kind: ToastKind.error);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final request = _request;
    final hint = switch (request) {
      'pending' => l10n.joinRequestSentHint,
      'declined' => l10n.joinRequestDeclinedHint,
      _ => l10n.askToJoinHint,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            hint,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: context.colorTheme.textSecondary,
            ),
          ),
        ),
        if (request == 'pending')
          CustomButton.outline(
            text: l10n.cancelJoinRequest,
            leadingIcon: AppIcons.check,
            isLoading: _busy,
            onTap: _busy ? null : _cancel,
          )
        else
          CustomButton.primary(
            text: l10n.requestToJoin,
            isLoading: _busy || request == null,
            onTap: _busy || request != '' ? null : _ask,
          ),
      ],
    );
  }
}
