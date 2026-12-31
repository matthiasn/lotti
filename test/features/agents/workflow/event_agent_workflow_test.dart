import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/agents/service/soul_document_service.dart';
import 'package:lotti/features/agents/sync/agent_concurrent_resolver.dart';
import 'package:lotti/features/agents/tools/event_tool_definitions.dart';
import 'package:lotti/features/agents/workflow/episode_paragraph.dart';
import 'package:lotti/features/agents/workflow/event_agent_context_builder.dart';
import 'package:lotti/features/agents/workflow/event_agent_workflow.dart';
import 'package:lotti/features/agents/workflow/event_people_directory.dart';
import 'package:lotti/features/ai/database/embedding_store.dart';
import 'package:lotti/features/ai/model/inference_usage.dart';
import 'package:lotti/features/ai/repository/cloud_inference_wrapper.dart';
import 'package:lotti/features/ai/service/embedding_content_extractor.dart';
import 'package:lotti/features/ai_consumption/service/ai_attribution_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/logging_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/entity_factories.dart';
import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../../ai_consumption/test_utils.dart';
import '../../relationships/helpers/test_people.dart';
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
  late MockAgentTemplateService mockTemplateService;
  late EventAgentWorkflow workflow;

  const agentId = 'agent-001';
  const eventId = 'event-001';
  const runKey = 'run-key-001';
  const threadId = 'thread-001';

  final eventTime = DateTime(2026, 6, 20, 19, 30);

  final testAgentIdentity = makeTestIdentity(
    kind: 'event_agent',
    config: const AgentConfig(profileId: 'profile-001'),
  );

  final testAgentState = makeTestState(
    slots: const AgentSlots(activeEventId: eventId),
    awaitingContent: true,
  );
  final testAgentStateNoEvent = makeTestState();

  final testTemplate = makeTestTemplate(kind: AgentTemplateKind.eventAgent);
  final testTemplateVersion = makeTestTemplateVersion(
    directives: 'You narrate events.',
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

  JournalEntity eventEntity() => JournalEntity.event(
    meta: Metadata(
      id: eventId,
      createdAt: eventTime,
      updatedAt: eventTime,
      dateFrom: eventTime,
      dateTo: eventTime.add(const Duration(hours: 4)),
    ),
    data: const EventData(
      title: "Maya's 30th",
      stars: 4.5,
      status: EventStatus.completed,
    ),
    entryText: const EntryText(
      plainText: 'great night',
      markdown: 'great night',
    ),
  );

  EventAgentWorkflow buildWorkflow() => EventAgentWorkflow(
    domainLogger: MockDomainLogger(),
    agentRepository: mockAgentRepository,
    conversationRepository: mockConversationRepository,
    aiConfigRepository: mockAiConfigRepository,
    cloudInferenceRepository: mockCloudInferenceRepository,
    journalRepository: mockJournalRepository,
    syncService: mockSyncService,
    templateService: mockTemplateService,
  );

  /// A workflow wired with a real [DomainLogger] with the workflow domain
  /// enabled (so the gated logging lines execute) and an optional
  /// soul-document service.
  EventAgentWorkflow buildLoggedWorkflow({SoulDocumentService? soul}) =>
      EventAgentWorkflow(
        agentRepository: mockAgentRepository,
        conversationRepository: mockConversationRepository,
        aiConfigRepository: mockAiConfigRepository,
        cloudInferenceRepository: mockCloudInferenceRepository,
        journalRepository: mockJournalRepository,
        syncService: mockSyncService,
        templateService: mockTemplateService,
        soulDocumentService: soul,
        domainLogger: DomainLogger(loggingService: LoggingService())
          ..enabledDomains.add(LogDomain.agentWorkflow),
      );

  void stubProviderResolution() {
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
      () => mockAiConfigRepository.getConfigById('gemini-provider-001'),
    ).thenAnswer((_) async => geminiProvider);
    when(
      () => mockAiConfigRepository.getConfigsByType(AiConfigType.model),
    ).thenAnswer((_) async => [testModel]);
  }

  /// Drives the strategy to publish a recap (and optional observations /
  /// follow-up proposals) the way the LLM would, via the conversation delegate.
  void stubReportPublishingRun({
    List<String> observations = const [],
    List<String> followUpTitles = const [],
    List<String> suggestedPersonIds = const [],
    String? noteText,
    Map<String, dynamic>? duration,
    InferenceUsage? usage,
  }) {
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
            final manager = mockConversationRepository.getConversation(
              conversationId,
            )!;
            when(
              () => manager.addToolResponse(
                toolCallId: any(named: 'toolCallId'),
                response: any(named: 'response'),
              ),
            ).thenReturn(null);

            final calls = <ToolCall>[
              ToolCall(
                id: 'call-rpt',
                type: 'function',
                function: FunctionCall(
                  name: EventAgentToolNames.updateReport,
                  arguments: jsonEncode({
                    'oneLiner': "Maya's 30th, rooftop at dusk.",
                    'tldr': 'A warm rooftop birthday. 🎂',
                    'content': '# The night\nEveryone showed up.',
                    'episode': 'A Friday in May. The lift was out.',
                  }),
                ),
              ),
              if (observations.isNotEmpty)
                ToolCall(
                  id: 'call-obs',
                  type: 'function',
                  function: FunctionCall(
                    name: EventAgentToolNames.recordObservations,
                    arguments: jsonEncode({'observations': observations}),
                  ),
                ),
              for (var i = 0; i < suggestedPersonIds.length; i++)
                ToolCall(
                  id: 'call-person-$i',
                  type: 'function',
                  function: FunctionCall(
                    name: EventAgentToolNames.suggestPerson,
                    arguments: jsonEncode({
                      'personId': suggestedPersonIds[i],
                      'mention': 'Pip brought the sardines',
                    }),
                  ),
                ),
              if (noteText != null)
                ToolCall(
                  id: 'call-note',
                  type: 'function',
                  function: FunctionCall(
                    name: EventAgentToolNames.suggestNote,
                    arguments: jsonEncode({'text': noteText}),
                  ),
                ),
              if (duration != null)
                ToolCall(
                  id: 'call-duration',
                  type: 'function',
                  function: FunctionCall(
                    name: EventAgentToolNames.suggestEventDuration,
                    arguments: jsonEncode(duration),
                  ),
                ),
              for (var i = 0; i < followUpTitles.length; i++)
                ToolCall(
                  id: 'call-followup-$i',
                  type: 'function',
                  function: FunctionCall(
                    name: EventAgentToolNames.suggestFollowUpTask,
                    arguments: jsonEncode({'title': followUpTitles[i]}),
                  ),
                ),
            ];

            await strategy.processToolCalls(toolCalls: calls, manager: manager);
          }
          return usage;
        };
  }

  /// Stubs the forced-`update_report` retry flow: the first pass publishes
  /// nothing, and the retry — recognizable by the pinned [toolChoice] —
  /// publishes a recap (or throws, with [throwOnRetry]). Callers assert the
  /// retry fired via `sendMessageDelegateCallCount == 2`.
  void stubForcedRetryPublishing({
    InferenceUsage? firstPassUsage,
    InferenceUsage? retryUsage,
    String oneLiner = 'forced',
    String tldr = 'forced recap',
    String content = '# Forced\nrecovered.',
    bool throwOnRetry = false,
  }) {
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
            if (toolChoice == null) return firstPassUsage;
            if (throwOnRetry) {
              throw Exception('forced retry boom');
            }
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
                toolCalls: [
                  ToolCall(
                    id: 'call-forced',
                    type: 'function',
                    function: FunctionCall(
                      name: EventAgentToolNames.updateReport,
                      arguments: jsonEncode({
                        'oneLiner': oneLiner,
                        'tldr': tldr,
                        'content': content,
                      }),
                    ),
                  ),
                ],
                manager: manager,
              );
            }
            return retryUsage;
          };
  }

  setUp(() async {
    mockAgentRepository = MockAgentRepository();
    mockSyncService = MockAgentSyncService();
    mockConversationManager = MockConversationManager();
    mockConversationRepository = MockConversationRepository(
      mockConversationManager,
    );
    mockAiConfigRepository = MockAiConfigRepository();
    mockCloudInferenceRepository = MockCloudInferenceRepository();
    mockJournalRepository = MockJournalRepository();
    mockTemplateService = MockAgentTemplateService();

    registerAllFallbackValues();

    await setUpTestGetIt(
      additionalSetup: () {
        getIt.registerSingleton<PersistenceLogic>(MockPersistenceLogic());
      },
    );

    when(() => mockSyncService.upsertEntity(any())).thenAnswer((_) async {});
    stubAppendMilestone(mockSyncService);
    stubReconciledAgentState(mockSyncService, mockAgentRepository);
    when(() => mockAgentRepository.getEntitiesByIds(any())).thenAnswer((
      invocation,
    ) async {
      final ids = invocation.positionalArguments.first as Iterable<String>;
      final result = <String, AgentDomainEntity>{};
      for (final id in ids) {
        final entity = await mockAgentRepository.getEntity(id);
        if (entity != null) result[id] = entity;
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
      () => mockAgentRepository.getMessagesByKind(
        agentId,
        AgentMessageKind.observation,
        limit: eventObservationLookback,
      ),
    ).thenAnswer((_) async => []);
    when(
      () => mockAgentRepository.getReportHead(agentId, 'current'),
    ).thenAnswer((_) async => null);
    when(
      () => mockJournalRepository.getLinkedEntities(linkedTo: eventId),
    ).thenAnswer((_) async => []);
    when(() => mockConversationManager.messages).thenReturn([]);

    workflow = buildWorkflow();
  });

  tearDown(tearDownTestGetIt);

  Future<WakeResultLike> run() async {
    final result = await workflow.execute(
      agentIdentity: testAgentIdentity,
      runKey: runKey,
      triggerTokens: {eventId},
      threadId: threadId,
    );
    return (success: result.success, error: result.error);
  }

  group('early abort conditions', () {
    test('fails when agent state is null', () async {
      when(
        () => mockAgentRepository.getAgentState(agentId),
      ).thenAnswer((_) async => null);

      final result = await run();

      expect(result.success, isFalse);
      expect(result.error, contains('No agent state'));
      verifyNever(() => mockSyncService.upsertEntity(any()));
    });

    test('fails when there is no active event id', () async {
      when(
        () => mockAgentRepository.getAgentState(agentId),
      ).thenAnswer((_) async => testAgentStateNoEvent);

      final result = await run();

      expect(result.success, isFalse);
      expect(result.error, contains('No active event ID'));
      verifyNever(() => mockSyncService.upsertEntity(any()));
    });

    test('fails when the event entity is not found', () async {
      when(
        () => mockAgentRepository.getAgentState(agentId),
      ).thenAnswer((_) async => testAgentState);
      when(
        () => mockJournalRepository.getJournalEntityById(eventId),
      ).thenAnswer((_) async => null);

      final result = await run();

      expect(result.success, isFalse);
      expect(result.error, contains('Event not found'));
      verifyNever(() => mockSyncService.upsertEntity(any()));
    });

    test('ends before any model reads an event that waits for a yes', () async {
      when(
        () => mockAgentRepository.getAgentState(agentId),
      ).thenAnswer((_) async => testAgentState);
      final event = eventEntity() as JournalEvent;
      when(
        () => mockJournalRepository.getJournalEntityById(eventId),
      ).thenAnswer(
        (_) async => event.copyWith(
          data: event.data.copyWith(modelConsent: EventModelConsent.asked),
        ),
      );

      final result = await run();

      expect(result, (success: true, error: null));
      verifyNever(() => mockSyncService.upsertEntity(any()));
      verifyZeroInteractions(mockAiConfigRepository);
    });

    test('fails when no inference provider can be resolved', () async {
      when(
        () => mockAgentRepository.getAgentState(agentId),
      ).thenAnswer((_) async => testAgentState);
      when(
        () => mockJournalRepository.getJournalEntityById(eventId),
      ).thenAnswer((_) async => eventEntity());
      when(
        () => mockTemplateService.getTemplateForAgent(agentId),
      ).thenAnswer((_) async => null);

      final result = await run();

      expect(result.success, isFalse);
      expect(result.error, contains('No inference provider'));
      verifyNever(() => mockSyncService.upsertEntity(any()));
    });
  });

  group('successful execution', () {
    setUp(() {
      when(
        () => mockAgentRepository.getAgentState(agentId),
      ).thenAnswer((_) async => testAgentState);
      when(
        () => mockJournalRepository.getJournalEntityById(eventId),
      ).thenAnswer((_) async => eventEntity());
      stubProviderResolution();
    });

    test(
      'routes event inference through a stable opaque Mistral cache key',
      () async {
        stubReportPublishingRun();
        when(() => mockAiConfigRepository.getConfigById(geminiProvider.id))
            .thenAnswer(
              (_) async => geminiProvider.copyWith(
                inferenceProviderType: InferenceProviderType.mistral,
              ),
            );
        await run();
        final keys = mockConversationRepository.inferenceRepos
            .cast<CloudInferenceWrapper>()
            .map((repo) => repo.promptCacheKey)
            .toSet();
        expect(keys.single, matches(r'^[a-f0-9]{64}$'));
      },
    );

    test('the head move carries the head it replaces, so a head stamped by a '
        'clock running ahead still moves — ADR 0068 addendum', () async {
      stubReportPublishingRun();
      final existingHead = AgentDomainEntity.agentReportHead(
        id: 'existing-head-id',
        agentId: agentId,
        scope: AgentReportScopes.current,
        reportId: 'old-report-id',
        updatedAt: DateTime(2099),
        vectorClock: const VectorClock({'peer': 4}),
      ) as AgentReportHeadEntity;
      when(
        () => mockAgentRepository.getReportHead(agentId, 'current'),
      ).thenAnswer((_) async => existingHead);

      final result = await run();
      expect(result.success, isTrue);

      final head = verify(
        () => mockSyncService.upsertEntity(captureAny()),
      ).captured.whereType<AgentReportHeadEntity>().single;
      expect(head.id, 'existing-head-id');
      // What AgentSyncService persists for this write over the stored head.
      final resolved = resolveLocalAgentWrite(
        persisted: existingHead,
        write: head,
      ) as AgentReportHeadEntity;
      expect(resolved.reportId, isNot('old-report-id'));
      expect(resolved.reportId, head.reportId);
    });

    for (final (name, change, told) in [
      ('that took place', (JournalEvent event) => event, true),
      (
        'that lies ahead',
        (JournalEvent event) => event.copyWith(
          meta: event.meta.copyWith(dateFrom: DateTime(2199)),
        ),
        false,
      ),
      (
        'that was called off',
        (JournalEvent event) => event.copyWith(
          data: event.data.copyWith(status: EventStatus.cancelled),
        ),
        false,
      ),
    ]) {
      test('an event $name ${told ? 'gets its' : 'gets no'} episode', () async {
        stubReportPublishingRun();
        when(
          () => mockJournalRepository.getJournalEntityById(eventId),
        ).thenAnswer((_) async => change(eventEntity() as JournalEvent));
        expect((await run()).success, isTrue);
        final report = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured.whereType<AgentReportEntity>().single;
        expect(report.episode, told ? isNotNull : isNull);
      });
    }

    test(
      'persists the recap, updates the head, and clears the content gate',
      () async {
        stubReportPublishingRun();

        final result = await run();
        expect(result.success, isTrue);

        final captured = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured;

        final reports = captured.whereType<AgentReportEntity>().toList();
        expect(reports, hasLength(1));
        expect(reports.first.content, '# The night\nEveryone showed up.');
        expect(reports.first.tldr, 'A warm rooftop birthday. 🎂');
        expect(reports.first.oneLiner, "Maya's 30th, rooftop at dusk.");
        expect(reports.first.episode, 'A Friday in May. The lift was out.');
        // No health band / provenance for events.
        expect(reports.first.provenance, isEmpty);

        expect(captured.whereType<AgentReportHeadEntity>(), hasLength(1));

        // The run reached inference, so the awaiting-content gate is cleared.
        final states = captured.whereType<AgentStateEntity>().toList();
        expect(states, isNotEmpty);
        expect(states.last.awaitingContent, isFalse);

        // The wake-completed milestone was event-sourced.
        expect(
          capturedMilestones(mockSyncService),
          contains(AgentMilestone.wakeCompleted),
        );
      },
    );

    test('passes consumption owner ids to sendMessage when an '
        'AiInteractionCapture is registered', () async {
      final attribution = AiInteractionCaptureTestBench.create()
        ..register()
        ..seedAgentWake(
          wakeRunKey: runKey,
          agentId: agentId,
          taskId: eventId,
          categoryId: 'cat-event-001',
        );
      // The event's own category is what consumption is attributed to.
      final event = eventEntity();
      when(
        () => mockJournalRepository.getJournalEntityById(eventId),
      ).thenAnswer(
        (_) async => event.copyWith(
          meta: event.meta.copyWith(categoryId: 'cat-event-001'),
        ),
      );
      stubReportPublishingRun();

      when(
        () => attribution.service.finalize(any()),
      ).thenThrow(StateError('projection unavailable'));

      final result = await run();

      expect(result.success, isTrue);
      expect(mockConversationRepository.lastConsumptionAgentId, agentId);
      expect(mockConversationRepository.lastConsumptionTaskId, eventId);
      expect(
        mockConversationRepository.lastConsumptionCategoryId,
        'cat-event-001',
      );
      expect(mockConversationRepository.lastConsumptionWakeRunKey, runKey);
      expect(mockConversationRepository.lastConsumptionThreadId, threadId);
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
      final reports = verify(
        () => mockSyncService.upsertEntity(captureAny()),
      ).captured.whereType<AgentReportEntity>();
      expect(reports, hasLength(1));
      expect(reports.single.provenance, contains(aiAttributionProvenanceKey));
      verify(() => attribution.service.finalize(any())).called(1);
    });

    test(
      'terminalizes carrier-less attribution when no report is produced',
      () async {
        final attribution = AiInteractionCaptureTestBench.create()
          ..register()
          ..seedAgentWake(
            wakeRunKey: runKey,
            agentId: agentId,
            taskId: eventId,
          );
        mockConversationRepository
          ..maxDelegateCalls = 2
          ..sendMessageDelegate = ({
            required conversationId,
            required message,
            required model,
            required provider,
            required inferenceRepo,
            tools,
            toolChoice,
            temperature = 0.7,
            strategy,
          }) async => null;

        final result = await run();

        expect(result.success, isFalse);
        verify(
          () => attribution.service.prepareCompletion(
            attributionId: agentWakeAttributionId(runKey),
            outputs: const [],
            status: AiWorkStatus.partial,
            errorCode: 'output_carrier_unavailable',
          ),
        ).called(1);
        verify(() => attribution.service.finalize(any())).called(1);
      },
    );

    test(
      'preserves the no-report result when terminalization also fails',
      () async {
        final attribution = AiInteractionCaptureTestBench.create()
          ..register()
          ..seedAgentWake(
            wakeRunKey: runKey,
            agentId: agentId,
            taskId: eventId,
          );
        mockConversationRepository
          ..maxDelegateCalls = 2
          ..sendMessageDelegate = ({
            required conversationId,
            required message,
            required model,
            required provider,
            required inferenceRepo,
            tools,
            toolChoice,
            temperature = 0.7,
            strategy,
          }) async => null;
        when(
          () => attribution.service.prepareCompletion(
            attributionId: any(named: 'attributionId'),
            outputs: any(named: 'outputs'),
            status: any(named: 'status'),
            errorCode: any(named: 'errorCode'),
          ),
        ).thenThrow(StateError('projection unavailable'));

        final result = await run();

        expect(result.success, isFalse);
        verify(
          () => attribution.service.prepareCompletion(
            attributionId: agentWakeAttributionId(runKey),
            outputs: const [],
            status: AiWorkStatus.partial,
            errorCode: 'output_carrier_unavailable',
          ),
        ).called(1);
      },
    );

    test('persists observations recorded during the wake', () async {
      stubReportPublishingRun(observations: ['send the album to the group']);

      await run();

      final captured = verify(
        () => mockSyncService.upsertEntity(captureAny()),
      ).captured;
      final payloads = captured
          .whereType<AgentMessagePayloadEntity>()
          .where((p) => p.content['text'] == 'send the album to the group')
          .toList();
      expect(payloads, hasLength(1));
    });

    test(
      'persists the final assistant thought and the wake token usage',
      () async {
        // The conversation leaves a final assistant message (the agent's thought)
        // and reports token usage with data.
        when(() => mockConversationManager.messages).thenReturn(const [
          AssistantMessage(
            content: 'I wove the linked photos and notes into a warm recap.',
          ),
        ]);
        stubReportPublishingRun(
          usage: const InferenceUsage(inputTokens: 120, outputTokens: 80),
        );

        final result = await run();
        expect(result.success, isTrue);

        final captured = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured;

        // The final response is persisted as a thought payload + a thought-kind
        // message that links to it.
        final thoughtPayloads = captured
            .whereType<AgentMessagePayloadEntity>()
            .where(
              (p) =>
                  p.content['text'] ==
                  'I wove the linked photos and notes into a warm recap.',
            )
            .toList();
        expect(thoughtPayloads, hasLength(1));
        final thoughtMessages = captured
            .whereType<AgentMessageEntity>()
            .where(
              (m) =>
                  m.kind == AgentMessageKind.thought &&
                  m.contentEntryId == thoughtPayloads.single.id,
            )
            .toList();
        expect(thoughtMessages, hasLength(1));

        // Token usage is event-sourced for accounting.
        final usage = captured.whereType<WakeTokenUsageEntity>().toList();
        expect(usage, hasLength(1));
        expect(usage.single.inputTokens, 120);
        expect(usage.single.outputTokens, 80);
      },
    );

    test(
      'indexes the recap under the event, so a meaning search finds it',
      () async {
        final journalDb = MockJournalDb();
        final store = MockEmbeddingStore();
        final repository = MockOnDeviceEmbeddingRepository();
        stubEmbeddingRegisters(store);
        when(
          () => journalDb.journalEntityById(eventId),
        ).thenAnswer((_) async => eventEntity());
        when(repository.isInstalled).thenAnswer((_) async => true);
        when(() => repository.modelId).thenReturn('test-embedding-model');
        when(() => store.getContentHash(any())).thenReturn(null);
        when(() => repository.embedDocument(any())).thenAnswer(
          (_) async => Float32List.fromList(
            List<double>.filled(kEmbeddingDimensions, 0.25),
          ),
        );
        when(
          () => store.replaceEntityEmbeddings(
            entityId: any(named: 'entityId'),
            entityType: any(named: 'entityType'),
            modelId: any(named: 'modelId'),
            contentHash: any(named: 'contentHash'),
            embeddings: any(named: 'embeddings'),
            categoryId: any(named: 'categoryId'),
            taskId: any(named: 'taskId'),
            subtype: any(named: 'subtype'),
            register: any(named: 'register'),
          ),
        ).thenAnswer((_) async {});
        when(
          () => store.agentReportIdsForTask(eventId),
        ).thenAnswer((_) async => {});
        workflow = EventAgentWorkflow(
          domainLogger: MockDomainLogger(),
          agentRepository: mockAgentRepository,
          conversationRepository: mockConversationRepository,
          aiConfigRepository: mockAiConfigRepository,
          cloudInferenceRepository: mockCloudInferenceRepository,
          journalRepository: mockJournalRepository,
          syncService: mockSyncService,
          templateService: mockTemplateService,
          journalDb: journalDb,
          embeddingStore: store,
          embeddingRepository: repository,
        );
        stubReportPublishingRun();

        final result = await run();

        expect(result.success, isTrue);
        final report = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured.whereType<AgentReportEntity>().single;
        verify(
          () => store.replaceEntityEmbeddings(
            entityId: report.id,
            entityType: kEntityTypeAgentReport,
            modelId: any(named: 'modelId'),
            contentHash: any(named: 'contentHash'),
            embeddings: any(named: 'embeddings'),
            categoryId: any(named: 'categoryId'),
            taskId: eventId,
            subtype: AgentReportScopes.current,
            register: any(named: 'register'),
          ),
        ).called(1);
      },
    );

    for (final earlierNotePending in [false, true]) {
      test(
        earlierNotePending
            ? "a note while an earlier wake's note awaits the user is not "
                  'suggested again'
            : 'a suggested note becomes a pending change set on the event',
        () async {
          when(
            () => mockAgentRepository.getPendingChangeSets(
              agentId,
              taskId: eventId,
              limit: any(named: 'limit'),
            ),
          ).thenAnswer(
            (_) async => [
              if (earlierNotePending)
                makeTestChangeSet(
                  taskId: eventId,
                  items: const [
                    ChangeItem(
                      toolName: EventAgentToolNames.suggestNote,
                      args: {'text': 'The earlier account.'},
                      humanSummary: 'Add a note: The earlier account.',
                    ),
                  ],
                ),
            ],
          );
          stubReportPublishingRun(noteText: 'We skated until dusk.');

          await run();

          final changeSets = verify(
            () => mockSyncService.upsertEntity(captureAny()),
          ).captured.whereType<ChangeSetEntity>().toList();
          if (earlierNotePending) {
            expect(changeSets, isEmpty);
          } else {
            expect(
              changeSets.single.items.single.args['text'],
              'We skated until dusk.',
            );
          }
        },
      );
    }

    test("a later recording's time replaces the pending photo suggestion, and "
        'the event itself is left alone', () async {
      final photoBased = makeTestChangeSet(
        id: 'set-photo',
        taskId: eventId,
        items: const [
          ChangeItem(
            toolName: EventAgentToolNames.suggestEventDuration,
            args: {
              'startTime': '2026-12-19T15:00:00.000',
              'endTime': '2026-12-19T18:15:00.000',
              'rationale': 'From the photos.',
            },
            humanSummary: 'x',
          ),
        ],
      );
      when(
        () => mockAgentRepository.getPendingChangeSets(
          agentId,
          taskId: eventId,
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => [photoBased]);
      when(() => mockSyncService.repository).thenReturn(mockAgentRepository);
      when(
        () => mockAgentRepository.getEntity('set-photo'),
      ).thenAnswer((_) async => photoBased);
      when(
        () => mockAgentRepository.getChangeDecisions(
          any(),
          taskId: any(named: 'taskId'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => const []);
      final recordedAt = DateTime(2026, 12, 21, 9);
      when(
        () => mockJournalRepository.getLinkedEntities(linkedTo: eventId),
      ).thenAnswer(
        (_) async => [
          JournalEntity.journalAudio(
            meta: Metadata(
              id: 'memo',
              createdAt: recordedAt,
              updatedAt: recordedAt,
              dateFrom: recordedAt,
              dateTo: recordedAt,
            ),
            data: AudioData(
              dateFrom: recordedAt,
              dateTo: recordedAt,
              audioFile: 'memo.m4a',
              audioDirectory: '/audio/',
              duration: const Duration(seconds: 30),
            ),
            entryText: const EntryText(
              plainText: 'On the 19th it really went from two to seven.',
            ),
          ),
        ],
      );
      stubReportPublishingRun(
        duration: {
          'startTime': '2026-12-19T14:00',
          'endTime': '2026-12-19T19:00',
          'firstDay': '2026-12-19',
          'lastDay': '2026-12-19',
          'dateQuote': 'on the 19th',
          'startQuote': 'from two',
          'endQuote': 'to seven',
          'rationale': 'You said two to seven.',
        },
      );

      await run();

      final written = verify(
        () => mockSyncService.upsertEntity(captureAny()),
      ).captured;
      final [retired, replacement] = written
          .whereType<ChangeSetEntity>()
          .toList();
      expect(retired.id, 'set-photo');
      expect(retired.items.single.status, ChangeItemStatus.retracted);
      expect(replacement.status, ChangeSetStatus.pending);
      expect(
        replacement.items.single.args['startTime'],
        '2026-12-19T14:00:00.000',
      );
      expect(
        written.whereType<ChangeDecisionEntity>().single.verdict,
        ChangeDecisionVerdict.retracted,
      );
      verifyNever(
        () => mockJournalRepository.updateJournalEntityDate(
          any(),
          dateFrom: any(named: 'dateFrom'),
          dateTo: any(named: 'dateTo'),
        ),
      );
    });

    test(
      'persists suggested follow-ups as a pending change set on the event',
      () async {
        stubReportPublishingRun(
          followUpTitles: ['Share the album with the group'],
        );
        // Checked against the event's tasks and earlier follow-ups first.
        when(
          () => mockJournalRepository.getLinkedEntitiesIncludingPrivate(
            linkedTo: any(named: 'linkedTo'),
          ),
        ).thenAnswer((_) async => const []);
        when(
          () => mockAgentRepository.getPendingChangeSets(
            any(),
            taskId: any(named: 'taskId'),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer((_) async => const []);
        when(
          () => mockAgentRepository.getChangeDecisions(
            any(),
            taskId: any(named: 'taskId'),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer((_) async => const []);

        await run();

        final captured = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured;
        final changeSets = captured.whereType<ChangeSetEntity>().toList();
        expect(changeSets, hasLength(1));
        expect(changeSets.single.taskId, eventId);
        expect(changeSets.single.status, ChangeSetStatus.pending);
        final item = changeSets.single.items.single;
        expect(item.toolName, EventAgentToolNames.suggestFollowUpTask);
        expect(item.humanSummary, contains('Share the album with the group'));
      },
    );

    test(
      'a person the event names becomes a pending suggestion on the event, '
      'checked against the people the user keeps',
      () async {
        when(mockJournalRepository.getRelationships).thenAnswer(
          (_) async => [
            makeTestPerson(id: 'pip', title: 'Pip Penguin', nickname: 'Pip'),
            makeTestPerson(id: 'rocko', title: 'Rocko'),
          ],
        );
        when(
          () => mockJournalRepository.getTypedLinksForTaskIds(
            any(),
            linkTypes: any(named: 'linkTypes'),
          ),
        ).thenAnswer((_) async => const []);
        when(
          () => mockAgentRepository.getPendingChangeSets(
            any(),
            taskId: any(named: 'taskId'),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer((_) async => const []);
        when(
          () => mockAgentRepository.getChangeDecisions(
            any(),
            taskId: any(named: 'taskId'),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer((_) async => const []);
        // A real person, and an id the model made up.
        stubReportPublishingRun(suggestedPersonIds: ['pip', 'made-up']);

        await run();

        final changeSets = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured.whereType<ChangeSetEntity>().toList();
        expect(changeSets, hasLength(1));
        expect(changeSets.single.taskId, eventId);
        final item = changeSets.single.items.single;
        expect(item.toolName, EventAgentToolNames.suggestPerson);
        expect(item.args['personId'], 'pip');
        expect(item.args['personName'], 'Pip Penguin');
        expect(item.humanSummary, 'Add Pip Penguin to the event');
        // The directory was read for the agent's own event.
        verify(
          () => mockAgentRepository.getPendingChangeSets(
            any(),
            taskId: eventId,
            limit: any(named: 'limit'),
          ),
        ).called(1);
      },
    );

    test('forces a recap when the first pass publishes none', () async {
      stubForcedRetryPublishing();

      final result = await run();
      expect(result.success, isTrue);
      // The forced retry fired, with a turn of its own.
      expect(mockConversationRepository.sendMessageDelegateCallCount, 2);
      expect(mockConversationRepository.turnBudgets, [null, 1]);

      final captured = verify(
        () => mockSyncService.upsertEntity(captureAny()),
      ).captured;
      final reports = captured.whereType<AgentReportEntity>().toList();
      expect(reports, hasLength(1));
      expect(reports.single.content, '# Forced\nrecovered.');
    });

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
          when(() => mockAgentRepository.getLatestReport(any(), any()))
              .thenAnswer(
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
          stubReportPublishingRun();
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
                          name: EventAgentToolNames.updateReport,
                          arguments: jsonEncode(const {
                            'oneLiner': 'a',
                            'tldr': 'b',
                            'content': 'New.',
                          }),
                        ),
                      ),
                    ],
                    manager: mockConversationManager,
                  );

                  return const InferenceUsage(inputTokens: 5, outputTokens: 2);
                };

          expect((await run()).success, reported);
          final saved = verify(() => mockSyncService.upsertEntity(captureAny()))
              .captured;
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
              EventAgentToolNames.updateReport,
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

    test('keeps the gate armed and counts a failure when even the retry '
        'produces no recap', () async {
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
      }) async => null; // never publishes a recap

      final result = await run();
      // A wake that produced no recap — even after the forced retry — is a
      // failure, not a no-op success.
      expect(result.success, isFalse);

      final captured = verify(
        () => mockSyncService.upsertEntity(captureAny()),
      ).captured;
      expect(captured.whereType<AgentReportEntity>(), isEmpty);

      // The content gate stays armed (input state had awaitingContent: true) so
      // a later content arrival re-triggers the agent instead of leaving the
      // event with a permanently empty recap, and the failure is counted.
      final states = captured.whereType<AgentStateEntity>().toList();
      expect(states.last.awaitingContent, isTrue);
      expect(states.last.consecutiveFailureCount, 1);

      // No wake-completed milestone for a wake that completed nothing.
      verifyNever(
        () => mockSyncService.appendMilestone(
          agentId: any(named: 'agentId'),
          milestone: AgentMilestone.wakeCompleted,
          createdAt: any(named: 'createdAt'),
          threadId: any(named: 'threadId'),
          runKey: any(named: 'runKey'),
        ),
      );
    });

    test('increments the failure count when the conversation throws', () async {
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
      }) async => throw Exception('inference exploded');

      final result = await run();

      expect(result.success, isFalse);
      final captured = verify(
        () => mockSyncService.upsertEntity(captureAny()),
      ).captured;
      final states = captured.whereType<AgentStateEntity>().toList();
      expect(states.last.consecutiveFailureCount, 1);
    });
  });

  group('resilience + edge paths (domain logger configured)', () {
    setUp(() {
      when(
        () => mockAgentRepository.getAgentState(agentId),
      ).thenAnswer((_) async => testAgentState);
      when(
        () => mockJournalRepository.getJournalEntityById(eventId),
      ).thenAnswer((_) async => eventEntity());
      stubProviderResolution();
    });

    test(
      'swallows a failed user-message persist and still lands the recap',
      () async {
        stubProviderResolution();
        stubReportPublishingRun();
        // Only the user-kind message write fails; everything else succeeds.
        when(() => mockSyncService.upsertEntity(any())).thenAnswer((inv) async {
          final entity = inv.positionalArguments.first;
          if (entity is AgentMessageEntity &&
              entity.kind == AgentMessageKind.user) {
            throw Exception('user persist boom');
          }
        });

        final result = await buildLoggedWorkflow().execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {eventId},
          threadId: threadId,
        );

        expect(result.success, isTrue);
      },
    );

    test(
      'swallows a failed provenance write and still lands the recap',
      () async {
        stubProviderResolution();
        stubReportPublishingRun();
        when(
          () => mockAgentRepository.updateWakeRunTemplate(
            any(),
            any(),
            any(),
            resolvedModelId: any(named: 'resolvedModelId'),
            soulId: any(named: 'soulId'),
            soulVersionId: any(named: 'soulVersionId'),
          ),
        ).thenThrow(Exception('provenance boom'));

        final result = await buildLoggedWorkflow().execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {eventId},
          threadId: threadId,
        );

        expect(result.success, isTrue);
      },
    );

    test(
      'merges token usage across the first pass and the forced retry',
      () async {
        stubProviderResolution();
        // Allow the forced retry to actually invoke the delegate a second time.
        // First pass: usage but no recap. Forced retry (toolChoice set): publishes
        // the recap and reports more usage → the two are merged.
        stubForcedRetryPublishing(
          firstPassUsage: const InferenceUsage(
            inputTokens: 100,
            outputTokens: 50,
          ),
          retryUsage: const InferenceUsage(inputTokens: 10, outputTokens: 5),
          oneLiner: 'one',
          tldr: 'two',
          content: 'three',
        );

        final result = await buildLoggedWorkflow().execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {eventId},
          threadId: threadId,
        );

        expect(result.success, isTrue);
        final usage = verify(
          () => mockSyncService.upsertEntity(captureAny()),
        ).captured.whereType<WakeTokenUsageEntity>().toList();
        expect(usage, hasLength(1));
        // 100+10 in, 50+5 out — proves the merge ran.
        expect(usage.single.inputTokens, 110);
        expect(usage.single.outputTokens, 55);
      },
    );

    test(
      'swallows a failed token-usage persist and still lands the recap',
      () async {
        stubProviderResolution();
        stubReportPublishingRun(
          usage: const InferenceUsage(inputTokens: 100, outputTokens: 50),
        );
        when(() => mockSyncService.upsertEntity(any())).thenAnswer((inv) async {
          if (inv.positionalArguments.first is WakeTokenUsageEntity) {
            throw Exception('usage persist boom');
          }
        });

        final result = await buildLoggedWorkflow().execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {eventId},
          threadId: threadId,
        );

        expect(result.success, isTrue);
      },
    );

    test(
      'logs and fails the wake when the failure-count write also throws',
      () async {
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
        }) async => throw Exception('inference exploded');
        // The error-path failure-count write then also throws → inner catch logs.
        when(() => mockSyncService.upsertEntity(any())).thenAnswer((inv) async {
          if (inv.positionalArguments.first is AgentStateEntity) {
            throw Exception('state persist boom');
          }
        });

        final result = await buildLoggedWorkflow().execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {eventId},
          threadId: threadId,
        );

        expect(result.success, isFalse);
      },
    );

    test('fails the wake when the forced report retry itself throws', () async {
      stubProviderResolution();
      // First pass publishes nothing; the forced retry (toolChoice set) throws.
      stubForcedRetryPublishing(throwOnRetry: true);

      final result = await buildLoggedWorkflow().execute(
        agentIdentity: testAgentIdentity,
        runKey: runKey,
        triggerTokens: {eventId},
        threadId: threadId,
      );

      // No recap produced → failed wake (and the retry failure was logged).
      expect(result.success, isFalse);
    });

    test(
      'resolves the active soul for the template when a soul service is set',
      () async {
        stubProviderResolution();
        stubReportPublishingRun();
        final soul = MockSoulDocumentService();
        when(
          () => soul.resolveActiveSoulForTemplate(any()),
        ).thenAnswer((_) async => null);

        final result = await buildLoggedWorkflow(soul: soul).execute(
          agentIdentity: testAgentIdentity,
          runKey: runKey,
          triggerTokens: {eventId},
          threadId: threadId,
        );

        expect(result.success, isTrue);
        verify(
          () => soul.resolveActiveSoulForTemplate(testTemplate.id),
        ).called(1);
      },
    );

    group('hasPendingNote', () {
      ChangeItem item(String toolName, ChangeItemStatus status) => ChangeItem(
        toolName: toolName,
        args: const {'text': 'We skated.'},
        humanSummary: 'x',
        status: status,
      );

      Future<bool> pendingWith(List<ChangeItem> items) {
        when(
          () => mockAgentRepository.getPendingChangeSets(
            agentId,
            taskId: eventId,
            limit: EventPeopleDirectory.historyWindow,
          ),
        ).thenAnswer(
          (_) async => [makeTestChangeSet(taskId: eventId, items: items)],
        );
        return EventAgentWorkflow.hasPendingNote(
          agentRepository: mockAgentRepository,
          agentId: agentId,
          eventId: eventId,
        );
      }

      test('a pending note in a pending set awaits the user', () async {
        expect(
          await pendingWith([
            item(EventAgentToolNames.suggestPerson, ChangeItemStatus.pending),
            item(EventAgentToolNames.suggestNote, ChangeItemStatus.pending),
          ]),
          isTrue,
        );
      });

      test('a confirmed or dismissed note, or none, does not', () async {
        expect(
          await pendingWith([
            item(EventAgentToolNames.suggestNote, ChangeItemStatus.confirmed),
            item(EventAgentToolNames.suggestNote, ChangeItemStatus.rejected),
            item(
              EventAgentToolNames.suggestFollowUpTask,
              ChangeItemStatus.pending,
            ),
          ]),
          isFalse,
        );
      });
    });

    group('followUpTitles', () {
      test("are the event's live linked tasks, and the follow-ups awaiting "
          'the user or dismissed — normalized', () async {
        when(
          () => mockJournalRepository.getLinkedEntitiesIncludingPrivate(
            linkedTo: eventId,
          ),
        ).thenAnswer(
          (_) async => [
            // Private, read all the same.
            TestTaskFactory.create(
              id: 't1',
              title: '  Thank PIP ',
              private: true,
            ),
            () {
              final deleted = TestTaskFactory.create(
                id: 't2',
                title: 'Deleted task',
              );
              return deleted.copyWith(
                meta: deleted.meta.copyWith(deletedAt: DateTime(2024, 3, 16)),
              );
            }(),
          ],
        );
        when(
          () => mockAgentRepository.getPendingChangeSets(
            agentId,
            taskId: eventId,
            limit: EventPeopleDirectory.historyWindow,
          ),
        ).thenAnswer(
          (_) async => [
            makeTestChangeSet(
              taskId: eventId,
              items: const [
                ChangeItem(
                  toolName: EventAgentToolNames.suggestFollowUpTask,
                  args: {'title': 'Share   the album'},
                  humanSummary: 'x',
                ),
                ChangeItem(
                  toolName: EventAgentToolNames.suggestFollowUpTask,
                  args: {'title': 'Confirmed already'},
                  humanSummary: 'x',
                  status: ChangeItemStatus.confirmed,
                ),
                ChangeItem(
                  toolName: EventAgentToolNames.suggestNote,
                  args: {'title': 'Not a follow-up'},
                  humanSummary: 'x',
                ),
              ],
            ),
          ],
        );
        when(
          () => mockAgentRepository.getChangeDecisions(
            agentId,
            taskId: eventId,
            limit: EventPeopleDirectory.historyWindow,
          ),
        ).thenAnswer(
          (_) async => [
            makeTestChangeDecision(
              taskId: eventId,
              toolName: EventAgentToolNames.suggestFollowUpTask,
              verdict: ChangeDecisionVerdict.rejected,
              args: const {'title': 'Book the next skate'},
            ),
            // A confirmed one is a linked task — or deleted since, and free.
            makeTestChangeDecision(
              id: 'cd-2',
              taskId: eventId,
              toolName: EventAgentToolNames.suggestFollowUpTask,
              args: const {'title': 'Confirmed and deleted'},
            ),
          ],
        );

        expect(
          await EventAgentWorkflow.followUpTitles(
            agentRepository: mockAgentRepository,
            journalRepository: mockJournalRepository,
            agentId: agentId,
            eventId: eventId,
          ),
          {'thank pip', 'share the album', 'book the next skate'},
        );
      });
    });

    test('buildHumanSummary labels follow-up proposals and falls back', () {
      expect(
        EventAgentWorkflow.buildHumanSummary(
          EventAgentToolNames.suggestFollowUpTask,
          {'title': '  Share the album  '},
        ),
        'Follow-up task: Share the album',
      );
      expect(
        EventAgentWorkflow.buildHumanSummary(
          EventAgentToolNames.suggestFollowUpTask,
          {'title': '   '},
        ),
        'Suggest a follow-up task',
      );
      expect(
        EventAgentWorkflow.buildHumanSummary(
          EventAgentToolNames.suggestPerson,
          {'personId': 'pip', 'personName': 'Pip Penguin'},
        ),
        'Add Pip Penguin to the event',
      );
      expect(
        EventAgentWorkflow.buildHumanSummary(
          EventAgentToolNames.suggestPerson,
          {'personId': 'pip'},
        ),
        'Suggest a person for the event',
      );
      expect(
        EventAgentWorkflow.buildHumanSummary(
          EventAgentToolNames.suggestNote,
          {'text': '  We skated until dusk.  '},
        ),
        'Add a note: We skated until dusk.',
      );
      expect(
        EventAgentWorkflow.buildHumanSummary(
          EventAgentToolNames.suggestNote,
          {'text': '  '},
        ),
        'Suggest a note for the event',
      );
      expect(
        EventAgentWorkflow.buildHumanSummary(
          EventAgentToolNames.suggestEventDuration,
          {'startTime': '2026-12-19T15:00', 'endTime': '2026-12-19T18:00'},
        ),
        "Set the event's time to 2026-12-19T15:00 – 2026-12-19T18:00",
      );
      // Defensive fallback for any other (future) deferred tool name.
      expect(
        EventAgentWorkflow.buildHumanSummary('some_other_tool', const {}),
        'Deferred: some_other_tool',
      );
    });
  });

  group('forced-retry consumption attribution', () {
    setUp(() {
      when(
        () => mockAgentRepository.getAgentState(agentId),
      ).thenAnswer((_) async => testAgentState);
      stubProviderResolution();
    });

    test('the forced update_report retry carries the consumption owner ids '
        'when capture is registered', () async {
      AiInteractionCaptureTestBench.create()
        ..register()
        ..seedAgentWake(
          wakeRunKey: runKey,
          agentId: agentId,
          taskId: eventId,
          categoryId: 'cat-event-001',
        );
      final event = eventEntity();
      when(
        () => mockJournalRepository.getJournalEntityById(eventId),
      ).thenAnswer(
        (_) async => event.copyWith(
          meta: event.meta.copyWith(categoryId: 'cat-event-001'),
        ),
      );

      // First pass publishes nothing; only the forced retry (toolChoice
      // pinned to update_report) lands the recap.
      stubForcedRetryPublishing();

      final result = await run();

      expect(result.success, isTrue);
      // Both the first pass and the forced retry went out.
      expect(mockConversationRepository.sendMessageDelegateCallCount, 2);
      // The fake records the ids of the most recent sendMessage — the
      // retry — proving the second call was attributed too.
      expect(mockConversationRepository.lastConsumptionAgentId, agentId);
      expect(mockConversationRepository.lastConsumptionTaskId, eventId);
      expect(
        mockConversationRepository.lastConsumptionCategoryId,
        'cat-event-001',
      );
      expect(mockConversationRepository.lastConsumptionWakeRunKey, runKey);
      expect(mockConversationRepository.lastConsumptionThreadId, threadId);
    });
  });
}

typedef WakeResultLike = ({bool success, String? error});
