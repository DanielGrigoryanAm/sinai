import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:sinai/common/chat_avatar.dart';
import 'package:sinai/common/tips.dart';
import 'package:sinai/common/app_dialog.dart';
import 'package:sinai/common/toast.dart';
import 'package:flutter/services.dart';
import 'package:sinai/features/chat/models/chat_message_model.dart';
import 'package:sinai/features/chat/quick_reactions_store.dart';
import 'package:sinai/features/chat/widgets/chat_file.dart';
import 'package:sinai/features/chat/widgets/image_viewer_screen.dart';
import 'package:sinai/features/chat/widgets/link_player.dart';
import 'package:sinai/features/chat/widgets/link_text.dart';
import 'package:sinai/features/chat/widgets/message_menu.dart';
import 'package:sinai/features/blot/blot_online.dart';
import 'package:sinai/features/chat/widgets/poll.dart';
import 'package:sinai/features/chat/widgets/todo_list.dart';
import 'package:sinai/features/chat/widgets/reactions.dart';
import 'package:sinai/features/chat/widgets/reaction_backdrop.dart';
import 'package:sinai/features/chat/widgets/voice_player.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/api/chats_api.dart';
import 'package:sinai/api/media_url.dart';
import 'package:sinai/features/chat/widgets/watch_together.dart';
import 'package:sinai/l10n/l10n.dart';

/// A single chat message: bubble with the time inside and, for other
/// people's messages, the sender name above the first one of a run.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    this.chatCode,
    this.chatPhotos,
    required this.isMe,
    required this.startsGroup,
    this.isSeen = false,
    this.myId,
    this.onReact,
    this.onReply,
    this.onForward,
    this.onPin,
    this.pinned = false,
    this.onWatchTogether,
    this.onEdit,
    this.onDelete,
    this.onSelect,
    this.onReport,
    this.onBlock,
    this.onReplyTap,
    this.onCall,
    this.onVote,
    this.onTick,
    this.reactionChips = false,
    this.mentionNames = const [],
    this.showAvatar = false,
    this.senderPhotoUrl,
    this.endsGroup = true,
    this.onAvatarTap,
  });

  /// The sender's photo was tapped: their profile.
  final VoidCallback? onAvatarTap;

  /// A group's layout: someone else's messages have a column on the left
  /// with their photo by the last message of a run, their name in colour
  /// inside the first, and every bubble's tail is at the bottom of a run's
  /// last message instead of the top of its first.
  final bool showAvatar;

  /// The next message is someone else's (or on another day): this one
  /// closes the run.
  final bool endsGroup;

  /// The sender's photo; null shows their first letter.
  final String? senderPhotoUrl;

  static const _avatarSize = 38.0;
  static const _avatarGap = 8.0;

  /// The chat's members' names, highlighted where "@Name" mentions them.
  final List<String> mentionNames;

  /// Reactions as chips under the bubble, as this user chose for the
  /// chat, instead of emoji filling it.
  final bool reactionChips;

  /// A call's message was tapped: call back.
  final VoidCallback? onCall;

  /// The chat the message is in, for a blot room's moves.
  final String? chatCode;

  /// The photos loaded in the chat, newest first, to swipe through from
  /// this one.
  final List<String> Function()? chatPhotos;

  /// A poll's option was voted for (null takes the vote back).
  final Future<void> Function(int? option)? onVote;

  /// A to-do list's item was ticked off or back.
  final Future<void> Function(int index, bool done)? onTick;

  static const _radius = Radius.circular(15);
  static const _tailRadius = Radius.zero;

  final ChatMessage message;
  final bool isMe;

  /// First message in a run from the same sender (or of a new day); only
  /// this one gets the sharp top corner.
  final bool startsGroup;

  /// Whether another participant has read this message. Only shown on the
  /// user's own messages.
  final bool isSeen;

  /// Current user's id, to highlight the reaction they left.
  final String? myId;

  /// Called with a reaction id when the user picks or taps a reaction.
  /// Null while the message cannot be reacted to yet.
  final ValueChanged<String>? onReact;

  /// Double tap only ever adds a like, like in most messengers; removing it
  /// is done from the reaction chip or the picker.
  void _like() {
    Tips.finish(Tip.like);
    final mine = message.reactions[myId];
    final like = QuickReactionsStore.instance.like;
    if (mine != null && Reactions.emojiOf(mine) == like) return;
    onReact?.call(like);
  }

  /// Message actions; each is null when it does not apply to this message.
  final VoidCallback? onReply;
  final VoidCallback? onForward;

  /// Pins the message at the top of the chat, or unpins it when [pinned].
  final VoidCallback? onPin;

  /// It is the chat's pinned message.
  final bool pinned;

  /// Starts watching a YouTube video from this message with the chat.
  final ValueChanged<String>? onWatchTogether;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  /// Starts picking several messages, this one first.
  final VoidCallback? onSelect;

  /// Someone else's message: report it, or block its sender.
  final VoidCallback? onReport;
  final VoidCallback? onBlock;

  /// Tapping the reply quote; scrolls to the message it answers.
  final VoidCallback? onReplyTap;

  /// Long press: reactions plus reply, copy, edit and delete.
  /// Release after dragging through the small reaction strip. Sets the
  /// reaction; picking the one already left keeps it rather than removing.
  void _pickFromScrubber(String emoji) {
    final mine = message.reactions[myId];
    if (mine != null && Reactions.emojiOf(mine) == emoji) return;
    onReact?.call(emoji);
  }

  Future<void> _openMenu(BuildContext bubbleContext) async {
    Tips.finish(Tip.menu);
    // The menu would open under the keyboard: close it first and let the
    // messages settle before measuring where the bubble is.
    // Read from the window: the chat screen hides the keyboard inset
    // from its contents.
    if (View.of(bubbleContext).viewInsets.bottom > 0) {
      FocusManager.instance.primaryFocus?.unfocus();
      await Future<void>.delayed(const Duration(milliseconds: 300));
      if (!bubbleContext.mounted) return;
    }
    final canCopy = message.text.trim().isNotEmpty;
    final result = await showMessageMenu(
      bubbleContext,
      currentReaction: message.reactions[myId],
      canReply: onReply != null,
      canForward: onForward != null,
      canPin: onPin != null,
      isPinned: pinned,
      canCopy: canCopy,
      canEdit: onEdit != null,
      canDelete: onDelete != null,
      canSelect: onSelect != null,
      canReport: onReport != null,
      canBlock: onBlock != null,
    );

    switch (result) {
      case MessageMenuReact(:final reaction):
        onReact?.call(reaction);
      case MessageMenuMoreReactions():
        if (!bubbleContext.mounted) return;
        final emoji = await showEmojiPicker(bubbleContext);
        if (emoji != null) onReact?.call(emoji);
      case MessageMenuEditQuick(:final slot):
        if (!bubbleContext.mounted) return;
        await showEmojiPicker(bubbleContext, editSlot: slot);
      case MessageMenuActionResult(action: MessageMenuAction.reply):
        onReply?.call();
      case MessageMenuActionResult(action: MessageMenuAction.forward):
        onForward?.call();
      case MessageMenuActionResult(action: MessageMenuAction.copy):
        await Clipboard.setData(ClipboardData(text: message.text));
        if (bubbleContext.mounted) {
          showToast(l10n.copied, kind: ToastKind.success);
        }
      case MessageMenuActionResult(
          action: MessageMenuAction.pin || MessageMenuAction.unpin
        ):
        onPin?.call();
      case MessageMenuActionResult(action: MessageMenuAction.edit):
        onEdit?.call();
      case MessageMenuActionResult(action: MessageMenuAction.select):
        onSelect?.call();
      case MessageMenuActionResult(action: MessageMenuAction.delete):
        onDelete?.call();
      case MessageMenuActionResult(action: MessageMenuAction.report):
        onReport?.call();
      case MessageMenuActionResult(action: MessageMenuAction.block):
        onBlock?.call();
      case null:
        break;
    }
  }

  String _time(BuildContext context) {
    final time = message.createdAt;
    // The server timestamp is not known yet while the message is being sent.
    if (time == null) return l10n.sending;
    return MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(time),
      alwaysUse24HourFormat: true,
    );
  }

  static const _shadow = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];

  /// Time plus, on the user's own messages, the sent/seen checks.
  Widget _buildMeta(
    BuildContext context, {
    required Color color,
    required Color seenColor,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        if (message.isEdited)
          Text(
            l10n.edited,
            style: context.textTheme.bodySmall.copyWith(
              fontSize: 11,
              fontStyle: FontStyle.italic,
              color: color,
            ),
          ),
        Text(
          _time(context),
          style: context.textTheme.bodySmall.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
        // One check: sent. Two checks: seen.
        if (isMe && message.createdAt != null)
          Icon(
            isSeen ? Icons.done_all : Icons.check,
            size: 15,
            color: isSeen ? seenColor : color,
            semanticLabel: isSeen ? l10n.seen : l10n.sent,
          ),
      ],
    );
  }

  /// Puts the quote of the replied-to message above [content].
  Widget _withQuote(Widget content) {
    final reply = message.replyTo;
    if (reply == null) return content;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: _ReplyQuote(reply: reply, isMe: isMe, onTap: onReplyTap),
        ),
        content,
      ],
    );
  }

  /// Adds a preview card of the first link in the text under [content].
  Widget _withLinkPreview(BuildContext context, Widget content) {
    final uri = firstLink(message.text);
    final card = message.linkPreview;
    if (uri == null && card == null) return content;
    // A video link gets its player above the text instead of a card.
    final video = uri == null ? null : LinkVideo.of(uri);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (video != null) LinkPlayer(video: video),
        content,
        if (video == null && card != null)
          LinkPreview(
            card: card,
            accent: isMe ? myAccent(context) : const Color(0xFFB8860B),
          ),
        if (youtubeId(uri.toString()) case final id?
            when onWatchTogether != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: _WatchTogetherButton(onTap: () => onWatchTogether!(id)),
          ),
      ],
    );
  }

  /// Picture message: the photo fills the bubble and the time sits on a
  /// dark pill over its corner. Tapping opens it full screen.
  Widget _buildImage(
    BuildContext context,
    BorderRadius radius,
    Color bubbleColor,
    Color metaColor,
  ) {
    final caption = message.text.trim();
    final colors = context.colorTheme;
    final imageUrl = message.imageUrl!;

    final width = message.imageWidth;
    final height = message.imageHeight;
    // Very tall or very wide pictures are cropped in the bubble.
    final aspectRatio = width != null && height != null && height > 0
        ? (width / height).clamp(0.6, 1.8)
        : 1.0;

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ImageViewerScreen(
            imageUrl: imageUrl,
            photos: chatPhotos?.call() ?? const [],
            loadAll: chatPhotos == null || chatCode == null
                ? null
                : () => ChatsApi.instance.photoUrls(chatCode!),
          ),
        ),
      ),
      child: Container(
        width: 240,
        decoration: BoxDecoration(
          color: colors.backgroundSecondary,
          borderRadius: radius,
          boxShadow: _shadow,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: aspectRatio,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Cached on disk, so a photo is downloaded only once.
                  CachedNetworkImage(
                    imageUrl: mediaUrl(imageUrl).url,
                    cacheKey: mediaUrl(imageUrl).cacheKey,
                    // Decoded at bubble size, not the 1600px original.
                    memCacheWidth:
                        (240 * MediaQuery.devicePixelRatioOf(context)).round(),
                    fit: BoxFit.cover,
                    fadeInDuration: const Duration(milliseconds: 150),
                    placeholder: (context, url) => Center(
                      child: SizedBox.square(
                        dimension: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: colors.secondary,
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => Center(
                      child: Icon(
                        AppIcons.brokenImage,
                        color: colors.textSecondary,
                        size: 32,
                      ),
                    ),
                  ),
                  if (caption.isEmpty)
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0x8C000000),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: _buildMeta(
                          context,
                          color: Colors.white,
                          seenColor: const Color(0xFF8EC5FF),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (caption.isNotEmpty)
              Container(
                color: bubbleColor,
                padding: const EdgeInsets.fromLTRB(12, 8, 10, 8),
                child: _withLinkPreview(
                  context,
                  Wrap(
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    spacing: 10,
                    runSpacing: 2,
                    children: [
                      LinkText(
                        caption,
                        mentions: mentionNames,
                        style: context.textTheme.bodyLarge.copyWith(
                          height: 1.4,
                          color: context.colorTheme.textPrimary,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: _buildMeta(
                          context,
                          color: metaColor,
                          seenColor: myAccent(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// [bubble] with the sender's photo column on its left, when [on]: the
  /// photo by the last message of a run (level with the tail), empty room
  /// by the rest so their bubbles line up.
  Widget _withAvatar(bool on, Widget bubble) {
    if (!on) return bubble;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(
          width: _avatarSize,
          child: endsGroup
              ? GestureDetector(
                  onTap: onAvatarTap,
                  child: ChatAvatar(
                    title: message.senderName,
                    photoUrl: senderPhotoUrl,
                    size: _avatarSize,
                    // A coloured letter, the colour of their name.
                    glass: true,
                  ),
                )
              : null,
        ),
        const SizedBox(width: _avatarGap),
        Flexible(child: bubble),
      ],
    );
  }

  /// A group's text bubble opens with the sender's name in their colour.
  Widget _withName(bool on, Widget content) {
    if (!on) return content;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          message.senderName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: avatarColorFor(message.senderName),
          ),
        ),
        const SizedBox(height: 2),
        content,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    final withAvatar = showAvatar && !isMe;
    final maxWidth = MediaQuery.sizeOf(context).width * 0.76 -
        (withAvatar ? _avatarSize + _avatarGap : 0);
    final fill = isMe ? colors.myBubble : colors.theirBubble;
    // Labels drawn straight on the chat's background.
    final onBackground = colors.readableOn(colors.chatBackground);
    final metaColor = isMe
        ? fill.computeLuminance() < 0.3
            ? Colors.white.withAlpha(170)
            : const Color(0xFF1B2030).withAlpha(140)
        : colors.insideBubble(fill, mine: false).textSecondary.withAlpha(190);

    // A group's tail is at the bottom of a run's last bubble.
    final tailBelow = showAvatar;
    final tail = tailBelow ? endsGroup : startsGroup;
    final bubbleRadius = BorderRadius.only(
      topLeft: !isMe && tail && !tailBelow ? _tailRadius : _radius,
      topRight: isMe && tail && !tailBelow ? _tailRadius : _radius,
      bottomLeft: !isMe && tail && tailBelow ? _tailRadius : _radius,
      bottomRight: isMe && tail && tailBelow ? _tailRadius : _radius,
    );
    final plainText = message.blot == null &&
        !message.isImage &&
        message.file == null &&
        message.todo == null &&
        message.poll == null &&
        message.call == null &&
        !message.isVoice;
    // In a group the name sits inside a text bubble, in the sender's
    // colour; over other kinds of bubble it stays above.
    final nameInside = showAvatar && startsGroup && !isMe && plainText;

    return _SwipeToReply(
      onReply: onReply,
      child: Padding(
        // Messages of one sender sit close together; a new sender gets air.
        padding: EdgeInsets.only(top: startsGroup ? 12 : 4),
        child: Align(
          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
          child: _withAvatar(
              withAvatar,
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Column(
                  crossAxisAlignment:
                      isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    if (startsGroup && !isMe && !nameInside)
                      Padding(
                        padding: const EdgeInsets.only(left: 6, bottom: 4),
                        child: Text(
                          message.senderName,
                          style: text.bodySmall.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: showAvatar
                                ? avatarColorFor(message.senderName)
                                : onBackground.textPrimary,
                          ),
                        ),
                      ),
                    if (message.forwardedFrom != null)
                      Padding(
                        padding:
                            const EdgeInsets.only(left: 6, right: 6, bottom: 3),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              AppIcons.forward,
                              size: 13,
                              color: onBackground.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                l10n.forwardedFrom(message.forwardedFrom!),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodySmall.copyWith(
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic,
                                  color: onBackground.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (message.replyTo != null &&
                        (message.isImage || message.isVoice))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                          decoration: BoxDecoration(
                            color: fill,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ColorThemeScope(
                            colors: colors.insideBubble(fill, mine: isMe),
                            child: _ReplyQuote(
                              reply: message.replyTo!,
                              isMe: isMe,
                              onTap: onReplyTap,
                            ),
                          ),
                        ),
                      ),
                    // Inside the bubble, its colour as the surface and text
                    // that reads on it (a dark bubble gets light text).
                    ColorThemeScope(
                      colors: colors.insideBubble(
                          isMe ? colors.myBubble : colors.theirBubble,
                          mine: isMe),
                      child: Builder(builder: (context) {
                        final colors = context.colorTheme;
                        return _Ear(
                          // A Blot room is a card of its own: no tail.
                          show: tail && message.blot == null,
                          below: tailBelow,
                          isMe: isMe,
                          color: message.isImage
                              ? colors.backgroundSecondary
                              : isMe
                                  ? colors.myBubble
                                  : colors.backgroundSecondary,
                          child: _DoubleTapLike(
                            // Messages still being sent have nothing to act on yet.
                            onLongPress:
                                message.createdAt == null ? null : _openMenu,
                            onDoubleTap: onReact == null ? null : _like,
                            onScrubPick:
                                onReact == null || message.createdAt == null
                                    ? null
                                    : _pickFromScrubber,
                            currentReaction: message.reactions[myId],
                            child: message.blot != null && chatCode != null
                                ? BlotRoomBubble(
                                    chatCode: chatCode!,
                                    messageId: message.id,
                                    view: message.blot!,
                                  )
                                : message.isImage
                                    ? _buildImage(
                                        context,
                                        bubbleRadius,
                                        isMe
                                            ? colors.myBubble
                                            : colors.backgroundSecondary,
                                        metaColor,
                                      )
                                    : message.file != null
                                        ? FileBubble(
                                            file: message.file!,
                                            color: isMe
                                                ? colors.myBubble
                                                : colors.backgroundSecondary,
                                            radius: bubbleRadius,
                                            meta: _buildMeta(
                                              context,
                                              color: metaColor,
                                              seenColor: myAccent(context),
                                            ),
                                          )
                                        : message.todo != null
                                            ? TodoBubble(
                                                todo: message.todo!,
                                                color: isMe
                                                    ? colors.myBubble
                                                    : colors
                                                        .backgroundSecondary,
                                                radius: bubbleRadius,
                                                onTick:
                                                    message.createdAt == null
                                                        ? null
                                                        : onTick,
                                                onEdit: onEdit,
                                                meta: _buildMeta(
                                                  context,
                                                  color: metaColor,
                                                  seenColor: myAccent(context),
                                                ),
                                              )
                                            : message.poll != null
                                                ? PollBubble(
                                                    poll: message.poll!,
                                                    color: isMe
                                                        ? colors.myBubble
                                                        : colors
                                                            .backgroundSecondary,
                                                    radius: bubbleRadius,
                                                    onVote: message.createdAt ==
                                                            null
                                                        ? null
                                                        : onVote,
                                                    meta: _buildMeta(
                                                      context,
                                                      color: metaColor,
                                                      seenColor:
                                                          myAccent(context),
                                                    ),
                                                  )
                                                : message.call != null
                                                    ? _CallBubble(
                                                        call: message.call!,
                                                        isMe: isMe,
                                                        color: isMe
                                                            ? colors.myBubble
                                                            : colors
                                                                .backgroundSecondary,
                                                        radius: bubbleRadius,
                                                        onTap: onCall,
                                                        meta: _buildMeta(
                                                          context,
                                                          color: metaColor,
                                                          seenColor:
                                                              myAccent(context),
                                                        ),
                                                      )
                                                    : message.isVoice
                                                        ? _VoiceBubble(
                                                            message: message,
                                                            backdrop:
                                                                !reactionChips,
                                                            color: isMe
                                                                ? colors
                                                                    .myBubble
                                                                : colors
                                                                    .backgroundSecondary,
                                                            radius:
                                                                bubbleRadius,
                                                            accentColor: isMe
                                                                ? myAccent(
                                                                    context)
                                                                : colors
                                                                    .secondary,
                                                            meta: _buildMeta(
                                                              context,
                                                              color: metaColor,
                                                              seenColor:
                                                                  myAccent(
                                                                      context),
                                                            ),
                                                          )
                                                        : Container(
                                                            decoration:
                                                                BoxDecoration(
                                                              color: isMe
                                                                  ? colors
                                                                      .myBubble
                                                                  : colors
                                                                      .backgroundSecondary,
                                                              borderRadius:
                                                                  bubbleRadius,
                                                              boxShadow:
                                                                  _shadow,
                                                            ),
                                                            // The reactions' emoji fill the bubble
                                                            // behind the text.
                                                            child:
                                                                ReactionBackdrop(
                                                              seed: message.id,
                                                              reactions:
                                                                  reactionChips
                                                                      ? const {}
                                                                      : message
                                                                          .reactions,
                                                              radius:
                                                                  bubbleRadius,
                                                              child: Padding(
                                                                padding:
                                                                    const EdgeInsets
                                                                        .fromLTRB(
                                                                        16,
                                                                        10,
                                                                        12,
                                                                        8),
                                                                // The time sits on the last line when it fits next to the
                                                                // text and drops to its own line otherwise.
                                                                child: _withName(
                                                                    nameInside,
                                                                    _withQuote(
                                                                      _withLinkPreview(
                                                                          context,
                                                                          Wrap(
                                                                            alignment:
                                                                                WrapAlignment.end,
                                                                            crossAxisAlignment:
                                                                                WrapCrossAlignment.end,
                                                                            spacing:
                                                                                10,
                                                                            runSpacing:
                                                                                2,
                                                                            children: [
                                                                              LinkText(
                                                                                message.text,
                                                                                mentions: mentionNames,
                                                                                style: text.bodyLarge.copyWith(
                                                                                  height: 1.4,
                                                                                  color: context.colorTheme.textPrimary,
                                                                                ),
                                                                              ),
                                                                              Padding(
                                                                                padding: const EdgeInsets.only(bottom: 2),
                                                                                child: _buildMeta(
                                                                                  context,
                                                                                  color: metaColor,
                                                                                  seenColor: myAccent(context),
                                                                                ),
                                                                              ),
                                                                            ],
                                                                          )),
                                                                    )),
                                                              ),
                                                            ),
                                                          ),
                          ),
                        );
                      }),
                    ),
                    // Text and voice show their reactions as the bubble's
                    // background (ReactionBackdrop), unless the user chose chips
                    // for the chat; images, calls and the rest as chips.
                    if (message.reactions.isNotEmpty &&
                        (reactionChips ||
                            message.isImage ||
                            message.call != null ||
                            message.poll != null ||
                            message.blot != null ||
                            message.todo != null ||
                            message.file != null))
                      // Pulled up onto the bubble's lower edge, touching it.
                      Transform.translate(
                        offset: const Offset(0, -8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: ReactionChips(
                            reactions: message.reactions,
                            myId: myId,
                            onTap: (reaction) => onReact?.call(reaction),
                          ),
                        ),
                      ),
                  ],
                ),
              )),
        ),
      ),
    );
  }
}

/// Ticks, links and the voice player in the user's own messages: the
/// bubble's own hue, dark and strong enough to read on it.
Color myAccent(BuildContext context) {
  final bubble = context.colorTheme.myBubble;
  final hsl = HSLColor.fromColor(bubble);
  return hsl
      // Light on a dark bubble, dark on a light one.
      .withLightness(bubble.computeLuminance() < 0.3 ? 0.78 : 0.36)
      .withSaturation(hsl.saturation < 0.15 ? hsl.saturation : 0.6)
      .toColor();
}

/// Drag a message to the right to reply to it.
class _SwipeToReply extends StatefulWidget {
  const _SwipeToReply({required this.child, required this.onReply});

  final Widget child;
  final VoidCallback? onReply;

  @override
  State<_SwipeToReply> createState() => _SwipeToReplyState();
}

class _SwipeToReplyState extends State<_SwipeToReply>
    with SingleTickerProviderStateMixin {
  static const _trigger = 56.0;
  static const _max = 80.0;

  late final AnimationController _back = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
  )..addListener(() => setState(() => _offset = _backFrom * (1 - _back.value)));

  double _offset = 0;
  double _backFrom = 0;
  bool _armed = false;

  @override
  void dispose() {
    _back.dispose();
    super.dispose();
  }

  void _update(DragUpdateDetails details) {
    _back.stop();
    // Resists more the further it goes.
    final next = (_offset + details.delta.dx * (_offset > _trigger ? 0.4 : 1))
        .clamp(0.0, _max);
    final armed = next >= _trigger;
    if (armed && !_armed) HapticFeedback.lightImpact();
    setState(() {
      _offset = next;
      _armed = armed;
    });
  }

  void _end([DragEndDetails? _]) {
    if (_armed) {
      Tips.finish(Tip.reply);
      widget.onReply?.call();
    }
    _armed = false;
    _backFrom = _offset;
    _back.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onReply == null) return widget.child;
    final progress = (_offset / _trigger).clamp(0.0, 1.0);
    return GestureDetector(
      onHorizontalDragUpdate: _update,
      onHorizontalDragEnd: _end,
      onHorizontalDragCancel: _end,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          if (_offset > 0)
            Positioned(
              left: 4,
              child: Opacity(
                opacity: progress,
                child: Transform.scale(
                  scale: 0.6 + 0.4 * progress,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(_armed ? 40 : 20),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(AppIcons.reply, size: 16),
                  ),
                ),
              ),
            ),
          Transform.translate(offset: Offset(_offset, 0), child: widget.child),
        ],
      ),
    );
  }
}

/// Quote of the message a reply answers: sender and one line of text.
class _ReplyQuote extends StatelessWidget {
  const _ReplyQuote({required this.reply, required this.isMe, this.onTap});

  final ReplyPreview reply;
  final bool isMe;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accent = isMe ? myAccent(context) : context.colorTheme.secondary;
    final text = context.textTheme;

    final quote = IntrinsicHeight(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 3,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reply.senderName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
                Text(
                  reply.text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall.copyWith(
                    fontSize: 13,
                    color: const Color(0xFF1B2030).withAlpha(170),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return quote;
    return GestureDetector(
      // Opaque so the whole quote, gaps included, takes the tap.
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: quote,
    );
  }
}

/// Detects double tap and long press on a bubble and shows a heart that
/// pops over it on double tap.
class _DoubleTapLike extends StatefulWidget {
  const _DoubleTapLike({
    required this.child,
    required this.onDoubleTap,
    required this.onLongPress,
    this.onScrubPick,
    this.currentReaction,
  });

  final Widget child;
  final VoidCallback? onDoubleTap;

  /// Opens the message menu; completes when it closes.
  final Future<void> Function(BuildContext bubbleContext)? onLongPress;

  /// Moving the finger while still holding swaps the menu for a small strip
  /// of reactions, scrolled sideways; this gets the one in its middle on
  /// release.
  final ValueChanged<String>? onScrubPick;

  /// The user's reaction on this message, where the strip starts.
  final String? currentReaction;

  @override
  State<_DoubleTapLike> createState() => _DoubleTapLikeState();
}

class _DoubleTapLikeState extends State<_DoubleTapLike>
    with SingleTickerProviderStateMixin {
  late final AnimationController _heart = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  // Grows past full size, settles, then fades out.
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: 0.2, end: 1.2)
          .chain(CurveTween(curve: Curves.easeOutBack)),
      weight: 35,
    ),
    TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 15),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 50),
  ]).animate(_heart);

  late final Animation<double> _opacity = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 15),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 55),
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 30),
  ]).animate(_heart);

  /// How far the finger moves before the menu turns into the strip, and
  /// how far it moves per emoji after that.
  static const _scrubThreshold = 14.0;
  static const _scrubStep = 38.0;

  /// Finger x where the strip appeared; sideways travel counts from here.
  double _scrubAnchorX = 0;

  bool _menuOpen = false;
  Offset? _pressStart;
  OverlayEntry? _scrubber;
  final ValueNotifier<double> _scrubPosition = ValueNotifier(0);
  double _scrubStartIndex = 0;
  int _scrubIndex = 0;
  List<String> _scrubEmojis = const [];

  @override
  void dispose() {
    _removeScrubber();
    _scrubPosition.dispose();
    _heart.dispose();
    super.dispose();
  }

  void _onLongPressStart(LongPressStartDetails details) {
    _pressStart = details.globalPosition;
    _menuOpen = true;
    widget.onLongPress!(context).whenComplete(() => _menuOpen = false);
  }

  void _onLongPressMoveUpdate(LongPressMoveUpdateDetails details) {
    final start = _pressStart;
    if (start == null || widget.onScrubPick == null) return;

    final finger = details.globalPosition;
    if (_scrubber == null) {
      // Any direction starts the strip; after that only sideways counts.
      if ((finger - start).distance < _scrubThreshold) return;
      _scrubAnchorX = finger.dx;
      _startScrubbing(finger);
    }

    // Right moves to the next emoji, left to the previous one. There is
    // room sideways for any message, unlike below the bottom one.
    final travelled = finger.dx - _scrubAnchorX;
    final value = (_scrubStartIndex + travelled / _scrubStep)
        .clamp(0.0, (_scrubEmojis.length - 1).toDouble());
    _scrubPosition.value = value;

    final index = value.round();
    if (index != _scrubIndex) {
      _scrubIndex = index;
      HapticFeedback.selectionClick();
    }
  }

  void _onLongPressEnd(LongPressEndDetails details) {
    if (_scrubber != null) {
      final emoji = _scrubEmojis[_scrubIndex];
      _removeScrubber();
      widget.onScrubPick?.call(emoji);
    }
    _pressStart = null;
  }

  void _startScrubbing(Offset finger) {
    // The finger left the menu: close it and show the strip instead.
    if (_menuOpen) {
      _menuOpen = false;
      closeMessageMenu();
    }

    final current = widget.currentReaction == null
        ? null
        : Reactions.emojiOf(widget.currentReaction!);
    _scrubEmojis = QuickReactionsStore.instance.reactions.value;
    final startIndex = current == null ? -1 : _scrubEmojis.indexOf(current);
    // Without a reaction yet, start in the middle of the set, so either end
    // is at most three steps away.
    _scrubStartIndex = startIndex >= 0
        ? startIndex.toDouble()
        : (_scrubEmojis.length ~/ 2 - 1).toDouble();
    _scrubIndex = _scrubStartIndex.round();
    _scrubPosition.value = _scrubStartIndex;

    final overlay = Overlay.of(context, rootOverlay: true);
    final overlayBox = overlay.context.findRenderObject()! as RenderBox;
    final bubbleBox = context.findRenderObject()! as RenderBox;
    final bubble = bubbleBox.localToGlobal(Offset.zero, ancestor: overlayBox) &
        bubbleBox.size;
    final screen = overlayBox.size;
    final topInset = MediaQuery.paddingOf(context).top;

    // Above the bubble when there is room, otherwise below it; centred on
    // the finger and kept on screen.
    const gap = 10.0;
    var top = bubble.top - ReactionScrubber.height - gap;
    if (top < topInset + 8) top = bubble.bottom + gap;
    final left = (finger.dx - ReactionScrubber.width / 2)
        .clamp(12.0, screen.width - ReactionScrubber.width - 12);

    _scrubber = OverlayEntry(
      builder: (context) => Positioned(
        left: left,
        top: top,
        child: IgnorePointer(
          child: ReactionScrubber(
            emojis: _scrubEmojis,
            position: _scrubPosition,
          ),
        ),
      ),
    );
    overlay.insert(_scrubber!);
    HapticFeedback.lightImpact();
  }

  void _removeScrubber() {
    _scrubber?.remove();
    _scrubber = null;
  }

  /// A plain tap opens the menu too; links, photos and the voice player
  /// inside the bubble keep their own taps.
  void _onTap() {
    if (_menuOpen) return;
    HapticFeedback.selectionClick();
    _menuOpen = true;
    widget.onLongPress!(context).whenComplete(() => _menuOpen = false);
  }

  void _onDoubleTap() {
    HapticFeedback.lightImpact();
    _heart.forward(from: 0);
    widget.onDoubleTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onLongPress == null ? null : _onTap,
      onLongPressStart: widget.onLongPress == null ? null : _onLongPressStart,
      onLongPressMoveUpdate:
          widget.onLongPress == null ? null : _onLongPressMoveUpdate,
      onLongPressEnd: widget.onLongPress == null ? null : _onLongPressEnd,
      onLongPressCancel: () {
        _removeScrubber();
        _pressStart = null;
      },
      onDoubleTap: widget.onDoubleTap == null ? null : _onDoubleTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _heart,
                builder: (context, _) {
                  if (_heart.isDismissed) return const SizedBox.shrink();
                  return Center(
                    child: Opacity(
                      opacity: _opacity.value,
                      child: Transform.scale(
                        scale: _scale.value,
                        child: const Icon(
                          Icons.favorite_rounded,
                          size: 44,
                          color: Color(0xFFE5484D),
                          shadows: [
                            Shadow(color: Color(0x40000000), blurRadius: 8),
                          ],
                        ),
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

/// Voice message: play/pause button, progress and length.
/// A finished call: which way, how it went, how long; a tap calls back.
class _CallBubble extends StatelessWidget {
  const _CallBubble({
    required this.call,
    required this.isMe,
    required this.color,
    required this.radius,
    required this.meta,
    this.onTap,
  });

  final CallRecord call;

  /// This user made the call (its message is the caller's).
  final bool isMe;
  final Color color;
  final BorderRadius radius;
  final Widget meta;
  final VoidCallback? onTap;

  static const _missedColor = Color(0xFFE5484D);

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final v = call.video;
    final title = switch ((call.status, isMe)) {
      ('ended', true) => v ? l10n.videoOutgoing : l10n.callOutgoing,
      ('ended', false) => v ? l10n.videoIncoming : l10n.callIncoming,
      ('declined', _) => v ? l10n.videoDeclined : l10n.callDeclined,
      (_, true) => v ? l10n.videoCancelled : l10n.callCancelled,
      (_, false) => v ? l10n.videoMissed : l10n.callMissed,
    };
    // Calls the user missed stand out.
    final missed = !isMe && !call.answered;
    final d = Duration(milliseconds: call.durationMs);
    final length = d.inHours > 0
        ? '${d.inHours}:${(d.inMinutes % 60).toString().padLeft(2, '0')}:'
            '${(d.inSeconds % 60).toString().padLeft(2, '0')}'
        : '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: radius,
          boxShadow: MessageBubble._shadow,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (missed ? _missedColor : colors.secondary).withAlpha(30),
              ),
              alignment: Alignment.center,
              child: Icon(
                call.video
                    ? Icons.videocam_rounded
                    : missed
                        ? Icons.call_missed_rounded
                        : isMe
                            ? Icons.call_made_rounded
                            : Icons.call_received_rounded,
                size: 20,
                color: missed ? _missedColor : colors.secondary,
              ),
            ),
            const SizedBox(width: 10),
            // Long titles ("Пропущенный видеозвонок") wrap instead of
            // pushing the time out of the bubble.
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: context.textTheme.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: missed ? _missedColor : colors.textPrimary,
                    ),
                  ),
                  if (call.answered && call.durationMs > 0)
                    Text(
                      length,
                      style: context.textTheme.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            meta,
          ],
        ),
      ),
    );
  }
}

class _VoiceBubble extends StatefulWidget {
  const _VoiceBubble({
    required this.message,
    this.backdrop = true,
    required this.color,
    required this.radius,
    required this.accentColor,
    required this.meta,
  });

  final ChatMessage message;

  /// The reactions fill the bubble; off when they show as chips under it.
  final bool backdrop;
  final Color color;
  final BorderRadius radius;
  final Color accentColor;

  /// Time and sent/seen checks, built by the parent bubble.
  final Widget meta;

  @override
  State<_VoiceBubble> createState() => _VoiceBubbleState();
}

class _VoiceBubbleState extends State<_VoiceBubble> {
  /// Where the finger is while dragging along the waveform, 0–1.
  double? _drag;

  static String _format(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// The recorded waveform; for older messages, a made-up one that stays
  /// the same for the message.
  late final List<int> _wave = widget.message.audioWave ?? _madeUpWave();

  List<int> _madeUpWave() {
    var seed = widget.message.id.hashCode & 0x7fffffff;
    int next() {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      return seed >> 16;
    }

    var level = 14;
    return [
      for (var i = 0; i < 48; i++)
        level = (level + next() % 13 - 6).clamp(5, 26),
    ];
  }

  Future<void> _toggle() async {
    try {
      await VoicePlayer.instance.toggle(widget.message.audioUrl!);
    } catch (_) {
      showToast(l10n.couldNotPlayVoice, kind: ToastKind.error);
    }
  }

  Future<void> _seek(double fraction) async {
    HapticFeedback.selectionClick();
    try {
      await VoicePlayer.instance.seek(
        widget.message.audioUrl!,
        fraction,
        length: Duration(milliseconds: widget.message.audioDurationMs ?? 0),
      );
    } catch (_) {
      showToast(l10n.couldNotPlayVoice, kind: ToastKind.error);
    }
  }

  double _fractionAt(Offset local, double width) =>
      width <= 0 ? 0 : (local.dx / width).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    final text = context.textTheme;
    final message = widget.message;
    final accentColor = widget.accentColor;
    final recorded = Duration(milliseconds: message.audioDurationMs ?? 0);
    final ink = const Color(0xFF1B2030).withAlpha(170);

    return Container(
      width: 250,
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: widget.radius,
        boxShadow: MessageBubble._shadow,
      ),
      // The reactions' emoji fill the bubble behind the player.
      child: ReactionBackdrop(
        seed: message.id,
        reactions: widget.backdrop ? message.reactions : const {},
        radius: widget.radius,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 12, 7),
          child: ValueListenableBuilder<VoicePlayback>(
            valueListenable: VoicePlayer.instance.playback,
            builder: (context, playback, _) {
              final isCurrent = playback.url == message.audioUrl;
              final isPlaying = isCurrent && playback.isPlaying;

              // The player reports the real length once loaded; until then
              // fall back to the length measured while recording.
              final total = isCurrent && playback.duration > Duration.zero
                  ? playback.duration
                  : recorded;
              final position = isCurrent ? playback.position : Duration.zero;
              final played = _drag ??
                  (total.inMilliseconds == 0
                      ? 0.0
                      : (position.inMilliseconds / total.inMilliseconds)
                          .clamp(0.0, 1.0));
              final shown = _drag != null
                  ? total * _drag!
                  : isCurrent
                      ? position
                      : total;

              return Row(
                children: [
                  Material(
                    color: accentColor,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: _toggle,
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Center(
                          child: isCurrent && playback.isLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : PlayPauseIcon(
                                  playing: isPlaying,
                                  color: Colors.white,
                                  semanticLabel:
                                      isPlaying ? l10n.pause : l10n.play,
                                ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Tap or drag along the waveform to jump there.
                        LayoutBuilder(
                          builder: (context, box) => GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTapUp: (d) => _seek(
                                _fractionAt(d.localPosition, box.maxWidth)),
                            onHorizontalDragStart: (d) => setState(() => _drag =
                                _fractionAt(d.localPosition, box.maxWidth)),
                            onHorizontalDragUpdate: (d) => setState(() =>
                                _drag =
                                    _fractionAt(d.localPosition, box.maxWidth)),
                            onHorizontalDragEnd: (_) {
                              final to = _drag;
                              setState(() => _drag = null);
                              if (to != null) _seek(to);
                            },
                            onHorizontalDragCancel: () =>
                                setState(() => _drag = null),
                            child: SizedBox(
                              height: 30,
                              child: CustomPaint(
                                painter: _WavePainter(
                                  wave: _wave,
                                  played: played,
                                  color: accentColor,
                                  rest: accentColor.withAlpha(70),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              _format(shown),
                              style: text.bodySmall.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                                color: ink,
                              ),
                            ),
                            if (isCurrent) ...[
                              const SizedBox(width: 6),
                              _SpeedPill(color: accentColor),
                            ],
                            const Spacer(),
                            widget.meta,
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// "1×", "1.5×", "2×": a tap plays voice messages faster.
class _SpeedPill extends StatelessWidget {
  const _SpeedPill({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: VoicePlayer.instance.speed,
      builder: (context, speed, _) => Semantics(
        button: true,
        label: l10n.playbackSpeed,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            HapticFeedback.selectionClick();
            VoicePlayer.instance.cycleSpeed();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: color.withAlpha(40),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${speed == speed.roundToDouble() ? speed.toInt() : speed}×',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A voice message's waveform: rounded bars, the played part in full
/// color.
class _WavePainter extends CustomPainter {
  _WavePainter({
    required this.wave,
    required this.played,
    required this.color,
    required this.rest,
  });

  final List<int> wave;

  /// 0–1.
  final double played;
  final Color color;
  final Color rest;

  static const _bar = 3.0, _gap = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (wave.isEmpty || size.width <= 0) return;
    final count = ((size.width + _gap) / (_bar + _gap)).floor().clamp(1, 200);
    final step = size.width / count;
    final paint = Paint()..strokeCap = StrokeCap.round;
    for (var i = 0; i < count; i++) {
      // The wave stretched (or squeezed) to the bars there is room for.
      final from = i * wave.length / count;
      final to = ((i + 1) * wave.length / count).ceil().clamp(1, wave.length);
      var v = 0;
      for (var j = from.floor(); j < to; j++) {
        if (wave[j] > v) v = wave[j];
      }
      final h = (3 + (size.height - 3) * v / 31).clamp(3.0, size.height);
      final x = i * step + step / 2;
      paint
        ..color = (i + 0.5) / count <= played ? color : rest
        ..strokeWidth = _bar;
      canvas.drawLine(
        Offset(x, (size.height - h) / 2 + _bar / 2),
        Offset(x, (size.height + h) / 2 - _bar / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) =>
      old.played != played ||
      old.color != color ||
      old.rest != rest ||
      !identical(old.wave, wave);
}

/// Centered pill separating messages of different days.
class MessageDatePill extends StatelessWidget {
  const MessageDatePill({super.key, required this.date});

  final DateTime date;

  String _label(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final now = DateTime.now();
    final daysAgo = DateTime(now.year, now.month, now.day)
        .difference(DateTime(date.year, date.month, date.day))
        .inDays;

    if (daysAgo <= 0) return l10n.today;
    if (daysAgo == 1) return l10n.yesterday;
    if (date.year == now.year) return localizations.formatShortMonthDay(date);
    return localizations.formatShortDate(date);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;

    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            // Light on the chat's dark background, like the notches.
            color: Colors.white.withValues(alpha: 0.82),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            _label(context),
            style: context.textTheme.bodySmall.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

/// A concave curve flowing the first bubble of a group out into the side
/// it comes from, like the header's edge tabs.
class _Ear extends StatelessWidget {
  const _Ear({
    required this.show,
    this.below = false,
    required this.isMe,
    required this.color,
    required this.child,
  });

  static const size = 10.0;

  final bool show;

  /// At the bubble's bottom corner (a group) instead of its top.
  final bool below;
  final bool isMe;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!show) return child;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          top: below ? null : 0,
          bottom: below ? 0 : null,
          left: isMe ? null : -size,
          right: isMe ? -size : null,
          child: CustomPaint(
            size: const Size.square(size),
            painter: _EarPainter(color: color, isMe: isMe, below: below),
          ),
        ),
      ],
    );
  }
}

class _EarPainter extends CustomPainter {
  const _EarPainter({
    required this.color,
    required this.isMe,
    this.below = false,
  });

  final Color color;
  final bool isMe;
  final bool below;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    // Drawn for the left side: filled between the top edge, the bubble's
    // side and a curve bowing into the corner.
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(s, 0)
      ..lineTo(s, s)
      ..quadraticBezierTo(s, 0, 0, 0)
      ..close();
    if (isMe) {
      canvas
        ..translate(s, 0)
        ..scale(-1, 1);
    }
    // Mirrored top to bottom for a tail at the bubble's bottom corner.
    if (below) {
      canvas
        ..translate(0, s)
        ..scale(1, -1);
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_EarPainter old) =>
      old.color != color || old.isMe != isMe || old.below != below;
}

/// "Watch together" under a YouTube link: plays it for everyone in the
/// chat, in the notch.
class _WatchTogetherButton extends StatelessWidget {
  const _WatchTogetherButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => DialogButton(
        icon: AppIcons.youtube,
        label: l10n.watchTogether,
        kind: DialogButtonKind.primary,
        compact: true,
        color: const Color(0xFFFF0000),
        onPressed: onTap,
      );
}
