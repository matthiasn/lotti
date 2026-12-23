import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/agents/knowledge/agent_knowledge_providers.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/goals/model/goal_setup_input.dart';
import 'package:lotti/features/goals/repository/goal_task_repository.dart';
import 'package:lotti/features/goals/service/goal_setup_questions.dart';
import 'package:lotti/features/goals/service/goal_setup_service.dart';
import 'package:lotti/features/goals/service/goal_setup_writer.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/state/goal_habit_proposal_providers.dart';
import 'package:lotti/features/goals/state/goal_promise_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/file_utils.dart';

/// Where a setup session is: a question, the wait for the next one, the wait
/// for the proposal, a failed try, or the proposal itself.
enum GoalSetupStep { asking, following, thinking, failed, proposal }

/// How long the proposal may take before the session says it did not work.
/// The answers stay, so trying again costs one tap.
const goalSetupThinkingLimit = Duration(seconds: 40);

/// How long the next question may take. Without one in time the proposal is
/// made from what was said so far.
const goalSetupQuestionTimeout = Duration(seconds: 15);

/// Why the session shows a failure.
enum GoalSetupFailure { noModel, proposal, save }

class GoalSetupState {
  const new({
    this.step = GoalSetupStep.asking,
    this.turns = const [],
    this.question,
    this.draft = '',
    this.measurables = const [],
    this.proposal,
    this.failure,
    this.saving = false,
    this.goalAgentId,
  });

  final GoalSetupStep step;

  /// What was asked and answered so far, oldest first.
  final List<GoalSetupTurn> turns;

  /// The question being asked; null for the first, which the page words.
  final String? question;

  /// What was answered to [question] before the user went back to it.
  final String draft;

  /// The measurables the user chose to show the coach.
  final List<GoalSetupMeasurable> measurables;
  final GoalSetupProposal? proposal;

  /// Set on [GoalSetupStep.failed], and on the proposal after a save that
  /// did not land.
  final GoalSetupFailure? failure;

  /// True while the accepted proposal is being written.
  final bool saving;

  /// The goal the session made, once it is saved.
  final String? goalAgentId;

  /// This session at another [step]; everything that belongs to a step is
  /// given anew.
  GoalSetupState at(
    GoalSetupStep step, {
    List<GoalSetupTurn>? turns,
    String? question,
    String draft = '',
    List<GoalSetupMeasurable>? measurables,
    GoalSetupProposal? proposal,
    GoalSetupFailure? failure,
    bool saving = false,
    String? goalAgentId,
  }) => GoalSetupState(
    step: step,
    turns: turns ?? this.turns,
    question: question,
    draft: draft,
    measurables: measurables ?? this.measurables,
    proposal: proposal,
    failure: failure,
    saving: saving,
    goalAgentId: goalAgentId,
  );
}

/// Asks the model for the proposal, in the language with this code.
typedef GoalSetupWrite = Future<GoalSetupProposal> Function(
  GoalSetupInput input,
  String languageCode,
);

/// Asks the model for the next question; null when enough is known.
typedef GoalSetupAsk = Future<String?> Function(
  GoalSetupInput input,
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
      (ref) =>
          (input, languageCode) async => writeGoalSetup(
            repository: ref.read(cloudInferenceRepositoryProvider),
            profile: await _setupProfile(ref),
            input: input,
            languageCode: languageCode,
            today: clock.now(),
          ),
      name: 'goalSetupWriterProvider',
    );

final Provider<GoalSetupAsk> goalSetupAskerProvider = Provider<GoalSetupAsk>(
  (ref) =>
      (input, languageCode) async => askGoalSetupQuestion(
        repository: ref.read(cloudInferenceRepositoryProvider),
        profile: await _setupProfile(ref),
        input: input,
        languageCode: languageCode,
        today: clock.now(),
      ),
  name: 'goalSetupAskerProvider',
);

Future<ResolvedProfile> _setupProfile(Ref ref) async =>
    await ref.read(profileResolverProvider).resolveDefaultProfile() ??
    (throw const GoalSetupNoModelException());

/// Writes an accepted proposal; null without a journal stack.
final Provider<GoalSetupService?> goalSetupServiceProvider =
    Provider<GoalSetupService?>((ref) {
      final goals = ref.watch(goalRepositoryProvider);
      final nextSteps = ref.watch(goalNextStepServiceProvider);
      final promises = ref.watch(goalPromiseServiceProvider);
      final habits = ref.watch(goalHabitProposalServiceProvider);
      if (goals == null ||
          nextSteps == null ||
          promises == null ||
          habits == null) {
        return null;
      }
      return GoalSetupService(
        agents: ref.watch(agentServiceProvider),
        goalAgents: ref.watch(goalAgentServiceProvider),
        goals: goals,
        mirror: ref.watch(goalMirrorServiceProvider),
        goalTasks: ref.watch(goalTaskRepositoryProvider),
        nextSteps: nextSteps,
        promises: promises,
        habits: habits,
        knowledge: ref.watch(agentKnowledgeServiceProvider),
      );
    }, name: 'goalSetupServiceProvider');

/// One guided setup: the conversation, the proposal made from them, and the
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

  /// Counts the calls to the model: an answer that arrives after the user
  /// moved on is dropped.
  var _request = 0;

  @override
  GoalSetupState build() => const GoalSetupState();

  /// Saves [text] as the answer to the question being asked, then asks for
  /// the next one in [languageCode], or for the proposal once enough was
  /// asked.
  Future<void> answer(String text, {required String languageCode}) async {
    if (state.step != GoalSetupStep.asking || text.trim().isEmpty) return;
    _keep(text);
    if (state.turns.length >= goalSetupQuestionLimit) {
      return _propose(languageCode);
    }
    state = state.at(GoalSetupStep.following);
    final request = ++_request;
    final logger = ref.read(domainLoggerProvider);
    String? question;
    try {
      question = await ref
          .read(goalSetupAskerProvider)(await _input(), languageCode)
          .timeout(goalSetupQuestionTimeout);
    } on GoalSetupNoModelException {
      if (!ref.mounted || request != _request) return;
      state = state.at(
        GoalSetupStep.failed,
        failure: GoalSetupFailure.noModel,
      );
      return;
    } on Object catch (error, stackTrace) {
      // A question is a help, not a step the goal needs.
      _log(logger, error, stackTrace, 'The next question could not be asked');
    }
    if (!ref.mounted || request != _request) return;
    if (question == null) return _propose(languageCode);
    state = state.at(GoalSetupStep.asking, question: question);
  }

  /// Goes to the proposal without another question, with [text] as one last
  /// answer when there is any.
  Future<void> finish(String text, {required String languageCode}) async {
    final asking = state.step == GoalSetupStep.asking;
    if (!asking && state.step != GoalSetupStep.following) return;
    if (asking && text.trim().isNotEmpty) _keep(text);
    if (state.turns.isEmpty) return;
    return _propose(languageCode);
  }

  void _keep(String text) => state = state.at(
    state.step,
    turns: [
      ...state.turns,
      (question: state.question ?? goalSetupOpener, answer: text.trim()),
    ],
  );

  /// Goes back to the last question answered, its answer still held.
  void back() {
    final last = state.turns.lastOrNull;
    if (last == null) return;
    _request++;
    final before = state.turns.sublist(0, state.turns.length - 1);
    state = state.at(
      GoalSetupStep.asking,
      turns: before,
      question: before.isEmpty ? null : last.question,
      draft: last.answer,
    );
  }

  /// Sets the measurables the coach may see, by their names and units.
  void showMeasurables(List<GoalSetupMeasurable> chosen) {
    if (state.step != GoalSetupStep.asking) return;
    state = state.at(
      state.step,
      question: state.question,
      draft: state.draft,
      measurables: chosen,
    );
  }

  /// Asks for the proposal again after a failed try, or writes the accepted
  /// one again after a failed save.
  Future<void> retry(String languageCode) =>
      state.failure == GoalSetupFailure.save
      ? accept(languageCode)
      : _propose(languageCode);

  /// What a model may see of this session.
  Future<GoalSetupInput> _input() async {
    final heard = GoalSetupInput(turns: state.turns);
    final measurables = state.measurables;
    return GoalSetupInput(
      turns: heard.turns,
      measurables: measurables,
      habits:
          await ref
              .read(goalHabitProposalServiceProvider)
              ?.spokenOf(heard.said) ??
          const [],
    );
  }

  Future<void> _propose(String languageCode) async {
    state = state.at(GoalSetupStep.thinking);
    final request = ++_request;
    // Read now: the page may be gone by the time a failure is logged.
    final logger = ref.read(domainLoggerProvider);
    final habits = ref.read(goalHabitProposalServiceProvider);
    GoalSetupProposal? proposal;
    GoalSetupFailure? failure;
    try {
      final written = await ref
          .read(goalSetupWriterProvider)(await _input(), languageCode)
          .timeout(goalSetupThinkingLimit);
      proposal = habits == null || written.habits.isEmpty
          ? written
          : written.copyWith(
              habits: [
                for (final habit in written.habits)
                  await habits.resolved(habit),
              ],
            );
    } on GoalSetupNoModelException {
      failure = GoalSetupFailure.noModel;
    } on Object catch (error, stackTrace) {
      failure = GoalSetupFailure.proposal;
      _log(logger, error, stackTrace, 'The goal proposal could not be written');
    }
    if (!ref.mounted || request != _request) return;
    state = state.at(
      proposal == null ? GoalSetupStep.failed : GoalSetupStep.proposal,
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
    state = state.at(GoalSetupStep.proposal, proposal: proposal);
  }

  /// Writes the proposal as it stands. [GoalSetupState.goalAgentId] is set
  /// once the goal is there; a write that fails leaves the proposal up with
  /// [GoalSetupFailure.save], to be tried again. What the goal keeps in the
  /// coach's words is in [languageCode].
  Future<void> accept(String languageCode) async {
    final proposal = state.proposal;
    if (proposal == null || state.saving || state.goalAgentId != null) return;
    state = state.at(GoalSetupStep.proposal, proposal: proposal, saving: true);
    final logger = ref.read(domainLoggerProvider);
    String? agentId;
    try {
      agentId = await ref
          .read(goalSetupServiceProvider)
          ?.accept(
            sessionId: _sessionId,
            proposal: proposal,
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
    state = state.at(
      GoalSetupStep.proposal,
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
