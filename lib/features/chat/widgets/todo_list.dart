import 'package:flutter/material.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/color_theme.dart';

/// The icon of the chat's to-do list in the notch's menu.
const todoIcon = Icons.checklist_rounded;
const todoColor = Color(0xFFF59E0B);

/// One item of a chat's to-do list.
class TodoItem {
  const TodoItem({required this.id, required this.text, required this.done});

  final String id;
  final String text;
  final bool done;

  /// The list in the chat's `todo` field, `[{id, text, done, by}]`.
  static List<TodoItem> listIn(Map<String, dynamic>? chat) => [
        for (final it in (chat?['todo'] as List? ?? const []))
          if (it is Map && it['id'] is String)
            TodoItem(
              id: it['id'] as String,
              text: '${it['text'] ?? ''}',
              done: it['done'] == true,
            ),
      ];
}

/// Changes a chat's to-do list one item at a time; the server applies it
/// to the list as it is then, so members editing at once don't clash.
abstract final class TodoStore {
  static Future<void> _op(String chat, Map<String, dynamic> op) =>
      ApiClient.instance.post('/v1/chats/${chat.toUpperCase()}/todo', op);

  static Future<void> add(String chat, String text) => _op(chat, {'add': text});

  static Future<void> setDone(String chat, String id, bool done) =>
      _op(chat, {'id': id, 'done': done});

  static Future<void> remove(String chat, String id) =>
      _op(chat, {'id': id, 'remove': true});
}

/// The chat's shared to-do list in the pulled-down notch: tick an item,
/// remove it, or add one in the field below. Changes show at once and are
/// put right by the server's copy when it comes.
class TodoPanel extends StatefulWidget {
  const TodoPanel({
    super.key,
    required this.chatCode,
    required this.chat,
    required this.width,
  });

  final String chatCode;

  /// The chat as last loaded, with its `todo`.
  final Map<String, dynamic>? chat;
  final double width;

  @override
  State<TodoPanel> createState() => _TodoPanelState();
}

class _TodoPanelState extends State<TodoPanel> {
  late List<TodoItem> _items = TodoItem.listIn(widget.chat);
  final _field = TextEditingController();
  int _localIds = 0;

  @override
  void didUpdateWidget(TodoPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.chat?['todo'], widget.chat?['todo'])) {
      _items = TodoItem.listIn(widget.chat);
    }
  }

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  /// Shows [change] at once and sends [send]; on failure goes back to the
  /// server's list and says so.
  Future<void> _apply(
    List<TodoItem> Function(List<TodoItem>) change,
    Future<void> Function() send,
  ) async {
    setState(() => _items = change(_items));
    try {
      await send();
    } catch (e) {
      debugPrint('Changing the to-do list failed: $e');
      if (!mounted) return;
      setState(() => _items = TodoItem.listIn(widget.chat));
      showToast(l10n.todoFailed, kind: ToastKind.error);
    }
  }

  void _add() {
    final text = _field.text.trim();
    if (text.isEmpty) return;
    _field.clear();
    final local = TodoItem(id: 'local-${_localIds++}', text: text, done: false);
    _apply((l) => [...l, local], () => TodoStore.add(widget.chatCode, text));
  }

  void _toggle(TodoItem item) {
    // Not on the server yet: wait for it.
    if (item.id.startsWith('local-')) return;
    _apply(
      (l) => [
        for (final it in l)
          it.id == item.id
              ? TodoItem(id: it.id, text: it.text, done: !it.done)
              : it,
      ],
      () => TodoStore.setDone(widget.chatCode, item.id, !item.done),
    );
  }

  void _remove(TodoItem item) {
    if (item.id.startsWith('local-')) return;
    _apply(
      (l) => [
        for (final it in l)
          if (it.id != item.id) it
      ],
      () => TodoStore.remove(widget.chatCode, item.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    return Padding(
      // A little in from the sides, the same for the list and the field.
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 0),
      child: SizedBox(
        width: widget.width - 12,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  l10n.todoEmpty,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: colors.textSecondary),
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [for (final it in _items) _row(it, colors)],
                ),
              ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _field,
                    maxLength: 200,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _add(),
                    style: TextStyle(fontSize: 14, color: colors.textPrimary),
                    decoration: InputDecoration(
                      isDense: true,
                      counterText: '',
                      hintText: l10n.todoHint,
                      hintStyle: TextStyle(
                        fontSize: 14,
                        color: colors.textSecondary,
                      ),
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
          ],
        ),
      ),
    );
  }

  Widget _row(TodoItem item, ColorTheme colors) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _toggle(item),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(
              item.done
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 20,
              color: item.done ? todoColor : colors.textSecondary,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                item.text,
                style: TextStyle(
                  fontSize: 14,
                  color: item.done ? colors.textSecondary : colors.textPrimary,
                  decoration: item.done ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _remove(item),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 6, 0, 6),
                child: Icon(
                  AppIcons.close,
                  size: 14,
                  color: colors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
