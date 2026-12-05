import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/color_theme.dart';

/// The timer's icon and color in the notch's menu.
const alarmIcon = Icons.alarm_rounded;
const alarmColor = Color(0xFFF97316);

/// A chat's timer or alarm, from its `alarm` field: it rings everyone in
/// the chat at [at] (the server's clock), even with the app closed.
class ChatAlarm {
  const ChatAlarm({
    required this.id,
    required this.timer,
    required this.label,
    required this.at,
    required this.firedAt,
    required this.serverOffset,
  });

  final String id;

  /// A timer (set as "in so many minutes") rather than an alarm clock.
  final bool timer;
  final String label;

  /// When it rings, in the server's milliseconds.
  final int at;

  /// When it rang; null while it waits.
  final int? firedAt;

  /// The server's clock minus this phone's, to count down by the server.
  final int serverOffset;

  bool get rang => firedAt != null;

  /// What is left, by the server's clock.
  Duration get left => Duration(
        milliseconds:
            at - (DateTime.now().millisecondsSinceEpoch + serverOffset),
      );

  /// When it rings, on this phone's clock.
  DateTime get localAt =>
      DateTime.fromMillisecondsSinceEpoch(at - serverOffset);

  static ChatAlarm? fromChat(Map<String, dynamic>? chat) {
    final a = chat?['alarm'];
    if (a is! Map || a['id'] is! String || a['at'] is! num) return null;
    final serverTime = (chat!['serverTime'] as num?)?.toInt();
    final receivedAt = (chat['receivedAt'] as num?)?.toInt();
    return ChatAlarm(
      id: a['id'] as String,
      timer: a['kind'] == 'timer',
      label: '${a['label'] ?? ''}',
      at: (a['at'] as num).toInt(),
      firedAt: (a['firedAt'] as num?)?.toInt(),
      serverOffset: serverTime == null || receivedAt == null
          ? 0
          : serverTime - receivedAt,
    );
  }
}

/// Sets and cancels a chat's timer or alarm.
abstract final class AlarmStore {
  static String _path(String chat) => '/v1/chats/${chat.toUpperCase()}/alarm';

  /// Rings at [at], this phone's clock; sent by the server's.
  static Future<void> set(
    String chat, {
    required bool timer,
    required String label,
    required DateTime at,
    required int serverOffset,
  }) =>
      ApiClient.instance.put(_path(chat), {
        'kind': timer ? 'timer' : 'alarm',
        'label': label,
        'at': at.millisecondsSinceEpoch + serverOffset,
      });

  static Future<void> clear(String chat) =>
      ApiClient.instance.delete(_path(chat));
}

/// "1:05:09" or "4:09": hours only when there are some.
String formatLeft(Duration d) {
  if (d.isNegative) d = Duration.zero;
  final h = d.inHours;
  final m = d.inMinutes.remainder(60).toString().padLeft(h > 0 ? 2 : 1, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:$m:$s' : '$m:$s';
}

/// "07:30".
String formatClock(BuildContext context, DateTime t) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(t),
      alwaysUse24HourFormat: true,
    );

/// The chat's timer or alarm in the notch's menu: counting down with its
/// label and a cancel button; one that rang, to take down; or, with none,
/// a timer (minutes) or an alarm (a time of day) to set, with a label.
class AlarmPanel extends StatefulWidget {
  const AlarmPanel({
    super.key,
    required this.chatCode,
    required this.chat,
    required this.width,
  });

  final String chatCode;

  /// The chat as last loaded, with its `alarm` and `serverTime`.
  final Map<String, dynamic>? chat;
  final double width;

  @override
  State<AlarmPanel> createState() => _AlarmPanelState();
}

class _AlarmPanelState extends State<AlarmPanel> {
  bool _timer = true;

  /// The timer's length, set on the wheels.
  Duration _length = const Duration(minutes: 5);
  TimeOfDay? _time;
  bool _busy = false;
  final _label = TextEditingController();

  /// Ticks the countdown.
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      final alarm = ChatAlarm.fromChat(widget.chat);
      if (mounted && alarm != null && !alarm.rang) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _label.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() call) async {
    setState(() => _busy = true);
    try {
      await call();
    } catch (e) {
      debugPrint('Alarm failed: $e');
      if (mounted) {
        showToast(
          e is ApiException && e.isRateLimited
              ? l10n.errTooManyAttempts
              : l10n.alarmFailed,
          kind: ToastKind.error,
        );
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  /// The next time the picked time of day comes.
  DateTime? get _alarmAt {
    final t = _time;
    if (t == null) return null;
    final now = DateTime.now();
    var at = DateTime(now.year, now.month, now.day, t.hour, t.minute);
    if (!at.isAfter(now)) at = at.add(const Duration(days: 1));
    return at;
  }

  Future<void> _pickTime() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ??
          TimeOfDay.fromDateTime(
            DateTime.now().add(const Duration(hours: 1)),
          ),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null && mounted) setState(() => _time = picked);
  }

  void _start() {
    if (_timer && _length == Duration.zero) return;
    final at = _timer ? DateTime.now().add(_length) : _alarmAt;
    if (at == null) {
      _pickTime();
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    final offset =
        ChatAlarm.fromChat(widget.chat)?.serverOffset ?? _offset(widget.chat);
    _run(() async {
      await AlarmStore.set(
        widget.chatCode,
        timer: _timer,
        label: _label.text.trim(),
        at: at,
        serverOffset: offset,
      );
      _label.clear();
    });
  }

  static int _offset(Map<String, dynamic>? chat) {
    final serverTime = (chat?['serverTime'] as num?)?.toInt();
    final receivedAt = (chat?['receivedAt'] as num?)?.toInt();
    return serverTime == null || receivedAt == null
        ? 0
        : serverTime - receivedAt;
  }

  @override
  Widget build(BuildContext context) {
    final alarm = ChatAlarm.fromChat(widget.chat);
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 0),
      child: SizedBox(
        width: widget.width - 12,
        child: alarm == null ? _form() : _set(alarm),
      ),
    );
  }

  /// The timer or alarm that is on, or that rang.
  Widget _set(ChatAlarm alarm) {
    final colors = context.colorTheme;
    final title = alarm.rang
        ? l10n.alarmRang(
            formatClock(
              context,
              DateTime.fromMillisecondsSinceEpoch(
                alarm.firedAt! - alarm.serverOffset,
              ),
            ),
          )
        : alarm.timer
            ? formatLeft(alarm.left)
            : formatClock(context, alarm.localAt);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          alarm.timer ? l10n.timer : l10n.alarm,
          style: TextStyle(fontSize: 12, color: colors.textSecondary),
        ),
        Text(
          title,
          style: TextStyle(
            fontSize: alarm.rang ? 18 : 34,
            fontWeight: FontWeight.w700,
            color: alarm.rang ? colors.textSecondary : alarmColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (!alarm.rang && !alarm.timer)
          Text(
            l10n.alarmIn(formatLeft(alarm.left)),
            style: TextStyle(fontSize: 12, color: colors.textSecondary),
          ),
        if (alarm.label.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              alarm.label,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: colors.textPrimary),
            ),
          ),
        const SizedBox(height: 8),
        _button(
          alarm.rang ? l10n.alarmClear : l10n.alarmCancel,
          const Color(0xFFDC2626),
          _busy ? null : () => _run(() => AlarmStore.clear(widget.chatCode)),
        ),
      ],
    );
  }

  Widget _form() {
    final colors = context.colorTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Timer or alarm.
        Row(
          children: [
            Expanded(child: _tab(l10n.timer, _timer, () => _timer = true)),
            const SizedBox(width: 6),
            Expanded(child: _tab(l10n.alarm, !_timer, () => _timer = false)),
          ],
        ),
        const SizedBox(height: 8),
        if (_timer)
          _TimerWheels(
            value: _length,
            onChanged: (d) => setState(() => _length = d),
          )
        else
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _pickTime,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 6),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(10),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                _time == null
                    ? l10n.alarmPickTime
                    : formatClock(context, _alarmAt!),
                style: TextStyle(
                  fontSize: _time == null ? 14 : 28,
                  fontWeight: FontWeight.w700,
                  color: _time == null ? colors.textSecondary : alarmColor,
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
        TextField(
          controller: _label,
          maxLength: 100,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _start(),
          style: TextStyle(fontSize: 14, color: colors.textPrimary),
          decoration: InputDecoration(
            isDense: true,
            counterText: '',
            hintText: l10n.alarmLabelHint,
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
        ),
        const SizedBox(height: 8),
        Center(
          child: _button(
            l10n.alarmStart,
            alarmColor,
            _busy || (_timer && _length == Duration.zero) ? null : _start,
          ),
        ),
      ],
    );
  }

  Widget _tab(String label, bool on, VoidCallback pick) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(pick),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 7),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? alarmColor.withAlpha(40) : Colors.black.withAlpha(8),
            borderRadius: BorderRadius.circular(12),
            border: on ? Border.all(color: alarmColor, width: 1.2) : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: on ? alarmColor : context.colorTheme.textSecondary,
            ),
          ),
        ),
      );

  Widget _button(String label, Color color, VoidCallback? onTap) =>
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 9),
          decoration: BoxDecoration(
            color: color.withAlpha(onTap == null ? 20 : 35),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: onTap == null ? color.withAlpha(120) : color,
            ),
          ),
        ),
      );
}

/// The timer's length on three small wheels, hours : minutes : seconds,
/// each turned with a swipe up or down.
class _TimerWheels extends StatefulWidget {
  const _TimerWheels({required this.value, required this.onChanged});

  final Duration value;
  final ValueChanged<Duration> onChanged;

  @override
  State<_TimerWheels> createState() => _TimerWheelsState();
}

class _TimerWheelsState extends State<_TimerWheels> {
  static const _itemHeight = 32.0;

  late final _hours =
      FixedExtentScrollController(initialItem: widget.value.inHours);
  late final _minutes = FixedExtentScrollController(
    initialItem: widget.value.inMinutes.remainder(60),
  );
  late final _seconds = FixedExtentScrollController(
    initialItem: widget.value.inSeconds.remainder(60),
  );

  @override
  void dispose() {
    _hours.dispose();
    _minutes.dispose();
    _seconds.dispose();
    super.dispose();
  }

  void _changed() => widget.onChanged(Duration(
        hours: _hours.selectedItem,
        minutes: _minutes.selectedItem,
        seconds: _seconds.selectedItem,
      ));

  Widget _wheel(FixedExtentScrollController controller, int count) {
    final colors = context.colorTheme;
    return SizedBox(
      width: 44,
      child: ListWheelScrollView.useDelegate(
        controller: controller,
        itemExtent: _itemHeight,
        diameterRatio: 1.3,
        perspective: 0.004,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: (_) {
          HapticFeedback.selectionClick();
          _changed();
        },
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: count,
          builder: (context, i) => Center(
            child: Text(
              i.toString().padLeft(2, '0'),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _colon() => const Padding(
        padding: EdgeInsets.only(bottom: 4),
        child: Text(
          ':',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: alarmColor,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _itemHeight * 3,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The band the chosen numbers sit in.
          Container(
            height: _itemHeight,
            decoration: BoxDecoration(
              color: alarmColor.withAlpha(30),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          // The numbers above and below fade out.
          ShaderMask(
            shaderCallback: (rect) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black,
                Colors.black,
                Colors.transparent,
              ],
              stops: [0, 0.3, 0.7, 1],
            ).createShader(rect),
            blendMode: BlendMode.dstIn,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _wheel(_hours, 24),
                _colon(),
                _wheel(_minutes, 60),
                _colon(),
                _wheel(_seconds, 60),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The chat's waiting timer or alarm in a few orange characters, for the
/// closed notch and the droplet: a timer counts down ("4:32", "1:04:32"),
/// an alarm says when it rings ("07:30"). Nothing once it rang.
class AlarmCountdown extends StatefulWidget {
  const AlarmCountdown({super.key, required this.alarm, this.fontSize = 11});

  final ChatAlarm alarm;
  final double fontSize;

  @override
  State<AlarmCountdown> createState() => _AlarmCountdownState();
}

class _AlarmCountdownState extends State<AlarmCountdown> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(AlarmCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  /// A timer ticks every second; an alarm's time doesn't change.
  void _sync() {
    final ticking = widget.alarm.timer && !widget.alarm.rang;
    if (ticking && _tick == null) {
      _tick = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    } else if (!ticking) {
      _tick?.cancel();
      _tick = null;
    }
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final alarm = widget.alarm;
    if (alarm.rang) return const SizedBox.shrink();
    final String text;
    if (alarm.timer) {
      final left = alarm.left.isNegative ? Duration.zero : alarm.left;
      // Counted up to the next second, so it reads 0:01 until it rings.
      final s = (left.inMilliseconds / 1000).ceil();
      text = formatLeft(Duration(seconds: s));
    } else {
      final at = alarm.localAt;
      text = '${_two(at.hour)}:${_two(at.minute)}';
    }
    final size = widget.fontSize;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          alarm.timer ? Icons.timer_outlined : alarmIcon,
          size: size + 1,
          color: alarmColor,
        ),
        const SizedBox(width: 3),
        Text(
          text,
          style: TextStyle(
            fontSize: size,
            height: 1.3,
            fontWeight: FontWeight.w700,
            color: alarmColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
