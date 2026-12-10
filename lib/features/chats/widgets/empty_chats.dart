import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sinai/api/auth_api.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/custom_button.dart';
import 'package:sinai/features/chats/widgets/chats_notch.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';

/// The chats list with no chats at all: how chats work here (a six-letter
/// code), the user's own code to copy, and the two first steps as big
/// buttons: join by a code, or share one's own.
class EmptyChats extends StatefulWidget {
  const EmptyChats({super.key, required this.onJoin, required this.onShare});

  /// Opens the screen to enter a chat's code.
  final VoidCallback onJoin;

  /// Shares the user's own link and code.
  final VoidCallback onShare;

  @override
  State<EmptyChats> createState() => _EmptyChatsState();
}

class _EmptyChatsState extends State<EmptyChats> {
  bool _copied = false;

  Future<void> _copy(String code) async {
    HapticFeedback.selectionClick();
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    setState(() => _copied = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              ChatsNotch.extentOf(context) + 16,
              20,
              MediaQuery.paddingOf(context).bottom + 90,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.noChatsYet,
                  textAlign: TextAlign.center,
                  style: text.titleSmall.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.backgroundSecondary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                    child: Column(
                      children: [
                        Text(
                          l10n.chatIsCodeTitle,
                          textAlign: TextAlign.center,
                          style: text.bodyLarge.copyWith(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.chatIsCodeBody,
                          textAlign: TextAlign.center,
                          style: text.bodyLarge.copyWith(
                            fontSize: 14,
                            height: 1.4,
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.yourCode.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ValueListenableBuilder(
                          valueListenable: AuthApi.instance.current,
                          builder: (context, me, _) =>
                              _codeRow(colors, me?.code),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                CustomButton.primary(
                  text: l10n.enterChatCode,
                  leadingIcon: AppIcons.chat,
                  onTap: widget.onJoin,
                ),
                const SizedBox(height: 10),
                CustomButton.outline(
                  text: l10n.shareMyCode,
                  leadingIcon: AppIcons.share,
                  onTap: widget.onShare,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The code in a box, like inline code, with a Copy button beside it.
  Widget _codeRow(ColorTheme colors, String? code) {
    final ready = code != null && code.isNotEmpty;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 8,
      children: [
        GestureDetector(
          onTap: ready ? () => _copy(code) : null,
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.backgroundPrimary,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.border),
            ),
            child: Text(
              ready ? code : '······',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: 3,
                color: ready ? colors.textPrimary : colors.textSecondary,
              ),
            ),
          ),
        ),
        TextButton.icon(
          onPressed: ready ? () => _copy(code) : null,
          icon: Icon(_copied ? AppIcons.check : AppIcons.copy, size: 18),
          label: Text(_copied ? l10n.copied : l10n.copy),
          style: TextButton.styleFrom(
            foregroundColor: colors.secondary,
            minimumSize: const Size(0, 44),
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
