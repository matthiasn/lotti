import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/agents/service/agent_template_service.dart';
import 'package:lotti/features/agents/service/soul_document_service.dart';
import 'package:lotti/features/agents/service/suggestion_retraction_service.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/agents/tools/event_language_handler.dart';
import 'package:lotti/features/agents/tools/event_tool_definitions.dart';
import 'package:lotti/features/agents/util/agent_error_logging.dart';
import 'package:lotti/features/agents/util/text_utils.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/agents/workflow/agent_prompt_cache_key.dart';
import 'package:lotti/features/agents/workflow/agent_report_embedding.dart';
import 'package:lotti/features/agents/workflow/agent_template_context.dart';
import 'package:lotti/features/agents/workflow/carrierless_attribution.dart';
import 'package:lotti/features/agents/workflow/deferred_change_items.dart';
import 'package:lotti/features/agents/workflow/episode_paragraph.dart';
import 'package:lotti/features/agents/workflow/event_agent_context_builder.dart';
import 'package:lotti/features/agents/workflow/event_agent_strategy.dart';
import 'package:lotti/features/agents/workflow/event_duration_evidence.dart';
import 'package:lotti/features/agents/workflow/event_people_directory.dart';
import 'package:lotti/features/agents/workflow/wake_result.dart';
import 'package:lotti/features/agents/workflow/wake_token_usage.dart';
import 'package:lotti/features/ai/conversation/conversation_manager.dart';
import 'package:lotti/features/ai/conversation/conversation_repository.dart';
import 'package:lotti/features/ai/database/embedding_store.dart';
import 'package:lotti/features/ai/model/inference_usage.dart';
import 'package:lotti/features/ai/on_device_embedding/on_device_embedding_repository.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/repository/cloud_inference_wrapper.dart';
import 'package:lotti/features/ai/util/forced_tool_choice.dart';
import 'package:lotti/features/ai/util/profile_resolver.dart';
import 'package:lotti/features/ai_consumption/service/ai_attribution_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:meta/meta.dart';
import 'package:openai_dart/openai_dart.dart';
import 'package:uuid/uuid.dart';

/// Assembles context, runs a conversation, and persists results for a single
/// Event Agent wake cycle.
///
/// Mirrors `ProjectAgentWorkflow` but is leaner: v1 events are narrate-led, so
/// there is no compaction / input-capture log, no daily-digest scheduling, and
/// no health band. It does persist deferred proposals (follow-up tasks) as a
/// pending change set. After a successful run the content gate is cleared
/// (`awaitingContent = false`).
class EventAgentWorkflow with AgentErrorLogging {
  new({
    required this.agentRepository,
    required this.conversationRepository,
    required this.aiConfigRepository,
    required this.cloudInferenceRepository,
    required this.journalRepository,
    required this.syncService,
    required this.templateService,
    required this.domainLogger,
    this.soulDocumentService,
    this.onPersistedStateChanged,
    this.journalDb,
    this.embeddingStore,
    this.embeddingRepository,
  });

  final AgentRepository agentRepository;
  final AgentSyncService syncService;
  final ConversationRepository conversationRepository;
  final AiConfigRepository aiConfigRepository;
  final CloudInferenceRepository cloudInferenceRepository;
  final JournalRepository journalRepository;
  final AgentTemplateService templateService;
  final SoulDocumentService? soulDocumentService;
  @override
  final DomainLogger domainLogger;

  @override
  LogDomain get errorLogDomain => LogDomain.agentWorkflow;
  final void Function(String agentId)? onPersistedStateChanged;

  /// The embedding pipeline the recap is indexed through, so the event is
  /// found by what its recap says — who was there, what happened. Null
  /// without the pipeline (ObjectBox unavailable, a test); the recap is then
  /// only on the page.
  final JournalDb? journalDb;
  final EmbeddingStore? embeddingStore;
  final OnDeviceEmbeddingRepository? embeddingRepository;

  static const _uuid = Uuid();

  late final EventAgentContextBuilder _contextBuilder =
      EventAgentContextBuilder(
        agentRepository: agentRepository,
        journalRepository: journalRepository,
        logError: logError,
      );

  /// Execute a full wake cycle for the given event agent.
  Future<WakeResult> execute({
    required AgentIdentityEntity agentIdentity,
    required String runKey,
    required Set<String> triggerTokens,
    required String threadId,
  }) async {
    final agentId = agentIdentity.id;

    logInfo(
      'wake start: agent=${DomainLogger.sanitizeId(agentId)}, '
      'triggers=${triggerTokens.length}',
      subDomain: 'execute',
    );

    // 1. Load current state, reconciled against the log.
    final state = await syncService.reconciledAgentState(agentId);
    if (state == null) {
      logInfo('no agent state found — aborting wake', subDomain: 'execute');
      return const WakeResult(success: false, error: 'No agent state found');
    }

    final eventId = state.slots.activeEventId;
    if (eventId == null) {
      logInfo('no active event ID — aborting wake', subDomain: 'execute');
      return const WakeResult(success: false, error: 'No active event ID');
    }

    final now = clock.now();

    // 2. Load the latest recap and the event entity.
    final lastReport = await agentRepository.getLatestReport(
      agentId,
      AgentReportScopes.current,
    );

    final eventEntity = await journalRepository.getJournalEntityById(eventId);
    if (eventEntity == null) {
      logInfo(
        'event not found in journal — aborting wake',
        subDomain: 'execute',
      );
      return const WakeResult(success: false, error: 'Event not found');
    }
    // An older version of Lotti on another device can have given it this agent.
    // The yes is a change of the event, which wakes the agent again.
    if (eventEntity.isHeldFromModels) {
      logInfo('no model may read the event yet', subDomain: 'execute');
      return const WakeResult(success: true);
    }

    // 3. Load observations and resolve template + provider.
    final observations = await recallAgentObservations(
      agentRepository,
      agentId,
      limit: eventObservationLookback,
    );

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
      logInfo('no provider configured — aborting wake', subDomain: 'execute');
      return const WakeResult(
        success: false,
        error: 'No inference provider configured',
      );
    }
    final modelId = resolvedProfile.thinkingModelId;
    final provider = resolvedProfile.thinkingProvider;

    // 4. Assemble system prompt and user message.
    final linkedEntriesContext = await _contextBuilder
        .buildLinkedEntriesContext(
          eventId,
        );
    final systemPrompt = _contextBuilder.buildSystemPrompt(
      version: templateCtx?.version,
      soulVersion: templateCtx?.soulVersion,
    );
    final tookPlace =
        eventEntity is JournalEvent &&
        eventEntity.data.status.tookPlace &&
        !eventEntity.meta.dateFrom.isAfter(now);
    final userMessage = _contextBuilder.buildUserMessage(
      eventEntity: eventEntity,
      lastReport: lastReport,
      observations: observations,
      linkedEntriesContext: linkedEntriesContext,
      tookPlace: tookPlace,
      triggerTokens: triggerTokens,
    );

    // 5. Create conversation and persist the user message for inspectability.
    final conversationId = conversationRepository.createConversation(
      systemMessage: systemPrompt,
      maxTurns: agentIdentity.config.maxTurnsPerWake,
    );
    final recordConsumption = canRecordAgentConsumption;

    // Persist the user message for inspectability as the full blob — *not* as a
    // v2 prompt record (ADR 0020), unlike the otherwise near-identical project
    // path in `project_agent_execute.dart`.
    //
    // That difference is deliberate, not drift. A v2 record stores a prompt
    // minus its derivable log block and re-derives that block on read, which
    // presupposes a compacted memory log to derive it from. A v1 event agent has
    // none: it is a narrate-only recap assembled from the event, its
    // observations and its linked entries, so every byte of this prompt is
    // non-derivable and there is nothing to elide. Storing a record here would
    // add a marker pointing at an empty derivation and cost a reconstruction
    // pass to get the same string back.
    try {
      final userPayloadId = _uuid.v4();
      await syncService.upsertEntity(
        AgentDomainEntity.agentMessagePayload(
          id: userPayloadId,
          agentId: agentId,
          createdAt: now,
          vectorClock: null,
          content: <String, Object?>{'text': userMessage},
        ),
      );
      await syncService.upsertEntity(
        AgentDomainEntity.agentMessage(
          id: _uuid.v4(),
          agentId: agentId,
          threadId: threadId,
          kind: AgentMessageKind.user,
          createdAt: now,
          vectorClock: null,
          contentEntryId: userPayloadId,
          metadata: AgentMessageMetadata(runKey: runKey),
        ),
      );
    } catch (e) {
      logError('failed to persist user message', error: e);
    }

    try {
      final strategy = EventAgentStrategy(
        domainLogger: domainLogger,
        syncService: syncService,
        agentId: agentId,
        threadId: threadId,
        runKey: runKey,
        tookPlace: tookPlace,
        hadEpisode: lastReport?.episode != null,
        loadPeople: () => EventPeopleDirectory.load(
          journalRepository: journalRepository,
          agentRepository: agentRepository,
          agentId: agentId,
          eventId: eventId,
        ),
        setLanguage: EventLanguageHandler(
          eventId: eventId,
          journalRepository: journalRepository,
          domainLogger: domainLogger,
        ).handle,
        hasPendingNote: () => hasPendingNote(
          agentRepository: agentRepository,
          agentId: agentId,
          eventId: eventId,
        ),
        loadFollowUpTitles: () => followUpTitles(
          agentRepository: agentRepository,
          journalRepository: journalRepository,
          agentId: agentId,
          eventId: eventId,
        ),
        loadDurationEvidence: () => EventDurationEvidence.load(
          journalRepository: journalRepository,
          agentRepository: agentRepository,
          agentId: agentId,
          eventId: eventId,
        ),
      );

      final tools = _contextBuilder.buildToolDefinitions();
      final inferenceRepo = CloudInferenceWrapper(
        cloudRepository: cloudInferenceRepository,
        completionLimit: resolvedProfile.thinkingModel?.maxCompletionTokens,
        geminiThinkingMode: resolvedProfile.thinkingModel?.geminiThinkingMode,
        promptCacheKey: await agentPromptCacheKey(
          localHost: syncService.localHost,
          provider: provider,
          profileId: resolvedProfile.profileId,
          agentId: agentId,
        ),
      );

      // Record template + soul provenance on the wake run log.
      if (templateCtx != null) {
        try {
          await agentRepository.updateWakeRunTemplate(
            runKey,
            templateCtx.template.id,
            templateCtx.version.id,
            resolvedModelId: modelId,
            soulId: templateCtx.soulVersion?.agentId,
            soulVersionId: templateCtx.soulVersion?.id,
          );
        } catch (e) {
          logError('failed to record template provenance', error: e);
        }
      }

      // 6. Run the conversation.
      Future<InferenceUsage?> send(
        String message,
        List<Tool> tools, {
        int? turnBudget,
      }) => conversationRepository.sendMessage(
        conversationId: conversationId,
        message: message,
        model: modelId,
        provider: provider,
        inferenceRepo: inferenceRepo,
        tools: tools,
        temperature: 0.3,
        strategy: strategy,
        consumptionAgentId: recordConsumption ? agentId : null,
        consumptionTaskId: recordConsumption ? eventId : null,
        consumptionCategoryId: recordConsumption
            ? eventEntity.meta.categoryId
            : null,
        consumptionWakeRunKey: recordConsumption ? runKey : null,
        consumptionThreadId: recordConsumption ? threadId : null,
        rethrowInferenceErrors: true,
        turnBudget: turnBudget,
      );

      var usage = await send(userMessage, tools);

      // 6b. Forced-report retry: if the model stopped without publishing a
      // recap, give it one more pass with `update_report` pinned. Without this,
      // a flubbed wake would clear the content gate having produced nothing.
      if (strategy.extractReportContent().isEmpty) {
        final retryUsage = await _forceUpdateReportIfMissing(
          conversationId: conversationId,
          modelId: modelId,
          provider: provider,
          inferenceRepo: inferenceRepo,
          tools: tools,
          strategy: strategy,
          consumptionAgentId: recordConsumption ? agentId : null,
          consumptionTaskId: recordConsumption ? eventId : null,
          consumptionCategoryId: recordConsumption
              ? eventEntity.meta.categoryId
              : null,
          consumptionWakeRunKey: recordConsumption ? runKey : null,
          consumptionThreadId: recordConsumption ? threadId : null,
        );
        usage = InferenceUsage.sumCalls([usage, retryUsage]);
      }

      // 6c. The recap has no episode, which the one before had.
      if (strategy.lostEpisode) {
        try {
          final asked = await send(
            episodeMissingPrompt,
            [
              for (final tool in tools)
                if (tool.function.name == EventAgentToolNames.updateReport)
                  tool,
            ],
            // Its own turn: the report before it may have used every one.
            turnBudget: 1,
          );
          usage = InferenceUsage.sumCalls([usage, asked]);
        } catch (e, stackTrace) {
          logError(
            'the request for a lost episode failed — keeping the report',
            error: e,
            stackTrace: stackTrace,
          );
        }
      }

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

      final manager = conversationRepository.getConversation(conversationId);
      final finalContent = manager?.finalAssistantContent;
      strategy.recordFinalResponse(finalContent);

      // 7. Persist all wake outputs. Strip any internal entity ids the model
      // echoed into the recap (the event context hands it real linked-entity
      // ids for tool calls; weaker models copy them into the prose).
      final reportContent = sanitizeAgentReportText(
        strategy.extractReportContent(),
      );
      final rawTldr = strategy.extractReportTldr();
      final reportTldr = rawTldr == null
          ? null
          : sanitizeAgentReportText(rawTldr);
      final rawOneLiner = strategy.extractReportOneLiner();
      final reportOneLiner = rawOneLiner == null
          ? null
          : sanitizeAgentReportText(rawOneLiner);
      final rawEpisode = strategy.extractReportEpisode();
      final reportEpisode = rawEpisode == null
          ? null
          : sanitizeAgentReportText(rawEpisode);
      // A recap is the whole point of the wake. If it is still empty here, the
      // forced `update_report` retry above also produced nothing, so this wake
      // is a failure — not a no-op success.
      final hasReport = reportContent.isNotEmpty;
      final extractedObservations = strategy.extractObservations();
      final deferredItems = strategy.extractDeferredItems();
      final reportId = hasReport ? _uuid.v4() : null;
      final attributionEnvelope = await prepareAgentReportAttribution(
        runKey: runKey,
        reportId: reportId,
      );

      await syncService.runInTransaction(() async {
        final latestState =
            await agentRepository.getAgentState(agentId) ?? state;

        // Persist thought.
        final thoughtText = strategy.finalResponse;
        if (thoughtText != null) {
          final thoughtPayloadId = _uuid.v4();
          await syncService.upsertEntity(
            AgentDomainEntity.agentMessagePayload(
              id: thoughtPayloadId,
              agentId: agentId,
              createdAt: now,
              vectorClock: null,
              content: <String, Object?>{'text': thoughtText},
            ),
          );
          await syncService.upsertEntity(
            AgentDomainEntity.agentMessage(
              id: _uuid.v4(),
              agentId: agentId,
              threadId: threadId,
              kind: AgentMessageKind.thought,
              createdAt: now,
              vectorClock: null,
              contentEntryId: thoughtPayloadId,
              metadata: AgentMessageMetadata(runKey: runKey),
            ),
          );
        }

        // Persist recap report.
        if (reportContent.isNotEmpty) {
          await syncService.upsertEntity(
            AgentDomainEntity.agentReport(
              id: reportId!,
              agentId: agentId,
              scope: AgentReportScopes.current,
              createdAt: now,
              vectorClock: null,
              content: reportContent,
              tldr: reportTldr,
              oneLiner: reportOneLiner,
              episode: reportEpisode,
              provenance: <String, Object?>{
                if (attributionEnvelope != null)
                  aiAttributionProvenanceKey: attributionEnvelope.toJson(),
              },
              threadId: threadId,
            ),
          );

          final existingHead = await agentRepository.getReportHead(
            agentId,
            AgentReportScopes.current,
          );
          final headId = existingHead?.id ?? _uuid.v4();
          await syncService.upsertEntity(
            AgentDomainEntity.agentReportHead(
              id: headId,
              agentId: agentId,
              scope: AgentReportScopes.current,
              reportId: reportId,
              updatedAt: now,
              // Carry the head this write replaces (ADR 0068 addendum): built
              // on no clock it would be resolved as concurrent with that head,
              // and lose to it on an equal or skewed timestamp.
              vectorClock: existingHead?.vectorClock,
            ),
          );
        }

        await persistAgentObservations(
          syncService,
          agentId: agentId,
          threadId: threadId,
          runKey: runKey,
          now: now,
          observations: extractedObservations,
        );

        // In the same transaction as the proposal that replaces it, so the
        // card never shows two times for the event, or none.
        await SuggestionRetractionService(
          syncService: syncService,
          domainLogger: domainLogger,
        ).applyStaged(strategy.extractSupersededItems());

        // Persist deferred proposals (follow-up tasks) as a pending change set
        // keyed by the event id, so the detail page can surface them for
        // accept/reject.
        if (deferredItems.isNotEmpty) {
          final changeItems = buildDeferredChangeItems(
            deferredItems,
            buildHumanSummary,
          );

          await syncService.upsertEntity(
            AgentDomainEntity.changeSet(
              id: _uuid.v4(),
              agentId: agentId,
              taskId: eventId,
              threadId: threadId,
              runKey: runKey,
              status: ChangeSetStatus.pending,
              items: changeItems,
              createdAt: now,
              vectorClock: null,
            ),
          );
        }

        // Only a wake that produced a recap clears the content gate and counts
        // as a success. When the recap is still empty (the forced retry also
        // failed), keep `awaitingContent` armed and bump the failure count so a
        // later content arrival re-triggers the agent instead of leaving the
        // event with a permanently empty recap.
        final hostId = await syncService.localHost();
        await syncService.upsertEntity(
          latestState.copyWith(
            lastWakeAt: now,
            updatedAt: now,
            awaitingContent: !hasReport && latestState.awaitingContent,
            consecutiveFailureCount: hasReport
                ? 0
                : latestState.consecutiveFailureCount + 1,
            wakeCounter: latestState.wakeCounter.increment(hostId),
          ),
        );

        if (hasReport) {
          await syncService.appendMilestone(
            agentId: agentId,
            milestone: AgentMilestone.wakeCompleted,
            createdAt: now,
            threadId: threadId,
            runKey: runKey,
          );
        }
      });
      if (attributionEnvelope != null) {
        try {
          await getIt<AiAttributionService>().finalize(attributionEnvelope);
        } catch (error, stackTrace) {
          logError(
            'report attribution projection remains pending for recovery',
            error: error,
            stackTrace: stackTrace,
          );
        }
      } else if (recordConsumption) {
        await finalizeCarrierlessAgentAttribution(
          runKey: runKey,
          logger: this,
          status: AiWorkStatus.partial,
          errorCode: 'output_carrier_unavailable',
        );
      }
      onPersistedStateChanged?.call(agentId);

      // Index the recap under the event, so a meaning search for who was
      // there or what happened finds the event. Never throws.
      if (reportId != null && journalDb != null) {
        await embedAgentReport(
          embeddingStore: embeddingStore,
          embeddingRepository: embeddingRepository,
          journalDb: journalDb!,
          reportId: reportId,
          reportContent: reportContent,
          subjectId: eventId,
          reportTldr: reportTldr,
          reportOneLiner: reportOneLiner,
          logError: logError,
        );
      }

      logInfo(
        'wake completed: ${extractedObservations.length} observations',
        subDomain: 'execute',
      );

      return hasReport
          ? const WakeResult(success: true)
          : const WakeResult(
              success: false,
              error: 'event agent produced no recap',
            );
    } catch (e, s) {
      logError('wake failed', error: e, stackTrace: s);

      await finalizeCarrierlessAgentAttribution(
        runKey: runKey,
        logger: this,
        status: AiWorkStatus.failed,
        errorCode: e.runtimeType.toString(),
        errorSummary: e.toString(),
      );

      try {
        // Re-read state in a transaction before bumping the failure count, so a
        // concurrent gate-clear or a peer device's state write that landed
        // since the wake-start snapshot is not clobbered (e.g. resurrecting
        // `awaitingContent` or reverting a newer `wakeCounter`).
        await syncService.runInTransaction(() async {
          final current = await agentRepository.getAgentState(agentId) ?? state;
          await syncService.upsertEntity(
            current.copyWith(
              updatedAt: now,
              consecutiveFailureCount: current.consecutiveFailureCount + 1,
            ),
          );
        });
      } catch (stateError, s) {
        logError(
          'failed to update failure count',
          error: stateError,
          stackTrace: s,
        );
      }

      return WakeResult.failed(kind: 'Event agent', error: e);
    } finally {
      conversationRepository.deleteConversation(conversationId);
    }
  }

  /// Issues a second, forced inference pass to recover a missing recap.
  ///
  /// When the model stops without calling `update_report`, this sends one more
  /// `sendMessage` with `toolChoice` pinned to `update_report` and the tool list
  /// restricted to it, mirroring the task agent. Any failure inside the retry is
  /// swallowed (a partial wake is persisted); returns the retry's token usage.
  Future<InferenceUsage?> _forceUpdateReportIfMissing({
    required String conversationId,
    required String modelId,
    required AiConfigInferenceProvider provider,
    required CloudInferenceWrapper inferenceRepo,
    required List<Tool> tools,
    required EventAgentStrategy strategy,
    String? consumptionAgentId,
    String? consumptionTaskId,
    String? consumptionCategoryId,
    String? consumptionWakeRunKey,
    String? consumptionThreadId,
  }) async {
    logInfo(
      'no recap published — retrying with forced update_report',
      subDomain: 'execute',
    );
    final forcedToolChoice = forcedToolChoiceFor(
      modelId: modelId,
      toolName: EventAgentToolNames.updateReport,
    );
    final reportOnlyTools = tools
        .where((tool) => tool.function.name == EventAgentToolNames.updateReport)
        .toList(growable: false);

    try {
      return await conversationRepository.sendMessage(
        conversationId: conversationId,
        message:
            'You did not call `update_report` before stopping. Call it now '
            'with a concise `oneLiner`, a 1-2 sentence `tldr`, the full '
            'markdown `content` and, if there is something to tell, the '
            '`episode` paragraph. This is the final, mandatory step of the '
            'recap — respond with nothing else.',
        model: modelId,
        provider: provider,
        inferenceRepo: inferenceRepo,
        tools: reportOnlyTools,
        toolChoice: forcedToolChoice,
        temperature: 0.3,
        strategy: strategy,
        consumptionAgentId: consumptionAgentId,
        consumptionTaskId: consumptionTaskId,
        consumptionCategoryId: consumptionCategoryId,
        consumptionWakeRunKey: consumptionWakeRunKey,
        consumptionThreadId: consumptionThreadId,
        rethrowInferenceErrors: true,
        // Its own turn: the recap before it may have used every one.
        turnBudget: 1,
      );
    } catch (e, s) {
      logError(
        'forced update_report retry failed — persisting partial wake',
        error: e,
        stackTrace: s,
      );
      return null;
    }
  }

  /// Whether a `suggest_note` of [agentId]'s for [eventId] is still pending
  /// in its change sets — read over the same window the people directory
  /// reads, so an older pending note is not missed behind newer proposals.
  @visibleForTesting
  static Future<bool> hasPendingNote({
    required AgentRepository agentRepository,
    required String agentId,
    required String eventId,
  }) async {
    final changeSets = await agentRepository.getPendingChangeSets(
      agentId,
      taskId: eventId,
      limit: EventPeopleDirectory.historyWindow,
    );
    return changeSets.any(
      (changeSet) => changeSet.items.any(
        (item) =>
            item.toolName == EventAgentToolNames.suggestNote &&
            item.status == ChangeItemStatus.pending,
      ),
    );
  }

  /// The titles, normalized ([EventAgentStrategy.normalizeFollowUpTitle]),
  /// a new follow-up of [agentId]'s for [eventId] must not repeat: every live
  /// task linked from the event, private ones included — a confirmed
  /// follow-up among them, or one the user added — and every follow-up still awaiting the user or that
  /// they dismissed. A confirmed follow-up whose task was deleted since may
  /// be proposed again. Read over the people directory's window, as
  /// [hasPendingNote] is.
  @visibleForTesting
  static Future<Set<String>> followUpTitles({
    required AgentRepository agentRepository,
    required JournalRepository journalRepository,
    required String agentId,
    required String eventId,
  }) async {
    String? titleOf(Map<String, dynamic>? args) => switch (args?['title']) {
      final String title when title.trim().isNotEmpty =>
        EventAgentStrategy.normalizeFollowUpTitle(title),
      _ => null,
    };
    final titles = <String>{
      // A private task counts while private entries are hidden: the set
      // never reaches the model, and a duplicate is a duplicate.
      for (final entity
          in await journalRepository.getLinkedEntitiesIncludingPrivate(
            linkedTo: eventId,
          ))
        if (entity is Task && entity.meta.deletedAt == null)
          EventAgentStrategy.normalizeFollowUpTitle(entity.data.title),
    };
    for (final changeSet in await agentRepository.getPendingChangeSets(
      agentId,
      taskId: eventId,
      limit: EventPeopleDirectory.historyWindow,
    )) {
      for (final item in changeSet.items) {
        if (item.toolName == EventAgentToolNames.suggestFollowUpTask &&
            item.status == ChangeItemStatus.pending) {
          if (titleOf(item.args) case final title?) titles.add(title);
        }
      }
    }
    for (final decision in await agentRepository.getChangeDecisions(
      agentId,
      taskId: eventId,
      limit: EventPeopleDirectory.historyWindow,
    )) {
      if (decision.toolName == EventAgentToolNames.suggestFollowUpTask &&
          decision.verdict == ChangeDecisionVerdict.rejected) {
        if (titleOf(decision.args) case final title?) titles.add(title);
      }
    }
    return titles;
  }

  /// Builds a user-facing one-line summary for a deferred tool call.
  @visibleForTesting
  static String buildHumanSummary(String toolName, Map<String, dynamic> args) {
    switch (toolName) {
      case EventAgentToolNames.suggestFollowUpTask:
        final title = args['title'];
        return title is String && title.trim().isNotEmpty
            ? 'Follow-up task: ${title.trim()}'
            : 'Suggest a follow-up task';
      case EventAgentToolNames.suggestPerson:
        final name = args[EventAgentPersonToolArgs.personName];
        return name is String && name.trim().isNotEmpty
            ? 'Add ${name.trim()} to the event'
            : 'Suggest a person for the event';
      case EventAgentToolNames.suggestNote:
        final text = args[EventAgentNoteToolArgs.text];
        return text is String && text.trim().isNotEmpty
            ? 'Add a note: ${text.trim()}'
            : 'Suggest a note for the event';
      case EventAgentToolNames.suggestEventDuration:
        return "Set the event's time to "
            '${args[EventAgentDurationToolArgs.startTime]} – '
            '${args[EventAgentDurationToolArgs.endTime]}';
      default:
        return 'Deferred: $toolName';
    }
  }
}
