import 'package:flutter/material.dart';
import 'package:sinai/features/chat/widgets/edge_tab.dart';
import 'package:sinai/common/glass_switch.dart';
import 'package:sinai/common/app_dialog.dart';
import 'package:sinai/common/app_sheet.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/features/settings/app_colors_screen.dart';
import 'package:sinai/features/chat/widgets/chat_media_screen.dart';
import 'package:sinai/features/chat/widgets/join_requests_sheet.dart';
import 'package:flutter/services.dart';
import 'package:sinai/common/photo_crop_screen.dart';
import 'package:sinai/api/chat_watch.dart';
import 'package:sinai/api/chats_api.dart';
import 'package:sinai/api/current_user.dart';
import 'package:sinai/common/chat_avatar.dart';
import 'package:sinai/common/confirm_dialog.dart';
import 'package:sinai/features/chat/chat_status.dart';
import 'package:sinai/features/chats/chat_prefs.dart';
import 'package:sinai/features/profile/person_profile_screen.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/features/chats/hidden_chats.dart';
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

/// The light glass of the sheet's cards, the same as the Close button.
ShapeBorder _cardShape() => RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: Glass.cardBorder),
    );

Color get _cardFill => Glass.card(150);

/// Small grey text that still reads on the glass.
Color _muted(BuildContext context) =>
    context.colorTheme.textPrimary.withAlpha(165);

class _SheetRow extends StatelessWidget {
  const _SheetRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// The setting's current state, under the label.
  final String? value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    return Material(
      color: _cardFill,
      shape: _cardShape(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: colors.secondary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: context.textTheme.bodyLarge.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    if (value != null)
                      Text(
                        value!,
                        style: context.textTheme.bodySmall.copyWith(
                          fontSize: 12,
                          color: _muted(context),
                        ),
                      ),
                  ],
                ),
              ),
              Icon(AppIcons.arrowRight, size: 18, color: _muted(context)),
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

/// A setting switched on the spot, with what it means under it.
class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
    this.hint,
  });

  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    return Material(
      color: _cardFill,
      shape: _cardShape(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
          child: Row(
            children: [
              Icon(icon, color: colors.secondary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: context.textTheme.bodyLarge.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    if (hint != null)
                      Text(
                        hint!,
                        style: context.textTheme.bodySmall.copyWith(
                          fontSize: 12,
                          color: _muted(context),
                        ),
                      ),
                  ],
                ),
              ),
              GlassSwitch(value: value, onChanged: onChanged),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatInfoSheetState extends State<ChatInfoSheet> {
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

  /// Owner and admins: let a removed person join again by the code.
  /// A member was tapped: their card with the profile and, for the owner
  /// or an admin, making them an admin or removing them.
  Future<void> _openMember({
    required String uid,
    required String name,
    required Map<String, dynamic>? info,
    required bool isOwnerOf,
    required bool isAdminOf,
    required bool canRemove,
    required bool canSetAdmin,
  }) async {
    final choice = await showAppSheet<String>(
      context: context,
      builder: (_) => _MemberSheet(
        name: name,
        info: info,
        isOwner: isOwnerOf,
        isAdmin: isAdminOf,
        canRemove: canRemove,
        canSetAdmin: canSetAdmin && !isOwnerOf,
      ),
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case 'profile':
        PersonProfileScreen.open(
          context,
          chatCode: widget.chatCode,
          userId: uid,
          name: info?['name'] as String?,
          photoUrl: info?['photoUrl'] as String?,
        );
      case 'admin' || 'notAdmin':
        await _setAdmin(uid, choice == 'admin');
      case 'remove':
        await _removeMember(uid, name);
    }
  }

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

  /// Owner only: makes the group private (joined by request) or open.
  /// The sheet follows the chat's live update.
  bool _savingPrivate = false;

  Future<void> _setPrivate(bool private) async {
    setState(() => _savingPrivate = true);
    try {
      await ChatsApi.instance.setPrivate(widget.chatCode, private);
    } catch (e) {
      debugPrint('Changing who can join failed: $e');
      showToast(l10n.checkInternetTryAgain, kind: ToastKind.error);
    }
    if (mounted) setState(() => _savingPrivate = false);
  }

  /// Owner and admins: picks a photo and makes it the chat's picture.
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

  /// Owner and admins: takes a member out of the chat.
  Future<void> _removeMember(String uid, String name) async {
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.removeMemberTitle(name),
      message: l10n.removeMemberBody,
      confirmLabel: l10n.remove,
      destructive: true,
      icon: AppIcons.userMinus,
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

  /// Owner and admins: the group's description, for everyone.
  Future<void> _editDescription(String current) async {
    final value = await showAppDialog<String>(
      context: context,
      builder: (context) => _TextDialog(
        title: l10n.groupDescription,
        current: current,
        maxLength: 500,
        multiline: true,
      ),
    );
    if (value == null) return;
    final trimmed = value.trim();
    if (trimmed == current) return;
    try {
      await ChatsApi.instance.setDescription(widget.chatCode, trimmed);
    } catch (e) {
      debugPrint('Saving the description failed: $e');
      showToast(l10n.couldNotSaveDescription, kind: ToastKind.error);
    }
  }

  /// Owner only: names a member an admin, or takes it back.
  Future<void> _setAdmin(String uid, bool admin) async {
    try {
      await ChatsApi.instance.setAdmin(widget.chatCode, uid, admin);
    } catch (e) {
      debugPrint('Changing admins failed: $e');
      showToast(l10n.couldNotChangeAdmin, kind: ToastKind.error);
    }
  }

  /// Owner and admins: renames the chat for everyone.
  Future<void> _rename(String current) async {
    final name = await showAppDialog<String>(
      context: context,
      builder: (context) => _TextDialog(
        title: l10n.chatName,
        current: current,
        maxLength: 40,
      ),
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
            // The owner, or an admin of a group.
            final manages = data != null && managesChat(data, _me);
            if (manages && _removed == null && !_loadingRemoved) {
              WidgetsBinding.instance
                  .addPostFrameCallback((_) => _loadRemoved());
            }
            // A direct chat is named after the other person and has no
            // code to share: nothing to rename, nothing to copy.
            final direct = data?['direct'] == true;
            final canEdit = manages && !direct;
            final photoUrl = data?['photoUrl'] as String?;
            final description = (data?['description'] as String?) ?? '';
            final private = data?['private'] == true;
            final requests = (data?['requests'] as int?) ?? 0;
            final mutedUntil = data?['mutedUntil'] as DateTime?;
            final muted =
                mutedUntil != null && mutedUntil.isAfter(DateTime.now());
            final hidden = data?['hiddenKey'] != null;
            final peer =
                direct ? memberIds.where((id) => id != _me).firstOrNull : null;
            final peerInfo = memberInfo?[peer];
            final peerLastSeen = peerInfo?['lastSeen'] as DateTime?;
            final peerStatus = peerInfo?['online'] == true
                ? l10n.online
                : peerLastSeen == null
                    ? null
                    : ChatStatusController.lastSeenText(peerLastSeen);
            bool isAdmin(String uid) => memberInfo?[uid]?['admin'] == true;
            // Owner first, then admins, the user, everyone else.
            memberIds.sort((a, b) {
              int rank(String uid) => uid == ownerId
                  ? 0
                  : isAdmin(uid)
                      ? 1
                      : uid == _me
                          ? 2
                          : 3;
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
                          // Only the owner and admins change the photo.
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
                  if (!direct && (description.isNotEmpty || canEdit)) ...[
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap:
                          canEdit ? () => _editDescription(description) : null,
                      child: description.isNotEmpty
                          ? Text(
                              description,
                              textAlign: TextAlign.center,
                              style: text.bodyLarge.copyWith(
                                fontSize: 14,
                                color: _muted(context),
                              ),
                            )
                          : Text(
                              l10n.addDescription,
                              textAlign: TextAlign.center,
                              style: text.bodyLarge.copyWith(
                                fontSize: 14,
                                color: colors.secondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  if (!direct) ...[
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                      decoration: ShapeDecoration(
                        color: _cardFill,
                        shape: _cardShape(),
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
                                        color: _muted(context),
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
                  // A direct chat: the other person's profile first, with
                  // whether they are online.
                  if (direct && peer != null) ...[
                    _SheetRow(
                      icon: AppIcons.user,
                      label: l10n.profile,
                      value: peerStatus,
                      onTap: () => _openPeer(memberIds, memberInfo),
                    ),
                    const SizedBox(height: 12),
                  ],
                  // Who can join: the owner switches it; owner and admins
                  // answer the requests of a private group.
                  if (!direct && manages) ...[
                    if (isOwner)
                      _SwitchRow(
                        icon: AppIcons.lock,
                        label: l10n.privateGroup,
                        value: private,
                        hint: private
                            ? l10n.privateGroupHint
                            : l10n.openGroupHint,
                        onChanged: _savingPrivate ? null : _setPrivate,
                      ),
                    if (isOwner && private) const SizedBox(height: 12),
                    if (private)
                      _SheetRow(
                        icon: AppIcons.group,
                        label: l10n.joinRequests,
                        value: requests > 0
                            ? l10n.joinRequestsWaiting(requests)
                            : l10n.noJoinRequests,
                        onTap: () => showJoinRequests(context, widget.chatCode),
                      ),
                    const SizedBox(height: 12),
                  ],
                  _SheetRow(
                    icon: muted ? AppIcons.bellOff : AppIcons.bell,
                    label: l10n.notifications,
                    value: muteStatus(context, mutedUntil),
                    onTap: () => pickChatMute(
                      context,
                      widget.chatCode,
                      mutedUntil: mutedUntil,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Hidden from the list: on asks for the secret word; off
                  // puts it back, also for a chat opened without its word
                  // (by the person's or the group's code).
                  _SwitchRow(
                    icon: AppIcons.lock,
                    label: l10n.hideChat,
                    value: hidden,
                    hint: hidden ? l10n.hiddenChatHint : null,
                    onChanged: (on) => on
                        ? hideChat(context, widget.chatCode)
                        : unhideChat(widget.chatCode),
                  ),
                  const SizedBox(height: 12),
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
                  _SheetRow(
                    icon: AppIcons.images,
                    label: l10n.photosAndVoice,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            ChatMediaScreen(chatCode: widget.chatCode),
                      ),
                    ),
                  ),
                  // A direct chat is two people: its photo leads to the
                  // other one's profile instead.
                  if (memberIds.isNotEmpty && !direct) ...[
                    const SizedBox(height: 12),
                    Builder(builder: (context) {
                      // A member tapped here or in the full list.
                      void open(String uid, String name) => _openMember(
                            uid: uid,
                            name: name,
                            info: memberInfo?[uid],
                            isOwnerOf: uid == ownerId,
                            isAdminOf: isAdmin(uid),
                            // The owner removes anyone; an admin, members
                            // who aren't admins.
                            canRemove: uid != ownerId &&
                                (isOwner || (manages && !isAdmin(uid))),
                            canSetAdmin: isOwner,
                          );
                      final members = [
                        for (final uid in memberIds)
                          (
                            uid: uid,
                            isMe: uid == _me,
                            isOwner: uid == ownerId,
                            isAdmin: isAdmin(uid),
                            info: memberInfo?[uid],
                          ),
                      ];
                      return _Members(
                        count: memberIds.length,
                        onTap: () async {
                          final picked = await showAppSheet<(String, String)>(
                            context: context,
                            wide: true,
                            isScrollControlled: true,
                            builder: (_) => _AllMembers(members: members),
                          );
                          if (picked != null && mounted) {
                            open(picked.$1, picked.$2);
                          }
                        },
                        children: [
                          for (final m in members)
                            _MemberChip(
                              uid: m.uid,
                              isMe: m.isMe,
                              isOwner: m.isOwner,
                              isAdmin: m.isAdmin,
                              info: m.info,
                              onTap:
                                  m.isMe ? null : (name) => open(m.uid, name),
                            ),
                        ],
                      );
                    }),
                  ],
                  if (manages &&
                      !direct &&
                      (_removed?.isNotEmpty ?? false)) ...[
                    const SizedBox(height: 24),
                    Text(
                      l10n.removedCaps(_removed!.length),
                      style: text.bodySmall.copyWith(
                        fontSize: 12,
                        letterSpacing: 0.6,
                        color: _muted(context),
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
                  DialogButton(
                    icon: isOwner ? AppIcons.trash : AppIcons.logout,
                    label: isOwner ? l10n.deleteChat : l10n.leaveChat,
                    kind: DialogButtonKind.destructive,
                    onPressed: () async {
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
                  ),
                  const SizedBox(height: 8),
                  DialogButton(
                    label: l10n.close,
                    onPressed: () => Navigator.of(context).pop(false),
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

/// The members in one glass card: a row of avatars with names under
/// them, scrolling sideways when they don't fit.
class _Members extends StatelessWidget {
  const _Members({
    required this.count,
    required this.children,
    required this.onTap,
  });

  final int count;
  final List<Widget> children;

  /// The card's empty space (or its title): everyone in a list.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _cardFill,
      shape: _cardShape(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 14, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.membersCaps(count),
                        style: context.textTheme.bodySmall.copyWith(
                          fontSize: 12,
                          letterSpacing: 0.6,
                          color: _muted(context),
                        ),
                      ),
                    ),
                    Icon(AppIcons.arrowRight, size: 16, color: _muted(context)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: children,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

typedef _Member = ({
  String uid,
  bool isMe,
  bool isOwner,
  bool isAdmin,
  Map<String, dynamic>? info,
});

/// Everyone in the chat, one under the other: avatar, name, role and
/// when they were last seen. Picking someone closes it with their id and
/// name, for their card.
class _AllMembers extends StatelessWidget {
  const _AllMembers({required this.members});

  final List<_Member> members;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.membersCaps(members.length),
            textAlign: TextAlign.center,
            style: text.bodySmall.copyWith(
              fontSize: 12,
              letterSpacing: 0.6,
              color: _muted(context),
            ),
          ),
          const SizedBox(height: 10),
          Flexible(
            child: DecoratedBox(
              decoration:
                  ShapeDecoration(color: _cardFill, shape: _cardShape()),
              child: ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 6),
                itemCount: members.length,
                itemBuilder: (context, i) {
                  final m = members[i];
                  final known = m.info ?? const {};
                  final given = ((known['name'] as String?) ?? '').trim();
                  final name = given.isNotEmpty
                      ? given
                      : (m.isMe ? l10n.you : l10n.member);
                  final online = known['online'] == true && !m.isMe;
                  final lastSeen = known['lastSeen'] as DateTime?;
                  final status = m.isMe
                      ? null
                      : online
                          ? l10n.online
                          : lastSeen == null
                              ? null
                              : ChatStatusController.lastSeenText(lastSeen);
                  final role = m.isOwner
                      ? AppIcons.owner
                      : m.isAdmin
                          ? AppIcons.admin
                          : null;
                  return InkWell(
                    onTap: m.isMe
                        ? null
                        : () => Navigator.of(context).pop((m.uid, name)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 46,
                            height: 44,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                ChatAvatar(
                                  title: name,
                                  photoUrl: known['photoUrl'] as String?,
                                  size: 44,
                                ),
                                if (online)
                                  const Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: _Badge(
                                      color: Color(0xFF22C55E),
                                      size: 13,
                                    ),
                                  ),
                                if (role != null)
                                  Positioned(
                                    right: -3,
                                    top: -3,
                                    child: _Badge(
                                      color: colors.secondary,
                                      size: 18,
                                      icon: role,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m.isMe ? l10n.nameYou(name) : name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.bodyLarge.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                if (status != null || role != null)
                                  Text(
                                    [
                                      if (m.isOwner)
                                        l10n.owner
                                      else if (m.isAdmin)
                                        l10n.admin,
                                      if (status != null) status,
                                    ].join(' · '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.bodySmall.copyWith(
                                      fontSize: 13,
                                      color: online
                                          ? colors.secondary
                                          : _muted(context),
                                      fontWeight:
                                          online ? FontWeight.w600 : null,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (!m.isMe)
                            Icon(
                              AppIcons.arrowRight,
                              size: 16,
                              color: _muted(context),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One member in [_Members]: avatar with a green dot when online and a
/// star (owner) or shield (admin), the first name under it.
class _MemberChip extends StatelessWidget {
  const _MemberChip({
    required this.uid,
    required this.isMe,
    required this.isOwner,
    this.isAdmin = false,
    this.info,
    this.onTap,
  });

  final String uid;
  final bool isMe;
  final bool isOwner;
  final bool isAdmin;

  /// Name, photo and online status, as the chat brings them.
  final Map<String, dynamic>? info;

  /// Called with the member's name; null for the user themself.
  final ValueChanged<String>? onTap;

  static const _size = 52.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final known = info ?? const {};
    final given = ((known['name'] as String?) ?? '').trim();
    final name = given.isNotEmpty ? given : (isMe ? l10n.you : l10n.member);
    final online = known['online'] == true && !isMe;
    final shown = isMe ? l10n.you : name.split(RegExp(r'\s+')).first;
    final role = isOwner
        ? AppIcons.owner
        : isAdmin
            ? AppIcons.admin
            : null;
    return Semantics(
      button: onTap != null,
      label: [
        isMe ? l10n.nameYou(name) : name,
        if (isOwner) l10n.owner else if (isAdmin) l10n.admin,
        if (online) l10n.online,
      ].join(', '),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap == null ? null : () => onTap!(name),
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 72,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                SizedBox(
                  width: _size + 6,
                  height: _size,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 3,
                        child: ChatAvatar(
                          title: name,
                          photoUrl: known['photoUrl'] as String?,
                          size: _size,
                        ),
                      ),
                      if (online)
                        Positioned(
                          right: 2,
                          bottom: 1,
                          child: _Badge(
                            color: const Color(0xFF22C55E),
                            size: 14,
                          ),
                        ),
                      if (role != null)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: _Badge(
                            color: colors.secondary,
                            size: 20,
                            icon: role,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  shown,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodySmall.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A round mark on an avatar, ringed white so it stands off the photo.
class _Badge extends StatelessWidget {
  const _Badge({required this.color, required this.size, this.icon});

  final Color color;
  final double size;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child:
          icon == null ? null : Icon(icon, size: size - 9, color: Colors.white),
    );
  }
}

/// A tapped member: who they are and when they were last seen, then
/// their profile and what the owner or an admin may do.
class _MemberSheet extends StatelessWidget {
  const _MemberSheet({
    required this.name,
    required this.info,
    required this.isOwner,
    required this.isAdmin,
    required this.canRemove,
    required this.canSetAdmin,
  });

  final String name;
  final Map<String, dynamic>? info;
  final bool isOwner;
  final bool isAdmin;
  final bool canRemove;
  final bool canSetAdmin;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    final known = info ?? const {};
    final online = known['online'] == true;
    final lastSeen = known['lastSeen'] as DateTime?;
    final status = [
      if (isOwner) l10n.owner else if (isAdmin) l10n.admin,
      if (online)
        l10n.online
      else if (lastSeen != null)
        ChatStatusController.lastSeenText(lastSeen),
    ].join(' · ');
    void pick(String value) => Navigator.of(context).pop(value);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: ChatAvatar(
              title: name,
              photoUrl: known['photoUrl'] as String?,
              size: 64,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.titleSmall.copyWith(color: colors.textPrimary),
          ),
          if (status.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              status,
              textAlign: TextAlign.center,
              style: text.bodySmall.copyWith(
                fontSize: 13,
                color: online ? colors.secondary : _muted(context),
                fontWeight: online ? FontWeight.w600 : null,
              ),
            ),
          ],
          const SizedBox(height: 18),
          DialogButton(
            icon: AppIcons.user,
            label: l10n.profile,
            kind: DialogButtonKind.soft,
            onPressed: () => pick('profile'),
          ),
          if (canSetAdmin) ...[
            const SizedBox(height: 8),
            DialogButton(
              icon: AppIcons.shieldCheck,
              label: isAdmin ? l10n.removeAdmin : l10n.makeAdmin,
              onPressed: () => pick(isAdmin ? 'notAdmin' : 'admin'),
            ),
          ],
          if (canRemove) ...[
            const SizedBox(height: 8),
            DialogButton(
              icon: AppIcons.userMinus,
              label: l10n.removeFromChat,
              kind: DialogButtonKind.destructiveSoft,
              onPressed: () => pick('remove'),
            ),
          ],
        ],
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
              style: text.bodyLarge.copyWith(color: _muted(context)),
            ),
          ),
          DialogButton(
            label: l10n.letBack,
            kind: DialogButtonKind.soft,
            compact: true,
            onPressed: () => onLetBack(name),
          ),
        ],
      ),
    );
  }
}

/// Asks for a new name or description. Owns its text controller, so the
/// field still has it while the dialog animates out.
class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.current,
    required this.maxLength,
    this.multiline = false,
  });

  final String title;
  final String current;
  final int maxLength;
  final bool multiline;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _controller = TextEditingController(text: widget.current);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      icon: widget.multiline ? AppIcons.description : AppIcons.edit,
      title: widget.title,
      content: DialogTextField(
        controller: _controller,
        maxLength: widget.maxLength,
        multiline: widget.multiline,
        onSubmitted: (v) => Navigator.of(context).pop(v),
      ),
      actions: [
        DialogButton(
          label: l10n.cancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        DialogButton(
          label: l10n.save,
          kind: DialogButtonKind.primary,
          onPressed: () => Navigator.of(context).pop(_controller.text),
        ),
      ],
    );
  }
}
