import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/day_briefing_data.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_progress_state.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_briefing_writer.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_briefing_facts.dart';
import 'package:lotti/features/daily_os_next/logic/day_goals.dart';
import 'package:lotti/features/daily_os_next/state/actual_time_blocks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_briefing_controller.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goals_provider.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/habits/state/habits_state.dart';
import 'package:lotti/features/tts/model/tts_playback_state.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/task_progress_controller.dart';
import 'package:lotti/utils/consts.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/entity_factories.dart';
import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../agents/test_data/ai_config_factories.dart';
import '../../agents/test_data/entity_factories.dart';
import '../../goals/helpers/goal_habit_fixtures.dart';
import '../../goals/helpers/goal_home_fixtures.dart';
import '../../goals/helpers/goal_task_fixtures.dart';
import '../../habits/test_utils.dart';

final _day = DateTime(2026, 6, 8);
const _ops = DayAgentCategory(
  id: 'ops',
  name: 'Penguin Ops',
  colorHex: '5ED4B7',
);

/// What a recording said: words that must never reach the model.
const _transcript = 'the colony vet said the chick has a cough';

DayBriefingData _words(String lead, {bool mayNamePrivate = false}) =>
    DayBriefingData(lead: lead, mayNamePrivate: mayNamePrivate);

const DayGoals _noGoals = (open: [], achieved: []);

void main() {
  setUpAll(registerAllFallbackValues);

  late MockJournalDb db;
  late MockChecklistRepository checklists;
  late List<DayBriefingFacts> briefed;
  late Future<DayBriefingData> Function({required bool mayNamePrivate}) answer;
  late Map<String, AgentDomainEntity> stored;
  late MockAgentRepository repository;
  late MockAgentSyncService sync;
  late List<TimeBlock> recorded;
  late List<Task> dueTasks;
  late List<HabitDefinition> habits;
  late StreamController<Set<String>> updates;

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

  final dayId = dayAgentIdForDate(_day);
  String leadOf() =>
      (stored['day_briefing:$dayId']! as DayBriefingEntity).data.lead;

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
        dayBriefingWriterProvider.overrideWithValue((
          facts, {
          required languageCode,
          required mayNamePrivate,
        }) {
          briefed.add(facts);
          return answer(mayNamePrivate: mayNamePrivate);
        }),
        dailyOsActualTimeBlocksProvider(
          _day,
        ).overrideWith((ref) async => recorded),
        agentRepositoryProvider.overrideWithValue(repository),
        agentSyncServiceProvider.overrideWithValue(sync),
        agentUpdateStreamProvider(
          dailyOsPlannerAgentId,
        ).overrideWith((ref) => updates.stream),
        taskProgressControllerProvider.overrideWith2(_Progress.new),
        habitsControllerProvider.overrideWith(
          () => FakeHabitsController(
            HabitsState.initial().copyWith(habitDefinitions: habits),
          ),
        ),
        ...extra,
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  setUp(() {
    stored = {};
    recorded = actual;
    habits = [];
    updates = StreamController.broadcast();
    addTearDown(updates.close);
    repository = MockAgentRepository();
    when(() => repository.getEntity(any())).thenAnswer(
      (invocation) async => stored[invocation.positionalArguments.single],
    );
    when(
      () => repository.getUsableTaskReportsForTaskIds(any()),
    ).thenAnswer((_) async => const {});
    sync = MockAgentSyncService();
    when(() => sync.upsertEntity(any())).thenAnswer((invocation) async {
      final entity = invocation.positionalArguments.single as AgentDomainEntity;
      stored[entity.id] = entity;
    });
    db = MockJournalDb();
    when(
      () => db.getConfigFlag(privateFlag),
    ).thenAnswer((_) async => false);
    checklists = MockChecklistRepository();
    briefed = [];
    dueTasks = [due];
    answer = ({required mayNamePrivate}) async =>
        _words('Feeding is still open.', mayNamePrivate: mayNamePrivate);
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

      await notifier.write(draft: draft, languageCode: 'en');

      final state = c.read(dayBriefingControllerProvider(_day));
      expect(state.writing, isFalse);
      expect(state.error, isNull);
      final briefing = stored['day_briefing:$dayId']! as DayBriefingEntity;
      expect(briefing.data.lead, 'Feeding is still open.');
      expect(briefing.agentId, dailyOsPlannerAgentId);
      expect(briefing.dayId, dayId);
      // A new start of the app reads it from there.
      expect(
        await container().read(dayBriefingProvider(_day).future),
        briefing,
      );
      final facts = briefed.single;
      expect(facts.tasks.map((t) => t.id), ['feed', 'ice']);
      expect(facts.tasks.last.spentMinutes, 40);
      // Nothing the recording said reaches the model.
      expect(dayBriefingPrompt(facts), isNot(contains(_transcript)));
    },
  );

  test(
    "a task is told with its time in all and its agent's one line",
    () async {
      when(() => repository.getUsableTaskReportsForTaskIds(any())).thenAnswer(
        (_) async => {
          'feed': makeTestReport(oneLiner: ' Waiting for fish. '),
          'ice': makeTestReport(oneLiner: '  '),
        },
      );

      await container()
          .read(dayBriefingControllerProvider(_day).notifier)
          .write(draft: draft, languageCode: 'en');

      final [feed, ice] = briefed.single.tasks;
      expect((feed.totalMinutes, feed.estimateMinutes), (90, 120));
      expect(feed.agentLine, 'Waiting for fish.');
      // Its progress could not be read.
      expect((ice.totalMinutes, ice.estimateMinutes), (0, 0));
      expect(ice.agentLine, isNull);
      verify(
        () => repository.getUsableTaskReportsForTaskIds(['feed', 'ice']),
      ).called(1);
    },
  );

  group('unfolding', () {
    test('writes the first briefing, folds it, and only shows it when '
        'unfolded again', () async {
      final c = container();
      final notifier = c.read(dayBriefingControllerProvider(_day).notifier);
      bool open() => c.read(dayBriefingControllerProvider(_day)).open;
      Future<void> tap() => notifier.toggle(draft: draft, languageCode: 'en');
      expect(open(), isFalse);

      await tap();
      expect(open(), isTrue);
      expect(briefed, hasLength(1));

      await tap();
      expect(open(), isFalse);
      await tap();
      expect(open(), isTrue);
      expect(briefed, hasLength(1));

      // Update writes a new one in its place, whatever the hour.
      final before = stored['day_briefing:$dayId']! as DayBriefingEntity;
      answer = ({required mayNamePrivate}) async => _words('All done.');
      await withClock(
        Clock.fixed(DateTime(2026, 6, 8, 23)),
        () => notifier.write(draft: draft, languageCode: 'en'),
      );
      final after = stored['day_briefing:$dayId']! as DayBriefingEntity;
      expect(after.data.lead, 'All done.');
      expect(after.createdAt, before.createdAt);
      expect(after.updatedAt, DateTime(2026, 6, 8, 23));
      expect(open(), isTrue);
    });

    test('says it is writing meanwhile, takes no second request, and stays '
        'folded when folded before the answer', () async {
      final waiting = Completer<DayBriefingData>();
      answer = ({required mayNamePrivate}) => waiting.future;
      final c = container();
      final notifier = c.read(dayBriefingControllerProvider(_day).notifier);
      final first = notifier.toggle(draft: draft, languageCode: 'en');
      await pumpEventQueue();
      expect(c.read(dayBriefingControllerProvider(_day)).writing, isTrue);

      await notifier.write(draft: draft, languageCode: 'en');
      await notifier.toggle(draft: draft, languageCode: 'en');
      waiting.complete(_words('Feeding is still open.'));
      await first;

      expect(briefed, hasLength(1));
      expect(leadOf(), 'Feeding is still open.');
      expect(c.read(dayBriefingControllerProvider(_day)), (
        open: false,
        writing: false,
        error: null,
      ));
    });
  });

  test('one written on another device shows; a deleted one does not', () async {
    final c = container();
    final shown = c.listen(dayBriefingProvider(_day), (_, _) {});
    expect(await c.read(dayBriefingProvider(_day).future), isNull);

    final id = 'day_briefing:$dayId';
    for (final (deletedAt, lead) in [
      (null, 'The feeder comes first.'),
      (_day, null),
    ]) {
      stored[id] = makeTestDayBriefing(dayId: dayId, deletedAt: deletedAt);
      updates.add({dailyOsPlannerAgentId});
      await pumpEventQueue();
      expect(shown.read().value?.data.lead, lead);
    }
  });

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
          .write(draft: withEvents, languageCode: 'en');
      final briefing = stored['day_briefing:$dayId']! as DayBriefingEntity;
      expect(briefing.data.mayNamePrivate, showsPrivate);
      expect(briefed.last.plan.map((item) => item.title), told);
    }
  });

  test('a private task is told, due or planned, only while private entries '
      'show', () async {
    Task private(String id) {
      final task = TestTaskFactory.create(id: id, title: 'Secret $id');
      return task.copyWith(meta: task.meta.copyWith(private: true));
    }

    dueTasks = [due, private('vault')];
    when(
      () => db.journalEntityById('gift'),
    ).thenAnswer((_) async => private('gift'));
    final planned = DraftPlan.emptyForDay(_day).copyWith(
      agendaItems: [
        const AgendaItem(
          id: 'gift',
          title: 'Stored secret',
          category: _ops,
          linkedBlockIds: [],
          taskId: 'gift',
        ),
      ],
    );
    for (final showsPrivate in [false, true]) {
      when(
        () => db.getConfigFlag(privateFlag),
      ).thenAnswer((_) async => showsPrivate);
      await container()
          .read(dayBriefingControllerProvider(_day).notifier)
          .write(draft: planned, languageCode: 'en');
      final sent = briefed.last.toJson().toString().toLowerCase();
      expect(sent.contains('secret'), showsPrivate);
      expect(
        briefed.last.tasks.map((task) => task.id),
        showsPrivate ? containsAll(['vault', 'gift']) : isNot(contains('gift')),
      );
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
          .write(draft: draft, languageCode: 'en');
      return briefed.single.goals.single;
    }

    test('is told for today, as the Goals page places them', () async {
      habits = [goalTestHabit('Morning swim', 'Morning swim')];
      final goal = await briefedGoal(now: DateTime(2026, 6, 8, 9));

      expect(goal.needsYou, isTrue);
      expect(goal.openToday, ['Morning swim']);
      expect(goal.count, (done: 1, target: 3));
    });

    test('comes with the hour its habits are shown from', () async {
      habits = [
        goalTestHabit('Morning swim', 'Morning swim').copyWith(
          habitSchedule: HabitSchedule.daily(
            requiredCompletions: 1,
            showFrom: DateTime(2026, 1, 1, 6, 15),
          ),
        ),
      ];
      final goal = await briefedGoal(now: DateTime(2026, 6, 8, 5));
      expect(goal.shownFrom, 6 * 60 + 15);
    });

    test('is left out for a day that is not today: only its name and '
        'whether the day met it remain', () async {
      final goal = await briefedGoal(now: DateTime(2026, 6, 9, 9));

      expect(goal.title, 'Swim');
      expect(goal.needsYou, isFalse);
      expect(goal.openToday, isEmpty);
      expect(goal.count, isNull);
    });

    test('names a private habit and next step only while private entries '
        'show', () async {
      final step = goalTestTask('step', title: 'Buy a secret gift');
      habits = [goalTestHabit('Morning swim', 'Morning swim', private: true)];
      for (final showsPrivate in [false, true]) {
        when(
          () => db.getConfigFlag(privateFlag),
        ).thenAnswer((_) async => showsPrivate);
        final c = container(
          goals: goals,
          extra: [
            habitsNowProvider.overrideWithValue(() => DateTime(2026, 6, 8, 9)),
            goalHomeEntriesProvider.overrideWithValue((
              resolved: true,
              entries: [
                goalTestHomeEntry(
                  swim,
                  goalTestOpenRow(
                    'Morning swim',
                    today: DateTime.utc(2026, 6, 8),
                    nextStep: step.copyWith(
                      meta: step.meta.copyWith(private: true),
                    ),
                    nextStepDue: true,
                  ),
                ),
              ],
            )),
          ],
        );
        await c
            .read(dayBriefingControllerProvider(_day).notifier)
            .write(draft: draft, languageCode: 'en');
        expect(
          briefed.last.goals.single.nextStep?.title,
          showsPrivate ? 'Buy a secret gift' : isNull,
        );
        expect(
          briefed.last.goals.single.openToday,
          showsPrivate ? ['Morning swim'] : isEmpty,
        );
      }
    });

    test('is left out when a goal cannot be read in time, so half a list is '
        'never briefed', () {
      fakeAsync((async) {
        DayBriefingGoal? goal;
        briefedGoal(
          now: DateTime(2026, 6, 8, 9),
          resolved: false,
        ).then((read) => goal = read).ignore();
        async.elapse(const Duration(seconds: 9));
        expect(goal, isNull);
        async.elapse(const Duration(seconds: 2));

        expect(goal?.needsYou, isFalse);
        expect(goal?.openToday, isEmpty);
      });
    });

    test('is waited for while the goals are still read', () async {
      habits = [goalTestHabit('Morning swim', 'Morning swim')];
      var resolved = false;
      final c = container(
        goals: goals,
        extra: [
          habitsNowProvider.overrideWithValue(() => DateTime(2026, 6, 8, 9)),
          goalHomeEntriesProvider.overrideWith(
            (ref) => (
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
            ),
          ),
        ],
      );
      final written = c
          .read(dayBriefingControllerProvider(_day).notifier)
          .write(draft: draft, languageCode: 'en');
      await pumpEventQueue();
      expect(briefed, isEmpty);

      resolved = true;
      c.invalidate(goalHomeEntriesProvider);
      await written;
      expect(briefed.single.goals.single.openToday, ['Morning swim']);
    });
  });

  test('hiding private entries stops the voice, though the briefing is folded '
      'or its page left; showing them does not', () async {
    final private = StreamController<bool>();
    addTearDown(private.close);
    final voice = _Voice();
    final c = container(
      extra: [
        configFlagProvider.overrideWith((ref, name) => private.stream),
        ttsPlaybackControllerProvider.overrideWith(() => voice),
      ],
    );
    // Read once, watched by nothing.
    expect(c.read(dayBriefingControllerProvider(_day)).open, isFalse);
    private.add(true);
    await pumpEventQueue();
    expect(voice.stopped, isEmpty);

    private.add(false);
    await pumpEventQueue();
    expect(voice.stopped, ['day-briefing-report:2026-06-08']);
  });

  test('a focus picked apart from the plan is briefed too', () async {
    final shed = TestTaskFactory.create(id: 'shed', title: 'Paint the shed');
    when(() => db.journalEntityById('shed')).thenAnswer((_) async => shed);
    final c = container();
    final notifier = c.read(dayBriefingControllerProvider(_day).notifier);

    await notifier.write(
      draft: draft,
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
    await notifier.write(draft: draft, languageCode: 'en');

    answer = ({required mayNamePrivate}) async =>
        throw Exception('quota exceeded');
    await notifier.write(draft: draft, languageCode: 'en');

    final state = c.read(dayBriefingControllerProvider(_day));
    expect(leadOf(), 'Feeding is still open.');
    expect('${state.error}', contains('quota exceeded'));
    expect(state.writing, isFalse);
  });

  test('a briefing that could not be read is read again on the next '
      'Update', () async {
    var unreadable = true;
    when(() => repository.getEntity(any())).thenAnswer((invocation) async {
      if (unreadable) throw StateError('disk gone');
      return stored[invocation.positionalArguments.single];
    });
    final c = container()..listen(dayBriefingProvider(_day), (_, _) {});
    final notifier = c.read(dayBriefingControllerProvider(_day).notifier);
    await notifier.toggle(draft: draft, languageCode: 'en');
    var state = c.read(dayBriefingControllerProvider(_day));
    expect('${state.error}', contains('disk gone'));
    expect(state.writing, isFalse);
    expect(briefed, isEmpty);

    unreadable = false;
    await notifier.write(draft: draft, languageCode: 'en');
    state = c.read(dayBriefingControllerProvider(_day));
    expect(state.error, isNull);
    expect(
      c.read(dayBriefingProvider(_day)).value?.data.lead,
      'Feeding is still open.',
    );
  });

  test(
    'a day emptied since the tap sends nothing and keeps the briefing',
    () async {
      final c = container();
      final notifier = c.read(dayBriefingControllerProvider(_day).notifier);
      await notifier.write(draft: draft, languageCode: 'en');

      dueTasks = [];
      recorded = [];
      c
        ..invalidate(dayDueTasksProvider(_day))
        ..invalidate(dailyOsActualTimeBlocksProvider(_day));
      await notifier.write(draft: draft, languageCode: 'en');

      expect(briefed, hasLength(1));
      final state = c.read(dayBriefingControllerProvider(_day));
      expect(leadOf(), 'Feeding is still open.');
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
        languageCode: 'en',
        mayNamePrivate: false,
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
        languageCode: 'en',
        mayNamePrivate: false,
      ),
      throwsA(isA<DayBriefingNoModelException>()),
    );
  });
}

/// Time in all and the estimate of the due task; the other task's fails to
/// resolve.
class _Progress extends TaskProgressController {
  new(super.id);

  @override
  Future<TaskProgressState?> build() async => id == 'feed'
      ? const TaskProgressState(
          progress: Duration(minutes: 90),
          estimate: Duration(minutes: 120),
        )
      : null;
}

class _Voice extends TtsPlaybackController {
  final List<String?> stopped = [];

  @override
  TtsPlaybackState build() => const TtsPlaybackState();

  @override
  Future<void> stop({String? sourceId}) async => stopped.add(sourceId);
}
