import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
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
  late NotifierProvider<_Rows, Map<String, GoalHomeRow>> rowsProvider;

  setUpAll(registerAllFallbackValues);

  setUp(() {
    voice = SilentGoalSetupVoice();
    settings = MockSettingsDb();
    habits = MockGoalHabitCompletionService();
    journal = MockJournalRepository();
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
    habitsNowProvider.overrideWithValue(() => now),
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
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        GoalTodaySessionPage(door: door, asks: asks, dueTasks: dueTasks),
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
    await pumpPage(tester);

    expect(caption(tester), 'Today. Goal 1 of 2');
    expect(line(tester), firstLine);
    expect(voice.spoken, ['$goalTodaySessionSpeechSourceId:en:$firstLine']);
    expect(
      tester
          .getSemantics(find.byKey(const ValueKey('goal-today-session-line')))
          .getSemanticsData()
          .flagsCollection
          .isLiveRegion,
      isTrue,
    );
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

    handle.dispose();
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

  testWidgets("Skip today records a skip for the goal's one open habit and "
      'moves on', (tester) async {
    when(
      () => habits.record(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
        outcome: any(named: 'outcome'),
      ),
    ).thenAnswer((_) async => true);
    await withClock(Clock.fixed(now), () async {
      await pumpPage(tester);
      await tap(tester, 'goal-today-session-skip-today');
      await tester.pump();
    });

    verify(
      () => habits.record(
        agentId: dive.agentId,
        habitId: 'Diving lesson',
        day: today,
        outcome: HabitCompletionType.skip,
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
    when(
      () => habits.record(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
        outcome: any(named: 'outcome'),
      ),
    ).thenAnswer((_) async => false);
    await pumpPage(tester);

    await tap(tester, 'goal-today-session-skip-today');
    await tester.pump();

    expect(caption(tester), 'Today. Goal 1 of 2');
    expect(find.text("That didn't save — please try again."), findsOneWidget);
    // The answers are offered again.
    await tap(tester, 'goal-today-session-later');
    expect(caption(tester), 'Today. Goal 2 of 2');
  });

  testWidgets('marking the row done on its own button is the answer: once '
      'the row no longer needs the user she moves on', (tester) async {
    when(
      () => habits.markDoneIfOpen(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
      ),
    ).thenAnswer((_) async => GoalHabitWriteResult.saved);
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

  testWidgets('a due next step is ticked in the session, and the session '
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
    await pumpPage(tester, door: GoalTodayDoor.day, dueTasks: 2);
    await tap(tester, 'goal-today-session-skip-question');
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
    }) async {
      when(
        () => settings.itemByKey(goalTodaySessionDaySettingsKey),
      ).thenAnswer((_) => (stored ?? () async => null)());
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          GoalTodaySessionButton(
            door: GoalTodayDoor.goals,
            entries: entries ?? asks,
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

    testWidgets('takes no room when it is not offered', (tester) async {
      await pumpButton(tester, stored: () async => '2027-01-07');
      expect(tester.getSize(find.byType(GoalTodaySessionButton)), Size.zero);
    });
  });
}
