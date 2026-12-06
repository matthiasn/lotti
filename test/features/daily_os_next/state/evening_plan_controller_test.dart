import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_session.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_thread.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_turn.dart';
import 'package:lotti/features/daily_os_next/services/evening_plan_service.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_controller.dart';
import 'package:lotti/features/daily_os_next/state/evening_plan_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

final _day = DateTime(2024, 3, 16);
final _confirmedAt = DateTime(2024, 3, 15, 21, 5);

const _tax = EveningPlanItem(id: 'tax', title: 'Tax return');
const _dentist = EveningPlanItem(id: 'dentist', title: 'Call the dentist');

EveningPlanEntity _entity(EveningPlanData data) =>
    AgentDomainEntity.eveningPlan(
      id: eveningPlanEntityId(dayAgentIdForDate(_day)),
      agentId: dailyOsPlannerAgentId,
      dayId: dayAgentIdForDate(_day),
      data: data,
      createdAt: _confirmedAt,
      updatedAt: _confirmedAt,
      vectorClock: null,
    ) as EveningPlanEntity;

void main() {
  setUpAll(registerAllFallbackValues);

  late MockEveningPlanService service;
  late MockEveningPlanPrompts prompts;
  late MockDomainLogger logger;
  late EveningPlanData opened;
  late List<EveningPlanData> saved;
  late List<EveningPlanData> confirmed;

  setUp(() {
    service = MockEveningPlanService();
    prompts = MockEveningPlanPrompts();
    logger = MockDomainLogger();
    saved = [];
    confirmed = [];
    opened = EveningPlanData(
      planDate: _day,
      sessionId: 'session-1',
      freeMinutes: 240,
      candidates: const [_tax, _dentist],
      carryOvers: const [EveningCarryOver(id: 'left', title: 'Old report')],
    );
    when(() => service.open(any())).thenAnswer(
      (_) async => (plan: opened, context: const EveningPlanContext()),
    );
    when(() => service.save(any())).thenAnswer((invocation) async {
      final plan = invocation.positionalArguments.single as EveningPlanData;
      saved.add(plan);
      return _entity(plan);
    });
    when(() => service.confirm(any())).thenAnswer((invocation) async {
      final plan = invocation.positionalArguments.single as EveningPlanData;
      confirmed.add(plan);
      return plan.copyWith(confirmedAt: _confirmedAt);
    });
    when(() => prompts.onDraftLeft(any())).thenAnswer((_) async {});
  });

  ProviderContainer world() {
    final container = ProviderContainer(
      overrides: [
        eveningPlanServiceProvider.overrideWithValue(service),
        eveningPlanPromptsProvider.overrideWithValue(prompts),
        domainLoggerProvider.overrideWithValue(logger),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  final provider = eveningPlanControllerProvider(_day);

  /// A session that is open and stays so, as the page keeps it.
  Future<(ProviderContainer, EveningPlanController)> session() async {
    final container = world()..listen(provider, (_, _) {});
    await container.read(provider.future);
    return (container, container.read(provider.notifier));
  }

  EveningPlanChatState stateOf(ProviderContainer container) =>
      container.read(provider).requireValue;

  void stubAnswer(EveningPlanTurnResult Function(EveningPlanData plan) answer) {
    when(
      () => service.answer(
        plan: any(named: 'plan'),
        context: any(named: 'context'),
        text: any(named: 'text'),
      ),
    ).thenAnswer(
      (invocation) async =>
          answer(invocation.namedArguments[#plan] as EveningPlanData),
    );
  }

  test('opens the session of its plan day at the opener', () async {
    final (container, _) = await session();

    verify(() => service.open(_day)).called(1);
    expect(stateOf(container).plan, opened.askOpenCard());
    expect(stateOf(container).step, EveningPlanStep.opener);
    expect(saved, isEmpty);
  });

  test('every tap is stored at once as the draft', () async {
    final (container, controller) = await session();

    await controller.skipOpener();
    await controller.decideCarryOver('left', EveningCarryOverDecision.drop);
    await controller.chooseMustDo(_tax);

    expect(saved, hasLength(3));
    expect(saved.last, stateOf(container).plan);
    expect(saved.last.openerDone, isTrue);
    expect(
      saved.last.carryOvers.single.decision,
      EveningCarryOverDecision.drop,
    );
    expect(saved.last.mustDo, _tax);
    expect(confirmed, isEmpty);
    // The must-do has no estimate yet: that is the next card.
    expect(stateOf(container).step, EveningPlanStep.estimates);
  });

  test('a tap asks the next card itself, without the model', () async {
    final (container, controller) = await session();

    await controller.skipOpener();
    await controller.decideCarryOver('left', EveningCarryOverDecision.drop);
    await controller.chooseMustDo(_tax);

    final asked = [
      for (final turn in stateOf(container).plan.turns)
        if (turn.fromApp)
          for (final part in eveningPlanSurfaceParts(turn.surface))
            part['component'],
    ];
    expect(asked, [
      EveningPlanParts.opener,
      EveningPlanParts.leftovers,
      EveningPlanParts.dayShape,
      EveningPlanParts.mustDo,
      EveningPlanParts.estimate,
    ]);
    verifyNever(
      () => service.answer(
        plan: any(named: 'plan'),
        context: any(named: 'context'),
        text: any(named: 'text'),
      ),
    );
  });

  test('a tap that changes nothing stores nothing', () async {
    final (_, controller) = await session();

    await controller.chooseMustDo(_tax);
    await controller.chooseMustDo(_tax);
    await controller.setEstimate('no-such-item', 30);

    expect(saved, hasLength(1));
  });

  test('the cards fill the plan: own words, estimates, further items, the '
      'start and a removal', () async {
    final (container, controller) = await session();

    await controller.chooseOwnMustDo('  Write the offer ');
    final mustDo = stateOf(container).plan.mustDo!;
    expect(mustDo.title, 'Write the offer');

    await controller.setEstimate(mustDo.id, 60);
    final own = await controller.addCandidate(' Water the plants ');
    expect(own.title, 'Water the plants');
    expect(stateOf(container).plan.candidates, contains(own));

    await controller.chooseFurtherItems([_dentist, own]);
    await controller.setEstimate(_dentist.id, 15);
    await controller.setStart(cue: ' After coffee ', firstStep: ' Open it ');
    await controller.removeItem(own.id);

    final plan = stateOf(container).plan;
    expect(plan.items.map((item) => item.title), [
      'Write the offer',
      'Call the dentist',
    ]);
    expect(plan.mustDo!.estimateMinutes, 60);
    expect(plan.mustDo!.startCue, 'After coffee');
    expect(plan.mustDo!.firstStep, 'Open it');
    expect(plan.items.last.estimateMinutes, 15);
    expect(plan.furtherItemsDone, isTrue);
    expect(saved.last, plan);
  });

  test('a card opened again stays open while its leftovers are decided and '
      'closes on an answer or on Done', () async {
    final (container, controller) = await session();
    await controller.skipOpener();
    await controller.decideCarryOver('left', EveningCarryOverDecision.tomorrow);
    expect(stateOf(container).step, EveningPlanStep.mustDo);

    controller.reopen(EveningPlanStep.leftovers);
    expect(stateOf(container).step, EveningPlanStep.leftovers);
    await controller.decideCarryOver('left', EveningCarryOverDecision.drop);
    expect(stateOf(container).step, EveningPlanStep.leftovers);

    controller.closeReopened();
    expect(stateOf(container).step, EveningPlanStep.mustDo);

    await controller.chooseMustDo(_tax);
    controller.reopen(EveningPlanStep.mustDo);
    await controller.chooseMustDo(_dentist);
    expect(stateOf(container).reopened, isNull);
    expect(stateOf(container).plan.mustDo, _dentist);
  });

  test('confirming saves the plan through the service, and every later '
      'change is a new confirmed revision', () async {
    final (container, controller) = await session();
    await controller.chooseMustDo(_tax);
    saved.clear();

    await controller.confirm();

    expect(confirmed.single.mustDo, _tax);
    expect(stateOf(container).plan.confirmedAt, _confirmedAt);
    expect(stateOf(container).step, EveningPlanStep.done);

    await controller.setOutcome('tax', EveningPlanItemOutcome.done);

    expect(confirmed, hasLength(2));
    expect(confirmed.last.mustDo!.outcome, EveningPlanItemOutcome.done);
    expect(saved, isEmpty);
  });

  test('a saved plan opened again is edited in place and closes on Save '
      'alone', () async {
    opened = opened.copyWith(
      openerDone: true,
      furtherItemsDone: true,
      confirmedAt: _confirmedAt,
      items: const [_tax, _dentist],
    );
    final (container, controller) = await session();

    controller.reopen(EveningPlanStep.confirm);
    await controller.removeItem('dentist');
    await controller.setEstimate('tax', 60);

    // Each change is a revision already, and the card is still open.
    expect(confirmed, hasLength(2));
    expect(stateOf(container).reopened, EveningPlanStep.confirm);

    await controller.confirm();
    expect(stateOf(container).reopened, isNull);
    expect(stateOf(container).step, EveningPlanStep.done);

    // Its leftovers card stays open across a decision too.
    controller.reopen(EveningPlanStep.leftovers);
    await controller.decideCarryOver('left', EveningCarryOverDecision.drop);
    expect(stateOf(container).reopened, EveningPlanStep.leftovers);
  });

  group('a spoken or typed answer', () {
    test('goes to the model once and what it fills is stored', () async {
      final (container, controller) = await session();
      stubAnswer(
        (plan) => EveningPlanTurnResult(
          plan: plan.copyWith(openerDone: true, items: const [_tax]),
        ),
      );

      expect(await controller.say('The tax return has to happen'), isTrue);

      verify(
        () => service.answer(
          plan: opened.askOpenCard(),
          context: any(named: 'context'),
          text: 'The tax return has to happen',
        ),
      ).called(1);
      expect(stateOf(container).plan.mustDo, _tax);
      expect(stateOf(container).thinking, isFalse);
      expect(saved.single.mustDo, _tax);
    });

    test(
      'is not taken while empty or while another is with the model',
      () async {
        final (container, controller) = await session();
        final answer = Completer<EveningPlanTurnResult>();
        when(
          () => service.answer(
            plan: any(named: 'plan'),
            context: any(named: 'context'),
            text: any(named: 'text'),
          ),
        ).thenAnswer((_) => answer.future);

        expect(await controller.say('   '), isFalse);
        final first = controller.say('Tax return');
        expect(stateOf(container).thinking, isTrue);
        expect(await controller.say('And the dentist'), isFalse);

        answer.complete(EveningPlanTurnResult(plan: opened));
        expect(await first, isTrue);
        verify(
          () => service.answer(
            plan: any(named: 'plan'),
            context: any(named: 'context'),
            text: any(named: 'text'),
          ),
        ).called(1);
      },
    );

    test('a turn that leaves the open card out is followed by the app asking '
        'it', () async {
      final (container, controller) = await session();
      stubAnswer(
        (plan) => EveningPlanTurnResult(
          plan: plan
              .copyWith(openerDone: true, carryOvers: const [])
              .addTurn(
                step: EveningPlanStep.opener,
                text: 'Noted.',
                fromUser: false,
              ),
        ),
      );

      await controller.say('Busy day');

      final turns = stateOf(container).plan.turns;
      expect(turns[turns.length - 2].text, 'Noted.');
      expect(turns.last.fromApp, isTrue);
      expect(
        eveningPlanSurfaceParts(turns.last.surface).map((p) => p['component']),
        [EveningPlanParts.dayShape, EveningPlanParts.mustDo],
      );
      expect(saved.single, stateOf(container).plan);
    });

    test('"yes, save it" confirms and "stop for now" leaves a draft', () async {
      final (container, controller) = await session();
      stubAnswer(
        (plan) => EveningPlanTurnResult(
          plan: plan.copyWith(items: const [_tax]),
          confirm: true,
        ),
      );
      await controller.say('Yes, save it');
      expect(confirmed.single.mustDo, _tax);
      expect(stateOf(container).plan.isConfirmed, isTrue);
      expect(stateOf(container).stopped, isFalse);

      stubAnswer((plan) => EveningPlanTurnResult(plan: plan, stop: true));
      await controller.say('Stop for now');
      expect(stateOf(container).stopped, isTrue);
    });

    test('without a model the words stay with the caller and the cards go '
        'on working', () async {
      final (container, controller) = await session();
      when(
        () => service.answer(
          plan: any(named: 'plan'),
          context: any(named: 'context'),
          text: any(named: 'text'),
        ),
      ).thenThrow(const EveningPlanUnavailableException());

      expect(await controller.say('Tax return'), isFalse);

      expect(stateOf(container).failure, EveningPlanFailure.noModel);
      expect(stateOf(container).thinking, isFalse);
      expect(stateOf(container).plan, opened.askOpenCard());
      verifyNever(
        () => logger.error(
          any(),
          any(),
          stackTrace: any(named: 'stackTrace'),
          subDomain: any(named: 'subDomain'),
          message: any(named: 'message'),
        ),
      );

      // The next tap clears the notice.
      await controller.chooseMustDo(_tax);
      expect(stateOf(container).failure, isNull);
      expect(stateOf(container).plan.mustDo, _tax);
    });

    test('an unreadable answer is logged and changes nothing', () async {
      final (container, controller) = await session();
      when(
        () => service.answer(
          plan: any(named: 'plan'),
          context: any(named: 'context'),
          text: any(named: 'text'),
        ),
      ).thenThrow(const FormatException('no tool call'));

      expect(await controller.say('Tax return'), isFalse);

      expect(stateOf(container).failure, EveningPlanFailure.notUnderstood);
      expect(stateOf(container).plan, opened.askOpenCard());
      expect(saved, isEmpty);
      verify(
        () => logger.error(
          LogDomain.dailyOs,
          any(that: isA<FormatException>()),
          stackTrace: any(named: 'stackTrace'),
          subDomain: 'eveningPlan',
          message: 'planning turn failed',
        ),
      ).called(1);
    });

    test(
      'after the soft cap the session asks before another model call',
      () async {
        opened = opened.copyWith(
          turns: [
            for (var i = 0; i < eveningPlanTurnSoftCap; i++)
              EveningPlanTurn(
                step: 'opener',
                text: 'Answer $i',
                fromUser: true,
              ),
          ],
        );
        final (container, controller) = await session();
        stubAnswer((plan) => EveningPlanTurnResult(plan: plan));

        expect(await controller.say('One more thing'), isFalse);
        expect(stateOf(container).capReached, isTrue);
        verifyNever(
          () => service.answer(
            plan: any(named: 'plan'),
            context: any(named: 'context'),
            text: any(named: 'text'),
          ),
        );

        controller.continuePastCap();
        expect(stateOf(container).capReached, isFalse);
        expect(await controller.say('One more thing'), isTrue);
      },
    );
  });

  test('a tap made while an answer is on its way changes nothing: the '
      'answer was asked about the plan as it stood', () async {
    final answer = Completer<EveningPlanTurnResult>();
    when(
      () => service.answer(
        plan: any(named: 'plan'),
        context: any(named: 'context'),
        text: any(named: 'text'),
      ),
    ).thenAnswer((_) => answer.future);
    final (container, controller) = await session();
    final asked = stateOf(container).plan;

    final said = controller.say('The tax return, one hour');
    await controller.chooseMustDo(_dentist);
    expect(stateOf(container).plan, asked);
    expect(saved, isEmpty);

    answer.complete(
      EveningPlanTurnResult(
        plan: asked.copyWith(openerDone: true).chooseMustDo(_tax),
      ),
    );
    expect(await said, isTrue);

    expect(stateOf(container).plan.mustDo, _tax);
    expect(saved.single.mustDo, _tax);
  });

  test('a tap made while the plan is being saved is a revision of the '
      'saved plan, never a draft over it', () async {
    opened = opened.copyWith(
      openerDone: true,
      furtherItemsDone: true,
      carryOvers: const [],
      items: [
        _tax.copyWith(
          estimateMinutes: 60,
          startCue: 'After coffee',
          firstStep: 'Open the folder',
        ),
        _dentist.copyWith(estimateMinutes: 30),
      ],
    );
    final saving = Completer<void>();
    var confirms = 0;
    when(() => service.confirm(any())).thenAnswer((invocation) async {
      final plan = invocation.positionalArguments.single as EveningPlanData;
      if (++confirms == 1) await saving.future;
      confirmed.add(plan);
      return plan.copyWith(confirmedAt: _confirmedAt);
    });
    final (container, controller) = await session();

    final first = controller.confirm();
    final edit = controller.setEstimate(_dentist.id, 120);
    saving.complete();
    await Future.wait([first, edit]);

    expect(saved, isEmpty);
    expect(confirmed, hasLength(2));
    expect(confirmed.last.items.last.estimateMinutes, 120);
    final plan = stateOf(container).plan;
    expect(plan.isConfirmed, isTrue);
    expect(plan.items.last.estimateMinutes, 120);
  });

  test('a change that cannot be stored says so and is logged', () async {
    final (container, controller) = await session();
    when(() => service.save(any())).thenThrow(StateError('disk full'));

    await controller.chooseMustDo(_tax);

    expect(stateOf(container).failure, EveningPlanFailure.notSaved);
    // What the user chose stays on screen.
    expect(stateOf(container).plan.mustDo, _tax);
    verify(
      () => logger.error(
        LogDomain.dailyOs,
        any(that: isA<StateError>()),
        stackTrace: any(named: 'stackTrace'),
        subDomain: 'eveningPlan',
        message: 'storing the plan failed',
      ),
    ).called(1);
  });

  test(
    'writes land in the order they were made, however slow the first',
    () async {
      final (_, controller) = await session();
      final firstWrite = Completer<void>();
      final order = <String?>[];
      var writes = 0;
      when(() => service.save(any())).thenAnswer((invocation) async {
        final plan = invocation.positionalArguments.single as EveningPlanData;
        // Only the first write is slow: unqueued, the second would overtake.
        if (++writes == 1) await firstWrite.future;
        order.add(plan.mustDo?.id);
        return _entity(plan);
      });

      final first = controller.chooseMustDo(_tax);
      final second = controller.chooseMustDo(_dentist);
      await pumpEventQueue();
      expect(order, isEmpty);
      firstWrite.complete();
      await Future.wait([first, second]);

      expect(order, ['tax', 'dentist']);
    },
  );

  group('leaving', () {
    test('a draft that was worked on is offered again', () async {
      final (container, controller) = await session();
      await controller.chooseMustDo(_tax);
      final left = stateOf(container).plan;

      container.dispose();

      verify(() => prompts.onDraftLeft(left)).called(1);
    });

    test('an offer that cannot be raised is logged; the draft is stored '
        'all the same', () async {
      when(
        () => prompts.onDraftLeft(any()),
      ).thenAnswer((_) async => throw StateError('banner store down'));
      final (container, controller) = await session();
      await controller.chooseMustDo(_tax);
      final left = stateOf(container).plan;

      container.dispose();
      await pumpEventQueue();

      verify(() => service.save(left)).called(1);
      verify(
        () => logger.error(
          LogDomain.dailyOs,
          any(that: isA<StateError>()),
          stackTrace: any(named: 'stackTrace'),
          subDomain: 'eveningPlan',
          message: 'offering the draft again failed',
        ),
      ).called(1);
    });

    test('a session nothing happened in leaves no offer behind', () async {
      final (container, _) = await session();

      container.dispose();

      verifyNever(() => prompts.onDraftLeft(any()));
    });
  });
}
