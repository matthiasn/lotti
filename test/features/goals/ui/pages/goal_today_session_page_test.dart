import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/logic/goal_today_session.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/state/goal_today_session_providers.dart';
import 'package:lotti/features/goals/ui/pages/goal_today_session_page.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/habits/state/habits_state.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../companion/companion_overrides.dart';
import '../../../habits/test_utils.dart';
import '../../../tts/test_utils.dart';
import '../../helpers/goal_home_fixtures.dart';
import '../../helpers/goal_setup_fixtures.dart';
import '../../helpers/goal_task_fixtures.dart';

/// The rows the session reads live, swapped by a test the way a write
/// swaps them in the app.
class _Rows extends Notifier<Map<String, GoalHomeRow>> {
  new(this._initial);

  final Map<String, GoalHomeRow> _initial;

  @override
  Map<String, GoalHomeRow> build() => _initial;

  void put(String agentId, GoalHomeRow row) => state = {...state, agentId: row};
}

void main() {
  final now = DateTime(2027, 1, 7, 9);
  final today = GoalWindow.dayUtc(now);
  final dive = goalTestIdentity('goal-dive', 'Teach the chicks to dive');
  final nest = goalTestIdentity('goal-nest', 'A nest that lasts');
  final step = goalTestTask('task-1', title: 'Carry twenty pebbles', due: now);
  final diveRow = goalTestOpenRow('Diving lesson', today: today);
  final nestRow = GoalHomeRow(
    group: GoalHomeGroup.today,
    nextStep: step,
    nextStepDue: true,
  );
  final asks = [
    goalTestHomeEntry(dive, diveRow),
    goalTestHomeEntry(nest, nestRow),
  ];
  const firstLine =
      'Teach the chicks to dive. Today: Diving lesson. '
      'Is it done, or will you do it later today?';
  const secondLine =
      'A nest that lasts. Today, next step: Carry twenty pebbles. '
      'Is it done, or will you do it later today?';

  late SilentGoalSetupVoice voice;
  late MockSettingsDb settings;
  late MockGoalHabitCompletionService habits;
  late MockJournalRepository journal;
  late _Rows rows;
  late DateTime at;
  late int? waiting;
  late NotifierProvider<_Rows, Map<String, GoalHomeRow>> rowsProvider;

  setUpAll(registerAllFallbackValues);

  setUp(() {
    voice = SilentGoalSetupVoice();
    settings = MockSettingsDb();
    habits = MockGoalHabitCompletionService();
    journal = MockJournalRepository();
    at = now;
    waiting = 0;
    when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
    when(
      () => settings.saveSettingsItem(any(), any()),
    ).thenAnswer((_) async => 1);
    rowsProvider = NotifierProvider(
      () => rows = _Rows({dive.agentId: diveRow, nest.agentId: nestRow}),
    );
  });

  List<Override> overrides({bool speech = true, bool figure = false}) => [
    for (final goal in [dive, nest]) ...[
      goalHomeRowProvider(goal.agentId).overrideWith(
        (ref) => (
          row: ref.watch(rowsProvider)[goal.agentId] ?? GoalHomeRow.none,
          behind: false,
          resolved: true,
        ),
      ),
      goalAgentResolvedSetupProvider(
        goal.agentId,
      ).overrideWith((ref) async => null),
    ],
    habitsNowProvider.overrideWithValue(() => at),
    habitsControllerProvider.overrideWith(
      () => FakeHabitsController(HabitsState.initial()),
    ),
    settingsDbProvider.overrideWithValue(settings),
    goalHabitCompletionServiceProvider.overrideWithValue(habits),
    journalRepositoryProvider.overrideWithValue(journal),
    configFlagProvider.overrideWith(
      (ref, flagName) => Stream.value(
        (speech && flagName == enableAiSummaryTtsFlag) ||
            (figure && flagName == enableCompanionFlag),
      ),
    ),
    ttsEngineProvider.overrideWithValue(FakeTtsEngine()),
    ttsPlaybackControllerProvider.overrideWith(() => voice),
    spokenTrackLoaderProvider.overrideWithValue(
      (clip, text) async => throw StateError('no voice in tests'),
    ),
    ...companionLookOverrides(),
  ];

  Future<void> pumpPage(
    WidgetTester tester, {
    GoalTodayDoor door = GoalTodayDoor.goals,
    int dueTasks = 0,
    bool speech = true,
    bool figure = false,
    bool screenReader = false,
  }) async {
    waiting = dueTasks;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        GoalTodaySessionPage(
          door: door,
          asks: asks,
          // Read when the last screen shows, not when the session opens,
          // and again whenever a test swaps a row.
          dueTasks: Provider<int?>((ref) {
            ref.watch(rowsProvider);
            return waiting;
          }),
        ),
        mediaQueryData: MediaQueryData(
          size: const Size(800, 1400),
          accessibleNavigation: screenReader,
        ),
        overrides: overrides(speech: speech, figure: figure),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();
  }

  String line(WidgetTester tester) => tester
      .widget<Text>(find.byKey(const ValueKey('goal-today-session-line')))
      .data!;

  String caption(WidgetTester tester) => tester
      .widget<Text>(find.byKey(const ValueKey('goal-today-session-caption')))
      .data!;

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('asks about the first goal that needs the user, says it once '
      'and shows its row with the answers', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await pumpPage(tester);
      expect(
        tester
            .getSemantics(find.byKey(const ValueKey('goal-today-session-line')))
            .getSemanticsData()
            .flagsCollection
            .isLiveRegion,
        isTrue,
      );
    } finally {
      handle.dispose();
    }

    expect(caption(tester), 'Today. Goal 1 of 2');
    expect(line(tester), firstLine);
    expect(voice.spoken, ['$goalTodaySessionSpeechSourceId:en:$firstLine']);
    expect(find.text('1 of 3 this week'), findsOneWidget);
    expect(find.byKey(const ValueKey('goal-today-done')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('goal-today-session-skip-today')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('goal-today-session-saved')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('goal-today-session-back')), findsNothing);
  });

  testWidgets('Later today writes nothing, is shown as saved, and she asks '
      'about the next goal', (tester) async {
    await pumpPage(tester);
    final stops = voice.stops;

    await tap(tester, 'goal-today-session-later');

    expect(caption(tester), 'Today. Goal 2 of 2');
    expect(line(tester), secondLine);
    expect(voice.stops, greaterThan(stops));
    expect(voice.spoken.last, '$goalTodaySessionSpeechSourceId:en:$secondLine');
    expect(
      find.text('Noted: Teach the chicks to dive · Later today'),
      findsOneWidget,
    );
    verifyNever(
      () => habits.record(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
        outcome: any(named: 'outcome'),
      ),
    );
    // A task is done later or not at all: no skip for a due next step.
    expect(
      find.byKey(const ValueKey('goal-today-session-skip-today')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('goal-step-done')), findsOneWidget);
  });

  void skipAnswers(GoalHabitWriteResult result) => when(
    () => habits.skipIfOpen(
      agentId: any(named: 'agentId'),
      habitId: any(named: 'habitId'),
      day: any(named: 'day'),
    ),
  ).thenAnswer((_) async => result);

  void doneAnswers(Future<GoalHabitWriteResult> result) => when(
    () => habits.markDoneIfOpen(
      agentId: any(named: 'agentId'),
      habitId: any(named: 'habitId'),
      day: any(named: 'day'),
    ),
  ).thenAnswer((_) => result);

  bool pressable(WidgetTester tester, String key) =>
      tester.widget<DesignSystemButton>(find.byKey(ValueKey(key))).onPressed !=
      null;

  testWidgets("Skip today skips the open day of the goal's one habit and "
      'moves on', (tester) async {
    skipAnswers(GoalHabitWriteResult.saved);
    await withClock(Clock.fixed(now), () async {
      await pumpPage(tester);
      await tap(tester, 'goal-today-session-skip-today');
      await tester.pump();
    });

    verify(
      () => habits.skipIfOpen(
        agentId: dive.agentId,
        habitId: 'Diving lesson',
        day: today,
      ),
    ).called(1);
    expect(caption(tester), 'Today. Goal 2 of 2');
    expect(
      find.text('Noted: Teach the chicks to dive · Skipped today'),
      findsOneWidget,
    );
  });

  testWidgets('a skip that did not save stays on the question and says so', (
    tester,
  ) async {
    skipAnswers(GoalHabitWriteResult.failed);
    await pumpPage(tester);

    await tap(tester, 'goal-today-session-skip-today');
    await tester.pump();

    expect(caption(tester), 'Today. Goal 1 of 2');
    expect(find.text("That didn't save — please try again."), findsOneWidget);
    // The answers are offered again.
    await tap(tester, 'goal-today-session-later');
    expect(caption(tester), 'Today. Goal 2 of 2');
  });

  testWidgets('a skip on a day that already has an outcome is not saved as '
      'skipped: the outcome stands', (tester) async {
    skipAnswers(GoalHabitWriteResult.alreadyRecorded);
    await pumpPage(tester);

    await tap(tester, 'goal-today-session-skip-today');
    await tester.pump();

    expect(caption(tester), 'Today. Goal 1 of 2');
    expect(
      find.byKey(const ValueKey('goal-today-session-saved')),
      findsNothing,
    );
    expect(find.text("That didn't save — please try again."), findsNothing);
    expect(pressable(tester, 'goal-today-session-later'), isTrue);
  });

  testWidgets('one answer at a time: while Skip today is being written the '
      "row's Mark done and the other answers wait", (tester) async {
    final write = Completer<GoalHabitWriteResult>();
    when(
      () => habits.skipIfOpen(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
      ),
    ).thenAnswer((_) => write.future);
    await pumpPage(tester);
    expect(pressable(tester, 'goal-today-done'), isTrue);

    await tap(tester, 'goal-today-session-skip-today');

    for (final key in [
      'goal-today-done',
      'goal-today-session-later',
      'goal-today-session-skip-today',
      'goal-today-session-skip-question',
    ]) {
      expect(pressable(tester, key), isFalse, reason: key);
    }

    write.complete(GoalHabitWriteResult.failed);
    await tester.pump();
    await tester.pump();
    expect(pressable(tester, 'goal-today-done'), isTrue);
    expect(pressable(tester, 'goal-today-session-later'), isTrue);
  });

  testWidgets('while Mark done is being written, and until the row is read '
      'again, the other answers wait', (tester) async {
    final write = Completer<GoalHabitWriteResult>();
    doneAnswers(write.future);
    await withClock(Clock.fixed(now), () async {
      await pumpPage(tester);
      await tap(tester, 'goal-today-done');
    });

    const others = [
      'goal-today-session-later',
      'goal-today-session-skip-today',
      'goal-today-session-skip-question',
    ];
    for (final key in others) {
      expect(pressable(tester, key), isFalse, reason: key);
    }

    // Written: the answers still wait for the row.
    write.complete(GoalHabitWriteResult.saved);
    await tester.pump();
    await tester.pump();
    expect(caption(tester), 'Today. Goal 1 of 2');
    for (final key in others) {
      expect(pressable(tester, key), isFalse, reason: key);
    }

    // Read again, but from before the write, while its progress is being
    // fetched: a new row that shows the same is not the answer.
    rows.put(dive.agentId, goalTestOpenRow('Diving lesson', today: today));
    await tester.pump();
    await tester.pump();
    expect(caption(tester), 'Today. Goal 1 of 2');
    for (final key in others) {
      expect(pressable(tester, key), isFalse, reason: key);
    }

    // Nor is a change to the goal's task: the habit was written.
    rows.put(
      dive.agentId,
      goalTestOpenRow('Diving lesson', today: today, nextStep: step),
    );
    await tester.pump();
    await tester.pump();
    for (final key in others) {
      expect(pressable(tester, key), isFalse, reason: key);
    }
  });

  testWidgets('a second tap in the frame of Skip today is not taken as '
      'Later: the skip is the answer', (tester) async {
    final write = Completer<GoalHabitWriteResult>();
    when(
      () => habits.skipIfOpen(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
      ),
    ).thenAnswer((_) => write.future);
    await pumpPage(tester);

    // No frame between the taps: Later is still drawn as pressable.
    await tester.tap(
      find.byKey(const ValueKey('goal-today-session-skip-today')),
    );
    await tester.tap(find.byKey(const ValueKey('goal-today-session-later')));
    await tester.tap(
      find.byKey(const ValueKey('goal-today-session-skip-question')),
    );
    await tester.tap(
      find.byKey(const ValueKey('goal-today-session-skip-today')),
    );
    await tester.pump();
    expect(caption(tester), 'Today. Goal 1 of 2');

    write.complete(GoalHabitWriteResult.saved);
    await tester.pump();
    await tester.pump();
    expect(caption(tester), 'Today. Goal 2 of 2');
    expect(
      find.text('Noted: Teach the chicks to dive · Skipped today'),
      findsOneWidget,
    );
    verify(
      () => habits.skipIfOpen(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
      ),
    ).called(1);
  });

  testWidgets('a Mark done that found the day already settled elsewhere is '
      'not saved as Done', (tester) async {
    doneAnswers(Future.syncValue(GoalHabitWriteResult.alreadyRecorded));
    await withClock(Clock.fixed(now), () async {
      await pumpPage(tester);
      await tap(tester, 'goal-today-done');
      await tester.pump();
    });
    // Nothing was written here, so no reading is waited for.
    expect(pressable(tester, 'goal-today-session-later'), isTrue);

    // The row shows what was recorded elsewhere, a skip.
    rows.put(dive.agentId, GoalHomeRow.none);
    await tester.pump();
    await tester.pump();

    expect(caption(tester), 'Today. Goal 2 of 2');
    expect(
      find.byKey(const ValueKey('goal-today-session-saved')),
      findsNothing,
    );
  });

  testWidgets('two writes of one row: the answers wait until the last of '
      'them has ended', (tester) async {
    final habitWrite = Completer<GoalHabitWriteResult>();
    final stepWrite = Completer<Task?>();
    doneAnswers(habitWrite.future);
    when(
      () => journal.updateTask(any(), any()),
    ).thenAnswer((_) => stepWrite.future);
    await withClock(Clock.fixed(now), () async {
      await pumpPage(tester);
      // The goal now also has a due next step.
      rows.put(
        dive.agentId,
        goalTestOpenRow(
          'Diving lesson',
          today: today,
          nextStep: step,
          nextStepDue: true,
        ),
      );
      await tester.pump();
      await tester.pump();
      // Both in one frame, as the Log today sheet can start two.
      await tester.tap(find.byKey(const ValueKey('goal-today-done')));
      await tester.tap(find.byKey(const ValueKey('goal-step-done')));
      await tester.pump();
    });

    habitWrite.complete(GoalHabitWriteResult.failed);
    await tester.pump();
    await tester.pump();
    // The step is still being written.
    expect(pressable(tester, 'goal-today-session-later'), isFalse);

    stepWrite.complete(null);
    await tester.pump();
    await tester.pump();
    expect(pressable(tester, 'goal-today-session-later'), isTrue);
  });

  testWidgets('a goal settled before its turn is passed over when its turn '
      'comes, with nothing saved', (tester) async {
    await pumpPage(tester);
    // Nest's step is done elsewhere while Dive is asked about.
    rows.put(nest.agentId, GoalHomeRow.none);
    await tester.pump();
    expect(caption(tester), 'Today. Goal 1 of 2');

    await tap(tester, 'goal-today-session-later');

    expect(caption(tester), 'Today. Finished');
    final summary = find.byKey(const ValueKey('goal-today-session-summary'));
    expect(
      find.descendant(of: summary, matching: find.text('A nest that lasts')),
      findsNothing,
    );
    verify(
      () => settings.saveSettingsItem(
        goalTodaySessionDaySettingsKey,
        '2027-01-07',
      ),
    ).called(1);
  });

  testWidgets('a Mark done that did not save gives the answers back', (
    tester,
  ) async {
    doneAnswers(Future.syncValue(GoalHabitWriteResult.failed));
    await withClock(Clock.fixed(now), () async {
      await pumpPage(tester);
      await tap(tester, 'goal-today-done');
      await tester.pump();
    });

    expect(caption(tester), 'Today. Goal 1 of 2');
    expect(pressable(tester, 'goal-today-session-later'), isTrue);
    expect(pressable(tester, 'goal-today-session-skip-today'), isTrue);
  });

  testWidgets('a goal that stops asking without a write here is passed over '
      'with nothing saved: its step moved, or it was skipped on another '
      'device', (tester) async {
    await pumpPage(tester);

    rows.put(dive.agentId, GoalHomeRow.none);
    await tester.pump();
    await tester.pump();

    expect(caption(tester), 'Today. Goal 2 of 2');
    expect(
      find.byKey(const ValueKey('goal-today-session-saved')),
      findsNothing,
    );
    expect(find.textContaining('Done'), findsNothing);
  });

  for (final answer in [
    'goal-today-session-skip-today',
    'goal-today-session-later',
    // The row's own button: the session acts before the row turns the tap
    // down.
    'goal-today-done',
  ]) {
    testWidgets('past midnight the session closes instead of writing on the '
        'new day ($answer)', (tester) async {
      skipAnswers(GoalHabitWriteResult.saved);
      doneAnswers(Future.syncValue(GoalHabitWriteResult.saved));
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => openGoalTodaySession(
                context,
                door: GoalTodayDoor.goals,
                entries: asks,
              ),
              child: const Text('open'),
            ),
          ),
          mediaQueryData: const MediaQueryData(size: Size(800, 1400)),
          overrides: overrides(),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(caption(tester), 'Today. Goal 1 of 2');

      at = now.add(const Duration(days: 1));
      await withClock(Clock.fixed(at), () async {
        await tester.tap(find.byKey(ValueKey(answer)));
        await tester.pumpAndSettle();
      });

      expect(find.byType(GoalTodaySessionPage), findsNothing);
      verifyNever(
        () => habits.skipIfOpen(
          agentId: any(named: 'agentId'),
          habitId: any(named: 'habitId'),
          day: any(named: 'day'),
        ),
      );
      verifyNever(
        () => habits.markDoneIfOpen(
          agentId: any(named: 'agentId'),
          habitId: any(named: 'habitId'),
          day: any(named: 'day'),
        ),
      );
      verifyNever(() => settings.saveSettingsItem(any(), any()));
    });
  }

  testWidgets('a second tap in the frame of an answer is not taken as the '
      'answer to the next goal, which was not shown yet', (tester) async {
    skipAnswers(GoalHabitWriteResult.saved);
    await pumpPage(tester);

    // No frame between the taps: all three still stand as drawn for Dive.
    await tester.tap(find.byKey(const ValueKey('goal-today-session-later')));
    await tester.tap(find.byKey(const ValueKey('goal-today-session-later')));
    await tester.tap(
      find.byKey(const ValueKey('goal-today-session-skip-question')),
    );
    await tester.tap(
      find.byKey(const ValueKey('goal-today-session-skip-today')),
    );
    await tester.pump();
    await tester.pump();

    expect(caption(tester), 'Today. Goal 2 of 2');
    verifyNever(
      () => habits.skipIfOpen(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
      ),
    );
  });

  testWidgets('a completion written here is kept when the rest of the goal '
      'is passed on with Skip this question', (tester) async {
    when(() => journal.updateTask(any(), any())).thenAnswer((_) async => step);
    await pumpPage(tester);
    // Dive also has a due next step.
    rows.put(
      dive.agentId,
      goalTestOpenRow(
        'Diving lesson',
        today: today,
        nextStep: step,
        nextStepDue: true,
      ),
    );
    await tester.pump();
    await tester.pump();

    await tap(tester, 'goal-step-done');
    // The step is done; the habit is still open.
    rows.put(dive.agentId, diveRow);
    await tester.pump();
    await tester.pump();
    expect(caption(tester), 'Today. Goal 1 of 2');

    await tap(tester, 'goal-today-session-skip-question');

    expect(caption(tester), 'Today. Goal 2 of 2');
    expect(find.text('Noted: Teach the chicks to dive · Done'), findsOneWidget);
  });

  testWidgets('an Undo takes back a habit that was marked done here: passed '
      'on with Skip this question, nothing is noted as done', (tester) async {
    doneAnswers(Future.syncValue(GoalHabitWriteResult.saved));
    when(
      () => habits.record(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
        outcome: HabitCompletionType.open,
      ),
    ).thenAnswer((_) async => true);
    final doneWithStep = GoalHomeRow(
      group: GoalHomeGroup.today,
      count: diveRow.count,
      doneToday: diveRow.openHabits.single,
      nextStep: step,
      nextStepDue: true,
    );
    await withClock(Clock.fixed(now), () async {
      await pumpPage(tester);
      await tap(tester, 'goal-today-done');
      // Done, and a due next step keeps the question open.
      rows.put(dive.agentId, doneWithStep);
      await tester.pump();
      await tester.pump();
      expect(caption(tester), 'Today. Goal 1 of 2');

      await tap(tester, 'goal-today-undo');
      rows.put(dive.agentId, diveRow);
      await tester.pump();
      await tester.pump();
    });

    await tap(tester, 'goal-today-session-skip-question');

    expect(caption(tester), 'Today. Goal 2 of 2');
    expect(
      find.byKey(const ValueKey('goal-today-session-saved')),
      findsNothing,
    );
  });

  testWidgets('an Undo of a habit that was done before the session leaves a '
      'step marked done here as the answer', (tester) async {
    when(() => journal.updateTask(any(), any())).thenAnswer((_) async => step);
    when(
      () => habits.record(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
        outcome: HabitCompletionType.open,
      ),
    ).thenAnswer((_) async => true);
    GoalHomeRow doneWith(Task next) => GoalHomeRow(
      group: GoalHomeGroup.today,
      count: diveRow.count,
      doneToday: diveRow.openHabits.single,
      nextStep: next,
      nextStepDue: true,
    );
    await pumpPage(tester);
    // The habit was done before the session; a due step keeps it asked.
    rows.put(dive.agentId, doneWith(step));
    await tester.pump();
    await tester.pump();

    await tap(tester, 'goal-step-done');
    // That step is done, and the goal's next one is due as well.
    rows.put(
      dive.agentId,
      doneWith(goalTestTask('task-2', title: 'Line the nest', due: now)),
    );
    await tester.pump();
    await tester.pump();
    expect(caption(tester), 'Today. Goal 1 of 2');

    await withClock(Clock.fixed(now), () async {
      await tap(tester, 'goal-today-undo');
    });
    rows.put(dive.agentId, diveRow);
    await tester.pump();
    await tester.pump();
    await tap(tester, 'goal-today-session-skip-question');

    expect(caption(tester), 'Today. Goal 2 of 2');
    expect(find.text('Noted: Teach the chicks to dive · Done'), findsOneWidget);
  });

  testWidgets("a count her last line has shown stays while the day's tasks "
      'are read again, and is not said a second time', (tester) async {
    await pumpPage(tester, door: GoalTodayDoor.day, dueTasks: 2);
    await tap(tester, 'goal-today-session-skip-question');
    await tap(tester, 'goal-today-session-skip-question');
    const shown = 'That is today. 2 tasks wait on your day.';
    expect(line(tester), shown);
    expect(voice.spoken, hasLength(3));

    // A task changed: the list of due tasks is being read again.
    waiting = null;
    rows.put(nest.agentId, GoalHomeRow.none);
    await tester.pump();
    await tester.pump();
    expect(line(tester), shown);
    expect(voice.spoken, hasLength(3));

    waiting = 1;
    rows.put(nest.agentId, diveRow);
    await tester.pump();
    await tester.pump();
    expect(line(tester), 'That is today. One task waits on your day.');
    expect(voice.spoken, hasLength(4));
  });

  testWidgets('from the day page she waits with her last line while the '
      "day's tasks are read again", (tester) async {
    await pumpPage(tester, door: GoalTodayDoor.day, dueTasks: 1);
    await tap(tester, 'goal-today-session-skip-question');
    // A task was just marked done: the list of due tasks is being read.
    waiting = null;
    await tap(tester, 'goal-today-session-skip-question');

    expect(caption(tester), 'Today. Finished');
    expect(line(tester), 'That is today.');
    expect(voice.spoken, hasLength(2));

    waiting = 0;
    rows.put(nest.agentId, GoalHomeRow.none);
    await tester.pump();
    await tester.pump();
    expect(voice.spoken, hasLength(3));
    expect(
      voice.spoken.last,
      '$goalTodaySessionSpeechSourceId:en:That is today.',
    );
  });

  testWidgets('two goals with the same words are each asked aloud', (
    tester,
  ) async {
    final twin = goalTestIdentity('goal-twin', 'Teach the chicks to dive');
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        GoalTodaySessionPage(
          door: GoalTodayDoor.goals,
          asks: [
            goalTestHomeEntry(dive, diveRow),
            goalTestHomeEntry(twin, diveRow),
          ],
        ),
        mediaQueryData: const MediaQueryData(size: Size(800, 1400)),
        overrides: [
          ...overrides(),
          goalHomeRowProvider(twin.agentId).overrideWithValue((
            row: diveRow,
            behind: false,
            resolved: true,
          )),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    await tap(tester, 'goal-today-session-later');

    expect(caption(tester), 'Today. Goal 2 of 2');
    expect(voice.spoken, [
      '$goalTodaySessionSpeechSourceId:en:$firstLine',
      '$goalTodaySessionSpeechSourceId:en:$firstLine',
    ]);
  });

  testWidgets('marking the row done on its own button is the answer: once '
      'the row no longer needs the user she moves on', (tester) async {
    doneAnswers(Future.syncValue(GoalHabitWriteResult.saved));
    await withClock(Clock.fixed(now), () async {
      await pumpPage(tester);
      await tap(tester, 'goal-today-done');
    });
    // Written, but the row has not been read again: still this question.
    expect(caption(tester), 'Today. Goal 1 of 2');

    rows.put(
      dive.agentId,
      GoalHomeRow(
        group: GoalHomeGroup.today,
        count: diveRow.count,
        doneToday: diveRow.openHabits.single,
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(caption(tester), 'Today. Goal 2 of 2');
    expect(find.text('Noted: Teach the chicks to dive · Done'), findsOneWidget);
  });

  testWidgets('a due next step is marked done in the session, and the session '
      'ends when it was the last goal', (tester) async {
    when(() => journal.updateTask(any(), any())).thenAnswer((_) async => step);
    await pumpPage(tester);
    await tap(tester, 'goal-today-session-skip-question');
    // Skipping a question saves nothing.
    expect(
      find.byKey(const ValueKey('goal-today-session-saved')),
      findsNothing,
    );

    await tap(tester, 'goal-step-done');
    verify(() => journal.updateTask('task-1', any())).called(1);
    rows.put(nest.agentId, GoalHomeRow.none);
    await tester.pump();
    await tester.pump();

    expect(caption(tester), 'Today. Finished');
    expect(line(tester), 'That is today.');
    final summary = find.byKey(const ValueKey('goal-today-session-summary'));
    expect(
      find.descendant(of: summary, matching: find.text('A nest that lasts')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: summary, matching: find.text('Done')),
      findsOneWidget,
    );
    // The skipped question is not listed as saved.
    expect(
      find.descendant(
        of: summary,
        matching: find.text('Teach the chicks to dive'),
      ),
      findsNothing,
    );
  });

  testWidgets('the last screen remembers the day, so the button goes on '
      'both doors, and goes back to Goals', (tester) async {
    await pumpPage(tester);
    await tap(tester, 'goal-today-session-later');
    verifyNever(() => settings.saveSettingsItem(any(), any()));
    await tap(tester, 'goal-today-session-later');

    verify(
      () => settings.saveSettingsItem(
        goalTodaySessionDaySettingsKey,
        '2027-01-07',
      ),
    ).called(1);
    expect(line(tester), 'That is today.');
    expect(find.text('Back to your goals'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Later today'), findsNWidgets(2));
    expect(
      find.byKey(const ValueKey('goal-today-session-later')),
      findsNothing,
    );
  });

  testWidgets('from the day page her last line names the tasks that wait '
      'and the button goes back to the day', (tester) async {
    await pumpPage(tester, door: GoalTodayDoor.day, dueTasks: 3);
    await tap(tester, 'goal-today-session-skip-question');
    // One of them was done while the session was open.
    waiting = 2;
    await tap(tester, 'goal-today-session-skip-question');

    expect(line(tester), 'That is today. 2 tasks wait on your day.');
    expect(find.text('Back to your day'), findsOneWidget);
    // Nothing was said: no empty Saved card.
    expect(
      find.byKey(const ValueKey('goal-today-session-summary')),
      findsNothing,
    );
  });

  testWidgets('one waiting task is said in words, and none is not said', (
    tester,
  ) async {
    final en = AppLocalizationsEn();
    expect(en.goalTodaySessionEndTasks(1), 'One task waits on your day.');
    await pumpPage(tester, door: GoalTodayDoor.day);
    await tap(tester, 'goal-today-session-skip-question');
    await tap(tester, 'goal-today-session-skip-question');
    expect(line(tester), 'That is today.');
  });

  testWidgets('from Goals the tasks of the day are not named', (tester) async {
    await pumpPage(tester, dueTasks: 2);
    await tap(tester, 'goal-today-session-skip-question');
    await tap(tester, 'goal-today-session-skip-question');
    expect(line(tester), 'That is today.');
  });

  testWidgets('with a screen reader she stays silent; the line is announced '
      'instead', (tester) async {
    await pumpPage(tester, screenReader: true);
    expect(line(tester), firstLine);
    expect(voice.spoken, isEmpty);
  });

  testWidgets('without read-aloud there is no Sound switch and nothing is '
      'said', (tester) async {
    await pumpPage(tester, speech: false);
    expect(
      find.byKey(const ValueKey('goal-today-session-sound')),
      findsNothing,
    );
    expect(voice.spoken, isEmpty);
  });

  testWidgets('Sound off silences her and the next question is not said', (
    tester,
  ) async {
    await pumpPage(tester);
    await tap(tester, 'goal-today-session-sound');
    verify(
      () => settings.saveSettingsItem('goal_setup_sound', 'false'),
    ).called(1);

    await tap(tester, 'goal-today-session-later');
    expect(voice.spoken, hasLength(1));
  });

  testWidgets('the companion stands in the session when she is switched '
      'on', (tester) async {
    await pumpPage(tester, figure: true);
    expect(find.byType(CompanionSpeaker), findsOneWidget);
  });

  testWidgets('without the companion the session is her words alone', (
    tester,
  ) async {
    await pumpPage(tester);
    expect(find.byType(CompanionSpeaker), findsNothing);
    expect(line(tester), firstLine);
  });

  group('GoalTodaySessionButton', () {
    Future<void> pumpButton(
      WidgetTester tester, {
      List<GoalHomeEntry>? entries,
      Future<String?> Function()? stored,
      bool? primary,
    }) async {
      when(
        () => settings.itemByKey(goalTodaySessionDaySettingsKey),
      ).thenAnswer((_) => (stored ?? () async => null)());
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          primary == null
              ? GoalTodaySessionButton(
                  door: GoalTodayDoor.goals,
                  entries: entries ?? asks,
                )
              : GoalTodaySessionButton(
                  door: GoalTodayDoor.goals,
                  entries: entries ?? asks,
                  primary: primary,
                ),
          overrides: overrides(),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    final open = find.byKey(const ValueKey('goal-today-session-open'));

    testWidgets('opens the session over the page, and closing it comes '
        'back', (tester) async {
      await pumpButton(tester);
      expect(find.text('Go through today'), findsOneWidget);

      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(caption(tester), 'Today. Goal 1 of 2');

      final stops = voice.stops;
      await tester.tap(find.byKey(const ValueKey('goal-today-session-close')));
      // She falls silent at the tap, not when the page has slid away.
      expect(voice.stops, greaterThan(stops));
      await tester.pumpAndSettle();
      expect(find.byType(GoalTodaySessionPage), findsNothing);
      // Closed early: not gone through, so it is still offered.
      expect(open, findsOneWidget);
    });

    testWidgets('going through it takes the button away', (tester) async {
      await pumpButton(tester);
      await tester.tap(open);
      await tester.pumpAndSettle();
      await tap(tester, 'goal-today-session-later');
      await tap(tester, 'goal-today-session-later');
      await tester.tap(find.byKey(const ValueKey('goal-today-session-back')));
      await tester.pumpAndSettle();

      expect(find.byType(GoalTodaySessionPage), findsNothing);
      expect(open, findsNothing);
    });

    testWidgets('is not offered once gone through today', (tester) async {
      await pumpButton(tester, stored: () async => '2027-01-07');
      expect(open, findsNothing);
    });

    testWidgets('is offered again the day after', (tester) async {
      await pumpButton(tester, stored: () async => '2027-01-06');
      expect(open, findsOneWidget);
    });

    testWidgets('is not offered when no goal needs the user today', (
      tester,
    ) async {
      await pumpButton(
        tester,
        entries: [goalTestHomeEntry(dive, GoalHomeRow.none)],
      );
      expect(open, findsNothing);
    });

    testWidgets("is quiet beside a page's own filled button, and filled "
        'where it is the one thing to do', (tester) async {
      DesignSystemButtonVariant variant() =>
          tester.widget<DesignSystemButton>(open).variant;

      await pumpButton(tester);
      expect(variant(), DesignSystemButtonVariant.secondary);

      await pumpButton(tester, primary: true);
      expect(variant(), DesignSystemButtonVariant.primary);
    });

    testWidgets('takes no room when it is not offered', (tester) async {
      await pumpButton(tester, stored: () async => '2027-01-07');
      expect(tester.getSize(find.byType(GoalTodaySessionButton)), Size.zero);
    });
  });
}
