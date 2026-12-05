import 'package:flutter/material.dart';
import 'package:sinai/common/app_sheet.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/features/settings/app_colors_screen.dart';
import 'package:sinai/features/chat/widgets/chat_media_screen.dart';
import 'package:flutter/services.dart';
import 'package:sinai/common/photo_crop_screen.dart';
import 'package:sinai/api/chat_watch.dart';
import 'package:sinai/api/chats_api.dart';
import 'package:sinai/api/current_user.dart';
import 'package:sinai/common/chat_avatar.dart';
import 'package:sinai/common/confirm_dialog.dart';
import 'package:sinai/features/chat/chat_status.dart';
import 'package:sinai/features/profile/person_profile_screen.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/features/invite/invite_links.dart';
import 'package:sinai/features/invite/invite_qr.dart';

/// Bottom sheet with the chat details. Resolves to `true` when the user
/// chose to leave (or, for the owner, delete) the chat.
Future<bool> showChatInfoSheet(
  BuildContext context,
  String chatCode, {
  VoidCallback? onSearch,
}) async {
  final result = await showAppSheet<Object>(
    context: context,
    wide: true,
    isScrollControlled: true,
    builder: (_) =>
        ChatInfoSheet(chatCode: chatCode, canSearch: onSearch != null),
  );
  if (result == _searchResult) onSearch?.call();
  return result == true;
}

const _searchResult = 'search';

class _SheetRow extends StatelessWidget {
  const _SheetRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    return Material(
      color: colors.backgroundPrimary,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: colors.secondary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: context.textTheme.bodyLarge.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              Icon(AppIcons.arrowRight, size: 18, color: colors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class ChatInfoSheet extends StatefulWidget {
  const ChatInfoSheet({
    super.key,
    required this.chatCode,
    this.canSearch = false,
  });

  final String chatCode;

  /// Shows a "Search messages" row; picking it closes the sheet.
  final bool canSearch;

  @override
  State<ChatInfoSheet> createState() => _ChatInfoSheetState();
}

class _ChatInfoSheetState extends State<ChatInfoSheet> {
  static const _dangerColor = Color(0xFFDC2626);

  // Live, so a new photo or a removed member shows at once.
  late final Stream<Map<String, dynamic>?> _chat = watchChat(widget.chatCode);
  bool _copied = false;

  /// The chat's QR code shown under its code.
  bool _showQr = false;
  bool _uploadingPhoto = false;

  String? get _me => currentUserId();

  /// Owner only: people removed from the chat, who can't join again by
  /// the code until let back in; loaded once the sheet knows the user
  /// owns the chat.
  List<Map<String, dynamic>>? _removed;
  bool _loadingRemoved = false;

  Future<void> _loadRemoved() async {
    if (_loadingRemoved) return;
    _loadingRemoved = true;
    try {
      final list = await ChatsApi.instance.removedMembers(widget.chatCode);
      if (mounted) setState(() => _removed = list);
    } catch (e) {
      debugPrint('Loading removed members failed: $e');
    } finally {
      _loadingRemoved = false;
    }
  }

  /// Owner only: lets a removed person join again by the code.
  Future<void> _letBack(String uid, String name) async {
    try {
      await ChatsApi.instance.letBack(widget.chatCode, uid);
      showToast(l10n.letBackDone(name));
      await _loadRemoved();
    } catch (e) {
      debugPrint('Letting a member back failed: $e');
      showToast(l10n.couldNotLetBack, kind: ToastKind.error);
    }
  }

  /// Owner only: picks a photo and makes it the chat's picture.
  Future<void> _changePhoto(String? oldPhotoUrl) async {
    try {
      final photo = await pickRoundPhoto(context);
      if (photo == null || !mounted) return;
      setState(() => _uploadingPhoto = true);
      await ChatsApi.instance.setPhoto(
        widget.chatCode,
        photo.bytes,
        photo.type,
      );
    } catch (e) {
      debugPrint('Changing the chat photo failed: $e');
      showToast(l10n.couldNotChangePhoto, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  /// Owner only: takes a member out of the chat.
  Future<void> _removeMember(String uid, String name) async {
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.removeMemberTitle(name),
      message: l10n.removeMemberBody,
      confirmLabel: l10n.remove,
      destructive: true,
    );
    if (!confirmed) return;
    try {
      await ChatsApi.instance.removeMember(widget.chatCode, uid);
      await _loadRemoved();
    } catch (e) {
      debugPrint('Removing a member failed: $e');
      showToast(l10n.couldNotRemoveMember, kind: ToastKind.error);
    }
  }

  /// Owner only: renames the chat for everyone.
  Future<void> _rename(String current) async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _RenameDialog(current: current),
    );
    final trimmed = name?.trim() ?? '';
    if (trimmed.isEmpty || trimmed == current) return;
    try {
      await ChatsApi.instance.rename(widget.chatCode, trimmed);
    } catch (e) {
      debugPrint('Renaming the chat failed: $e');
      showToast(l10n.couldNotRenameChat, kind: ToastKind.error);
    }
  }

  /// A direct chat's other person.
  void _openPeer(
    List<String> memberIds,
    Map<String, Map<String, dynamic>>? info,
  ) {
    final peer = memberIds.where((id) => id != _me).firstOrNull;
    if (peer == null) return;
    PersonProfileScreen.open(
      context,
      chatCode: widget.chatCode,
      userId: peer,
      name: info?[peer]?['name'] as String?,
      photoUrl: info?[peer]?['photoUrl'] as String?,
    );
  }

  Future<void> _copyCode() async {
    await Clipboard.setData(ClipboardData(text: widget.chatCode));
    if (!mounted) return;
    setState(() => _copied = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;

    // The sheet (`showAppSheet`) gives the shape and the bar on top.
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: StreamBuilder<Map<String, dynamic>?>(
          stream: _chat,
          builder: (context, snapshot) {
            final data = snapshot.data;
            // Names and online status, when the backend sends them.
            final memberInfo =
                data?['members'] as Map<String, Map<String, dynamic>>?;
            final memberIds = ((data?['participantIds'] as List?) ?? [])
                .whereType<String>()
                .toList();
            final chatName = (data?['name'] as String?)?.trim() ?? '';
            final ownerId = data?['ownerId'] as String?;
            final isOwner = data != null && ownerId == _me;
            if (isOwner && _removed == null && !_loadingRemoved) {
              WidgetsBinding.instance
                  .addPostFrameCallback((_) => _loadRemoved());
            }
            // A direct chat is named after the other person and has no
            // code to share: nothing to rename, nothing to copy.
            final direct = data?['direct'] == true;
            final canEdit = isOwner && !direct;
            final photoUrl = data?['photoUrl'] as String?;
            // Owner first, then the user, then everyone else.
            memberIds.sort((a, b) {
              int rank(String uid) => uid == ownerId ? 0 : (uid == _me ? 1 : 2);
              return rank(a).compareTo(rank(b));
            });

            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: GestureDetector(
                      // The owner changes a group's photo; in a direct
                      // chat it is the other person's, opening their
                      // profile.
                      onTap: canEdit && !_uploadingPhoto
                          ? () => _changePhoto(photoUrl)
                          : direct
                              ? () => _openPeer(memberIds, memberInfo)
                              : null,
                      child: Stack(
                        children: [
                          ChatAvatar(
                            title: chatName.isNotEmpty
                                ? chatName
                                : widget.chatCode,
                            photoUrl: photoUrl,
                            size: 84,
                          ),
                          if (_uploadingPhoto)
                            Positioned.fill(
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Color(0x66000000),
                                  shape: BoxShape.circle,
                                ),
                                child: const Center(
                                  child: SizedBox.square(
                                    dimension: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          // Only the owner can change the photo.
                          if (canEdit && !_uploadingPhoto)
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: colors.secondary,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: colors.backgroundSecondary,
                                    width: 2,
                                  ),
                                ),
                                child: Icon(
                                  AppIcons.camera,
                                  size: 16,
                                  color: Colors.white,
                                  semanticLabel: l10n.changeChatPhoto,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  GestureDetector(
                    onTap: canEdit ? () => _rename(chatName) : null,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            chatName.isNotEmpty ? chatName : widget.chatCode,
                            textAlign: TextAlign.center,
                            style: text.titleLarge,
                          ),
                        ),
                        if (canEdit) ...[
                          const SizedBox(width: 6),
                          Icon(
                            AppIcons.edit,
                            size: 18,
                            color: colors.secondary,
                            semanticLabel: l10n.renameChat,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (!direct) ...[
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                      decoration: BoxDecoration(
                        color: colors.backgroundPrimary,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: colors.border),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.chatCodeCaps,
                                      style: text.bodySmall.copyWith(
                                        fontSize: 12,
                                        letterSpacing: 0.6,
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    SelectableText(
                                      widget.chatCode,
                                      style: text.titleSmall,
                                    ),
                                  ],
                                ),
                              ),
                              // Shows or hides the chat's QR code below.
                              IconButton(
                                tooltip: l10n.qrCode,
                                onPressed: () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _showQr = !_showQr);
                                },
                                icon: Icon(
                                  Icons.qr_code_2_rounded,
                                  color: _showQr
                                      ? colors.textPrimary
                                      : colors.secondary,
                                ),
                              ),
                              IconButton(
                                tooltip: l10n.copyCode,
                                onPressed: _copyCode,
                                icon: Icon(
                                  _copied ? AppIcons.check : AppIcons.copy,
                                  color: colors.secondary,
                                ),
                              ),
                              Builder(
                                builder: (button) => IconButton(
                                  tooltip: l10n.share,
                                  onPressed: () => shareText(
                                    button,
                                    l10n.shareChatText(
                                      chatName.isNotEmpty
                                          ? chatName
                                          : widget.chatCode,
                                      InviteLinks.chatUrl(widget.chatCode),
                                    ),
                                  ),
                                  icon: Icon(
                                    AppIcons.share,
                                    color: colors.secondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          // A camera or the app's scanner joins the chat.
                          AnimatedSize(
                            duration: const Duration(milliseconds: 240),
                            curve: Curves.easeOutCubic,
                            alignment: Alignment.topCenter,
                            child: _showQr
                                ? Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(0, 12, 8, 6),
                                    child: InviteQr(
                                      url: InviteLinks.chatUrl(widget.chatCode),
                                      size: 200,
                                      semanticLabel: l10n.qrCode,
                                    ),
                                  )
                                : const SizedBox(width: double.infinity),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  // This chat's own colors; the app's are in the profile.
                  _SheetRow(
                    icon: AppIcons.palette,
                    label: l10n.chatColors,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            ChatColorsScreen(chatCode: widget.chatCode),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Material(
                    color: colors.backgroundPrimary,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ChatMediaScreen(chatCode: widget.chatCode),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            Icon(AppIcons.images, color: colors.secondary),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                l10n.photosAndVoice,
                                style: text.bodyLarge.copyWith(
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                            Icon(
                              AppIcons.arrowRight,
                              size: 18,
                              color: colors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // A direct chat is two people: its photo leads to the
                  // other one's profile instead.
                  if (memberIds.isNotEmpty && !direct) ...[
                    const SizedBox(height: 24),
                    Text(
                      l10n.membersCaps(memberIds.length),
                      style: text.bodySmall.copyWith(
                        fontSize: 12,
                        letterSpacing: 0.6,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    for (final uid in memberIds)
                      _MemberRow(
                        chatCode: widget.chatCode,
                        uid: uid,
                        isMe: uid == _me,
                        isOwner: uid == ownerId,
                        info: memberInfo?[uid],
                        onRemove: isOwner && uid != _me
                            ? (name) => _removeMember(uid, name)
                            : null,
                        onTap: uid == _me
                            ? null
                            : () => PersonProfileScreen.open(
                                  context,
                                  chatCode: widget.chatCode,
                                  userId: uid,
                                  name: memberInfo?[uid]?['name'] as String?,
                                  photoUrl:
                                      memberInfo?[uid]?['photoUrl'] as String?,
                                ),
                      ),
                  ],
                  if (isOwner &&
                      !direct &&
                      (_removed?.isNotEmpty ?? false)) ...[
                    const SizedBox(height: 24),
                    Text(
                      l10n.removedCaps(_removed!.length),
                      style: text.bodySmall.copyWith(
                        fontSize: 12,
                        letterSpacing: 0.6,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    for (final r in _removed!)
                      _RemovedRow(
                        name: (r['name'] as String?)?.trim().isNotEmpty == true
                            ? r['name'] as String
                            : l10n.member,
                        photoUrl: ChatsApi.fileUrl(r['photoUrl']),
                        onLetBack: (name) =>
                            _letBack(r['userId'] as String, name),
                      ),
                  ],
                  const SizedBox(height: 16),
                  Material(
                    color: _dangerColor.withAlpha(18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: _dangerColor.withAlpha(40)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () async {
                        final confirmed = await confirmRemoveChat(
                          context,
                          chatTitle:
                              chatName.isNotEmpty ? chatName : widget.chatCode,
                          isOwner: isOwner,
                        );
                        if (confirmed && context.mounted) {
                          Navigator.of(context).pop(true);
                        }
                      },
                      child: SizedBox(
                        height: 56,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 8,
                          children: [
                            Icon(
                              isOwner ? AppIcons.trash : AppIcons.logout,
                              color: _dangerColor,
                              size: 20,
                            ),
                            Text(
                              isOwner ? l10n.deleteChat : l10n.leaveChat,
                              style:
                                  text.titleSmall.copyWith(color: _dangerColor),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(
                      l10n.close,
                      style: text.bodyLarge.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// One member: avatar, name, owner mark, online dot and, for the owner,
/// a remove button. The name comes from the member's presence.
class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.uid,
    required this.chatCode,
    required this.isMe,
    required this.isOwner,
    required this.onRemove,
    this.info,
    this.onTap,
  });

  /// Opens the member's profile; null for the user themself.
  final VoidCallback? onTap;

  /// Name and online status, as the chat brings them.
  final Map<String, dynamic>? info;

  final String uid;
  final String chatCode;

  final bool isMe;
  final bool isOwner;

  /// Called with the member's name; null when they cannot be removed.
  final ValueChanged<String>? onRemove;

  @override
  Widget build(BuildContext context) {
    final known = info ?? const {};
    final given = (known['name'] as String?) ?? '';
    final name = given.isNotEmpty ? given : (isMe ? l10n.you : l10n.member);
    return _content(
      context,
      name,
      known['online'] == true,
      known['lastSeen'] as DateTime?,
    );
  }

  Widget _content(
    BuildContext context,
    String name,
    bool online,
    DateTime? lastSeen,
  ) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    final status = online
        ? l10n.online
        : lastSeen == null
            ? null
            : ChatStatusController.lastSeenText(lastSeen);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Stack(
              children: [
                ChatAvatar(
                  title: name,
                  photoUrl: (info ?? const {})['photoUrl'] as String?,
                  size: 40,
                ),
                if (online && !isMe)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: const Color(0xFF22C55E),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.backgroundSecondary,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isMe ? l10n.nameYou(name) : name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (status != null && !isMe)
                    Text(
                      status,
                      style: text.bodySmall.copyWith(
                        fontSize: 12,
                        color: online ? colors.secondary : colors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            if (isOwner)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: colors.secondary.withAlpha(40),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  l10n.owner,
                  style: text.bodySmall.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: colors.secondary,
                  ),
                ),
              ),
            if (onRemove != null)
              IconButton(
                tooltip: l10n.removeName(name),
                icon: Icon(
                  AppIcons.userMinus,
                  size: 20,
                  color: colors.secondary,
                ),
                onPressed: () => onRemove!(name),
              ),
          ],
        ),
      ),
    );
  }
}

/// Someone the owner removed, with a button to let them back in.
class _RemovedRow extends StatelessWidget {
  const _RemovedRow({
    required this.name,
    required this.photoUrl,
    required this.onLetBack,
  });

  final String name;
  final String? photoUrl;
  final ValueChanged<String> onLetBack;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Opacity(
            opacity: 0.6,
            child: ChatAvatar(title: name, photoUrl: photoUrl, size: 40),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodyLarge.copyWith(color: colors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => onLetBack(name),
            child: Text(
              l10n.letBack,
              style: text.bodyLarge.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.secondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Asks for the chat's new name. Owns its text controller, so the field
/// still has it while the dialog animates out.
class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.current});

  final String current;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _controller = TextEditingController(text: widget.current);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(l10n.chatName),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 40,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (v) => Navigator.of(context).pop(v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
