part of 'project_agent_workflow.dart';

/// The full wake-cycle execution of [ProjectAgentWorkflow]. Extracted into a
/// part-file extension to keep the workflow under the size limit; the class
/// keeps a thin public [ProjectAgentWorkflow.execute] delegator so mocks keep
/// intercepting it.
extension ProjectAgentExecute on ProjectAgentWorkflow {
  /// Implementation of [ProjectAgentWorkflow.execute].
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

    // 1. Load current state, reconciled against the log (PR 4 B6).
    final loadedState = await syncService.reconciledAgentState(agentId);
    if (loadedState == null) {
      logInfo('no agent state found — aborting wake', subDomain: 'execute');
      return const WakeResult(success: false, error: 'No agent state found');
    }
    var state = loadedState;

    final projectId = state.slots.activeProjectId;
    if (projectId == null) {
      logInfo('no active project ID — aborting wake', subDomain: 'execute');
      throw StateError('No active project ID');
    }

    final now = clock.now();
    // 2. An automatic update slot over a report that is already fresh — an
    // "Update now", or a peer's run, got there first — costs no inference:
    // the run that freshened it read everything this slot was armed for
    // (`specs/tla/ProjectWakeGovernor.tla`, `NoWorkWhenFresh`). A report that
    // does not exist yet is never fresh.
    final lastReport = await agentRepository.getLatestReport(
      agentId,
      AgentReportScopes.current,
    );
    final slotUpdate = triggerTokens.contains(ProjectUpdateSlots.triggerToken);
    if (slotUpdate && lastReport != null) {
      final latestState = await agentRepository.getAgentState(agentId) ?? state;
      if (!latestState.isReportStale) {
        logInfo(
          'update slot fired over a fresh report — no inference',
          subDomain: 'execute',
        );
        return const WakeResult(success: true);
      }
      state = latestState;
    }

    // 3. Load the project: whether it is private decides what may be read.
    final projectEntity = await this.journalRepository.getJournalEntityById(
      projectId,
    );
    if (projectEntity == null) {
      logInfo(
        'project not found in journal — aborting wake',
        subDomain: 'execute',
      );
      throw StateError('Project not found');
    }

    // 3a. Render this wake's project-linked journal entries — same renderer
    // as the task agent (only text/audio/image log entries are kept, an
    // image with its AI analyses; member TASKS are state, not log, and stay
    // in the linked-tasks context) — and capture them into the log
    // (ADR 0020). Runs AFTER the fresh-report skip so a slot with nothing to
    // do stays cheap. Non-fatal: without them the wake still runs.
    final memory = AgentWakeMemory(
      syncService: syncService,
      inputCaptureService: inputCaptureService,
      logSummarizer: logSummarizer,
      domainLogger: domainLogger,
    );
    final rendered = await _renderProjectEntries(projectEntity);
    var captureSucceeded = false;
    // Only a complete snapshot is captured: one missing its image analyses
    // would retract them from the log. This wake then reads the inline list.
    if (inputCaptureService != null && rendered != null && rendered.complete) {
      try {
        captureSucceeded = await memory.capture(
          agentId: agentId,
          sources: rendered.sources,
          at: now,
          threadId: threadId,
          runKey: runKey,
        );
      } catch (e) {
        logError('failed to capture wake inputs', error: e);
      }
    }

    // 4. Load observations.
    final journalObservations = await recallAgentObservations(
      agentRepository,
      agentId,
      limit: projectObservationLookback,
    );

    // 5. Resolve template and active version.
    final templateCtx = await resolveAgentTemplateContext(
      templateService: templateService,
      soulDocumentService: soulDocumentService,
      agentId: agentId,
    );

    // 6. Resolve inference profile → provider.
    final profileResolver = ProfileResolver(
      aiConfigRepository: this.aiConfigRepository,
      domainLogger: domainLogger,
      categoryProfileLookup: categoryProfileLookup,
    );
    final resolvedProfile = templateCtx != null
        ? await profileResolver.resolve(
            agentConfig: agentIdentity.config,
            template: templateCtx.template,
            version: templateCtx.version,
          )
        : null;
    if (resolvedProfile == null) {
      logInfo(
        'no provider configured — aborting wake',
        subDomain: 'execute',
      );
      throw StateError('No inference provider configured');
    }
    final modelId = resolvedProfile.thinkingModelId;
    final provider = resolvedProfile.thinkingProvider;

    // The log keeps whatever it once captured, and the agent's own notes, its
    // last report and its proposals were written from it. A story that others
    // may read is told without them, and nothing of the log is summarized.
    final withholdsPast =
        projectEntity is ProjectEntry &&
        isFinishedProject(projectEntity.data.status) &&
        await _mayRememberPrivate(agentId, projectEntity);

    // 6a2. Compaction (ADR 0017) — the shared per-wake memory pipeline: flag
    // read, fold past the trigger watermark with the wake's resolved model,
    // assemble the compacted log, evaluate the read-flip gates.
    final memoryView = await memory.compactAndAssemble(
      agentId: agentId,
      captureSucceeded: captureSucceeded && !withholdsPast,
      completionLimit: resolvedProfile.thinkingModel?.maxCompletionTokens,
      model: modelId,
      provider: provider,
      at: now,
      threadId: threadId,
      runKey: runKey,
      budget: compactionTailBudgetTokens,
      retainTokens: compactionTailRetainTokens,
    );

    // 6c. Load linked tasks and their task-agent reports.
    final directory = await _contextBuilder.buildLinkedTasksContext(
      projectEntity,
    );

    // 6c2. What a finished project is remembered by.
    final howItWent = await _contextBuilder.buildFinishedContext(projectEntity);

    // 6d. Load the proposals the user has not decided yet. Wakes used to be
    // blind to them and re-proposed the same change every time, so the
    // "Proposed changes" band grew a fresh identical row per wake. The ledger
    // feeds three things: the guard in the prompt, the tool surface (retract
    // is only offered when there is something to retract), and the dedup that
    // refuses to write a duplicate whatever the model does.
    final ledger = await _loadProposalLedger(
      agentId: agentId,
      projectId: projectId,
    );

    // 7. Assemble system prompt and user message.
    final systemPrompt = _buildSystemPrompt(templateCtx);
    final builtMessage = _buildUserMessage(
      projectEntity: projectEntity,
      lastReport: withholdsPast ? null : lastReport,
      observations: withholdsPast ? const [] : journalObservations,
      linkedTasksContext: directory.json,
      finishedContext: howItWent,
      triggerTokens: triggerTokens,
      ledger: withholdsPast ? const ProposalLedger.empty() : ledger,
      // Only attach the compacted log when the read actually flips; the
      // legacy sections render otherwise — the project's entries among them,
      // as a task agent's legacy context carries its log entries.
      compactedLog: memoryView.useCompactedLog ? memoryView.compactedLog : null,
      projectEntries: memoryView.useCompactedLog
          ? const []
          : rendered?.sources ?? const [],
    );
    final userMessage = builtMessage.text;

    // 8. Create conversation and run with strategy.
    final conversationId = conversationRepository.createConversation(
      systemMessage: systemPrompt,
      maxTurns: agentIdentity.config.maxTurnsPerWake,
    );
    final recordConsumption = canRecordAgentConsumption;

    // 8a. Persist user message for inspectability — as a v2 prompt record
    // when the read flipped (the log block is derivable from the synced
    // event log; ADR 0020), or the legacy full blob otherwise.
    try {
      final userPayloadId = ProjectAgentWorkflow._uuid.v4();
      final logStart = builtMessage.logStart;
      final logEnd = builtMessage.logEnd;
      final userPayloadContent = (logStart != null && logEnd != null)
          ? encodePromptRecord(
              head: userMessage.substring(0, logStart),
              tail: userMessage.substring(logEnd),
              summaryId: memoryView.activeSummaryId,
              until: memoryView.lastEventPosition,
            )
          : <String, Object?>{'text': userMessage};
      await syncService.upsertEntity(
        AgentDomainEntity.agentMessagePayload(
          id: userPayloadId,
          agentId: agentId,
          createdAt: now,
          vectorClock: null,
          content: userPayloadContent,
        ),
      );
      await syncService.upsertEntity(
        AgentDomainEntity.agentMessage(
          id: ProjectAgentWorkflow._uuid.v4(),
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
      final retractionService = SuggestionRetractionService(
        syncService: syncService,
        domainLogger: domainLogger,
      );
      final strategy = ProjectAgentStrategy(
        domainLogger: domainLogger,
        syncService: syncService,
        agentId: agentId,
        threadId: threadId,
        runKey: runKey,
        projectId: projectId,
        readProjectTasks: directory.read,
        hadEpisode: lastReport?.episode != null,
        currentProjectStatus: projectEntity.maybeMap(
          project: (project) => project.data.status,
          orElse: () => null,
        ),
        // Its answers quote the proposals.
        retractionService: withholdsPast ? null : retractionService,
        // The project's captured entries and the agent's notes, with
        // everything a fold has taken out of the prompt.
        memoryRecall: withholdsPast
            ? null
            : agentMemoryRecall(
                syncService: syncService,
                agentId: agentId,
                logger: domainLogger,
              ),
      );

      final tools = _buildToolDefinitions(
        hasOpenProposals: ledger.open.isNotEmpty && !withholdsPast,
        hasFoldedHistory: memoryView.activeSummaryId != null,
      );
      final inferenceRepo = CloudInferenceWrapper(
        cloudRepository: this.cloudInferenceRepository,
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

      // 9. Run the conversation.
      preparationTimer.stop();
      conversationTimer.start();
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
        consumptionTaskId: recordConsumption ? projectId : null,
        consumptionCategoryId: recordConsumption
            ? projectEntity.categoryId
            : null,
        consumptionWakeRunKey: recordConsumption ? runKey : null,
        consumptionThreadId: recordConsumption ? threadId : null,
        rethrowInferenceErrors: true,
        turnBudget: turnBudget,
      );

      var usage = await send(userMessage, tools);

      // The report has no episode, which the one before had.
      if (strategy.lostEpisode) {
        try {
          final asked = await send(
            episodeMissingPrompt,
            [
              for (final tool in tools)
                if (tool.function.name ==
                    ProjectAgentToolNames.updateProjectReport)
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

      conversationTimer.stop();
      persistenceTimer.start();

      // Persist token usage.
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

      // Capture final assistant response.
      final manager = conversationRepository.getConversation(conversationId);
      final finalContent = manager?.finalAssistantContent;
      strategy.recordFinalResponse(finalContent);

      // 9. Persist all wake outputs. Strip any internal entity ids the model
      // echoed into the report (the project context hands it real task ids for
      // tool calls; weaker models copy them into the prose).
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
      final reportHealthBand = strategy.extractReportHealthBand();
      final reportHealthRationale = strategy.extractReportHealthRationale();
      final reportHealthConfidence = strategy.extractReportHealthConfidence();
      final observations = strategy.extractObservations();
      final deferredItems = strategy.extractDeferredItems();
      final reportId = reportContent.isEmpty
          ? null
          : ProjectAgentWorkflow._uuid.v4();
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
          final thoughtPayloadId = ProjectAgentWorkflow._uuid.v4();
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
              id: ProjectAgentWorkflow._uuid.v4(),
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

        // Persist report.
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
                ProjectAgentReportProvenanceKeys.healthBand: reportHealthBand,
                ProjectAgentReportProvenanceKeys.healthRationale:
                    reportHealthRationale,
                ...?reportHealthConfidence == null
                    ? null
                    : <String, Object?>{
                        ProjectAgentReportProvenanceKeys.healthConfidence:
                            reportHealthConfidence,
                      },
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
          final headId = existingHead?.id ?? ProjectAgentWorkflow._uuid.v4();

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
          observations: observations,
        );

        // Publish current next steps together with the successful report. A run
        // with no steps retracts the previous list; failed runs never get here.
        await ProjectRecommendationService(
          syncService: syncService,
        ).replaceForRun(
          agentId: agentId,
          projectId: projectId,
          runKey: runKey,
          runStartedAt: now,
          deferredItems: deferredItems,
        );
        final mutations = deferredItems
            .where(
              (item) =>
                  item['toolName'] != ProjectAgentToolNames.recommendNextSteps,
            )
            .toList();
        // Only actual project mutations need deferred tool confirmation.
        final proposedItems = buildDeferredChangeItems(
          mutations,
          ProjectAgentWorkflow._buildHumanSummary,
        );
        final changeItems = reconcileProjectProposals(
          proposed: proposedItems,
          ledger: ledger,
        );

        // Apply the retractions the agent staged, in the same transaction as
        // the proposals that replace them, so the band never reads empty in
        // between. Anything the agent retracted *and* re-proposed this wake
        // is left open instead: the re-proposal has already been dropped as a
        // duplicate above, so applying the retraction would make a stable
        // suggestion disappear for no reason.
        await retractionService.applyStaged(
          // replaceForRun already retires every old recommendation batch.
          // Replaying these would persist duplicate decisions and report our
          // own replacement as a race with the user.
          strategy
              .extractStagedRetractions()
              .where(
                (retraction) =>
                    retraction.item.toolName !=
                    ProjectAgentToolNames.recommendNextSteps,
              )
              .toList(),
          skipFingerprints: proposedItems.map(ChangeItem.fingerprint).toSet(),
        );

        if (changeItems.isNotEmpty) {
          await syncService.upsertEntity(
            AgentDomainEntity.changeSet(
              id: ProjectAgentWorkflow._uuid.v4(),
              agentId: agentId,
              taskId: projectId,
              threadId: threadId,
              runKey: runKey,
              status: ChangeSetStatus.pending,
              items: changeItems,
              createdAt: now,
              vectorClock: null,
            ),
          );
        }
        if (changeItems.length < proposedItems.length) {
          logInfo(
            'dropped ${proposedItems.length - changeItems.length} duplicate '
            'proposal(s) already open or rejected',
            subDomain: 'execute',
          );
        }

        // Update state.
        final latestPendingActivityAt =
            latestState.slots.pendingProjectActivityAt;
        final nextPendingActivityAt =
            latestPendingActivityAt != null &&
                latestPendingActivityAt.isAfter(now)
            ? latestPendingActivityAt
            : null;
        final nextSlots = slotUpdate
            ? latestState.slots.copyWith(lastDailyWakeAt: now)
            : latestState.slots;
        final hostId = await syncService.localHost();
        final freshAt = latestState.reportFreshAt;
        await syncService.upsertEntity(
          latestState.copyWith(
            slots: nextSlots.copyWith(
              pendingProjectActivityAt: nextPendingActivityAt,
            ),
            lastWakeAt: now,
            // The report now reflects everything up to this run's start. A
            // change that landed during the run stays newer, keeps the
            // report stale, and arms the next slot below.
            reportFreshAt:
                reportId != null && (freshAt == null || freshAt.isBefore(now))
                ? now
                : freshAt,
            updatedAt: now,
            consecutiveFailureCount: 0,
            wakeCounter: latestState.wakeCounter.increment(hostId),
          ),
        );

        // Event-source the watermarks updated above (PR 4, B2): the markers'
        // createdAt is what the projection folds. `lastWakeAt` updates on every
        // wake; `lastDailyWakeAt` only for an automatic update slot.
        // The cached row stays the read source until the cutover (B6).
        await syncService.appendMilestone(
          agentId: agentId,
          milestone: AgentMilestone.wakeCompleted,
          createdAt: now,
          threadId: threadId,
          runKey: runKey,
        );
        if (slotUpdate) {
          await syncService.appendMilestone(
            agentId: agentId,
            milestone: AgentMilestone.dailyWakeCompleted,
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
      // Still stale: a change landed while this run was reading. The next
      // slot covers it; nothing re-runs now.
      await _armNextUpdate(agentId);

      logInfo(
        'wake completed: ${observations.length} observations, '
        '${deferredItems.length} deferred items',
        subDomain: 'execute',
      );

      return const WakeResult(success: true);
    } catch (e, s) {
      return _handleWakeFailure(
        agentIdentity: agentIdentity,
        runKey: runKey,
        error: e,
        stackTrace: s,
      );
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
      conversationRepository.deleteConversation(conversationId);
    }
  }
}
