import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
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
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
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
  ProviderListenable<int?>? dueTasks,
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
    this.dueTasks,
    this.primary = false,
    super.key,
  });

  final GoalTodayDoor door;
  final List<GoalHomeEntry> entries;

  /// Whether this is the one filled button of its page.
  final bool primary;

  /// How many tasks are still due today, which her last line names on the
  /// day page. Read when the last screen is shown, so tasks done during the
  /// session are not counted.
  final ProviderListenable<int?>? dueTasks;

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
        variant: primary
            ? DesignSystemButtonVariant.primary
            : DesignSystemButtonVariant.secondary,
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
/// One answer at a time: while a write is under way, and until the row has
/// been read again after one that went through, every other answer waits.
/// "Done" is saved only for a write made here. A goal that stops asking for
/// another reason (its step moved to another day, a skip synced from
/// another device) is passed over with nothing saved. The questions are
/// about the day the session opened on; past midnight it closes instead of
/// writing.
///
/// [asks] is fixed when the session opens, so a goal marked done does not
/// reshuffle the questions. She says each line aloud while Sound is on and
/// a voice is set up; with a screen reader she stays silent and the line is
/// announced.
class GoalTodaySessionPage extends ConsumerStatefulWidget {
  const new({
    required this.door,
    required this.asks,
    this.dueTasks,
    super.key,
  });

  final GoalTodayDoor door;
  final List<GoalHomeEntry> asks;
  final ProviderListenable<int?>? dueTasks;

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

  /// Whether the answers are held: a write is under way, or one went
  /// through and the row has not been read again.
  var _saving = false;

  /// How many writes are under way right now. The Log today sheet can
  /// start a second one before the first has ended.
  var _writes = 0;

  /// What the row showed before a write that went through, of its step or
  /// of its habits: the answers wait until it shows something else.
  ({bool step, Object shown})? _awaited;

  /// The completions written here that stand for this question. A habit's
  /// is one more for each Mark done that went through and one less for an
  /// Undo; a step's has no Undo.
  var _habitsDone = 0;
  var _stepsDone = 0;

  /// The count of due tasks her last line showed, kept while the day's
  /// tasks are read again.
  int? _shownDue;

  /// What the writes made here recorded for this question, if any stands.
  GoalTodayAnswer? get _wrote =>
      _habitsDone + _stepsDone > 0 ? GoalTodayAnswer.done : null;

  /// The day the questions are about.
  late final DateTime _day;

  GoalHomeEntry? get _ask =>
      _index < widget.asks.length ? widget.asks[_index] : null;

  @override
  void initState() {
    super.initState();
    _day = GoalWindow.dayUtc(ref.read(habitsNowProvider)());
    // Not awaited: she waits for the stored choice before her first line.
    loadSound();
  }

  /// Whether the day has turned since the session opened. Its questions
  /// are about the day before, so it closes without writing anything.
  bool _dayOver() {
    if (GoalWindow.dayUtc(ref.read(habitsNowProvider)()) == _day) return false;
    _close();
    return true;
  }

  /// What a write changes in a row. A habit write changes its habits; a
  /// write to its [step] changes the step and its stored version, which a
  /// task reopened elsewhere changes too. Each is read back by itself: an
  /// edit to the task does not answer a habit write.
  static Object _shown(GoalHomeRow row, {required bool step}) => step
      ? (row.nextStep?.meta.id, row.nextStep?.meta.updatedAt, row.nextStepDue)
      : (
          row.openHabits.map((habit) => habit.habitId).join(','),
          row.doneToday?.habitId,
        );

  /// An answer button of question [index]. A second tap in the frame of
  /// the first still calls the button it was drawn with, so the hold and
  /// the question are checked here as well. Passing on what remains keeps
  /// a completion that was written here.
  void _answer(int index, [GoalTodayAnswer? answer]) {
    if (!_saving && index == _index) _next(answer ?? _wrote);
  }

  /// Moves to the next goal that still asks, with [answer] saved for this
  /// one when given.
  void _next([GoalTodayAnswer? answer]) {
    final ask = _ask;
    if (ask == null || _dayOver()) return;
    stopVoice();
    setState(() {
      if (answer != null) _answers[ask.agentId] = answer;
      _index++;
      // A goal settled while an earlier one was asked about is passed
      // over: nothing announces a row that changed before its turn.
      for (var next = _ask; next != null; next = _ask) {
        final live = ref.read(goalHomeRowProvider(next.agentId));
        if (!live.resolved || live.row.needsYou) break;
        _index++;
      }
      _saving = false;
      _writes = 0;
      _awaited = null;
      _habitsDone = 0;
      _stepsDone = 0;
    });
    if (_ask == null) {
      // Not awaited: the button on both doors goes with the state change.
      ref
          .read(goalTodaySessionDayProvider.notifier)
          .markGone(ref.read(habitsNowProvider)());
    }
  }

  /// Called when the row was read again or a write here ended: moves on
  /// once the goal asks for nothing more, else gives the answers back.
  void _settle() {
    final ask = _ask;
    if (ask == null || _writes > 0) return;
    final row = ref.read(goalHomeRowProvider(ask.agentId)).row;
    // Read again, but still from before the write: its progress is being
    // fetched.
    if (_awaited case final awaited?
        when _shown(row, step: awaited.step) == awaited.shown) {
      return;
    }
    _awaited = null;
    if (!row.needsYou) {
      // Done only when a write here recorded it.
      _next(_wrote);
    } else if (_saving) {
      setState(() => _saving = false);
    }
  }

  /// Runs a write of the row's own buttons, or of its Log today sheet,
  /// holding the other answers. [step] says the write is to the next step.
  Future<GoalHabitWriteResult> _rowWrite(
    Future<GoalHabitWriteResult> Function() write, {
    required bool completes,
    bool step = false,
  }) async {
    final ask = _ask;
    if (ask == null || _dayOver()) return GoalHabitWriteResult.failed;
    final before = _shown(
      ref.read(goalHomeRowProvider(ask.agentId)).row,
      step: step,
    );
    stopVoice();
    setState(() {
      _saving = true;
      _writes++;
    });
    final result = await write();
    if (!mounted || _ask?.agentId != ask.agentId) return result;
    _writes--;
    // Only a write that went through is this session's answer, and only
    // such a write has a new reading of the row coming. A day or a task
    // that was settled elsewhere first is neither.
    if (result == GoalHabitWriteResult.saved) {
      // An Undo opens the day's habit again, so it takes back a habit
      // completion written here, never a step that was marked done.
      if (step) {
        _stepsDone++;
      } else if (completes) {
        _habitsDone++;
      } else if (_habitsDone > 0) {
        _habitsDone--;
      }
      _awaited = (step: step, shown: before);
    }
    _settle();
    return result;
  }

  Future<void> _skipToday(GoalHomeEntry ask, String habitId) async {
    if (_saving || _ask?.agentId != ask.agentId || _dayOver()) return;
    stopVoice();
    setState(() {
      _saving = true;
      _writes++;
    });
    final result = await skipGoalHabitToday(
      ref,
      agentId: ask.agentId,
      habitId: habitId,
    );
    if (!mounted || _ask?.agentId != ask.agentId) return;
    _writes--;
    if (result == GoalHabitWriteResult.saved) {
      _next(GoalTodayAnswer.skipped);
    } else {
      // Failed, or the day already had an outcome, which the row shows
      // once it is read again.
      _settle();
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
    final today = _day;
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

    // The row as it stands now, read again after every write.
    final live = ask == null
        ? null
        : ref.watch(goalHomeRowProvider(ask.agentId)).row;
    if (ask != null) {
      ref.listen(goalHomeRowProvider(ask.agentId), (_, _) {
        if (_ask?.agentId == ask.agentId) _settle();
      });
    }
    final dueCount = widget.dueTasks;
    // Null while the day's tasks are first read: her last line is not said
    // from a count that still holds a task just marked done.
    // A count that was shown stays until the next one is read.
    final dueTasks =
        dueCount != null && ask == null && widget.door == GoalTodayDoor.day
        ? _shownDue = ref.watch(dueCount) ?? _shownDue
        : 0;
    final index = _index;

    final line = ask == null
        ? [
            messages.goalTodaySessionEnd,
            if (dueTasks != null && dueTasks > 0)
              messages.goalTodaySessionEndTasks(dueTasks),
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
        dueTasks != null &&
        !(setup?.isLoading ?? false) &&
        !MediaQuery.accessibleNavigationOf(context)) {
      // Two goals can share their words: each question is said.
      sayWhenNew(line, voice, about: _index);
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
                                      enabled: !_saving,
                                      onWrite: (write, {required completes}) =>
                                          _rowWrite(
                                            write,
                                            completes: completes,
                                            step: true,
                                          ),
                                    )
                                  else
                                    Text(stepLine, style: quiet),
                                GoalTodayAction(
                                  agentId: ask.agentId,
                                  home: live,
                                  today: today,
                                  primary: true,
                                  enabled: !_saving,
                                  onWrite: _rowWrite,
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
                                    : () =>
                                          _answer(index, GoalTodayAnswer.later),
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
                                onPressed: _saving
                                    ? null
                                    : () => _answer(index),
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
