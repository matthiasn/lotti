import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/proposal_ledger.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_health_data_types.dart';
import 'package:lotti/classes/goal_trigger_tokens.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/agents/memory/observation_digest_service.dart';
import 'package:lotti/features/agents/model/agent_reply_surface.dart';
import 'package:lotti/features/agents/sync/agent_concurrent_resolver.dart';
import 'package:lotti/features/agents/util/text_utils.dart';
import 'package:lotti/features/agents/workflow/wake_result.dart';
import 'package:lotti/features/ai/model/inference_usage.dart';
import 'package:lotti/features/ai/repository/cloud_inference_wrapper.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/features/ai_consumption/service/ai_attribution_service.dart';
import 'package:lotti/features/ai_consumption/service/ai_interaction_capture.dart';
import 'package:lotti/features/goals/evaluation/goal_signal_reader.dart';
import 'package:lotti/features/goals/evaluation/goal_signal_window.dart';
import 'package:lotti/features/goals/evaluation/goal_today_portion.dart';
import 'package:lotti/features/goals/logic/goal_briefing_language.dart';
import 'package:lotti/features/goals/logic/goal_charter.dart';
import 'package:lotti/features/goals/logic/goal_checkin_compaction_strategy.dart';
import 'package:lotti/features/goals/logic/goal_user_voice.dart';
import 'package:lotti/features/goals/model/goal_checkin_source.dart';
import 'package:lotti/features/goals/model/goal_checkin_summary.dart';
import 'package:lotti/features/goals/model/goal_checkin_weight.dart';
import 'package:lotti/features/goals/model/goal_surface.dart';
import 'package:lotti/features/goals/runtime/goal_agent_phase_a.dart';
import 'package:lotti/features/goals/runtime/goal_wake_facts.dart';
import 'package:lotti/features/goals/service/goal_checkin_compactor.dart';
import 'package:lotti/features/goals/service/goal_observation_digest.dart';
import 'package:lotti/features/goals/workflow/goal_agent_contract.dart';
import 'package:lotti/features/goals/workflow/goal_agent_strategy.dart';
import 'package:lotti/features/goals/workflow/goal_agent_workflow.dart';
import 'package:lotti/features/goals/workflow/goal_criterion_names.dart';
import 'package:lotti/features/goals/workflow/goal_daily_briefing.dart';
import 'package:lotti/features/goals/workflow/goal_habit_done_proposal.dart';
import 'package:lotti/features/goals/workflow/goal_knowledge.dart';
import 'package:lotti/features/goals/workflow/goal_memory_search.dart';
import 'package:lotti/features/goals/workflow/goal_question.dart';
import 'package:lotti/features/goals/workflow/goal_report_instructions.dart';
import 'package:lotti/features/notifications/producer/agent_alert_copy.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../agents/test_data/entity_factories.dart';
import '../../agents/workflow/task_agent_workflow_test_helpers.dart';

class _FakeReader extends GoalSignalReader {
  new([this.window = const GoalSignalWindow()])
    : super(journalDb: MockJournalDb());

  final GoalSignalWindow window;

  @override
  Future<GoalSignalWindow> read({
    required GoalCriterion criteria,
    required DateTime reference,
    int shortTermDays = 3,
    bool includeTimeEntryEvidence = true,
    DateTime? timeEntryEvidenceStart,
    DateTime? timeEntryEndExclusive,
    String? goalEntryId,
  }) async => window;
}

GoalAgentWorkflow _offTrackWorkflow(
  MockAgentRepository repository,
  MockAgentSyncService syncService,
  MockConversationRepository conversationRepository,
  MockCloudInferenceRepository cloudInferenceRepository,
  MockAiConfigRepository aiConfigRepository, {
  AgentAlertCopy? alertCopy,
}) => GoalAgentWorkflow(
  domainLogger: MockDomainLogger(),
  repository: repository,
  syncService: syncService,
  alertCopy: alertCopy,
  phaseA: GoalAgentPhaseA(
    repository: repository,
    syncService: syncService,
    signalReader: _FakeReader(
      GoalSignalWindow(
        quantitativeDailySums: {
          'cumulative_step_count': {
            for (var day = 3; day <= 9; day++) DateTime.utc(2026, 8, day): 6000,
          },
        },
      ),
    ),
  ),
  conversationRepository: conversationRepository,
  cloudInferenceRepository: cloudInferenceRepository,
  aiConfigRepository: aiConfigRepository,
);

Future<GoalWakeDerivation> _offTrackDerivation(
  MockAgentRepository repository,
  GoalSpecVersionEntity version,
  DateTime now,
) => GoalAgentPhaseA(
  repository: repository,
  syncService: MockAgentSyncService(),
  signalReader: _FakeReader(
    GoalSignalWindow(
      quantitativeDailySums: {
        'cumulative_step_count': {
          for (var day = 3; day <= 9; day++) DateTime.utc(2026, 8, day): 6000,
        },
      },
    ),
  ),
).deriveWakeFacts(agentId: version.agentId, version: version, now: now);

Future<GoalWakeDerivation> _onTrackDerivation(
  MockAgentRepository repository,
  GoalSpecVersionEntity version,
  DateTime now,
) => GoalAgentPhaseA(
  repository: repository,
  syncService: MockAgentSyncService(),
  signalReader: _FakeReader(
    GoalSignalWindow(
      quantitativeDailySums: {
        'cumulative_step_count': {
          for (var day = 3; day <= 9; day++) DateTime.utc(2026, 8, day): 11000,
        },
      },
    ),
  ),
).deriveWakeFacts(agentId: version.agentId, version: version, now: now);

void _stubBadPrior(
  MockAgentRepository repository,
  String agentId,
  DateTime now,
) {
  when(
    () => repository.getEntity(goalProgressId(agentId, '2026-08-08')),
  ).thenAnswer(
    (_) async => AgentDomainEntity.goalProgress(
      id: goalProgressId(agentId, '2026-08-08'),
      agentId: agentId,
      periodKey: '2026-08-08',
      trackStatus: GoalTrackStatus.atRisk,
      attainment: 0.6,
      dataCoverage: 1,
      satisfied: false,
      specVersionId: '$agentId:spec-v1',
      createdAt: now,
      updatedAt: now,
      vectorClock: null,
    ),
  );
}

void main() {
  const agentId = 'goal-1';
  final now = DateTime(2026, 8, 9, 12);
  final fixedClock = Clock.fixed(now);

  late MockAgentRepository repository;
  late MockAgentSyncService syncService;
  late MockConversationRepository conversationRepository;
  late MockAiConfigRepository aiConfigRepository;
  late MockCloudInferenceRepository cloudInferenceRepository;
  late MockConversationManager conversationManager;
  late List<AgentDomainEntity> upserts;
  late GoalAgentWorkflow workflow;

  final identity = makeTestIdentity(
    id: agentId,
    agentId: agentId,
    kind: AgentKinds.goalAgent,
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

  void stubSpec({
    DateTime? startDate,
    GoalCriterion? criteria,
    bool? checkInsAreSubstance,
  }) {
    when(() => repository.getEntity(goalSpecHeadId(agentId))).thenAnswer(
      (_) async => AgentDomainEntity.goalSpecHead(
        id: goalSpecHeadId(agentId),
        agentId: agentId,
        versionId: '$agentId:spec-v1',
        updatedAt: DateTime(2026),
        vectorClock: null,
      ),
    );
    when(() => repository.getEntity('$agentId:spec-v1')).thenAnswer(
      (_) async => AgentDomainEntity.goalSpecVersion(
        id: '$agentId:spec-v1',
        agentId: agentId,
        version: 1,
        status: GoalSpecVersionStatus.active,
        authoredBy: 'user',
        title: 'Steps',
        statement: 'Average 10,000 steps per day.',
        criteria:
            criteria ??
            const GoalCriterion.metric(
              criterionId: 'steps',
              dataType: 'cumulative_step_count',
              window: GoalWindow.rollingDays(count: 7),
              aggregation: GoalAggregation.dailySumThenAverage,
              target: 10000,
            ),
        createdAt: DateTime(2026),
        vectorClock: null,
        startDate: startDate,
        checkInsAreSubstance: checkInsAreSubstance,
      ),
    );
  }

  final deepseekModel = AiConfig.model(
    id: 'model-deepseek',
    name: 'DeepSeek V4.1 Flash',
    providerModelId: meliousDeepseekV41FlashModelId,
    inferenceProviderId: 'melious-provider',
    createdAt: DateTime(2026),
    inputModalities: const [Modality.text],
    outputModalities: const [Modality.text],
    isReasoningModel: true,
    supportsFunctionCalling: true,
    description: 'deepseek',
  ) as AiConfigModel;

  void stubDeepseekResolution() {
    when(
      () => aiConfigRepository.getConfigsByType(AiConfigType.model),
    ).thenAnswer((_) async => [deepseekModel]);
    when(
      () => aiConfigRepository.getConfigById('melious-provider'),
    ).thenAnswer((_) async => meliousProvider);
  }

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

  setUpAll(registerAllFallbackValues);

  test(
    'banner replacement intent excludes courtesy and explanation prompts',
    () {
      expect(
        isExplicitGoalAdReplacementRequest('Please explain this banner.'),
        isFalse,
      );
      expect(
        isExplicitGoalAdReplacementRequest('Please show me another banner ad.'),
        isTrue,
      );
      expect(
        isExplicitGoalAdReplacementRequest('I want to snooze this banner.'),
        isFalse,
      );
      expect(
        isExplicitGoalAdReplacementRequest("Please don't replace the banner."),
        isFalse,
      );
      expect(
        isExplicitGoalAdReplacementRequest(
          "I don't want another banner ad.",
        ),
        isFalse,
      );
      expect(
        isExplicitGoalAdReplacementRequest("I don't want a banner."),
        isFalse,
      );
      expect(
        isExplicitGoalAdReplacementRequest('I see no banner.'),
        isTrue,
      );
      expect(
        isExplicitGoalAdReplacementRequest(
          'Yes and I want a reminder banner ad of this.',
        ),
        isTrue,
      );
      expect(
        isExplicitGoalAdReplacementRequest(
          'yes now',
          previousAssistantMessage:
              "If you'd like a fresh banner right now, just say the word.",
        ),
        isTrue,
      );
      expect(
        isExplicitGoalAdReplacementRequest(
          'yes now',
          previousAssistantMessage: 'Want to squeeze in a walk today?',
        ),
        isFalse,
      );
    },
  );

  test('a short affirmation counts only after an offer to rewrite the '
      'report', () {
    const offer = 'I can rewrite the report into sections if you like.';
    const question = 'Want me to shorten the report?';
    for (final affirmation in ['yes please', 'do it', 'go ahead', 'sure']) {
      expect(
        isExplicitGoalReportUpdateRequest(
          affirmation,
          previousAssistantMessage: offer,
        ),
        isTrue,
        reason: '"$affirmation" after an offer is the same request',
      );
      expect(
        isExplicitGoalReportUpdateRequest(
          affirmation,
          previousAssistantMessage: question,
        ),
        isTrue,
      );
      // With no prior turn the subject is simply unknown.
      expect(isExplicitGoalReportUpdateRequest(affirmation), isFalse);
    }

    // An offer about the BANNER must not turn "yes" into a report rewrite.
    expect(
      isExplicitGoalReportUpdateRequest(
        'yes please',
        previousAssistantMessage:
            "If you'd like a fresh banner right now, just say the word.",
      ),
      isFalse,
    );
    // Merely mentioning the report is not offering to change it.
    expect(
      isExplicitGoalReportUpdateRequest(
        'yes',
        previousAssistantMessage:
            'Your report shows two walks logged this week.',
      ),
      isFalse,
    );
    // A non-affirmation with an offer standing still needs its own intent.
    expect(
      isExplicitGoalReportUpdateRequest(
        'how did I do yesterday?',
        previousAssistantMessage: offer,
      ),
      isFalse,
    );
  });

  test('questions about the report are not requests to rewrite it', () {
    for (final question in [
      'how do I update the report?',
      'what does the report say about steps?',
      'why is the report so long?',
      'when was the summary last updated?',
      'which sections does the report have?',
    ]) {
      expect(
        isExplicitGoalReportUpdateRequest(question),
        isFalse,
        reason: '"$question" asks about the report, it does not change it',
      );
    }

    // Modal requests only LOOK like questions — they are instructions.
    for (final request in [
      'can you shorten the report?',
      'could you restructure the summary?',
      'would you split the report into sections?',
    ]) {
      expect(
        isExplicitGoalReportUpdateRequest(request),
        isTrue,
        reason: '"$request" is a request, not a question',
      );
    }
  });

  test('an explicit refusal never forces a rewrite', () {
    // The asymmetry that matters: forcing a rewrite over a refusal destroys
    // the report the user asked to keep, while missing an implicit request
    // only leaves them to ask again.
    for (final decline in [
      "I don't want you to change the report",
      "please don't make the report shorter",
      'leave the report as is',
      'no need to rewrite the summary',
      'do not touch the report',
      "I'd rather not change the write-up",
      'keep the report as is',
    ]) {
      expect(
        isExplicitGoalReportUpdateRequest(decline),
        isFalse,
        reason: '"$decline" declines the rewrite',
      );
    }
  });

  test('report update intent needs a report noun AND a change intent', () {
    // Positives: the wording the user actually reports with.
    expect(
      isExplicitGoalReportUpdateRequest(
        'make the report less of a wall of text',
      ),
      isTrue,
    );
    expect(
      isExplicitGoalReportUpdateRequest('can you shorten the summary'),
      isTrue,
    );
    expect(
      isExplicitGoalReportUpdateRequest(
        'restructure the report into sections',
      ),
      isTrue,
    );
    expect(
      isExplicitGoalReportUpdateRequest('please break the report up a bit'),
      isTrue,
    );
    expect(
      isExplicitGoalReportUpdateRequest('rewrite the write-up more concise'),
      isTrue,
    );

    // A question about the report is not a request to change it.
    expect(
      isExplicitGoalReportUpdateRequest('how is the report looking?'),
      isFalse,
    );
    // An explicit decline must never force a rewrite.
    expect(
      isExplicitGoalReportUpdateRequest("don't change the report"),
      isFalse,
    );
    expect(
      isExplicitGoalReportUpdateRequest('do not rewrite the summary'),
      isFalse,
    );
    // Change intent aimed at something that is not the report.
    expect(
      isExplicitGoalReportUpdateRequest('shorten the banner'),
      isFalse,
    );
    expect(isExplicitGoalReportUpdateRequest(null), isFalse);
    expect(isExplicitGoalReportUpdateRequest('   '), isFalse);
  });

  setUp(() {
    repository = MockAgentRepository();
    syncService = MockAgentSyncService();
    conversationManager = MockConversationManager();
    conversationRepository = MockConversationRepository(conversationManager);
    aiConfigRepository = MockAiConfigRepository();
    cloudInferenceRepository = MockCloudInferenceRepository();
    upserts = [];
    when(() => repository.getEntity(any())).thenAnswer((_) async => null);
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer((_) async => []);
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.plannerKnowledge,
      ),
    ).thenAnswer((_) async => []);
    when(
      () => repository.getMessagesByKind(
        agentId,
        AgentMessageKind.observation,
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => []);
    for (final kind in [AgentMessageKind.user, AgentMessageKind.action]) {
      when(
        () => repository.getMessagesByKind(agentId, kind, limit: 50),
      ).thenAnswer((_) async => []);
    }
    when(
      () => repository.getMessagesByKindAndToolName(
        agentId,
        AgentMessageKind.action,
        AgentConversationToolNames.replyToUser,
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => []);
    // Compacted check-ins: no user voice unless a test supplies some.
    when(
      () => repository.getEntitiesByAgentIdAndSubtype(
        agentId,
        type: any(named: 'type'),
        subtype: any(named: 'subtype'),
      ),
    ).thenAnswer((_) async => []);
    when(
      () => repository.getReportHead(agentId, AgentReportScopes.current),
    ).thenAnswer((_) async => null);
    when(
      () => repository.getLatestReport(agentId, AgentReportScopes.current),
    ).thenAnswer((_) async => null);
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      upserts.add(invocation.positionalArguments.first as AgentDomainEntity);
    });
    when(() => conversationManager.messages).thenReturn(const []);
    workflow = GoalAgentWorkflow(
      domainLogger: MockDomainLogger(),
      repository: repository,
      syncService: syncService,
      phaseA: GoalAgentPhaseA(
        repository: repository,
        syncService: syncService,
        signalReader: _FakeReader(),
      ),
      conversationRepository: conversationRepository,
      cloudInferenceRepository: cloudInferenceRepository,
      aiConfigRepository: aiConfigRepository,
    );
  });

  Future<WakeResult> run({
    AgentIdentityEntity? identityOverride,
    Set<String> triggerTokens = const {'goal-escalation:2026-08-09'},
  }) => withClock(
    fixedClock,
    () => workflow.execute(
      agentIdentity: identityOverride ?? identity,
      runKey: 'run-1',
      triggerTokens: triggerTokens,
      threadId: 'thread-1',
    ),
  );

  test(
    'routes goal inference through a stable opaque Mistral cache key',
    () async {
      stubSpec();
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

  test('a goal without a spec head is a clean no-op — no inference', () async {
    final result = await run();
    expect(result.success, isTrue, reason: result.error);
    expect(conversationRepository.sendMessageDelegateCallCount, 0);
    expect(upserts, isEmpty);
  });

  test('a FACTS outbox failure re-arms the consumed escalation before '
      'inference', () async {
    stubSpec();
    stubGlmResolution();
    syncService.transactionDelegate = commitThenThrowTransaction;

    final result = await run();

    expect(result.success, isFalse);
    expect(upserts.whereType<AgentMessagePayloadEntity>(), hasLength(1));
    expect(upserts.whereType<AgentMessageEntity>(), hasLength(1));
    expect(conversationRepository.sendMessageDelegateCallCount, 0);
    final retry = upserts.whereType<ScheduledWakeEntity>().singleWhere(
      (wake) => isGoalEscalationWorkspace(wake.workspaceKey),
    );
    expect(retry.status, ScheduledWakeStatus.pending);
    expect(retry.triggerTokens, contains('goal-escalation:2026-08-09'));
  });

  for (final deleted in [true, false]) {
    test('a goal ${deleted ? 'deleted' : 'revised'} just as FACTS are saved '
        'leaves no message or payload and skips inference', () async {
      stubSpec();
      stubGlmResolution();
      var entered = false;
      // The wake has already derived its facts. Race a peer's change
      // immediately before the transaction that will write the prompt.
      when(
        () => aiConfigRepository.getConfigById('melious-provider'),
      ).thenAnswer((_) async {
        syncService.transactionDelegate = <T>(action) async {
          entered = true;
          when(() => repository.getEntity(goalSpecHeadId(agentId))).thenAnswer(
            (_) async => deleted
                ? null
                : AgentDomainEntity.goalSpecHead(
                    id: goalSpecHeadId(agentId),
                    agentId: agentId,
                    versionId: '$agentId:spec-v2',
                    updatedAt: now,
                    vectorClock: null,
                  ),
          );
          return action();
        };
        return meliousProvider;
      });

      final result = await run();
      expect(upserts.whereType<AgentMessagePayloadEntity>(), isEmpty);
      expect(upserts.whereType<AgentMessageEntity>(), isEmpty);
      expect(upserts.whereType<ScheduledWakeEntity>(), isEmpty);
      expect(conversationRepository.sendMessageDelegateCallCount, 0);
      expect(entered, isTrue);
      expect(result.success, isTrue, reason: result.error);
    });
  }

  test('an interactive turn without a spec head fails for retry', () async {
    final result = await withClock(
      fixedClock,
      () => workflow.execute(
        agentIdentity: identity,
        runKey: 'run-1',
        triggerTokens: const {},
        threadId: 'thread-1',
        pendingUserMessage: 'How am I doing?',
      ),
    );

    expect(result.success, isFalse);
    expect(result.error, contains('spec head'));
    expect(conversationRepository.sendMessageDelegateCallCount, 0);
  });

  test('a dangling spec head fails the wake', () async {
    when(() => repository.getEntity(goalSpecHeadId(agentId))).thenAnswer(
      (_) async => AgentDomainEntity.goalSpecHead(
        id: goalSpecHeadId(agentId),
        agentId: agentId,
        versionId: 'missing',
        updatedAt: DateTime(2026),
        vectorClock: null,
      ),
    );
    final result = await run();
    expect(result.success, isFalse);
    expect(result.error, contains('points at nothing'));
  });

  test('no resolvable provider aborts BEFORE any conversation', () async {
    stubSpec();
    when(
      () => aiConfigRepository.getConfigsByType(AiConfigType.model),
    ).thenAnswer((_) async => []);
    final result = await run();
    expect(result.success, isFalse);
    expect(result.error, contains('no inference provider'));
    expect(conversationRepository.sendMessageDelegateCallCount, 0);
  });

  test('a foreign-agent chat payload is rejected before inference', () async {
    when(() => repository.getEntity('message-foreign')).thenAnswer(
      (_) async => AgentDomainEntity.agentMessage(
        id: 'message-foreign',
        agentId: agentId,
        threadId: 'chat',
        kind: AgentMessageKind.user,
        createdAt: now,
        vectorClock: null,
        contentEntryId: 'payload-foreign',
        metadata: const AgentMessageMetadata(),
      ),
    );
    when(() => repository.getEntity('payload-foreign')).thenAnswer(
      (_) async => AgentDomainEntity.agentMessagePayload(
        id: 'payload-foreign',
        agentId: 'other-agent',
        createdAt: now,
        vectorClock: null,
        content: const {'text': 'private text'},
      ),
    );

    final result = await workflow.executeUserMessage(
      agentIdentity: identity,
      runKey: 'chat-run',
      triggerTokens: const {'goal-chat-message:message-foreign'},
      threadId: 'chat',
      messageId: 'message-foreign',
    );

    expect(result.success, isFalse);
    expect(result.error, contains('payload is unavailable'));
    expect(conversationRepository.sendMessageDelegateCallCount, 0);
  });

  test('a failed chat turn never re-arms the scheduled escalation', () async {
    stubSpec();
    when(
      () => aiConfigRepository.getConfigsByType(AiConfigType.model),
    ).thenAnswer((_) async => []);
    when(() => repository.getEntity('message-chat')).thenAnswer(
      (_) async => AgentDomainEntity.agentMessage(
        id: 'message-chat',
        agentId: agentId,
        threadId: 'chat',
        kind: AgentMessageKind.user,
        createdAt: now,
        vectorClock: null,
        contentEntryId: 'payload-chat',
        metadata: const AgentMessageMetadata(),
      ),
    );
    when(() => repository.getEntity('payload-chat')).thenAnswer(
      (_) async => AgentDomainEntity.agentMessagePayload(
        id: 'payload-chat',
        agentId: agentId,
        createdAt: now,
        vectorClock: null,
        content: const {'text': 'How am I doing?'},
      ),
    );

    final result = await workflow.executeUserMessage(
      agentIdentity: identity,
      runKey: 'chat-run',
      triggerTokens: const {'goal-chat-message:message-chat'},
      threadId: 'chat',
      messageId: 'message-chat',
    );

    expect(result.success, isFalse);
    expect(upserts.whereType<ScheduledWakeEntity>(), isEmpty);
  });

  test(
    'a failed recent-dialogue read does not lose the interactive turn',
    () async {
      stubSpec();
      stubGlmResolution();
      when(() => repository.getEntity('message-chat')).thenAnswer(
        (_) async => AgentDomainEntity.agentMessage(
          id: 'message-chat',
          agentId: agentId,
          threadId: 'chat',
          kind: AgentMessageKind.user,
          createdAt: now,
          vectorClock: null,
          contentEntryId: 'payload-chat',
          metadata: const AgentMessageMetadata(),
        ),
      );
      when(() => repository.getEntity('payload-chat')).thenAnswer(
        (_) async => AgentDomainEntity.agentMessagePayload(
          id: 'payload-chat',
          agentId: agentId,
          createdAt: now,
          vectorClock: null,
          content: const {'text': 'How am I doing?'},
        ),
      );
      when(
        () => repository.getMessagesByKind(
          agentId,
          AgentMessageKind.user,
          limit: 50,
        ),
      ).thenThrow(StateError('history unavailable'));
      conversationRepository.sendMessageDelegate =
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
            expect(message, isNot(contains('recentDialogue')));
            await (strategy! as GoalAgentStrategy).processToolCalls(
              toolCalls: [
                toolCall(GoalAgentToolNames.replyToUser, {
                  'message': 'Your current numbers are ready.',
                }),
              ],
              manager: conversationManager,
            );
            return null;
          };

      final result = await workflow.executeUserMessage(
        agentIdentity: identity,
        runKey: 'chat-run',
        triggerTokens: const {'goal-chat-message:message-chat'},
        threadId: 'chat',
        messageId: 'message-chat',
      );

      expect(result.success, isTrue, reason: result.error);
      final replies = upserts.whereType<AgentMessageEntity>().where(
        (message) =>
            message.metadata.toolName == AgentConversationToolNames.replyToUser,
      );
      expect(
        replies,
        isNotEmpty,
        reason: 'the source turn must still receive a visible reply',
      );
      expect(
        replies.map((message) => message.metadata.operationId),
        contains('message-chat'),
      );
    },
  );

  test('an interactive wake without a visible reply fails instead of silently '
      'acknowledging the source turn', () async {
    stubSpec();
    stubGlmResolution();
    when(() => repository.getEntity('message-silent')).thenAnswer(
      (_) async => AgentDomainEntity.agentMessage(
        id: 'message-silent',
        agentId: agentId,
        threadId: 'chat',
        kind: AgentMessageKind.user,
        createdAt: now,
        vectorClock: null,
        contentEntryId: 'payload-silent',
        metadata: const AgentMessageMetadata(),
      ),
    );
    when(() => repository.getEntity('payload-silent')).thenAnswer(
      (_) async => AgentDomainEntity.agentMessagePayload(
        id: 'payload-silent',
        agentId: agentId,
        createdAt: now,
        vectorClock: null,
        content: const {'text': 'How am I doing?'},
      ),
    );
    conversationRepository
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

    final result = await workflow.executeUserMessage(
      agentIdentity: identity,
      runKey: 'chat-run',
      triggerTokens: const {'goal-chat-message:message-silent'},
      threadId: 'chat',
      messageId: 'message-silent',
    );

    expect(result.success, isFalse);
    expect(result.error, 'Goal Phase B workflow failed (StateError)');
    expect(conversationRepository.sendMessageDelegateCallCount, 2);
    expect(
      conversationRepository.deletedConversationIds,
      ['test-conv-id'],
      reason: 'a failed wake cleans up its conversation too',
    );
  });

  test('a rerun answered with a stale cooldown refusal is replaced by a '
      'forced banner confirmation, and both inferences are billed', () async {
    stubSpec();
    stubGlmResolution();
    _stubBadPrior(repository, agentId, now);
    workflow = _offTrackWorkflow(
      repository,
      syncService,
      conversationRepository,
      cloudInferenceRepository,
      aiConfigRepository,
    );
    final library = AgentDomainEntity.goalNudge(
      id: 'ad-sardines',
      agentId: agentId,
      status: NudgeStatus.retired,
      brief: const NudgeBrief(
        headline: 'Sardine run at dawn.',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'd-sardines',
      createdAt: DateTime(2026, 8),
      updatedAt: DateTime(2026, 8),
      vectorClock: null,
      // A top rating is what puts a retired ad in the reusable
      // library, so its id is a legal rerun target.
      ratings: [
        NudgeRating(
          activation: 1,
          ratedAt: DateTime(2026, 8, 2),
          rating: 5,
        ),
      ],
    ) as GoalNudgeEntity;
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer((_) async => [library]);
    when(
      () => repository.getEntity('ad-sardines'),
    ).thenAnswer((_) async => library);

    conversationRepository.maxDelegateCalls = 2;
    final prompts = <String>[];
    final offeredTools = <List<String>>[];
    String? forcedReplyContinuation;
    conversationRepository.sendMessageDelegate =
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
          prompts.add(message);
          offeredTools.add([for (final tool in tools!) tool.function.name]);
          final goalStrategy = strategy! as GoalAgentStrategy;
          if (prompts.length == 1) {
            // The model reruns the banner (no create) but still answers with
            // the automatic-cooldown refusal it was primed for.
            await goalStrategy.processToolCalls(
              toolCalls: [
                toolCall(GoalAgentToolNames.rerunGoalAd, {
                  'adId': 'ad-sardines',
                  'reason': 'the colony asked for it back',
                }, id: 'call-rerun'),
                toolCall(GoalAgentToolNames.updateGoalReport, {
                  'status': 'offTrack',
                  'oneLiner': 'The krill tally is behind.',
                  'tldr': 'Two more fishing trips would close the gap.',
                }, id: 'call-report'),
                toolCall(GoalAgentToolNames.replyToUser, {
                  'message':
                      "The cooldown is active, so I can't show a banner.",
                }, id: 'call-refusal'),
              ],
              manager: conversationManager,
            );
            return const InferenceUsage(inputTokens: 700, outputTokens: 80);
          }
          await goalStrategy.processToolCalls(
            toolCalls: [
              toolCall(GoalAgentToolNames.replyToUser, {
                'message': 'The sardine banner is back up for the colony.',
                // A write the forced turn does not offer.
                'announcedActions': [GoalAgentToolNames.rememberGoalFact],
              }, id: 'call-forced-reply'),
            ],
            manager: conversationManager,
          );
          forcedReplyContinuation = goalStrategy.getContinuationPrompt(
            conversationManager,
          );
          return const InferenceUsage(inputTokens: 150, outputTokens: 25);
        };

    final result = await withClock(
      fixedClock,
      () => workflow.execute(
        agentIdentity: identity,
        runKey: 'chat-run',
        triggerTokens: const {},
        threadId: 'chat-run',
        pendingUserMessage: 'Bring the old sardine banner back, please.',
        chatMessageId: 'source-message',
      ),
    );

    expect(result.success, isTrue, reason: result.error);
    expect(prompts, hasLength(2));
    expect(
      prompts.last,
      contains('A banner was created earlier in this wake'),
      reason: 'a rerun counts as a banner for the forced confirmation',
    );
    expect(offeredTools.last, [GoalAgentToolNames.replyToUser]);
    expect(
      forcedReplyContinuation,
      isNull,
      reason:
          'a forced reply-only turn must not ask for a write it cannot call '
          '(ADR 0199)',
    );

    final payloadTexts = [
      for (final payload in upserts.whereType<AgentMessagePayloadEntity>())
        ...payload.content.values.whereType<String>(),
    ];
    expect(
      payloadTexts,
      contains('The sardine banner is back up for the colony.'),
    );
    expect(
      payloadTexts.where((text) => text.contains('cooldown')),
      isEmpty,
      reason: 'the stale refusal must never become a visible chat bubble',
    );

    final rerun = upserts.whereType<GoalNudgeEntity>().single;
    expect(rerun.id, 'ad-sardines');
    expect(rerun.status, NudgeStatus.active);
    expect(rerun.activationCount, 2);

    final usage = upserts.whereType<WakeTokenUsageEntity>().single;
    expect(usage.inputTokens, 850, reason: 'primary + forced reply merged');
    expect(usage.outputTokens, 105);
  });

  test('a forced reply whose inference throws is logged and the interactive '
      'wake fails without a visible reply', () async {
    stubSpec();
    stubGlmResolution();
    final logger = MockDomainLogger();
    when(
      () => logger.error(
        any(),
        any<Object>(),
        stackTrace: any(named: 'stackTrace'),
        subDomain: any(named: 'subDomain'),
        message: any(named: 'message'),
      ),
    ).thenReturn(null);
    workflow = GoalAgentWorkflow(
      repository: repository,
      syncService: syncService,
      phaseA: GoalAgentPhaseA(
        repository: repository,
        syncService: syncService,
        signalReader: _FakeReader(),
      ),
      conversationRepository: conversationRepository,
      cloudInferenceRepository: cloudInferenceRepository,
      aiConfigRepository: aiConfigRepository,
      domainLogger: logger,
    );
    final forcedFailure = Exception('the penguin provider is down');
    conversationRepository
      ..maxDelegateCalls = 3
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
            // The primary turn (and the first-evaluation report retry) stay
            // silent; only the forced reply fails.
            if (message.contains('The user is waiting for an answer')) {
              throw forcedFailure;
            }
            return null;
          };

    final result = await withClock(
      fixedClock,
      () => workflow.execute(
        agentIdentity: identity,
        runKey: 'chat-run',
        triggerTokens: const {},
        threadId: 'chat-run',
        pendingUserMessage: 'How is Project Waddle going?',
        chatMessageId: 'source-message',
      ),
    );

    expect(result.success, isFalse);
    expect(result.error, 'Goal Phase B workflow failed (StateError)');
    expect(conversationRepository.sendMessageDelegateCallCount, 3);
    verify(
      () => logger.error(
        LogDomain.agentWorkflow,
        forcedFailure,
        message: 'forced interactive reply failed',
        stackTrace: any(named: 'stackTrace'),
        subDomain: any(named: 'subDomain'),
      ),
    ).called(1);
    expect(
      upserts.whereType<AgentMessageEntity>().where(
        (message) => message.id == goalAgentReplyMessageId(agentId, 'chat-run'),
      ),
      isEmpty,
      reason: 'no reply bubble lands when the forced reply failed',
    );
  });

  test('an accepted reply cannot hide a rejected tool mutation', () async {
    stubSpec();
    stubGlmResolution();
    _stubBadPrior(repository, agentId, now);
    workflow = _offTrackWorkflow(
      repository,
      syncService,
      conversationRepository,
      cloudInferenceRepository,
      aiConfigRepository,
    );
    final active = AgentDomainEntity.goalNudge(
      id: 'ad-active',
      agentId: agentId,
      status: NudgeStatus.active,
      brief: const NudgeBrief(
        headline: 'Walk today.',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'active-digest',
      createdAt: now.subtract(const Duration(hours: 1)),
      updatedAt: now.subtract(const Duration(hours: 1)),
      vectorClock: null,
    ) as GoalNudgeEntity;
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer((_) async => [active]);
    when(
      () => repository.getEntity('ad-active'),
    ).thenAnswer((_) async => active);
    conversationRepository.sendMessageDelegate =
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
          final goalStrategy = strategy! as GoalAgentStrategy;
          await goalStrategy.processToolCalls(
            toolCalls: [
              toolCall(GoalAgentToolNames.replyToUser, {
                'message': 'Done, it is hidden.',
              }),
              toolCall(GoalAgentToolNames.snoozeGoalAd, {
                'adId': 'ad-active',
                'until': '2026-08-08T09:00:00Z',
                'reason': 'user asked',
              }, id: 'invalid-snooze'),
            ],
            manager: conversationManager,
          );
          return null;
        };

    final result = await withClock(
      fixedClock,
      () => workflow.execute(
        agentIdentity: identity,
        runKey: 'repair-run',
        triggerTokens: const {},
        threadId: 'repair-run',
        pendingUserMessage: 'Hide that banner until tomorrow afternoon.',
        chatMessageId: 'source-message',
      ),
    );

    expect(result.success, isFalse);
    expect(
      result.error,
      'Goal Phase B workflow failed (StateError)',
    );
    expect(
      upserts.whereType<AgentMessageEntity>(),
      isNot(
        contains(
          isA<AgentMessageEntity>().having(
            (message) => message.id,
            'id',
            goalAgentReplyMessageId(agentId, 'repair-run'),
          ),
        ),
      ),
    );
    expect(upserts.whereType<GoalNudgeEntity>(), isEmpty);
  });

  test('a scheduled wake whose ads are deterministically blocked is not even '
      'offered the ad tools', () async {
    // Ad over-creation was the largest failure mode of every model evaluated
    // against this contract, and prompt wording could only trade it against
    // skipping ads policy requires. The deterministic tier already knows the
    // answer, so the tools come off the wire: an unofferable tool cannot be
    // called, whatever the model infers from prose.
    stubSpec();
    stubGlmResolution();
    workflow = _offTrackWorkflow(
      repository,
      syncService,
      conversationRepository,
      cloudInferenceRepository,
      aiConfigRepository,
    );
    _stubBadPrior(repository, agentId, now);
    // Same offTrack evidence as the full-wake test — only the dismissal
    // differs, so the assertion isolates the cooldown gate rather than the
    // status.
    const dismissedBrief = NudgeBrief(
      headline: 'Dismissed earlier today.',
      tone: NudgeTone.nudge,
      animation: NudgeBannerAnimation.steady,
    );
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer(
      (_) async => [
        AgentDomainEntity.goalNudge(
          id: 'dismissed-today',
          agentId: agentId,
          status: NudgeStatus.dismissed,
          brief: dismissedBrief,
          briefDigest: goalBriefDigest(dismissedBrief),
          createdAt: now.subtract(const Duration(hours: 2)),
          updatedAt: now.subtract(const Duration(hours: 1)),
          vectorClock: null,
          dismissedAt: now.subtract(const Duration(hours: 1)),
        ) as GoalNudgeEntity,
      ],
    );

    List<String>? handedOver;
    conversationRepository.sendMessageDelegate =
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
          handedOver ??= [
            for (final tool in tools ?? const <Tool>[]) tool.function.name,
          ];
          await (strategy! as GoalAgentStrategy).processToolCalls(
            toolCalls: [
              toolCall(GoalAgentToolNames.updateGoalReport, {
                'status': 'offTrack',
                'oneLiner': 'Averaging 6k of 10k steps.',
                'tldr': 'The rolling week slid well under target.',
              }, id: 'call-a'),
            ],
            manager: conversationManager,
          );
          return const InferenceUsage(inputTokens: 900, outputTokens: 120);
        };

    final result = await run();
    expect(result.success, isTrue);
    expect(
      handedOver,
      isNot(contains(GoalAgentToolNames.createGoalAd)),
      reason: 'a dismissal blocks automatic ads for the calendar day',
    );
    expect(handedOver, isNot(contains(GoalAgentToolNames.rerunGoalAd)));
    // No message is waiting on a scheduled wake, so the reply tool comes off
    // with the ad pair. Nothing else may: withholding must not quietly shrink
    // the surface that makes a wake useful.
    expect(handedOver, isNot(contains(GoalAgentToolNames.replyToUser)));
    expect(handedOver, contains(GoalAgentToolNames.updateGoalReport));
    expect(handedOver, contains(GoalAgentToolNames.retireGoalAd));
    // ...and nothing new was said, so there is no question to offer.
    expect(handedOver, isNot(contains(GoalAgentToolNames.askGoalQuestion)));
    // ...and no tasks were read, so no next step is proposed blind.
    expect(
      handedOver,
      isNot(contains(GoalAgentToolNames.proposeGoalNextStep)),
    );
    // ...and no habit days were read, so no check-off is proposed blind.
    expect(
      handedOver,
      isNot(contains(GoalAgentToolNames.proposeGoalHabitDone)),
    );
    expect(handedOver, hasLength(goalAgentTools.length - 6));
  });

  test('a wake compacts pending check-ins and carries the user voice into '
      'FACTS', () async {
    stubSpec();
    stubGlmResolution();
    _stubBadPrior(repository, agentId, now);

    final compactor = MockGoalCheckInCompactor();
    final compacted = <String>[];
    when(
      () => compactor.compact(
        agentId: any(named: 'agentId'),
        entryId: any(named: 'entryId'),
        recordedAt: any(named: 'recordedAt'),
        transcript: any(named: 'transcript'),
        goalStatement: any(named: 'goalStatement'),
        model: any(named: 'model'),
        provider: any(named: 'provider'),
      ),
    ).thenAnswer((invocation) async {
      compacted.add(invocation.namedArguments[#entryId] as String);
      return null;
    });

    // One check-in already compacted, one not: the already-summarised entry
    // must not be compacted twice, and its summary must reach FACTS.
    when(
      () => repository.getEntitiesByAgentIdAndSubtype(
        agentId,
        type: any(named: 'type'),
        subtype: any(named: 'subtype'),
      ),
    ).thenAnswer(
      (_) async => [
        AgentDomainEntity.agentMessage(
          id: 'summary-1',
          agentId: agentId,
          threadId: 'summary-1',
          kind: AgentMessageKind.action,
          createdAt: DateTime.utc(2026, 8, 10, 9),
          vectorClock: null,
          metadata: const AgentMessageMetadata(
            toolName: goalCheckInSummaryToolName,
          ),
          contentEntryId: 'summary-1:payload',
        ),
      ],
    );
    when(() => repository.getEntity('summary-1:payload')).thenAnswer(
      (_) async => AgentDomainEntity.agentMessagePayload(
        id: 'summary-1:payload',
        agentId: agentId,
        createdAt: DateTime.utc(2026, 8, 10, 9),
        vectorClock: null,
        content: <String, Object?>{
          'sourceEntryId': 'audio-0',
          'recordedAt': '2026-08-10T09:00:00.000Z',
          'whatHappened': 'Walked the long way home.',
          'committedTo': 'walk after lunch tomorrow',
          // Matching digest: the words have not changed, so this summary is
          // reused rather than paid for again.
          'sourceDigest': goalCheckInSourceDigest('Walked the long way home.'),
        },
      ),
    );

    workflow = GoalAgentWorkflow(
      domainLogger: MockDomainLogger(),
      repository: repository,
      syncService: syncService,
      phaseA: GoalAgentPhaseA(
        repository: repository,
        syncService: syncService,
        signalReader: _FakeReader(),
      ),
      conversationRepository: conversationRepository,
      cloudInferenceRepository: cloudInferenceRepository,
      aiConfigRepository: aiConfigRepository,
      checkInCompactor: compactor,
      checkInSourceReader: (agentId) async => [
        GoalCheckInSource(
          entryId: 'audio-0',
          recordedAt: DateTime.utc(2026, 8, 10, 9),
          text: 'Walked the long way home.',
        ),
        GoalCheckInSource(
          entryId: 'audio-1',
          recordedAt: DateTime.utc(2026, 8, 11, 9),
          text: 'Skipped the lunch walk.',
        ),
      ],
    );

    String? sentFacts;
    conversationRepository.sendMessageDelegate =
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
          sentFacts ??= message;
          return const InferenceUsage(inputTokens: 10, outputTokens: 5);
        };

    await workflow.execute(
      agentIdentity: identity,
      runKey: 'run-compaction',
      triggerTokens: const {'goal-escalation:2026-08-11'},
      threadId: 'thread-compaction',
    );

    // Only the un-summarised entry is compacted: an unchanged check-in whose
    // digest still matches is reused rather than paid for again.
    expect(compacted, ['audio-1']);
    expect(sentFacts, isNotNull);
    // A summarised check-in reaches the prompt as its compacted record, with
    // its commitment intact, and never a second time as its transcript.
    expect(sentFacts, contains('userVoice'));
    expect(sentFacts, contains('walk after lunch tomorrow'));
    expect(
      RegExp('Walked the long way home.').allMatches(sentFacts!),
      hasLength(1),
    );
    // The one whose compaction produced nothing is carried as said: counted
    // without its words, it read as a check-in with nothing in it.
    expect(sentFacts, contains('"ownWords": "Skipped the lunch walk."'));
    // The block says how far back the check-ins go — what a recall can
    // ask for beyond the entries shown.
    expect(sentFacts, contains('"history": {'));
    expect(sentFacts, contains('"checkIns": 2'));
    expect(sentFacts, contains('"firstLocalDay": "'));
  });

  group('habit days and check-offs for a named day (ADR 0201)', () {
    const walk = GoalCriterion.habit(
      criterionId: 'walk',
      habitId: 'habit-walk',
      window: GoalWindow.rollingDays(count: 7),
      targetCount: 5,
      title: 'Evening walk',
    );
    late MockDomainLogger logger;

    void stubLedger({List<LedgerEntry> open = const []}) => when(
      () => repository.getProposalLedger(
        agentId,
        taskId: agentId,
        resolvedLimit: goalHabitLedgerDecisions,
      ),
    ).thenAnswer((_) async => ProposalLedger(open: open, resolved: const []));

    /// Runs one wake of a goal with [criteria] and [reader] wired, answering
    /// its first turn with [onFirst]. Answers the FACTS sent and the tools
    /// offered.
    Future<({Map<String, dynamic> facts, List<String> offered})> wake(
      GoalHabitOutcomeReader? reader, {
      GoalCriterion criteria = walk,
      Future<void> Function(GoalAgentStrategy strategy)? onFirst,
    }) async {
      stubSpec(criteria: criteria);
      stubGlmResolution();
      _stubBadPrior(repository, agentId, now);
      logger = MockDomainLogger();
      workflow = GoalAgentWorkflow(
        domainLogger: logger,
        repository: repository,
        syncService: syncService,
        phaseA: GoalAgentPhaseA(
          repository: repository,
          syncService: syncService,
          signalReader: _FakeReader(),
        ),
        conversationRepository: conversationRepository,
        cloudInferenceRepository: cloudInferenceRepository,
        aiConfigRepository: aiConfigRepository,
        habitOutcomeReader: reader,
      );
      String? facts;
      List<String>? offered;
      conversationRepository.sendMessageDelegate =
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
            if (facts == null) {
              facts = message;
              offered = [for (final tool in tools!) tool.function.name];
              await onFirst?.call(strategy! as GoalAgentStrategy);
            }
            return const InferenceUsage(inputTokens: 10, outputTokens: 5);
          };
      final result = await run();
      expect(result.success, isTrue, reason: result.error);
      final sent = facts!;
      return (
        facts: jsonDecode(
          sent.substring(
            sent.indexOf('```json\n') + 8,
            sent.lastIndexOf('\n```'),
          ),
        ) as Map<String, dynamic>,
        offered: offered ?? const <String>[],
      );
    }

    test('the model sees each habit over the last days, read for the '
        "goal's own habits, and is offered the tool to propose a "
        'check-off', () async {
      stubLedger();
      Set<String>? askedFor;
      (DateTime, DateTime)? range;

      final sent = await wake((habitIds, {required from, required to}) async {
        askedFor = habitIds;
        range = (from, to);
        return {
          'habit-walk': (
            outcomes: {DateTime.utc(2026, 8, 8): HabitCompletionType.success},
            closed: const <DateTime>{},
            isMedicine: false,
          ),
        };
      });

      expect(askedFor, {'habit-walk'});
      // The day of the wake and the three before it: as far back as a
      // check-in can be told late for.
      expect(range, (DateTime(2026, 8, 6), now));
      expect(sent.facts['habitDays'], {
        'walk': {
          'title': 'Evening walk',
          'days': {
            '2026-08-09': 'open',
            '2026-08-08': 'done',
            '2026-08-07': 'open',
            '2026-08-06': 'open',
          },
        },
      });
      expect(sent.offered, contains(GoalAgentToolNames.proposeGoalHabitDone));
    });

    test('a goal without a habit sees no habit days and is not offered the '
        'tool', () async {
      stubLedger();

      // Counted, not failed from inside: the wake contains a reader that
      // throws, so a failure raised there would never reach the test.
      var read = 0;
      final noHabit = await wake(
        (habitIds, {required from, required to}) async {
          read++;
          return const {};
        },
        criteria: const GoalCriterion.metric(
          criterionId: 'steps',
          dataType: 'cumulative_step_count',
          window: GoalWindow.rollingDays(count: 7),
          aggregation: GoalAggregation.dailySumThenAverage,
          target: 10000,
        ),
      );
      expect(noHabit.facts.containsKey('habitDays'), isFalse);
      expect(
        noHabit.offered,
        isNot(contains(GoalAgentToolNames.proposeGoalHabitDone)),
      );
      expect(read, 0);
      verifyNever(
        () => repository.getProposalLedger(
          any(),
          taskId: any(named: 'taskId'),
          resolvedLimit: any(named: 'resolvedLimit'),
        ),
      );
    });

    test('a wake that cannot read habits sees no habit days and is not '
        'offered the tool', () async {
      stubLedger();

      final noReader = await wake(null);
      expect(noReader.facts.containsKey('habitDays'), isFalse);
      expect(
        noReader.offered,
        isNot(contains(GoalAgentToolNames.proposeGoalHabitDone)),
      );
    });

    test('habit days that cannot be read cost the wake the offer, never '
        'the wake, and the failure is logged', () async {
      stubLedger();
      final unreadable = StateError('journal closed');

      final sent = await wake(
        (habitIds, {required from, required to}) async => throw unreadable,
      );

      expect(sent.facts.containsKey('habitDays'), isFalse);
      expect(
        sent.offered,
        isNot(contains(GoalAgentToolNames.proposeGoalHabitDone)),
      );
      verify(
        () => logger.error(
          LogDomain.agentWorkflow,
          unreadable,
          message: 'goal habit days unavailable for this wake',
          stackTrace: any(named: 'stackTrace'),
          subDomain: any(named: 'subDomain'),
        ),
      ).called(1);
    });

    test(
      'check-offs for the days the user named wait for the user as one '
      'pending change on the goal: the wake records nothing itself',
      () async {
        stubLedger();

        await wake(
          (habitIds, {required from, required to}) async => const {},
          onFirst: (strategy) => strategy.processToolCalls(
            toolCalls: [
              toolCall(GoalAgentToolNames.proposeGoalHabitDone, {
                'criterionId': 'walk',
                'day': '2026-08-08',
              }),
              toolCall(GoalAgentToolNames.proposeGoalHabitDone, {
                'criterionId': 'walk',
                'day': '2026-08-06',
              }, id: 'call-2'),
            ],
            manager: conversationManager,
          ),
        );

        final proposed = upserts.whereType<ChangeSetEntity>().single;
        expect(proposed.status, ChangeSetStatus.pending);
        expect(proposed.taskId, agentId);
        expect(
          [for (final item in proposed.items) (item.toolName, item.status)],
          everyElement((
            GoalAgentToolNames.proposeGoalHabitDone,
            ChangeItemStatus.pending,
          )),
        );
        // The day the user spoke of, never the day of the wake (2026-08-09).
        expect(
          [for (final item in proposed.items) item.args],
          [
            {
              'habitId': 'habit-walk',
              'day': '2026-08-08',
              'title': 'Evening walk',
            },
            {
              'habitId': 'habit-walk',
              'day': '2026-08-06',
              'title': 'Evening walk',
            },
          ],
        );
        expect(
          proposed.items.first.humanSummary,
          'Mark done: Evening walk on 2026-08-08',
        );
      },
    );

    test('a habit the user spoke of waits for them as a pending change, with '
        'what checks it off and private matches left to the device', () async {
      stubLedger();

      final sent = await wake(
        (habitIds, {required from, required to}) async => const {},
        onFirst: (strategy) => strategy.processToolCalls(
          toolCalls: [
            toolCall(GoalAgentToolNames.proposeGoalHabit, {
              'title': 'Open a PR',
              'timesPerWeek': 7,
              'countQuote': '',
            }),
          ],
          manager: conversationManager,
        ),
      );

      expect(sent.offered, contains(GoalAgentToolNames.proposeGoalHabit));
      final item = upserts.whereType<ChangeSetEntity>().single.items.single;
      expect(item.toolName, GoalAgentToolNames.proposeGoalHabit);
      expect(item.status, ChangeItemStatus.pending);
      expect(item.args, {'title': 'Open a PR', 'perWeek': 7});
    });

    group('asked again as the wake stores them', () {
      LedgerEntry asked(String day, ChangeItemStatus status) => LedgerEntry(
        changeSetId: 'set-$day',
        itemIndex: 0,
        toolName: GoalAgentToolNames.proposeGoalHabitDone,
        args: {'habitId': 'habit-walk', 'day': day, 'title': 'Evening walk'},
        humanSummary: 'Mark done: Evening walk on $day',
        fingerprint: 'fp-$day',
        status: status,
        createdAt: DateTime(2026, 8, 9, 8),
      );

      /// Proposes the 8th, the 7th and the 6th, then lets [afterwards]
      /// change what the ledger holds before the wake stores them.
      Future<void> proposeThree(void Function() afterwards) => wake(
        (habitIds, {required from, required to}) async => const {},
        onFirst: (strategy) async {
          await strategy.processToolCalls(
            toolCalls: [
              for (final day in ['2026-08-08', '2026-08-07', '2026-08-06'])
                toolCall(GoalAgentToolNames.proposeGoalHabitDone, {
                  'criterionId': 'walk',
                  'day': day,
                }, id: 'call-$day'),
            ],
            manager: conversationManager,
          );
          afterwards();
        },
      );

      test('a day that got a proposal, or a refusal, while the model ran is '
          'dropped: a declined day is not offered again', () async {
        stubLedger();

        await proposeThree(
          () =>
              when(
                () => repository.getProposalLedger(
                  agentId,
                  taskId: agentId,
                  resolvedLimit: goalHabitLedgerDecisions,
                ),
              ).thenAnswer(
                (_) async => ProposalLedger(
                  open: [asked('2026-08-08', ChangeItemStatus.pending)],
                  resolved: [asked('2026-08-07', ChangeItemStatus.rejected)],
                ),
              ),
        );

        final proposed = upserts.whereType<ChangeSetEntity>().single;
        expect(
          [for (final item in proposed.items) item.args['day']],
          ['2026-08-06'],
        );
      });

      test('when every day was asked meanwhile, nothing is stored', () async {
        stubLedger();

        await proposeThree(
          () =>
              when(
                () => repository.getProposalLedger(
                  agentId,
                  taskId: agentId,
                  resolvedLimit: goalHabitLedgerDecisions,
                ),
              ).thenAnswer(
                (_) async => ProposalLedger(
                  open: [
                    for (final day in [
                      '2026-08-08',
                      '2026-08-07',
                      '2026-08-06',
                    ])
                      asked(day, ChangeItemStatus.pending),
                  ],
                  resolved: const [],
                ),
              ),
        );

        expect(upserts.whereType<ChangeSetEntity>(), isEmpty);
      });

      test('when the ledger cannot be read again, none is stored and the '
          'wake still succeeds', () async {
        stubLedger();
        final unreadable = StateError('ledger closed');

        await proposeThree(
          () => when(
            () => repository.getProposalLedger(
              agentId,
              taskId: agentId,
              resolvedLimit: goalHabitLedgerDecisions,
            ),
          ).thenAnswer((_) async => throw unreadable),
        );

        expect(upserts.whereType<ChangeSetEntity>(), isEmpty);
        verify(
          () => logger.error(
            LogDomain.agentWorkflow,
            unreadable,
            message: 'goal habit proposals not rechecked, none stored',
            stackTrace: any(named: 'stackTrace'),
            subDomain: any(named: 'subDomain'),
          ),
        ).called(1);
      });
    });

    test('a day that already waits for the user reads as proposed, and is '
        'not proposed a second time', () async {
      stubLedger(
        open: [
          LedgerEntry(
            changeSetId: 'set-1',
            itemIndex: 0,
            toolName: GoalAgentToolNames.proposeGoalHabitDone,
            args: const {
              'habitId': 'habit-walk',
              'day': '2026-08-08',
              'title': 'Evening walk',
            },
            humanSummary: 'Mark done: Evening walk on 2026-08-08',
            fingerprint: 'fp-1',
            status: ChangeItemStatus.pending,
            createdAt: DateTime(2026, 8, 9, 8),
          ),
        ],
      );

      final sent = await wake(
        (habitIds, {required from, required to}) async => const {},
        onFirst: (strategy) => strategy.processToolCalls(
          toolCalls: [
            toolCall(GoalAgentToolNames.proposeGoalHabitDone, {
              'criterionId': 'walk',
              'day': '2026-08-08',
            }),
          ],
          manager: conversationManager,
        ),
      );

      expect(
        ((sent.facts['habitDays'] as Map)['walk'] as Map)['days'],
        containsPair('2026-08-08', 'proposed'),
      );
      expect(upserts.whereType<ChangeSetEntity>(), isEmpty);
    });

    test(
      "the read's blocks are stored with the report as the surface that "
      'draws them, a callout line cleaned like the rest of the read',
      () async {
        stubLedger();

        await wake(
          (habitIds, {required from, required to}) async => const {},
          onFirst: (strategy) => strategy.processToolCalls(
            toolCalls: [
              toolCall(GoalAgentToolNames.updateGoalReport, {
                'status': strategy.expectedStatus!.name,
                'oneLiner': 'Three walks this week.',
                'blocks': [
                  {
                    'kind': 'callout',
                    'tone': 'celebrate',
                    'text': 'Three in a row on **Evening walk**.',
                  },
                  {'kind': 'progress'},
                ],
                'report': {
                  'tldr': 'Three of five walks are done.',
                  'reflection': '',
                  'currentPeriod': 'Three walks so far.',
                  'rollingWindow': 'Over the last 7 days.',
                  'latestChange': '',
                  'coverage': '',
                  'nextActions': {'now': <Object>[], 'later': <Object>[]},
                },
              }),
            ],
            manager: conversationManager,
          ),
        );

        final written = upserts.whereType<AgentReportEntity>().single;
        final stored = written.provenance[GoalReportProvenanceKeys.surface];
        expect(
          stored,
          goalReportSurface(
            surfaceId: goalReportSurfaceId,
            blocks: [
              (
                component: GoalBlockComponents.callout,
                goalId: agentId,
                text: sanitizeAgentReportText(
                  'Three in a row on **Evening walk**.',
                  stripBareIds: true,
                ),
                tone: 'celebrate',
              ),
              (
                component: GoalBlockComponents.progress,
                goalId: agentId,
                text: null,
                tone: null,
              ),
            ],
          ).message,
        );
        // What the page reads back and draws: both blocks, for this goal.
        expect(
          [
            for (final block in goalSurfaceBlocks(
              AgentReplySurface.fromJson(stored)!,
            ))
              (block.component, block.goalId),
          ],
          [
            (GoalBlockComponents.callout, agentId),
            (GoalBlockComponents.progress, agentId),
          ],
        );
      },
    );

    test('a read without blocks stores no surface: words alone', () async {
      stubLedger();

      await wake(
        (habitIds, {required from, required to}) async => const {},
        onFirst: (strategy) => strategy.processToolCalls(
          toolCalls: [
            toolCall(GoalAgentToolNames.updateGoalReport, {
              'status': strategy.expectedStatus!.name,
              'oneLiner': 'Three walks this week.',
              'report': {
                'tldr': 'Three of five walks are done.',
                'reflection': '',
                'currentPeriod': 'Three walks so far.',
                'rollingWindow': 'Over the last 7 days.',
                'latestChange': '',
                'coverage': '',
                'nextActions': {'now': <Object>[], 'later': <Object>[]},
              },
            }),
          ],
          manager: conversationManager,
        ),
      );

      expect(
        upserts.whereType<AgentReportEntity>().single.provenance,
        isNot(contains(GoalReportProvenanceKeys.surface)),
      );
    });
  });

  group('a check-in filed under the day it names (ADR 0201)', () {
    late List<(String, DateTime)> filed;
    late List<String> compacted;

    /// Runs one wake over [sources], each compacted into a summary about
    /// [aboutDays] (by entry id). With [alreadySummarised], every source
    /// already has that summary from an earlier wake, its words unchanged,
    /// made when the recording was at [summarisedAt] (by entry id; its
    /// present time otherwise). With [reply], the wake answers a chat
    /// message instead of running quietly. Answers the FACTS sent.
    Future<Map<String, dynamic>> wake(
      List<GoalCheckInSource> sources, {
      required Map<String, List<DateTime>> aboutDays,
      GoalCheckInDayFiler? filer,
      bool wired = true,
      bool alreadySummarised = false,
      Map<String, DateTime> summarisedAt = const {},
      bool reply = false,
    }) async {
      stubSpec(
        criteria: const GoalCriterion.habit(
          criterionId: 'walk',
          habitId: 'habit-walk',
          window: GoalWindow.rollingDays(count: 7),
          targetCount: 5,
          title: 'Evening walk',
        ),
      );
      stubGlmResolution();
      _stubBadPrior(repository, agentId, now);
      filed = [];
      compacted = [];
      final written = <AgentDomainEntity>[];
      final compactor = MockGoalCheckInCompactor();
      // As the real compactor stores it: the summary is read back from the
      // agent's own messages.
      GoalCheckInSummary store({
        required String entryId,
        required DateTime recordedAt,
        required String sourceDigest,
      }) {
        final summary = GoalCheckInSummary(
          id: goalCheckInSummaryId(agentId, entryId),
          sourceEntryId: entryId,
          recordedAt: recordedAt,
          whatHappened: 'Walked.',
          sourceDigest: sourceDigest,
          aboutDays: aboutDays[entryId] ?? const [],
        );
        written.add(
          AgentDomainEntity.agentMessage(
            id: summary.id,
            agentId: agentId,
            threadId: summary.id,
            kind: AgentMessageKind.action,
            createdAt: recordedAt,
            vectorClock: null,
            metadata: const AgentMessageMetadata(
              toolName: goalCheckInSummaryToolName,
            ),
            contentEntryId: '${summary.id}:payload',
          ),
        );
        when(() => repository.getEntity('${summary.id}:payload')).thenAnswer(
          (_) async => AgentDomainEntity.agentMessagePayload(
            id: '${summary.id}:payload',
            agentId: agentId,
            createdAt: recordedAt,
            vectorClock: null,
            content: summary.toContent(),
          ),
        );
        return summary;
      }

      if (alreadySummarised) {
        for (final source in sources) {
          store(
            entryId: source.entryId,
            recordedAt: summarisedAt[source.entryId] ?? source.recordedAt,
            sourceDigest: goalCheckInSourceDigest(source.text),
          );
        }
      }
      when(
        () => compactor.compact(
          agentId: any(named: 'agentId'),
          entryId: any(named: 'entryId'),
          recordedAt: any(named: 'recordedAt'),
          transcript: any(named: 'transcript'),
          goalStatement: any(named: 'goalStatement'),
          model: any(named: 'model'),
          provider: any(named: 'provider'),
          weight: any(named: 'weight'),
        ),
      ).thenAnswer((invocation) async {
        final entryId = invocation.namedArguments[#entryId] as String;
        compacted.add(entryId);
        return store(
          entryId: entryId,
          recordedAt: invocation.namedArguments[#recordedAt] as DateTime,
          sourceDigest: goalCheckInSourceDigest(
            invocation.namedArguments[#transcript] as String,
            weight: invocation.namedArguments[#weight] as GoalCheckInWeight,
          ),
        );
      });
      when(
        () => repository.getEntitiesByAgentIdAndSubtype(
          agentId,
          type: any(named: 'type'),
          subtype: any(named: 'subtype'),
        ),
      ).thenAnswer((_) async => written);
      workflow = GoalAgentWorkflow(
        domainLogger: MockDomainLogger(),
        repository: repository,
        syncService: syncService,
        phaseA: GoalAgentPhaseA(
          repository: repository,
          syncService: syncService,
          signalReader: _FakeReader(),
        ),
        conversationRepository: conversationRepository,
        cloudInferenceRepository: cloudInferenceRepository,
        aiConfigRepository: aiConfigRepository,
        checkInCompactor: compactor,
        checkInSourceReader: (_) async => sources,
        checkInDayFiler: !wired
            ? null
            : filer ??
                  (source, day) async {
                    filed.add((source.entryId, day));
                    return true;
                  },
      );
      String? facts;
      conversationRepository.sendMessageDelegate =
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
            facts ??= message;
            if (reply) {
              await (strategy! as GoalAgentStrategy).processToolCalls(
                toolCalls: [
                  toolCall(GoalAgentToolNames.replyToUser, {
                    'message': 'The current numbers are in the report.',
                  }),
                ],
                manager: conversationManager,
              );
            }
            return const InferenceUsage(inputTokens: 10, outputTokens: 5);
          };
      final result = reply
          ? await withClock(
              fixedClock,
              () => workflow.execute(
                agentIdentity: identity,
                runKey: 'reply-1',
                triggerTokens: const {},
                threadId: 'reply-1',
                pendingUserMessage: 'How am I doing?',
                chatMessageId: 'chat-source',
              ),
            )
          : await run();
      expect(result.success, isTrue, reason: result.error);
      final sent = facts!;
      if (!sent.contains('```json\n')) return const {};
      return jsonDecode(
        sent.substring(
          sent.indexOf('```json\n') + 8,
          sent.lastIndexOf('\n```'),
        ),
      ) as Map<String, dynamic>;
    }

    // Recorded on the day of the wake, Sunday 2026-08-09.
    GoalCheckInSource source(String id, {DateTime? filedDay}) =>
        GoalCheckInSource(
          entryId: id,
          recordedAt: DateTime(2026, 8, 9, 8),
          text: 'Walked, as told in $id.',
          filedDay: filedDay,
        );

    List<Object?> aboutLocalDays(Map<String, dynamic> facts, String entryId) {
      final entries = (facts['userVoice'] as Map)['entries'] as List;
      final entry = entries.cast<Map<String, dynamic>>().singleWhere(
        (entry) => entry['sourceEntryId'] == entryId,
      );
      return (entry['aboutLocalDays'] as List?) ?? const [];
    }

    test('words about one earlier day file the recording under that day; '
        'words about several days, about the recording day, or about no '
        'day leave it where it was made', () async {
      final facts = await wake(
        [
          source('one-day'),
          source('two-days'),
          source('same-day'),
          source('no-day'),
        ],
        aboutDays: {
          'one-day': [DateTime(2026, 8, 7)],
          'two-days': [DateTime(2026, 8, 7), DateTime(2026, 8, 8)],
          'same-day': [DateTime(2026, 8, 9)],
        },
      );

      expect(filed, [('one-day', DateTime(2026, 8, 7))]);
      // The agent is still told every day the words name: it proposes a
      // check-off for each, and asks when it cannot tell.
      expect(aboutLocalDays(facts, 'two-days'), ['2026-08-07', '2026-08-08']);
      expect(aboutLocalDays(facts, 'no-day'), isEmpty);
    });

    test('a recording the user already filed is never refiled, and the day '
        'they chose is a day it is about whatever its words say', () async {
      final facts = await wake(
        [source('by-hand', filedDay: DateTime.utc(2026, 8, 6))],
        aboutDays: {
          'by-hand': [DateTime(2026, 8, 8)],
        },
      );

      expect(filed, isEmpty);
      expect(aboutLocalDays(facts, 'by-hand'), ['2026-08-06', '2026-08-08']);
    });

    test('a recording that could not be filed is still read by the '
        'wake', () async {
      final failed = await wake(
        [source('one-day')],
        aboutDays: {
          'one-day': [DateTime(2026, 8, 7)],
        },
        filer: (source, day) async => throw StateError('journal closed'),
      );
      expect(aboutLocalDays(failed, 'one-day'), ['2026-08-07']);
    });

    test('a recording whose filing failed after its summary was stored is '
        'filed by a later wake, without paying for its summary again; one '
        'filed since is left alone', () async {
      await wake(
        [
          source('one-day'),
          source('filed-since', filedDay: DateTime.utc(2026, 8, 7)),
          source('two-days'),
        ],
        aboutDays: {
          'one-day': [DateTime(2026, 8, 7)],
          'filed-since': [DateTime(2026, 8, 8)],
          'two-days': [DateTime(2026, 8, 7), DateTime(2026, 8, 8)],
        },
        alreadySummarised: true,
      );

      expect(compacted, isEmpty);
      expect(filed, [('one-day', DateTime(2026, 8, 7))]);
    });

    test('a wake that answers the user retries a failed filing too, and '
        'asks no model for a summary', () async {
      await wake(
        [source('one-day')],
        aboutDays: {
          'one-day': [DateTime(2026, 8, 7)],
        },
        alreadySummarised: true,
        reply: true,
      );

      expect(compacted, isEmpty);
      expect(filed, [('one-day', DateTime(2026, 8, 7))]);
    });

    test('a recording moved to another day since its summary is summarised '
        'again before it is filed: its days were worked out from the old '
        'day. A new time on the same day changes nothing', () async {
      await wake(
        [source('moved-a-day'), source('moved-an-hour')],
        aboutDays: {
          'moved-a-day': [DateTime(2026, 8, 7)],
          'moved-an-hour': [DateTime(2026, 8, 7)],
        },
        alreadySummarised: true,
        summarisedAt: {
          'moved-a-day': DateTime(2026, 8, 8, 8),
          'moved-an-hour': DateTime(2026, 8, 9, 6),
        },
      );

      expect(compacted, ['moved-a-day']);
      expect(filed, [
        ('moved-an-hour', DateTime(2026, 8, 7)),
        ('moved-a-day', DateTime(2026, 8, 7)),
      ]);
    });

    test('a wake with no way to file still reads the recording', () async {
      final unwired = await wake(
        [source('one-day')],
        aboutDays: {
          'one-day': [DateTime(2026, 8, 7)],
        },
        wired: false,
      );
      expect(aboutLocalDays(unwired, 'one-day'), ['2026-08-07']);
      expect(filed, isEmpty);
    });
  });

  group('criterion names', () {
    const habitId = '71ca84b0-1f1e-4f5d-9c2e-6b4a1d0c9e01';
    const untitled = GoalCriterion.allOf(
      criterionId: 'all',
      criteria: [
        GoalCriterion.metric(
          criterionId: 'steps',
          dataType: 'cumulative_step_count',
          window: GoalWindow.rollingDays(count: 7),
          aggregation: GoalAggregation.dailySumThenAverage,
          target: 10000,
        ),
        // Authored without a title, as an older spec might be.
        GoalCriterion.habit(
          criterionId: 'bp',
          habitId: habitId,
          window: GoalWindow.rollingDays(count: 7),
          targetCount: 5,
        ),
      ],
    );

    Future<String?> factsWith(
      GoalCriterionNameReader? reader, {
      GoalCriterion criteria = untitled,
    }) async {
      stubSpec(criteria: criteria);
      stubGlmResolution();
      _stubBadPrior(repository, agentId, now);
      workflow = GoalAgentWorkflow(
        domainLogger: MockDomainLogger(),
        repository: repository,
        syncService: syncService,
        phaseA: GoalAgentPhaseA(
          repository: repository,
          syncService: syncService,
          signalReader: _FakeReader(),
        ),
        conversationRepository: conversationRepository,
        cloudInferenceRepository: cloudInferenceRepository,
        aiConfigRepository: aiConfigRepository,
        criterionNameReader: reader,
      );
      String? sentFacts;
      conversationRepository.sendMessageDelegate =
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
            sentFacts ??= message;
            return const InferenceUsage(inputTokens: 10, outputTokens: 5);
          };
      await workflow.execute(
        agentIdentity: identity,
        runKey: 'run-names',
        triggerTokens: const {'goal-escalation:2026-08-11'},
        threadId: 'thread-names',
      );
      return sentFacts;
    }

    test('an untitled criterion reaches the model named after its habit, '
        'with the id itself kept out of FACTS', () async {
      GoalCriterionEntityIds? asked;
      final facts = await factsWith((ids) async {
        asked = ids;
        return {habitId: 'Measure blood pressure'};
      });
      expect(asked?.habitIds, {habitId});
      expect(asked?.dataTypeIds, isEmpty);
      expect(facts, contains('"title": "Measure blood pressure"'));
      expect(facts, isNot(contains(habitId)));
    });

    test('a failing name read leaves the criterion unnamed and the wake '
        'intact', () async {
      final facts = await factsWith((_) async => throw StateError('db gone'));
      expect(facts, isNotNull);
      expect(facts, contains('"criterionId": "bp"'));
      expect(facts, isNot(contains(habitId)));
    });

    test(
      'a spec with no user-defined entities never asks the reader',
      () async {
        var asked = false;
        final facts = await factsWith(
          (_) async {
            asked = true;
            return {};
          },
          criteria: const GoalCriterion.metric(
            criterionId: 'steps',
            dataType: 'cumulative_step_count',
            window: GoalWindow.rollingDays(count: 7),
            aggregation: GoalAggregation.dailySumThenAverage,
            target: 10000,
          ),
        );
        expect(facts, isNotNull);
        expect(asked, isFalse);
      },
    );
  });

  test("a wake recalls through the workflow's own sources, and reads the "
      'answer on one more turn', () async {
    stubSpec();
    stubGlmResolution();
    _stubBadPrior(repository, agentId, now);
    // An agent log with nothing in it and a chat with no turns: the check-in
    // reader is the only source with anything to find.
    when(() => syncService.repository).thenReturn(repository);
    for (final kind in [
      AgentMessageKind.system,
      AgentMessageKind.observation,
      AgentMessageKind.summary,
    ]) {
      when(
        () => repository.getMessagesByKind(agentId, kind),
      ).thenAnswer((_) async => []);
    }
    when(() => repository.getLinksFrom(agentId)).thenAnswer((_) async => []);
    when(
      () => repository.getMessagesByKind(agentId, AgentMessageKind.user),
    ).thenAnswer((_) async => []);
    when(
      () => repository.getMessagesByKindAndToolName(
        agentId,
        AgentMessageKind.action,
        AgentConversationToolNames.replyToUser,
      ),
    ).thenAnswer((_) async => []);
    when(() => repository.getEntitiesByIds(any())).thenAnswer((_) async => {});
    final memoryLogger = MockDomainLogger();
    workflow = GoalAgentWorkflow(
      domainLogger: memoryLogger,
      repository: repository,
      syncService: syncService,
      phaseA: GoalAgentPhaseA(
        repository: repository,
        syncService: syncService,
        signalReader: _FakeReader(),
      ),
      conversationRepository: conversationRepository,
      cloudInferenceRepository: cloudInferenceRepository,
      aiConfigRepository: aiConfigRepository,
      checkInSourceReader: (id) async => [
        GoalCheckInSource(
          entryId: 'checkin-shelf',
          recordedAt: DateTime(2026, 4, 2, 21),
          text: 'Walked down to the ice shelf with the colony.',
        ),
      ],
    );
    String? recalled;
    String? continuation;
    conversationRepository.sendMessageDelegate =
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
          if (recalled != null) return null;
          expect(
            tools!.map((tool) => tool.function.name),
            contains(GoalAgentToolNames.searchGoalMemory),
          );
          final goalStrategy = strategy! as GoalAgentStrategy;
          await goalStrategy.processToolCalls(
            toolCalls: [
              toolCall(GoalAgentToolNames.searchGoalMemory, {
                'query': 'ice shelf',
              }),
            ],
            manager: conversationManager,
          );
          recalled =
              verify(
                    () => conversationManager.addToolResponse(
                      toolCallId: any(named: 'toolCallId'),
                      response: captureAny(named: 'response'),
                    ),
                  ).captured.last
                  as String;
          continuation = goalStrategy.getContinuationPrompt(
            conversationManager,
          );
          return const InferenceUsage(inputTokens: 10, outputTokens: 5);
        };

    await workflow.execute(
      agentIdentity: identity,
      runKey: 'run-recall',
      triggerTokens: const {'goal-escalation:2026-08-11'},
      threadId: 'thread-recall',
    );

    expect(recalled, contains('(checkIn) (id: checkin-shelf)'));
    expect(recalled, contains('Walked down to the ice shelf'));
    expect(continuation, goalMemoryContinuationPrompt);
  });

  group('durable facts', () {
    const statedFact = {
      'key': 'walks-after-dinner',
      'hook': 'Walks after dinner',
      'statement': 'I walk after dinner, never before.',
      'source': 'userStated',
    };

    /// The model answers with [calls]; returns the FACTS it was sent.
    Future<String?> answering(List<ToolCall> calls) async {
      String? sent;
      conversationRepository.sendMessageDelegate =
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
            if (sent != null) return null;
            sent = message;
            await (strategy! as GoalAgentStrategy).processToolCalls(
              toolCalls: calls,
              manager: conversationManager,
            );
            return const InferenceUsage(inputTokens: 10, outputTokens: 5);
          };
      return sent;
    }

    List<PlannerKnowledgeEntity> storedFacts() =>
        upserts.whereType<PlannerKnowledgeEntity>().toList();

    test('a fact the user states in their own chat message is kept', () async {
      stubSpec();
      stubGlmResolution();
      when(() => repository.getEntity('message-chat')).thenAnswer(
        (_) async => AgentDomainEntity.agentMessage(
          id: 'message-chat',
          agentId: agentId,
          threadId: 'chat',
          kind: AgentMessageKind.user,
          createdAt: now,
          vectorClock: null,
          contentEntryId: 'payload-chat',
          metadata: const AgentMessageMetadata(),
        ),
      );
      when(() => repository.getEntity('payload-chat')).thenAnswer(
        (_) async => AgentDomainEntity.agentMessagePayload(
          id: 'payload-chat',
          agentId: agentId,
          createdAt: now,
          vectorClock: null,
          content: const {'text': 'Remember: I walk after dinner.'},
        ),
      );
      await answering([
        toolCall(GoalAgentToolNames.replyToUser, {'message': 'Noted.'}),
        toolCall(
          GoalAgentToolNames.rememberGoalFact,
          statedFact,
          id: 'call-2',
        ),
      ]);

      final result = await workflow.executeUserMessage(
        agentIdentity: identity,
        runKey: 'chat-fact',
        triggerTokens: const {'goal-chat-message:message-chat'},
        threadId: 'chat',
        messageId: 'message-chat',
      );

      expect(result.success, isTrue, reason: result.error);
      final fact = storedFacts().single;
      expect(fact.key, 'walks-after-dinner');
      expect(fact.agentId, agentId);
      expect(fact.status, KnowledgeStatus.confirmed);
      expect(fact.confirmedAt, isNotNull);
    });

    test(
      'a fact the store refuses is logged, and the reply still lands',
      () async {
        stubSpec();
        stubGlmResolution();
        final logger = MockDomainLogger();
        when(
          () => logger.error(
            any(),
            any<Object>(),
            stackTrace: any(named: 'stackTrace'),
            subDomain: any(named: 'subDomain'),
            message: any(named: 'message'),
          ),
        ).thenReturn(null);
        workflow = GoalAgentWorkflow(
          repository: repository,
          syncService: syncService,
          phaseA: GoalAgentPhaseA(
            repository: repository,
            syncService: syncService,
            signalReader: _FakeReader(),
          ),
          conversationRepository: conversationRepository,
          cloudInferenceRepository: cloudInferenceRepository,
          aiConfigRepository: aiConfigRepository,
          domainLogger: logger,
        );
        // The knowledge store is unreadable: the fact cannot be written.
        final unavailable = StateError('knowledge store unavailable');
        when(
          () => repository.getEntitiesByAgentId(
            agentId,
            type: AgentEntityTypes.plannerKnowledge,
          ),
        ).thenThrow(unavailable);
        await answering([
          toolCall(GoalAgentToolNames.replyToUser, {'message': 'Noted.'}),
          toolCall(
            GoalAgentToolNames.rememberGoalFact,
            statedFact,
            id: 'call-2',
          ),
        ]);

        final result = await withClock(
          fixedClock,
          () => workflow.execute(
            agentIdentity: identity,
            runKey: 'chat-refused',
            triggerTokens: const {},
            threadId: 'chat-refused',
            pendingUserMessage: 'Remember: I walk after dinner.',
            chatMessageId: 'source-message',
          ),
        );

        expect(result.success, isTrue, reason: result.error);
        expect(storedFacts(), isEmpty);
        verify(
          () => logger.error(
            LogDomain.agentWorkflow,
            unavailable,
            message: 'goal fact not remembered',
            stackTrace: any(named: 'stackTrace'),
            subDomain: any(named: 'subDomain'),
          ),
        ).called(1);
        // The user's answer is never the price of a fact that did not keep.
        expect(
          upserts.whereType<AgentMessageEntity>().where(
            (message) =>
                message.id == goalAgentReplyMessageId(agentId, 'chat-refused'),
          ),
          hasLength(1),
        );
      },
    );

    test(
      'the same fact on a wake that answers no one is only proposed',
      () async {
        stubSpec();
        stubGlmResolution();
        _stubBadPrior(repository, agentId, now);
        await answering([
          toolCall(GoalAgentToolNames.rememberGoalFact, statedFact),
        ]);

        await workflow.execute(
          agentIdentity: identity,
          runKey: 'run-fact',
          triggerTokens: const {'goal-escalation:2026-08-11'},
          threadId: 'thread-fact',
        );

        final fact = storedFacts().single;
        expect(fact.status, KnowledgeStatus.proposed);
        expect(fact.confirmedAt, isNull);
      },
    );

    test('confirmed facts reach the wake in FACTS', () async {
      stubSpec();
      stubGlmResolution();
      _stubBadPrior(repository, agentId, now);
      when(
        () => repository.getEntitiesByAgentId(
          agentId,
          type: AgentEntityTypes.plannerKnowledge,
        ),
      ).thenAnswer(
        (_) async => [
          AgentDomainEntity.plannerKnowledge(
            id: 'fact-1',
            agentId: agentId,
            key: 'walks-after-dinner',
            hook: 'Walks after dinner',
            statementText: 'I walk after dinner, never before.',
            source: KnowledgeSource.userStated,
            status: KnowledgeStatus.confirmed,
            createdAt: now,
            updatedAt: now,
            vectorClock: null,
          ),
        ],
      );
      String? facts;
      conversationRepository.sendMessageDelegate =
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
            facts ??= message;
            return const InferenceUsage(inputTokens: 10, outputTokens: 5);
          };

      await workflow.execute(
        agentIdentity: identity,
        runKey: 'run-knowledge',
        triggerTokens: const {'goal-escalation:2026-08-11'},
        threadId: 'thread-knowledge',
      );

      expect(facts, contains('"knowledge": {'));
      expect(facts, contains('I walk after dinner, never before.'));
      expect(facts, contains(goalKnowledgeInterpretationPolicy));
    });
  });

  group('the charter', () {
    late MockDomainLogger logger;

    Future<String?> factsWith(GoalCharterReader? reader) async {
      stubSpec();
      stubGlmResolution();
      _stubBadPrior(repository, agentId, now);
      logger = MockDomainLogger();
      workflow = GoalAgentWorkflow(
        domainLogger: logger,
        repository: repository,
        syncService: syncService,
        phaseA: GoalAgentPhaseA(
          repository: repository,
          syncService: syncService,
          signalReader: _FakeReader(),
        ),
        conversationRepository: conversationRepository,
        cloudInferenceRepository: cloudInferenceRepository,
        aiConfigRepository: aiConfigRepository,
        charterReader: reader,
      );
      String? sentFacts;
      conversationRepository.sendMessageDelegate =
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
            sentFacts ??= message;
            return const InferenceUsage(inputTokens: 10, outputTokens: 5);
          };
      await workflow.execute(
        agentIdentity: identity,
        runKey: 'run-charter',
        triggerTokens: const {'goal-escalation:2026-08-11'},
        threadId: 'thread-charter',
      );
      return sentFacts;
    }

    test('reaches the model verbatim, read for this goal', () async {
      String? askedFor;
      final facts = await factsWith((id) async {
        askedFor = id;
        return [
          GoalCharterEntry(
            entryId: 'about',
            writtenAt: DateTime(2026, 8),
            text: 'Ask me one guided question each morning.',
          ),
        ];
      });

      expect(askedFor, agentId);
      expect(facts, contains('"charter": {'));
      expect(facts, contains('Ask me one guided question each morning.'));
      expect(facts, contains(goalCharterInterpretationPolicy));
    });

    test('a goal without a charter sends no charter section', () async {
      final facts = await factsWith((_) async => const []);

      expect(facts, isNotNull);
      expect(facts, isNot(contains('"charter"')));
    });

    test('a charter that cannot be read costs the wake its charter, is '
        'logged, and never fails the wake', () async {
      final facts = await factsWith((_) async => throw StateError('db gone'));

      expect(facts, isNotNull);
      expect(facts, isNot(contains('"charter"')));
      verify(
        () => logger.error(
          LogDomain.agentWorkflow,
          any(that: isA<StateError>()),
          message: 'goal charter unavailable for this wake',
          stackTrace: any(named: 'stackTrace', that: isNotNull),
        ),
      ).called(1);
    });
  });

  group('the tasks serving the goal (ADR 0194)', () {
    const noNextStep = <String, Object?>{
      'nextStep': null,
      'otherOpenTasks': <Object?>[],
      'openTaskCount': 0,
      'recentlyDone': <Object?>[],
      'doneTaskCount': 0,
    };
    late MockDomainLogger logger;

    /// Runs one wake with [reader] wired, answering its first turn with
    /// [onFirst]. Answers the FACTS sent and the tools offered.
    Future<({String? facts, List<String> offered})> wake(
      Future<Map<String, Object?>> Function(String agentId)? reader, {
      Future<void> Function(GoalAgentStrategy strategy)? onFirst,
      String? pendingUserMessage,
    }) async {
      stubSpec();
      stubGlmResolution();
      _stubBadPrior(repository, agentId, now);
      logger = MockDomainLogger();
      workflow = GoalAgentWorkflow(
        domainLogger: logger,
        repository: repository,
        syncService: syncService,
        phaseA: GoalAgentPhaseA(
          repository: repository,
          syncService: syncService,
          signalReader: _FakeReader(),
        ),
        conversationRepository: conversationRepository,
        cloudInferenceRepository: cloudInferenceRepository,
        aiConfigRepository: aiConfigRepository,
        workReader: reader,
      );
      if (pendingUserMessage != null) {
        when(() => repository.getEntity('message-1')).thenAnswer(
          (_) async => AgentDomainEntity.agentMessage(
            id: 'message-1',
            agentId: agentId,
            threadId: 'chat',
            kind: AgentMessageKind.user,
            createdAt: now,
            vectorClock: null,
            contentEntryId: 'payload-1',
            metadata: const AgentMessageMetadata(),
          ),
        );
        when(() => repository.getEntity('payload-1')).thenAnswer(
          (_) async => AgentDomainEntity.agentMessagePayload(
            id: 'payload-1',
            agentId: agentId,
            createdAt: now,
            vectorClock: null,
            content: {'text': pendingUserMessage},
          ),
        );
      }
      String? facts;
      List<String>? offered;
      conversationRepository.sendMessageDelegate =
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
            if (facts == null) {
              facts = message;
              offered = [for (final tool in tools!) tool.function.name];
              await onFirst?.call(strategy! as GoalAgentStrategy);
            }
            return const InferenceUsage(inputTokens: 10, outputTokens: 5);
          };
      final result = pendingUserMessage == null
          ? await run()
          : await withClock(
              fixedClock,
              () => workflow.executeUserMessage(
                agentIdentity: identity,
                runKey: 'run-1',
                triggerTokens: const {'goal-chat-message:message-1'},
                threadId: 'chat',
                messageId: 'message-1',
              ),
            );
      expect(result.success, isTrue);
      return (facts: facts, offered: offered ?? const <String>[]);
    }

    ChangeSetEntity earlierProposal() => AgentDomainEntity.changeSet(
      id: 'earlier',
      agentId: agentId,
      taskId: agentId,
      threadId: 'thread-0',
      runKey: 'run-0',
      status: ChangeSetStatus.pending,
      items: const [
        ChangeItem(
          toolName: GoalAgentToolNames.proposeGoalNextStep,
          args: {'title': 'Buy running shoes'},
          humanSummary: 'Next step: Buy running shoes',
        ),
      ],
      createdAt: now,
      vectorClock: null,
    ) as ChangeSetEntity;

    void stubPending(List<ChangeSetEntity> sets) => when(
      () => repository.getPendingChangeSets(agentId, taskId: agentId),
    ).thenAnswer((_) async => sets);

    test(
      'reach the model as the work section, read for this goal, and a '
      'goal without a next step is offered the tool to propose one',
      () async {
        stubPending(const []);
        String? askedFor;

        final sent = await wake((id) async {
          askedFor = id;
          return {
            ...noNextStep,
            'recentlyDone': [
              {'title': 'Plan three routes', 'doneOnLocal': '2026-08-07'},
            ],
            'doneTaskCount': 1,
          };
        });

        expect(askedFor, agentId);
        expect(sent.facts, contains('"work": {'));
        expect(sent.facts, contains('"nextStep": null'));
        expect(sent.facts, contains('Plan three routes'));
        expect(sent.offered, contains(GoalAgentToolNames.proposeGoalNextStep));
      },
    );

    test('the proposal waits for the user as a pending change on the goal '
        'itself, and no task is made by the wake', () async {
      stubPending(const []);

      await wake(
        (_) async => noNextStep,
        onFirst: (strategy) => strategy.processToolCalls(
          toolCalls: [
            toolCall(GoalAgentToolNames.proposeGoalNextStep, {
              'title': 'Buy running shoes',
              'due': '2026-08-15',
            }),
          ],
          manager: conversationManager,
        ),
      );

      final proposed = upserts.whereType<ChangeSetEntity>().single;
      expect(proposed.status, ChangeSetStatus.pending);
      // Self-targeted: the goal page lists it among the goal's proposals.
      expect(proposed.taskId, agentId);
      final item = proposed.items.single;
      expect(item.toolName, GoalAgentToolNames.proposeGoalNextStep);
      expect(item.args, {'title': 'Buy running shoes', 'due': '2026-08-15'});
      expect(item.status, ChangeItemStatus.pending);
      expect(item.humanSummary, 'Next step: Buy running shoes');
    });

    test('a step the user added while the model ran drops the proposal: '
        'the goal no longer lacks one', () async {
      stubPending(const []);
      var reads = 0;

      await wake(
        (_) async => reads++ == 0
            ? noNextStep
            : {
                ...noNextStep,
                'nextStep': {'title': 'Sign up for the race'},
                'openTaskCount': 1,
              },
        onFirst: (strategy) => strategy.processToolCalls(
          toolCalls: [
            toolCall(GoalAgentToolNames.proposeGoalNextStep, {
              'title': 'Buy running shoes',
            }),
          ],
          manager: conversationManager,
        ),
      );

      expect(reads, 2);
      expect(upserts.whereType<ChangeSetEntity>(), isEmpty);
    });

    test('asked for in chat, a further step is proposed beside the open '
        'one', () async {
      stubPending(const []);

      final sent = await wake(
        (_) async => {
          ...noNextStep,
          'nextStep': {'title': 'Buy running shoes'},
          'openTaskCount': 1,
        },
        pendingUserMessage: 'Put a water bottle on my list, please.',
        onFirst: (strategy) => strategy.processToolCalls(
          toolCalls: [
            toolCall(GoalAgentToolNames.proposeGoalNextStep, {
              'title': 'Get a water bottle',
            }),
            toolCall(GoalAgentToolNames.replyToUser, {
              'message': 'I suggest it as a step. Accept it on the goal page.',
            }),
          ],
          manager: conversationManager,
        ),
      );

      expect(sent.offered, contains(GoalAgentToolNames.proposeGoalNextStep));
      final proposed = upserts.whereType<ChangeSetEntity>().single;
      expect(proposed.status, ChangeSetStatus.pending);
      expect(proposed.items.single.args, {'title': 'Get a water bottle'});
    });

    test('one the user asked for is stored even if another synced in while '
        'the model ran: the reply says it waits on the page', () async {
      var reads = 0;
      when(
        () => repository.getPendingChangeSets(agentId, taskId: agentId),
      ).thenAnswer((_) async => reads++ == 0 ? const [] : [earlierProposal()]);

      await wake(
        (_) async => noNextStep,
        pendingUserMessage: 'Put a water bottle on my list, please.',
        onFirst: (strategy) => strategy.processToolCalls(
          toolCalls: [
            toolCall(GoalAgentToolNames.proposeGoalNextStep, {
              'title': 'Get a water bottle',
            }),
            toolCall(GoalAgentToolNames.replyToUser, {
              'message': 'I suggest it as a step. Accept it on the goal page.',
            }),
          ],
          manager: conversationManager,
        ),
      );

      expect(
        upserts.whereType<ChangeSetEntity>().single.items.single.args,
        {'title': 'Get a water bottle'},
      );
    });

    test('a goal that has a next step is not offered the tool', () async {
      stubPending(const []);

      final sent = await wake(
        (_) async => {
          ...noNextStep,
          'nextStep': {'title': 'Buy running shoes'},
          'openTaskCount': 1,
        },
      );

      expect(sent.facts, contains('Buy running shoes'));
      expect(
        sent.offered,
        isNot(contains(GoalAgentToolNames.proposeGoalNextStep)),
      );
    });

    test(
      'a proposal the user has not decided keeps the tool off the wire',
      () async {
        stubPending([earlierProposal()]);

        final sent = await wake((_) async => noNextStep);

        expect(
          sent.offered,
          isNot(contains(GoalAgentToolNames.proposeGoalNextStep)),
        );
      },
    );

    test('tasks that cannot be read cost the wake its work section and the '
        'tool, are logged, and never fail the wake', () async {
      stubPending(const []);

      final sent = await wake((_) async => throw StateError('db gone'));

      expect(sent.facts, isNotNull);
      expect(sent.facts, isNot(contains('"work"')));
      expect(
        sent.offered,
        isNot(contains(GoalAgentToolNames.proposeGoalNextStep)),
      );
      verify(
        () => logger.error(
          LogDomain.agentWorkflow,
          any(that: isA<StateError>()),
          message: 'goal tasks unavailable for this wake',
          stackTrace: any(named: 'stackTrace', that: isNotNull),
        ),
      ).called(1);
    });

    test('proposals that cannot be read keep the tool off rather than risk '
        'a second proposal', () async {
      when(
        () => repository.getPendingChangeSets(agentId, taskId: agentId),
      ).thenThrow(StateError('db gone'));

      final sent = await wake((_) async => noNextStep);

      expect(sent.facts, contains('"work": {'));
      expect(
        sent.offered,
        isNot(contains(GoalAgentToolNames.proposeGoalNextStep)),
      );
    });

    test('without a reader a wake carries no work section', () async {
      final sent = await wake(null);

      expect(sent.facts, isNot(contains('"work"')));
      expect(
        sent.offered,
        isNot(contains(GoalAgentToolNames.proposeGoalNextStep)),
      );
    });
  });

  group('the briefing language', () {
    late MockDomainLogger logger;

    Future<String?> factsWith({
      GoalJournalLanguageReader? reader,
      String? chosen,
    }) async {
      stubSpec();
      stubGlmResolution();
      _stubBadPrior(repository, agentId, now);
      logger = MockDomainLogger();
      workflow = GoalAgentWorkflow(
        domainLogger: logger,
        repository: repository,
        syncService: syncService,
        phaseA: GoalAgentPhaseA(
          repository: repository,
          syncService: syncService,
          signalReader: _FakeReader(),
        ),
        conversationRepository: conversationRepository,
        cloudInferenceRepository: cloudInferenceRepository,
        aiConfigRepository: aiConfigRepository,
        journalLanguageReader: reader,
      );
      String? sentFacts;
      conversationRepository.sendMessageDelegate =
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
            sentFacts ??= message;
            return const InferenceUsage(inputTokens: 10, outputTokens: 5);
          };
      await workflow.execute(
        agentIdentity: identity.copyWith(
          config: identity.config.copyWith(languageCode: chosen),
        ),
        runKey: 'run-language',
        triggerTokens: const {'goal-escalation:2026-08-11'},
        threadId: 'thread-language',
      );
      return sentFacts;
    }

    test('a goal nobody picked a language for is briefed in its journal '
        'language, read for this goal', () async {
      String? askedFor;
      final facts = await factsWith(
        reader: (id) async {
          askedFor = id;
          return 'de';
        },
      );

      expect(askedFor, agentId);
      expect(facts, contains('"language": "de (German)"'));
    });

    test('a language picked for the goal stands, without reading the '
        'journal', () async {
      var journalRead = false;
      final facts = await factsWith(
        chosen: 'fr',
        reader: (_) async {
          journalRead = true;
          return 'de';
        },
      );

      expect(facts, contains('"language": "fr (French)"'));
      expect(journalRead, isFalse);
    });

    test("without a language anywhere the model follows the user's own "
        'words, never a silent English', () async {
      final facts = await factsWith(reader: (_) async => null);

      expect(facts, contains(goalUnsetLanguageFactsLine));
    });

    test('a journal that cannot be read costs the wake only its fallback, is '
        'logged, and never fails the wake', () async {
      final facts = await factsWith(
        reader: (_) async => throw StateError('db gone'),
      );

      expect(facts, contains(goalUnsetLanguageFactsLine));
      verify(
        () => logger.error(
          LogDomain.agentWorkflow,
          any(that: isA<StateError>()),
          message: 'goal journal language unavailable for this wake',
          stackTrace: any(named: 'stackTrace', that: isNotNull),
        ),
      ).called(1);
    });
  });

  test('a goal holding a criterion this build cannot read pays for no '
      'inference: an automatic wake ends quietly and a chat turn fails for '
      'a device that can read it (ADR 0145)', () async {
    stubSpec(
      criteria: const GoalCriterion.allOf(
        criterionId: 'root',
        criteria: [
          GoalCriterion.unsupported(criterionId: 'from-a-newer-build'),
        ],
      ),
    );
    stubGlmResolution();
    var inferred = false;
    conversationRepository.sendMessageDelegate =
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
          inferred = true;
          return null;
        };

    final automatic = await run();
    final chat = await withClock(
      fixedClock,
      () => workflow.execute(
        agentIdentity: identity,
        runKey: 'run-chat',
        triggerTokens: const {},
        threadId: 'thread-chat',
        pendingUserMessage: 'How is it going?',
        chatMessageId: 'chat-1',
      ),
    );

    expect(automatic.success, isTrue);
    expect(chat.success, isFalse);
    expect(chat.error, contains('cannot read'));
    expect(inferred, isFalse);
    expect(upserts.whereType<AgentReportEntity>(), isEmpty);
  });

  group('a goal measured by its check-ins', () {
    const journal = GoalCriterion.checkInTime(
      criterionId: 'journal',
      window: GoalWindow.rollingDays(count: 7),
      aggregation: GoalAggregation.sum,
      targetMinutes: 70,
    );

    /// [count] stored summaries, one a day up to yesterday, each fingerprinted
    /// under [weight] — so a weight that differs from the goal's is stale.
    ///
    /// [chat] are user turns in the goal chat by message id; those in
    /// [chatSummarised] already have a current summary.
    List<GoalCheckInSource> stubJournal({
      required int count,
      required GoalCheckInWeight weight,
      int unsummarised = 0,
      int blocked = 0,
      Map<String, String> chat = const {},
      Set<String> chatSummarised = const {},
    }) {
      final sources = <GoalCheckInSource>[];
      final messages = <AgentDomainEntity>[];
      final chatAt = DateTime.utc(2026, 8, 9, 7);
      when(
        () => repository.getMessagesByKind(agentId, AgentMessageKind.user),
      ).thenAnswer(
        (_) async => [
          for (final id in chat.keys)
            AgentDomainEntity.agentMessage(
              id: id,
              agentId: agentId,
              threadId: id,
              kind: AgentMessageKind.user,
              createdAt: chatAt,
              vectorClock: null,
              metadata: const AgentMessageMetadata(),
              contentEntryId: '$id:payload',
            ) as AgentMessageEntity,
        ],
      );
      when(() => repository.getEntitiesByIds(any())).thenAnswer(
        (_) async => {
          for (final MapEntry(key: id, value: text) in chat.entries)
            '$id:payload': AgentDomainEntity.agentMessagePayload(
              id: '$id:payload',
              agentId: agentId,
              createdAt: chatAt,
              vectorClock: null,
              content: {'text': text},
            ),
        },
      );
      for (final id in chatSummarised) {
        messages.add(
          AgentDomainEntity.agentMessage(
            id: 'summary-$id',
            agentId: agentId,
            threadId: 'summary-$id',
            kind: AgentMessageKind.action,
            createdAt: chatAt,
            vectorClock: null,
            metadata: const AgentMessageMetadata(
              toolName: goalCheckInSummaryToolName,
            ),
            contentEntryId: 'summary-$id:payload',
          ),
        );
        when(() => repository.getEntity('summary-$id:payload')).thenAnswer(
          (_) async => AgentDomainEntity.agentMessagePayload(
            id: 'summary-$id:payload',
            agentId: agentId,
            createdAt: chatAt,
            vectorClock: null,
            content: <String, Object?>{
              'sourceEntryId': id,
              'recordedAt': chatAt.toIso8601String(),
              'whatHappened': 'Said in chat: the physio ruled out the ridge.',
              'sourceDigest': goalCheckInSourceDigest(
                chat[id]!,
                weight: weight,
              ),
            },
          ),
        );
      }
      for (var i = 0; i < count + unsummarised; i++) {
        final at = DateTime.utc(2026, 8, 8, 20).subtract(Duration(days: i));
        // The newest [blocked] check-ins failed to compact for substance
        // often enough that only new words would retry them.
        if (i < blocked) {
          final failureId = 'failure-$i';
          messages.add(
            AgentDomainEntity.agentMessage(
              id: failureId,
              agentId: agentId,
              threadId: failureId,
              kind: AgentMessageKind.action,
              createdAt: at,
              vectorClock: null,
              metadata: const AgentMessageMetadata(
                toolName: goalCheckInCompactionFailureToolName,
              ),
              contentEntryId: '$failureId:payload',
            ),
          );
          when(() => repository.getEntity('$failureId:payload')).thenAnswer(
            (_) async => AgentDomainEntity.agentMessagePayload(
              id: '$failureId:payload',
              agentId: agentId,
              createdAt: at,
              vectorClock: null,
              content: GoalCheckInCompactionFailure(
                sourceEntryId: 'entry-$i',
                sourceDigest: goalCheckInSourceDigest(
                  'Wrote about the ridge, day $i.',
                  weight: GoalCheckInWeight.substance,
                ),
                attempts: goalCheckInCompactionMaxAttempts,
                retryAfter: DateTime.utc(2026),
              ).toContent(),
            ),
          );
        }
        sources.add(
          GoalCheckInSource(
            entryId: 'entry-$i',
            recordedAt: at,
            text: 'Wrote about the ridge, day $i.',
          ),
        );
        if (i >= count) continue;
        final id = 'summary-$i';
        messages.add(
          AgentDomainEntity.agentMessage(
            id: id,
            agentId: agentId,
            threadId: id,
            kind: AgentMessageKind.action,
            createdAt: at,
            vectorClock: null,
            metadata: const AgentMessageMetadata(
              toolName: goalCheckInSummaryToolName,
            ),
            contentEntryId: '$id:payload',
          ),
        );
        when(() => repository.getEntity('$id:payload')).thenAnswer(
          (_) async => AgentDomainEntity.agentMessagePayload(
            id: '$id:payload',
            agentId: agentId,
            createdAt: at,
            vectorClock: null,
            content: <String, Object?>{
              'sourceEntryId': 'entry-$i',
              'recordedAt': at.toIso8601String(),
              'whatHappened': 'Weighed the north ridge, day $i.',
              'sourceDigest': goalCheckInSourceDigest(
                'Wrote about the ridge, day $i.',
                weight: weight,
              ),
            },
          ),
        );
      }
      when(
        () => repository.getEntitiesByAgentIdAndSubtype(
          agentId,
          type: any(named: 'type'),
          subtype: any(named: 'subtype'),
        ),
      ).thenAnswer((_) async => messages);
      return sources;
    }

    late List<(String, GoalCheckInWeight)> compacted;

    void wire(
      List<GoalCheckInSource> sources, {
      GoalCriterion criteria = journal,
      bool? checkInsAreSubstance,
    }) {
      stubSpec(criteria: criteria, checkInsAreSubstance: checkInsAreSubstance);
      stubGlmResolution();
      final compactor = MockGoalCheckInCompactor();
      compacted = [];
      when(
        () => compactor.compact(
          agentId: any(named: 'agentId'),
          entryId: any(named: 'entryId'),
          recordedAt: any(named: 'recordedAt'),
          transcript: any(named: 'transcript'),
          goalStatement: any(named: 'goalStatement'),
          model: any(named: 'model'),
          provider: any(named: 'provider'),
          weight: any(named: 'weight'),
        ),
      ).thenAnswer((invocation) async {
        compacted.add((
          invocation.namedArguments[#entryId] as String,
          invocation.namedArguments[#weight] as GoalCheckInWeight,
        ));
        return null;
      });
      workflow = GoalAgentWorkflow(
        domainLogger: MockDomainLogger(),
        repository: repository,
        syncService: syncService,
        phaseA: GoalAgentPhaseA(
          repository: repository,
          syncService: syncService,
          signalReader: _FakeReader(),
        ),
        conversationRepository: conversationRepository,
        cloudInferenceRepository: cloudInferenceRepository,
        aiConfigRepository: aiConfigRepository,
        checkInCompactor: compactor,
        checkInSourceReader: (_) async => sources,
      );
    }

    /// Records every message the wake sends, answering the first with
    /// [onFirst] (a report call, say) and the rest with nothing.
    List<String> converse({
      Future<void> Function(GoalAgentStrategy strategy)? onFirst,
    }) {
      final messages = <String>[];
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
              temperature = 0.7,
              strategy,
            }) async {
              messages.add(message);
              if (messages.length == 1) {
                await onFirst?.call(strategy! as GoalAgentStrategy);
              }
              return null;
            };
      return messages;
    }

    Future<void> report(
      GoalAgentStrategy strategy, {
      String reflection = '',
      List<String> cited = const [],
    }) => strategy.processToolCalls(
      toolCalls: [
        toolCall(GoalAgentToolNames.updateGoalReport, {
          'status': strategy.expectedStatus!.name,
          'oneLiner': 'The ridge is the question now.',
          'report': {
            'tldr': 'The question moved from whether to go to when.',
            'reflection': reflection,
            'reflectedCheckIns': cited,
            'currentPeriod': "Today's check-in is in.",
            'rollingWindow': 'Over the last 7 days.',
            'latestChange': '',
            'coverage': '',
            'nextActions': {'now': <Object>[], 'later': <Object>[]},
          },
        }),
      ],
      manager: conversationManager,
    );

    test(
      're-reads its check-ins for substance, newest first and at most '
      '$goalCheckInRecompactionsPerWake a wake — a new one is always read',
      () async {
        wire(
          stubJournal(
            count: 10,
            weight: GoalCheckInWeight.context,
            unsummarised: 1,
          ),
        );
        converse();

        await run();

        expect(compacted, [
          for (var i = 0; i < goalCheckInRecompactionsPerWake; i++)
            ('entry-$i', GoalCheckInWeight.substance),
          // The oldest source has no summary at all: never capped.
          ('entry-10', GoalCheckInWeight.substance),
        ]);
      },
    );

    test('a journal tracked by a habit tick is read for substance once the '
        'user says its check-ins are the goal (ADR 0151)', () async {
      wire(
        stubJournal(count: 2, weight: GoalCheckInWeight.context),
        criteria: const GoalCriterion.habit(
          criterionId: 'journal-habit',
          habitId: 'journal',
          window: GoalWindow.rollingDays(count: 7),
          targetCount: 7,
        ),
        checkInsAreSubstance: true,
      );
      converse();

      await run();

      expect(compacted, [
        ('entry-0', GoalCheckInWeight.substance),
        ('entry-1', GoalCheckInWeight.substance),
      ]);
    });

    test('and a check-in time goal the user says is not a journal keeps its '
        'summaries as commentary', () async {
      wire(
        stubJournal(count: 2, weight: GoalCheckInWeight.context),
        checkInsAreSubstance: false,
      );
      converse();

      await run();

      expect(compacted, isEmpty);
    });

    test('a check-in held back by its failure backoff does not spend the '
        'budget, so it cannot strand the history behind it', () async {
      wire(
        stubJournal(
          count: 12,
          weight: GoalCheckInWeight.context,
          blocked: 3,
        ),
      );
      converse();

      await run();

      expect(compacted, [
        for (var i = 3; i < 3 + goalCheckInRecompactionsPerWake; i++)
          ('entry-$i', GoalCheckInWeight.substance),
      ]);
    });

    test(
      'marks the check-ins the standing report never answered, requires '
      'the reflection to name one it answers, and records only what it '
      'answered among the new ones',
      () async {
        wire(stubJournal(count: 2, weight: GoalCheckInWeight.substance));
        final messages = converse(
          onFirst: (strategy) async {
            await report(strategy);
            // The empty reflection was refused in-conversation.
            expect(strategy.hasReport, isFalse);
            await report(strategy, reflection: 'You keep coming back to it.');
            // So was one that names none of the new check-ins.
            expect(strategy.hasReport, isFalse);
            await report(
              strategy,
              reflection: 'You keep coming back to it.',
              cited: ['entry-0'],
            );
          },
        );

        final result = await run();

        expect(result.success, isTrue);
        expect(compacted, isEmpty, reason: 'every summary is current');
        expect(messages.first, contains('"newCheckInsSinceLastReport": 2'));
        expect(
          messages.first,
          contains('"materialChangeSinceLastReport": true'),
        );
        expect(
          RegExp('"sinceLastReport": true').allMatches(messages.first),
          hasLength(2),
        );
        final written = upserts.whereType<AgentReportEntity>().single;
        expect(
          (written.provenance[GoalReportProvenanceKeys.sections]!
              as Map<String, Object?>)[GoalReportSectionKeys.reflection],
          'You keep coming back to it.',
        );
        // Yesterday's check-in went unanswered, so it is not recorded: the
        // next report is held to it.
        expect(
          written.provenance[GoalReportProvenanceKeys.checkInsReflected],
          [
            'entry-0:${goalCheckInSourceDigest('Wrote about the ridge, day 0.', weight: GoalCheckInWeight.substance)}',
          ],
        );
        expect(
          written.provenance[GoalReportProvenanceKeys.checkInsAnswered],
          ['2026-08-08T20:00:00.000Z'],
        );
      },
    );

    test(
      'a long chat turn is compacted into the history, shown as said in '
      'chat, and never counted as new — the chat already answered it',
      () async {
        const injury =
            'The physio says no steep routes for two weeks, so the ridge '
            'scout has to wait until the knee settles.';
        const answered =
            'We decided the seal rocks are worth a look as a halfway camp '
            'for the youngest chicks before winter.';
        wire(
          stubJournal(
            count: 0,
            weight: GoalCheckInWeight.substance,
            chat: {
              'chat-injury': injury,
              'chat-answered': answered,
              'chat-thanks': 'Thanks, that helps.',
            },
            chatSummarised: {'chat-answered'},
          ),
        );
        final messages = converse();

        await run();

        expect(compacted, [('chat-injury', GoalCheckInWeight.substance)]);
        expect(messages.first, contains('"via": "chat"'));
        // A chat turn with no summary is not repeated as a check-in in the
        // user's own words: the dialogue already carries it.
        expect(messages.first, isNot(contains('"ownWords"')));
        expect(messages.first, contains('the physio ruled out the ridge'));
        expect(messages.first, isNot(contains('sinceLastReport')));
        expect(messages.first, isNot(contains('newCheckInsSinceLastReport')));
      },
    );

    test(
      'marks nothing once the standing report recorded those check-ins',
      () async {
        wire(stubJournal(count: 2, weight: GoalCheckInWeight.substance));
        when(
          () => repository.getLatestReport(agentId, AgentReportScopes.current),
        ).thenAnswer(
          (_) async => makeTestReport(
            agentId: agentId,
            createdAt: now,
            provenance: {
              'periodKey': '2026-08-09',
              'specVersionId': '$agentId:spec-v1',
              GoalReportProvenanceKeys.checkInsReflected: [
                for (final day in [1, 0])
                  'entry-$day:${goalCheckInSourceDigest('Wrote about the ridge, day $day.', weight: GoalCheckInWeight.substance)}',
              ],
            },
          ),
        );
        final messages = converse();

        await run();

        expect(messages.first, isNot(contains('sinceLastReport')));
        expect(messages.first, contains('userVoice'));
      },
    );

    test(
      'a wake Phase A armed asks for the out-of-date report without '
      'claiming the user asked, and its retry gives the real reason',
      () async {
        wire(stubJournal(count: 1, weight: GoalCheckInWeight.substance));
        when(
          () => repository.getLatestReport(agentId, AgentReportScopes.current),
        ).thenAnswer(
          (_) async => makeTestReport(
            agentId: agentId,
            createdAt: now,
            // Today's report already exists: this wake is not the briefing.
            provenance: {
              'periodKey': '2026-08-09',
              'specVersionId': '$agentId:spec-v1',
              'trackStatus': GoalTrackStatus.insufficientData.name,
            },
          ),
        );
        final messages = converse();

        await run(
          triggerTokens: const {
            'goal-escalation:2026-08-09',
            goalReportRefreshTriggerToken,
          },
        );

        expect(messages.first, contains(goalAutomaticRefreshInstruction));
        expect(messages.first, isNot(contains('USER REQUESTED')));
        // With no register yet the status transitioned, and that is the
        // reason the retry gives — never an edit the user did not make.
        expect(messages, hasLength(2));
        expect(messages.last, goalStatusTransitionReportInstruction);
        expect(messages.last, isNot(contains('habit day')));
      },
    );

    group('a check-in the wake has no summary for', () {
      // What `stubJournal` gives entry-0: its words, and when it was made.
      const said = 'Wrote about the ridge, day 0.';
      final saidAt = DateTime.utc(2026, 8, 8, 20);

      Map<String, dynamic> factsOf(String message) {
        final start = message.indexOf('```json\n') + '```json\n'.length;
        return jsonDecode(
          message.substring(start, message.indexOf('\n```', start)),
        ) as Map<String, dynamic>;
      }

      Map<String, dynamic> voiceOf(String message) =>
          factsOf(message)['userVoice'] as Map<String, dynamic>;

      test('reaches the agent as it was said when its compaction produced '
          'nothing, marked as new to the report', () async {
        wire(
          stubJournal(
            count: 0,
            weight: GoalCheckInWeight.context,
            unsummarised: 1,
          ),
          checkInsAreSubstance: false,
        );
        final messages = converse();

        await run();

        // The compaction ran and came back with nothing, as a failed one
        // does: before, that left the agent a count and no words.
        expect(compacted, [('entry-0', GoalCheckInWeight.context)]);
        final voice = voiceOf(messages.first);
        expect(voice['history'], {
          'checkIns': 1,
          'firstLocalDay': saidAt.toLocal().toIso8601String().substring(0, 10),
          'lastLocalDay': saidAt.toLocal().toIso8601String().substring(0, 10),
        });
        expect(voice['entries'], [
          {
            'recordedAtLocal': saidAt.toLocal().toIso8601String(),
            'sourceEntryId': 'entry-0',
            'ownWords': said,
            'sinceLastReport': true,
          },
        ]);
        expect(
          voice['interpretationPolicy'],
          goalUserVoiceInterpretationPolicy,
        );
        expect(
          (factsOf(messages.first)['reporting']
              as Map<String, dynamic>)['newCheckInsSinceLastReport'],
          1,
        );
      });

      test('is still carried once its failures stop any further '
          'compaction', () async {
        wire(
          stubJournal(
            count: 0,
            weight: GoalCheckInWeight.substance,
            unsummarised: 1,
            blocked: 1,
          ),
        );
        final messages = converse();

        await run();

        expect(compacted, isEmpty, reason: 'blocked after its failures');
        expect(
          (voiceOf(messages.first)['entries'] as List).single,
          containsPair('ownWords', said),
        );
      });

      test('is read on a chat turn, which compacts nothing', () async {
        wire(
          stubJournal(
            count: 0,
            weight: GoalCheckInWeight.context,
            unsummarised: 1,
          ),
          checkInsAreSubstance: false,
        );
        final messages = converse(
          onFirst: (strategy) => strategy.processToolCalls(
            toolCalls: [
              toolCall(GoalAgentToolNames.replyToUser, {
                'message': 'You wrote about the ridge yesterday.',
              }),
            ],
            manager: conversationManager,
          ),
        );

        final result = await withClock(
          fixedClock,
          () => workflow.execute(
            agentIdentity: identity,
            runKey: 'run-chat-own-words',
            triggerTokens: const {},
            threadId: 'thread-chat-own-words',
            pendingUserMessage: 'What did I say yesterday?',
            chatMessageId: 'chat-own-words',
          ),
        );

        expect(result.success, isTrue, reason: result.error);
        expect(compacted, isEmpty);
        // Shown, and not held against a report a chat turn does not owe.
        expect(voiceOf(messages.first)['entries'], [
          {
            'recordedAtLocal': saidAt.toLocal().toIso8601String(),
            'sourceEntryId': 'entry-0',
            'ownWords': said,
          },
        ]);
      });

      test('sits beside a summarised one, each shown once', () async {
        wire(
          stubJournal(
            count: 1,
            weight: GoalCheckInWeight.context,
            unsummarised: 1,
          ),
          checkInsAreSubstance: false,
        );
        final messages = converse();

        await run();

        // Oldest first: entry-1 has no summary, entry-0 has one.
        expect(
          [
            for (final entry in voiceOf(messages.first)['entries'] as List)
              (entry as Map<String, dynamic>)..remove('recordedAtLocal'),
          ],
          [
            {
              'sourceEntryId': 'entry-1',
              'ownWords': 'Wrote about the ridge, day 1.',
              'sinceLastReport': true,
            },
            {
              'sourceEntryId': 'entry-0',
              'whatHappened': 'Weighed the north ridge, day 0.',
              'sinceLastReport': true,
            },
          ],
        );
        // The summarised one is not repeated in its own words.
        expect(messages.first, isNot(contains(said)));
      });

      test('answered by a report, is recorded under the key its summary '
          'will carry — so the summary landing later is not new', () async {
        wire(
          stubJournal(
            count: 0,
            weight: GoalCheckInWeight.substance,
            unsummarised: 1,
          ),
        );
        converse(
          onFirst: (strategy) => report(
            strategy,
            reflection: 'You wrote about the ridge.',
            cited: ['entry-0'],
          ),
        );

        final result = await run();

        expect(result.success, isTrue, reason: result.error);
        final written = upserts.whereType<AgentReportEntity>().single;
        expect(
          written.provenance[GoalReportProvenanceKeys.checkInsReflected],
          [
            'entry-0:${goalCheckInSourceDigest(said, weight: GoalCheckInWeight.substance)}',
          ],
        );
        expect(
          written.provenance[GoalReportProvenanceKeys.checkInsAnswered],
          [saidAt.toIso8601String()],
        );
      });

      test(
        'a recording with no transcript yet is named as one the agent '
        'cannot read — not compacted, not quoted, not counted as said',
        () async {
          final recordedAt = DateTime.utc(2026, 8, 9, 9);
          wire(
            [
              GoalCheckInSource(
                entryId: 'audio-unread',
                recordedAt: recordedAt,
                text: '',
              ),
            ],
            checkInsAreSubstance: false,
          );
          final messages = converse();

          await run();

          expect(compacted, isEmpty);
          expect(voiceOf(messages.first), {
            'history': {
              'checkIns': 0,
              'recordingsWithoutTranscript': {
                'count': 1,
                'lastRecordedAtLocal': recordedAt.toLocal().toIso8601String(),
              },
            },
            'entries': <Object?>[],
            'interpretationPolicy': goalUserVoiceInterpretationPolicy,
          });
          expect(
            factsOf(messages.first)['reporting'] as Map<String, dynamic>,
            isNot(contains('newCheckInsSinceLastReport')),
          );
        },
      );

      test(
        'and a goal nobody checked in on carries no user voice at all',
        () async {
          wire(const [], checkInsAreSubstance: false);
          final messages = converse();

          await run();

          expect(factsOf(messages.first), isNot(contains('userVoice')));
        },
      );
    });
  });

  group("the agent's own question (ADR 0146)", () {
    const journal = GoalCriterion.checkInTime(
      criterionId: 'journal',
      window: GoalWindow.rollingDays(count: 7),
      aggregation: GoalAggregation.sum,
      targetMinutes: 70,
    );

    /// One summarised check-in the standing report has never seen.
    void stubNewCheckIn() {
      final at = DateTime.utc(2026, 8, 8, 20);
      when(
        () => repository.getEntitiesByAgentIdAndSubtype(
          agentId,
          type: any(named: 'type'),
          subtype: any(named: 'subtype'),
        ),
      ).thenAnswer(
        (_) async => [
          AgentDomainEntity.agentMessage(
            id: 'summary-0',
            agentId: agentId,
            threadId: 'summary-0',
            kind: AgentMessageKind.action,
            createdAt: at,
            vectorClock: null,
            metadata: const AgentMessageMetadata(
              toolName: goalCheckInSummaryToolName,
            ),
            contentEntryId: 'summary-0:payload',
          ),
        ],
      );
      when(() => repository.getEntity('summary-0:payload')).thenAnswer(
        (_) async => AgentDomainEntity.agentMessagePayload(
          id: 'summary-0:payload',
          agentId: agentId,
          createdAt: at,
          vectorClock: null,
          content: <String, Object?>{
            'sourceEntryId': 'entry-0',
            'recordedAt': at.toIso8601String(),
            'whatHappened': 'Decided to scout the north ridge on Saturday.',
            'sourceDigest': goalCheckInSourceDigest(
              'Scout the ridge Saturday.',
              weight: GoalCheckInWeight.substance,
            ),
          },
        ),
      );
    }

    void wireJournal({GoalSignalWindow signals = const GoalSignalWindow()}) {
      stubSpec(criteria: journal);
      stubGlmResolution();
      final compactor = MockGoalCheckInCompactor();
      workflow = GoalAgentWorkflow(
        domainLogger: MockDomainLogger(),
        repository: repository,
        syncService: syncService,
        phaseA: GoalAgentPhaseA(
          repository: repository,
          syncService: syncService,
          signalReader: _FakeReader(signals),
        ),
        conversationRepository: conversationRepository,
        cloudInferenceRepository: cloudInferenceRepository,
        aiConfigRepository: aiConfigRepository,
        checkInCompactor: compactor,
        checkInSourceReader: (_) async => [
          GoalCheckInSource(
            entryId: 'entry-0',
            recordedAt: DateTime.utc(2026, 8, 8, 20),
            text: 'Scout the ridge Saturday.',
          ),
        ],
        messages: AppLocalizationsEn.new,
      );
    }

    GoalNudgeEntity questionNudge({
      String id = 'question-banner',
      bool question = true,
    }) => AgentDomainEntity.goalNudge(
      id: id,
      agentId: agentId,
      status: NudgeStatus.active,
      brief: const NudgeBrief(
        headline: 'A question about your week',
        tone: NudgeTone.encourage,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'digest',
      createdAt: now.subtract(const Duration(hours: 2)),
      updatedAt: now.subtract(const Duration(hours: 2)),
      activatedAt: now.subtract(const Duration(hours: 2)),
      staleAt: now.add(const Duration(hours: 70)),
      vectorClock: null,
      provenance: {
        'specVersionId': '$agentId:spec-v1',
        if (question) goalNudgeTriggerKey: goalNudgeQuestionTrigger,
      },
    ) as GoalNudgeEntity;

    void stubNudges(List<GoalNudgeEntity> nudges) => when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer((_) async => nudges);

    /// Answers the first turn with [onFirst] and records the tools offered.
    List<List<String>> converseWith(
      Future<void> Function(GoalAgentStrategy strategy)? onFirst,
    ) {
      final offered = <List<String>>[];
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
              temperature = 0.7,
              strategy,
            }) async {
              offered.add([for (final tool in tools!) tool.function.name]);
              if (offered.length == 1) {
                await onFirst?.call(strategy! as GoalAgentStrategy);
              }
              return null;
            };
      return offered;
    }

    test(
      'after something new was said, the wake may ask once: the question '
      "lands in the chat as the agent's own, and its banner points at it",
      () async {
        wireJournal();
        stubNewCheckIn();
        final offered = converseWith(
          (strategy) => strategy.processToolCalls(
            toolCalls: [
              toolCall(GoalAgentToolNames.askGoalQuestion, {
                'question': 'Did you get to scout the ridge on Saturday?',
                'banner': {
                  'headline': 'Did you make the ridge?',
                  'tone': 'encourage',
                  'animation': 'steady',
                },
              }),
            ],
            manager: conversationManager,
          ),
        );

        final result = await run();

        expect(result.success, isTrue);
        expect(offered.first, contains(GoalAgentToolNames.askGoalQuestion));
        final question = upserts.whereType<AgentMessageEntity>().singleWhere(
          (m) => isGoalQuestionOperationId(m.metadata.operationId),
        );
        expect(
          question.metadata.toolName,
          AgentConversationToolNames.replyToUser,
        );
        final banner = upserts.whereType<GoalNudgeEntity>().single;
        expect(isGoalQuestionNudge(banner), isTrue);
        expect(banner.provenance[goalNudgeQuestionMessageKey], question.id);
        // The app's words, never the model's: it is seen outside the goal.
        expect(banner.brief.headline, 'Your coach has a question');
        expect(banner.brief.cta, 'Answer in chat');
      },
    );

    test('a question still waiting for its answer keeps the tool off the '
        'wire — no second question', () async {
      wireJournal();
      stubNewCheckIn();
      when(
        () => repository.getMessagesByKindAndToolName(
          agentId,
          AgentMessageKind.action,
          AgentConversationToolNames.replyToUser,
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => [
          AgentDomainEntity.agentMessage(
            id: 'earlier-question',
            agentId: agentId,
            threadId: 't',
            kind: AgentMessageKind.action,
            createdAt: now.subtract(const Duration(days: 2)),
            vectorClock: null,
            contentEntryId: 'earlier-question:payload',
            metadata: AgentMessageMetadata(
              toolName: AgentConversationToolNames.replyToUser,
              operationId: goalQuestionOperationId('earlier-run'),
            ),
          ) as AgentMessageEntity,
        ],
      );
      final offered = converseWith(null);

      await run();

      expect(
        offered.first,
        isNot(contains(GoalAgentToolNames.askGoalQuestion)),
      );
    });

    test('a question banner outlives a status that permits no banner, and '
        'retires once the user answers in the chat', () async {
      // Twelve minutes a day: on track, a status that permits no banner.
      wireJournal(
        signals: GoalSignalWindow(
          checkInDailyMinutes: {
            for (var day = 3; day <= 9; day++) DateTime.utc(2026, 8, day): 12,
          },
        ),
      );
      stubNewCheckIn();
      stubNudges([
        questionNudge(),
        questionNudge(id: 'status-banner', question: false),
      ]);
      converseWith(null);

      await run();

      // The sweep ran — the status banner is retired — and passed the
      // question's banner by.
      expect(
        [
          for (final n in upserts.whereType<GoalNudgeEntity>())
            if (n.status == NudgeStatus.retired) n.id,
        ],
        ['status-banner'],
      );

      upserts.clear();
      // The automatic wake spent its two calls (turn and forced report);
      // the chat turn may make two more, and replies only on its first.
      var chatCalls = 0;
      conversationRepository
        ..maxDelegateCalls = 4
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
              if (++chatCalls > 1) return null;
              await (strategy! as GoalAgentStrategy).processToolCalls(
                toolCalls: [
                  toolCall(GoalAgentToolNames.replyToUser, {
                    'message': 'Glad you went.',
                  }),
                ],
                manager: conversationManager,
              );
              return null;
            };
      final answered = await withClock(
        fixedClock,
        () => workflow.execute(
          agentIdentity: identity,
          runKey: 'run-answer',
          triggerTokens: const {},
          threadId: 'thread-answer',
          pendingUserMessage: 'Yes, scouted it — the wind gap is real.',
          chatMessageId: 'chat-answer',
        ),
      );

      expect(answered.success, isTrue, reason: answered.error);
      final retired = upserts.whereType<GoalNudgeEntity>().singleWhere(
        (n) => n.id == 'question-banner',
      );
      expect(retired.status, NudgeStatus.retired);
      expect(retired.provenance['retireReason'], 'answered in chat');
    });
  });

  group('hierarchical user voice', () {
    /// Two years of stored summaries, three a week, all with live sources.
    List<GoalCheckInSource> stubTwoYearsOfCheckIns() {
      final sources = <GoalCheckInSource>[];
      final messages = <AgentDomainEntity>[];
      final start = DateTime.utc(2024, 8, 12, 9);
      for (var i = 0; i < 300; i++) {
        final at = start.add(Duration(days: (i ~/ 3) * 7 + (i % 3) * 2));
        if (!at.isBefore(now)) break;
        final id = 'summary-$i';
        sources.add(
          GoalCheckInSource(entryId: 'audio-$i', recordedAt: at, text: 'w $i'),
        );
        messages.add(
          AgentDomainEntity.agentMessage(
            id: id,
            agentId: agentId,
            threadId: id,
            kind: AgentMessageKind.action,
            createdAt: at,
            vectorClock: null,
            metadata: const AgentMessageMetadata(
              toolName: goalCheckInSummaryToolName,
            ),
            contentEntryId: '$id:payload',
          ),
        );
        when(() => repository.getEntity('$id:payload')).thenAnswer(
          (_) async => AgentDomainEntity.agentMessagePayload(
            id: '$id:payload',
            agentId: agentId,
            createdAt: at,
            vectorClock: null,
            content: <String, Object?>{
              'sourceEntryId': 'audio-$i',
              'recordedAt': at.toIso8601String(),
              'whatHappened': 'Walked the perimeter loop, check-in $i.',
              'committedTo': 'Loop again tomorrow, check-in $i.',
              'sourceDigest': goalCheckInSourceDigest('w $i'),
            },
          ),
        );
      }
      when(
        () => repository.getEntitiesByAgentIdAndSubtype(
          agentId,
          type: any(named: 'type'),
          subtype: any(named: 'subtype'),
        ),
      ).thenAnswer((_) async => messages);
      return sources;
    }

    var liveCheckIns = 0;
    // What the wake asked of the observation digests, and what it was given.
    bool? observationInference;
    String? observationSystemMessage;
    List<ObservationEvidence>? observationCheckIns;
    const julyDigest = (
      month: '2026-07',
      notes: 6,
      text: 'July: evening walks held; mornings kept slipping.',
    );
    Future<String?> runWake({
      required MockGoalCheckInDigestService digestService,
      String? pendingUserMessage,
    }) async {
      observationInference = null;
      observationSystemMessage = null;
      observationCheckIns = null;
      final observationDigests = MockObservationDigestService();
      when(
        () => observationDigests.digests(
          agentId: agentId,
          recalled: any(named: 'recalled'),
          shownVerbatim: any(named: 'shownVerbatim'),
          subject: any(named: 'subject'),
          systemMessage: any(named: 'systemMessage'),
          model: 'glm-5.2',
          provider: any(named: 'provider'),
          allowInference: any(named: 'allowInference'),
          checkIns: any(named: 'checkIns'),
        ),
      ).thenAnswer((invocation) async {
        observationCheckIns =
            invocation.namedArguments[#checkIns] as List<ObservationEvidence>;
        observationInference =
            invocation.namedArguments[#allowInference] as bool;
        observationSystemMessage =
            invocation.namedArguments[#systemMessage] as String;
        return (shown: [julyDigest], monthsNotShown: ['2026-03', '2026-02']);
      });
      when(() => digestService.observationDigests).thenReturn(
        observationDigests,
      );
      stubSpec();
      stubGlmResolution();
      _stubBadPrior(repository, agentId, now);
      final compactor = MockGoalCheckInCompactor();
      final sources = stubTwoYearsOfCheckIns();
      liveCheckIns = sources.length;
      workflow = GoalAgentWorkflow(
        domainLogger: MockDomainLogger(),
        repository: repository,
        syncService: syncService,
        phaseA: GoalAgentPhaseA(
          repository: repository,
          syncService: syncService,
          signalReader: _FakeReader(),
        ),
        conversationRepository: conversationRepository,
        cloudInferenceRepository: cloudInferenceRepository,
        aiConfigRepository: aiConfigRepository,
        checkInCompactor: compactor,
        checkInSourceReader: (agentId) async => sources,
        checkInDigestService: digestService,
      );
      String? sentFacts;
      conversationRepository.sendMessageDelegate =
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
            sentFacts ??= message;
            return const InferenceUsage(inputTokens: 10, outputTokens: 5);
          };
      await workflow.execute(
        agentIdentity: identity,
        runKey: 'run-hierarchical',
        triggerTokens: pendingUserMessage == null
            ? const {'goal-escalation:2026-08-11'}
            : const {},
        threadId: 'thread-hierarchical',
        pendingUserMessage: pendingUserMessage,
        chatMessageId: pendingUserMessage == null ? null : 'chat-source',
      );
      return sentFacts;
    }

    test('an automatic wake carries digests of the older spans and the '
        'recent tail verbatim', () async {
      final digestService = MockGoalCheckInDigestService();
      final writer = _RecordingDigestWriter();
      bool? allowInference;
      when(
        () => digestService.forWake(
          agentId: any(named: 'agentId'),
          goalStatement: any(named: 'goalStatement'),
          model: any(named: 'model'),
          provider: any(named: 'provider'),
          allowInference: any(named: 'allowInference'),
        ),
      ).thenAnswer((invocation) {
        allowInference = invocation.namedArguments[#allowInference] as bool;
        return writer;
      });

      final facts = await runWake(digestService: digestService);

      expect(facts, isNotNull);
      // A scheduled wake may write digests, and it asks with the goal's own
      // model — the same wake that compacts check-ins.
      expect(allowInference, isTrue);
      // Its own older notes come in as month digests, written on the same
      // wakes, under the goal's weight.
      expect(observationInference, isTrue);
      expect(
        observationSystemMessage,
        goalObservationDigestSystemMessage(GoalCheckInWeight.context),
      );
      // And against the person's own words, which is what checks them.
      expect(observationCheckIns, isNotEmpty);
      expect(facts, contains('"observationDigests"'));
      expect(facts, contains(julyDigest.text));
      // And the months it has no room for, so it knows to recall them.
      expect(facts, contains('"observationDigestsNotShown"'));
      expect(facts, contains('"firstMonth": "2026-02"'));
      verify(
        () => digestService.forWake(
          agentId: agentId,
          goalStatement: any(named: 'goalStatement'),
          model: 'glm-5.2',
          provider: any(named: 'provider'),
          allowInference: true,
        ),
      ).called(1);
      // Older spans reach FACTS as digests, oldest first, and the most
      // recent check-in stays verbatim with its commitment.
      expect(writer.requests, isNotEmpty);
      expect(writer.requests.first.layer, GoalCheckInDigestLayer.year);
      expect(facts, contains('"kind": "digest"'));
      expect(facts, contains('digest of ${writer.requests.first.periodLabel}'));
      final newest = 'check-in ${liveCheckIns - 1}.';
      expect(facts, contains('Walked the perimeter loop, $newest'));
      expect(facts, contains('Loop again tomorrow, $newest'));
      expect(
        facts,
        isNot(contains('Walked the perimeter loop, check-in 0.')),
        reason: 'the oldest check-in is digested, not verbatim',
      );
      // Every folded check-in is in exactly one span; nothing is dropped.
      final folded = writer.requests.fold<int>(
        0,
        (n, r) => n + r.checkIns.length,
      );
      final verbatim = RegExp('"whatHappened"').allMatches(facts!).length;
      expect(folded + verbatim, liveCheckIns);
    });

    test('an interactive turn reads digests but must not write them', () async {
      final digestService = MockGoalCheckInDigestService();
      bool? allowInference;
      when(
        () => digestService.forWake(
          agentId: any(named: 'agentId'),
          goalStatement: any(named: 'goalStatement'),
          model: any(named: 'model'),
          provider: any(named: 'provider'),
          allowInference: any(named: 'allowInference'),
        ),
      ).thenAnswer((invocation) {
        allowInference = invocation.namedArguments[#allowInference] as bool;
        return _RecordingDigestWriter();
      });
      final facts = await runWake(
        digestService: digestService,
        pendingUserMessage: 'How am I doing?',
      );

      expect(allowInference, isFalse);
      // The month digests too: read, never written, on a turn.
      expect(observationInference, isFalse);
      expect(facts, contains(julyDigest.text));
    });

    test('a failing digest layer falls back to the truncating tail', () async {
      final digestService = MockGoalCheckInDigestService();
      when(
        () => digestService.forWake(
          agentId: any(named: 'agentId'),
          goalStatement: any(named: 'goalStatement'),
          model: any(named: 'model'),
          provider: any(named: 'provider'),
          allowInference: any(named: 'allowInference'),
        ),
      ).thenReturn(_ThrowingDigestWriter());

      final facts = await runWake(digestService: digestService);

      expect(facts, isNotNull);
      expect(facts, contains('userVoice'));
      expect(facts, isNot(contains('"kind": "digest"')));
      // The newest check-in is still there: the wake lost the digests, not
      // its user voice.
      expect(facts, contains('"whatHappened"'));
    });
  });

  test(
    'interactive chat reads stored check-ins without running compaction',
    () async {
      stubSpec();
      stubGlmResolution();
      _stubBadPrior(repository, agentId, now);
      final compactor = MockGoalCheckInCompactor();
      workflow = GoalAgentWorkflow(
        domainLogger: MockDomainLogger(),
        repository: repository,
        syncService: syncService,
        phaseA: GoalAgentPhaseA(
          repository: repository,
          syncService: syncService,
          signalReader: _FakeReader(),
        ),
        conversationRepository: conversationRepository,
        cloudInferenceRepository: cloudInferenceRepository,
        aiConfigRepository: aiConfigRepository,
        checkInCompactor: compactor,
        checkInSourceReader: (_) async => [
          GoalCheckInSource(
            entryId: 'audio-new',
            recordedAt: now,
            text: 'This transcript still needs compaction.',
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
            temperature = 0.7,
            strategy,
          }) async {
            await (strategy! as GoalAgentStrategy).processToolCalls(
              toolCalls: [
                toolCall(GoalAgentToolNames.replyToUser, {
                  'message': 'The current numbers are in the report.',
                }),
              ],
              manager: conversationManager,
            );
            return null;
          };

      final result = await workflow.execute(
        agentIdentity: identity,
        runKey: 'interactive-with-check-in',
        triggerTokens: const {},
        threadId: 'interactive-with-check-in',
        pendingUserMessage: 'How am I doing?',
        chatMessageId: 'chat-source',
      );

      expect(result.success, isTrue);
      verifyNever(
        () => compactor.compact(
          agentId: any(named: 'agentId'),
          entryId: any(named: 'entryId'),
          recordedAt: any(named: 'recordedAt'),
          transcript: any(named: 'transcript'),
          goalStatement: any(named: 'goalStatement'),
          model: any(named: 'model'),
          provider: any(named: 'provider'),
        ),
      );
    },
  );

  test(
    'a durable terminal compaction failure prevents another billed retry',
    () async {
      stubSpec();
      stubGlmResolution();
      _stubBadPrior(repository, agentId, now);
      final compactor = MockGoalCheckInCompactor();
      const transcript = 'The provider could not compact these words.';
      final failureId = goalCheckInCompactionFailureId(agentId, 'audio-failed');
      when(
        () => repository.getEntitiesByAgentIdAndSubtype(
          agentId,
          type: any(named: 'type'),
          subtype: any(named: 'subtype'),
        ),
      ).thenAnswer(
        (_) async => [
          AgentDomainEntity.agentMessage(
            id: failureId,
            agentId: agentId,
            threadId: failureId,
            kind: AgentMessageKind.action,
            createdAt: now,
            vectorClock: null,
            metadata: const AgentMessageMetadata(
              toolName: goalCheckInCompactionFailureToolName,
            ),
            contentEntryId: '$failureId:payload',
          ),
        ],
      );
      when(() => repository.getEntity('$failureId:payload')).thenAnswer(
        (_) async => AgentDomainEntity.agentMessagePayload(
          id: '$failureId:payload',
          agentId: agentId,
          createdAt: now,
          vectorClock: null,
          content: GoalCheckInCompactionFailure(
            sourceEntryId: 'audio-failed',
            sourceDigest: goalCheckInSourceDigest(transcript),
            attempts: goalCheckInCompactionMaxAttempts,
            retryAfter: now.subtract(const Duration(days: 1)),
          ).toContent(),
        ),
      );
      workflow = GoalAgentWorkflow(
        domainLogger: MockDomainLogger(),
        repository: repository,
        syncService: syncService,
        phaseA: GoalAgentPhaseA(
          repository: repository,
          syncService: syncService,
          signalReader: _FakeReader(),
        ),
        conversationRepository: conversationRepository,
        cloudInferenceRepository: cloudInferenceRepository,
        aiConfigRepository: aiConfigRepository,
        checkInCompactor: compactor,
        checkInSourceReader: (_) async => [
          GoalCheckInSource(
            entryId: 'audio-failed',
            recordedAt: now,
            text: transcript,
          ),
        ],
      );
      conversationRepository.sendMessageDelegate = ({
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

      expect(result.success, isTrue);
      verify(
        () => repository.getEntitiesByAgentIdAndSubtype(
          agentId,
          type: any(named: 'type'),
          subtype: any(named: 'subtype'),
        ),
      ).called(1);
      verifyNever(
        () => compactor.compact(
          agentId: any(named: 'agentId'),
          entryId: any(named: 'entryId'),
          recordedAt: any(named: 'recordedAt'),
          transcript: any(named: 'transcript'),
          goalStatement: any(named: 'goalStatement'),
          model: any(named: 'model'),
          provider: any(named: 'provider'),
        ),
      );
    },
  );

  test('a check-in whose words changed is recompacted, and a deleted one '
      'stops reaching the agent', () async {
    stubSpec();
    stubGlmResolution();
    _stubBadPrior(repository, agentId, now);

    final compactor = MockGoalCheckInCompactor();
    final compacted = <String>[];
    when(
      () => compactor.compact(
        agentId: any(named: 'agentId'),
        entryId: any(named: 'entryId'),
        recordedAt: any(named: 'recordedAt'),
        transcript: any(named: 'transcript'),
        goalStatement: any(named: 'goalStatement'),
        model: any(named: 'model'),
        provider: any(named: 'provider'),
      ),
    ).thenAnswer((invocation) async {
      compacted.add(invocation.namedArguments[#entryId] as String);
      return null;
    });

    AgentDomainEntity summaryMessage(String id, String entryId) =>
        AgentDomainEntity.agentMessage(
          id: id,
          agentId: agentId,
          threadId: id,
          kind: AgentMessageKind.action,
          createdAt: DateTime.utc(2026, 8, 10, 9),
          vectorClock: null,
          metadata: const AgentMessageMetadata(
            toolName: goalCheckInSummaryToolName,
          ),
          contentEntryId: '$id:payload',
        );

    when(
      () => repository.getEntitiesByAgentIdAndSubtype(
        agentId,
        type: any(named: 'type'),
        subtype: any(named: 'subtype'),
      ),
    ).thenAnswer(
      (_) async => [
        summaryMessage('summary-edited', 'audio-edited'),
        summaryMessage('summary-gone', 'audio-gone'),
      ],
    );
    Future<AgentDomainEntity?> payload(
      String id,
      String entryId,
      String text,
    ) async => AgentDomainEntity.agentMessagePayload(
      id: '$id:payload',
      agentId: agentId,
      createdAt: DateTime.utc(2026, 8, 10, 9),
      vectorClock: null,
      content: <String, Object?>{
        'sourceEntryId': entryId,
        'recordedAt': '2026-08-10T09:00:00.000Z',
        'whatHappened': 'Old reading of $entryId.',
        'sourceDigest': goalCheckInSourceDigest(text),
        // A malformed optional slot from a peer on another build: it must
        // be ignored, not throw away every summary in this wake.
        'committedTo': 42,
      },
    );
    when(
      () => repository.getEntity('summary-edited:payload'),
    ).thenAnswer(
      (_) => payload('summary-edited', 'audio-edited', 'the OLD words'),
    );
    when(
      () => repository.getEntity('summary-gone:payload'),
    ).thenAnswer((_) => payload('summary-gone', 'audio-gone', 'deleted words'));

    workflow = GoalAgentWorkflow(
      domainLogger: MockDomainLogger(),
      repository: repository,
      syncService: syncService,
      phaseA: GoalAgentPhaseA(
        repository: repository,
        syncService: syncService,
        signalReader: _FakeReader(),
      ),
      conversationRepository: conversationRepository,
      cloudInferenceRepository: cloudInferenceRepository,
      aiConfigRepository: aiConfigRepository,
      checkInCompactor: compactor,
      // `audio-gone` is no longer linked — deleted or unlinked by the user.
      checkInSourceReader: (agentId) async => [
        GoalCheckInSource(
          entryId: 'audio-edited',
          recordedAt: DateTime.utc(2026, 8, 10, 9),
          text: 'the NEW words after a re-transcription',
        ),
      ],
    );

    String? sentFacts;
    conversationRepository.sendMessageDelegate =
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
          sentFacts ??= message;
          return const InferenceUsage(inputTokens: 10, outputTokens: 5);
        };

    await workflow.execute(
      agentIdentity: identity,
      runKey: 'run-reconcile',
      triggerTokens: const {'goal-escalation:2026-08-11'},
      threadId: 'thread-reconcile',
    );

    // Changed words are distilled again rather than left standing.
    expect(compacted, ['audio-edited']);
    // And the summary of a check-in the user removed no longer reaches the
    // agent — the timeline already hides it, and the two must not disagree.
    expect(sentFacts, isNot(contains('Old reading of audio-gone.')));
  });

  test('a full wake persists FACTS, report + head, the new ad, and token '
      'usage — all attributed to glm-5.2', () async {
    stubSpec();
    stubGlmResolution();
    workflow = _offTrackWorkflow(
      repository,
      syncService,
      conversationRepository,
      cloudInferenceRepository,
      aiConfigRepository,
    );
    _stubBadPrior(repository, agentId, now);
    conversationRepository.sendMessageDelegate =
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
          expect(model, 'glm-5.2');
          expect(provider.id, 'melious-provider');
          expect(temperature, 0);
          expect(message, startsWith('FACTS (deterministic'));
          // A scheduled wake has no message waiting, so the reply tool —
          // whose output persistence would discard — is withheld; with no
          // new check-in there is nothing to ask about either (ADR 0146),
          // and with no tasks read no next step to propose (ADR 0194), nor,
          // with no habit days read, a check-off (ADR 0201).
          expect(tools, hasLength(goalAgentTools.length - 4));
          expect(
            [for (final tool in tools!) tool.function.name],
            isNot(
              anyOf(
                contains(GoalAgentToolNames.replyToUser),
                contains(GoalAgentToolNames.askGoalQuestion),
                contains(GoalAgentToolNames.proposeGoalHabitDone),
              ),
            ),
          );
          await (strategy! as GoalAgentStrategy).processToolCalls(
            toolCalls: [
              toolCall(GoalAgentToolNames.updateGoalReport, {
                'status': 'offTrack',
                'oneLiner': 'Averaging 6k of 10k steps.',
                'tldr': 'The rolling week slid well under target.',
              }, id: 'call-a'),
              toolCall(GoalAgentToolNames.createGoalAd, {
                'headline': 'Your pedometer misses you.',
                'tone': 'nudge',
                'animation': 'steady',
                'accent': 'tide',
              }, id: 'call-b'),
            ],
            manager: conversationManager,
          );
          return const InferenceUsage(inputTokens: 900, outputTokens: 120);
        };

    final result = await run();
    expect(result.success, isTrue);
    // Consumption attribution is gated on the capture+attribution pair
    // being registered (not in this test process): the workflow must pass
    // null owners rather than attribute an unmeasured wake.
    expect(conversationRepository.lastConsumptionAgentId, isNull);

    final contextMessages = upserts.whereType<AgentMessageEntity>().where(
      (m) => m.kind == AgentMessageKind.system,
    );
    expect(
      contextMessages,
      hasLength(1),
      reason: 'the FACTS blob is inspectable but not user-authored',
    );

    final report = upserts.whereType<AgentReportEntity>().single;
    expect(report.tldr, 'The rolling week slid well under target.');
    expect(report.provenance['trackStatus'], 'offTrack');
    final head = upserts.whereType<AgentReportHeadEntity>().single;
    expect(head.reportId, report.id);

    final nudge = upserts.whereType<GoalNudgeEntity>().single;
    expect(nudge.status, NudgeStatus.active);
    expect(nudge.brief.headline, 'Your pedometer misses you.');
    expect(nudge.brief.accent, NudgeBannerAccent.tide);
    expect(nudge.briefDigest, goalBriefDigest(nudge.brief));
    expect(nudge.staleAt, now.toUtc().add(goalAdLifetime));
    expect(nudge.runKey, 'run-1');
    expect(nudge.triggerProgressId, goalProgressId(agentId, '2026-08-09'));

    final usage = upserts.whereType<WakeTokenUsageEntity>().single;
    expect(usage.modelId, 'glm-5.2');
    expect(usage.inputTokens, 900);
    // The repository's conversation map lives as long as the app: a wake that
    // left its conversation behind would keep every FACTS block and
    // transcript of the session in memory.
    expect(conversationRepository.deletedConversationIds, ['test-conv-id']);
  });

  test(
    'an overdue workflow anchors exact health series to its encoded day',
    () async {
      const weight = GoalCriterion.metric(
        criterionId: 'health-weight',
        dataType: GoalHealthDataTypes.weight,
        window: GoalWindow.rollingDays(count: 7),
        aggregation: GoalAggregation.dailySumThenAverage,
        target: 88,
        direction: GoalDirection.atMost,
      );
      const systolic = GoalCriterion.metric(
        criterionId: 'health-systolic',
        dataType: GoalHealthDataTypes.bloodPressureSystolic,
        window: GoalWindow.rollingDays(count: 7),
        aggregation: GoalAggregation.dailySumThenAverage,
        target: 125,
        direction: GoalDirection.atMost,
      );
      stubSpec(
        criteria: const GoalCriterion.allOf(
          criterionId: 'health-composite',
          criteria: [weight, systolic],
        ),
      );
      stubGlmResolution();
      workflow = GoalAgentWorkflow(
        domainLogger: MockDomainLogger(),
        repository: repository,
        syncService: syncService,
        phaseA: GoalAgentPhaseA(
          repository: repository,
          syncService: syncService,
          signalReader: _FakeReader(
            GoalSignalWindow(
              quantitativeDailySums: {
                GoalHealthDataTypes.weight: {
                  DateTime.utc(2026, 8, 8): 90,
                  DateTime.utc(2026, 8, 9): 88,
                },
              },
              quantitativeObservationsByType: {
                GoalHealthDataTypes.weight: [
                  GoalMetricObservation(
                    recordedAt: DateTime(2026, 8, 8, 8),
                    value: 90,
                  ),
                  GoalMetricObservation(
                    recordedAt: DateTime(2026, 8, 8, 23, 59, 59, 500),
                    value: 89,
                  ),
                  GoalMetricObservation(
                    recordedAt: DateTime(2026, 8, 9, 8),
                    value: 88,
                  ),
                ],
              },
            ),
          ),
        ),
        conversationRepository: conversationRepository,
        cloudInferenceRepository: cloudInferenceRepository,
        aiConfigRepository: aiConfigRepository,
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
            temperature = 0.7,
            strategy,
          }) async {
            // Quantized with the card's display rule: a whole aggregate is
            // serialized as an int, so the agent quotes "90", not "90.0".
            expect(message, contains('"actual": 90,'));
            expect(message, contains('"healthSeries"'));
            expect(
              message,
              contains('"reference": "2026-08-08T23:59:59.999999"'),
            );
            expect(
              message,
              contains('"recordedAt": "2026-08-08T08:00:00.000"'),
            );
            expect(
              message,
              contains('"recordedAt": "2026-08-08T23:59:59.500"'),
              reason: 'the completed day includes its final fractional second',
            );
            expect(
              message,
              isNot(contains('"recordedAt": "2026-08-09T08:00:00.000"')),
            );
            expect(message, contains('"onTarget": false'));
            expect(message, contains('"isToday": true'));
            expect(
              message,
              contains(
                '"healthLoggingNeededCriterionIds": [\n'
                '        "health-systolic"',
              ),
              reason: 'the historical gap is real for its evaluated day',
            );
            await (strategy! as GoalAgentStrategy).processToolCalls(
              toolCalls: [
                toolCall(GoalAgentToolNames.updateGoalReport, {
                  'status': 'insufficientData',
                  'oneLiner': 'The delayed report matches its encoded day.',
                  'report': {
                    'tldr': 'Where the goal stands right now.',
                    'currentPeriod':
                        'Only observations through August 8 are included.',
                    'rollingWindow':
                        'Weight averages 90 kg over the window; the '
                        'historical window lacks systolic BP.',
                    'latestChange': '',
                    'coverage': 'Systolic coverage is missing.',
                    'nextActions': {
                      'now': [
                        {
                          'criterionId': 'health-systolic',
                          'action': 'Measure blood pressure now.',
                        },
                      ],
                      'later': <Object?>[],
                    },
                  },
                }),
              ],
              manager: conversationManager,
            );
            return const InferenceUsage(inputTokens: 400, outputTokens: 80);
          };

      final result = await run(
        triggerTokens: const {'goal-escalation:2026-08-08'},
      );

      expect(result.success, isTrue);
      final report = upserts.whereType<AgentReportEntity>().single;
      // The composed sections are the expanded body; the TLDR above them is
      // the model's own one-liner summary.
      expect(report.content, contains('Only observations through August 8'));
      expect(report.content, isNot(contains('Measure blood pressure now')));
      expect(report.tldr, 'Where the goal stands right now.');
    },
  );

  test("an overdue wake judges today's banner by today, not by the past "
      'day it reports on', () async {
    stubSpec();
    stubGlmResolution();
    // A weak week. August 8 — the overdue period — cleared its 10,000;
    // today, August 9, has nothing recorded yet.
    final reader = _FakeReader(
      GoalSignalWindow(
        quantitativeDailySums: {
          'cumulative_step_count': {
            for (var day = 2; day <= 7; day++) DateTime.utc(2026, 8, day): 2000,
            DateTime.utc(2026, 8, 8): 10500,
          },
        },
      ),
    );
    final phaseA = GoalAgentPhaseA(
      repository: repository,
      syncService: syncService,
      signalReader: reader,
    );
    workflow = GoalAgentWorkflow(
      domainLogger: MockDomainLogger(),
      repository: repository,
      syncService: syncService,
      phaseA: phaseA,
      conversationRepository: conversationRepository,
      cloudInferenceRepository: cloudInferenceRepository,
      aiConfigRepository: aiConfigRepository,
    );
    final version = await repository.getEntity(
      '$agentId:spec-v1',
    ) as GoalSpecVersionEntity?;
    final past = await phaseA.deriveWakeFacts(
      agentId: agentId,
      version: version!,
      now: DateTime(2026, 8, 8, 23, 59, 59),
    );
    expect(
      past.facts.todayPortionMet,
      isTrue,
      reason: 'the precondition: the overdue day itself was done',
    );
    expect(
      goalStatusPermitsAutomaticAd(past.facts, past.priors),
      isTrue,
      reason: 'and its status alone would still permit a banner',
    );
    final todaysBanner = AgentDomainEntity.goalNudge(
      id: 'ad-today',
      agentId: agentId,
      status: NudgeStatus.active,
      brief: const NudgeBrief(
        headline: 'Your pedometer misses you.',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'd-today',
      createdAt: DateTime(2026, 8, 9, 7),
      updatedAt: DateTime(2026, 8, 9, 7),
      activatedAt: DateTime(2026, 8, 9, 7),
      vectorClock: null,
      provenance: const {'specVersionId': '$agentId:spec-v1'},
    );
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer((_) async => [todaysBanner]);
    conversationRepository.sendMessageDelegate = ({
      required conversationId,
      required message,
      required model,
      required provider,
      required inferenceRepo,
      tools,
      toolChoice,
      temperature = 0.7,
      strategy,
    }) async => const InferenceUsage(inputTokens: 400, outputTokens: 20);

    await run(triggerTokens: const {'goal-escalation:2026-08-08'});

    expect(
      upserts.whereType<GoalNudgeEntity>().where((n) => n.id == 'ad-today'),
      isEmpty,
      reason: "a finished yesterday must not take down today's open banner",
    );
  });

  test('a contextual yes-now banner request overrides dismissal cooldown '
      'and cannot retire the requested banner', () async {
    stubSpec();
    stubGlmResolution();
    workflow = _offTrackWorkflow(
      repository,
      syncService,
      conversationRepository,
      cloudInferenceRepository,
      aiConfigRepository,
    );
    _stubBadPrior(repository, agentId, now);
    const retiredBrief = NudgeBrief(
      headline: 'Below target.',
      tone: NudgeTone.nudge,
      animation: NudgeBannerAnimation.steady,
    );
    final dismissedTransitionBanner = AgentDomainEntity.goalNudge(
      id: 'goal_nudge:$agentId:2026-08-09:atRisk:$agentId:spec-v1',
      agentId: agentId,
      status: NudgeStatus.dismissed,
      brief: retiredBrief,
      briefDigest: goalBriefDigest(retiredBrief),
      createdAt: now.subtract(const Duration(hours: 2)),
      updatedAt: now.subtract(const Duration(hours: 1)),
      vectorClock: null,
      dismissedAt: now.subtract(const Duration(hours: 1)),
    );
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer((_) async => [dismissedTransitionBanner]);
    final source = AgentDomainEntity.agentMessage(
      id: 'message-1',
      agentId: agentId,
      threadId: 'message-1',
      kind: AgentMessageKind.user,
      createdAt: now,
      vectorClock: null,
      contentEntryId: 'payload-1',
      metadata: const AgentMessageMetadata(),
    ) as AgentMessageEntity;
    when(
      () => repository.getEntity('message-1'),
    ).thenAnswer((_) async => source);
    when(() => repository.getEntity('payload-1')).thenAnswer(
      (_) async => AgentDomainEntity.agentMessagePayload(
        id: 'payload-1',
        agentId: agentId,
        createdAt: now,
        vectorClock: null,
        content: const {'text': 'yes now'},
      ),
    );
    final priorUser = AgentDomainEntity.agentMessage(
      id: 'prior-user',
      agentId: agentId,
      threadId: 'prior-thread',
      kind: AgentMessageKind.user,
      createdAt: now.subtract(const Duration(minutes: 2)),
      vectorClock: null,
      contentEntryId: 'prior-user-payload',
      metadata: const AgentMessageMetadata(),
    ) as AgentMessageEntity;
    final priorReply = AgentDomainEntity.agentMessage(
      id: 'prior-reply',
      agentId: agentId,
      threadId: 'prior-thread',
      kind: AgentMessageKind.action,
      createdAt: now.subtract(const Duration(minutes: 1)),
      vectorClock: null,
      contentEntryId: 'prior-reply-payload',
      metadata: const AgentMessageMetadata(
        toolName: AgentConversationToolNames.replyToUser,
        operationId: 'prior-user',
      ),
    ) as AgentMessageEntity;
    // A later reply at the same instant (ties break on id) that carried no
    // visible text must be skipped, so the affirmation still resolves
    // against the banner offer above it.
    final blankReply = priorReply.copyWith(
      id: 'prior-reply-z',
      contentEntryId: 'prior-reply-z-payload',
    );
    when(() => repository.getEntity('prior-reply-z-payload')).thenAnswer(
      (_) async => AgentDomainEntity.agentMessagePayload(
        id: 'prior-reply-z-payload',
        agentId: agentId,
        createdAt: now.subtract(const Duration(minutes: 1)),
        vectorClock: null,
        content: const {'text': '   '},
      ),
    );
    when(
      () => repository.getMessagesByKindAndToolName(
        agentId,
        AgentMessageKind.action,
        AgentConversationToolNames.replyToUser,
        limit: 12,
      ),
    ).thenAnswer((_) async => [priorReply, blankReply]);
    when(
      () => repository.getMessagesByKind(
        agentId,
        AgentMessageKind.user,
        limit: 50,
      ),
    ).thenAnswer((_) async => [priorUser, source]);
    when(
      () => repository.getMessagesByKindAndToolName(
        agentId,
        AgentMessageKind.action,
        AgentConversationToolNames.replyToUser,
        limit: 50,
      ),
    ).thenAnswer((_) async => [priorReply]);
    when(() => repository.getEntity('prior-user-payload')).thenAnswer(
      (_) async => AgentDomainEntity.agentMessagePayload(
        id: 'prior-user-payload',
        agentId: agentId,
        createdAt: now.subtract(const Duration(minutes: 2)),
        vectorClock: null,
        content: const {'text': 'Could you make the reminder more direct?'},
      ),
    );
    when(() => repository.getEntity('prior-reply-payload')).thenAnswer(
      (_) async => AgentDomainEntity.agentMessagePayload(
        id: 'prior-reply-payload',
        agentId: agentId,
        createdAt: now.subtract(const Duration(minutes: 1)),
        vectorClock: null,
        content: const {
          'text':
              "If you'd like me to put a fresh banner up right now, just "
              'say the word.',
        },
      ),
    );
    conversationRepository.maxDelegateCalls = 3;
    var calls = 0;
    conversationRepository.sendMessageDelegate =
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
          calls += 1;
          final goalStrategy = strategy! as GoalAgentStrategy;
          if (calls == 1) {
            expect(
              message,
              contains('PENDING USER MESSAGE:\nyes now'),
            );
            expect(message, contains('"recentDialogue"'));
            expect(
              message,
              contains('Could you make the reminder more direct?'),
            );
            expect(message, contains('"role": "assistant"'));
            expect(message, contains('overrides dismissal cooldown'));
            // The primary turn answers and reports, but refuses/forgets the
            // requested ad. Deterministic policy must force the tool next.
            await goalStrategy.processToolCalls(
              toolCalls: [
                toolCall(GoalAgentToolNames.replyToUser, {
                  'message': 'Cooldown says no banner right now.',
                }),
                toolCall(GoalAgentToolNames.updateGoalReport, {
                  'status': 'offTrack',
                  'oneLiner': 'The week is below target.',
                  'tldr': 'One more walk would help.',
                }, id: 'call-report'),
              ],
              manager: conversationManager,
            );
          } else if (calls == 2) {
            expect(message, contains('Dismissal cooldown does not block'));
            expect(
              [for (final tool in tools!) tool.function.name],
              [GoalAgentToolNames.createGoalAd],
            );
            expect(toolChoice, isNotNull);
            await goalStrategy.processToolCalls(
              toolCalls: [
                toolCall(
                  GoalAgentToolNames.createGoalAd,
                  {
                    'headline': 'Your trainers filed a missing-person report.',
                    'tagline': 'One strong walk gets you moving again.',
                    'cta': 'Show up today',
                    'tone': 'roast',
                    'animation': 'pulse',
                  },
                  id: 'call-2',
                ),
              ],
              manager: conversationManager,
            );
          } else {
            expect(
              message,
              contains('A banner was created earlier in this wake'),
            );
            expect(
              [for (final tool in tools!) tool.function.name],
              [GoalAgentToolNames.replyToUser],
            );
            expect(toolChoice, isNotNull);
            await goalStrategy.processToolCalls(
              toolCalls: [
                toolCall(GoalAgentToolNames.replyToUser, {
                  'message':
                      'Your new banner is live '
                      '(id: 123e4567-e89b-12d3-a456-426614174000).',
                }, id: 'call-3'),
              ],
              manager: conversationManager,
            );
          }
          return null;
        };

    final result = await withClock(
      fixedClock,
      () => workflow.executeUserMessage(
        agentIdentity: identity,
        runKey: 'chat-run',
        triggerTokens: const {'goal-chat-message:message-1'},
        threadId: 'chat-run',
        messageId: 'message-1',
      ),
    );

    expect(result.success, isTrue);
    expect(
      calls,
      3,
      reason: 'primary turn, forced banner, then corrected visible reply',
    );
    expect(
      upserts.whereType<AgentMessageEntity>().where(
        (message) => message.kind == AgentMessageKind.user,
      ),
      isEmpty,
      reason: 'the source user turn was already durable before the wake',
    );
    expect(
      upserts.whereType<AgentMessagePayloadEntity>().where(
        (payload) => payload.content.values.any(
          (value) => value is String && value.contains('Cooldown says no'),
        ),
      ),
      isEmpty,
      reason:
          'a stale cooldown refusal must not become a visible chat bubble; '
          'the content-free action/tool trace may remain in internals',
    );
    expect(
      upserts.whereType<AgentMessagePayloadEntity>().any(
        (payload) => payload.content['text'] == 'Your new banner is live.',
      ),
      isTrue,
    );
    final visibleReply = upserts.whereType<AgentMessageEntity>().singleWhere(
      (message) => message.id == goalAgentReplyMessageId(agentId, 'chat-run'),
    );
    expect(
      visibleReply.metadata.operationId,
      'message-1',
      reason: 'restart recovery must know which durable turn was answered',
    );
    final replacement = upserts.whereType<GoalNudgeEntity>().single;
    expect(replacement.status, NudgeStatus.active);
    expect(
      replacement.id,
      'goal_nudge:$agentId:2026-08-09:chat:message-1:$agentId:spec-v1',
    );
    expect(
      replacement.brief.headline,
      'Your trainers filed a missing-person report.',
    );
  });

  test(
    'a localized interactive ad tool call overrides dismissal cooldown',
    () async {
      stubSpec();
      stubGlmResolution();
      workflow = _offTrackWorkflow(
        repository,
        syncService,
        conversationRepository,
        cloudInferenceRepository,
        aiConfigRepository,
      );
      _stubBadPrior(repository, agentId, now);
      const retiredBrief = NudgeBrief(
        headline: 'Old banner.',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      );
      final dismissedBanner = AgentDomainEntity.goalNudge(
        id: 'dismissed-banner',
        agentId: agentId,
        status: NudgeStatus.dismissed,
        brief: retiredBrief,
        briefDigest: goalBriefDigest(retiredBrief),
        createdAt: now.subtract(const Duration(hours: 2)),
        updatedAt: now.subtract(const Duration(hours: 1)),
        vectorClock: null,
        dismissedAt: now.subtract(const Duration(hours: 1)),
      );
      when(
        () => repository.getEntitiesByAgentId(
          agentId,
          type: AgentEntityTypes.goalNudge,
        ),
      ).thenAnswer((_) async => [dismissedBanner]);
      final source = AgentDomainEntity.agentMessage(
        id: 'message-de',
        agentId: agentId,
        threadId: 'message-de',
        kind: AgentMessageKind.user,
        createdAt: now,
        vectorClock: null,
        contentEntryId: 'payload-de',
        metadata: const AgentMessageMetadata(),
      );
      when(
        () => repository.getEntity('message-de'),
      ).thenAnswer((_) async => source);
      when(() => repository.getEntity('payload-de')).thenAnswer(
        (_) async => AgentDomainEntity.agentMessagePayload(
          id: 'payload-de',
          agentId: agentId,
          createdAt: now,
          vectorClock: null,
          content: const {'text': 'Bitte erstelle ein neues Banner'},
        ),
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
              temperature = 0.7,
              strategy,
            }) async {
              expect(message, contains('Bitte erstelle ein neues Banner'));
              expect(message, isNot(contains('overrides dismissal cooldown')));
              await (strategy! as GoalAgentStrategy).processToolCalls(
                toolCalls: [
                  toolCall(GoalAgentToolNames.replyToUser, {
                    'message': 'Das neue Banner ist da.',
                  }),
                  toolCall(GoalAgentToolNames.updateGoalReport, {
                    'status': 'offTrack',
                    'oneLiner': 'Das Ziel liegt zurück.',
                    'tldr': 'Die aktuelle Woche liegt unter dem Ziel.',
                  }, id: 'call-report-de'),
                  toolCall(GoalAgentToolNames.createGoalAd, {
                    'headline': 'Zeit, wieder loszulegen.',
                    'tone': 'nudge',
                    'animation': 'pulse',
                  }, id: 'call-ad-de'),
                ],
                manager: conversationManager,
              );
              return null;
            };

      final result = await withClock(
        fixedClock,
        () => workflow.executeUserMessage(
          agentIdentity: identity,
          runKey: 'chat-run-de',
          triggerTokens: const {'goal-chat-message:message-de'},
          threadId: 'chat-run-de',
          messageId: 'message-de',
        ),
      );

      expect(result.success, isTrue);
      expect(result.reportUpdated, isTrue);
      final replacement = upserts.whereType<GoalNudgeEntity>().single;
      expect(replacement.status, NudgeStatus.active);
      expect(replacement.brief.headline, 'Zeit, wieder loszulegen.');
    },
  );

  test('a first-evaluation wake that ends without a report gets exactly one '
      'pinned update_goal_report retry', () async {
    stubSpec();
    stubGlmResolution();
    conversationRepository.maxDelegateCalls = 3;
    final toolChoices = <ToolChoice?>[];
    conversationRepository.sendMessageDelegate =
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
          toolChoices.add(toolChoice);
          if (toolChoices.length == 2) {
            expect(
              tools!.single.function.name,
              GoalAgentToolNames.updateGoalReport,
              reason: 'the retry restricts the surface to the report tool',
            );
            await (strategy! as GoalAgentStrategy).processToolCalls(
              toolCalls: [
                toolCall(GoalAgentToolNames.updateGoalReport, {
                  'status': 'insufficientData',
                  'oneLiner': 'No data.',
                  'tldr': 'Tracker quiet.',
                }),
              ],
              manager: conversationManager,
            );
          }
          return null;
        };

    final result = await run();
    expect(result.success, isTrue);
    expect(toolChoices, hasLength(2), reason: 'primary + one forced retry');
    expect(toolChoices.first, isNull);
    expect(toolChoices.last, isNotNull);
    expect(upserts.whereType<AgentReportEntity>(), hasLength(1));
  });

  test(
    'a refresh whose register keeps moving under every attempt ends '
    'without inference — no report from a snapshot nobody committed',
    () async {
      // Review of #4479: after goalPersistAttempts stale commits the wake went
      // on to infer and publish from a derivation every transaction rejected.
      stubSpec();
      stubGlmResolution();
      var reads = 0;
      when(
        () => repository.getEntity(goalProgressId(agentId, '2026-08-09')),
      ).thenAnswer(
        (_) async => AgentDomainEntity.goalProgress(
          id: goalProgressId(agentId, '2026-08-09'),
          agentId: agentId,
          periodKey: '2026-08-09',
          trackStatus: GoalTrackStatus.insufficientData,
          attainment: 0,
          dataCoverage: 0,
          satisfied: false,
          specVersionId: '$agentId:spec-v1',
          createdAt: now,
          updatedAt: now,
          // A peer row with a new clock on every read.
          vectorClock: VectorClock({'peer': ++reads}),
        ),
      );
      var inferred = false;
      conversationRepository.sendMessageDelegate =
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
            inferred = true;
            return null;
          };

      final result = await run(
        triggerTokens: const {goalReportRefreshTriggerToken},
      );

      expect(result.success, isTrue);
      expect(inferred, isFalse);
      expect(upserts.whereType<AgentReportEntity>(), isEmpty);
      expect(upserts.whereType<GoalProgressEntity>(), isEmpty);
    },
  );

  test('an explicit detail-page refresh forces a standing report even when '
      'the recomputed status did not change', () async {
    stubSpec();
    stubGlmResolution();
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-09')),
    ).thenAnswer(
      (_) async => AgentDomainEntity.goalProgress(
        id: goalProgressId(agentId, '2026-08-09'),
        agentId: agentId,
        periodKey: '2026-08-09',
        trackStatus: GoalTrackStatus.insufficientData,
        attainment: 0,
        dataCoverage: 0,
        satisfied: false,
        specVersionId: '$agentId:spec-v1',
        createdAt: now,
        updatedAt: now,
        vectorClock: null,
      ),
    );
    conversationRepository.maxDelegateCalls = 2;
    var calls = 0;
    conversationRepository.sendMessageDelegate =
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
          calls += 1;
          if (calls == 1) {
            expect(message, contains('USER REQUESTED REPORT REFRESH'));
          } else {
            expect(message, contains('editing a habit day'));
            expect(
              [for (final tool in tools!) tool.function.name],
              [GoalAgentToolNames.updateGoalReport],
            );
            expect(toolChoice, isNotNull);
            await (strategy! as GoalAgentStrategy).processToolCalls(
              toolCalls: [
                toolCall(GoalAgentToolNames.updateGoalReport, {
                  'status': 'insufficientData',
                  'oneLiner': 'The edited day is accounted for.',
                  'tldr': 'The standing report now reflects the correction.',
                }),
              ],
              manager: conversationManager,
            );
          }
          return null;
        };

    final result = await run(
      triggerTokens: const {goalReportRefreshTriggerToken},
    );

    expect(result.success, isTrue);
    expect(result.reportUpdated, isTrue);
    expect(calls, 2, reason: 'primary turn plus one forced report tool turn');
    final progress = upserts.whereType<GoalProgressEntity>().single;
    expect(progress.periodKey, '2026-08-09');
    expect(progress.specVersionId, '$agentId:spec-v1');
    final report = upserts.whereType<AgentReportEntity>().single;
    expect(report.oneLiner, 'The edited day is accounted for.');
  });

  test("the day's first report is its briefing: it reads yesterday's next "
      'steps, and a turn that writes nothing is asked once for it', () async {
    stubSpec();
    stubGlmResolution();
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-09')),
    ).thenAnswer(
      (_) async => AgentDomainEntity.goalProgress(
        id: goalProgressId(agentId, '2026-08-09'),
        agentId: agentId,
        periodKey: '2026-08-09',
        trackStatus: GoalTrackStatus.insufficientData,
        attainment: 0,
        dataCoverage: 0,
        satisfied: false,
        specVersionId: '$agentId:spec-v1',
        createdAt: now,
        updatedAt: now,
        vectorClock: null,
      ),
    );
    // Yesterday's report: today's briefing follows up on its next steps.
    when(
      () => repository.getLatestReport(agentId, AgentReportScopes.current),
    ).thenAnswer(
      (_) async => AgentDomainEntity.agentReport(
        id: 'report-yesterday',
        agentId: agentId,
        scope: AgentReportScopes.current,
        createdAt: now.subtract(const Duration(days: 1)),
        vectorClock: null,
        content: 'Yesterday.',
        tldr: 'One walk short of pace.',
        provenance: {
          'periodKey': '2026-08-08',
          'specVersionId': '$agentId:spec-v1',
          GoalReportProvenanceKeys.sections: {
            GoalReportSectionKeys.currentPeriod: 'No walk yet.',
            GoalReportSectionKeys.nextActions: [
              'Walk after lunch on Monday.',
            ],
          },
        },
      ) as AgentReportEntity,
    );
    conversationRepository.maxDelegateCalls = 2;
    var calls = 0;
    conversationRepository.sendMessageDelegate =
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
          calls += 1;
          if (calls == 1) {
            expect(message, contains(goalDailyBriefingInstruction));
            expect(message, contains('"dailyBriefing": true'));
            expect(message, contains('"materialChangeSinceLastReport": true'));
            expect(message, contains('Walk after lunch on Monday.'));
          } else {
            expect(message, contains(goalDailyBriefingReportInstruction));
            expect(
              [for (final tool in tools!) tool.function.name],
              [GoalAgentToolNames.updateGoalReport],
            );
          }
          return null;
        };

    final result = await run();

    expect(result.success, isTrue);
    expect(calls, 2, reason: 'primary turn plus one forced briefing turn');
  });

  test('a wake on a day that already has its report is not the briefing — '
      'Phase B keeps what Phase A derived', () async {
    stubSpec();
    stubGlmResolution();
    when(
      () => repository.getLatestReport(agentId, AgentReportScopes.current),
    ).thenAnswer(
      (_) async => AgentDomainEntity.agentReport(
        id: 'report-today',
        agentId: agentId,
        scope: AgentReportScopes.current,
        createdAt: now,
        vectorClock: null,
        content: 'Today.',
        provenance: {
          'periodKey': '2026-08-09',
          'specVersionId': '$agentId:spec-v1',
          'trackStatus': GoalTrackStatus.insufficientData.name,
        },
      ) as AgentReportEntity,
    );
    final messages = <String>[];
    conversationRepository.sendMessageDelegate =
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
          messages.add(message);
          return null;
        };

    await run();

    for (final message in messages) {
      expect(message, isNot(contains(goalDailyBriefingInstruction)));
      expect(message, isNot(contains(goalDailyBriefingReportInstruction)));
    }
  });

  test('a chat turn is never the briefing, even before the day has its '
      'report', () async {
    stubSpec();
    stubGlmResolution();
    final messages = <String>[];
    conversationRepository.sendMessageDelegate =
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
          messages.add(message);
          return null;
        };

    await withClock(
      fixedClock,
      () => workflow.execute(
        agentIdentity: identity,
        runKey: 'run-1',
        triggerTokens: const {'goal-escalation:2026-08-09'},
        threadId: 'thread-1',
        pendingUserMessage: 'How am I doing?',
      ),
    );

    expect(messages, isNotEmpty);
    expect(messages.first, isNot(contains(goalDailyBriefingInstruction)));
  });

  test('the forced report pins no tool choice for a model that answers one '
      'in prose', () async {
    // DeepSeek answers a pinned `tool_choice` with `<｜DSML｜ invoke …>` text
    // and an empty `tool_calls`, so the forced report silently produced
    // nothing. The single-tool list still steers it.
    stubSpec();
    final deepseekIdentity = makeTestIdentity(
      id: agentId,
      agentId: agentId,
      kind: AgentKinds.goalAgent,
      config: const AgentConfig(profileId: 'profile-deepseek'),
    );
    final deepseekProfile = AiConfig.inferenceProfile(
      id: 'profile-deepseek',
      name: 'DeepSeek profile',
      createdAt: DateTime(2026),
      thinkingModelId: meliousDeepseekV41FlashModelId,
    ) as AiConfigInferenceProfile;
    when(
      () => aiConfigRepository.getConfigById('profile-deepseek'),
    ).thenAnswer((_) async => deepseekProfile);
    stubDeepseekResolution();
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-09')),
    ).thenAnswer(
      (_) async => AgentDomainEntity.goalProgress(
        id: goalProgressId(agentId, '2026-08-09'),
        agentId: agentId,
        periodKey: '2026-08-09',
        trackStatus: GoalTrackStatus.insufficientData,
        attainment: 0,
        dataCoverage: 0,
        satisfied: false,
        specVersionId: '$agentId:spec-v1',
        createdAt: now,
        updatedAt: now,
        vectorClock: null,
      ),
    );
    conversationRepository.maxDelegateCalls = 2;
    var calls = 0;
    ToolChoice? retryToolChoice;
    List<String>? retryToolNames;
    conversationRepository.sendMessageDelegate =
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
          calls += 1;
          if (calls == 2) {
            retryToolChoice = toolChoice;
            retryToolNames = [for (final tool in tools!) tool.function.name];
            await (strategy! as GoalAgentStrategy).processToolCalls(
              toolCalls: [
                toolCall(GoalAgentToolNames.updateGoalReport, {
                  'status': 'insufficientData',
                  'oneLiner': 'The edited day is accounted for.',
                  'tldr': 'The standing report now reflects the correction.',
                }),
              ],
              manager: conversationManager,
            );
          }
          return null;
        };

    final result = await run(
      triggerTokens: const {goalReportRefreshTriggerToken},
      identityOverride: deepseekIdentity,
    );

    expect(calls, 2);
    expect(retryToolChoice, isNull);
    expect(retryToolNames, [GoalAgentToolNames.updateGoalReport]);
    expect(result.reportUpdated, isTrue);
  });

  test('the head move carries the head it replaces, so a head stamped by a '
      'clock running ahead still moves — ADR 0068 addendum', () async {
    stubSpec();
    stubGlmResolution();
    final existingHead = AgentDomainEntity.agentReportHead(
      id: 'head-existing',
      agentId: agentId,
      scope: AgentReportScopes.current,
      reportId: 'report-previous',
      updatedAt: DateTime.utc(2099),
      vectorClock: const VectorClock({'peer': 4}),
    ) as AgentReportHeadEntity;
    when(
      () => repository.getReportHead(agentId, AgentReportScopes.current),
    ).thenAnswer((_) async => existingHead);
    conversationRepository.sendMessageDelegate =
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
          await (strategy! as GoalAgentStrategy).processToolCalls(
            toolCalls: [
              toolCall(GoalAgentToolNames.updateGoalReport, {
                'status': 'insufficientData',
                'oneLiner': 'Too little data yet.',
                'tldr': 'Not enough days recorded to judge the week.',
              }),
            ],
            manager: conversationManager,
          );
          return null;
        };

    final result = await run(
      triggerTokens: const {goalReportRefreshTriggerToken},
    );
    expect(result.success, isTrue);

    final head = upserts.whereType<AgentReportHeadEntity>().single;
    expect(head.id, 'head-existing');
    // What AgentSyncService persists for this write over the stored head.
    final resolved = resolveLocalAgentWrite(
      persisted: existingHead,
      write: head,
    ) as AgentReportHeadEntity;
    expect(resolved.reportId, head.reportId);
    expect(resolved.reportId, isNot('report-previous'));
  });

  test('a report rendered while a watched category timer is active remains '
      'stale even after its standing head advances', () async {
    stubSpec();
    stubGlmResolution();
    workflow = GoalAgentWorkflow(
      domainLogger: MockDomainLogger(),
      repository: repository,
      syncService: syncService,
      phaseA: GoalAgentPhaseA(
        repository: repository,
        syncService: syncService,
        signalReader: _FakeReader(
          const GoalSignalWindow(hasActiveCategoryTimer: true),
        ),
      ),
      conversationRepository: conversationRepository,
      cloudInferenceRepository: cloudInferenceRepository,
      aiConfigRepository: aiConfigRepository,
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
          temperature = 0.7,
          strategy,
        }) async {
          await (strategy! as GoalAgentStrategy).processToolCalls(
            toolCalls: [
              toolCall(GoalAgentToolNames.updateGoalReport, {
                'status': 'insufficientData',
                'oneLiner': 'Coding is still in progress.',
                'tldr': 'The running timer can still change this result.',
              }),
            ],
            manager: conversationManager,
          );
          return null;
        };

    final result = await run(
      triggerTokens: const {goalReportRefreshTriggerToken},
    );

    expect(result.success, isTrue);
    expect(result.reportUpdated, isFalse);
    expect(upserts.whereType<GoalProgressEntity>(), hasLength(1));
    expect(upserts.whereType<AgentReportHeadEntity>(), hasLength(1));
  });

  test('persistOutputs: retire is dismissal-terminal-safe, rerun requires a '
      'retired ad and increments the activation count, and a revision '
      'proposal lands as a pending ChangeSet', () async {
    GoalNudgeEntity nudgeRow(
      String id,
      NudgeStatus status, {
      DateTime? staleAt,
      Map<String, String> provenance = const {},
    }) => AgentDomainEntity.goalNudge(
      id: id,
      agentId: agentId,
      status: status,
      brief: const NudgeBrief(
        headline: 'h',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'd',
      createdAt: DateTime(2026, 8),
      updatedAt: DateTime(2026, 8),
      staleAt: staleAt,
      vectorClock: null,
      provenance: provenance,
    ) as GoalNudgeEntity;

    final strategy = GoalAgentStrategy(
      domainLogger: MockDomainLogger(),
      syncService: syncService,
      agentId: agentId,
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: {
        'ad-dismissed',
        'ad-retired',
        'ad-active',
        'ad-snooze',
        'ad-snooze-long',
        'ad-gone',
      },
      activeAdIds: const {
        'ad-dismissed',
        'ad-active',
        'ad-snooze',
        'ad-snooze-long',
        'ad-gone',
      },
    );
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer(
      (_) async => [
        nudgeRow('ad-dismissed', NudgeStatus.dismissed),
        nudgeRow(
          'ad-retired',
          NudgeStatus.retired,
          provenance: const {
            'snoozedUntil': '2026-08-10T08:30:00.000Z',
            'snoozeReason': 'old snooze',
            'snoozedAt': '2026-08-09T08:30:00.000Z',
            'campaign': 'morning-walk',
          },
        ),
        nudgeRow('ad-active', NudgeStatus.active),
        nudgeRow('ad-snooze', NudgeStatus.active),
        nudgeRow(
          'ad-snooze-long',
          NudgeStatus.active,
          staleAt: DateTime.utc(2100),
        ),
      ],
    );
    // The retire loops re-read each row inside the transaction.
    when(() => repository.getEntity('ad-dismissed')).thenAnswer(
      (_) async => nudgeRow('ad-dismissed', NudgeStatus.dismissed),
    );
    when(() => repository.getEntity('ad-active')).thenAnswer(
      (_) async => nudgeRow('ad-active', NudgeStatus.active),
    );
    await strategy.processToolCalls(
      toolCalls: [
        toolCall(GoalAgentToolNames.retireGoalAd, {
          'adId': 'ad-dismissed',
          'reason': 'stale',
        }, id: 'c1'),
        toolCall(GoalAgentToolNames.retireGoalAd, {
          'adId': 'ad-gone',
          'reason': 'stale',
        }, id: 'c2'),
        toolCall(GoalAgentToolNames.rerunGoalAd, {
          'adId': 'ad-retired',
          'reason': 'proven copy',
        }, id: 'c3'),
        toolCall(GoalAgentToolNames.rerunGoalAd, {
          'adId': 'ad-active',
          'reason': 'already running',
        }, id: 'c4'),
        toolCall(GoalAgentToolNames.proposeGoalRevision, {
          'changes': {'targetValue': 8000},
          'rationale': 'user asked to ease off',
        }, id: 'c5'),
        toolCall(GoalAgentToolNames.retireGoalAd, {
          'adId': 'ad-active',
          'reason': 'quota completed',
        }, id: 'c6'),
        toolCall(GoalAgentToolNames.snoozeGoalAd, {
          'adId': 'ad-snooze',
          'until': '2099-08-12T08:30:00Z',
          'reason': 'user asked for later',
        }, id: 'c7'),
        toolCall(GoalAgentToolNames.snoozeGoalAd, {
          'adId': 'ad-snooze-long',
          'until': '2099-08-12T08:30:00Z',
          'reason': 'keep the longer lifetime',
        }, id: 'c8'),
        toolCall(GoalAgentToolNames.snoozeGoalAd, {
          'adId': 'ad-snooze',
          'until': '2099-08-12T11:30:00+02:00',
          'reason': 'follow-up timing choice in the same turn',
        }, id: 'c9'),
      ],
      manager: conversationManager,
    );

    stubSpec();
    _stubBadPrior(repository, agentId, now);
    await withClock(
      fixedClock,
      () async {
        final version = await repository.getEntity(
          '$agentId:spec-v1',
        ) as GoalSpecVersionEntity?;
        await workflow.persistOutputs(
          agentId: agentId,
          runKey: 'run-1',
          threadId: 'thread-1',
          strategy: strategy,
          derivation: await _offTrackDerivation(repository, version!, now),
          now: now,
        );
      },
    );

    final written = upserts.whereType<GoalNudgeEntity>().toList();
    // The dismissed ad was NOT retired (terminal), the missing ad was
    // skipped, the active ad was NOT re-run but WAS retired; the retired
    // ad was re-run.
    expect(written, hasLength(5));
    final retired = written.singleWhere((n) => n.id == 'ad-active');
    expect(retired.status, NudgeStatus.retired);
    expect(retired.provenance['retireReason'], 'quota completed');
    final rerun = written.singleWhere((n) => n.id == 'ad-retired');
    expect(rerun.status, NudgeStatus.active);
    expect(rerun.activationCount, 2);
    expect(rerun.provenance['rerunReason'], 'proven copy');
    expect(rerun.provenance['campaign'], 'morning-walk');
    expect(rerun.provenance, isNot(contains('snoozedUntil')));
    expect(rerun.provenance, isNot(contains('snoozeReason')));
    expect(rerun.provenance, isNot(contains('snoozedAt')));
    expect(rerun.snoozedUntil, isNull);
    expect(rerun.lastSnoozeDuration, isNull);
    expect(rerun.dismissedForDayAt, isNull);
    final snoozed = written.lastWhere((n) => n.id == 'ad-snooze');
    expect(snoozed.status, NudgeStatus.active);
    expect(
      snoozed.snoozedUntil,
      DateTime.utc(2099, 8, 12, 9, 30),
    );
    expect(
      snoozed.lastSnoozeDuration,
      NudgeBannerSnoozeDuration.custom,
    );
    expect(snoozed.snoozeHistory, hasLength(2));
    expect(
      snoozed.snoozeHistory.last.snoozedUntil,
      DateTime.utc(2099, 8, 12, 9, 30),
    );
    expect(snoozed.snoozeHistory.last.returnUtcOffsetMinutes, 120);
    expect(
      snoozed.staleAt,
      DateTime.utc(2099, 8, 12, 9, 30).add(goalAdLifetime),
      reason: 'the banner must remain live after its snooze expires',
    );
    final longLived = written.singleWhere((n) => n.id == 'ad-snooze-long');
    expect(
      longLived.staleAt,
      DateTime.utc(2100),
      reason: 'snoozing must never shorten an existing useful lifetime',
    );

    final changeSet = upserts.whereType<ChangeSetEntity>().single;
    expect(changeSet.status, ChangeSetStatus.pending);
    expect(changeSet.taskId, agentId);
    expect(
      changeSet.items.single.args['changes'],
      {'targetValue': 8000},
    );
    expect(
      changeSet.items.single.args['baseVersionId'],
      '$agentId:spec-v1',
      reason: 'approval must be fenced to the version that proposed it',
    );
  });

  test('kitchen sink: profile override, reusable library in FACTS, '
      'observation payload resolution, thought + observation persistence, '
      'and retry-usage merging', () async {
    stubSpec();
    _stubBadPrior(repository, agentId, now);
    final profileIdentity = makeTestIdentity(
      id: agentId,
      agentId: agentId,
      kind: AgentKinds.goalAgent,
      config: const AgentConfig(profileId: 'profile-1'),
    );
    final profile = AiConfig.inferenceProfile(
      id: 'profile-1',
      name: 'Goals profile',
      createdAt: DateTime(2026),
      thinkingModelId: 'glm-5.2',
    ) as AiConfigInferenceProfile;
    when(
      () => aiConfigRepository.getConfigById('profile-1'),
    ).thenAnswer((_) async => profile);
    stubGlmResolution();

    // A retired, top-rated ad → offered as reusable, so its id is legal.
    final reusable = AgentDomainEntity.goalNudge(
      id: 'ad-top',
      agentId: agentId,
      status: NudgeStatus.retired,
      brief: const NudgeBrief(
        headline: 'h',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'd',
      createdAt: DateTime(2026, 8),
      updatedAt: DateTime(2026, 8),
      vectorClock: null,
      ratings: [
        NudgeRating(
          activation: 1,
          ratedAt: DateTime(2026, 8, 2),
          rating: 5,
        ),
      ],
    ) as GoalNudgeEntity;
    final activeAd = AgentDomainEntity.goalNudge(
      id: 'ad-live',
      agentId: agentId,
      status: NudgeStatus.active,
      brief: const NudgeBrief(
        headline: 'live',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'd2',
      createdAt: DateTime(2026, 8),
      updatedAt: DateTime(2026, 8),
      vectorClock: null,
    ) as GoalNudgeEntity;
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer((_) async => [reusable, activeAd]);

    // One observation whose payload text must land in the FACTS block.
    when(
      () => repository.getMessagesByKind(
        agentId,
        AgentMessageKind.observation,
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => [
        AgentDomainEntity.agentMessage(
          id: 'msg-1',
          agentId: agentId,
          threadId: 'old-thread',
          kind: AgentMessageKind.observation,
          createdAt: DateTime(2026, 8),
          vectorClock: null,
          contentEntryId: 'payload-1',
          metadata: const AgentMessageMetadata(runKey: 'old-run'),
        ) as AgentMessageEntity,
      ],
    );
    // Recalled in one batched read (no per-note lookups).
    when(() => repository.getEntitiesByIds({'payload-1'})).thenAnswer(
      (_) async => {
        'payload-1': AgentDomainEntity.agentMessagePayload(
          id: 'payload-1',
          agentId: agentId,
          createdAt: DateTime(2026, 8),
          vectorClock: null,
          content: const <String, Object?>{'text': 'User prefers roast tone.'},
        ),
      },
    );

    when(() => conversationManager.messages).thenReturn([
      const AssistantMessage(
        content: 'Re-running the proven banner.',
      ),
    ]);
    workflow = _offTrackWorkflow(
      repository,
      syncService,
      conversationRepository,
      cloudInferenceRepository,
      aiConfigRepository,
    );

    conversationRepository.maxDelegateCalls = 2;
    var calls = 0;
    conversationRepository.sendMessageDelegate =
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
          calls++;
          if (calls == 1) {
            expect(message, contains('User prefers roast tone.'));
            expect(message, contains('ad-top'));
            await (strategy! as GoalAgentStrategy).processToolCalls(
              toolCalls: [
                toolCall(GoalAgentToolNames.rerunGoalAd, {
                  'adId': 'ad-top',
                  'reason': 'proven copy',
                }, id: 'call-a'),
                toolCall(GoalAgentToolNames.recordGoalObservation, {
                  'note': 'Roast tone confirmed effective.',
                }, id: 'call-b'),
              ],
              manager: conversationManager,
            );
            return const InferenceUsage(inputTokens: 800, outputTokens: 90);
          }
          // Forced retry (the transition wake missed its report).
          await (strategy! as GoalAgentStrategy).processToolCalls(
            toolCalls: [
              toolCall(GoalAgentToolNames.updateGoalReport, {
                'status': 'offTrack',
                'oneLiner': 'Behind.',
                'tldr': 'The week slid under target.',
              }),
            ],
            manager: conversationManager,
          );
          return const InferenceUsage(inputTokens: 200, outputTokens: 40);
        };

    final result = await run(identityOverride: profileIdentity);
    expect(result.success, isTrue);

    final rerun = upserts.whereType<GoalNudgeEntity>().single;
    expect(rerun.status, NudgeStatus.active);
    expect(rerun.activationCount, 2);

    // The strategy's mixin records in-conversation assistant markers as
    // thoughts too; the workflow's final thought is the one carrying a
    // payload.
    final thought = upserts.whereType<AgentMessageEntity>().where(
      (m) => m.kind == AgentMessageKind.thought && m.contentEntryId != null,
    );
    expect(thought, hasLength(1));
    final observation = upserts.whereType<AgentMessageEntity>().where(
      (m) => m.kind == AgentMessageKind.observation,
    );
    expect(observation, hasLength(1));

    final usage = upserts.whereType<WakeTokenUsageEntity>().single;
    expect(usage.inputTokens, 1000, reason: 'primary + retry usage merged');
  });

  test('with the consumption pair registered, the report carries the '
      'attribution envelope and owners flow to sendMessage', () async {
    final attribution = MockAiAttributionService();
    getIt
      ..registerSingleton<AiInteractionCapture>(MockAiInteractionCapture())
      ..registerSingleton<AiAttributionService>(attribution);
    addTearDown(getIt.reset);
    final envelope = AiWorkAttribution(
      id: 'attr-1',
      workType: AiWorkType.agentReport,
      status: AiWorkStatus.succeeded,
      initiator: const AiActorSnapshot(
        type: AiActorType.agent,
        id: agentId,
        displayName: 'Steps goal',
      ),
      trigger: const AiTriggerSnapshot(type: AiTriggerType.automatic),
      startedAt: now,
      completedAt: now,
      vectorClock: null,
    );
    when(
      () => attribution.prepareCompletion(
        attributionId: any(named: 'attributionId'),
        outputs: any(named: 'outputs'),
      ),
    ).thenAnswer((_) async => envelope);
    when(() => attribution.finalize(any())).thenAnswer((_) async {});

    stubSpec();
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
          temperature = 0.7,
          strategy,
        }) async {
          await (strategy! as GoalAgentStrategy).processToolCalls(
            toolCalls: [
              toolCall(GoalAgentToolNames.updateGoalReport, {
                'status': 'insufficientData',
                'oneLiner': 'No data.',
                'tldr': 'Quiet tracker.',
              }),
            ],
            manager: conversationManager,
          );
          return null;
        };

    final result = await run();
    expect(result.success, isTrue);
    expect(conversationRepository.lastConsumptionAgentId, agentId);
    expect(conversationRepository.lastConsumptionWakeRunKey, 'run-1');
    final report = upserts.whereType<AgentReportEntity>().single;
    expect(report.provenance.keys, contains(aiAttributionProvenanceKey));
    // The session must not stay open: the envelope is finalized after the
    // transaction so consumption rollups see the wake as completed.
    verify(() => attribution.finalize(envelope)).called(1);
  });

  test('a report-less wake with consumption registered is terminalized as '
      'carrierless — no perpetually in-flight sessions', () async {
    final attribution = MockAiAttributionService();
    getIt
      ..registerSingleton<AiInteractionCapture>(MockAiInteractionCapture())
      ..registerSingleton<AiAttributionService>(attribution);
    addTearDown(getIt.reset);
    final closed = AiWorkAttribution(
      id: 'attr-closed',
      workType: AiWorkType.agentReport,
      status: AiWorkStatus.partial,
      initiator: const AiActorSnapshot(
        type: AiActorType.agent,
        id: agentId,
        displayName: 'Steps goal',
      ),
      trigger: const AiTriggerSnapshot(type: AiTriggerType.automatic),
      startedAt: now,
      completedAt: now,
      vectorClock: null,
    );
    when(
      () => attribution.prepareCompletion(
        attributionId: any(named: 'attributionId'),
        outputs: any(named: 'outputs'),
        status: any(named: 'status'),
        errorCode: any(named: 'errorCode'),
        errorSummary: any(named: 'errorSummary'),
      ),
    ).thenAnswer((_) async => closed);
    when(() => attribution.finalize(any())).thenAnswer((_) async {});

    stubSpec();
    stubGlmResolution();
    conversationRepository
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
    expect(result.success, isTrue);
    expect(
      result.reportUpdated,
      isFalse,
      reason: 'a successful inference turn did not replace the report',
    );
    verify(
      () => attribution.prepareCompletion(
        attributionId: any(named: 'attributionId'),
        outputs: any(named: 'outputs'),
        status: AiWorkStatus.partial,
        errorCode: 'output_carrier_unavailable',
        errorSummary: any(named: 'errorSummary'),
      ),
    ).called(1);
    verify(() => attribution.finalize(closed)).called(1);
  });

  test(
    'an inference failure is contained as a failed wake, not a crash',
    () async {
      stubSpec();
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
            temperature = 0.7,
            strategy,
          }) async {
            throw StateError('provider melted');
          };
      final result = await run();
      expect(result.success, isFalse);
      expect(result.error, 'Goal Phase B workflow failed (StateError)');
    },
  );

  test(
    'a failing forced retry is swallowed — the partial wake persists',
    () async {
      stubSpec();
      stubGlmResolution();
      conversationRepository.maxDelegateCalls = 2;
      var calls = 0;
      conversationRepository.sendMessageDelegate =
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
            calls++;
            if (calls == 2) throw StateError('retry melted');
            return null;
          };
      final result = await run();
      expect(result.success, isTrue);
      expect(calls, 2);
      expect(upserts.whereType<AgentReportEntity>(), isEmpty);
    },
  );

  test("Phase A's own register write cannot erase the transition: the "
      'FACTS baseline is the prior day, so materialChange survives', () async {
    stubSpec();
    stubGlmResolution();
    // Phase A already wrote today's row with the NEW status before arming
    // this escalation — naive re-derivation would see no transition.
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-09')),
    ).thenAnswer(
      (_) async => AgentDomainEntity.goalProgress(
        id: goalProgressId(agentId, '2026-08-09'),
        agentId: agentId,
        periodKey: '2026-08-09',
        trackStatus: GoalTrackStatus.insufficientData,
        attainment: 0,
        dataCoverage: 0,
        satisfied: false,
        specVersionId: '$agentId:spec-v1',
        createdAt: now,
        updatedAt: now,
        vectorClock: null,
      ),
    );
    String? factsSeen;
    conversationRepository.sendMessageDelegate =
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
          factsSeen = message;
          await (strategy! as GoalAgentStrategy).processToolCalls(
            toolCalls: [
              toolCall(GoalAgentToolNames.updateGoalReport, {
                'status': 'insufficientData',
                'oneLiner': 'No data.',
                'tldr': 'Quiet tracker.',
              }),
            ],
            manager: conversationManager,
          );
          return null;
        };

    final result = await run();
    expect(result.success, isTrue);
    expect(
      factsSeen,
      contains('"materialChangeSinceLastReport": true'),
      reason: 'the transition that armed Phase B must reach the model',
    );
  });

  test(
    'a stale escalation evaluates ITS period, not the day it runs on',
    () async {
      stubSpec();
      stubGlmResolution();
      workflow = _offTrackWorkflow(
        repository,
        syncService,
        conversationRepository,
        cloudInferenceRepository,
        aiConfigRepository,
      );
      // Prior bad day under the SAME (old) spec version → grace exhausted
      // → offTrack, so the ad is policy-eligible.
      when(
        () => repository.getEntity(goalProgressId(agentId, '2026-08-05')),
      ).thenAnswer(
        (_) async => AgentDomainEntity.goalProgress(
          id: goalProgressId(agentId, '2026-08-05'),
          agentId: agentId,
          periodKey: '2026-08-05',
          trackStatus: GoalTrackStatus.atRisk,
          attainment: 0.6,
          dataCoverage: 1,
          satisfied: false,
          specVersionId: '$agentId:spec-v0',
          createdAt: DateTime(2026, 8, 5),
          updatedAt: DateTime(2026, 8, 5),
          vectorClock: null,
        ),
      );
      // The old period's register was computed under a superseded spec —
      // the wake must be judged against THAT version, not today's head.
      when(
        () => repository.getEntity(goalProgressId(agentId, '2026-08-06')),
      ).thenAnswer(
        (_) async => AgentDomainEntity.goalProgress(
          id: goalProgressId(agentId, '2026-08-06'),
          agentId: agentId,
          periodKey: '2026-08-06',
          trackStatus: GoalTrackStatus.atRisk,
          attainment: 0.6,
          dataCoverage: 1,
          satisfied: false,
          specVersionId: '$agentId:spec-v0',
          createdAt: DateTime(2026, 8, 6),
          updatedAt: DateTime(2026, 8, 6),
          vectorClock: null,
        ),
      );
      when(() => repository.getEntity('$agentId:spec-v0')).thenAnswer(
        (_) async => AgentDomainEntity.goalSpecVersion(
          id: '$agentId:spec-v0',
          agentId: agentId,
          version: 0,
          status: GoalSpecVersionStatus.superseded,
          authoredBy: 'user',
          title: 'Steps (original)',
          statement: 'The ORIGINAL statement that armed this period.',
          criteria: const GoalCriterion.metric(
            criterionId: 'steps',
            dataType: 'cumulative_step_count',
            window: GoalWindow.rollingDays(count: 7),
            aggregation: GoalAggregation.dailySumThenAverage,
            target: 8000,
          ),
          createdAt: DateTime(2026, 7),
          vectorClock: null,
        ),
      );
      String? factsSeen;
      conversationRepository.sendMessageDelegate =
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
            factsSeen = message;
            await (strategy! as GoalAgentStrategy).processToolCalls(
              toolCalls: [
                toolCall(GoalAgentToolNames.updateGoalReport, {
                  'status': 'offTrack',
                  'oneLiner': 'Behind on the old spec.',
                  'tldr': 'That week slid under target.',
                }, id: 'call-a'),
                toolCall(GoalAgentToolNames.createGoalAd, {
                  'headline': 'Late but not forgotten.',
                  'tone': 'nudge',
                  'animation': 'steady',
                }, id: 'call-b'),
              ],
              manager: conversationManager,
            );
            return null;
          };

      final result = await withClock(
        fixedClock,
        () => workflow.execute(
          agentIdentity: identity,
          runKey: 'run-late',
          // Armed three days ago; processed only now.
          triggerTokens: const {'goal-escalation:2026-08-06'},
          threadId: 'thread-late',
        ),
      );
      expect(result.success, isTrue);
      expect(
        upserts.whereType<GoalNudgeEntity>(),
        isEmpty,
        reason:
            'a superseded-spec wake records history, never a new '
            'banner beside the revised goal',
      );
      expect(
        factsSeen,
        contains('The ORIGINAL statement that armed this period.'),
        reason: 'the period is judged against the spec that armed it',
      );
    },
  );

  test('a wake resolved onto a NON-HEAD active version no-ops before any '
      'inference spend — split-brain approvals cost nothing', () async {
    stubSpec();
    // The escalation period's register was armed under a different,
    // still-ACTIVE version (a disconnected same-ordinal approval).
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-06')),
    ).thenAnswer(
      (_) async => AgentDomainEntity.goalProgress(
        id: goalProgressId(agentId, '2026-08-06'),
        agentId: agentId,
        periodKey: '2026-08-06',
        trackStatus: GoalTrackStatus.atRisk,
        attainment: 0.6,
        dataCoverage: 1,
        satisfied: false,
        specVersionId: '$agentId:spec-v2-loser',
        createdAt: DateTime(2026, 8, 6),
        updatedAt: DateTime(2026, 8, 6),
        vectorClock: null,
      ),
    );
    when(() => repository.getEntity('$agentId:spec-v2-loser')).thenAnswer(
      (_) async => AgentDomainEntity.goalSpecVersion(
        id: '$agentId:spec-v2-loser',
        agentId: agentId,
        version: 2,
        status: GoalSpecVersionStatus.active,
        authoredBy: 'user',
        title: 'Steps (split-brain)',
        statement: 'x',
        criteria: const GoalCriterion.metric(
          criterionId: 'steps',
          dataType: 'cumulative_step_count',
          window: GoalWindow.rollingDays(count: 7),
          aggregation: GoalAggregation.dailySumThenAverage,
          target: 9000,
        ),
        createdAt: DateTime(2026, 8, 6),
        vectorClock: null,
      ),
    );
    var inferenceRan = false;
    conversationRepository.sendMessageDelegate =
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
          inferenceRan = true;
          return null;
        };

    final result = await withClock(
      fixedClock,
      () => workflow.execute(
        agentIdentity: identity,
        runKey: 'run-splitbrain',
        triggerTokens: const {'goal-escalation:2026-08-06'},
        threadId: 'thread-sb',
      ),
    );
    expect(result.success, isTrue);
    expect(inferenceRan, isFalse, reason: 'no model spend on a doomed wake');
    expect(upserts, isEmpty);
  });

  test('persistOutputs: a spec head that moved during the wake fences '
      'every output — nothing publishes beside the revised goal', () async {
    stubSpec();
    _stubBadPrior(repository, agentId, now);
    // The wake derived against v1, but a revision landed v2 meanwhile.
    final version = await repository.getEntity(
      '$agentId:spec-v1',
    ) as GoalSpecVersionEntity?;
    final derivation = await _offTrackDerivation(repository, version!, now);
    when(() => repository.getEntity(goalSpecHeadId(agentId))).thenAnswer(
      (_) async => AgentDomainEntity.goalSpecHead(
        id: goalSpecHeadId(agentId),
        agentId: agentId,
        versionId: '$agentId:spec-v2',
        updatedAt: now,
        vectorClock: null,
      ),
    );
    final strategy = GoalAgentStrategy(
      domainLogger: MockDomainLogger(),
      syncService: syncService,
      agentId: agentId,
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {},
    );
    await strategy.processToolCalls(
      toolCalls: [
        toolCall(GoalAgentToolNames.updateGoalReport, {
          'status': 'offTrack',
          'oneLiner': 'Two days behind on the OLD target.',
          'tldr': 't',
        }, id: 'c1'),
      ],
      manager: conversationManager,
    );

    final finalized = await withClock(
      fixedClock,
      () => workflow.persistOutputs(
        agentId: agentId,
        runKey: 'run-1',
        threadId: 'thread-1',
        strategy: strategy,
        derivation: derivation,
        now: now,
      ),
    );

    expect(finalized.attributionFinalized, isFalse);
    expect(finalized.reportHeadAdvanced, isFalse);
    // The conversation's own message trail (thought/action/toolResult)
    // already landed while the model ran — the fence stops the OUTPUTS:
    // no report, no head move, no banner.
    expect(upserts.whereType<AgentReportEntity>(), isEmpty);
    expect(upserts.whereType<AgentReportHeadEntity>(), isEmpty);
    expect(
      upserts.whereType<GoalNudgeEntity>(),
      isEmpty,
      reason: 'a superseded-spec wake must not publish report or ads',
    );
  });

  test(
    'persistOutputs: an interactive turn fenced by a concurrent revision '
    'fails instead of silently leaving its durable user turn unanswered',
    () async {
      stubSpec();
      _stubBadPrior(repository, agentId, now);
      final version = await repository.getEntity(
        '$agentId:spec-v1',
      ) as GoalSpecVersionEntity?;
      final derivation = await _offTrackDerivation(repository, version!, now);
      when(() => repository.getEntity(goalSpecHeadId(agentId))).thenAnswer(
        (_) async => AgentDomainEntity.goalSpecHead(
          id: goalSpecHeadId(agentId),
          agentId: agentId,
          versionId: '$agentId:spec-v2',
          updatedAt: now,
          vectorClock: null,
        ),
      );
      final strategy = GoalAgentStrategy(
        domainLogger: MockDomainLogger(),
        syncService: syncService,
        agentId: agentId,
        threadId: 'thread-chat',
        runKey: 'run-chat',
        knownAdIds: const {},
      );
      await strategy.processToolCalls(
        toolCalls: [
          toolCall(GoalAgentToolNames.replyToUser, {
            'message': 'This reply belongs to the old goal.',
          }),
        ],
        manager: conversationManager,
      );

      await expectLater(
        withClock(
          fixedClock,
          () => workflow.persistOutputs(
            agentId: agentId,
            runKey: 'run-chat',
            threadId: 'thread-chat',
            strategy: strategy,
            derivation: derivation,
            now: now,
            replyToUser: true,
          ),
        ),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('concurrent spec revision'),
          ),
        ),
      );
      expect(
        upserts.whereType<AgentMessageEntity>().where(
          (message) => message.contentEntryId != null,
        ),
        isEmpty,
      );
      expect(upserts.whereType<AgentMessagePayloadEntity>(), isEmpty);
    },
  );

  test('persistOutputs: a superseded-spec wake keeps its report as history '
      'but touches NO banners and never advances the head', () async {
    stubSpec();
    _stubBadPrior(repository, agentId, now);
    final staleVersion = AgentDomainEntity.goalSpecVersion(
      id: '$agentId:spec-v0',
      agentId: agentId,
      version: 0,
      status: GoalSpecVersionStatus.superseded,
      authoredBy: 'user',
      title: 'Steps (original)',
      statement: 'x',
      criteria: const GoalCriterion.metric(
        criterionId: 'steps',
        dataType: 'cumulative_step_count',
        window: GoalWindow.rollingDays(count: 7),
        aggregation: GoalAggregation.dailySumThenAverage,
        target: 10000,
      ),
      createdAt: DateTime(2026, 7),
      vectorClock: null,
    ) as GoalSpecVersionEntity;
    // Ad-ineligible historical facts over a CURRENT active banner: the
    // deterministic recovery retire must not fire across spec versions.
    final derivation = await _onTrackDerivation(repository, staleVersion, now);
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer(
      (_) async => [
        AgentDomainEntity.goalNudge(
          id: 'ad-current',
          agentId: agentId,
          status: NudgeStatus.active,
          brief: const NudgeBrief(
            headline: 'The revised goal still needs you.',
            tone: NudgeTone.nudge,
            animation: NudgeBannerAnimation.steady,
          ),
          briefDigest: 'd',
          createdAt: DateTime(2026, 8),
          updatedAt: DateTime(2026, 8),
          vectorClock: null,
        ) as GoalNudgeEntity,
      ],
    );
    final strategy = GoalAgentStrategy(
      domainLogger: MockDomainLogger(),
      syncService: syncService,
      agentId: agentId,
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {'ad-current'},
    );
    await strategy.processToolCalls(
      toolCalls: [
        toolCall(GoalAgentToolNames.updateGoalReport, {
          'status': 'onTrack',
          'oneLiner': 'That old week ended fine.',
          'tldr': 't',
        }, id: 'c1'),
        toolCall(GoalAgentToolNames.retireGoalAd, {
          'adId': 'ad-current',
          'reason': 'not mine to touch',
        }, id: 'c2'),
      ],
      manager: conversationManager,
    );

    final persistence = await withClock(
      fixedClock,
      () => workflow.persistOutputs(
        agentId: agentId,
        runKey: 'run-1',
        threadId: 'thread-1',
        strategy: strategy,
        derivation: derivation,
        now: now,
      ),
    );

    expect(persistence.reportHeadAdvanced, isFalse);
    expect(
      upserts.whereType<AgentReportEntity>(),
      hasLength(1),
      reason: 'the historical report row still lands',
    );
    expect(
      upserts.whereType<AgentReportHeadEntity>(),
      isEmpty,
      reason: 'a superseded-spec wake never advances the shared head',
    );
    expect(
      upserts.whereType<GoalNudgeEntity>(),
      isEmpty,
      reason: "the current goal's banner is not this wake's to retire",
    );
  });

  test('persistOutputs: an ad-ineligible status retires every remaining '
      'active ad deterministically — recovery does not depend on the '
      'model calling retire_goal_ad', () async {
    stubSpec();
    _stubBadPrior(repository, agentId, now);
    final version = await repository.getEntity(
      '$agentId:spec-v1',
    ) as GoalSpecVersionEntity?;
    final derivation = await _onTrackDerivation(repository, version!, now);
    GoalNudgeEntity recoveryRow(String id, NudgeStatus status) =>
        AgentDomainEntity.goalNudge(
          id: id,
          agentId: agentId,
          status: status,
          brief: const NudgeBrief(
            headline: 'Still on the couch?',
            tone: NudgeTone.nudge,
            animation: NudgeBannerAnimation.steady,
          ),
          briefDigest: 'd-$id',
          createdAt: DateTime(2026, 8),
          updatedAt: DateTime(2026, 8),
          vectorClock: null,
        ) as GoalNudgeEntity;
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer(
      (_) async => [
        recoveryRow('ad-obsolete', NudgeStatus.active),
        // The snapshot is read INSIDE the output transaction, so a
        // dismissal that landed while the model was thinking is already
        // visible in it — and must be skipped, not retired.
        recoveryRow('ad-just-dismissed', NudgeStatus.dismissed),
      ],
    );
    final strategy = GoalAgentStrategy(
      domainLogger: MockDomainLogger(),
      syncService: syncService,
      agentId: agentId,
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {'ad-obsolete'},
    );
    await strategy.processToolCalls(
      toolCalls: [
        toolCall(GoalAgentToolNames.updateGoalReport, {
          'status': 'onTrack',
          'oneLiner': 'Back on pace.',
          'tldr': 't',
        }, id: 'c1'),
      ],
      manager: conversationManager,
    );

    await withClock(
      fixedClock,
      () => workflow.persistOutputs(
        agentId: agentId,
        runKey: 'run-1',
        threadId: 'thread-1',
        strategy: strategy,
        derivation: derivation,
        now: now,
      ),
    );

    final retired = upserts.whereType<GoalNudgeEntity>().single;
    expect(retired.id, 'ad-obsolete');
    expect(retired.status, NudgeStatus.retired);
    expect(
      retired.provenance['retireReason'],
      'status no longer permits ads',
    );
  });

  test("persistOutputs: on a day whose part is done a slipping goal's "
      'banner retires and no new one is raised — it stays down for the '
      'day', () async {
    stubSpec();
    final version = await repository.getEntity(
      '$agentId:spec-v1',
    ) as GoalSpecVersionEntity?;
    // A weak week, but today's 10,500 steps clear today's 10,000.
    final derivation = await GoalAgentPhaseA(
      repository: repository,
      syncService: MockAgentSyncService(),
      signalReader: _FakeReader(
        GoalSignalWindow(
          quantitativeDailySums: {
            'cumulative_step_count': {
              for (var day = 3; day <= 8; day++)
                DateTime.utc(2026, 8, day): 2000,
              DateTime.utc(2026, 8, 9): 10500,
            },
          },
        ),
      ),
    ).deriveWakeFacts(agentId: agentId, version: version!, now: now);
    // At risk on a first evaluation: the status alone permits a banner.
    expect(derivation.facts.trackStatus, GoalTrackStatus.atRisk);
    expect(
      goalStatusPermitsAutomaticAd(derivation.facts, derivation.priors),
      isTrue,
    );
    expect(derivation.facts.todayPortionMet, isTrue);
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer(
      (_) async => [
        AgentDomainEntity.goalNudge(
          id: 'ad-this-morning',
          agentId: agentId,
          status: NudgeStatus.active,
          brief: const NudgeBrief(
            headline: 'Your pedometer misses you.',
            tone: NudgeTone.nudge,
            animation: NudgeBannerAnimation.steady,
          ),
          briefDigest: 'd-morning',
          createdAt: DateTime(2026, 8, 9, 7),
          updatedAt: DateTime(2026, 8, 9, 7),
          activatedAt: DateTime(2026, 8, 9, 7),
          vectorClock: null,
        ),
      ],
    );
    final strategy = GoalAgentStrategy(
      domainLogger: MockDomainLogger(),
      syncService: syncService,
      agentId: agentId,
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {'ad-this-morning'},
    );
    // The model still reads "off track" and asks for a fresh banner.
    await strategy.processToolCalls(
      toolCalls: [
        toolCall(GoalAgentToolNames.createGoalAd, {
          'headline': 'One more push before bed?',
          'tone': 'nudge',
          'animation': 'steady',
          'accent': 'tide',
        }, id: 'c1'),
      ],
      manager: conversationManager,
    );

    await withClock(
      fixedClock,
      () => workflow.persistOutputs(
        agentId: agentId,
        runKey: 'run-1',
        threadId: 'thread-1',
        strategy: strategy,
        derivation: derivation,
        now: now,
      ),
    );

    final written = upserts.whereType<GoalNudgeEntity>().single;
    expect(written.id, 'ad-this-morning');
    expect(written.status, NudgeStatus.retired);
    expect(
      written.provenance['retireReason'],
      goalTodayPortionMetRetireReason,
      reason: 'the status alone would still permit it; today is the reason',
    );
  });

  test('persistOutputs: an active dismissal cooldown suppresses creates '
      'and reruns; duplicate brief digests collapse to one row', () async {
    final recentlyDismissed = AgentDomainEntity.goalNudge(
      id: 'ad-quiet',
      agentId: agentId,
      status: NudgeStatus.dismissed,
      brief: const NudgeBrief(
        headline: 'dismissed',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'd-quiet',
      createdAt: DateTime(2026, 8),
      updatedAt: DateTime(2026, 8),
      vectorClock: null,
      dismissedAt: now.subtract(const Duration(hours: 2)),
    ) as GoalNudgeEntity;

    Future<GoalAgentStrategy> loaded(
      List<Map<String, dynamic>> creations,
    ) async {
      final strategy = GoalAgentStrategy(
        domainLogger: MockDomainLogger(),
        syncService: syncService,
        agentId: agentId,
        threadId: 'thread-1',
        runKey: 'run-1',
        knownAdIds: const {},
      );
      await strategy.processToolCalls(
        toolCalls: [
          for (final (i, args) in creations.indexed)
            toolCall(GoalAgentToolNames.createGoalAd, args, id: 'c$i'),
        ],
        manager: conversationManager,
      );
      return strategy;
    }

    stubSpec();
    _stubBadPrior(repository, agentId, now);
    final version = await repository.getEntity(
      '$agentId:spec-v1',
    ) as GoalSpecVersionEntity?;
    final derivation = await _offTrackDerivation(
      repository,
      version!,
      now,
    );

    // Cooldown: the model ignored dismissalCooldownActive — persistence
    // must still hold the 24h quiet contract, for creates AND reruns.
    final logger = MockDomainLogger();
    when(
      () => logger.error(
        any(),
        any<Object>(),
        stackTrace: any(named: 'stackTrace'),
        subDomain: any(named: 'subDomain'),
        message: any(named: 'message'),
      ),
    ).thenReturn(null);
    final logged = GoalAgentWorkflow(
      repository: repository,
      syncService: syncService,
      phaseA: GoalAgentPhaseA(
        repository: repository,
        syncService: syncService,
        signalReader: _FakeReader(),
      ),
      conversationRepository: conversationRepository,
      cloudInferenceRepository: cloudInferenceRepository,
      aiConfigRepository: aiConfigRepository,
      domainLogger: logger,
    );
    final rerunning = GoalAgentStrategy(
      domainLogger: MockDomainLogger(),
      syncService: syncService,
      agentId: agentId,
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {'ad-reusable'},
      activeAdIds: const {},
    );
    await rerunning.processToolCalls(
      toolCalls: [
        toolCall(GoalAgentToolNames.createGoalAd, {
          'headline': 'Ignore the quiet.',
          'tone': 'nudge',
          'animation': 'pulse',
        }, id: 'c0'),
        toolCall(GoalAgentToolNames.rerunGoalAd, {
          'adId': 'ad-reusable',
          'reason': 'still great',
        }, id: 'c1'),
      ],
      manager: conversationManager,
    );
    await withClock(
      fixedClock,
      () async {
        when(
          () => repository.getEntitiesByAgentId(
            agentId,
            type: AgentEntityTypes.goalNudge,
          ),
        ).thenAnswer((_) async => [recentlyDismissed]);
        return logged.persistOutputs(
          agentId: agentId,
          runKey: 'run-1',
          threadId: 'thread-1',
          strategy: rerunning,
          derivation: derivation,
          now: now,
        );
      },
    );
    expect(upserts.whereType<GoalNudgeEntity>(), isEmpty);

    // Dedupe: the same copy as a RETIRED library entry → skipped (an
    // in-response duplicate is already blocked by the fresh-active guard).
    const sameWords = NudgeBrief(
      headline: 'Same words.',
      tone: NudgeTone.nudge,
      animation: NudgeBannerAnimation.pulse,
    );
    await withClock(
      fixedClock,
      () async {
        when(
          () => repository.getEntitiesByAgentId(
            agentId,
            type: AgentEntityTypes.goalNudge,
          ),
        ).thenAnswer(
          (_) async => [
            AgentDomainEntity.goalNudge(
              id: 'ad-old-copy',
              agentId: agentId,
              status: NudgeStatus.retired,
              brief: sameWords,
              briefDigest: goalBriefDigest(sameWords),
              createdAt: DateTime(2026, 8),
              updatedAt: DateTime(2026, 8),
              vectorClock: null,
            ) as GoalNudgeEntity,
          ],
        );
        return workflow.persistOutputs(
          agentId: agentId,
          runKey: 'run-1',
          threadId: 'thread-1',
          strategy: await loaded([
            {'headline': 'Same words.', 'tone': 'nudge', 'animation': 'wave'},
          ]),
          derivation: derivation,
          now: now,
        );
      },
    );
    expect(upserts.whereType<GoalNudgeEntity>(), isEmpty);
  });

  test('persistOutputs: an explicit chat ad request overrides dismissal '
      'cooldown, replaces a rated banner, and permits recovery copy', () async {
    stubSpec();
    _stubBadPrior(repository, agentId, now);
    final version = await repository.getEntity(
      '$agentId:spec-v1',
    ) as GoalSpecVersionEntity?;
    final derivation = await _offTrackDerivation(repository, version!, now);

    Future<GoalAgentStrategy> creating(String headline) async {
      final strategy = GoalAgentStrategy(
        domainLogger: MockDomainLogger(),
        syncService: syncService,
        agentId: agentId,
        threadId: 'thread-chat',
        runKey: 'run-chat',
        knownAdIds: const {},
      );
      await strategy.processToolCalls(
        toolCalls: [
          toolCall(GoalAgentToolNames.createGoalAd, {
            'headline': headline,
            'tone': 'nudge',
            'animation': 'pulse',
          }),
        ],
        manager: conversationManager,
      );
      return strategy;
    }

    final dismissed = AgentDomainEntity.goalNudge(
      id: 'ad-dismissed',
      agentId: agentId,
      status: NudgeStatus.dismissed,
      brief: const NudgeBrief(
        headline: 'Quiet now.',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'dismissed-digest',
      createdAt: now.subtract(const Duration(hours: 3)),
      updatedAt: now.subtract(const Duration(hours: 1)),
      vectorClock: null,
      dismissedAt: now.subtract(const Duration(hours: 1)),
    ) as GoalNudgeEntity;
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer((_) async => [dismissed]);

    final postDismissalStrategy = await creating(
      'The requested post-dismissal banner.',
    );
    await withClock(
      fixedClock,
      () => workflow.persistOutputs(
        agentId: agentId,
        runKey: 'run-chat-1',
        threadId: 'thread-chat-1',
        strategy: postDismissalStrategy,
        derivation: derivation,
        now: now,
        replyToUser: true,
        userRequestedAd: true,
        adCreationDiscriminator: 'chat:message-1',
      ),
    );
    final afterDismissal = upserts.whereType<GoalNudgeEntity>().single;
    expect(afterDismissal.status, NudgeStatus.active);
    expect(
      afterDismissal.brief.headline,
      'The requested post-dismissal banner.',
    );
    upserts.clear();

    const ratedBrief = NudgeBrief(
      headline: 'Already rated.',
      tone: NudgeTone.nudge,
      animation: NudgeBannerAnimation.steady,
    );
    final ratedActive = AgentDomainEntity.goalNudge(
      id: 'ad-rated-active',
      agentId: agentId,
      status: NudgeStatus.active,
      brief: ratedBrief,
      briefDigest: goalBriefDigest(ratedBrief),
      createdAt: now.subtract(const Duration(hours: 3)),
      updatedAt: now.subtract(const Duration(hours: 1)),
      vectorClock: null,
      activatedAt: now.subtract(const Duration(hours: 3)),
      ratings: [
        NudgeRating(
          activation: 1,
          ratedAt: now.subtract(const Duration(hours: 1)),
          rating: 4,
        ),
      ],
    ) as GoalNudgeEntity;
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer((_) async => [ratedActive]);

    final postRatingStrategy = await creating('The replacement after rating.');
    await withClock(
      fixedClock,
      () => workflow.persistOutputs(
        agentId: agentId,
        runKey: 'run-chat-2',
        threadId: 'thread-chat-2',
        strategy: postRatingStrategy,
        derivation: derivation,
        now: now,
        replyToUser: true,
        userRequestedAd: true,
        adCreationDiscriminator: 'chat:message-2',
      ),
    );

    final afterRating = upserts.whereType<GoalNudgeEntity>().toList();
    expect(afterRating, hasLength(2));
    final retired = afterRating.singleWhere(
      (nudge) => nudge.id == 'ad-rated-active',
    );
    expect(retired.status, NudgeStatus.retired);
    expect(
      retired.provenance['retireReason'],
      'replaced by explicit chat request',
    );
    final replacement = afterRating.singleWhere(
      (nudge) => nudge.id != 'ad-rated-active',
    );
    expect(replacement.status, NudgeStatus.active);
    expect(replacement.brief.headline, 'The replacement after rating.');

    upserts.clear();
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer((_) async => [ratedActive]);
    final duplicateStrategy = await creating('Already rated.');
    await withClock(
      fixedClock,
      () => workflow.persistOutputs(
        agentId: agentId,
        runKey: 'run-chat-3',
        threadId: 'thread-chat-3',
        strategy: duplicateStrategy,
        derivation: derivation,
        now: now,
        replyToUser: true,
        userRequestedAd: true,
        adCreationDiscriminator: 'chat:message-3',
      ),
    );

    expect(
      upserts.whereType<GoalNudgeEntity>(),
      isEmpty,
      reason: 'a duplicate candidate must not retire the active banner',
    );

    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer((_) async => []);
    final recovering = GoalWakeDerivation(
      version: derivation.version,
      facts: GoalWakeFacts(
        trackStatus: GoalTrackStatus.recovering,
        previousStatus: GoalTrackStatus.atRisk,
        evaluation: derivation.facts.evaluation,
        shortTermAttainment: derivation.facts.shortTermAttainment,
      ),
      periodKey: derivation.periodKey,
      priors: derivation.priors,
      existingToday: derivation.existingToday,
    );
    final recoveryStrategy = await creating(
      'Recovery deserves a banner too.',
    );
    await withClock(
      fixedClock,
      () => workflow.persistOutputs(
        agentId: agentId,
        runKey: 'run-chat-4',
        threadId: 'thread-chat-4',
        strategy: recoveryStrategy,
        derivation: recovering,
        now: now,
        replyToUser: true,
        userRequestedAd: true,
        adCreationDiscriminator: 'chat:message-4',
      ),
    );
    expect(upserts.whereType<GoalNudgeEntity>(), hasLength(1));
    expect(
      upserts.whereType<GoalNudgeEntity>().single.status,
      NudgeStatus.active,
    );
  });

  test('persistOutputs: a fresh active row scopes to its own spec version — '
      'the matching version blocks a new banner, a foreign version does '
      'not', () async {
    stubSpec();
    _stubBadPrior(repository, agentId, now);
    final version = await repository.getEntity(
      '$agentId:spec-v1',
    ) as GoalSpecVersionEntity?;
    final derivation = await _offTrackDerivation(repository, version!, now);

    GoalNudgeEntity freshRow(String id, String specVersionId) =>
        AgentDomainEntity.goalNudge(
          id: id,
          agentId: agentId,
          status: NudgeStatus.active,
          brief: const NudgeBrief(
            headline: 'h',
            tone: NudgeTone.nudge,
            animation: NudgeBannerAnimation.steady,
          ),
          briefDigest: 'd-$id',
          createdAt: now,
          updatedAt: now,
          activatedAt: now,
          vectorClock: null,
          provenance: {'specVersionId': specVersionId},
        ) as GoalNudgeEntity;

    Future<GoalAgentStrategy> creating() async {
      final strategy = GoalAgentStrategy(
        domainLogger: MockDomainLogger(),
        syncService: syncService,
        agentId: agentId,
        threadId: 'thread-1',
        runKey: 'run-1',
        knownAdIds: const {},
      );
      await strategy.processToolCalls(
        toolCalls: [
          toolCall(GoalAgentToolNames.createGoalAd, {
            'headline': 'New copy.',
            'tone': 'nudge',
            'animation': 'steady',
          }, id: 'c1'),
        ],
        manager: conversationManager,
      );
      return strategy;
    }

    // A row provenanced to THIS wake's spec version is visible: it counts
    // as a fresh active and blocks the new create.
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer((_) async => [freshRow('ad-matching', version.id)]);
    final matchingStrategy = await creating();
    await withClock(
      fixedClock,
      () => workflow.persistOutputs(
        agentId: agentId,
        runKey: 'run-1',
        threadId: 'thread-1',
        strategy: matchingStrategy,
        derivation: derivation,
        now: now,
      ),
    );
    expect(
      upserts.whereType<GoalNudgeEntity>(),
      isEmpty,
      reason: 'the same-version fresh active row blocks the new banner',
    );

    // A row provenanced to a DIFFERENT spec version is invisible: it
    // neither blocks the fresh-active guard nor sits in the reuse pool,
    // so the create proceeds.
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer(
      (_) async => [freshRow('ad-foreign', '$agentId:spec-v0')],
    );
    final foreignStrategy = await creating();
    await withClock(
      fixedClock,
      () => workflow.persistOutputs(
        agentId: agentId,
        runKey: 'run-1',
        threadId: 'thread-1',
        strategy: foreignStrategy,
        derivation: derivation,
        now: now,
      ),
    );
    expect(
      upserts.whereType<GoalNudgeEntity>().where(
        (n) => n.id != 'ad-foreign',
      ),
      hasLength(1),
      reason:
          'a foreign-version row is invisible — it never counts as a '
          'fresh active, so a new banner for THIS version lands',
    );
  });

  test('persistOutputs: a superseded-spec wake suppresses rerun requests — '
      'a wake evaluating a historical version must not resurrect any '
      'ad', () async {
    stubSpec();
    _stubBadPrior(repository, agentId, now);
    final staleVersion = AgentDomainEntity.goalSpecVersion(
      id: '$agentId:spec-v0',
      agentId: agentId,
      version: 0,
      status: GoalSpecVersionStatus.superseded,
      authoredBy: 'user',
      title: 'Steps (original)',
      statement: 'x',
      criteria: const GoalCriterion.metric(
        criterionId: 'steps',
        dataType: 'cumulative_step_count',
        window: GoalWindow.rollingDays(count: 7),
        aggregation: GoalAggregation.dailySumThenAverage,
        target: 10000,
      ),
      createdAt: DateTime(2026, 7),
      vectorClock: null,
    ) as GoalSpecVersionEntity;
    final derivation = await _offTrackDerivation(repository, staleVersion, now);

    final strategy = GoalAgentStrategy(
      domainLogger: MockDomainLogger(),
      syncService: syncService,
      agentId: agentId,
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {'ad-retired'},
      activeAdIds: const {},
    );
    await strategy.processToolCalls(
      toolCalls: [
        toolCall(GoalAgentToolNames.rerunGoalAd, {
          'adId': 'ad-retired',
          'reason': 'bring it back',
        }, id: 'c1'),
      ],
      manager: conversationManager,
    );

    await withClock(
      fixedClock,
      () => workflow.persistOutputs(
        agentId: agentId,
        runKey: 'run-1',
        threadId: 'thread-1',
        strategy: strategy,
        derivation: derivation,
        now: now,
      ),
    );

    expect(
      upserts.whereType<GoalNudgeEntity>(),
      isEmpty,
      reason:
          'a superseded-spec wake must not reactivate any ad, even one it '
          'names directly',
    );
  });

  test('persistOutputs: a superseded-spec wake suppresses revision '
      'proposals — approving one would distort the newer goal', () async {
    stubSpec();
    _stubBadPrior(repository, agentId, now);
    final staleVersion = AgentDomainEntity.goalSpecVersion(
      id: '$agentId:spec-v0',
      agentId: agentId,
      version: 0,
      status: GoalSpecVersionStatus.superseded,
      authoredBy: 'user',
      title: 'Steps (original)',
      statement: 'x',
      criteria: const GoalCriterion.metric(
        criterionId: 'steps',
        dataType: 'cumulative_step_count',
        window: GoalWindow.rollingDays(count: 7),
        aggregation: GoalAggregation.dailySumThenAverage,
        target: 10000,
      ),
      createdAt: DateTime(2026, 7),
      vectorClock: null,
    ) as GoalSpecVersionEntity;
    final derivation = await _offTrackDerivation(repository, staleVersion, now);

    final strategy = GoalAgentStrategy(
      domainLogger: MockDomainLogger(),
      syncService: syncService,
      agentId: agentId,
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {},
    );
    await strategy.processToolCalls(
      toolCalls: [
        toolCall(GoalAgentToolNames.proposeGoalRevision, {
          'changes': {'targetValue': 8000},
          'rationale': 'the old target no longer fits',
        }, id: 'c1'),
      ],
      manager: conversationManager,
    );

    await withClock(
      fixedClock,
      () => workflow.persistOutputs(
        agentId: agentId,
        runKey: 'run-1',
        threadId: 'thread-1',
        strategy: strategy,
        derivation: derivation,
        now: now,
      ),
    );

    expect(
      upserts.whereType<ChangeSetEntity>(),
      isEmpty,
      reason:
          'a superseded-spec wake must never mint a ChangeSet against the '
          'revised goal',
    );
  });

  test('persistOutputs: the SAME transition recurring within one day skips '
      'a second create for that deterministic id — the earlier row is '
      'left untouched', () async {
    stubSpec();
    _stubBadPrior(repository, agentId, now);
    final version = await repository.getEntity(
      '$agentId:spec-v1',
    ) as GoalSpecVersionEntity?;
    final derivation = await _offTrackDerivation(repository, version!, now);

    Future<GoalAgentStrategy> creating(String headline) async {
      final strategy = GoalAgentStrategy(
        domainLogger: MockDomainLogger(),
        syncService: syncService,
        agentId: agentId,
        threadId: 'thread-1',
        runKey: 'run-1',
        knownAdIds: const {},
      );
      await strategy.processToolCalls(
        toolCalls: [
          toolCall(GoalAgentToolNames.createGoalAd, {
            'headline': headline,
            'tone': 'nudge',
            'animation': 'steady',
          }, id: 'c1'),
        ],
        manager: conversationManager,
      );
      return strategy;
    }

    // First wake: nothing exists yet, so the create lands and its
    // deterministic id is captured for the second wake below.
    final firstStrategy = await creating('First transition banner.');
    await withClock(
      fixedClock,
      () => workflow.persistOutputs(
        agentId: agentId,
        runKey: 'run-1',
        threadId: 'thread-1',
        strategy: firstStrategy,
        derivation: derivation,
        now: now,
      ),
    );
    final created = upserts.whereType<GoalNudgeEntity>().single;
    upserts.clear();

    // Second wake: the SAME transition recurs (identical period, baseline
    // and spec version), so the deterministic id collides with the
    // earlier row — which is retired, so it does not trip the
    // fresh-active guard first, and the new brief's digest differs, so
    // it does not trip the digest guard first either.
    final priorRow = created.copyWith(
      status: NudgeStatus.retired,
      retiredAt: now.subtract(const Duration(hours: 1)),
    );
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer((_) async => [priorRow]);

    final secondStrategy = await creating(
      'Second transition banner, same day.',
    );
    await withClock(
      fixedClock,
      () => workflow.persistOutputs(
        agentId: agentId,
        runKey: 'run-1',
        threadId: 'thread-1',
        strategy: secondStrategy,
        derivation: derivation,
        now: now,
      ),
    );

    expect(
      upserts.whereType<GoalNudgeEntity>(),
      isEmpty,
      reason:
          "the recurring transition's deterministic id already exists — "
          "no second banner is minted and the earlier row's state is "
          'left alone',
    );
  });

  test('with consumption registered, a failed wake is terminalized as '
      'FAILED — no perpetually open session on the exception path', () async {
    final attribution = MockAiAttributionService();
    getIt
      ..registerSingleton<AiInteractionCapture>(MockAiInteractionCapture())
      ..registerSingleton<AiAttributionService>(attribution);
    addTearDown(getIt.reset);
    final closed = AiWorkAttribution(
      id: 'attr-failed',
      workType: AiWorkType.agentReport,
      status: AiWorkStatus.failed,
      initiator: const AiActorSnapshot(
        type: AiActorType.agent,
        id: agentId,
        displayName: 'Steps goal',
      ),
      trigger: const AiTriggerSnapshot(type: AiTriggerType.automatic),
      startedAt: now,
      completedAt: now,
      vectorClock: null,
    );
    when(
      () => attribution.prepareCompletion(
        attributionId: any(named: 'attributionId'),
        outputs: any(named: 'outputs'),
        status: any(named: 'status'),
        errorCode: any(named: 'errorCode'),
        errorSummary: any(named: 'errorSummary'),
      ),
    ).thenAnswer((_) async => closed);
    when(() => attribution.finalize(any())).thenAnswer((_) async {});

    stubSpec();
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
          temperature = 0.7,
          strategy,
        }) async {
          throw StateError('provider melted');
        };

    final result = await run();
    expect(result.success, isFalse);
    verify(
      () => attribution.prepareCompletion(
        attributionId: any(named: 'attributionId'),
        outputs: any(named: 'outputs'),
        status: AiWorkStatus.failed,
        errorCode: 'StateError',
        errorSummary: any(named: 'errorSummary'),
      ),
    ).called(1);
  });

  test('a finalize failure is contained — the persisted wake still '
      'succeeds and the session is left for recovery', () async {
    final attribution = MockAiAttributionService();
    getIt
      ..registerSingleton<AiInteractionCapture>(MockAiInteractionCapture())
      ..registerSingleton<AiAttributionService>(attribution);
    addTearDown(getIt.reset);
    final envelope = AiWorkAttribution(
      id: 'attr-2',
      workType: AiWorkType.agentReport,
      status: AiWorkStatus.succeeded,
      initiator: const AiActorSnapshot(
        type: AiActorType.agent,
        id: agentId,
        displayName: 'Steps goal',
      ),
      trigger: const AiTriggerSnapshot(type: AiTriggerType.automatic),
      startedAt: now,
      completedAt: now,
      vectorClock: null,
    );
    when(
      () => attribution.prepareCompletion(
        attributionId: any(named: 'attributionId'),
        outputs: any(named: 'outputs'),
      ),
    ).thenAnswer((_) async => envelope);
    when(() => attribution.finalize(any())).thenThrow(StateError('db busy'));

    stubSpec();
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
          temperature = 0.7,
          strategy,
        }) async {
          await (strategy! as GoalAgentStrategy).processToolCalls(
            toolCalls: [
              toolCall(GoalAgentToolNames.updateGoalReport, {
                'status': 'insufficientData',
                'oneLiner': 'No data.',
                'tldr': 'Quiet tracker.',
              }),
            ],
            manager: conversationManager,
          );
          return null;
        };

    final result = await run();
    expect(result.success, isTrue);
    expect(upserts.whereType<AgentReportEntity>(), hasLength(1));
  });

  test("yesterday's register row feeds the FACTS baseline", () async {
    stubSpec();
    stubGlmResolution();
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-08')),
    ).thenAnswer(
      (_) async => AgentDomainEntity.goalProgress(
        id: goalProgressId(agentId, '2026-08-08'),
        agentId: agentId,
        periodKey: '2026-08-08',
        trackStatus: GoalTrackStatus.onTrack,
        attainment: 1,
        dataCoverage: 1,
        satisfied: true,
        specVersionId: '$agentId:spec-v1',
        createdAt: now,
        updatedAt: now,
        vectorClock: null,
      ),
    );
    String? factsSeen;
    conversationRepository.sendMessageDelegate =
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
          factsSeen = message;
          await (strategy! as GoalAgentStrategy).processToolCalls(
            toolCalls: [
              toolCall(GoalAgentToolNames.updateGoalReport, {
                'status': 'insufficientData',
                'oneLiner': 'No data.',
                'tldr': 'Quiet tracker.',
              }),
            ],
            manager: conversationManager,
          );
          return null;
        };

    final result = await run();
    expect(result.success, isTrue);
    expect(factsSeen, contains('"lastReportStatus": "onTrack"'));
  });

  test('the baseline token wins over the prior-day fallback — a same-day '
      'second transition back to the old status still reports', () async {
    stubSpec();
    stubGlmResolution();
    // Yesterday: onTrack. This morning: transitioned to offTrack (reported).
    // Now: back to insufficientData... derived status differs from the
    // token baseline, so the change must surface even though the naive
    // prior-day baseline would also differ here; the discriminating
    // assertion is lastReportStatus = the TOKEN's status, not yesterday's.
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-08')),
    ).thenAnswer(
      (_) async => AgentDomainEntity.goalProgress(
        id: goalProgressId(agentId, '2026-08-08'),
        agentId: agentId,
        periodKey: '2026-08-08',
        trackStatus: GoalTrackStatus.onTrack,
        attainment: 1,
        dataCoverage: 1,
        satisfied: true,
        specVersionId: '$agentId:spec-v1',
        createdAt: now,
        updatedAt: now,
        vectorClock: null,
      ),
    );
    String? factsSeen;
    conversationRepository.sendMessageDelegate =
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
          factsSeen = message;
          await (strategy! as GoalAgentStrategy).processToolCalls(
            toolCalls: [
              toolCall(GoalAgentToolNames.updateGoalReport, {
                'status': 'insufficientData',
                'oneLiner': 'No data.',
                'tldr': 'Quiet tracker.',
              }),
            ],
            manager: conversationManager,
          );
          return null;
        };

    final result = await withClock(
      fixedClock,
      () => workflow.execute(
        agentIdentity: identity,
        runKey: 'run-1',
        triggerTokens: const {
          'goal-escalation:2026-08-09',
          'goal-baseline:offTrack',
        },
        threadId: 'thread-1',
      ),
    );
    expect(result.success, isTrue);
    expect(factsSeen, contains('"lastReportStatus": "offTrack"'));
  });

  test('an older period cannot replace a newer standing report head', () async {
    final strategy = GoalAgentStrategy(
      domainLogger: MockDomainLogger(),
      syncService: syncService,
      agentId: agentId,
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {},
    );
    await strategy.processToolCalls(
      toolCalls: [
        toolCall(GoalAgentToolNames.updateGoalReport, {
          'status': 'insufficientData',
          'oneLiner': 'Old news.',
          'tldr': 'From an overdue period.',
        }),
      ],
      manager: conversationManager,
    );
    // The published report belongs to a NEWER period.
    when(
      () => repository.getLatestReport(agentId, AgentReportScopes.current),
    ).thenAnswer(
      (_) async => AgentDomainEntity.agentReport(
        id: 'report-new',
        agentId: agentId,
        scope: AgentReportScopes.current,
        createdAt: now,
        vectorClock: null,
        content: 'current standing',
        provenance: const <String, Object?>{'periodKey': '2026-08-09'},
      ) as AgentReportEntity,
    );
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer((_) async => []);

    stubSpec();
    final version = await repository.getEntity(
      '$agentId:spec-v1',
    ) as GoalSpecVersionEntity?;
    final oldDerivation =
        await GoalAgentPhaseA(
          repository: repository,
          syncService: MockAgentSyncService(),
          signalReader: _FakeReader(),
        ).deriveWakeFacts(
          agentId: agentId,
          version: version!,
          now: DateTime(2026, 8, 6, 23),
        );
    final persistence = await withClock(
      fixedClock,
      () => workflow.persistOutputs(
        agentId: agentId,
        runKey: 'run-1',
        threadId: 'thread-1',
        strategy: strategy,
        derivation: oldDerivation,
        now: now,
      ),
    );
    // The report row itself lands (history), but the head stays put.
    expect(persistence.reportHeadAdvanced, isFalse);
    expect(upserts.whereType<AgentReportEntity>(), hasLength(1));
    expect(upserts.whereType<AgentReportHeadEntity>(), isEmpty);
  });

  test('a fresh active ad blocks a second create, but the retire+create '
      'swap stays legal', () async {
    GoalNudgeEntity activeRow(String id) => AgentDomainEntity.goalNudge(
      id: id,
      agentId: agentId,
      status: NudgeStatus.active,
      brief: const NudgeBrief(
        headline: 'live',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'd-$id',
      createdAt: DateTime(2026, 8),
      updatedAt: DateTime(2026, 8),
      vectorClock: null,
      activatedAt: now.subtract(const Duration(hours: 2)),
    ) as GoalNudgeEntity;
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer((_) async => [activeRow('ad-live')]);
    when(
      () => repository.getEntity('ad-live'),
    ).thenAnswer((_) async => activeRow('ad-live'));

    stubSpec();
    _stubBadPrior(repository, agentId, now);
    final version = await repository.getEntity(
      '$agentId:spec-v1',
    ) as GoalSpecVersionEntity?;
    final derivation = await _offTrackDerivation(repository, version!, now);

    Future<GoalAgentStrategy> strategyWith(
      List<ToolCall> calls,
    ) async {
      final strategy = GoalAgentStrategy(
        domainLogger: MockDomainLogger(),
        syncService: syncService,
        agentId: agentId,
        threadId: 'thread-1',
        runKey: 'run-1',
        knownAdIds: const {'ad-live'},
      );
      await strategy.processToolCalls(
        toolCalls: calls,
        manager: conversationManager,
      );
      return strategy;
    }

    // Second ad while one is fresh and active: suppressed.
    await withClock(
      fixedClock,
      () async => workflow.persistOutputs(
        agentId: agentId,
        runKey: 'run-1',
        threadId: 'thread-1',
        strategy: await strategyWith([
          toolCall(GoalAgentToolNames.createGoalAd, {
            'headline': 'A second banner.',
            'tone': 'nudge',
            'animation': 'pulse',
          }),
        ]),
        derivation: derivation,
        now: now,
      ),
    );
    expect(upserts.whereType<GoalNudgeEntity>(), isEmpty);

    // Retire + create in one wake: the swap is the P14 pattern and legal.
    await withClock(
      fixedClock,
      () async => workflow.persistOutputs(
        agentId: agentId,
        runKey: 'run-1',
        threadId: 'thread-1',
        strategy: await strategyWith([
          toolCall(GoalAgentToolNames.retireGoalAd, {
            'adId': 'ad-live',
            'reason': 'dimension satisfied',
          }, id: 'c1'),
          toolCall(GoalAgentToolNames.createGoalAd, {
            'headline': 'Sell the failing criterion.',
            'tone': 'nudge',
            'animation': 'pulse',
          }, id: 'c2'),
        ]),
        derivation: derivation,
        now: now,
      ),
    );
    final written = upserts.whereType<GoalNudgeEntity>().toList();
    expect(written, hasLength(2));
    expect(
      written.singleWhere((n) => n.id == 'ad-live').status,
      NudgeStatus.retired,
    );
    expect(
      written.singleWhere((n) => n.id != 'ad-live').status,
      NudgeStatus.active,
    );
  });

  test('persistOutputs: a rerun while a fresh active ad is showing is '
      'suppressed and logged, leaving both rows untouched', () async {
    final live = AgentDomainEntity.goalNudge(
      id: 'ad-live',
      agentId: agentId,
      status: NudgeStatus.active,
      brief: const NudgeBrief(
        headline: 'The krill will not catch themselves.',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'd-live',
      createdAt: DateTime(2026, 8),
      updatedAt: DateTime(2026, 8),
      vectorClock: null,
      activatedAt: now.subtract(const Duration(hours: 2)),
    ) as GoalNudgeEntity;
    final library = AgentDomainEntity.goalNudge(
      id: 'ad-sardines',
      agentId: agentId,
      status: NudgeStatus.retired,
      brief: const NudgeBrief(
        headline: 'Sardine run at dawn.',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'd-sardines',
      createdAt: DateTime(2026, 8),
      updatedAt: DateTime(2026, 8),
      vectorClock: null,
    ) as GoalNudgeEntity;
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer((_) async => [live, library]);

    stubSpec();
    _stubBadPrior(repository, agentId, now);
    final version = await repository.getEntity(
      '$agentId:spec-v1',
    ) as GoalSpecVersionEntity?;
    final derivation = await _offTrackDerivation(repository, version!, now);

    final logger = MockDomainLogger();
    when(
      () => logger.error(
        any(),
        any<Object>(),
        stackTrace: any(named: 'stackTrace'),
        subDomain: any(named: 'subDomain'),
        message: any(named: 'message'),
      ),
    ).thenReturn(null);
    final logged = GoalAgentWorkflow(
      repository: repository,
      syncService: syncService,
      phaseA: GoalAgentPhaseA(
        repository: repository,
        syncService: syncService,
        signalReader: _FakeReader(),
      ),
      conversationRepository: conversationRepository,
      cloudInferenceRepository: cloudInferenceRepository,
      aiConfigRepository: aiConfigRepository,
      domainLogger: logger,
    );
    final strategy = GoalAgentStrategy(
      domainLogger: MockDomainLogger(),
      syncService: syncService,
      agentId: agentId,
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {'ad-live', 'ad-sardines'},
      activeAdIds: const {'ad-live'},
    );
    await strategy.processToolCalls(
      toolCalls: [
        toolCall(GoalAgentToolNames.rerunGoalAd, {
          'adId': 'ad-sardines',
          'reason': 'the colony loved it',
        }),
      ],
      manager: conversationManager,
    );
    expect(
      strategy.rerunRequests.map((action) => action.adId),
      ['ad-sardines'],
      reason: 'the tool call itself is valid; only persistence refuses it',
    );

    await withClock(
      fixedClock,
      () => logged.persistOutputs(
        agentId: agentId,
        runKey: 'run-1',
        threadId: 'thread-1',
        strategy: strategy,
        derivation: derivation,
        now: now,
      ),
    );

    expect(
      upserts.whereType<GoalNudgeEntity>(),
      isEmpty,
      reason: 'the retired ad stays retired and the live one stays live',
    );
    verify(
      () => logger.error(
        LogDomain.agentWorkflow,
        'rerun suppressed: a fresh active ad already exists',
        stackTrace: any(named: 'stackTrace'),
        subDomain: any(named: 'subDomain'),
        message: any(named: 'message'),
      ),
    ).called(1);
  });

  test('a failed wake re-arms its escalation with a later deadline so the '
      'period is retried', () async {
    stubSpec();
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
          temperature = 0.7,
          strategy,
        }) async {
          throw StateError('provider melted');
        };
    final result = await run();
    expect(result.success, isFalse);
    final rearmed = upserts.whereType<ScheduledWakeEntity>().singleWhere(
      (w) => isGoalEscalationWorkspace(w.workspaceKey),
    );
    expect(rearmed.status, ScheduledWakeStatus.pending);
    expect(rearmed.scheduledAt, now.toUtc());
    expect(rearmed.triggerTokens, contains('goal-escalation:2026-08-09'));
  });

  // Regression: a revoked key re-armed at `now` and was retried on every
  // scheduler pass, forever, while nothing could change until the user did.
  for (final (refusal, error) in [
    (
      'its API key',
      'Gemini streaming error 400 for model gemini-3-flash: '
          '{"error": {"message": "API key not valid. Please pass a valid '
          'API key.", "status": "INVALID_ARGUMENT"}}. '
          'If rate-limited (429), wait and retry.',
    ),
    // An empty account cannot succeed until the user tops it up either.
    (
      'an empty account',
      'Gemini streaming error 429 for model gemini-3-flash: '
          '{"error": {"message": "Your prepayment credits are depleted"}}',
    ),
  ]) {
    test(
      'a wake refused for $refusal re-arms hours later, not at once',
      () async {
        stubSpec();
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
              temperature = 0.7,
              strategy,
            }) async {
              throw Exception(error);
            };

        final result = await run();

        expect(result.success, isFalse);
        final rearmed = upserts.whereType<ScheduledWakeEntity>().singleWhere(
          (w) => isGoalEscalationWorkspace(w.workspaceKey),
        );
        expect(
          rearmed.scheduledAt,
          now.add(GoalAgentWorkflow.authenticationFailureRetryDelay).toUtc(),
        );
        // Deferring the retry must not stamp the record as edited in the
        // future: updatedAt is when the re-arm happened.
        expect(rearmed.updatedAt, now);
      },
    );
  }

  test('offTrack with no fresh ad and no cooldown forces exactly one ad '
      'retry restricted to the ad tools', () async {
    stubSpec();
    stubGlmResolution();
    // Bad week + a bad prior register row → grace exhausted → offTrack.
    workflow = _offTrackWorkflow(
      repository,
      syncService,
      conversationRepository,
      cloudInferenceRepository,
      aiConfigRepository,
    );
    _stubBadPrior(repository, agentId, now);

    conversationRepository.maxDelegateCalls = 3;
    final callTools = <List<String>>[];
    conversationRepository.sendMessageDelegate =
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
          callTools.add([for (final t in tools!) t.function.name]);
          if (callTools.length == 2) {
            expect(
              message,
              contains('The goal is offTrack'),
              reason: 'the forced-ad prompt names the ACTUAL status',
            );
          }
          if (callTools.length == 1) {
            // The model reports but "forgets" the required ad.
            await (strategy! as GoalAgentStrategy).processToolCalls(
              toolCalls: [
                toolCall(GoalAgentToolNames.updateGoalReport, {
                  'status': 'offTrack',
                  'oneLiner': 'Averaging 6k of 10k.',
                  'tldr': 'The week slid under target.',
                }),
              ],
              manager: conversationManager,
            );
          } else {
            await (strategy! as GoalAgentStrategy).processToolCalls(
              toolCalls: [
                toolCall(GoalAgentToolNames.createGoalAd, {
                  'headline': 'Your inner couch potato is winning.',
                  'tone': 'nudge',
                  'animation': 'pulse',
                }),
              ],
              manager: conversationManager,
            );
          }
          return const InferenceUsage(inputTokens: 500, outputTokens: 50);
        };

    final result = await run();
    expect(result.success, isTrue);
    expect(callTools, hasLength(2), reason: 'primary + one forced ad retry');
    expect(
      callTools.last.toSet(),
      {GoalAgentToolNames.createGoalAd, GoalAgentToolNames.rerunGoalAd},
      reason: 'the retry restricts the surface to the ad tools',
    );
    expect(upserts.whereType<GoalNudgeEntity>(), hasLength(1));
    final usage = upserts.whereType<WakeTokenUsageEntity>().single;
    expect(usage.inputTokens, 1000, reason: 'primary + ad-retry merged');
  });

  test(
    'a new at-risk goal gets its first banner without waiting for a trend',
    () async {
      stubSpec();
      stubGlmResolution();
      workflow = _offTrackWorkflow(
        repository,
        syncService,
        conversationRepository,
        cloudInferenceRepository,
        aiConfigRepository,
      );
      conversationRepository.maxDelegateCalls = 3;
      var calls = 0;
      conversationRepository.sendMessageDelegate =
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
            calls++;
            if (calls == 1) {
              await (strategy! as GoalAgentStrategy).processToolCalls(
                toolCalls: [
                  toolCall(GoalAgentToolNames.updateGoalReport, {
                    'status': 'atRisk',
                    'oneLiner': 'The first window starts behind.',
                    'tldr': 'Two walks will recover the window.',
                  }),
                ],
                manager: conversationManager,
              );
            } else {
              await (strategy! as GoalAgentStrategy).processToolCalls(
                toolCalls: [
                  toolCall(GoalAgentToolNames.createGoalAd, {
                    'headline': 'Your trainers are waiting.',
                    'tone': 'nudge',
                    'animation': 'pulse',
                  }),
                ],
                manager: conversationManager,
              );
            }
            return null;
          };

      final result = await run(triggerTokens: const {});

      expect(result.success, isTrue);
      expect(calls, 2, reason: 'primary evaluation + required first banner');
      expect(upserts.whereType<GoalNudgeEntity>(), hasLength(1));
    },
  );

  test('a fresh question banner is not the status banner P5 requires — the '
      'pinned ad retry still fires (ADR 0146)', () async {
    stubSpec();
    stubGlmResolution();
    workflow = _offTrackWorkflow(
      repository,
      syncService,
      conversationRepository,
      cloudInferenceRepository,
      aiConfigRepository,
    );
    _stubBadPrior(repository, agentId, now);
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer(
      (_) async => [
        AgentDomainEntity.goalNudge(
          id: 'question-live',
          agentId: agentId,
          status: NudgeStatus.active,
          brief: const NudgeBrief(
            headline: 'Your coach has a question',
            tone: NudgeTone.encourage,
            animation: NudgeBannerAnimation.steady,
          ),
          briefDigest: 'd-question',
          createdAt: DateTime(2026, 8),
          updatedAt: DateTime(2026, 8),
          vectorClock: null,
          activatedAt: now.subtract(const Duration(hours: 2)),
          provenance: const {
            goalNudgeTriggerKey: goalNudgeQuestionTrigger,
          },
        ) as GoalNudgeEntity,
      ],
    );
    final calls = <String>[];
    conversationRepository
      ..maxDelegateCalls = 3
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
            calls.add(message);
            if (calls.length > 1) return null;
            await (strategy! as GoalAgentStrategy).processToolCalls(
              toolCalls: [
                toolCall(GoalAgentToolNames.updateGoalReport, {
                  'status': 'offTrack',
                  'oneLiner': 'Averaging 6k of 10k.',
                  'tldr': 'The week slid under target.',
                }),
              ],
              manager: conversationManager,
            );
            return null;
          };
    final result = await run();
    expect(result.success, isTrue);
    expect(
      calls,
      hasLength(2),
      reason: 'primary + the forced ad retry a fresh status ad would spare',
    );
  });

  test('a fresh active ad satisfies the P5 requirement — no forced ad '
      'retry fires', () async {
    stubSpec();
    stubGlmResolution();
    workflow = _offTrackWorkflow(
      repository,
      syncService,
      conversationRepository,
      cloudInferenceRepository,
      aiConfigRepository,
    );
    _stubBadPrior(repository, agentId, now);
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer(
      (_) async => [
        AgentDomainEntity.goalNudge(
          id: 'ad-live',
          agentId: agentId,
          status: NudgeStatus.active,
          brief: const NudgeBrief(
            headline: 'live',
            tone: NudgeTone.nudge,
            animation: NudgeBannerAnimation.steady,
          ),
          briefDigest: 'd-live',
          createdAt: DateTime(2026, 8),
          updatedAt: DateTime(2026, 8),
          vectorClock: null,
          activatedAt: now.subtract(const Duration(hours: 2)),
        ) as GoalNudgeEntity,
      ],
    );
    var calls = 0;
    conversationRepository
      ..maxDelegateCalls = 3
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
            calls++;
            await (strategy! as GoalAgentStrategy).processToolCalls(
              toolCalls: [
                toolCall(GoalAgentToolNames.updateGoalReport, {
                  'status': 'offTrack',
                  'oneLiner': 'Averaging 6k of 10k.',
                  'tldr': 'The week slid under target.',
                }),
              ],
              manager: conversationManager,
            );
            return null;
          };
    final result = await run();
    expect(result.success, isTrue);
    expect(calls, 1, reason: 'the fresh active ad already satisfies P5');
  });

  test('a throwing forced-ad retry is contained — the wake still '
      'persists its report', () async {
    stubSpec();
    stubGlmResolution();
    workflow = _offTrackWorkflow(
      repository,
      syncService,
      conversationRepository,
      cloudInferenceRepository,
      aiConfigRepository,
    );
    _stubBadPrior(repository, agentId, now);
    var calls = 0;
    conversationRepository
      ..maxDelegateCalls = 3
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
            calls++;
            if (calls == 2) throw StateError('retry melted');
            await (strategy! as GoalAgentStrategy).processToolCalls(
              toolCalls: [
                toolCall(GoalAgentToolNames.updateGoalReport, {
                  'status': 'offTrack',
                  'oneLiner': 'Averaging 6k of 10k.',
                  'tldr': 'The week slid under target.',
                }),
              ],
              manager: conversationManager,
            );
            return null;
          };
    final result = await run();
    expect(result.success, isTrue);
    expect(calls, 2);
    expect(upserts.whereType<AgentReportEntity>(), hasLength(1));
  });

  test('a failing escalation re-arm is itself contained', () async {
    stubSpec();
    stubGlmResolution();
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      final entity = invocation.positionalArguments.first as AgentDomainEntity;
      if (entity is ScheduledWakeEntity) throw StateError('db locked');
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
          temperature = 0.7,
          strategy,
        }) async {
          throw StateError('provider melted');
        };
    final result = await run();
    expect(result.success, isFalse);
    expect(result.error, 'Goal Phase B workflow failed (StateError)');
  });

  test('persistOutputs: an ineligible status suppresses ads, an atRisk '
      'worsening trend permits them, and banner copy is sanitized', () async {
    stubSpec();
    final version = await repository.getEntity(
      '$agentId:spec-v1',
    ) as GoalSpecVersionEntity?;
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer((_) async => []);

    Future<GoalAgentStrategy> creatingWithTagline(
      String headline, [
      String? tagline,
    ]) async {
      final strategy = GoalAgentStrategy(
        domainLogger: MockDomainLogger(),
        syncService: syncService,
        agentId: agentId,
        threadId: 'thread-1',
        runKey: 'run-1',
        knownAdIds: const {},
      );
      await strategy.processToolCalls(
        toolCalls: [
          toolCall(GoalAgentToolNames.createGoalAd, {
            'headline': headline,
            'tagline': ?tagline,
            'tone': 'nudge',
            'animation': 'pulse',
          }),
        ],
        manager: conversationManager,
      );
      return strategy;
    }

    Future<GoalAgentStrategy> creating(String headline) =>
        creatingWithTagline(headline);

    // insufficientData (default fake reader): the model's ad is refused —
    // and a rerun of a retired library ad is refused the same way.
    final retiredLibraryAd = AgentDomainEntity.goalNudge(
      id: 'ad-lib',
      agentId: agentId,
      status: NudgeStatus.retired,
      brief: const NudgeBrief(
        headline: 'old',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'd-lib',
      createdAt: DateTime(2026, 8),
      updatedAt: DateTime(2026, 8),
      vectorClock: null,
    ) as GoalNudgeEntity;
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer((_) async => [retiredLibraryAd]);
    final rerunning = GoalAgentStrategy(
      domainLogger: MockDomainLogger(),
      syncService: syncService,
      agentId: agentId,
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {'ad-lib'},
      activeAdIds: const {},
    );
    await rerunning.processToolCalls(
      toolCalls: [
        toolCall(GoalAgentToolNames.rerunGoalAd, {
          'adId': 'ad-lib',
          'reason': 'bring it back',
        }),
      ],
      manager: conversationManager,
    );
    await withClock(
      fixedClock,
      () async => workflow.persistOutputs(
        agentId: agentId,
        runKey: 'run-1',
        threadId: 'thread-1',
        strategy: rerunning,
        derivation: await GoalAgentPhaseA(
          repository: repository,
          syncService: MockAgentSyncService(),
          signalReader: _FakeReader(),
        ).deriveWakeFacts(agentId: agentId, version: version!, now: now),
        now: now,
      ),
    );
    expect(upserts.whereType<GoalNudgeEntity>(), isEmpty);
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer((_) async => []);

    // insufficientData (default fake reader): the model's ad is refused.
    await withClock(
      fixedClock,
      () async => workflow.persistOutputs(
        agentId: agentId,
        runKey: 'run-1',
        threadId: 'thread-1',
        strategy: await creating('No data, but here is a banner anyway.'),
        derivation: await GoalAgentPhaseA(
          repository: repository,
          syncService: MockAgentSyncService(),
          signalReader: _FakeReader(),
        ).deriveWakeFacts(agentId: agentId, version: version!, now: now),
        now: now,
      ),
    );
    expect(upserts.whereType<GoalNudgeEntity>(), isEmpty);

    // At risk without a three-day decline is ineligible for an automatic ad,
    // but the same structured create action is honored when it comes from an
    // interactive turn: the user explicitly asked for the banner.
    final firstAtRisk = await _offTrackDerivation(repository, version!, now);
    final steadyAtRisk = GoalWakeDerivation(
      version: firstAtRisk.version,
      facts: firstAtRisk.facts,
      periodKey: firstAtRisk.periodKey,
      priors: [
        AgentDomainEntity.goalProgress(
          id: goalProgressId(agentId, '2026-08-08'),
          agentId: agentId,
          periodKey: '2026-08-08',
          trackStatus: GoalTrackStatus.atRisk,
          attainment: firstAtRisk.facts.evaluation.attainment,
          dataCoverage: 1,
          satisfied: false,
          specVersionId: version.id,
          createdAt: now.subtract(const Duration(days: 1)),
          updatedAt: now.subtract(const Duration(days: 1)),
          vectorClock: null,
        ) as GoalProgressEntity,
      ],
      existingToday: firstAtRisk.existingToday,
    );
    expect(steadyAtRisk.facts.trackStatus, GoalTrackStatus.atRisk);
    await withClock(
      fixedClock,
      () async => workflow.persistOutputs(
        agentId: agentId,
        runKey: 'run-1',
        threadId: 'thread-1',
        strategy: await creating('Automatic at-risk banner.'),
        derivation: steadyAtRisk,
        now: now,
      ),
    );
    expect(upserts.whereType<GoalNudgeEntity>(), isEmpty);

    await withClock(
      fixedClock,
      () async => workflow.persistOutputs(
        agentId: agentId,
        runKey: 'run-chat',
        threadId: 'thread-chat',
        strategy: await creating('One more walk. Make it count.'),
        derivation: steadyAtRisk,
        now: now,
        replyToUser: true,
        userRequestedAd: true,
        adCreationDiscriminator: 'chat:message-1',
      ),
    );
    final requested = upserts.whereType<GoalNudgeEntity>().single;
    expect(requested.status, NudgeStatus.active);
    expect(requested.brief.headline, 'One more walk. Make it count.');
    upserts.clear();

    // atRisk with a strictly worsening trend (good prior days, bad today):
    // eligible — and the persisted copy is sanitized.
    for (final (period, attainment) in [
      ('2026-08-08', 0.85),
      ('2026-08-07', 0.9),
    ]) {
      when(
        () => repository.getEntity(goalProgressId(agentId, period)),
      ).thenAnswer(
        (_) async => AgentDomainEntity.goalProgress(
          id: goalProgressId(agentId, period),
          agentId: agentId,
          periodKey: period,
          trackStatus: GoalTrackStatus.onTrack,
          attainment: attainment,
          dataCoverage: 1,
          satisfied: true,
          specVersionId: '$agentId:spec-v1',
          createdAt: now,
          updatedAt: now,
          vectorClock: null,
        ),
      );
    }
    final atRisk = await _offTrackDerivation(repository, version, now);
    expect(atRisk.facts.trackStatus, GoalTrackStatus.atRisk);
    await withClock(
      fixedClock,
      () async => workflow.persistOutputs(
        agentId: agentId,
        runKey: 'run-1',
        threadId: 'thread-1',
        strategy: await creatingWithTagline(
          'Lace up (id: 123e4567-e89b-12d3-a456-426614174000)',
          'Six quiet days (123e4567-e89b-12d3-a456-426614174000)',
        ),
        derivation: atRisk,
        now: now,
      ),
    );
    final nudge = upserts.whereType<GoalNudgeEntity>().single;
    expect(nudge.brief.headline, 'Lace up');
    expect(nudge.brief.tagline, 'Six quiet days');
    expect(nudge.briefDigest, goalBriefDigest(nudge.brief));
  });

  test('an unresolvable provider re-arms the escalation — configuring it '
      'later must retry the period', () async {
    stubSpec();
    when(
      () => aiConfigRepository.getConfigsByType(AiConfigType.model),
    ).thenAnswer((_) async => []);
    final result = await run();
    expect(result.success, isFalse);
    final rearmed = upserts.whereType<ScheduledWakeEntity>().singleWhere(
      (w) => isGoalEscalationWorkspace(w.workspaceKey),
    );
    expect(rearmed.status, ScheduledWakeStatus.pending);
  });

  test('a bookkeeping failure after committed outputs neither fails the '
      'wake nor re-arms the escalation', () async {
    stubSpec();
    stubGlmResolution();
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      final entity = invocation.positionalArguments.first as AgentDomainEntity;
      if (entity is WakeTokenUsageEntity) throw StateError('outbox rejected');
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
          temperature = 0.7,
          strategy,
        }) async {
          await (strategy! as GoalAgentStrategy).processToolCalls(
            toolCalls: [
              toolCall(GoalAgentToolNames.updateGoalReport, {
                'status': 'insufficientData',
                'oneLiner': 'No data.',
                'tldr': 'Quiet tracker.',
              }),
            ],
            manager: conversationManager,
          );
          return const InferenceUsage(inputTokens: 100, outputTokens: 10);
        };
    final result = await run();
    expect(
      result.success,
      isTrue,
      reason:
          'outputs committed — bookkeeping '
          'must not fail the wake',
    );
    expect(upserts.whereType<AgentReportEntity>(), hasLength(1));
    expect(
      upserts.whereType<ScheduledWakeEntity>().where(
        (w) => isGoalEscalationWorkspace(w.workspaceKey),
      ),
      isEmpty,
      reason: 'no re-arm: the wake must not be re-billed',
    );
  });

  test('an interactive reply committed before an outbox failure completes '
      'without retrying inference', () async {
    stubSpec();
    stubGlmResolution();
    syncService = (MockAgentSyncService()
      ..transactionDelegate = commitThenThrowTransaction);
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      upserts.add(invocation.positionalArguments.first as AgentDomainEntity);
    });
    workflow = GoalAgentWorkflow(
      domainLogger: MockDomainLogger(),
      repository: repository,
      syncService: syncService,
      phaseA: GoalAgentPhaseA(
        repository: repository,
        syncService: syncService,
        signalReader: _FakeReader(),
      ),
      conversationRepository: conversationRepository,
      cloudInferenceRepository: cloudInferenceRepository,
      aiConfigRepository: aiConfigRepository,
    );
    final replyId = goalAgentReplyMessageId(agentId, 'chat-run');
    when(() => repository.getEntity(replyId)).thenAnswer((_) async {
      final replies = upserts.whereType<AgentMessageEntity>().where(
        (message) => message.id == replyId,
      );
      return replies.isEmpty ? null : replies.single;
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
          temperature = 0.7,
          strategy,
        }) async {
          await (strategy! as GoalAgentStrategy).processToolCalls(
            toolCalls: [
              toolCall(GoalAgentToolNames.replyToUser, {
                'message': 'One more walk closes the gap.',
              }),
            ],
            manager: conversationManager,
          );
          return const InferenceUsage(inputTokens: 100, outputTokens: 10);
        };

    final result = await withClock(
      fixedClock,
      () => workflow.execute(
        agentIdentity: identity,
        runKey: 'chat-run',
        triggerTokens: const {},
        threadId: 'chat',
        pendingUserMessage: 'How am I doing?',
      ),
    );

    expect(result.success, isTrue);
    expect(conversationRepository.sendMessageDelegateCallCount, 1);
    expect(
      upserts.whereType<AgentMessageEntity>().where(
        (message) => message.id == replyId,
      ),
      hasLength(1),
    );
  });

  test('an overdue period stamps the head with the PERIOD end, so '
      'cross-device LWW orders concurrent heads by period', () async {
    final strategy = GoalAgentStrategy(
      domainLogger: MockDomainLogger(),
      syncService: syncService,
      agentId: agentId,
      threadId: 'thread-1',
      runKey: 'run-1',
      knownAdIds: const {},
    );
    await strategy.processToolCalls(
      toolCalls: [
        toolCall(GoalAgentToolNames.updateGoalReport, {
          'status': 'insufficientData',
          'oneLiner': 'Old period.',
          'tldr': 'Overdue evaluation.',
        }),
      ],
      manager: conversationManager,
    );
    when(
      () => repository.getEntitiesByAgentId(
        agentId,
        type: AgentEntityTypes.goalNudge,
      ),
    ).thenAnswer((_) async => []);
    stubSpec();
    final version = await repository.getEntity(
      '$agentId:spec-v1',
    ) as GoalSpecVersionEntity?;
    final oldDerivation =
        await GoalAgentPhaseA(
          repository: repository,
          syncService: MockAgentSyncService(),
          signalReader: _FakeReader(),
        ).deriveWakeFacts(
          agentId: agentId,
          version: version!,
          now: DateTime(2026, 8, 6, 23),
        );
    await withClock(
      fixedClock,
      () => workflow.persistOutputs(
        agentId: agentId,
        runKey: 'run-1',
        threadId: 'thread-1',
        strategy: strategy,
        derivation: oldDerivation,
        now: now,
      ),
    );
    final head = upserts.whereType<AgentReportHeadEntity>().single;
    expect(
      head.updatedAt,
      DateTime.utc(2026, 8, 6, 23, 59, 59),
      reason: 'UTC, so period order is timezone-independent across devices',
    );
  });

  test('a chat request to change the report forces one pinned '
      'update_goal_report retry that names the chat rewrite', () async {
    // The reported bug: the model answers in chat, promises a better report,
    // and the stored report is never touched. Nothing but the detail page's
    // refresh token used to force the tool call.
    stubSpec();
    stubGlmResolution();
    // A chat wake re-bases previousStatus to the PRIOR DAY's row (only the
    // detail-page refresh token reads today's), so the prior day is what has
    // to match for `statusTransitioned` to be false — otherwise a missing
    // baseline forces the report on its own and this test proves nothing.
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-08')),
    ).thenAnswer(
      (_) async => AgentDomainEntity.goalProgress(
        id: goalProgressId(agentId, '2026-08-08'),
        agentId: agentId,
        periodKey: '2026-08-08',
        trackStatus: GoalTrackStatus.insufficientData,
        attainment: 0,
        dataCoverage: 0,
        satisfied: false,
        specVersionId: '$agentId:spec-v1',
        createdAt: now,
        updatedAt: now,
        vectorClock: null,
      ),
    );
    conversationRepository.maxDelegateCalls = 2;
    var calls = 0;
    String? forcedInstruction;
    conversationRepository.sendMessageDelegate =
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
          calls += 1;
          if (calls == 1) {
            // The FACTS block spells the requirement out to the model.
            expect(
              message,
              contains(
                'USER EXPLICITLY ASKED FOR THE STANDING REPORT TO '
                'CHANGE',
              ),
            );
            // The model replies and forgets the tool — the whole bug.
            await (strategy! as GoalAgentStrategy).processToolCalls(
              toolCalls: [
                toolCall(GoalAgentToolNames.replyToUser, {
                  'message': "Sure — I'll tighten it up.",
                }),
              ],
              manager: conversationManager,
            );
            return null;
          }
          forcedInstruction = message;
          expect(
            [for (final tool in tools!) tool.function.name],
            [GoalAgentToolNames.updateGoalReport],
          );
          expect(toolChoice, isNotNull);
          await (strategy! as GoalAgentStrategy).processToolCalls(
            toolCalls: [
              toolCall(GoalAgentToolNames.updateGoalReport, {
                'status': 'insufficientData',
                'oneLiner': 'Three short sections instead of one block.',
                'tldr': 'Rewritten shorter, as asked.',
              }),
            ],
            manager: conversationManager,
          );
          return null;
        };

    final result = await withClock(
      fixedClock,
      () => workflow.execute(
        agentIdentity: identity,
        runKey: 'chat-run',
        triggerTokens: const {},
        threadId: 'chat',
        pendingUserMessage: 'Please make the report less of a wall of text.',
      ),
    );

    expect(result.success, isTrue);
    expect(result.reportUpdated, isTrue);
    expect(calls, 2, reason: 'primary turn plus exactly one forced retry');
    // The retry must name the real reason: the old bool made a chat rewrite
    // claim the user had edited a habit day.
    expect(forcedInstruction, contains('asked in chat'));
    expect(forcedInstruction, isNot(contains('editing a habit day')));
    final report = upserts.whereType<AgentReportEntity>().single;
    expect(report.oneLiner, 'Three short sections instead of one block.');
  });

  test('an ordinary chat question does not force a report', () async {
    stubSpec();
    stubGlmResolution();
    when(
      () => repository.getEntity(goalProgressId(agentId, '2026-08-08')),
    ).thenAnswer(
      (_) async => AgentDomainEntity.goalProgress(
        id: goalProgressId(agentId, '2026-08-08'),
        agentId: agentId,
        periodKey: '2026-08-08',
        trackStatus: GoalTrackStatus.insufficientData,
        attainment: 0,
        dataCoverage: 0,
        satisfied: false,
        specVersionId: '$agentId:spec-v1',
        createdAt: now,
        updatedAt: now,
        vectorClock: null,
      ),
    );
    // Let a forced retry through if one fires — otherwise the fake caps
    // delegate calls at one and this test could not see the bug it guards.
    conversationRepository
      ..maxDelegateCalls = 3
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
            expect(
              message,
              isNot(contains('USER EXPLICITLY ASKED FOR THE STANDING REPORT')),
            );
            await (strategy! as GoalAgentStrategy).processToolCalls(
              toolCalls: [
                toolCall(GoalAgentToolNames.replyToUser, {
                  'message': 'You are two walks in this week.',
                }),
              ],
              manager: conversationManager,
            );
            return null;
          };

    final result = await withClock(
      fixedClock,
      () => workflow.execute(
        agentIdentity: identity,
        runKey: 'chat-run',
        triggerTokens: const {},
        threadId: 'chat',
        pendingUserMessage: 'How is the report looking?',
      ),
    );

    expect(result.success, isTrue);
    expect(
      conversationRepository.sendMessageDelegateCallCount,
      1,
      reason: 'a question must not force a standing-report rewrite',
    );
    expect(upserts.whereType<AgentReportEntity>(), isEmpty);
  });

  test(
    'a bare "yes" after the agent offers a rewrite forces the report',
    () async {
      // The most common form of the original bug: the agent offers, the user
      // says "yes", and only the previous turn names the subject.
      stubSpec();
      stubGlmResolution();
      when(
        () => repository.getEntity(goalProgressId(agentId, '2026-08-08')),
      ).thenAnswer(
        (_) async => AgentDomainEntity.goalProgress(
          id: goalProgressId(agentId, '2026-08-08'),
          agentId: agentId,
          periodKey: '2026-08-08',
          trackStatus: GoalTrackStatus.insufficientData,
          attainment: 0,
          dataCoverage: 0,
          satisfied: false,
          specVersionId: '$agentId:spec-v1',
          createdAt: now,
          updatedAt: now,
          vectorClock: null,
        ),
      );
      conversationRepository.maxDelegateCalls = 2;
      var calls = 0;
      String? forcedInstruction;
      conversationRepository.sendMessageDelegate =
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
            calls += 1;
            if (calls == 1) {
              expect(
                message,
                contains(
                  'USER EXPLICITLY ASKED FOR THE STANDING REPORT TO '
                  'CHANGE',
                ),
              );
              await (strategy! as GoalAgentStrategy).processToolCalls(
                toolCalls: [
                  toolCall(GoalAgentToolNames.replyToUser, {
                    'message': 'On it.',
                  }),
                ],
                manager: conversationManager,
              );
              return null;
            }
            forcedInstruction = message;
            await (strategy! as GoalAgentStrategy).processToolCalls(
              toolCalls: [
                toolCall(GoalAgentToolNames.updateGoalReport, {
                  'status': 'insufficientData',
                  'oneLiner': 'Split into three short sections.',
                  'tldr': 'Rewritten as offered.',
                }),
              ],
              manager: conversationManager,
            );
            return null;
          };

      final result = await withClock(
        fixedClock,
        () => workflow.execute(
          agentIdentity: identity,
          runKey: 'chat-run',
          triggerTokens: const {},
          threadId: 'chat',
          pendingUserMessage: 'yes please',
          previousAssistantMessage:
              'I can rewrite the report into sections if you like.',
        ),
      );

      expect(result.success, isTrue);
      expect(result.reportUpdated, isTrue);
      expect(calls, 2, reason: 'primary turn plus exactly one forced retry');
      expect(forcedInstruction, contains('asked in chat'));
      expect(
        upserts.whereType<AgentReportEntity>().single.oneLiner,
        'Split into three short sections.',
      );
    },
  );

  test(
    'a bare "yes" with no standing offer does not force the report',
    () async {
      stubSpec();
      stubGlmResolution();
      when(
        () => repository.getEntity(goalProgressId(agentId, '2026-08-08')),
      ).thenAnswer(
        (_) async => AgentDomainEntity.goalProgress(
          id: goalProgressId(agentId, '2026-08-08'),
          agentId: agentId,
          periodKey: '2026-08-08',
          trackStatus: GoalTrackStatus.insufficientData,
          attainment: 0,
          dataCoverage: 0,
          satisfied: false,
          specVersionId: '$agentId:spec-v1',
          createdAt: now,
          updatedAt: now,
          vectorClock: null,
        ),
      );
      conversationRepository
        ..maxDelegateCalls = 3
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
              expect(
                message,
                isNot(
                  contains('USER EXPLICITLY ASKED FOR THE STANDING REPORT'),
                ),
              );
              await (strategy! as GoalAgentStrategy).processToolCalls(
                toolCalls: [
                  toolCall(GoalAgentToolNames.replyToUser, {
                    'message': 'Happy to help — what would you like?',
                  }),
                ],
                manager: conversationManager,
              );
              return null;
            };

      final result = await withClock(
        fixedClock,
        () => workflow.execute(
          agentIdentity: identity,
          runKey: 'chat-run',
          triggerTokens: const {},
          threadId: 'chat',
          pendingUserMessage: 'yes please',
        ),
      );

      expect(result.success, isTrue);
      expect(
        conversationRepository.sendMessageDelegateCallCount,
        1,
        reason: 'an affirmation with no offer names no subject',
      );
      expect(upserts.whereType<AgentReportEntity>(), isEmpty);
    },
  );
  test('persisted sections are sanitized like every other visible string', () {
    final sections = sanitizeReportSections({
      GoalReportSectionKeys.currentPeriod:
          'Close the gap on habit-71ca84b0 today.',
      GoalReportSectionKeys.nextActions: [
        'Log habit 3f2a9c1d now.',
        42,
      ],
      'unexpected': 7,
    });

    // The card PREFERS these over the sanitized flat `content`, so leaving
    // them raw put the ids the sanitizer exists to remove straight back in
    // front of the reader.
    expect(
      sections![GoalReportSectionKeys.currentPeriod],
      'Close the gap on today.',
    );
    expect(sections[GoalReportSectionKeys.nextActions], [
      'Log habit now.',
      42,
    ]);
    expect(sections['unexpected'], 7);
  });
  group("the armed alert in the agent's words (ADR 0074)", () {
    late MockAgentAlertCopy alertCopy;

    setUp(() {
      alertCopy = MockAgentAlertCopy();
      when(
        () => alertCopy.restate(
          subjectId: any(named: 'subjectId'),
          brief: any(named: 'brief'),
        ),
      ).thenAnswer((_) async {});
    });

    /// An off-track escalation wake whose model answers with [toolCalls].
    Future<WakeResult> offTrackWake(
      List<ToolCall> Function() toolCalls,
    ) async {
      stubSpec();
      stubGlmResolution();
      workflow = _offTrackWorkflow(
        repository,
        syncService,
        conversationRepository,
        cloudInferenceRepository,
        aiConfigRepository,
        alertCopy: alertCopy,
      );
      _stubBadPrior(repository, agentId, now);
      conversationRepository.sendMessageDelegate =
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
            await (strategy! as GoalAgentStrategy).processToolCalls(
              toolCalls: toolCalls(),
              manager: conversationManager,
            );
            return const InferenceUsage(inputTokens: 900, outputTokens: 120);
          };
      return run();
    }

    ToolCall report() => toolCall(GoalAgentToolNames.updateGoalReport, {
      'status': 'offTrack',
      'oneLiner': 'Averaging 6k of 10k steps.',
      'tldr': 'The rolling week slid well under target.',
    }, id: 'call-a');

    test(
      'the banner this wake created re-words the alert with the brief the '
      'banner shows',
      () async {
        final result = await offTrackWake(
          () => [
            report(),
            toolCall(GoalAgentToolNames.createGoalAd, {
              'headline': '  Your pedometer   misses you.  ',
              'tagline': 'Averaging 6k of 10k steps.',
              'tone': 'nudge',
              'animation': 'steady',
            }, id: 'call-b'),
          ],
        );

        expect(result.success, isTrue, reason: result.error);
        final nudge = upserts.whereType<GoalNudgeEntity>().single;
        // The persisted brief — sanitised, the one the dock renders — not
        // the raw tool arguments, so the alert can never say what the
        // banner does not.
        verify(
          () => alertCopy.restate(subjectId: agentId, brief: nudge.brief),
        ).called(1);
      },
    );

    test('a wake that creates no banner re-words nothing', () async {
      final result = await offTrackWake(() => [report()]);

      expect(result.success, isTrue, reason: result.error);
      expect(upserts.whereType<GoalNudgeEntity>(), isEmpty);
      verifyNever(
        () => alertCopy.restate(
          subjectId: any(named: 'subjectId'),
          brief: any(named: 'brief'),
        ),
      );
    });

    test(
      'a banner suppressed by a fresh active one re-words nothing either',
      () async {
        // Only a banner this wake actually wrote may lend its words: the
        // alert must never read like a banner the user never saw.
        when(
          () => repository.getEntitiesByAgentId(
            agentId,
            type: AgentEntityTypes.goalNudge,
          ),
        ).thenAnswer(
          (_) async => [
            AgentDomainEntity.goalNudge(
              id: 'fresh-active',
              agentId: agentId,
              status: NudgeStatus.active,
              brief: const NudgeBrief(
                headline: 'Still here.',
                tone: NudgeTone.nudge,
                animation: NudgeBannerAnimation.steady,
              ),
              briefDigest: 'digest',
              createdAt: now.toUtc(),
              updatedAt: now.toUtc(),
              vectorClock: null,
              runKey: 'run-0',
              threadId: 'thread-0',
              triggerProgressId: goalProgressId(agentId, '2026-08-09'),
              staleAt: now.toUtc().add(goalAdLifetime),
              activatedAt: now.toUtc(),
            ),
          ],
        );

        final result = await offTrackWake(
          () => [
            report(),
            toolCall(GoalAgentToolNames.createGoalAd, {
              'headline': 'Your pedometer misses you.',
              'tone': 'nudge',
              'animation': 'steady',
            }, id: 'call-b'),
          ],
        );

        expect(result.success, isTrue, reason: result.error);
        expect(upserts.whereType<GoalNudgeEntity>(), isEmpty);
        verifyNever(
          () => alertCopy.restate(
            subjectId: any(named: 'subjectId'),
            brief: any(named: 'brief'),
          ),
        );
      },
    );

    test(
      'without the helper wired, a banner leaves the alert as it is',
      () async {
        workflow = _offTrackWorkflow(
          repository,
          syncService,
          conversationRepository,
          cloudInferenceRepository,
          aiConfigRepository,
        );
        stubSpec();
        stubGlmResolution();
        _stubBadPrior(repository, agentId, now);
        conversationRepository.sendMessageDelegate =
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
              await (strategy! as GoalAgentStrategy).processToolCalls(
                toolCalls: [
                  report(),
                  toolCall(GoalAgentToolNames.createGoalAd, {
                    'headline': 'Your pedometer misses you.',
                    'tone': 'nudge',
                    'animation': 'steady',
                  }, id: 'call-b'),
                ],
                manager: conversationManager,
              );
              return const InferenceUsage(inputTokens: 900, outputTokens: 120);
            };

        final result = await run();

        // The optional seam absent is a wake like before this step: a banner,
        // and an alert with its template copy.
        expect(result.success, isTrue, reason: result.error);
        expect(upserts.whereType<GoalNudgeEntity>(), hasLength(1));
      },
    );
  });
}

/// Records digest requests and answers with a legible stub.
class _RecordingDigestWriter implements GoalCheckInDigestWriter {
  final requests = <GoalCheckInDigestRequest>[];

  @override
  Future<String> write(GoalCheckInDigestRequest request) async {
    requests.add(request);
    return 'digest of ${request.periodLabel}';
  }
}

class _ThrowingDigestWriter implements GoalCheckInDigestWriter {
  @override
  Future<String> write(GoalCheckInDigestRequest request) =>
      throw StateError('digest store unavailable');
}
