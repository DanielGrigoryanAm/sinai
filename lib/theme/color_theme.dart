import 'package:flutter/material.dart';

@immutable
class ColorTheme {
  final Color primary;
  final Color secondary;
  final Color backgroundPrimary;
  final Color backgroundSecondary;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;

  /// Bubbles of the user's own messages.
  final Color myBubble;

  /// Behind a chat's messages, when the chat has its own (chat → Chat
  /// colors); null is [ChatBackground.chatBackground] made from the app's
  /// background.
  final Color? chatBackgroundOverride;

  /// Bubbles of the others' messages, when the chat has its own (chat →
  /// Chat colors); null is [backgroundSecondary].
  final Color? theirBubbleOverride;

  const ColorTheme({
    required this.primary,
    required this.secondary,
    required this.backgroundPrimary,
    required this.backgroundSecondary,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.myBubble,
    this.chatBackgroundOverride,
    this.theirBubbleOverride,
  });

  ColorTheme copyWith({
    Color? secondary,
    Color? backgroundPrimary,
    Color? backgroundSecondary,
    Color? textPrimary,
    Color? textSecondary,
    Color? myBubble,
    Color? chatBackgroundOverride,
    Color? theirBubbleOverride,
  }) =>
      ColorTheme(
        primary: primary,
        secondary: secondary ?? this.secondary,
        backgroundPrimary: backgroundPrimary ?? this.backgroundPrimary,
        backgroundSecondary: backgroundSecondary ?? this.backgroundSecondary,
        textPrimary: textPrimary ?? this.textPrimary,
        textSecondary: textSecondary ?? this.textSecondary,
        border: border,
        myBubble: myBubble ?? this.myBubble,
        chatBackgroundOverride:
            chatBackgroundOverride ?? this.chatBackgroundOverride,
        theirBubbleOverride: theirBubbleOverride ?? this.theirBubbleOverride,
      );

  @override
  bool operator ==(Object other) =>
      other is ColorTheme &&
      other.primary == primary &&
      other.secondary == secondary &&
      other.backgroundPrimary == backgroundPrimary &&
      other.backgroundSecondary == backgroundSecondary &&
      other.textPrimary == textPrimary &&
      other.textSecondary == textSecondary &&
      other.border == border &&
      other.myBubble == myBubble &&
      other.chatBackgroundOverride == chatBackgroundOverride &&
      other.theirBubbleOverride == theirBubbleOverride;

  @override
  int get hashCode => Object.hash(
      primary,
      secondary,
      backgroundPrimary,
      backgroundSecondary,
      textPrimary,
      textSecondary,
      border,
      myBubble,
      chatBackgroundOverride,
      theirBubbleOverride);
}

/// Carries the user's colors in the theme, so screens rebuild when they
/// change.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors(this.colors);

  final ColorTheme colors;

  @override
  AppColors copyWith({ColorTheme? colors}) => AppColors(colors ?? this.colors);

  @override
  AppColors lerp(AppColors? other, double t) =>
      t < 0.5 || other == null ? this : other;
}

const lightColorTheme = ColorTheme(
  primary: Color(0xFF000000),
  // Matches the app icon: Tiffany accent, a light teal background.
  secondary: Color(0xFF0ABAB5),
  backgroundPrimary: Color(0xFFE2EDEC),
  backgroundSecondary: Color(0xFFFFFFFF),
  textPrimary: Colors.black,
  textSecondary: Color(0xFF8A8A8A),
  border: Color(0xFFDCDCDC),
  // A light blue, the first of "My messages" in App Colors.
  myBubble: Color(0xFFEAF5FF),
);

const darkColorTheme = ColorTheme(
  primary: Colors.blue,
  secondary: Colors.blueAccent,
  backgroundPrimary: Colors.black,
  backgroundSecondary: Color(0xFFFFEDC7),
  textPrimary: Colors.white,
  textSecondary: Colors.grey,
  border: Color(0xFFDCDCDC),
  myBubble: Color(0xFF9CC4F0),
);

extension ColorThemeExtension on BuildContext {
  ColorTheme get colorTheme {
    return Theme.of(this).extension<AppColors>()?.colors ?? lightColorTheme;
  }
}

extension ChatBackground on ColorTheme {
  /// Behind a chat's messages: the background made much darker, so the
  /// light glass notches and buttons stand out from it. A dark background
  /// stays as it is. A chat's own colour wins.
  Color get chatBackground {
    if (chatBackgroundOverride case final own?) return own;
    final hsl = HSLColor.fromColor(backgroundPrimary);
    if (hsl.lightness < 0.5) return backgroundPrimary;
    return hsl
        .withLightness((hsl.lightness - 0.24).clamp(0.0, 1.0))
        .withSaturation((hsl.saturation * 1.15).clamp(0.0, 1.0))
        .toColor();
  }
}

extension BubbleColors on ColorTheme {
  /// Bubbles of the others' messages.
  Color get theirBubble => theirBubbleOverride ?? backgroundSecondary;

  /// These colors with the text made to read on [fill] (a bubble, the
  /// chat's background): light text on a dark fill, dark on a light one.
  /// The text stays as it is where it already reads.
  ColorTheme readableOn(Color fill) {
    final darkFill = fill.computeLuminance() < 0.3;
    final darkText = textPrimary.computeLuminance() < 0.3;
    if (darkFill != darkText) return this;
    return copyWith(
      textPrimary: darkFill ? Colors.white : Colors.black,
      textSecondary:
          darkFill ? const Color(0xFFC4C7CC) : const Color(0xFF6B6B6B),
    );
  }

  /// The theme inside one bubble: [fill] as its surface, so the parts
  /// drawn in the surface colour match it, and text that reads on it.
  ColorTheme insideBubble(Color fill, {required bool mine}) =>
      readableOn(fill).copyWith(backgroundSecondary: mine ? null : fill);
}

/// Gives [child] the [colors] for the widgets under it.
class ColorThemeScope extends StatelessWidget {
  const ColorThemeScope({super.key, required this.colors, required this.child});

  final ColorTheme colors;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(extensions: [
        for (final e in theme.extensions.values)
          if (e is! AppColors) e,
        AppColors(colors),
      ]),
      child: child,
    );
  }
}
