import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_briefing_writer.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_briefing_facts.dart';
import 'package:lotti/features/daily_os_next/logic/day_goals.dart';
import 'package:lotti/features/daily_os_next/state/day_briefing_controller.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goals_provider.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/utils/consts.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/entity_factories.dart';
import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../agents/test_data/ai_config_factories.dart';
import '../../goals/helpers/goal_home_fixtures.dart';

final _day = DateTime(2026, 6, 8);
const _ops = DayAgentCategory(
  id: 'ops',
  name: 'Penguin Ops',
  colorHex: '5ED4B7',
);

/// What a recording said: words that must never reach the model.
const _transcript = 'the colony vet said the chick has a cough';

DayBriefingReport _report(String headline) => (
  headline: headline,
  time: null,
  progress: const [],
  remaining: const [],
  writtenAt: DateTime(2026, 6, 8, 12),
);

const DayGoals _noGoals = (open: [], achieved: []);

void main() {
  setUpAll(registerAllFallbackValues);

  late MockJournalDb db;
  late MockChecklistRepository checklists;
  late List<DayBriefingFacts> briefed;
  late Future<DayBriefingReport> Function() answer;
  late List<Task> dueTasks;

  final due = TestTaskFactory.create(id: 'feed', title: 'Feed the penguins');
  // Worked on, not due: its text is what a recording said.
  final worked = TestTaskFactory.create(
    id: 'ice',
    title: 'Order ice blocks',
    plainText: _transcript,
  );
  final start = DateTime(2026, 6, 8, 9);
  final draft = DraftPlan(
    dayDate: _day,
    blocks: const [],
    bands: const [],
    capacityMinutes: 480,
    scheduledMinutes: 0,
  );
  final actual = [
    TimeBlock(
      id: 'ice-session',
      title: _transcript,
      start: start,
      end: start.add(const Duration(minutes: 40)),
      type: TimeBlockType.manual,
      state: TimeBlockState.completed,
      category: _ops,
      taskId: 'ice',
    ),
  ];

  ProviderContainer container({
    List<Override> extra = const [],
    DayGoals goals = _noGoals,
  }) {
    final container = ProviderContainer(
      overrides: [
        dayDueTasksProvider(
          _day,
        ).overrideWith(
          (ref) async => (notDone: dueTasks, done: const <Task>[]),
        ),
        dayGoalsProvider(
          _day,
        ).overrideWith((ref) async => goals),
        journalDbProvider.overrideWithValue(db),
        checklistRepositoryProvider.overrideWithValue(checklists),
        dayBriefingWriterProvider.overrideWithValue((facts, languageCode) {
          briefed.add(facts);
          return answer();
        }),
        ...extra,
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  setUp(() {
    db = MockJournalDb();
    when(
      () => db.getConfigFlag(privateFlag),
    ).thenAnswer((_) async => false);
    checklists = MockChecklistRepository();
    briefed = [];
    dueTasks = [due];
    answer = () async => _report('Feeding is still open.');
    when(() => db.journalEntityById('ice')).thenAnswer((_) async => worked);
    when(
      () => checklists.getChecklistItemsForTask(task: any(named: 'task')),
    ).thenAnswer((_) async => const []);
  });

  test(
    'briefs the due work and what was worked on, and keeps the briefing',
    () async {
      final c = container();
      final notifier = c.read(dayBriefingControllerProvider(_day).notifier);

      await notifier.write(draft: draft, actual: actual, languageCode: 'en');

      final state = c.read(dayBriefingControllerProvider(_day));
      expect(state.report?.headline, 'Feeding is still open.');
      expect(state.writing, isFalse);
      expect(state.error, isNull);
      final facts = briefed.single;
      expect(facts.tasks.map((t) => t.id), ['feed', 'ice']);
      expect(facts.tasks.last.spentMinutes, 40);
      // Nothing the recording said reaches the model.
      expect(dayBriefingPrompt(facts), isNot(contains(_transcript)));
    },
  );

  test('an event in the plan is told unless it is private and hidden, or '
      'gone', () async {
    for (final (id, private) in [('walk', null), ('vet', true)]) {
      when(() => db.journalEntityById(id)).thenAnswer(
        (_) async => testRehearsalEvent.copyWith(
          meta: testRehearsalEvent.meta.copyWith(id: id, private: private),
        ),
      );
    }
    when(() => db.journalEntityById('gone')).thenAnswer((_) async => null);
    final withEvents = draft.copyWith(
      agendaItems: [
        for (final id in ['walk', 'vet', 'gone'])
          AgendaItem(
            id: id,
            title: 'stored $id',
            category: _ops,
            linkedBlockIds: const [],
            eventId: id,
          ),
        const AgendaItem(
          id: 'plain',
          title: 'Lunch',
          category: _ops,
          linkedBlockIds: [],
        ),
      ],
    );

    for (final (showsPrivate, told) in [
      (false, ['stored walk', 'Lunch']),
      (true, ['stored walk', 'stored vet', 'stored gone', 'Lunch']),
    ]) {
      when(
        () => db.getConfigFlag(privateFlag),
      ).thenAnswer((_) async => showsPrivate);
      final c = container();
      await c
          .read(dayBriefingControllerProvider(_day).notifier)
          .write(draft: withEvents, actual: actual, languageCode: 'en');
      expect(
        c.read(dayBriefingControllerProvider(_day)).mayNamePrivate,
        showsPrivate,
      );
      expect(briefed.last.plan.map((item) => item.title), told);
    }
  });

  group('what the goals ask for', () {
    final swim = goalTestIdentity('swim', 'Swim to the far floe');
    final goals = (
      open: [
        (
          agentId: 'swim',
          title: 'Swim',
          measured: null,
          verdict: null,
          progress: null,
        ),
      ],
      achieved: const <DayGoal>[],
    );

    Future<DayBriefingGoal> briefedGoal({
      required DateTime now,
      bool resolved = true,
    }) async {
      final c = container(
        goals: goals,
        extra: [
          habitsNowProvider.overrideWithValue(() => now),
          goalHomeEntriesProvider.overrideWithValue((
            resolved: resolved,
            entries: [
              goalTestHomeEntry(
                swim,
                goalTestOpenRow(
                  'Morning swim',
                  today: DateTime.utc(2026, 6, 8),
                ),
              ),
            ],
          )),
        ],
      );
      await c
          .read(dayBriefingControllerProvider(_day).notifier)
          .write(draft: draft, actual: actual, languageCode: 'en');
      return briefed.single.goals.single;
    }

    test('is told for today, as the Goals page places them', () async {
      final goal = await briefedGoal(now: DateTime(2026, 6, 8, 9));

      expect(goal.needsYou, isTrue);
      expect(goal.openToday, ['Morning swim']);
      expect(goal.count, (done: 1, target: 3));
    });

    test('is left out for a day that is not today: only its name and '
        'whether the day met it remain', () async {
      final goal = await briefedGoal(now: DateTime(2026, 6, 9, 9));

      expect(goal.title, 'Swim');
      expect(goal.needsYou, isFalse);
      expect(goal.openToday, isEmpty);
      expect(goal.count, isNull);
    });

    test('is left out until every goal is read, so half a list is never '
        'briefed', () async {
      final goal = await briefedGoal(
        now: DateTime(2026, 6, 8, 9),
        resolved: false,
      );

      expect(goal.needsYou, isFalse);
      expect(goal.openToday, isEmpty);
    });
  });

  test('a focus picked apart from the plan is briefed too', () async {
    final shed = TestTaskFactory.create(id: 'shed', title: 'Paint the shed');
    when(() => db.journalEntityById('shed')).thenAnswer((_) async => shed);
    final c = container();
    final notifier = c.read(dayBriefingControllerProvider(_day).notifier);

    await notifier.write(
      draft: draft,
      actual: const [],
      languageCode: 'en',
      focusTaskId: 'shed',
    );

    final focus = briefed.single.tasks.first;
    expect(focus.id, 'shed');
    expect(focus.focus, isTrue);
  });

  test('a failed briefing keeps the one shown and says why', () async {
    final c = container();
    final notifier = c.read(dayBriefingControllerProvider(_day).notifier);
    await notifier.write(draft: draft, actual: actual, languageCode: 'en');

    answer = () async => throw Exception('quota exceeded');
    await notifier.write(draft: draft, actual: actual, languageCode: 'en');

    final state = c.read(dayBriefingControllerProvider(_day));
    expect(state.report?.headline, 'Feeding is still open.');
    expect('${state.error}', contains('quota exceeded'));
    expect(state.writing, isFalse);
  });

  test(
    'a day emptied since the tap sends nothing and keeps the briefing',
    () async {
      final c = container();
      final notifier = c.read(dayBriefingControllerProvider(_day).notifier);
      await notifier.write(draft: draft, actual: actual, languageCode: 'en');

      dueTasks = [];
      c.invalidate(dayDueTasksProvider(_day));
      await notifier.write(draft: draft, actual: const [], languageCode: 'en');

      expect(briefed, hasLength(1));
      final state = c.read(dayBriefingControllerProvider(_day));
      expect(state.report?.headline, 'Feeding is still open.');
      expect(state.writing, isFalse);
      expect(state.error, isNull);
    },
  );

  test("the writer sends the facts to the planner profile's model", () async {
    final inference = MockCloudInferenceRepository();
    when(
      () => inference.generate(
        any(),
        model: any(named: 'model'),
        temperature: any(named: 'temperature'),
        baseUrl: any(named: 'baseUrl'),
        apiKey: any(named: 'apiKey'),
        systemMessage: any(named: 'systemMessage'),
        maxCompletionTokens: any(named: 'maxCompletionTokens'),
        provider: any(named: 'provider'),
        tools: any(named: 'tools'),
        toolChoice: any(named: 'toolChoice'),
        geminiThinkingMode: any(named: 'geminiThinkingMode'),
        reasoningEffort: any(named: 'reasoningEffort'),
        impactCollector: any(named: 'impactCollector'),
      ),
    ).thenThrow(Exception('provider down'));
    final c = ProviderContainer(
      overrides: [
        agentResolvedSetupProvider(dailyOsPlannerAgentId).overrideWith(
          (ref) async => ResolvedAgentSetup(
            status: AgentSetupResolutionStatus.resolved,
            profile: ResolvedProfile(
              thinkingModelId: 'deepseek-v4.1-flash-1017',
              thinkingProvider: testInferenceProvider(),
              thinkingModel: testAiModel(),
            ),
          ),
        ),
        cloudInferenceRepositoryProvider.overrideWithValue(inference),
      ],
    );
    addTearDown(c.dispose);

    await expectLater(
      c.read(dayBriefingWriterProvider)(
        DayBriefingFacts.of(
          day: _day,
          now: _day,
          due: (notDone: [due], done: const []),
          otherTasks: const [],
          draft: draft,
          actual: const [],
          goals: _noGoals,
          checklists: const {},
        ),
        'en',
      ),
      throwsA(isA<Exception>()),
    );
    final prompt =
        verify(
              () => inference.generate(
                captureAny(),
                model: any(named: 'model'),
                temperature: any(named: 'temperature'),
                baseUrl: any(named: 'baseUrl'),
                apiKey: any(named: 'apiKey'),
                systemMessage: any(named: 'systemMessage'),
                maxCompletionTokens: any(named: 'maxCompletionTokens'),
                provider: any(named: 'provider'),
                tools: any(named: 'tools'),
                toolChoice: any(named: 'toolChoice'),
                geminiThinkingMode: any(named: 'geminiThinkingMode'),
                reasoningEffort: any(named: 'reasoningEffort'),
                impactCollector: any(named: 'impactCollector'),
              ),
            ).captured.single
            as String;
    expect(prompt, contains('Feed the penguins'));
  });

  test('without a model for the planner, nothing is sent', () async {
    final c = ProviderContainer(
      overrides: [
        agentResolvedSetupProvider(
          dailyOsPlannerAgentId,
        ).overrideWith((ref) async => null),
      ],
    );
    addTearDown(c.dispose);

    await expectLater(
      c.read(dayBriefingWriterProvider)(
        DayBriefingFacts.of(
          day: _day,
          now: _day,
          due: (notDone: const [], done: const []),
          otherTasks: const [],
          draft: draft,
          actual: const [],
          goals: (open: const [], achieved: const []),
          checklists: const {},
        ),
        'en',
      ),
      throwsA(isA<DayBriefingNoModelException>()),
    );
  });
}
