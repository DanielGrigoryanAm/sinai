import 'package:flutter/material.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/features/chat/models/chat_message_model.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/color_theme.dart';

/// The icon of the to-do list in the notch's menu.
const todoIcon = Icons.checklist_rounded;
const todoColor = Color(0xFFF59E0B);

/// Sends to-do lists into a chat as messages and ticks their items; the
/// server ticks one item at a time, so members ticking at once don't
/// clash.
abstract final class TodoStore {
  static String _path(String chat) =>
      '/v1/chats/${chat.toUpperCase()}/messages';

  /// Sends a list; it comes back into the chat as a new message.
  static Future<void> send(String chat, String title, List<String> items) =>
      ApiClient.instance.post(_path(chat), {
        'todo': {'title': title, 'items': items},
      });

  /// Marks item [index] of the list [messageId] done or not.
  static Future<void> tick(
          String chat, String messageId, int index, bool done) =>
      ApiClient.instance
          .put('${_path(chat)}/$messageId/todo/$index', {'done': done});
}

/// The notch's form for a new to-do list: an optional title, and items
/// added one by one in the field below. Send puts the list into the chat
/// as a message and empties the form.
class TodoPanel extends StatefulWidget {
  const TodoPanel({super.key, required this.chatCode, required this.width});

  final String chatCode;
  final double width;

  @override
  State<TodoPanel> createState() => _TodoPanelState();
}

class _TodoPanelState extends State<TodoPanel> {
  static const _maxItems = 30;

  final _title = TextEditingController();
  final _field = TextEditingController();
  final _fieldFocus = FocusNode();
  final _items = <String>[];
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _field.dispose();
    _fieldFocus.dispose();
    super.dispose();
  }

  /// Puts what the field says on the list; the field stays focused for
  /// the next one.
  void _add() {
    final text = _field.text.trim();
    if (text.isEmpty || _items.length >= _maxItems) return;
    setState(() => _items.add(text));
    _field.clear();
    _fieldFocus.requestFocus();
  }

  Future<void> _send() async {
    // What is still in the field goes too.
    final items = [..._items, if (_field.text.trim().isNotEmpty) _field.text];
    if (items.isEmpty) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _busy = true);
    try {
      await TodoStore.send(widget.chatCode, _title.text.trim(), items);
      if (!mounted) return;
      // Sent: the form starts over.
      _title.clear();
      _field.clear();
      _items.clear();
    } catch (e) {
      debugPrint('Sending the to-do list failed: $e');
      if (mounted) showToast(l10n.todoFailed, kind: ToastKind.error);
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final canSend = _items.isNotEmpty || _field.text.trim().isNotEmpty;
    return Padding(
      // A little in from the sides, the same for the list and the field.
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 0),
      child: SizedBox(
        width: widget.width - 12,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _input(_title, l10n.todoTitle, 100, colors),
            if (_items.isNotEmpty)
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 180),
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(top: 6),
                  children: [
                    for (var i = 0; i < _items.length; i++) _row(i, colors),
                  ],
                ),
              ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: _input(
                    _field,
                    l10n.todoHint,
                    200,
                    colors,
                    focus: _fieldFocus,
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _add,
                  child: Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: todoColor.withAlpha(32),
                    ),
                    child:
                        const Icon(AppIcons.plus, size: 18, color: todoColor),
                  ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _busy || !canSend ? null : _send,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    l10n.send,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _busy || !canSend
                          ? todoColor.withAlpha(110)
                          : todoColor,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input(
    TextEditingController controller,
    String hint,
    int max,
    ColorTheme colors, {
    FocusNode? focus,
    ValueChanged<String>? onSubmitted,
  }) {
    return TextField(
      controller: controller,
      focusNode: focus,
      maxLength: max,
      textInputAction:
          onSubmitted == null ? TextInputAction.next : TextInputAction.done,
      onSubmitted: onSubmitted,
      // Send lights up as soon as there is something to send.
      onChanged: (_) => setState(() {}),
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

  /// An item added so far, with a cross to take it off.
  Widget _row(int i, ColorTheme colors) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            Icons.radio_button_unchecked_rounded,
            size: 20,
            color: colors.textSecondary,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              _items[i],
              style: TextStyle(fontSize: 14, color: colors.textPrimary),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _items.removeAt(i)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 2, 6),
              child:
                  Icon(AppIcons.close, size: 14, color: colors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

/// A to-do list in the chat: its title and items; any member taps an item
/// to tick it off or back.
class TodoBubble extends StatefulWidget {
  const TodoBubble({
    super.key,
    required this.todo,
    required this.color,
    required this.radius,
    required this.meta,
    this.onTick,
  });

  final MessageTodo todo;
  final Color color;
  final BorderRadius radius;

  /// The time (and ticks) under the list.
  final Widget meta;

  /// Marks an item done or not; null while the list can't be ticked yet
  /// (still sending).
  final Future<void> Function(int index, bool done)? onTick;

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
