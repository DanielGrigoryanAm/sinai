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
import 'package:sinai/common/profile_cover.dart';
import 'package:sinai/common/settings_section.dart';
import 'package:sinai/features/safety/safety_actions.dart';
import 'package:sinai/common/chat_avatar.dart';
import 'package:sinai/common/custom_app_bar.dart';
import 'package:sinai/common/emoji_text.dart';
import 'package:sinai/features/call/call_service.dart';
import 'package:sinai/features/chat/chat_status.dart';
import 'package:sinai/features/chat/widgets/chat_media_screen.dart';
import 'package:sinai/features/chat/widgets/image_viewer_screen.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/l10n/l10n.dart';

/// Someone else's profile, opened from a chat they are in: their photo,
/// name and whether they are online, kept live from the chat, what they
/// wrote about themselves, Message / Call / Video, the media of the direct
/// chat with them and the groups the user shares with them.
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
          // A direct chat with them: Message leads back to it, calls ring
          // in it.
          final direct = snapshot.data?['direct'] == true;
          final online = member?['online'] == true;
          final lastSeen = member?['lastSeen'] as DateTime?;
          final status = online
              ? l10n.online
              : lastSeen == null
                  ? null
                  : ChatStatusController.lastSeenText(lastSeen);

          return ListView(
            padding: EdgeInsets.only(
                bottom: 32 + MediaQuery.paddingOf(context).bottom),
            children: [
              _ProfileHead(
                name: shownName,
                photoUrl: photo,
                status: status,
                online: online,
                about: person?.about,
              ),
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (userId != ApiClient.instance.userId)
                      _Together(
                        userId: userId,
                        person: person,
                        directChat: direct ? chatCode : null,
                        openedFrom: chatCode,
                      ),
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
                    _SafetyRows(
                        chatCode: chatCode, userId: userId, name: shownName),
                  ],
                ),
              ),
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
    final person = widget.person;
    final name = person.name.isEmpty ? l10n.noName : person.name;

    return Scaffold(
      backgroundColor: colors.backgroundPrimary,
      appBar: const CustomAppBar(showBackButton: true),
      extendBodyBehindAppBar: true,
      body: ListView(
        padding:
            EdgeInsets.only(bottom: 32 + MediaQuery.paddingOf(context).bottom),
        children: [
          _ProfileHead(
            name: name,
            photoUrl: person.photoUrl,
            about: person.about,
          ),
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Together(userId: person.id, person: person),
                _BlockRow(userId: person.id, name: name),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// What the user has with this person: Message, Call and Video, the
/// photos, voice and files of their direct chat, and the groups they are
/// both in. Each part ends with its own gap below.
class _Together extends StatefulWidget {
  const _Together({
    required this.userId,
    required this.person,
    this.directChat,
    this.openedFrom,
  });

  final String userId;

  /// Their profile; Message and the calls wait for it (its code opens the
  /// direct chat).
  final Person? person;

  /// Opened from the direct chat with them: its code.
  final String? directChat;

  /// The chat the profile was opened from: a tap on that group goes back.
  final String? openedFrom;

  @override
  State<_Together> createState() => _TogetherState();
}

class _TogetherState extends State<_Together> {
  Together? _together;

  /// Which button is opening the chat: 'message', 'call' or 'video'.
  String? _busy;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final together = await ChatsApi.instance.together(widget.userId);
      if (mounted) setState(() => _together = together);
    } catch (e) {
      debugPrint('Loading what we share with ${widget.userId} failed: $e');
    }
  }

  String? get _direct => widget.directChat ?? _together?.direct;

  /// The direct chat's code, making the chat if there is none yet.
  Future<String> _openDirect(Person person) async =>
      _direct ?? await ChatsApi.instance.openDirect(person.code);

  Future<void> _run(String what, Future<void> Function(Person) action) async {
    final person = widget.person;
    if (person == null || _busy != null) return;
    setState(() => _busy = what);
    try {
      await action(person);
    } catch (e) {
      debugPrint('$what with ${person.code} failed: $e');
      if (mounted) {
        showToast(
          e is ApiException ? e.readable : l10n.couldNotOpenChat,
          kind: ToastKind.error,
        );
      }
    }
    if (mounted) setState(() => _busy = null);
  }

  Future<void> _message(Person person) async {
    // From the direct chat itself, back to it.
    if (widget.directChat != null) {
      Navigator.of(context).pop();
      return;
    }
    final chatCode = await _openDirect(person);
    if (!mounted) return;
    final router = context.router;
    // Back from the chat leads where the profile was opened from.
    Navigator.of(context).pop();
    await router.push(ChatRoute(chatCode: chatCode, chatName: person.name));
  }

  Future<void> _call(Person person, {required bool video}) async {
    final chatCode = await _openDirect(person);
    // The call lies over the whole app; the profile stays under it.
    await CallService.instance.call(chatCode, video: video);
  }

  void _openGroup(CommonGroup group) {
    final navigator = Navigator.of(context);
    if (group.code == widget.openedFrom) {
      navigator.pop();
      return;
    }
    final router = context.router;
    navigator.pop();
    router.push(ChatRoute(chatCode: group.code, chatName: group.name));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    final ready = widget.person != null;
    final direct = _direct;
    final groups = _together?.groups ?? const <CommonGroup>[];

    Widget button(String what, String label, IconData icon,
            Future<void> Function(Person) action) =>
        Expanded(
          child: DialogButton(
            label: label,
            icon: icon,
            kind: DialogButtonKind.plain,
            stacked: true,
            loading: _busy == what,
            onPressed: ready && _busy == null ? () => _run(what, action) : null,
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 10,
          children: [
            button('message', l10n.message, AppIcons.message, _message),
            button('call', l10n.callAction, AppIcons.call,
                (p) => _call(p, video: false)),
            button('video', l10n.videoAction, AppIcons.video,
                (p) => _call(p, video: true)),
          ],
        ),
        const SizedBox(height: 24),
        if (direct != null) ...[
          SettingsSection(
            rows: [
              SettingsRow(
                leading: const Icon(AppIcons.images),
                trailing: Icon(
                  AppIcons.arrowRight,
                  size: 18,
                  color: colors.textSecondary,
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ChatMediaScreen(chatCode: direct),
                  ),
                ),
                child: Text(l10n.sharedMedia),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
        if (groups.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              l10n.groupsTogether(groups.length),
              style: text.bodyLarge.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
          ),
          SettingsSection(
            rows: [
              for (final group in groups)
                SettingsRow(
                  height: 64,
                  trailing: Icon(
                    AppIcons.arrowRight,
                    size: 18,
                    color: colors.textSecondary,
                  ),
                  onTap: () => _openGroup(group),
                  child: Row(
                    children: [
                      ChatAvatar(
                        title: group.name,
                        photoUrl: group.photoUrl,
                        size: 40,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              group.name.isEmpty ? l10n.noName : group.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              l10n.membersCount(group.members),
                              style: text.bodyLarge.copyWith(
                                fontSize: 13,
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ],
    );
  }
}

/// The photo across the top (full screen on a tap), name and, when
/// known, online status over it; what they wrote about themselves under it.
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
    final text = context.textTheme;
    final photo = photoUrl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProfileCover(
          name: name,
          subtitle: status,
          subtitleAccent: online,
          photoUrl: photo,
          // The photo opens full screen, like in a chat.
          onPhotoTap: photo == null
              ? null
              : () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ImageViewerScreen(imageUrl: photo),
                    ),
                  ),
        ),
        if (about?.isNotEmpty == true)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Text.rich(
              TextSpan(children: emojiSpans(about!)),
              style: text.bodyLarge.copyWith(fontSize: 15, height: 1.4),
            ),
          ),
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
