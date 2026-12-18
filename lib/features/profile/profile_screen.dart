import 'package:auto_route/auto_route.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sinai/features/chat/chat_sounds.dart';
import 'package:sinai/common/glass_switch.dart';
import 'package:sinai/common/app_sheet.dart';
import 'package:sinai/common/profile_cover.dart';
import 'package:sinai/common/photo_crop_screen.dart';
import 'package:sinai/api/auth_api.dart';
import 'package:sinai/auth/account_link.dart';
import 'package:sinai/auth/repository/auth_repository.dart';
import 'package:sinai/common/confirm_dialog.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/features/account/account_options.dart';
import 'package:sinai/features/chat/widgets/image_viewer_screen.dart';
import 'package:sinai/common/toast.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sinai/common/pull_notch_bar.dart';
import 'package:sinai/features/invite/invite_qr.dart';
import 'package:sinai/features/chat/widgets/notch_menu.dart';
import 'package:sinai/common/settings_section.dart';
import 'package:sinai/features/settings/app_colors_screen.dart';
import 'package:sinai/features/settings/language_screen.dart';
import 'package:sinai/features/settings/ringtone_screen.dart';
import 'package:sinai/features/call/ringtones.dart';
import 'package:sinai/features/safety/blocked_people_screen.dart';
import 'package:sinai/features/start_chat/bloc/chat_bloc.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/theme/glass_store.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/features/invite/invite_links.dart';
import 'package:url_launcher/url_launcher.dart';

@RoutePage()
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChatBloc(),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatefulWidget {
  const _ProfileView();

  @override
  State<_ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<_ProfileView> {
  /// The saved profile, shown at once; [_loadProfile] refreshes it.
  final ApiUser? _cached = AuthApi.instance.current.value;

  late String _savedName = _cached?.name.trim().isNotEmpty == true
      ? _cached!.name.trim()
      : FirebaseAuth.instance.currentUser?.displayName?.trim() ?? '';
  late final TextEditingController _nameController =
      TextEditingController(text: _savedName);
  final _nameFocus = FocusNode();
  bool _saving = false;

  bool _signingOut = false;
  bool _deleting = false;

  /// The photo full screen, as uploaded (square, not the circle); with
  /// no photo yet, picks one.
  void _openPhoto() {
    final url = _photoUrl;
    if (url == null) {
      _pickPhoto();
      return;
    }
    // Closing the viewer must not bring the keyboard back for the name.
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ImageViewerScreen(imageUrl: url)),
    );
  }

  /// Asks what to do with the photo: pick one, or remove the current one.
  Future<void> _onPhotoTap() async {
    if (_photoUrl == null) return _pickPhoto();
    final choice = await showAppSheet<String>(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetAction(
              icon: AppIcons.addImage,
              label: l10n.chooseNewPhoto,
              onTap: () => Navigator.pop(context, 'pick'),
            ),
            SheetAction(
              icon: AppIcons.trash,
              color: const Color(0xFFDC2626),
              labelColor: const Color(0xFFDC2626),
              label: l10n.removePhoto,
              onTap: () => Navigator.pop(context, 'remove'),
            ),
          ],
        ),
      ),
    );
    if (choice == 'pick') await _pickPhoto();
    if (choice == 'remove') await _removePhoto();
  }

  Future<void> _pickPhoto() async {
    try {
      final photo = await pickRoundPhoto(context);
      if (photo == null || !mounted) return;
      setState(() => _uploadingPhoto = true);
      final me = await AuthApi.instance.setPhoto(photo.bytes, photo.type);
      if (mounted) setState(() => _photoUrl = me.photoUrl);
    } catch (e) {
      debugPrint('Changing the profile photo failed: $e');
      showToast(l10n.couldNotChangePhoto, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  Future<void> _removePhoto() async {
    setState(() => _uploadingPhoto = true);
    try {
      await AuthApi.instance.removePhoto();
      if (mounted) setState(() => _photoUrl = null);
    } catch (e) {
      debugPrint('Removing the profile photo failed: $e');
      showToast(l10n.couldNotRemovePhoto, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  Future<void> _signOut() async {
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.signOutTitle,
      message: l10n.signOutBody,
      confirmLabel: l10n.signOut,
      destructive: true,
      icon: AppIcons.logout,
    );
    if (!confirmed || !mounted) return;
    setState(() => _signingOut = true);
    await signOut(context);
  }

  Future<void> _deleteAccount() async {
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.deleteAccountTitle,
      message: l10n.deleteAccountBody,
      confirmLabel: l10n.deleteAccount,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _deleting = true);
    try {
      await deleteAccount(context);
    } on SignInCancelled {
      // Backed out in Apple's window.
      if (mounted) setState(() => _deleting = false);
    } catch (e) {
      debugPrint('Deleting the account failed: $e');
      showToast(l10n.couldNotDeleteAccount, kind: ToastKind.error);
      if (mounted) setState(() => _deleting = false);
    }
  }

  /// The user's own code, once known (saved or from the backend).
  late String? _code = _cached?.code.isNotEmpty == true ? _cached!.code : null;

  /// The notch pulled down: the QR code and the code under the title.
  bool _codeOpen = false;
  final _notch = GlobalKey<PullNotchBarState>();

  @override
  void initState() {
    super.initState();
    _loadCode();
    _showQrHint();
  }

  /// Set once the notch has shown the QR code by itself.
  static const _qrHintKey = 'profile_qr_hint_shown';

  /// The first time the profile opens, the notch opens by itself to show
  /// the QR code, stays half a second and folds: a hint of where it is.
  Future<void> _showQrHint() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_qrHintKey) ?? false) return;
    // After the screen has slid in, and once there is a code to show.
    await Future<void>.delayed(const Duration(milliseconds: 450));
    for (var i = 0; i < 30 && mounted && _code == null; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    final notch = _notch.currentState;
    if (!mounted || _code == null || notch == null || _codeOpen) return;
    notch.set(true);
    await prefs.setBool(_qrHintKey, true);
    // The notch takes about a quarter second to open, then half a second.
    await Future<void>.delayed(const Duration(milliseconds: 260 + 500));
    if (mounted) _notch.currentState?.set(false);
  }

  /// The profile photo; null shows the first letter.
  late String? _photoUrl = _cached?.photoUrl;
  bool _uploadingPhoto = false;

  Future<void> _loadCode() async {
    try {
      final me = await AuthApi.instance.me();
      if (!mounted) return;
      setState(() {
        if (me.code.isNotEmpty) _code = me.code;
        if (!_uploadingPhoto) _photoUrl = me.photoUrl;
        // A name changed elsewhere, unless one is being typed or saved.
        final name = me.name.trim();
        if (name.isNotEmpty &&
            !_saving &&
            _nameController.text.trim() == _savedName) {
          _savedName = name;
          _nameController.text = name;
        }
      });
    } catch (e) {
      debugPrint('Could not load the profile: $e');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _save(String name) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _saving = true);
    context.read<ChatBloc>().add(SetUserNameEvent(name));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    final name = _nameController.text.trim();
    final canSave = name.isNotEmpty && name != _savedName && !_saving;
    final initialSource = name.isNotEmpty ? name : _savedName;

    return BlocListener<ChatBloc, ChatState>(
      listener: (context, state) {
        if (state is UserNameSaved) {
          setState(() {
            _saving = false;
            _savedName = state.name;
          });
          showToast(l10n.nameSaved, kind: ToastKind.success);
        }
        if (state is ChatError) {
          setState(() => _saving = false);
          showToast(state.message, kind: ToastKind.error);
        }
      },
      child: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Scaffold(
          backgroundColor: colors.backgroundPrimary,
          body: Stack(children: [
            SafeArea(
              top: false,
              // Scrollable so the form stays reachable above the keyboard.
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ProfileCover(
                      name: _savedName.isEmpty ? l10n.noNameYet : _savedName,
                      initial: initialSource.isEmpty ? '?' : initialSource,
                      nameMuted: _savedName.isEmpty,
                      photoUrl: _photoUrl,
                      busy: _uploadingPhoto,
                      onPhotoTap: _uploadingPhoto ? null : _openPhoto,
                      onCameraTap: _uploadingPhoto ? null : _onPhotoTap,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SettingsSection(
                            label: l10n.profileSectionYou,
                            rows: [
                              SettingsRow(
                                leading: const Icon(AppIcons.user),
                                trailing: _saving
                                    ? SizedBox.square(
                                        dimension: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: colors.secondary,
                                        ),
                                      )
                                    : canSave
                                        ? GestureDetector(
                                            onTap: () => _save(name),
                                            child: Text(
                                              l10n.save,
                                              style: text.bodyLarge.copyWith(
                                                fontWeight: FontWeight.w700,
                                                color: colors.secondary,
                                              ),
                                            ),
                                          )
                                        // Shows the name can be changed; a tap
                                        // opens the keyboard.
                                        : GestureDetector(
                                            onTap: _nameFocus.requestFocus,
                                            child: Icon(
                                              AppIcons.edit,
                                              size: 18,
                                              color: colors.textSecondary,
                                            ),
                                          ),
                                child: TextField(
                                  controller: _nameController,
                                  focusNode: _nameFocus,
                                  cursorColor: colors.secondary,
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.done,
                                  style: text.bodyLarge.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                                  onChanged: (_) => setState(() {}),
                                  onSubmitted: (_) {
                                    if (canSave) _save(name);
                                  },
                                  decoration: InputDecoration(
                                    isDense: true,
                                    hintText: l10n.enterYourName,
                                    hintStyle: text.bodyLarge
                                        .copyWith(color: colors.textSecondary),
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                              _AboutRow(initial: _cached?.about ?? ''),
                              // The code lives in the notch; this row says
                              // so and opens it.
                              SettingsRow(
                                leading: const Icon(Icons.qr_code_rounded),
                                onTap: () => _notch.currentState?.set(true),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _code ?? '',
                                      style: text.bodySmall.copyWith(
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.5,
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Icon(
                                      AppIcons.arrowRight,
                                      size: 18,
                                      color: colors.textSecondary,
                                    ),
                                  ],
                                ),
                                child: Text(l10n.yourCode),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          SettingsSection(
                            label: l10n.appearance,
                            rows: [
                              SettingsRow(
                                leading: const Icon(AppIcons.palette),
                                trailing: Icon(
                                  AppIcons.arrowRight,
                                  size: 18,
                                  color: colors.textSecondary,
                                ),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const AppColorsScreen(),
                                  ),
                                ),
                                child: Text(l10n.appColors),
                              ),
                              ValueListenableBuilder(
                                valueListenable: GlassStore.instance,
                                builder: (context, glass, _) => SettingsRow(
                                  leading: const Icon(Icons.blur_on_rounded),
                                  onTap: () => GlassStore.instance.set(!glass),
                                  trailing: GlassSwitch(
                                    value: glass,
                                    onChanged: GlassStore.instance.set,
                                  ),
                                  child: Text(l10n.glassDesign),
                                ),
                              ),
                              SettingsRow(
                                leading: const Icon(Icons.language_rounded),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      LocaleStore.instance.value == null
                                          ? l10n.languageSystem
                                          : appLanguages
                                              .firstWhere((l) =>
                                                  l.code ==
                                                  LocaleStore.instance.value)
                                              .name,
                                      style: text.bodySmall.copyWith(
                                          color: colors.textSecondary),
                                    ),
                                    const SizedBox(width: 6),
                                    Icon(
                                      AppIcons.arrowRight,
                                      size: 18,
                                      color: colors.textSecondary,
                                    ),
                                  ],
                                ),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const LanguageScreen(),
                                  ),
                                ),
                                child: Text(l10n.language),
                              ),
                              _SoundRow(
                                store: Ringtones.instance,
                                icon: Icons.music_note_rounded,
                                label: l10n.ringtone,
                              ),
                              _SoundRow(
                                store: Ringtones.messages,
                                icon: Icons.notifications_active_rounded,
                                label: l10n.messageSound,
                              ),
                              _SoundSwitch(
                                flag: ChatSounds.instance.sent,
                                set: ChatSounds.instance.setSent,
                                icon: Icons.north_east_rounded,
                                label: l10n.soundSent,
                              ),
                              _SoundSwitch(
                                flag: ChatSounds.instance.received,
                                set: ChatSounds.instance.setReceived,
                                icon: Icons.south_west_rounded,
                                label: l10n.soundReceived,
                              ),
                              _SoundSwitch(
                                flag: ChatSounds.instance.typing,
                                set: ChatSounds.instance.setTyping,
                                icon: Icons.keyboard_rounded,
                                label: l10n.soundTyping,
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                            child: Text(
                              l10n.glassDesignHint,
                              style: text.bodySmall.copyWith(
                                fontSize: 13,
                                height: 1.35,
                                color: colors.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const _PrivacySection(),
                          if (AccountSection.enabled) ...[
                            const SizedBox(height: 24),
                            const AccountSection(),
                          ],
                          const SizedBox(height: 24),
                          SettingsSection(
                            // Under the phone section's own "Account" title
                            // when that one is shown.
                            label: AccountSection.enabled ? null : l10n.account,
                            rows: [
                              SettingsRow(
                                leading: const Icon(AppIcons.logout),
                                color: const Color(0xFFDC2626),
                                onTap: _signingOut ? null : _signOut,
                                trailing: _signingOut
                                    ? const SizedBox.square(
                                        dimension: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Color(0xFFDC2626),
                                        ),
                                      )
                                    : null,
                                child: Text(l10n.signOut),
                              ),
                              SettingsRow(
                                leading: const Icon(AppIcons.trash),
                                color: const Color(0xFFDC2626),
                                onTap: _deleting || _signingOut
                                    ? null
                                    : _deleteAccount,
                                trailing: _deleting
                                    ? const SizedBox.square(
                                        dimension: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Color(0xFFDC2626),
                                        ),
                                      )
                                    : null,
                                child: Text(l10n.deleteAccount),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          SettingsSection(
                            rows: [
                              SettingsRow(
                                leading: const Icon(AppIcons.shieldCheck),
                                onTap: () => launchUrl(
                                  Uri.parse('https://sinaisar.app/privacy'),
                                  mode: LaunchMode.externalApplication,
                                ),
                                child: Text(l10n.privacyPolicy),
                              ),
                              SettingsRow(
                                leading: const Icon(AppIcons.link),
                                onTap: () => launchUrl(
                                  Uri.parse('https://sinaisar.app/terms'),
                                  mode: LaunchMode.externalApplication,
                                ),
                                child: Text(l10n.termsOfUse),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Dims the profile while the code is shown; a tap or a swipe
            // up folds it.
            Positioned.fill(
              child: IgnorePointer(
                ignoring: !_codeOpen,
                child: GestureDetector(
                  onTap: () => _notch.currentState?.set(false),
                  onVerticalDragUpdate: (d) {
                    if (d.delta.dy < -4) _notch.currentState?.set(false);
                  },
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 220),
                    opacity: _codeOpen ? 1 : 0,
                    child: ColoredBox(
                      color: colors.backgroundPrimary.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ),
            ),
            // The title in a notch; pulled down it shows the user's code
            // as a big QR code, with the code and copy under it.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: PullNotchBar(
                key: _notch,
                title: l10n.profile,
                initiallyOpen: false,
                onOpenChanged: (open) => setState(() => _codeOpen = open),
                menu: _CodeMenu(code: _code),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// The user's code in the notch: a big QR code of the invite link (a phone
/// camera opens it, the app or the store), and under it the code itself
/// in a small box with copy and share icons; a tap on the code copies.
class _CodeMenu extends StatefulWidget {
  const _CodeMenu({required this.code});

  /// Null while it loads.
  final String? code;

  static const _qrSize = 210.0;

  @override
  State<_CodeMenu> createState() => _CodeMenuState();
}

class _CodeMenuState extends State<_CodeMenu> {
  bool _copied = false;

  Future<void> _copy(String code) async {
    HapticFeedback.selectionClick();
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    setState(() => _copied = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final code = widget.code;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: _CodeMenu._qrSize,
          child: code == null
              ? Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.secondary,
                  ),
                )
              : InviteQr(
                  url: InviteLinks.personUrl(code),
                  size: _CodeMenu._qrSize,
                  semanticLabel: l10n.yourCode,
                ),
        ),
        const SizedBox(height: 12),
        // The notch is as wide as the QR code: a long code with both icons
        // is a little wider, so the row shrinks to fit rather than being
        // cut off at the edge.
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _CodeMenu._qrSize),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: _codeRow(colors, code),
          ),
        ),
      ],
    );
  }

  Widget _codeRow(ColorTheme colors, String? code) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        // In its own small box, like inline code in a message, so it
        // reads as a value to copy.
        GestureDetector(
          onTap: code == null ? null : () => _copy(code),
          child: Container(
            height: 34,
            padding: const EdgeInsets.fromLTRB(12, 0, 10, 0),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.backgroundPrimary,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: colors.border),
            ),
            child: Text(
              code ?? '······',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                letterSpacing: 2.5,
                color: code == null ? colors.textSecondary : null,
              ),
            ),
          ),
        ),
        NotchMenuIcon(
          icon: _copied ? AppIcons.check : AppIcons.copy,
          label: l10n.copy,
          color: colors.secondary,
          selected: _copied,
          onTap: code == null ? () {} : () => _copy(code),
        ),
        Builder(
          builder: (anchor) => NotchMenuIcon(
            icon: AppIcons.share,
            label: l10n.share,
            color: colors.secondary,
            onTap: code == null
                ? () {}
                : () => shareText(
                      anchor,
                      l10n.sharePersonText(InviteLinks.personUrl(code)),
                    ),
          ),
        ),
      ],
    );
  }
}

/// Privacy: the Live typing switch (in direct chats both people see each
/// other's text as it is typed, when both have it on; on by default) and
/// the blocked people, with what Live typing means under them.
class _PrivacySection extends StatefulWidget {
  const _PrivacySection();

  @override
  State<_PrivacySection> createState() => _LiveTypingSectionState();
}

class _LiveTypingSectionState extends State<_PrivacySection> {
  late bool _on = AuthApi.instance.current.value?.liveTyping ?? true;
  bool _saving = false;

  Future<void> _set(bool on) async {
    setState(() {
      _on = on;
      _saving = true;
    });
    try {
      await AuthApi.instance.setLiveTyping(on);
    } catch (e) {
      debugPrint('Saving live typing failed: $e');
      if (mounted) setState(() => _on = !on);
      showToast(l10n.couldNotConnect, kind: ToastKind.error);
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsSection(
          label: l10n.privacy,
          rows: [
            SettingsRow(
              leading: const Icon(AppIcons.keyboard),
              onTap: _saving ? null : () => _set(!_on),
              trailing: GlassSwitch(
                value: _on,
                onChanged: _saving ? null : _set,
              ),
              child: Text(l10n.liveTyping),
            ),
            SettingsRow(
              leading: const Icon(AppIcons.block),
              onTap: () => BlockedPeopleScreen.open(context),
              child: Text(l10n.blockedPeople),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(
            l10n.liveTypingHint,
            style: context.textTheme.bodySmall.copyWith(
              fontSize: 13,
              height: 1.35,
              color: colors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

/// "About you": a few words the user writes about themselves, shown on
/// their profile to anyone who opens it; a row of the "You" section,
/// saved with the Save that appears once it changes.
class _AboutRow extends StatefulWidget {
  const _AboutRow({required this.initial});

  final String initial;

  @override
  State<_AboutRow> createState() => _AboutRowState();
}

class _AboutRowState extends State<_AboutRow> {
  static const _maxLength = 150;

  late String _saved = widget.initial;
  late final _controller = TextEditingController(text: _saved);
  final _focus = FocusNode();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    AuthApi.instance.current.addListener(_onUser);
  }

  /// Takes a text changed elsewhere, unless one is being typed or saved.
  void _onUser() {
    final about = AuthApi.instance.current.value?.about;
    if (about == null || about == _saved || _saving) return;
    if (_controller.text.trim() != _saved) return;
    setState(() {
      _saved = about;
      _controller.text = about;
    });
  }

  @override
  void dispose() {
    AuthApi.instance.current.removeListener(_onUser);
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final about = _controller.text.trim();
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _saving = true);
    try {
      final me = await AuthApi.instance.setAbout(about);
      if (!mounted) return;
      setState(() {
        _saved = me.about;
        _controller.text = me.about;
      });
      showToast(l10n.aboutSaved, kind: ToastKind.success);
    } catch (e) {
      debugPrint('Saving the about text failed: $e');
      showToast(l10n.couldNotSaveAbout, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    final canSave = _controller.text.trim() != _saved && !_saving;

    return SettingsRow(
      leading: const Icon(AppIcons.description),
      trailing: _saving
          ? SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colors.secondary,
              ),
            )
          : canSave
              ? GestureDetector(
                  onTap: _save,
                  child: Text(
                    l10n.save,
                    style: text.bodyLarge.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.secondary,
                    ),
                  ),
                )
              : GestureDetector(
                  onTap: _focus.requestFocus,
                  child: Icon(
                    AppIcons.edit,
                    size: 18,
                    color: colors.textSecondary,
                  ),
                ),
      child: TextField(
        controller: _controller,
        focusNode: _focus,
        cursorColor: colors.secondary,
        textCapitalization: TextCapitalization.sentences,
        minLines: 1,
        maxLines: 4,
        maxLength: _maxLength,
        maxLengthEnforcement: MaxLengthEnforcement.enforced,
        // The counter only while typing, near the limit.
        buildCounter: (context,
                {required currentLength, required isFocused, maxLength}) =>
            isFocused && currentLength > _maxLength - 30
                ? Text(
                    '$currentLength/$_maxLength',
                    style: text.bodySmall.copyWith(color: colors.textSecondary),
                  )
                : null,
        style: text.bodyLarge.copyWith(fontWeight: FontWeight.w500),
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          isDense: true,
          hintText: l10n.aboutHint,
          hintStyle: text.bodyLarge.copyWith(color: colors.textSecondary),
          border: InputBorder.none,
        ),
      ),
    );
  }
}

/// A sound picked in the profile (the call ringtone, the message sound):
/// its name, and a tap opens [RingtoneScreen].
class _SoundRow extends StatelessWidget {
  const _SoundRow({
    required this.store,
    required this.icon,
    required this.label,
  });

  final Ringtones store;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => SettingsRow(
        leading: Icon(icon),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 130),
              child: Text(
                store.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall.copyWith(color: colors.textSecondary),
              ),
            ),
            const SizedBox(width: 6),
            Icon(AppIcons.arrowRight, size: 18, color: colors.textSecondary),
          ],
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => RingtoneScreen(store: store),
          ),
        ),
        child: Text(label),
      ),
    );
  }
}

/// A chat sound on or off ([ChatSounds]); turning it on plays it once.
class _SoundSwitch extends StatelessWidget {
  const _SoundSwitch({
    required this.flag,
    required this.set,
    required this.icon,
    required this.label,
  });

  final ValueNotifier<bool> flag;
  final Future<void> Function(bool) set;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: flag,
        builder: (context, on, _) => SettingsRow(
          leading: Icon(icon),
          onTap: () => set(!on),
          trailing: GlassSwitch(value: on, onChanged: set),
          child: Text(label),
        ),
      );
}
