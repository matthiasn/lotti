import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/database/agents/agent_database.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/settings_db.dart';
import 'package:lotti/features/agents/model/task_document_generator.dart';
import 'package:lotti/features/agents/model/task_document_source.dart';
import 'package:lotti/features/agents/service/proposed_document_drafts.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/agents/state/task_document_source_provider.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/state/inference_status_controller.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/front_agent/service/front_filing_service.dart';
import 'package:lotti/features/front_agent/state/front_coding_prompt.dart';
import 'package:lotti/logic/services/metadata_service.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../agents/fake_task_document_source.dart';
import '../../agents/test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  final task = testTask.copyWith(
    meta: testTask.meta.copyWith(id: 'task-1'),
    data: testTask.data.copyWith(title: 'Fix the penguin roll-call'),
  );
  final words = JournalEntity.journalEntry(
    meta: testTask.meta.copyWith(id: frontTaskWordsId('task-1')),
    entryText: const EntryText(plainText: ' Count each penguin once. '),
  );

  late AgentDatabase agentDb;
  late AgentRepository repository;
  late MockJournalDb journalDb;
  late MockTaskAgentService taskAgents;
  late MockTaskDocumentGenerator generator;
  late MockUpdateNotifications notifications;
  late SettingsDb settingsDb;
  late FakeTaskDocumentSource documents;

  setUp(() {
    agentDb = AgentDatabase(inMemoryDatabase: true, background: false);
    repository = AgentRepository(agentDb);
    journalDb = MockJournalDb();
    taskAgents = MockTaskAgentService();
    generator = MockTaskDocumentGenerator();
    notifications = MockUpdateNotifications();
    settingsDb = SettingsDb(inMemoryDatabase: true);
    documents = FakeTaskDocumentSource()
      ..applyOutcome = const TaskDocumentApplied(
        documentId: 'doc-prompt',
        versionId: 'v-1',
      );
    when(() => journalDb.journalEntityById(any())).thenAnswer(
      (invocation) async => switch (invocation.positionalArguments.first) {
        'task-1' => task,
        final String id when id == frontTaskWordsId('task-1') => words,
        _ => null,
      },
    );
    when(
      () => journalDb.journalEntityMapForIdsIncludingDeleted(any()),
    ).thenAnswer((_) async => {});
    when(
      () => generator.generate(
        taskId: any(named: 'taskId'),
        skillId: any(named: 'skillId'),
        modelId: any(named: 'modelId'),
        profileId: any(named: 'profileId'),
        request: any(named: 'request'),
        versionId: any(named: 'versionId'),
        sources: any(named: 'sources'),
      ),
    ).thenAnswer(
      (_) async => const TaskDocumentGenerated(
        markdown: 'Count each penguin once.',
        summary: 'A prompt for the recount.',
        skillId: skillPromptGenId,
        skillRevision: 'rev-1',
      ),
    );
  });
  tearDown(() async {
    await agentDb.close();
    await settingsDb.close();
  });

  ProviderContainer wired({DomainLogger? logger}) {
    final vc = MockVectorClockService();
    when(vc.getHost).thenAnswer((_) async => 'device');
    when(
      () => vc.getNextVectorClock(
        previous: any(named: 'previous'),
        payload: any(named: 'payload'),
      ),
    ).thenAnswer((_) async => const VectorClock({'device': 1}));
    final outbox = MockOutboxService();
    when(() => outbox.enqueueMessage(any())).thenAnswer((_) async {});
    final container = ProviderContainer(
      overrides: [
        journalDbProvider.overrideWithValue(journalDb),
        taskAgentServiceProvider.overrideWithValue(taskAgents),
        agentSyncServiceProvider.overrideWithValue(
          AgentSyncService(
            repository: repository,
            outboxService: outbox,
            vectorClockService: vc,
          ),
        ),
        updateNotificationsProvider.overrideWithValue(notifications),
        subjectProfileIdProvider.overrideWith((ref, id) async => 'profile-1'),
        taskDocumentSourceProvider.overrideWithValue(documents),
        taskDocumentGeneratorProvider.overrideWithValue(generator),
        proposedDocumentDraftsProvider.overrideWithValue(
          ProposedDocumentDrafts(settingsDb: settingsDb),
        ),
        domainLoggerProvider.overrideWithValue(logger ?? MockDomainLogger()),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  // A fresh provider per start, so a second start runs again.
  Future<void> start(ProviderContainer container) => container.read(
    FutureProvider<void>((ref) => startFrontCodingPrompt(ref, 'task-1')).future,
  );

  test('a task with an agent gets a Coding Prompt proposal on its card, '
      'titled as the task and asking for what the words said, and nothing '
      'is written', () async {
    when(() => taskAgents.getTaskAgentForTask('task-1')).thenAnswer(
      (_) async => makeTestIdentity(agentId: 'agent-1'),
    );

    await start(wired());

    final sets = await repository.getPendingChangeSets(
      'agent-1',
      taskId: 'task-1',
    );
    final item = sets.single.items.single;
    expect(item.toolName, 'propose_document');
    expect(item.args, {
      'newTitle': 'Fix the penguin roll-call',
      'request': 'Count each penguin once.',
      'skillId': skillPromptGenId,
    });
    expect(item.humanSummary, 'Write document "Fix the penguin roll-call"');
    verify(() => notifications.notify({'agent-1'})).called(1);
    verifyNever(
      () => generator.generate(
        taskId: any(named: 'taskId'),
        skillId: any(named: 'skillId'),
        modelId: any(named: 'modelId'),
        profileId: any(named: 'profileId'),
        request: any(named: 'request'),
        versionId: any(named: 'versionId'),
        sources: any(named: 'sources'),
      ),
    );
  });

  test('a task with no agent has its prompt written at once, with its '
      "profile's model, and a second start pays nothing more", () async {
    when(
      () => taskAgents.getTaskAgentForTask('task-1'),
    ).thenAnswer((_) async => null);
    final container = wired();

    await start(container);

    verify(
      () => generator.generate(
        taskId: 'task-1',
        skillId: skillPromptGenId,
        modelId: null,
        profileId: 'profile-1',
        request: 'Count each penguin once.',
        versionId: any(named: 'versionId'),
      ),
    ).called(1);
    expect(documents.applied.single.newTitle, 'Fix the penguin roll-call');
    expect(
      container.read(
        inferenceStatusControllerProvider((
          id: 'task-1',
          aiResponseType: AiResponseType.promptGeneration,
        )),
      ),
      InferenceStatus.idle,
    );

    // The retry must find the version written under the first call's ID.
    final write = documents.applied.single;
    final documentId = MetadataService.deterministicId(
      write.documentUuidV5Input,
    );
    final document = TaskDocumentEntry(
      meta: task.meta.copyWith(id: documentId),
      data: TaskDocumentData(
        title: task.data.title,
        current: TaskDocumentVersionRef(
          id: 'v-1',
          number: 1,
          createdAt: DateTime(2026, 12, 13),
        ),
      ),
    );
    when(
      () => journalDb.journalEntityMapForIdsIncludingDeleted(any()),
    ).thenAnswer((_) async => {documentId: document});
    await start(container);
    expect(documents.applied, hasLength(1));
    verifyNever(
      () => generator.generate(
        taskId: any(named: 'taskId'),
        skillId: any(named: 'skillId'),
        modelId: any(named: 'modelId'),
        profileId: any(named: 'profileId'),
        request: any(named: 'request'),
        versionId: any(named: 'versionId'),
        sources: any(named: 'sources'),
      ),
    );
  });

  test('a prompt the task refuses to store is logged, not thrown', () async {
    when(
      () => taskAgents.getTaskAgentForTask('task-1'),
    ).thenAnswer((_) async => null);
    documents.applyOutcome = const TaskDocumentApplyRefused(
      reason: 'the task is busy',
      permanent: true,
    );
    final logger = MockDomainLogger();

    final container = wired(logger: logger);
    await start(container);

    // The task's card says so, with the task's Documents to write it again.
    expect(
      container.read(
        inferenceStatusControllerProvider((
          id: 'task-1',
          aiResponseType: AiResponseType.promptGeneration,
        )),
      ),
      InferenceStatus.error,
    );

    final message =
        verify(
              () => logger.log(
                LogDomain.agentWorkflow,
                captureAny(),
                subDomain: 'startFrontCodingPrompt',
              ),
            ).captured.single
            as String;
    expect(message, contains('task-1'));
  });

  test('words that are gone start nothing', () async {
    when(() => journalDb.journalEntityById(any())).thenAnswer(
      (invocation) async =>
          invocation.positionalArguments.first == 'task-1' ? task : null,
    );

    await start(wired());

    verifyNever(() => taskAgents.getTaskAgentForTask(any()));
  });
}
