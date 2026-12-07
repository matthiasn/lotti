import 'dart:convert';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/day_agent_trigger_tokens.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/features/agents/knowledge/agent_knowledge.dart';
import 'package:lotti/features/agents/memory/memory_search.dart';
import 'package:lotti/features/agents/projection/capture_events.dart';
import 'package:lotti/features/agents/service/agent_log_llm_summarizer.dart';
import 'package:lotti/features/agents/service/agent_template_service.dart';
import 'package:lotti/features/agents/service/soul_document_service.dart';
import 'package:lotti/features/agents/sync/agent_log_compactor.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/agents/util/agent_error_logging.dart';
import 'package:lotti/features/agents/util/text_utils.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/agents/workflow/agent_template_context.dart';
import 'package:lotti/features/agents/workflow/agent_wake_memory.dart';
import 'package:lotti/features/agents/workflow/prompt_record.dart';
import 'package:lotti/features/agents/workflow/wake_result.dart';
import 'package:lotti/features/agents/workflow/wake_token_usage.dart';
import 'package:lotti/features/ai/conversation/conversation_manager.dart';
import 'package:lotti/features/ai/conversation/conversation_repository.dart';
import 'package:lotti/features/ai/model/inference_usage.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_wrapper.dart';
import 'package:lotti/features/ai/repository/inference_repository_interface.dart';
import 'package:lotti/features/ai/util/forced_tool_choice.dart';
import 'package:lotti/features/ai/util/profile_resolver.dart';
import 'package:lotti/features/ai_consumption/service/ai_interaction_capture.dart';
import 'package:lotti/features/daily_os_next/agents/domain/daily_os_planner_wake_context.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_config.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_reconcile_models.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_wake_progress.dart';
import 'package:lotti/features/daily_os_next/agents/domain/week_context.dart';
import 'package:lotti/features/daily_os_next/agents/prompt/day_agent_prompt_sections.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_chat_context_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_directive_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_knowledge_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_parser.dart'
    show
        advertisedPlanningStart,
        draftPlanningWindowClosed,
        remainingWorkingMinutes,
        scheduledMinutesFor,
        workingHourOn;
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_week_context_service.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_audio_entry_context_service.dart';
import 'package:lotti/features/daily_os_next/agents/tools/day_agent_tool_names.dart';
import 'package:lotti/features/daily_os_next/agents/tools/day_agent_tools.dart';
import 'package:lotti/features/daily_os_next/agents/workflow/day_agent_strategy.dart';
import 'package:lotti/features/daily_os_next/agents/workflow/day_agent_tracing_inference_repository.dart';
import 'package:lotti/features/daily_os_next/agents/workflow/day_agent_wake_trace.dart';
import 'package:lotti/features/daily_os_next/agents/workflow/day_agent_workflow_models.dart';
import 'package:lotti/features/tasks/repository/task_dependency_resolver.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:meta/meta.dart';
import 'package:openai_dart/openai_dart.dart';
import 'package:uuid/uuid.dart';

part 'day_agent_context_builder.dart';
part 'day_agent_persistence.dart';
part 'day_agent_planning_context.dart';
part 'day_agent_prompt_builder.dart';
part 'day_agent_tool_handlers.dart';

typedef _TimeSensitiveDayAgentContext = ({
  Map<String, Object?>? digestContext,
  DateTime planningSnapshotAt,
  List<Map<String, Object?>>? recentWeeksContext,
  WeekContext? weekContext,
});

/// Assembles context and runs one Daily OS day-agent wake.
class DayAgentWorkflow with AgentErrorLogging {
  /// Creates a day-agent workflow.
  new({
    required this.agentRepository,
    required this.conversationRepository,
    required this.aiConfigRepository,
    required this.cloudInferenceRepository,
    required this.syncService,
    required this.templateService,
    required this.domainLogger,
    this.captureService,
    this.planService,
    this.knowledgeService,
    this.weekContextService,
    this.directiveService,
    this.chatContextService,
    this.dependencyResolver,
    this.soulDocumentService,
    this.dayAudioEntryContextService,
    this.onPersistedStateChanged,
    this.config = const DayAgentConfig(),
    this.logSummarizer,
    this.compactionTailBudgetTokens = 50000,
    this.compactionTailRetainTokens = 20000,
    this.inferenceTimeouts = defaultDayAgentInferenceTimeouts,
    this.outputTokenBudgets = const DayAgentOutputTokenBudgetPolicy(),
    this.progressBus,
  });

  /// Agent repository.
  final AgentRepository agentRepository;

  /// Conversation repository.
  final ConversationRepository conversationRepository;

  /// AI config repository.
  final AiConfigRepository aiConfigRepository;

  /// Cloud inference repository.
  final CloudInferenceRepository cloudInferenceRepository;

  /// Sync-aware writer.
  final AgentSyncService syncService;

  /// Template resolver.
  final AgentTemplateService templateService;

  /// Optional soul resolver.
  final SoulDocumentService? soulDocumentService;

  /// Completed local day recordings that may not have a CaptureEntity yet.
  final DayAudioEntryContextService? dayAudioEntryContextService;

  /// Capture/reconcile backend tool implementation.
  final DayAgentCaptureService? captureService;

  /// Day-plan backend tool implementation.
  final DayAgentPlanService? planService;

  /// Durable-knowledge backend tool implementation (ADR 0022).
  final DayAgentKnowledgeService? knowledgeService;

  /// Week-context backend: lookback/lookahead prompt sections and the
  /// `write_day_summary` tool.
  final DayAgentWeekContextService? weekContextService;

  /// Directive backend: the coordinator-only `issue_day_directive` tool and
  /// the per-day `<day_directive>` prompt read (ADR 0032 phase 3).
  final DayAgentDirectiveService? directiveService;

  /// The day's planning chat, read for a wake that answers it.
  final DayAgentChatContextService? chatContextService;

  /// Batch one-hop blocker resolver (ADR 0043) — the sole source of truth
  /// for both the corpus's `blockedBy` annotation and the prompt's
  /// blocked-work/digest rule blocks, so the two can never drift out of
  /// sync. Null keeps every prompt/corpus byte-identical to pre-ADR-0043.
  final TaskDependencyResolver? dependencyResolver;

  /// Structured logger.
  @override
  final DomainLogger domainLogger;

  /// Callback fired when persisted state changes.
  final void Function(String agentId)? onPersistedStateChanged;

  /// Planning defaults included in the prompt.
  final DayAgentConfig config;

  /// LLM edge for compaction folds (ADR 0017).
  final AgentLogLlmSummarizer? logSummarizer;

  /// Compaction watermarks — see `TaskAgentWorkflow` for the rationale.
  final int compactionTailBudgetTokens;
  final int compactionTailRetainTokens;

  /// Per-mode provider-stream total deadlines, resolved when a wake starts its
  /// inference rather than when the workflow is built: the user may set the
  /// draft deadline, and a workflow built at launch must not hold the default
  /// while the stored choice is still loading.
  final Future<DayAgentInferenceTimeoutPolicy> Function() inferenceTimeouts;

  /// Per-wake-kind provider output ceilings.
  final DayAgentOutputTokenBudgetPolicy outputTokenBudgets;

  /// Receives live step, turn and tool-call progress of every wake; the
  /// timing summary is logged whether or not a bus is attached.
  final DayAgentWakeProgressBus? progressBus;

  static const minScheduledWakeLeadTime = Duration(minutes: 15);
  static const maxScheduledWakeWritesPerDay = 4;

  /// Newest-first fetch cap for the per-wake observation read (see the call
  /// site in [execute]) — 2x the 20-item replay cap in `recentObservations`.
  static const _observationFetchLimit = 40;

  @override
  LogDomain get errorLogDomain => LogDomain.agentWorkflow;

  /// Execute a full wake cycle for [agentIdentity].
  Future<WakeResult> execute({
    required AgentIdentityEntity agentIdentity,
    required String runKey,
    required Set<String> triggerTokens,
    required String threadId,
  }) async {
    final agentId = agentIdentity.agentId;
    final now = clock.now();
    final maintainsDigestCadence =
        agentId == dailyOsPlannerAgentId &&
        triggerTokens.any((token) => token.startsWith(dayAgentDigestPrefix));
    // A digest record that stayed pending through its slot (device asleep,
    // offline, app not running) fires with the day it was scheduled for, which
    // may be over. Anchor it to the day it actually runs on before the day
    // workspace is resolved from the tokens.
    final effectiveTokens = maintainsDigestCadence
        ? reanchorDigestTriggerTokens(triggerTokens, now)
        : triggerTokens;
    if (!identical(effectiveTokens, triggerTokens)) {
      logInfo(
        're-anchored stale digest wake to ${dayAgentIdForDate(now)}',
        subDomain: 'execute',
      );
    }
    var succeeded = false;
    final traceSlot = DayAgentWakeTraceSlot(
      bus: progressBus,
      domainLogger: domainLogger,
    );
    try {
      final result = await _execute(
        agentIdentity: agentIdentity,
        runKey: runKey,
        triggerTokens: effectiveTokens,
        threadId: threadId,
        now: now,
        traceSlot: traceSlot,
      );
      succeeded = result.success;
      traceSlot.finish(succeeded: succeeded, error: result.error);
      return result;
    } catch (e) {
      traceSlot.finish(succeeded: false, error: e.toString());
      rethrow;
    } finally {
      // A scheduled digest wake is consumed before execution starts. Protect
      // its next-morning cadence across every failure boundary, including
      // early validation returns and context/persistence exceptions that
      // occur before inference setup reaches its own failure handling.
      if (maintainsDigestCadence && !succeeded) {
        try {
          // Whether this wake actually completed a digest is a different
          // question from whether it returned success: the sync service
          // rethrows a buffered outbox failure only AFTER its transaction
          // commits, so a digest can be durably complete and still be reported
          // as failed. Re-arming unbounded in that case would overwrite the
          // committed next-day record with today's slot and digest the day
          // twice, so the store is asked rather than the result.
          final committed = await _digestCommitted(
            agentId: agentId,
            runKey: runKey,
          );
          await _scheduleNextCoordinatorDigest(
            agentId: agentId,
            now: now,
            // The day the wake DIGESTED, taken from its own token rather than
            // from when the milestone happened to be written. An early wake
            // holding a future-day token commits a re-arm for the day after
            // that, and reading the milestone's date instead would pull the
            // anchor back to the run day and overwrite it.
            completedDay: committed
                ? dateFromDayId(
                    resolvePlannerWakeDay(effectiveTokens).dayId ?? '',
                  )
                : null,
          );
        } catch (scheduleError, stackTrace) {
          logError(
            'failed to re-arm coordinator digest wake',
            error: scheduleError,
            stackTrace: stackTrace,
          );
        }
      }
    }
  }

  Future<WakeResult> _execute({
    required AgentIdentityEntity agentIdentity,
    required String runKey,
    required Set<String> triggerTokens,
    required String threadId,
    required DateTime now,
    required DayAgentWakeTraceSlot traceSlot,
  }) async {
    final agentId = agentIdentity.agentId;
    // The wake acts on the log-reconciled state (PR 4 B6).
    final state = await syncService.reconciledAgentState(agentId);
    if (state == null) {
      return const WakeResult(success: false, error: 'No agent state found');
    }

    // Day workspace resolution (ADR 0022 Decisions 3–4): the wake's trigger
    // tokens are authoritative. The long-lived planner has no `activeDayId`
    // slot, so the day comes from the day tokens or — for a capture-submitted
    // wake, which carries no day token — from the capture's own `dayId` scope.
    // The workflow fails fast when no day can be resolved.
    final dayResolution = resolvePlannerWakeDay(triggerTokens);
    if (dayResolution.isAmbiguous) {
      final candidates = dayResolution.candidates.toList()..sort();
      return WakeResult(
        success: false,
        error: 'Ambiguous day workspace in trigger tokens: $candidates',
      );
    }
    var dayId = dayResolution.dayId;
    // Whether the workspace came from day-carrying tokens (planning_day /
    // drafting / refine — including scheduled wakes, which carry a
    // planning_day token) rather than the capture fallback below. Week
    // context is gated to these wakes: a capture-submitted wake is
    // high-frequency text triage, and an 8-day journal+links+claims load per
    // capture is unjustified for it.
    final isDayTokenWake = dayId != null;
    if (dayId == null) {
      final captureResolution = await _dayIdFromCaptureTokens(
        agentId: agentId,
        triggerTokens: triggerTokens,
      );
      if (captureResolution.isAmbiguous) {
        final candidates = captureResolution.candidates.toList()..sort();
        return WakeResult(
          success: false,
          error: 'Ambiguous day workspace across captures: $candidates',
        );
      }
      dayId = captureResolution.dayId;
    }
    final resolvedDayId = dayId;
    if (resolvedDayId == null || resolvedDayId.isEmpty) {
      return const WakeResult(success: false, error: 'No active day ID');
    }

    final trace = traceSlot.start(dayId: resolvedDayId, runKey: runKey);
    final dayDate = dateFromDayId(resolvedDayId);
    if (dayDate == null) {
      return WakeResult(
        success: false,
        error: 'Invalid active day ID $resolvedDayId',
      );
    }

    final wakeContext = DailyOsPlannerWakeContext.fromTokens(
      dayId: resolvedDayId,
      triggerTokens: triggerTokens,
    );

    // Stale-day gate (token-burn fix). A background `planning_day` wake for a
    // day already past the handover cutoff has no actionable work — the day is
    // finished. Short-circuit HERE, before assembling the ~200K-token day
    // context or calling the model, and without re-arming: the scheduled-wake
    // record that fired this wake was already consumed by the wake manager, so
    // returning success simply lets it rest. This is the pattern the singleton
    // planner accumulated one record per past day of — each firing a full
    // inference that concluded "nothing to do" and re-scheduled itself.
    //
    // Excluded, deliberately: digest wakes (the coordinator's live cadence,
    // re-anchored to today upstream), drafting and refine wakes (user-initiated
    // on a current day), and capture-submitted wakes (`isDayTokenWake` is false
    // — their day comes from the capture, which the user just recorded). Only a
    // bare, day-token scheduled wake for a finished day is waste.
    if (isDayTokenWake &&
        !wakeContext.isDigestWake &&
        !wakeContext.isDraftingWake &&
        !wakeContext.isRefineWake &&
        !wakeContext.isChatWake &&
        isStalePlannerDay(resolvedDayId, now)) {
      logInfo(
        'skipped stale planning_day wake for $resolvedDayId — day finished, '
        'no inference',
        subDomain: 'execute',
      );
      return const WakeResult(success: true);
    }

    final observations = await recallAgentObservations(
      agentRepository,
      agentId,
      // Newest-first page: the prompt replays at most 20 (see
      // recentObservations). An unlimited read loads and deserializes the
      // coordinator's ENTIRE observation history on every wake — the exact
      // forever-growing fold cost ADR 0032 exists to remove. The 2x buffer
      // absorbs equal-createdAt tiebreak differences between the DB order
      // and the replay sort.
      limit: _observationFetchLimit,
    );
    final recentObs = recentObservations(observations);
    final templateCtx = await resolveAgentTemplateContext(
      templateService: templateService,
      soulDocumentService: soulDocumentService,
      agentId: agentId,
    );

    final profileResolver = ProfileResolver(
      aiConfigRepository: aiConfigRepository,
      domainLogger: domainLogger,
    );
    final resolvedProfile = templateCtx != null
        ? await profileResolver.resolve(
            agentConfig: agentIdentity.config,
            template: templateCtx.template,
            version: templateCtx.version,
          )
        : null;
    if (resolvedProfile == null) {
      return const WakeResult(
        success: false,
        error: 'No inference provider configured',
      );
    }

    final modelId = resolvedProfile.thinkingModelId;
    final provider = resolvedProfile.thinkingProvider;
    trace.recordModel(modelId);

    // Memory substrate (ADR 0016/0017): the day agent's durable inputs —
    // submitted capture transcripts and its own observations — are ALREADY
    // synced log entities, so they join the event log as inline/projected
    // events (no payload capture step). The pipeline folds them past the
    // trigger watermark and assembles the compacted day log.
    final memory = AgentWakeMemory(
      syncService: syncService,
      logSummarizer: logSummarizer,
      domainLogger: domainLogger,
    );
    var capturesLoaded = false;
    var captureMetas = const <CaptureEventMeta>[];
    try {
      // Only the lightweight ordering metadata (id + timestamps) — never the
      // full transcripts — so per-wake cost stays flat as the single
      // long-lived planner's capture history grows. Transcripts are resolved
      // lazily for just the post-cutoff tail via [_resolveCaptureContent].
      captureMetas = await agentRepository.getCaptureEventMetaForDay(
        agentId: agentId,
        dayId: resolvedDayId,
      );
      capturesLoaded = true;
    } catch (e) {
      logError('failed to load capture metadata', error: e);
    }
    trace.enter(DayAgentWakeStep.compactingMemory);
    final memoryView = await memory.compactAndAssemble(
      agentId: agentId,
      // Inline events derive from already-synced entities read in the same
      // breath as the rest of this wake — there is no stale-frontier risk,
      // so the gate is simply whether the load itself succeeded.
      captureSucceeded: capturesLoaded,
      model: modelId,
      provider: provider,
      at: now,
      threadId: threadId,
      runKey: runKey,
      budget: compactionTailBudgetTokens,
      retainTokens: compactionTailRetainTokens,
      inlineEvents: dayCaptureEvents(captureMetas),
      resolveInlineContent: _resolveCaptureContent,
    );

    trace.enter(DayAgentWakeStep.assemblingPrompt);
    final captureContext = await _captureContext(
      agentIdentity: agentIdentity,
      planDate: dayDate,
      wakeContext: wakeContext,
    );
    final draftingContext = await _draftingContext(
      agentIdentity: agentIdentity,
      wakeContext: wakeContext,
      captureContext: captureContext,
    );
    final refineContext = await _refineContext(
      agentIdentity: agentIdentity,
      wakeContext: wakeContext,
    );
    final chatContext = await _chatContext(
      agentIdentity: agentIdentity,
      wakeContext: wakeContext,
      planDate: dayDate,
      now: now,
    );
    final attentionPlanning = await _attentionPlanningContext(dayDate);
    final directive = await _directiveContext(resolvedDayId);
    final dayAudioEntries = await _dayAudioEntries(resolvedDayId);
    final activeKnowledge = await _activeKnowledge();
    final touchedScopes = _touchedScopes(
      attentionPlanning: attentionPlanning,
      draftingContext: draftingContext,
      refineContext: refineContext,
    );

    var timeSensitiveContext = await _loadTimeSensitiveContext(
      agentId: agentId,
      wakeContext: wakeContext,
      planDate: dayDate,
      isDayTokenWake: isDayTokenWake,
      directive: directive,
      refineContext: refineContext,
    );
    var planningSnapshotAt = timeSensitiveContext.planningSnapshotAt;
    var digestContext = timeSensitiveContext.digestContext;
    var recentWeeksContext = timeSensitiveContext.recentWeeksContext;
    var weekContext = timeSensitiveContext.weekContext;
    var knowledge = _knowledgeContext(
      active: activeKnowledge,
      touchedScopes: touchedScopes,
      now: planningSnapshotAt,
    );
    final requiresCaptureParse = _requiresCaptureParse(
      wakeContext: wakeContext,
      captureContext: captureContext,
    );
    final requiresDraftDayPlan = _requiresDraftDayPlan(
      wakeContext: wakeContext,
    );
    final wakeKind = requiresCaptureParse
        ? DayAgentWakeKind.capture
        : requiresDraftDayPlan
        ? DayAgentWakeKind.draft
        : wakeContext.isRefineWake
        ? DayAgentWakeKind.refine
        : wakeContext.isChatWake
        ? DayAgentWakeKind.chat
        : wakeContext.isDigestWake
        ? DayAgentWakeKind.digest
        : DayAgentWakeKind.general;
    trace.wakeKind = wakeKind.name;
    final systemPrompt = _buildSystemPrompt(
      templateCtx,
      agentId: agentId,
      wakeContext: wakeContext,
      captureContext: captureContext,
    );
    String buildUserMessage() => _buildUserMessage(
      dayId: resolvedDayId,
      planDate: dayDate,
      now: planningSnapshotAt,
      triggerTokens: triggerTokens,
      observations: recentObs,
      captureContext: captureContext,
      draftingContext: draftingContext,
      refineContext: refineContext,
      chatContext: chatContext,
      attentionPlanning: attentionPlanning,
      directive: directive,
      recentWeeksContext: recentWeeksContext,
      digestContext: digestContext,
      knowledge: knowledge,
      weekContext: weekContext,
      dayAudioEntries: dayAudioEntries,
      compactedLog: memoryView.useCompactedLog ? memoryView.compactedLog : null,
    );

    var userMessage = buildUserMessage();

    final conversationId = conversationRepository.createConversation(
      systemMessage: systemPrompt,
      maxTurns: agentIdentity.config.maxTurnsPerWake,
    );

    // Reuse the same logical entities if a slow pre-inference write forces the
    // prompt to be rebuilt. The synced log then retains only the final prompt
    // snapshot instead of recording a stale prompt followed by its replacement.
    final userMessagePayloadId = workflowUuid.v4();
    final userMessageId = workflowUuid.v4();
    await _persistUserMessage(
      agentId: agentId,
      threadId: threadId,
      runKey: runKey,
      userMessage: userMessage,
      now: now,
      memoryView: memoryView,
      payloadId: userMessagePayloadId,
      messageId: userMessageId,
    );

    DayAgentTimeoutInferenceRepository? inferenceRepo;
    try {
      final cloudInferenceRepo = CloudInferenceWrapper(
        cloudRepository: cloudInferenceRepository,
        geminiThinkingMode: resolvedProfile.thinkingModel?.geminiThinkingMode,
      );
      final outputBudgetRepo = DayAgentOutputBudgetInferenceRepository(
        delegate: cloudInferenceRepo,
        wakeKind: wakeKind,
        maxCompletionTokens: math.min(
          outputTokenBudgets.forKind(wakeKind),
          resolvedProfile.thinkingModel?.maxCompletionTokens ??
              outputTokenBudgets.forKind(wakeKind),
        ),
        domainLogger: domainLogger,
      );
      inferenceRepo = DayAgentTimeoutInferenceRepository(
        delegate: outputBudgetRepo,
        wakeKind: wakeKind,
        timeout: (await inferenceTimeouts()).forKind(wakeKind),
      );

      if (templateCtx != null) {
        await agentRepository.updateWakeRunTemplate(
          runKey,
          templateCtx.template.id,
          templateCtx.version.id,
          resolvedModelId: modelId,
          soulId: templateCtx.soulVersion?.agentId,
          soulVersionId: templateCtx.soulVersion?.id,
        );
      }

      // Persisting the prompt record and wake-template provenance are the last
      // awaits before inference. If either crosses an advertised five-minute,
      // working-hours, or local-day boundary, rebuild all time-sensitive
      // sections and overwrite the same durable prompt record. Re-check after
      // that write too; the closed projection makes the loop converge.
      while (true) {
        final preInferenceAt = clock.now();
        final snapshotStayedCurrent =
            _timeSensitiveContextKey(
              planDate: dayDate,
              now: planningSnapshotAt,
              refineContext: refineContext,
            ) ==
            _timeSensitiveContextKey(
              planDate: dayDate,
              now: preInferenceAt,
              refineContext: refineContext,
            );
        if (snapshotStayedCurrent) break;

        timeSensitiveContext = await _loadTimeSensitiveContext(
          agentId: agentId,
          wakeContext: wakeContext,
          planDate: dayDate,
          isDayTokenWake: isDayTokenWake,
          directive: directive,
          refineContext: refineContext,
          initialSnapshotAt: preInferenceAt,
        );
        planningSnapshotAt = timeSensitiveContext.planningSnapshotAt;
        digestContext = timeSensitiveContext.digestContext;
        recentWeeksContext = timeSensitiveContext.recentWeeksContext;
        weekContext = timeSensitiveContext.weekContext;
        knowledge = _knowledgeContext(
          active: activeKnowledge,
          touchedScopes: touchedScopes,
          now: planningSnapshotAt,
        );
        userMessage = buildUserMessage();
        await _persistUserMessage(
          agentId: agentId,
          threadId: threadId,
          runKey: runKey,
          userMessage: userMessage,
          now: now,
          memoryView: memoryView,
          payloadId: userMessagePayloadId,
          messageId: userMessageId,
        );
      }

      final closedDraftRequiresAttention =
          requiresDraftDayPlan &&
          draftPlanningWindowClosed(
            planDate: dayDate,
            now: planningSnapshotAt,
            capacityMinutes: config.capacityMinutes,
            workingHoursStart: config.workingHoursStart,
            workingHoursEnd: config.workingHoursEnd,
          ) &&
          _closedDraftOmitsTrustedWork(
            draftingContext: draftingContext,
            directive: directive,
          );
      final strategy = DayAgentStrategy(
        syncService: syncService,
        agentId: agentId,
        threadId: threadId,
        runKey: runKey,
        domainLogger: domainLogger,
        terminalToolNames: {
          if (requiresCaptureParse) DayAgentToolNames.parseCaptureToItems,
          if (requiresDraftDayPlan) DayAgentToolNames.draftDayPlan,
        },
        requiresAttentionBeforeClosedDraft: closedDraftRequiresAttention,
        checkDraft: chatContext?.unaskedWorkIn,
        executeToolHandler: (toolName, args, manager) => trace.traceTool(
          toolName,
          succeeded: (result) => result.success,
          () => _executeToolHandler(
            agentId: agentId,
            threadId: threadId,
            runKey: runKey,
            dayId: resolvedDayId,
            processingJobId: wakeContext.processingJobId,
            planningSnapshotAt: planningSnapshotAt,
            planningBaselinePlan:
                draftingContext?.baselinePlan ?? chatContext?.plan,
            toolName: toolName,
            args: args,
          ),
        ),
      );

      final tools = _buildToolDefinitions(
        agentId: agentId,
        wakeContext: wakeContext,
        captureContext: captureContext,
      );
      final recordConsumption = getIt.isRegistered<AiInteractionCapture>();
      final tracedRepo = DayAgentTracingInferenceRepository(
        delegate: inferenceRepo,
        trace: trace,
      );
      trace.recordPrompt(userMessage.length);
      var usage = await conversationRepository.sendMessage(
        conversationId: conversationId,
        message: userMessage,
        model: modelId,
        provider: provider,
        inferenceRepo: tracedRepo,
        tools: tools,
        temperature: 0.3,
        strategy: strategy,
        // Day agents are day-level, so there's no single task/category owner.
        consumptionAgentId: recordConsumption ? agentId : null,
        consumptionWakeRunKey: recordConsumption ? runKey : null,
        consumptionThreadId: recordConsumption ? threadId : null,
        rethrowInferenceErrors: true,
      );

      // A wake that stopped without its mandatory call gets one forced retry.
      Future<void> force(
        String toolName,
        String message, {
        int? turnBudget,
      }) async {
        final retryUsage = await _forceToolCall(
          toolName: toolName,
          message:
              '$message Do not respond with plain text or call any other '
              'tool.',
          conversationId: conversationId,
          modelId: modelId,
          provider: provider,
          inferenceRepo: tracedRepo,
          tools: tools,
          strategy: strategy,
          consumptionAgentId: recordConsumption ? agentId : null,
          consumptionWakeRunKey: recordConsumption ? runKey : null,
          consumptionThreadId: recordConsumption ? threadId : null,
          turnBudget: turnBudget,
        );
        if (retryUsage != null) {
          usage = usage?.merge(retryUsage) ?? retryUsage;
        }
      }

      if (requiresCaptureParse && !strategy.didPersistCaptureParse) {
        // The resolved capture context is the single source of truth for
        // which capture this wake parses; re-extracting from the token set
        // would be non-deterministic under merged multi-capture sets.
        await force(
          DayAgentToolNames.parseCaptureToItems,
          'You did not call `parse_capture_to_items` before stopping. Call it '
          'now for capture `${captureContext!.capture.id}` using the capture '
          'transcript and task corpus already provided in this wake. This is '
          'the mandatory output of a capture-submitted wake.',
        );
      }
      if (requiresCaptureParse && !strategy.didPersistCaptureParse) {
        throw const MissingCaptureParseException();
      }

      if (requiresDraftDayPlan && !strategy.didPersistDraftDayPlan) {
        await force(
          DayAgentToolNames.draftDayPlan,
          'You did not call `draft_day_plan` before stopping. Call it now '
          'with the full block list for this day. This is the mandatory final '
          'step of a drafting wake.',
        );
      }
      if (requiresDraftDayPlan && !strategy.didPersistDraftDayPlan) {
        throw const MissingDraftDayPlanException();
      }

      // The user is waiting in the chat: an answer they never see cannot be
      // told apart from a hang. One request: a forced choice repeated on every
      // continuation would answer again until the turn limit.
      if (wakeContext.isChatWake && strategy.replyToUser == null) {
        await force(
          DayAgentToolNames.replyToUser,
          'You did not call `reply_to_user` before stopping. Call it now with '
          'your answer to the user, in their language.',
          turnBudget: 1,
        );
      }

      trace.enter(DayAgentWakeStep.saving);
      await persistWakeTokenUsage(
        syncService: syncService,
        usage: usage,
        agentId: agentId,
        runKey: runKey,
        threadId: threadId,
        modelId: modelId,
        templateCtx: templateCtx,
        now: now,
        logError: logError,
      );
      // After the usage is saved, so a wake that never answered is still paid.
      if (wakeContext.isChatWake && strategy.replyToUser == null) {
        throw const MissingChatReplyException();
      }

      final manager = conversationRepository.getConversation(conversationId);
      strategy.recordFinalResponse(manager?.finalAssistantContent);

      await syncService.runInTransaction(() async {
        final latestState =
            await agentRepository.getAgentState(agentId) ?? state;
        await _persistThought(
          agentId: agentId,
          threadId: threadId,
          runKey: runKey,
          thoughtText: strategy.finalResponse,
          now: now,
        );
        await _persistChatReply(
          agentId: agentId,
          threadId: threadId,
          runKey: runKey,
          wakeContext: wakeContext,
          reply: strategy.replyToUser,
          now: now,
        );
        await persistAgentObservations(
          syncService,
          agentId: agentId,
          threadId: threadId,
          runKey: runKey,
          now: now,
          observations: strategy.extractObservations(),
        );
        final hostId = await syncService.localHost();
        await syncService.upsertEntity(
          latestState.copyWith(
            lastWakeAt: now,
            updatedAt: now,
            consecutiveFailureCount: 0,
            wakeCounter: latestState.wakeCounter.increment(hostId),
            scheduledWakeAt: remainingScheduledWakeAt(latestState, now),
          ),
        );

        // Event-source the `lastWakeAt` watermark (PR 4, B2): the marker's
        // createdAt is what the projection folds; the cached row above stays the
        // read source until the cutover (B6).
        await syncService.appendMilestone(
          agentId: agentId,
          milestone: AgentMilestone.wakeCompleted,
          createdAt: now,
          threadId: threadId,
          runKey: runKey,
        );
        if (wakeContext.isDigestWake && agentId == dailyOsPlannerAgentId) {
          // The digest watermark: `getDayStatusEventsSince` at the next
          // digest reads events newer than this marker.
          await syncService.appendMilestone(
            agentId: agentId,
            milestone: AgentMilestone.dailyWakeCompleted,
            createdAt: now,
            threadId: threadId,
            runKey: runKey,
          );
          await _scheduleNextCoordinatorDigest(
            agentId: agentId,
            now: now,
            completedDay: dayDate,
          );
        }
      });
      onPersistedStateChanged
        ?..call(agentId)
        ..call(resolvedDayId);

      logInfo('day-agent wake completed', subDomain: 'execute');
      return const WakeResult(success: true);
    } catch (e, s) {
      logError('day-agent wake failed', error: e, stackTrace: s);
      try {
        // Read and write in one transaction, so a write that lands in
        // between is not overwritten (ADR 0068).
        await syncService.updateAgentState(
          agentId,
          (latestState) => latestState.copyWith(
            updatedAt: now,
            consecutiveFailureCount: latestState.consecutiveFailureCount + 1,
            scheduledWakeAt: remainingScheduledWakeAt(latestState, now),
          ),
        );
      } catch (stateError, stackTrace) {
        logError(
          'failed to update day-agent failure count',
          error: stateError,
          stackTrace: stackTrace,
        );
      }
      return WakeResult.failed(kind: 'Day agent', error: e);
    } finally {
      await inferenceRepo?.dispose();
      conversationRepository.deleteConversation(conversationId);
    }
  }

  /// Whether this wake's `dailyWakeCompleted` milestone durably committed.
  ///
  /// Read rather than remembered: a flag set beside the append would be wrong
  /// whenever the transaction rolled back, which is the case where today's
  /// retry must survive. Fail-soft — an unreadable log answers "no", which
  /// keeps the retry rather than suppressing it.
  Future<bool> _digestCommitted({
    required String agentId,
    required String runKey,
  }) async {
    try {
      // Unbounded on purpose. The page is ordered by `created_at DESC`, so a
      // backward clock correction — or synced history carrying future-dated
      // system messages — can push the marker this run just wrote off a capped
      // newest page. Answering "no" then overwrites an already-correct
      // next-day re-arm with today's slot, which is the duplicate this whole
      // path exists to prevent. System messages are milestones, not a
      // high-volume kind.
      final milestones = await agentRepository.getMessagesByKind(
        agentId,
        AgentMessageKind.system,
      );
      for (final message in milestones) {
        if (message.metadata.milestone == AgentMilestone.dailyWakeCompleted &&
            message.metadata.runKey == runKey) {
          return true;
        }
      }
    } catch (e, s) {
      logError('failed to read digest completion', error: e, stackTrace: s);
    }
    return false;
  }

  /// Schedules the coordinator's next morning digest after either success or
  /// failure, because the current scheduled-wake record is consumed first.
  ///
  /// [completedDay] is the day this wake actually digested, and bounds the
  /// next slot so a catch-up that ran before the digest hour cannot re-arm a
  /// second digest for the day it just covered. It is null when the wake
  /// FAILED: nothing was digested, no `dailyWakeCompleted` watermark was
  /// written, and skipping today's slot would cost the user today's briefing
  /// over a transient error. A failed run therefore re-arms unbounded, which
  /// restores the same-day retry.
  Future<void> _scheduleNextCoordinatorDigest({
    required String agentId,
    required DateTime now,
    DateTime? completedDay,
  }) async {
    final next = completedDay == null
        ? nextDigestTime(now)
        : nextDigestTimeAfterDay(now, completedDay);
    await syncService.upsertEntity(
      AgentDomainEntity.scheduledWake(
        id: scheduledWakeRecordId(
          agentId,
          workspaceKey: coordinatorDigestWorkspaceKey,
        ),
        agentId: agentId,
        scheduledAt: next,
        status: ScheduledWakeStatus.pending,
        reason: dayAgentDigestReason,
        updatedAt: now,
        vectorClock: null,
        triggerTokens: [
          dayAgentDigestToken(dayAgentIdForDate(next)),
        ],
        workspaceKey: coordinatorDigestWorkspaceKey,
      ),
    );
  }
}
