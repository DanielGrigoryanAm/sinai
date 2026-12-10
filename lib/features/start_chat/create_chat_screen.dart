import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/toast.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sinai/common/custom_app_bar.dart';
import 'package:sinai/common/settings_section.dart';
import 'package:sinai/router/app_router.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';

import 'bloc/chat_bloc.dart';
import 'package:sinai/l10n/l10n.dart';

@RoutePage()
class CreateChatScreen extends StatefulWidget {
  const CreateChatScreen({super.key});

  @override
  State<CreateChatScreen> createState() => _CreateChatScreenState();
}

class _CreateChatScreenState extends State<CreateChatScreen> {
  final TextEditingController _nameController = TextEditingController();

  /// Joined only by a request the owner or an admin accepts; open (as
  /// before) by default.
  bool _private = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final barBottom = CustomAppBar.extentOf(context);
    final name = _nameController.text.trim();

    return BlocProvider(
      create: (_) => ChatBloc(),
      child: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Scaffold(
          appBar: CustomAppBar(title: l10n.newGroup, showBackButton: true),
          extendBodyBehindAppBar: true,
          backgroundColor: context.colorTheme.backgroundPrimary,
          body: BlocConsumer<ChatBloc, ChatState>(
            listener: (context, state) {
              if (state is ChatError) {
                showToast(state.message, kind: ToastKind.error);
              }
              if (state is ChatCreated) {
                context.router.replace(
                  ChatReadyRoute(chatCode: state.code, chatName: state.name),
                );
              }
            },
            builder: (context, state) {
              final isLoading = state is ChatLoading;
              final canCreate = name.isNotEmpty && !isLoading;
              void create() => context
                  .read<ChatBloc>()
                  .add(CreateChatEvent(name, private: _private));

              return ListView(
                padding: EdgeInsets.fromLTRB(20, barBottom + 12, 20,
                    32 + MediaQuery.paddingOf(context).bottom),
                children: [
                  SettingsSection(
                    label: l10n.chatName,
                    rows: [
                      SettingsRow(
                        trailing: SettingsRowAction(
                          label: l10n.create,
                          busy: isLoading,
                          onTap: canCreate ? create : null,
                        ),
                        child: SettingsField(
                          controller: _nameController,
                          hintText: l10n.enterChatName,
                          autofocus: true,
                          textCapitalization: TextCapitalization.sentences,
                          onChanged: (_) => setState(() {}),
                          onSubmitted: (_) {
                            if (canCreate) create();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SettingsSection(
                    label: l10n.whoCanJoin,
                    rows: [
                      SettingsRow(
                        leading: const Icon(AppIcons.lock),
                        onTap: () => setState(() => _private = !_private),
                        trailing: Switch.adaptive(
                          value: _private,
                          activeTrackColor: context.colorTheme.secondary,
                          onChanged: (v) => setState(() => _private = v),
                        ),
                        child: Text(l10n.privateGroup),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Text(
                      _private ? l10n.privateGroupHint : l10n.openGroupHint,
                      style: context.textTheme.bodySmall.copyWith(
                        fontSize: 13,
                        height: 1.35,
                        color: context.colorTheme.textSecondary,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
