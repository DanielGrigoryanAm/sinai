import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/api/chat_watch.dart';
import 'package:sinai/api/chats_api.dart';
import 'package:sinai/common/app_dialog.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/router/app_router.dart';
import 'package:sinai/api/safety_api.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/settings_section.dart';
import 'package:sinai/features/safety/safety_actions.dart';
import 'package:sinai/common/chat_avatar.dart';
import 'package:sinai/common/custom_app_bar.dart';
import 'package:sinai/common/emoji_text.dart';
import 'package:sinai/features/chat/chat_status.dart';
import 'package:sinai/features/chat/widgets/image_viewer_screen.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/l10n/l10n.dart';

/// Someone else's profile, opened from a chat they are in: their photo,
/// name and whether they are online, kept live from the chat, what they
/// wrote about themselves and, outside a direct chat with them, a button
/// to write to them.
class PersonProfileScreen extends StatefulWidget {
  const PersonProfileScreen({
    super.key,
    required this.chatCode,
    required this.userId,
    this.name,
    this.photoUrl,
    this.onChatInfo,
  });

  final String chatCode;
  final String userId;

  /// Opened from a direct chat's header: a "Chat settings" row closes the
  /// profile and opens the chat's info (mute, colours, delete).
  final VoidCallback? onChatInfo;

  /// What the chat already knew, shown until the live copy arrives.
  final String? name;
  final String? photoUrl;

  static Future<void> open(
    BuildContext context, {
    required String chatCode,
    required String userId,
    String? name,
    String? photoUrl,
    VoidCallback? onChatInfo,
  }) {
    // Whether they are blocked, for the Block / Unblock row.
    unawaited(SafetyApi.instance.load().then((_) {}, onError: (_) {}));
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PersonProfileScreen(
          chatCode: chatCode,
          userId: userId,
          name: name,
          photoUrl: photoUrl,
          onChatInfo: onChatInfo,
        ),
      ),
    );
  }

  @override
  State<PersonProfileScreen> createState() => _PersonProfileScreenState();
}

class _PersonProfileScreenState extends State<PersonProfileScreen> {
  /// Their profile from the backend: about and their code (for Message).
  Person? _person;

  late final _chat = watchChat(widget.chatCode);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final person = await ChatsApi.instance.personById(widget.userId);
      if (mounted) setState(() => _person = person);
    } catch (e) {
      debugPrint('Loading the profile of ${widget.userId} failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final barBottom = CustomAppBar.extentOf(context);
    final chatCode = widget.chatCode;
    final userId = widget.userId;
    final person = _person;

    return Scaffold(
      backgroundColor: colors.backgroundPrimary,
      appBar: const CustomAppBar(showBackButton: true),
      extendBodyBehindAppBar: true,
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: _chat,
        builder: (context, snapshot) {
          final members =
              snapshot.data?['members'] as Map<String, Map<String, dynamic>>?;
          final member = members?[userId];
          final given = ((member?['name'] as String?) ??
                  person?.name ??
                  widget.name ??
                  '')
              .trim();
          final shownName = given.isEmpty ? l10n.noName : given;
          final photo = (member?['photoUrl'] as String?) ??
              person?.photoUrl ??
              widget.photoUrl;
          // In a direct chat with them, Message would open this chat.
          final direct = snapshot.data?['direct'] == true;
          final canMessage =
              person != null && !direct && userId != ApiClient.instance.userId;
          final online = member?['online'] == true;
          final lastSeen = member?['lastSeen'] as DateTime?;
          final status = online
              ? l10n.online
              : lastSeen == null
                  ? null
                  : ChatStatusController.lastSeenText(lastSeen);

          return ListView(
            padding: EdgeInsets.fromLTRB(24, barBottom + 16, 24,
                32 + MediaQuery.paddingOf(context).bottom),
            children: [
              _ProfileHead(
                name: shownName,
                photoUrl: photo,
                status: status,
                online: online,
                about: person?.about,
              ),
              const SizedBox(height: 32),
              if (canMessage) ...[
                _MessageButton(person: person),
                const SizedBox(height: 24),
              ],
              if (widget.onChatInfo case final onChatInfo?) ...[
                SettingsSection(
                  rows: [
                    SettingsRow(
                      leading: const Icon(AppIcons.chatSettings),
                      trailing: Icon(
                        AppIcons.arrowRight,
                        size: 18,
                        color: colors.textSecondary,
                      ),
                      onTap: () {
                        Navigator.of(context).pop();
                        onChatInfo();
                      },
                      child: Text(l10n.chatSettings),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
              _SafetyRows(chatCode: chatCode, userId: userId, name: shownName),
            ],
          );
        },
      ),
    );
  }
}

/// Someone opened by their personal code (a scanned QR code or their
/// link): photo, name, a button to write to them (opens or makes the
/// one-to-one chat) and Block. No chat yet, so no Report here.
class CodeProfileScreen extends StatefulWidget {
  const CodeProfileScreen({super.key, required this.person});

  final Person person;

  static Future<void> open(NavigatorState navigator, Person person) {
    unawaited(SafetyApi.instance.load().then((_) {}, onError: (_) {}));
    return navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => CodeProfileScreen(person: person),
      ),
    );
  }

  @override
  State<CodeProfileScreen> createState() => _CodeProfileScreenState();
}

class _CodeProfileScreenState extends State<CodeProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final barBottom = CustomAppBar.extentOf(context);
    final person = widget.person;
    final name = person.name.isEmpty ? l10n.noName : person.name;

    return Scaffold(
      backgroundColor: colors.backgroundPrimary,
      appBar: const CustomAppBar(showBackButton: true),
      extendBodyBehindAppBar: true,
      body: ListView(
        padding: EdgeInsets.fromLTRB(
            24, barBottom + 16, 24, 32 + MediaQuery.paddingOf(context).bottom),
        children: [
          _ProfileHead(
            name: name,
            photoUrl: person.photoUrl,
            about: person.about,
          ),
          const SizedBox(height: 32),
          _MessageButton(person: person),
          const SizedBox(height: 24),
          _BlockRow(userId: person.id, name: name),
        ],
      ),
    );
  }
}

/// Message: opens (or makes) the one-to-one chat with [person], in place
/// of this profile.
class _MessageButton extends StatefulWidget {
  const _MessageButton({required this.person});

  final Person person;

  @override
  State<_MessageButton> createState() => _MessageButtonState();
}

class _MessageButtonState extends State<_MessageButton> {
  bool _opening = false;

  Future<void> _message() async {
    final person = widget.person;
    setState(() => _opening = true);
    try {
      final chatCode = await ChatsApi.instance.openDirect(person.code);
      if (!mounted) return;
      final router = context.router;
      // Back from the chat leads where the profile was opened from.
      Navigator.of(context).pop();
      await router.push(ChatRoute(chatCode: chatCode, chatName: person.name));
    } catch (e) {
      debugPrint('Opening the chat with ${person.code} failed: $e');
      if (!mounted) return;
      setState(() => _opening = false);
      showToast(
        e is ApiException ? e.readable : l10n.couldNotOpenChat,
        kind: ToastKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) => DialogButton(
        label: l10n.message,
        icon: AppIcons.chat,
        kind: DialogButtonKind.soft,
        loading: _opening,
        onPressed: _opening ? null : _message,
      );
}

/// Photo (full screen on a tap), name and, when known, online status.
class _ProfileHead extends StatelessWidget {
  const _ProfileHead({
    required this.name,
    this.photoUrl,
    this.status,
    this.online = false,
    this.about,
  });

  final String name;
  final String? photoUrl;
  final String? status;
  final bool online;

  /// What they wrote about themselves; nothing shown when empty.
  final String? about;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    final photo = photoUrl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: GestureDetector(
            // The photo opens full screen, like in a chat.
            onTap: photo == null
                ? null
                : () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ImageViewerScreen(imageUrl: photo),
                      ),
                    ),
            child: ChatAvatar(title: name, photoUrl: photo, size: 128),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          name,
          textAlign: TextAlign.center,
          style: text.titleLarge.copyWith(fontSize: 24),
        ),
        if (status != null) ...[
          const SizedBox(height: 4),
          Text(
            status!,
            textAlign: TextAlign.center,
            style: text.bodyLarge.copyWith(
              fontSize: 15,
              color: online ? colors.secondary : colors.textSecondary,
            ),
          ),
        ],
        if (about?.isNotEmpty == true) ...[
          const SizedBox(height: 16),
          Text.rich(
            TextSpan(children: emojiSpans(about!)),
            textAlign: TextAlign.center,
            style: text.bodyLarge.copyWith(fontSize: 15, height: 1.4),
          ),
        ],
      ],
    );
  }
}

/// Block (or Unblock) on its own, for a profile opened without a chat.
class _BlockRow extends StatelessWidget {
  const _BlockRow({required this.userId, required this.name});

  final String userId;
  final String name;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: SafetyApi.instance.blockedIds,
      builder: (context, blocked, _) {
        final isBlocked = blocked.contains(userId);
        return SettingsSection(
          rows: [
            SettingsRow(
              leading: const Icon(AppIcons.block),
              color: isBlocked ? null : _SafetyRows._red,
              onTap: isBlocked
                  ? () => unblockFlow(userId: userId, name: name)
                  : () => blockFlow(context, userId: userId, name: name),
              child: Text(isBlocked ? l10n.unblock : l10n.block),
            ),
          ],
        );
      },
    );
  }
}

/// Report and Block (or Unblock) for this person.
class _SafetyRows extends StatelessWidget {
  const _SafetyRows({
    required this.chatCode,
    required this.userId,
    required this.name,
  });

  final String chatCode;
  final String userId;
  final String name;

  static const _red = Color(0xFFDC2626);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: SafetyApi.instance.blockedIds,
      builder: (context, blocked, _) {
        final isBlocked = blocked.contains(userId);
        return SettingsSection(
          rows: [
            SettingsRow(
              leading: const Icon(AppIcons.report),
              color: _red,
              onTap: () => reportFlow(
                context,
                chatCode: chatCode,
                userId: userId,
                name: name,
              ),
              child: Text(l10n.report),
            ),
            SettingsRow(
              leading: const Icon(AppIcons.block),
              color: isBlocked ? null : _red,
              onTap: isBlocked
                  ? () => unblockFlow(userId: userId, name: name)
                  : () => blockFlow(
                        context,
                        userId: userId,
                        name: name,
                      ),
              child: Text(isBlocked ? l10n.unblock : l10n.block),
            ),
          ],
        );
      },
    );
  }
}
