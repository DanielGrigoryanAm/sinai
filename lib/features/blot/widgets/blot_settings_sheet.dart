import 'package:flutter/material.dart';
import 'package:sinai/features/blot/blot_models.dart';
import 'package:sinai/features/blot/blot_palette.dart';
import 'package:sinai/features/blot/widgets/blot_card.dart';
import 'package:sinai/l10n/l10n.dart';

/// The player's own look of the table: one of the palettes and the
/// four-colour deck. Changes show right away and stay on the device.
Future<void> showBlotSettings(BuildContext context) => showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const _BlotSettingsSheet(),
    );

class _BlotSettingsSheet extends StatelessWidget {
  const _BlotSettingsSheet();

  @override
  Widget build(BuildContext context) {
    final settings = BlotSettings.instance;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.blotTableColors,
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
                        fourColor: settings.fourColor,
                        onTap: () => settings.setPalette(p),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: settings.fourColor,
                activeTrackColor: settings.palette.inner,
                onChanged: settings.setFourColor,
                title: Text(
                  l10n.blotFourColor,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF111111),
                  ),
                ),
                subtitle: Text(
                  l10n.blotFourColorHint,
                  style:
                      const TextStyle(fontSize: 13, color: Color(0xFF4F6463)),
                ),
              ),
            ],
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
    required this.fourColor,
    required this.onTap,
  });

  final BlotPalette palette;
  final bool selected;
  final bool fourColor;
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
                        fourColor: fourColor,
                        ring: palette.accent,
                      ),
                      BlotCardView(
                        card: const BlotCard(Rank.jack, Suit.diamonds),
                        width: 28,
                        fourColor: fourColor,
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
