import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/ui/agent_automation_row.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/companion_stage_page.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/tldr_section_part.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/companion/animation/mouth_track.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_briefing_writer.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_briefing_facts.dart';
import 'package:lotti/features/daily_os_next/logic/day_goals.dart';
import 'package:lotti/features/daily_os_next/state/actual_time_blocks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_briefing_controller.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_focus_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goal_steps_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goals_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_card.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_companion.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/logic/goal_today_session.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/ui/pages/goal_today_session_page.dart';
import 'package:lotti/features/goals/ui/unified/unified_goal_row.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/tts/state/tts_audio_player.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/features/tts/state/tts_model_repository.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/ai_config_factories.dart';
import '../../../goals/helpers/goal_home_fixtures.dart';
import '../../../tts/test_utils.dart';

final _day = DateTime(2026, 6, 8);
const DayGoals _noGoals = (open: [], achieved: []);

final _draft = DraftPlan(
  dayDate: _day,
  blocks: const [],
  bands: const [],
  capacityMinutes: 480,
  scheduledMinutes: 0,
);

final _plannerSetup = ResolvedAgentSetup(
  status: AgentSetupResolutionStatus.resolved,
  profile: ResolvedProfile(
    thinkingModelId: 'deepseek-v4.1-flash-1017',
    thinkingProvider: testInferenceProvider(
      name: 'Melious',
      inferenceProviderType: InferenceProviderType.melious,
    ),
    thinkingModel: testAiModel(
      name: 'DeepSeek V4.1 Flash',
      providerModelId: 'deepseek-v4.1-flash-1017',
    ),
  ),
);

final DayBriefingReport _written = (
  headline: 'Two due tasks are still open.',
  time: 'The morning went to the fish feeder.',
  progress: const ['The launch review is done.'],
  remaining: const ['Confirm the sardine cargo pods.'],
  writtenAt: DateTime(2026, 6, 8, 12),
);

void main() {
  setUpAll(registerAllFallbackValues);

  late List<DayBriefingFacts> briefed;
  late Future<DayBriefingReport> Function() answer;
  late MockChecklistRepository checklists;
  late List<Task> dueTasks;

  setUp(() {
    briefed = [];
    dueTasks = const [];
    answer = () async => _written;
    checklists = MockChecklistRepository();
    when(
      () => checklists.getChecklistItemsForTask(task: any(named: 'task')),
    ).thenAnswer((_) async => const []);
  });

  Future<void> pump(
    WidgetTester tester, {
    List<Task> due = const [],
    // Null: recorded time is still loading.
    List<TimeBlock>? actual = const [],
    String? focusTaskId,
    ResolvedAgentSetup? setup,
    List<Override> extra = const [],
  }) async {
    dueTasks = due;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        SingleChildScrollView(
          child: DayBriefingCard(draft: _draft),
        ),
        overrides: [
          dayDueTasksProvider(
            _day,
          ).overrideWith(
            (ref) async => (notDone: dueTasks, done: const <Task>[]),
          ),
          dayFocusProvider(_day).overrideWith(
            (ref) async => focusTaskId == null
                ? null
                : (
                    item: EveningPlanItem(
                      id: 'i',
                      title: 'Focus',
                      taskId: focusTaskId,
                    ),
                    task: null,
                  ),
          ),
          dailyOsActualTimeBlocksProvider(_day).overrideWith(
            (ref) => actual == null
                ? Completer<List<TimeBlock>>().future
                : Future.syncValue(actual),
          ),
          dayGoalsProvider(_day).overrideWith((ref) async => _noGoals),
          agentResolvedSetupProvider(
            dailyOsPlannerAgentId,
          ).overrideWith((ref) async => setup ?? _plannerSetup),
          checklistRepositoryProvider.overrideWithValue(checklists),
          journalDbProvider.overrideWithValue(MockJournalDb()),
          dayBriefingWriterProvider.overrideWithValue((facts, languageCode) {
            briefed.add(facts);
            return answer();
          }),
          ...extra,
        ],
        mediaQueryData: const MediaQueryData(size: Size(1280, 900)),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('a day with nothing due, planned, recorded or aimed at says '
      'so, and sends nothing', (tester) async {
    await pump(tester);
    final messages = tester.element(find.byType(DayBriefingCard)).messages;

    expect(find.text(messages.dailyOsBriefingEmpty), findsOneWidget);
    await tester.tap(find.text(messages.taskAgentUpdateNow));
    await tester.pump();
    expect(briefed, isEmpty);
  });

  testWidgets('Update writes the briefing from the day as it stands, and the '
      'card shows it section by section', (tester) async {
    await pump(
      tester,
      due: [TestTaskFactory.create(id: 'pods', title: 'Confirm pods')],
    );
    final messages = tester.element(find.byType(DayBriefingCard)).messages;

    expect(find.text(messages.dailyOsBriefingIntro), findsOneWidget);
    // The route the facts go to is named before they are sent.
    expect(find.textContaining('DeepSeek V4.1 Flash'), findsOneWidget);
    expect(find.textContaining('Melious'), findsOneWidget);

    await tester.tap(find.text(messages.taskAgentUpdateNow));
    await tester.pump();
    await tester.pump();

    expect(briefed.single.tasks.single.title, 'Confirm pods');
    expect(find.text(_written.headline), findsOneWidget);
    expect(find.text(messages.dailyOsBriefingTimeLabel), findsOneWidget);
    expect(find.text(_written.time!), findsOneWidget);
    expect(find.text(messages.dailyOsBriefingProgressLabel), findsOneWidget);
    expect(find.text('The launch review is done.'), findsOneWidget);
    expect(find.text(messages.dailyOsBriefingRemainingLabel), findsOneWidget);
    expect(find.text('Confirm the sardine cargo pods.'), findsOneWidget);
    expect(find.text(messages.dailyOsBriefingIntro), findsNothing);
  });

  testWidgets('a briefing with nothing done and no time shows only what it '
      'has', (tester) async {
    answer = () async => (
      headline: 'Nothing recorded yet.',
      time: null,
      progress: const <String>[],
      remaining: const ['Confirm the sardine cargo pods.'],
      writtenAt: DateTime(2026, 6, 8, 8),
    );
    await pump(
      tester,
      due: [TestTaskFactory.create(id: 'pods', title: 'Confirm pods')],
    );
    final messages = tester.element(find.byType(DayBriefingCard)).messages;

    await tester.tap(find.text(messages.taskAgentUpdateNow));
    await tester.pump();
    await tester.pump();

    expect(find.text('Nothing recorded yet.'), findsOneWidget);
    expect(find.text(messages.dailyOsBriefingTimeLabel), findsNothing);
    expect(find.text(messages.dailyOsBriefingProgressLabel), findsNothing);
    expect(find.text(messages.dailyOsBriefingRemainingLabel), findsOneWidget);
  });

  testWidgets("a failure says the provider's words and keeps the briefing "
      'shown', (tester) async {
    await pump(
      tester,
      due: [TestTaskFactory.create(id: 'pods', title: 'Confirm pods')],
    );
    final messages = tester.element(find.byType(DayBriefingCard)).messages;
    await tester.tap(find.text(messages.taskAgentUpdateNow));
    await tester.pump();
    await tester.pump();

    answer = () async => throw Exception('quota exceeded');
    await tester.tap(find.text(messages.taskAgentUpdateNow));
    await tester.pump();
    await tester.pump();

    expect(find.text(_written.headline), findsOneWidget);
    expect(find.textContaining('quota exceeded'), findsOneWidget);
  });

  testWidgets('a day emptied after its briefing keeps it shown and sends '
      'nothing more', (tester) async {
    await pump(
      tester,
      due: [TestTaskFactory.create(id: 'pods', title: 'Confirm pods')],
    );
    final messages = tester.element(find.byType(DayBriefingCard)).messages;
    await tester.tap(find.text(messages.taskAgentUpdateNow));
    await tester.pump();
    await tester.pump();

    dueTasks = const [];
    ProviderScope.containerOf(
      tester.element(find.byType(DayBriefingCard)),
    ).invalidate(dayDueTasksProvider(_day));
    await tester.pump();
    await tester.pump();
    // Nothing to brief: Update is off, not merely ignored downstream.
    expect(
      tester
          .widget<AgentAutomationRow>(find.byType(AgentAutomationRow))
          .onRunNow,
      isNull,
    );
    await tester.tap(find.text(messages.taskAgentUpdateNow));
    await tester.pump();

    expect(briefed, hasLength(1));
    expect(find.text(_written.headline), findsOneWidget);
  });

  testWidgets('a day whose only content is its focus can be briefed', (
    tester,
  ) async {
    await pump(tester, focusTaskId: 'shed');
    final messages = tester.element(find.byType(DayBriefingCard)).messages;

    expect(find.text(messages.dailyOsBriefingIntro), findsOneWidget);
    expect(
      tester
          .widget<AgentAutomationRow>(find.byType(AgentAutomationRow))
          .onRunNow,
      isNotNull,
    );
  });

  testWidgets('a day whose only recorded time is still ahead has nothing '
      'to brief, until it begins', (tester) async {
    var now = DateTime(2026, 6, 8, 12, 5);
    await withClock(Clock(() => now), () async {
      final start = DateTime(2026, 6, 8, 15);
      await pump(
        tester,
        actual: [
          TimeBlock(
            id: 'later',
            title: 'Meeting',
            start: start,
            end: start.add(const Duration(hours: 1)),
            type: TimeBlockType.cal,
            state: TimeBlockState.committed,
            category: const DayAgentCategory(
              id: 'ops',
              name: 'Penguin Ops',
              colorHex: '5ED4B7',
            ),
          ),
        ],
      );
      final messages = tester.element(find.byType(DayBriefingCard)).messages;

      expect(find.text(messages.dailyOsBriefingEmpty), findsOneWidget);
      expect(
        tester
            .widget<AgentAutomationRow>(find.byType(AgentAutomationRow))
            .onRunNow,
        isNull,
      );

      // Once the meeting begins it counts, and Update turns on unprompted.
      now = DateTime(2026, 6, 8, 15, 1);
      await tester.pump(const Duration(hours: 3));
      expect(find.text(messages.dailyOsBriefingIntro), findsOneWidget);
      expect(
        tester
            .widget<AgentAutomationRow>(find.byType(AgentAutomationRow))
            .onRunNow,
        isNotNull,
      );
    });
  });

  testWidgets('while recorded time loads, Update sends nothing', (
    tester,
  ) async {
    await pump(
      tester,
      due: [TestTaskFactory.create(id: 'pods', title: 'Confirm pods')],
      actual: null,
    );
    final messages = tester.element(find.byType(DayBriefingCard)).messages;

    await tester.tap(find.text(messages.taskAgentUpdateNow));
    await tester.pump();

    expect(briefed, isEmpty);
  });

  testWidgets('an answer without a briefing says so in words of its own', (
    tester,
  ) async {
    answer = () async =>
        throw const DayBriefingException('no write_day_briefing call');
    await pump(
      tester,
      due: [TestTaskFactory.create(id: 'pods', title: 'Confirm pods')],
    );
    final messages = tester.element(find.byType(DayBriefingCard)).messages;

    await tester.tap(find.text(messages.taskAgentUpdateNow));
    await tester.pump();
    await tester.pump();

    expect(find.text(messages.dailyOsBriefingUnreadable), findsOneWidget);
    expect(find.textContaining('DayBriefingException'), findsNothing);
  });

  testWidgets('without a model for the planner, it says to set one up', (
    tester,
  ) async {
    answer = () async => throw const DayBriefingNoModelException();
    await pump(
      tester,
      due: [TestTaskFactory.create(id: 'pods', title: 'Confirm pods')],
    );
    final messages = tester.element(find.byType(DayBriefingCard)).messages;

    await tester.tap(find.text(messages.taskAgentUpdateNow));
    await tester.pump();
    await tester.pump();

    expect(find.text(messages.dailyOsBriefingNoModel), findsOneWidget);
  });

  testWidgets('the model row opens Daily OS settings', (tester) async {
    final beamed = <String>[];
    beamToNamedOverride = beamed.add;
    addTearDown(() => beamToNamedOverride = null);
    await pump(tester);

    await tester.tap(find.textContaining('DeepSeek V4.1 Flash'));
    await tester.pump();

    expect(beamed, ['/settings/daily-os']);
  });

  testWidgets('written, she speaks the briefing, dressed as the header '
      'is, and a tap stands her up on her stage', (tester) async {
    final player = FakeTtsAudioPlayer();
    addTearDown(player.dispose);
    await pump(
      tester,
      due: [TestTaskFactory.create(id: 'pods', title: 'Confirm pods')],
      extra: [
        configFlagProvider.overrideWith(
          (ref, flagName) => Stream.value(switch (flagName) {
            enableAiSummaryTtsFlag || enableCompanionFlag => true,
            _ => false,
          }),
        ),
        ttsEngineProvider.overrideWithValue(FakeTtsEngine()),
        ttsPlaybackControllerProvider.overrideWith(
          () => TtsPlaybackController(logger: MockDomainLogger()),
        ),
        ttsAudioPlayerProvider.overrideWithValue(player),
        ttsModelRepositoryProvider.overrideWithValue(FakeTtsModelRepository()),
        // Her mouth track never loads, so her ticker settles on rest.
        spokenTrackLoaderProvider.overrideWithValue(
          (clip, text) => Completer<MouthTrack>().future,
        ),
      ],
    );
    final messages = tester.element(find.byType(DayBriefingCard)).messages;
    await tester.tap(find.text(messages.taskAgentUpdateNow));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }

    final sourceId = DayBriefingCard.sourceIdFor(_day);
    final control = tester.widget<SummaryReadAloudButton>(
      find.byType(SummaryReadAloudButton),
    );
    expect(control.sourceId, sourceId);
    expect(control.text, spokenDayBriefing(_written));
    final speaker = tester.widget<CompanionSpeaker>(
      find.byType(CompanionSpeaker),
    );
    expect(speaker.sourceId, sourceId);
    expect(speaker.dressedFor, DayBriefingCompanion.sourceIdFor(_day));

    await tester.tap(find.byType(CompanionSpeaker));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    final stage = tester.widget<CompanionStagePage>(
      find.byType(CompanionStagePage),
    );
    expect(stage.sourceId, sourceId);
    expect(stage.spokenText, spokenDayBriefing(_written));
  });

  group('today the card leads with the goals', () {
    final now = DateTime(2026, 6, 8, 9);
    final today = GoalWindow.dayUtc(now);
    final swim = goalTestIdentity('goal-swim', 'Swim to the far floe');
    final rest = goalTestIdentity('goal-rest', 'Rest on Sundays');
    final rows = {swim.agentId: goalTestOpenRow('Morning swim', today: today)};
    late GoalHomeEntries home;

    setUp(
      () => home = (
        resolved: true,
        entries: [
          goalTestHomeEntry(swim, rows[swim.agentId]!),
          goalTestHomeEntry(rest, GoalHomeRow.none),
        ],
      ),
    );

    List<Override> goals({DateTime? at, Map<String, GoalHomeRow>? live}) => [
      habitsNowProvider.overrideWithValue(() => at ?? now),
      goalHomeEntriesProvider.overrideWith((ref) => home),
      ...goalHomeBlockOverrides([swim, rest], live ?? rows),
      domainLoggerProvider.overrideWithValue(MockDomainLogger()),
    ];

    final voice = [
      configFlagProvider.overrideWith(
        (ref, flagName) => Stream.value(flagName == enableAiSummaryTtsFlag),
      ),
      ttsEngineProvider.overrideWithValue(FakeTtsEngine()),
    ];

    testWidgets('her line and the goals that ask for something stand above '
        'the written briefing, without a model', (tester) async {
      await pump(
        tester,
        due: [TestTaskFactory.create(id: 'pods', title: 'Confirm pods')],
        extra: goals(),
      );
      final messages = tester.element(find.byType(DayBriefingCard)).messages;

      expect(find.text('One goal needs you today.'), findsOneWidget);
      // The goal's own row, with the button that records it.
      expect(
        tester
            .widgetList<UnifiedGoalRow>(find.byType(UnifiedGoalRow))
            .map((row) => row.identity.agentId),
        [swim.agentId],
      );
      expect(find.text('Today: Morning swim'), findsOneWidget);
      expect(briefed, isEmpty);

      await tester.tap(find.text(messages.taskAgentUpdateNow));
      await tester.pump();
      await tester.pump();

      double top(Finder finder) => tester.getTopLeft(finder).dy;
      final line = top(find.byKey(const ValueKey('day_briefing_goal_line')));
      final blocks = top(
        find.byKey(const ValueKey('day_briefing_goal_blocks')),
      );
      final written = top(find.byKey(const ValueKey('day_briefing_headline')));
      expect(line, lessThan(blocks));
      expect(blocks, lessThan(written));
    });

    testWidgets('offers the same Go through today as Goals, opened from the '
        "day, with the tasks that are not a goal's own row", (tester) async {
      final step = TestTaskFactory.create(id: 'step', title: 'Buy goggles');
      final withStep = goalTestOpenRow(
        'Morning swim',
        today: today,
        nextStep: step,
        nextStepDue: true,
      );
      home = (
        resolved: true,
        entries: [
          goalTestHomeEntry(swim, withStep),
          goalTestHomeEntry(rest, GoalHomeRow.none),
        ],
      );
      final settings = MockSettingsDb();
      when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
      await pump(
        tester,
        due: [
          TestTaskFactory.create(id: 'pods', title: 'Confirm pods'),
          step,
        ],
        extra: [
          ...goals(live: {swim.agentId: withStep}),
          settingsDbProvider.overrideWithValue(settings),
        ],
      );
      await tester.pump();

      expect(find.text('Go through today'), findsOneWidget);
      final button = tester.widget<GoalTodaySessionButton>(
        find.byKey(const ValueKey('day_briefing_go_through')),
      );
      expect(button.door, GoalTodayDoor.day);
      expect(button.entries, home.entries);
      // Her last line counts the tasks still listed under Due, as they
      // stand when she says it.
      expect(button.dueTasks, dayOpenDueCountProvider(_day));
      final container = ProviderScope.containerOf(
        tester.element(find.byType(DayBriefingCard)),
      );
      expect(container.read(button.dueTasks!), 1);
    });

    testWidgets('once gone through today the button is gone here too', (
      tester,
    ) async {
      final settings = MockSettingsDb();
      when(
        () => settings.itemByKey(any()),
      ).thenAnswer((_) async => '2026-06-08');
      await pump(
        tester,
        extra: [...goals(), settingsDbProvider.overrideWithValue(settings)],
      );
      await tester.pump();

      expect(find.text('One goal needs you today.'), findsOneWidget);
      expect(find.text('Go through today'), findsNothing);
    });

    testWidgets('she reads the goals first, and can before any briefing is '
        'written', (tester) async {
      await pump(
        tester,
        due: [TestTaskFactory.create(id: 'pods', title: 'Confirm pods')],
        extra: [...goals(), ...voice],
      );
      const goalsSpoken =
          'One goal needs you today. '
          'Swim to the far floe. Today: Morning swim.';
      SummaryReadAloudButton control() => tester.widget(
        find.descendant(
          of: find.byType(TldrHeader),
          matching: find.byType(SummaryReadAloudButton),
        ),
      );

      expect(control().text, goalsSpoken);

      final messages = tester.element(find.byType(DayBriefingCard)).messages;
      await tester.tap(find.text(messages.taskAgentUpdateNow));
      await tester.pump();
      await tester.pump();

      expect(control().text, '$goalsSpoken\n${spokenDayBriefing(_written)}');
    });

    testWidgets('the goals stay where they are while a goal is read again', (
      tester,
    ) async {
      await pump(tester, extra: goals());
      final kept = tester.element(find.byType(UnifiedGoalRow));

      // A goal was added: until it is read, the list is not whole.
      home = (resolved: false, entries: home.entries);
      ProviderScope.containerOf(
        tester.element(find.byType(DayBriefingCard)),
      ).invalidate(goalHomeEntriesProvider);
      await tester.pump();

      expect(find.text('One goal needs you today.'), findsOneWidget);
      expect(tester.element(find.byType(UnifiedGoalRow)), same(kept));
    });

    testWidgets('a day that is not today shows no goals above its briefing', (
      tester,
    ) async {
      await pump(tester, extra: goals(at: DateTime(2026, 6, 9, 9)));

      expect(
        find.byKey(const ValueKey('day_briefing_goal_line')),
        findsNothing,
      );
      expect(find.byType(UnifiedGoalRow), findsNothing);
      expect(find.byType(SummaryReadAloudButton), findsNothing);
    });

    testWidgets('with goals but none under Today she says so, and no block '
        'is drawn', (tester) async {
      home = (
        resolved: true,
        entries: [goalTestHomeEntry(rest, GoalHomeRow.none)],
      );
      await pump(tester, extra: goals());

      expect(
        find.byKey(const ValueKey('day_briefing_goal_line')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('day_briefing_goal_blocks')),
        findsNothing,
      );
    });
  });

  test('reads the briefing aloud in the order the card shows it', () {
    expect(
      spokenDayBriefing(_written),
      'Two due tasks are still open.\n'
      'The morning went to the fish feeder.\n'
      'The launch review is done.\n'
      'Confirm the sardine cargo pods.',
    );
  });
}
