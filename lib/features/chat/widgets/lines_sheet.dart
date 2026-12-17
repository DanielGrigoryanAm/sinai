import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sinai/common/app_dialog.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/app_sheet.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/color_theme.dart';

/// A line of a [LinesSheet]: its text, whether it is ticked off, and for a
/// list being edited its place in it ([origin]; null for a new line).
typedef SheetLine = ({String text, int? origin, bool done});

/// The sheet a to-do list or a poll is written in: a title and lines one
/// under the other. The keyboard's Next goes down a line, and an empty one
/// is always waiting at the end.
class LinesSheet extends StatefulWidget {
  const LinesSheet({
    super.key,
    required this.icon,
    required this.color,
    required this.name,
    required this.titleHint,
    required this.titleMax,
    required this.lineHint,
    required this.lineMax,
    required this.maxLines,
    required this.action,
    required this.onDone,
    this.minLines = 1,
    this.titleNeeded = false,
    this.needsMore,
    this.failed,
    this.title = '',
    this.lines = const [],
    this.draftKey,
  });

  final IconData icon;
  final Color color;

  /// What is being written, at the top of the sheet.
  final String name;
  final String titleHint;
  final int titleMax;

  /// The hint of line [i].
  final String Function(int i) lineHint;
  final int lineMax;
  final int maxLines;

  /// How many lines it takes, at least.
  final int minLines;
  final bool titleNeeded;

  /// Says what is missing, when the button is tapped too early.
  final String? needsMore;

  /// Says that [onDone] failed; what was written stays.
  final String? failed;

  /// The button's label.
  final String action;

  /// Sends or saves what was written, blank lines left out; the sheet
  /// closes after it.
  final Future<void> Function(String title, List<SheetLine> lines) onDone;

  final String title;
  final List<SheetLine> lines;

  /// What was written and not sent is kept under this key until the app
  /// closes: a touch beside the sheet mustn't lose it. Null keeps nothing.
  final String? draftKey;

  static final _drafts = <String, (String, List<SheetLine>)>{};

  static Future<void> open(BuildContext context, LinesSheet sheet) =>
      showAppSheet<void>(
        context: context,
        wide: true,
        isScrollControlled: true,
        builder: (_) => sheet,
      );

  @override
  State<LinesSheet> createState() => _LinesSheetState();
}

class _Line {
  _Line([String text = '', this.origin, this.done = false])
      : field = TextEditingController(text: text);

  final TextEditingController field;
  final focus = FocusNode();
  final int? origin;
  final bool done;

  bool get isBlank => field.text.trim().isEmpty;

  void dispose() {
    field.dispose();
    focus.dispose();
  }
}

class _LinesSheetState extends State<LinesSheet> {
  late final TextEditingController _title;
  final _lines = <_Line>[];
  bool _busy = false;
  bool _sent = false;

  @override
  void initState() {
    super.initState();
    final draft = LinesSheet._drafts[widget.draftKey];
    _title = TextEditingController(text: draft?.$1 ?? widget.title);
    for (final l in draft?.$2 ?? widget.lines) {
      _lines.add(_Line(l.text, l.origin, l.done));
    }
    _keepBlank();
  }

  @override
  void dispose() {
    if (widget.draftKey case final key?) {
      final lines = _written;
      if (_sent || (_title.text.trim().isEmpty && lines.isEmpty)) {
        LinesSheet._drafts.remove(key);
      } else {
        LinesSheet._drafts[key] = (_title.text, lines);
      }
    }
    _title.dispose();
    for (final l in _lines) {
      l.dispose();
    }
    super.dispose();
  }

  List<SheetLine> get _written => [
        for (final l in _lines)
          if (!l.isBlank)
            (text: l.field.text.trim(), origin: l.origin, done: l.done),
      ];

  bool get _ready =>
      _written.length >= widget.minLines &&
      (!widget.titleNeeded || _title.text.trim().isNotEmpty);

  /// At least [LinesSheet.minLines] lines, the last one blank while there
  /// is room for more.
  void _keepBlank() {
    while (_lines.length < widget.minLines ||
        (_lines.length < widget.maxLines && !_lines.last.isBlank)) {
      _lines.add(_Line());
    }
  }

  void _changed(_Line line) {
    // Several lines pasted at once become as many lines here.
    if (line.field.text.contains('\n')) {
      final parts = [
        for (final p in line.field.text.split('\n'))
          if (p.trim().isNotEmpty) p.trim(),
      ];
      line.field.text = parts.isEmpty ? '' : _cut(parts.first);
      line.field.selection =
          TextSelection.collapsed(offset: line.field.text.length);
      var at = _lines.indexOf(line) + 1;
      for (final p in parts.skip(1)) {
        if (_lines.length >= widget.maxLines) {
          // Room at the end taken by the blank line.
          if (!_lines.last.isBlank || _lines.last == line) break;
          _lines.removeLast().dispose();
        }
        _lines.insert(at++, _Line(_cut(p)));
      }
    }
    setState(_keepBlank);
  }

  String _cut(String text) => text.characters.take(widget.lineMax).toString();

  /// The keyboard's Next on line [i]; on the title, -1.
  void _next(int i) {
    if (i + 1 < _lines.length) {
      _lines[i + 1].focus.requestFocus();
    } else {
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  void _remove(_Line line) {
    final i = _lines.indexOf(line);
    final focused = line.focus.hasFocus;
    HapticFeedback.selectionClick();
    setState(() {
      _lines.removeAt(i);
      _keepBlank();
    });
    // Keeps the keyboard up, on the line that took its place.
    if (focused) _lines[i.clamp(0, _lines.length - 1)].focus.requestFocus();
    WidgetsBinding.instance.addPostFrameCallback((_) => line.dispose());
  }

  Future<void> _done() async {
    if (_busy) return;
    if (!_ready) {
      if (widget.needsMore case final text?) showToast(text);
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.onDone(_title.text.trim(), _written);
      _sent = true;
      // Closed by hand meanwhile: its draft is of no use any more, and the
      // chat under it must not be closed instead.
      if (!mounted) {
        LinesSheet._drafts.remove(widget.draftKey);
      } else if (ModalRoute.of(context)?.isCurrent ?? false) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      debugPrint('${widget.name}: $e');
      if (!mounted) return;
      setState(() => _busy = false);
      showToast(widget.failed ?? l10n.couldNotConnect, kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final count = _written.length;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        6,
        20,
        12 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              Icon(widget.icon, size: 18, color: widget.color),
              Flexible(
                child: Text(
                  widget.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: widget.color,
                  ),
                ),
              ),
            ],
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _field(
                    _title,
                    hint: widget.titleHint,
                    max: widget.titleMax,
                    // An edited list opens with the keyboard down.
                    autofocus: widget.lines.isEmpty,
                    onChanged: (_) => setState(() {}),
                    onNext: () => _next(-1),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                    singleLine: true,
                  ),
                  for (final (i, line) in _lines.indexed) _row(i, line, colors),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          DialogButton(
            label: count == 0 ? widget.action : '${widget.action} · $count',
            kind: DialogButtonKind.primary,
            color: widget.color,
            loading: _busy,
            // With nothing to say, the button just waits.
            onPressed: _ready || widget.needsMore != null ? _done : null,
          ),
        ],
      ),
    );
  }

  Widget _row(int i, _Line line, ColorTheme colors) => DecoratedBox(
        key: ObjectKey(line),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.border, width: 0.7)),
        ),
        child: Row(
          children: [
            Icon(
              line.done
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 20,
              color: line.isBlank
                  ? colors.textSecondary.withAlpha(110)
                  : widget.color,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _field(
                line.field,
                focus: line.focus,
                hint: widget.lineHint(i),
                max: widget.lineMax,
                onChanged: (_) => _changed(line),
                onNext: () => _next(i),
                style: TextStyle(fontSize: 16, color: colors.textPrimary),
              ),
            ),
            if (!line.isBlank)
              IconButton(
                onPressed: _busy ? null : () => _remove(line),
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  AppIcons.close,
                  size: 14,
                  color: colors.textSecondary,
                  semanticLabel: l10n.delete,
                ),
              ),
          ],
        ),
      );

  Widget _field(
    TextEditingController controller, {
    FocusNode? focus,
    required String hint,
    required int max,
    required ValueChanged<String> onChanged,
    required VoidCallback onNext,
    required TextStyle style,
    bool autofocus = false,
    bool singleLine = false,
  }) =>
      TextField(
        controller: controller,
        focusNode: focus,
        autofocus: autofocus,
        enabled: !_busy,
        maxLength: max,
        minLines: 1,
        // Long ones wrap; the key still says Next, not a new line.
        maxLines: singleLine ? 1 : 4,
        keyboardType: TextInputType.text,
        textInputAction: TextInputAction.next,
        textCapitalization: TextCapitalization.sentences,
        cursorColor: widget.color,
        style: style,
        onChanged: onChanged,
        onEditingComplete: onNext,
        decoration: InputDecoration(
          isDense: true,
          counterText: '',
          hintText: hint,
          // Sheets draw secondary text black: a hint must not pass for text.
          hintStyle: style.copyWith(color: style.color?.withAlpha(100)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      );
}
