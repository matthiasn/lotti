part of 'goal_agent_strategy.dart';

/// What a wake asks of the user rather than does: its question, its next
/// step and its habit check-offs. A private extension because the handlers
/// use the strategy's private accept and reject.
extension _GoalAgentStrategyProposals on GoalAgentStrategy {
  /// `ask_goal_question`: one per wake, validated here; persistence decides
  /// whether its banner may still be raised.
  Future<void> _handleQuestion(
    ToolCall call,
    Map<String, dynamic> args,
    ConversationManager manager,
  ) async {
    if (_question != null) {
      await _reject(
        call: call,
        manager: manager,
        error: 'Error: ask_goal_question at most once per wake.',
      );
      return;
    }
    final (:request, :error) = parseGoalQuestion(args);
    if (request == null) {
      await _reject(call: call, manager: manager, error: error!);
      return;
    }
    _question = request;
    await _accept(
      call,
      manager,
      'Question posted to the goal chat; the user answers when they choose.',
    );
  }

  Future<void> _handleNextStep(
    ToolCall call,
    Map<String, dynamic> args,
    ConversationManager manager,
  ) async {
    if (announcements.offered?.contains(call.function.name) == false) {
      // Answered, not rejected, and not kept, as for a habit check-off below.
      await _accept(
        call,
        manager,
        'Nothing was proposed: this wake cannot suggest a next step. Tell the '
        'user so instead of implying it was added.',
        kept: false,
      );
      return;
    }
    final (:proposal, :error) = parseGoalNextStep(args);
    if (proposal == null || nextStepProposal != null) {
      await _reject(
        call: call,
        manager: manager,
        error: error ?? 'Error: propose_goal_next_step at most once per wake.',
      );
      return;
    }
    nextStepProposal = proposal;
    await _accept(call, manager, 'Next step queued for the user to accept.');
  }

  /// `propose_goal_habit` (ADR 0215). As for a check-off below, what cannot
  /// be proposed is answered rather than rejected, and not kept.
  Future<void> _handleHabit(
    ToolCall call,
    Map<String, dynamic> args,
    ConversationManager manager,
  ) async {
    final ask = habitAsk;
    if (ask == null) {
      await _accept(
        call,
        manager,
        'Nothing was proposed: habits cannot be proposed from here. Tell the '
        'user so instead of implying one was added.',
        kept: false,
      );
      return;
    }
    final (:answer, :proposed, :invalid) = await ask.propose(args);
    if (invalid) {
      await _reject(call: call, manager: manager, error: answer);
    } else {
      await _accept(call, manager, answer, kept: proposed);
    }
  }

  Future<void> _handleHabitDone(
    ToolCall call,
    Map<String, dynamic> args,
    ConversationManager manager,
  ) async {
    final habitDays = _habitDays;
    if (habitDays == null) {
      // Answered, not rejected: a rejected tool left unresolved fails an
      // interactive turn and discards its reply, and the reply is where
      // the user is told this cannot be done here. Not kept, so a reply
      // that claims the check-off was made is still caught (ADR 0199).
      await _accept(
        call,
        manager,
        'Nothing was proposed: this goal has no habit that can be marked '
        'done from here. Tell the user so instead of implying it was '
        'recorded.',
        kept: false,
      );
      return;
    }
    final (:proposal, :error) = habitDays.parse(args);
    if (proposal == null) {
      await _reject(call: call, manager: manager, error: error!);
      return;
    }
    // The same habit and day twice is one proposal.
    if (!habitDoneProposals.any(
      (made) => made.habitId == proposal.habitId && made.day == proposal.day,
    )) {
      habitDoneProposals.add(proposal);
    }
    await _accept(
      call,
      manager,
      'Proposed for the user to accept on the goal page; not recorded yet.',
    );
  }
}
