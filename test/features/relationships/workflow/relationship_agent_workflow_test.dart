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
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/classes/relationship_trigger_tokens.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/agents/memory/observation_digest_service.dart';
import 'package:lotti/features/agents/model/agent_report_provenance.dart';
import 'package:lotti/features/agents/sync/agent_concurrent_resolver.dart';
import 'package:lotti/features/agents/workflow/wake_result.dart';
import 'package:lotti/features/ai/model/inference_usage.dart';
import 'package:lotti/features/ai/repository/cloud_inference_wrapper.dart';
import 'package:lotti/features/ai_consumption/service/ai_attribution_service.dart';
import 'package:lotti/features/ai_consumption/service/ai_interaction_capture.dart';
import 'package:lotti/features/relationships/model/relationship_calendar.dart';
import 'package:lotti/features/relationships/model/relationship_health_metrics.dart';
import 'package:lotti/features/relationships/runtime/relationship_agent_phase_a.dart';
import 'package:lotti/features/relationships/workflow/relationship_agent_contract.dart';
import 'package:lotti/features/relationships/workflow/relationship_agent_workflow.dart';
import 'package:lotti/features/relationships/workflow/relationship_facts_renderer.dart';
import 'package:lotti/features/relationships/workflow/relationship_memory.dart';
import 'package:lotti/features/relationships/workflow/relationship_observation_memory.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../agents/test_data/entity_factories.dart';
import '../../agents/workflow/task_agent_workflow_test_helpers.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  const relationshipId = 'person-1';
  final agentId = relationshipAgentIdFor(relationshipId);
  final testDate = DateTime(2026, 8, 1, 9);
  final now = DateTime(2026, 8, 16, 12);

  late MockAgentRepository repository;
  late MockAgentSyncService syncService;
  late MockRelationshipRepository relationshipRepository;
  late MockAiConfigRepository aiConfigRepository;
  late MockConversationManager conversationManager;
  late MockConversationRepository conversationRepository;
  late List<AgentDomainEntity> upserts;
  late RelationshipAgentWorkflow workflow;

  AgentIdentityEntity identity() => AgentDomainEntity.agent(
    id: agentId,
    agentId: agentId,
    kind: AgentKinds.relationshipAgent,
    displayName: 'Anna',
    lifecycle: AgentLifecycle.active,
    mode: AgentInteractionMode.autonomous,
    allowedCategoryIds: const {},
    currentStateId: '$agentId:state',
    config: const AgentConfig(),
    createdAt: testDate,
    updatedAt: testDate,
    vectorClock: null,
  ) as AgentIdentityEntity;

  Metadata meta(String id, {DateTime? dateFrom, DateTime? deletedAt}) =>
      Metadata(
        id: id,
        createdAt: testDate,
        updatedAt: testDate,
        dateFrom: dateFrom ?? testDate,
        dateTo: dateFrom ?? testDate,
        deletedAt: deletedAt,
      );

  RelationshipEntry relationship({
    bool important = true,
    DateTime? deletedAt,
    String? profileId,
  }) => RelationshipEntry(
    meta: meta(relationshipId, deletedAt: deletedAt),
    data: RelationshipData(
      title: 'Anna',
      important: important,
      checkInCadenceDays: 7,
      profileId: profileId,
      status: RelationshipStatus.active(
        id: 'status-1',
        createdAt: testDate,
        utcOffset: 0,
      ),
    ),
  );

  CheckInEntry checkIn(
    String id,
    DateTime at, {
    CheckInSentiment? sentiment,
  }) => CheckInEntry(
    meta: meta(id, dateFrom: at),
    data: CheckInData(
      relationshipId: relationshipId,
      interactionType: CheckInInteractionType.call,
      sentiment: sentiment,
    ),
  );

  final meliousProvider = AiConfig.inferenceProvider(
    id: 'melious-provider',
    baseUrl: 'https://api.melious.ai',
    apiKey: 'key',
    name: 'Melious',
    createdAt: DateTime(2026),
    inferenceProviderType: InferenceProviderType.melious,
  ) as AiConfigInferenceProvider;
  final glmModel = AiConfig.model(
    id: 'model-glm',
    name: 'GLM 5.2',
    providerModelId: 'glm-5.2',
    inferenceProviderId: 'melious-provider',
    createdAt: DateTime(2026),
    inputModalities: const [Modality.text],
    outputModalities: const [Modality.text],
    isReasoningModel: true,
    supportsFunctionCalling: true,
    description: 'glm',
  ) as AiConfigModel;

  void stubGlmResolution() {
    when(
      () => aiConfigRepository.getConfigsByType(AiConfigType.model),
    ).thenAnswer((_) async => [glmModel]);
    when(
      () => aiConfigRepository.getConfigById('melious-provider'),
    ).thenAnswer((_) async => meliousProvider);
  }

  ToolCall toolCall(
    String name,
    Map<String, dynamic> args, {
    String id = 'call-1',
  }) => ToolCall(
    id: id,
    type: 'function',
    function: FunctionCall(
      name: name,
      arguments: jsonEncode(args),
    ),
  );

  Map<String, dynamic> briefingArgs() => {
    'healthBand': 'needsAttention',
    'healthRationale': 'Two difficult calls in a row, per your sentiments.',
    'oneLiner': 'It has been a while — reach out to Anna.',
    'tldr': 'You last spoke over two weeks ago.',
    'content': 'Full briefing: reach out about the move…',
  };

  Map<String, dynamic> adArgs() => {
    'headline': "Check in with Anna — it's been 2 weeks.",
    'tagline': 'Last time: the move.',
    'tone': 'nudge',
    'animation': 'steady',
  };

  setUp(() {
    repository = MockAgentRepository();
    syncService = MockAgentSyncService();
    relationshipRepository = MockRelationshipRepository();
    when(
      () => relationshipRepository.getAllTimelineEntries(any()),
    ).thenAnswer((_) async => []);
    when(
      () => relationshipRepository.getTimelineLinksChangedAt(any()),
    ).thenAnswer((_) async => null);
    aiConfigRepository = MockAiConfigRepository();
    conversationManager = MockConversationManager();
    conversationRepository = MockConversationRepository(conversationManager);
    when(() => conversationManager.messages).thenReturn(const []);
    upserts = [];
    when(
      () => repository.getProposalLedger(agentId, taskId: relationshipId),
    ).thenAnswer((_) async => const ProposalLedger.empty());
    when(
      () => repository.getMessagesByKind(
        agentId,
        AgentMessageKind.observation,
        limit: relationshipObservationMemoryWindow,
      ),
    ).thenAnswer((_) async => []);
    // No month of older notes is digested unless a test stores one.
    when(
      () => repository.getMessagesByKindAndToolName(
        agentId,
        AgentMessageKind.action,
        relationshipObservationDigestToolName,
      ),
    ).thenAnswer((_) async => []);
    workflow = RelationshipAgentWorkflow(
      domainLogger: MockDomainLogger(),
      repository: repository,
      syncService: syncService,
      phaseA: RelationshipAgentPhaseA(
        repository: repository,
        syncService: syncService,
        relationshipRepository: relationshipRepository,
      ),
      relationshipRepository: relationshipRepository,
      conversationRepository: conversationRepository,
      cloudInferenceRepository: MockCloudInferenceRepository(),
      aiConfigRepository: aiConfigRepository,
    );
    when(() => repository.getEntity(any())).thenAnswer((_) async => null);
    when(
      () => repository.getLatestReport(any(), any()),
    ).thenAnswer((_) async => null);
    when(
      () => repository.getReportHead(any(), any()),
    ).thenAnswer((_) async => null);
    when(
      () => repository.getEntitiesByAgentId(any(), type: any(named: 'type')),
    ).thenAnswer((_) async => []);
    when(
      () => repository.getLinksFrom(
        agentId,
        type: AgentLinkTypes.agentRelationship,
      ),
    ).thenAnswer(
      (_) async => [
        _relationshipLink(agentId, relationshipId, testDate),
      ],
    );
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      upserts.add(invocation.positionalArguments.first as AgentDomainEntity);
    });
    // No state row unless a test seeds one: the outcome stamp then has
    // nothing to write, which keeps every older test's upsert list intact.
    when(() => repository.getAgentState(any())).thenAnswer((_) async => null);
    when(
      () =>
          relationshipRepository.getRelationshipByIdUnfiltered(relationshipId),
    ).thenAnswer((_) async => relationship());
    when(
      () => relationshipRepository.getAllCheckInsForRelationship(
        relationshipId,
      ),
    ).thenAnswer(
      // Overdue on the 7-day cadence as of `now`.
      (_) async => [checkIn('c-1', DateTime(2026, 8, 1, 18))],
    );
    when(
      () => relationshipRepository.getLinkedTasks(relationshipId),
    ).thenAnswer((_) async => []);
    when(
      () => relationshipRepository.getAllEntriesForCheckIns(any()),
    ).thenAnswer((_) async => const {});
    when(
      () => relationshipRepository.getImageDescriptions(any()),
    ).thenAnswer((_) async => const {});
    when(
      () => aiConfigRepository.getConfigsByType(any()),
    ).thenAnswer((_) async => []);
    when(
      () => aiConfigRepository.getConfigById(any()),
    ).thenAnswer((_) async => null);
  });

  Future<WakeResult> run({
    Set<String> tokens = const {},
    String? pendingUserMessage,
  }) => withClock(
    Clock.fixed(now),
    () => workflow.execute(
      agentIdentity: identity(),
      runKey: 'run-1',
      triggerTokens: tokens,
      threadId: 'thread-1',
      pendingUserMessage: pendingUserMessage,
    ),
  );

  void stubTaskProposal() {
    stubGlmResolution();
    conversationRepository
      ..maxDelegateCalls = 1
      ..sendMessageDelegate =
          ({
            required conversationId,
            required message,
            required model,
            required provider,
            required inferenceRepo,
            tools,
            toolChoice,
            temperature = 0,
            strategy,
          }) async {
            expect(message, contains('checkInId=c-1'));
            expect(message, contains('PROPOSALS'));
            await strategy!.processToolCalls(
              toolCalls: [
                toolCall(RelationshipAgentToolNames.createAndLinkTask, {
                  'title': 'Send Pip the checklist',
                  'description': 'I promised to send the checklist.',
                  'sourceCheckInId': 'c-1',
                  'reason': 'An explicit commitment.',
                }),
                toolCall(
                  RelationshipAgentToolNames.updateRelationshipReport,
                  briefingArgs(),
                  id: 'report',
                ),
                toolCall(
                  RelationshipAgentToolNames.createRelationshipAd,
                  adArgs(),
                  id: 'ad',
                ),
              ],
              manager: conversationManager,
            );
            return null;
          };
  }

  test(
    'routes relationship inference through a stable opaque Mistral cache key',
    () async {
      stubGlmResolution();
      when(() => aiConfigRepository.getConfigById(meliousProvider.id))
          .thenAnswer(
            (_) async => meliousProvider.copyWith(
              inferenceProviderType: InferenceProviderType.mistral,
            ),
          );
      await run();
      final keys = conversationRepository.inferenceRepos
          .cast<CloudInferenceWrapper>()
          .map((repo) => repo.promptCacheKey)
          .toSet();
      expect(keys.single, matches(r'^[a-f0-9]{64}$'));
    },
  );

  // Codex review on #4347: a later change arms its own refresh, so the one
  // armed for the change it overtook must stand down — even while the
  // cadence is due, which otherwise waves a wake past the freshness gate.
  test('a refresh armed for evidence that has changed since stands down '
      'without inference', () async {
    stubGlmResolution();
    conversationRepository.sendMessageDelegate = ({
      required conversationId,
      required message,
      required model,
      required provider,
      required inferenceRepo,
      tools,
      toolChoice,
      temperature = 0,
      strategy,
    }) async => null;

    final result = await run(
      tokens: {
        relationshipReportRefreshEscalationWorkspaceKey('20260801T170000000'),
      },
    );

    expect(result.success, isTrue);
    expect(conversationRepository.sendMessageDelegateCallCount, 0);
  });

  // Everything a check-in holds is evidence: the wake reads the entries of
  // the check-ins it renders and hands them to the model.
  test('a wake is offered the recall, and told how much is not listed, '
      'only when the person has more check-ins than FACTS list', () async {
    stubGlmResolution();
    Future<({String facts, List<String> tools})> wake(int checkIns) async {
      when(
        () => relationshipRepository.getAllCheckInsForRelationship(
          relationshipId,
        ),
      ).thenAnswer(
        (_) async => [
          for (var n = 0; n < checkIns; n++)
            checkIn(
              'c-$n',
              DateTime(2026, 5, 2, 18).add(Duration(days: 7 * n)),
            ),
        ],
      );
      var facts = '';
      final offered = <String>[];
      conversationRepository
        ..maxDelegateCalls = 10
        ..sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0,
              strategy,
            }) async {
              if (facts.isEmpty) {
                facts = message;
                offered.addAll([...?tools?.map((tool) => tool.function.name)]);
              }
              return null;
            };
      await run(tokens: {relationshipReportRefreshTriggerToken});
      return (facts: facts, tools: offered);
    }

    final short = await wake(relationshipCheckInLookback);
    expect(short.tools, isNotEmpty);
    expect(short.tools, isNot(contains(relationshipMemorySearchToolName)));
    expect(short.facts, isNot(contains('not listed')));

    final long = await wake(relationshipCheckInLookback + 2);
    expect(long.tools.last, relationshipMemorySearchToolName);
    expect(
      long.facts,
      contains('(2 older check-ins are not listed, the first on 2026-05-02.'),
    );
  });

  test("the check-ins' entries reach the model's FACTS", () async {
    stubGlmResolution();
    when(
      () => relationshipRepository.getAllEntriesForCheckIns({'c-1'}),
    ).thenAnswer(
      (_) async => {
        'c-1': [
          testAudioEntry.copyWith(
            entryText: const EntryText(plainText: 'Pip wants the krill memo.'),
          ),
        ],
      },
    );
    String? facts;
    conversationRepository
      ..maxDelegateCalls = 1
      ..sendMessageDelegate =
          ({
            required conversationId,
            required message,
            required model,
            required provider,
            required inferenceRepo,
            tools,
            toolChoice,
            temperature = 0,
            strategy,
          }) async {
            facts = message;
            return null;
          };

    await run(tokens: {relationshipReportRefreshTriggerToken});

    expect(facts, contains('recording (1:00:00): Pip wants the krill memo.'));
  });

  // ADR 0062 Decision 2: a photo reaches the model as its image analysis,
  // which the workflow reads for exactly the photos the check-ins hold.
  test("a check-in photo's image analysis reaches the model's FACTS", () async {
    stubGlmResolution();
    final photo = testImageEntry.copyWith(
      meta: testImageEntry.meta.copyWith(id: 'photo-1'),
    );
    when(
      () => relationshipRepository.getAllEntriesForCheckIns({'c-1'}),
    ).thenAnswer(
      (_) async => {
        'c-1': [
          photo,
          testAudioEntry.copyWith(
            entryText: const EntryText(plainText: 'Pip wants the krill memo.'),
          ),
        ],
      },
    );
    when(
      () => relationshipRepository.getImageDescriptions({'photo-1'}),
    ).thenAnswer((_) async => {'photo-1': 'Pip at the launch pad.'});
    String? facts;
    conversationRepository
      ..maxDelegateCalls = 1
      ..sendMessageDelegate =
          ({
            required conversationId,
            required message,
            required model,
            required provider,
            required inferenceRepo,
            tools,
            toolChoice,
            temperature = 0,
            strategy,
          }) async {
            facts = message;
            return null;
          };

    await run(tokens: {relationshipReportRefreshTriggerToken});

    expect(facts, contains('photo: Pip at the launch pad.'));
  });

  // The bug report: a dinner linked to the person, with its event agent's
  // summary, showed on their timeline while the agent, asked about them,
  // said there was nothing to report.
  group("a past linked event and its event agent's recap", () {
    final dinnerAt = now.subtract(const Duration(days: 2));

    void stubDinnerWithAgent({EventModelConsent? consent}) {
      when(
        () => relationshipRepository.getAllTimelineEntries(any()),
      ).thenAnswer(
        (_) async => [
          JournalEntity.event(
            meta: Metadata(
              id: 'dinner',
              createdAt: dinnerAt,
              updatedAt: dinnerAt,
              dateFrom: dinnerAt,
              dateTo: dinnerAt.add(const Duration(hours: 2)),
            ),
            data: EventData(
              title: 'Dinner',
              stars: 0,
              status: EventStatus.completed,
              modelConsent: consent,
            ),
          ),
        ],
      );
      when(
        () => repository.getLinksToMultiple(
          ['dinner'],
          type: AgentLinkTypes.agentEvent,
        ),
      ).thenAnswer(
        (_) async => {
          'dinner': [
            AgentLink.agentEvent(
              id: 'event-link',
              fromId: 'event-agent',
              toId: 'dinner',
              createdAt: dinnerAt,
              updatedAt: dinnerAt,
              vectorClock: null,
            ),
          ],
        },
      );
    }

    void stubReport(AgentReportEntity report) => when(
      () => repository.getLatestReportsByAgentIds(
        ['event-agent'],
        AgentReportScopes.current,
      ),
    ).thenAnswer((_) async => {'event-agent': report});

    /// Runs a chat turn and returns the FACTS the model was sent.
    Future<(WakeResult, String?)> askAboutAnna() async {
      stubGlmResolution();
      String? facts;
      conversationRepository
        ..maxDelegateCalls = 1
        ..sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0,
              strategy,
            }) async {
              facts = message;
              return null;
            };
      final result = await run(pendingUserMessage: 'How is Anna?');
      return (result, facts);
    }

    test('asked about the person, the agent reads the event with its '
        'recap and the relationship goal', () async {
      stubDinnerWithAgent();
      stubReport(
        makeTestReport(
          agentId: 'event-agent',
          tldr: 'Really nice event going out for dinner.',
        ),
      );

      final (_, facts) = await askAboutAnna();

      expect(facts, contains('PAST MEETINGS'));
      expect(facts, contains('| Dinner [completed]'));
      expect(
        facts,
        contains('  recap: Really nice event going out for dinner.'),
      );
      expect(facts, contains('RELATIONSHIP GOAL'));
    });

    test('one that waits for a yes is not among the facts', () async {
      stubDinnerWithAgent(consent: EventModelConsent.asked);

      final (_, facts) = await askAboutAnna();

      expect(facts, contains('RELATIONSHIP GOAL'));
      expect(facts, isNot(contains('Dinner')));
    });

    test('a blank TLDR falls back to the report body', () async {
      stubDinnerWithAgent();
      stubReport(
        makeTestReport(
          agentId: 'event-agent',
          tldr: '  ',
          content: 'Dinner at the harbour, long talk about the move.',
        ),
      );

      final (_, facts) = await askAboutAnna();

      expect(
        facts,
        contains('  recap: Dinner at the harbour, long talk about the move.'),
      );
    });

    test('a failed recap read is optional context: the turn still runs, '
        'listing the meeting without a recap', () async {
      stubDinnerWithAgent();
      when(
        () => repository.getLatestReportsByAgentIds(any(), any()),
      ).thenThrow(StateError('agent db closed'));

      final (result, facts) = await askAboutAnna();

      expect(facts, contains('| Dinner [completed]'));
      expect(facts, isNot(contains('recap:')));
      expect(conversationRepository.sendMessageDelegateCallCount, 1);
      expect(result.error ?? '', isNot(contains('agent db closed')));
    });
  });

  // A person with many photos on their timeline: the FACTS carry the newest
  // few, so only those are looked up.
  test('descriptions are read for the timeline photos the FACTS carry, not '
      'for every photo the person has', () async {
    stubGlmResolution();
    const many = relationshipTimelineMediaLookback + 3;
    when(
      () => relationshipRepository.getAllTimelineEntries(any()),
    ).thenAnswer(
      (_) async => [
        for (var i = 0; i < many; i++)
          testImageEntry.copyWith(
            meta: testImageEntry.meta.copyWith(
              id: 'photo-$i',
              dateFrom: DateTime(2026, 8, 1 + i),
            ),
          ),
      ],
    );
    conversationRepository
      ..maxDelegateCalls = 1
      ..sendMessageDelegate = ({
        required conversationId,
        required message,
        required model,
        required provider,
        required inferenceRepo,
        tools,
        toolChoice,
        temperature = 0,
        strategy,
      }) async => null;

    await run(tokens: {relationshipReportRefreshTriggerToken});

    final asked =
        verify(
              () => relationshipRepository.getImageDescriptions(captureAny()),
            ).captured.single
            as Set<String>;
    expect(asked, {
      for (var i = many - relationshipTimelineMediaLookback; i < many; i++)
        'photo-$i',
    });
  });

  // The usage session behind this: the user corrected a misheard name in a
  // check-in, and the agent kept nothing of it for its next wake.
  test('a grievance recorded in one wake is read back by the next', () async {
    stubGlmResolution();
    final seen = <String>[];
    conversationRepository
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
            temperature = 0,
            strategy,
          }) async {
            seen.add(message);
            await strategy!.processToolCalls(
              toolCalls: [
                toolCall(
                  RelationshipAgentToolNames.recordRelationshipObservations,
                  {
                    'observations': [
                      {
                        'text': 'Vanja was misheard; the user means Wanja.',
                        'category': 'grievance',
                      },
                    ],
                  },
                  id: 'notes',
                ),
                toolCall(
                  RelationshipAgentToolNames.updateRelationshipReport,
                  briefingArgs(),
                  id: 'report',
                ),
                // The fixture's cadence is due: without its banner the wake
                // forces a second turn.
                toolCall(
                  RelationshipAgentToolNames.createRelationshipAd,
                  adArgs(),
                  id: 'ad',
                ),
              ],
              manager: conversationManager,
            );
            return null;
          };

    expect(
      (await run(tokens: {relationshipReportRefreshTriggerToken})).success,
      isTrue,
    );
    final note = upserts.whereType<AgentMessageEntity>().singleWhere(
      (m) => m.kind == AgentMessageKind.observation,
    );
    final payload = upserts.whereType<AgentMessagePayloadEntity>().singleWhere(
      (p) => p.id == note.contentEntryId,
    );
    expect(payload.content['category'], 'grievance');
    expect(seen.single, contains('not evidence:\n- none'));

    when(
      () => repository.getMessagesByKind(
        agentId,
        AgentMessageKind.observation,
        limit: relationshipObservationMemoryWindow,
      ),
    ).thenAnswer((_) async => [note]);
    when(
      () => repository.getEntitiesByIds(any()),
    ).thenAnswer((_) async => {payload.id: payload});
    expect(
      (await run(tokens: {relationshipReportRefreshTriggerToken})).success,
      isTrue,
    );

    expect(
      seen.last,
      contains('Vanja was misheard; the user means Wanja.'),
    );
  });

  test('a month digest of notes since pruned still reaches FACTS '
      '(ADR 0176)', () async {
    stubGlmResolution();
    final id = relationshipObservationDigestKind.id(agentId, '2026-02');
    when(
      () => repository.getMessagesByKindAndToolName(
        agentId,
        AgentMessageKind.action,
        relationshipObservationDigestToolName,
      ),
    ).thenAnswer(
      (_) async => [
        AgentDomainEntity.agentMessage(
          id: id,
          agentId: agentId,
          threadId: id,
          kind: AgentMessageKind.action,
          createdAt: DateTime(2026, 3, 2),
          vectorClock: null,
          metadata: const AgentMessageMetadata(
            toolName: relationshipObservationDigestToolName,
          ),
          contentEntryId: '$id:payload',
        ) as AgentMessageEntity,
      ],
    );
    when(() => repository.getEntity('$id:payload')).thenAnswer(
      (_) async => AgentDomainEntity.agentMessagePayload(
        id: '$id:payload',
        agentId: agentId,
        createdAt: DateTime(2026, 3, 2),
        vectorClock: null,
        content: ObservationDigest(
          month: '2026-02',
          noteIds: const ['gone-1', 'gone-2', 'gone-3'],
          text: 'Pip prefers a call to a message.',
          writtenAt: DateTime(2026, 3, 2),
        ).toContent(),
      ),
    );
    String? facts;
    conversationRepository
      ..maxDelegateCalls = 1
      ..sendMessageDelegate =
          ({
            required conversationId,
            required message,
            required model,
            required provider,
            required inferenceRepo,
            tools,
            toolChoice,
            temperature = 0,
            strategy,
          }) async {
            facts = message;
            return null;
          };

    await run(tokens: {relationshipReportRefreshTriggerToken});

    expect(
      facts,
      contains('- 2026-02 (3 notes): Pip prefers a call to a message.'),
    );
  });

  test('a check-in too old for FACTS, reached by recall, can still be the '
      'evidence for a task', () async {
    stubGlmResolution();
    when(
      () => relationshipRepository.getAllCheckInsForRelationship(
        relationshipId,
      ),
    ).thenAnswer(
      (_) async => [
        for (var n = 0; n <= relationshipCheckInLookback; n++)
          checkIn('c-$n', DateTime(2026, 5, 2, 18).add(Duration(days: 7 * n))),
      ],
    );
    conversationRepository
      ..maxDelegateCalls = 1
      ..sendMessageDelegate =
          ({
            required conversationId,
            required message,
            required model,
            required provider,
            required inferenceRepo,
            tools,
            toolChoice,
            temperature = 0,
            strategy,
          }) async {
            // The oldest of eleven: counted in FACTS, not listed.
            expect(message, isNot(contains('checkInId=c-0 ')));
            await strategy!.processToolCalls(
              toolCalls: [
                toolCall(RelationshipAgentToolNames.createAndLinkTask, {
                  'title': 'Send Pip the checklist',
                  'description': 'I promised to send the checklist.',
                  'sourceCheckInId': 'c-0',
                  'reason': 'An explicit commitment.',
                }),
              ],
              manager: conversationManager,
            );
            return null;
          };

    await run(tokens: {relationshipReportRefreshTriggerToken});

    final set = upserts.whereType<ChangeSetEntity>().single;
    expect(set.items.single.args['sourceCheckInId'], 'c-0');
  });

  test(
    'defers the task in a relationship-scoped change set with evidence',
    () async {
      stubTaskProposal();
      expect((await run()).success, isTrue);
      final set = upserts.whereType<ChangeSetEntity>().single;
      expect(set.taskId, relationshipId);
      expect(set.agentId, agentId);
      expect(set.status, ChangeSetStatus.pending);
      expect(set.items.single.args['sourceCheckInId'], 'c-1');
      expect(
        set.items.single.humanSummary,
        'Create task: Send Pip the checklist',
      );
    },
  );

  for (final status in [
    ChangeItemStatus.pending,
    ChangeItemStatus.confirmed,
    ChangeItemStatus.rejected,
  ]) {
    test('does not repeat a $status task when its rationale changes', () async {
      stubTaskProposal();
      expect((await run()).success, isTrue);
      final previous = upserts.whereType<ChangeSetEntity>().single;
      final item = previous.items.single.copyWith(
        args: {...previous.items.single.args, 'reason': 'Different rationale'},
      );
      final entry = LedgerEntry(
        changeSetId: 'previous',
        itemIndex: 0,
        toolName: item.toolName,
        args: item.args,
        humanSummary: item.humanSummary,
        fingerprint: ChangeItem.fingerprint(item),
        status: status,
        createdAt: now,
      );
      when(
        () => repository.getProposalLedger(agentId, taskId: relationshipId),
      ).thenAnswer(
        (_) async => ProposalLedger(
          open: status == ChangeItemStatus.pending ? [entry] : [],
          resolved: status == ChangeItemStatus.pending ? [] : [entry],
        ),
      );
      upserts.clear();
      conversationRepository.maxDelegateCalls = 2;
      expect((await run()).success, isTrue);
      expect(upserts.whereType<ChangeSetEntity>(), isEmpty);
    });
  }

  test('a retry never replaces an already persisted proposal set', () async {
    stubTaskProposal();
    expect((await run()).success, isTrue);
    final previous = upserts.whereType<ChangeSetEntity>().single;
    when(
      () => repository.getEntity(previous.id),
    ).thenAnswer((_) async => previous);
    upserts.clear();
    conversationRepository.maxDelegateCalls = 2;
    expect((await run()).success, isTrue);
    expect(upserts.whereType<ChangeSetEntity>(), isEmpty);
  });

  group('the €0 gates — no inference without a live fact', () {
    test('an agent with no link is a benign no-op', () async {
      when(
        () => repository.getLinksFrom(
          agentId,
          type: AgentLinkTypes.agentRelationship,
        ),
      ).thenAnswer((_) async => []);
      final result = await run();
      expect(result.success, isTrue);
      expect(conversationRepository.sendMessageDelegateCallCount, 0);
    });

    test('a deleted person silences automatic wakes and fails interactive '
        'ones visibly', () async {
      when(
        () => relationshipRepository.getRelationshipByIdUnfiltered(
          relationshipId,
        ),
      ).thenAnswer((_) async => relationship(deletedAt: testDate));
      expect((await run()).success, isTrue);
      expect(
        (await run(pendingUserMessage: 'How is Anna?')).success,
        isFalse,
      );
      expect(conversationRepository.sendMessageDelegateCallCount, 0);
    });

    test('an armed fact that no longer holds consumes itself before any '
        'inference — a check-in landed while the escalation rode sync '
        '(ADR 0059)', () async {
      // Fresh check-in: cadence ok; briefing already covers it.
      when(
        () => relationshipRepository.getAllCheckInsForRelationship(
          relationshipId,
        ),
      ).thenAnswer((_) async => [checkIn('c-2', DateTime(2026, 8, 15, 18))]);
      when(() => repository.getLatestReport(any(), any())).thenAnswer(
        (_) async => AgentDomainEntity.agentReport(
          id: 'report-0',
          agentId: agentId,
          scope: AgentReportScopes.current,
          createdAt: DateTime(2026, 8, 15, 20),
          vectorClock: null,
          content: 'covered',
        ) as AgentReportEntity,
      );
      final result = await run(
        tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
      );
      expect(result.success, isTrue);
      expect(conversationRepository.sendMessageDelegateCallCount, 0);
      expect(upserts, isEmpty);
    });

    test('an unimportant person never spends automatically, but Brief me '
        'still answers — the user asked directly', () async {
      when(
        () => relationshipRepository.getRelationshipByIdUnfiltered(
          relationshipId,
        ),
      ).thenAnswer((_) async => relationship(important: false));
      final auto = await run(
        tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
      );
      expect(auto.success, isTrue);
      expect(conversationRepository.sendMessageDelegateCallCount, 0);
    });
  });

  for (final failingRead in ['configuration', 'failure counter']) {
    test(
      '$failingRead read errors still preserve the escalation retry',
      () async {
        if (failingRead == 'configuration') {
          when(
            aiConfigRepository.getDefaultProfileId,
          ).thenThrow(StateError('settings unavailable'));
        } else {
          when(
            () => repository.getAgentState(agentId),
          ).thenThrow(StateError('state unavailable'));
        }
        final tokens = {relationshipEscalationWorkspaceKey('2026-08-08')};
        final result = await run(tokens: tokens);
        expect(result.success, isFalse);
        final retry = upserts.whereType<ScheduledWakeEntity>().single;
        expect(retry.scheduledAt, now.toUtc().add(const Duration(hours: 1)));
        expect(retry.triggerTokens.toSet(), tokens);
        expect(conversationRepository.sendMessageDelegateCallCount, 0);
      },
    );
  }

  test(
    'an unresolvable provider re-arms the consumed escalation — a '
    'temporarily unconfigured provider must not orphan the episode',
    () async {
      final result = await run(
        tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
      );
      expect(result.success, isFalse);
      final rearmed = upserts.whereType<ScheduledWakeEntity>().single;
      expect(
        rearmed.workspaceKey,
        relationshipEscalationWorkspaceKey('2026-08-08'),
      );
      // Strictly LATER than the consumed record's episode deadline — the
      // resolver's reschedule-beats-consume path. A pending twin at the
      // consumed record's own instant would lose to consumption-is-terminal
      // on any peer echo, orphaning the retry fleet-wide.
      expect(rearmed.scheduledAt, now.toUtc().add(const Duration(hours: 1)));
      expect(rearmed.scheduledAt.isAfter(DateTime.utc(2026, 8, 8)), isTrue);
      // The ORIGINAL tokens ride along verbatim (the baseline token cannot
      // be regenerated after the register transitioned).
      expect(
        rearmed.triggerTokens,
        [relationshipEscalationWorkspaceKey('2026-08-08')],
      );
      expect(rearmed.status, ScheduledWakeStatus.pending);
      expect(conversationRepository.sendMessageDelegateCallCount, 0);
    },
  );

  group('the stamps a run writes', () {
    test('the briefing is stamped with the instant in UTC', () {
      final local = DateTime(2026, 8, 16, 12);
      final stamp = relationshipBriefingCreatedAt(local);
      expect(stamp.isUtc, isTrue);
      expect(stamp.isAtSameMomentAs(local), isTrue);
      expect(stamp, local.toUtc());
    });

    test("the head's timestamp is the due day's end once it is over, else "
        'the instant — in UTC either way', () {
      final dueDay = DateTime.utc(2026, 8, 8);
      final after = relationshipReportHeadUpdatedAt(
        dueDay,
        DateTime(2026, 8, 16, 12),
      );
      expect(after, DateTime.utc(2026, 8, 8, 23, 59, 59));
      final before = relationshipReportHeadUpdatedAt(
        dueDay,
        DateTime(2026, 8, 8, 9),
      );
      expect(before, DateTime(2026, 8, 8, 9).toUtc());
      expect(before.isUtc, isTrue);
    });
  });

  group('the stand-down gate', () {
    RelationshipCadenceDerivation facts({
      RelationshipCadenceStatus status = RelationshipCadenceStatus.ok,
      DateTime? lastEvidenceAt,
      String? lastEvidenceKey,
    }) => (
      status: status,
      previousStatus: null,
      cadenceDays: 7,
      referenceAt: testDate,
      lastCheckInAt: lastEvidenceAt,
      lastCheckInDay: lastEvidenceAt == null
          ? null
          : relationshipCalendarDay(lastEvidenceAt),
      lastEvidenceAt: lastEvidenceAt,
      lastEvidenceKey: lastEvidenceKey,
      dueDayUtc: DateTime.utc(2026, 8, 8),
      dueDayKey: '2026-08-08',
    );
    final covered = AgentDomainEntity.agentReport(
      id: 'report-0',
      agentId: agentId,
      scope: AgentReportScopes.current,
      createdAt: DateTime.utc(2026, 8, 15, 20),
      vectorClock: null,
      content: 'covered',
    ) as AgentReportEntity;

    test('stands down when the cadence is not due and the briefing covers '
        'the evidence', () {
      expect(
        relationshipEscalationStandsDown(
          derivation: facts(lastEvidenceAt: DateTime.utc(2026, 8, 15, 18)),
          previousReport: covered,
          escalationKey: '2026-08-08',
          eligible: true,
        ),
        isTrue,
      );
    });

    test('runs for a due cadence, and for evidence the briefing does not '
        'cover', () {
      expect(
        relationshipEscalationStandsDown(
          derivation: facts(status: RelationshipCadenceStatus.due),
          previousReport: covered,
          escalationKey: '2026-08-08',
          eligible: true,
        ),
        isFalse,
      );
      expect(
        relationshipEscalationStandsDown(
          derivation: facts(
            lastEvidenceAt: DateTime.utc(2026, 8, 15, 21),
            lastEvidenceKey: '20260815T210000000',
          ),
          previousReport: covered,
          escalationKey: 'refresh-20260815T210000000',
          eligible: true,
        ),
        isFalse,
      );
    });

    test('a refresh overtaken by newer evidence stands down, and so does '
        'an ineligible person', () {
      final newer = facts(
        lastEvidenceAt: DateTime.utc(2026, 8, 15, 22),
        lastEvidenceKey: '20260815T220000000',
      );
      expect(
        relationshipEscalationStandsDown(
          derivation: newer,
          previousReport: covered,
          escalationKey: 'refresh-20260815T210000000',
          eligible: true,
        ),
        isTrue,
      );
      expect(
        relationshipEscalationStandsDown(
          derivation: facts(status: RelationshipCadenceStatus.due),
          previousReport: covered,
          escalationKey: '2026-08-08',
          eligible: false,
        ),
        isTrue,
      );
    });
  });

  test('a due escalation produces the briefing report (with the grounded '
      'band as provenance) and mints ONE banner with the deterministic '
      'run-scoped id', () async {
    stubGlmResolution();
    conversationRepository
      ..maxDelegateCalls = 1
      ..sendMessageDelegate =
          ({
            required conversationId,
            required message,
            required model,
            required provider,
            required inferenceRepo,
            tools,
            toolChoice,
            temperature = 0,
            strategy,
          }) async {
            expect(message, contains('FACTS'));
            expect(temperature, 0);
            await strategy!.processToolCalls(
              toolCalls: [
                toolCall(
                  RelationshipAgentToolNames.updateRelationshipReport,
                  briefingArgs(),
                ),
                toolCall(
                  RelationshipAgentToolNames.createRelationshipAd,
                  adArgs(),
                  id: 'call-2',
                ),
              ],
              manager: conversationManager,
            );
            return null;
          };

    final result = await run(
      tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
    );

    expect(result.success, isTrue);
    expect(result.reportUpdated, isTrue);
    final report = upserts.whereType<AgentReportEntity>().single;
    expect(report.tldr, contains('two weeks'));
    // Stamped in UTC: the row syncs, and a local instant serializes without
    // an offset, which a peer in another zone read as hours behind the
    // evidence it covers (RelationshipCadence.tla, ReportStampUtc).
    expect(report.createdAt, now.toUtc());
    expect(report.createdAt.isUtc, isTrue);
    expect(
      report.provenance[RelationshipReportProvenanceKeys.healthBand],
      'needsAttention',
    );
    expect(
      report.provenance[RelationshipReportProvenanceKeys.healthRationale],
      contains('difficult calls'),
    );
    expect(report.provenance['relationshipId'], relationshipId);
    final inference = ReportInferenceProvenance.tryRead(report.provenance);
    expect(inference, isNotNull);
    expect(inference!.executor.providerModelId, glmModel.providerModelId);
    expect(inference.executor.modelConfigId, glmModel.id);
    expect(inference.executor.servingProviderName, meliousProvider.name);
    expect(inference.finalContentAuthor, ReportContentAuthor.executor);

    expect(upserts.whereType<AgentReportHeadEntity>(), hasLength(1));

    final banner = upserts.whereType<RelationshipNudgeEntity>().single;
    expect(banner.id, relationshipAdId(agentId, 'run-1'));
    expect(banner.status, NudgeStatus.active);
    expect(banner.brief.headline, contains('2 weeks'));
    expect(banner.staleAt, now.toUtc().add(const Duration(hours: 72)));
    expect(banner.triggerRegisterId, relationshipHealthId(agentId));
    // UTC stamps: updatedAt feeds the nudge LWW tiebreak, and a local
    // instant serializes without an offset, shifting on a syncing peer.
    expect(banner.createdAt, now.toUtc());
    expect(banner.updatedAt, now.toUtc());
    // The in-memory conversation is deleted after the wake — the
    // ConversationRepository map is app-lifetime, so a missed cleanup
    // accumulates every FACTS block and transcript for the session.
    expect(
      conversationRepository.deletedConversationIds,
      contains('test-conv-id'),
    );
  });

  test(
    'the workflow rejects a report above the newest user sentiment',
    () async {
      stubGlmResolution();
      when(
        () => relationshipRepository.getAllCheckInsForRelationship(
          relationshipId,
        ),
      ).thenAnswer(
        (_) async => [
          checkIn(
            'c-1',
            DateTime(2026, 8, 1, 18),
            sentiment: CheckInSentiment.difficult,
          ),
        ],
      );
      // Recorded, not asserted inside the delegate: the pinned retry swallows
      // every error, so an `expect` there could fail without failing the test.
      final messages = <String>[];
      var processedCalls = 0;
      conversationRepository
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
              temperature = 0,
              strategy,
            }) async {
              messages.add(message);
              final calls = messages.length;
              await strategy!.processToolCalls(
                toolCalls: [
                  toolCall(
                    RelationshipAgentToolNames.updateRelationshipReport,
                    {...briefingArgs(), 'healthBand': 'thriving'},
                  ),
                  if (calls == 1)
                    toolCall(
                      RelationshipAgentToolNames.createRelationshipAd,
                      adArgs(),
                      id: 'call-2',
                    ),
                ],
                manager: conversationManager,
              );
              processedCalls++;
              return null;
            };

      final result = await run(
        tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
      );

      expect(result.success, isTrue);
      expect(result.reportUpdated, isFalse);
      expect(upserts.whereType<AgentReportEntity>(), isEmpty);
      expect(messages, hasLength(2));
      // The wake's FACTS carry the bound; the retry is the bare pinned
      // briefing instruction, and its out-of-range report is rejected too.
      expect(messages.first, contains('needs attention, strained'));
      expect(messages.last, contains('Call update_relationship_report now'));
      expect(messages.last, isNot(contains('HEALTH BAND CONSTRAINT')));
      expect(processedCalls, 2);
    },
  );

  /// The model answers with a briefing and a banner, whatever the FACTS say;
  /// [during] runs while it "thinks", for a check-in landing mid-inference.
  void stubBriefingAndBanner({void Function()? during}) {
    stubGlmResolution();
    conversationRepository
      ..maxDelegateCalls = 1
      ..sendMessageDelegate =
          ({
            required conversationId,
            required message,
            required model,
            required provider,
            required inferenceRepo,
            tools,
            toolChoice,
            temperature = 0,
            strategy,
          }) async {
            during?.call();
            await strategy!.processToolCalls(
              toolCalls: [
                toolCall(
                  RelationshipAgentToolNames.updateRelationshipReport,
                  briefingArgs(),
                ),
                toolCall(
                  RelationshipAgentToolNames.createRelationshipAd,
                  adArgs(),
                  id: 'call-2',
                ),
              ],
              manager: conversationManager,
            );
            return null;
          };
  }

  test('the refresh a check-in arms briefs but raises no banner: the person '
      'was just contacted, so a "check in" reminder would be wrong', () async {
    // Yesterday's call: inside the 7-day cadence, and newer than any
    // briefing, so the refresh wake does run.
    when(
      () => relationshipRepository.getAllCheckInsForRelationship(
        relationshipId,
      ),
    ).thenAnswer((_) async => [checkIn('c-2', DateTime(2026, 8, 15, 18))]);
    stubBriefingAndBanner();

    final result = await run(tokens: {relationshipReportRefreshTriggerToken});

    expect(result.success, isTrue);
    expect(upserts.whereType<AgentReportEntity>(), hasLength(1));
    expect(upserts.whereType<RelationshipNudgeEntity>(), isEmpty);
  });

  test('a check-in landing while the model thinks cancels the banner the '
      'due escalation was about to raise — the briefing still lands', () async {
    stubBriefingAndBanner(
      during: () =>
          when(
            () => relationshipRepository.getAllCheckInsForRelationship(
              relationshipId,
            ),
          ).thenAnswer(
            (_) async => [
              checkIn('c-1', DateTime(2026, 8, 1, 18)),
              checkIn('c-2', DateTime(2026, 8, 16, 11)),
            ],
          ),
    );

    final result = await run(
      tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
    );

    expect(result.success, isTrue);
    expect(upserts.whereType<AgentReportEntity>(), hasLength(1));
    expect(upserts.whereType<RelationshipNudgeEntity>(), isEmpty);
  });

  test(
    'a lapsed cadence keeps needs attention publishable after a good rating',
    () async {
      stubGlmResolution();
      when(
        () => relationshipRepository.getAllCheckInsForRelationship(
          relationshipId,
        ),
      ).thenAnswer(
        (_) async => [
          checkIn(
            'c-1',
            DateTime(2026, 8, 1, 18),
            sentiment: CheckInSentiment.good,
          ),
        ],
      );
      final messages = <String>[];
      conversationRepository
        ..maxDelegateCalls = 1
        ..sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0,
              strategy,
            }) async {
              messages.add(message);
              await strategy!.processToolCalls(
                toolCalls: [
                  toolCall(
                    RelationshipAgentToolNames.updateRelationshipReport,
                    {...briefingArgs(), 'healthBand': 'needsAttention'},
                  ),
                  toolCall(
                    RelationshipAgentToolNames.createRelationshipAd,
                    adArgs(),
                    id: 'call-2',
                  ),
                ],
                manager: conversationManager,
              );
              return null;
            };

      final result = await run(
        tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
      );

      expect(messages.single, contains('- status: due'));
      expect(messages.single, contains('thriving, steady, needs attention'));
      expect(result.success, isTrue);
      expect(result.reportUpdated, isTrue);
      expect(
        upserts
            .whereType<AgentReportEntity>()
            .single
            .provenance[RelationshipReportProvenanceKeys.healthBand],
        'needsAttention',
      );
    },
  );

  group('the standing report head', () {
    /// One wake that publishes a briefing for the 2026-08-08 due day.
    Future<WakeResult> publishBriefing() {
      stubGlmResolution();
      conversationRepository
        ..maxDelegateCalls = 1
        ..sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0,
              strategy,
            }) async {
              await strategy!.processToolCalls(
                toolCalls: [
                  toolCall(
                    RelationshipAgentToolNames.updateRelationshipReport,
                    briefingArgs(),
                  ),
                ],
                manager: conversationManager,
              );
              return null;
            };
      return run(tokens: {relationshipEscalationWorkspaceKey('2026-08-08')});
    }

    AgentReportEntity publishedReport(String dueDayKey) =>
        AgentDomainEntity.agentReport(
          id: 'report-published',
          agentId: agentId,
          scope: AgentReportScopes.current,
          createdAt: testDate,
          vectorClock: null,
          content: 'standing',
          provenance: <String, Object?>{'dueDayKey': dueDayKey},
        ) as AgentReportEntity;

    void stubHeadPointingAt(AgentReportEntity report) {
      when(() => repository.getReportHead(any(), any())).thenAnswer(
        (_) async => AgentDomainEntity.agentReportHead(
          id: 'head-1',
          agentId: agentId,
          scope: AgentReportScopes.current,
          reportId: report.id,
          updatedAt: testDate,
          vectorClock: null,
        ) as AgentReportHeadEntity,
      );
      when(
        () => repository.getEntity(report.id),
      ).thenAnswer((_) async => report);
    }

    test("is stamped with the DUE DAY's last instant once that day is "
        'over, not the wall clock — generic LWW must resolve two '
        'lease-elected devices by due day, not by who finished last', () async {
      expect((await publishBriefing()).success, isTrue);

      final head = upserts.whereType<AgentReportHeadEntity>().single;
      expect(head.updatedAt, DateTime.utc(2026, 8, 8, 23, 59, 59));
      expect(head.updatedAt.isUtc, isTrue);
      expect(
        head.updatedAt.isBefore(now),
        isTrue,
        reason: 'the wall clock would have been 2026-08-16',
      );
    });

    test('is stamped with the wall clock, in UTC, while the due day is '
        'still running — an in-period head must not be back-dated, and a '
        'peer in another zone must read the same instant', () async {
      // Check-in on the 15th, 7-day cadence → due day 2026-08-22, ahead of
      // `now`. A report-refresh episode still publishes a briefing.
      when(
        () => relationshipRepository.getAllCheckInsForRelationship(
          relationshipId,
        ),
      ).thenAnswer((_) async => [checkIn('c-2', DateTime(2026, 8, 15, 12))]);
      stubGlmResolution();
      conversationRepository
        ..maxDelegateCalls = 1
        ..sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0,
              strategy,
            }) async {
              await strategy!.processToolCalls(
                toolCalls: [
                  toolCall(
                    RelationshipAgentToolNames.updateRelationshipReport,
                    briefingArgs(),
                  ),
                ],
                manager: conversationManager,
              );
              return null;
            };

      await run(tokens: {relationshipReportRefreshTriggerToken});

      final head = upserts.whereType<AgentReportHeadEntity>().single;
      expect(head.updatedAt, now.toUtc());
      expect(head.updatedAt.isUtc, isTrue);
    });

    test('does not advance when the published briefing carries a NEWER due '
        'day — a delayed overdue escalation must not put an older briefing '
        'back at the head', () async {
      stubHeadPointingAt(publishedReport('2026-08-15'));

      final result = await publishBriefing();

      expect(result.success, isTrue);
      expect(result.reportUpdated, isFalse);
      // The report ROW still publishes — it is history, not the head.
      expect(upserts.whereType<AgentReportEntity>(), hasLength(1));
      expect(upserts.whereType<AgentReportHeadEntity>(), isEmpty);
    });

    test('a second briefing for the same overdue due day replaces the head '
        'despite the equal stamp — it carries the head it replaces (ADR 0068 '
        'addendum)', () async {
      final published = publishedReport('2026-08-08');
      final stored = AgentDomainEntity.agentReportHead(
        id: 'head-1',
        agentId: agentId,
        scope: AgentReportScopes.current,
        reportId: published.id,
        // The first briefing for this due day stamped the same
        // instant this one will.
        updatedAt: DateTime.utc(2026, 8, 8, 23, 59, 59),
        vectorClock: const VectorClock({'peer': 4}),
      ) as AgentReportHeadEntity;
      when(
        () => repository.getReportHead(any(), any()),
      ).thenAnswer((_) async => stored);
      when(
        () => repository.getEntity(published.id),
      ).thenAnswer((_) async => published);

      final result = await publishBriefing();
      expect(result.reportUpdated, isTrue);

      final head = upserts.whereType<AgentReportHeadEntity>().single;
      expect(head.updatedAt, stored.updatedAt);
      // What AgentSyncService persists for this write over the stored head.
      final resolved = resolveLocalAgentWrite(
        persisted: stored,
        write: head,
      ) as AgentReportHeadEntity;
      expect(
        resolved.reportId,
        upserts.whereType<AgentReportEntity>().single.id,
      );
    });

    test('advances over an OLDER published due day', () async {
      stubHeadPointingAt(publishedReport('2026-08-01'));

      final result = await publishBriefing();

      expect(result.reportUpdated, isTrue);
      expect(
        upserts.whereType<AgentReportHeadEntity>().single.reportId,
        upserts.whereType<AgentReportEntity>().single.id,
      );
    });

    test('advances when the published report carries no due day at all — '
        'a briefing written before the provenance key existed must not '
        'pin the head forever', () async {
      stubHeadPointingAt(
        AgentDomainEntity.agentReport(
          id: 'report-legacy',
          agentId: agentId,
          scope: AgentReportScopes.current,
          createdAt: testDate,
          vectorClock: null,
          content: 'standing',
        ) as AgentReportEntity,
      );

      final result = await publishBriefing();

      expect(result.reportUpdated, isTrue);
      expect(
        upserts.whereType<AgentReportHeadEntity>().single.reportId,
        upserts.whereType<AgentReportEntity>().single.id,
      );
    });

    test('advances when there is no head yet — the first briefing', () async {
      final result = await publishBriefing();

      expect(result.reportUpdated, isTrue);
      expect(upserts.whereType<AgentReportHeadEntity>(), hasLength(1));
    });
  });

  // An empty account cannot succeed until the user tops it up: re-arming at
  // once retried it on every scheduler pass.
  test('an inference refused for an empty account re-arms the escalation '
      'with a back-off, not at once', () async {
    stubGlmResolution();
    conversationRepository.sendMessageDelegate =
        ({
          required conversationId,
          required message,
          required model,
          required provider,
          required inferenceRepo,
          tools,
          toolChoice,
          temperature = 0,
          strategy,
        }) async => throw Exception(
          'Mistral API error (HTTP 402, Insufficient credits)',
        );

    final result = await run(
      tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
    );

    expect(result.success, isFalse);
    final rearmed = upserts.whereType<ScheduledWakeEntity>().single;
    expect(rearmed.scheduledAt, now.toUtc().add(const Duration(hours: 1)));
  });

  test('a facts-message write that fails returns a failed WakeResult, '
      'deletes the conversation and re-arms the consumed escalation — '
      'it used to throw out of execute past all three', () async {
    stubGlmResolution();
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      final entity = invocation.positionalArguments.first as AgentDomainEntity;
      if (entity is AgentMessagePayloadEntity) {
        throw StateError('outbox flush failed');
      }
      upserts.add(entity);
    });

    final result = await run(
      tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
    );

    expect(result.success, isFalse);
    expect(result.error, 'Relationship Phase B workflow failed (StateError)');
    expect(
      conversationRepository.deletedConversationIds,
      contains('test-conv-id'),
      reason: 'the finally-cleanup must cover this write too',
    );
    final rearmed = upserts.whereType<ScheduledWakeEntity>().single;
    expect(
      rearmed.workspaceKey,
      relationshipEscalationWorkspaceKey('2026-08-08'),
    );
    expect(rearmed.status, ScheduledWakeStatus.pending);
    // No inference was paid for.
    expect(conversationRepository.sendMessageDelegateCallCount, 0);
  });

  test(
    'banner copy is sanitized before persisting — an id the model echoed '
    'from FACTS never renders on the dock (the goal-workflow rule)',
    () async {
      stubGlmResolution();
      conversationRepository
        ..maxDelegateCalls = 1
        ..sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0,
              strategy,
            }) async {
              await strategy!.processToolCalls(
                toolCalls: [
                  toolCall(
                    RelationshipAgentToolNames.createRelationshipAd,
                    {
                      ...adArgs(),
                      'headline':
                          'Check in with Anna '
                          '(id: 6af9c4b0-1234-4abc-8def-a1b2c3d4e5f6)',
                    },
                  ),
                ],
                manager: conversationManager,
              );
              return null;
            };

      final result = await run(
        tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
      );

      expect(result.success, isTrue);
      final banner = upserts.whereType<RelationshipNudgeEntity>().single;
      expect(banner.brief.headline, 'Check in with Anna');
      expect(banner.brief.headline, isNot(contains('6af9c4b0')));
    },
  );

  test('the quiet window binds inside the output transaction: a banner '
      'dismissed today blocks the freshly created one', () async {
    stubGlmResolution();
    when(
      () => repository.getEntitiesByAgentId(any(), type: any(named: 'type')),
    ).thenAnswer(
      (_) async => [
        AgentDomainEntity.relationshipNudge(
          id: 'ad-dismissed',
          agentId: agentId,
          status: NudgeStatus.dismissed,
          brief: const NudgeBrief(
            headline: 'old',
            tone: NudgeTone.nudge,
            animation: NudgeBannerAnimation.steady,
          ),
          briefDigest: 'd',
          createdAt: testDate,
          updatedAt: testDate,
          vectorClock: null,
          dismissedAt: now.subtract(const Duration(hours: 1)),
        ),
      ],
    );
    conversationRepository.sendMessageDelegate =
        ({
          required conversationId,
          required message,
          required model,
          required provider,
          required inferenceRepo,
          tools,
          toolChoice,
          temperature = 0,
          strategy,
        }) async {
          await strategy!.processToolCalls(
            toolCalls: [
              toolCall(
                RelationshipAgentToolNames.updateRelationshipReport,
                briefingArgs(),
              ),
              toolCall(
                RelationshipAgentToolNames.createRelationshipAd,
                adArgs(),
                id: 'call-2',
              ),
            ],
            manager: conversationManager,
          );
          return null;
        };

    await run(tokens: {relationshipEscalationWorkspaceKey('2026-08-08')});
    expect(
      upserts.whereType<RelationshipNudgeEntity>(),
      isEmpty,
      reason: 'the rest-of-day quiet window holds (ADR 0055)',
    );
    expect(
      upserts.whereType<AgentReportEntity>(),
      hasLength(1),
      reason: 'the briefing itself still publishes',
    );
  });

  test('the persistence fence: a person deleted while the model was '
      'thinking gets NOTHING published beside them', () async {
    stubGlmResolution();
    var reads = 0;
    when(
      () =>
          relationshipRepository.getRelationshipByIdUnfiltered(relationshipId),
    ).thenAnswer((_) async {
      reads++;
      // Alive for the single pre-inference read (model resolution reuses
      // it), deleted for the in-transaction fence re-read.
      return reads <= 1 ? relationship() : relationship(deletedAt: now);
    });
    conversationRepository.sendMessageDelegate =
        ({
          required conversationId,
          required message,
          required model,
          required provider,
          required inferenceRepo,
          tools,
          toolChoice,
          temperature = 0,
          strategy,
        }) async {
          await strategy!.processToolCalls(
            toolCalls: [
              toolCall(
                RelationshipAgentToolNames.updateRelationshipReport,
                briefingArgs(),
              ),
            ],
            manager: conversationManager,
          );
          return null;
        };

    final result = await run(
      tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
    );
    expect(result.success, isTrue);
    expect(upserts.whereType<AgentReportEntity>(), isEmpty);
    expect(upserts.whereType<AgentReportHeadEntity>(), isEmpty);
  });

  test('the persistence fence honors REVOKED consent: un-marking important '
      'while the model was thinking silences this very wake — no report, '
      'no head, no banner, not just quiet from the next tick on', () async {
    stubGlmResolution();
    var reads = 0;
    when(
      () =>
          relationshipRepository.getRelationshipByIdUnfiltered(relationshipId),
    ).thenAnswer((_) async {
      reads++;
      // Important for the pre-inference eligibility gate, un-marked for
      // the in-transaction fence re-read.
      return reads <= 1 ? relationship() : relationship(important: false);
    });
    conversationRepository.sendMessageDelegate =
        ({
          required conversationId,
          required message,
          required model,
          required provider,
          required inferenceRepo,
          tools,
          toolChoice,
          temperature = 0,
          strategy,
        }) async {
          await strategy!.processToolCalls(
            toolCalls: [
              toolCall(
                RelationshipAgentToolNames.updateRelationshipReport,
                briefingArgs(),
              ),
              toolCall(
                RelationshipAgentToolNames.createRelationshipAd,
                adArgs(),
                id: 'call-2',
              ),
            ],
            manager: conversationManager,
          );
          return null;
        };

    final result = await run(
      tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
    );
    expect(result.success, isTrue);
    expect(upserts.whereType<AgentReportEntity>(), isEmpty);
    expect(upserts.whereType<AgentReportHeadEntity>(), isEmpty);
    expect(upserts.whereType<RelationshipNudgeEntity>(), isEmpty);
  });

  test('the consent fence exempts the explicit Brief me — the user asked '
      'directly, so the briefing publishes even for an un-marked '
      'person', () async {
    stubGlmResolution();
    when(
      () =>
          relationshipRepository.getRelationshipByIdUnfiltered(relationshipId),
    ).thenAnswer((_) async => relationship(important: false));
    conversationRepository.sendMessageDelegate =
        ({
          required conversationId,
          required message,
          required model,
          required provider,
          required inferenceRepo,
          tools,
          toolChoice,
          temperature = 0,
          strategy,
        }) async {
          await strategy!.processToolCalls(
            toolCalls: [
              toolCall(
                RelationshipAgentToolNames.updateRelationshipReport,
                briefingArgs(),
              ),
            ],
            manager: conversationManager,
          );
          return null;
        };

    final result = await run(tokens: {relationshipReportRefreshTriggerToken});
    expect(result.success, isTrue);
    expect(upserts.whereType<AgentReportEntity>(), hasLength(1));
  });

  test('an interactive turn persists the visible reply under its stable '
      'run-scoped carrier id', () async {
    stubGlmResolution();
    conversationRepository.sendMessageDelegate =
        ({
          required conversationId,
          required message,
          required model,
          required provider,
          required inferenceRepo,
          tools,
          toolChoice,
          temperature = 0,
          strategy,
        }) async {
          expect(message, contains('PENDING USER MESSAGE'));
          await strategy!.processToolCalls(
            toolCalls: [
              toolCall(RelationshipAgentToolNames.replyToUser, {
                'message': 'You last spoke two weeks ago, about the move.',
              }),
              toolCall(
                RelationshipAgentToolNames.updateRelationshipReport,
                briefingArgs(),
                id: 'call-2',
              ),
            ],
            manager: conversationManager,
          );
          return null;
        };

    final result = await run(pendingUserMessage: 'How are things with Anna?');
    expect(result.success, isTrue);
    // The strategy's per-tool-call recording also writes action rows; the
    // stable carrier id is what makes the VISIBLE reply recognizable.
    final reply = upserts.whereType<AgentMessageEntity>().singleWhere(
      (m) => m.id == relationshipAgentReplyMessageId(agentId, 'run-1'),
    );
    expect(reply.kind, AgentMessageKind.action);
    expect(reply.metadata.toolName, 'reply_to_user');
  });

  test('executeUserMessage refuses an unavailable source turn instead of '
      'inventing one', () async {
    final result = await withClock(
      Clock.fixed(now),
      () => workflow.executeUserMessage(
        agentIdentity: identity(),
        runKey: 'run-1',
        triggerTokens: const {},
        threadId: 'thread-1',
        messageId: 'missing-message',
      ),
    );
    expect(result.success, isFalse);
    expect(conversationRepository.sendMessageDelegateCallCount, 0);
  });

  AgentMessageEntity sourceTurn({
    String? owner,
    String? contentEntryId = 'payload-1',
  }) => AgentDomainEntity.agentMessage(
    id: 'msg-1',
    agentId: owner ?? agentId,
    threadId: 'thread-0',
    kind: AgentMessageKind.user,
    createdAt: testDate,
    vectorClock: null,
    contentEntryId: contentEntryId,
    metadata: const AgentMessageMetadata(),
  ) as AgentMessageEntity;

  Future<WakeResult> runUserMessage() => withClock(
    Clock.fixed(now),
    () => workflow.executeUserMessage(
      agentIdentity: identity(),
      runKey: 'run-1',
      triggerTokens: const {},
      threadId: 'thread-1',
      messageId: 'msg-1',
    ),
  );

  test('executeUserMessage refuses a source turn owned by ANOTHER agent — '
      "one agent must never answer from another's mailbox", () async {
    when(
      () => repository.getEntity('msg-1'),
    ).thenAnswer((_) async => sourceTurn(owner: 'someone-else'));
    final result = await runUserMessage();
    expect(result.success, isFalse);
    expect(result.error, contains('source message'));
    expect(conversationRepository.sendMessageDelegateCallCount, 0);
  });

  test('executeUserMessage refuses a turn whose payload is gone', () async {
    when(
      () => repository.getEntity('msg-1'),
    ).thenAnswer((_) async => sourceTurn());
    final result = await runUserMessage();
    expect(result.success, isFalse);
    expect(result.error, contains('payload'));
    expect(conversationRepository.sendMessageDelegateCallCount, 0);
  });

  test('executeUserMessage resolves the durable turn and enters the run '
      'as the pending user message', () async {
    when(
      () => repository.getEntity('msg-1'),
    ).thenAnswer((_) async => sourceTurn());
    when(() => repository.getEntity('payload-1')).thenAnswer(
      (_) async => AgentDomainEntity.agentMessagePayload(
        id: 'payload-1',
        agentId: agentId,
        createdAt: testDate,
        vectorClock: null,
        content: const <String, Object?>{'text': '  How is Anna?  '},
      ) as AgentMessagePayloadEntity,
    );
    // No provider stubs: the delegated interactive run reaches the model
    // resolution step and fails THERE — proof the €0 gates admitted it.
    final result = await runUserMessage();
    expect(result.success, isFalse);
    expect(result.error, contains('no inference provider'));
  });

  test('a reply to a durable turn records that turn as its operationId, so '
      'a reader can pair the question with its answer', () async {
    when(
      () => repository.getEntity('msg-1'),
    ).thenAnswer((_) async => sourceTurn());
    when(() => repository.getEntity('payload-1')).thenAnswer(
      (_) async => AgentDomainEntity.agentMessagePayload(
        id: 'payload-1',
        agentId: agentId,
        createdAt: testDate,
        vectorClock: null,
        content: const <String, Object?>{'text': 'How is Anna?'},
      ) as AgentMessagePayloadEntity,
    );
    stubGlmResolution();
    conversationRepository.sendMessageDelegate =
        ({
          required conversationId,
          required message,
          required model,
          required provider,
          required inferenceRepo,
          tools,
          toolChoice,
          temperature = 0,
          strategy,
        }) async {
          await strategy!.processToolCalls(
            toolCalls: [
              toolCall(RelationshipAgentToolNames.replyToUser, {
                'message': 'You last spoke two weeks ago.',
              }),
            ],
            manager: conversationManager,
          );
          return null;
        };

    final result = await runUserMessage();

    expect(result.success, isTrue);
    final reply = upserts.whereType<AgentMessageEntity>().singleWhere(
      (m) => m.id == relationshipAgentReplyMessageId(agentId, 'run-1'),
    );
    expect(reply.metadata.operationId, 'msg-1');
  });

  test('the mixin wiring exposes the injected logger and the workflow log '
      'domain', () {
    final logger = MockDomainLogger();
    final wired = RelationshipAgentWorkflow(
      repository: repository,
      syncService: syncService,
      phaseA: RelationshipAgentPhaseA(
        repository: repository,
        syncService: syncService,
        relationshipRepository: relationshipRepository,
      ),
      relationshipRepository: relationshipRepository,
      conversationRepository: conversationRepository,
      cloudInferenceRepository: MockCloudInferenceRepository(),
      aiConfigRepository: aiConfigRepository,
      domainLogger: logger,
    );
    expect(wired.domainLogger, same(logger));
    expect(wired.errorLogDomain, LogDomain.agentWorkflow);
  });

  test('an explicit Brief me pins the refresh directive into the facts, '
      'persists the assistant close as a thought, and records the wake '
      'token usage', () async {
    stubGlmResolution();
    when(() => conversationManager.messages).thenReturn(
      const [
        AssistantMessage(content: 'Done — see the briefing.'),
      ],
    );
    conversationRepository.sendMessageDelegate =
        ({
          required conversationId,
          required message,
          required model,
          required provider,
          required inferenceRepo,
          tools,
          toolChoice,
          temperature = 0,
          strategy,
        }) async {
          expect(message, contains('USER EXPLICITLY REQUESTED'));
          await strategy!.processToolCalls(
            toolCalls: [
              toolCall(RelationshipAgentToolNames.updateRelationshipReport, {
                ...briefingArgs(),
                'healthConfidence': 0.8,
              }),
            ],
            manager: conversationManager,
          );
          return const InferenceUsage(inputTokens: 800, outputTokens: 120);
        };

    final result = await run(tokens: {relationshipReportRefreshTriggerToken});

    expect(result.success, isTrue);
    final report = upserts.whereType<AgentReportEntity>().single;
    expect(
      report.provenance[RelationshipReportProvenanceKeys.healthRationale],
      isNotNull,
      reason: 'the rationale is what the card renders under the band',
    );
    expect(
      report.provenance.keys,
      isNot(contains('relationship_health_confidence')),
      reason: 'a confidence is no longer asked for, so none is stored',
    );
    expect(
      upserts.whereType<AgentMessagePayloadEntity>().where(
        (p) => p.content['text'] == 'Done — see the briefing.',
      ),
      hasLength(1),
      reason: 'the assistant close persists as a durable thought payload',
    );
    final usage = upserts.whereType<WakeTokenUsageEntity>().single;
    expect(usage.inputTokens, 800);
    expect(usage.outputTokens, 120);
    expect(usage.modelId, 'glm-5.2');
  });

  test('a rejected usage row never fails the wake it accounts for', () async {
    stubGlmResolution();
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      final entity = invocation.positionalArguments.first as AgentDomainEntity;
      if (entity is WakeTokenUsageEntity) {
        throw StateError('usage row rejected');
      }
      upserts.add(entity);
    });
    conversationRepository.sendMessageDelegate =
        ({
          required conversationId,
          required message,
          required model,
          required provider,
          required inferenceRepo,
          tools,
          toolChoice,
          temperature = 0,
          strategy,
        }) async {
          await strategy!.processToolCalls(
            toolCalls: [
              toolCall(
                RelationshipAgentToolNames.updateRelationshipReport,
                briefingArgs(),
              ),
              toolCall(
                RelationshipAgentToolNames.createRelationshipAd,
                adArgs(),
                id: 'call-2',
              ),
            ],
            manager: conversationManager,
          );
          return const InferenceUsage(inputTokens: 100);
        };

    final result = await run(
      tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
    );
    expect(result.success, isTrue);
    expect(upserts.whereType<AgentReportEntity>(), hasLength(1));
  });

  test('a wake that owed a briefing but received none forces ONE pinned '
      'retry, merging the usage of both passes', () async {
    stubGlmResolution();
    conversationRepository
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
            temperature = 0,
            strategy,
          }) async {
            if (conversationRepository.sendMessageDelegateCallCount == 1) {
              // First pass: the model produced nothing.
              return const InferenceUsage(inputTokens: 500);
            }
            expect(message, contains('briefing is required'));
            await strategy!.processToolCalls(
              toolCalls: [
                toolCall(
                  RelationshipAgentToolNames.updateRelationshipReport,
                  briefingArgs(),
                ),
                toolCall(
                  RelationshipAgentToolNames.createRelationshipAd,
                  adArgs(),
                  id: 'call-2',
                ),
              ],
              manager: conversationManager,
            );
            return const InferenceUsage(inputTokens: 300);
          };

    final result = await run(
      tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
    );
    expect(result.success, isTrue);
    expect(conversationRepository.sendMessageDelegateCallCount, 2);
    expect(upserts.whereType<AgentReportEntity>(), hasLength(1));
    expect(
      upserts.whereType<WakeTokenUsageEntity>().single.inputTokens,
      800,
      reason: 'primary and pinned-retry usage merge into one row',
    );
  });

  test('a pinned retry that itself throws is contained — the primary '
      "pass's outcome still persists", () async {
    stubGlmResolution();
    conversationRepository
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
            temperature = 0,
            strategy,
          }) async {
            if (conversationRepository.sendMessageDelegateCallCount == 1) {
              return null;
            }
            throw Exception('retry provider down');
          };

    final result = await run(
      tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
    );
    expect(result.success, isTrue);
    expect(conversationRepository.sendMessageDelegateCallCount, 2);
    expect(upserts.whereType<AgentReportEntity>(), isEmpty);
  });

  test('an interactive turn that never produces a visible reply fails '
      'loudly instead of silently swallowing the user message', () async {
    stubGlmResolution();
    conversationRepository.sendMessageDelegate = ({
      required conversationId,
      required message,
      required model,
      required provider,
      required inferenceRepo,
      tools,
      toolChoice,
      temperature = 0,
      strategy,
    }) async => null;

    final result = await run(pendingUserMessage: 'How is Anna?');
    expect(result.success, isFalse);
    expect(result.error, 'Relationship Phase B workflow failed (StateError)');
  });

  test('a deferred outbox-flush failure AFTER the interactive reply '
      'committed is not reported as a failed turn — that would duplicate '
      'the visible reply on retry', () async {
    stubGlmResolution();
    // The output transaction commits and only then fails, like a deferred
    // outbox flush: every write in it really happened.
    syncService.transactionDelegate = commitThenThrowTransaction;
    when(
      () => repository.getEntity(
        relationshipAgentReplyMessageId(agentId, 'run-1'),
      ),
    ).thenAnswer(
      // Reads back the carrier this wake committed, so the check is held to
      // the shape production persists — not a hand-built approximation.
      (_) async => upserts
          .whereType<AgentMessageEntity>()
          .where(
            (m) => m.id == relationshipAgentReplyMessageId(agentId, 'run-1'),
          )
          .firstOrNull,
    );
    conversationRepository.sendMessageDelegate =
        ({
          required conversationId,
          required message,
          required model,
          required provider,
          required inferenceRepo,
          tools,
          toolChoice,
          temperature = 0,
          strategy,
        }) async {
          await strategy!.processToolCalls(
            toolCalls: [
              toolCall(RelationshipAgentToolNames.replyToUser, {
                'message': 'You last spoke two weeks ago.',
              }),
              toolCall(
                RelationshipAgentToolNames.updateRelationshipReport,
                briefingArgs(),
                id: 'call-2',
              ),
            ],
            manager: conversationManager,
          );
          return null;
        };

    final result = await run(pendingUserMessage: 'How is Anna?');
    expect(result.success, isTrue);
    expect(
      upserts.whereType<AgentReportHeadEntity>(),
      hasLength(1),
      reason: 'the whole output batch committed before the flush failed',
    );
  });

  test('a persistence failure with NO committed reply rethrows and '
      're-arms the consumed escalation', () async {
    stubGlmResolution();
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      final entity = invocation.positionalArguments.first as AgentDomainEntity;
      if (entity is AgentReportHeadEntity) {
        throw StateError('write rejected');
      }
      upserts.add(entity);
    });
    conversationRepository.sendMessageDelegate =
        ({
          required conversationId,
          required message,
          required model,
          required provider,
          required inferenceRepo,
          tools,
          toolChoice,
          temperature = 0,
          strategy,
        }) async {
          await strategy!.processToolCalls(
            toolCalls: [
              toolCall(
                RelationshipAgentToolNames.updateRelationshipReport,
                briefingArgs(),
              ),
            ],
            manager: conversationManager,
          );
          return null;
        };

    final result = await run(
      tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
    );
    expect(result.success, isFalse);
    final rearmed = upserts.whereType<ScheduledWakeEntity>().single;
    expect(
      rearmed.workspaceKey,
      relationshipEscalationWorkspaceKey('2026-08-08'),
    );
    expect(rearmed.scheduledAt, now.toUtc());
    expect(
      rearmed.triggerTokens,
      [relationshipEscalationWorkspaceKey('2026-08-08')],
    );
  });

  // Regression: a revoked key was retried at once, on every scheduler pass,
  // for as long as it stayed revoked.
  test(
    'a wake refused for its API key backs off like a setup problem',
    () async {
      stubGlmResolution();
      conversationRepository.sendMessageDelegate =
          ({
            required conversationId,
            required message,
            required model,
            required provider,
            required inferenceRepo,
            tools,
            toolChoice,
            temperature = 0,
            strategy,
          }) async => throw Exception(
            'Gemini streaming error 403 for model gemini-3-flash: '
            '{"error": {"status": "PERMISSION_DENIED"}}. '
            'If rate-limited (429), wait and retry.',
          );

      final result = await run(
        tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
      );

      expect(result.success, isFalse);
      final rearmed = upserts.whereType<ScheduledWakeEntity>().single;
      expect(rearmed.scheduledAt, now.toUtc().add(const Duration(hours: 1)));
    },
  );

  test('a re-arm write failure is contained — the wake still reports its '
      'own error', () async {
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      final entity = invocation.positionalArguments.first as AgentDomainEntity;
      if (entity is ScheduledWakeEntity) {
        throw StateError('wake store unavailable');
      }
      upserts.add(entity);
    });
    final result = await run(
      tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
    );
    expect(result.success, isFalse);
    expect(result.error, contains('no inference provider'));
  });

  test('the model may snooze the active banner it was shown; a snoozed '
      'row also blocks minting a second banner', () async {
    stubGlmResolution();
    when(
      () => repository.getEntitiesByAgentId(any(), type: any(named: 'type')),
    ).thenAnswer(
      (_) async => [
        AgentDomainEntity.relationshipNudge(
          id: 'ad-live',
          agentId: agentId,
          status: NudgeStatus.active,
          brief: const NudgeBrief(
            headline: 'Call Anna.',
            tone: NudgeTone.nudge,
            animation: NudgeBannerAnimation.steady,
          ),
          briefDigest: 'd',
          createdAt: testDate,
          updatedAt: testDate,
          vectorClock: null,
          activatedAt: DateTime(2026, 8, 15),
        ),
      ],
    );
    conversationRepository.sendMessageDelegate =
        ({
          required conversationId,
          required message,
          required model,
          required provider,
          required inferenceRepo,
          tools,
          toolChoice,
          temperature = 0,
          strategy,
        }) async {
          await strategy!.processToolCalls(
            toolCalls: [
              toolCall(RelationshipAgentToolNames.snoozeRelationshipAd, {
                'adId': 'ad-live',
                'until': '2026-08-17T09:00:00+02:00',
                'reason': 'User plans to call tomorrow morning.',
              }),
              toolCall(
                RelationshipAgentToolNames.updateRelationshipReport,
                briefingArgs(),
                id: 'call-2',
              ),
              toolCall(
                RelationshipAgentToolNames.createRelationshipAd,
                adArgs(),
                id: 'call-3',
              ),
            ],
            manager: conversationManager,
          );
          return null;
        };

    final result = await run(
      tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
    );
    expect(result.success, isTrue);
    final snoozed = upserts.whereType<RelationshipNudgeEntity>().single;
    expect(snoozed.id, 'ad-live');
    expect(snoozed.snoozedUntil, DateTime.utc(2026, 8, 17, 7));
    expect(
      upserts.whereType<RelationshipNudgeEntity>().where(
        (n) => n.id == relationshipAdId(agentId, 'run-1'),
      ),
      isEmpty,
      reason: 'a fresh active (snoozed) row blocks a second banner',
    );
  });

  test("the person's own AI profile routes inference ahead of the default "
      'model (ADR 0059 Decision 7)', () async {
    when(
      () =>
          relationshipRepository.getRelationshipByIdUnfiltered(relationshipId),
    ).thenAnswer((_) async => relationship(profileId: 'profile-1'));
    when(() => aiConfigRepository.getConfigById('profile-1')).thenAnswer(
      (_) async => AiConfig.inferenceProfile(
        id: 'profile-1',
        name: 'My profile',
        createdAt: DateTime(2026),
        thinkingModelId: 'model-claude',
      ),
    );
    // The configured model catalogue holds ONLY the profile's model — the
    // default melious route cannot resolve, so success proves the
    // person-profile route was taken.
    final claudeModel = AiConfig.model(
      id: 'model-claude',
      name: 'Claude',
      providerModelId: 'claude-x',
      inferenceProviderId: 'anthropic-provider',
      createdAt: DateTime(2026),
      inputModalities: const [Modality.text],
      outputModalities: const [Modality.text],
      isReasoningModel: true,
      supportsFunctionCalling: true,
      description: 'claude',
    ) as AiConfigModel;
    when(
      () => aiConfigRepository.getConfigsByType(AiConfigType.model),
    ).thenAnswer((_) async => [claudeModel]);
    when(
      () => aiConfigRepository.getConfigById('anthropic-provider'),
    ).thenAnswer(
      (_) async => AiConfig.inferenceProvider(
        id: 'anthropic-provider',
        baseUrl: 'https://api.anthropic.com',
        apiKey: 'key',
        name: 'Anthropic',
        createdAt: DateTime(2026),
        inferenceProviderType: InferenceProviderType.anthropic,
      ),
    );
    conversationRepository.sendMessageDelegate =
        ({
          required conversationId,
          required message,
          required model,
          required provider,
          required inferenceRepo,
          tools,
          toolChoice,
          temperature = 0,
          strategy,
        }) async {
          expect(model, 'claude-x');
          expect(provider.name, 'Anthropic');
          await strategy!.processToolCalls(
            toolCalls: [
              toolCall(
                RelationshipAgentToolNames.updateRelationshipReport,
                briefingArgs(),
              ),
            ],
            manager: conversationManager,
          );
          return null;
        };

    final result = await run(
      tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
    );
    expect(result.success, isTrue);
    expect(upserts.whereType<AgentReportEntity>(), hasLength(1));
  });

  group('resolveRelationshipAgentModel — the chain (ADR 0040 Decision 6)', () {
    final anthropicProvider = AiConfig.inferenceProvider(
      id: 'anthropic-provider',
      baseUrl: 'https://api.anthropic.com',
      apiKey: 'key',
      name: 'Anthropic',
      createdAt: DateTime(2026),
      inferenceProviderType: InferenceProviderType.anthropic,
    ) as AiConfigInferenceProvider;
    final claudeModel = AiConfig.model(
      id: 'model-claude',
      name: 'Claude',
      providerModelId: 'claude-x',
      inferenceProviderId: 'anthropic-provider',
      createdAt: DateTime(2026),
      inputModalities: const [Modality.text],
      outputModalities: const [Modality.text],
      isReasoningModel: true,
      supportsFunctionCalling: true,
      description: 'claude',
    ) as AiConfigModel;

    RelationshipEntry personInCategory({String? profileId}) =>
        relationship(profileId: profileId).copyWith(
          meta: meta(relationshipId).copyWith(categoryId: 'cat-1'),
        );

    /// The catalogue holds ONLY the category profile's model, so a resolved
    /// route proves the category step and nothing else.
    void stubCategoryProfileOnClaude() {
      when(() => aiConfigRepository.getConfigById('profile-cat')).thenAnswer(
        (_) async => AiConfig.inferenceProfile(
          id: 'profile-cat',
          name: 'Family profile',
          createdAt: DateTime(2026),
          thinkingModelId: 'model-claude',
        ),
      );
      when(
        () => aiConfigRepository.getConfigsByType(AiConfigType.model),
      ).thenAnswer((_) async => [claudeModel]);
      when(
        () => aiConfigRepository.getConfigById('anthropic-provider'),
      ).thenAnswer((_) async => anthropicProvider);
    }

    Future<String?> categoryLookup(String categoryId) async =>
        categoryId == 'cat-1' ? 'profile-cat' : null;

    test(
      'the Settings default supplies an otherwise unconfigured person',
      () async {
        stubCategoryProfileOnClaude();
        when(
          aiConfigRepository.getDefaultProfileId,
        ).thenAnswer((_) async => 'profile-cat');
        final resolved = await resolveRelationshipAgentModel(
          relationship: relationship(),
          agentIdentity: identity(),
          aiConfigRepository: aiConfigRepository,
          domainLogger: MockDomainLogger(),
        );
        expect(resolved?.modelId, 'claude-x');
        expect(resolved?.profileId, 'profile-cat');
      },
    );

    test(
      'briefing recovers after selecting a usable default and records its author',
      () async {
        var selectedId = 'missing-profile';
        when(
          aiConfigRepository.getDefaultProfileId,
        ).thenAnswer((_) async => selectedId);
        stubCategoryProfileOnClaude();
        final failed = await run(
          tokens: {relationshipReportRefreshTriggerToken},
        );
        expect(failed.success, isFalse);
        expect(conversationRepository.sendMessageDelegateCallCount, 0);
        expect(upserts.whereType<AgentReportEntity>(), isEmpty);
        selectedId = 'profile-cat';
        conversationRepository.sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0,
              strategy,
            }) async {
              expect(model, claudeModel.providerModelId);
              expect(provider.id, anthropicProvider.id);
              await strategy!.processToolCalls(
                toolCalls: [
                  toolCall(
                    RelationshipAgentToolNames.updateRelationshipReport,
                    briefingArgs(),
                  ),
                ],
                manager: conversationManager,
              );
              return null;
            };
        final recovered = await run(
          tokens: {relationshipReportRefreshTriggerToken},
        );
        expect(recovered.success, isTrue);
        expect(recovered.reportUpdated, isTrue);
        final report = upserts.whereType<AgentReportEntity>().single;
        expect(report.content, contains('Full briefing'));
        final provenance = ReportInferenceProvenance.tryRead(report.provenance);
        expect(provenance?.profileId, selectedId);
        expect(
          provenance?.executor.servingProviderConfigId,
          anthropicProvider.id,
        );
        expect(provenance?.executor.modelConfigId, claudeModel.id);
      },
    );

    test('a missing Settings default does not silently choose GLM', () async {
      stubGlmResolution();
      when(
        aiConfigRepository.getDefaultProfileId,
      ).thenAnswer((_) async => 'missing-profile');
      final resolved = await resolveRelationshipAgentModel(
        relationship: relationship(),
        agentIdentity: identity(),
        aiConfigRepository: aiConfigRepository,
        domainLogger: MockDomainLogger(),
      );
      expect(resolved, isNull);
    });

    test('the model chosen in agent setup overrides legacy routes', () async {
      stubCategoryProfileOnClaude();
      when(
        () => aiConfigRepository.getConfigById(claudeModel.id),
      ).thenAnswer((_) async => claudeModel);
      final configured = identity().copyWith(
        config: const AgentConfig(
          inferenceSetup: AgentInferenceSetup(
            mode: AgentInferenceSetupMode.configured,
            origin: AgentInferenceSetupOrigin.user,
            thinkingModelOverrideId: 'model-claude',
          ),
        ),
      );

      final resolved = await resolveRelationshipAgentModel(
        relationship: relationship(),
        agentIdentity: configured,
        aiConfigRepository: aiConfigRepository,
        domainLogger: MockDomainLogger(),
      );

      expect(resolved?.modelId, 'claude-x');
      expect(resolved?.provider, anthropicProvider);
      expect(resolved?.profileId, isNull);
    });

    test(
      'a typed base profile resolves without a legacy profile mirror',
      () async {
        stubCategoryProfileOnClaude();
        final resolved = await resolveRelationshipAgentModel(
          relationship: relationship(),
          agentIdentity: identity().copyWith(
            config: const AgentConfig(
              inferenceSetup: AgentInferenceSetup(
                mode: AgentInferenceSetupMode.configured,
                origin: AgentInferenceSetupOrigin.user,
                baseProfileId: 'profile-cat',
              ),
            ),
          ),
          aiConfigRepository: aiConfigRepository,
          domainLogger: MockDomainLogger(),
        );

        expect(resolved?.modelId, 'claude-x');
        expect(resolved?.profileId, 'profile-cat');
      },
    );

    for (final mode in AgentInferenceSetupMode.values) {
      test(
        'an unresolved typed $mode setup never falls through to GLM',
        () async {
          stubGlmResolution();
          final resolved = await resolveRelationshipAgentModel(
            relationship: relationship(),
            agentIdentity: identity().copyWith(
              config: AgentConfig(
                inferenceSetup: AgentInferenceSetup(
                  mode: mode,
                  origin: AgentInferenceSetupOrigin.user,
                  thinkingModelOverrideId: 'missing-model',
                ),
              ),
            ),
            aiConfigRepository: aiConfigRepository,
            domainLogger: MockDomainLogger(),
          );

          expect(resolved, isNull);
          verifyNever(
            () => aiConfigRepository.getConfigsByType(AiConfigType.model),
          );
        },
      );
    }

    test("the category's default profile routes when neither the person nor "
        'the agent pins one — the ordinary setup', () async {
      stubCategoryProfileOnClaude();

      final resolved = await resolveRelationshipAgentModel(
        relationship: personInCategory(),
        agentIdentity: identity(),
        aiConfigRepository: aiConfigRepository,
        domainLogger: MockDomainLogger(),
        categoryProfileLookup: categoryLookup,
      );

      expect(resolved?.profileId, 'profile-cat');
      expect(resolved?.modelId, 'claude-x');
      expect(resolved?.provider.id, 'anthropic-provider');
    });

    test('without a category lookup the same person has no route at all — '
        'the chain "Brief me" used to hit', () async {
      stubCategoryProfileOnClaude();

      final resolved = await resolveRelationshipAgentModel(
        relationship: personInCategory(),
        agentIdentity: identity(),
        aiConfigRepository: aiConfigRepository,
        domainLogger: MockDomainLogger(),
      );

      expect(resolved, isNull);
    });

    test(
      "the person's own profile still wins over the category default",
      () async {
        stubCategoryProfileOnClaude();
        // The person's profile routes through the melious default model.
        when(() => aiConfigRepository.getConfigById('profile-1')).thenAnswer(
          (_) async => AiConfig.inferenceProfile(
            id: 'profile-1',
            name: 'Mine',
            createdAt: DateTime(2026),
            thinkingModelId: 'model-glm',
          ),
        );
        when(
          () => aiConfigRepository.getConfigsByType(AiConfigType.model),
        ).thenAnswer((_) async => [claudeModel, glmModel]);
        when(
          () => aiConfigRepository.getConfigById('melious-provider'),
        ).thenAnswer((_) async => meliousProvider);

        final resolved = await resolveRelationshipAgentModel(
          relationship: personInCategory(profileId: 'profile-1'),
          agentIdentity: identity(),
          aiConfigRepository: aiConfigRepository,
          domainLogger: MockDomainLogger(),
          categoryProfileLookup: categoryLookup,
        );

        expect(resolved?.profileId, 'profile-1');
        expect(resolved?.provider.id, 'melious-provider');
      },
    );

    test('a dangling category default falls through to the validated default '
        'model', () async {
      stubGlmResolution();

      final resolved = await resolveRelationshipAgentModel(
        relationship: personInCategory(),
        agentIdentity: identity(),
        aiConfigRepository: aiConfigRepository,
        domainLogger: MockDomainLogger(),
        categoryProfileLookup: (_) async => 'gone',
      );

      expect(resolved?.profileId, isNull);
      expect(resolved?.provider.id, 'melious-provider');
    });

    test('an explicit profile resolves before the category lookup runs — a '
        'failing category read cannot take down a pinned route', () async {
      stubGlmResolution();
      when(() => aiConfigRepository.getConfigById('profile-1')).thenAnswer(
        (_) async => AiConfig.inferenceProfile(
          id: 'profile-1',
          name: 'Mine',
          createdAt: DateTime(2026),
          thinkingModelId: 'model-glm',
        ),
      );

      final resolved = await resolveRelationshipAgentModel(
        relationship: personInCategory(profileId: 'profile-1'),
        agentIdentity: identity(),
        aiConfigRepository: aiConfigRepository,
        domainLogger: MockDomainLogger(),
        categoryProfileLookup: (_) async =>
            throw StateError('the category read failed'),
      );

      expect(resolved?.profileId, 'profile-1');
    });

    group('a category snapshot follows the category as it is now', () {
      AgentIdentityEntity snapshotOf(String profileId) => identity().copyWith(
        config: AgentConfig(
          profileId: profileId,
          inferenceSetup: AgentInferenceSetup(
            mode: AgentInferenceSetupMode.configured,
            origin: AgentInferenceSetupOrigin.categorySnapshot,
            baseProfileId: profileId,
            originEntityId: 'cat-old',
          ),
        ),
      );

      test("the person's current category wins over the profile the old "
          'category named at creation', () async {
        stubCategoryProfileOnClaude();
        // The stale snapshot points at a GLM profile that still resolves —
        // the route must not take it.
        when(() => aiConfigRepository.getConfigById('profile-old')).thenAnswer(
          (_) async => AiConfig.inferenceProfile(
            id: 'profile-old',
            name: 'Old category',
            createdAt: DateTime(2026),
            thinkingModelId: 'model-glm',
          ),
        );

        final resolved = await resolveRelationshipAgentModel(
          relationship: personInCategory(),
          agentIdentity: snapshotOf('profile-old'),
          aiConfigRepository: aiConfigRepository,
          domainLogger: MockDomainLogger(),
          categoryProfileLookup: categoryLookup,
        );

        expect(resolved?.profileId, 'profile-cat');
        expect(resolved?.provider.id, 'anthropic-provider');
        verifyNever(() => aiConfigRepository.getConfigById('profile-old'));
      });

      test('a category that names no profile any more hands the person to '
          'the Settings default, not the stale copy', () async {
        stubCategoryProfileOnClaude();
        when(
          aiConfigRepository.getDefaultProfileId,
        ).thenAnswer((_) async => 'profile-cat');

        final resolved = await resolveRelationshipAgentModel(
          relationship: personInCategory(),
          agentIdentity: snapshotOf('profile-old'),
          aiConfigRepository: aiConfigRepository,
          domainLogger: MockDomainLogger(),
          categoryProfileLookup: (_) async => null,
        );

        expect(resolved?.profileId, 'profile-cat');
        verifyNever(() => aiConfigRepository.getConfigById('profile-old'));
      });

      test(
        'a disabled snapshot — *Use category default* on a category '
        'without a profile — follows the category once it names one',
        () async {
          stubCategoryProfileOnClaude();

          final resolved = await resolveRelationshipAgentModel(
            relationship: personInCategory(),
            agentIdentity: identity().copyWith(
              config: const AgentConfig(
                inferenceSetup: AgentInferenceSetup(
                  mode: AgentInferenceSetupMode.disabled,
                  origin: AgentInferenceSetupOrigin.categorySnapshot,
                  originEntityId: 'cat-1',
                ),
              ),
            ),
            aiConfigRepository: aiConfigRepository,
            domainLogger: MockDomainLogger(),
            categoryProfileLookup: categoryLookup,
          );

          expect(resolved?.profileId, 'profile-cat');
        },
      );

      test(
        'a model the user picked on the copy is their choice, and the '
        'category no longer moves it',
        () async {
          stubCategoryProfileOnClaude();
          when(
            () => aiConfigRepository.getConfigById(claudeModel.id),
          ).thenAnswer((_) async => claudeModel);

          final resolved = await resolveRelationshipAgentModel(
            relationship: personInCategory(),
            agentIdentity: identity().copyWith(
              config: const AgentConfig(
                inferenceSetup: AgentInferenceSetup(
                  mode: AgentInferenceSetupMode.configured,
                  origin: AgentInferenceSetupOrigin.categorySnapshot,
                  baseProfileId: 'profile-old',
                  thinkingModelOverrideId: 'model-claude',
                ),
              ),
            ),
            aiConfigRepository: aiConfigRepository,
            domainLogger: MockDomainLogger(),
            // A category that would route elsewhere is never consulted.
            categoryProfileLookup: (_) async =>
                throw StateError('the category must not decide'),
          );

          expect(resolved?.modelId, 'claude-x');
          expect(resolved?.profileId, isNull);
        },
      );

      test(
        'a profile the user chose in setup still outranks the category',
        () async {
          stubCategoryProfileOnClaude();
          when(() => aiConfigRepository.getConfigById('profile-1')).thenAnswer(
            (_) async => AiConfig.inferenceProfile(
              id: 'profile-1',
              name: 'Mine',
              createdAt: DateTime(2026),
              thinkingModelId: 'model-glm',
            ),
          );
          when(
            () => aiConfigRepository.getConfigsByType(AiConfigType.model),
          ).thenAnswer((_) async => [claudeModel, glmModel]);
          when(
            () => aiConfigRepository.getConfigById('melious-provider'),
          ).thenAnswer((_) async => meliousProvider);

          final resolved = await resolveRelationshipAgentModel(
            relationship: personInCategory(),
            agentIdentity: identity().copyWith(
              config: const AgentConfig(
                inferenceSetup: AgentInferenceSetup(
                  mode: AgentInferenceSetupMode.configured,
                  origin: AgentInferenceSetupOrigin.user,
                  baseProfileId: 'profile-1',
                ),
              ),
            ),
            aiConfigRepository: aiConfigRepository,
            domainLogger: MockDomainLogger(),
            categoryProfileLookup: categoryLookup,
          );

          expect(resolved?.profileId, 'profile-1');
          expect(resolved?.provider.id, 'melious-provider');
        },
      );
    });

    test('a person without a category never consults the lookup', () async {
      stubGlmResolution();

      final resolved = await resolveRelationshipAgentModel(
        relationship: relationship(),
        agentIdentity: identity(),
        aiConfigRepository: aiConfigRepository,
        domainLogger: MockDomainLogger(),
        categoryProfileLookup: (_) async =>
            throw StateError('lookup must not run without a category'),
      );

      expect(resolved?.provider.id, 'melious-provider');
    });

    test('the workflow routes a run through its own category lookup — a '
        'briefing lands for a category-routed person where the two-step '
        'chain failed', () async {
      stubCategoryProfileOnClaude();
      when(
        () => relationshipRepository.getRelationshipByIdUnfiltered(
          relationshipId,
        ),
      ).thenAnswer((_) async => personInCategory());
      conversationRepository.sendMessageDelegate =
          ({
            required conversationId,
            required message,
            required model,
            required provider,
            required inferenceRepo,
            tools,
            toolChoice,
            temperature = 0,
            strategy,
          }) async {
            expect(model, 'claude-x');
            expect(provider.name, 'Anthropic');
            await strategy!.processToolCalls(
              toolCalls: [
                toolCall(
                  RelationshipAgentToolNames.updateRelationshipReport,
                  briefingArgs(),
                ),
              ],
              manager: conversationManager,
            );
            return null;
          };
      final tokens = {relationshipEscalationWorkspaceKey('2026-08-08')};

      // The default construction (no lookup) is the regression: no route.
      final unwired = await run(tokens: tokens);
      expect(unwired.success, isFalse);
      expect(unwired.error, contains('no inference provider'));

      workflow = RelationshipAgentWorkflow(
        domainLogger: MockDomainLogger(),
        repository: repository,
        syncService: syncService,
        phaseA: RelationshipAgentPhaseA(
          repository: repository,
          syncService: syncService,
          relationshipRepository: relationshipRepository,
        ),
        relationshipRepository: relationshipRepository,
        conversationRepository: conversationRepository,
        cloudInferenceRepository: MockCloudInferenceRepository(),
        aiConfigRepository: aiConfigRepository,
        categoryProfileLookup: categoryLookup,
      );
      upserts.clear();
      final wired = await run(tokens: tokens);
      expect(wired.success, isTrue);
      expect(upserts.whereType<AgentReportEntity>(), hasLength(1));
    });
  });

  group('with the consumption pair registered', () {
    late MockAiAttributionService attribution;

    AiWorkAttribution envelope(String id, {AiWorkStatus? status}) =>
        AiWorkAttribution(
          id: id,
          workType: AiWorkType.agentReport,
          status: status ?? AiWorkStatus.succeeded,
          initiator: AiActorSnapshot(
            type: AiActorType.agent,
            id: agentId,
            displayName: 'Anna',
          ),
          trigger: const AiTriggerSnapshot(type: AiTriggerType.automatic),
          startedAt: now,
          completedAt: now,
          vectorClock: null,
        );

    setUp(() {
      attribution = MockAiAttributionService();
      getIt
        ..registerSingleton<AiInteractionCapture>(MockAiInteractionCapture())
        ..registerSingleton<AiAttributionService>(attribution);
      addTearDown(getIt.reset);
      when(() => attribution.finalize(any())).thenAnswer((_) async {});
    });

    test('the briefing report carries the envelope and the session is '
        'finalized after the transaction', () async {
      final open = envelope('attr-1');
      when(
        () => attribution.prepareCompletion(
          attributionId: any(named: 'attributionId'),
          outputs: any(named: 'outputs'),
        ),
      ).thenAnswer((_) async => open);
      stubGlmResolution();
      conversationRepository.sendMessageDelegate =
          ({
            required conversationId,
            required message,
            required model,
            required provider,
            required inferenceRepo,
            tools,
            toolChoice,
            temperature = 0,
            strategy,
          }) async {
            await strategy!.processToolCalls(
              toolCalls: [
                toolCall(
                  RelationshipAgentToolNames.updateRelationshipReport,
                  briefingArgs(),
                ),
              ],
              manager: conversationManager,
            );
            return null;
          };

      final result = await run(
        tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
      );
      expect(result.success, isTrue);
      expect(conversationRepository.lastConsumptionAgentId, agentId);
      expect(conversationRepository.lastConsumptionWakeRunKey, 'run-1');
      final report = upserts.whereType<AgentReportEntity>().single;
      expect(report.provenance.keys, contains(aiAttributionProvenanceKey));
      verify(() => attribution.finalize(open)).called(1);
    });

    test('a finalize failure is contained: the persisted briefing still '
        'reports a successful wake', () async {
      final open = envelope('attr-1');
      when(
        () => attribution.prepareCompletion(
          attributionId: any(named: 'attributionId'),
          outputs: any(named: 'outputs'),
        ),
      ).thenAnswer((_) async => open);
      when(
        () => attribution.finalize(open),
      ).thenThrow(StateError('rollup store unavailable'));
      stubGlmResolution();
      conversationRepository.sendMessageDelegate =
          ({
            required conversationId,
            required message,
            required model,
            required provider,
            required inferenceRepo,
            tools,
            toolChoice,
            temperature = 0,
            strategy,
          }) async {
            await strategy!.processToolCalls(
              toolCalls: [
                toolCall(
                  RelationshipAgentToolNames.updateRelationshipReport,
                  briefingArgs(),
                ),
              ],
              manager: conversationManager,
            );
            return null;
          };

      final result = await run(
        tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
      );
      expect(result.success, isTrue);
      expect(upserts.whereType<AgentReportEntity>(), hasLength(1));
    });

    test('a report-less interactive wake is terminalized as carrierless — '
        'no perpetually in-flight sessions', () async {
      final closed = envelope('attr-closed', status: AiWorkStatus.partial);
      when(
        () => attribution.prepareCompletion(
          attributionId: any(named: 'attributionId'),
          outputs: any(named: 'outputs'),
          status: any(named: 'status'),
          errorCode: any(named: 'errorCode'),
          errorSummary: any(named: 'errorSummary'),
        ),
      ).thenAnswer((_) async => closed);
      stubGlmResolution();
      conversationRepository.sendMessageDelegate =
          ({
            required conversationId,
            required message,
            required model,
            required provider,
            required inferenceRepo,
            tools,
            toolChoice,
            temperature = 0,
            strategy,
          }) async {
            await strategy!.processToolCalls(
              toolCalls: [
                toolCall(RelationshipAgentToolNames.replyToUser, {
                  'message': 'All quiet with Anna.',
                }),
              ],
              manager: conversationManager,
            );
            return null;
          };

      final result = await run(pendingUserMessage: 'How is Anna?');
      expect(result.success, isTrue);
      verify(() => attribution.finalize(closed)).called(1);
    });

    test('a failed wake closes its envelope as failed', () async {
      final closed = envelope('attr-failed', status: AiWorkStatus.failed);
      when(
        () => attribution.prepareCompletion(
          attributionId: any(named: 'attributionId'),
          outputs: any(named: 'outputs'),
          status: any(named: 'status'),
          errorCode: any(named: 'errorCode'),
          errorSummary: any(named: 'errorSummary'),
        ),
      ).thenAnswer((_) async => closed);
      stubGlmResolution();
      conversationRepository.sendMessageDelegate = ({
        required conversationId,
        required message,
        required model,
        required provider,
        required inferenceRepo,
        tools,
        toolChoice,
        temperature = 0,
        strategy,
      }) async => throw Exception('provider exploded');

      final result = await run(
        tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
      );
      expect(result.success, isFalse);
      verify(() => attribution.finalize(closed)).called(1);
      // The finally-cleanup holds on the failure path too.
      expect(
        conversationRepository.deletedConversationIds,
        contains('test-conv-id'),
      );
    });
  });
  group('the wake outcome on the state row', () {
    setUp(() => stubUpdateAgentState(syncService, repository));

    AgentStateEntity stateRow({
      int failures = 0,
      DateTime? lastWakeAt,
      DateTime? lastWakeFailedAt,
    }) => AgentDomainEntity.agentState(
      id: '$agentId:state',
      agentId: agentId,
      slots: const AgentSlots(),
      updatedAt: testDate,
      vectorClock: null,
      consecutiveFailureCount: failures,
      lastWakeAt: lastWakeAt,
      lastWakeFailedAt: lastWakeFailedAt,
    ) as AgentStateEntity;

    test(
      'missing configuration backs off exponentially with a one-day cap',
      () async {
        for (final (failures, hours) in [
          (1, 2),
          (3, 8),
          (4, 16),
          (5, 24),
          (100, 24),
        ]) {
          upserts.clear();
          when(
            () => repository.getAgentState(agentId),
          ).thenAnswer((_) async => stateRow(failures: failures));
          final result = await run(
            tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
          );
          expect(result.success, isFalse);
          expect(
            upserts.whereType<ScheduledWakeEntity>().single.scheduledAt,
            now.toUtc().add(Duration(hours: hours)),
          );
          expect(
            upserts
                .whereType<AgentStateEntity>()
                .single
                .consecutiveFailureCount,
            failures + 1,
          );
        }
        expect(conversationRepository.sendMessageDelegateCallCount, 0);
      },
    );

    void succeedingModel() {
      stubGlmResolution();
      conversationRepository.sendMessageDelegate =
          ({
            required conversationId,
            required message,
            required model,
            required provider,
            required inferenceRepo,
            tools,
            toolChoice,
            temperature = 0,
            strategy,
          }) async {
            await strategy!.processToolCalls(
              toolCalls: [
                toolCall(
                  RelationshipAgentToolNames.updateRelationshipReport,
                  briefingArgs(),
                ),
              ],
              manager: conversationManager,
            );
            return const InferenceUsage(inputTokens: 100);
          };
    }

    void explodingModel() {
      stubGlmResolution();
      conversationRepository.sendMessageDelegate = ({
        required conversationId,
        required message,
        required model,
        required provider,
        required inferenceRepo,
        tools,
        toolChoice,
        temperature = 0,
        strategy,
      }) async => throw Exception('provider exploded');
    }

    AgentStateEntity stamped() => upserts.whereType<AgentStateEntity>().single;

    test(
      'a successful wake stamps lastWakeAt, in UTC, leaves the failed '
      'watermark where it was, and clears the failure streak',
      () async {
        final failedBefore = DateTime.utc(2026, 8, 15, 20);
        when(() => repository.getAgentState(agentId)).thenAnswer(
          (_) async => stateRow(failures: 2, lastWakeFailedAt: failedBefore),
        );
        succeedingModel();

        final result = await run(
          tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
        );

        expect(result.success, isTrue);
        expect(stamped().consecutiveFailureCount, 0);
        expect(stamped().lastWakeAt, now.toUtc());
        expect(stamped().lastWakeAt!.isUtc, isTrue);
        expect(stamped().lastWakeFailedAt, failedBefore);
        expect(stamped().lastWakeFailed, isFalse);
      },
    );

    test('a failed wake stamps lastWakeFailedAt, in UTC, leaves lastWakeAt '
        "where it was, and bumps the failure streak — the person page's card "
        'reads the two watermarks to show failed', () async {
      final completedBefore = DateTime.utc(2026, 8, 15, 20);
      when(() => repository.getAgentState(agentId)).thenAnswer(
        (_) async => stateRow(failures: 2, lastWakeAt: completedBefore),
      );
      explodingModel();

      final result = await run(
        tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
      );

      expect(result.success, isFalse);
      expect(stamped().consecutiveFailureCount, 3);
      expect(stamped().lastWakeFailedAt, now.toUtc());
      expect(stamped().lastWakeFailedAt!.isUtc, isTrue);
      expect(stamped().lastWakeAt, completedBefore);
      expect(stamped().lastWakeFailed, isTrue);
    });

    test('the outcome is stamped when the wake ENDS, not when it began — a '
        'short failure elsewhere that began after a long success began must '
        'not outrank it', () async {
      when(
        () => repository.getAgentState(agentId),
      ).thenAnswer((_) async => stateRow());
      stubGlmResolution();
      var current = now;
      conversationRepository
        ..maxDelegateCalls = 1
        ..sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0,
              strategy,
            }) async {
              // The model takes four minutes to answer.
              current = now.add(const Duration(minutes: 4));
              await strategy!.processToolCalls(
                toolCalls: [
                  toolCall(
                    RelationshipAgentToolNames.updateRelationshipReport,
                    briefingArgs(),
                  ),
                ],
                manager: conversationManager,
              );
              return null;
            };

      final result = await withClock(
        Clock(() => current),
        () => workflow.execute(
          agentIdentity: identity(),
          runKey: 'run-1',
          triggerTokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
          threadId: 'thread-1',
        ),
      );

      expect(result.success, isTrue);
      final report = upserts.whereType<AgentReportEntity>().single;
      expect(report.createdAt, now.toUtc());
      expect(stamped().lastWakeAt, now.add(const Duration(minutes: 4)).toUtc());
    });

    test('a stamp written with knowledge of a newer stamp lands a microsecond '
        'past it — a peer whose clock ran ahead cannot outrank an outcome '
        'that supersedes it', () {
      // Half an hour past this wake's end on any host, whatever its zone.
      final ahead = now.toUtc().add(const Duration(minutes: 30));
      final state = stateRow(lastWakeFailedAt: ahead);
      final success = relationshipWakeOutcome(
        state,
        now: now,
        succeeded: true,
      );
      expect(success.lastWakeAt, ahead.add(const Duration(microseconds: 1)));
      expect(success.lastWakeFailed, isFalse);
      // The row's own stamp stays the wall clock: it decides last-writer-wins
      // for every field the join does not cover, and must not jump ahead on
      // a peer's clock.
      expect(success.updatedAt, now.toUtc());
      final failure = relationshipWakeOutcome(
        stateRow(lastWakeAt: ahead),
        now: now,
        succeeded: false,
      );
      expect(
        failure.lastWakeFailedAt,
        ahead.add(const Duration(microseconds: 1)),
      );
      expect(failure.lastWakeFailed, isTrue);
      expect(failure.updatedAt, now.toUtc());
    });

    test('a bump past a peer stamp written as local wall clock (1.1.35) '
        'still lands in UTC — the watermark never inherits the zone it '
        'supersedes', () {
      final aheadLocal = now.add(const Duration(minutes: 30));
      expect(aheadLocal.isUtc, isFalse);
      final success = relationshipWakeOutcome(
        stateRow(lastWakeFailedAt: aheadLocal),
        now: now,
        succeeded: true,
      );
      expect(success.lastWakeAt!.isUtc, isTrue);
      expect(
        success.lastWakeAt,
        aheadLocal.add(const Duration(microseconds: 1)).toUtc(),
      );
      expect(success.updatedAt, now.toUtc());
    });

    test('a wake that finds no model to run on is stamped as failed too — '
        'the card must read Failed · Choose a model, not wait for a briefing '
        'that cannot come', () async {
      when(
        () => repository.getAgentState(agentId),
      ).thenAnswer((_) async => stateRow(failures: 2));
      // No stubGlmResolution(): the default stubs resolve no profile and no
      // model, so execution returns before the try block.

      final result = await run(
        tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
      );

      expect(result.success, isFalse);
      expect(result.error, contains('no inference provider'));
      expect(stamped().consecutiveFailureCount, 3);
      expect(stamped().lastWakeFailedAt, now.toUtc());
      expect(stamped().lastWakeAt, isNull);
    });

    test('no state row means nothing to stamp', () async {
      explodingModel();

      await run(tokens: {relationshipEscalationWorkspaceKey('2026-08-08')});

      expect(upserts.whereType<AgentStateEntity>(), isEmpty);
    });

    test('a stamp that fails to write is contained — the wake keeps its own '
        'verdict', () async {
      when(
        () => repository.getAgentState(agentId),
      ).thenAnswer((_) async => stateRow());
      when(() => syncService.upsertEntity(any())).thenAnswer((
        invocation,
      ) async {
        final entity =
            invocation.positionalArguments.first as AgentDomainEntity;
        if (entity is AgentStateEntity) throw StateError('state locked');
        upserts.add(entity);
      });
      succeedingModel();

      final result = await run(
        tokens: {relationshipEscalationWorkspaceKey('2026-08-08')},
      );

      expect(result.success, isTrue);
      expect(upserts.whereType<AgentReportEntity>(), hasLength(1));
    });
  });
  group("the armed reminder in the agent's words (ADR 0074)", () {
    late MockAgentAlertCopy alertCopy;

    setUp(() {
      alertCopy = MockAgentAlertCopy();
      when(
        () => alertCopy.restate(
          subjectId: any(named: 'subjectId'),
          brief: any(named: 'brief'),
        ),
      ).thenAnswer((_) async {});
      workflow = RelationshipAgentWorkflow(
        domainLogger: MockDomainLogger(),
        repository: repository,
        syncService: syncService,
        phaseA: RelationshipAgentPhaseA(
          repository: repository,
          syncService: syncService,
          relationshipRepository: relationshipRepository,
        ),
        relationshipRepository: relationshipRepository,
        conversationRepository: conversationRepository,
        cloudInferenceRepository: MockCloudInferenceRepository(),
        aiConfigRepository: aiConfigRepository,
        alertCopy: alertCopy,
      );
    });

    /// A due-day escalation wake whose model files a briefing and, when
    /// [withAd], a banner.
    Future<WakeResult> escalationWake({required bool withAd}) {
      stubGlmResolution();
      conversationRepository
        ..maxDelegateCalls = 1
        ..sendMessageDelegate =
            ({
              required conversationId,
              required message,
              required model,
              required provider,
              required inferenceRepo,
              tools,
              toolChoice,
              temperature = 0,
              strategy,
            }) async {
              await strategy!.processToolCalls(
                toolCalls: [
                  toolCall(
                    RelationshipAgentToolNames.updateRelationshipReport,
                    briefingArgs(),
                  ),
                  if (withAd)
                    toolCall(
                      RelationshipAgentToolNames.createRelationshipAd,
                      {...adArgs(), 'headline': '  Check in with Anna  '},
                      id: 'call-2',
                    ),
                ],
                manager: conversationManager,
              );
              return null;
            };
      return run(tokens: {relationshipEscalationWorkspaceKey('2026-08-08')});
    }

    void verifyNothingRestated() => verifyNever(
      () => alertCopy.restate(
        subjectId: any(named: 'subjectId'),
        brief: any(named: 'brief'),
      ),
    );

    test(
      'the banner this wake created re-words the reminder with the brief '
      'the banner shows',
      () async {
        final result = await escalationWake(withAd: true);

        expect(result.success, isTrue, reason: result.error);
        final banner = upserts.whereType<RelationshipNudgeEntity>().single;
        // The persisted brief, sanitised — what the dock renders — keyed by
        // the person, which is what the reminder rows are linked to.
        verify(
          () => alertCopy.restate(
            subjectId: relationshipId,
            brief: banner.brief,
          ),
        ).called(1);
      },
    );

    test('a wake without a banner re-words nothing', () async {
      final result = await escalationWake(withAd: false);

      expect(result.success, isTrue, reason: result.error);
      expect(upserts.whereType<RelationshipNudgeEntity>(), isEmpty);
      verifyNothingRestated();
    });

    test(
      'a banner the consent fence discarded re-words nothing either',
      () async {
        // Un-marked while the model was thinking: the transaction writes no
        // banner, so there are no words to lend the reminder — which Phase
        // A's clearFor is retracting anyway.
        var reads = 0;
        when(
          () => relationshipRepository.getRelationshipByIdUnfiltered(
            relationshipId,
          ),
        ).thenAnswer((_) async {
          reads++;
          return reads <= 1 ? relationship() : relationship(important: false);
        });

        final result = await escalationWake(withAd: true);

        expect(result.success, isTrue, reason: result.error);
        expect(upserts.whereType<RelationshipNudgeEntity>(), isEmpty);
        verifyNothingRestated();
      },
    );
  });
}

/// The agent→relationship link used across the tests.
AgentLink _relationshipLink(
  String agentId,
  String relationshipId,
  DateTime at,
) => AgentLink.agentRelationship(
  id: relationshipAgentLinkId(agentId),
  fromId: agentId,
  toId: relationshipId,
  createdAt: at,
  updatedAt: at,
  vectorClock: null,
);
