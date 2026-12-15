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
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/entity_factories.dart';
import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../agents/test_data/ai_config_factories.dart';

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

  ProviderContainer container({List<Override> extra = const []}) {
    final container = ProviderContainer(
      overrides: [
        dayDueTasksProvider(
          _day,
        ).overrideWith(
          (ref) async => (notDone: dueTasks, done: const <Task>[]),
        ),
        dayGoalsProvider(
          _day,
        ).overrideWith((ref) async => _noGoals),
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
