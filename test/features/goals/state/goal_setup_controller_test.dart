import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/goals/service/goal_setup_writer.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_setup_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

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
          stackTrace: any(named: 'stackTrace'),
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

      final accepting = controllerOf(container).accept();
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
        ),
      ).called(1);

      // A goal that is made is not made twice.
      await controllerOf(container).accept();
      verifyNever(
        () => service.accept(
          sessionId: any(named: 'sessionId'),
          proposal: any(named: 'proposal'),
          statement: any(named: 'statement'),
          why: any(named: 'why'),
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
        ),
      ).thenAnswer((_) async {
        if (calls++ == 0) throw StateError('disk full');
        return 'goal-1';
      });
      final container = makeContainer();
      answerAll(container);
      await pumpEventQueue();

      await controllerOf(container).accept();
      expect(stateOf(container).failure, GoalSetupFailure.save);
      expect(stateOf(container).proposal, _proposal);
      expect(stateOf(container).goalAgentId, isNull);
      expect(stateOf(container).saving, isFalse);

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
        ),
      ).captured;
      expect(sessions, hasLength(2));
      expect(sessions.first, sessions.last);
    });

    test('without a journal stack the save fails in place', () async {
      final container = makeContainer(journalStack: false);
      answerAll(container);
      await pumpEventQueue();

      await controllerOf(container).accept();

      expect(stateOf(container).failure, GoalSetupFailure.save);
      expect(stateOf(container).goalAgentId, isNull);
    });

    test('does nothing before there is a proposal', () async {
      final container = makeContainer();
      await controllerOf(container).accept();
      expect(stateOf(container).saving, isFalse);
      verifyZeroInteractions(service);
    });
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
  });

  test('the accept service needs the journal stack', () {
    final container = ProviderContainer(
      overrides: [goalRepositoryProvider.overrideWithValue(null)],
    );
    addTearDown(container.dispose);
    expect(container.read(goalSetupServiceProvider), isNull);
  });
}
