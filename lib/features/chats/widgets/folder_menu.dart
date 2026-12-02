import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sinai/common/chat_avatar.dart';
import 'package:sinai/common/confirm_dialog.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/features/chat/widgets/notch_menu.dart';
import 'package:sinai/features/chats/folders.dart';
import 'package:sinai/features/chats/models/chat_summary.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';

/// The folders in the chats list's notch: the main list first, the
/// user's folders, then + to make one, in lines of four and three by
/// turns as in a chat's notch. A tap shows a folder's chats; a long
/// press picks a folder up to move it (the others shake), or, let go
/// where it was, opens it for changing. + and a folder's changing open
/// an editor right here: name, icon, colour and the chats in it.
class FolderMenu extends StatefulWidget {
  const FolderMenu({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.chats,
    required this.onWide,
    required this.onClose,
    this.createWith,
  });

  /// The folder shown; null is the main list.
  final String? selected;
  final ValueChanged<String?> onSelect;

  /// All the user's chats: for unread counts and the editor's list.
  final List<ChatSummary> chats;

  /// The editor is open and wants the notch's whole width.
  final ValueChanged<bool> onWide;

  /// Cancel in the editor: the notch folds.
  final VoidCallback onClose;

  /// Opens the editor at once for a new folder with this chat in it.
  final String? createWith;

  @override
  State<FolderMenu> createState() => _FolderMenuState();
}

class _FolderMenuState extends State<FolderMenu>
    with SingleTickerProviderStateMixin {
  final _store = FolderStore.instance;

  /// The folder being made or changed; null shows the icons.
  ChatFolder? _editing;
  bool _isNew = false;
  Set<String> _preselected = const {};

  /// The folders' order while one is carried.
  List<String>? _order;
  String? _carried;
  bool _reordered = false;

  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );

  static const _gap = 6.0;
  static const _lineWidth = 4 * NotchMenuIcon.size + 3 * _gap;
  static const _threeInset = (NotchMenuIcon.size + _gap) / 2;

  @override
  void initState() {
    super.initState();
    _store.folders.addListener(_changed);
    final code = widget.createWith;
    if (code != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _create(preselect: {code});
      });
    }
  }

  @override
  void dispose() {
    _store.folders.removeListener(_changed);
    _shake.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  void _create({Set<String> preselect = const {}}) {
    HapticFeedback.selectionClick();
    final used = {for (final f in _store.folders.value) f.color};
    setState(() {
      _isNew = true;
      _preselected = preselect;
      _editing = ChatFolder(
        id: '',
        name: '',
        icon: 'work',
        color: folderColors.firstWhere((c) => !used.contains(c),
            orElse: () => folderColors.first),
      );
    });
    widget.onWide(true);
  }

  void _edit(ChatFolder f) {
    setState(() {
      _isNew = false;
      _preselected = const {};
      _editing = f;
    });
    widget.onWide(true);
  }

  void _closeEditor() {
    setState(() => _editing = null);
    widget.onWide(false);
  }

  // Moving folders: picked up by a long press, dropped on another's place.

  void _pickUp(String id) {
    HapticFeedback.mediumImpact();
    setState(() {
      _carried = id;
      _reordered = false;
      _order = [for (final f in _store.folders.value) f.id];
    });
    _shake.repeat();
  }

  void _over(String target) {
    final order = _order;
    final carried = _carried;
    if (order == null || carried == null || carried == target) return;
    final next = [...order]..remove(carried);
    next.insert(order.indexOf(target), carried);
    HapticFeedback.selectionClick();
    setState(() {
      _order = next;
      _reordered = true;
    });
  }

  /// Let go: a moved folder keeps its new place; one let go where it
  /// was opens for changing.
  void _drop() {
    final carried = _carried;
    final order = _order;
    _shake
      ..stop()
      ..value = 0;
    setState(() {
      _carried = null;
      _order = null;
    });
    if (carried == null) return;
    if (_reordered && order != null) {
      _store.order(order).catchError(
          (_) => showToast(l10n.folderFailed, kind: ToastKind.error));
    } else if (_store.byId(carried) case final f?) {
      _edit(f);
    }
  }

  List<ChatFolder> get _folders {
    final order = _order;
    final all = _store.folders.value;
    if (order == null) return all;
    final byId = {for (final f in all) f.id: f};
    return [
      for (final id in order)
        if (byId[id] != null) byId[id]!,
    ];
  }

  /// Unread messages in each folder; null is the main list.
  Map<String?, int> get _unread {
    final counts = <String?, int>{};
    for (final c in widget.chats) {
      final n = c.unreadCount ?? 0;
      if (n == 0) continue;
      final f = _store.folderOf(c);
      counts[f] = (counts[f] ?? 0) + n;
    }
    return counts;
  }

  Widget _badged(Widget icon, int count) {
    if (count == 0) return icon;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        icon,
        Positioned(
          top: -3,
          right: -5,
          child: IgnorePointer(
            child: Container(
              constraints: const BoxConstraints(minWidth: 17),
              height: 17,
              padding: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: context.colorTheme.secondary,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Text(
                count > 99 ? '99+' : '$count',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _folderIcon(ChatFolder f, int index, int unread) {
    final carried = _carried == f.id;
    final icon = NotchMenuIcon(
      icon: f.iconData,
      label: f.name,
      color: f.color,
      selected: widget.selected == f.id,
      onTap: () => widget.onSelect(f.id),
    );
    final shaking = AnimatedBuilder(
      animation: _shake,
      builder: (context, child) {
        if (_carried == null || carried) return child!;
        final t = _shake.value * 2 * math.pi + index * 1.3;
        return Transform.translate(
          offset: Offset(0, 1.2 * math.sin(2 * t)),
          child: Transform.rotate(angle: 0.09 * math.sin(t), child: child),
        );
      },
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: carried ? 0.2 : 1,
        child: IgnorePointer(
          ignoring: _carried != null,
          child: _badged(icon, unread),
        ),
      ),
    );
    return DragTarget<String>(
      key: ValueKey(f.id),
      onWillAcceptWithDetails: (_) {
        _over(f.id);
        return true;
      },
      builder: (context, _, __) => LongPressDraggable<String>(
        data: f.id,
        delay: const Duration(milliseconds: 350),
        hapticFeedbackOnStart: false,
        onDragStarted: () => _pickUp(f.id),
        onDragEnd: (_) => _drop(),
        onDraggableCanceled: (_, __) => _drop(),
        feedback: Transform.scale(
          scale: 1.3,
          child: Material(
            type: MaterialType.transparency,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x55000000),
                    blurRadius: 14,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: IgnorePointer(child: icon),
            ),
          ),
        ),
        child: shaking,
      ),
    );
  }

  Widget _line(List<Widget> icons, int slots) => SizedBox(
        width: _lineWidth,
        child: Padding(
          padding: EdgeInsets.only(left: slots == 3 ? _threeInset : 0),
          child: Row(spacing: _gap, children: icons),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final editing = _editing;
    return AnimatedSize(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: editing != null
          ? _FolderEditor(
              key: ValueKey(editing.id),
              folder: editing,
              isNew: _isNew,
              preselected: _preselected,
              chats: widget.chats,
              onClose: () {
                _closeEditor();
                widget.onClose();
              },
              onSaved: (id) {
                _closeEditor();
                if (id != null) widget.onSelect(id);
              },
              onDeleted: (id) {
                _closeEditor();
                if (widget.selected == id) widget.onSelect(null);
              },
            )
          : _icons(context),
    );
  }

  Widget _icons(BuildContext context) {
    final unread = _unread;
    final folders = _folders;
    final items = <Widget>[
      _badged(
        NotchMenuIcon(
          icon: Icons.forum_rounded,
          label: l10n.folderMain,
          color: context.colorTheme.secondary,
          selected: widget.selected == null,
          onTap: () => widget.onSelect(null),
        ),
        // The main list shows its own; inside a folder, what waits there.
        widget.selected == null ? 0 : unread[null] ?? 0,
      ),
      for (final (i, f) in folders.indexed)
        _folderIcon(f, i, unread[f.id] ?? 0),
      NotchMenuIcon(
        icon: Icons.add_rounded,
        label: l10n.newFolder,
        color: const Color(0xFF8A8A8A),
        onTap: _create,
      ),
    ];
    final lines = <Widget>[];
    for (var i = 0, line = 0; i < items.length; line++) {
      final slots = line.isEven ? 4 : 3;
      final take = items.skip(i).take(slots).toList();
      i += take.length;
      lines.add(Padding(
        padding: EdgeInsets.only(top: line == 0 ? 0 : _gap),
        // A single line not full is centred, like the notch.
        child: line == 0 && i >= items.length
            ? Row(mainAxisSize: MainAxisSize.min, spacing: _gap, children: take)
            : _line(take, slots),
      ));
    }
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...lines,
          if (folders.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                l10n.newFolder,
                style: context.textTheme.bodySmall.copyWith(
                  fontSize: 12,
                  color: context.colorTheme.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Makes or changes a folder: its look on top (a preview and the name),
/// then the icons, the colours and the chats in it; at the bottom delete
/// (for a folder that exists), cancel and save.
class _FolderEditor extends StatefulWidget {
  const _FolderEditor({
    super.key,
    required this.folder,
    required this.isNew,
    required this.preselected,
    required this.chats,
    required this.onClose,
    required this.onSaved,
    required this.onDeleted,
  });

  final ChatFolder folder;
  final bool isNew;
  final Set<String> preselected;
  final List<ChatSummary> chats;
  final VoidCallback onClose;

  /// Saved; a new folder's id, to show it.
  final ValueChanged<String?> onSaved;
  final ValueChanged<String> onDeleted;

  @override
  State<_FolderEditor> createState() => _FolderEditorState();
}

class _FolderEditorState extends State<_FolderEditor> {
  final _store = FolderStore.instance;
  late final _name = TextEditingController(text: widget.folder.name)
    ..addListener(() => setState(() {}));
  late String _icon = widget.folder.icon;
  late Color _color = widget.folder.color;

  /// The chats in this folder before the editor opened.
  late final Set<String> _was = {
    for (final c in widget.chats)
      if (!widget.isNew && _store.folderOf(c) == widget.folder.id) c.code,
  };
  late final Set<String> _in = {..._was, ...widget.preselected};
  bool _busy = false;

  static const _iconSize = 36.0;
  static const _rowHeight = 46.0;

  /// Chats shown at once; more scroll.
  static const _rowsShown = 4;
  final _chatsScroll = ScrollController();
  bool get _scrolls => widget.chats.length > _rowsShown;

  /// Room around a list for what draws past its items (shadows, rings),
  /// which the list would cut off.
  static const _bleed = 6.0;

  /// [list] (padded by [_bleed] all round) reaching [_bleed] past the
  /// sides too, so its items still line up with the rest.
  Widget _bleeding(Widget list) => LayoutBuilder(
        builder: (context, box) => OverflowBox(
          minWidth: box.maxWidth + 2 * _bleed,
          maxWidth: box.maxWidth + 2 * _bleed,
          child: list,
        ),
      );

  @override
  void dispose() {
    _chatsScroll.dispose();
    _name.dispose();
    super.dispose();
  }

  ChatFolder get _draft => ChatFolder(
        id: widget.folder.id,
        name: _name.text.trim(),
        icon: _icon,
        color: _color,
      );

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _busy) return;
    setState(() => _busy = true);
    FocusManager.instance.primaryFocus?.unfocus();
    try {
      if (widget.isNew) {
        final made = await _store.create(_draft, _in.toList());
        widget.onSaved(made.id);
      } else {
        // Shown at once; the backend hears meanwhile.
        final saving = _store.update(
          _draft,
          add: _in.difference(_was).toList(),
          remove: _was.difference(_in).toList(),
        );
        widget.onSaved(null);
        await saving;
      }
    } catch (_) {
      showToast(l10n.folderFailed, kind: ToastKind.error);
      if (mounted) setState(() => _busy = false);
      _store.load();
    }
  }

  Future<void> _delete() async {
    final ok = await showConfirmDialog(
      context,
      title: l10n.deleteFolder,
      message: l10n.deleteFolderMessage,
      confirmLabel: l10n.delete,
      destructive: true,
    );
    if (!ok || !mounted) return;
    final f = widget.folder;
    widget.onDeleted(f.id);
    try {
      await _store.delete(f);
    } catch (_) {
      showToast(l10n.folderFailed, kind: ToastKind.error);
      _store.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    final icons = folderIcons.entries.toList();
    final canSave = _name.text.trim().isNotEmpty && !_busy;
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The folder as it will look, and its name.
          Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _color.withAlpha(40),
                  border: Border.all(color: _color, width: 1.5),
                ),
                child: Icon(folderIcons[_icon], color: _color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _name,
                  autofocus: widget.isNew,
                  maxLength: 40,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => FocusScope.of(context).unfocus(),
                  style: text.bodyLarge.copyWith(fontSize: 16),
                  decoration: InputDecoration(
                    hintText: l10n.folderName,
                    counterText: '',
                    isDense: true,
                    filled: true,
                    fillColor: colors.backgroundPrimary,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // The icons, three lines at a time; the rest scroll.
          SizedBox(
            height: 3 * (_iconSize + 8),
            child: LayoutBuilder(builder: (context, box) {
              final perLine =
                  math.max(1, (box.maxWidth + 8) ~/ (_iconSize + 8));
              return GridView.builder(
                padding: EdgeInsets.zero,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: perLine,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  mainAxisExtent: _iconSize,
                ),
                itemCount: icons.length,
                itemBuilder: (context, i) {
                  final picked = icons[i].key == _icon;
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _icon = icons[i].key);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: picked
                            ? _color.withAlpha(50)
                            : colors.backgroundPrimary,
                        border: picked
                            ? Border.all(color: _color, width: 1.5)
                            : null,
                      ),
                      child: Icon(
                        icons[i].value,
                        size: 19,
                        color: picked ? _color : colors.textSecondary,
                      ),
                    ),
                  );
                },
              );
            }),
          ),
          const SizedBox(height: 12 - _bleed),
          // The colours; the picked one's ring and glow have room.
          SizedBox(
            height: 30 + 2 * _bleed,
            child: _bleeding(ListView.separated(
              padding: const EdgeInsets.all(_bleed),
              scrollDirection: Axis.horizontal,
              itemCount: folderColors.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final c = folderColors[i];
                final picked = c.toARGB32() == _color.toARGB32();
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _color = c);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c,
                      border: Border.all(
                        color: picked ? Colors.white : Colors.transparent,
                        width: 2.5,
                      ),
                      boxShadow: picked
                          ? [BoxShadow(color: c, spreadRadius: 1.5)]
                          : null,
                    ),
                  ),
                );
              },
            )),
          ),
          if (widget.chats.isNotEmpty) ...[
            const SizedBox(height: 14 - _bleed),
            Text(
              l10n.folderChats,
              style: text.bodySmall.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
            // Four rows show; more scroll, with a thumb on the right
            // saying so. The photos' shadows have room under and beside
            // them.
            SizedBox(
              height: _rowHeight * math.min(widget.chats.length, _rowsShown) +
                  2 * _bleed,
              child: _bleeding(RawScrollbar(
                controller: _chatsScroll,
                thumbVisibility: _scrolls,
                thickness: 4,
                radius: const Radius.circular(2),
                crossAxisMargin: _bleed - 4,
                mainAxisMargin: _bleed + 2,
                padding: EdgeInsets.zero,
                thumbColor: Colors.black.withAlpha(70),
                child: ListView.builder(
                  controller: _chatsScroll,
                  padding: EdgeInsets.fromLTRB(
                      _bleed, _bleed, _bleed + (_scrolls ? 10 : 0), _bleed),
                  itemExtent: _rowHeight,
                  itemCount: widget.chats.length,
                  itemBuilder: (context, i) => _chatRow(widget.chats[i]),
                ),
              )),
            ),
          ],
          const SizedBox(height: 10 - _bleed),
          Row(
            children: [
              if (!widget.isNew)
                TextButton(
                  onPressed: _busy ? null : _delete,
                  child: Text(
                    l10n.delete,
                    style: text.bodyLarge.copyWith(
                      color: const Color(0xFFDC2626),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              const Spacer(),
              TextButton(
                onPressed: _busy ? null : widget.onClose,
                child: Text(
                  l10n.cancel,
                  style: text.bodyLarge.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              FilledButton(
                onPressed: canSave ? _save : null,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.secondary,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                ),
                child: Text(widget.isNew ? l10n.create : l10n.save),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// A chat with a tick for being in this folder; one in another folder
  /// shows that folder's icon (ticking it moves it here).
  Widget _chatRow(ChatSummary chat) {
    final colors = context.colorTheme;
    final checked = _in.contains(chat.code);
    final other = _store.byId(_store.folderOf(chat));
    final elsewhere = other != null && other.id != widget.folder.id;
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => checked ? _in.remove(chat.code) : _in.add(chat.code));
      },
      child: Row(
        children: [
          ChatAvatar(title: chat.title, photoUrl: chat.photoUrl, size: 34),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              chat.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodyLarge.copyWith(fontSize: 15),
            ),
          ),
          if (elsewhere && !checked)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Icon(other.iconData, size: 16, color: other.color),
            ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: checked ? _color : Colors.transparent,
              border: Border.all(
                color: checked ? _color : colors.border,
                width: 1.5,
              ),
            ),
            child: checked
                ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                : null,
          ),
        ],
      ),
    );
  }
}

/// Asks where [chat] goes: the main list, one of the folders (its own
/// marked) or a new folder. Resolves to the folder's id, '' for the main
/// list, '+' for a new folder, or null when dismissed.
Future<String?> showFolderPicker(BuildContext context, ChatSummary chat) {
  final store = FolderStore.instance;
  final current = store.folderOf(chat);
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: context.colorTheme.backgroundSecondary,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      final colors = context.colorTheme;
      Widget row(IconData icon, Color color, String label, String value,
              {bool picked = false}) =>
          ListTile(
            leading: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withAlpha(32),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            title: Text(label, style: context.textTheme.bodyLarge),
            trailing: picked
                ? Icon(Icons.check_rounded, color: colors.secondary)
                : null,
            onTap: () => Navigator.of(context).pop(value),
          );
      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  l10n.moveToFolder,
                  style: context.textTheme.titleLarge.copyWith(fontSize: 17),
                ),
              ),
              row(Icons.forum_rounded, colors.secondary, l10n.folderMain, '',
                  picked: current == null),
              for (final f in store.folders.value)
                row(f.iconData, f.color, f.name, f.id, picked: current == f.id),
              row(Icons.add_rounded, const Color(0xFF8A8A8A), l10n.newFolder,
                  '+'),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    },
  );
}
