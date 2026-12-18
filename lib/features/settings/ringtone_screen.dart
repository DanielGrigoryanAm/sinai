import 'package:flutter/material.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/custom_app_bar.dart';
import 'package:sinai/common/settings_section.dart';
import 'package:sinai/features/call/ringtones.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';

/// Picks a sound, opened from the profile: the call ringtone
/// ([Ringtones.instance]) or the message sound ([Ringtones.messages]).
/// The phone's own sound, one of its other sounds (Android's picker) or a
/// sound file of one's own; on iPhone only what it allows (see
/// [Ringtones]).
class RingtoneScreen extends StatefulWidget {
  const RingtoneScreen({super.key, required this.store});

  final Ringtones store;

  @override
  State<RingtoneScreen> createState() => _RingtoneScreenState();
}

class _RingtoneScreenState extends State<RingtoneScreen> {
  Ringtones get _store => widget.store;
  bool get _call => _store.kind == SoundKind.call;

  @override
  void dispose() {
    _store.preview(null);
    super.dispose();
  }

  Future<void> _useSystem() async {
    await _store.useSystem();
    await _store.preview(Ringtones.system);
  }

  Future<void> _fromPhone() async {
    await _store.preview(null);
    // The system picker plays each one itself.
    await _store.pickFromPhone();
  }

  Future<void> _fromFile() async {
    await _store.preview(null);
    if (await _store.pickFile()) await _store.preview(_store.value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final text = context.textTheme;
    final barBottom = CustomAppBar.extentOf(context);
    final hint = text.bodySmall.copyWith(
      fontSize: 13,
      height: 1.35,
      color: colors.textSecondary,
    );
    final check = Icon(AppIcons.check, size: 18, color: colors.secondary);

    Widget picked(bool on) => on
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: Text(
                  _store.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall.copyWith(color: colors.textSecondary),
                ),
              ),
              const SizedBox(width: 6),
              check,
            ],
          )
        : Icon(AppIcons.arrowRight, size: 18, color: colors.textSecondary);

    final String note;
    if (!_store.canPick) {
      note = l10n.ringtoneIosHint;
    } else if (_call) {
      note = l10n.ringtoneHint;
    } else {
      note = _store.canPickFromPhone
          ? l10n.messageSoundHint
          : l10n.messageSoundIosHint;
    }

    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final isSystem = _store.value == Ringtones.system;
        return Scaffold(
          backgroundColor: colors.backgroundPrimary,
          extendBodyBehindAppBar: true,
          appBar: CustomAppBar(
            title: _call ? l10n.ringtone : l10n.messageSound,
            showBackButton: true,
          ),
          body: ListView(
            padding: EdgeInsets.fromLTRB(16, barBottom + 20, 16,
                32 + MediaQuery.paddingOf(context).bottom),
            children: [
              SettingsSection(
                rows: [
                  SettingsRow(
                    leading: const Icon(Icons.phone_android_rounded),
                    onTap: _store.canPick ? _useSystem : null,
                    trailing: isSystem ? check : null,
                    child: Text(
                        _call ? l10n.ringtoneSystem : l10n.messageSoundSystem),
                  ),
                  if (_store.canPickFromPhone)
                    SettingsRow(
                      leading: const Icon(Icons.library_music_rounded),
                      onTap: _fromPhone,
                      trailing: picked(!isSystem && !_store.ownFile),
                      child: Text(_call
                          ? l10n.ringtoneFromPhone
                          : l10n.messageSoundFromPhone),
                    ),
                  if (_store.canPick)
                    SettingsRow(
                      leading: const Icon(Icons.audio_file_rounded),
                      onTap: _fromFile,
                      trailing: picked(_store.ownFile),
                      child: Text(l10n.ringtoneFromFile),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(note, style: hint),
              ),
            ],
          ),
        );
      },
    );
  }
}
