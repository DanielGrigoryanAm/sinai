import 'package:flutter/material.dart';
import 'package:sinai/common/state_message.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/api/safety_api.dart';
import 'package:sinai/common/chat_avatar.dart';
import 'package:sinai/common/custom_app_bar.dart';
import 'package:sinai/common/settings_section.dart';
import 'package:sinai/features/safety/safety_actions.dart';
import 'package:sinai/l10n/l10n.dart';
import 'package:sinai/theme/color_theme.dart';

/// The people the user has blocked, each with Unblock. Opened from Profile.
class BlockedPeopleScreen extends StatefulWidget {
  const BlockedPeopleScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const BlockedPeopleScreen()),
      );

  @override
  State<BlockedPeopleScreen> createState() => _BlockedPeopleScreenState();
}

class _BlockedPeopleScreenState extends State<BlockedPeopleScreen> {
  List<BlockedUser>? _people;
  bool _failed = false;
  final _busy = <String>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final people = await SafetyApi.instance.load();
      if (mounted) setState(() => _people = people);
    } catch (e) {
      debugPrint('Loading blocked people failed: $e');
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _unblock(BlockedUser person) async {
    setState(() => _busy.add(person.id));
    final done = await unblockFlow(
      userId: person.id,
      name: person.name.isEmpty ? l10n.noName : person.name,
    );
    if (!mounted) return;
    setState(() {
      _busy.remove(person.id);
      if (done) _people = [...?_people]..removeWhere((p) => p.id == person.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final people = _people;

    Widget body;
    if (people == null) {
      body = _failed
          ? StateMessage(
              icon: AppIcons.offline,
              title: l10n.couldNotLoad,
              subtitle: l10n.checkInternetTryAgain,
              actionLabel: l10n.tryAgain,
              onAction: () {
                setState(() => _failed = false);
                _load();
              },
            )
          : const Center(child: CircularProgressIndicator());
    } else if (people.isEmpty) {
      body = StateMessage(
        icon: AppIcons.block,
        title: l10n.noBlockedPeople,
        subtitle: l10n.noBlockedPeopleHint,
      );
    } else {
      body = ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          CustomAppBar.extentOf(context) + 16,
          16,
          32 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          SettingsSection(
            rows: [
              for (final p in people)
                SettingsRow(
                  leading: ChatAvatar(
                    title: p.name.isEmpty ? l10n.noName : p.name,
                    photoUrl: p.photoUrl,
                    size: 32,
                  ),
                  trailing: SettingsRowAction(
                    label: l10n.unblock,
                    busy: _busy.contains(p.id),
                    onTap: _busy.contains(p.id) ? null : () => _unblock(p),
                  ),
                  child: Text(p.name.isEmpty ? l10n.noName : p.name),
                ),
            ],
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: colors.backgroundPrimary,
      appBar: CustomAppBar(title: l10n.blockedPeople, showBackButton: true),
      extendBodyBehindAppBar: true,
      body: body,
    );
  }
}
