part of 'goal_agent_workflow.dart';

/// The turn helpers of [GoalAgentWorkflow]: forcing the ad, report and reply turns, reconciling check-ins, and the user-voice and compaction inputs they read. A private extension because they use the workflow's private deps and are driven by execute.
extension _GoalAgentWorkflowTurns on GoalAgentWorkflow {
  Future<String?> _previousVisibleAssistantText(
    String agentId, {
    required DateTime before,
  }) async {
    final actions =
        (await _repository.getMessagesByKindAndToolName(
              agentId,
              AgentMessageKind.action,
              AgentConversationToolNames.replyToUser,
              limit: 12,
            ))
            .where(
              (message) =>
                  message.deletedAt == null &&
                  !message.createdAt.isAfter(before) &&
                  message.metadata.toolName ==
                      AgentConversationToolNames.replyToUser &&
                  message.contentEntryId != null,
            )
            .toList()
          ..sort((a, b) {
            final byTime = b.createdAt.compareTo(a.createdAt);
            return byTime != 0 ? byTime : b.id.compareTo(a.id);
          });
    for (final action in actions) {
      final payload = await _repository.getEntity(action.contentEntryId!);
      final text =
          payload is AgentMessagePayloadEntity && payload.agentId == agentId
          ? payload.content['text']
          : null;
      if (text is String && text.trim().isNotEmpty) return text.trim();
    }
    return null;
  }

  Future<InferenceUsage?> _forceAd({
    required GoalWakeFacts facts,
    required String conversationId,
    required ResolvedProfile resolved,
    required CloudInferenceWrapper inferenceRepo,
    required List<Tool> tools,
    required GoalAgentStrategy strategy,
    required String? agentId,
    required String? runKey,
    required String? threadId,
    required bool userRequestedAd,
  }) async {
    try {
      return await _conversationRepository.sendMessage(
        conversationId: conversationId,
        message: userRequestedAd
            ? 'The user explicitly requested a NEW banner ad. Dismissal '
                  'cooldown does not block this user-initiated replacement. '
                  'Call create_goal_ad now; do not refuse or merely promise '
                  'that a banner will appear.'
            : 'The goal is ${facts.trackStatus.name} with no active banner '
                  'and no cooldown — an ad is REQUIRED (policy). Call '
                  'create_goal_ad now (or rerun_goal_ad if the FACTS offered '
                  'a reusable one).',
        model: resolved.thinkingModelId,
        provider: resolved.thinkingProvider,
        inferenceRepo: inferenceRepo,
        tools: [
          for (final tool in tools)
            if (tool.function.name == GoalAgentToolNames.createGoalAd ||
                (!userRequestedAd &&
                    tool.function.name == GoalAgentToolNames.rerunGoalAd))
              tool,
        ],
        toolChoice: userRequestedAd
            ? forcedToolChoiceFor(
                modelId: resolved.thinkingModelId,
                toolName: GoalAgentToolNames.createGoalAd,
              )
            : null,
        temperature: 0,
        strategy: strategy,
        consumptionAgentId: agentId,
        consumptionWakeRunKey: runKey,
        consumptionThreadId: threadId,
        rethrowInferenceErrors: true,
      );
    } catch (error) {
      _domainLogger.error(
        LogDomain.agentWorkflow,
        error,
        subDomain: 'goalPhaseB',
        message: 'forced goal ad retry failed',
      );
      return null;
    }
  }

  /// Compacts every check-in whose transcript has arrived but which has no
  /// summary yet.
  ///
  /// Idempotent by construction: the summary id is derived from
  /// `(agentId, entryId)`, so an entry already summarised is skipped and a
  /// retried compaction overwrites rather than appends. Individually
  /// contained — one unreadable recording must not cost the wake the rest of
  /// what the user said.
  ///
  /// Newest first, and a summary that exists but is stale — its words
  /// changed, or the goal's [weight] did — is redone at most
  /// [goalCheckInRecompactionsPerWake] times per wake. A check-in with no
  /// summary at all is always compacted. A journal goal re-reading a year of
  /// entries for substance therefore pays for its recent ones first and the
  /// rest over the following wakes, reading the old summaries meanwhile.
  ///
  /// The user's substantive chat turns are sources too (ADR 0146), returned
  /// as `chatEntryIds` so the wake can tell them apart. A failed chat read
  /// costs the wake only those.
  Future<_GoalReconciledCheckIns> _reconcileCheckIns({
    required String agentId,
    required String goalStatement,
    required String model,
    required AiConfigInferenceProvider provider,
    required bool compactMissing,
    required GoalCheckInWeight weight,
  }) async {
    final compactor = _checkInCompactor;
    final reader = _checkInSourceReader;
    if (compactor == null || reader == null) return _noCheckIns;

    final List<GoalCheckInSource> checkIns;
    final List<GoalCheckInSource> sources;
    final List<DateTime> withoutTranscript;
    final Set<String> chatEntryIds;
    _GoalCheckInCompactionState state;
    try {
      // ONE read of each side per wake. Reading the summaries again to render
      // user voice doubled an already-unbounded scan, which is exactly what
      // ADR 0057's bounded-read invariant forbids.
      state = await _checkInCompactionState(agentId);
      final chat = await _chatCheckInSources(agentId);
      chatEntryIds = {for (final source in chat) source.entryId};
      final linked = await reader(agentId);
      checkIns = [
        for (final source in linked)
          if (source.hasWords) source,
      ];
      withoutTranscript = [
        for (final source in linked)
          if (!source.hasWords) source.recordedAt,
      ];
      sources = [...checkIns, ...chat];
    } on Object {
      return _noCheckIns;
    }

    var stored = state.summaries;
    final byEntryId = {
      for (final summary in stored) summary.sourceEntryId: summary,
    };
    final live = {for (final source in sources) source.entryId: source};
    // A summary is current while the words it was made from stand and the
    // recording is still on the day its `aboutDays` were resolved from: an
    // edited recording time moves what "yesterday" means. The local day
    // and not the instant, because a stored time carries no zone.
    bool current(GoalCheckInSummary? existing, GoalCheckInSource source) =>
        existing != null &&
        existing.sourceDigest ==
            goalCheckInSourceDigest(source.text, weight: weight) &&
        goalCheckInSameDay(existing.recordedAt, source.recordedAt);

    // A filing that failed after its summary was stored is tried again by
    // every wake, a reply to the user included: the summary is reused, so
    // it asks no model. Costs nothing once it is filed. Chat turns are
    // never filed.
    for (final source in checkIns) {
      final existing = byEntryId[source.entryId];
      if (current(existing, source)) await _fileCheckIn(source, existing!);
    }

    if (compactMissing) {
      var compacted = false;
      var recompactions = 0;
      final newestFirst = [...sources]
        ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
      for (final source in newestFirst) {
        final existing = byEntryId[source.entryId];
        // Recompact when the words changed. A transcript is not final when it
        // first lands — it can be re-transcribed with a better model or edited —
        // and without this the first summary stood forever while the agent
        // coached from words that no longer existed. A summary predating the
        // digest has none, so it is refreshed once and then carries one.
        final digest = goalCheckInSourceDigest(source.text, weight: weight);
        if (current(existing, source)) continue;
        if (state.failuresByEntryId[source.entryId]?.blocks(
              digest,
              clock.now(),
            ) ??
            false) {
          continue;
        }
        // Only a check-in that can actually be compacted spends the budget:
        // one held back by its failure backoff would otherwise take a slot
        // on every wake and strand the older history behind it.
        if (existing != null &&
            recompactions++ >= goalCheckInRecompactionsPerWake) {
          continue;
        }
        final summary = await compactor.compact(
          agentId: agentId,
          entryId: source.entryId,
          recordedAt: source.recordedAt,
          transcript: source.text,
          goalStatement: goalStatement,
          model: model,
          provider: provider,
          weight: weight,
        );
        compacted = true;
        if (summary != null && !chatEntryIds.contains(source.entryId)) {
          await _fileCheckIn(source, summary);
        }
      }
      if (compacted) {
        try {
          state = await _checkInCompactionState(agentId);
          stored = state.summaries;
        } on Object {
          return _noCheckIns;
        }
      }
    }

    if (live.isEmpty && withoutTranscript.isEmpty) return _noCheckIns;
    // Only summaries whose source is still linked and live. A deleted or
    // unlinked check-in leaves its summary behind, and without this the agent
    // kept quoting words the user had removed — the timeline already hides
    // them, and the agent's view must not disagree with what the user sees.
    final summaries = [
      for (final summary in stored)
        if (live[summary.sourceEntryId] case final source?)
          // The day the user filed it under is a day it is about, whatever
          // its words say.
          summary.filedUnder(source.filedDay),
    ];
    final summarised = {for (final s in summaries) s.sourceEntryId};
    return (
      summaries: [
        ...summaries,
        // A check-in with words and no summary — its compaction failed, is
        // held back, or does not run on a chat turn — is carried as said.
        // Without this it was a count with nothing behind it, and the report
        // called a check-in the user could read on the timeline empty. Chat
        // turns are left out: the dialogue already carries them.
        for (final source in checkIns)
          if (!summarised.contains(source.entryId))
            goalOwnWordsCheckIn(
              source,
              id: goalCheckInSummaryId(agentId, source.entryId),
              sourceDigest: goalCheckInSourceDigest(
                source.text,
                weight: weight,
              ),
            ),
      ],
      chatEntryIds: chatEntryIds,
      history: goalUserVoiceHistory(
        [for (final source in sources) source.recordedAt],
        withoutTranscript: withoutTranscript,
      ),
      sources: sources,
    );
  }

  /// Files [source] under the one earlier day [summary] says it is about
  /// ([goalCheckInDayToFile]), unless it was filed already: a day the user
  /// chose is never replaced. Words about several days, or about no clear
  /// day, leave the check-in on the day it was made. Contained: a check-in
  /// that could not be filed is still read by this wake.
  Future<void> _fileCheckIn(
    GoalCheckInSource source,
    GoalCheckInSummary summary,
  ) async {
    final filer = _checkInDayFiler;
    final day = goalCheckInDayToFile(
      recordedAt: source.recordedAt,
      aboutDays: summary.aboutDays,
    );
    if (filer == null || day == null || source.filedDay != null) return;
    try {
      await filer(source, day);
    } catch (error, stackTrace) {
      logError(
        'goal check-in not filed under its day',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// The user's substantive goal-chat turns as compaction sources, or none
  /// when the chat cannot be read.
  Future<List<GoalCheckInSource>> _chatCheckInSources(String agentId) async {
    try {
      return goalChatCheckInSources(
        await _chatHistoryService.allDialogue(agentId),
      );
    } on Object {
      return const [];
    }
  }

  Future<List<Map<String, Object?>>> _userVoiceEntries({
    required String agentId,
    required List<GoalCheckInSummary> summaries,
    required String goalStatement,
    required String model,
    required AiConfigInferenceProvider provider,
    required bool allowInference,
    required DateTime reference,
    required GoalCheckInWeight weight,
  }) async {
    final digestService = _checkInDigestService;
    if (digestService == null || summaries.isEmpty) {
      return goalUserVoiceEntries(summaries);
    }
    try {
      final context = await HierarchicalCheckInCompaction(
        digestWriter: digestService.forWake(
          agentId: agentId,
          goalStatement: goalStatement,
          model: model,
          provider: provider,
          allowInference: allowInference,
          weight: weight,
        ),
      ).build(summaries, reference: reference);
      return context.entries;
    } catch (error, stackTrace) {
      _domainLogger.error(
        LogDomain.agentWorkflow,
        error,
        subDomain: 'goalCheckInDigest',
        message: 'hierarchical user voice failed; falling back to the tail',
        stackTrace: stackTrace,
      );
      return goalUserVoiceEntries(summaries);
    }
  }

  /// What this wake remembers of the agent's own notes: the newest and the
  /// critical ones verbatim and, with the digest service wired, the older
  /// ones as month digests (ADR 0156) — written only on wakes that may infer,
  /// as the check-in digests are, with the wake's own model.
  Future<GoalObservationMemory> _observationMemory({
    required String agentId,
    required String goalStatement,
    required ResolvedProfile resolved,
    required bool allowInference,
    required GoalCheckInWeight weight,
    required List<GoalCheckInSource> checkIns,
  }) {
    final digests = _checkInDigestService?.observationDigests;
    return goalObservationMemory(
      _repository,
      agentId,
      digester: digests == null
          ? null
          : (recalled, shownVerbatim) => digests.digests(
              agentId: agentId,
              recalled: recalled,
              shownVerbatim: shownVerbatim,
              subject: goalObservationDigestSubject(goalStatement),
              systemMessage: goalObservationDigestSystemMessage(weight),
              model: resolved.thinkingModelId,
              provider: resolved.thinkingProvider,
              allowInference: allowInference,
              checkIns: checkIns.map(goalObservationEvidence).toList(),
            ),
    );
  }

  /// The compacted check-ins and retry failures stored for this goal.
  ///
  /// Summaries are read whole and then token-bounded by
  /// `goalUserVoiceEntries`; failure markers stay keyed by source entry so
  /// reconciliation can apply their durable retry backoff.
  Future<_GoalCheckInCompactionState> _checkInCompactionState(
    String agentId,
  ) async {
    final messages = await _repository.getEntitiesByAgentIdAndSubtype(
      agentId,
      type: AgentEntityTypes.agentMessage,
      subtype: AgentMessageKind.action.name,
    );
    final summaries = <GoalCheckInSummary>[];
    final failuresByEntryId = <String, GoalCheckInCompactionFailure>{};
    for (final message in messages.whereType<AgentMessageEntity>()) {
      final payloadId = message.contentEntryId;
      if (payloadId == null) continue;
      final payload = await _repository.getEntity(payloadId);
      if (payload is! AgentMessagePayloadEntity) continue;
      if (message.metadata.toolName == goalCheckInSummaryToolName) {
        final summary = GoalCheckInSummary.fromContent(
          message.id,
          payload.content,
        );
        if (summary != null) summaries.add(summary);
      } else if (message.metadata.toolName ==
          goalCheckInCompactionFailureToolName) {
        final failure = GoalCheckInCompactionFailure.fromContent(
          payload.content,
        );
        if (failure != null) {
          failuresByEntryId[failure.sourceEntryId] = failure;
        }
      }
    }
    return (
      summaries: summaries,
      failuresByEntryId: failuresByEntryId,
    );
  }

  /// Store the automatic wake's FACTS and message together. If the goal
  /// changed while composing them, stop before starting the conversation.
  Future<bool> _persistFacts({
    required GoalSpecVersionEntity version,
    required String agentId,
    required String threadId,
    required String runKey,
    required String text,
    required DateTime now,
  }) => _syncService.runInTransaction(() async {
    if (!await _canWriteForSpec(agentId, version)) return false;
    // Full-blob persistence (the event-agent argument): a FACTS block is
    // entirely non-derivable context, so a v2 prompt record would point
    // at an empty derivation.
    final payloadId = GoalAgentWorkflow._uuid.v4();
    await _syncService.upsertEntity(
      AgentDomainEntity.agentMessagePayload(
        id: payloadId,
        agentId: agentId,
        createdAt: now,
        vectorClock: null,
        content: <String, Object?>{'text': text},
      ),
    );
    await _syncService.upsertEntity(
      AgentDomainEntity.agentMessage(
        id: GoalAgentWorkflow._uuid.v4(),
        agentId: agentId,
        threadId: threadId,
        kind: AgentMessageKind.system,
        createdAt: now,
        vectorClock: null,
        contentEntryId: payloadId,
        metadata: AgentMessageMetadata(runKey: runKey),
      ),
    );
    return true;
  });

  Future<InferenceUsage?> _forceReport({
    required String conversationId,
    required ResolvedProfile resolved,
    required CloudInferenceWrapper inferenceRepo,
    required List<Tool> tools,
    required GoalAgentStrategy strategy,
    required String? agentId,
    required String? runKey,
    required String? threadId,
    required String instruction,
  }) async {
    try {
      return await _conversationRepository.sendMessage(
        conversationId: conversationId,
        message: instruction,
        model: resolved.thinkingModelId,
        provider: resolved.thinkingProvider,
        inferenceRepo: inferenceRepo,
        tools: [
          for (final tool in tools)
            if (tool.function.name == GoalAgentToolNames.updateGoalReport) tool,
        ],
        toolChoice: forcedToolChoiceFor(
          modelId: resolved.thinkingModelId,
          toolName: GoalAgentToolNames.updateGoalReport,
        ),
        temperature: 0,
        strategy: strategy,
        consumptionAgentId: agentId,
        consumptionWakeRunKey: runKey,
        consumptionThreadId: threadId,
        rethrowInferenceErrors: true,
      );
    } catch (error) {
      _domainLogger.error(
        LogDomain.agentWorkflow,
        error,
        subDomain: 'goalPhaseB',
        message: 'forced goal report retry failed',
      );
      return null;
    }
  }

  Future<InferenceUsage?> _forceReply({
    required String conversationId,
    required ResolvedProfile resolved,
    required CloudInferenceWrapper inferenceRepo,
    required List<Tool> tools,
    required GoalAgentStrategy strategy,
    required String? agentId,
    required String? runKey,
    required String? threadId,
    required bool bannerCreated,
  }) async {
    try {
      return await _conversationRepository.sendMessage(
        conversationId: conversationId,
        message: bannerCreated
            ? 'A banner was created earlier in this wake, so its call is '
                  'made and you may confirm it. Call reply_to_user now with '
                  'a brief goal-focused confirmation. Do not mention cooldown.'
            : 'The user is waiting for an answer. Call reply_to_user now with '
                  'a brief response focused only on this goal and its FACTS.',
        model: resolved.thinkingModelId,
        provider: resolved.thinkingProvider,
        inferenceRepo: inferenceRepo,
        tools: [
          for (final tool in tools)
            if (tool.function.name == GoalAgentToolNames.replyToUser) tool,
        ],
        toolChoice: const ToolChoiceFunction(
          name: GoalAgentToolNames.replyToUser,
        ),
        temperature: 0,
        strategy: strategy,
        consumptionAgentId: agentId,
        consumptionWakeRunKey: runKey,
        consumptionThreadId: threadId,
        rethrowInferenceErrors: true,
      );
    } catch (error, stackTrace) {
      logError(
        'forced interactive reply failed',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }
}

/// What `_reconcileCheckIns` hands the wake: the live summaries — a check-in
/// with words and none stored stands in its own words — which of them were
/// distilled from chat turns rather than check-ins, the `userVoice` history
/// line over every live check-in, summarised or not, and the check-ins with
/// words themselves — what the agent's month digests are checked against.
typedef _GoalReconciledCheckIns = ({
  List<GoalCheckInSummary> summaries,
  Set<String> chatEntryIds,
  Map<String, Object?>? history,
  List<GoalCheckInSource> sources,
});

const _GoalReconciledCheckIns _noCheckIns = (
  summaries: [],
  chatEntryIds: {},
  history: null,
  sources: [],
);
