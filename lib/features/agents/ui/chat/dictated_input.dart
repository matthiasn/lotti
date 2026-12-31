import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_error_message.dart';
import 'package:lotti/features/agents/ui/chat/dictation_review.dart';
import 'package:lotti/features/ai/state/subject_dictation_providers.dart';
import 'package:lotti/features/design_system/components/chat_input/design_system_chat_input.dart';
import 'package:material_ui/material_ui.dart';

/// The chat's field outside a chat: words typed or said, the corrections
/// proposed for what was said above it, and what was said landing in the field
/// to be read before it goes anywhere.
///
/// The recorder is the whole app's, so only a take begun here lands here, and
/// one still running is dropped when the field goes away.
class DictatedInput extends ConsumerStatefulWidget {
  const new({
    required this.controller,
    required this.hintText,
    required this.dictation,
    required this.onSend,
    this.onStop,
    this.leading,
    this.helperText,
    this.errorText,
    this.focusNode,
    this.enabled = true,
    this.showsSend = true,
    super.key,
  });

  /// Kept by the host, for the words to be there again when it comes back.
  final TextEditingController controller;
  final String hintText;

  /// How a take is transcribed, asked when one begins.
  final SubjectDictation Function() dictation;
  final VoidCallback? onSend;
  final VoidCallback? onStop;
  final Widget? leading;
  final String? helperText;

  /// What the host has to say; a take that failed says so in its place.
  final String? errorText;
  final FocusNode? focusNode;
  final bool enabled;

  /// Off where the host has its own button to go on with.
  final bool showsSend;

  @override
  ConsumerState<DictatedInput> createState() => _DictatedInputState();
}

class _DictatedInputState extends ConsumerState<DictatedInput> {
  late final _review = DictationReview(widget.controller);
  late final ChatRecorderController _recorder;
  bool _isOwn = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _recorder = ref.read(chatRecorderControllerProvider.notifier);
    ref.listenManual(chatRecorderControllerProvider, (before, now) {
      if (!_isOwn) return;
      final transcript = now.transcript?.trim() ?? '';
      // While this take begins, someone else may be told that the recorder is
      // busy: this one goes on. Were it this one, [_started] says so.
      if (now.error != null &&
          now.error != before?.error &&
          now.errorKind != ChatRecorderErrorKind.busy) {
        setState(
          () => _error = chatRecorderErrorMessage(
            context,
            now.errorKind,
            keptInJournal: now.keptInJournal,
          ),
        );
      } else if (transcript.isNotEmpty &&
          now.transcript != before?.transcript) {
        _land(transcript);
        _review.add(transcript, now.corrections);
      } else if (now.status != ChatRecorderStatus.idle ||
          before?.status == ChatRecorderStatus.idle) {
        return;
      }
      setState(() => _isOwn = false);
      Future.microtask(() {
        _recorder
          ..clearResult()
          ..isForField = false;
      });
    });
  }

  @override
  void dispose() {
    if (_isOwn) {
      // Nothing is changed while widgets are taken down.
      _isOwn = false;
      _recorder.isForField = false;
      Future.microtask(_recorder.cancel);
    }
    _review.dispose();
    super.dispose();
  }

  /// After what is there already.
  void _land(String transcript) {
    final before = widget.controller.text.trimRight();
    final all = before.isEmpty ? transcript : '$before $transcript';
    widget.controller.value = TextEditingValue(
      text: all,
      selection: TextSelection.collapsed(offset: all.length),
    );
  }

  void _record() {
    final dictation = widget.dictation();
    setState(() {
      _isOwn = true;
      _error = null;
    });
    _recorder.isForField = true;
    _recorder
        .start(
          resolveTranscriptionTarget: dictation.resolveTarget,
          proposeCorrections: dictation.proposeCorrections,
          resolveDictionaryCategory: dictation.dictionaryCategory,
        )
        .whenComplete(_started)
        .ignore();
  }

  /// A take that did not begin leaves the mic to be tapped again.
  void _started() {
    if (!mounted || !_isOwn) return;
    final now = ref.read(chatRecorderControllerProvider);
    if (now.status != ChatRecorderStatus.idle || now.transcript != null) return;
    _recorder
      ..clearResult()
      ..isForField = false;
    setState(() {
      _isOwn = false;
      if (now.error != null) {
        _error = chatRecorderErrorMessage(
          context,
          now.errorKind,
          keptInJournal: now.keptInJournal,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final recorder = ref.watch(chatRecorderControllerProvider);
    final onSend = widget.onSend;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        DictationReviewRows(review: _review),
        DesignSystemChatInput(
          controller: widget.controller,
          focusNode: widget.focusNode,
          hintText: widget.hintText,
          helperText: widget.helperText,
          leading: widget.leading,
          showKeyboardHint: false,
          showsSend: widget.showsSend,
          enabled: widget.enabled,
          errorText: _error ?? widget.errorText,
          phase: !_isOwn
              ? DesignSystemChatInputPhase.compose
              : switch (recorder.status) {
                  ChatRecorderStatus.recording =>
                    DesignSystemChatInputPhase.recording,
                  ChatRecorderStatus.processing =>
                    DesignSystemChatInputPhase.transcribing,
                  _ => DesignSystemChatInputPhase.compose,
                },
          levels: _recorder.getNormalizedAmplitudeHistory(),
          elapsed: recorder.elapsed,
          partialTranscript: recorder.partialTranscript,
          onStartRecording:
              !_isOwn && recorder.status == ChatRecorderStatus.idle
              ? _record
              : null,
          onFinishRecording: _recorder.stopAndTranscribe,
          onCancelRecording: _recorder.cancel,
          onSend: onSend == null
              ? null
              : () {
                  setState(() => _error = null);
                  onSend();
                },
          onStop: widget.onStop,
        ),
      ],
    );
  }
}
