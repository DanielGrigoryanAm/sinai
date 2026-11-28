import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sinai/common/custom_button.dart';
import 'package:sinai/router/app_router.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/l10n/l10n.dart';

@RoutePage()
class ChatReadyScreen extends StatefulWidget {
  const ChatReadyScreen({
    super.key,
    required this.chatCode,
    required this.chatName,
  });

  final String chatCode;
  final String chatName;

  @override
  State<ChatReadyScreen> createState() => _ChatReadyScreenState();
}

class _ChatReadyScreenState extends State<ChatReadyScreen> {
  bool _copied = false;

  Future<void> _copyCode() async {
    await Clipboard.setData(ClipboardData(text: widget.chatCode));
    if (!mounted) return;
    setState(() => _copied = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _copied = false);
  }

  Future<void> _shareCode(BuildContext buttonContext) async {
    // iPad needs an anchor rect for the share popover.
    final box = buttonContext.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        text: l10n.shareChatText(widget.chatName, widget.chatCode),
        sharePositionOrigin:
            box != null ? box.localToGlobal(Offset.zero) & box.size : null,
      ),
    );
  }

  void _enterChat() {
    context.router.replace(
      ChatRoute(chatCode: widget.chatCode, chatName: widget.chatName),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;

    return Scaffold(
      backgroundColor: colors.backgroundPrimary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(30, 0, 30, 30),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: colors.secondary.withAlpha(40),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            AppIcons.chat,
                            color: colors.secondary,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          l10n.chatReady,
                          textAlign: TextAlign.center,
                          style: text.titleLarge.copyWith(fontSize: 24),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.shareCodeToInvite,
                          textAlign: TextAlign.center,
                          style: text.bodyLarge
                              .copyWith(color: colors.textSecondary),
                        ),
                        const SizedBox(height: 32),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 28,
                          ),
                          decoration: BoxDecoration(
                            color: colors.backgroundSecondary,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: colors.border),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x14000000),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Text(
                                l10n.chatCodeCaps,
                                style: text.bodySmall.copyWith(
                                  letterSpacing: 0.8,
                                  color: colors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: SelectableText(
                                  widget.chatCode,
                                  style: text.titleLarge.copyWith(
                                    fontSize: 40,
                                    letterSpacing: 4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          spacing: 14,
                          children: [
                            Expanded(
                              child: _OutlineAction(
                                icon: _copied ? AppIcons.check : AppIcons.copy,
                                label: _copied ? l10n.copied : l10n.copy,
                                onTap: _copyCode,
                              ),
                            ),
                            Expanded(
                              child: Builder(
                                builder: (buttonContext) => _OutlineAction(
                                  icon: AppIcons.share,
                                  label: l10n.share,
                                  onTap: () => _shareCode(buttonContext),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              CustomButton.primary(
                text: l10n.enterChat,
                onTap: _enterChat,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OutlineAction extends StatelessWidget {
  const _OutlineAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = context.colorTheme.secondary;

    return Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 52,
          // A long label ("Պատճենված է") shrinks to the button's width.
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  Icon(icon, color: color, size: 20),
                  Text(
                    label,
                    maxLines: 1,
                    style: context.textTheme.titleSmall.copyWith(color: color),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
