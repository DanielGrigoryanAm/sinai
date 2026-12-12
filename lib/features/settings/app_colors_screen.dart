import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sinai/theme/reaction_style_store.dart';
import 'package:sinai/common/color_palette.dart';
import 'package:sinai/common/custom_button.dart';
import 'package:sinai/common/emoji_text.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/theme/chat_wallpaper.dart';
import 'package:sinai/common/custom_app_bar.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/theme/chat_colors_store.dart';
import 'package:sinai/theme/theme_store.dart';
import 'package:sinai/l10n/l10n.dart';

/// The app's colors, everywhere: accent, background, cards. Picked as a
/// ready set (one circle changes all three) or one by one under the
/// "custom" circle. Opened from the profile; changes apply right away.
class AppColorsScreen extends StatelessWidget {
  const AppColorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = ThemeStore.instance;
    return ValueListenableBuilder<ColorPreset?>(
      valueListenable: store.preset,
      builder: (context, preset, _) => _ColorsScreen(
        title: l10n.appColors,
        top: _PresetPicker(selected: preset),
        slots: preset == null ? ColorSlot.app : const [],
        onPick: store.set,
        onReset: store.reset,
      ),
    );
  }
}

/// One chat's own look: its background colour first, then the pattern
/// over it, reactions and the user's message bubbles. Other chats keep
/// theirs.
class ChatColorsScreen extends StatelessWidget {
  const ChatColorsScreen({super.key, required this.chatCode});

  final String chatCode;

  @override
  Widget build(BuildContext context) {
    // Shows (and previews) the chat as it looks with its own colors.
    return ChatColorsScope(
      chatCode: chatCode,
      child: _ColorsScreen(
        title: l10n.chatColors,
        chatCode: chatCode,
        top: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SlotPicker(
              slot: ColorSlot.chatBackground,
              chatCode: chatCode,
              onPick: (c) => ChatColorsStore.instance
                  .set(chatCode, ColorSlot.chatBackground, c),
            ),
            const SizedBox(height: 20),
            _WallpaperPicker(chatCode: chatCode),
            const SizedBox(height: 20),
            _ReactionStylePicker(chatCode: chatCode),
          ],
        ),
        slots: const [ColorSlot.myBubble, ColorSlot.theirBubble],
        onPick: (slot, color) =>
            ChatColorsStore.instance.set(chatCode, slot, color),
        onReset: () {
          ChatColorsStore.instance.reset(chatCode);
          ChatWallpaperStore.instance.reset(chatCode);
          ReactionStyleStore.instance.setChips(chatCode, false);
        },
      ),
    );
  }
}

class _ColorsScreen extends StatelessWidget {
  const _ColorsScreen({
    required this.title,
    this.chatCode,
    this.top,
    required this.slots,
    required this.onPick,
    required this.onReset,
  });

  final String title;

  /// The chat whose pattern the previews show; null for the app's colors.
  final String? chatCode;
  final Widget? top;
  final List<ColorSlot> slots;
  final void Function(ColorSlot slot, Color color) onPick;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final barBottom = CustomAppBar.extentOf(context);
    return Scaffold(
      backgroundColor: colors.backgroundPrimary,
      extendBodyBehindAppBar: true,
      appBar: CustomAppBar(
        title: title,
        showBackButton: true,
        actionIcon: AppIcons.refresh,
        actionTooltip: l10n.reset,
        onAction: onReset,
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
            16, barBottom + 20, 16, 32 + MediaQuery.paddingOf(context).bottom),
        children: [
          if (top != null) ...[top!, const SizedBox(height: 20)],
          for (final slot in slots) ...[
            _SlotPicker(
              slot: slot,
              chatCode: chatCode,
              onPick: (c) => onPick(slot, c),
            ),
            const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }
}

/// The ready color sets as circles, and one more for own colors.
class _PresetPicker extends StatelessWidget {
  const _PresetPicker({required this.selected});

  final ColorPreset? selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final store = ThemeStore.instance;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.backgroundSecondary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.colorSets,
            style: context.textTheme.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          Text(
            selected == null ? l10n.colorSetsCustomHint : l10n.colorSetsHint,
            style: TextStyle(fontSize: 13, color: colors.textSecondary),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final p in ColorPreset.all)
                _Ring(
                  selected: p == selected,
                  onTap: () => store.setPreset(p),
                  child: CustomPaint(painter: _PresetPainter(p)),
                ),
              _Ring(
                selected: selected == null,
                onTap: selected == null ? null : store.startCustom,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(colors: [
                      Color(0xFFE86A8E),
                      Color(0xFFF0B45D),
                      Color(0xFF5FA777),
                      Color(0xFF0ABAB5),
                      Color(0xFF4A90D9),
                      Color(0xFF8E7CC3),
                      Color(0xFFE86A8E),
                    ]),
                  ),
                  child: Center(
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(AppIcons.palette,
                          size: 14, color: Colors.black),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A 48 pt circle with a ring around it when selected.
class _Ring extends StatelessWidget {
  const _Ring(
      {required this.selected, required this.onTap, required this.child});

  final bool selected;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 56,
        height: 56,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color:
                selected ? context.colorTheme.textPrimary : Colors.transparent,
            width: 2,
          ),
        ),
        child: ClipOval(child: SizedBox.expand(child: child)),
      ),
    );
  }
}

/// A set drawn as a circle: background on top, cards below, the accent
/// as a dot in the middle.
class _PresetPainter extends CustomPainter {
  const _PresetPainter(this.preset);

  final ColorPreset preset;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final c = rect.center;
    canvas.drawRect(rect, Paint()..color = preset.background);
    canvas.drawRect(
      Rect.fromLTRB(0, size.height * 0.55, size.width, size.height),
      Paint()..color = preset.cards,
    );
    canvas.drawCircle(
      c,
      size.width / 2 - 0.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.black.withAlpha(25),
    );
    canvas.drawCircle(c, size.width * 0.22, Paint()..color = preset.accent);
  }

  @override
  bool shouldRepaint(_PresetPainter old) => old.preset != preset;
}

class _SlotPicker extends StatelessWidget {
  const _SlotPicker({required this.slot, this.chatCode, required this.onPick});

  final ColorSlot slot;
  final String? chatCode;
  final ValueChanged<Color> onPick;

  static const _swatches = {
    ColorSlot.accent: [
      Color(0xFF0ABAB5),
      Color(0xFFE1B866),
      Color(0xFFE57373),
      Color(0xFFF06292),
      Color(0xFFBA68C8),
      Color(0xFF7986CB),
      Color(0xFF4FC3F7),
      Color(0xFF4DB6AC),
      Color(0xFF81C784),
      Color(0xFFFF8A65),
      Color(0xFF90A4AE),
    ],
    ColorSlot.background: [
      Color(0xFFE2EDEC),
      Color(0xFFF2ECDF),
      Color(0xFFF4F4F4),
      Color(0xFFE8E9EB),
      Color(0xFFDFE7F0),
      Color(0xFFE4ECE6),
      Color(0xFFF1E3E7),
      Color(0xFFE8E3F0),
      Color(0xFFF4E6DC),
      Color(0xFFDEDCD7),
      Color(0xFFDCE9E9),
    ],
    ColorSlot.surface: [
      Color(0xFFFFFFFF),
      Color(0xFFFFFBF2),
      Color(0xFFF7F7F8),
      Color(0xFFF5F9FF),
      Color(0xFFF6FBF7),
      Color(0xFFFFF7F9),
      Color(0xFFFAF7FF),
      Color(0xFFFFFAF5),
    ],
    ColorSlot.myBubble: [
      // The default first.
      Color(0xFFEAF5FF),
      Color(0xFFE3F6D3),
      Color(0xFFFFF0D2),
      Color(0xFFE6E3FA),
      Color(0xFFFFE4DA),
      Color(0xFF0ABAB5),
      Color(0xFFF3D9A4),
      Color(0xFFB9E4C9),
      Color(0xFFF7C1CF),
      Color(0xFFD4C4F3),
      Color(0xFFA8E0E6),
      Color(0xFFFFCFAE),
      Color(0xFFDADDE3),
      Color(0xFFC8E6A0),
      Color(0xFFB5C7F7),
    ],
    // After the default, the app's cards colour (added in build).
    ColorSlot.theirBubble: [
      Color(0xFFF4F4F4),
      Color(0xFFFFF6E5),
      Color(0xFFE9F7EF),
      Color(0xFFF3EEFF),
      Color(0xFFFFEEF2),
      Color(0xFFDDE6EE),
      Color(0xFF3A3F47),
      Color(0xFF2B3A4A),
      Color(0xFF1F2B24),
      Color(0xFF3B2F45),
    ],
    // After the default, made from the app's background (added in build).
    ColorSlot.chatBackground: [
      Color(0xFFB7C9B4),
      Color(0xFFC9B79B),
      Color(0xFFB4BCC6),
      Color(0xFFA9BCD6),
      Color(0xFFB3A9C6),
      Color(0xFFC4A9B2),
      Color(0xFFC7B29E),
      Color(0xFFA8A8A8),
      Color(0xFF7F9493),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final current = slot.of(colors);
    final swatches = [
      if (slot == ColorSlot.chatBackground)
        ThemeStore.instance.value.chatBackground,
      if (slot == ColorSlot.theirBubble)
        ThemeStore.instance.value.backgroundSecondary,
      ..._swatches[slot]!,
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.backgroundSecondary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            slot.label,
            style: context.textTheme.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          Text(
            slot.hint,
            style: TextStyle(fontSize: 13, color: colors.textSecondary),
          ),
          // The background shows in the pattern's preview just below.
          if (slot == ColorSlot.myBubble) ...[
            const SizedBox(height: 14),
            _ChatPreview(chatCode: chatCode),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final swatch in swatches)
                _Swatch(
                  color: swatch,
                  selected: swatch.toARGB32() == current.toARGB32(),
                  onTap: () => onPick(swatch),
                ),
              // Any colour, from the palette; shows it once picked.
              _PaletteSwatch(
                current: current,
                own: !swatches.any((s) => s.toARGB32() == current.toARGB32()),
                onPick: onPick,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The last circle: a rainbow that opens the palette, or the colour picked
/// there when it isn't one of the ready ones.
class _PaletteSwatch extends StatelessWidget {
  const _PaletteSwatch({
    required this.current,
    required this.own,
    required this.onPick,
  });

  final Color current;
  final bool own;
  final ValueChanged<Color> onPick;

  @override
  Widget build(BuildContext context) {
    final dark = current.computeLuminance() < 0.4;
    return GestureDetector(
      onTap: () async {
        final picked = await showColorPalette(context, current);
        if (picked != null) onPick(picked);
      },
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: own ? current : null,
          gradient: own ? null : _rainbow,
          border: Border.all(
            color: own
                ? context.colorTheme.textPrimary
                : Colors.black.withAlpha(25),
            width: own ? 2.5 : 1,
          ),
        ),
        child: Center(
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: own ? Colors.transparent : Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(
              AppIcons.palette,
              size: 14,
              color: own ? (dark ? Colors.white : Colors.black) : Colors.black,
            ),
          ),
        ),
      ),
    );
  }
}

const _rainbow = SweepGradient(colors: [
  Color(0xFFE86A8E),
  Color(0xFFF0B45D),
  Color(0xFF5FA777),
  Color(0xFF0ABAB5),
  Color(0xFF4A90D9),
  Color(0xFF8E7CC3),
  Color(0xFFE86A8E),
]);

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = color.computeLuminance() < 0.4;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected
                ? context.colorTheme.textPrimary
                : Colors.black.withAlpha(25),
            width: selected ? 2.5 : 1,
          ),
        ),
        child: selected
            ? Icon(
                AppIcons.check,
                size: 18,
                color: dark ? Colors.white : Colors.black,
              )
            : null,
      ),
    );
  }
}

/// A tiny chat showing the current message and text colors.
class _ChatPreview extends StatelessWidget {
  const _ChatPreview({this.chatCode});

  /// Shows this chat's emoji pattern behind the bubbles.
  final String? chatCode;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    Widget bubble(String text, Color color, {required bool mine}) => Align(
          alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(top: 6),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(15),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              text,
              style: TextStyle(
                  fontSize: 15, color: colors.readableOn(color).textPrimary),
            ),
          ),
        );

    final code = chatCode;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        // As in the chat: its own darker background.
        color: code == null ? colors.backgroundPrimary : colors.chatBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          if (code != null)
            Positioned.fill(child: ChatWallpaperView(chatCode: code)),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
            child: Column(
              children: [
                bubble(l10n.previewHi, colors.theirBubble, mine: false),
                bubble(l10n.previewGreat, colors.myBubble, mine: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The chat's background pattern: none, one of the ready ones, or the
/// user's own, scattered from the emoji typed in the field.
class _WallpaperPicker extends StatefulWidget {
  const _WallpaperPicker({required this.chatCode});

  final String chatCode;

  @override
  State<_WallpaperPicker> createState() => _WallpaperPickerState();
}

class _WallpaperPickerState extends State<_WallpaperPicker> {
  final _store = ChatWallpaperStore.instance;
  final _focus = FocusNode();
  late final _field = TextEditingController(text: () {
    final current = _store.of(widget.chatCode);
    return current != null && !current.isPreset ? current.emojis.join() : '';
  }());

  @override
  void dispose() {
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// A new layout of the typed emoji; each tap shuffles them again.
  void _generate() {
    final emojis =
        emojisIn(_field.text).toSet().take(ChatWallpaper.maxEmojis).toList();
    if (emojis.isEmpty) {
      showToast(l10n.wallpaperNeedEmoji, kind: ToastKind.error);
      _focus.requestFocus();
      return;
    }
    _focus.unfocus();
    _store.set(
        widget.chatCode, ChatWallpaper(emojis, math.Random().nextInt(1 << 31)));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    return ValueListenableBuilder(
      valueListenable: _store,
      builder: (context, _, __) {
        final current = _store.of(widget.chatCode);
        final custom = current != null && !current.isPreset;
        Widget pattern(ChatWallpaper w) => ColoredBox(
              color: colors.chatBackground,
              child: CustomPaint(
                painter: WallpaperPainter(w,
                    scale: 0.42, opacity: 0.75, lineColor: colors.textPrimary),
              ),
            );

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.backgroundSecondary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.chatWallpaper,
                style: context.textTheme.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              Text(
                l10n.chatWallpaperHint,
                style: TextStyle(fontSize: 13, color: colors.textSecondary),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _Ring(
                    selected: current == null,
                    onTap: () => _store.set(widget.chatCode, null),
                    child: ColoredBox(
                      color: colors.backgroundPrimary,
                      child: Icon(AppIcons.block,
                          size: 22, color: colors.textSecondary),
                    ),
                  ),
                  for (final p in ChatWallpaper.presets)
                    _Ring(
                      selected: p == current,
                      onTap: () => _store.set(widget.chatCode, p),
                      child: pattern(p),
                    ),
                  _Ring(
                    selected: custom,
                    onTap: () => _field.text.trim().isEmpty
                        ? _focus.requestFocus()
                        : _generate(),
                    child: custom
                        ? pattern(current)
                        : ColoredBox(
                            color: colors.backgroundPrimary,
                            child: Icon(AppIcons.add,
                                size: 22, color: colors.textSecondary),
                          ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _ChatPreview(chatCode: widget.chatCode),
              const SizedBox(height: 14),
              TextField(
                controller: _field,
                focusNode: _focus,
                style: TextStyle(fontFamily: emojiFontFamily, fontSize: 20),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _generate(),
                decoration: InputDecoration(
                  hintText: l10n.wallpaperEmojiHint,
                  hintStyle:
                      TextStyle(fontSize: 14, color: colors.textSecondary),
                  filled: true,
                  fillColor: colors.backgroundPrimary,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              CustomButton.outline(
                text: l10n.wallpaperGenerate,
                leadingIcon: AppIcons.refresh,
                onTap: _generate,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// How reactions look in one chat, for this user only: emoji filling the
/// bubble, or a small round chip under it. Each picture shows a bubble
/// with a heart the chosen way.
class _ReactionStylePicker extends StatelessWidget {
  const _ReactionStylePicker({required this.chatCode});

  final String chatCode;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final store = ReactionStyleStore.instance;
    return ValueListenableBuilder(
      valueListenable: store,
      builder: (context, _, __) {
        final chips = store.chips(chatCode);
        Widget option(bool value, String label) {
          final picked = chips == value;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => store.setChips(chatCode, value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
                decoration: BoxDecoration(
                  color: colors.backgroundPrimary,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: picked ? colors.secondary : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    _ReactionSample(chips: value),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: picked ? FontWeight.w600 : FontWeight.w400,
                        color:
                            picked ? colors.textPrimary : colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.backgroundSecondary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.reactionStyle,
                style: context.textTheme.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              Text(
                l10n.reactionStyleHint,
                style: TextStyle(fontSize: 13, color: colors.textSecondary),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  option(false, l10n.reactionsBackdrop),
                  const SizedBox(width: 10),
                  option(true, l10n.reactionsChips),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A small bubble with a heart: filling it, or in a chip under it.
class _ReactionSample extends StatelessWidget {
  const _ReactionSample({required this.chips});

  final bool chips;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    const heart = '❤️';
    final bubble = Container(
      width: 96,
      height: 34,
      decoration: BoxDecoration(
        color: colors.myBubble,
        borderRadius: BorderRadius.circular(12),
      ),
      child: chips
          ? null
          : ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: const Stack(
                children: [
                  Positioned(left: 6, top: 2, child: _Emoji(heart, 13)),
                  Positioned(left: 38, top: 12, child: _Emoji(heart, 16)),
                  Positioned(right: 8, top: 1, child: _Emoji(heart, 12)),
                  Positioned(left: 22, bottom: -3, child: _Emoji(heart, 11)),
                  Positioned(right: 26, bottom: -2, child: _Emoji(heart, 13)),
                ],
              ),
            ),
    );
    return SizedBox(
      height: 62,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          bubble,
          if (chips)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.backgroundSecondary,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.border),
                ),
                child: const _Emoji(heart, 12),
              ),
            ),
        ],
      ),
    );
  }
}

class _Emoji extends StatelessWidget {
  const _Emoji(this.emoji, this.size);

  final String emoji;
  final double size;

  @override
  Widget build(BuildContext context) => Text(
        emoji,
        style: emojiStyle.copyWith(fontSize: size, height: 1),
      );
}
