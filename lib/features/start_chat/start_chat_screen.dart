import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sinai/api/api_client.dart';
import 'package:sinai/api/auth_api.dart';
import 'package:sinai/api/chats_api.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/chat_avatar.dart';
import 'package:sinai/common/custom_app_bar.dart';
import 'package:sinai/common/custom_button.dart';
import 'package:sinai/common/settings_section.dart';
import 'package:sinai/features/invite/qr_scanner_screen.dart';
import 'package:sinai/features/profile/person_profile_screen.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/router/app_router.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';

/// One field for any code: a group's (6 characters) or a person's (8).
/// What the code belongs to shows as a card under the field; the card
/// opens the chat (Join stands where its field is until the user joins)
/// or the person's profile. Scanning a QR code is at the bottom.
@RoutePage()
class StartChatScreen extends StatefulWidget {
  const StartChatScreen({super.key});

  @override
  State<StartChatScreen> createState() => _StartChatScreenState();
}

/// A group's code is this long; a person's is [_personLength].
const _groupLength = 6;
const _personLength = 8;

/// What a code was found to be.
sealed class _Found {
  const _Found();
}

class _FoundGroup extends _Found {
  const _FoundGroup({
    required this.code,
    required this.name,
    required this.members,
    required this.member,
    this.photoUrl,
    this.private = false,
  });

  final String code;
  final String name;
  final int members;

  /// The user is in it already: the card just opens it.
  final bool member;
  final String? photoUrl;

  /// Joined by a request: no messages before that.
  final bool private;
}

class _FoundPerson extends _Found {
  const _FoundPerson(this.person);

  final Person person;
}

class _StartChatScreenState extends State<StartChatScreen> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  /// The code the card or [_error] is about.
  String _looked = '';
  _Found? _found;
  String? _error;
  bool _looking = false;

  /// Six characters may be the start of a person's code: looked up only
  /// once typing stops, so a half-typed person's code doesn't count as a
  /// wrong group code (those are limited).
  Timer? _wait;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _wait?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  String get _code => _controller.text.trim().toUpperCase();

  void _changed() {
    _wait?.cancel();
    final code = _code;
    setState(() {
      if (code != _looked) {
        _found = null;
        _error = null;
        _looked = '';
      }
    });
    if (code.length == _personLength) {
      _lookUp(code);
    } else if (code.length == _groupLength) {
      _wait = Timer(const Duration(milliseconds: 700), () => _lookUp(code));
    }
  }

  Future<void> _paste() async {
    final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text ?? '';
    final code = _codeIn(text);
    if (code.isEmpty || !mounted) return;
    _controller.text = code;
    _changed();
  }

  /// The code in pasted text: a bare code, or the last part of an invite
  /// link (…/c/CODE, …/u/CODE).
  static String _codeIn(String text) {
    final link = RegExp(r'/[cu]/([A-Za-z0-9]+)').firstMatch(text);
    final raw = link?.group(1) ?? text;
    final code = raw.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
    return code.substring(0, code.length.clamp(0, _personLength));
  }

  void _clear() {
    _controller.clear();
    _changed();
    _focus.requestFocus();
  }

  Future<void> _lookUp(String code) async {
    final person = code.length == _personLength;
    if (person && code == AuthApi.instance.current.value?.code.toUpperCase()) {
      setState(() {
        _looked = code;
        _error = l10n.ownQrCode;
      });
      return;
    }
    setState(() {
      _looked = code;
      _found = null;
      _error = null;
      _looking = true;
    });
    _Found? found;
    String? error;
    try {
      if (person) {
        found = _FoundPerson(await ChatsApi.instance.person(code));
      } else {
        final group = await ChatsApi.instance.groupPreview(code);
        if (group['removed'] == true) {
          error = l10n.removedFromChat;
        } else {
          final name = (group['name'] as String?)?.trim() ?? '';
          found = _FoundGroup(
            code: code,
            name: name.isEmpty ? code : name,
            members: (group['members'] as num?)?.toInt() ?? 0,
            member: group['member'] == true,
            photoUrl: ChatsApi.fileUrl(group['photoUrl']),
            private: group['private'] == true,
          );
        }
      }
    } on ApiException catch (e) {
      error = e.isNotFound
          ? (person ? l10n.noOneHasCode : l10n.chatNotFoundGeneric)
          : e.readable;
    } catch (e) {
      debugPrint('Looking up $code failed: $e');
      error = l10n.checkInternetTryAgain;
    }
    // Typed on meanwhile: this answer is about another code.
    if (!mounted || _looked != code || _code != code) return;
    setState(() {
      _looking = false;
      _found = found;
      _error = error;
    });
    // The card is the next step: the keyboard steps aside for it.
    if (found != null) _focus.unfocus();
  }

  void _open(_Found found) {
    switch (found) {
      case _FoundGroup(
          :final code,
          :final name,
          :final members,
          :final member,
          :final private,
          :final photoUrl,
        ):
        // Back from the chat leads to the chats list, not here.
        context.router.replace(ChatRoute(
          chatCode: code,
          chatName: name,
          guest: !member,
          members: members,
          private: private,
          photoUrl: photoUrl,
        ));
      case _FoundPerson(:final person):
        CodeProfileScreen.open(Navigator.of(context), person);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final code = _code;

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        appBar: CustomAppBar(title: l10n.enterChatCode, showBackButton: true),
        extendBodyBehindAppBar: true,
        backgroundColor: colors.backgroundPrimary,
        body: ListView(
          padding: EdgeInsets.fromLTRB(
            20,
            CustomAppBar.extentOf(context) + 12,
            20,
            24,
          ),
          children: [
            SettingsSection(
              label: l10n.codeFieldLabel,
              rows: [
                SettingsRow(
                  trailing: _looking
                      ? SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colors.secondary,
                          ),
                        )
                      : code.isEmpty
                          ? SettingsRowAction(label: l10n.paste, onTap: _paste)
                          : GestureDetector(
                              onTap: _clear,
                              child: Icon(
                                AppIcons.close,
                                size: 16,
                                color: colors.textSecondary,
                                semanticLabel: l10n.clear,
                              ),
                            ),
                  child: SettingsField(
                    controller: _controller,
                    focusNode: _focus,
                    hintText: l10n.codeFieldHint,
                    letterSpacing: 2,
                    textCapitalization: TextCapitalization.characters,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
                      LengthLimitingTextInputFormatter(_personLength),
                      _UpperCase(),
                    ],
                    onChanged: (_) => _changed(),
                    onSubmitted: (_) {
                      final code = _code;
                      if (code.length == _groupLength && _looked != code) {
                        _wait?.cancel();
                        _lookUp(code);
                      }
                    },
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                l10n.codeKindsHint,
                style: context.textTheme.bodySmall.copyWith(
                  fontSize: 13,
                  color: colors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _found != null
                  ? _ResultCard(
                      key: ValueKey(_looked),
                      found: _found!,
                      onTap: () => _open(_found!),
                    )
                  : _error != null
                      ? Padding(
                          key: ValueKey('error$_looked'),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            _error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
            ),
          ],
        ),
        // Above the keyboard, which is up from the start.
        bottomNavigationBar: Builder(
          builder: (context) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: CustomButton.outline(
                  text: l10n.scanQr,
                  leadingIcon: Icons.qr_code_scanner_rounded,
                  onTap: () => QrScannerScreen.open(context),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The group or person a code belongs to; a tap opens it.
class _ResultCard extends StatelessWidget {
  const _ResultCard({super.key, required this.found, required this.onTap});

  final _Found found;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final (title, subtitle, photoUrl) = switch (found) {
      _FoundGroup(
        :final name,
        :final members,
        :final member,
        :final photoUrl,
        :final private,
      ) =>
        (
          name,
          member
              ? l10n.alreadyMember
              : '${private ? l10n.privateGroup : l10n.groupLabel} · '
                  '${l10n.membersCount(members)}',
          photoUrl,
        ),
      _FoundPerson(:final person) => (
          person.name.isEmpty ? l10n.noName : person.name,
          person.about.isEmpty
              ? l10n.profile
              : '${l10n.profile} · ${person.about}',
          person.photoUrl,
        ),
    };
    return Material(
      color: colors.backgroundSecondary,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          child: Row(
            spacing: 12,
            children: [
              ChatAvatar(title: title, photoUrl: photoUrl, size: 48),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                AppIcons.arrowRight,
                size: 18,
                color: colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpperCase extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) =>
      newValue.copyWith(text: newValue.text.toUpperCase());
}
