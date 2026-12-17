import 'package:flutter/material.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/features/chat/models/chat_message_model.dart';
import 'package:sinai/features/chat/widgets/lines_sheet.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/color_theme.dart';

/// The to-do list's icon and color in the paperclip's menu.
const todoIcon = Icons.checklist_rounded;
const todoColor = Color(0xFFF59E0B);

/// Sends to-do lists into a chat as messages, ticks and edits them; the
/// server gets one tick, or only what changed, at a time, so members doing
/// it at once don't clash.
abstract final class TodoStore {
  static String _path(String chat) =>
      '/v1/chats/${chat.toUpperCase()}/messages';

  /// Sends a list; it comes back into the chat as a new message.
  static Future<void> send(
    String chat,
    String title,
    List<String> items, {
    String? replyTo,
  }) =>
      ApiClient.instance.post(_path(chat), {
        'todo': {'title': title, 'items': items},
        if (replyTo != null) 'replyTo': replyTo,
      });

  /// Marks item [index] of the list [messageId] done or not. [text] is the
  /// item's: should the list have changed, the server won't tick another.
  static Future<void> tick(
    String chat,
    String messageId,
    int index,
    bool done,
    String text,
  ) =>
      ApiClient.instance.put(
        '${_path(chat)}/$messageId/todo/$index',
        {'done': done, 'text': text},
      );

  /// Turns the list [messageId], [was] when it was opened, into [title]
  /// and [lines]. Only the differences are sent: what others changed
  /// meanwhile stays.
  static Future<void> edit(
    String chat,
    String messageId,
    MessageTodo was,
    String title,
    List<SheetLine> lines,
  ) async {
    final kept = {for (final l in lines) l.origin};
    final change = [
      for (final l in lines)
        if (l.origin case final i? when was.items[i].text != l.text)
          {'index': i, 'was': was.items[i].text, 'text': l.text},
    ];
    final remove = [
      for (final (i, it) in was.items.indexed)
        if (!kept.contains(i)) {'index': i, 'was': it.text},
    ];
    final add = [
      for (final l in lines)
        if (l.origin == null) l.text,
    ];
    final renamed = title != was.title;
    if (!renamed && change.isEmpty && remove.isEmpty && add.isEmpty) return;
    await ApiClient.instance.patch('${_path(chat)}/$messageId/todo', {
      if (renamed) 'title': title,
      'change': change,
      'remove': remove,
      'add': add,
    });
  }
}

/// Opens the sheet for a new to-do list (the paperclip); sent, it becomes a
/// message in the chat, an answer to [replyTo] when set.
Future<void> newTodo(
  BuildContext context,
  String chatCode, {
  String? replyTo,
  VoidCallback? onSent,
}) =>
    LinesSheet.open(
      context,
      _todoSheet(
        action: l10n.send,
        draftKey: 'todo $chatCode',
        onDone: (title, lines) async {
          await TodoStore.send(
            chatCode,
            title,
            [for (final l in lines) l.text],
            replyTo: replyTo,
          );
          onSent?.call();
        },
      ),
    );

/// Opens the list [messageId] in the same sheet, to change its title and
/// items; any member of the chat may.
Future<void> editTodo(
  BuildContext context,
  String chatCode,
  String messageId,
  MessageTodo todo,
) =>
    LinesSheet.open(
      context,
      _todoSheet(
        action: l10n.save,
        title: todo.title,
        lines: [
          for (final (i, it) in todo.items.indexed)
            (text: it.text, origin: i, done: it.done),
        ],
        onDone: (title, lines) =>
            TodoStore.edit(chatCode, messageId, todo, title, lines),
      ),
    );

LinesSheet _todoSheet({
  required String action,
  required Future<void> Function(String title, List<SheetLine> lines) onDone,
  String title = '',
  List<SheetLine> lines = const [],
  String? draftKey,
}) =>
    LinesSheet(
      icon: todoIcon,
      color: todoColor,
      name: l10n.todoList,
      titleHint: l10n.todoTitle,
      titleMax: 100,
      lineHint: (_) => l10n.todoHint,
      lineMax: 200,
      maxLines: 30,
      failed: l10n.todoFailed,
      action: action,
      title: title,
      lines: lines,
      draftKey: draftKey,
      onDone: onDone,
    );

/// A to-do list in the chat: its title and items; any member taps an item
/// to tick it off or back, or the pencil to change the list.
class TodoBubble extends StatefulWidget {
  const TodoBubble({
    super.key,
    required this.todo,
    required this.color,
    required this.radius,
    required this.meta,
    this.onTick,
    this.onEdit,
  });

  final MessageTodo todo;
  final Color color;
  final BorderRadius radius;

  /// The time (and ticks) under the list.
  final Widget meta;

  /// Marks an item done or not; null while the list can't be ticked yet
  /// (still sending).
  final Future<void> Function(int index, bool done)? onTick;

  /// Opens the list for editing; null while it can't be.
  final VoidCallback? onEdit;

  static const width = 260.0;

  @override
  State<TodoBubble> createState() => _TodoBubbleState();
}

class _TodoBubbleState extends State<TodoBubble> {
  /// Ticks shown until the server's copy comes, by item.
  final _shown = <int, bool>{};

  @override
  void didUpdateWidget(TodoBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.todo != widget.todo) _shown.clear();
  }

  Future<void> _tick(int index, bool done) async {
    final tick = widget.onTick;
    if (tick == null) return;
    setState(() => _shown[index] = done);
    try {
      await tick(index, done);
    } catch (e) {
      debugPrint('Ticking failed: $e');
      if (!mounted) return;
      setState(() => _shown.remove(index));
      showToast(l10n.todoFailed, kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final todo = widget.todo;
    final done = [
      for (var i = 0; i < todo.items.length; i++)
        _shown[i] ?? todo.items[i].done,
    ];

    return Container(
      width: TodoBubble.width,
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
              const Icon(todoIcon, size: 16, color: todoColor),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  l10n.todoList,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: todoColor,
                  ),
                ),
              ),
              Text(
                '${done.where((d) => d).length}/${done.length}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colors.textSecondary,
                ),
              ),
              if (widget.onEdit != null)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.onEdit,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 0, 4),
                    child: Icon(
                      AppIcons.edit,
                      size: 15,
                      color: todoColor,
                      semanticLabel: l10n.edit,
                    ),
                  ),
                ),
            ],
          ),
          if (todo.title.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              todo.title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
          ],
          const SizedBox(height: 4),
          for (var i = 0; i < todo.items.length; i++)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onTick == null ? null : () => _tick(i, !done[i]),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      done[i]
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 20,
                      color: done[i] ? todoColor : colors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        todo.items[i].text,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.4,
                          color: done[i]
                              ? colors.textSecondary
                              : colors.textPrimary,
                          decoration:
                              done[i] ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Align(alignment: Alignment.centerRight, child: widget.meta),
        ],
      ),
    );
  }
}
