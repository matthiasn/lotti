import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_planner_chat_service.dart';
import 'package:lotti/features/daily_os_next/agents/state/day_agent_providers.dart'
    show dayPlannerChatServiceProvider;
import 'package:lotti/features/daily_os_next/state/day_planner_chat_controller.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_prompt_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';

void main() {
  final day = DateTime(2026, 6, 8);
  late MockDayPlannerChatService service;
  late MockEveningPlanPrompts prompts;
  late ProviderContainer container;

  DayPlannerChatController controller() =>
      container.read(dayPlannerChatControllerProvider(day).notifier);
  DayPlannerChatState state() =>
      container.read(dayPlannerChatControllerProvider(day));

  setUp(() {
    service = MockDayPlannerChatService();
    prompts = MockEveningPlanPrompts();
    when(() => prompts.onDayPlanned(any())).thenAnswer((_) async {});
    container =
        ProviderContainer(
            overrides: [
              dayPlannerChatServiceProvider.overrideWithValue(service),
              eveningPlanPromptsProvider.overrideWithValue(prompts),
            ],
          )
          // Keep the family alive between reads.
          ..listen(dayPlannerChatControllerProvider(day), (_, _) {});
  });

  tearDown(() => container.dispose());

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
