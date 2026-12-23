part of 'goal_agent_workflow.dart';

/// What a wake knows and proposes about the goal's habits.
extension GoalAgentWorkflowHabits on GoalAgentWorkflow {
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

  /// What this wake may propose habits from (ADR 0215): the user's own words
  /// it was shown.
  GoalHabitAsk _habitAsk({
    required String agentId,
    required DateTime now,
    required List<Map<String, Object?>> userVoice,
    required List<GoalChatHistoryEntry> recentDialogue,
    required String? userMessage,
  }) => GoalHabitAsk(
    said: [
      for (final entry in userVoice)
        if (entry['text'] case final String text) text,
      for (final turn in recentDialogue)
        if (turn.role == GoalChatHistoryRole.user) turn.text,
      ?userMessage,
    ].join('\n'),
    today: now,
    interactive: userMessage != null,
    ledger: () => _habitLedger(agentId),
  );

  /// Stores the wake's habits and check-offs for the user to decide. Neither
  /// is bound to the spec, as the next step is not: they stand whatever the
  /// criteria become.
  Future<void> _persistHabitProposals(
    GoalAgentStrategy strategy, {
    required String agentId,
    required String threadId,
    required String runKey,
    required DateTime now,
  }) async {
    Future<void> store(
      List<Map<String, dynamic>> items,
      String Function(String toolName, Map<String, dynamic> args) summary,
    ) async {
      if (items.isEmpty) return;
      await _syncService.upsertEntity(
        AgentDomainEntity.changeSet(
          id: GoalAgentWorkflow._uuid.v4(),
          agentId: agentId,
          taskId: agentId,
          threadId: threadId,
          runKey: runKey,
          status: ChangeSetStatus.pending,
          items: buildDeferredChangeItems(items, summary),
          createdAt: now,
          vectorClock: null,
        ),
      );
    }

    await store(
      [
        for (final habit
            in strategy.habitAsk?.proposals ?? const <GoalHabitProposal>[])
          {
            'toolName': GoalAgentToolNames.proposeGoalHabit,
            'args': habit.toArgs(),
          },
      ],
      (toolName, args) => 'Habit: ${args['title']}',
    );
    // Each check-off was checked against the days this wake was shown, and
    // is asked again here: a proposal for the day, or a refusal of one, may
    // have synced in while the model ran.
    await store(
      [
        for (final proposal in await _habitProposalsStillOpen(
          agentId,
          strategy.habitDoneProposals,
        ))
          {
            'toolName': GoalAgentToolNames.proposeGoalHabitDone,
            'args': goalHabitDoneArgs(proposal),
          },
      ],
      (toolName, args) => 'Mark done: ${args['title']} on ${args['day']}',
    );
  }
}
