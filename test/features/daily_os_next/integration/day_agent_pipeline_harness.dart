import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/agents/attention_negotiation.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/agents/agent_database.dart' hide AgentLink;
import 'package:lotti/database/agents/agent_db_conversions.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/features/agents/projection/capture_events.dart';
import 'package:lotti/features/agents/service/agent_log_llm_summarizer.dart';
import 'package:lotti/features/agents/service/agent_service.dart';
import 'package:lotti/features/agents/service/agent_template_service.dart';
import 'package:lotti/features/agents/service/soul_document_service.dart';
import 'package:lotti/features/agents/wake/wake_orchestrator.dart';
import 'package:lotti/features/agents/wake/wake_queue.dart';
import 'package:lotti/features/agents/wake/wake_runner.dart';
import 'package:lotti/features/ai/conversation/conversation_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_config.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_chat_context_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_directive_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_knowledge_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_week_context_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_audio_entry_context_service.dart';
import 'package:lotti/features/daily_os_next/agents/workflow/day_agent_workflow.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/real_day_agent.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_job.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_outbox_processor.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_outbox_repository.dart';
import 'package:lotti/features/daily_os_next/services/day_processing_runtime.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_job_wiring.dart';
import 'package:lotti/features/tasks/repository/task_dependency_resolver.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fts5_stubs.dart';
import '../../../mocks/mocks.dart';
import '../../agents/sync/in_memory_agent_repository.dart';
import '../../agents/test_data/template_factories.dart';
import '../../categories/test_utils.dart';
import '../services/day_processing_test_db.dart';
import 'day_agent_journey_support.dart';

/// Wires the full ADR 0032 durable draft/refine pipeline out of real
/// production classes — [DayProcessingOutboxRepository] (real,
/// file-backed), [DayProcessingRuntime], [DayProcessingOutboxProcessor],
/// `DayAgentJobExecutor` (via the real [buildDayAgentJobExecutor] wiring),
/// [WakeOrchestrator]/[WakeQueue]/[WakeRunner], [DayAgentWorkflow],
/// [DayAgentPlanService], [DayAgentCaptureService], [DayAgentService], and
/// [RealDayAgent]. The workflow receives the same knowledge, week-context,
/// soul, day-audio, and log-summarizer dependencies as production; only the
/// conversation/inference layer is injected by the caller.
///
/// Shared by two callers with different LLM layers:
///
///  * `day_agent_durable_jobs_smoke_test.dart` — scripted tool calls, no
///    network, runs in the normal unit-test lane.
///  * `../eval/framework/eval_runner.dart` — the day-planning eval matrix,
///    driven either by a scripted repository in the normal lane or, behind
///    `LOTTI_DAY_PLANNING_EVAL_LIVE=1`, by the real [ConversationRepository]
///    + [CloudInferenceRepository] against a live provider.
///  * `../eval/day_planning_full_journey_live_test.dart` — live submitted
///    capture, durable parse, selected-item draft, and coordinator digest.
class DayAgentPipelineHarness {
  new _({
    required this.root,
    required this.agentRepository,
    required this.syncService,
    required this.templateService,
    required this.domainLogger,
    required this.journalDb,
    required this.wakeRunner,
    required this.orchestrator,
    required this.outbox,
    required this.runtime,
    required this.realDayAgent,
    required this.dayAgentService,
    required this.dayWorkflow,
    required this.planService,
    required this.captureService,
    required this.journalRepository,
    required this.fts5Db,
  });

  /// Builds the full pipeline. [now] seeds template timestamps; [profile],
  /// [model], and [provider] are the inference configs the workflow resolves
  /// (the template's profile points at [profile], whose thinking model must
  /// equal [model]'s `providerModelId`, which must resolve to [provider]).
  ///
  /// [dependencyResolver] can replace the production ADR 0043 blocker
  /// resolver for fixtures with an explicit dependency graph. When omitted,
  /// the harness wires a real [TaskDependencyResolver] over its journal
  /// repository, matching production's non-null prompt/tool contract.
  ///
  /// [config] renders into the system prompt's planning defaults, so it is
  /// the lever for varying the capacity/working-hours contract the model is
  /// given.
  ///
  /// With [logToStdout] the otherwise-swallowed domain logs are printed —
  /// useful for live eval runs where the model's behavior is the thing
  /// under observation.
  factory create({
    required DateTime now,
    required ConversationRepository conversationRepository,
    required CloudInferenceRepository cloudInferenceRepository,
    required AiConfigInferenceProfile profile,
    required AiConfigModel model,
    required AiConfigInferenceProvider provider,
    TaskDependencyResolver? dependencyResolver,
    DayAgentConfig config = const DayAgentConfig(),
    bool logToStdout = false,
  }) {
    final root = Directory.systemTemp.createTempSync('day-agent-pipeline-');
    final agentRepository = PipelineAgentRepository();
    final syncService = DelegatingAgentSyncService(agentRepository);
    final templateService = MockAgentTemplateService();
    final domainLogger = MockDomainLogger();
    final journalDb = MockJournalDb();
    final fts5Db = MockFts5Db();
    final journalRepository = MockJournalRepository();
    final aiConfigRepository = MockAiConfigRepository();
    final wakeQueue = WakeQueue();
    final wakeRunner = WakeRunner();

    stubAppendMilestone(syncService);

    when(
      () => domainLogger.log(
        any(),
        any(),
        subDomain: any(named: 'subDomain'),
        level: any(named: 'level'),
      ),
    ).thenAnswer((invocation) {
      if (logToStdout) {
        debugPrint(
          '[${invocation.positionalArguments[0]}] '
          '${invocation.positionalArguments[1]}',
        );
      }
    });
    when(
      () => domainLogger.error(
        any(),
        any(),
        message: any(named: 'message'),
        stackTrace: any(named: 'stackTrace'),
        subDomain: any(named: 'subDomain'),
      ),
    ).thenAnswer((invocation) {
      if (logToStdout) {
        debugPrint(
          '[ERROR ${invocation.positionalArguments[0]}] '
          '${invocation.namedArguments[#message]}: '
          '${invocation.positionalArguments[1]}',
        );
      }
    });

    // Day-agent template: seeded for real (DayAgentService reads it directly
    // via `repository.getEntity`), version/directives are mocked (only
    // consumed for prompt rendering by DayAgentWorkflow).
    agentRepository.seed([
      AgentDomainEntity.agentTemplate(
        id: dayAgentTemplateId,
        agentId: dayAgentTemplateId,
        displayName: 'Shepherd',
        kind: AgentTemplateKind.dayAgent,
        modelId: model.providerModelId,
        categoryIds: const {},
        profileId: profile.id,
        createdAt: now,
        updatedAt: now,
        vectorClock: null,
      ) as AgentTemplateEntity,
    ]);
    when(() => templateService.getTemplateForAgent(any())).thenAnswer(
      (_) async => makeTestTemplate(
        id: dayAgentTemplateId,
        agentId: dayAgentTemplateId,
        kind: AgentTemplateKind.dayAgent,
        modelId: model.providerModelId,
        profileId: profile.id,
      ),
    );
    when(() => templateService.getActiveVersion(dayAgentTemplateId)).thenAnswer(
      (_) async => makeTestTemplateVersion(
        id: 'version-day',
        agentId: dayAgentTemplateId,
        generalDirective: 'Plan the day well.',
        reportDirective: 'Report clearly.',
        profileId: profile.id,
      ),
    );

    when(
      () => aiConfigRepository.getConfigById(profile.id),
    ).thenAnswer((_) async => profile);
    when(
      () => aiConfigRepository.getConfigsByType(AiConfigType.model),
    ).thenAnswer((_) async => [model]);
    when(
      () => aiConfigRepository.getConfigById(provider.id),
    ).thenAnswer((_) async => provider);

    // The scenarios' categories, live and open to day planning, so a chat
    // wake lists them and a task can be proposed in one.
    final categories = [
      for (final (id, name) in _evalCategories)
        CategoryTestUtils.createTestCategory(
          id: id,
          name: name,
          isAvailableForDayPlan: true,
        ),
    ];
    when(journalDb.getAllCategories).thenAnswer((_) async => categories);
    when(() => journalDb.getCategoryById(any())).thenAnswer(
      (invocation) async => categories
          .where((c) => c.id == invocation.positionalArguments.single)
          .firstOrNull,
    );
    when(
      () => journalDb.getOpenTasksForDayAgentCorpus(
        categoryIds: any(named: 'categoryIds'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const []);
    when(
      () => journalDb.getTasksDueOn(any()),
    ).thenAnswer((_) async => const []);
    when(
      () => journalDb.getTasksDueOnOrBefore(any()),
    ).thenAnswer((_) async => const []);
    when(
      () => journalDb.getInProgressTasks(
        categoryIds: any(named: 'categoryIds'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const []);
    when(
      () => journalDb.getMissedRecurringTasks(
        asOf: any(named: 'asOf'),
        lookbackDays: any(named: 'lookbackDays'),
        categoryIds: any(named: 'categoryIds'),
      ),
    ).thenAnswer((_) async => const []);
    // Reached by `parse_capture_to_items` and `apply_triage`, which a model is
    // free to call on a drafting wake — the capture/reconcile tools are
    // offered whenever a capture service is wired. Left unstubbed, mocktail
    // returns a bare null for a `Future<JournalEntity?>` and the tool call
    // comes back to the model as "type 'Null' is not a subtype of
    // type 'Future<JournalEntity?>'". That is a harness defect arriving as a
    // *rejection*, which is precisely the signal the eval scores prompt
    // compliance on.
    when(
      () => journalDb.journalEntityById(any()),
    ).thenAnswer((_) async => null);
    // `match_to_corpus` is offered to the model, and DayAgentCorpusService
    // awaits `watchFullTextMatches(...).first` before anything else. An
    // unstubbed stream getter yields null, and the tool call comes back to the
    // model as a Dart type error rather than "nothing matched".
    when(
      () => anyMatchIds(fts5Db),
    ).thenAnswer((_) async => const <String>[]);
    when(
      () => journalDb.getJournalEntitiesForIdsUnordered(any()),
    ).thenAnswer((_) async => const []);
    when(
      () => journalDb.journalEntityMapForIds(any()),
    ).thenAnswer((_) async => const {});
    when(
      () => journalDb.getDayAudioEntries(any()),
    ).thenAnswer((_) async => const <JournalAudio>[]);
    when(
      () => journalDb.sortedCalendarEntries(
        rangeStart: any(named: 'rangeStart'),
        rangeEnd: any(named: 'rangeEnd'),
      ),
    ).thenAnswer((_) async => const <JournalEntity>[]);
    when(
      () => journalDb.basicLinksForEntryIds(any()),
    ).thenAnswer((_) async => const <EntryLink>[]);
    // `apply_triage` updates a task through this. The harness stores no
    // tasks (`journalEntityById` answers null above), so the triage reports
    // the task missing before it writes; the stub only keeps an unexpected
    // write from arriving as a Dart type error.
    when(
      () => journalRepository.updateTask(
        any(),
        any(),
        onlyIf: any(named: 'onlyIf'),
      ),
    ).thenAnswer((_) async => null);

    final planService = DayAgentPlanService(
      agentRepository: agentRepository,
      syncService: syncService,
      journalDb: journalDb,
      domainLogger: domainLogger,
    );
    final outbox = DayProcessingOutboxRepository(
      db: createTestDayProcessingDb(),
    );
    // Deferred: the runtime is built after the capture service (its executor
    // depends on it), mirroring the deferred-read wiring in production.
    DayProcessingRuntime? runtimeRef;
    final captureService = DayAgentCaptureService(
      agentRepository: agentRepository,
      syncService: syncService,
      journalDb: journalDb,
      journalRepository: journalRepository,
      fts5Db: fts5Db,
      outbox: outbox,
      domainLogger: domainLogger,
      nudgeProcessing: () => unawaited(runtimeRef?.nudge()),
    );

    final directiveService = DayAgentDirectiveService(
      agentRepository: agentRepository,
      syncService: syncService,
      domainLogger: domainLogger,
    );
    final knowledgeService = DayAgentKnowledgeService(
      agentRepository: agentRepository,
      syncService: syncService,
      domainLogger: domainLogger,
    );
    final weekContextService = DayAgentWeekContextService(
      agentRepository: agentRepository,
      journalDb: journalDb,
      syncService: syncService,
      domainLogger: domainLogger,
      categoryNameResolver: (_) => null,
    );
    // Shared by the chat context (yesterday's leftovers) and RealDayAgent;
    // the pipeline under test never reaches Shutdown itself.
    final shutdownService = MockDayAgentShutdownService();
    when(() => shutdownService.shutdownDay(any())).thenAnswer(
      (_) async => (
        completed: const <CompletedItem>[],
        carryover: const <CarryoverItem>[],
        metrics: const ShutdownMetrics(
          focusMinutes: 0,
          flowSessions: 0,
          contextSwitches: 0,
          contextSwitchesWeekAvg: 0,
          energyScore: 0,
          energyDeltaVsWeek: 0,
        ),
      ),
    );
    final settingsDb = MockSettingsDb();
    when(() => settingsDb.itemByKey(any())).thenAnswer((_) async => null);
    final dayWorkflow = DayAgentWorkflow(
      agentRepository: agentRepository,
      conversationRepository: conversationRepository,
      aiConfigRepository: aiConfigRepository,
      cloudInferenceRepository: cloudInferenceRepository,
      syncService: syncService,
      templateService: templateService,
      captureService: captureService,
      planService: planService,
      knowledgeService: knowledgeService,
      weekContextService: weekContextService,
      directiveService: directiveService,
      dependencyResolver:
          dependencyResolver ??
          TaskDependencyResolver(journalRepository: journalRepository),
      soulDocumentService: SoulDocumentService(
        domainLogger: domainLogger,
        repository: agentRepository,
        syncService: syncService,
      ),
      dayAudioEntryContextService: DayAudioEntryContextService(
        journalDb: journalDb,
        assetRoot: root,
      ),
      chatContextService: DayAgentChatContextService(
        agentRepository: agentRepository,
        journalDb: journalDb,
        settingsDb: settingsDb,
        shutdownService: shutdownService,
      ),
      config: config,
      domainLogger: domainLogger,
      logSummarizer: AgentLogLlmSummarizer(
        inferenceRepository: cloudInferenceRepository,
      ),
    );

    final orchestrator =
        WakeOrchestrator(
            repository: agentRepository,
            queue: wakeQueue,
            runner: wakeRunner,
            domainLogger: domainLogger,
          )
          // Routes exactly like the real `wireWakeExecutor` day-agent branch
          // (agent_wiring.dart), minus the kinds this harness never exercises.
          ..wakeExecutor = (agentId, runKey, triggers, threadId) async {
            final identity = await agentRepository.getEntity(agentId);
            if (identity is! AgentIdentityEntity) return null;
            final result = await dayWorkflow.execute(
              agentIdentity: identity,
              runKey: runKey,
              triggerTokens: triggers,
              threadId: threadId,
            );
            if (!result.success) {
              throw StateError(result.error ?? 'Day agent wake failed');
            }
            return result.mutatedEntries;
          };

    final agentService = AgentService(
      domainLogger: domainLogger,
      repository: agentRepository,
      orchestrator: orchestrator,
      syncService: syncService,
    );
    final dayAgentService = DayAgentService(
      agentService: agentService,
      repository: agentRepository,
      orchestrator: orchestrator,
      syncService: syncService,
      templateService: templateService,
      domainLogger: domainLogger,
    );

    final executor = buildDayAgentJobExecutor(
      dayAgentService: dayAgentService,
      planService: planService,
      captureService: captureService,
      orchestrator: orchestrator,
      outbox: outbox,
    );
    final processor = DayProcessingOutboxProcessor(
      repository: outbox,
      // Only the agent-job lane is exercised; this harness doesn't touch
      // transcription.
      transcribe: (_) async => throw UnimplementedError(),
      attachTranscript: (_, _) async => false,
      agentJobExecutor: executor.execute,
    );
    final runtime = DayProcessingRuntime(
      repository: outbox,
      drain: () => processor.drain(kinds: dayAgentJobKinds),
      // Hermetic: no platform connectivity channel.
      connectivityChanges: const Stream.empty(),
    )..start();
    runtimeRef = runtime;

    final realDayAgent = RealDayAgent(
      planService: planService,
      dayAgentService: dayAgentService,
      journalDb: journalDb,
      shutdownService: shutdownService,
    );

    return DayAgentPipelineHarness._(
      root: root,
      agentRepository: agentRepository,
      syncService: syncService,
      templateService: templateService,
      domainLogger: domainLogger,
      journalDb: journalDb,
      wakeRunner: wakeRunner,
      orchestrator: orchestrator,
      outbox: outbox,
      runtime: runtime,
      realDayAgent: realDayAgent,
      dayAgentService: dayAgentService,
      dayWorkflow: dayWorkflow,
      planService: planService,
      captureService: captureService,
      journalRepository: journalRepository,
      fts5Db: fts5Db,
    );
  }

  final Directory root;
  final PipelineAgentRepository agentRepository;
  final DelegatingAgentSyncService syncService;
  final MockAgentTemplateService templateService;
  final MockDomainLogger domainLogger;
  final MockJournalDb journalDb;
  final WakeRunner wakeRunner;
  final WakeOrchestrator orchestrator;
  final DayProcessingOutboxRepository outbox;
  final DayProcessingRuntime runtime;
  final RealDayAgent realDayAgent;
  final DayAgentService dayAgentService;

  /// The production workflow instance, exposed for tests that need to inspect
  /// one provider-bounded wake without waiting through durable retry backoff.
  final DayAgentWorkflow dayWorkflow;

  /// The plan read/write service, exposed so callers can read the persisted
  /// [DayPlanEntity] (and its `PlannedBlock`s) through the production read
  /// path rather than reaching into the repository.
  final DayAgentPlanService planService;

  /// The capture service, for captures and the items parsed from them.
  final DayAgentCaptureService captureService;

  /// Journal writer, exposed so a caller that maintains its own task store can
  /// make updates actually mutate it — the default stub only reports success.
  final MockJournalRepository journalRepository;

  /// The full-text index `match_to_corpus` searches; empty unless a caller
  /// stubs it (`seedScenarioCorpus` does, over the seeded tasks).
  final MockFts5Db fts5Db;

  /// Stops the runtime/orchestrator, closes the outbox, and deletes the
  /// temp directory backing it.
  Future<void> dispose() async {
    await orchestrator.stop();
    await runtime.dispose();
    await outbox.dispose();
    if (root.existsSync()) root.deleteSync(recursive: true);
  }
}

/// A [MockAgentSyncService] whose writes go straight into the same
/// in-memory store the repository reads from, so writes made mid-wake
/// (plan drafts, refine diffs) are visible to later reads in the same test
/// — real read-after-write semantics without a real Matrix/sqlite backend.
class DelegatingAgentSyncService extends MockAgentSyncService {
  new(this._repository);

  final PipelineAgentRepository _repository;

  @override
  AgentRepository get repository => _repository;

  @override
  Future<T> runInTransaction<T>(Future<T> Function() action) => action();

  @override
  Future<void> upsertEntity(
    AgentDomainEntity entity, {
    bool fromSync = false,
  }) => _repository.upsertEntity(entity);

  @override
  Future<void> upsertLink(AgentLink link, {bool fromSync = false}) =>
      _repository.upsertLink(link);

  @override
  Future<AgentStateEntity?> reconciledAgentState(String agentId) =>
      _repository.getAgentState(agentId);
}

/// Extends the shared [InMemoryAgentRepository] with the additional
/// real-semantics methods the pipeline's call path needs (wake-run
/// bookkeeping, agent listing, attention-planning inputs, capture
/// metadata) that the shared fixture's narrower call graph doesn't cover.
class PipelineAgentRepository extends InMemoryAgentRepository {
  var _readCount = 0;
  var _captureMetadataRowsReturned = 0;

  /// Counted agent-repository reads since the last reset.
  int get readCount => _readCount;

  /// Capture metadata rows returned to the workflow since the last reset.
  ///
  /// This is a context-shape metric, not a storage-work metric. The aged
  /// corpus benchmark instruments the production
  /// `AgentRepository.getCaptureEventMetaForDay` SQL query separately, so this
  /// in-memory fake cannot hide a broad database read followed by Dart
  /// filtering.
  int get captureMetadataRowsReturned => _captureMetadataRowsReturned;

  /// Starts a fresh read-count window for one benchmarked wake.
  void resetReadCount() {
    _readCount = 0;
    _captureMetadataRowsReturned = 0;
  }

  @override
  void recordRead() {
    _readCount += 1;
  }

  @override
  Future<void> insertWakeRun({required WakeRunLogData entry}) async {}

  @override
  Future<void> updateWakeRunStatus(
    String runKey,
    String status, {
    DateTime? completedAt,
    String? errorMessage,
    DateTime? startedAt,
  }) async {}

  @override
  Future<void> updateWakeRunTemplate(
    String runKey,
    String templateId,
    String versionId, {
    String? resolvedModelId,
    String? soulId,
    String? soulVersionId,
  }) async {}

  @override
  Future<List<AgentIdentityEntity>> getAgentIdentitiesByLifecycle(
    AgentLifecycle lifecycle,
  ) async {
    recordRead();
    return entities
        .whereType<AgentIdentityEntity>()
        .where((e) => e.lifecycle == lifecycle)
        .toList();
  }

  @override
  Future<List<AgentIdentityEntity>> getAllAgentIdentities() async {
    recordRead();
    return entities.whereType<AgentIdentityEntity>().toList();
  }

  @override
  Future<AttentionPlanningInputs> getAttentionPlanningInputsForWindow({
    required DateTime start,
    required DateTime end,
    Set<AttentionClaimStatus> claimStatuses = const {},
    Set<StandingAgreementStatus> agreementStatuses = const {},
    Set<StandingAgreementScope>? agreementScopes,
    int claimLimit = 200,
    int agreementLimit = 200,
  }) async {
    recordRead();
    return const AttentionPlanningInputs.empty();
  }

  @override
  Future<List<AttentionRequestEntity>> getAttentionClaimsForWindow({
    required DateTime start,
    required DateTime end,
    Set<AttentionClaimStatus> statuses = const {
      AttentionClaimStatus.open,
      AttentionClaimStatus.proposed,
      AttentionClaimStatus.partiallySatisfied,
      AttentionClaimStatus.deferred,
    },
    int limit = 200,
  }) async {
    recordRead();
    return const [];
  }

  @override
  Future<List<CaptureEventMeta>> getCaptureEventMetaForDay({
    required String agentId,
    required String dayId,
  }) async {
    recordRead();
    final result = entities
        .whereType<CaptureEntity>()
        .where(
          (c) =>
              c.agentId == agentId &&
              c.deletedAt == null &&
              captureDayId(c) == dayId,
        )
        .map(
          (c) => (
            id: c.id,
            dayId: c.dayId,
            createdAt: c.createdAt,
            capturedAt: c.capturedAt,
          ),
        )
        .toList();
    _captureMetadataRowsReturned += result.length;
    return result;
  }

  @override
  Future<List<AgentDomainEntity>> getEntitiesByAgentId(
    String agentId, {
    String? type,
    int limit = -1,
  }) async {
    recordRead();
    return entities
        .where(
          (e) =>
              e.agentId == agentId &&
              (type == null || AgentDbConversions.entityType(e) == type),
        )
        .toList();
  }

  // Subtype filtering goes through the production projection, so this fake
  // cannot answer a day-scoped read differently from the real table.
  @override
  Future<List<AgentDomainEntity>> getEntitiesByAgentIdAndSubtype(
    String agentId, {
    required String type,
    required String subtype,
    int limit = -1,
  }) async {
    recordRead();
    return _bySubtypes(agentId, type, {subtype}, limit);
  }

  @override
  Future<List<AgentDomainEntity>> getEntitiesByAgentIdAndSubtypes(
    String agentId, {
    required String type,
    required Iterable<String> subtypes,
  }) async {
    recordRead();
    return _bySubtypes(agentId, type, subtypes.toSet(), -1);
  }

  List<AgentDomainEntity> _bySubtypes(
    String agentId,
    String type,
    Set<String> subtypes,
    int limit,
  ) {
    final matches = entities
        .where(
          (e) =>
              e.agentId == agentId &&
              AgentDbConversions.entityType(e) == type &&
              subtypes.contains(AgentDbConversions.entitySubtype(e)),
        )
        .toList();
    return limit < 0 || matches.length <= limit
        ? matches
        : matches.sublist(0, limit);
  }
}

/// Drives the durable capture, draft and refine jobs the way the retired
/// planning screens did, so the pipeline can be exercised end to end.
extension DayAgentPipelineDriver on DayAgentPipelineHarness {
  /// Stores [transcript] as a capture of [dayDate]'s agent, which queues its
  /// parse job. Returns the capture id.
  Future<String> submitCapture({
    required String transcript,
    required DateTime capturedAt,
    required DateTime dayDate,
  }) async {
    final identity = await dayAgentService.getOrCreateDayAgentForDate(dayDate);
    final capture = await captureService.submitCapture(
      agentId: identity.agentId,
      transcript: transcript,
      capturedAt: capturedAt,
      dayId: dayAgentIdForDate(dayDate),
    );
    return capture.id;
  }

  /// Drafts [dayDate] through its durable draft job and returns the drafted
  /// plan as the Day page reads it; throws when the job did not succeed.
  Future<DraftPlan> draftDayPlan({
    required DateTime dayDate,
    String captureId = '',
    List<String> decidedTaskIds = const [],
    List<String> decidedCaptureItemIds = const [],
  }) async {
    final job = await outbox.enqueueDraftPlan(
      dayId: dayAgentIdForDate(dayDate),
      payload: DraftPlanPayload(
        captureId: captureId,
        decidedTaskIds: decidedTaskIds,
        decidedCaptureItemIds: decidedCaptureItemIds,
      ),
    );
    await _settle(job.id);
    return (await realDayAgent.currentPlanForDate(dayDate))!;
  }

  /// Refines [dayDate]'s plan with [transcript] through its durable refine
  /// job and returns the change it proposed.
  Future<PlanDiff> proposePlanDiff({
    required DateTime dayDate,
    required String transcript,
  }) async {
    final dayId = dayAgentIdForDate(dayDate);
    final identity = await dayAgentService.getDayAgentForDate(dayDate);
    final transcriptCaptureId = await dayAgentService.persistRefineCapture(
      agentId: identity!.agentId,
      dayId: dayId,
      transcript: transcript,
    );
    final job = await outbox.enqueueRefinePlan(
      dayId: dayId,
      transcriptCaptureId: transcriptCaptureId,
    );
    final settled = await _settle(job.id);
    return (await realDayAgent.pendingDiffsForDate(
      dayDate,
    )).singleWhere((diff) => diff.id == settled.resultEntityId);
  }

  Future<DayProcessingJob> _settle(String jobId) async {
    unawaited(runtime.nudge());
    final job = await waitForTerminalDayProcessingJob(outbox, jobId);
    if (job.status != DayProcessingJobStatus.succeeded) {
      throw StateError('Job $jobId ended ${job.status.name}: ${job.lastError}');
    }
    return job;
  }
}

/// Every category the realistic scenarios file their tasks under.
const _evalCategories = [
  ('cat-admin', 'Admin'),
  ('cat-client', 'Client work'),
  ('cat-comms', 'Communications'),
  ('cat-finance', 'Finance'),
  ('cat-health', 'Health'),
  ('cat-home', 'Home'),
  ('cat-leadership', 'Leadership'),
  ('cat-learning', 'Learning'),
  ('cat-people', 'People'),
  ('cat-personal', 'Personal'),
  ('cat-product', 'Product'),
  ('cat-project', 'Project'),
  ('cat-security', 'Security'),
  ('cat-strategy', 'Strategy'),
  ('cat-support', 'Support'),
  ('cat-wellbeing', 'Wellbeing'),
];
