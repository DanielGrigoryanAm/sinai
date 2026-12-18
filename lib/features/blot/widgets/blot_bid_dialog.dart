import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sinai/features/blot/blot_models.dart';
import 'package:sinai/features/blot/blot_palette.dart';
import 'package:sinai/features/blot/widgets/blot_card.dart';
import 'package:sinai/features/blot/blot_l10n.dart';

/// A bid as the table shows it: the trump's shape (or "NT"), the value,
/// and a blue capot mark.
class BidLabel extends StatelessWidget {
  const BidLabel(
    this.bid, {
    super.key,
    this.size = 14,
    this.color,
  });

  final Bid bid;
  final double size;

  /// The value's colour; the suit keeps its own.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final trump = bid.trump;
    final style = TextStyle(
      color: color ?? const Color(0xFF1A1A1A),
      fontSize: size,
      fontWeight: FontWeight.w800,
      height: 1,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: size * 0.3,
      children: [
        if (trump == null)
          Text(blotL10n.blotNoTrump, style: style)
        else
          SuitIcon(trump, size: size * 1.05, color: trump.color()),
        Text(bid.valueLabel, style: style),
        if (bid.capot) CapotMark(size: size),
      ],
    );
  }
}

/// The blue "CP" mark of a capot bid.
class CapotMark extends StatelessWidget {
  const CapotMark({super.key, this.size = 14});

  static const blue = Color(0xFF1565C0);

  final double size;

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(
            horizontal: size * 0.35, vertical: size * 0.15),
        decoration: BoxDecoration(
          color: blue,
          borderRadius: BorderRadius.circular(size * 0.35),
        ),
        child: Text(
          blotL10n.blotCapotShort,
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.8,
            fontWeight: FontWeight.w800,
            height: 1.1,
          ),
        ),
      );
}

/// What the player said in the bazar.
sealed class BidAnswer {
  const BidAnswer();
}

class BidPass extends BidAnswer {
  const BidPass();
}

class BidContra extends BidAnswer {
  const BidContra();
}

class BidMade extends BidAnswer {
  const BidMade(this.bid);

  final Bid bid;
}

/// The partners whose bid was doubled double it again.
class BidRecontra extends BidAnswer {
  const BidRecontra();
}

/// What another player said last in the bazar, shown atop the dialog:
/// a [bid], or a word (pass, contra, recontra) in [text].
typedef BazarSaid = ({String name, Bid? bid, String? text, bool muted});

/// Asks for the player's word in the bazar: a value picked with − and +
/// (capot on top of it, from 25), a trump, then Pass, Contra or Bid. With [contraBy] the
/// player's own bid was doubled, and the only words are Pass and Recontra.
/// Null when closed without a word.
Future<BidAnswer?> showBidDialog(
  BuildContext context, {
  required Bid? current,
  required String? currentBy,
  required bool canContra,
  bool own = false,
  String? contraBy,
  List<BazarSaid> lastRound = const [],
}) =>
    showDialog<BidAnswer>(
      context: context,
      // The screen dims itself around the hand, which stays clear.
      barrierColor: Colors.transparent,
      builder: (_) => BlotBidDialog(
        current: current,
        currentBy: currentBy,
        canContra: canContra,
        own: own,
        contraBy: contraBy,
        lastRound: lastRound,
      ),
    );

class BlotBidDialog extends StatefulWidget {
  const BlotBidDialog({
    super.key,
    required this.current,
    required this.currentBy,
    required this.canContra,
    this.own = false,
    this.contraBy,
    this.lastRound = const [],
  });

  /// The highest bid so far and who made it.
  final Bid? current;
  final String? currentBy;

  /// The opponents made [current]: it can be doubled.
  final bool canContra;

  /// [current] is the player's own bid, passed on by the other three: it
  /// may be raised, or said again at the same number with another trump.
  final bool own;

  /// Who doubled our bid: the player may double it again.
  final String? contraBy;

  /// What the others said in the last round, in the order they spoke.
  final List<BazarSaid> lastRound;

  @override
  State<BlotBidDialog> createState() => _BlotBidDialogState();
}

class _BlotBidDialogState extends State<BlotBidDialog> {
  /// The lowest value above the current bid (one's own bid: the same
  /// number, with another trump).
  late final int _min =
      math.max(Bid.min, (widget.current?.value ?? 0) + (widget.own ? 0 : 1));
  late int _value = widget.own ? math.min(_min + 1, Bid.max) : _min;
  bool _capot = false;
  late Suit? _trump = widget.current?.trump ?? Suit.hearts;

  static const _grey = Color(0xFF4F6463);
  static const _capotBlue = CapotMark.blue;

  /// The lowest value now: capot is worth at least 25.
  int get _floor => _capot ? math.max(_min, Bid.capotMin) : _min;

  @override
  Widget build(BuildContext context) {
    final settings = BlotSettings.instance;
    final palette = settings.palette;
    final current = widget.current;
    final contraBy = widget.contraBy;
    final canBid = _min <= Bid.max;
    final Bid? bid = canBid ? Bid(_value, _trump, capot: _capot) : null;
    // One's own bid said again unchanged is no bid.
    final sendable = bid != null &&
        !(widget.own &&
            current != null &&
            bid.value == current.value &&
            bid.trump == current.trump &&
            !(bid.capot && !current.capot));
    final primary = palette.inner;

    final header = [
      Text(
        contraBy == null ? blotL10n.blotYourBid : blotL10n.blotContra,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: Color(0xFF111111),
        ),
      ),
      const SizedBox(height: 6),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 6,
        children: [
          if (contraBy != null) ...[
            Text(contraBy, style: const TextStyle(fontSize: 14, color: _grey)),
            if (current != null) BidLabel(current, size: 14),
          ] else ...[
            Text(
              current == null
                  ? blotL10n.blotNoBidYet
                  : '${blotL10n.blotCurrentBid}:',
              style: const TextStyle(fontSize: 14, color: _grey),
            ),
            if (current != null) ...[
              BidLabel(current, size: 14),
              Text(
                '· ${widget.currentBy ?? ''}',
                style: const TextStyle(fontSize: 14, color: _grey),
              ),
            ],
          ],
        ],
      ),
      if (widget.lastRound.isNotEmpty) ...[
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [for (final s in widget.lastRound) _SaidChip(s)],
        ),
      ],
    ];

    if (contraBy != null) {
      // Our bid was doubled: accept (pass) or double again.
      return _frame([
        ...header,
        const SizedBox(height: 20),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: _ActionButton(
                background: const Color(0xFFEEF3F3),
                foreground: const Color(0xFF26403F),
                onTap: () => Navigator.pop(context, const BidPass()),
                child: Text(blotL10n.blotPass),
              ),
            ),
            Expanded(
              child: _ActionButton(
                background: const Color(0xFFA4470F),
                foreground: Colors.white,
                onTap: () => Navigator.pop(context, const BidRecontra()),
                child: Text(blotL10n.blotRecontra),
              ),
            ),
          ],
        ),
      ]);
    }

    return _frame([
      ...header,
      const SizedBox(height: 18),

      // − value + capot
      Row(
        spacing: 8,
        children: [
          _StepButton(
            icon: Icons.remove_rounded,
            label: blotL10n.blotBidLess,
            onStep: canBid && _value > _floor
                ? () => setState(() => _value--)
                : null,
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 120),
              transitionBuilder: (child, a) =>
                  ScaleTransition(scale: a, child: child),
              child: FittedBox(
                key: ValueKey(bid?.value),
                fit: BoxFit.scaleDown,
                child: Text(
                  bid == null ? '—' : bid.valueLabel,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                    color: _capot ? _capotBlue : const Color(0xFF111111),
                    height: 1.1,
                  ),
                ),
              ),
            ),
          ),
          _StepButton(
            icon: Icons.add_rounded,
            label: blotL10n.blotBidMore,
            onStep: canBid && _value < Bid.max
                ? () => setState(() => _value++)
                : null,
          ),
          _CapotButton(
            selected: _capot,
            color: _capotBlue,
            onTap: canBid
                ? () => setState(() {
                      _capot = !_capot;
                      _value = math.max(_value, _floor);
                    })
                : null,
          ),
        ],
      ),
      const SizedBox(height: 18),

      // trumps
      Row(
        spacing: 6,
        children: [
          for (final suit in [...Suit.values, null])
            Expanded(
              child: _TrumpButton(
                suit: suit,
                selected: _trump == suit,
                ring: primary,
                onTap: () => setState(() => _trump = suit),
              ),
            ),
        ],
      ),
      const SizedBox(height: 18),

      Row(
        spacing: 8,
        children: [
          Expanded(
            child: _ActionButton(
              background: const Color(0xFFEEF3F3),
              foreground: const Color(0xFF26403F),
              onTap: () => Navigator.pop(context, const BidPass()),
              child: Text(blotL10n.blotPass),
            ),
          ),
          if (widget.canContra)
            Expanded(
              child: _ActionButton(
                background: const Color(0xFFFFF1E6),
                foreground: const Color(0xFFA4470F),
                onTap: () => Navigator.pop(context, const BidContra()),
                child: Text(blotL10n.blotContra),
              ),
            ),
        ],
      ),
      const SizedBox(height: 8),
      _ActionButton(
        background: primary,
        foreground: Colors.white,
        onTap: sendable ? () => Navigator.pop(context, BidMade(bid)) : null,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            Text(blotL10n.blotBid),
            if (bid != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: BidLabel(bid, size: 15),
              ),
          ],
        ),
      ),
    ]);
  }

  Widget _frame(List<Widget> children) => Dialog(
        backgroundColor: Colors.white,
        // A little above the middle, clear of the hand below.
        alignment: const Alignment(0, -0.3),
        elevation: 12,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      );
}

/// A round − or + button. Held down, it keeps stepping, faster and faster.
class _StepButton extends StatefulWidget {
  const _StepButton({required this.icon, required this.label, this.onStep});

  final IconData icon;
  final String label;
  final VoidCallback? onStep;

  @override
  State<_StepButton> createState() => _StepButtonState();
}

class _StepButtonState extends State<_StepButton> {
  Timer? _repeat;

  void _hold() {
    var delay = 260;
    void next() {
      final step = widget.onStep;
      if (step == null) return _stop();
      step();
      delay = math.max(50, (delay * 0.8).round());
      _repeat = Timer(Duration(milliseconds: delay), next);
    }

    next();
  }

  void _stop() {
    _repeat?.cancel();
    _repeat = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.onStep != null;
    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        onLongPressStart: on ? (_) => _hold() : null,
        onLongPressEnd: (_) => _stop(),
        onLongPressCancel: _stop,
        child: Material(
          color: on ? const Color(0xFFE2EDEC) : const Color(0xFFF3F5F5),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: widget.onStep,
            child: SizedBox.square(
              dimension: 52,
              child: Icon(
                widget.icon,
                size: 28,
                color: on ? const Color(0xFF16302F) : const Color(0xFFB4C0BF),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Capot, all the tricks: a blue button beside the value.
class _CapotButton extends StatelessWidget {
  const _CapotButton({
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final bool selected;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: blotL10n.blotCapot,
        child: Material(
          color: onTap == null
              ? const Color(0xFFD9E3E2)
              : selected
                  ? color
                  : const Color(0xFFE3EEFB),
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: SizedBox(
              width: 58,
              height: 52,
              child: Center(
                child: Text(
                  blotL10n.blotCapotShort,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: selected ? Colors.white : color,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class _TrumpButton extends StatelessWidget {
  const _TrumpButton({
    required this.suit,
    required this.selected,
    required this.ring,
    required this.onTap,
  });

  final Suit? suit;
  final bool selected;
  final Color ring;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: suit?.title ?? blotL10n.blotNoTrump,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? Colors.white : const Color(0xFFEEF3F3),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? ring : Colors.transparent,
                width: 2.5,
              ),
            ),
            child: suit == null
                ? Text(
                    blotL10n.blotNoTrump,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF26403F),
                    ),
                  )
                : SuitIcon(suit!, size: 24, color: suit!.color()),
          ),
        ),
      );
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.background,
    required this.foreground,
    required this.child,
    this.onTap,
  });

  final Color background;
  final Color foreground;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: onTap == null ? const Color(0xFFD9E3E2) : background,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: SizedBox(
            height: 52,
            child: Center(
              child: DefaultTextStyle(
                style: TextStyle(
                  fontFamily: DefaultTextStyle.of(context).style.fontFamily,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: onTap == null ? const Color(0xFF7A8C8B) : foreground,
                ),
                child: child,
              ),
            ),
          ),
        ),
      );
}

/// One player's last word in the bazar: the name, then the bid or word.
class _SaidChip extends StatelessWidget {
  const _SaidChip(this.said);

  final BazarSaid said;

  @override
  Widget build(BuildContext context) {
    const grey = Color(0xFF4F6463);
    final bid = said.bid;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF3F3),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          Text(
            said.name,
            style: const TextStyle(fontSize: 13, color: grey),
          ),
          if (bid != null)
            BidLabel(bid, size: 13)
          else
            Text(
              said.text ?? '',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: said.muted ? grey : const Color(0xFF111111),
              ),
            ),
        ],
      ),
    );
  }
}
