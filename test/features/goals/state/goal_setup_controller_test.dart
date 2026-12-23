import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/agents/knowledge/agent_knowledge_providers.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';
import 'package:lotti/features/goals/model/goal_setup_input.dart';
import 'package:lotti/features/goals/repository/goal_task_repository.dart';
import 'package:lotti/features/goals/service/goal_setup_questions.dart';
import 'package:lotti/features/goals/service/goal_setup_service.dart';
import 'package:lotti/features/goals/service/goal_setup_writer.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_habit_proposal_providers.dart';
import 'package:lotti/features/goals/state/goal_promise_providers.dart';
import 'package:lotti/features/goals/state/goal_setup_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../agents/test_data/ai_config_factories.dart';
import '../../agents/test_data/entity_factories.dart';
import '../helpers/goal_setup_fixtures.dart';
import '../helpers/goal_task_fixtures.dart';

const _proposal = GoalSetupProposal(
  title: 'Teach the chicks to dive',
  nextStep: 'Take them to the shallow pool',
);

const _said = GoalSetupInput(
  turns: [(question: goalSetupOpener, answer: 'Teach the chicks to dive')],
);

void main() {
  late MockGoalSetupService service;
  late MockDomainLogger logger;

  /// What the writer was asked, and how it answers.
  late List<(GoalSetupInput, String)> asked;
  late Future<GoalSetupProposal> Function() write;

  /// The questions that follow the first; none once they run out.
  late List<String> questions;
  late List<GoalSetupInput> questionsFrom;
  late Future<String?> Function() ask;
  late MockGoalHabitProposalService habits;

  setUpAll(() {
    registerAllFallbackValues();
    registerFallbackValue(_proposal);
    registerFallbackValue(const GoalHabitProposal(title: 'Dive'));
  });

  setUp(() {
    service = MockGoalSetupService();
    logger = MockDomainLogger();
    asked = [];
    write = () async => _proposal;
    questions = ['How often?', 'What for?', 'What when it is hard?'];
    questionsFrom = [];
    ask = () async => questions.isEmpty ? null : questions.removeAt(0);
    habits = MockGoalHabitProposalService();
    when(() => habits.spokenOf(any())).thenAnswer((_) async => []);
    when(() => habits.resolved(any())).thenAnswer(
      (call) async => call.positionalArguments.first as GoalHabitProposal,
    );
    when(
      () => service.accept(
        sessionId: any(named: 'sessionId'),
        proposal: any(named: 'proposal'),
        languageCode: any(named: 'languageCode'),
      ),
    ).thenAnswer((_) async => 'goal-1');
  });

  ProviderContainer makeContainer({bool journalStack = true}) {
    final container = ProviderContainer(
      overrides: [
        goalSetupWriterProvider.overrideWithValue((input, languageCode) {
          asked.add((input, languageCode));
          return write();
        }),
        goalSetupAskerProvider.overrideWithValue((input, languageCode) {
          questionsFrom.add(input);
          return ask();
        }),
        goalHabitProposalServiceProvider.overrideWithValue(habits),
        goalSetupServiceProvider.overrideWithValue(
          journalStack ? service : null,
        ),
        domainLoggerProvider.overrideWithValue(logger),
      ],
    );
    addTearDown(container.dispose);
    // The session lives as long as its page listens.
    container.listen(goalSetupControllerProvider, (_, _) {});
    return container;
  }

  GoalSetupState stateOf(ProviderContainer container) =>
      container.read(goalSetupControllerProvider);
  GoalSetupController controllerOf(ProviderContainer container) =>
      container.read(goalSetupControllerProvider.notifier);

  /// Answers the first question, then every one that follows.
  Future<void> answerAll(ProviderContainer container) async {
    final controller = controllerOf(container);
    await controller.answer('Teach the chicks to dive', languageCode: 'en');
    await controller.answer('Three times a week', languageCode: 'en');
    await controller.answer('They catch krill', languageCode: 'en');
    await controller.answer('The sheltered bay', languageCode: 'de');
  }

  test('a session opens on the first question, which the page words', () {
    final state = stateOf(makeContainer());
    expect(state.step, GoalSetupStep.asking);
    expect(state.question, isNull);
    expect(state.turns, isEmpty);
    expect(state.proposal, isNull);
  });

  test('an answer is saved trimmed and brings the question that follows '
      'from it; an empty one stays where it is', () async {
    final container = makeContainer();
    final controller = controllerOf(container);
    await controller.answer('   ', languageCode: 'en');
    expect(stateOf(container).turns, isEmpty);
    expect(questionsFrom, isEmpty);

    final following = controller.answer(
      '  Teach the chicks to dive ',
      languageCode: 'en',
    );
    expect(stateOf(container).step, GoalSetupStep.following);
    await following;

    expect(stateOf(container).step, GoalSetupStep.asking);
    expect(stateOf(container).question, 'How often?');
    expect(stateOf(container).turns, [
      (question: goalSetupOpener, answer: 'Teach the chicks to dive'),
    ]);
    // The next question was chosen from what was said.
    expect(questionsFrom.single.turns, stateOf(container).turns);
    expect(asked, isEmpty);
  });

  test('the last question asks for the proposal with the whole '
      "conversation, in the user's language, and shows it", () async {
    final container = makeContainer();
    await answerAll(container);

    final (input, languageCode) = asked.single;
    expect(input.turns, [
      (question: goalSetupOpener, answer: 'Teach the chicks to dive'),
      (question: 'How often?', answer: 'Three times a week'),
      (question: 'What for?', answer: 'They catch krill'),
      (question: 'What when it is hard?', answer: 'The sheltered bay'),
    ]);
    expect(languageCode, 'de');
    // Four questions are the most it asks.
    expect(questionsFrom, hasLength(goalSetupQuestionLimit - 1));
    expect(stateOf(container).step, GoalSetupStep.proposal);
    expect(stateOf(container).proposal, _proposal);
    expect(stateOf(container).failure, isNull);
  });

  test('when enough is known the proposal comes without another '
      'question', () async {
    questions = [];
    final container = makeContainer();
    await controllerOf(
      container,
    ).answer('One PR a day', languageCode: 'en');

    expect(asked.single.$1.turns, hasLength(1));
    expect(stateOf(container).step, GoalSetupStep.proposal);
  });

  test('a question that fails or takes too long is left out, never the '
      'end of the session', () {
    fakeAsync((async) {
      ask = () async => throw StateError('offline');
      final container = makeContainer();
      controllerOf(container).answer('One PR a day', languageCode: 'en');
      async.flushMicrotasks();
      expect(stateOf(container).step, GoalSetupStep.proposal);

      ask = () => Completer<String?>().future;
      final slow = makeContainer();
      controllerOf(slow).answer('One PR a day', languageCode: 'en');
      async.elapse(goalSetupQuestionTimeout - const Duration(seconds: 1));
      expect(stateOf(slow).step, GoalSetupStep.following);
      async.elapse(const Duration(seconds: 1));
      expect(stateOf(slow).step, GoalSetupStep.proposal);
    });
  });

  test('without a model the first answer already says so', () async {
    ask = () async => throw const GoalSetupNoModelException();
    final container = makeContainer();
    await controllerOf(container).answer('Dive', languageCode: 'en');

    expect(stateOf(container).step, GoalSetupStep.failed);
    expect(stateOf(container).failure, GoalSetupFailure.noModel);
    expect(asked, isEmpty);
    verifyZeroInteractions(logger);
  });

  group('finish', () {
    test('goes to the proposal with what is in the field as one last '
        'answer', () async {
      final container = makeContainer();
      final controller = controllerOf(container);
      await controller.finish('', languageCode: 'en');
      expect(stateOf(container).step, GoalSetupStep.asking);

      await controller.answer('Dive', languageCode: 'en');
      await controller.finish(' Every day ', languageCode: 'en');

      expect(asked.single.$1.turns.last, (
        question: 'How often?',
        answer: 'Every day',
      ));
      expect(stateOf(container).step, GoalSetupStep.proposal);
    });

    test('does not wait for a question on its way, and drops it', () async {
      final question = Completer<String?>();
      ask = () => question.future;
      final container = makeContainer();
      final controller = controllerOf(container);
      final answering = controller.answer('Dive', languageCode: 'en');
      await controller.finish('', languageCode: 'en');
      question.complete('How often?');
      await answering;

      expect(asked, hasLength(1));
      expect(stateOf(container).step, GoalSetupStep.proposal);
    });
  });

  test('only the measurables the user chose reach either request, and they '
      'stay chosen as the conversation goes on', () async {
    final container = makeContainer();
    const chosen = (id: 'm-1', name: 'Krill caught', unit: 'g');
    final controller = controllerOf(container)..showMeasurables([chosen]);
    expect(stateOf(container).step, GoalSetupStep.asking);

    await controller.answer('Dive', languageCode: 'en');
    await controller.finish('', languageCode: 'en');

    expect(questionsFrom.single.measurables, [chosen]);
    expect(asked.single.$1.measurables, [chosen]);
  });

  test('habits they spoke of are named to the model, and a proposed habit '
      'they already have is linked to it', () async {
    questions = [];
    when(
      () => habits.spokenOf('One PR a day'),
    ).thenAnswer((_) async => [(name: 'PR', doneLately: 12)]);
    const proposed = GoalHabitProposal(title: 'PR a day', perWeek: 7);
    when(
      () => habits.resolved(proposed),
    ).thenAnswer((_) async => proposed.linkedTo('mine'));
    write = () async =>
        const GoalSetupProposal(title: 'Ship', habits: [proposed]);
    final container = makeContainer();
    await controllerOf(container).answer('One PR a day', languageCode: 'en');

    expect(asked.single.$1.habits, [(name: 'PR', doneLately: 12)]);
    expect(stateOf(container).proposal!.habits.single.habitId, 'mine');
  });

  group('back', () {
    test('returns to the question before, its answer still held, and stops '
        'at the first', () async {
      final container = makeContainer();
      final controller = controllerOf(container);
      await controller.answer('Teach the chicks to dive', languageCode: 'en');
      controller.back();
      expect(stateOf(container).step, GoalSetupStep.asking);
      expect(stateOf(container).turns, isEmpty);
      expect(stateOf(container).question, isNull);
      expect(stateOf(container).draft, 'Teach the chicks to dive');

      controller.back();
      expect(stateOf(container).draft, 'Teach the chicks to dive');
    });

    test('from the proposal it reopens the last question', () async {
      final container = makeContainer();
      await answerAll(container);

      controllerOf(container).back();
      expect(stateOf(container).step, GoalSetupStep.asking);
      expect(stateOf(container).question, 'What when it is hard?');
      expect(stateOf(container).draft, 'The sheltered bay');
      expect(stateOf(container).turns, hasLength(3));
      expect(stateOf(container).proposal, isNull);
    });

    test('a proposal that arrives after going back is dropped', () async {
      final pending = Completer<GoalSetupProposal>();
      write = () => pending.future;
      final container = makeContainer();
      final answering = answerAll(container);
      await pumpEventQueue();
      controllerOf(container).back();

      pending.complete(_proposal);
      await answering;

      expect(stateOf(container).step, GoalSetupStep.asking);
      expect(stateOf(container).proposal, isNull);
    });
  });

  group('a failed proposal', () {
    test('without a model says so, and is not logged as an error', () async {
      write = () async => throw const GoalSetupNoModelException();
      final container = makeContainer();
      await answerAll(container);

      expect(stateOf(container).step, GoalSetupStep.failed);
      expect(stateOf(container).failure, GoalSetupFailure.noModel);
      verifyZeroInteractions(logger);
    });

    test('that throws keeps the answers, is logged, and can be tried '
        'again', () async {
      write = () async => throw const GoalSetupException('no goal title');
      final container = makeContainer();
      await answerAll(container);

      expect(stateOf(container).step, GoalSetupStep.failed);
      expect(stateOf(container).failure, GoalSetupFailure.proposal);
      expect(
        stateOf(container).turns.first.answer,
        'Teach the chicks to dive',
      );
      verify(
        () => logger.error(
          any(),
          any(),
          stackTrace: any(named: 'stackTrace', that: isNotNull),
          subDomain: 'GoalSetup',
          message: any(named: 'message'),
        ),
      ).called(1);

      write = () async => _proposal;
      final retried = controllerOf(container).retry('fr');
      expect(stateOf(container).step, GoalSetupStep.thinking);
      await retried;

      expect(asked.last.$2, 'fr');
      expect(stateOf(container).step, GoalSetupStep.proposal);
      expect(stateOf(container).proposal, _proposal);
    });

    test('is declared when the model has not answered within the limit', () {
      fakeAsync((async) {
        write = () => Completer<GoalSetupProposal>().future;
        final container = makeContainer();
        answerAll(container);
        async
          ..flushMicrotasks()
          ..elapse(goalSetupThinkingLimit - const Duration(seconds: 1));
        expect(stateOf(container).step, GoalSetupStep.thinking);
        async.elapse(const Duration(seconds: 1));

        expect(stateOf(container).step, GoalSetupStep.failed);
        expect(stateOf(container).failure, GoalSetupFailure.proposal);
      });
    });
  });

  test('a change to the proposal replaces it; before there is one, nothing '
      'changes', () async {
    final container = makeContainer();
    final changed = _proposal.copyWith(title: 'Dive with the chicks');
    controllerOf(container).edit(changed);
    expect(stateOf(container).proposal, isNull);

    await answerAll(container);
    controllerOf(container).edit(changed);

    expect(stateOf(container).proposal?.title, 'Dive with the chicks');
    expect(stateOf(container).step, GoalSetupStep.proposal);
  });

  group('accept', () {
    test('writes the proposal as it stands with what the user said, and '
        'names the goal it made', () async {
      final container = makeContainer();
      await answerAll(container);
      final changed = _proposal.copyWith(title: 'Dive with the chicks');
      controllerOf(container).edit(changed);

      final accepting = controllerOf(container).accept('en');
      expect(stateOf(container).saving, isTrue);
      await accepting;

      expect(stateOf(container).saving, isFalse);
      expect(stateOf(container).goalAgentId, 'goal-1');
      expect(stateOf(container).failure, isNull);
      verify(
        () => service.accept(
          sessionId: any(named: 'sessionId'),
          proposal: changed,
          languageCode: 'en',
        ),
      ).called(1);

      // A goal that is made is not made twice.
      await controllerOf(container).accept('en');
      verifyNever(
        () => service.accept(
          sessionId: any(named: 'sessionId'),
          proposal: any(named: 'proposal'),
          languageCode: any(named: 'languageCode'),
        ),
      );
    });

    test('a write that throws leaves the proposal up to try again, and the '
        'second try finishes the same session', () async {
      var calls = 0;
      when(
        () => service.accept(
          sessionId: any(named: 'sessionId'),
          proposal: any(named: 'proposal'),
          languageCode: any(named: 'languageCode'),
        ),
      ).thenAnswer((_) async {
        if (calls++ == 0) throw StateError('disk full');
        return 'goal-1';
      });
      final container = makeContainer();
      await answerAll(container);

      await controllerOf(container).accept('en');
      expect(stateOf(container).failure, GoalSetupFailure.save);
      expect(stateOf(container).proposal, _proposal);
      expect(stateOf(container).goalAgentId, isNull);
      expect(stateOf(container).saving, isFalse);

      // Parts of it may be written by now, so it can no longer be changed.
      controllerOf(
        container,
      ).edit(_proposal.copyWith(title: 'Dive with the chicks'));
      expect(stateOf(container).proposal, _proposal);
      expect(stateOf(container).failure, GoalSetupFailure.save);

      await controllerOf(container).retry('en');
      expect(stateOf(container).goalAgentId, 'goal-1');
      expect(stateOf(container).failure, isNull);
      // Trying again wrote the goal again, never asked the model again.
      expect(asked, hasLength(1));
      final sessions = verify(
        () => service.accept(
          sessionId: captureAny(named: 'sessionId'),
          proposal: any(named: 'proposal'),
          languageCode: any(named: 'languageCode'),
        ),
      ).captured;
      expect(sessions, hasLength(2));
      expect(sessions.first, sessions.last);
    });

    test('without a journal stack the save fails in place', () async {
      final container = makeContainer(journalStack: false);
      await answerAll(container);

      await controllerOf(container).accept('en');

      expect(stateOf(container).failure, GoalSetupFailure.save);
      expect(stateOf(container).goalAgentId, isNull);
    });

    test('does nothing before there is a proposal', () async {
      final container = makeContainer();
      await controllerOf(container).accept('en');
      expect(stateOf(container).saving, isFalse);
      verifyZeroInteractions(service);
    });
  });

  test('a failure that arrives after the session was closed is still '
      'logged, and touches nothing', () async {
    final writing = Completer<GoalSetupProposal>();
    write = () => writing.future;
    final saving = Completer<String>();
    when(
      () => service.accept(
        sessionId: any(named: 'sessionId'),
        proposal: any(named: 'proposal'),
        languageCode: any(named: 'languageCode'),
      ),
    ).thenAnswer((_) => saving.future);

    // Closed while the proposal is being written.
    final first = makeContainer();
    final answering = answerAll(first);
    await pumpEventQueue();
    first.dispose();
    writing.completeError(StateError('offline'));
    await answering;
    await pumpEventQueue();

    // Closed while the goal is being saved.
    write = () async => _proposal;
    final second = makeContainer();
    await answerAll(second);
    final accepting = controllerOf(second).accept('en');
    second.dispose();
    saving.completeError(StateError('disk full'));
    await accepting;

    verify(
      () => logger.error(
        any(),
        any(),
        stackTrace: any(named: 'stackTrace', that: isNotNull),
        subDomain: 'GoalSetup',
        message: any(named: 'message'),
      ),
    ).called(2);
  });

  group('the writer', () {
    test('refuses to guess a model: without a default profile it says no '
        'model is set up', () async {
      final resolver = MockProfileResolver();
      when(resolver.resolveDefaultProfile).thenAnswer((_) async => null);
      final container = ProviderContainer(
        overrides: [profileResolverProvider.overrideWithValue(resolver)],
      );
      addTearDown(container.dispose);

      await expectLater(
        container.read(goalSetupWriterProvider)(
          _said,
          'en',
        ),
        throwsA(isA<GoalSetupNoModelException>()),
      );
      expect(await container.read(goalSetupProfileProvider.future), isNull);
    });

    test(
      'asks the default profile for the proposal and for each question',
      () async {
        final resolver = MockProfileResolver();
        final inference = MockCloudInferenceRepository();
        final profile = ResolvedProfile(
          thinkingModelId: 'deepseek-v4.1-flash-1017',
          thinkingProvider: testInferenceProvider(
            name: 'Melious',
            inferenceProviderType: InferenceProviderType.melious,
          ),
        );
        when(resolver.resolveDefaultProfile).thenAnswer((_) async => profile);
        final sent = stubGoalSetupToolCall(inference, goalSetupToolName, {
          'goal_title': 'Teach the chicks to dive',
          'next_step': 'Take them to the shallow pool',
        });
        final container = ProviderContainer(
          overrides: [
            profileResolverProvider.overrideWithValue(resolver),
            cloudInferenceRepositoryProvider.overrideWithValue(inference),
          ],
        );
        addTearDown(container.dispose);

        final proposal = await container.read(goalSetupWriterProvider)(
          _said,
          'en',
        );

        expect(proposal.title, 'Teach the chicks to dive');
        expect(proposal.nextStep, 'Take them to the shallow pool');
        expect(proposal.habits, isEmpty);
        expect(await container.read(goalSetupProfileProvider.future), profile);
        expect(sent.single.prompt, contains('Teach the chicks'));

        stubGoalSetupToolCall(inference, goalSetupQuestionToolName, {
          'enough': false,
          'question': 'How often?',
        });
        expect(
          await container.read(goalSetupAskerProvider)(_said, 'en'),
          'How often?',
        );
      },
    );
  });

  test('with the journal stack the accept service writes through it', () async {
    final agents = MockAgentService();
    final goals = MockGoalRepository();
    final goalTasks = MockGoalTaskRepository();
    final agentId = GoalSetupService.goalIdOf('session-1');
    when(
      () => agents.getAgent(agentId),
    ).thenAnswer((_) async => makeTestIdentity(agentId: agentId));
    when(() => goals.goalIdForAgent(agentId)).thenReturn('goal-row');
    when(() => goals.charterEntries(agentId)).thenAnswer((_) async => []);
    when(
      () => goals.getGoalForAgent(agentId),
    ).thenAnswer((_) async => goalTestEntry('goal-row'));
    final container = ProviderContainer(
      overrides: [
        goalRepositoryProvider.overrideWithValue(goals),
        goalMirrorServiceProvider.overrideWithValue(MockGoalMirrorService()),
        goalNextStepServiceProvider.overrideWithValue(
          MockGoalNextStepService(),
        ),
        goalPromiseServiceProvider.overrideWithValue(MockGoalPromiseService()),
        agentServiceProvider.overrideWithValue(agents),
        goalAgentServiceProvider.overrideWithValue(MockGoalAgentService()),
        goalTaskRepositoryProvider.overrideWithValue(goalTasks),
        goalHabitProposalServiceProvider.overrideWithValue(
          MockGoalHabitProposalService(),
        ),
        agentKnowledgeServiceProvider.overrideWithValue(
          MockAgentKnowledgeService(),
        ),
      ],
    );
    addTearDown(container.dispose);

    // A goal that is already there, with nothing left to attach.
    final written = await container
        .read(goalSetupServiceProvider)!
        .accept(
          sessionId: 'session-1',
          proposal: const GoalSetupProposal(title: 'Teach the chicks to dive'),
          languageCode: 'en',
        );

    expect(written, agentId);
    verify(() => agents.getAgent(agentId)).called(1);
    verifyNever(() => goalTasks.tasksOf(any()));
  });

  test('the accept service needs the journal stack', () {
    final container = ProviderContainer(
      overrides: [goalRepositoryProvider.overrideWithValue(null)],
    );
    addTearDown(container.dispose);
    expect(container.read(goalSetupServiceProvider), isNull);
  });
}
