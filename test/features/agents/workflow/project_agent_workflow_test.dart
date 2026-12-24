import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/proposal_ledger.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/agents/projection/content_digest.dart';
import 'package:lotti/features/agents/projection/input_capture.dart';
import 'package:lotti/features/agents/service/soul_document_service.dart';
import 'package:lotti/features/agents/sync/agent_concurrent_resolver.dart';
import 'package:lotti/features/agents/sync/agent_input_capture_service.dart';
import 'package:lotti/features/agents/tools/project_tool_definitions.dart';
import 'package:lotti/features/agents/wake/project_update_slots.dart';
import 'package:lotti/features/agents/workflow/agent_prompt_cache_key.dart';
import 'package:lotti/features/agents/workflow/episode_paragraph.dart';
import 'package:lotti/features/agents/workflow/project_agent_context_builder.dart';
import 'package:lotti/features/agents/workflow/project_agent_strategy.dart';
import 'package:lotti/features/agents/workflow/project_agent_workflow.dart';
import 'package:lotti/features/agents/workflow/wake_result.dart';
import 'package:lotti/features/ai/conversation/conversation_repository.dart';
import 'package:lotti/features/ai/model/inference_usage.dart';
import 'package:lotti/features/ai/repository/cloud_inference_wrapper.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/entity_factories.dart';
import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../../ai_consumption/test_utils.dart';
import '../test_utils.dart';
import 'task_agent_workflow_test_helpers.dart';

void main() {
  late MockAgentRepository mockAgentRepository;
  late MockAgentSyncService mockSyncService;
  late MockConversationRepository mockConversationRepository;
  late MockAiConfigRepository mockAiConfigRepository;
  late MockCloudInferenceRepository mockCloudInferenceRepository;
  late MockConversationManager mockConversationManager;
  late MockJournalRepository mockJournalRepository;
  late MockTaskProgressRepository mockTaskProgressRepository;
  late MockAgentTemplateService mockTemplateService;
  late ProjectAgentWorkflow workflow;

  const agentId = 'agent-001';
  const projectId = 'project-001';
  const runKey = 'run-key-001';
  const threadId = 'thread-001';

  final testAgentIdentity = makeTestIdentity(
    kind: 'project_agent',
    config: const AgentConfig(
      profileId: 'profile-001',
      automaticUpdatesEnabled: true,
    ),
  );

  final testAgentState = makeTestState(
    slots: const AgentSlots(activeProjectId: projectId),
  );

  final testAgentStateNoProject = makeTestState();

  final testTemplate = makeTestTemplate();
  final testTemplateVersion = makeTestTemplateVersion(
    directives: 'You are a project oversight agent.',
  );

  final geminiProvider = AiConfig.inferenceProvider(
    id: 'gemini-provider-001',
    baseUrl: 'https://generativelanguage.googleapis.com',
    apiKey: 'test-api-key',
    name: 'Gemini',
    createdAt: DateTime(2024),
    inferenceProviderType: InferenceProviderType.gemini,
  ) as AiConfigInferenceProvider;

  final testProfile = AiConfig.inferenceProfile(
    id: 'profile-001',
    name: 'Test Profile',
    createdAt: DateTime(2024),
    thinkingModelId: 'models/test-model-v1',
  ) as AiConfigInferenceProfile;

  final testModel = AiConfig.model(
    id: 'model-001',
    name: 'Test Model',
    providerModelId: 'models/test-model-v1',
    inferenceProviderId: 'gemini-provider-001',
    createdAt: DateTime(2024),
    inputModalities: const [Modality.text],
    outputModalities: const [Modality.text],
    isReasoningModel: true,
    supportsFunctionCalling: true,
    description: 'Test model',
  ) as AiConfigModel;

  /// Agents the workflow asked to arm their next update slot.
  final armedAgentIds = <String>[];

  /// Builds a [ProjectAgentWorkflow] wired to the suite's mocks, overriding
  /// only the collaborators a test swaps in — previously 13 copies of the
  /// 8-parameter construction.
  ProjectAgentWorkflow buildWorkflow({
    ConversationRepository? conversationRepository,
    AgentInputCaptureService? inputCaptureService,
    SoulDocumentService? soulDocumentService,
    DomainLogger? domainLogger,
    void Function(String agentId)? onPersistedStateChanged,
    Future<void> Function(String agentId)? armProjectUpdate,
  }) {
    return ProjectAgentWorkflow(
      agentRepository: mockAgentRepository,
      conversationRepository:
          conversationRepository ?? mockConversationRepository,
      aiConfigRepository: mockAiConfigRepository,
      cloudInferenceRepository: mockCloudInferenceRepository,
      journalRepository: mockJournalRepository,
      taskProgressRepository: mockTaskProgressRepository,
      syncService: mockSyncService,
      templateService: mockTemplateService,
      inputCaptureService: inputCaptureService,
      soulDocumentService: soulDocumentService,
      domainLogger: domainLogger ?? MockDomainLogger(),
      onPersistedStateChanged: onPersistedStateChanged,
      armProjectUpdate:
          armProjectUpdate ?? (agentId) async => armedAgentIds.add(agentId),
    );
  }

  /// Makes the next conversation write a report, as a model run would.
  void respondWithReport() {
    mockConversationRepository.sendMessageDelegate =
        ({
          required conversationId,
          required message,
          required model,
          required provider,
          required inferenceRepo,
          tools,
          toolChoice,
          temperature = 0.7,
          strategy,
        }) async {
          if (strategy == null) return null;
          final manager = mockConversationRepository.getConversation(
            conversationId,
          )!;
          when(
            () => manager.addToolResponse(
              toolCallId: any(named: 'toolCallId'),
              response: any(named: 'response'),
            ),
          ).thenReturn(null);
          await strategy.processToolCalls(
            toolCalls: [
              ToolCall(
                id: 'call-report',
                type: 'function',
                function: FunctionCall(
                  name: ProjectAgentToolNames.updateProjectReport,
                  arguments: jsonEncode({
                    'markdown': '# Status\nTwo tasks moved.',
                    'tldr': 'Two tasks moved.',
                    'one_liner': 'Two tasks moved.',
                    'health_band': 'on_track',
                    'health_rationale': 'Work is landing.',
                    'health_confidence': 0.8,
                    'episode': 'It took a week longer than planned.',
                  }),
                ),
              ),
            ],
            manager: manager,
          );
          return null;
        };
  }

  setUp(() async {
    armedAgentIds.clear();
    mockAgentRepository = MockAgentRepository();
    mockSyncService = MockAgentSyncService();
    mockConversationManager = MockConversationManager();
    mockConversationRepository = MockConversationRepository(
      mockConversationManager,
    );
    mockAiConfigRepository = MockAiConfigRepository();
    mockCloudInferenceRepository = MockCloudInferenceRepository();
    mockJournalRepository = MockJournalRepository();
    mockTaskProgressRepository = MockTaskProgressRepository();
    mockTemplateService = MockAgentTemplateService();

    registerAllFallbackValues();

    await setUpTestGetIt(
      additionalSetup: () {
        getIt.registerSingleton<PersistenceLogic>(MockPersistenceLogic());
      },
    );

    when(() => mockSyncService.repository).thenReturn(mockAgentRepository);
    when(
      () => mockTaskProgressRepository.getTimeSpentOnTasks(any()),
    ).thenAnswer((_) async => Duration.zero);
    when(
      () => mockAgentRepository.getEntitiesByAgentId(
        any(),
        type: AgentEntityTypes.projectRecommendationRun,
      ),
    ).thenAnswer((_) async => []);
    when(
      () => mockAgentRepository.getEntitiesByAgentId(
        any(),
        type: AgentEntityTypes.projectRecommendation,
      ),
    ).thenAnswer((_) async => []);
    when(
      () => mockAgentRepository.getPendingChangeSets(
        any(),
        taskId: any(named: 'taskId'),
      ),
    ).thenAnswer((_) async => []);
    when(
      () => mockAgentRepository.getProposalLedger(
        any(),
        taskId: any(named: 'taskId'),
        changeSetFetchLimit: any(named: 'changeSetFetchLimit'),
        resolvedLimit: any(named: 'resolvedLimit'),
      ),
    ).thenAnswer((_) async => const ProposalLedger.empty());
    when(() => mockSyncService.upsertEntity(any())).thenAnswer((_) async {});
    stubAppendMilestone(mockSyncService);
    stubReconciledAgentState(mockSyncService, mockAgentRepository);
    stubUpdateAgentState(mockSyncService, mockAgentRepository);
    when(
      () => mockAgentRepository.getEntity(agentId),
    ).thenAnswer((_) async => testAgentIdentity);

    // `_collectObservationPayloads` now batches via `getEntitiesByIds`.
    // Route the default stub through the per-id `getEntity` stubs so
    // existing tests that only stub `getEntity('payload-X')` keep
    // working without per-test duplication.
    when(
      () => mockAgentRepository.getEntitiesByIds(any()),
    ).thenAnswer((invocation) async {
      final ids = invocation.positionalArguments.first as Iterable<String>;
      final result = <String, AgentDomainEntity>{};
      for (final id in ids) {
        final entity = await mockAgentRepository.getEntity(id);
        if (entity != null) {
          result[id] = entity;
        }
      }
      return result;
    });

    when(
      () => mockAgentRepository.updateWakeRunTemplate(
        any(),
        any(),
        any(),
        resolvedModelId: any(named: 'resolvedModelId'),
        soulId: any(named: 'soulId'),
        soulVersionId: any(named: 'soulVersionId'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => mockAgentRepository.getLatestReport(any(), any()),
    ).thenAnswer((_) async => null);
    when(
      () => mockAgentRepository.getLinksToMultiple(
        any(),
        type: any(named: 'type'),
      ),
    ).thenAnswer((_) async => {});
    when(
      () => mockAgentRepository.getLatestReportsByAgentIds(any(), any()),
    ).thenAnswer((_) async => {});
    when(() => mockConversationManager.messages).thenReturn([]);

    workflow = buildWorkflow();
  });

  tearDown(tearDownTestGetIt);

  group('ProjectAgentWorkflow', () {
    group('early abort conditions', () {
      test('returns failure when agent state is null', () async {
        when(
          () => mockAgentRepository.getAgentState(agentId),
        ).thenAnswer((_) async => null);

        final result = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        expect(result.success, isFalse);
        expect(result.error, contains('No agent state'));
      });

      test('returns failure when no active project ID in slots', () async {
        final now = DateTime(2026, 3, 20, 10);
        final dueState = testAgentStateNoProject.copyWith(
          slots: testAgentStateNoProject.slots.copyWith(
            pendingProjectActivityAt: DateTime(2026, 3, 20, 9),
          ),
          scheduledWakeAt: DateTime(2026, 3, 20, 6),
        );
        when(
          () => mockAgentRepository.getAgentState(agentId),
        ).thenAnswer((_) async => dueState);

        final result = await withClock(Clock.fixed(now), () {
          return workflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );
        });

        expect(result.success, isFalse);
        expect(result.error, 'Project agent workflow failed (StateError)');
        final updatedState =
            verify(
                  () => mockSyncService.upsertEntity(captureAny()),
                ).captured.single
                as AgentStateEntity;
        expect(updatedState.consecutiveFailureCount, 1);
        // The report stays stale; its next update slot retries it.
        expect(armedAgentIds, [agentId]);
      });

      test('returns failure when project entity not found', () async {
        final now = DateTime(2026, 3, 20, 10);
        final dueState = testAgentState.copyWith(
          slots: testAgentState.slots.copyWith(
            pendingProjectActivityAt: DateTime(2026, 3, 20, 9),
          ),
          scheduledWakeAt: DateTime(2026, 3, 20, 6),
        );
        when(
          () => mockAgentRepository.getAgentState(agentId),
        ).thenAnswer((_) async => dueState);
        when(
          () => mockJournalRepository.getJournalEntityById(projectId),
        ).thenAnswer((_) async => null);

        final result = await withClock(Clock.fixed(now), () {
          return workflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );
        });

        expect(result.success, isFalse);
        expect(result.error, 'Project agent workflow failed (StateError)');
        final updatedState =
            verify(
                  () => mockSyncService.upsertEntity(captureAny()),
                ).captured.single
                as AgentStateEntity;
        // The failure is counted and the activity kept: the report stays
        // stale and its next update slot retries it.
        expect(updatedState.consecutiveFailureCount, 1);
        expect(
          updatedState.slots.pendingProjectActivityAt,
          DateTime(2026, 3, 20, 9),
        );
        expect(updatedState.reportFreshAt, isNull);
        expect(armedAgentIds, [agentId]);
      });

      test('returns failure when no template resolved', () async {
        final now = DateTime(2026, 3, 20, 10);
        final dueState = testAgentState.copyWith(
          slots: testAgentState.slots.copyWith(
            pendingProjectActivityAt: DateTime(2026, 3, 20, 9),
          ),
          scheduledWakeAt: DateTime(2026, 3, 20, 6),
        );
        when(
          () => mockAgentRepository.getAgentState(agentId),
        ).thenAnswer((_) async => dueState);
        when(
          () => mockJournalRepository.getJournalEntityById(projectId),
        ).thenAnswer((_) async => _fakeProjectEntity());
        when(
          () => mockAgentRepository.getLatestReport(agentId, 'current'),
        ).thenAnswer((_) async => null);
        when(
          () => mockAgentRepository.getMessagesByKind(
            agentId,
            AgentMessageKind.observation,
            limit: projectObservationLookback,
          ),
        ).thenAnswer((_) async => []);
        when(
          () => mockTemplateService.getTemplateForAgent(agentId),
        ).thenAnswer((_) async => null);

        final result = await withClock(Clock.fixed(now), () {
          return workflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );
        });

        expect(result.success, isFalse);
        expect(result.error, 'Project agent workflow failed (StateError)');
        final updatedState =
            verify(
                  () => mockSyncService.upsertEntity(captureAny()),
                ).captured.single
                as AgentStateEntity;
        // The failure is counted and the activity kept: the report stays
        // stale and its next update slot retries it.
        expect(updatedState.consecutiveFailureCount, 1);
        expect(
          updatedState.slots.pendingProjectActivityAt,
          DateTime(2026, 3, 20, 9),
        );
        expect(updatedState.reportFreshAt, isNull);
        expect(armedAgentIds, [agentId]);
      });

      test('returns failure when profile resolution fails', () async {
        when(
          () => mockAgentRepository.getAgentState(agentId),
        ).thenAnswer((_) async => testAgentState);
        when(
          () => mockJournalRepository.getJournalEntityById(projectId),
        ).thenAnswer((_) async => _fakeProjectEntity());
        when(
          () => mockAgentRepository.getLatestReport(agentId, 'current'),
        ).thenAnswer((_) async => null);
        when(
          () => mockAgentRepository.getMessagesByKind(
            agentId,
            AgentMessageKind.observation,
            limit: projectObservationLookback,
          ),
        ).thenAnswer((_) async => []);
        when(
          () => mockTemplateService.getTemplateForAgent(agentId),
        ).thenAnswer((_) async => testTemplate);
        when(
          () => mockTemplateService.getActiveVersion(testTemplate.id),
        ).thenAnswer((_) async => testTemplateVersion);
        // Profile found but provider resolution fails (no API key).
        when(
          () => mockAiConfigRepository.getConfigById('profile-001'),
        ).thenAnswer((_) async => testProfile);
        when(
          () => mockAiConfigRepository.getConfigsByType(AiConfigType.model),
        ).thenAnswer((_) async => [testModel]);
        when(
          () => mockAiConfigRepository.getConfigById('gemini-provider-001'),
        ).thenAnswer((_) async => null);

        final result = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        expect(result.success, isFalse);
        expect(result.error, 'Project agent workflow failed (StateError)');
      });
    });

    group('successful execution', () {
      setUp(() {
        when(
          () => mockAgentRepository.getAgentState(agentId),
        ).thenAnswer((_) async => testAgentState);
        when(
          () => mockJournalRepository.getJournalEntityById(projectId),
        ).thenAnswer((_) async => _fakeProjectEntity());
        when(
          () => mockAgentRepository.getLatestReport(agentId, 'current'),
        ).thenAnswer((_) async => null);
        when(
          () => mockAgentRepository.getMessagesByKind(
            agentId,
            AgentMessageKind.observation,
            limit: projectObservationLookback,
          ),
        ).thenAnswer((_) async => []);
        when(
          () => mockTemplateService.getTemplateForAgent(agentId),
        ).thenAnswer((_) async => testTemplate);
        when(
          () => mockTemplateService.getActiveVersion(testTemplate.id),
        ).thenAnswer((_) async => testTemplateVersion);
        when(
          () => mockAiConfigRepository.getConfigById('profile-001'),
        ).thenAnswer((_) async => testProfile);
        when(
          () => mockAiConfigRepository.getConfigById('model-001'),
        ).thenAnswer((_) async => testModel);
        when(
          () => mockAiConfigRepository.getConfigById('gemini-provider-001'),
        ).thenAnswer((_) async => geminiProvider);
        when(
          () => mockAiConfigRepository.getConfigsByType(AiConfigType.model),
        ).thenAnswer((_) async => [testModel]);
        when(
          () => mockAgentRepository.getReportHead(agentId, 'current'),
        ).thenAnswer((_) async => null);
        when(
          () => mockJournalRepository.getLinkedEntities(
            linkedTo: projectId,
          ),
        ).thenAnswer((_) async => []);
      });

      test(
        'keeps the Mistral key across project wakes and trigger changes',
        () async {
          mockConversationRepository.maxDelegateCalls = 2;
          respondWithReport();
          final mistral = geminiProvider.copyWith(
            inferenceProviderType: InferenceProviderType.mistral,
          );
          when(() => mockAiConfigRepository.getConfigById(mistral.id))
              .thenAnswer((_) async => mistral);
          for (final suffix in ['first', 'second']) {
            final result = await workflow.execute(
              agentIdentity: testAgentIdentity,
              runKey: '$runKey-$suffix',
              triggerTokens: {'entity-$suffix'},
              threadId: '$threadId-$suffix',
            );
            expect(result.success, isTrue, reason: result.error);
          }
          final keys = mockConversationRepository.inferenceRepos
              .cast<CloudInferenceWrapper>()
              .map((repo) => repo.promptCacheKey);
          final expected = await agentPromptCacheKey(
            localHost: mockSyncService.localHost,
            provider: mistral,
            profileId: testProfile.id,
            agentId: agentId,
          );
          expect(expected, isNotNull);
          expect(keys, [expected, expected]);
        },
      );

      test(
        'passes consumption owner ids to sendMessage when an '
        'AiInteractionCapture is registered',
        () async {
          final attribution = AiInteractionCaptureTestBench.create()
            ..register()
            ..seedAgentWake(
              wakeRunKey: runKey,
              agentId: agentId,
              taskId: projectId,
              categoryId: 'cat-project-001',
            );
          // The project's own category is what consumption is attributed to.
          final project = _fakeProjectEntity();
          when(
            () => mockJournalRepository.getJournalEntityById(projectId),
          ).thenAnswer(
            (_) async => project.copyWith(
              meta: project.meta.copyWith(categoryId: 'cat-project-001'),
            ),
          );

          final result = await workflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );

          expect(result.success, isTrue);
          expect(mockConversationRepository.lastConsumptionAgentId, agentId);
          expect(mockConversationRepository.lastConsumptionTaskId, projectId);
          expect(
            mockConversationRepository.lastConsumptionCategoryId,
            'cat-project-001',
          );
          expect(mockConversationRepository.lastConsumptionWakeRunKey, runKey);
          expect(mockConversationRepository.lastConsumptionThreadId, threadId);
          verify(
            () => attribution.service.prepareCompletion(
              attributionId: any(named: 'attributionId'),
              outputs: const [],
              status: AiWorkStatus.partial,
              errorCode: 'output_carrier_unavailable',
            ),
          ).called(1);
          verify(() => attribution.service.finalize(any())).called(1);
        },
      );

      test(
        'captures project-linked journal entries into the agent log',
        () async {
          final note = JournalEntity.journalEntry(
            meta: Metadata(
              id: 'note-1',
              createdAt: DateTime(2024, 5),
              updatedAt: DateTime(2024, 5),
              dateFrom: DateTime(2024, 5),
              dateTo: DateTime(2024, 5),
            ),
            entryText: const EntryText(plainText: 'project kickoff note'),
          );
          when(
            () => mockJournalRepository.getLinkedEntities(linkedTo: projectId),
          ).thenAnswer((_) async => [note]);

          final recorder = _RecordingCaptureService();
          final capturingWorkflow = buildWorkflow(
            inputCaptureService: recorder,
          );

          final result = await capturingWorkflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );

          expect(result.success, isTrue);
          expect(recorder.callCount, 1);
          expect(recorder.sources, hasLength(1));
          expect(
            recorder.sources.single.content['text'],
            'project kickoff note',
          );
        },
      );

      test(
        'a private entry stays out of a project that is not private',
        () async {
          JournalEntity note(String id, {required bool private}) =>
              JournalEntity.journalEntry(
                meta: Metadata(
                  id: id,
                  createdAt: DateTime(2024, 5),
                  updatedAt: DateTime(2024, 5),
                  dateFrom: DateTime(2024, 5),
                  dateTo: DateTime(2024, 5),
                  private: private,
                ),
                entryText: EntryText(plainText: id),
              );
          when(
            () => mockJournalRepository.getLinkedEntities(linkedTo: projectId),
          ).thenAnswer(
            (_) async => [
              note('open', private: false),
              note('hidden', private: true),
            ],
          );

          Future<List<Object?>> captured(JournalEntity project) async {
            when(
              () => mockJournalRepository.getJournalEntityById(projectId),
            ).thenAnswer((_) async => project);
            final recorder = _RecordingCaptureService();
            await buildWorkflow(inputCaptureService: recorder).execute(
              agentIdentity: testAgentIdentity,
              runKey: runKey,
              triggerTokens: {'entity-a'},
              threadId: threadId,
            );
            return [
              for (final source in recorder.sources) source.content['text'],
            ];
          }

          final project = _fakeProjectEntity();
          expect(await captured(project), ['open']);
          expect(
            await captured(
              project.copyWith(meta: project.meta.copyWith(private: true)),
            ),
            unorderedEquals(['open', 'hidden']),
          );
        },
      );

      test(
        'captures a linked image with its AI analysis, as the task agent '
        'does',
        () async {
          final image = TestImageFactory.create(
            id: 'img-1',
            dateFrom: DateTime(2026, 10, 31, 9),
          );
          final analysis = TestAiResponseFactory.create(
            id: 'resp-1',
            model: 'mistral-small',
            response: 'Two leopard seals by the east ledge.',
            dateFrom: DateTime(2026, 10, 31, 9, 5),
          );
          when(
            () => mockJournalRepository.getLinkedEntities(linkedTo: projectId),
          ).thenAnswer((_) async => [image]);
          when(
            () => mockJournalRepository.getBulkLinkedEntities({'img-1'}),
          ).thenAnswer(
            (_) async => {
              'img-1': [analysis],
            },
          );

          final recorder = _RecordingCaptureService();
          final result =
              await buildWorkflow(
                inputCaptureService: recorder,
              ).execute(
                agentIdentity: testAgentIdentity,
                runKey: runKey,
                triggerTokens: {'entity-a'},
                threadId: threadId,
              );

          expect(result.success, isTrue);
          final analysisSource = recorder.sources.singleWhere(
            (s) => s.content['entryType'] == 'image_analysis',
          );
          expect(
            analysisSource.content['text'],
            'Two leopard seals by the east ledge.',
          );
          expect(analysisSource.content['refersTo'], 'img-1');

          // A private one of a photo that is not stays out of a shared project.
          when(
            () => mockJournalRepository.getBulkLinkedEntities({'img-1'}),
          ).thenAnswer(
            (_) async => {
              'img-1': [
                analysis.copyWith(meta: analysis.meta.copyWith(private: true)),
              ],
            },
          );
          for (final private in [false, true]) {
            final project = _fakeProjectEntity();
            when(
              () => mockJournalRepository.getJournalEntityById(projectId),
            ).thenAnswer(
              (_) async => project.copyWith(
                meta: project.meta.copyWith(private: private),
              ),
            );
            final recorder = _RecordingCaptureService();
            await buildWorkflow(inputCaptureService: recorder).execute(
              agentIdentity: testAgentIdentity,
              runKey: runKey,
              triggerTokens: {'entity-a'},
              threadId: threadId,
            );
            expect(
              [for (final it in recorder.sources) it.content['entryType']],
              private ? contains('image_analysis') : ['image'],
            );
          }
        },
      );

      test(
        'captures nothing when the image analyses cannot be read — a '
        'snapshot without them would retract them from the log',
        () async {
          final image = TestImageFactory.create(
            id: 'img-1',
            dateFrom: DateTime(2026, 10, 31, 9),
          );
          when(
            () => mockJournalRepository.getLinkedEntities(linkedTo: projectId),
          ).thenAnswer((_) async => [image]);
          when(
            () => mockJournalRepository.getBulkLinkedEntities({'img-1'}),
          ).thenThrow(StateError('journal busy'));

          final recorder = _RecordingCaptureService();
          final result =
              await buildWorkflow(
                inputCaptureService: recorder,
              ).execute(
                agentIdentity: testAgentIdentity,
                runKey: runKey,
                triggerTokens: {'entity-a'},
                threadId: threadId,
              );

          expect(result.success, isTrue);
          expect(recorder.callCount, 0);
        },
      );

      test(
        "without the log, the prompt lists the project's own entries",
        () async {
          final note = JournalEntity.journalEntry(
            meta: Metadata(
              id: 'note-1',
              createdAt: DateTime(2024, 5),
              updatedAt: DateTime(2024, 5),
              dateFrom: DateTime(2024, 5),
              dateTo: DateTime(2024, 5),
            ),
            entryText: const EntryText(plainText: 'project kickoff note'),
          );
          when(
            () => mockJournalRepository.getLinkedEntities(linkedTo: projectId),
          ).thenAnswer((_) async => [note]);
          final sentMessages = <String>[];
          final sendCapturingRepo =
              MockConversationRepository(
                  mockConversationManager,
                )
                ..sendMessageDelegate =
                    ({
                      required conversationId,
                      required message,
                      required model,
                      required provider,
                      required inferenceRepo,
                      tools,
                      toolChoice,
                      temperature = 0.7,
                      strategy,
                    }) async {
                      sentMessages.add(message);
                      return null;
                    };

          // No capture service: the compacted log is not used.
          final result =
              await buildWorkflow(
                conversationRepository: sendCapturingRepo,
              ).execute(
                agentIdentity: testAgentIdentity,
                runKey: runKey,
                triggerTokens: {'entity-a'},
                threadId: threadId,
              );

          expect(result.success, isTrue);
          expect(sentMessages.first, contains('## Project Entries'));
          expect(sentMessages.first, contains('project kickoff note'));
        },
      );

      test(
        'continues the wake when capture input loading throws',
        () async {
          // Capture is an optimization: a failed linked-entity load is
          // absorbed and the wake proceeds on the legacy context.
          when(
            () => mockJournalRepository.getLinkedEntities(linkedTo: projectId),
          ).thenThrow(StateError('journal unavailable'));

          final recorder = _RecordingCaptureService();
          final capturingWorkflow = buildWorkflow(
            inputCaptureService: recorder,
          );

          final result = await capturingWorkflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );

          expect(result.success, isTrue);
          expect(recorder.callCount, 0);
        },
      );

      test(
        'read-flips to ## Project Log and drops the observations section',
        () async {
          const tailContent = {
            'entryType': 'text',
            'text': 'captured project note',
          };
          final tailDigest = ContentDigest.of(tailContent);
          when(
            () => mockSyncService.repository,
          ).thenReturn(mockAgentRepository);
          when(
            () => mockAgentRepository.getMessagesByKind(
              agentId,
              AgentMessageKind.system,
            ),
          ).thenAnswer((_) async => []);
          when(
            () => mockAgentRepository.getMessagesByKind(
              agentId,
              AgentMessageKind.summary,
            ),
          ).thenAnswer((_) async => []);
          when(() => mockAgentRepository.getLinksFrom(agentId)).thenAnswer(
            (_) async => [
              AgentLink.messagePayload(
                id: 'pl-1',
                fromId: agentId,
                toId: tailDigest,
                createdAt: DateTime(2024, 6, 2),
                updatedAt: DateTime(2024, 6, 2),
                vectorClock: null,
                contentEntryId: 'e1',
                sourceCreatedAt: DateTime(2024, 6),
              ),
            ],
          );
          when(() => mockAgentRepository.getEntity(tailDigest)).thenAnswer(
            (_) async => AgentDomainEntity.agentMessagePayload(
              id: tailDigest,
              agentId: agentId,
              createdAt: DateTime(2024, 6, 2),
              vectorClock: null,
              content: tailContent,
            ),
          );
          // Observations exist — but with the read flipped they belong to the
          // event tail, so the separate section must NOT render.
          final obs = AgentDomainEntity.agentMessage(
            id: 'obs-1',
            agentId: agentId,
            threadId: 'old-thread',
            kind: AgentMessageKind.observation,
            createdAt: DateTime(2024, 6),
            vectorClock: null,
            contentEntryId: 'obs-payload-1',
            metadata: const AgentMessageMetadata(),
          );
          // Read twice: the wake's recall (bounded) and the log compactor
          // (every observation).
          when(
            () => mockAgentRepository.getMessagesByKind(
              agentId,
              AgentMessageKind.observation,
              limit: projectObservationLookback,
            ),
          ).thenAnswer((_) async => [obs as AgentMessageEntity]);
          when(
            () => mockAgentRepository.getMessagesByKind(
              agentId,
              AgentMessageKind.observation,
            ),
          ).thenAnswer((_) async => [obs as AgentMessageEntity]);
          when(() => mockAgentRepository.getEntity('obs-payload-1')).thenAnswer(
            (_) async => AgentDomainEntity.agentMessagePayload(
              id: 'obs-payload-1',
              agentId: agentId,
              createdAt: DateTime(2024, 6),
              vectorClock: null,
              content: const {'text': 'a private project observation'},
            ),
          );

          final sentMessages = <String>[];
          final retracts = <(bool, bool)>[];
          final sendCapturingRepo =
              MockConversationRepository(
                  mockConversationManager,
                )
                ..sendMessageDelegate =
                    ({
                      required conversationId,
                      required message,
                      required model,
                      required provider,
                      required inferenceRepo,
                      tools,
                      toolChoice,
                      temperature = 0.7,
                      strategy,
                    }) async {
                      sentMessages.add(message);
                      final canRetract = tools!.any(
                        (tool) =>
                            tool.function.name ==
                            ProjectAgentToolNames.retractSuggestions,
                      );
                      final service =
                          (strategy! as ProjectAgentStrategy).retractionService;
                      retracts.add((canRetract, service != null));
                      return null;
                    };

          final compactedWorkflow = buildWorkflow(
            conversationRepository: sendCapturingRepo,
            inputCaptureService: _RecordingCaptureService(),
          );

          final result = await compactedWorkflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );
          expect(result.success, isTrue);

          final userText = sentMessages.first;

          expect(userText, contains('## Project Log'));
          expect(userText, contains('captured project note'));
          // Observations ride the event tail, not a separate section.
          expect(
            userText,
            contains('(id: obs-1, observation) a private project observation'),
          );
          expect(userText, isNot(contains('## Recent Observations')));
          // Prefix-cache ordering: the append-only log precedes mutable state.
          expect(
            userText.indexOf('## Project Log'),
            lessThan(userText.indexOf('## Project Context')),
          );

          // The PERSISTED prompt is a v2 record: the derivable log block is
          // omitted; only the non-derivable halves plus the marker survive.
          final captured = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured;
          final record = captured
              .whereType<AgentMessagePayloadEntity>()
              .map((p) => p.content)
              .firstWhere((c) => c['promptFormat'] == 'v2');
          expect(record['head'], endsWith('## Project Log\n'));
          expect(record['tail']! as String, contains('## Project Context'));
          expect(record['head'], isNot(contains('captured project note')));
          expect(record['tail'], isNot(contains('captured project note')));

          // A finished project is told from its log too, but not when a
          // private entry may be in there that others are not to read.
          when(
            () => mockAgentRepository.getLatestReport(agentId, 'current'),
          ).thenAnswer(
            (_) async => AgentDomainEntity.agentReport(
              id: 'before',
              agentId: agentId,
              scope: AgentReportScopes.current,
              createdAt: DateTime(2026, 5, 20),
              vectorClock: null,
              content: 'the report before',
              episode: 'A Friday in May.',
            ) as AgentReportEntity,
          );
          const proposal = ChangeItem(
            toolName: ProjectAgentToolNames.createTask,
            args: {'title': 'Ask Pip'},
            humanSummary: 'an open proposal',
          );
          when(
            () => mockAgentRepository.getProposalLedger(
              any(),
              taskId: any(named: 'taskId'),
              changeSetFetchLimit: any(named: 'changeSetFetchLimit'),
              resolvedLimit: any(named: 'resolvedLimit'),
            ),
          ).thenAnswer(
            (_) async => ProposalLedger(
              open: [
                LedgerEntry(
                  changeSetId: 'set',
                  itemIndex: 0,
                  toolName: proposal.toolName,
                  args: proposal.args,
                  humanSummary: proposal.humanSummary,
                  fingerprint: ChangeItem.fingerprint(proposal),
                  status: ChangeItemStatus.pending,
                  createdAt: DateTime(2024, 6, 3),
                ),
              ],
              resolved: const [],
            ),
          );
          Future<String> told({
            required bool private,
            bool finished = true,
            bool readable = true,
            bool projectPrivate = false,
            Map<String, JournalEntity? Function(JournalEntity)> changed =
                const {},
            bool takenOff = false,
          }) async {
            final project = _fakeProjectEntity() as ProjectEntry;
            when(
              () => mockJournalRepository.getJournalEntityById(projectId),
            ).thenAnswer(
              (_) async => project.copyWith(
                meta: project.meta.copyWith(private: projectPrivate),
                data: project.data.copyWith(
                  status: finished
                      ? ProjectStatus.completed(
                          id: 'done',
                          createdAt: DateTime(2024, 7),
                          utcOffset: 0,
                        )
                      : project.data.status,
                ),
              ),
            );
            Metadata meta(String id, {bool private = false}) =>
                project.meta.copyWith(id: id, private: private);
            final stored = <String, JournalEntity>{
              for (final entry in <JournalEntity>[
                project.copyWith(meta: meta('note', private: private)),
                // The log has it from an entry that is not linked any more.
                project.copyWith(meta: meta('e1')),
                Task(
                  meta: meta('rocket'),
                  data: TaskData(
                    title: 'Rocket',
                    status: TaskStatus.open(
                      id: 's',
                      createdAt: DateTime(2024, 6),
                      utcOffset: 0,
                    ),
                    dateFrom: DateTime(2024, 6),
                    dateTo: DateTime(2024, 6),
                    statusHistory: const [],
                  ),
                ),
                for (final id in ['choir', 'gala'])
                  JournalEntity.event(
                    meta: meta(id),
                    data: EventData(
                      title: id,
                      status: EventStatus.completed,
                      stars: 0,
                    ),
                  ),
                // Notes of a task are not told to the agent.
                JournalEntity.journalEntry(
                  meta: meta('jotting', private: true),
                ),
                project.copyWith(meta: meta('pip')),
                project.copyWith(meta: meta('flaps')),
              ])
                entry.id: ?(changed[entry.id] ?? (it) => it)(entry),
            };
            when(
              () => mockJournalRepository
                  .getJournalEntitiesByIdsIncludingDeleted(any()),
            ).thenAnswer((it) async {
              if (!readable) throw StateError('journal unavailable');
              return [
                for (final id in it.positionalArguments.single as Set<String>)
                  ?stored[id],
              ];
            });
            final links = [
              for (final (from, to, type) in [
                (projectId, 'note', EntryLinkType.basic),
                (projectId, 'rocket', EntryLinkType.project),
                ('choir', 'rocket', EntryLinkType.basic),
                ('rocket', 'jotting', EntryLinkType.basic),
                ('pip', 'choir', EntryLinkType.relationship),
                // An event of the project itself, from the other side.
                ('gala', projectId, EntryLinkType.basic),
                ('flaps', 'gala', EntryLinkType.relationship),
              ])
                type.buildLink(
                  id: '$from-$to',
                  fromId: from,
                  toId: to,
                  createdAt: DateTime(2024, 6),
                  updatedAt: DateTime(2024, 6),
                  vectorClock: null,
                  deletedAt: takenOff ? DateTime(2024, 7) : null,
                ),
            ];
            when(
              () => mockJournalRepository.getLinksIncludingRemoved(any()),
            ).thenAnswer((it) async {
              final ids = it.positionalArguments.single as Set<String>;
              return [
                for (final link in links)
                  if (ids.contains(link.fromId) || ids.contains(link.toId))
                    link,
              ];
            });
            sendCapturingRepo.maxDelegateCalls++;
            sentMessages.clear();
            final result = await compactedWorkflow.execute(
              agentIdentity: testAgentIdentity,
              runKey: runKey,
              triggerTokens: {'entity-a'},
              threadId: threadId,
            );
            expect(result.success, isTrue);
            return sentMessages.first;
          }

          final past = allOf(
            contains('captured project note'),
            contains('a private project observation'),
            contains('the report before'),
            contains('an open proposal'),
          );
          final nothing = allOf(
            isNot(contains('captured project note')),
            isNot(contains('a private project observation')),
            isNot(contains('the report before')),
            isNot(contains('an open proposal')),
          );
          expect(await told(private: false), past);
          expect(retracts.last, (true, true));
          expect(await told(private: true), nothing);
          // To take one back would quote it.
          expect(retracts.last, (false, false));
          expect(await told(private: false, readable: false), nothing);
          JournalEntity hidden(JournalEntity it) =>
              it.copyWith(meta: it.meta.copyWith(private: true));
          JournalEntity deleted(JournalEntity it) => it.copyWith(
            meta: it.meta.copyWith(deletedAt: DateTime(2024, 7)),
          );
          for (final id in [
            'e1',
            'note',
            'rocket',
            'choir',
            'pip',
            'gala',
            'flaps',
          ]) {
            for (final takenOff in [false, true]) {
              for (final (reason, change, expected) in [
                ('private', hidden, nothing),
                ('deleted', deleted, past),
                // Nothing says any more what it was.
                (
                  'purged',
                  (JournalEntity it) => it.toPurgedTombstone(DateTime(2024, 7)),
                  nothing,
                ),
                ('missing', (JournalEntity it) => null, nothing),
              ]) {
                expect(
                  await told(
                    private: false,
                    changed: {id: change},
                    takenOff: takenOff,
                  ),
                  expected,
                  reason: '$id is $reason, taken off: $takenOff',
                );
              }
            }
          }
          // What is deleted still leads to those who were there.
          expect(
            await told(
              private: false,
              changed: {'rocket': deleted, 'choir': deleted, 'pip': hidden},
            ),
            nothing,
          );
          expect(await told(private: true, projectPrivate: true), past);
          expect(await told(private: true, finished: false), past);
        },
      );

      for (final (reported, answered) in [
        (true, true),
        (true, false),
        (false, false),
      ]) {
        test(
          reported
              ? 'a report without its episode is asked for it once, and kept when that '
                    '${answered ? 'brings none' : 'fails'}'
              : 'a provider that fails before a report fails the wake',
          () async {
            final project = _fakeProjectEntity() as ProjectEntry;
            when(
              () => mockJournalRepository.getJournalEntityById(projectId),
            ).thenAnswer(
              (_) async => project.copyWith(
                data: project.data.copyWith(
                  status: ProjectStatus.completed(
                    id: 'done',
                    createdAt: DateTime(2024, 7),
                    utcOffset: 0,
                  ),
                ),
              ),
            );
            when(
              () => mockAgentRepository.getLatestReport(agentId, 'current'),
            ).thenAnswer(
              (_) async => AgentDomainEntity.agentReport(
                id: 'before',
                agentId: agentId,
                scope: AgentReportScopes.current,
                createdAt: DateTime(2026, 5, 20),
                vectorClock: null,
                content: 'the report before',
                episode: 'A Friday in May.',
              ) as AgentReportEntity,
            );
            final requests = <(String, String)>[];
            mockConversationRepository
              ..maxDelegateCalls = 2
              ..sendMessageDelegate =
                  ({
                    required conversationId,
                    required message,
                    required model,
                    required provider,
                    required inferenceRepo,
                    tools,
                    toolChoice,
                    temperature = 0.7,
                    strategy,
                  }) async {
                    requests.add((
                      message,
                      [for (final it in tools!) it.function.name].join(' '),
                    ));
                    if (!reported || requests.length > 1 && !answered) {
                      throw StateError('provider away');
                    }
                    await strategy!.processToolCalls(
                      toolCalls: [
                        ToolCall(
                          id: 'report',
                          type: 'function',
                          function: FunctionCall(
                            name: ProjectAgentToolNames.updateProjectReport,
                            arguments: jsonEncode(const {
                              'markdown': 'New.',
                              'tldr': 'b',
                              'health_band': 'on_track',
                              'health_rationale': 'c',
                            }),
                          ),
                        ),
                      ],
                      manager: mockConversationManager,
                    );

                    return const InferenceUsage(
                      inputTokens: 5,
                      outputTokens: 2,
                    );
                  };

            final result = await workflow.execute(
              agentIdentity: testAgentIdentity,
              runKey: runKey,
              triggerTokens: {'entity-a'},
              threadId: threadId,
            );
            expect(result.success, reported);
            final saved = verify(
              () => mockSyncService.upsertEntity(captureAny()),
            ).captured;
            final reports = saved.whereType<AgentReportEntity>();
            expect(
              [for (final it in reports) (it.content, it.episode)],
              [if (reported) ('New.', null)],
            );
            // The request has a turn of its own and the report tool alone.
            expect(mockConversationRepository.turnBudgets, [
              null,
              if (reported) 1,
            ]);
            if (reported) {
              expect(requests.last, (
                episodeMissingPrompt,
                ProjectAgentToolNames.updateProjectReport,
              ));
            }
            // What the report cost counts, whatever became of the request.
            expect(
              [
                for (final it in saved.whereType<WakeTokenUsageEntity>())
                  (it.inputTokens, it.outputTokens),
              ],
              [if (reported && answered) (10, 4) else if (reported) (5, 2)],
            );
          },
        );
      }

      test('completes successfully and persists state', () async {
        final result = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        expect(result.success, isTrue);

        // Verify conversation was cleaned up.
        expect(
          mockConversationRepository.deletedConversationIds,
          contains('test-conv-id'),
        );
      });

      test('persists user message and state update', () async {
        await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        // User message payload + user message + state update inside
        // transaction = at least 3 upsertEntity calls.
        verify(() => mockSyncService.upsertEntity(any())).called(
          greaterThanOrEqualTo(3),
        );
      });

      // ProjectWakeGovernor.tla, NoWorkWhenFresh: an "Update now" or a
      // peer's run freshened the report before the slot fired.
      test('an update slot over a fresh report runs no inference, captures '
          'nothing and writes nothing', () async {
        final freshState =
            makeTestState(
              slots: const AgentSlots(activeProjectId: projectId),
            ).copyWith(
              reportStaleAt: DateTime(2026, 3, 20, 5),
              reportFreshAt: DateTime(2026, 3, 20, 6),
            );
        when(
          () => mockAgentRepository.getAgentState(agentId),
        ).thenAnswer((_) async => freshState);
        when(
          () => mockAgentRepository.getLatestReport(agentId, 'current'),
        ).thenAnswer((_) async => makeTestReport());
        final recorder = _RecordingCaptureService();
        final capturingWorkflow = buildWorkflow(inputCaptureService: recorder);

        final result = await withClock(
          Clock.fixed(DateTime(2026, 3, 20, 7)),
          () => capturingWorkflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: const {ProjectUpdateSlots.triggerToken},
            threadId: threadId,
          ),
        );

        expect(result.success, isTrue);
        expect(result.reportUpdated, isFalse);
        expect(recorder.callCount, 0);
        verifyNever(() => mockSyncService.upsertEntity(any()));
        expect(mockConversationRepository.deletedConversationIds, isEmpty);
        expect(armedAgentIds, isEmpty);
      });

      test('an update slot over a stale report runs, stamps the report '
          'fresh as of its start and records a daily wake', () async {
        final testDate = DateTime(2026, 3, 20, 7);
        final staleState = makeTestState(
          slots: AgentSlots(
            activeProjectId: projectId,
            pendingProjectActivityAt: DateTime(2026, 3, 20, 5),
          ),
        ).copyWith(reportStaleAt: DateTime(2026, 3, 20, 5));
        when(
          () => mockAgentRepository.getAgentState(agentId),
        ).thenAnswer((_) async => staleState);
        when(
          () => mockAgentRepository.getLatestReport(agentId, 'current'),
        ).thenAnswer((_) async => makeTestReport());
        respondWithReport();

        await withClock(Clock.fixed(testDate), () async {
          await workflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: const {ProjectUpdateSlots.triggerToken},
            threadId: threadId,
          );
        });

        final updatedState = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured.whereType<AgentStateEntity>().last;
        expect(updatedState.reportFreshAt, testDate);
        expect(updatedState.isReportStale, isFalse);
        expect(updatedState.slots.lastDailyWakeAt, testDate);
        expect(updatedState.slots.pendingProjectActivityAt, isNull);
        expect(
          capturedMilestones(mockSyncService),
          unorderedEquals([
            AgentMilestone.wakeCompleted,
            AgentMilestone.dailyWakeCompleted,
          ]),
        );
        // Asked after the run; with the report fresh the cadence arms
        // nothing.
        expect(armedAgentIds, [agentId]);
      });

      // A run claims freshness as of its start, by maximum: an older stamp
      // moves up to it, a peer's run that started later keeps its own.
      for (final (label, freshAt, expected) in [
        (
          'an older',
          DateTime(2026, 3, 20, 6),
          DateTime(2026, 3, 20, 7),
        ),
        (
          "a peer's later",
          DateTime(2026, 3, 20, 7, 5),
          DateTime(2026, 3, 20, 7, 5),
        ),
      ]) {
        test('a written report advances $label freshness stamp by '
            'maximum', () async {
          final testDate = DateTime(2026, 3, 20, 7);
          final staleState =
              makeTestState(
                slots: const AgentSlots(activeProjectId: projectId),
              ).copyWith(
                reportStaleAt: DateTime(2026, 3, 20, 7, 10),
                reportFreshAt: freshAt,
              );
          when(
            () => mockAgentRepository.getAgentState(agentId),
          ).thenAnswer((_) async => staleState);
          when(
            () => mockAgentRepository.getLatestReport(agentId, 'current'),
          ).thenAnswer((_) async => makeTestReport());
          respondWithReport();

          await withClock(Clock.fixed(testDate), () async {
            await workflow.execute(
              agentIdentity: testAgentIdentity,
              runKey: runKey,
              triggerTokens: const {ProjectUpdateSlots.triggerToken},
              threadId: threadId,
            );
          });

          final updatedState = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured.whereType<AgentStateEntity>().last;
          expect(updatedState.reportFreshAt, expected);
        });
      }

      test('a slot run that cannot arm the next slot still succeeds', () async {
        // A missed arm delays the next update; it must not turn the run that
        // already happened into a failure.
        final staleState = makeTestState(
          slots: const AgentSlots(activeProjectId: projectId),
        ).copyWith(reportStaleAt: DateTime(2026, 3, 20, 5));
        when(
          () => mockAgentRepository.getAgentState(agentId),
        ).thenAnswer((_) async => staleState);
        when(
          () => mockAgentRepository.getLatestReport(agentId, 'current'),
        ).thenAnswer((_) async => makeTestReport());
        respondWithReport();
        final failingArm = buildWorkflow(
          armProjectUpdate: (_) async => throw StateError('database locked'),
        );

        final result = await withClock(
          Clock.fixed(DateTime(2026, 3, 20, 7)),
          () => failingArm.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: const {ProjectUpdateSlots.triggerToken},
            threadId: threadId,
          ),
        );

        expect(result.success, isTrue);
        // The run's own writes stand: the report is fresh as of its start.
        final updatedState = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured.whereType<AgentStateEntity>().last;
        expect(updatedState.reportFreshAt, DateTime(2026, 3, 20, 7));
      });

      test('a change during the run keeps the report stale and asks for the '
          'next slot', () async {
        final testDate = DateTime(2026, 3, 20, 7);
        final initialState = makeTestState(
          slots: AgentSlots(
            activeProjectId: projectId,
            pendingProjectActivityAt: DateTime(2026, 3, 20, 5),
          ),
        ).copyWith(reportStaleAt: DateTime(2026, 3, 20, 5));
        // A linked task changed after this run started reading.
        final newerState = initialState.copyWith(
          slots: initialState.slots.copyWith(
            pendingProjectActivityAt: DateTime(2026, 3, 20, 7, 1),
          ),
          reportStaleAt: DateTime(2026, 3, 20, 7, 1),
        );
        var stateRead = 0;
        when(
          () => mockAgentRepository.getAgentState(agentId),
        ).thenAnswer(
          (_) async => stateRead++ == 0 ? initialState : newerState,
        );
        respondWithReport();

        await withClock(Clock.fixed(testDate), () async {
          await workflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: const {'entity-a'},
            threadId: threadId,
          );
        });

        final updatedState = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured.whereType<AgentStateEntity>().last;
        expect(updatedState.reportFreshAt, testDate);
        expect(updatedState.isReportStale, isTrue);
        expect(
          updatedState.slots.pendingProjectActivityAt,
          DateTime(2026, 3, 20, 7, 1),
        );
        // Never a device-local deadline: the next update is a synced slot.
        expect(updatedState.scheduledWakeAt, isNull);
        expect(armedAgentIds, [agentId]);
      });

      test(
        'does not synthesize a fallback after an automation-off manual wake',
        () async {
          final testDate = DateTime(2026, 3, 20, 10);
          final newerActivityState = testAgentState.copyWith(
            slots: testAgentState.slots.copyWith(
              pendingProjectActivityAt: DateTime(2026, 3, 20, 10, 1),
            ),
          );
          var stateRead = 0;
          when(
            () => mockAgentRepository.getAgentState(agentId),
          ).thenAnswer(
            (_) async => stateRead++ == 0 ? testAgentState : newerActivityState,
          );
          final disabledIdentity = testAgentIdentity.copyWith(
            config: testAgentIdentity.config.copyWith(
              automaticUpdatesEnabled: false,
            ),
          );
          when(
            () => mockAgentRepository.getEntity(agentId),
          ).thenAnswer((_) async => disabledIdentity);

          await withClock(Clock.fixed(testDate), () async {
            await workflow.execute(
              agentIdentity: disabledIdentity,
              runKey: runKey,
              triggerTokens: {'manual'},
              threadId: threadId,
            );
          });

          final captured = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured;
          final updatedState = captured.whereType<AgentStateEntity>().last;
          expect(
            updatedState.slots.pendingProjectActivityAt,
            DateTime(2026, 3, 20, 10, 1),
          );
          expect(updatedState.scheduledWakeAt, isNull);
        },
      );

      test(
        'rechecks automation before retaining newer activity after a wake',
        () async {
          final testDate = DateTime(2026, 3, 20, 10);
          final newerActivityState = testAgentState.copyWith(
            slots: testAgentState.slots.copyWith(
              pendingProjectActivityAt: DateTime(2026, 3, 20, 10, 1),
            ),
          );
          var stateRead = 0;
          when(
            () => mockAgentRepository.getAgentState(agentId),
          ).thenAnswer(
            (_) async => stateRead++ == 0 ? testAgentState : newerActivityState,
          );
          when(
            () => mockAgentRepository.getEntity(agentId),
          ).thenAnswer(
            (_) async => testAgentIdentity.copyWith(
              config: testAgentIdentity.config.copyWith(
                automaticUpdatesEnabled: false,
              ),
            ),
          );

          await withClock(Clock.fixed(testDate), () async {
            await workflow.execute(
              agentIdentity: testAgentIdentity,
              runKey: runKey,
              triggerTokens: {'manual'},
              threadId: threadId,
            );
          });

          final captured = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured;
          final updatedState = captured.whereType<AgentStateEntity>().last;
          expect(updatedState.slots.pendingProjectActivityAt, isNotNull);
          expect(updatedState.scheduledWakeAt, isNull);
        },
      );

      test(
        'preserves a future explicit schedule when automation is off',
        () async {
          final testDate = DateTime(2026, 3, 20, 10);
          final explicitSchedule = DateTime(2026, 3, 20, 14);
          final newerActivityState = testAgentState.copyWith(
            slots: testAgentState.slots.copyWith(
              pendingProjectActivityAt: DateTime(2026, 3, 20, 10, 1),
            ),
            scheduledWakeAt: explicitSchedule,
          );
          var stateRead = 0;
          when(
            () => mockAgentRepository.getAgentState(agentId),
          ).thenAnswer(
            (_) async => stateRead++ == 0 ? testAgentState : newerActivityState,
          );
          final disabledIdentity = testAgentIdentity.copyWith(
            config: testAgentIdentity.config.copyWith(
              automaticUpdatesEnabled: false,
            ),
          );
          when(
            () => mockAgentRepository.getEntity(agentId),
          ).thenAnswer((_) async => disabledIdentity);

          await withClock(Clock.fixed(testDate), () async {
            await workflow.execute(
              agentIdentity: disabledIdentity,
              runKey: runKey,
              triggerTokens: {'manual'},
              threadId: threadId,
            );
          });

          final captured = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured;
          final updatedState = captured.whereType<AgentStateEntity>().last;
          expect(updatedState.scheduledWakeAt, explicitSchedule);
        },
      );

      test('records template provenance on wake run', () async {
        await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        verify(
          () => mockAgentRepository.updateWakeRunTemplate(
            runKey,
            testTemplate.id,
            testTemplateVersion.id,
            resolvedModelId: 'models/test-model-v1',
            soulId: any(named: 'soulId'),
            soulVersionId: any(named: 'soulVersionId'),
          ),
        ).called(1);
      });

      test(
        'system prompt separates personality from skills when soul assigned',
        () async {
          final splitVersion = makeTestTemplateVersion(
            generalDirective: 'Monitor project health.',
          );
          when(
            () => mockTemplateService.getActiveVersion(testTemplate.id),
          ).thenAnswer((_) async => splitVersion);

          final mockSoulService = MockSoulDocumentService();
          final soulVersion = makeTestSoulDocumentVersion(
            voiceDirective: 'Be calm and methodical.',
            toneBounds: 'Never be alarmist.',
            coachingStyle: 'Frame reports as learning moments.',
            antiSycophancyPolicy: 'Surface overcommitment.',
          );
          when(
            () => mockSoulService.resolveActiveSoulForTemplate(
              testTemplate.id,
            ),
          ).thenAnswer((_) async => soulVersion);

          String? capturedSystemMessage;
          final capturingRepo = MockConversationRepository(
            mockConversationManager,
            onSystemMessage: (msg) => capturedSystemMessage = msg,
          );
          final soulWorkflow = buildWorkflow(
            conversationRepository: capturingRepo,
            soulDocumentService: mockSoulService,
          );

          await soulWorkflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );

          expect(capturedSystemMessage, isNotNull);
          // Soul personality under separate heading.
          expect(capturedSystemMessage, contains('## Your Personality'));
          expect(
            capturedSystemMessage,
            contains('Be calm and methodical.'),
          );
          expect(capturedSystemMessage, contains('Never be alarmist.'));
          expect(
            capturedSystemMessage,
            contains('Frame reports as learning moments.'),
          );
          expect(
            capturedSystemMessage,
            contains('Surface overcommitment.'),
          );
          // Operational directives under separate heading.
          expect(
            capturedSystemMessage,
            contains('## Your Operational Directives'),
          );
          expect(
            capturedSystemMessage,
            contains('Monitor project health.'),
          );
          // Combined heading must NOT appear.
          expect(
            capturedSystemMessage,
            isNot(contains('## Your Personality & Directives')),
          );
        },
      );

      test(
        'system prompt uses legacy heading when no soul assigned',
        () async {
          final splitVersion = makeTestTemplateVersion(
            generalDirective: 'Skills only.',
          );
          when(
            () => mockTemplateService.getActiveVersion(testTemplate.id),
          ).thenAnswer((_) async => splitVersion);

          final mockSoulService = MockSoulDocumentService();
          when(
            () => mockSoulService.resolveActiveSoulForTemplate(
              testTemplate.id,
            ),
          ).thenAnswer((_) async => null);

          String? capturedSystemMessage;
          final capturingRepo = MockConversationRepository(
            mockConversationManager,
            onSystemMessage: (msg) => capturedSystemMessage = msg,
          );
          final soulWorkflow = buildWorkflow(
            conversationRepository: capturingRepo,
            soulDocumentService: mockSoulService,
          );

          await soulWorkflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );

          expect(capturedSystemMessage, isNotNull);
          expect(
            capturedSystemMessage,
            contains('## Your Personality & Directives'),
          );
          expect(
            capturedSystemMessage,
            isNot(contains('## Your Operational Directives')),
          );
        },
      );

      test(
        'soul resolution failure returns failure and advances a due fallback',
        () async {
          final now = DateTime(2026, 3, 20, 10);
          final dueState = testAgentState.copyWith(
            slots: testAgentState.slots.copyWith(
              pendingProjectActivityAt: DateTime(2026, 3, 20, 9),
            ),
            scheduledWakeAt: DateTime(2026, 3, 20, 6),
          );
          when(
            () => mockAgentRepository.getAgentState(agentId),
          ).thenAnswer((_) async => dueState);
          final mockSoulService = MockSoulDocumentService();
          when(
            () => mockSoulService.resolveActiveSoulForTemplate(
              testTemplate.id,
            ),
          ).thenThrow(Exception('Soul DB error'));

          final soulWorkflow = buildWorkflow(
            soulDocumentService: mockSoulService,
          );

          final result = await withClock(Clock.fixed(now), () {
            return soulWorkflow.execute(
              agentIdentity: testAgentIdentity,
              runKey: runKey,
              triggerTokens: {'entity-a'},
              threadId: threadId,
            );
          });

          expect(result.success, isFalse);
          // The reason is bounded to the exception type: it reaches the PII-safe
          // error log, the raw text only the full log at the catch site.
          expect(result.error, 'Project agent workflow failed (_Exception)');
          final captured = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured;
          final updatedState = captured.whereType<AgentStateEntity>().last;
          // The report stays stale; its next update slot retries it.
          expect(updatedState.consecutiveFailureCount, 1);
          expect(
            updatedState.slots.pendingProjectActivityAt,
            DateTime(2026, 3, 20, 9),
          );
          expect(armedAgentIds, [agentId]);
        },
      );

      test(
        'token usage and wake run record soul provenance',
        () async {
          final splitVersion = makeTestTemplateVersion(
            generalDirective: 'Monitor.',
          );
          when(
            () => mockTemplateService.getActiveVersion(testTemplate.id),
          ).thenAnswer((_) async => splitVersion);

          final mockSoulService = MockSoulDocumentService();
          final soulVersion = makeTestSoulDocumentVersion(
            id: 'sv-proj-001',
            agentId: 'soul-proj-001',
            voiceDirective: 'Project voice.',
          );
          when(
            () => mockSoulService.resolveActiveSoulForTemplate(
              testTemplate.id,
            ),
          ).thenAnswer((_) async => soulVersion);

          mockConversationRepository.sendMessageDelegate = ({
            required conversationId,
            required message,
            required model,
            required provider,
            required inferenceRepo,
            tools,
            toolChoice,
            temperature = 0.7,
            strategy,
          }) async => const InferenceUsage(inputTokens: 40, outputTokens: 20);

          final soulWorkflow = buildWorkflow(
            soulDocumentService: mockSoulService,
          );

          await soulWorkflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );

          // Verify soul provenance in wake run.
          verify(
            () => mockAgentRepository.updateWakeRunTemplate(
              runKey,
              testTemplate.id,
              splitVersion.id,
              resolvedModelId: any(named: 'resolvedModelId'),
              soulId: 'soul-proj-001',
              soulVersionId: 'sv-proj-001',
            ),
          ).called(1);

          // Verify soul provenance in token usage.
          final captured = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured;
          final tokenUsages = captured
              .whereType<AgentDomainEntity>()
              .whereType<WakeTokenUsageEntity>()
              .toList();
          expect(tokenUsages, isNotEmpty);
          expect(tokenUsages.first.soulDocumentId, 'soul-proj-001');
          expect(tokenUsages.first.soulDocumentVersionId, 'sv-proj-001');
        },
      );

      test('cleans up conversation even on failure', () async {
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              throw Exception('LLM error');
            };

        final result = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        expect(result.success, isFalse);
        expect(
          mockConversationRepository.deletedConversationIds,
          contains('test-conv-id'),
        );
      });

      test('increments failure count on error', () async {
        final pendingState = testAgentState.copyWith(
          slots: testAgentState.slots.copyWith(
            pendingProjectActivityAt: DateTime(2026, 3, 20, 9),
          ),
        );
        when(
          () => mockAgentRepository.getAgentState(agentId),
        ).thenAnswer((_) async => pendingState);
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              throw Exception('LLM error');
            };

        await withClock(Clock.fixed(DateTime(2026, 3, 20, 10)), () {
          return workflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );
        });

        // Verify state was updated with incremented failure count.
        // The state update outside the transaction (for failure) is the 3rd
        // upsertEntity call (after user message payload + user message).
        final captured = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured;

        final stateUpdates = captured.whereType<AgentStateEntity>().where(
          (s) => s.consecutiveFailureCount > 0,
        );
        expect(stateUpdates, isNotEmpty);
        expect(armedAgentIds, [agentId]);
        expect(
          stateUpdates.single.slots.pendingProjectActivityAt,
          DateTime(2026, 3, 20, 9),
        );
      });

      test('advances an overdue fallback after a failed wake', () async {
        final overdueState = testAgentState.copyWith(
          slots: testAgentState.slots.copyWith(
            pendingProjectActivityAt: DateTime(2026, 3, 20, 9),
          ),
          scheduledWakeAt: DateTime(2026, 3, 20, 6),
        );
        when(
          () => mockAgentRepository.getAgentState(agentId),
        ).thenAnswer((_) async => overdueState);
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              throw Exception('LLM error');
            };
        final notifiedAgentIds = <String>[];
        final notifyingWorkflow = buildWorkflow(
          onPersistedStateChanged: notifiedAgentIds.add,
        );

        await withClock(Clock.fixed(DateTime(2026, 3, 20, 10)), () {
          return notifyingWorkflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );
        });

        final captured = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured;
        final updatedState = captured.whereType<AgentStateEntity>().lastWhere(
          (state) => state.consecutiveFailureCount > 0,
        );
        // The report stays stale; its next update slot retries it.
        expect(updatedState.reportFreshAt, isNull);
        expect(armedAgentIds, [agentId]);
        expect(notifiedAgentIds, [agentId]);
      });

      test('does not restore state deleted during a failed wake', () async {
        when(
          () => mockSyncService.reconciledAgentState(agentId),
        ).thenAnswer((_) async => testAgentState);
        when(
          () => mockAgentRepository.getAgentState(agentId),
        ).thenAnswer((_) async => null);
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              throw Exception('LLM error after state deletion');
            };

        final result = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        expect(result.success, isFalse);
        final persisted = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured;
        expect(persisted.whereType<AgentStateEntity>(), isEmpty);
      });

      test(
        'does not synthesize a retry after an automation-off manual failure',
        () async {
          final pendingState = testAgentState.copyWith(
            slots: testAgentState.slots.copyWith(
              pendingProjectActivityAt: DateTime(2026, 3, 20, 9),
            ),
          );
          when(
            () => mockAgentRepository.getAgentState(agentId),
          ).thenAnswer((_) async => pendingState);
          mockConversationRepository.sendMessageDelegate =
              ({
                required conversationId,
                required message,
                required model,
                required provider,
                required inferenceRepo,
                tools,
                toolChoice,
                temperature = 0.7,
                strategy,
              }) async {
                throw Exception('LLM error');
              };
          final disabledIdentity = testAgentIdentity.copyWith(
            config: testAgentIdentity.config.copyWith(
              automaticUpdatesEnabled: false,
            ),
          );
          when(
            () => mockAgentRepository.getEntity(agentId),
          ).thenAnswer((_) async => disabledIdentity);

          await withClock(Clock.fixed(DateTime(2026, 3, 20, 10)), () {
            return workflow.execute(
              agentIdentity: disabledIdentity,
              runKey: runKey,
              triggerTokens: {'manual'},
              threadId: threadId,
            );
          });

          final captured = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured;
          final updatedState = captured.whereType<AgentStateEntity>().lastWhere(
            (state) => state.consecutiveFailureCount > 0,
          );
          expect(updatedState.slots.pendingProjectActivityAt, isNotNull);
          expect(updatedState.scheduledWakeAt, isNull);
        },
      );

      test(
        'rechecks automation before rearming a failed wake',
        () async {
          final pendingState = testAgentState.copyWith(
            slots: testAgentState.slots.copyWith(
              pendingProjectActivityAt: DateTime(2026, 3, 20, 9),
            ),
          );
          when(
            () => mockAgentRepository.getAgentState(agentId),
          ).thenAnswer((_) async => pendingState);
          when(
            () => mockAgentRepository.getEntity(agentId),
          ).thenAnswer(
            (_) async => testAgentIdentity.copyWith(
              config: testAgentIdentity.config.copyWith(
                automaticUpdatesEnabled: false,
              ),
            ),
          );
          mockConversationRepository.sendMessageDelegate =
              ({
                required conversationId,
                required message,
                required model,
                required provider,
                required inferenceRepo,
                tools,
                toolChoice,
                temperature = 0.7,
                strategy,
              }) async {
                throw Exception('LLM error');
              };

          await withClock(Clock.fixed(DateTime(2026, 3, 20, 10)), () {
            return workflow.execute(
              agentIdentity: testAgentIdentity,
              runKey: runKey,
              triggerTokens: {'manual'},
              threadId: threadId,
            );
          });

          final captured = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured;
          final updatedState = captured.whereType<AgentStateEntity>().lastWhere(
            (state) => state.consecutiveFailureCount > 0,
          );
          expect(updatedState.slots.pendingProjectActivityAt, isNotNull);
          expect(updatedState.scheduledWakeAt, isNull);
        },
      );
      test('includes linked task context in user message', () async {
        final linkedTask = _fakeTaskEntity(
          title: 'Implement API',
          status: TaskStatus.inProgress(
            id: 'status-t1',
            createdAt: DateTime(2024, 6, 20),
            utcOffset: 0,
          ),
        );

        when(
          () => mockJournalRepository.getLinkedEntities(
            linkedTo: projectId,
          ),
        ).thenAnswer((_) async => [linkedTask]);

        when(
          () => mockAgentRepository.getLinksToMultiple(
            ['task-001'],
            type: AgentLinkTypes.agentTask,
          ),
        ).thenAnswer((_) async => {});

        String? capturedMessage;
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              capturedMessage = message;
              return null;
            };

        await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        expect(capturedMessage, isNotNull);
        expect(capturedMessage, contains('Linked Tasks'));
        expect(capturedMessage, contains('Implement API'));
        expect(capturedMessage, contains('in_progress'));
      });

      test('includes task-agent report in linked task context', () async {
        final linkedTask = _fakeTaskEntity(
          id: 'task-002',
          title: 'Write Tests',
        );

        when(
          () => mockJournalRepository.getLinkedEntities(
            linkedTo: projectId,
          ),
        ).thenAnswer((_) async => [linkedTask]);

        final agentLink = AgentLink.agentTask(
          id: 'link-ta-1',
          fromId: 'task-agent-1',
          toId: 'task-002',
          createdAt: kAgentTestDate,
          updatedAt: kAgentTestDate,
          vectorClock: null,
        );

        when(
          () => mockAgentRepository.getLinksToMultiple(
            ['task-002'],
            type: AgentLinkTypes.agentTask,
          ),
        ).thenAnswer(
          (_) async => {
            'task-002': [agentLink],
          },
        );

        final taskReport = makeTestReport(
          agentId: 'task-agent-1',
          createdAt: DateTime(2024, 6, 21, 9, 30),
          oneLiner: 'Tests nearly done.',
          tldr: 'Task is 80% complete with 3 tests passing.',
          content: '## Full Body\nDetailed task report goes here.',
        );

        when(
          () => mockAgentRepository.getLatestReportsByAgentIds(
            ['task-agent-1'],
            'current',
          ),
        ).thenAnswer(
          (_) async => {'task-agent-1': taskReport},
        );

        String? capturedMessage;
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              capturedMessage = message;
              return null;
            };

        await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        // Only the one-liner is inline.
        expect(capturedMessage, isNot(contains('80% complete')));
        expect(capturedMessage, contains('Tests nearly done.'));
        expect(capturedMessage, isNot(contains('task-agent-1')));
        expect(
          capturedMessage,
          isNot(contains('latestTaskAgentReportCreatedAt')),
        );
        // …but the full report body is trimmed out to save prefill.
        expect(capturedMessage, isNot(contains('Detailed task report')));
      });

      test('resolves observation payloads into user message', () async {
        final observation = makeTestMessage(
          id: 'obs-msg-1',
          kind: AgentMessageKind.observation,
          contentEntryId: 'obs-payload-1',
        );

        when(
          () => mockAgentRepository.getMessagesByKind(
            agentId,
            AgentMessageKind.observation,
            limit: projectObservationLookback,
          ),
        ).thenAnswer((_) async => [observation]);

        final payload = makeTestMessagePayload(
          id: 'obs-payload-1',
          content: <String, Object?>{'text': 'Sprint velocity is declining'},
        );

        when(
          () => mockAgentRepository.getEntity('obs-payload-1'),
        ).thenAnswer((_) async => payload);

        String? capturedMessage;
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              capturedMessage = message;
              return null;
            };

        await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        expect(capturedMessage, contains('Sprint velocity is declining'));
      });

      test('leaves out an observation whose payload is missing', () async {
        final observation = makeTestMessage(
          id: 'obs-msg-2',
          kind: AgentMessageKind.observation,
          contentEntryId: 'missing-payload',
        );

        when(
          () => mockAgentRepository.getMessagesByKind(
            agentId,
            AgentMessageKind.observation,
            limit: projectObservationLookback,
          ),
        ).thenAnswer((_) async => [observation]);

        when(
          () => mockAgentRepository.getEntity('missing-payload'),
        ).thenAnswer((_) async => null);

        String? capturedMessage;
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              capturedMessage = message;
              return null;
            };

        await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        expect(capturedMessage, isNot(contains('(no content)')));
        expect(capturedMessage, isNot(contains('## Recent Observations')));
      });

      test(
        'still wakes, without observations, when the payload lookup throws',
        () async {
          // recallAgentObservations tolerates a failed getEntitiesByIds: the
          // wake proceeds without its notes instead of aborting.
          final observation = makeTestMessage(
            id: 'obs-msg-3',
            kind: AgentMessageKind.observation,
            contentEntryId: 'payload-3',
          );

          when(
            () => mockAgentRepository.getMessagesByKind(
              agentId,
              AgentMessageKind.observation,
              limit: projectObservationLookback,
            ),
          ).thenAnswer((_) async => [observation]);
          when(
            () => mockAgentRepository.getEntitiesByIds(any()),
          ).thenThrow(StateError('payload batch lookup failed'));

          String? capturedMessage;
          mockConversationRepository.sendMessageDelegate =
              ({
                required conversationId,
                required message,
                required model,
                required provider,
                required inferenceRepo,
                tools,
                toolChoice,
                temperature = 0.7,
                strategy,
              }) async {
                capturedMessage = message;
                return null;
              };

          final result = await workflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );

          expect(result.success, isTrue);
          expect(capturedMessage, isNot(contains('## Recent Observations')));
        },
      );

      test('persists deferred items as change set', () async {
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              if (strategy != null) {
                final toolCalls = [
                  ToolCall(
                    id: 'call-def-1',
                    type: 'function',
                    function: FunctionCall(
                      name: ProjectAgentToolNames.createTask,
                      arguments: jsonEncode({
                        'title': 'Add monitoring',
                        'description': 'Set up alerts',
                        'priority': 'HIGH',
                      }),
                    ),
                  ),
                  ToolCall(
                    id: 'call-def-2',
                    type: 'function',
                    function: FunctionCall(
                      name: ProjectAgentToolNames.updateProjectStatus,
                      arguments: jsonEncode({
                        'status': 'at_risk',
                        'reason': 'Dependency delayed',
                      }),
                    ),
                  ),
                ];

                final manager = mockConversationRepository.getConversation(
                  conversationId,
                )!;
                when(
                  () => manager.addToolResponse(
                    toolCallId: any(named: 'toolCallId'),
                    response: any(named: 'response'),
                  ),
                ).thenReturn(null);

                await strategy.processToolCalls(
                  toolCalls: toolCalls,
                  manager: manager,
                );
              }
              return null;
            };

        await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        final captured = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured;

        final changeSets = captured.whereType<ChangeSetEntity>().toList();
        expect(changeSets, hasLength(1));

        final changeSet = changeSets.first;
        expect(changeSet.agentId, agentId);
        expect(changeSet.taskId, projectId);
        expect(changeSet.threadId, threadId);
        expect(changeSet.runKey, runKey);
        expect(changeSet.status, ChangeSetStatus.pending);
        expect(changeSet.items, hasLength(2));
        expect(
          changeSet.items[0].toolName,
          ProjectAgentToolNames.createTask,
        );
        expect(changeSet.items[0].humanSummary, contains('Add monitoring'));
        expect(
          changeSet.items[1].toolName,
          ProjectAgentToolNames.updateProjectStatus,
        );
        // `at_risk` is an alias the apply path and the row both collapse to
        // On Hold, so the stored args and summary carry the canonical status:
        // the alias spelling would compare as a different proposal.
        expect(changeSet.items[1].args['status'], 'on_hold');
        expect(changeSet.items[1].humanSummary, contains('on_hold'));
      });

      test('does not create change set when no deferred items', () async {
        await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        final captured = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured;

        final changeSets = captured.whereType<ChangeSetEntity>().toList();
        expect(changeSets, isEmpty);
      });

      test('includes previous report in user message', () async {
        final previousReport = makeTestReport(
          content: '# Previous Project Report\nAll systems operational.',
          tldr: 'All good.',
        );

        when(
          () => mockAgentRepository.getLatestReport(agentId, 'current'),
        ).thenAnswer((_) async => previousReport);

        String? capturedMessage;
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              capturedMessage = message;
              return null;
            };

        await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        expect(capturedMessage, contains('Previous Report'));
        expect(capturedMessage, contains('All systems operational'));
      });

      test('handles linked tasks context error gracefully', () async {
        when(
          () => mockJournalRepository.getLinkedEntities(
            linkedTo: projectId,
          ),
        ).thenThrow(Exception('DB connection lost'));

        final result = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        expect(result.success, isTrue);
      });

      test('handles observation payload resolution error gracefully', () async {
        final observation = makeTestMessage(
          id: 'obs-err',
          kind: AgentMessageKind.observation,
          contentEntryId: 'payload-err',
        );

        when(
          () => mockAgentRepository.getMessagesByKind(
            agentId,
            AgentMessageKind.observation,
            limit: projectObservationLookback,
          ),
        ).thenAnswer((_) async => [observation]);

        when(
          () => mockAgentRepository.getEntity('payload-err'),
        ).thenThrow(Exception('Storage error'));

        final result = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        expect(result.success, isTrue);
      });

      test(
        'writes project context with target date and on-hold reason',
        () async {
          final onHoldProject = JournalEntity.project(
            meta: Metadata(
              id: projectId,
              createdAt: DateTime(2024, 6, 15),
              updatedAt: DateTime(2024, 6, 15),
              dateFrom: DateTime(2024, 6, 15),
              dateTo: DateTime(2024, 6, 15),
            ),
            data: ProjectData(
              title: 'On Hold Project',
              status: ProjectStatus.onHold(
                id: 'status-oh',
                createdAt: DateTime(2024, 7),
                utcOffset: 0,
                reason: 'Waiting for vendor delivery',
              ),
              dateFrom: DateTime(2024, 6, 15),
              dateTo: DateTime(2024, 12, 31),
              targetDate: DateTime(2025, 3),
            ),
          );

          when(
            () => mockJournalRepository.getJournalEntityById(projectId),
          ).thenAnswer((_) async => onHoldProject);

          String? capturedMessage;
          mockConversationRepository.sendMessageDelegate =
              ({
                required conversationId,
                required message,
                required model,
                required provider,
                required inferenceRepo,
                tools,
                toolChoice,
                temperature = 0.7,
                strategy,
              }) async {
                capturedMessage = message;
                return null;
              };

          await workflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );

          expect(capturedMessage, contains('On Hold Project'));
          expect(capturedMessage, contains('Target date'));
          expect(capturedMessage, contains('2025-03-01'));
          expect(capturedMessage, contains('On-hold reason'));
          expect(capturedMessage, contains('Waiting for vendor delivery'));
        },
      );

      test('a finished project is told as a whole, and remembered by its '
          'episode', () async {
        when(
          () => mockJournalRepository.getJournalEntityById(projectId),
        ).thenAnswer(
          (_) async => JournalEntity.project(
            meta: Metadata(
              id: projectId,
              createdAt: DateTime(2024, 6, 15),
              updatedAt: DateTime(2024, 6, 15),
              dateFrom: DateTime(2024, 6, 15),
              dateTo: DateTime(2024, 6, 15),
            ),
            data: ProjectData(
              title: 'Project Waddle',
              status: ProjectStatus.completed(
                id: 'done',
                createdAt: DateTime(2024, 9, 3),
                utcOffset: 0,
              ),
              dateFrom: DateTime(2024, 6, 15),
              dateTo: DateTime(2024, 12, 31),
            ),
          ),
        );
        // No event is linked with it.
        when(
          () => mockJournalRepository.getTypedLinksForTaskIds(
            any(),
            linkTypes: any(named: 'linkTypes'),
          ),
        ).thenAnswer((_) async => []);
        when(
          () => mockJournalRepository.getJournalEntitiesByIds(any()),
        ).thenAnswer((_) async => []);
        when(
          () => mockJournalRepository.getProjectsOfEvents(any()),
        ).thenAnswer((_) async => {});
        respondWithReport();
        final respond = mockConversationRepository.sendMessageDelegate!;
        String? told;
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) {
              told ??= message;
              return respond(
                conversationId: conversationId,
                message: message,
                model: model,
                provider: provider,
                inferenceRepo: inferenceRepo,
                tools: tools,
                toolChoice: toolChoice,
                temperature: temperature,
                strategy: strategy,
              );
            };

        await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        expect(told, contains('### How it went'));
        expect(told, contains('**Ended**: Tuesday 2024-09-03'));
        final report = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured.whereType<AgentReportEntity>().single;
        expect(report.episode, 'It took a week longer than planned.');
      });

      test(
        'publishes each next step directly without an opaque change set',
        () async {
          mockConversationRepository.sendMessageDelegate =
              ({
                required conversationId,
                required message,
                required model,
                required provider,
                required inferenceRepo,
                tools,
                toolChoice,
                temperature = 0.7,
                strategy,
              }) async {
                if (strategy != null) {
                  final toolCalls = [
                    ToolCall(
                      id: 'call-rec-1',
                      type: 'function',
                      function: FunctionCall(
                        name: ProjectAgentToolNames.recommendNextSteps,
                        arguments: jsonEncode({
                          'steps': [
                            {
                              'title': 'Prioritize API',
                              'rationale': 'Scaling issues',
                              'priority': 'high',
                            },
                            {
                              'title': 'Write tests',
                              'rationale': 'Coverage low',
                              'priority': 'medium',
                            },
                          ],
                        }),
                      ),
                    ),
                  ];

                  final manager = mockConversationRepository.getConversation(
                    conversationId,
                  )!;
                  when(
                    () => manager.addToolResponse(
                      toolCallId: any(named: 'toolCallId'),
                      response: any(named: 'response'),
                    ),
                  ).thenReturn(null);

                  await strategy.processToolCalls(
                    toolCalls: toolCalls,
                    manager: manager,
                  );
                }
                return null;
              };

          await workflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );

          final captured = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured;

          expect(captured.whereType<ChangeSetEntity>(), isEmpty);
          final steps = captured
              .whereType<ProjectRecommendationEntity>()
              .toList();
          expect(steps.map((step) => step.title), [
            'Prioritize API',
            'Write tests',
          ]);
          expect(
            steps.map((step) => step.status),
            everyElement(ProjectRecommendationStatus.active),
          );
        },
      );

      test('persists token usage when returned by sendMessage', () async {
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              return const InferenceUsage(
                inputTokens: 100,
                outputTokens: 50,
              );
            };

        await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        final captured = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured;

        final tokenUsages = captured.whereType<WakeTokenUsageEntity>().toList();
        expect(tokenUsages, hasLength(1));
        expect(tokenUsages.first.inputTokens, 100);
        expect(tokenUsages.first.outputTokens, 50);
        expect(tokenUsages.first.modelId, 'models/test-model-v1');
      });

      test(
        'keeps a committed report successful when projection finalize fails',
        () async {
          final attribution = AiInteractionCaptureTestBench.create()
            ..register()
            ..seedAgentWake(
              wakeRunKey: runKey,
              agentId: agentId,
              taskId: projectId,
            );
          mockConversationRepository.sendMessageDelegate =
              ({
                required conversationId,
                required message,
                required model,
                required provider,
                required inferenceRepo,
                tools,
                toolChoice,
                temperature = 0.7,
                strategy,
              }) async {
                if (strategy != null) {
                  final toolCalls = [
                    ToolCall(
                      id: 'call-rpt',
                      type: 'function',
                      function: FunctionCall(
                        name: ProjectAgentToolNames.updateProjectReport,
                        arguments: jsonEncode({
                          'markdown': '# Status Report\nAll good.',
                          'tldr': 'On track.',
                          'one_liner': 'Steady progress; API v2 next.',
                          'health_band': 'on_track',
                          'health_rationale': 'Recent work is landing well.',
                          'health_confidence': 0.88,
                        }),
                      ),
                    ),
                  ];

                  final manager = mockConversationRepository.getConversation(
                    conversationId,
                  )!;
                  when(
                    () => manager.addToolResponse(
                      toolCallId: any(named: 'toolCallId'),
                      response: any(named: 'response'),
                    ),
                  ).thenReturn(null);

                  await strategy.processToolCalls(
                    toolCalls: toolCalls,
                    manager: manager,
                  );
                }
                return null;
              };

          when(
            () => attribution.service.finalize(any()),
          ).thenThrow(StateError('projection unavailable'));

          final result = await workflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );

          expect(result.success, isTrue);

          final captured = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured;

          final reports = captured.whereType<AgentReportEntity>().toList();
          expect(reports, hasLength(1));
          expect(reports.first.content, '# Status Report\nAll good.');
          expect(reports.first.tldr, 'On track.');
          expect(reports.first.oneLiner, 'Steady progress; API v2 next.');
          expect(
            reports.first.provenance,
            contains(aiAttributionProvenanceKey),
          );
          expect(reports.first.provenance['project_health_band'], 'on_track');
          expect(
            reports.first.provenance['project_health_rationale'],
            'Recent work is landing well.',
          );
          expect(reports.first.provenance['project_health_confidence'], 0.88);

          final heads = captured.whereType<AgentReportHeadEntity>().toList();
          expect(heads, hasLength(1));
          final outputs =
              verify(
                    () => attribution.service.prepareCompletion(
                      attributionId: any(named: 'attributionId'),
                      outputs: captureAny(named: 'outputs'),
                    ),
                  ).captured.single
                  as List<AiArtifactReference>;
          expect(outputs, hasLength(1));
          expect(outputs.single.type, AiArtifactType.agentReport);
          expect(outputs.single.id, reports.single.id);
          verify(() => attribution.service.finalize(any())).called(1);
        },
      );

      test('persists observations with payloads', () async {
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              if (strategy != null) {
                final toolCalls = [
                  ToolCall(
                    id: 'call-obs',
                    type: 'function',
                    function: FunctionCall(
                      name: ProjectAgentToolNames.recordObservations,
                      arguments: jsonEncode({
                        'observations': ['Team morale is high'],
                      }),
                    ),
                  ),
                ];

                final manager = mockConversationRepository.getConversation(
                  conversationId,
                )!;
                when(
                  () => manager.addToolResponse(
                    toolCallId: any(named: 'toolCallId'),
                    response: any(named: 'response'),
                  ),
                ).thenReturn(null);

                await strategy.processToolCalls(
                  toolCalls: toolCalls,
                  manager: manager,
                );
              }
              return null;
            };

        await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        final captured = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured;

        final payloads = captured
            .whereType<AgentMessagePayloadEntity>()
            .toList();
        // User message payload + observation payload = 2.
        expect(payloads.length, greaterThanOrEqualTo(2));

        final obsPayload = payloads.firstWhere(
          (p) => p.content['text'] == 'Team morale is high',
        );
        expect(obsPayload.content['priority'], 'routine');
        expect(obsPayload.content['category'], 'operational');
      });

      test('persists final assistant response as thought', () async {
        when(() => mockConversationManager.messages).thenReturn([
          const AssistantMessage(
            content: 'Here is my analysis of the project.',
          ),
        ]);

        await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        final captured = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured;

        final thoughtPayloads = captured
            .whereType<AgentMessagePayloadEntity>()
            .where(
              (p) => p.content['text'] == 'Here is my analysis of the project.',
            )
            .toList();
        expect(thoughtPayloads, hasLength(1));

        final thoughtMessages = captured
            .whereType<AgentMessageEntity>()
            .where((m) => m.kind == AgentMessageKind.thought)
            .toList();
        expect(thoughtMessages, hasLength(1));
      });

      test('linked task with multiple statuses maps correctly', () async {
        final tasks = [
          _fakeTaskEntity(
            id: 'task-done',
            title: 'Done Task',
            status: TaskStatus.done(
              id: 's1',
              createdAt: DateTime(2024, 7),
              utcOffset: 0,
            ),
          ),
          _fakeTaskEntity(
            id: 'task-blocked',
            title: 'Blocked Task',
            status: TaskStatus.blocked(
              id: 's2',
              createdAt: DateTime(2024, 7),
              utcOffset: 0,
              reason: 'Waiting on API',
            ),
          ),
          _fakeTaskEntity(
            id: 'task-groomed',
            title: 'Groomed Task',
            status: TaskStatus.groomed(
              id: 's3',
              createdAt: DateTime(2024, 7),
              utcOffset: 0,
            ),
          ),
          _fakeTaskEntity(
            id: 'task-onhold',
            title: 'On Hold Task',
            status: TaskStatus.onHold(
              id: 's4',
              createdAt: DateTime(2024, 7),
              utcOffset: 0,
              reason: 'Deprioritized',
            ),
          ),
          _fakeTaskEntity(
            id: 'task-rejected',
            title: 'Rejected Task',
            status: TaskStatus.rejected(
              id: 's5',
              createdAt: DateTime(2024, 7),
              utcOffset: 0,
            ),
          ),
        ];

        when(
          () => mockJournalRepository.getLinkedEntities(
            linkedTo: projectId,
          ),
        ).thenAnswer((_) async => tasks);

        when(
          () => mockAgentRepository.getLinksToMultiple(
            tasks.map((t) => t.meta.id).toList(),
            type: AgentLinkTypes.agentTask,
          ),
        ).thenAnswer((_) async => {});

        String? capturedMessage;
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              capturedMessage = message;
              return null;
            };

        await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        expect(capturedMessage, contains('"done"'));
        expect(capturedMessage, contains('"blocked"'));
        expect(capturedMessage, contains('"groomed"'));
        expect(capturedMessage, contains('"on_hold"'));
        expect(capturedMessage, contains('"rejected"'));
      });

      test('uses generalDirective from template version', () async {
        when(
          () => mockTemplateService.getActiveVersion(testTemplate.id),
        ).thenAnswer(
          (_) async => makeTestTemplateVersion(
            directives: 'fallback directives',
            generalDirective: 'You are a senior PM agent.',
          ),
        );

        final result = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        expect(result.success, isTrue);
      });

      test('uses existing report head ID when updating, and carries its clock '
          'so a head stamped by a clock running ahead still moves — ADR 0068 '
          'addendum', () async {
        final existingHead = AgentDomainEntity.agentReportHead(
          id: 'existing-head-id',
          agentId: agentId,
          scope: AgentReportScopes.current,
          reportId: 'old-report-id',
          // A peer whose clock runs ahead stamped the stored head.
          updatedAt: DateTime(2099),
          vectorClock: const VectorClock({'peer': 4}),
        ) as AgentReportHeadEntity;

        when(
          () => mockAgentRepository.getReportHead(agentId, 'current'),
        ).thenAnswer((_) async => existingHead);

        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              if (strategy != null) {
                final toolCalls = [
                  ToolCall(
                    id: 'call-rpt2',
                    type: 'function',
                    function: FunctionCall(
                      name: ProjectAgentToolNames.updateProjectReport,
                      arguments: jsonEncode({
                        'markdown': 'Updated report.',
                        'tldr': 'Still waiting on confirmation.',
                        'health_band': 'watch',
                        'health_rationale':
                            'A dependency still needs confirmation.',
                      }),
                    ),
                  ),
                ];
                final manager = mockConversationRepository.getConversation(
                  conversationId,
                )!;
                when(
                  () => manager.addToolResponse(
                    toolCallId: any(named: 'toolCallId'),
                    response: any(named: 'response'),
                  ),
                ).thenReturn(null);
                await strategy.processToolCalls(
                  toolCalls: toolCalls,
                  manager: manager,
                );
              }
              return null;
            };

        await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        final captured = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured;

        final heads = captured.whereType<AgentReportHeadEntity>().toList();
        expect(heads, hasLength(1));
        expect(heads.first.id, 'existing-head-id');
        // What AgentSyncService persists for this write over the stored head.
        final resolved = resolveLocalAgentWrite(
          persisted: existingHead,
          write: heads.first,
        ) as AgentReportHeadEntity;
        expect(resolved.reportId, heads.first.reportId);
        expect(resolved.reportId, isNot('old-report-id'));
      });

      test('includes project description in user message', () async {
        final projectWithDesc = JournalEntity.project(
          meta: Metadata(
            id: projectId,
            createdAt: DateTime(2024, 6, 15),
            updatedAt: DateTime(2024, 6, 15),
            dateFrom: DateTime(2024, 6, 15),
            dateTo: DateTime(2024, 6, 15),
          ),
          data: ProjectData(
            title: 'Described Project',
            status: ProjectStatus.active(
              id: 'status-d',
              createdAt: DateTime(2024, 6, 15),
              utcOffset: 0,
            ),
            dateFrom: DateTime(2024, 6, 15),
            dateTo: DateTime(2024, 12, 31),
          ),
          entryText: const EntryText(
            plainText: 'A project to build a widget system.',
          ),
        );

        when(
          () => mockJournalRepository.getJournalEntityById(projectId),
        ).thenAnswer((_) async => projectWithDesc);

        String? capturedMessage;
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              capturedMessage = message;
              return null;
            };

        await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        expect(capturedMessage, contains('Description'));
        expect(
          capturedMessage,
          contains('A project to build a widget system.'),
        );
      });

      test('handles observation without contentEntryId', () async {
        final observation = makeTestMessage(
          id: 'obs-no-content',
          kind: AgentMessageKind.observation,
        );

        when(
          () => mockAgentRepository.getMessagesByKind(
            agentId,
            AgentMessageKind.observation,
            limit: projectObservationLookback,
          ),
        ).thenAnswer((_) async => [observation]);

        String? capturedMessage;
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              capturedMessage = message;
              return null;
            };

        await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        // An observation with nothing to read is left out, not shown as a
        // placeholder.
        expect(capturedMessage, isNot(contains('## Recent Observations')));
      });

      test('handles task-agent report resolution error gracefully', () async {
        final linkedTask = _fakeTaskEntity(
          id: 'task-err',
          title: 'Error Task',
        );

        when(
          () => mockJournalRepository.getLinkedEntities(
            linkedTo: projectId,
          ),
        ).thenAnswer((_) async => [linkedTask]);

        when(
          () => mockAgentRepository.getLinksToMultiple(
            ['task-err'],
            type: AgentLinkTypes.agentTask,
          ),
        ).thenThrow(Exception('Link lookup failed'));

        String? capturedMessage;
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              capturedMessage = message;
              return null;
            };

        final result = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        // Should still succeed — error is caught inside
        // _resolveLatestTaskAgentReport.
        expect(result.success, isTrue);
        // Task still appears but without a task-agent report.
        expect(capturedMessage, contains('Error Task'));
        expect(
          capturedMessage,
          isNot(contains('latestTaskAgentReportOneLiner')),
        );
      });

      test('skips task-agent with empty report content', () async {
        final linkedTask = _fakeTaskEntity(
          id: 'task-empty-rpt',
          title: 'Empty Report Task',
        );

        when(
          () => mockJournalRepository.getLinkedEntities(
            linkedTo: projectId,
          ),
        ).thenAnswer((_) async => [linkedTask]);

        final agentLink = AgentLink.agentTask(
          id: 'link-ta-2',
          fromId: 'task-agent-2',
          toId: 'task-empty-rpt',
          createdAt: kAgentTestDate,
          updatedAt: kAgentTestDate,
          vectorClock: null,
        );

        when(
          () => mockAgentRepository.getLinksToMultiple(
            ['task-empty-rpt'],
            type: AgentLinkTypes.agentTask,
          ),
        ).thenAnswer(
          (_) async => {
            'task-empty-rpt': [agentLink],
          },
        );

        final emptyReport = makeTestReport(
          agentId: 'task-agent-2',
          content: '   ',
        );

        when(
          () => mockAgentRepository.getLatestReportsByAgentIds(
            ['task-agent-2'],
            'current',
          ),
        ).thenAnswer(
          (_) async => {'task-agent-2': emptyReport},
        );

        String? capturedMessage;
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              capturedMessage = message;
              return null;
            };

        await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        // Should not include task-agent-2 since the report content was empty.
        expect(capturedMessage, isNot(contains('task-agent-2')));
      });

      test('handles batch report lookup failure gracefully', () async {
        final linkedTask = _fakeTaskEntity(
          id: 'task-report-err',
          title: 'Batch Report Failure Task',
        );

        when(
          () => mockJournalRepository.getLinkedEntities(
            linkedTo: projectId,
          ),
        ).thenAnswer((_) async => [linkedTask]);

        final agentLink = AgentLink.agentTask(
          id: 'link-batch-rpt',
          fromId: 'task-agent-batch',
          toId: 'task-report-err',
          createdAt: kAgentTestDate,
          updatedAt: kAgentTestDate,
          vectorClock: null,
        );

        when(
          () => mockAgentRepository.getLinksToMultiple(
            ['task-report-err'],
            type: AgentLinkTypes.agentTask,
          ),
        ).thenAnswer(
          (_) async => {
            'task-report-err': [agentLink],
          },
        );

        when(
          () => mockAgentRepository.getLatestReportsByAgentIds(
            ['task-agent-batch'],
            'current',
          ),
        ).thenThrow(Exception('Batch report lookup failed'));

        String? capturedMessage;
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              capturedMessage = message;
              return null;
            };

        final result = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        expect(result.success, isTrue);
        expect(capturedMessage, contains('Batch Report Failure Task'));
        expect(capturedMessage, isNot(contains('task-agent-batch')));
      });

      test('handles state update failure after main error', () async {
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              throw Exception('LLM catastrophic failure');
            };

        // Make state update also fail.
        var callCount = 0;
        when(() => mockSyncService.upsertEntity(any())).thenAnswer((_) async {
          callCount++;
          // Let the first 2 calls succeed (user message payload + user message)
          // then fail for the state update in the catch block.
          if (callCount > 2) {
            throw Exception('DB write failed');
          }
        });

        final result = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        // Should still return a failure result (not crash).
        expect(result.success, isFalse);
      });

      test('handles user message persistence failure gracefully', () async {
        var callCount = 0;
        when(() => mockSyncService.upsertEntity(any())).thenAnswer((_) async {
          callCount++;
          // Fail on first call (user message payload).
          if (callCount == 1) {
            throw Exception('Persistence failed');
          }
        });

        final result = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        // Should still succeed — user message persistence is non-fatal.
        expect(result.success, isTrue);
      });

      test('handles token usage persistence failure gracefully', () async {
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              return const InferenceUsage(
                inputTokens: 100,
                outputTokens: 50,
              );
            };

        var entityCallCount = 0;
        when(() => mockSyncService.upsertEntity(any())).thenAnswer((_) async {
          entityCallCount++;
          // Fail on 3rd call (token usage — after user payload and user msg).
          if (entityCallCount == 3) {
            throw Exception('Token usage persist failed');
          }
        });

        final result = await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        // Should still succeed — token usage persistence is non-fatal.
        expect(result.success, isTrue);
      });

      test('builds a human summary for a status proposal', () async {
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              if (strategy != null) {
                final toolCalls = [
                  ToolCall(
                    id: 'call-status',
                    type: 'function',
                    function: FunctionCall(
                      name: ProjectAgentToolNames.updateProjectStatus,
                      // Not `on_track`: that canonicalizes to the status the
                      // fixture project already has, which the wake now
                      // refuses rather than queues.
                      arguments: jsonEncode({
                        'status': 'monitoring',
                        'reason': 'Nothing is scheduled this cycle',
                      }),
                    ),
                  ),
                ];

                final manager = mockConversationRepository.getConversation(
                  conversationId,
                )!;
                when(
                  () => manager.addToolResponse(
                    toolCallId: any(named: 'toolCallId'),
                    response: any(named: 'response'),
                  ),
                ).thenReturn(null);

                await strategy.processToolCalls(
                  toolCalls: toolCalls,
                  manager: manager,
                );
              }
              return null;
            };

        await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        final captured = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured;

        final changeSets = captured.whereType<ChangeSetEntity>().toList();
        expect(changeSets, hasLength(1));
        expect(
          changeSets.first.items.first.humanSummary,
          contains('monitoring'),
        );
      });

      test(
        'uses scaffold-only system prompt when directive is empty',
        () async {
          when(
            () => mockTemplateService.getActiveVersion(testTemplate.id),
          ).thenAnswer(
            (_) async => makeTestTemplateVersion(
              directives: '   ',
            ),
          );

          final result = await workflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );

          expect(result.success, isTrue);
        },
      );

      test('selects most recent task-agent link when multiple exist', () async {
        final linkedTask = _fakeTaskEntity(
          id: 'task-multi-link',
          title: 'Multi-Link Task',
        );

        when(
          () => mockJournalRepository.getLinkedEntities(
            linkedTo: projectId,
          ),
        ).thenAnswer((_) async => [linkedTask]);

        final olderLink = AgentLink.agentTask(
          id: 'link-old',
          fromId: 'old-agent',
          toId: 'task-multi-link',
          createdAt: DateTime(2024),
          updatedAt: DateTime(2024),
          vectorClock: null,
        );

        final newerLink = AgentLink.agentTask(
          id: 'link-new',
          fromId: 'new-agent',
          toId: 'task-multi-link',
          createdAt: DateTime(2024, 6),
          updatedAt: DateTime(2024, 6),
          vectorClock: null,
        );

        when(
          () => mockAgentRepository.getLinksToMultiple(
            ['task-multi-link'],
            type: AgentLinkTypes.agentTask,
          ),
        ).thenAnswer(
          (_) async => {
            'task-multi-link': [olderLink, newerLink],
          },
        );

        final newerReport = makeTestReport(
          agentId: 'new-agent',
          oneLiner: 'Newer agent report.',
          content: 'Newer agent report.',
        );

        when(
          () => mockAgentRepository.getLatestReportsByAgentIds(
            any(),
            'current',
          ),
        ).thenAnswer(
          (_) async => {'new-agent': newerReport},
        );

        String? capturedMessage;
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              capturedMessage = message;
              return null;
            };

        await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        // Should use the newer link's agent report.
        expect(capturedMessage, contains('Newer agent report'));
        expect(capturedMessage, isNot(contains('new-agent')));
      });

      test(
        'falls back to an older task-agent report when the newest link has none',
        () async {
          final linkedTask = _fakeTaskEntity(
            id: 'task-fallback-link',
            title: 'Fallback Task',
          );

          when(
            () => mockJournalRepository.getLinkedEntities(
              linkedTo: projectId,
            ),
          ).thenAnswer((_) async => [linkedTask]);

          final olderLink = AgentLink.agentTask(
            id: 'link-older',
            fromId: 'older-agent',
            toId: 'task-fallback-link',
            createdAt: DateTime(2024),
            updatedAt: DateTime(2024),
            vectorClock: null,
          );
          final newerLink = AgentLink.agentTask(
            id: 'link-newer',
            fromId: 'newer-agent',
            toId: 'task-fallback-link',
            createdAt: DateTime(2024, 6),
            updatedAt: DateTime(2024, 6),
            vectorClock: null,
          );

          when(
            () => mockAgentRepository.getLinksToMultiple(
              ['task-fallback-link'],
              type: AgentLinkTypes.agentTask,
            ),
          ).thenAnswer(
            (_) async => {
              'task-fallback-link': [olderLink, newerLink],
            },
          );

          final olderReport = makeTestReport(
            agentId: 'older-agent',
            oneLiner: 'Older agent still has the useful report.',
            content: 'Older agent still has the useful report.',
          );
          when(
            () => mockAgentRepository.getLatestReportsByAgentIds(
              any(),
              'current',
            ),
          ).thenAnswer((_) async => {'older-agent': olderReport});

          String? capturedMessage;
          mockConversationRepository.sendMessageDelegate =
              ({
                required conversationId,
                required message,
                required model,
                required provider,
                required inferenceRepo,
                tools,
                toolChoice,
                temperature = 0.7,
                strategy,
              }) async {
                capturedMessage = message;
                return null;
              };

          await workflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );

          expect(
            capturedMessage,
            contains('Older agent still has the useful report.'),
          );
          expect(capturedMessage, isNot(contains('older-agent')));
          expect(capturedMessage, isNot(contains('newer-agent')));
        },
      );

      test('skips linked tasks section when no tasks are linked', () async {
        String? capturedMessage;
        mockConversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0.7,
              strategy,
            }) async {
              capturedMessage = message;
              return null;
            };

        await workflow.execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {'entity-a'},
          threadId: threadId,
        );

        expect(capturedMessage, isNot(contains('Linked Tasks')));
      });

      test(
        'a slot whose report a peer freshened in the meantime runs no '
        'inference',
        () async {
          final testDate = DateTime(2026, 3, 20, 7);
          final staleState = makeTestState(
            slots: const AgentSlots(activeProjectId: projectId),
          ).copyWith(reportStaleAt: DateTime(2026, 3, 20, 5));
          // A peer's run of the same change arrived by sync before this
          // device's slot read the state a second time.
          final freshenedByPeer = staleState.copyWith(
            reportFreshAt: DateTime(2026, 3, 20, 6, 58),
          );
          var callCount = 0;
          when(() => mockAgentRepository.getAgentState(agentId)).thenAnswer((
            _,
          ) async {
            callCount++;
            return callCount == 1 ? staleState : freshenedByPeer;
          });
          when(
            () => mockAgentRepository.getLatestReport(agentId, 'current'),
          ).thenAnswer((_) async => makeTestReport());

          late WakeResult result;
          await withClock(Clock.fixed(testDate), () async {
            result = await workflow.execute(
              agentIdentity: testAgentIdentity,
              runKey: runKey,
              triggerTokens: const {ProjectUpdateSlots.triggerToken},
              threadId: threadId,
            );
          });

          expect(result.success, isTrue);
          expect(result.error, isNull);
          // No conversation was started, so conversation repo had no deletions.
          expect(mockConversationRepository.deletedConversationIds, isEmpty);
          // No template provenance was recorded.
          verifyNever(
            () => mockAgentRepository.updateWakeRunTemplate(
              any(),
              any(),
              any(),
              resolvedModelId: any(named: 'resolvedModelId'),
              soulId: any(named: 'soulId'),
              soulVersionId: any(named: 'soulVersionId'),
            ),
          );
        },
      );

      test(
        'logs error via domainLogger when updateWakeRunTemplate throws',
        () async {
          final mockDomainLogger = MockDomainLogger();
          when(
            () => mockDomainLogger.log(
              any(),
              any(),
              subDomain: any(named: 'subDomain'),
            ),
          ).thenReturn(null);
          when(
            () => mockDomainLogger.error(
              any(),
              any(),
              stackTrace: any(named: 'stackTrace'),
              subDomain: any(named: 'subDomain'),
              message: any(named: 'message'),
            ),
          ).thenReturn(null);

          final loggingWorkflow = buildWorkflow(
            domainLogger: mockDomainLogger,
          );

          when(
            () => mockAgentRepository.updateWakeRunTemplate(
              any(),
              any(),
              any(),
              resolvedModelId: any(named: 'resolvedModelId'),
              soulId: any(named: 'soulId'),
              soulVersionId: any(named: 'soulVersionId'),
            ),
          ).thenThrow(Exception('DB unavailable'));

          final result = await loggingWorkflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );

          // Execution still succeeds — provenance failure is non-fatal.
          expect(result.success, isTrue);

          // domainLogger.error must have been called with the provenance error.
          final timing =
              verify(
                    () => mockDomainLogger.log(
                      LogDomain.agentWorkflow,
                      captureAny<String>(that: startsWith('wake stages:')),
                      subDomain: 'timings',
                    ),
                  ).captured.single
                  as String;
          expect(timing, contains('run=${DomainLogger.sanitizeId(runKey)}'));
          for (final phase in [
            'preparationMs',
            'modelToolsMs',
            'persistenceMs',
          ]) {
            expect(
              RegExp('$phase=[0-9]+').hasMatch(timing),
              isTrue,
              reason: phase,
            );
          }

          verify(
            () => mockDomainLogger.error(
              any(),
              any(),
              stackTrace: any(named: 'stackTrace'),
              subDomain: any(named: 'subDomain'),
              message: any(named: 'message'),
            ),
          ).called(greaterThanOrEqualTo(1));
        },
      );

      test(
        'system prompt includes Report Directive section when reportDirective '
        'is non-empty',
        () async {
          when(
            () => mockTemplateService.getActiveVersion(testTemplate.id),
          ).thenAnswer(
            (_) async => makeTestTemplateVersion(
              generalDirective: 'Assess project health.',
              reportDirective: 'Always include risk matrix.',
            ),
          );

          String? capturedSystemMessage;
          final capturingRepo = MockConversationRepository(
            mockConversationManager,
            onSystemMessage: (msg) => capturedSystemMessage = msg,
          );
          final capturingWorkflow = buildWorkflow(
            conversationRepository: capturingRepo,
          );

          await capturingWorkflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );

          expect(capturedSystemMessage, isNotNull);
          expect(capturedSystemMessage, contains('## Report Directive'));
          expect(
            capturedSystemMessage,
            contains('Always include risk matrix.'),
          );
        },
      );

      test(
        'system prompt uses legacy directives field as fallback when '
        'generalDirective and reportDirective are empty but directives is set',
        () async {
          // No generalDirective, no reportDirective → hasNewDirectives is false
          // → falls into the legacy branch using version.directives.
          when(
            () => mockTemplateService.getActiveVersion(testTemplate.id),
          ).thenAnswer(
            (_) async => makeTestTemplateVersion(
              directives: 'Legacy combined directives text.',
              // ignore: avoid_redundant_argument_values
              generalDirective: '',
              // ignore: avoid_redundant_argument_values
              reportDirective: '',
            ),
          );

          String? capturedSystemMessage;
          final capturingRepo = MockConversationRepository(
            mockConversationManager,
            onSystemMessage: (msg) => capturedSystemMessage = msg,
          );
          final capturingWorkflow = buildWorkflow(
            conversationRepository: capturingRepo,
          );

          await capturingWorkflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );

          expect(capturedSystemMessage, isNotNull);
          expect(
            capturedSystemMessage,
            contains('Legacy combined directives text.'),
          );
          expect(
            capturedSystemMessage,
            contains('## Your Personality & Directives'),
          );
        },
      );

      test(
        'system prompt uses version.directives as effective general directive '
        'when generalDirective is empty but a new reportDirective exists',
        () async {
          // hasNewDirectives is true (reportDirective not empty), but
          // generalDirective is empty → effectiveGeneralDirective falls back
          // to version.directives (line 732).
          when(
            () => mockTemplateService.getActiveVersion(testTemplate.id),
          ).thenAnswer(
            (_) async => makeTestTemplateVersion(
              directives: 'Fallback directives from legacy field.',
              // ignore: avoid_redundant_argument_values
              generalDirective: '',
              reportDirective: 'Focus on risks.',
            ),
          );

          String? capturedSystemMessage;
          final capturingRepo = MockConversationRepository(
            mockConversationManager,
            onSystemMessage: (msg) => capturedSystemMessage = msg,
          );
          final capturingWorkflow = buildWorkflow(
            conversationRepository: capturingRepo,
          );

          await capturingWorkflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );

          expect(capturedSystemMessage, isNotNull);
          expect(capturedSystemMessage, contains('Focus on risks.'));
          expect(
            capturedSystemMessage,
            contains('Fallback directives from legacy field.'),
          );
          expect(
            capturedSystemMessage,
            contains('## Your Personality & Directives'),
          );
        },
      );

      test(
        'writes raw entity string in user message when project entity is not '
        'a project type',
        () async {
          // Return a task entity instead of a project entity — triggers the
          // orElse branch in _writeProjectContext.
          final taskAsProject = _fakeTaskEntity(
            id: projectId,
            title: 'Mismatched Entity',
          );
          when(
            () => mockJournalRepository.getJournalEntityById(projectId),
          ).thenAnswer((_) async => taskAsProject);

          String? capturedMessage;
          mockConversationRepository.sendMessageDelegate =
              ({
                required conversationId,
                required message,
                required model,
                required provider,
                required inferenceRepo,
                tools,
                toolChoice,
                temperature = 0.7,
                strategy,
              }) async {
                capturedMessage = message;
                return null;
              };

          final result = await workflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );

          expect(result.success, isTrue);
          // The fallback writes "Project entity: <entity>" to the buffer.
          expect(capturedMessage, contains('Project entity:'));
          // No structured project fields should appear.
          expect(capturedMessage, isNot(contains('**Title**')));
          expect(capturedMessage, isNot(contains('**Status**')));
        },
      );

      test(
        'empty next steps do not create a placeholder proposal',
        () async {
          mockConversationRepository.sendMessageDelegate =
              ({
                required conversationId,
                required message,
                required model,
                required provider,
                required inferenceRepo,
                tools,
                toolChoice,
                temperature = 0.7,
                strategy,
              }) async {
                if (strategy != null) {
                  final toolCalls = [
                    ToolCall(
                      id: 'call-rec-empty',
                      type: 'function',
                      function: FunctionCall(
                        name: ProjectAgentToolNames.recommendNextSteps,
                        arguments: jsonEncode({'steps': <dynamic>[]}),
                      ),
                    ),
                  ];

                  final manager = mockConversationRepository.getConversation(
                    conversationId,
                  )!;
                  when(
                    () => manager.addToolResponse(
                      toolCallId: any(named: 'toolCallId'),
                      response: any(named: 'response'),
                    ),
                  ).thenReturn(null);

                  await strategy.processToolCalls(
                    toolCalls: toolCalls,
                    manager: manager,
                  );
                }
                return null;
              };

          await workflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );

          final captured = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured;

          expect(captured.whereType<ChangeSetEntity>(), isEmpty);
          expect(captured.whereType<ProjectRecommendationEntity>(), isEmpty);
        },
      );

      group('proposals the user has not decided yet', () {
        /// One `create_task` proposal, phrased identically every wake — the
        /// shape the accumulating "Proposed changes" band came in as.
        const proposal = ChangeItem(
          toolName: ProjectAgentToolNames.createTask,
          args: {'title': 'Define Launch Roadmap and Milestones'},
          humanSummary: 'Create task: Define Launch Roadmap and Milestones',
        );

        LedgerEntry openEntry(ChangeItem item) => LedgerEntry(
          changeSetId: 'set-previous',
          itemIndex: 0,
          toolName: item.toolName,
          args: item.args,
          humanSummary: item.humanSummary,
          fingerprint: ChangeItem.fingerprint(item),
          status: ChangeItemStatus.pending,
          createdAt: DateTime(2026, 3, 19),
        );

        ChangeSetEntity pendingSet(ChangeItem item) =>
            AgentDomainEntity.changeSet(
              id: 'set-previous',
              agentId: agentId,
              taskId: projectId,
              threadId: 'thread-previous',
              runKey: 'run-previous',
              status: ChangeSetStatus.pending,
              items: [item],
              createdAt: DateTime(2026, 3, 19),
              vectorClock: null,
            ) as ChangeSetEntity;

        void stubLedger(ProposalLedger ledger) {
          when(
            () => mockAgentRepository.getProposalLedger(
              any(),
              taskId: any(named: 'taskId'),
              changeSetFetchLimit: any(named: 'changeSetFetchLimit'),
              resolvedLimit: any(named: 'resolvedLimit'),
            ),
          ).thenAnswer((_) async => ledger);
        }

        /// Runs a wake in which the model issues [toolCalls], and returns
        /// everything the wake persisted.
        Future<List<Object?>> runWake(
          List<ToolCall> toolCalls, {
          void Function(List<Tool>? tools)? onTools,
        }) async {
          mockConversationRepository.sendMessageDelegate =
              ({
                required conversationId,
                required message,
                required model,
                required provider,
                required inferenceRepo,
                tools,
                toolChoice,
                temperature = 0.7,
                strategy,
              }) async {
                onTools?.call(tools);
                if (strategy != null) {
                  final manager = mockConversationRepository.getConversation(
                    conversationId,
                  )!;
                  when(
                    () => manager.addToolResponse(
                      toolCallId: any(named: 'toolCallId'),
                      response: any(named: 'response'),
                    ),
                  ).thenReturn(null);
                  await strategy.processToolCalls(
                    toolCalls: toolCalls,
                    manager: manager,
                  );
                }
                return null;
              };

          await workflow.execute(
            agentIdentity: testAgentIdentity,
            runKey: runKey,
            triggerTokens: {'entity-a'},
            threadId: threadId,
          );

          return verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured;
        }

        ToolCall createTaskCall(String title) => ToolCall(
          id: 'call-create',
          type: 'function',
          function: FunctionCall(
            name: ProjectAgentToolNames.createTask,
            arguments: jsonEncode({'title': title}),
          ),
        );

        test('writes a proposal that is genuinely new', () async {
          final captured = await runWake([
            createTaskCall('Define Launch Roadmap and Milestones'),
          ]);

          expect(captured.whereType<ChangeSetEntity>(), hasLength(1));
        });

        test('does not write one the user is already looking at', () async {
          // The bug: every wake wrote a fresh identical row, and the band grew
          // to thirteen copies of the same suggestion.
          stubLedger(
            ProposalLedger(open: [openEntry(proposal)], resolved: const []),
          );

          final captured = await runWake([
            createTaskCall('Define Launch Roadmap and Milestones'),
          ]);

          expect(captured.whereType<ChangeSetEntity>(), isEmpty);
        });

        test('does not write one the user already rejected', () async {
          stubLedger(
            ProposalLedger(
              open: const [],
              resolved: [
                LedgerEntry(
                  changeSetId: 'set-previous',
                  itemIndex: 0,
                  toolName: proposal.toolName,
                  args: proposal.args,
                  humanSummary: proposal.humanSummary,
                  fingerprint: ChangeItem.fingerprint(proposal),
                  status: ChangeItemStatus.rejected,
                  createdAt: DateTime(2026, 3, 19),
                  verdict: ChangeDecisionVerdict.rejected,
                ),
              ],
            ),
          );

          final captured = await runWake([
            createTaskCall('Define Launch Roadmap and Milestones'),
          ]);

          expect(captured.whereType<ChangeSetEntity>(), isEmpty);
        });

        test('still writes the other proposals of the same wake', () async {
          stubLedger(
            ProposalLedger(open: [openEntry(proposal)], resolved: const []),
          );

          final captured = await runWake([
            createTaskCall('Define Launch Roadmap and Milestones'),
            ToolCall(
              id: 'call-create-2',
              type: 'function',
              function: FunctionCall(
                name: ProjectAgentToolNames.createTask,
                arguments: jsonEncode({'title': 'Book the launch venue'}),
              ),
            ),
          ]);

          final sets = captured.whereType<ChangeSetEntity>();
          expect(sets, hasLength(1));
          expect(
            sets.single.items.single.args['title'],
            'Book the launch venue',
          );
        });

        test('withholds retract_suggestions when nothing is open', () async {
          List<Tool>? offered;
          await runWake(const [], onTools: (tools) => offered = tools);

          expect(offered, isNotNull);
          expect(
            offered!.map((tool) => tool.function.name),
            isNot(contains(ProjectAgentToolNames.retractSuggestions)),
          );
        });

        test('offers retract_suggestions when a proposal is open', () async {
          stubLedger(
            ProposalLedger(open: [openEntry(proposal)], resolved: const []),
          );
          List<Tool>? offered;
          await runWake(const [], onTools: (tools) => offered = tools);

          expect(offered, isNotNull);
          expect(
            offered!.map((tool) => tool.function.name),
            contains(ProjectAgentToolNames.retractSuggestions),
          );
        });

        test(
          'recommendation replacement owns staged recommendation retractions',
          () async {
            const recommendation = ChangeItem(
              toolName: ProjectAgentToolNames.recommendNextSteps,
              args: {
                'steps': [
                  {'title': 'Review the launch'},
                ],
              },
              humanSummary: 'Review the launch',
            );
            stubLedger(
              ProposalLedger(
                open: [openEntry(recommendation)],
                resolved: const [],
                pendingSets: [pendingSet(recommendation)],
              ),
            );
            when(
              () => mockAgentRepository.getPendingChangeSets(
                any(),
                taskId: any(named: 'taskId'),
              ),
            ).thenAnswer((_) async => [pendingSet(recommendation)]);
            when(
              () => mockAgentRepository.getEntity('set-previous'),
            ).thenAnswer((_) async => pendingSet(recommendation));
            final captured = await runWake([
              ToolCall(
                id: 'retract-recommendation',
                type: 'function',
                function: FunctionCall(
                  name: ProjectAgentToolNames.retractSuggestions,
                  arguments: jsonEncode({
                    'proposals': [
                      {
                        'fingerprint': ChangeItem.fingerprint(recommendation),
                        'reason': 'Superseded by the current next steps',
                      },
                    ],
                  }),
                ),
              ),
            ]);
            final sets = captured.whereType<ChangeSetEntity>().where(
              (set) => set.id == 'set-previous',
            );
            expect(sets, hasLength(1));
            expect(sets.single.items.single.status, ChangeItemStatus.retracted);
            expect(captured.whereType<ChangeDecisionEntity>(), isEmpty);
          },
        );

        test('applies a retraction the agent staged during the wake', () async {
          stubLedger(
            ProposalLedger(
              open: [openEntry(proposal)],
              resolved: const [],
              pendingSets: [pendingSet(proposal)],
            ),
          );
          when(
            () => mockAgentRepository.getPendingChangeSets(
              any(),
              taskId: any(named: 'taskId'),
            ),
          ).thenAnswer((_) async => [pendingSet(proposal)]);
          when(
            () => mockAgentRepository.getEntity('set-previous'),
          ).thenAnswer((_) async => pendingSet(proposal));

          final captured = await runWake([
            ToolCall(
              id: 'call-retract',
              type: 'function',
              function: FunctionCall(
                name: ProjectAgentToolNames.retractSuggestions,
                arguments: jsonEncode({
                  'proposals': [
                    {
                      'fingerprint': ChangeItem.fingerprint(proposal),
                      'reason': 'the user created this task by hand',
                    },
                  ],
                }),
              ),
            ),
          ]);

          final decision = captured.whereType<ChangeDecisionEntity>().single;
          expect(decision.verdict, ChangeDecisionVerdict.retracted);
          expect(decision.actor, DecisionActor.agent);
          expect(decision.retractionReason, contains('by hand'));
          final rewritten = captured.whereType<ChangeSetEntity>().firstWhere(
            (set) => set.id == 'set-previous',
          );
          expect(rewritten.items.single.status, ChangeItemStatus.retracted);
        });

        test(
          'leaves a proposal the agent retracted and re-proposed open',
          () async {
            // Retract-then-re-add is churn: the row would vanish and reappear
            // under the user's finger. The re-proposal is dropped as a duplicate
            // and the original is left exactly where it was.
            stubLedger(
              ProposalLedger(
                open: [openEntry(proposal)],
                resolved: const [],
                pendingSets: [pendingSet(proposal)],
              ),
            );
            when(
              () => mockAgentRepository.getPendingChangeSets(
                any(),
                taskId: any(named: 'taskId'),
              ),
            ).thenAnswer((_) async => [pendingSet(proposal)]);
            when(
              () => mockAgentRepository.getEntity('set-previous'),
            ).thenAnswer((_) async => pendingSet(proposal));

            final captured = await runWake([
              ToolCall(
                id: 'call-retract',
                type: 'function',
                function: FunctionCall(
                  name: ProjectAgentToolNames.retractSuggestions,
                  arguments: jsonEncode({
                    'proposals': [
                      {
                        'fingerprint': ChangeItem.fingerprint(proposal),
                        'reason': 'superseded',
                      },
                    ],
                  }),
                ),
              ),
              createTaskCall('Define Launch Roadmap and Milestones'),
            ]);

            expect(captured.whereType<ChangeDecisionEntity>(), isEmpty);
            expect(captured.whereType<ChangeSetEntity>(), isEmpty);
          },
        );

        test(
          'a ledger the database cannot produce does not fail the wake',
          () async {
            when(
              () => mockAgentRepository.getProposalLedger(
                any(),
                taskId: any(named: 'taskId'),
                changeSetFetchLimit: any(named: 'changeSetFetchLimit'),
                resolvedLimit: any(named: 'resolvedLimit'),
              ),
            ).thenThrow(Exception('ledger read failed'));

            final captured = await runWake([
              createTaskCall('Define Launch Roadmap and Milestones'),
            ]);

            // Degraded, not dead: the guard is gone for this wake, the proposal
            // is still written, and the report still lands.
            expect(captured.whereType<ChangeSetEntity>(), hasLength(1));
          },
        );
      });
    });
  });
}

/// Creates a minimal fake task entity for testing.
JournalEntity _fakeTaskEntity({
  String id = 'task-001',
  String title = 'Test Task',
  TaskStatus? status,
}) {
  return JournalEntity.task(
    meta: Metadata(
      id: id,
      createdAt: DateTime(2024, 6, 15),
      updatedAt: DateTime(2024, 6, 15),
      dateFrom: DateTime(2024, 6, 15),
      dateTo: DateTime(2024, 6, 15),
    ),
    data: TaskData(
      title: title,
      dateFrom: DateTime(2024, 6, 15),
      dateTo: DateTime(2024, 6, 15),
      status:
          status ??
          TaskStatus.open(
            id: 'status-t1',
            createdAt: DateTime(2024, 6, 15),
            utcOffset: 0,
          ),
      statusHistory: [],
    ),
  );
}

/// Creates a minimal fake project entity for testing.
JournalEntity _fakeProjectEntity() {
  return JournalEntity.project(
    meta: Metadata(
      id: 'project-001',
      createdAt: DateTime(2024, 6, 15),
      updatedAt: DateTime(2024, 6, 15),
      dateFrom: DateTime(2024, 6, 15),
      dateTo: DateTime(2024, 6, 15),
    ),
    data: ProjectData(
      title: 'Test Project',
      status: ProjectStatus.active(
        id: 'status-001',
        createdAt: DateTime(2024, 6, 15),
        utcOffset: 0,
      ),
      dateFrom: DateTime(2024, 6, 15),
      dateTo: DateTime(2024, 12, 31),
    ),
  );
}

/// Records [AgentInputCaptureService.captureWakeInputs] calls so wiring tests
/// can assert what the workflow captured, without a real log.
class _RecordingCaptureService implements AgentInputCaptureService {
  int callCount = 0;
  List<RenderedSource> sources = const [];

  @override
  Future<CaptureDelta> captureWakeInputs({
    required String agentId,
    required List<RenderedSource> sources,
    required DateTime at,
    String? threadId,
    String? runKey,
    List<AgentMessageEntity>? systemMessages,
    List<AgentLink>? links,
  }) async {
    callCount++;
    this.sources = sources;
    return const CaptureDelta(
      newPayloads: [],
      newReferences: [],
      retractedEntryIds: [],
    );
  }
}
