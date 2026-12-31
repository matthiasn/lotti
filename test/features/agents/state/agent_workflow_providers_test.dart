import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/task_chat_line.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/agents/workflow/event_agent_workflow.dart';
import 'package:lotti/features/agents/workflow/improver_agent_workflow.dart';
import 'package:lotti/features/agents/workflow/project_agent_workflow.dart';
import 'package:lotti/features/agents/workflow/task_agent_workflow.dart';
import 'package:lotti/features/ai/conversation/conversation_repository.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/repository/ai_input_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/state/pull_request_context_source_provider.dart';
import 'package:lotti/features/ai/state/task_chat_reader_provider.dart';
import 'package:lotti/features/labels/repository/labels_repository.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/logic/repositories/project_repository.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/manual_language_controller.dart';
import 'package:lotti/providers/service_providers.dart'
    show domainLoggerProvider, journalDbProvider;
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/time_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  group('other workflow providers', () {
    late MockAgentRepository repository;
    late MockAgentSyncService syncService;
    late MockAgentTemplateService templateService;
    late MockUpdateNotifications notifications;
    late ProviderContainer container;

    setUp(() async {
      await setUpTestGetIt(
        additionalSetup: () {
          getIt
            ..registerSingleton<Fts5Db>(MockFts5Db())
            ..registerSingleton<EntitiesCacheService>(
              MockEntitiesCacheService(),
            )
            ..registerSingleton<PersistenceLogic>(MockPersistenceLogic())
            ..registerSingleton<TimeService>(MockTimeService());
        },
      );

      repository = MockAgentRepository();
      syncService = MockAgentSyncService();
      templateService = MockAgentTemplateService();
      notifications = MockUpdateNotifications();

      container = ProviderContainer(
        overrides: withServiceOverrides([
          agentRepositoryProvider.overrideWithValue(repository),
          conversationRepositoryProvider.overrideWith(
            ConversationRepository.new,
          ),
          aiConfigRepositoryProvider.overrideWithValue(
            MockAiConfigRepository(),
          ),
          cloudInferenceRepositoryProvider.overrideWithValue(
            MockCloudInferenceRepository(),
          ),
          agentSyncServiceProvider.overrideWithValue(syncService),
          journalDbProvider.overrideWithValue(MockJournalDb()),
          journalRepositoryProvider.overrideWithValue(
            MockJournalRepository(),
          ),
          wakeOrchestratorProvider.overrideWithValue(MockWakeOrchestrator()),
          agentTemplateServiceProvider.overrideWithValue(templateService),
          soulDocumentServiceProvider.overrideWithValue(
            MockSoulDocumentService(),
          ),
          domainLoggerProvider.overrideWithValue(MockDomainLogger()),
          updateNotificationsProvider.overrideWithValue(notifications),
          taskChatReaderProvider.overrideWithValue(
            (taskId) async => [
              TaskChatLine(
                id: taskId,
                at: DateTime(2026, 12, 29),
                text: 'Said.',
                byUser: true,
              ),
            ],
          ),
          // Repositories that would otherwise resolve deep GetIt graphs.
          aiInputRepositoryProvider.overrideWithValue(
            MockAiInputRepository(),
          ),
          checklistRepositoryProvider.overrideWithValue(
            MockChecklistRepository(),
          ),
          labelsRepositoryProvider.overrideWithValue(MockLabelsRepository()),
          taskAgentServiceProvider.overrideWithValue(MockTaskAgentService()),
          projectRepositoryProvider.overrideWithValue(
            MockProjectRepository(),
          ),
          pullRequestContextSourceProvider.overrideWithValue(
            MockPullRequestContextService(),
          ),
        ]),
      );
      addTearDown(container.dispose);
    });

    tearDown(tearDownTestGetIt);

    test('taskAgentWorkflowProvider wires resolved dependencies', () async {
      final subscription = container.listen(
        taskAgentWorkflowProvider,
        (_, _) {},
        fireImmediately: true,
      );
      addTearDown(subscription.close);

      final workflow = subscription.read();

      expect(workflow, isA<TaskAgentWorkflow>());
      expect(workflow.agentRepository, same(repository));
      expect(workflow.syncService, same(syncService));
      expect(workflow.templateService, same(templateService));
      expect((await workflow.readTaskChat!('task-1')).single.id, 'task-1');
    });

    test('the task agent writes in the language chosen for the app, or else '
        "in the device's", () async {
      for (final (chosen, expected) in [
        (ManualLanguage.german, const Locale('de')),
        (null, PlatformDispatcher.instance.locale),
      ]) {
        final app = ProviderContainer(
          parent: container,
          overrides: [
            manualLanguageControllerProvider.overrideWithBuild(
              (_, _) => chosen,
            ),
            taskAgentWorkflowProvider.overrideWith(taskAgentWorkflow),
          ],
        );
        addTearDown(app.dispose);
        final locale = await app
            .read(taskAgentWorkflowProvider)
            .readAppLocale();
        expect(locale, expected);
      }
    });

    test(
      'projectAgentWorkflowProvider wires dependencies and persisted-state '
      'notifications',
      () {
        final workflow = container.read(projectAgentWorkflowProvider);

        expect(workflow, isA<ProjectAgentWorkflow>());
        expect(workflow.agentRepository, same(repository));
        expect(workflow.syncService, same(syncService));

        workflow.onPersistedStateChanged?.call('project-agent-001');
        verify(
          () => notifications.notifyUiOnly({
            'project-agent-001',
            agentNotification,
          }),
        ).called(1);
      },
    );

    test(
      'eventAgentWorkflowProvider wires dependencies and persisted-state '
      'notifications',
      () {
        final workflow = container.read(eventAgentWorkflowProvider);

        expect(workflow, isA<EventAgentWorkflow>());
        expect(workflow.agentRepository, same(repository));
        expect(workflow.syncService, same(syncService));
        expect(workflow.templateService, same(templateService));
        // The leaner event workflow has no input-capture or compaction
        // summarizer, but optional services it does take are still resolved.
        expect(workflow.soulDocumentService, isA<MockSoulDocumentService>());
        expect(workflow.domainLogger, isA<MockDomainLogger>());

        workflow.onPersistedStateChanged?.call('event-agent-001');
        verify(
          () => notifications.notifyUiOnly({
            'event-agent-001',
            agentNotification,
          }),
        ).called(1);
      },
    );

    test(
      'improverAgentWorkflowProvider composes the evolution workflow',
      () {
        final workflow = container.read(improverAgentWorkflowProvider);

        expect(workflow, isA<ImproverAgentWorkflow>());
        expect(workflow.syncService, same(syncService));
        // The composed evolution workflow is the provider-resolved one.
        expect(
          workflow.evolutionWorkflow,
          same(container.read(templateEvolutionWorkflowProvider)),
        );
        expect(
          workflow.evolutionWorkflow.templateService,
          same(templateService),
        );
      },
    );
  });
}
