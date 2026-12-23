import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/agents/knowledge/agent_knowledge_providers.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/goals/repository/goal_task_repository.dart';
import 'package:lotti/features/goals/service/goal_setup_service.dart';
import 'package:lotti/features/goals/service/goal_setup_writer.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/state/goal_promise_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/file_utils.dart';

/// Where a setup session is: one of the four questions, the wait for the
/// proposal, a failed try, or the proposal itself.
enum GoalSetupStep {
  want,
  best,
  firstStep,
  hardDays,
  thinking,
  failed,
  proposal,
}

/// How many questions the coach asks.
const goalSetupQuestionCount = 4;

/// How long the proposal may take before the session says it did not work.
/// The answers stay, so trying again costs one tap.
const goalSetupThinkingLimit = Duration(seconds: 40);

/// Why the session shows a failure.
enum GoalSetupFailure { noModel, proposal, save }

class GoalSetupState {
  const new({
    this.step = GoalSetupStep.want,
    this.answers = const ['', '', '', ''],
    this.proposal,
    this.failure,
    this.saving = false,
    this.goalAgentId,
  });

  final GoalSetupStep step;

  /// What was answered, by question; empty where nothing was said yet.
  final List<String> answers;
  final GoalSetupProposal? proposal;

  /// Set on [GoalSetupStep.failed], and on the proposal after a save that
  /// did not land.
  final GoalSetupFailure? failure;

  /// True while the accepted proposal is being written.
  final bool saving;

  /// The goal the session made, once it is saved.
  final String? goalAgentId;

  /// The index of the question being asked, or null past the questions.
  int? get question => step.index < goalSetupQuestionCount ? step.index : null;

  GoalSetupAnswers get typedAnswers => (
    want: answers[0],
    best: answers[1],
    firstStep: answers[2],
    hardDays: answers[3],
  );
}

/// Asks the model for the proposal, in the language with this code.
typedef GoalSetupWrite = Future<GoalSetupProposal> Function(
  GoalSetupAnswers answers,
  String languageCode,
);

/// The profile a session thinks and speaks with: the one chosen in
/// Settings, never a built-in model.
final FutureProvider<ResolvedProfile?> goalSetupProfileProvider =
    FutureProvider.autoDispose<ResolvedProfile?>(
      (ref) {
        watchGoalModelSettings(ref);
        return ref.watch(profileResolverProvider).resolveDefaultProfile();
      },
      name: 'goalSetupProfileProvider',
    );

final Provider<GoalSetupWrite> goalSetupWriterProvider =
    Provider<GoalSetupWrite>(
      (ref) => (answers, languageCode) async {
        final profile = await ref
            .read(profileResolverProvider)
            .resolveDefaultProfile();
        if (profile == null) throw const GoalSetupNoModelException();
        return writeGoalSetup(
          repository: ref.read(cloudInferenceRepositoryProvider),
          profile: profile,
          answers: answers,
          languageCode: languageCode,
          today: clock.now(),
        );
      },
      name: 'goalSetupWriterProvider',
    );

/// Writes an accepted proposal; null without a journal stack.
final Provider<GoalSetupService?> goalSetupServiceProvider =
    Provider<GoalSetupService?>((ref) {
      final goals = ref.watch(goalRepositoryProvider);
      final nextSteps = ref.watch(goalNextStepServiceProvider);
      final promises = ref.watch(goalPromiseServiceProvider);
      if (goals == null || nextSteps == null || promises == null) return null;
      return GoalSetupService(
        agents: ref.watch(agentServiceProvider),
        goalAgents: ref.watch(goalAgentServiceProvider),
        goals: goals,
        mirror: ref.watch(goalMirrorServiceProvider),
        goalTasks: ref.watch(goalTaskRepositoryProvider),
        nextSteps: nextSteps,
        promises: promises,
        persistence: ref.read(persistenceLogicProvider),
        knowledge: ref.watch(agentKnowledgeServiceProvider),
        journalDb: ref.read(journalDbProvider),
      );
    }, name: 'goalSetupServiceProvider');

/// One guided setup: the four answers, the proposal made from them, and the
/// write once it is accepted. Gone with its page.
final NotifierProvider<GoalSetupController, GoalSetupState>
goalSetupControllerProvider = NotifierProvider.autoDispose(
  GoalSetupController.new,
  name: 'goalSetupControllerProvider',
);

class GoalSetupController extends Notifier<GoalSetupState> {
  /// Names everything this session writes, so a second try finishes the
  /// same goal.
  late final String _sessionId = uuid.v1();

  /// Counts proposal requests: an answer that arrives after the user went
  /// back a question is dropped.
  var _request = 0;

  @override
  GoalSetupState build() => const GoalSetupState();

  /// Saves [text] as the answer to the question being asked and moves on;
  /// after the last one the proposal is asked for in [languageCode]. Only
  /// the last question may be left empty.
  void answer(String text, {required String languageCode}) {
    final index = state.question;
    if (index == null) return;
    final trimmed = text.trim();
    final last = index == goalSetupQuestionCount - 1;
    if (trimmed.isEmpty && !last) return;
    final answers = [...state.answers]..[index] = trimmed;
    if (!last) {
      state = GoalSetupState(
        step: GoalSetupStep.values[index + 1],
        answers: answers,
      );
      return;
    }
    state = GoalSetupState(step: GoalSetupStep.thinking, answers: answers);
    // Not awaited: the proposal, or its failure, arrives as state.
    _propose(languageCode);
  }

  /// Goes back to the question before this one, its answer still held.
  void back() {
    final index = state.question;
    if (index != null && index == 0) return;
    _request++;
    state = GoalSetupState(
      step: GoalSetupStep
          .values[index == null ? goalSetupQuestionCount - 1 : index - 1],
      answers: state.answers,
    );
  }

  /// Asks for the proposal again after a failed try, or writes the accepted
  /// one again after a failed save.
  Future<void> retry(String languageCode) {
    if (state.failure == GoalSetupFailure.save) return accept(languageCode);
    state = GoalSetupState(
      step: GoalSetupStep.thinking,
      answers: state.answers,
    );
    return _propose(languageCode);
  }

  Future<void> _propose(String languageCode) async {
    final request = ++_request;
    // Read now: the page may be gone by the time a failure is logged.
    final logger = ref.read(domainLoggerProvider);
    GoalSetupProposal? proposal;
    GoalSetupFailure? failure;
    try {
      proposal = await ref
          .read(goalSetupWriterProvider)(state.typedAnswers, languageCode)
          .timeout(goalSetupThinkingLimit);
    } on GoalSetupNoModelException {
      failure = GoalSetupFailure.noModel;
    } on Object catch (error, stackTrace) {
      failure = GoalSetupFailure.proposal;
      _log(logger, error, stackTrace, 'The goal proposal could not be written');
    }
    if (!ref.mounted || request != _request) return;
    state = GoalSetupState(
      step: proposal == null ? GoalSetupStep.failed : GoalSetupStep.proposal,
      answers: state.answers,
      proposal: proposal,
      failure: failure,
    );
  }

  /// Replaces the proposal with the user's change to it. Once a write was
  /// tried and failed the proposal is fixed: parts of it may already be
  /// written, and trying again finishes those, it does not rewrite them.
  void edit(GoalSetupProposal proposal) {
    if (state.step != GoalSetupStep.proposal ||
        state.saving ||
        state.failure == GoalSetupFailure.save) {
      return;
    }
    state = GoalSetupState(
      step: GoalSetupStep.proposal,
      answers: state.answers,
      proposal: proposal,
    );
  }

  /// Writes the proposal as it stands. [GoalSetupState.goalAgentId] is set
  /// once the goal is there; a write that fails leaves the proposal up with
  /// [GoalSetupFailure.save], to be tried again. What the goal keeps in the
  /// coach's words is in [languageCode].
  Future<void> accept(String languageCode) async {
    final proposal = state.proposal;
    if (proposal == null || state.saving || state.goalAgentId != null) return;
    state = GoalSetupState(
      step: GoalSetupStep.proposal,
      answers: state.answers,
      proposal: proposal,
      saving: true,
    );
    final logger = ref.read(domainLoggerProvider);
    String? agentId;
    try {
      agentId = await ref
          .read(goalSetupServiceProvider)
          ?.accept(
            sessionId: _sessionId,
            proposal: proposal,
            statement: state.answers[0],
            why: state.answers[1],
            languageCode: languageCode,
          );
    } on Object catch (error, stackTrace) {
      _log(logger, error, stackTrace, 'The new goal could not be saved');
    }
    if (!ref.mounted) return;
    if (agentId != null) {
      ref
        ..invalidate(activeGoalAgentsProvider)
        ..invalidate(activeGoalNudgesProvider);
    }
    state = GoalSetupState(
      step: GoalSetupStep.proposal,
      answers: state.answers,
      proposal: proposal,
      failure: agentId == null ? GoalSetupFailure.save : null,
      goalAgentId: agentId,
    );
  }

  static void _log(
    DomainLogger logger,
    Object error,
    StackTrace stackTrace,
    String message,
  ) => logger.error(
    LogDomain.general,
    error,
    stackTrace: stackTrace,
    subDomain: 'GoalSetup',
    message: message,
  );
}
