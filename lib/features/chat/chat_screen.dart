import 'dart:async';
import 'package:sinai/theme/reaction_style_store.dart';
import 'package:sinai/common/state_message.dart';
import 'package:sinai/features/call/call_service.dart';
import 'package:sinai/common/app_dialog.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/tip_bubble.dart';
import 'package:sinai/common/custom_button.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/common/tips.dart';

import 'package:auto_route/auto_route.dart';
import 'package:sinai/api/chat_watch.dart';
import 'package:sinai/api/chats_api.dart';
import 'package:sinai/api/current_user.dart';
import 'package:flutter/foundation.dart' show mapEquals, setEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sinai/theme/chat_colors_store.dart';
import 'package:sinai/api/auth_api.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sinai/common/toast.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sinai/common/progressive_blur.dart';
import 'package:sinai/features/chat/chat_status.dart';
import 'package:sinai/features/chat/widgets/typed_bubble.dart';
import 'package:sinai/features/chat/draft_store.dart';
import 'package:sinai/features/chat/forward.dart';
import 'package:sinai/features/chat/models/chat_message_model.dart';
import 'package:sinai/features/chat/typing_reporter.dart';
import 'package:sinai/features/chat/quick_reactions_store.dart';
import 'package:sinai/features/chat/widgets/composer_controller.dart';
import 'package:sinai/features/chat/widgets/chat_header.dart';
import 'package:sinai/features/chat/widgets/poll.dart';
import 'package:sinai/features/chat/widgets/todo_list.dart';
import 'package:sinai/features/chat/widgets/chat_info_sheet.dart';
import 'package:sinai/features/chat/widgets/join_request.dart';
import 'package:sinai/features/profile/person_profile_screen.dart';
import 'package:sinai/features/chat/widgets/message_bubble.dart';
import 'package:sinai/features/chat/widgets/message_field.dart';
import 'package:sinai/features/chat/widgets/message_menu.dart';
import 'package:sinai/features/chat/widgets/message_search_screen.dart';
import 'package:sinai/features/chat/widgets/seen_by.dart';
import 'package:sinai/features/chat/widgets/voice_player.dart';
import 'package:sinai/features/start_chat/bloc/chat_bloc.dart';
import 'package:sinai/notifications/message_notifications.dart';
import 'package:sinai/router/app_router.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/theme/chat_wallpaper.dart';
import 'package:sinai/features/chat/widgets/watch_together.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/api/safety_api.dart';
import 'package:sinai/features/safety/safety_actions.dart';

@RoutePage()
class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.chatCode,
    this.chatName,
    this.guest = false,
    this.members,
    this.private = false,
    this.photoUrl,
  });

  final String chatCode;
  final String? chatName;

  /// A group the user holds the code of but hasn't joined: its messages
  /// show, and a Join button stands where the field is.
  final bool guest;

  /// How many are in the group, shown under its name while a guest.
  final int? members;

  /// A private group, for a guest: no messages, its photo and name
  /// instead, and "Request to join" where the field is.
  final bool private;

  /// The group's photo, shown to a guest of a private group.
  final String? photoUrl;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late bool _guest = widget.guest;

  @override
  Widget build(BuildContext context) {
    // Joining builds the chat again in place, as a member: the field
    // takes the button's place and nothing navigates.
    return BlocProvider(
      key: ValueKey(_guest),
      create: (context) {
        final bloc = ChatBloc();
        // A private group's messages are not a guest's to read.
        if (!(_guest && widget.private)) {
          bloc.add(MessagesSubscribeEvent(widget.chatCode, guest: _guest));
        }
        return bloc;
      },
      // The chat's own colors (Chat colors) over the app's.
      child: ChatColorsScope(
        chatCode: widget.chatCode,
        child: ChatScreenView(
          key: ValueKey(_guest),
          chatCode: widget.chatCode,
          chatName: widget.chatName,
          guest: _guest,
          members: widget.members,
          private: widget.private,
          photoUrl: widget.photoUrl,
          onJoined: () => setState(() => _guest = false),
        ),
      ),
    );
  }
}

class ChatScreenView extends StatefulWidget {
  const ChatScreenView({
    super.key,
    required this.chatCode,
    this.chatName,
    this.guest = false,
    this.members,
    this.private = false,
    this.photoUrl,
    this.onJoined,
  });

  final String chatCode;
  final String? chatName;

  /// Not joined yet: read only, with a Join button for the field.
  final bool guest;
  final int? members;

  /// With [guest]: a private group, shown as its cover with "Request to
  /// join" instead of its messages.
  final bool private;
  final String? photoUrl;

  bool get _privateGuest => guest && private;

  /// The user joined from the Join button.
  final VoidCallback? onJoined;

  @override
  State<ChatScreenView> createState() => _ChatScreenViewState();
}

class _ChatScreenViewState extends State<ChatScreenView> {
  final TextEditingController chatController = TextEditingController();
  final ScrollController _messagesScrollController = ScrollController();
  final ComposerController _composer = ComposerController();
  final FocusNode _fieldFocus = FocusNode();
  late final ChatStatusController _status =
      ChatStatusController(widget.chatCode);
  late final TypingReporter _typing = TypingReporter(
    chatCode: widget.chatCode,
    controller: chatController,
    // Live typing: the text goes out in a direct chat unless the user
    // turned it off; the server shows it only if the other has it on too.
    showsText: () =>
        _chat?['direct'] == true &&
        (AuthApi.instance.current.value?.liveTyping ?? true),
    onTextShown: _hintLiveTyping,
  );

  /// The first time ever the user's text goes out live: a toast that the
  /// other person may see it, and where to turn it off.
  static Future<void> _hintLiveTyping() async {
    const key = 'liveTypingHintShown';
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(key) ?? false) return;
    await prefs.setBool(key, true);
    showToast(l10n.liveTypingNotice, duration: const Duration(seconds: 6));
  }

  /// Height of the input overlay at the bottom, measured after layout.
  double _inputHeight = 90;

  final Map<String, GlobalKey> _messageKeys = {};

  /// Message briefly highlighted after jumping to it from a reply.
  String? _highlightedId;
  Timer? _highlightTimer;

  GlobalKey _keyFor(String messageId) =>
      _messageKeys.putIfAbsent(messageId, GlobalKey.new);

  void _showSnack(String text) {
    showToast(text);
  }

  /// Scrolls to [messageId], loading older pages if it is not loaded yet,
  /// and highlights it for a moment.
  Future<void> _scrollToMessage(String messageId) async {
    final bloc = context.read<ChatBloc>();

    // 1. Make sure the message is among the loaded ones.
    var state = bloc.state;
    while (state is MessagesLoaded &&
        !state.messages.any((m) => m.id == messageId)) {
      if (!state.hasMore) {
        _showSnack(l10n.originalDeleted);
        return;
      }
      final loadedCount = state.messages.length;
      bloc.add(const LoadMoreMessagesEvent());
      try {
        state = await bloc.stream
            .firstWhere(
              (s) =>
                  s is MessagesLoaded &&
                  !s.isLoadingMore &&
                  s.messages.length > loadedCount,
            )
            .timeout(const Duration(seconds: 10));
      } catch (_) {
        if (mounted) _showSnack(l10n.couldNotLoadOriginal);
        return;
      }
      if (!mounted) return;
    }
    if (state is! MessagesLoaded) return;
    final messages = state.messages;
    final targetIndex = messages.indexWhere((m) => m.id == messageId);

    // 2. The list builds only what is near the screen, so step towards the
    // message until it has been built, then bring it into view.
    for (var attempt = 0; attempt < 60; attempt++) {
      if (!mounted || !_messagesScrollController.hasClients) return;

      final target = _messageKeys[messageId]?.currentContext;
      if (target != null && target.mounted) {
        await Scrollable.ensureVisible(
          target,
          alignment: 0.5,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
        _highlight(messageId);
        return;
      }

      // Any message currently built tells which way to go. The list is
      // reversed: older messages lie at larger scroll offsets.
      int? builtIndex;
      for (var i = 0; i < messages.length; i++) {
        if (_messageKeys[messages[i].id]?.currentContext != null) {
          builtIndex = i;
          break;
        }
      }
      final goOlder = builtIndex == null || targetIndex < builtIndex;

      final position = _messagesScrollController.position;
      final step = position.viewportDimension * 0.9;
      final next = (position.pixels + (goOlder ? step : -step))
          .clamp(position.minScrollExtent, position.maxScrollExtent);
      if (next == position.pixels) break;
      _messagesScrollController.jumpTo(next);
      await WidgetsBinding.instance.endOfFrame;
    }

    if (mounted) _showSnack(l10n.couldNotFindOriginal);
  }

  Future<void> _openSearch() async {
    closeMessageMenu();
    final messageId = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => MessageSearchScreen(chatCode: widget.chatCode),
      ),
    );
    if (messageId != null && mounted) await _scrollToMessage(messageId);
  }

  /// Pins [message] in the chat, or unpins it if it is.
  Future<void> _togglePin(ChatMessage message) async {
    final unpin = _pinnedIds.contains(message.id);
    try {
      if (unpin) {
        await ChatsApi.instance.unpin(widget.chatCode, message.id);
      } else {
        await ChatsApi.instance.pin(widget.chatCode, message.id);
      }
    } catch (e) {
      debugPrint('Pinning failed: $e');
      if (mounted) showToast(l10n.pinFailed, kind: ToastKind.error);
    }
  }

  void _highlight(String messageId) {
    _highlightTimer?.cancel();
    setState(() => _highlightedId = messageId);
    _highlightTimer = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _highlightedId = null);
    });
  }

  void _reply(ChatMessage message) {
    _composer.reply(message);
    _fieldFocus.requestFocus();
  }

  void _edit(ChatMessage message) {
    _composer.edit(message);
    chatController.value = TextEditingValue(
      text: message.text,
      selection: TextSelection.collapsed(offset: message.text.length),
    );
    _fieldFocus.requestFocus();
  }

  /// Someone else's sent message: it can be reported and its sender
  /// blocked.
  bool _canReport(ChatMessage message, bool isMe) =>
      !isMe && message.createdAt != null && message.senderId.isNotEmpty;

  /// Who was blocked when last looked; see [_onBlockedChanged].
  Set<String> _blocked = const {};

  /// Someone blocked (here or on their profile) leaves this chat at once;
  /// someone unblocked brings their messages back.
  void _onBlockedChanged() {
    final now = SafetyApi.instance.blockedIds.value;
    final bloc = context.read<ChatBloc>();
    for (final id in now.difference(_blocked)) {
      bloc.add(HideSenderEvent(id));
    }
    if (_blocked.difference(now).isNotEmpty) {
      bloc.add(MessagesSubscribeEvent(widget.chatCode));
    }
    _blocked = now;
  }

  /// Can delete [messages] for everyone: the user's own, or any when they
  /// run the chat (owner, or an admin of a group).
  bool _canDeleteForAll(Iterable<ChatMessage> messages) {
    final me = currentUserId();
    return managesChat(_chat, me) || messages.every((m) => m.senderId == me);
  }

  /// Asks whether to delete [messages] for the user or for everyone, then
  /// does.
  Future<void> _delete(List<ChatMessage> messages) async {
    if (messages.isEmpty) return;
    final bloc = context.read<ChatBloc>();
    final forAll = _canDeleteForAll(messages);
    final choice = await showAppDialog<_DeleteChoice>(
      context: context,
      builder: (context) => _DeleteDialog(
        count: messages.length,
        canDeleteForAll: forAll,
      ),
    );
    if (choice == null || !mounted) return;

    for (final message in messages) {
      // Don't leave a reply or edit pointing at a message that is gone.
      if (_composer.replyTo?.id == message.id) _composer.clear();
      if (_composer.editing?.id == message.id) {
        _composer.clear();
        chatController.clear();
      }
      bloc.add(DeleteMessageEvent(
        chatCode: widget.chatCode,
        messageId: message.id,
        forMe: choice == _DeleteChoice.me,
      ));
    }
    _clearSelection();
  }

  /// Messages picked to copy, forward or delete together; picking mode
  /// while not empty.
  Set<String> _selected = const {};

  /// Under the name while a guest: how many are in the group.
  late final ValueNotifier<ChatStatus?> _guestStatus = ValueNotifier(
    widget.members == null
        ? null
        : ChatStatus(l10n.membersCount(widget.members!)),
  );

  /// A guest sees the messages but can't react, reply or open menus on
  /// them; scrolling still works.
  Widget _readOnlyForGuest(Widget child) =>
      widget.guest ? AbsorbPointer(child: child) : child;

  /// The message gesture hint shown while this chat is open: one per
  /// opening, the next one the next time, and none while the notch's own
  /// hint still waits, so only one hint shows at a time.
  Tip? _gestureTip;

  Future<void> _pickGestureTip() async {
    if (widget.guest) return;
    await Tips.load();
    if (!mounted || Tips.due(Tip.notch)) return;
    final next = Tip.gestures.where(Tips.due).firstOrNull;
    if (next != null) setState(() => _gestureTip = next);
  }

  /// The hint card above the message field, once there are messages to
  /// try it on.
  Widget _gestureTipCard() {
    final tip = _gestureTip;
    if (tip == null) return const SizedBox.shrink();
    return BlocBuilder<ChatBloc, ChatState>(
      buildWhen: (previous, current) =>
          (previous is MessagesLoaded && previous.messages.isNotEmpty) !=
          (current is MessagesLoaded && current.messages.isNotEmpty),
      builder: (context, state) => ValueListenableBuilder(
        valueListenable: Tips.done,
        builder: (context, done, child) {
          if (state is! MessagesLoaded ||
              state.messages.isEmpty ||
              !Tips.due(tip)) {
            return const SizedBox.shrink();
          }
          final (icon, text) = switch (tip) {
            Tip.reply => (AppIcons.reply, l10n.tipSwipeReply),
            Tip.like => (AppIcons.heart, l10n.tipDoubleTapLike),
            _ => (AppIcons.more, l10n.tipHoldMenu),
          };
          return Padding(
            padding: const EdgeInsets.fromLTRB(15, 8, 15, 0),
            child: TipCard(
              icon: icon,
              text: text,
              index: Tip.gestures.indexOf(tip) + 1,
              count: Tip.gestures.length,
              onClose: () => Tips.finish(tip),
            ),
          );
        },
      ),
    );
  }

  /// The message at [index] is the last of its sender's run: the next one
  /// is someone else's or on another day.
  bool _endsRun(List<ChatMessage> messages, int index) {
    if (index + 1 >= messages.length) return true;
    final m = messages[index];
    final next = messages[index + 1];
    return next.senderId != m.senderId ||
        !DateUtils.isSameDay(
            next.createdAt ?? DateTime.now(), m.createdAt ?? DateTime.now());
  }

  /// A group member's photo, from the live chat; null if they have none
  /// or left.
  String? _memberPhoto(String? uid) {
    final members = _chat?['members'] as Map?;
    final m = uid == null ? null : members?[uid];
    return m is Map ? m['photoUrl'] as String? : null;
  }

  /// Who of a group's members read up to which message (see
  /// [readersByMessage]); null in a direct chat, whose checks say it, and
  /// for a guest. People who left or whom the user blocked are not shown.
  Map<String, List<String>>? _readers(MessagesLoaded state) {
    final members = _chat?['members'] as Map?;
    if (widget.guest || members == null || _chat?['direct'] != false) {
      return null;
    }
    return readersByMessage(state.messages, {
      for (final e in state.readAt.entries)
        if (members.containsKey(e.key) && !_blocked.contains(e.key))
          e.key: e.value,
    });
  }

  bool get _selecting => _selected.isNotEmpty;

  void _toggleSelected(ChatMessage message) {
    HapticFeedback.selectionClick();
    final next = {..._selected};
    if (!next.remove(message.id)) next.add(message.id);
    setState(() => _selected = next);
  }

  void _clearSelection() {
    if (_selected.isEmpty || !mounted) return;
    setState(() => _selected = const {});
  }

  /// The picked messages, oldest first.
  List<ChatMessage> _selectedMessages() {
    final state = context.read<ChatBloc>().state;
    if (state is! MessagesLoaded) return const [];
    return [
      for (final m in state.messages)
        if (_selected.contains(m.id)) m,
    ];
  }

  Future<void> _copySelected() async {
    final text = [
      for (final m in _selectedMessages())
        if (m.text.trim().isNotEmpty) m.text.trim(),
    ].join('\n\n');
    if (text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    showToast(l10n.copied, kind: ToastKind.success);
    _clearSelection();
  }

  Future<void> _forwardSelected() async {
    final messages = [
      for (final m in _selectedMessages())
        if (!m.isCall && !m.isBlot) m,
    ];
    if (messages.isEmpty) return;
    _clearSelection();
    await forwardMessages(context, messages, fromChat: widget.chatCode);
  }

  /// The voice message after [url] in this chat, to play next.
  String? _nextVoice(String url) {
    final state = context.read<ChatBloc>().state;
    if (state is! MessagesLoaded) return null;
    final messages = state.messages;
    final i = messages.indexWhere((m) => m.audioUrl == url);
    if (i < 0) return null;
    for (final m in messages.skip(i + 1)) {
      if (m.isVoice && m.audioUrl != null) return m.audioUrl;
    }
    return null;
  }

  void _handleExitToChats() {
    context.router.replaceAll([const ChatsRoute()]);
  }

  Future<void> _openChatInfo() async {
    final leave = await showChatInfoSheet(
      context,
      widget.chatCode,
      onSearch: _openSearch,
    );
    if (!leave || !mounted) return;
    context.read<ChatBloc>().add(DeleteChatEvent(widget.chatCode));
  }

  /// A tap on the header: the chat's sheet (a direct chat's has a
  /// Profile row leading to the other person).
  void _openHeader() => _openChatInfo();

  /// Live chat name, so a rename shows up without reopening the chat.
  String? _liveName;
  String? _photoUrl;

  /// The chat's pinned messages, so their menu offers to unpin them.
  Set<String> _pinnedIds = const {};

  /// The chat as [watchChat] last showed it: who runs it, its members.
  Map<String, dynamic>? _chat;

  /// A group's members, id → name, for "@" mentions; empty in a direct
  /// chat.
  Map<String, String> _memberNames = const {};
  StreamSubscription<Map<String, dynamic>?>? _nameSub;

  @override
  void initState() {
    super.initState();
    _pickGestureTip();
    _blocked = SafetyApi.instance.blockedIds.value;
    SafetyApi.instance.blockedIds.addListener(_onBlockedChanged);
    ReactionStyleStore.instance.addListener(_onReactionStyle);
    final chat = watchChat(widget.chatCode);
    _nameSub = chat.listen((data) {
      _chat = data;
      final members = data?['members'] as Map<String, Map<String, dynamic>>?;
      final memberNames = data?['direct'] == true || members == null
          ? const <String, String>{}
          : {
              for (final e in members.entries)
                if (((e.value['name'] as String?) ?? '').trim().isNotEmpty)
                  e.key: (e.value['name'] as String).trim(),
            };
      if (mounted && !mapEquals(memberNames, _memberNames)) {
        setState(() => _memberNames = memberNames);
      }
      final name = (data?['name'] as String?)?.trim();
      final photoUrl = data?['photoUrl'] as String?;
      final pinnedIds = {
        for (final p in (data?['pinned'] as List? ?? const []))
          if (p is Map && p['id'] is String) p['id'] as String,
      };
      if (!mounted) return;
      if (!setEquals(pinnedIds, _pinnedIds)) {
        setState(() => _pinnedIds = pinnedIds);
      }
      if ((name != null && name.isNotEmpty && name != _liveName) ||
          photoUrl != _photoUrl) {
        setState(() {
          if (name != null && name.isNotEmpty) _liveName = name;
          _photoUrl = photoUrl;
        });
      }
    }, onError: (_) {});
    _messagesScrollController.addListener(_loadMoreWhenNearTop);
    _messagesScrollController.addListener(_trackScrolledAway);
    chatController.text = DraftStore.instance.get(widget.chatCode);
    chatController.addListener(_saveDraft);
    QuickReactionsStore.instance.start();
    // Created now so typing is reported from the first keystroke.
    _typing;
    VoicePlayer.instance.nextAfter = _nextVoice;
    // What the notification showed is being read now.
    MessageNotifications.clearChat(widget.chatCode);
  }

  /// The list is reversed, so the end of the scroll extent is the oldest
  /// loaded message.
  void _loadMoreWhenNearTop() {
    final position = _messagesScrollController.position;
    if (position.pixels < position.maxScrollExtent - 300) return;
    context.read<ChatBloc>().add(const LoadMoreMessagesEvent());
  }

  void _saveDraft() {
    // Text being edited is the old message, not a draft.
    if (_composer.editing != null) return;
    DraftStore.instance.set(widget.chatCode, chatController.text);
  }

  /// Scrolled up far enough to show the "to the latest" button. Kept
  /// apart from the screen's state: a setState here rebuilt every bubble.
  final _scrolledAway = ValueNotifier(false);

  /// Messages from others that arrived while scrolled away.
  final _newWhileAway = ValueNotifier(0);
  String? _lastMessageId;

  void _trackScrolledAway() {
    final away = _messagesScrollController.offset > 400;
    if (away == _scrolledAway.value) return;
    _scrolledAway.value = away;
    if (!away) _newWhileAway.value = 0;
  }

  void _onMessagesChanged(MessagesLoaded state) {
    if (state.messages.isEmpty) return;
    final last = state.messages.last;
    final previous = _lastMessageId;
    _lastMessageId = last.id;
    if (previous == null || previous == last.id || !_scrolledAway.value) {
      return;
    }
    if (last.senderId == currentUserId()) return;
    _newWhileAway.value++;
  }

  /// Whether the messages list must be built again for [current]. A
  /// failure (shown as a toast, the chat comes right back) left the list
  /// for a frame and rebuilt every bubble; an upload starting or ending
  /// only changes the "Sending" line under it.
  static bool _listChanged(ChatState previous, ChatState current) {
    if (current is! MessagesLoaded) return current is ChatLoading;
    if (previous is! MessagesLoaded) return true;
    return !identical(previous.messages, current.messages) ||
        previous.seenAt != current.seenAt ||
        !mapEquals(previous.readAt, current.readAt) ||
        previous.isLoadingMore != current.isLoadingMore;
  }

  void _scrollToBottom() {
    if (!_messagesScrollController.hasClients) return;

    _messagesScrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  /// Reactions were switched between filling the bubble and chips.
  void _onReactionStyle() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _guestStatus.dispose();
    SafetyApi.instance.blockedIds.removeListener(_onBlockedChanged);
    ReactionStyleStore.instance.removeListener(_onReactionStyle);
    _nameSub?.cancel();
    if (VoicePlayer.instance.nextAfter == _nextVoice) {
      VoicePlayer.instance.nextAfter = null;
    }
    VoicePlayer.instance.stop();
    // The menu lives in the app-wide overlay; don't leave it behind.
    closeMessageMenu();
    _typing.dispose();
    _status.dispose();
    chatController.dispose();
    _composer.dispose();
    _highlightTimer?.cancel();
    _fieldFocus.dispose();
    _messagesScrollController.dispose();
    _scrolledAway.dispose();
    _newWhileAway.dispose();
    super.dispose();
  }

  /// The chat's own background; a private group's cover has the app's
  /// plain one, as the chats list, so its grey text reads.
  Color get _background => widget._privateGuest
      ? context.colorTheme.backgroundPrimary
      : context.colorTheme.chatBackground;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        // Back first leaves picking messages.
        if (_selecting) {
          _clearSelection();
        } else {
          _handleExitToChats();
        }
      },
      child: Scaffold(
        backgroundColor: _background,
        body: BlocListener<ChatBloc, ChatState>(
          listener: (context, state) {
            if (state is ChatError) {
              showToast(state.message, kind: ToastKind.error);
            }
            if (state is MessagesLoaded) _onMessagesChanged(state);
            if (state is ChatDeleted) {
              _handleExitToChats();
            }
          },
          // The list runs under the input, which sits on a blur that fades
          // in towards the bottom instead of cutting messages off.
          child: Stack(
            children: [
              // The chat's emoji pattern, if it has one (Chat colors). Not
              // behind a private group's cover: its grey text needs the
              // plain background.
              if (!widget._privateGuest)
                Positioned.fill(
                  child: ChatWallpaperView(chatCode: widget.chatCode),
                ),
              Positioned.fill(
                // A tap on the messages closes the keyboard, giving the
                // chess board its room back.
                child: GestureDetector(
                  onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                  child: BlocBuilder<ChatBloc, ChatState>(
                    buildWhen: _listChanged,
                    builder: (context, state) {
                      // A private group's messages are not a guest's:
                      // its cover instead (no messages are loaded).
                      if (widget._privateGuest) {
                        return PrivateGroupCover(
                          name: widget.chatName ?? widget.chatCode,
                          photoUrl: widget.photoUrl,
                          members: widget.members,
                        );
                      }
                      if (state is ChatLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (state is MessagesLoaded) {
                        if (state.messages.isEmpty) {
                          return StateMessage(
                            icon: AppIcons.chat,
                            title: l10n.noMessagesYet,
                            subtitle: l10n.noMessagesHint,
                          );
                        }

                        final messages = state.messages;
                        final myId = currentUserId();
                        final readers = _readers(state);

                        // Reversed, so the newest message stays pinned to the
                        // bottom and older pages load above without moving
                        // what the user is looking at.
                        return ListView.builder(
                          controller: _messagesScrollController,
                          reverse: true,
                          // Room for the input overlay, so the newest message
                          // can scroll fully above it.
                          // Room for the floating header and input, so the
                          // oldest and newest messages scroll fully clear.
                          padding: EdgeInsets.fromLTRB(
                            16,
                            MediaQuery.paddingOf(context).top +
                                ChatHeader.height +
                                8,
                            16,
                            _inputHeight + 12,
                          ),
                          // The first (lowest) item is what the other
                          // person of a direct chat is typing, if anything.
                          itemCount: 1 +
                              messages.length +
                              (state.isLoadingMore ? 1 : 0),
                          itemBuilder: (context, itemIndex) {
                            if (itemIndex == 0) {
                              return ValueListenableBuilder<String?>(
                                valueListenable: _status.typedText,
                                builder: (context, text, _) =>
                                    TypedBubble(text: text),
                              );
                            }
                            final reversedIndex = itemIndex - 1;
                            if (reversedIndex == messages.length) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Center(
                                  child: SizedBox.square(
                                    dimension: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                    ),
                                  ),
                                ),
                              );
                            }

                            final index = messages.length - 1 - reversedIndex;
                            final message = messages[index];
                            final isMe = message.senderId == myId;
                            final previous =
                                index > 0 ? messages[index - 1] : null;
                            final date = message.createdAt ?? DateTime.now();
                            final previousDate = previous == null
                                ? null
                                : previous.createdAt ?? DateTime.now();
                            final isNewDay = previousDate == null ||
                                !DateUtils.isSameDay(previousDate, date);

                            return AnimatedContainer(
                              // A GlobalKey lets a reply quote find and scroll
                              // to this message.
                              key: _keyFor(message.id),
                              duration: const Duration(milliseconds: 300),
                              decoration: BoxDecoration(
                                color: _highlightedId == message.id
                                    ? context.colorTheme.secondary.withAlpha(45)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (isNewDay) MessageDatePill(date: date),
                                  _readOnlyForGuest(_Selectable(
                                    selecting:
                                        _selecting && message.createdAt != null,
                                    selected: _selected.contains(message.id),
                                    onTap: () => _toggleSelected(message),
                                    child: MessageBubble(
                                      message: message,
                                      chatCode: widget.chatCode,
                                      chatPhotos: () => [
                                        for (final m in messages.reversed)
                                          if (m.isImage && !m.isLocal)
                                            m.imageUrl!,
                                      ],
                                      isMe: isMe,
                                      reactionChips: ReactionStyleStore.instance
                                          .chips(widget.chatCode),
                                      isSeen: isMe &&
                                          message.createdAt != null &&
                                          state.seenAt != null &&
                                          !state.seenAt!
                                              .isBefore(message.createdAt!),
                                      startsGroup: isNewDay ||
                                          previous?.senderId !=
                                              message.senderId,
                                      myId: myId,
                                      showAvatar: _chat?['direct'] == false,
                                      endsGroup: _endsRun(messages, index),
                                      onAvatarTap: () =>
                                          PersonProfileScreen.open(
                                        context,
                                        chatCode: widget.chatCode,
                                        userId: message.senderId,
                                        name: message.senderName,
                                        photoUrl:
                                            _memberPhoto(message.senderId),
                                      ),
                                      senderPhotoUrl:
                                          _memberPhoto(message.senderId),
                                      mentionNames:
                                          _memberNames.values.toList(),
                                      // A message still being sent has no
                                      // server copy to react to yet.
                                      onReact: message.createdAt == null
                                          ? null
                                          : (reaction) =>
                                              context.read<ChatBloc>().add(
                                                    ToggleReactionEvent(
                                                      chatCode: widget.chatCode,
                                                      messageId: message.id,
                                                      reaction: reaction,
                                                    ),
                                                  ),
                                      onReply: message.createdAt == null
                                          ? null
                                          : () => _reply(message),
                                      // Only text can be edited; photos and voice
                                      // messages are deleted and sent again.
                                      onWatchTogether: (videoId) =>
                                          watchTogether(
                                                  widget.chatCode, videoId)
                                              .catchError((Object _) {}),
                                      onForward: message.createdAt == null ||
                                              message.isCall ||
                                              message.isBlot
                                          ? null
                                          : () => forwardMessage(
                                                context,
                                                message,
                                                fromChat: widget.chatCode,
                                              ),
                                      // Any member pins a message for all.
                                      pinned: _pinnedIds.contains(message.id),
                                      onVote: (option) => PollStore.vote(
                                        widget.chatCode,
                                        message.id,
                                        option,
                                      ),
                                      onTick: (index, done) => TodoStore.tick(
                                        widget.chatCode,
                                        message.id,
                                        index,
                                        done,
                                        message.todo!.items[index].text,
                                      ),
                                      onPin: message.createdAt == null
                                          ? null
                                          : () => _togglePin(message),
                                      onEdit: message.isTodo
                                          // Any member changes a list.
                                          ? widget.guest ||
                                                  message.createdAt == null
                                              ? null
                                              : () => editTodo(
                                                    context,
                                                    widget.chatCode,
                                                    message.id,
                                                    message.todo!,
                                                  )
                                          : isMe &&
                                                  message.createdAt != null &&
                                                  !message.isImage &&
                                                  !message.isVoice &&
                                                  !message.isCall &&
                                                  !message.isPoll &&
                                                  !message.isFile &&
                                                  !message.isBlot
                                              ? () => _edit(message)
                                              : null,
                                      // For the user anything; for everyone
                                      // their own, or any for who runs the chat.
                                      onDelete: message.createdAt != null
                                          ? () => _delete([message])
                                          : null,
                                      onSelect: message.createdAt != null
                                          ? () => _toggleSelected(message)
                                          : null,
                                      onReport: _canReport(message, isMe)
                                          ? () => reportFlow(
                                                context,
                                                chatCode: widget.chatCode,
                                                messageId: message.id,
                                                userId: message.senderId,
                                                name: message.senderName,
                                              )
                                          : null,
                                      onBlock: _canReport(message, isMe)
                                          ? () => blockFlow(
                                                context,
                                                userId: message.senderId,
                                                name: message.senderName,
                                              )
                                          : null,
                                      // Calls back only in a direct chat.
                                      onCall: message.call == null ||
                                              _chat?['direct'] != true
                                          ? null
                                          : () => CallService.instance.call(
                                                widget.chatCode,
                                                video: message.call!.video,
                                              ),
                                      onReplyTap: message.replyTo == null
                                          ? null
                                          : () => _scrollToMessage(
                                                message.replyTo!.messageId,
                                              ),
                                    ),
                                  )),
                                  if (readers != null)
                                    SeenByRow(people: [
                                      for (final id in readers[message.id] ??
                                          const <String>[])
                                        (
                                          name:
                                              _memberNames[id] ?? l10n.someone,
                                          photoUrl: _memberPhoto(id),
                                        ),
                                    ]),
                                ],
                              ),
                            );
                          },
                        );
                      }

                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ),
              Positioned(
                right: 16,
                bottom: _inputHeight + 8,
                child: ValueListenableBuilder(
                  valueListenable: _scrolledAway,
                  builder: (context, away, _) => AnimatedScale(
                    scale: away ? 1 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: ValueListenableBuilder(
                      valueListenable: _newWhileAway,
                      builder: (context, count, _) => _ToLatestButton(
                        count: count,
                        onTap: _scrollToBottom,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: MeasureSize(
                  onChange: (size) {
                    if (size.height != _inputHeight) {
                      setState(() => _inputHeight = size.height);
                    }
                  },
                  child: Stack(
                    // The blur reaches above the input; the default clip
                    // would cut it off at the input's top as a hard line.
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        top: 15, // the field's top edge, past its padding
                        child: ProgressiveBlur(
                          color: _background,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _gestureTipCard(),
                          BlocBuilder<ChatBloc, ChatState>(
                            buildWhen: (previous, current) =>
                                (previous is MessagesLoaded &&
                                    previous.isSendingImage) !=
                                (current is MessagesLoaded &&
                                    current.isSendingImage),
                            builder: (context, state) {
                              if (state is! MessagesLoaded ||
                                  !state.isSendingImage) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  spacing: 10,
                                  children: [
                                    SizedBox.square(
                                      dimension: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: context.colorTheme.secondary,
                                      ),
                                    ),
                                    Text(
                                      l10n.sending,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: context.colorTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          SafeArea(
                            top: false,
                            child: Padding(
                              padding: const EdgeInsets.all(15),
                              child: widget.guest
                                  ? widget._privateGuest
                                      ? RequestToJoinBar(
                                          chatCode: widget.chatCode,
                                          onJoined: widget.onJoined,
                                        )
                                      : _JoinBar(
                                          chatCode: widget.chatCode,
                                          onJoined: widget.onJoined,
                                        )
                                  : MessageField(
                                      chatController: chatController,
                                      chatCode: widget.chatCode,
                                      composer: _composer,
                                      focusNode: _fieldFocus,
                                      members: {
                                        for (final e in _memberNames.entries)
                                          if (e.key != currentUserId())
                                            e.key: e.value,
                                      },
                                      onMessageSent: () {
                                        WidgetsBinding.instance
                                            .addPostFrameCallback((_) {
                                          _scrollToBottom();
                                        });
                                      },
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              // Covers the whole screen so the notch can be touched even
              // when pulled far down; empty parts let touches through.
              Positioned.fill(
                child: Offstage(
                  offstage: _selecting,
                  child: ChatHeader(
                    chatCode: widget.chatCode,
                    title: _liveName ?? widget.chatName ?? l10n.chat,
                    guest: widget.guest,
                    status: widget.guest ? _guestStatus : _status.status,
                    onBack: _handleExitToChats,
                    onInfo: _openHeader,
                    onSearch: _openSearch,
                    onOpenMessage: _scrollToMessage,
                  ),
                ),
              ),
              if (_selecting)
                Positioned(
                  left: 12,
                  right: 12,
                  top: MediaQuery.paddingOf(context).top + 8,
                  child: _SelectionBar(
                    count: _selected.length,
                    onClose: _clearSelection,
                    onCopy: _copySelected,
                    onForward: _forwardSelected,
                    onDelete: () => _delete(_selectedMessages()),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Where the field is, for a group not joined yet: one Join button. Joining
/// keeps the user here; the chat then shows the field in its place.
class _JoinBar extends StatefulWidget {
  const _JoinBar({required this.chatCode, this.onJoined});

  final String chatCode;
  final VoidCallback? onJoined;

  @override
  State<_JoinBar> createState() => _JoinBarState();
}

class _JoinBarState extends State<_JoinBar> {
  bool _joining = false;

  Future<void> _join() async {
    setState(() => _joining = true);
    try {
      await ChatsApi.instance.join(widget.chatCode);
      HapticFeedback.mediumImpact();
      widget.onJoined?.call();
    } on ApiException catch (e) {
      showToast(
        e.isNotFound
            ? l10n.chatNotFoundGeneric
            // Made private since the user opened it: ask from the code
            // screen again.
            : e.code == 'private'
                ? l10n.privateGroupGuestHint
                : e.readable,
        kind: ToastKind.error,
      );
      if (mounted) setState(() => _joining = false);
    } catch (e) {
      debugPrint('Joining ${widget.chatCode} failed: $e');
      showToast(l10n.checkInternetTryAgain, kind: ToastKind.error);
      if (mounted) setState(() => _joining = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            l10n.joinGroupHint,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: context.colorTheme.textSecondary,
            ),
          ),
        ),
        CustomButton.primary(
          text: l10n.join,
          isLoading: _joining,
          onTap: _joining ? null : _join,
        ),
      ],
    );
  }
}

/// An icon with its name under it, so nobody has to guess what it does.
class _BarAction extends StatelessWidget {
  const _BarAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: 62,
        height: 56,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 3,
          children: [
            Icon(icon, size: 21, color: color),
            // Long words (German, Armenian) shrink rather than get cut.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Round button that jumps to the newest message, with the number of new
/// messages that arrived while the user was reading older ones.
class _ToLatestButton extends StatelessWidget {
  const _ToLatestButton({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: Colors.white,
          shape: const CircleBorder(),
          elevation: 3,
          shadowColor: Colors.black26,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                AppIcons.arrowDown,
                size: 20,
                color: colors.textPrimary,
                semanticLabel: l10n.latestMessages,
              ),
            ),
          ),
        ),
        if (count > 0)
          Positioned(
            top: -6,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                constraints: const BoxConstraints(minWidth: 20),
                decoration: BoxDecoration(
                  color: colors.secondary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count > 99 ? '99+' : '$count',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

enum _DeleteChoice { me, everyone }

/// "Delete for me" or, when allowed, "Delete for everyone".
class _DeleteDialog extends StatelessWidget {
  const _DeleteDialog({required this.count, required this.canDeleteForAll});

  final int count;
  final bool canDeleteForAll;

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      icon: AppIcons.trash,
      iconColor: const Color(0xFFDC2626),
      title: count == 1
          ? l10n.deleteMessageTitle
          : l10n.deleteMessagesTitle(count),
      message: canDeleteForAll ? l10n.deleteMessageBody : l10n.deleteForMeBody,
      stackActions: true,
      actions: [
        if (canDeleteForAll)
          DialogButton(
            label: l10n.deleteForEveryone,
            kind: DialogButtonKind.destructive,
            onPressed: () => Navigator.of(context).pop(_DeleteChoice.everyone),
          ),
        DialogButton(
          label: l10n.deleteForMe,
          kind: canDeleteForAll
              ? DialogButtonKind.destructiveSoft
              : DialogButtonKind.destructive,
          onPressed: () => Navigator.of(context).pop(_DeleteChoice.me),
        ),
        DialogButton(
          label: l10n.cancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

/// A message while picking several: a tap picks it or not, and a circle
/// beside it shows which.
class _Selectable extends StatelessWidget {
  const _Selectable({
    required this.selecting,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final bool selecting;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!selecting) return child;
    final colors = context.colorTheme;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: selected ? colors.secondary.withAlpha(30) : null,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 2, right: 6),
              child: Icon(
                selected ? AppIcons.selected : AppIcons.select,
                size: 22,
                color: selected ? colors.secondary : colors.textSecondary,
              ),
            ),
            Expanded(child: AbsorbPointer(child: child)),
          ],
        ),
      ),
    );
  }
}

/// In place of the notch while picking messages: how many, and what to do
/// with them.
class _SelectionBar extends StatelessWidget {
  const _SelectionBar({
    required this.count,
    required this.onClose,
    required this.onCopy,
    required this.onForward,
    required this.onDelete,
  });

  final int count;
  final VoidCallback onClose;
  final VoidCallback onCopy;
  final VoidCallback onForward;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    return Material(
      color: colors.backgroundSecondary,
      elevation: 4,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        height: 64,
        child: Row(
          children: [
            _BarAction(
              icon: AppIcons.close,
              label: l10n.cancel,
              color: colors.textPrimary,
              onTap: onClose,
            ),
            Expanded(
              child: Text(
                l10n.selectedCount(count),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
            ),
            _BarAction(
              icon: AppIcons.copy,
              label: l10n.copy,
              color: colors.secondary,
              onTap: onCopy,
            ),
            _BarAction(
              icon: AppIcons.forward,
              label: l10n.forward,
              color: colors.secondary,
              onTap: onForward,
            ),
            _BarAction(
              icon: AppIcons.trash,
              label: l10n.delete,
              color: const Color(0xFFDC2626),
              onTap: onDelete,
            ),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}
