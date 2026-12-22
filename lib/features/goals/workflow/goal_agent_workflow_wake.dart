part of 'goal_agent_workflow.dart';

/// The preparation phases of [GoalAgentWorkflow.execute], in the order a
/// wake runs them: resolve the spec, derive the facts, gather the ads,
/// compose the FACTS block, then choose the strategy and the tools.
extension _GoalWakePhases on GoalAgentWorkflow {
  /// Whether a nudge row belongs in THIS wake's view: rows from another
  /// spec version are invisible (they neither count as fresh actives nor
  /// enter the reuse pool), except dismissals — the user's quiet window
  /// binds the whole goal. Legacy rows without provenance pass.
  bool _specScopedRow(GoalNudgeEntity nudge, String versionId) {
    if (nudge.status == NudgeStatus.dismissed) return true;
    final origin = nudge.provenance['specVersionId'];
    return origin == null || origin == versionId;
  }

  /// Whether the deterministic facts permit ad activity at all: offTrack
  /// always; atRisk on the first evaluation or a worsening trend (policy
  /// rows P4/P5 plus the initial-goal acknowledgement). Every other status
  /// forbids ads — succeeding, recovering or data-gapped users are never
  /// chided.
  bool _adsEligible(GoalWakeFacts facts, List<GoalProgressEntity> priors) =>
      automaticGoalAdEligible(facts, priors);

  bool _isCooldownRefusal(String? message) {
    if (message == null) return false;
    final normalized = message.toLowerCase();
    return normalized.contains('cooldown') &&
        RegExp(
          r"\b(?:can't|cannot|unable|refuse|blocked|no banner)\b",
        ).hasMatch(normalized);
  }

  /// The spec version this wake evaluates — re-pointed at the version that
  /// armed a delayed escalation — or the result that ends the wake before any
  /// message or model spend.
  Future<({GoalSpecVersionEntity? version, WakeResult? exit})>
  _resolveWakeSpec({
    required String agentId,
    required String? escalationPeriod,
    required bool interactive,
  }) async {
    final head = await _repository.getEntity(goalSpecHeadId(agentId));
    if (head is! GoalSpecHeadEntity) {
      return (
        version: null,
        exit: interactive
            ? const WakeResult(
                success: false,
                error: 'goal chat cannot run without a goal spec head',
              )
            : const WakeResult(success: true),
      );
    }
    var version = await _repository.getEntity(head.versionId);
    if (version is! GoalSpecVersionEntity) {
      return (
        version: null,
        exit: WakeResult(
          success: false,
          error:
              'goal spec head ${DomainLogger.sanitizeId(head.versionId)} '
              'points at nothing',
        ),
      );
    }

    // A delayed escalation may outlive a spec revision: the period's
    // register row records the version that actually armed the wake, and
    // judging the old period against new criteria would publish an
    // unrelated status. Fall back to the head when that version is gone.
    if (escalationPeriod != null) {
      final register = await _repository.getEntity(
        goalProgressId(agentId, escalationPeriod),
      );
      if (register is GoalProgressEntity &&
          register.specVersionId != version.id) {
        final armed = await _repository.getEntity(register.specVersionId);
        if (armed is GoalSpecVersionEntity) version = armed;
      }
    }
    // Disconnected same-ordinal approvals can leave TWO active version
    // rows while the head names only one. A wake resolved onto the
    // non-head active version would pay for inference the transactional
    // fence then discards — no-op here, before any message or model
    // spend. (Superseded versions pass: the stale-escalation path is
    // deliberate and report-only.)
    if (version.status == GoalSpecVersionStatus.active &&
        version.id != head.versionId) {
      return (version: null, exit: const WakeResult(success: true));
    }
    // A goal holding a criterion this build cannot read (ADR 0145) is not
    // judged here. A chat turn fails rather than being answered from facts
    // that are missing a dimension, so its recovery record hands the turn to
    // a device that can read the goal.
    if (goalCriterionHasUnsupported(version.criteria)) {
      return (
        version: null,
        exit: interactive
            ? const WakeResult(
                success: false,
                error: 'goal holds a criterion this version cannot read',
              )
            : const WakeResult(success: true),
      );
    }
    return (version: version, exit: null);
  }

  /// Phase A's derivation for this wake and the facts the agent is held to,
  /// or null when the register kept moving and the wake ends fenced.
  Future<({GoalWakeDerivation derivation, GoalWakeFacts facts})?>
  _deriveForWake({
    required AgentIdentityEntity agentIdentity,
    required GoalSpecVersionEntity version,
    required Set<String> triggerTokens,
    required DateTime now,
    required DateTime reference,
    required String? escalationPeriod,
    required bool overdueEscalation,
    required bool reportRefresh,
  }) async {
    final agentId = agentIdentity.agentId;
    // Derive and persist take their turn with every other Phase A run of
    // this goal on this device (GoalAgentPhaseA.runExclusive).
    // A register that moved under the derivation is derived again. One
    // still moving after that ends the wake like a fenced write: a report
    // must describe the snapshot that was committed, and the next Phase A
    // tick re-escalates a report that no longer matches the day.
    var (derivation, persisted) = await GoalAgentPhaseA.runExclusive(
      agentId,
      () async {
        late GoalWakeDerivation derivation;
        var outcome = GoalPersistOutcome.stale;
        for (
          var attempt = 0;
          attempt < goalPersistAttempts && outcome == GoalPersistOutcome.stale;
          attempt++
        ) {
          derivation = await _phaseA.deriveWakeFacts(
            agentId: agentId,
            version: version,
            now: reference,
            timeEntryEvidenceStart: agentIdentity.createdAt,
            timeEntryEndExclusive: overdueEscalation
                ? _periodEndExclusive(escalationPeriod!)
                : null,
          );
          outcome = reportRefresh
              ? await _phaseA.persistDerivation(
                  agentId: agentId,
                  derivation: derivation,
                  now: now,
                )
              : GoalPersistOutcome.persisted;
        }
        return (derivation, outcome == GoalPersistOutcome.persisted);
      },
    );
    if (!persisted) return null;
    // An overdue wake evaluates its own past day, but the banners it retires
    // or raises are today's: whether today's part is done is read for the
    // actual day, or a finished yesterday would take down — and block — the
    // banner of a day still open.
    if (overdueEscalation) {
      derivation = derivation.withFacts(
        derivation.facts.withTodayPortionMet(
          met: await _phaseA.todayPortionMetAt(
            agentId: agentId,
            version: version,
            now: now,
          ),
        ),
      );
    }
    // Phase A persisted the transition's register row BEFORE arming this
    // wake, so re-deriving sees the new status as previousStatus and the
    // transition vanishes. The wake record carries the PRE-transition
    // status as a baseline token (same-day double transitions make the
    // prior-day row an insufficient reconstruction); the prior day is the
    // fallback for wakes armed before the token existed.
    final baselineName = goalEscalationBaselineFromTriggerTokens(
      triggerTokens,
    );
    final baseline = GoalTrackStatus.values
        .where((status) => status.name == baselineName)
        .firstOrNull;
    return (
      derivation: derivation,
      facts: GoalWakeFacts(
        trackStatus: derivation.facts.trackStatus,
        previousStatus:
            baseline ??
            (reportRefresh
                ? derivation.facts.previousStatus
                : derivation.priors.firstOrNull?.trackStatus),
        evaluation: derivation.facts.evaluation,
        shortTermAttainment: derivation.facts.shortTermAttainment,
        quantitativeObservationsByType:
            derivation.facts.quantitativeObservationsByType,
        categoryTimeSessionsByCategory:
            derivation.facts.categoryTimeSessionsByCategory,
        labelTimeEntriesByCriterion:
            derivation.facts.labelTimeEntriesByCriterion,
        categoryTimeEvidenceStart: derivation.facts.categoryTimeEvidenceStart,
        categoryTimeEvidenceEnd: derivation.facts.categoryTimeEvidenceEnd,
        labelTimeEvidenceStart: derivation.facts.labelTimeEvidenceStart,
        labelTimeEvidenceEnd: derivation.facts.labelTimeEvidenceEnd,
        hasActiveCategoryTimer: derivation.facts.hasActiveCategoryTimer,
        hasActiveLabelTimer: derivation.facts.hasActiveLabelTimer,
        // Whether today already has its report decides the daily briefing;
        // dropping it here made every wake look like the morning's first.
        periodReported: derivation.facts.periodReported,
        // Today's part decides whether a banner may speak at all; dropping
        // it would let Phase B re-mint the banner Phase A just retired.
        todayPortionMet: derivation.facts.todayPortionMet,
      ),
    );
  }

  /// The goal's banner ads that belong to [versionId]'s spec.
  Future<List<GoalNudgeEntity>> _specScopedNudges(
    String agentId,
    String versionId,
  ) async {
    // Spec-scoped like the persistence snapshot: an old-spec fresh
    // active must not convince _adRequired that the current goal is
    // covered, and an old-spec retired row must not be offered for
    // rerun. Dismissals pass — the quiet window binds the goal.
    //
    // A question's banner is not an ad (ADR 0146): counted here it would
    // stand in for the status banner policy requires, and be offered for
    // retire or rerun. Only its dismissal still speaks for the goal.
    return (await _repository.getEntitiesByAgentId(
          agentId,
          type: AgentEntityTypes.goalNudge,
        ))
        .whereType<GoalNudgeEntity>()
        .where(
          (n) =>
              n.deletedAt == null &&
              _specScopedRow(n, versionId) &&
              (!isGoalQuestionNudge(n) || n.status == NudgeStatus.dismissed),
        )
        .toList();
  }

  /// The FACTS block this wake sends: the rendered facts, then the pending
  /// message and a note for each explicit request the user made.
  /// The `charter` FACTS section, or null for a goal without one.
  ///
  /// Contained like user voice: the charter shapes coaching, but the wake is
  /// accountable to the measured FACTS, so a charter that cannot be read
  /// costs this wake its charter and is logged — never the wake itself.
  Future<Map<String, Object?>?> _charterFacts(String agentId) async {
    final reader = _charterReader;
    if (reader == null) return null;
    try {
      return goalCharterFacts(await reader(agentId));
    } catch (error, stackTrace) {
      logError(
        'goal charter unavailable for this wake',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// The language this wake writes in (`AgentConfig.languageCode`, else the
  /// goal's journal language). Contained like the charter: a journal that
  /// cannot be read costs this wake only the fallback — it writes in the
  /// language of the user's own words — and is logged, never the wake.
  Future<GoalBriefingLanguage> _briefingLanguage(
    AgentIdentityEntity identity,
  ) async {
    final chosen = identity.config.languageCode;
    final reader = _journalLanguageReader;
    String? journal;
    // A language picked for the goal stands without a read of the journal.
    if (goalSupportedLanguage(chosen) == null && reader != null) {
      try {
        journal = await reader(identity.agentId);
      } catch (error, stackTrace) {
        logError(
          'goal journal language unavailable for this wake',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
    return resolveGoalBriefingLanguage(chosen: chosen, journal: journal);
  }

  /// Display names for the entities [criteria] refer to, for the renderer.
  ///
  /// Contained like the user voice: names are ADDITIVE context, and a read
  /// that fails must leave the wake with untitled criteria unnamed, never
  /// fail the wake itself.
  Future<Map<String, String>> _criterionNames(GoalCriterion criteria) async {
    final reader = _criterionNameReader;
    if (reader == null) return const {};
    final ids = goalCriterionEntityIds(criteria);
    if (ids.habitIds.isEmpty && ids.dataTypeIds.isEmpty) return const {};
    try {
      return await reader(ids);
    } catch (error, stackTrace) {
      _domainLogger.error(
        LogDomain.agentWorkflow,
        error,
        subDomain: 'goalCriterionNames',
        message: 'criterion names unavailable; rendering criteria unnamed',
        stackTrace: stackTrace,
      );
      return const {};
    }
  }

  /// The `knowledge` FACTS section, or null for a goal with no confirmed
  /// facts. Contained like the charter: unreadable knowledge costs this wake
  /// its knowledge and is logged, never the wake.
  Future<Map<String, Object?>?> _knowledgeFacts(String agentId) async {
    try {
      return goalKnowledgeFacts(await _knowledge.activeFor(agentId));
    } catch (error, stackTrace) {
      logError(
        'goal knowledge unavailable for this wake',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// The `work` FACTS section: the tasks serving the goal (ADR 0194), or
  /// null without a reader. Contained like the charter: tasks that cannot
  /// be read cost this wake its `work` section — and with it the offer to
  /// propose a next step — and are logged, never the wake.
  Future<Map<String, Object?>?> _workFacts(String agentId) async {
    final reader = _workReader;
    if (reader == null) return null;
    try {
      return await reader(agentId);
    } catch (error, stackTrace) {
      logError(
        'goal tasks unavailable for this wake',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// The goal's habits over the last days ([goalHabitDays]), or null for a
  /// goal without a habit and without a reader. Contained like `work`:
  /// days that cannot be read cost this wake the offer to propose a
  /// check-off, never the wake.
  Future<GoalHabitDays?> _habitDays(
    String agentId,
    GoalSpecVersionEntity version,
    DateTime now,
  ) async {
    final reader = _habitOutcomeReader;
    final habits = goalHabitCriteria(version.criteria);
    if (reader == null || habits.isEmpty) return null;
    try {
      final ledger = await _habitLedger(agentId);
      return goalHabitDays(
        criteria: version.criteria,
        recorded: await reader(
          {for (final habit in habits.values) habit.habitId},
          from: goalCheckInDayChoices(now).last,
          to: now,
        ),
        names: await _criterionNames(version.criteria),
        proposals: [...ledger.open, ...ledger.resolved],
        now: now,
      );
    } catch (error, stackTrace) {
      logError(
        'goal habit days unavailable for this wake',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// The goal's proposals as the habit days read them. A refusal has to
  /// outlast every decision made since for the four days a day can be
  /// proposed, so this reads further back than the 50 decisions a card
  /// lists: as many as the change sets it fetches.
  Future<ProposalLedger> _habitLedger(String agentId) =>
      _repository.getProposalLedger(
        agentId,
        taskId: agentId,
        resolvedLimit: goalHabitLedgerDecisions,
      );

  /// The habit check-offs of [proposals] still open to be asked. They were
  /// checked against the days the wake was shown as it began; one whose day
  /// got a proposal, or a refusal, while the model ran is dropped, so a
  /// declined day is not offered again. Contained: a proposal is optional,
  /// the wake is not.
  Future<List<GoalHabitDoneProposal>> _habitProposalsStillOpen(
    String agentId,
    List<GoalHabitDoneProposal> proposals,
  ) async {
    if (proposals.isEmpty) return const [];
    try {
      final ledger = await _habitLedger(agentId);
      final asked = goalHabitDaysAsked([...ledger.open, ...ledger.resolved]);
      return [
        for (final proposal in proposals)
          if (!asked.containsKey((
            proposal.habitId,
            goalDayKey(proposal.day),
          )))
            proposal,
      ];
    } on Object catch (error, stackTrace) {
      logError(
        'goal habit proposals not rechecked, none stored',
        error: error,
        stackTrace: stackTrace,
      );
      return const [];
    }
  }

  /// Whether this wake may propose a next step ([goalNextStepAllowed]).
  /// Contained: a proposal is optional, the wake is not.
  Future<bool> _nextStepAllowed(
    String agentId,
    Map<String, Object?>? work, {
    required bool asking,
  }) async {
    if (work == null || (!asking && work['nextStep'] != null)) return false;
    try {
      return goalNextStepAllowed(
        work: work,
        asking: asking,
        pending: await _repository.getPendingChangeSets(
          agentId,
          taskId: agentId,
        ),
      );
    } on Object catch (error, stackTrace) {
      logError(
        'goal next-step allowance unavailable',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  Future<String> _composeFactsBlock({
    required GoalSpecVersionEntity version,
    required GoalWakeFacts facts,
    required GoalWakeDerivation derivation,
    required List<GoalNudgeEntity> nudges,
    required DateTime reference,
    required GoalObservationMemory observations,
    required String? pendingUserMessage,
    required List<GoalChatHistoryEntry> recentDialogue,
    required List<Map<String, Object?>> userVoice,
    required Map<String, Object?>? userVoiceHistory,
    required GoalReportRefreshCause refreshCause,
    required bool userRequestedReport,
    required bool userRequestedAd,
    bool dailyBriefing = false,
    int newCheckInsSinceLastReport = 0,
    Map<String, Object?>? previousBriefing,
    Map<String, Object?>? charter,
    Map<String, Object?>? knowledge,
    Map<String, Object?>? work,
    Map<String, Object?>? habitDays,
    GoalBriefingLanguage? language,
  }) async {
    final renderedFacts = _factsRenderer.render(
      version: version,
      facts: facts,
      priorRegisters: derivation.priors,
      nudges: nudges,
      evaluationReference: reference,
      observations: observations.recent,
      observationDigests: observations.digests,
      observationDigestMonthsNotShown: observations.digestMonthsNotShown,
      unansweredUserMessages: [?pendingUserMessage],
      recentDialogue: [
        for (final entry in recentDialogue)
          GoalChatHistoryService.toJson(entry),
      ],
      userVoice: userVoice,
      userVoiceHistory: userVoiceHistory,
      criterionNames: await _criterionNames(version.criteria),
      dailyBriefing: dailyBriefing,
      newCheckInsSinceLastReport: newCheckInsSinceLastReport,
      previousBriefing: previousBriefing,
      charter: charter,
      knowledge: knowledge,
      work: work,
      habitDays: habitDays,
      language: language,
    );
    var factsBlock = pendingUserMessage == null
        ? renderedFacts
        : '$renderedFacts\n\nPENDING USER MESSAGE:\n$pendingUserMessage';
    if (dailyBriefing) {
      factsBlock = '$factsBlock\n\n$goalDailyBriefingInstruction';
    }
    // Only the cause that applies: a wake Phase A armed is not a request
    // from the user, and the briefing already says why it reports.
    switch (refreshCause) {
      case GoalReportRefreshCause.userRequested:
        factsBlock = '$factsBlock\n\n$goalUserRefreshInstruction';
      case GoalReportRefreshCause.automatic when !dailyBriefing:
        factsBlock = '$factsBlock\n\n$goalAutomaticRefreshInstruction';
      case GoalReportRefreshCause.automatic || GoalReportRefreshCause.none:
        break;
    }
    if (userRequestedReport) {
      factsBlock = '$factsBlock\n\n$goalUserReportRequestInstruction';
    }
    if (userRequestedAd) {
      factsBlock =
          '$factsBlock\n\nUSER EXPLICITLY REQUESTED A NEW BANNER AD. This '
          'request overrides dismissal cooldown. Create the replacement now; '
          'do not claim that cooldown is system-wide or immutable.';
    }
    return factsBlock;
  }

  /// The conversation strategy that validates this wake's tool calls against
  /// the deterministic facts.
  GoalAgentStrategy _goalStrategy({
    required String agentId,
    required String threadId,
    required String runKey,
    required List<GoalNudgeEntity> nudges,
    required GoalSpecVersionEntity version,
    required GoalWakeFacts facts,
    required DateTime reference,
    required bool overdueEscalation,
    required String? userMessage,
    Set<String> unreflectedCheckInIds = const {},
    GoalHabitDays? habitDays,
  }) {
    // The ids retire/rerun may legally reference: exactly what the FACTS
    // block offered (active ads + the reusable library).
    final activeAdIds = {
      for (final n in nudges.where((n) => n.status == NudgeStatus.active)) n.id,
    };
    final knownAdIds = {
      ...activeAdIds,
      for (final n in _factsRenderer.reusableTopRated(nudges)) n.id,
    };
    return GoalAgentStrategy(
      domainLogger: domainLogger,
      syncService: _syncService,
      agentId: agentId,
      threadId: threadId,
      runKey: runKey,
      knownAdIds: knownAdIds,
      activeAdIds: activeAdIds,
      allowedCurrentActionCriterionIds: overdueEscalation
          ? const {}
          : _factsRenderer.healthLoggingNeededCriterionIds(
              criteria: version.criteria,
              facts: facts,
              evaluationReference: reference,
            ),
      // The deterministic status is authoritative: a report claiming
      // anything else is rejected in-conversation.
      expectedStatus: facts.trackStatus,
      expectedRollingAggregates: goalRollingAggregateStrings(
        version.criteria,
        facts.evaluation.results,
      ),
      memorySearcher: _memorySearch.forAgent(agentId),
      userMessage: userMessage,
      unreflectedCheckInIds: unreflectedCheckInIds,
      habitDays: habitDays,
    );
  }

  /// The tools this wake puts on the wire: [allTools] less the ones its
  /// deterministic tier has already ruled out.
  List<Tool> _wakeTools({
    required List<Tool> allTools,
    required GoalWakeFacts facts,
    required GoalWakeDerivation derivation,
    required List<GoalNudgeEntity> nudges,
    required DateTime now,
    required bool userRequestedAd,
    required String? pendingUserMessage,
    bool questionAllowed = false,
    bool nextStepAllowed = false,
    bool habitDoneAllowed = false,
  }) {
    // A tool that is not on the wire cannot be called. The deterministic tier
    // already decides whether a banner is permitted (`automaticGoalAdEligible`
    // plus the dismissal cooldown), so on a scheduled wake that has ruled one
    // out the ad tools are simply withheld rather than offered and forbidden
    // in prose. Ad over-creation was the single largest failure mode across
    // every evaluated model, and prompt wording could only trade it against
    // skipping ads policy requires — withholding removes the choice.
    //
    // The P5 override is keyed on the DETERMINISTIC request detector, not on
    // "a message exists". Merely being spoken to is not a request for a
    // banner, and treating it as one left the ad tools on the wire for every
    // dialogue turn — the largest remaining failure class across every
    // evaluated model, and one whose calls persistence discards anyway.
    //
    // `userRequestedAd` is the same signal `interactiveAdRequested` already
    // gates persistence on, so withholding here cannot refuse a banner the
    // wake would have kept: it only stops paying to author one that the
    // transaction would drop.
    final adToolsPermitted =
        userRequestedAd ||
        (_adsEligible(facts, derivation.priors) &&
            !_factsRenderer.dismissalCooldownActive(nudges, now));
    // The same reasoning for `reply_to_user`. On a wake with no message
    // waiting, persistence reads only plain final prose and ignores the
    // reply tool entirely, so every such call was paid for and thrown away —
    // and a model that took the offer posted an unsolicited status update the
    // contract calls nagging. Withholding it makes that impossible instead of
    // merely discouraged.
    final replyPermitted = pendingUserMessage != null;
    return [
      for (final tool in allTools)
        if ((adToolsPermitted ||
                (tool.function.name != GoalAgentToolNames.createGoalAd &&
                    tool.function.name != GoalAgentToolNames.rerunGoalAd)) &&
            (replyPermitted ||
                tool.function.name != GoalAgentToolNames.replyToUser) &&
            // Rationed like the ad tools: offered only when a question is
            // allowed at all (`goalQuestionAllowed`), never merely forbidden.
            (questionAllowed ||
                tool.function.name != GoalAgentToolNames.askGoalQuestion) &&
            // Offered while the goal has no next step or the user wrote, and
            // none waits for them (`goalNextStepAllowed`).
            (nextStepAllowed ||
                tool.function.name != GoalAgentToolNames.proposeGoalNextStep) &&
            // Offered only on a wake that was shown the goal's habit days.
            (habitDoneAllowed ||
                tool.function.name != GoalAgentToolNames.proposeGoalHabitDone))
          tool,
    ];
  }

  /// Whether this wake may ask the user a question (ADR 0146). Reads the
  /// chat only when the cheap conditions already hold.
  Future<bool> _questionAllowed({
    required String agentId,
    required bool interactive,
    required int newCheckIns,
  }) async {
    if (interactive || newCheckIns <= 0) return false;
    try {
      return goalQuestionAllowed(
        interactive: interactive,
        newCheckIns: newCheckIns,
        latest: await _chatHistoryService.latestAgentQuestion(agentId),
      );
    } on Object catch (error, stackTrace) {
      // Contained: a question is optional, the wake is not.
      logError(
        'goal question allowance unavailable',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }
}
