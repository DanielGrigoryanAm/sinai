import 'package:flutter/material.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/api/current_user.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/color_theme.dart';

/// The poll's icon and color in the notch's menu.
const pollIcon = Icons.poll_rounded;
const pollColor = Color(0xFFE11D74);

/// A chat's current poll, from its `poll` field.
class ChatPoll {
  const ChatPoll({
    required this.id,
    required this.question,
    required this.options,
    required this.votes,
    required this.by,
  });

  final String id;
  final String question;
  final List<String> options;

  /// User id → the option they voted for.
  final Map<String, int> votes;

  /// Who started it.
  final String by;

  static ChatPoll? fromChat(Map<String, dynamic>? chat) {
    final p = chat?['poll'];
    if (p is! Map || p['id'] is! String) return null;
    return ChatPoll(
      id: p['id'] as String,
      question: '${p['question'] ?? ''}',
      options: [for (final o in (p['options'] as List? ?? const [])) '$o'],
      votes: {
        for (final e in ((p['votes'] as Map?) ?? const {}).entries)
          if (e.value is num) '${e.key}': (e.value as num).toInt(),
      },
      by: '${p['by'] ?? ''}',
    );
  }

  /// The poll waits on the current user: someone else started it and
  /// they haven't voted. The notch hops to say so.
  static bool waitsOnMe(Map<String, dynamic>? chat) {
    final poll = fromChat(chat);
    final me = currentUserId();
    return poll != null &&
        me != null &&
        poll.by != me &&
        !poll.votes.containsKey(me);
  }
}

/// Starts, votes in and ends a chat's poll; the server applies votes one
/// by one, so members voting at once all count.
abstract final class PollStore {
  static String _path(String chat) => '/v1/chats/${chat.toUpperCase()}/poll';

  static Future<void> start(
          String chat, String question, List<String> options) =>
      ApiClient.instance
          .post(_path(chat), {'question': question, 'options': options});

  /// Votes for [option], or takes the vote back when null.
  static Future<void> vote(String chat, String pollId, int? option) =>
      ApiClient.instance
          .put('${_path(chat)}/vote', {'id': pollId, 'option': option});

  static Future<void> end(String chat) =>
      ApiClient.instance.delete(_path(chat));
}

/// The chat's poll in the notch's menu: its options with the votes and
/// who cast them (tap one to vote, again to take it back), or, with no
/// poll or when making a new one, a question and options to start one.
class PollPanel extends StatefulWidget {
  const PollPanel({
    super.key,
    required this.chatCode,
    required this.chat,
    required this.width,
  });

  final String chatCode;

  /// The chat as last loaded, with its `poll` and `members`.
  final Map<String, dynamic>? chat;
  final double width;

  @override
  State<PollPanel> createState() => _PollPanelState();
}

class _PollPanelState extends State<PollPanel> {
  static const _maxOptions = 6;

  /// Making a new poll in place of the current one.
  bool _making = false;
  bool _busy = false;

  /// The vote shown until the server's copy comes: option, or -1 for
  /// none; null shows the server's.
  int? _myVote;
  String? _myVoteIn;

  final _question = TextEditingController();
  final _options = [TextEditingController(), TextEditingController()];

  @override
  void didUpdateWidget(PollPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.chat?['poll'], widget.chat?['poll'])) {
      _myVote = null;
    }
  }

  @override
  void dispose() {
    _question.dispose();
    for (final c in _options) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _run(Future<void> Function() call) async {
    setState(() => _busy = true);
    try {
      await call();
    } catch (e) {
      debugPrint('Poll failed: $e');
      if (mounted) {
        setState(() => _myVote = null);
        showToast(l10n.pollFailed, kind: ToastKind.error);
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  void _start() {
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
    _run(() async {
      await PollStore.start(widget.chatCode, question, options);
      if (!mounted) return;
      _question.clear();
      for (final c in _options) {
        c.clear();
      }
      setState(() => _making = false);
    });
  }

  void _vote(ChatPoll poll, int option, int? current) {
    final next = current == option ? null : option;
    setState(() {
      _myVote = next ?? -1;
      _myVoteIn = poll.id;
    });
    _run(() => PollStore.vote(widget.chatCode, poll.id, next));
  }

  @override
  Widget build(BuildContext context) {
    final poll = ChatPoll.fromChat(widget.chat);
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 0),
      child: SizedBox(
        width: widget.width - 12,
        child: poll == null || _making ? _form(poll != null) : _poll(poll),
      ),
    );
  }

  Widget _poll(ChatPoll poll) {
    final colors = context.colorTheme;
    final me = currentUserId() ?? '';
    final votes = Map<String, int>.of(poll.votes);
    if (_myVote != null && _myVoteIn == poll.id) {
      if (_myVote! < 0) {
        votes.remove(me);
      } else {
        votes[me] = _myVote!;
      }
    }
    final mine = votes[me];
    final total = votes.length;
    final members = (widget.chat?['members'] as Map?) ?? const {};
    String nameOf(String id) =>
        id == me ? l10n.you : '${(members[id] as Map?)?['name'] ?? ''}'.trim();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          poll.question,
          style: TextStyle(
            fontSize: 14,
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
            names: [
              for (final e in votes.entries)
                if (e.value == i) nameOf(e.key),
            ].where((n) => n.isNotEmpty).join(', '),
            onTap: _busy ? null : () => _vote(poll, i, mine),
          ),
        const SizedBox(height: 4),
        // The count on its own line: in some languages it is long.
        Text(
          l10n.pollVotes(total),
          style: TextStyle(fontSize: 12, color: colors.textSecondary),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            _textButton(l10n.pollNew, colors.secondary, () {
              setState(() => _making = true);
            }),
            const SizedBox(width: 16),
            _textButton(
              l10n.pollEnd,
              const Color(0xFFDC2626),
              _busy ? null : () => _run(() => PollStore.end(widget.chatCode)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _option({
    required String text,
    required int count,
    required int total,
    required bool mine,
    required String names,
    required VoidCallback? onTap,
  }) {
    final colors = context.colorTheme;
    final share = total == 0 ? 0.0 : count / total;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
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
            if (names.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 2, 10, 0),
                child: Text(
                  names,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: colors.textSecondary),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _textButton(String label, Color color, VoidCallback? onTap) =>
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: onTap == null ? color.withAlpha(110) : color,
            ),
          ),
        ),
      );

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

  /// A question and 2–6 options; [replacing] when a poll is on, so it can
  /// be called off.
  Widget _form(bool replacing) {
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
    final start = _textButton(l10n.pollStart, pollColor, _busy ? null : _start);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _field(_question, l10n.pollQuestion, 200),
        for (var i = 0; i < _options.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: _field(_options[i], l10n.pollOption(i + 1), 100),
          ),
        // With Cancel too the three don't fit one line of the notch, so
        // "Add option" gets a line of its own.
        if (replacing) ...[
          if (_options.length < _maxOptions)
            Align(alignment: Alignment.centerLeft, child: addOption),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _textButton(
                l10n.cancel,
                colors.textSecondary,
                () => setState(() => _making = false),
              ),
              const SizedBox(width: 12),
              start,
            ],
          ),
        ] else
          Row(
            children: [
              if (_options.length < _maxOptions) addOption,
              const Spacer(),
              start,
            ],
          ),
      ],
    );
  }
}
