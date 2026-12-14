part of 'task_agent_workflow.dart';

/// The full wake-cycle execution of [TaskAgentWorkflow]. Extracted into a
/// part-file extension to keep the workflow under the size limit; the class
/// keeps a thin public [TaskAgentWorkflow.execute] delegator so mocks keep
/// intercepting it.
extension TaskAgentExecute on TaskAgentWorkflow {
  /// Implementation of [TaskAgentWorkflow.execute].
  Future<WakeResult> executeImpl({
    required AgentIdentityEntity agentIdentity,
    required String runKey,
    required Set<String> triggerTokens,
    required String threadId,
  }) async {
    final agentId = agentIdentity.id;
    final preparationTimer = Stopwatch()..start();
    final conversationTimer = Stopwatch();
    final persistenceTimer = Stopwatch();

    logInfo(
      'wake start: agent=${DomainLogger.sanitizeId(agentId)}, '
      'triggers=${triggerTokens.length}',
      subDomain: 'execute',
    );

    // 1. Load current state + both memory types. The wake acts on the
    // log-reconciled state (PR 4 B6), so a watermark/slot the cache lost to LWW
    // self-heals before the agent decides anything.
    final state = await syncService.reconciledAgentState(agentId);
    if (state == null) {
      logInfo('no agent state found — aborting wake', subDomain: 'execute');
      return const WakeResult(success: false, error: 'No agent state found');
    }

    final taskId = state.slots.activeTaskId;
    if (taskId == null) {
      logInfo('no active task ID — aborting wake', subDomain: 'execute');
      return const WakeResult(success: false, error: 'No active task ID');
    }

    logInfo(
      'state resolved, taskId=${DomainLogger.sanitizeId(taskId)}',
      subDomain: 'execute',
    );

    // Capture timestamp once for the whole wake so all writes share causality.
    final now = clock.now();

    // 1a. Capture this wake's user-content sources into the log (ADR 0020),
    // per-source and content-addressed, BEFORE assembly so the input frontier
    // reflects the latest content. Non-fatal: a capture failure must not abort.
    final memory = AgentWakeMemory(
      syncService: syncService,
      inputCaptureService: inputCaptureService,
      logSummarizer: logSummarizer,
      domainLogger: domainLogger,
    );
    final (:sources, :linkedEntries) = await _renderWakeSources(taskId);

    var captureSucceeded = false;
    final renderedSources = sources;
    if (inputCaptureService != null && renderedSources != null) {
      captureSucceeded = await memory.capture(
        agentId: agentId,
        sources: renderedSources,
        at: now,
        threadId: threadId,
        runKey: runKey,
      );
    }

    // 2. Resolve the agent's template and active version. (Resolved before
    // compaction so the summarizer can use the wake's own model.)
    final templateCtx = await resolveAgentTemplateContext(
      templateService: templateService,
      soulDocumentService: soulDocumentService,
      agentId: agentId,
      onTrace: (message) => logInfo(message, subDomain: 'resolve'),
    );
    if (templateCtx == null) {
      logInfo('no template assigned — aborting wake', subDomain: 'execute');
      return const WakeResult(
        success: false,
        error: 'No template assigned to agent',
      );
    }

    logInfo(
      'template=${DomainLogger.sanitizeId(templateCtx.template.id)}, '
      'version=${DomainLogger.sanitizeId(templateCtx.version.id)}, '
      // The template's own model; the one the wake runs on is in `route:`.
      'templateModel=${templateCtx.version.modelId ?? templateCtx.template.modelId}',
      subDomain: 'execute',
    );

    // 3. Resolve inference profile (or legacy modelId) → provider.
    final profileResolver = ProfileResolver(
      aiConfigRepository: this.aiConfigRepository,
      domainLogger: domainLogger,
      categoryProfileLookup: categoryDefaultProfileLookup(journalDb),
    );
    final resolvedSetup = await profileResolver.resolveDetailed(
      agentConfig: agentIdentity.config,
      template: templateCtx.template,
      version: templateCtx.version,
    );
    final resolvedProfile = resolvedSetup.profile;
    if (resolvedProfile == null) {
      if (agentIdentity.config.inferenceSetup != null) {
        logInfo(
          'typed inference setup is ${resolvedSetup.status.name} — aborting wake',
          subDomain: 'execute',
        );
        return WakeResult(
          success: false,
          error: 'Inference setup is ${resolvedSetup.status.name}',
        );
      }
      final modelId =
          templateCtx.version.modelId ?? templateCtx.template.modelId;
      logInfo(
        'no provider configured for model $modelId — aborting wake',
        subDomain: 'execute',
      );
      return const WakeResult(
        success: false,
        error: 'No inference provider configured',
      );
    }
    final modelId = resolvedProfile.thinkingModelId;
    final provider = resolvedProfile.thinkingProvider;
    // A setup that follows its category resolves afresh on every wake, so the
    // model can change between wakes without the agent's config changing.
    logInfo(
      'route: model=$modelId, '
      'provider=${provider.inferenceProviderType.name}, '
      'profile=${DomainLogger.sanitizeId(resolvedProfile.profileId ?? '-')}, '
      'source=${resolvedSetup.source?.name}, '
      'origin=${resolvedSetup.setupOrigin?.name}',
      subDomain: 'execute',
    );

    // 3a. Unchanged-input gate: an automatic wake whose inputs match the last
    // completed wake's would show the model the same task again, so it ends
    // here, before compaction, prompt assembly and inference. The completed
    // run keeps the report fresh and carries the fingerprint forward.
    String Function()? renderState;
    String? knowledge;
    if (renderedSources != null) {
      final result = await _recordInputFingerprint(
        agentId: agentId,
        taskId: taskId,
        runKey: runKey,
        sources: renderedSources,
        linkedEntityIds: {for (final entry in linkedEntries!) entry.meta.id},
        templateCtx: templateCtx,
        modelId: modelId,
      );
      if (result.skip) return const WakeResult(success: true);
      renderState = result.renderState;
      knowledge = result.knowledge;
    }
    final runSnapshot = InferenceRunSnapshot(
      runKey: runKey,
      threadId: threadId,
      setupSource: resolvedSetup.source,
      setupOrigin: resolvedSetup.setupOrigin,
      // The profile that resolved for this run, not the setup's stored id:
      // a setup that follows its category runs on the category's profile
      // now, or the Settings default.
      profileId: resolvedProfile.profileId,
      executor: InferenceRouteSnapshot.fromResolvedProfile(resolvedProfile),
    );

    // One ledger fetch feeds the compactor's decision events (below), the
    // LLM prompt (open proposals + legacy resolved view) and the
    // ChangeSetBuilder (open pending sets for cross-wake dedup).
    final ledger = await agentRepository.getProposalLedger(
      agentId,
      taskId: taskId,
      resolvedLimit: TaskAgentWorkflow.resolvedDecisionWindow,
    );
    if (ledger.resolved.length >= TaskAgentWorkflow.resolvedDecisionWindow) {
      // No silent caps: beyond the window, the oldest UNFOLDED verdicts
      // would leave the event substrate before being summarized (folded
      // verdicts stay provably covered via the checkpoint's coveredSources).
      logInfo(
        'resolved-decision window saturated '
        '(${ledger.resolved.length} >= $TaskAgentWorkflow.resolvedDecisionWindow): oldest '
        'unfolded verdicts may drop from the event tail',
        subDomain: 'compaction',
      );
    }

    // 1b. Compaction (ADR 0017) — the shared per-wake memory pipeline: flag
    // read fresh each wake, fold past the trigger watermark with the wake's
    // resolved model, assemble the compacted log, evaluate the read-flip
    // gates. Resolved proposal verdicts join the event substrate as inline
    // events — they interleave chronologically with the content that
    // motivated them and fold into summaries, instead of being re-rendered
    // (and eventually capped away) in a separate prompt section every wake.
    final memoryView = await memory.compactAndAssemble(
      agentId: agentId,
      captureSucceeded: captureSucceeded,
      completionLimit: resolvedProfile.thinkingModel?.maxCompletionTokens,
      model: modelId,
      provider: provider,
      at: now,
      threadId: threadId,
      runKey: runKey,
      budget: compactionTailBudgetTokens,
      retainTokens: compactionTailRetainTokens,
      inlineEvents: decisionEventsFromLedger(ledger.resolved),
    );
    final compactedTaskLog = memoryView.compactedLog;
    final useCompactedLog = memoryView.useCompactedLog;

    final lastReport = await agentRepository.getLatestReport(
      agentId,
      AgentReportScopes.current,
    );
    final journalObservations = await recallAgentObservations(
      agentRepository,
      agentId,
      limit: taskObservationLookback,
    );

    // 2. Build task context from journal domain (independent fetches in
    //    parallel).
    // Of other tasks, only the linked ones enter this context up front, and
    // only as one-liners within a budget (`LinkedTaskDirectory`) — injecting
    // TLDRs polluted the window. The model reads deeper on demand:
    // `get_task_tldr` / `get_task_report` for a linked task, and
    // `find_related_tasks` searches by meaning, on the device, when a note
    // talks about other work it does not link yet.
    // With compaction on, the inline log entries are dropped from the task
    // header and supplied instead as `active summary + uncovered tail` from
    // the captured log (the read-flip).
    final (
      taskDetails,
      projectContextJson,
      linkedTasks,
      categoryKnowledge,
      pullRequestsContext,
      documents,
      deletedDocuments,
      peopleContext,
    ) = await (
      // Compacted wakes get the task STATE as compact markdown (the log is
      // event material supplied separately); legacy wakes keep the full JSON
      // header with the inline log entries.
      useCompactedLog
          ? renderState == null
                ? this.aiInputRepository
                      .buildTaskStateMarkdown(taskId)
                      .then((state) => state?.prompt())
                : Future.syncValue(renderState())
          : this.aiInputRepository.buildTaskDetailsJson(id: taskId),
      this.aiInputRepository.buildProjectContextJsonForTask(taskId),
      _buildLinkedTasksContext(taskId),
      renderState == null
          ? this.aiInputRepository.buildCategoryKnowledge(taskId)
          : Future.syncValue(knowledge),
      _buildPullRequestsContext(taskId),
      _taskDocumentDirectory(taskId),
      _deletedTaskDocuments(taskId),
      _contextBuilder.buildPeopleContext(taskId),
    ).wait;

    if (taskDetails == null) {
      logInfo(
        'task not found in journal — aborting wake',
        subDomain: 'execute',
      );
      return const WakeResult(success: false, error: 'Task not found');
    }
    final taskAttentionContext = await _maintainAndLoadAttentionClaims(
      agentId: agentId,
      taskId: taskId,
    );

    // 5. Assemble conversation context (the ledger was fetched before
    // compaction, which consumes its resolved entries as decision events).
    final pendingSets = ledger.pendingSets;

    // The report's prose is withheld from the model, so a fact it states
    // that is no longer true — a status the user changed, a "due today" the
    // calendar has since passed — is computed here rather than left for the
    // model to notice.
    final reportFactDrifts = TaskAgentReportPolicy.factDriftsSinceReport(
      task: taskAttentionContext.task?.data,
      report: lastReport,
      now: now,
    );
    if (reportFactDrifts.isNotEmpty) {
      logInfo(
        'report facts no longer true: '
        '${reportFactDrifts.map((drift) => drift.fact).join(', ')}',
        subDomain: 'execute',
      );
    }

    // Read once per wake: the message's `## Project` cue and the project
    // tools' gate both depend on it.
    final categoryHasProjects = await _categoryHasProjects(
      taskAttentionContext.task?.meta.categoryId,
    );

    final systemPrompt = _buildSystemPrompt(templateCtx, modelId: modelId);
    final builtMessage = await _buildUserMessage(
      agentId: agentId,
      hasReport: lastReport != null,
      journalObservations: journalObservations,
      linkedEntries: linkedEntries,
      taskDetails: taskDetails,
      projectContextJson: projectContextJson,
      linkedTasksJson: linkedTasks.json,
      categoryKnowledge: categoryKnowledge,
      pullRequestsContext: pullRequestsContext,
      documentsContext: await _documentsContext(documents, deletedDocuments),
      peopleContext: peopleContext,
      triggerTokens: triggerTokens,
      taskId: taskId,
      ledger: ledger,
      attentionClaims: taskAttentionContext.claims,
      task: taskAttentionContext.task,
      timeService: getIt<TimeService>(),
      // Only attach the compacted log when we're actually using it (the inline
      // log was dropped); otherwise the full inline log already carries it.
      compactedTaskLog: useCompactedLog ? compactedTaskLog : null,
      reportFactDrifts: reportFactDrifts,
      projectCandidates: categoryHasProjects
          ? await _projectCandidates(taskAttentionContext.task)
          : const [],
      agentState: state,
    );
    final userMessage = builtMessage.text;

    // 6. Create conversation and run with strategy.
    final conversationId = conversationRepository.createConversation(
      systemMessage: systemPrompt,
      maxTurns: agentIdentity.config.maxTurnsPerWake,
    );

    // 6a. Persist the prompts for inspectability before sending to the LLM.
    await _persistWakePrompts(
      agentId: agentId,
      threadId: threadId,
      runKey: runKey,
      now: now,
      systemPrompt: systemPrompt,
      builtMessage: builtMessage,
      memoryView: memoryView,
    );

    // Visible to the failure path below: incremental flushes commit as they
    // go, so a wake that dies later still has suggestions on disk that need
    // finalizing.
    ChangeSetBuilder? flushedChangeSets;

    try {
      final executor = AgentToolExecutor(
        syncService: syncService,
        allowedCategoryIds: agentIdentity.allowedCategoryIds,
        runKey: runKey,
        agentId: agentId,
        threadId: threadId,
        domainLogger: domainLogger,
      );

      final changeSetBuilder = _buildChangeSetBuilder(
        agentId: agentId,
        taskId: taskId,
        threadId: threadId,
        runKey: runKey,
      );

      flushedChangeSets = changeSetBuilder;

      final retractionService = SuggestionRetractionService(
        syncService: syncService,
        domainLogger: domainLogger,
        onChangeSetRetracted:
            changeSetNotificationService?.syncAfterAgentRetraction,
      );

      // Only compute the payload gates when the flag is on: each is a real
      // query, and a wake that will advertise everything anyway should not pay
      // for the answers. Whether the pull request tools exist for this task at
      // all is decided on every wake, and so is whether the related-task
      // tools do: a search that cannot run has nothing to find, and with no
      // linked task either there is nothing to read.
      final pullRequests = await _pullRequestToolAvailability(
        taskId,
        linkedEntries,
      );
      final relatedTasks = await _relatedTaskLookup(
        agentIdentity.allowedCategoryIds,
        linkedIds: linkedTasks.taskIds,
      );
      final wakeFacts = narrowToolSurface
          ? await _resolveWakeFacts(
              linkedEntries: linkedEntries,
              taskId: taskId,
              ledger: ledger,
              attentionClaims: taskAttentionContext.claims,
              hasCategoryProjects: categoryHasProjects,
              pullRequests: pullRequests,
              hasRelatedTaskSearch: relatedTasks.canSearch,
              hasLinkedTasks: linkedTasks.taskIds.isNotEmpty,
              hasDocuments: documents.isNotEmpty,
              hasFoldedHistory: memoryView.activeSummaryId != null,
            )
          : TaskAgentWakeFacts(
              hasPullRequestRepository: pullRequests.repository,
              hasLinkedPullRequests: pullRequests.linked,
              hasRelatedTaskSearch: relatedTasks.canSearch,
              hasLinkedTasks: linkedTasks.taskIds.isNotEmpty,
              hasDocumentSource: taskDocuments != null,
              hasDocuments: documents.isNotEmpty,
              hasFoldedHistory: memoryView.activeSummaryId != null,
            );
      final tools = _contextBuilder.buildToolDefinitions(facts: wakeFacts);
      // Names the block that changed when a wake's opening request misses
      // the provider's prompt cache; hashes only, no prompt text.
      logInfo(
        promptFingerprint(
          systemPrompt: systemPrompt,
          tools: tools,
          userMessage: userMessage,
          logStart: builtMessage.logStart,
          logEnd: builtMessage.logEnd,
          activeSummaryId: memoryView.activeSummaryId,
        ),
        subDomain: 'cache',
      );

      final strategy = _buildStrategy(
        tools: tools,
        executor: executor,
        agentId: agentId,
        threadId: threadId,
        runKey: runKey,
        taskId: taskId,
        changeSetBuilder: changeSetBuilder,
        ledger: ledger,
        retractionService: retractionService,
        relatedTasks: relatedTasks,
        // The log the wake assembled, verdicts included, and everything a
        // fold has taken out of it.
        memoryRecall: agentMemoryRecall(
          syncService: syncService,
          agentId: agentId,
          logger: domainLogger,
          inlineEvents: decisionEventsFromLedger(ledger.resolved),
        ),
        documents: documents,
        profile: resolvedProfile,
        priorObservationTexts: [
          for (final observation in journalObservations) observation.text,
        ],
      );

      final inferenceRepo = CloudInferenceWrapper(
        cloudRepository: this.cloudInferenceRepository,
        completionLimit: resolvedProfile.thinkingModel?.maxCompletionTokens,
        geminiThinkingMode: resolvedProfile.thinkingModel?.geminiThinkingMode,
        // Every wake of this agent shares a prompt prefix; the agent id is a
        // random UUID, so it routes requests together without carrying content.
        promptCacheKey: agentId,
      );

      // Record template + soul provenance and the resolved model on the wake
      // run log entry so that modelIdForThread can return an accurate model
      // even for failed/incomplete wakes that never persist token usage.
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
        // Non-fatal: the wake can proceed without provenance tracking.
      }

      // Resolve consumption owner ids only when a recorder is wired, so the
      // wake path (and its DB reads) is untouched when tracking is off.
      final recordConsumption = getIt.isRegistered<AiInteractionCapture>();
      final consumptionCategoryId = recordConsumption
          ? (await journalDb.journalEntityById(taskId))?.categoryId
          : null;

      // 7. Invoke the LLM and execute tool calls via AgentToolExecutor.
      final inferenceTemperature =
          TaskAgentEvidenceSynthesis.usesCompactScaffold(modelId) ? 0.0 : 0.3;
      preparationTimer.stop();
      conversationTimer.start();
      var usage = await conversationRepository.sendMessage(
        conversationId: conversationId,
        message: userMessage,
        model: modelId,
        provider: provider,
        inferenceRepo: inferenceRepo,
        tools: tools,
        temperature: inferenceTemperature,
        strategy: strategy,
        consumptionAgentId: recordConsumption ? agentId : null,
        consumptionTaskId: recordConsumption ? taskId : null,
        consumptionCategoryId: consumptionCategoryId,
        consumptionWakeRunKey: recordConsumption ? runKey : null,
        consumptionThreadId: recordConsumption ? threadId : null,
        rethrowInferenceErrors: true,
      );

      // 7b. First reports and material mutations require publication. Label
      // and language housekeeping alone preserve an existing report; a fact
      // the last report states that is no longer true never does.
      final reportMissing = strategy.extractReportContent().isEmpty;
      final reportWasRequired = TaskAgentReportPolicy.requiresReport(
        hasExistingReport: lastReport != null,
        reportFactsDrifted: reportFactDrifts.isNotEmpty,
        successfulToolNames: strategy.extractSuccessfulMutations().map(
          (mutation) => mutation.toolName,
        ),
      );
      if (reportMissing && reportWasRequired) {
        final retryUsage = await _forceUpdateReportIfMissing(
          conversationId: conversationId,
          modelId: modelId,
          provider: provider,
          inferenceRepo: inferenceRepo,
          tools: tools,
          strategy: strategy,
          consumptionAgentId: recordConsumption ? agentId : null,
          consumptionTaskId: recordConsumption ? taskId : null,
          consumptionCategoryId: consumptionCategoryId,
          consumptionWakeRunKey: recordConsumption ? runKey : null,
          consumptionThreadId: recordConsumption ? threadId : null,
          temperature: inferenceTemperature,
        );
        usage = InferenceUsage.sumCalls([usage, retryUsage]);
      }

      final (
        report: effectiveReport,
        editorUsage: reportEditorUsage,
        outcome: reportFinalizerOutcome,
      ) = await _finalizeReport(
        strategy: strategy,
        provider: provider,
        modelId: modelId,
        inferenceRepo: inferenceRepo,
        task: taskAttentionContext.task,
        reportWasRequired: reportWasRequired,
        templateCtx: templateCtx,
        recordConsumption: recordConsumption,
        consumptionCategoryId: consumptionCategoryId,
        agentId: agentId,
        taskId: taskId,
        runKey: runKey,
        threadId: threadId,
      );

      conversationTimer.stop();
      persistenceTimer.start();

      // Persist token usage as a synced entity (non-fatal on failure).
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
      await persistWakeTokenUsage(
        syncService: syncService,
        usage: reportEditorUsage,
        agentId: agentId,
        runKey: runKey,
        threadId: threadId,
        modelId: meliousQwen35122BA10BModelId,
        templateCtx: templateCtx,
        now: now,
        logError: logError,
      );

      // Capture the final assistant response from the conversation manager.
      final manager = conversationRepository.getConversation(conversationId);
      final finalContent = manager?.finalAssistantContent;
      strategy.recordFinalResponse(finalContent);

      // 7–11. Persist all wake outputs atomically. Wrapping in a transaction
      // ensures the state revision is only bumped if all outputs (thought,
      // report, observations) are successfully written.
      final reportSections =
          TaskAgentReportPolicy.withoutPublicationNoiseSections(
            effectiveReport?.sections ?? strategy.extractReportSections(),
          );
      // Sectioned reports store their cleaned sections' Markdown, so the
      // stored text and the card's sections say the same thing.
      final reportContent = reportSections.isEmpty
          ? TaskAgentReportPolicy.withoutPublicationNoise(
              effectiveReport?.content ?? strategy.extractReportContent(),
            )
          : renderAgentReportSectionsMarkdown(reportSections);
      final draftTldr = effectiveReport?.tldr ?? strategy.extractReportTldr();
      final reportTldr = draftTldr == null
          ? null
          : TaskAgentReportPolicy.withoutPublicationNoise(draftTldr);
      final reportOneLiner =
          effectiveReport?.oneLiner ?? strategy.extractReportOneLiner();
      if (reportContent.isEmpty && reportWasRequired) {
        // Initial wakes and material mutations require a current report.
        // An empty report is valid only when an existing projection remains
        // authoritative because the wake applied no material change.
        logInfo(
          'no required report published despite forced retry',
          subDomain: 'execute',
        );
      }

      final observations = strategy.extractObservations();

      final reportToEmbed =
          await WakeOutputWriter(
            syncService: syncService,
            agentRepository: agentRepository,
          ).persist(
            strategy: strategy,
            reportContent: reportContent,
            reportSections: reportSections,
            reportTldr: reportTldr,
            reportOneLiner: reportOneLiner,
            observations: observations,
            retractionService: retractionService,
            changeSetBuilder: changeSetBuilder,
            ledger: ledger,
            pendingSets: pendingSets,
            state: state,
            taskId: taskId,
            agentId: agentId,
            threadId: threadId,
            runKey: runKey,
            now: now,
            reportProvenance: _reportProvenance(
              runSnapshot,
              reportFinalizerOutcome,
            ),
            reportTaskFacts: taskAttentionContext.task == null
                ? null
                : TaskAgentReportPolicy.taskFactsSnapshot(
                    taskAttentionContext.task!.data,
                  ),
            // Nothing else wakes the agent when only the date moves, so the
            // report's "due today" is re-checked when it stops being true.
            // From the wake's `now`, like the report: a wake that crossed
            // midnight arms a boundary already past, which fires next pass.
            nextScheduledWakeAt:
                agentIdentity.config.automaticUpdatesEnabledEffective
                ? TaskAgentReportPolicy.nextDueBoundary(
                    taskAttentionContext.task?.data,
                    now,
                  )
                : null,
          );

      // 9b. Embed the report for vector search (fire-and-forget).
      // Runs after the transaction commits so we never embed rolled-back data.
      final embed = reportToEmbed;
      if (embed != null) {
        unawaited(
          _embedAgentReport(
            reportId: embed.reportId,
            reportContent: embed.reportContent,
            reportTldr: embed.reportTldr,
            reportOneLiner: embed.reportOneLiner,
            taskId: embed.taskId,
          ),
        );
      }

      domainLogger.log(
        LogDomain.agentWorkflow,
        'Wake completed for agent ${DomainLogger.sanitizeId(agentId)}: '
        'turns ${wakeConversationTrace(manager?.messages ?? const [])}, '
        'report ${reportContent.isNotEmpty
            ? 'published'
            : reportWasRequired
            ? 'missing'
            : 'not needed'}, '
        '${observations.length} observations, '
        '${executor.mutatedEntries.length} mutations, '
        '${changeSetBuilder.items.length} deferred changes',
        subDomain: 'TaskAgentWorkflow',
      );

      return WakeResult(
        success: true,
        mutatedEntries: executor.mutatedEntries,
      );
    } catch (e, s) {
      logError('wake failed', error: e, stackTrace: s);

      // Suggestions flushed mid-wake are already committed and stay visible;
      // `WakeOutputWriter` never ran, so nothing else will raise their inbox
      // alert. Consolidation is deliberately NOT attempted here: it retires
      // the pre-wake sets, and the staged retractions that would have to land
      // first die with this wake. The surplus card is folded by the next
      // wake's end-of-wake build instead.
      // `raiseInboxAlert` swallows its own failures — it must never mask the
      // error that actually killed the wake.
      await flushedChangeSets?.raiseInboxAlert(
        syncService,
        unconsolidatedSets: pendingSets,
      );

      // Update failure count in state, over the row as it is now rather than
      // the wake-start snapshot (ADR 0068).
      try {
        await syncService.updateAgentState(
          agentId,
          (current) => current.copyWith(
            updatedAt: now,
            consecutiveFailureCount: current.consecutiveFailureCount + 1,
          ),
        );
      } catch (stateError, s) {
        logError(
          'failed to update failure count',
          error: stateError,
          stackTrace: s,
        );
      }

      return WakeResult.failed(kind: 'Task agent', error: e);
    } finally {
      preparationTimer.stop();
      conversationTimer.stop();
      persistenceTimer.stop();
      logInfo(
        'wake stages: agent=${DomainLogger.sanitizeId(agentId)} '
        'run=${DomainLogger.sanitizeId(runKey)} '
        'preparationMs=${preparationTimer.elapsedMilliseconds} '
        'modelToolsMs=${conversationTimer.elapsedMilliseconds} '
        'persistenceMs=${persistenceTimer.elapsedMilliseconds}',
        subDomain: 'timings',
      );
      // 12. Clean up in-memory conversation to prevent resource leaks.
      conversationRepository.deleteConversation(conversationId);
    }
  }

  /// The facts that decide which tools this wake advertises.
  ///
  /// Each is a question the app can answer itself. `hasNewerContentThanReport`
  /// is deliberately left permissive: a note that arrived saying nothing new is
  /// still newer than the report, and materiality is not something timestamps
  /// can judge, so gating `update_report` on it would withhold the tool from
  /// wakes that genuinely need it. [hasCategoryProjects] is resolved by the
  /// caller, once per wake, because the user message needs it too; so is
  /// [pullRequests], which every wake needs (see
  /// [_pullRequestToolAvailability]).
  Future<TaskAgentWakeFacts> _resolveWakeFacts({
    required String taskId,
    required List<JournalEntity>? linkedEntries,
    required ProposalLedger ledger,
    required List<AttentionRequestEntity> attentionClaims,
    required bool hasCategoryProjects,
    required ({bool repository, bool linked}) pullRequests,
    required bool hasRelatedTaskSearch,
    required bool hasLinkedTasks,
    required bool hasDocuments,
    required bool hasFoldedHistory,
  }) async {
    final entity = await journalDb.journalEntityById(taskId);
    final task = entity is Task ? entity : null;

    // A timer running for this task is linked from it like any other entry,
    // so its text is editable too; one belonging to another task is not.
    final linked = linkedEntries ?? await journalDb.getLinkedEntities(taskId);
    final hasTimeRecords = linked.whereType<JournalEntry>().isNotEmpty;

    final labelDefinitions = await journalDb.getAllLabelDefinitions();

    return TaskAgentWakeFacts(
      // A null `checklistIds` and an empty one both mean "no checklists"
      // everywhere else in the app, and a task that never had one carries null
      // — so only an unresolvable task stays permissive here. Coalescing the
      // null to `true` would leave the gate dead for the common case.
      hasChecklistItems:
          task == null || (task.data.checklistIds?.isNotEmpty ?? false),
      hasTimeRecords: hasTimeRecords,
      hasLabelDefinitions: labelDefinitions.isNotEmpty,
      hasOpenProposals: ledger.open.isNotEmpty,
      hasActiveAttentionClaims: attentionClaims.isNotEmpty,
      hasCategoryProjects: hasCategoryProjects,
      hasPullRequestRepository: pullRequests.repository,
      hasLinkedPullRequests: pullRequests.linked,
      hasRelatedTaskSearch: hasRelatedTaskSearch,
      hasLinkedTasks: hasLinkedTasks,
      hasDocumentSource: taskDocuments != null,
      hasDocuments: hasDocuments,
      hasFoldedHistory: hasFoldedHistory,
    );
  }

  /// The related-task tools' lookup for this wake: it reads the
  /// [linkedIds] the wake's Linked Tasks section lists, and searches the
  /// agent's [allowedCategoryIds] where search by meaning can run here
  /// ([RelatedTaskLookup.canSearch]).
  Future<RelatedTaskLookup> _relatedTaskLookup(
    Set<String> allowedCategoryIds, {
    required Set<String> linkedIds,
  }) async {
    final finder = RelatedTaskFinder(
      db: journalDb,
      search: vectorSearch,
      domainLogger: domainLogger,
    );
    return RelatedTaskLookup(
      finder: finder.isAvailable ? finder : null,
      journalDb: journalDb,
      agentRepository: agentRepository,
      allowedCategoryIds: allowedCategoryIds,
      linkedIds: linkedIds,
    );
  }

  /// Whether the pull request tools can do anything for task [taskId]: its
  /// category names a repository and this device holds a token (`repository`,
  /// for listing and linking), and it links a pull request (`linked`, for
  /// re-reading). Merged ones count: what is stored now may be newer than
  /// what the wake's context showed (`TaskAgentWakeFacts.hasLinkedPullRequests`).
  ///
  /// Read on every wake, not only under `narrowToolSurface`: unlike the
  /// payload gates, this is whether the tools exist for the task at all, and
  /// offering them to a task in a category without a repository would only
  /// invite a call that can answer "no repository". Local reads only — GitHub
  /// is asked when a tool is called. Unwired, both are false.
  Future<({bool repository, bool linked})> _pullRequestToolAvailability(
    String taskId,
    List<JournalEntity>? linkedEntries,
  ) async {
    final links = pullRequestLinks;
    var repository = false;
    if (links != null) {
      try {
        repository = await links.canListFor(taskId);
      } catch (error, stackTrace) {
        logError(
          'pull request listing check failed',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
    var linked = false;
    if (pullRequestContextService != null) {
      try {
        linked =
            (linkedEntries ??
                    await journalDb.getLinkedEntities(
                      taskId,
                    ))
                .whereType<PullRequestEntry>()
                .isNotEmpty;
      } catch (error, stackTrace) {
        // The wake goes on without the refresh tool, as it goes on without
        // the sections that read the same links.
        logError(
          'linked pull request check failed',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
    return (repository: repository, linked: linked);
  }

  /// Whether [categoryId] holds a project a task could be filed under. False
  /// without a project repository — the project tools are then not wired —
  /// and for a task without a category, which has no projects to choose from.
  Future<bool> _categoryHasProjects(String? categoryId) async {
    final projects = this.projectRepository;
    return projects != null &&
        categoryId != null &&
        categoryId.isNotEmpty &&
        (await projects.getProjectsForCategory(categoryId)).isNotEmpty;
  }

  /// The projects [task] could be filed under, for the wake's `## Project`
  /// section — empty unless the task is in no project.
  ///
  /// Whether it is in one is read from its live project link rather than
  /// `getProjectForTask`: that read hides a project the private gate hides,
  /// and a task filed under one is not unassigned. The candidates are the
  /// `get_category_projects` list (same category and privacy, with each
  /// project report's one-liner and TLDR). Never fails the wake: a read that
  /// throws leaves the section out.
  Future<List<TaskProjectOption>> _projectCandidates(Task? task) async {
    final projects = this.projectRepository;
    if (task == null || projects == null) return const [];
    try {
      if (await projects.getLinkedProjectForTask(task.meta.id) != null) {
        return const [];
      }
      return await loadTaskProjectOptions(
        taskId: task.meta.id,
        journalDb: journalDb,
        projectRepository: projects,
        agentRepository: agentRepository,
      );
    } catch (error, stackTrace) {
      logError(
        'failed to read the project candidates',
        error: error,
        stackTrace: stackTrace,
      );
      return const [];
    }
  }

  /// Fingerprints this wake's inputs (see [taskWakeInputFingerprint]) and
  /// records the fingerprint on the run, returning whether the wake should
  /// be skipped as unchanged and the prepared state for the prompt.
  /// [linkedEntityIds] are the task's outgoing
  /// links; the incoming ones are looked up here.
  ///
  /// Only automatic subscription wakes are skipped. Manual, creation,
  /// scheduled and transcript wakes always run — someone or something asked
  /// for them — but still record their fingerprint, so a no-op edit right
  /// after an "Update now" is recognised. Any failure means "changed": the
  /// gate never costs a wake that should have run.
  Future<({bool skip, String Function()? renderState, String? knowledge})>
  _recordInputFingerprint({
    required String agentId,
    required String taskId,
    required String runKey,
    required List<RenderedSource> sources,
    required Set<String> linkedEntityIds,
    required AgentTemplateContext templateCtx,
    required String modelId,
  }) async {
    String Function()? renderState;
    String? knowledge;
    try {
      final taskState = await this.aiInputRepository.buildTaskStateMarkdown(
        taskId,
      );
      if (taskState == null) {
        return (skip: false, renderState: null, knowledge: null);
      }
      knowledge = await this.aiInputRepository.buildCategoryKnowledge(
        taskId,
      );
      renderState = taskState.prompt;
      final fingerprint = taskWakeInputFingerprint(
        taskState: taskState.fingerprint,
        sources: sources,
        linkedEntityIds: {
          ...linkedEntityIds,
          for (final entity in await journalDb.getLinkedToEntities(taskId))
            entity.id,
        },
        categoryKnowledge: knowledge,
        templateVersionId: templateCtx.version.id,
        soulVersionId: templateCtx.soulVersion?.id,
        modelId: modelId,
      );
      final run = await agentRepository.getWakeRunByRunKey(runKey);
      final previous = await agentRepository
          .getLatestCompletedWakeInputFingerprint(agentId);
      await agentRepository.updateWakeRunInputFingerprint(runKey, fingerprint);
      final skip =
          run?.reason == WakeReason.subscription.name &&
          previous == fingerprint;
      if (skip) {
        logInfo(
          'inputs unchanged since the last completed wake — skipping',
          subDomain: 'execute',
        );
      }
      return (skip: skip, renderState: taskState.prompt, knowledge: knowledge);
    } catch (e) {
      logError('failed to fingerprint wake inputs', error: e);
      return (skip: false, renderState: renderState, knowledge: knowledge);
    }
  }
}
