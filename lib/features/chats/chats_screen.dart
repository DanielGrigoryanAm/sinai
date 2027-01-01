import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:sinai/common/state_message.dart';
import 'package:sinai/api/safety_api.dart';
import 'package:sinai/api/auth_api.dart';
import 'package:sinai/api/chats_api.dart';
import 'package:sinai/api/media_url.dart';
import 'package:sinai/api/current_user.dart';
import 'package:flutter/material.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/features/chat/draft_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sinai/common/app_sheet.dart';
import 'package:sinai/common/chat_avatar.dart';
import 'package:sinai/common/confirm_dialog.dart';
import 'package:sinai/features/chats/models/chat_summary.dart';
import 'package:sinai/features/chat/widgets/chat_header.dart';
import 'package:sinai/features/chat/widgets/edge_tab.dart';
import 'package:sinai/features/chats/chat_prefs.dart';
import 'package:sinai/features/chats/folders.dart';
import 'package:sinai/features/chats/hidden_chats.dart';
import 'package:sinai/features/chats/widgets/chats_notch.dart';
import 'package:sinai/features/chats/widgets/folder_menu.dart';
import 'package:sinai/features/invite/invite_links.dart';
import 'package:sinai/features/invite/qr_scanner_screen.dart';
import 'package:sinai/features/chats/widgets/empty_chats.dart';
import 'package:sinai/features/chats/widgets/new_chat_menu.dart';
import 'package:sinai/features/start_chat/bloc/chat_bloc.dart';
import 'package:sinai/notifications/notification_service.dart';
import 'package:sinai/router/app_router.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/l10n/l10n.dart';

@RoutePage()
class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late final FocusNode _searchFocus = FocusNode()..addListener(_onSearchFocus);

  /// When this screen was last back on top; focus the search gets just
  /// after that comes from the navigator, not from a tap.
  DateTime? _backAt;
  DateTime? _lastBackPressedAt;
  String _query = '';

  /// The search field is in the notch in place of the title.
  bool _searching = false;

  final _folders = FolderStore.instance;

  /// The folder shown; null is the main list (chats in no folder).
  String? _folder;

  /// A chat to put in a new folder: the notch opens on the editor.
  String? _createWith;

  void _showFolder(String? id) {
    HapticFeedback.selectionClick();
    setState(() => _folder = id);
    _notch.currentState?.set(false);
  }

  /// The lists the title swipes through: the main one, then the folders.
  List<String?> get _pages =>
      [null, ..._folders.folders.value.map((f) => f.id)];

  /// A swipe on the title: the next (+1) or the one before (-1); at
  /// either end it stays.
  void _swipeFolder(int step) {
    final pages = _pages;
    final next = pages.indexOf(_folder) + step;
    if (next < 0 || next >= pages.length) {
      HapticFeedback.lightImpact();
      return;
    }
    _showFolder(pages[next]);
  }

  void _foldersChanged() {
    if (!mounted) return;
    setState(() {
      // Deleted (here or on another phone): back to the main list.
      if (_folders.byId(_folder) == null) _folder = null;
    });
  }

  /// Asks where [chat] goes and moves it there.
  Future<void> _moveChat(ChatSummary chat) async {
    HapticFeedback.mediumImpact();
    final to = await showFolderPicker(context, chat);
    if (to == null || !mounted) return;
    if (to == '+') {
      setState(() => _createWith = chat.code);
      _notch.currentState?.set(true);
      return;
    }
    final folder = to.isEmpty ? null : to;
    if (folder == _folders.folderOf(chat)) return;
    try {
      await _folders.move(chat.code, folder);
    } catch (_) {
      showToast(l10n.folderFailed, kind: ToastKind.error);
      _bloc.add(const GetChatsEvent());
    }
  }

  final _notch = GlobalKey<ChatsNotchState>();

  /// The + menu: 0 shut, 1 open.
  late final AnimationController _menu = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    reverseDuration: const Duration(milliseconds: 200),
  );

  bool get _menuOpen =>
      _menu.status == AnimationStatus.forward ||
      _menu.status == AnimationStatus.completed;

  void _toggleMenu() => _menuOpen ? _menu.reverse() : _menu.forward();

  /// Shuts the menu and opens [route].
  void _openFromMenu(PageRouteInfo route) {
    _menu.reverse();
    context.router.push(route);
  }

  /// The share sheet with the user's own invite link, as in Profile.
  void _shareMyCode() {
    _menu.reverse();
    final code = AuthApi.instance.current.value?.code ?? '';
    if (code.isEmpty) {
      // Not loaded yet: Profile shows the code once it is there.
      context.router.push(const ProfileRoute());
      return;
    }
    shareText(context, l10n.sharePersonText(InviteLinks.personUrl(code)));
  }

  /// The list's bloc; reloaded whenever this screen is on top again.
  final ChatBloc _bloc = ChatBloc()..add(const GetChatsEvent());
  StackRouter? _router;
  bool _onTop = true;

  @override
  void initState() {
    super.initState();
    SafetyApi.instance.blockedIds.addListener(_reloadChats);
    // Asked here rather than at launch, so the permission prompt appears
    // once the user is past onboarding and sees what it is for.
    NotificationService.instance.init();
    // For the profile button's photo.
    AuthApi.instance.me().ignore();
    _folders.start();
    _folders.folders.addListener(_foldersChanged);
    _folders.moved.addListener(_foldersChanged);
    // A fresh list shows the moves made here: they need no laying over.
    _chatsSeen = _bloc.stream.listen((state) {
      if (state is ChatsLoaded) _folders.seen(state.chats);
    });
  }

  StreamSubscription<ChatState>? _chatsSeen;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final router = context.router;
    if (router != _router) {
      _router?.removeListener(_onRoutesChanged);
      _router = router..addListener(_onRoutesChanged);
    }
  }

  /// Back on this screen from a chat, a new chat or a new message: the
  /// list may have a chat it doesn't show yet, so it reloads quietly.
  void _onRoutesChanged() {
    final onTop = _router?.current.name == ChatsRoute.name;
    if (onTop && !_onTop) _bloc.add(const GetChatsEvent());
    _onTop = onTop;
  }

  /// Whether this screen is the top one, as the navigator itself says (its
  /// route's isCurrent). The router's own notice isn't enough: coming back
  /// from the profile it may not come, and the search then dropped every
  /// tap's focus.
  bool _current = true;

  /// Follows the route becoming current or not; called from build, which
  /// runs again on each change (ModalRoute.of depends on it).
  void _followRoute(BuildContext context) {
    final current = ModalRoute.of(context)?.isCurrent ?? true;
    if (current == _current) return;
    _current = current;
    // The navigator gives focus back to this screen after the pop; the
    // search must not take it (and open the keyboard) by itself. Leaving,
    // it lets go too.
    if (current) _backAt = DateTime.now();
    WidgetsBinding.instance.addPostFrameCallback((_) => _dropSearchFocus());
  }

  void _dropSearchFocus() {
    if (mounted) _searchFocus.unfocus();
  }

  void _onSearchFocus() {
    if (!_searchFocus.hasFocus) return;
    final back = _backAt;
    final restored = !_current ||
        (back != null &&
            DateTime.now().difference(back) <
                const Duration(milliseconds: 700));
    if (restored) _searchFocus.unfocus();
  }

  /// A block hides someone's messages from the list's previews too.
  void _reloadChats() => _bloc.add(const GetChatsEvent());

  @override
  void dispose() {
    SafetyApi.instance.blockedIds.removeListener(_reloadChats);
    _folders.folders.removeListener(_foldersChanged);
    _folders.moved.removeListener(_foldersChanged);
    _chatsSeen?.cancel();
    _router?.removeListener(_onRoutesChanged);
    _searchFocus.dispose();
    _bloc.close();
    _menu.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _handleExitBack() {
    final now = DateTime.now();
    final shouldExit = _lastBackPressedAt != null &&
        now.difference(_lastBackPressedAt!) <= const Duration(seconds: 2);

    if (shouldExit) {
      SystemNavigator.pop();
      return;
    }

    _lastBackPressedAt = now;
    showToast(l10n.tapAgainToExit, duration: const Duration(seconds: 2));
  }

  /// The chats of the folder shown; a search looks through them all.
  /// Hidden chats show only for their secret word, first.
  List<ChatSummary> _filter(List<ChatSummary> chats) {
    final query = _query.trim().toLowerCase();
    final visible = chats.where((c) => !c.hidden);
    if (query.isEmpty) {
      return [
        for (final c in visible)
          if (_folders.folderOf(c) == _folder) c,
      ];
    }
    final key = searchKeyFor(_query);
    return [
      if (key != null)
        for (final c in chats)
          if (c.hiddenKey == key) c,
      for (final c in visible)
        if (c.title.toLowerCase().contains(query) ||
            c.code.toLowerCase().contains(query))
          c,
    ];
  }

  /// A long press on a chat: what can be done with it.
  Future<void> _chatMenu(ChatSummary chat) async {
    HapticFeedback.mediumImpact();
    final action = await showAppSheet<_ChatAction>(
      context: context,
      builder: (context) => _ChatMenu(chat: chat),
    );
    if (action == null || !mounted) return;
    void reload() => _bloc.add(const GetChatsEvent());
    switch (action) {
      case _ChatAction.pin:
        if (await setChatPinned(chat.code, !chat.pinned)) reload();
      case _ChatAction.mute:
        if (await toggleChatMute(chat.code, muted: chat.muted)) reload();
      case _ChatAction.move:
        await _moveChat(chat);
      case _ChatAction.hide:
        if (await hideChat(context, chat.code)) reload();
      case _ChatAction.unhide:
        if (await unhideChat(chat.code)) reload();
      case _ChatAction.remove:
        final confirmed = await confirmRemoveChat(
          context,
          chatTitle: chat.title,
          isOwner: chat.isOwner,
        );
        if (confirmed) _bloc.add(DeleteChatEvent(chat.code));
    }
  }

  /// The left tab: opens the search in the notch, or closes it and shows
  /// every chat again.
  void _toggleSearch() {
    if (_searching) {
      _searchController.clear();
      _searchFocus.unfocus();
      setState(() {
        _searching = false;
        _query = '';
      });
      return;
    }
    _notch.currentState?.set(false);
    // A tap, not the navigator, so the focus guard lets it through; the
    // field takes the focus itself when it shows (autofocus).
    _backAt = null;
    setState(() => _searching = true);
  }

  /// The search field shown in the notch while searching.
  Widget _searchField() => TextField(
        controller: _searchController,
        focusNode: _searchFocus,
        autofocus: true,
        textAlign: TextAlign.center,
        textInputAction: TextInputAction.search,
        // A secret word typed here must not come back as a suggestion.
        autocorrect: false,
        enableSuggestions: false,
        enableIMEPersonalizedLearning: false,
        cursorColor: context.colorTheme.secondary,
        style: context.textTheme.bodyLarge.copyWith(fontSize: 16),
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          hintText: l10n.searchChats,
          hintStyle: context.textTheme.bodyLarge.copyWith(
            fontSize: 16,
            color: context.colorTheme.textSecondary,
          ),
        ),
        onChanged: (value) => setState(() => _query = value),
      );

  @override
  Widget build(BuildContext context) {
    _followRoute(context);
    final colors = context.colorTheme;

    return BlocProvider.value(
      value: _bloc,
      child: BlocListener<ChatBloc, ChatState>(
        listener: (context, state) {
          if (state is ChatError) {
            showToast(state.message, kind: ToastKind.error);
          }
        },
        child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            if (_notch.currentState?.isOpen ?? false) {
              _notch.currentState?.set(false);
            } else if (_searching) {
              _toggleSearch();
            } else if (_folder != null) {
              _showFolder(null);
            } else if (_menuOpen) {
              _menu.reverse();
            } else {
              _handleExitBack();
            }
          },
          child: GestureDetector(
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: Scaffold(
              backgroundColor: colors.backgroundPrimary,
              body: Stack(
                children: [
                  // The list runs under the notch and the tabs.
                  BlocBuilder<ChatBloc, ChatState>(builder: _buildBody),
                  // Search on the left, the profile on the right, at the
                  // same level as a chat's back and search tabs.
                  Positioned(
                    left: 0,
                    top: MediaQuery.paddingOf(context).top +
                        ChatHeader.tabsBottom -
                        EdgeTab.tabHeight -
                        EdgeTab.fillet,
                    child: EdgeTab(
                      side: EdgeSide.left,
                      icon: _searching ? AppIcons.close : AppIcons.search,
                      tooltip: _searching ? l10n.close : l10n.search,
                      onTap: _toggleSearch,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    top: MediaQuery.paddingOf(context).top +
                        ChatHeader.tabsBottom -
                        EdgeTab.tabHeight,
                    child: ValueListenableBuilder(
                      valueListenable: AuthApi.instance.current,
                      builder: (context, me, _) {
                        final url = me?.photoUrl;
                        return EdgeTab(
                          side: EdgeSide.right,
                          icon: AppIcons.user,
                          tooltip: l10n.profile,
                          onTap: () =>
                              context.router.push(const ProfileRoute()),
                          child: url == null ? null : _ProfilePhoto(url: url),
                        );
                      },
                    ),
                  ),
                  Positioned.fill(
                    child: BlocBuilder<ChatBloc, ChatState>(
                      // Loading and errors keep the last list's chats.
                      buildWhen: (_, state) => state is ChatsLoaded,
                      builder: (context, state) => ChatsNotch(
                        key: _notch,
                        title: _folders.byId(_folder)?.name ?? l10n.messages,
                        sideRoom: EdgeTab.width + 6,
                        pages: _pages.length,
                        page: _pages.indexOf(_folder),
                        onSwipe: _swipeFolder,
                        menu: (wide) {
                          final createWith = _createWith;
                          // Taken once: the next opening shows the icons.
                          _createWith = null;
                          return FolderMenu(
                            selected: _folder,
                            onSelect: _showFolder,
                            chats: state is ChatsLoaded
                                ? [
                                    for (final c in state.chats)
                                      if (!c.hidden) c,
                                  ]
                                : const [],
                            onWide: wide,
                            onClose: () => _notch.currentState?.set(false),
                            createWith: createWith,
                          );
                        },
                        search: _searching ? _searchField() : null,
                      ),
                    ),
                  ),
                  // Dims the list while the + menu is open; a tap shuts it.
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _menu,
                      builder: (context, _) => IgnorePointer(
                        ignoring: _menu.value == 0,
                        child: GestureDetector(
                          onTap: _menu.reverse,
                          child: ColoredBox(
                            color: colors.backgroundPrimary.withValues(
                                alpha: 0.85 * _menu.value.clamp(0.0, 1.0)),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // The + tab out of a side edge, where the user has put it,
                  // over the dimming.
                  Positioned.fill(
                    child: NewChatMenu(
                      animation: _menu,
                      onToggle: _toggleMenu,
                      onLift: _menu.reverse,
                      top: MediaQuery.paddingOf(context).top +
                          ChatHeader.tabsBottom +
                          EdgeTab.fillet,
                      screenBottom: MediaQuery.sizeOf(context).height -
                          MediaQuery.viewPaddingOf(context).bottom,
                      actions: [
                        // Any code: a group's or a person's.
                        NewChatAction(
                          label: l10n.enterChatCode,
                          icon: AppIcons.search,
                          onTap: () => _openFromMenu(const StartChatRoute()),
                        ),
                        NewChatAction(
                          label: l10n.newGroup,
                          icon: AppIcons.chat,
                          onTap: () => _openFromMenu(const CreateChatRoute()),
                        ),
                        NewChatAction(
                          label: l10n.scanQr,
                          icon: Icons.qr_code_scanner_rounded,
                          onTap: () {
                            _menu.reverse();
                            QrScannerScreen.open(context);
                          },
                        ),
                        NewChatAction(
                          label: l10n.shareMyCode,
                          icon: AppIcons.share,
                          onTap: _shareMyCode,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ChatState state) {
    if (state is ChatLoading || state is ChatInitial) {
      return Center(
        child: CircularProgressIndicator(color: context.colorTheme.secondary),
      );
    }

    if (state is! ChatsLoaded) return const SizedBox.shrink();

    void refresh() => context.read<ChatBloc>().add(const GetChatsEvent());

    if (state.chats.every((c) => c.hidden) && _query.trim().isEmpty) {
      return EmptyChats(
        onJoin: () => context.router.push(const StartChatRoute()),
        onShare: _shareMyCode,
      );
    }

    final chats = _filter(state.chats);
    if (chats.isEmpty && _query.trim().isEmpty) {
      return StateMessage(
        icon: _folders.byId(_folder)?.iconData ?? AppIcons.chat,
        padding: const EdgeInsets.fromLTRB(32, 0, 32, 80),
        title: _folder == null ? l10n.allInFolders : l10n.folderEmpty,
        subtitle: _folder == null ? null : l10n.folderEmptyHint,
      );
    }
    if (chats.isEmpty) {
      return StateMessage(
        icon: AppIcons.search,
        padding: const EdgeInsets.fromLTRB(32, 0, 32, 80),
        title: l10n.noChatsFound,
        subtitle: l10n.tryDifferentName,
      );
    }

    // Below the folded notch and the tabs.
    final top = ChatsNotch.extentOf(context) + 6;
    return RefreshIndicator(
      color: context.colorTheme.secondary,
      edgeOffset: top,
      onRefresh: () async => refresh(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        // Leaves room for the floating button under the last row.
        padding: EdgeInsets.only(
          top: top,
          bottom: 110 + MediaQuery.paddingOf(context).bottom,
        ),
        itemCount: chats.length,
        itemBuilder: (context, index) {
          final chat = chats[index];
          return _ChatRow(
            key: ValueKey(chat.code),
            chat: chat,
            onLongPress: () => _chatMenu(chat),
            onTap: () => context.router.push(
              ChatRoute(chatCode: chat.code, chatName: chat.name),
            ),
          );
        },
      ),
    );
  }
}

enum _ChatAction { pin, mute, move, hide, unhide, remove }

/// The long press menu of a chat in the list: its name, then pin, mute,
/// folder, hide and delete (or leave).
class _ChatMenu extends StatelessWidget {
  const _ChatMenu({required this.chat});

  final ChatSummary chat;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    const red = Color(0xFFDC2626);
    Widget row(IconData icon, String label, _ChatAction action,
            {Color? color}) =>
        SheetAction(
          icon: icon,
          label: label,
          color: color,
          // Only delete / leave reads in its colour; the rest stay plain.
          labelColor: color == red ? red : null,
          round: true,
          onTap: () => Navigator.of(context).pop(action),
        );
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
            child: Text(
              chat.title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.titleLarge.copyWith(fontSize: 17),
            ),
          ),
          row(
            chat.pinned ? AppIcons.unpin : AppIcons.pin,
            chat.pinned ? l10n.unpinChat : l10n.pinChat,
            _ChatAction.pin,
          ),
          row(
            chat.muted ? AppIcons.bell : AppIcons.bellOff,
            chat.muted ? l10n.unmute : l10n.muteChat,
            _ChatAction.mute,
            color: const Color(0xFF64748B),
          ),
          if (!chat.hidden)
            row(
              Icons.drive_file_move_rounded,
              l10n.moveToFolder,
              _ChatAction.move,
            ),
          chat.hidden
              ? row(AppIcons.lock, l10n.unhideChat, _ChatAction.unhide,
                  color: colors.textPrimary)
              : row(AppIcons.lock, l10n.hideChat, _ChatAction.hide,
                  color: colors.textPrimary),
          row(
            chat.isOwner ? AppIcons.trash : AppIcons.logout,
            chat.isOwner ? l10n.deleteChat : l10n.leaveChat,
            _ChatAction.remove,
            color: red,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _ChatRow extends StatelessWidget {
  const _ChatRow({
    super.key,
    required this.chat,
    required this.onTap,
    required this.onLongPress,
  });

  final ChatSummary chat;
  final VoidCallback onTap;

  /// Opens the chat's menu.
  final VoidCallback onLongPress;

  String _preview() {
    final message = chat.lastMessage;
    if (message == null) return l10n.noMessagesYet;

    final isMine = chat.lastSenderId == currentUserId();
    final sender = isMine ? l10n.you : chat.lastSenderName;
    final text = ChatsApi.preview(message, chat.lastKind).replaceAll('\n', ' ');
    return sender == null || sender.isEmpty ? text : '$sender: $text';
  }

  String _time(BuildContext context) {
    final time = chat.lastActivityAt;
    if (time == null) return '';

    final localizations = MaterialLocalizations.of(context);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(time.year, time.month, time.day);
    final daysAgo = today.difference(day).inDays;

    if (daysAgo <= 0) {
      return localizations.formatTimeOfDay(
        TimeOfDay.fromDateTime(time),
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      );
    }
    if (daysAgo == 1) return l10n.yesterday;
    if (time.year == now.year) return localizations.formatShortMonthDay(time);
    return localizations.formatCompactDate(time);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;

    return Material(
      color: colors.backgroundPrimary,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              ChatAvatar(
                title: chat.title,
                photoUrl: chat.photoUrl,
                glass: true,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(
                          child: Text(
                            chat.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleSmall.copyWith(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (chat.hidden) ...[
                          const SizedBox(width: 4),
                          Icon(
                            AppIcons.lock,
                            size: 14,
                            color: colors.textSecondary,
                            semanticLabel: l10n.hiddenChat,
                          ),
                        ],
                        if (chat.muted) ...[
                          const SizedBox(width: 4),
                          Icon(
                            AppIcons.bellOff,
                            size: 15,
                            color: colors.textSecondary,
                            semanticLabel: l10n.mutedChat,
                          ),
                        ],
                        const SizedBox(width: 12),
                        Text(
                          _time(context),
                          style: text.bodySmall.copyWith(
                            fontSize: 13,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: chat.typingName != null
                              ? Text(
                                  l10n.typingName(chat.typingName!),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.bodyLarge.copyWith(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: colors.secondary,
                                  ),
                                )
                              : ValueListenableBuilder<Map<String, String>>(
                                  valueListenable: DraftStore.instance.drafts,
                                  builder: (context, drafts, preview) {
                                    final draft = drafts[chat.code]?.trim();
                                    if (draft == null || draft.isEmpty) {
                                      return preview!;
                                    }
                                    return Text.rich(
                                      TextSpan(children: [
                                        TextSpan(
                                          text: l10n.draftLabel,
                                          style: const TextStyle(
                                            color: Color(0xFFDC2626),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        TextSpan(
                                          text: draft.replaceAll('\n', ' '),
                                        ),
                                      ]),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: text.bodyLarge.copyWith(
                                        fontSize: 15,
                                        color: colors.textSecondary,
                                      ),
                                    );
                                  },
                                  child: Text(
                                    _preview(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.bodyLarge.copyWith(
                                      fontSize: 15,
                                      fontWeight: chat.hasUnread
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                      color: chat.hasUnread
                                          ? colors.textPrimary
                                          : colors.textSecondary,
                                    ),
                                  )),
                        ),
                        if (chat.requests > 0) ...[
                          const SizedBox(width: 12),
                          _RequestsBadge(count: chat.requests),
                        ],
                        if (chat.hasUnread) ...[
                          SizedBox(width: chat.requests > 0 ? 6 : 12),
                          _UnreadBadge(
                            count: chat.unreadCount,
                            muted: chat.muted,
                          ),
                        ] else if (chat.pinned) ...[
                          const SizedBox(width: 12),
                          Transform.rotate(
                            angle: 0.6,
                            child: Icon(
                              AppIcons.pin,
                              size: 17,
                              color: colors.textSecondary,
                              semanticLabel: l10n.pinnedChat,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// People asking to join the group: a person-plus and their number, in an
/// outlined pill, so it reads apart from the unread count.
class _RequestsBadge extends StatelessWidget {
  const _RequestsBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    return Semantics(
      label: l10n.joinRequestsWaiting(count),
      child: Container(
        height: 22,
        padding: const EdgeInsets.only(left: 6, right: 8),
        decoration: BoxDecoration(
          border: Border.all(color: colors.secondary, width: 1.5),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.personAdd, size: 14, color: colors.secondary),
            const SizedBox(width: 3),
            Text(
              count > 99 ? '99+' : '$count',
              style: TextStyle(
                color: colors.secondary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Number of unread messages in a gold pill; a dot while still counting.
class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count, this.muted = false});

  final int? count;

  /// Grey for a muted chat, as it doesn't call for attention.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final count = this.count;
    final fill = muted ? const Color(0xFF94A3B8) : colors.secondary;

    if (count == null || count == 0) {
      return Semantics(
        label: l10n.unreadMessages,
        child: Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: fill,
            shape: BoxShape.circle,
          ),
        ),
      );
    }

    return Semantics(
      label: l10n.unreadCount(count),
      child: Container(
        constraints: const BoxConstraints(minWidth: 22),
        height: 22,
        padding: const EdgeInsets.symmetric(horizontal: 7),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Text(
          count > 99 ? '99+' : '$count',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// The user's photo in the profile tab; the person icon while it loads or
/// if it fails.
class _ProfilePhoto extends StatelessWidget {
  const _ProfilePhoto({required this.url});

  final String url;

  /// Fits the tab with a margin, like its icons.
  static const _size = 30.0;

  @override
  Widget build(BuildContext context) {
    final media = mediaUrl(url);
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: media.url,
        cacheKey: media.cacheKey,
        width: _size,
        height: _size,
        fit: BoxFit.cover,
        memCacheWidth: (_size * MediaQuery.devicePixelRatioOf(context)).round(),
        placeholder: (_, __) => const Center(child: ProfileIcon(size: 18)),
        errorWidget: (_, __, ___) => const Center(child: ProfileIcon(size: 18)),
      ),
    );
  }
}
