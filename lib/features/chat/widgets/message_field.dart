import 'dart:async';
import 'dart:typed_data';
import 'package:sinai/common/screen_awake.dart';
import 'package:sinai/common/attach_menu.dart';
import 'package:sinai/common/app_icons.dart';
import 'package:sinai/common/chat_avatar.dart';

import 'package:flutter/material.dart';
import 'package:sinai/common/toast.dart';
import 'package:sinai/features/call/call_service.dart';
import 'package:sinai/features/chat/widgets/watch_together.dart';
import 'package:sinai/common/photo_compress.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:sinai/features/chat/models/chat_message_model.dart';
import 'package:sinai/features/chat/widgets/camera_gallery_screen.dart';
import 'package:sinai/features/chat/widgets/chat_file.dart';
import 'package:sinai/features/chat/widgets/composer_controller.dart';
import 'package:sinai/features/chat/widgets/poll.dart';
import 'package:sinai/features/chat/widgets/todo_list.dart';
import 'package:sinai/features/start_chat/bloc/chat_bloc.dart';
import 'package:sinai/theme/app_typography_extension.dart';
import 'package:sinai/theme/color_theme.dart';
import 'package:sinai/l10n/l10n.dart';

class MessageField extends StatefulWidget {
  const MessageField({
    super.key,
    required this.chatController,
    required this.chatCode,
    required this.composer,
    this.focusNode,
    this.onMessageSent,
    this.members = const {},
  });

  /// The group's other members, id → name, offered after "@"; empty in a
  /// direct chat.
  final Map<String, String> members;

  final TextEditingController chatController;
  final String chatCode;

  /// Reply or edit in progress, set from the message menu.
  final ComposerController composer;
  final FocusNode? focusNode;
  final VoidCallback? onMessageSent;

  @override
  State<MessageField> createState() => _MessageFieldState();
}

class _MessageFieldState extends State<MessageField> {
  /// Photos the user picked but has not sent yet.
  final List<({Uint8List bytes, String type})> _pendingImages = [];
  static const _maxImages = 10;

  final AudioRecorder _recorder = AudioRecorder();
  final Stopwatch _recordingTime = Stopwatch();
  Timer? _recordingTicker;
  bool _isRecording = false;

  /// Loudness of the recording so far, a sample every 100 ms, in dBFS.
  final List<double> _levels = [];
  StreamSubscription<Amplitude>? _levelSubscription;

  @override
  void initState() {
    super.initState();
    // The mic turns into the send button as soon as there is text.
    widget.chatController.addListener(_onTextChanged);
    widget.composer.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.chatController.removeListener(_onTextChanged);
    widget.composer.removeListener(_onTextChanged);
    _recordingTicker?.cancel();
    _levelSubscription?.cancel();
    if (_isRecording) {
      _recorder.cancel();
      // Only its own hold: a call holds videos too.
      videoHold.value = false;
      ScreenAwake.release('recording');
    }
    _recorder.dispose();
    super.dispose();
  }

  void _onTextChanged() => setState(() {});

  Future<void> _startRecording() async {
    if (CallService.instance.busy) {
      showToast("Can't record during a call", kind: ToastKind.error);
      return;
    }
    try {
      if (!await _recorder.hasPermission()) {
        showToast(l10n.allowMicForVoice, kind: ToastKind.error);
        return;
      }

      // Videos pause so they don't talk over the recording.
      videoHold.value = true;
      final directory = await getTemporaryDirectory();
      final path =
          '${directory.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

      await _recorder.start(
        // Mono speech at 32 kbit/s: clear for voice, about 240 KB a minute.
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 32000,
          sampleRate: 24000,
          numChannels: 1,
        ),
        path: path,
      );

      _levels.clear();
      _levelSubscription = _recorder
          .onAmplitudeChanged(const Duration(milliseconds: 100))
          .listen((a) => _levels.add(a.current));

      if (!mounted) return;
      // The screen stays on while recording, however long it takes.
      ScreenAwake.hold('recording');
      _recordingTime
        ..reset()
        ..start();
      _recordingTicker = Timer.periodic(
        const Duration(milliseconds: 500),
        (_) => setState(() {}),
      );
      setState(() => _isRecording = true);
    } catch (_) {
      videoHold.value = false;
      showToast(l10n.couldNotStartRecording, kind: ToastKind.error);
    }
  }

  void _stopRecordingTimer() {
    videoHold.value = false;
    ScreenAwake.release('recording');
    _recordingTicker?.cancel();
    _recordingTicker = null;
    _levelSubscription?.cancel();
    _levelSubscription = null;
    _recordingTime.stop();
  }

  /// The recording's waveform: up to 64 bars of 0–31, each the loudest
  /// moment of its stretch, quiet (below -50 dB) as 0.
  List<int>? _wave() {
    final levels = List<double>.of(_levels);
    if (levels.isEmpty) return null;
    final bars = levels.length < 64 ? levels.length : 64;
    return [
      for (var i = 0; i < bars; i++)
        () {
          final from = i * levels.length ~/ bars;
          final to =
              ((i + 1) * levels.length ~/ bars).clamp(from + 1, levels.length);
          var loudest = -160.0;
          for (var j = from; j < to; j++) {
            if (levels[j] > loudest) loudest = levels[j];
          }
          return (((loudest + 50) / 50).clamp(0.0, 1.0) * 31).round();
        }(),
    ];
  }

  Future<void> _cancelRecording() async {
    _stopRecordingTimer();
    setState(() => _isRecording = false);
    try {
      await _recorder.cancel();
    } catch (_) {}
  }

  Future<void> _sendRecording() async {
    final bloc = context.read<ChatBloc>();
    final duration = _recordingTime.elapsed;
    final wave = _wave();
    _stopRecordingTimer();
    setState(() => _isRecording = false);

    try {
      // An accidental tap is not a message.
      if (duration < const Duration(milliseconds: 700)) {
        await _recorder.cancel();
        return;
      }

      final path = await _recorder.stop();
      if (path == null) return;

      bloc.add(
        SendVoiceEvent(
          chatCode: widget.chatCode,
          filePath: path,
          duration: duration,
          replyTo: _takeReply(),
          wave: wave,
        ),
      );
      widget.onMessageSent?.call();
    } catch (_) {
      if (!mounted) return;
      showToast(l10n.couldNotSaveRecording, kind: ToastKind.error);
    }
  }

  /// The reply being composed, as stored on the sent message. Clears it,
  /// since a reply goes with the next message only.
  ReplyPreview? _takeReply() {
    final replyTo = widget.composer.replyTo;
    widget.composer.clear();
    return replyTo == null ? null : ReplyPreview.of(replyTo);
  }

  /// Saves an edit, or sends the attached photo, if any, followed by the
  /// typed text.
  void _send() {
    final text = widget.chatController.text.trim();
    final bloc = context.read<ChatBloc>();

    final editing = widget.composer.editing;
    if (editing != null) {
      if (text.isEmpty) return;
      if (text != editing.text) {
        bloc.add(
          EditMessageEvent(
            chatCode: widget.chatCode,
            messageId: editing.id,
            text: text,
          ),
        );
      }
      widget.chatController.clear();
      widget.composer.clear();
      return;
    }

    final images = List.of(_pendingImages);
    if (text.isEmpty && images.isEmpty) return;

    final reply = _takeReply();

    if (images.isNotEmpty) {
      for (var i = 0; i < images.length; i++) {
        final isLast = i == images.length - 1;
        bloc.add(
          SendImageEvent(
            chatCode: widget.chatCode,
            bytes: images[i].bytes,
            contentType: images[i].type,
            replyTo: i == 0 ? reply : null,
            // The typed text becomes the caption of the last photo.
            caption: isLast ? text : '',
          ),
        );
      }
      setState(_pendingImages.clear);
      widget.chatController.clear();
    } else if (text.isNotEmpty) {
      bloc.add(
        SendMessageEvent(
          chatCode: widget.chatCode,
          text: text,
          replyTo: reply,
          mentions: _mentioned(text),
        ),
      );
      widget.chatController.clear();
    }

    widget.onMessageSent?.call();
  }

  /// The "@nam" being typed at the cursor: where it starts and what
  /// follows the @.
  ({int start, String query})? _mentionAtCursor() {
    if (widget.members.isEmpty) return null;
    final value = widget.chatController.value;
    final cursor = value.selection.baseOffset;
    if (cursor < 0 || cursor > value.text.length) return null;
    final before = value.text.substring(0, cursor);
    final match = RegExp(r'(?:^|\s)@([^\s@]{0,30})$').firstMatch(before);
    if (match == null) return null;
    return (start: cursor - match.group(1)!.length - 1, query: match.group(1)!);
  }

  /// Members whose name starts with what follows the @ (any word of it).
  List<MapEntry<String, String>> _mentionSuggestions() {
    final at = _mentionAtCursor();
    if (at == null) return const [];
    final q = at.query.toLowerCase();
    return [
      for (final e in widget.members.entries)
        if (e.value.trim().isNotEmpty &&
            (q.isEmpty ||
                e.value
                    .toLowerCase()
                    .split(RegExp(r'\s+'))
                    .any((word) => word.startsWith(q))))
          e,
    ].take(5).toList();
  }

  /// Puts "@Name " in place of what was typed after the @.
  void _insertMention(String name) {
    final at = _mentionAtCursor();
    if (at == null) return;
    final value = widget.chatController.value;
    final cursor = value.selection.baseOffset;
    final insert = '@${name.trim()} ';
    final text = value.text.replaceRange(at.start, cursor, insert);
    widget.chatController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: at.start + insert.length),
    );
  }

  /// Ids of the members [text] mentions as "@Name".
  List<String> _mentioned(String text) {
    final lower = text.toLowerCase();
    return [
      for (final e in widget.members.entries)
        if (e.value.trim().isNotEmpty &&
            lower.contains('@${e.value.trim().toLowerCase()}'))
          e.key,
    ];
  }

  void _cancelEdit() {
    widget.composer.clear();
    widget.chatController.clear();
  }

  /// The paperclip, which the attach bubbles rise from.
  final _clipKey = GlobalKey();

  /// The paperclip's bubbles: photos (the camera with the gallery under
  /// it; they are attached and sent with the send button), a PDF (sent at
  /// once), or a to-do list or a poll, each written in a sheet of its own.
  Future<void> _attachImage() async {
    const photos = 'photos', pdf = 'pdf', todo = 'todo', poll = 'poll';
    final choice = await showAttachMenu<String>(
      context: context,
      anchor: _clipKey,
      options: [
        AttachOption(
          value: photos,
          icon: AppIcons.camera,
          color: context.colorTheme.secondary,
          label: l10n.attachPhotos,
        ),
        AttachOption(
          value: pdf,
          icon: AppIcons.file,
          color: const Color(0xFF64748B),
          label: l10n.attachFile,
        ),
        AttachOption(
          value: todo,
          icon: todoIcon,
          color: todoColor,
          label: l10n.todoList,
        ),
        AttachOption(
          value: poll,
          icon: pollIcon,
          color: pollColor,
          label: l10n.poll,
        ),
      ],
    );
    if (choice == todo || choice == poll) {
      if (!mounted) return;
      final reply = widget.composer.replyTo;
      final write = choice == todo ? newTodo : newPoll;
      await write(
        context,
        widget.chatCode,
        replyTo: reply?.id,
        onSent: () {
          if (mounted && reply != null && widget.composer.replyTo == reply) {
            widget.composer.clear();
          }
          widget.onMessageSent?.call();
        },
      );
      return;
    }
    if (choice == pdf) {
      final reply = widget.composer.replyTo;
      if (reply != null) widget.composer.clear();
      await sendFile(widget.chatCode, replyTo: reply?.id);
      return;
    }
    if (choice != photos || !mounted) return;

    final room = _maxImages - _pendingImages.length;
    if (room <= 0) {
      showToast(l10n.upTo10Photos);
      return;
    }

    final picked = await CameraGalleryScreen.open(context, room: room);
    if (picked == null || picked.isEmpty) return;
    try {
      final added = <({Uint8List bytes, String type})>[];
      for (final file in picked.take(room)) {
        // Shrunk and re-encoded: camera photos and HEICs are large.
        added.add(await compressPhoto(
          await file.readAsBytes(),
          file.mimeType ?? 'image/jpeg',
        ));
      }
      if (!mounted) return;
      setState(() => _pendingImages.addAll(added));
    } catch (_) {
      showToast(l10n.couldNotOpenPhoto, kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final replyTo = widget.composer.replyTo;
    final editing = widget.composer.editing;
    final canSend = editing != null ||
        _pendingImages.isNotEmpty ||
        widget.chatController.text.trim().isNotEmpty;

    final suggestions = editing == null
        ? _mentionSuggestions()
        : const <MapEntry<String, String>>[];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (suggestions.isNotEmpty)
          _MentionList(
            members: suggestions,
            onPick: _insertMention,
          ),
        if (replyTo != null)
          _ComposerBar(
            icon: AppIcons.reply,
            title: l10n.replyTo(replyTo.senderName),
            text: replyTo.previewText,
            onClose: widget.composer.clear,
          ),
        if (editing != null)
          _ComposerBar(
            icon: AppIcons.edit,
            title: l10n.editMessage,
            text: editing.text,
            onClose: _cancelEdit,
          ),
        if (_pendingImages.isNotEmpty && editing == null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SizedBox(
              height: 84,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(left: 8),
                itemCount: _pendingImages.length,
                separatorBuilder: (_, __) => const SizedBox(width: 4),
                itemBuilder: (context, index) => _PendingImagePreview(
                  bytes: _pendingImages[index].bytes,
                  onRemove: () =>
                      setState(() => _pendingImages.removeAt(index)),
                ),
              ),
            ),
          ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: _isRecording
              ? _RecordingBar(
                  elapsed: _recordingTime.elapsed,
                  onCancel: _cancelRecording,
                  onSend: _sendRecording,
                )
              : TextField(
                  cursorColor: colors.secondary,
                  controller: widget.chatController,
                  focusNode: widget.focusNode,
                  textInputAction: TextInputAction.send,
                  // Long text wraps and the field grows, up to 6 lines;
                  // beyond that it scrolls inside.
                  minLines: 1,
                  maxLines: 6,
                  textCapitalization: TextCapitalization.sentences,
                  // Handling the action here instead of onSubmitted keeps the
                  // keyboard open, so several messages can be sent in a row.
                  onEditingComplete: _send,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: colors.backgroundSecondary,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(50),
                      borderSide: BorderSide.none,
                    ),
                    hintText: _pendingImages.isNotEmpty && editing == null
                        ? l10n.addCaption
                        : l10n.messageHint,
                    hintStyle: context.textTheme.hintText.copyWith(
                      fontSize: 16,
                    ),
                    // An edit changes the text only.
                    prefixIcon: editing != null
                        ? null
                        : Padding(
                            padding: const EdgeInsets.only(left: 5),
                            child: IconButton(
                              key: _clipKey,
                              tooltip: l10n.attachPhoto,
                              icon: Icon(
                                AppIcons.attach,
                                size: 24,
                                color: colors.secondary,
                              ),
                              onPressed: _attachImage,
                            ),
                          ),
                    contentPadding: editing != null
                        ? const EdgeInsets.fromLTRB(20, 16, 12, 16)
                        : null,
                    suffixIcon: Padding(
                      padding: const EdgeInsets.only(right: 5),
                      child: canSend
                          ? IconButton(
                              tooltip: l10n.send,
                              icon: Icon(
                                AppIcons.send,
                                size: 24,
                                color: colors.secondary,
                              ),
                              onPressed: _send,
                            )
                          : IconButton(
                              tooltip: l10n.recordVoice,
                              icon: Icon(
                                AppIcons.microphone,
                                size: 24,
                                color: colors.secondary,
                              ),
                              onPressed: _startRecording,
                            ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

/// Bar above the field showing the message being replied to or edited.
class _ComposerBar extends StatelessWidget {
  const _ComposerBar({
    required this.icon,
    required this.title,
    required this.text,
    required this.onClose,
  });

  final IconData icon;
  final String title;
  final String text;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final textTheme = context.textTheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
      decoration: BoxDecoration(
        color: colors.backgroundSecondary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: colors.secondary, size: 22),
          const SizedBox(width: 10),
          Container(
            width: 3,
            height: 34,
            decoration: BoxDecoration(
              color: colors.secondary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: colors.secondary,
                  ),
                ),
                Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.cancel,
            icon: Icon(AppIcons.close, color: colors.textSecondary, size: 20),
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

/// Shown in place of the text field while a voice message is recording.
class _RecordingBar extends StatelessWidget {
  const _RecordingBar({
    required this.elapsed,
    required this.onCancel,
    required this.onSend,
  });

  final Duration elapsed;
  final VoidCallback onCancel;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    final minutes = elapsed.inMinutes;
    final seconds = (elapsed.inSeconds % 60).toString().padLeft(2, '0');

    return SizedBox(
      height: 56,
      child: Row(
        children: [
          const SizedBox(width: 5),
          IconButton(
            tooltip: l10n.cancelRecording,
            icon: Icon(AppIcons.trash, color: colors.textSecondary),
            onPressed: onCancel,
          ),
          Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: Color(0xFFDC2626),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '$minutes:$seconds',
            style: context.textTheme.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.recording,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodyLarge.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.sendVoice,
            icon: Icon(AppIcons.send, size: 24, color: colors.secondary),
            onPressed: onSend,
          ),
          const SizedBox(width: 5),
        ],
      ),
    );
  }
}

/// Thumbnail of the attached photo with a remove button on its corner.
class _PendingImagePreview extends StatelessWidget {
  const _PendingImagePreview({required this.bytes, required this.onRemove});

  final Uint8List bytes;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      // Extra room so the remove button can overhang the thumbnail.
      width: 84,
      height: 84,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            bottom: 0,
            child: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x26000000),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.memory(bytes, fit: BoxFit.cover),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: Material(
              color: const Color(0xFF1B2030),
              shape: const CircleBorder(
                side: BorderSide(color: Colors.white, width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onRemove,
                child: Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    AppIcons.close,
                    size: 14,
                    color: Colors.white,
                    semanticLabel: l10n.removePhoto,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Members to mention, over the field while "@" is being typed.
class _MentionList extends StatelessWidget {
  const _MentionList({required this.members, required this.onPick});

  final List<MapEntry<String, String>> members;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: colors.backgroundSecondary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final m in members)
            InkWell(
              onTap: () => onPick(m.value),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Row(
                  children: [
                    ChatAvatar(title: m.value, size: 30),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        m.value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
