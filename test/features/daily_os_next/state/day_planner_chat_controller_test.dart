import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/spoken_take.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_planner_chat_service.dart';
import 'package:lotti/features/daily_os_next/agents/state/day_agent_providers.dart'
    show dayPlannerChatServiceProvider;
import 'package:lotti/features/daily_os_next/services/day_recap_keeper.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_planner_chat_controller.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_prompt_providers.dart';
import 'package:lotti/providers/service_providers.dart'
    show domainLoggerProvider;
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  final day = DateTime(2026, 6, 8);
  late MockDayPlannerChatService service;
  late MockEveningPlanPrompts prompts;
  late ProviderContainer container;

  DayPlannerChatController controller() =>
      container.read(dayPlannerChatControllerProvider(day).notifier);
  DayPlannerChatState state() =>
      container.read(dayPlannerChatControllerProvider(day));

  late MockDayRecapKeeper recaps;
  late RecordingDayAgent agent;
  late MockDomainLogger logger;
  List<String>? settledWhenSent;

  setUp(() {
    service = MockDayPlannerChatService();
    prompts = MockEveningPlanPrompts();
    recaps = MockDayRecapKeeper();
    agent = RecordingDayAgent();
    logger = MockDomainLogger();
    when(() => prompts.onDayPlanned(any())).thenAnswer((_) async {});
    container =
        ProviderContainer(
            overrides: [
              dayPlannerChatServiceProvider.overrideWithValue(service),
              dayAgentProvider.overrideWithValue(agent),
              dayRecapKeeperProvider.overrideWithValue(recaps),
              eveningPlanPromptsProvider.overrideWithValue(prompts),
              domainLoggerProvider.overrideWithValue(logger),
            ],
          )
          // Keep the family alive between reads.
          ..listen(dayPlannerChatControllerProvider(day), (_, _) {});
  });

  tearDown(() => container.dispose());

  group("an answer to the planner's offer of a goal", () {
    test('is kept for the day before the words are sent; "not today" sends '
        'nothing', () async {
      when(
        () => service.send(
          day: day,
          text: any(named: 'text'),
        ),
      ).thenAnswer((_) async => settledWhenSent = [...agent.settledGoals]);
      controller().updateDraft('Half a thought');

      await controller().answerGoalOffer('goal-1');
      expect(agent.settledGoals, ['goal-1']);
      verifyNever(
        () => service.send(
          day: day,
          text: any(named: 'text'),
        ),
      );

      await controller().answerGoalOffer('goal-2', words: 'Add the stretch');
      verify(() => service.send(day: day, text: 'Add the stretch')).called(1);
      expect(settledWhenSent, ['goal-1', 'goal-2']);
      expect(state().draft, 'Half a thought');
    });

    test('is sent even when it could not be kept', () async {
      agent.settleError = StateError('no plan');
      when(
        () => service.send(
          day: day,
          text: any(named: 'text'),
        ),
      ).thenAnswer((_) async {});
      await controller().answerGoalOffer('goal-1', words: 'Add the stretch');
      verify(() => service.send(day: day, text: 'Add the stretch')).called(1);
      expect(state().failedMessage, isNull);

      await expectLater(
        controller().answerGoalOffer('goal-1'),
        throwsStateError,
      );
    });

    test('holds the composer from the tap on, so no other turn takes its '
        'place', () async {
      when(
        () => service.send(
          day: day,
          text: any(named: 'text'),
        ),
      ).thenAnswer((_) async {});
      controller().updateDraft('Half a thought');

      final answered = controller().answerGoalOffer(
        'goal-1',
        words: 'Add the stretch',
      );
      expect(state().isSending, isTrue);
      await controller().send();
      await answered;

      verify(() => service.send(day: day, text: 'Add the stretch')).called(1);
      verifyNever(() => service.send(day: day, text: 'Half a thought'));
      expect(state().draft, 'Half a thought');
    });
  });

  group('what was dictated into the box', () {
    final agentId = perDayAgentIdForDate(day);
    SpokenTake take(String words) => SpokenTake(
      filePath: '/tmp/$words.m4a',
      transcript: words,
      startedAt: day,
      duration: const Duration(seconds: 5),
    );
    final first = take('The ice held.');
    final second = take('Then soup.');

    test('goes with the turn it is sent in, and what the planner did not keep '
        'goes once it has answered', () async {
      when(
        () => service.send(
          day: day,
          text: any(named: 'text'),
        ),
      ).thenAnswer((_) async {});
      controller()
        ..addTake(first)
        ..addTake(second)
        ..updateDraft('The ice held. Then soup.');
      verifyNever(() => recaps.hold(any(), any()));
      await controller().send();

      verifyInOrder([
        () => recaps.letGo(agentId),
        () => recaps.hold(agentId, [first, second]),
        () => service.send(day: day, text: 'The ice held. Then soup.'),
        () => recaps.letGo(agentId),
      ]);

      // The next turn has none of it.
      controller().updateDraft('Thanks');
      await controller().send();
      verify(() => recaps.hold(agentId, [])).called(1);
    });

    test('stays with its own turn: no other is sent while one is being '
        'answered, whatever is typed meanwhile', () async {
      final answer = Completer<void>();
      when(
        () => service.send(
          day: day,
          text: any(named: 'text'),
        ),
      ).thenAnswer((_) => answer.future);
      controller().updateDraft('The ice held.');
      final turn = controller().send();
      controller()
        ..addTake(second)
        ..updateDraft('Then soup.');
      expect(state().isSending, isTrue);
      await controller().send();
      verifyNever(() => service.send(day: day, text: 'Then soup.'));

      answer.complete();
      await turn;
      expect(state().isSending, isFalse);
      expect(state().draft, 'Then soup.');
    });

    test('waits for Retry when the turn failed', () async {
      when(
        () => service.send(
          day: day,
          text: any(named: 'text'),
        ),
      ).thenThrow(const DayChatTurnException('offline'));
      controller()
        ..addTake(first)
        ..updateDraft('The ice held.');
      await controller().send();
      verify(() => recaps.letGo(agentId)).called(1);

      when(
        () => service.send(
          day: day,
          text: any(named: 'text'),
        ),
      ).thenAnswer((_) async {});
      await controller().retry();
      verify(() => recaps.letGo(agentId)).called(1);
      verifyNever(() => recaps.discard(any()));
    });

    test(
      'goes when another message takes the place of the turn that failed',
      () async {
        when(
          () => service.send(
            day: day,
            text: any(named: 'text'),
          ),
        ).thenThrow(const DayChatTurnException('offline'));
        controller()
          ..addTake(first)
          ..updateDraft('The ice held.');
        await controller().send();
        clearInteractions(recaps);

        controller()
          ..addTake(second)
          ..updateDraft('Then soup.');
        await controller().send();
        verifyInOrder([
          () => recaps.letGo(agentId),
          () => recaps.hold(agentId, [second]),
        ]);
      },
    );

    test('is deleted when the box is cleared', () {
      controller()
        ..addTake(first)
        ..updateDraft('The ice held')
        ..updateDraft('');
      verify(() => recaps.discard([first])).called(1);
    });

    test('stays with the draft when a tapped reply is sent instead', () async {
      when(
        () => service.send(
          day: day,
          text: any(named: 'text'),
        ),
      ).thenAnswer((_) async {});
      controller()
        ..addTake(first)
        ..updateDraft('The ice held.');
      await controller().sendText('Yes');
      verifyNever(() => recaps.hold(any(), any()));

      await controller().send();
      verify(() => recaps.hold(agentId, [first])).called(1);
    });
  });

  test('sending the draft empties the box at once, while the planner still '
      'answers, and tells the planning prompts the day may now be planned '
      'once it has', () async {
    final answered = Completer<void>();
    when(
      () => service.send(day: day, text: 'Plan the launch'),
    ).thenAnswer((_) => answered.future);

    controller().updateDraft('  Plan the launch ');
    final sending = controller().send();
    expect(state().isSending, isTrue);
    expect(state().draft, isEmpty);
    verify(() => service.send(day: day, text: 'Plan the launch')).called(1);

    answered.complete();
    await sending;

    expect(state().isSending, isFalse);
    expect(state().draft, isEmpty);
    expect(state().failedMessage, isNull);
    verify(() => prompts.onDayPlanned(day)).called(1);
  });

  test(
    'blank words and a second send while one is under way do nothing',
    () async {
      final answered = Completer<void>();
      when(
        () => service.send(
          day: day,
          text: any(named: 'text'),
        ),
      ).thenAnswer((_) => answered.future);

      await controller().sendText('   ');
      verifyNever(
        () => service.send(
          day: day,
          text: any(named: 'text'),
        ),
      );

      final first = controller().sendText('One');
      await controller().sendText('Two');
      answered.complete();
      await first;

      verify(() => service.send(day: day, text: 'One')).called(1);
      verifyNever(() => service.send(day: day, text: 'Two'));
    },
  );

  test('an unanswered stored turn stays out of the box — the thread shows '
      'it — and is remembered; Retry answers that turn instead of storing '
      'it again', () async {
    when(() => service.send(day: day, text: 'Move lunch')).thenThrow(
      const DayChatTurnException('timeout', messageId: 'msg-1', cause: 'x'),
    );
    when(() => service.chatAgentIdFor(day)).thenAnswer((_) async => 'agent');
    when(
      () => service.answer(day: day, agentId: 'agent', messageId: 'msg-1'),
    ).thenAnswer((_) async {});

    controller().updateDraft('Move lunch');
    await controller().send();

    expect(state().failedMessage, 'Move lunch');
    expect(state().failedMessageId, 'msg-1');
    expect(state().failureCause, 'x');
    expect(state().draft, isEmpty);
    verifyNever(() => prompts.onDayPlanned(any()));

    await controller().retry();

    verify(
      () => service.answer(day: day, agentId: 'agent', messageId: 'msg-1'),
    ).called(1);
    verify(() => service.send(day: day, text: 'Move lunch')).called(1);
    expect(state().failedMessage, isNull);
    verify(() => prompts.onDayPlanned(day)).called(1);
  });

  test(
    'a failed turn keeps what it failed on, and logs only its type',
    () async {
      const words = 'Walk the penguins at five';
      for (final (thrown, cause) in <(Object, Object)>[
        (const FormatException(words), isA<FormatException>()),
        (
          const DayChatTurnException(words, cause: FormatException(words)),
          isA<FormatException>(),
        ),
      ]) {
        when(() => service.send(day: day, text: words)).thenThrow(thrown);

        await controller().sendText(words);

        expect(state().failureCause, cause);
      }
      final logged = verify(
        () => logger.log(
          any(),
          captureAny(),
          subDomain: any(named: 'subDomain'),
        ),
      ).captured;
      expect(logged, List.filled(2, 'day chat turn failed: FormatException'));
    },
  );

  test('a turn that was never stored is sent again on Retry', () async {
    var calls = 0;
    when(() => service.send(day: day, text: 'Walk at five')).thenAnswer((
      _,
    ) async {
      if (calls++ == 0) throw StateError('offline');
    });

    controller().updateDraft('Walk at five');
    await controller().send();
    expect(state().failedMessage, 'Walk at five');
    expect(state().failedMessageId, isNull);
    // Never stored, so not in the thread: the words come back to the box.
    expect(state().draft, 'Walk at five');

    await controller().retry();

    expect(calls, 2);
    expect(state().failedMessage, isNull);
  });

  test('a tapped reply leaves other words in the box alone', () async {
    final answered = Completer<void>();
    when(
      () => service.send(day: day, text: 'Plan my day'),
    ).thenAnswer((_) => answered.future);

    controller().updateDraft('Call Sam');
    final sending = controller().sendText('Plan my day');
    expect(state().draft, 'Call Sam');
    answered.complete();
    await sending;
    expect(state().isSending, isFalse);
    expect(state().draft, 'Call Sam');
  });

  test('a turn that comes back to the box leaves it again when Retry sends '
      'it, and stays out once Retry stored it', () async {
    when(
      () => service.send(day: day, text: 'Walk at five'),
    ).thenThrow(StateError('offline'));
    await controller().sendText('Walk at five');
    expect(state().draft, 'Walk at five');

    when(() => service.send(day: day, text: 'Walk at five')).thenThrow(
      const DayChatTurnException('timeout', messageId: 'msg-2'),
    );
    final retrying = controller().retry();
    expect(state().draft, isEmpty);
    await retrying;

    expect(state().failedMessageId, 'msg-2');
    // Stored now, so shown in the thread: not in the box as well.
    expect(state().draft, isEmpty);
  });

  test('Retry without a failed turn does nothing', () async {
    await controller().retry();
    verifyZeroInteractions(service);
  });

  test('a failing planning-prompts update does not fail the turn', () async {
    when(() => prompts.onDayPlanned(any())).thenAnswer(
      (_) async => throw StateError('db'),
    );
    when(
      () => service.send(day: day, text: 'Plan'),
    ).thenAnswer((_) async {});

    await controller().sendText('Plan');

    expect(state().failedMessage, isNull);
    expect(state().isSending, isFalse);
  });

  test('the chat is neither opened nor closed until the user does one, '
      'then opens and closes', () {
    final open = container.read(dayPlannerChatOpenProvider.notifier);
    expect(container.read(dayPlannerChatOpenProvider), isNull);
    open.open();
    expect(container.read(dayPlannerChatOpenProvider), isTrue);
    open.close();
    expect(container.read(dayPlannerChatOpenProvider), isFalse);
  });
}
