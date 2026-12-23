import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/voice_auto_send_controller.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/companion_report_layout.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_error_message.dart';
import 'package:lotti/features/agents/ui/chat/dictation_review.dart';
import 'package:lotti/features/agents/ui/chat/voice_auto_send_toggle.dart';
import 'package:lotti/features/ai/state/subject_dictation_providers.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/dashboards/ui/pages/measurables/measurables_page.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/chat_input/design_system_chat_input.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/components/toggles/design_system_toggle.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_habit_words.dart';
import 'package:lotti/features/goals/logic/goal_setup_words.dart';
import 'package:lotti/features/goals/model/goal_setup_input.dart';
import 'package:lotti/features/goals/state/goal_setup_controller.dart';
import 'package:lotti/features/goals/ui/coach_session_voice.dart';
import 'package:lotti/features/goals/ui/goal_privacy_line.dart';
import 'package:lotti/features/goals/ui/setup/goal_setup_proposal.dart';
import 'package:lotti/features/habits/model/habit_form_mapping.dart';
import 'package:lotti/features/habits/ui/widgets/editor/habit_signal_picker.dart';
import 'package:lotti/features/tts/cloud/tts_cloud_route.dart';
import 'package:lotti/features/tts/ui/playback_failure_toast.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/goal_routes.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

/// The utterance the coach speaks a setup session under: her mouth and the
/// play control follow the same playback.
const goalSetupSpeechSourceId = 'goal-setup';

/// Where the session's Sound switch is remembered; `false` when off.
const String goalSetupSoundSettingsKey = coachSessionSoundSettingsKey;

/// What the coach says at [state]: the question, the wait, what went
/// wrong, or the proposal's opening line.
String goalSetupLine(AppLocalizations messages, GoalSetupState state) =>
    switch (state.step) {
      GoalSetupStep.asking => state.question ?? messages.goalSetupQuestionWant,
      GoalSetupStep.following => messages.goalSetupNextThinking,
      GoalSetupStep.thinking => messages.goalSetupThinking,
      GoalSetupStep.failed =>
        state.failure == GoalSetupFailure.noModel
            ? messages.goalSetupNoModel
            : messages.goalSetupFailed,
      GoalSetupStep.proposal => messages.goalSetupProposalLine(
        state.proposal?.title ?? '',
      ),
    };

/// What the coach says aloud at [state]: [goalSetupLine], and on the proposal
/// first the habits with how often and the days already done, what she
/// understood to watch, with its numbers, what she only remembers, and the
/// caution about medicine in full. The question comes last, since it wants the answer.
String goalSetupSpokenLine(AppLocalizations messages, GoalSetupState state) {
  final line = goalSetupLine(messages, state);
  final proposal = state.proposal;
  if (proposal == null) return line;
  return [
    if (proposal.habits.isNotEmpty) '${messages.goalSetupHabits}.',
    for (final habit in proposal.habits)
      '${[
        habit.title,
        if (habit.perWeek > 0) goalHabitCadence(messages, habit.perWeek),
        if (habit.days.isNotEmpty) messages.goalHabitDaysDone(habit.days.length),
      ].join(', ')}.',
    if (proposal.measurements.isNotEmpty) '${messages.goalSetupPartWatch}.',
    for (final measurement in proposal.measurements)
      '${goalSetupMeasurementText(messages, measurement, spoken: true)}.',
    if (proposal.notIncluded.isNotEmpty)
      '${messages.goalSetupAlsoRemember}: ${proposal.notIncluded.join(', ')}.',
    if (proposal.changesMedicine) messages.goalSetupMedicineCaution,
    line,
  ].join(' ');
}

/// A new goal as a short talk with the coach: what the user wants, then the
/// questions that follow from it, answered by voice or by typing, then her
/// proposal to accept or change part by part. *That's all* goes to the
/// proposal at any point. Nothing is written before *Yes, start*.
///
/// She says each line aloud while Sound is on and a voice is set up; the
/// microphone, an answer or Stop ends her voice at once. With a screen
/// reader running she stays silent and the lines are announced instead.
class GoalSetupPage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<GoalSetupPage> createState() => _GoalSetupPageState();
}

class _GoalSetupPageState extends ConsumerState<GoalSetupPage>
    with CoachSessionVoice<GoalSetupPage> {
  @override
  String get coachSpeechSourceId => goalSetupSpeechSourceId;

  final _text = TextEditingController();

  /// The corrections proposed for what was dictated into the field.
  late final _review = DictationReview(_text);

  /// The shared voice recorder, read once so [dispose] can still reach it.
  late final ChatRecorderController _recorder;

  /// Whether the recorder's current take is one this page started: the
  /// recorder is shared, and someone else's take must not land here.
  var _ownsRecording = false;

  /// The field holds spoken words the user has not confirmed yet.
  var _heard = false;
  String? _error;

  /// A take being cancelled; the recorder ignores a start until it is gone.
  Future<void>? _cancelling;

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
          _review.add(transcript, next.corrections);
          setState(() {
            _heard = true;
            _ownsRecording = false;
          });
          Future.microtask(_recorder.clearResult);
          // Only the finished transcript ends up here, and once: the take is
          // let go of above. A correction to decide on is read first.
          if ((ref.read(voiceAutoSendProvider).value ?? false) &&
              _review.pending.isEmpty) {
            _send();
          }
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
        if (previous?.step == next.step &&
            previous?.turns.length == next.turns.length) {
          return;
        }
        // A take belongs to the question it was started on; its words must
        // not land in the next field.
        if (_ownsRecording) {
          _ownsRecording = false;
          _cancelling = _recorder.cancel();
        }
        // Her line belongs to the question it was said for.
        stopVoice();
        // A question's field opens on what was answered to it before.
        _text.text = next.draft;
        _text.selection = TextSelection.collapsed(offset: _text.text.length);
        setState(() {
          _heard = false;
          _error = null;
        });
      });
    // Not awaited: she waits for the stored choice before her first line.
    loadSound();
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
    _review.dispose();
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
    stopVoice();
    beamToNamed(path);
  }

  void _send() {
    stopVoice();
    ref
        .read(goalSetupControllerProvider.notifier)
        .answer(_text.text, languageCode: _languageCode);
  }

  /// Opens the picker of the measurables the coach may see. Only what is
  /// ticked there is handed on, and only its name and unit.
  Future<void> _pickMeasurables(List<MeasurableDataType> measurables) {
    stopVoice();
    return ModalUtils.showSinglePageModal<void>(
      context: context,
      builder: (_) => HabitSignalPicker(
        title: context.messages.goalSetupShowMeasurables,
        help: context.messages.goalSetupMeasurablesHelp,
        measurables: measurables,
        workoutTypes: const [],
        offersHealth: false,
        selected: {
          for (final chosen
              in ref.read(goalSetupControllerProvider).measurables)
            (HabitSignalKind.measurable, chosen.id),
        },
        onToggle: (_, id, {required selected}) => _show([
          for (final chosen
              in ref.read(goalSetupControllerProvider).measurables)
            if (chosen.id != id) chosen,
          if (selected)
            for (final measurable in measurables)
              if (measurable.id == id)
                (
                  id: id,
                  name: measurable.displayName,
                  unit: measurable.isChoice ? '' : measurable.unitName,
                ),
        ]),
      ),
    );
  }

  void _show(List<GoalSetupMeasurable> chosen) =>
      ref.read(goalSetupControllerProvider.notifier).showMeasurables(chosen);

  Future<void> _startDictation() async {
    stopVoice();
    final asked = ref.read(goalSetupControllerProvider).turns.length;
    await _cancelling;
    // A tap that had to wait belongs to the question it was made on.
    final now = ref.read(goalSetupControllerProvider);
    if (!mounted ||
        now.step != GoalSetupStep.asking ||
        now.turns.length != asked) {
      return;
    }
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
    final spoken = goalSetupSpokenLine(messages, state);
    // With a screen reader the line is announced; two voices would talk
    // over each other.
    // Held from here: her own play control can start her without this page.
    if (canSpeak) holdVoice();
    if (sound &&
        soundLoaded &&
        canSpeak &&
        !profile.isLoading &&
        // The next question follows at once; talking over the wait would
        // only delay it.
        state.step != GoalSetupStep.following &&
        !MediaQuery.accessibleNavigationOf(context)) {
      sayWhenNew(spoken, voice);
    }

    final asking = state.step == GoalSetupStep.asking;
    final lastAnswer = state.turns.lastOrNull?.answer;
    final caption = switch (state.step) {
      GoalSetupStep.asking ||
      GoalSetupStep.following => messages.goalSetupCaption(
        state.turns.length + 1,
      ),
      GoalSetupStep.thinking ||
      GoalSetupStep.failed => messages.goalSetupCaptionThinking,
      GoalSetupStep.proposal => messages.goalSetupCaptionProposal,
    };
    final measurables = [
      ...?ref
          .watch(measurableDataTypesStreamProvider)
          .value
          ?.where((measurable) => measurable.deletedAt == null),
    ];
    final body = tokens.typography.styles.body;
    final byHand = DesignSystemButton(
      key: const ValueKey('goal-setup-by-hand'),
      label: messages.goalSetupByHand,
      variant: DesignSystemButtonVariant.quiet,
      onPressed: () {
        // On the first question what is in the field is the wish, sent or
        // not.
        final wish = (state.turns.firstOrNull?.answer ?? _text.text).trim();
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
                      value: sound,
                      label: messages.goalSetupSound,
                      onChanged: (on) => setSound(on: on),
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
                                text: spoken,
                                cloudRoute: voice,
                                playLabel: messages.goalCoachPlayAloud,
                              ),
                          ],
                        ),
                        if (asking && lastAnswer == null)
                          Text(
                            messages.goalSetupQuestionWantHelp,
                            style: body.bodyMedium.copyWith(
                              color: tokens.colors.text.mediumEmphasis,
                            ),
                          ),
                        // Said before the first answer, which is the first
                        // thing that leaves.
                        if (asking && lastAnswer == null)
                          GoalPrivacyLine(
                            profile: profile.value,
                            listens: true,
                            speaks: canSpeak,
                          ),
                        if (asking && lastAnswer != null)
                          Row(
                            spacing: tokens.spacing.step3,
                            children: [
                              Expanded(
                                child: Text(
                                  messages.goalSetupSaved(lastAnswer),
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
                        if (asking && measurables.isNotEmpty)
                          Wrap(
                            spacing: tokens.spacing.step3,
                            runSpacing: tokens.spacing.step2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              for (final chosen in state.measurables)
                                DesignSystemChip(
                                  key: ValueKey(
                                    'goal-setup-measurable-${chosen.id}',
                                  ),
                                  label: chosen.name,
                                  showRemove: true,
                                  selected: true,
                                  semanticsLabel:
                                      '${messages.deleteButton}: ${chosen.name}',
                                  onPressed: () => _show([
                                    for (final other in state.measurables)
                                      if (other.id != chosen.id) other,
                                  ]),
                                ),
                              DesignSystemButton(
                                key: const ValueKey('goal-setup-measurables'),
                                label: messages.goalSetupShowMeasurables,
                                leadingIcon: LottiIcons.measure,
                                variant: DesignSystemButtonVariant.tertiary,
                                onPressed: () => _pickMeasurables(measurables),
                              ),
                            ],
                          ),
                        if (state.step == GoalSetupStep.thinking ||
                            state.step == GoalSetupStep.following) ...[
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: DesignSystemSpinner(
                              key: const ValueKey('goal-setup-thinking'),
                              semanticsLabel: line,
                            ),
                          ),
                          for (final turn in state.turns)
                            Text(
                              messages.goalSetupSaved(turn.answer),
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
                            onAccept: () => controller.accept(_languageCode),
                            onChanged: controller.edit,
                          ),
                        Wrap(
                          spacing: tokens.spacing.step3,
                          children: [
                            if (lastAnswer != null &&
                                (asking ||
                                    state.step == GoalSetupStep.following))
                              DesignSystemButton(
                                key: const ValueKey('goal-setup-finish'),
                                label: messages.goalSetupFinish,
                                variant: DesignSystemButtonVariant.secondary,
                                onPressed: () {
                                  stopVoice();
                                  controller.finish(
                                    _text.text,
                                    languageCode: _languageCode,
                                  );
                                },
                              ),
                            if (asking || state.step == GoalSetupStep.failed)
                              byHand,
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (asking)
              _AnswerBar(
                controller: _text,
                review: _review,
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
/// read and corrected; Send saves them, or the switch under it as soon as
/// they are transcribed.
class _AnswerBar extends ConsumerWidget {
  const new({
    required this.controller,
    required this.review,
    required this.owned,
    required this.onSend,
    required this.onStartRecording,
    this.helperText,
    this.errorText,
  });

  final TextEditingController controller;

  /// Shown above the field while it has corrections to decide.
  final DictationReview review;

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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                DictationReviewRows(review: review),
                DesignSystemChatInput(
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
                    ChatRecorderStatus.idle =>
                      DesignSystemChatInputPhase.compose,
                  },
                  levels: recorder.getNormalizedAmplitudeHistory(),
                  elapsed: recorderState.elapsed,
                  partialTranscript: owned
                      ? recorderState.partialTranscript
                      : null,
                  onSend: onSend,
                  onStartRecording: onStartRecording,
                  onFinishRecording: recorder.stopAndTranscribe,
                  onCancelRecording: recorder.cancel,
                  autofocus: isDesktopLayout(context),
                ),
                const VoiceAutoSendToggle(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
