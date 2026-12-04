import 'package:flutter/material.dart';
import 'package:sinai/features/blot/blot_models.dart';
import 'package:sinai/features/blot/blot_palette.dart';
import 'package:sinai/features/blot/widgets/blot_card.dart';
import 'package:sinai/l10n/l10n.dart';

/// A bid as the table shows it: the trump's shape (or "NT") and the value.
class BidLabel extends StatelessWidget {
  const BidLabel(
    this.bid, {
    super.key,
    this.fourColor = true,
    this.size = 14,
    this.color,
  });

  final Bid bid;
  final bool fourColor;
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
          Text(l10n.blotNoTrump, style: style)
        else
          SuitIcon(trump,
              size: size * 1.05, color: trump.color(fourColor: fourColor)),
        Text(bid.valueLabel, style: style),
      ],
    );
  }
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

/// Asks for the player's word in the bazar: a value picked with − and +,
/// a trump, then Pass, Contra or Bid. Null when closed without a word.
Future<BidAnswer?> showBidDialog(
  BuildContext context, {
  required Bid? current,
  required String? currentBy,
  required bool canContra,
}) =>
    showDialog<BidAnswer>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => BlotBidDialog(
        current: current,
        currentBy: currentBy,
        canContra: canContra,
      ),
    );

class BlotBidDialog extends StatefulWidget {
  const BlotBidDialog({
    super.key,
    required this.current,
    required this.currentBy,
    required this.canContra,
  });

  /// The highest bid so far and who made it.
  final Bid? current;
  final String? currentBy;

  /// The opponents made [current]: it can be doubled.
  final bool canContra;

  @override
  State<BlotBidDialog> createState() => _BlotBidDialogState();
}

class _BlotBidDialogState extends State<BlotBidDialog> {
  /// The values above the current bid.
  late final List<int> _values = [
    for (final v in Bid.values)
      if (v > (widget.current?.value ?? 0)) v,
  ];
  late int _index = 0;
  late Suit? _trump = widget.current?.trump ?? Suit.hearts;

  @override
  Widget build(BuildContext context) {
    final settings = BlotSettings.instance;
    final palette = settings.palette;
    final four = settings.fourColor;
    final current = widget.current;
    final canBid = _values.isNotEmpty;
    final value = canBid ? _values[_index] : null;
    final primary = palette.inner;

    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.blotYourBid,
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
                Text(
                  current == null
                      ? l10n.blotNoBidYet
                      : '${l10n.blotCurrentBid}:',
                  style: const TextStyle(fontSize: 14, color: Color(0xFF4F6463)),
                ),
                if (current != null) ...[
                  BidLabel(current, fourColor: four, size: 14),
                  Text(
                    '· ${widget.currentBy ?? ''}',
                    style: const TextStyle(
                        fontSize: 14, color: Color(0xFF4F6463)),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 18),

            // − value +
            Row(
              children: [
                _StepButton(
                  icon: Icons.remove_rounded,
                  label: l10n.blotBidLess,
                  onTap: canBid && _index > 0
                      ? () => setState(() => _index--)
                      : null,
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 150),
                    transitionBuilder: (child, a) =>
                        ScaleTransition(scale: a, child: child),
                    child: Text(
                      value == null
                          ? '—'
                          : value == Bid.capot
                              ? l10n.blotCapot
                              : '$value',
                      key: ValueKey(value),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: value == Bid.capot ? 30 : 44,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF111111),
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
                _StepButton(
                  icon: Icons.add_rounded,
                  label: l10n.blotBidMore,
                  onTap: canBid && _index < _values.length - 1
                      ? () => setState(() => _index++)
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
                      fourColor: four,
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
                    child: Text(l10n.blotPass),
                  ),
                ),
                if (widget.canContra)
                  Expanded(
                    child: _ActionButton(
                      background: const Color(0xFFFFF1E6),
                      foreground: const Color(0xFFA4470F),
                      onTap: () => Navigator.pop(context, const BidContra()),
                      child: Text(l10n.blotContra),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            _ActionButton(
              background: primary,
              foreground: Colors.white,
              onTap: value == null
                  ? null
                  : () => Navigator.pop(context, BidMade(Bid(value, _trump))),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 8,
                children: [
                  Text(l10n.blotBid),
                  if (value != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: BidLabel(Bid(value, _trump),
                          fourColor: four, size: 15),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: Material(
          color: onTap == null
              ? const Color(0xFFF3F5F5)
              : const Color(0xFFE2EDEC),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox.square(
              dimension: 56,
              child: Icon(
                icon,
                size: 30,
                color: onTap == null
                    ? const Color(0xFFB4C0BF)
                    : const Color(0xFF16302F),
              ),
            ),
          ),
        ),
      );
}

class _TrumpButton extends StatelessWidget {
  const _TrumpButton({
    required this.suit,
    required this.fourColor,
    required this.selected,
    required this.ring,
    required this.onTap,
  });

  final Suit? suit;
  final bool fourColor;
  final bool selected;
  final Color ring;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: suit?.title ?? l10n.blotNoTrump,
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
                    l10n.blotNoTrump,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF26403F),
                    ),
                  )
                : SuitIcon(suit!,
                    size: 24, color: suit!.color(fourColor: fourColor)),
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
