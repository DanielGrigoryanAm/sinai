import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sinai/api/chat_watch.dart';
import 'package:sinai/api/safety_api.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/settings_section.dart';
import 'package:sinai/features/safety/safety_actions.dart';
import 'package:sinai/common/chat_avatar.dart';
import 'package:sinai/common/custom_app_bar.dart';
import 'package:sinai/features/chat/chat_status.dart';
import 'package:sinai/features/chat/widgets/image_viewer_screen.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/l10n/l10n.dart';

/// Someone else's profile, opened from a chat they are in: their photo,
/// name and whether they are online, kept live from the chat.
class PersonProfileScreen extends StatelessWidget {
  const PersonProfileScreen({
    super.key,
    required this.chatCode,
    required this.userId,
    this.name,
    this.photoUrl,
  });

  final String chatCode;
  final String userId;

  /// What the chat already knew, shown until the live copy arrives.
  final String? name;
  final String? photoUrl;

  static Future<void> open(
    BuildContext context, {
    required String chatCode,
    required String userId,
    String? name,
    String? photoUrl,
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
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final barBottom = CustomAppBar.extentOf(context);
    final text = context.textTheme;

    return Scaffold(
      backgroundColor: colors.backgroundPrimary,
      appBar: const CustomAppBar(showBackButton: true),
      extendBodyBehindAppBar: true,
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: watchChat(chatCode),
        builder: (context, snapshot) {
          final members =
              snapshot.data?['members'] as Map<String, Map<String, dynamic>>?;
          final member = members?[userId];
          final given = ((member?['name'] as String?) ?? name ?? '').trim();
          final shownName = given.isEmpty ? l10n.noName : given;
          final photo = (member?['photoUrl'] as String?) ?? photoUrl;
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
              Center(
                child: GestureDetector(
                  // The photo opens full screen, like in a chat.
                  onTap: photo == null
                      ? null
                      : () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  ImageViewerScreen(imageUrl: photo),
                            ),
                          ),
                  child: ChatAvatar(
                    title: shownName,
                    photoUrl: photo,
                    size: 128,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                shownName,
                textAlign: TextAlign.center,
                style: text.titleLarge.copyWith(fontSize: 24),
              ),
              if (status != null) ...[
                const SizedBox(height: 4),
                Text(
                  status,
                  textAlign: TextAlign.center,
                  style: text.bodyLarge.copyWith(
                    fontSize: 15,
                    color: online ? colors.secondary : colors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 32),
              _SafetyRows(chatCode: chatCode, userId: userId, name: shownName),
            ],
          );
        },
      ),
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
