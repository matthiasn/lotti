import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/companion_report_layout.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/toggles/design_system_toggle.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/logic/goal_today_session.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/state/goal_today_session_providers.dart';
import 'package:lotti/features/goals/ui/coach_session_voice.dart';
import 'package:lotti/features/goals/ui/goal_log_today_sheet.dart';
import 'package:lotti/features/goals/ui/unified/goal_home_words.dart';
import 'package:lotti/features/goals/ui/unified/goal_today_block.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/tts/cloud/tts_cloud_route.dart';
import 'package:lotti/features/tts/ui/playback_failure_toast.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

/// The utterance the coach speaks the session under.
const goalTodaySessionSpeechSourceId = 'goal-today-session';

/// Opens "Go through today" over the page it was asked from.
Future<void> openGoalTodaySession(
  BuildContext context, {
  required GoalTodayDoor door,
  required List<GoalHomeEntry> entries,
  int dueTasks = 0,
}) => Navigator.of(context, rootNavigator: true).push(
  MaterialPageRoute<void>(
    fullscreenDialog: true,
    builder: (_) => GoalTodaySessionPage(
      door: door,
      asks: goalTodayAsks(entries),
      dueTasks: dueTasks,
    ),
  ),
);

/// "Go through today", offered while a goal still needs the user today and
/// the session was not gone through ([goalTodaySessionOffered]); nothing
/// otherwise. The same button on Goals and on the day page.
class GoalTodaySessionButton extends ConsumerWidget {
  const new({
    required this.door,
    required this.entries,
    this.dueTasks = 0,
    super.key,
  });

  final GoalTodayDoor door;
  final List<GoalHomeEntry> entries;

  /// The tasks due today, which her last line names on the day page.
  final int dueTasks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gone = ref.watch(goalTodaySessionDayProvider);
    if (!goalTodaySessionOffered(
      entries: entries,
      today: ref.watch(habitsNowProvider)(),
      goneThrough: gone.value,
      known: gone.hasValue,
    )) {
      return const SizedBox.shrink();
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: DesignSystemButton(
        key: const ValueKey('goal-today-session-open'),
        label: context.messages.goalTodaySessionOpen,
        variant: DesignSystemButtonVariant.secondary,
        onPressed: () => openGoalTodaySession(
          context,
          door: door,
          entries: entries,
          dueTasks: dueTasks,
        ),
      ),
    );
  }
}

/// What was saved for [answer], in words.
String goalTodayAnswerLabel(
  AppLocalizations messages,
  GoalTodayAnswer answer,
) => switch (answer) {
  GoalTodayAnswer.done => messages.goalTodaySessionAnswerDone,
  GoalTodayAnswer.later => messages.goalTodaySessionLater,
  GoalTodayAnswer.skipped => messages.goalTodaySessionAnswerSkipped,
};

/// "Go through today": the coach asks about each goal that needs the user
/// today, one at a time. *Mark done* records it as on the goal's row,
/// *Later today* leaves it open, *Skip today* settles a habit's day without
/// counting it. The last screen lists what was said, and its button is
/// named for the page the session was opened from.
///
/// [asks] is fixed when the session opens, so a goal marked done does not
/// reshuffle the questions. She says each line aloud while Sound is on and
/// a voice is set up; with a screen reader she stays silent and the line is
/// announced.
class GoalTodaySessionPage extends ConsumerStatefulWidget {
  const new({
    required this.door,
    required this.asks,
    this.dueTasks = 0,
    super.key,
  });

  final GoalTodayDoor door;
  final List<GoalHomeEntry> asks;
  final int dueTasks;

  @override
  ConsumerState<GoalTodaySessionPage> createState() =>
      _GoalTodaySessionPageState();
}

class _GoalTodaySessionPageState extends ConsumerState<GoalTodaySessionPage>
    with CoachSessionVoice<GoalTodaySessionPage> {
  @override
  String get coachSpeechSourceId => goalTodaySessionSpeechSourceId;

  var _index = 0;

  /// What was said, by goal, in the order it was said.
  final _answers = <String, GoalTodayAnswer>{};
  var _saving = false;

  GoalHomeEntry? get _ask =>
      _index < widget.asks.length ? widget.asks[_index] : null;

  @override
  void initState() {
    super.initState();
    // Not awaited: she waits for the stored choice before her first line.
    loadSound();
  }

  /// Moves to the next goal, with [answer] saved for this one when given.
  void _next([GoalTodayAnswer? answer]) {
    final ask = _ask;
    if (ask == null) return;
    stopVoice();
    setState(() {
      if (answer != null) _answers[ask.agentId] = answer;
      _index++;
      _saving = false;
    });
    if (_ask == null) {
      // Not awaited: the button on both doors goes with the state change.
      ref
          .read(goalTodaySessionDayProvider.notifier)
          .markGone(ref.read(habitsNowProvider)());
    }
  }

  Future<void> _skipToday(GoalHomeEntry ask, String habitId) async {
    stopVoice();
    setState(() => _saving = true);
    final skipped = await skipGoalHabitToday(
      ref,
      agentId: ask.agentId,
      habitId: habitId,
    );
    if (!mounted) return;
    if (skipped && _ask?.agentId == ask.agentId) {
      _next(GoalTodayAnswer.skipped);
    } else {
      setState(() => _saving = false);
    }
  }

  void _close() {
    stopVoice();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final locale = Localizations.localeOf(context);
    final today = GoalWindow.dayUtc(ref.watch(habitsNowProvider)());
    final ask = _ask;
    final asks = widget.asks;
    // The session has no profile of its own: she speaks with the voice of
    // the first goal's agent, else the on-device one.
    final setup = asks.isEmpty
        ? null
        : ref.watch(goalAgentResolvedSetupProvider(asks.first.agentId));
    final voice = TtsCloudRoute.fromProfile(
      setup?.value?.profile,
      languageCode: locale.languageCode,
    );
    final canSpeak = SummaryReadAloudButton.canSpeak(ref, voice);
    final companion =
        ref.watch(configFlagProvider(enableCompanionFlag)).value ?? false;
    listenForPlaybackFailure(ref, context, goalTodaySessionSpeechSourceId);

    // The row as it stands now: marking it done on its own button is the
    // answer, and moves on.
    final live = ask == null
        ? null
        : ref.watch(goalHomeRowProvider(ask.agentId)).row;
    if (ask != null) {
      ref.listen(goalHomeRowProvider(ask.agentId), (previous, next) {
        if ((previous?.row.needsYou ?? true) &&
            !next.row.needsYou &&
            _ask?.agentId == ask.agentId &&
            !_answers.containsKey(ask.agentId) &&
            !_saving) {
          _next(GoalTodayAnswer.done);
        }
      });
    }

    final line = ask == null
        ? [
            messages.goalTodaySessionEnd,
            if (widget.door == GoalTodayDoor.day && widget.dueTasks > 0)
              messages.goalTodaySessionEndTasks(widget.dueTasks),
          ].join(' ')
        : [
            // Worded from the goal as the session opened on it, so the
            // question does not change under the user.
            goalTodaySpoken(
                  messages,
                  ask,
                  today: today,
                  locale: locale.toLanguageTag(),
                ) ??
                ask.title,
            messages.goalTodaySessionQuestion,
          ].join(' ');
    if (canSpeak) holdVoice();
    if (sound &&
        soundLoaded &&
        canSpeak &&
        !(setup?.isLoading ?? false) &&
        !MediaQuery.accessibleNavigationOf(context)) {
      sayWhenNew(line, voice);
    }

    final body = tokens.typography.styles.body;
    final quiet = body.bodySmall.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    final lastAnswered = _answers.isEmpty ? null : _answers.keys.last;
    final single = live?.openHabits.singleOrNull;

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
                        ask == null
                            ? messages.goalTodaySessionCaptionEnd
                            : messages.goalTodaySessionCaption(
                                _index + 1,
                                asks.length,
                              ),
                        key: const ValueKey('goal-today-session-caption'),
                        style: tokens.typography.styles.others.caption.copyWith(
                          color: tokens.colors.text.mediumEmphasis,
                        ),
                      ),
                    ),
                  ),
                  if (canSpeak)
                    DesignSystemToggle(
                      key: const ValueKey('goal-today-session-sound'),
                      value: sound,
                      label: messages.goalSetupSound,
                      onChanged: (on) => setSound(on: on),
                    ),
                  DesignSystemIconAction(
                    key: const ValueKey('goal-today-session-close'),
                    icon: LottiIcons.close,
                    tooltip: messages.goalCheckInClose,
                    onPressed: _close,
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
                                  sourceId: goalTodaySessionSpeechSourceId,
                                ),
                              ),
                            ),
                          ),
                        if (ask != null && lastAnswered != null)
                          Text(
                            messages.goalSetupSaved(
                              [
                                asks
                                    .firstWhere(
                                      (entry) => entry.agentId == lastAnswered,
                                    )
                                    .title,
                                goalTodayAnswerLabel(
                                  messages,
                                  _answers[lastAnswered]!,
                                ),
                              ].join(' · '),
                            ),
                            key: const ValueKey('goal-today-session-saved'),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: quiet,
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
                                  key: const ValueKey(
                                    'goal-today-session-line',
                                  ),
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
                                sourceId: goalTodaySessionSpeechSourceId,
                                text: line,
                                cloudRoute: voice,
                                playLabel: messages.goalCoachPlayAloud,
                              ),
                          ],
                        ),
                        if (ask != null && live != null) ...[
                          DesignSystemSectionCard(
                            key: ValueKey('goal-today-session-goal-$_index'),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: tokens.spacing.step3,
                              children: [
                                Text(
                                  ask.title,
                                  style: tokens
                                      .typography
                                      .styles
                                      .subtitle
                                      .subtitle1
                                      .copyWith(
                                        color: tokens.colors.text.highEmphasis,
                                      ),
                                ),
                                if (live.count case final count?)
                                  Text(
                                    goalHomeCountLabel(messages, count),
                                    style: quiet,
                                  ),
                                if (goalHomeStepLine(
                                      messages,
                                      live,
                                      today: today,
                                      locale: locale.toLanguageTag(),
                                    )
                                    case final stepLine?)
                                  if (live case GoalHomeRow(
                                    nextStepDue: true,
                                    nextStep: final step?,
                                  ))
                                    GoalStepDue(
                                      step: step,
                                      line: stepLine,
                                      primary: live.openHabits.isEmpty,
                                    )
                                  else
                                    Text(stepLine, style: quiet),
                                GoalTodayAction(
                                  agentId: ask.agentId,
                                  home: live,
                                  today: today,
                                  primary: true,
                                ),
                              ],
                            ),
                          ),
                          Wrap(
                            spacing: tokens.spacing.step3,
                            runSpacing: tokens.spacing.step3,
                            children: [
                              DesignSystemButton(
                                key: const ValueKey('goal-today-session-later'),
                                label: messages.goalTodaySessionLater,
                                variant: DesignSystemButtonVariant.secondary,
                                onPressed: _saving
                                    ? null
                                    : () => _next(GoalTodayAnswer.later),
                              ),
                              // A habit's day can be skipped; a task is
                              // done later or not at all.
                              if (single != null)
                                DesignSystemButton(
                                  key: const ValueKey(
                                    'goal-today-session-skip-today',
                                  ),
                                  label: messages.goalTodaySessionSkipToday,
                                  variant: DesignSystemButtonVariant.secondary,
                                  isLoading: _saving,
                                  onPressed: _saving
                                      ? null
                                      : () => _skipToday(ask, single.habitId),
                                ),
                              DesignSystemButton(
                                key: const ValueKey(
                                  'goal-today-session-skip-question',
                                ),
                                label: messages.goalSetupSkip,
                                variant: DesignSystemButtonVariant.tertiary,
                                onPressed: _saving ? null : _next,
                              ),
                            ],
                          ),
                        ],
                        if (ask == null && _answers.isNotEmpty)
                          DesignSystemSectionCard(
                            key: const ValueKey('goal-today-session-summary'),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: tokens.spacing.step3,
                              children: [
                                Text(
                                  messages.goalTodaySessionSavedTitle,
                                  style: tokens.typography.styles.others.caption
                                      .copyWith(
                                        color:
                                            tokens.colors.text.mediumEmphasis,
                                      ),
                                ),
                                for (final entry in asks)
                                  if (_answers[entry.agentId]
                                      case final answer?)
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          entry.title,
                                          style: body.bodyMedium.copyWith(
                                            color:
                                                tokens.colors.text.highEmphasis,
                                          ),
                                        ),
                                        Text(
                                          goalTodayAnswerLabel(
                                            messages,
                                            answer,
                                          ),
                                          style: quiet,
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
              ),
            ),
            if (ask == null)
              Padding(
                padding: EdgeInsets.all(tokens.spacing.step5),
                child: DesignSystemButton(
                  key: const ValueKey('goal-today-session-back'),
                  label: switch (widget.door) {
                    GoalTodayDoor.goals => messages.goalTodaySessionBackGoals,
                    GoalTodayDoor.day => messages.goalTodaySessionBackDay,
                  },
                  onPressed: _close,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
