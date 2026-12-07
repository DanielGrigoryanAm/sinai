import 'package:flutter/material.dart';
import 'package:sinai/features/blot/blot_models.dart';
import 'package:sinai/features/blot/blot_palette.dart';
import 'package:sinai/features/blot/widgets/blot_card.dart';
import 'package:sinai/features/chat/widgets/edge_tab.dart';
import 'package:sinai/features/blot/blot_l10n.dart';

/// The player's own look of the table: one of the palettes and the deck
/// of cards. Changes show right away and stay on the device.
Future<void> showBlotSettings(BuildContext context) => showModalBottomSheet(
      context: context,
      // The glass is the sheet's own, cut to its round top.
      backgroundColor: Colors.transparent,
      barrierColor: Glass.overlayBarrier,
      elevation: 0,
      isScrollControlled: true,
      // The same clear glass as every sheet.
      builder: (context) => GlassShape(
        shape: const _SheetShape(),
        blur: Glass.chatBlur,
        child: Material(
          color: Glass.tint(Glass.overlayTint, opacity: Glass.overlayOpacity),
          child: OverlayGlassContent(
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // The bar saying it can be pulled down, as on every sheet.
                _Grabber(),
                Flexible(child: _BlotSettingsSheet()),
              ],
            ),
          ),
        ),
      ),
    );

/// The sheet's outline: round at the top, square at the bottom edge.
class _SheetShape extends CustomClipper<Path> with GlassEdge {
  const _SheetShape();

  @override
  AxisDirection get attachedTo => AxisDirection.down;

  @override
  Path getClip(Size size) => Path()
    ..addRRect(
      const BorderRadius.vertical(top: Radius.circular(28))
          .toRRect(Offset.zero & size),
    );

  @override
  bool shouldReclip(_SheetShape oldClipper) => false;
}

class _Grabber extends StatelessWidget {
  const _Grabber();

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 10, bottom: 14),
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(45),
          borderRadius: BorderRadius.circular(2),
        ),
      );
}

class _BlotSettingsSheet extends StatelessWidget {
  const _BlotSettingsSheet();

  @override
  Widget build(BuildContext context) {
    final settings = BlotSettings.instance;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  blotL10n.blotTableColors,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111111),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  spacing: 10,
                  children: [
                    for (final p in BlotPalette.all)
                      Expanded(
                        child: _PaletteTile(
                          palette: p,
                          selected: settings.palette.id == p.id,
                          onTap: () => settings.setPalette(p),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  blotL10n.blotCards,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111111),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  spacing: 10,
                  children: [
                    for (final d in BlotDeck.values)
                      Expanded(
                        child: _DeckTile(
                          deck: d,
                          selected: settings.deck == d,
                          accent: settings.palette.inner,
                          onTap: () => settings.setDeck(d),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PaletteTile extends StatelessWidget {
  const _PaletteTile({
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final BlotPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: palette.name,
        child: GestureDetector(
          onTap: onTap,
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                height: 96,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: palette.felt,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: selected ? palette.accent : Colors.transparent,
                    width: 3,
                  ),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: palette.inner,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: [
                      BlotCardView(
                        card: const BlotCard(Rank.ace, Suit.spades),
                        width: 28,
                        ring: palette.accent,
                      ),
                      BlotCardView(
                        card: const BlotCard(Rank.jack, Suit.diamonds),
                        width: 28,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                palette.name,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: const Color(0xFF111111),
                ),
              ),
            ],
          ),
        ),
      );
}

class _DeckTile extends StatelessWidget {
  const _DeckTile({
    required this.deck,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final BlotDeck deck;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: deck.title,
        child: GestureDetector(
          onTap: onTap,
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                height: 96,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF3F2),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: selected ? accent : Colors.transparent,
                    width: 3,
                  ),
                ),
                alignment: Alignment.center,
                child: SizedBox(
                  width: 74,
                  height: 66,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0,
                        top: 4,
                        child: Transform.rotate(
                          angle: -0.12,
                          child: BlotCardView(
                            card: const BlotCard(Rank.king, Suit.hearts),
                            width: 42,
                            deck: deck,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        top: 4,
                        child: Transform.rotate(
                          angle: 0.12,
                          child: BlotCardView(
                            card: const BlotCard(Rank.ace, Suit.spades),
                            width: 42,
                            deck: deck,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              // One line: a long name (Ֆրանսիական) gets smaller instead.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  deck.title,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: const Color(0xFF111111),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
