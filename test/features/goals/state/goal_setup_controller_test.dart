import 'dart:async';
import 'dart:convert';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/agents/knowledge/agent_knowledge_providers.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/goals/repository/goal_task_repository.dart';
import 'package:lotti/features/goals/service/goal_setup_service.dart';
import 'package:lotti/features/goals/service/goal_setup_writer.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_promise_providers.dart';
import 'package:lotti/features/goals/state/goal_setup_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../agents/test_data/ai_config_factories.dart';
import '../../agents/test_data/entity_factories.dart';
import '../helpers/goal_task_fixtures.dart';

const _proposal = GoalSetupProposal(
  title: 'Teach the chicks to dive',
  nextStep: 'Take them to the shallow pool',
);

void main() {
  late MockGoalSetupService service;
  late MockDomainLogger logger;

  /// What the writer was asked, and how it answers.
  late List<(GoalSetupAnswers, String)> asked;
  late Future<GoalSetupProposal> Function() write;

  setUpAll(() {
    registerAllFallbackValues();
    registerFallbackValue(_proposal);
  });

  setUp(() {
    service = MockGoalSetupService();
    logger = MockDomainLogger();
    asked = [];
    write = () async => _proposal;
    when(
      () => service.accept(
        sessionId: any(named: 'sessionId'),
        proposal: any(named: 'proposal'),
        statement: any(named: 'statement'),
        why: any(named: 'why'),
        languageCode: any(named: 'languageCode'),
      ),
    ).thenAnswer((_) async => 'goal-1');
  });

  ProviderContainer makeContainer({bool journalStack = true}) {
    final container = ProviderContainer(
      overrides: [
        goalSetupWriterProvider.overrideWithValue((answers, languageCode) {
          asked.add((answers, languageCode));
          return write();
        }),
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

  /// Answers all four questions; the last one with [hardDays].
  void answerAll(
    ProviderContainer container, {
    String hardDays = 'I take them to the sheltered bay',
  }) => controllerOf(container)
    ..answer('Teach the chicks to dive', languageCode: 'en')
    ..answer('Seeing them catch krill', languageCode: 'en')
    ..answer('The shallow pool on Saturday', languageCode: 'en')
    ..answer(hardDays, languageCode: 'de');

  test('a session opens on the first of four questions', () {
    final state = stateOf(makeContainer());
    expect(state.step, GoalSetupStep.want);
    expect(state.question, 0);
    expect(state.answers, ['', '', '', '']);
    expect(state.proposal, isNull);
  });

  test('each answer is saved trimmed and moves to the next question; an '
      'empty one stays on its question', () {
    final container = makeContainer();
    final controller = controllerOf(container)
      ..answer('   ', languageCode: 'en');
    expect(stateOf(container).step, GoalSetupStep.want);

    controller.answer('  Teach the chicks to dive ', languageCode: 'en');
    expect(stateOf(container).step, GoalSetupStep.best);
    expect(stateOf(container).answers.first, 'Teach the chicks to dive');

    controller
      ..answer('', languageCode: 'en')
      ..answer('Seeing them catch krill', languageCode: 'en');
    expect(stateOf(container).step, GoalSetupStep.firstStep);
    expect(stateOf(container).question, 2);
    expect(asked, isEmpty);
  });

  test('the last answer asks for the proposal with all four, in the '
      "user's language, and shows it", () async {
    final container = makeContainer();
    answerAll(container);

    expect(stateOf(container).step, GoalSetupStep.thinking);
    expect(stateOf(container).question, isNull);
    await pumpEventQueue();

    expect(asked.single, (
      (
        want: 'Teach the chicks to dive',
        best: 'Seeing them catch krill',
        firstStep: 'The shallow pool on Saturday',
        hardDays: 'I take them to the sheltered bay',
      ),
      'de',
    ));
    expect(stateOf(container).step, GoalSetupStep.proposal);
    expect(stateOf(container).proposal, _proposal);
    expect(stateOf(container).failure, isNull);
  });

  test('the last question may be skipped: the proposal is asked for '
      'without it', () async {
    final container = makeContainer();
    answerAll(container, hardDays: '');
    await pumpEventQueue();

    expect(asked.single.$1.hardDays, isEmpty);
    expect(stateOf(container).step, GoalSetupStep.proposal);
  });

  group('back', () {
    test('returns to the question before, its answer still held, and stops '
        'at the first', () {
      final container = makeContainer();
      final controller = controllerOf(container)
        ..answer('Teach the chicks to dive', languageCode: 'en')
        ..back();
      expect(stateOf(container).step, GoalSetupStep.want);
      expect(stateOf(container).answers.first, 'Teach the chicks to dive');

      controller.back();
      expect(stateOf(container).step, GoalSetupStep.want);
    });

    test('from the proposal it reopens the last question', () async {
      final container = makeContainer();
      answerAll(container);
      await pumpEventQueue();

      controllerOf(container).back();
      expect(stateOf(container).step, GoalSetupStep.hardDays);
      expect(stateOf(container).proposal, isNull);
      expect(stateOf(container).answers[3], 'I take them to the sheltered bay');
    });

    test('a proposal that arrives after going back is dropped', () async {
      final pending = Completer<GoalSetupProposal>();
      write = () => pending.future;
      final container = makeContainer();
      answerAll(container);
      controllerOf(container).back();

      pending.complete(_proposal);
      await pumpEventQueue();

      expect(stateOf(container).step, GoalSetupStep.hardDays);
      expect(stateOf(container).proposal, isNull);
    });
  });

  group('a failed proposal', () {
    test('without a model says so, and is not logged as an error', () async {
      write = () async => throw const GoalSetupNoModelException();
      final container = makeContainer();
      answerAll(container);
      await pumpEventQueue();

      expect(stateOf(container).step, GoalSetupStep.failed);
      expect(stateOf(container).failure, GoalSetupFailure.noModel);
      verifyZeroInteractions(logger);
    });

    test('that throws keeps the answers, is logged, and can be tried '
        'again', () async {
      write = () async => throw const GoalSetupException('no goal title');
      final container = makeContainer();
      answerAll(container);
      await pumpEventQueue();

      expect(stateOf(container).step, GoalSetupStep.failed);
      expect(stateOf(container).failure, GoalSetupFailure.proposal);
      expect(stateOf(container).answers.first, 'Teach the chicks to dive');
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

        async.elapse(goalSetupThinkingLimit - const Duration(seconds: 1));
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

    answerAll(container);
    await pumpEventQueue();
    controllerOf(container).edit(changed);

    expect(stateOf(container).proposal?.title, 'Dive with the chicks');
    expect(stateOf(container).step, GoalSetupStep.proposal);
  });

  group('accept', () {
    test('writes the proposal as it stands with what the user said, and '
        'names the goal it made', () async {
      final container = makeContainer();
      answerAll(container);
      await pumpEventQueue();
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
          statement: 'Teach the chicks to dive',
          why: 'Seeing them catch krill',
          languageCode: 'en',
        ),
      ).called(1);

      // A goal that is made is not made twice.
      await controllerOf(container).accept('en');
      verifyNever(
        () => service.accept(
          sessionId: any(named: 'sessionId'),
          proposal: any(named: 'proposal'),
          statement: any(named: 'statement'),
          why: any(named: 'why'),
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
          statement: any(named: 'statement'),
          why: any(named: 'why'),
          languageCode: any(named: 'languageCode'),
        ),
      ).thenAnswer((_) async {
        if (calls++ == 0) throw StateError('disk full');
        return 'goal-1';
      });
      final container = makeContainer();
      answerAll(container);
      await pumpEventQueue();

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
          statement: any(named: 'statement'),
          why: any(named: 'why'),
          languageCode: any(named: 'languageCode'),
        ),
      ).captured;
      expect(sessions, hasLength(2));
      expect(sessions.first, sessions.last);
    });

    test('without a journal stack the save fails in place', () async {
      final container = makeContainer(journalStack: false);
      answerAll(container);
      await pumpEventQueue();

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
        statement: any(named: 'statement'),
        why: any(named: 'why'),
        languageCode: any(named: 'languageCode'),
      ),
    ).thenAnswer((_) => saving.future);

    // Closed while the proposal is being written.
    final first = makeContainer();
    answerAll(first);
    first.dispose();
    writing.completeError(StateError('offline'));
    await pumpEventQueue();

    // Closed while the goal is being saved.
    write = () async => _proposal;
    final second = makeContainer();
    answerAll(second);
    await pumpEventQueue();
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
          (want: 'a', best: 'b', firstStep: 'c', hardDays: 'd'),
          'en',
        ),
        throwsA(isA<GoalSetupNoModelException>()),
      );
      expect(await container.read(goalSetupProfileProvider.future), isNull);
    });

    test('asks the default profile for the proposal', () async {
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
      when(
        () => inference.generate(
          any(),
          model: any(named: 'model'),
          temperature: any(named: 'temperature'),
          baseUrl: any(named: 'baseUrl'),
          apiKey: any(named: 'apiKey'),
          systemMessage: any(named: 'systemMessage'),
          maxCompletionTokens: any(named: 'maxCompletionTokens'),
          provider: any(named: 'provider'),
          tools: any(named: 'tools'),
          toolChoice: any(named: 'toolChoice'),
          geminiThinkingMode: any(named: 'geminiThinkingMode'),
          reasoningEffort: any(named: 'reasoningEffort'),
          impactCollector: any(named: 'impactCollector'),
        ),
      ).thenAnswer(
        (_) => Stream.value(
          ChatStreamEvent(
            id: 'chunk',
            object: 'chat.completion.chunk',
            created: 0,
            choices: [
              ChatStreamChoice(
                index: 0,
                delta: ChatDelta(
                  toolCalls: [
                    ToolCallDelta(
                      index: 0,
                      id: 'call-1',
                      type: 'function',
                      function: FunctionCallDelta(
                        name: goalSetupToolName,
                        arguments: jsonEncode({
                          'goal_title': 'Teach the chicks to dive',
                          'next_step': 'Take them to the shallow pool',
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
      final container = ProviderContainer(
        overrides: [
          profileResolverProvider.overrideWithValue(resolver),
          cloudInferenceRepositoryProvider.overrideWithValue(inference),
        ],
      );
      addTearDown(container.dispose);

      final proposal = await container.read(goalSetupWriterProvider)(
        (want: 'a', best: 'b', firstStep: 'c', hardDays: 'd'),
        'en',
      );

      expect(proposal.title, 'Teach the chicks to dive');
      expect(proposal.nextStep, 'Take them to the shallow pool');
      expect(proposal.hasRoutine, isFalse);
      expect(await container.read(goalSetupProfileProvider.future), profile);
      verify(
        () => inference.generate(
          any(),
          model: 'deepseek-v4.1-flash-1017',
          temperature: any(named: 'temperature'),
          baseUrl: any(named: 'baseUrl'),
          apiKey: any(named: 'apiKey'),
          systemMessage: any(named: 'systemMessage'),
          maxCompletionTokens: any(named: 'maxCompletionTokens'),
          provider: any(named: 'provider'),
          tools: any(named: 'tools'),
          toolChoice: any(named: 'toolChoice'),
          geminiThinkingMode: any(named: 'geminiThinkingMode'),
          reasoningEffort: any(named: 'reasoningEffort'),
          impactCollector: any(named: 'impactCollector'),
        ),
      ).called(1);
    });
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
        journalDbProvider.overrideWithValue(MockJournalDb()),
        persistenceLogicProvider.overrideWithValue(MockPersistenceLogic()),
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
          statement: 'Teach the chicks to dive',
          why: '',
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
