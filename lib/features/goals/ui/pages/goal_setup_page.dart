import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/companion_report_layout.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_error_message.dart';
import 'package:lotti/features/ai/state/subject_dictation_providers.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/chat_input/design_system_chat_input.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/components/toggles/design_system_toggle.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/state/goal_setup_controller.dart';
import 'package:lotti/features/goals/ui/setup/goal_setup_proposal.dart';
import 'package:lotti/features/tts/cloud/tts_cloud_route.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/features/tts/ui/playback_failure_toast.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/goal_routes.dart';
import 'package:material_ui/material_ui.dart';

/// The utterance the coach speaks a setup session under: her mouth and the
/// play control follow the same playback.
const goalSetupSpeechSourceId = 'goal-setup';

/// Where the session's Sound switch is remembered; `false` when off.
const goalSetupSoundSettingsKey = 'goal_setup_sound';

/// What the coach says at [state]: the question, the wait, what went
/// wrong, or the proposal's opening line.
String goalSetupLine(AppLocalizations messages, GoalSetupState state) =>
    switch (state.step) {
      GoalSetupStep.want => messages.goalSetupQuestionWant,
      GoalSetupStep.best => messages.goalSetupQuestionBest,
      GoalSetupStep.firstStep => messages.goalSetupQuestionStep,
      GoalSetupStep.hardDays => messages.goalSetupQuestionHard,
      GoalSetupStep.thinking => messages.goalSetupThinking,
      GoalSetupStep.failed =>
        state.failure == GoalSetupFailure.noModel
            ? messages.goalSetupNoModel
            : messages.goalSetupFailed,
      GoalSetupStep.proposal => messages.goalSetupProposalLine(
        state.proposal?.title ?? '',
      ),
    };

/// A new goal as a short talk with the coach: four questions, one at a
/// time, answered by voice or by typing, then her proposal to accept or
/// change part by part. Nothing is written before *Yes, start*.
///
/// She says each line aloud while Sound is on and a voice is set up; the
/// microphone, an answer or Stop ends her voice at once. With a screen
/// reader running she stays silent and the lines are announced instead.
class GoalSetupPage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<GoalSetupPage> createState() => _GoalSetupPageState();
}

class _GoalSetupPageState extends ConsumerState<GoalSetupPage> {
  final _text = TextEditingController();

  /// The shared voice recorder, read once so [dispose] can still reach it.
  late final ChatRecorderController _recorder;

  /// Whether the recorder's current take is one this page started: the
  /// recorder is shared, and someone else's take must not land here.
  var _ownsRecording = false;

  /// The field holds spoken words the user has not confirmed yet.
  var _heard = false;
  String? _error;
  var _sound = true;

  /// Whether the remembered Sound choice is known; she says nothing before.
  var _soundLoaded = false;

  /// The voice, held once it exists so that leaving can still silence it.
  TtsPlaybackController? _voice;

  /// Counts her turns: a line waiting to be said is dropped once anything
  /// has silenced her since.
  var _voiceTurn = 0;

  /// A take being cancelled; the recorder ignores a start until it is gone.
  Future<void>? _cancelling;

  /// The line she last said by herself, so a rebuild does not repeat it.
  String? _said;

  @override
  void initState() {
    super.initState();
    _recorder = ref.read(chatRecorderControllerProvider.notifier);
    _text.addListener(_typed);
    ref
      ..listenManual<ChatRecorderState>(chatRecorderControllerProvider, (
        previous,
        next,
      ) {
        if (!_ownsRecording) return;
        if (next.error != null && next.error != previous?.error) {
          setState(() {
            _error = chatRecorderErrorMessage(
              context,
              next.errorKind,
              keptInJournal: next.keptInJournal,
            );
            _ownsRecording = false;
          });
          Future.microtask(_recorder.clearResult);
          return;
        }
        final transcript = next.transcript?.trim();
        if (transcript != null &&
            transcript.isNotEmpty &&
            next.transcript != previous?.transcript) {
          final current = _text.text.trimRight();
          _text
            ..text = current.isEmpty ? transcript : '$current $transcript'
            ..selection = TextSelection.collapsed(offset: _text.text.length);
          setState(() {
            _heard = true;
            _ownsRecording = false;
          });
          Future.microtask(_recorder.clearResult);
          return;
        }
        // Back to idle with nothing to show: cancelled, or silence.
        if (next.status == ChatRecorderStatus.idle &&
            previous?.status != ChatRecorderStatus.idle) {
          setState(() => _ownsRecording = false);
        }
      })
      ..listenManual<GoalSetupState>(goalSetupControllerProvider, (
        previous,
        next,
      ) {
        if (next.goalAgentId case final agentId?) {
          _leave(goalDetailPath(agentId));
          return;
        }
        if (previous?.step == next.step) return;
        // A take belongs to the question it was started on; its words must
        // not land in the next field.
        if (_ownsRecording) {
          _ownsRecording = false;
          _cancelling = _recorder.cancel();
        }
        // Her line belongs to the question it was said for.
        _stopVoice();
        // A question's field opens on what was answered to it before.
        final question = next.question;
        _text.text = question == null ? '' : next.answers[question];
        _text.selection = TextSelection.collapsed(offset: _text.text.length);
        setState(() {
          _heard = false;
          _error = null;
        });
      });
    // Not awaited: she waits for the stored choice before her first line.
    _loadSound();
  }

  Future<void> _loadSound() async {
    String? stored;
    try {
      stored = await ref
          .read(settingsDbProvider)
          .itemByKey(goalSetupSoundSettingsKey);
    } on Object {
      // A choice that cannot be read leaves Sound on, as a new install has.
    }
    // A choice made while the stored one was read stands.
    if (!mounted || _soundLoaded) return;
    setState(() {
      _sound = stored != 'false';
      _soundLoaded = true;
    });
  }

  @override
  void dispose() {
    // A take this page started must not outlive it and land elsewhere;
    // deferred, because a provider may not change while the tree is torn
    // down.
    if (_ownsRecording) {
      _ownsRecording = false;
      Future.microtask(_recorder.cancel);
    }
    // A system back leaves without `_leave`; her line ends here too.
    if (_voice case final voice?) {
      Future.microtask(() => voice.stop(sourceId: goalSetupSpeechSourceId));
    }
    _text
      ..removeListener(_typed)
      ..dispose();
    super.dispose();
  }

  void _typed() {
    if (_error != null) setState(() => _error = null);
  }

  String get _languageCode => Localizations.localeOf(context).languageCode;

  /// Leaves for [path], her voice ending with the session.
  void _leave(String path) {
    _stopVoice();
    beamToNamed(path);
  }

  void _stopVoice() {
    _voiceTurn++;
    if (!ref.read(ttsPlaybackControllerProvider.exists)) return;
    // Not awaited: nothing here waits for her to fall silent.
    ref
        .read(ttsPlaybackControllerProvider.notifier)
        .stop(sourceId: goalSetupSpeechSourceId);
  }

  Future<void> _setSound({required bool on}) async {
    setState(() {
      _sound = on;
      _soundLoaded = true;
      // Switched back on, she says the line that is up.
      if (!on) _said = null;
    });
    if (!on) _stopVoice();
    await ref
        .read(settingsDbProvider)
        .saveSettingsItem(goalSetupSoundSettingsKey, '$on');
  }

  /// Says [line] once when it is new, after this frame.
  void _sayWhenNew(String line, TtsCloudRoute? voice) {
    if (_said == line) return;
    _said = line;
    final turn = ++_voiceTurn;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || turn != _voiceTurn) return;
      final tts = ref.read(ttsPlaybackControllerProvider.notifier);
      // `speak` does nothing while the line before is still playing.
      await tts.stop(sourceId: goalSetupSpeechSourceId);
      // The microphone, an answer or a newer line may have come meanwhile.
      if (!mounted || turn != _voiceTurn) return;
      await tts.speak(
        sourceId: goalSetupSpeechSourceId,
        text: line,
        language: _languageCode,
        cloudRoute: voice,
      );
    });
  }

  void _send() {
    _stopVoice();
    ref
        .read(goalSetupControllerProvider.notifier)
        .answer(_text.text, languageCode: _languageCode);
  }

  Future<void> _startDictation() async {
    _stopVoice();
    final step = ref.read(goalSetupControllerProvider).step;
    await _cancelling;
    // A tap that had to wait belongs to the question it was made on.
    if (!mounted || ref.read(goalSetupControllerProvider).step != step) return;
    setState(() {
      _ownsRecording = true;
      _error = null;
    });
    await _recorder.start(
      resolveTranscriptionTarget: ref.read(
        settingsDefaultDictationTargetProvider,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final state = ref.watch(goalSetupControllerProvider);
    final controller = ref.read(goalSetupControllerProvider.notifier);
    final profile = ref.watch(goalSetupProfileProvider);
    final voice = TtsCloudRoute.fromProfile(
      profile.value,
      languageCode: _languageCode,
    );
    final canSpeak = SummaryReadAloudButton.canSpeak(ref, voice);
    final companion =
        ref.watch(configFlagProvider(enableCompanionFlag)).value ?? false;
    listenForPlaybackFailure(ref, context, goalSetupSpeechSourceId);

    final line = goalSetupLine(messages, state);
    // With a screen reader the line is announced; two voices would talk
    // over each other.
    // Held from here: her own play control can start her without this page.
    if (canSpeak) _voice = ref.read(ttsPlaybackControllerProvider.notifier);
    if (_sound &&
        _soundLoaded &&
        canSpeak &&
        !profile.isLoading &&
        !MediaQuery.accessibleNavigationOf(context)) {
      _sayWhenNew(line, voice);
    }

    final question = state.question;
    final caption = switch (state.step) {
      GoalSetupStep.thinking ||
      GoalSetupStep.failed => messages.goalSetupCaptionThinking,
      GoalSetupStep.proposal => messages.goalSetupCaptionProposal,
      _ => messages.goalSetupCaption(question! + 1, goalSetupQuestionCount),
    };
    final helper = switch (state.step) {
      GoalSetupStep.want => messages.goalSetupQuestionWantHelp,
      GoalSetupStep.hardDays => messages.goalSetupQuestionHardHelp,
      _ => null,
    };
    final body = tokens.typography.styles.body;
    final byHand = DesignSystemButton(
      key: const ValueKey('goal-setup-by-hand'),
      label: messages.goalSetupByHand,
      variant: DesignSystemButtonVariant.quiet,
      onPressed: () {
        // On the first question what is in the field is the wish, sent or
        // not.
        final wish = (state.question == 0 ? _text.text : state.answers[0])
            .trim();
        _leave(
          wish.isEmpty ? goalCreatePath : goalCreatePathWith(intention: wish),
        );
      },
    );

    return Scaffold(
      backgroundColor: tokens.colors.background.level01,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.spacing.step5,
                vertical: tokens.spacing.step3,
              ),
              child: Row(
                spacing: tokens.spacing.step4,
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        caption,
                        key: const ValueKey('goal-setup-caption'),
                        style: tokens.typography.styles.others.caption.copyWith(
                          color: tokens.colors.text.mediumEmphasis,
                        ),
                      ),
                    ),
                  ),
                  if (canSpeak)
                    DesignSystemToggle(
                      key: const ValueKey('goal-setup-sound'),
                      value: _sound,
                      label: messages.goalSetupSound,
                      onChanged: (on) => _setSound(on: on),
                    ),
                  DesignSystemIconAction(
                    key: const ValueKey('goal-setup-close'),
                    icon: LottiIcons.close,
                    tooltip: messages.goalCheckInClose,
                    onPressed: () => _leave(goalsRootPath),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(tokens.spacing.step5),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: kProseMeasureWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: tokens.spacing.step4,
                      children: [
                        if (companion)
                          const Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: ExcludeSemantics(
                              child: CompanionSlot(
                                height: ControlSizes.companionCard,
                                child: CompanionSpeaker(
                                  sourceId: goalSetupSpeechSourceId,
                                ),
                              ),
                            ),
                          ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: tokens.spacing.step4,
                          children: [
                            Expanded(
                              // Announced when it changes: her line is the
                              // page's one moving part.
                              child: Semantics(
                                liveRegion: true,
                                child: Text(
                                  line,
                                  key: const ValueKey('goal-setup-line'),
                                  style: tokens
                                      .typography
                                      .styles
                                      .heading
                                      .heading3
                                      .copyWith(
                                        color: tokens.colors.text.highEmphasis,
                                      ),
                                ),
                              ),
                            ),
                            if (canSpeak)
                              SummaryReadAloudButton(
                                sourceId: goalSetupSpeechSourceId,
                                text: line,
                                cloudRoute: voice,
                                playLabel: messages.goalCoachPlayAloud,
                              ),
                          ],
                        ),
                        if (helper != null)
                          Text(
                            helper,
                            style: body.bodyMedium.copyWith(
                              color: tokens.colors.text.mediumEmphasis,
                            ),
                          ),
                        if (question != null && question > 0)
                          Row(
                            spacing: tokens.spacing.step3,
                            children: [
                              Expanded(
                                child: Text(
                                  messages.goalSetupSaved(
                                    state.answers[question - 1],
                                  ),
                                  key: const ValueKey('goal-setup-saved'),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: body.bodySmall.copyWith(
                                    color: tokens.colors.text.mediumEmphasis,
                                  ),
                                ),
                              ),
                              DesignSystemButton(
                                key: const ValueKey('goal-setup-undo'),
                                label: messages.designSystemUndoLabel,
                                semanticsLabel: messages.goalSetupChangeAnswer,
                                variant: DesignSystemButtonVariant.tertiary,
                                onPressed: controller.back,
                              ),
                            ],
                          ),
                        if (state.step == GoalSetupStep.thinking) ...[
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: DesignSystemSpinner(
                              key: const ValueKey('goal-setup-thinking'),
                              semanticsLabel: messages.goalSetupThinking,
                            ),
                          ),
                          for (final answer in state.answers)
                            if (answer.isNotEmpty)
                              Text(
                                messages.goalSetupSaved(answer),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: body.bodySmall.copyWith(
                                  color: tokens.colors.text.mediumEmphasis,
                                ),
                              ),
                        ],
                        if (state.step == GoalSetupStep.failed)
                          Wrap(
                            spacing: tokens.spacing.step3,
                            runSpacing: tokens.spacing.step3,
                            children: [
                              if (state.failure != GoalSetupFailure.noModel)
                                DesignSystemButton(
                                  key: const ValueKey('goal-setup-retry'),
                                  label: messages.goalSetupTryAgain,
                                  onPressed: () =>
                                      controller.retry(_languageCode),
                                ),
                              DesignSystemButton(
                                key: const ValueKey('goal-setup-change'),
                                label: messages.goalSetupChangeAnswer,
                                variant: DesignSystemButtonVariant.secondary,
                                onPressed: controller.back,
                              ),
                            ],
                          ),
                        if (state.proposal case final proposal?)
                          GoalSetupProposalView(
                            proposal: proposal,
                            saving: state.saving,
                            saveFailed: state.failure == GoalSetupFailure.save,
                            onAccept: controller.accept,
                            onChanged: controller.edit,
                          ),
                        Wrap(
                          spacing: tokens.spacing.step3,
                          children: [
                            if (state.step == GoalSetupStep.hardDays)
                              DesignSystemButton(
                                key: const ValueKey('goal-setup-skip'),
                                label: messages.goalSetupSkip,
                                variant: DesignSystemButtonVariant.tertiary,
                                onPressed: () {
                                  _stopVoice();
                                  controller.answer(
                                    '',
                                    languageCode: _languageCode,
                                  );
                                },
                              ),
                            if (state.step != GoalSetupStep.thinking &&
                                state.step != GoalSetupStep.proposal)
                              byHand,
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (question != null)
              _AnswerBar(
                controller: _text,
                owned: _ownsRecording,
                helperText: _heard ? messages.goalSetupHeardRight : null,
                errorText: _error,
                onSend: _send,
                onStartRecording: _startDictation,
              ),
          ],
        ),
      ),
    );
  }
}

/// The session's answer field: the chat input every conversation in the
/// app uses, on the shared recorder. Spoken words land in the field to be
/// read and corrected; Send is what saves them.
class _AnswerBar extends ConsumerWidget {
  const new({
    required this.controller,
    required this.owned,
    required this.onSend,
    required this.onStartRecording,
    this.helperText,
    this.errorText,
  });

  final TextEditingController controller;

  /// Whether the recorder's take is this page's; another consumer's reads
  /// as idle here.
  final bool owned;
  final String? helperText;
  final String? errorText;
  final VoidCallback onSend;
  final VoidCallback onStartRecording;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final recorderState = ref.watch(chatRecorderControllerProvider);
    final recorder = ref.read(chatRecorderControllerProvider.notifier);
    final status = owned ? recorderState.status : ChatRecorderStatus.idle;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.colors.background.level01,
        border: Border(
          top: BorderSide(color: tokens.colors.decorative.level01),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.spacing.step5,
          vertical: tokens.spacing.step4,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kProseMeasureWidth),
            child: DesignSystemChatInput(
              key: const ValueKey('goal-setup-answer'),
              controller: controller,
              hintText: context.messages.goalSetupWriteHere,
              helperText: helperText,
              errorText: errorText,
              phase: switch (status) {
                ChatRecorderStatus.recording =>
                  DesignSystemChatInputPhase.recording,
                ChatRecorderStatus.processing =>
                  DesignSystemChatInputPhase.transcribing,
                ChatRecorderStatus.idle => DesignSystemChatInputPhase.compose,
              },
              levels: recorder.getNormalizedAmplitudeHistory(),
              elapsed: recorderState.elapsed,
              partialTranscript: owned ? recorderState.partialTranscript : null,
              onSend: onSend,
              onStartRecording: onStartRecording,
              onFinishRecording: recorder.stopAndTranscribe,
              onCancelRecording: recorder.cancel,
              autofocus: isDesktopLayout(context),
            ),
          ),
        ),
      ),
    );
  }
}
