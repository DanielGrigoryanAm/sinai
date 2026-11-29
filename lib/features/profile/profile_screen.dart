import 'package:auto_route/auto_route.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sinai/common/chat_avatar.dart';
import 'package:sinai/common/photo_crop_screen.dart';
import 'package:sinai/api/auth_api.dart';
import 'package:sinai/auth/account_link.dart';
import 'package:sinai/common/confirm_dialog.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/features/account/account_options.dart';
import 'package:sinai/features/chat/widgets/image_viewer_screen.dart';
import 'package:sinai/common/toast.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sinai/common/custom_app_bar.dart';
import 'package:sinai/common/settings_section.dart';
import 'package:sinai/features/settings/app_colors_screen.dart';
import 'package:sinai/features/settings/language_screen.dart';
import 'package:sinai/features/safety/blocked_people_screen.dart';
import 'package:sinai/features/start_chat/bloc/chat_bloc.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';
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
    final colors = context.colorTheme;
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: colors.backgroundSecondary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(AppIcons.addImage, color: colors.secondary),
                title: Text(l10n.chooseNewPhoto),
                onTap: () => Navigator.pop(context, 'pick'),
              ),
              ListTile(
                leading: const Icon(AppIcons.trash, color: Color(0xFFDC2626)),
                title: Text(
                  l10n.removePhoto,
                  style: TextStyle(color: Color(0xFFDC2626)),
                ),
                onTap: () => Navigator.pop(context, 'remove'),
              ),
            ],
          ),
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
    } catch (e) {
      debugPrint('Deleting the account failed: $e');
      showToast(l10n.couldNotDeleteAccount, kind: ToastKind.error);
      if (mounted) setState(() => _deleting = false);
    }
  }

  /// The user's own code, once known (saved or from the backend).
  late String? _code = _cached?.code.isNotEmpty == true ? _cached!.code : null;

  @override
  void initState() {
    super.initState();
    _loadCode();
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
    final barBottom = CustomAppBar.extentOf(context);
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
          appBar: CustomAppBar(title: l10n.profile, showBackButton: true),
          backgroundColor: colors.backgroundPrimary,
          extendBodyBehindAppBar: true,
          body: SafeArea(
            top: false,
            // Scrollable so the form stays reachable above the keyboard.
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, barBottom + 12, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: _ProfilePhoto(
                      title: initialSource.isEmpty ? '?' : initialSource,
                      photoUrl: _photoUrl,
                      busy: _uploadingPhoto,
                      onPhotoTap: _uploadingPhoto ? null : _openPhoto,
                      onCameraTap: _uploadingPhoto ? null : _onPhotoTap,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _savedName.isEmpty ? l10n.noNameYet : _savedName,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleLarge.copyWith(
                      color: _savedName.isEmpty ? colors.textSecondary : null,
                    ),
                  ),
                  const SizedBox(height: 28),
                  SettingsSection(
                    label: l10n.yourCode,
                    rows: [_CodeRow(code: _code)],
                  ),
                  const SizedBox(height: 24),
                  SettingsSection(
                    label: l10n.yourName,
                    rows: [
                      SettingsRow(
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
                                : null,
                        child: TextField(
                          controller: _nameController,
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
                                          l.code == LocaleStore.instance.value)
                                      .name,
                              style: text.bodySmall
                                  .copyWith(color: colors.textSecondary),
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
                    ],
                  ),
                  if (AccountSection.enabled) ...[
                    const SizedBox(height: 24),
                    const AccountSection(),
                  ],
                  const SizedBox(height: 24),
                  SettingsSection(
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
                        onTap: _deleting || _signingOut ? null : _deleteAccount,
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
                        leading: const Icon(AppIcons.block),
                        onTap: () => BlockedPeopleScreen.open(context),
                        child: Text(l10n.blockedPeople),
                      ),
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
          ),
        ),
      ),
    );
  }
}

/// The user's code, spaced out; a tap copies it.
class _CodeRow extends StatefulWidget {
  const _CodeRow({required this.code});

  /// Null while it loads.
  final String? code;

  @override
  State<_CodeRow> createState() => _CodeRowState();
}

class _CodeRowState extends State<_CodeRow> {
  bool _copied = false;

  Future<void> _copy(String code) async {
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
    return SettingsRow(
      onTap: code == null ? null : () => _copy(code),
      // A tap on the row copies; the share button sends the invite link.
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _copied ? AppIcons.check : AppIcons.copy,
            size: 18,
            color: colors.secondary,
          ),
          if (code != null)
            // Plain icon, no button padding: it sits right next to copy
            // and as near the edge as the copy icon used to.
            Builder(
              builder: (button) => Semantics(
                button: true,
                label: l10n.share,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => shareText(
                    button,
                    l10n.sharePersonText(InviteLinks.personUrl(code)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 0, 12),
                    child: Icon(
                      AppIcons.share,
                      size: 18,
                      color: colors.secondary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      // In its own small box, like inline code in a message, so it reads
      // as a value to copy, not a field to edit (unlike the name).
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 4, 8, 4),
          decoration: BoxDecoration(
            color: colors.backgroundPrimary,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colors.border),
          ),
          child: Text(
            code ?? '········',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.5,
              color: code == null ? colors.textSecondary : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// The profile photo (or first letter) with a camera badge: a tap on the
/// photo shows it, on the badge changes it.
class _ProfilePhoto extends StatelessWidget {
  const _ProfilePhoto({
    required this.title,
    required this.photoUrl,
    required this.busy,
    required this.onPhotoTap,
    required this.onCameraTap,
  });

  final String title;
  final String? photoUrl;
  final bool busy;
  final VoidCallback? onPhotoTap;
  final VoidCallback? onCameraTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    return Stack(
      children: [
        GestureDetector(
          onTap: onPhotoTap,
          child: ChatAvatar(title: title, photoUrl: photoUrl, size: 96),
        ),
        if (busy)
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0x66000000),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          )
        else
          Positioned(
            right: 0,
            bottom: 0,
            child: GestureDetector(
              onTap: onCameraTap,
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: colors.secondary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.backgroundPrimary,
                    width: 2,
                  ),
                ),
                child: const Icon(
                  AppIcons.camera,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
