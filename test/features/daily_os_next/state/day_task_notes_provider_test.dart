import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/daily_os_next/state/day_task_notes_provider.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/entity_factories.dart';
import '../../../helpers/fallbacks.dart';
import '../../../helpers/real_journal_persistence.dart';
import '../../../mocks/mocks.dart';
import '../../agents/test_data/ai_config_factories.dart';
import '../../agents/test_data/entity_factories.dart';
import '../../categories/test_utils.dart';

final _day = DateTime(2026, 6, 8);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);

  late MockDayTaskNotesService service;
  late ProviderContainer container;
  late Map<String, String> stored;
  late StreamController<Set<String>> updates;

  setUp(() {
    service = MockDayTaskNotesService();
    stored = {'feeder': 'Patched it.'};
    updates = StreamController.broadcast();
    addTearDown(updates.close);
    final notifications = MockUpdateNotifications();
    when(() => notifications.updateStream).thenAnswer((_) => updates.stream);
    when(
      () => notifications.localUpdateStream,
    ).thenAnswer((_) => updates.stream);
    when(() => service.stored(_day)).thenAnswer((_) async => {...stored});
    when(() => service.ensure(_day)).thenAnswer(
      (_) async => stored = {...stored, 'census': 'Counted 412.'},
    );
    container = ProviderContainer(
      overrides: [
        dayTaskNotesServiceProvider.overrideWithValue(service),
        updateNotificationsProvider.overrideWithValue(notifications),
      ],
    );
  });

  tearDown(() => container.dispose());

  test('shows what is stored at once, then what was missing', () {
    fakeAsync((async) {
      final shown = <Map<String, String>?>[];
      container.listen(
        dayTaskNotesProvider(_day),
        (_, next) => shown.add(next.value),
      );
      async.elapse(const Duration(milliseconds: 900));
      expect(shown, [
        {'feeder': 'Patched it.'},
      ]);
      verifyNever(() => service.ensure(any()));

      async.elapse(const Duration(milliseconds: 200));
      expect(shown.last, {'feeder': 'Patched it.', 'census': 'Counted 412.'});
    });
  });

  test('a line from another device shows without another call', () {
    fakeAsync((async) {
      final shown = <Map<String, String>?>[];
      container.listen(
        dayTaskNotesProvider(_day),
        (_, next) => shown.add(next.value),
      );
      async.elapse(const Duration(seconds: 2));
      stored = {...stored, 'hatch': 'Oiled it.'};
      updates.add({dailyOsPlannerAgentId});
      async.elapse(const Duration(seconds: 5));

      expect(shown.last?['hatch'], 'Oiled it.');
      expect(shown.skip(1), everyElement(isNotNull));
      verify(() => service.ensure(_day)).called(1);
    });
  });

  test('a day that is only passed is not written', () {
    fakeAsync((async) {
      final passing = container.listen(dayTaskNotesProvider(_day), (_, _) {});
      async.elapse(const Duration(milliseconds: 500));
      passing.close();
      async.elapse(const Duration(seconds: 5));

      verifyNever(() => service.ensure(any()));
    });
  });

  test('the app sends the words of a task whose category allows it, to the '
      'model of the planner', () async {
    final bench = RealJournalPersistence();
    await bench.setUp();
    addTearDown(bench.tearDown);
    final agents = MockAgentRepository();
    final sync = MockAgentSyncService();
    final checklists = MockChecklistRepository();
    final inference = MockCloudInferenceRepository();
    when(() => agents.getEntity(any())).thenAnswer((_) async => null);
    when(() => agents.getEntity(dailyOsPlannerAgentId)).thenAnswer(
      (_) async => makeTestIdentity(
        id: dailyOsPlannerAgentId,
        agentId: dailyOsPlannerAgentId,
      ),
    );
    when(() => sync.upsertEntity(any())).thenAnswer((_) async {});
    when(
      () => checklists.getChecklistItemsForTask(task: any(named: 'task')),
    ).thenAnswer((_) async => const []);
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
    ).thenAnswer((_) => const Stream.empty());

    Future<void> tracked(String category, {required bool automatic}) async {
      await bench.journalDb.upsertCategoryDefinition(
        CategoryTestUtils.createTestCategory(
          id: category,
          name: category,
          automaticInferenceEnabled: automatic,
        ),
      );
      final start = _day.add(const Duration(hours: 9));
      Metadata meta(String id) => Metadata(
        id: id,
        createdAt: start,
        updatedAt: start,
        dateFrom: start,
        dateTo: start.add(const Duration(hours: 1)),
        categoryId: category,
      );
      await bench.journalDb.updateJournalEntity(
        JournalEntity.task(
          meta: meta('task-$category'),
          data: TestTaskFactory.create(title: category).data,
        ),
      );
      await bench.journalDb.updateJournalEntity(
        JournalEntity.journalEntry(
          meta: meta('time-$category'),
          entryText: EntryText(plainText: 'words of $category'),
        ),
      );
      await bench.journalDb.upsertEntryLink(
        EntryLink.basic(
          id: 'link-$category',
          fromId: 'task-$category',
          toId: 'time-$category',
          createdAt: start,
          updatedAt: start,
          vectorClock: null,
        ),
      );
    }

    await tracked('ops', automatic: true);
    await tracked('diary', automatic: false);
    final app = ProviderContainer(
      overrides: [
        journalDbProvider.overrideWithValue(bench.journalDb),
        agentRepositoryProvider.overrideWithValue(agents),
        agentSyncServiceProvider.overrideWithValue(sync),
        checklistRepositoryProvider.overrideWithValue(checklists),
        cloudInferenceRepositoryProvider.overrideWithValue(inference),
        domainLoggerProvider.overrideWithValue(MockDomainLogger()),
        agentResolvedSetupProvider(dailyOsPlannerAgentId).overrideWith(
          (ref) async {
            // As the real one does: a slow lookup, then the ref again.
            await pumpEventQueue();
            ref.watch(agentRepositoryProvider);
            return ResolvedAgentSetup(
              status: AgentSetupResolutionStatus.resolved,
              profile: ResolvedProfile(
                thinkingModelId: 'the-planner-model',
                thinkingProvider: testInferenceProvider(),
              ),
            );
          },
        ),
      ],
    );
    addTearDown(app.dispose);

    await app.read(dayTaskNotesServiceProvider).ensure(_day);

    final prompt =
        verify(
              () => inference.generate(
                captureAny(),
                model: 'the-planner-model',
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
    expect(prompt, contains('words of ops'));
    expect(prompt, isNot(contains('diary')));
  });
}
