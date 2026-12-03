import 'package:flutter/material.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/api/current_user.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/features/chat/models/chat_message_model.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/color_theme.dart';

/// The poll's icon and color in the notch's menu.
const pollIcon = Icons.poll_rounded;
const pollColor = Color(0xFFE11D74);

/// Sends polls into a chat as messages and votes in them; the server
/// applies votes one by one, so members voting at once all count.
abstract final class PollStore {
  static String _path(String chat) =>
      '/v1/chats/${chat.toUpperCase()}/messages';

  /// Sends a poll; it comes back into the chat as a new message.
  static Future<void> send(
          String chat, String question, List<String> options) =>
      ApiClient.instance.post(_path(chat), {
        'poll': {'question': question, 'options': options},
      });

  /// Votes for [option] in the poll [messageId], or takes the vote back
  /// when null.
  static Future<void> vote(String chat, String messageId, int? option) =>
      ApiClient.instance
          .put('${_path(chat)}/$messageId/vote', {'option': option});
}

/// The notch's form for a new poll: a question and 2–6 options. Start
/// sends it into the chat as a message and empties the form.
class PollPanel extends StatefulWidget {
  const PollPanel({super.key, required this.chatCode, required this.width});

  final String chatCode;
  final double width;

  @override
  State<PollPanel> createState() => _PollPanelState();
}

class _PollPanelState extends State<PollPanel> {
  static const _maxOptions = 6;

  bool _busy = false;

  final _question = TextEditingController();
  final _options = [TextEditingController(), TextEditingController()];

  @override
  void dispose() {
    _question.dispose();
    for (final c in _options) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _start() async {
    final question = _question.text.trim();
    final options = [
      for (final c in _options)
        if (c.text.trim().isNotEmpty) c.text.trim(),
    ];
    if (question.isEmpty || options.length < 2) {
      showToast(l10n.pollNeedsMore);
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _busy = true);
    try {
      await PollStore.send(widget.chatCode, question, options);
      if (!mounted) return;
      // Sent: the form starts over, with two empty options.
      _question.clear();
      for (final c in _options.skip(2)) {
        c.dispose();
      }
      _options.removeRange(2, _options.length);
      for (final c in _options) {
        c.clear();
      }
    } catch (e) {
      debugPrint('Poll failed: $e');
      if (mounted) showToast(l10n.pollFailed, kind: ToastKind.error);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final addOption = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _options.add(TextEditingController())),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.plus, size: 14, color: colors.secondary),
            const SizedBox(width: 4),
            Text(
              l10n.pollAddOption,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: colors.secondary,
              ),
            ),
          ],
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 0),
      child: SizedBox(
        width: widget.width - 12,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _field(_question, l10n.pollQuestion, 200),
            for (var i = 0; i < _options.length; i++)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: _field(_options[i], l10n.pollOption(i + 1), 100),
              ),
            Row(
              children: [
                if (_options.length < _maxOptions) addOption,
                const Spacer(),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _busy ? null : _start,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      l10n.pollStart,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _busy ? pollColor.withAlpha(110) : pollColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController controller, String hint, int max) {
    final colors = context.colorTheme;
    return TextField(
      controller: controller,
      maxLength: max,
      textInputAction: TextInputAction.next,
      style: TextStyle(fontSize: 14, color: colors.textPrimary),
      decoration: InputDecoration(
        isDense: true,
        counterText: '',
        hintText: hint,
        hintStyle: TextStyle(fontSize: 14, color: colors.textSecondary),
        filled: true,
        // Seen on the notch's white.
        fillColor: Colors.black.withAlpha(10),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(19),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

/// A poll in the chat: the question, its options with the share of the
/// votes; tap one to vote, again to take the vote back.
class PollBubble extends StatefulWidget {
  const PollBubble({
    super.key,
    required this.poll,
    required this.color,
    required this.radius,
    required this.meta,
    this.onVote,
  });

  final MessagePoll poll;
  final Color color;
  final BorderRadius radius;

  /// The time (and ticks) under the poll.
  final Widget meta;

  /// Votes for an option, or takes the vote back with null; null while
  /// the poll can't be voted in yet (still sending).
  final Future<void> Function(int? option)? onVote;

  static const width = 260.0;

  @override
  State<PollBubble> createState() => _PollBubbleState();
}

class _PollBubbleState extends State<PollBubble> {
  /// The vote shown until the server's copy comes: option, or -1 for
  /// none; null shows the server's.
  int? _myVote;

  @override
  void didUpdateWidget(PollBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.poll != widget.poll) _myVote = null;
  }

  Future<void> _vote(int option, int? current) async {
    final vote = widget.onVote;
    if (vote == null) return;
    final next = current == option ? null : option;
    setState(() => _myVote = next ?? -1);
    try {
      await vote(next);
    } catch (e) {
      debugPrint('Vote failed: $e');
      if (!mounted) return;
      setState(() => _myVote = null);
      showToast(l10n.pollFailed, kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final poll = widget.poll;
    final me = currentUserId() ?? '';
    final votes = Map<String, int>.of(poll.votes);
    if (_myVote case final v?) {
      if (v < 0) {
        votes.remove(me);
      } else {
        votes[me] = v;
      }
    }
    final mine = votes[me];
    final total = votes.length;

    return Container(
      width: PollBubble.width,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: widget.radius,
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(pollIcon, size: 16, color: pollColor),
              const SizedBox(width: 4),
              Text(
                l10n.poll,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: pollColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            poll.question,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < poll.options.length; i++)
            _option(
              text: poll.options[i],
              count: votes.values.where((v) => v == i).length,
              total: total,
              mine: mine == i,
              onTap: widget.onVote == null ? null : () => _vote(i, mine),
            ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  l10n.pollVotes(total),
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
              ),
              widget.meta,
            ],
          ),
        ],
      ),
    );
  }

  Widget _option({
    required String text,
    required int count,
    required int total,
    required bool mine,
    required VoidCallback? onTap,
  }) {
    final colors = context.colorTheme;
    final share = total == 0 ? 0.0 : count / total;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            children: [
              Positioned.fill(
                child: ColoredBox(color: Colors.black.withAlpha(10)),
              ),
              // The share of the votes, growing as they come.
              Positioned.fill(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: share),
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: value,
                    child: ColoredBox(
                      color: pollColor.withAlpha(mine ? 70 : 35),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Icon(
                      mine
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 18,
                      color: mine ? pollColor : colors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        text,
                        style: TextStyle(
                          fontSize: 14,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                      ),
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
