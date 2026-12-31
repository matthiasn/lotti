import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_error_message.dart';
import 'package:lotti/features/agents/ui/chat/dictation_review.dart';
import 'package:lotti/features/ai/state/subject_dictation_providers.dart';
import 'package:lotti/features/design_system/components/chat_input/design_system_chat_input.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/state/event_share_director.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Where the user types or says what to change in what is shared.
///
/// What they say is read for that and kept nowhere: it is no entry of the event,
/// and not in what is shared. It lands in the field to be corrected, and is
/// acted on once they send it.
class EventShareInstruction extends ConsumerStatefulWidget {
  const new({
    required this.eventId,
    required this.source,
    required this.words,
    super.key,
  });

  final String eventId;
  final EventShareSource source;

  /// Kept by the sheet, for them to be there again when nothing came of them.
  final TextEditingController words;

  @override
  ConsumerState<EventShareInstruction> createState() =>
      _EventShareInstructionState();
}

class _EventShareInstructionState extends ConsumerState<EventShareInstruction>
    with AutomaticKeepAliveClientMixin {
  late final _review = DictationReview(widget.words);

  /// Shared by the whole app, so a take that was begun elsewhere is not to land
  /// here.
  late final ChatRecorderController _recorder;
  bool _isOwn = false;
  String? _error;

  /// A take goes on while the list is scrolled.
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _recorder = ref.read(chatRecorderControllerProvider.notifier);
    ref.listenManual(chatRecorderControllerProvider, (before, now) {
      if (!_isOwn) return;
      final transcript = now.transcript?.trim() ?? '';
      if (now.error != null && now.error != before?.error) {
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
      Future.microtask(_recorder.clearResult);
    });
  }

  @override
  void dispose() {
    if (_isOwn) {
      // Nothing is changed while widgets are taken down.
      _isOwn = false;
      Future.microtask(_recorder.cancel);
    }
    _review.dispose();
    super.dispose();
  }

  /// After what is there already.
  void _land(String transcript) {
    final before = widget.words.text.trimRight();
    final all = before.isEmpty ? transcript : '$before $transcript';
    widget.words.value = TextEditingValue(
      text: all,
      selection: TextSelection.collapsed(offset: all.length),
    );
  }

  void _record() {
    final dictation = ref.read(subjectDictationProvider(widget.eventId));
    setState(() {
      _isOwn = true;
      _error = null;
    });
    _recorder
        .start(
          resolveTranscriptionTarget: dictation.resolveTarget,
          proposeCorrections: dictation.proposeCorrections,
          resolveDictionaryCategory: dictation.dictionaryCategory,
        )
        .ignore();
  }

  void _send() {
    setState(() => _error = null);
    ref
        .read(eventShareDirectorProvider(widget.eventId).notifier)
        .propose(widget.words.text.trim(), widget.source)
        .ignore();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final tokens = context.designTokens;
    final messages = context.messages;
    final direction = ref.watch(eventShareDirectorProvider(widget.eventId));
    final listeners = ref
        .watch(eventShareListenersProvider(widget.eventId))
        .value;
    if (listeners == null) return const SizedBox.shrink();
    if (!listeners.canAct) return _Quiet(messages.eventShareSayNoModel);
    final recorder = ref.watch(chatRecorderControllerProvider);
    final isIdle = recorder.status == ChatRecorderStatus.idle;
    final isThinking = direction.isThinking;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.spacing.step5,
        tokens.spacing.step4,
        tokens.spacing.step5,
        tokens.spacing.step3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DictationReviewRows(review: _review),
          DesignSystemChatInput(
            controller: widget.words,
            hintText: messages.eventShareSayHint,
            helperText: isThinking ? messages.eventShareThinking : null,
            showKeyboardHint: false,
            enabled: !isThinking,
            errorText:
                _error ??
                switch (direction.problem) {
                  null => null,
                  EventShareProblem.noModel => messages.eventShareSayNoModel,
                  EventShareProblem.nothing => messages.eventShareSayNothing,
                  EventShareProblem.failed =>
                    direction.detail ?? messages.eventReportFailed,
                },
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
            onStartRecording: isIdle ? _record : null,
            onFinishRecording: _recorder.stopAndTranscribe,
            onCancelRecording: _recorder.cancel,
            onSend: _send,
            onStop: isThinking
                ? ref
                      .read(eventShareDirectorProvider(widget.eventId).notifier)
                      .dismiss
                : null,
          ),
          // Never cut short, and there while it is recorded too.
          Padding(
            padding: EdgeInsets.only(top: tokens.spacing.step3),
            child: Text(
              listeners.outside.isEmpty
                  ? messages.goalStaysOnDevices
                  : messages.eventShareGets(listeners.outside.join(', ')),
              style: tokens.typography.styles.others.caption.copyWith(
                color: tokens.colors.text.mediumEmphasis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Quiet extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacing.step5,
      ).copyWith(top: tokens.spacing.step4),
      child: Text(
        text,
        style: tokens.typography.styles.body.bodySmall.copyWith(
          color: tokens.colors.text.mediumEmphasis,
        ),
      ),
    );
  }
}
