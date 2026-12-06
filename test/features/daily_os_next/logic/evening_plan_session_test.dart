import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_session.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_thread.dart';

void main() {
  final planDate = DateTime(2024, 3, 16);
  final empty = EveningPlanData(planDate: planDate);

  const report = EveningPlanItem(id: 'report', title: 'Finish the report');
  const taxes = EveningPlanItem(id: 'taxes', title: 'Sort the tax papers');
  const call = EveningPlanItem(id: 'call', title: 'Call the plumber');

  EveningPlanItem estimated(EveningPlanItem item, int minutes) =>
      item.copyWith(estimateMinutes: minutes);

  EveningPlanItem started(EveningPlanItem item) => item.copyWith(
    estimateMinutes: 60,
    startCue: 'after breakfast',
    firstStep: 'open the draft',
  );

  group('eveningPlanStep', () {
    test('asks each step in order as the plan fills up', () {
      var plan = empty.copyWith(
        carryOvers: const [
          EveningCarryOver(id: 'old', title: 'Water the plants'),
        ],
      );
      expect(eveningPlanStep(plan), EveningPlanStep.opener);

      plan = plan.copyWith(openerDone: true);
      expect(eveningPlanStep(plan), EveningPlanStep.leftovers);

      plan = plan.decideCarryOver('old', EveningCarryOverDecision.drop);
      expect(eveningPlanStep(plan), EveningPlanStep.mustDo);

      plan = plan.chooseMustDo(report);
      expect(eveningPlanStep(plan), EveningPlanStep.estimates);
      expect(eveningPlanItemToEstimate(plan), report);

      plan = plan.updateItem(estimated(report, 60));
      expect(eveningPlanStep(plan), EveningPlanStep.furtherItems);

      plan = plan.chooseFurtherItems(const [taxes]);
      expect(eveningPlanStep(plan), EveningPlanStep.estimates);
      expect(eveningPlanItemToEstimate(plan), taxes);

      plan = plan.updateItem(estimated(taxes, 30));
      expect(eveningPlanStep(plan), EveningPlanStep.startCue);

      plan = plan.updateItem(started(report));
      expect(eveningPlanStep(plan), EveningPlanStep.confirm);

      plan = plan.copyWith(confirmedAt: DateTime(2024, 3, 15, 21));
      expect(eveningPlanStep(plan), EveningPlanStep.done);
    });

    test('skips every step the opener already answered', () {
      final plan = empty.copyWith(
        openerDone: true,
        furtherItemsDone: true,
        items: [started(report), estimated(taxes, 30)],
      );

      expect(eveningPlanStep(plan), EveningPlanStep.confirm);
    });

    test('a move without a picked day is still undecided', () {
      final undated = empty
          .copyWith(
            openerDone: true,
            carryOvers: const [
              EveningCarryOver(
                id: 'old',
                title: 'Water the plants',
                taskId: 'task-1',
              ),
            ],
          )
          .decideCarryOver('old', EveningCarryOverDecision.move);
      expect(eveningPlanStep(undated), EveningPlanStep.leftovers);

      final dated = undated.decideCarryOver(
        'old',
        EveningCarryOverDecision.move,
        movedTo: DateTime(2024, 3, 20),
      );
      expect(eveningPlanStep(dated), EveningPlanStep.mustDo);
      expect(dated.carryOvers.single.movedTo, DateTime(2024, 3, 20));
    });

    test('only a task is moved to a day: an item in own words stays as it '
        'was, and still takes tomorrow or a drop', () {
      final plan = empty.copyWith(
        openerDone: true,
        carryOvers: const [
          EveningCarryOver(id: 'own', title: 'Call the plumber'),
        ],
      );

      final moved = plan.decideCarryOver(
        'own',
        EveningCarryOverDecision.move,
        movedTo: DateTime(2024, 3, 20),
      );
      expect(moved, plan);

      expect(
        plan
            .decideCarryOver('own', EveningCarryOverDecision.drop)
            .carryOvers
            .single
            .decision,
        EveningCarryOverDecision.drop,
      );
    });

    test('further items are each taken once and three at most; what does '
        'not fit stays on offer', () {
      EveningPlanItem item(String id) => EveningPlanItem(id: id, title: id);
      final plan = empty.copyWith(
        openerDone: true,
        items: [item('must'), item('old')],
        candidates: [item('a'), item('b')],
      );

      final chosen = plan.chooseFurtherItems([
        item('a'),
        item('a'),
        item('must'),
        item('b'),
        item('c'),
        item('d'),
      ]);

      expect(chosen.items.map((i) => i.id), ['must', 'a', 'b', 'c']);
      expect(chosen.candidates.map((i) => i.id), ['old', 'd']);
      expect(chosen.furtherItemsDone, isTrue);
    });

    test('a start cue without a first step keeps the step open', () {
      final plan = empty.copyWith(
        openerDone: true,
        furtherItemsDone: true,
        items: [
          estimated(report, 60).copyWith(startCue: 'after breakfast'),
        ],
      );

      expect(eveningPlanStep(plan), EveningPlanStep.startCue);
    });
  });

  group('budget', () {
    test('sums the estimates of what is still planned', () {
      final plan = empty.copyWith(
        freeMinutes: 100,
        items: [
          estimated(report, 60),
          estimated(taxes, 30),
          estimated(call, 15).copyWith(outcome: EveningPlanItemOutcome.dropped),
          const EveningPlanItem(id: 'vague', title: 'Something'),
        ],
      );

      expect(eveningPlanPlannedMinutes(plan), 90);
      expect(eveningPlanOverBudget(plan), isFalse);
    });

    test('is over budget once planned exceeds free, never when free is '
        'unknown', () {
      final items = [estimated(report, 120), estimated(taxes, 60)];

      expect(
        eveningPlanOverBudget(empty.copyWith(freeMinutes: 179, items: items)),
        isTrue,
      );
      expect(
        eveningPlanOverBudget(empty.copyWith(freeMinutes: 180, items: items)),
        isFalse,
      );
      expect(eveningPlanOverBudget(empty.copyWith(items: items)), isFalse);
    });
  });

  group('eveningPlanCandidates', () {
    test('offers the opener items, then leftovers for tomorrow, then '
        'suggestions', () {
      final plan = empty.copyWith(
        candidates: const [taxes],
        carryOvers: const [
          EveningCarryOver(
            id: 'old',
            title: 'Water the plants',
            taskId: 'task-plants',
            decision: EveningCarryOverDecision.tomorrow,
          ),
          EveningCarryOver(
            id: 'gone',
            title: 'Old idea',
            decision: EveningCarryOverDecision.drop,
          ),
        ],
      );

      final candidates = eveningPlanCandidates(
        plan,
        suggestions: const [
          EveningPlanItem(id: 'due', title: 'Renew passport', taskId: 'task-1'),
        ],
      );

      expect(candidates.map((item) => item.title), [
        'Sort the tax papers',
        'Water the plants',
        'Renew passport',
      ]);
      expect(candidates[1].taskId, 'task-plants');
    });

    test('leaves out what the plan holds, matched by id or by task', () {
      final plan = empty.copyWith(
        items: const [
          EveningPlanItem(id: 'mine', title: 'Passport', taskId: 'task-1'),
        ],
        candidates: const [taxes, taxes],
      );

      final candidates = eveningPlanCandidates(
        plan,
        suggestions: const [
          EveningPlanItem(id: 'due', title: 'Renew passport', taskId: 'task-1'),
          EveningPlanItem(id: 'goal', title: 'Run', goalId: 'goal-1'),
        ],
      );

      expect(candidates.map((item) => item.id), ['taxes', 'goal']);
    });
  });

  group('eveningPlanFreeMinutes', () {
    final nine = DateTime(2024, 3, 16, 9);

    ({DateTime start, DateTime end}) span(int fromHour, int toHour) => (
      start: DateTime(2024, 3, 16, fromHour),
      end: DateTime(2024, 3, 16, toHour),
    );

    test('is the whole working day without appointments', () {
      expect(
        eveningPlanFreeMinutes(
          workingStart: nine,
          workingMinutes: 480,
          appointments: const [],
        ),
        480,
      );
    });

    test('counts overlapping appointments once and clips them to the '
        'working day', () {
      expect(
        eveningPlanFreeMinutes(
          workingStart: nine,
          workingMinutes: 480,
          appointments: [
            span(10, 12),
            span(11, 13),
            span(7, 10),
            span(16, 20),
            span(20, 21),
          ],
        ),
        // Busy 09–13 and 16–17 of 09–17.
        180,
      );
    });

    test('never goes below zero', () {
      expect(
        eveningPlanFreeMinutes(
          workingStart: nine,
          workingMinutes: 60,
          appointments: [span(8, 12)],
        ),
        0,
      );
    });
  });

  group('edits', () {
    test('a replaced must-do goes back among the candidates without its '
        'start', () {
      final plan = empty
          .copyWith(items: [started(report), estimated(taxes, 30)])
          .chooseMustDo(taxes);

      expect(plan.items.map((item) => item.id), ['taxes']);
      expect(plan.candidates.single.id, 'report');
      expect(plan.candidates.single.startCue, isNull);
      expect(plan.candidates.single.firstStep, isNull);
      expect(plan.candidates.single.estimateMinutes, 60);
    });

    test('choosing the current must-do again changes nothing', () {
      final plan = empty.copyWith(items: [started(report)]);

      expect(plan.chooseMustDo(report), same(plan));
    });

    test('further items deselected later return to the candidates', () {
      final first = empty
          .copyWith(items: [report], candidates: const [taxes, call])
          .chooseFurtherItems(const [taxes, call]);
      expect(first.items.map((item) => item.id), ['report', 'taxes', 'call']);
      expect(first.candidates, isEmpty);
      expect(first.furtherItemsDone, isTrue);

      final second = first.chooseFurtherItems(const [call]);
      expect(second.items.map((item) => item.id), ['report', 'call']);
      expect(second.candidates.single.id, 'taxes');
    });

    test('further items need a must-do first', () {
      expect(empty.chooseFurtherItems(const [taxes]), same(empty));
    });

    test('removing an item keeps the rest in order', () {
      final plan = empty
          .copyWith(items: [report, taxes, call])
          .removeItem(
            'taxes',
          );

      expect(plan.items.map((item) => item.id), ['report', 'call']);
    });

    test("stores a turn's cards as its A2UI surface, words alone without", () {
      final plan = empty
          .addTurn(
            step: EveningPlanStep.opener,
            text: 'Busy day, report first',
            fromUser: true,
          )
          .addTurn(
            step: EveningPlanStep.mustDo,
            text: 'Which one, if only one gets done?',
            fromUser: false,
            parts: [eveningPlanPart(EveningPlanParts.mustDo)],
          );

      expect(plan.turns.first.surface, isNull);
      expect(plan.answersTaken, 1);
      final surface = plan.turns.last.surface;
      expect(
        (surface!['createSurface']! as Map)['surfaceId'],
        eveningPlanSurfaceId(1),
      );
      expect(eveningPlanSurfaceParts(surface), [
        {'component': EveningPlanParts.mustDo, 'id': 'p0'},
      ]);
    });
  });

  group('askOpenCard', () {
    List<String?> cards(EveningPlanData plan) => [
      for (final turn in plan.turns)
        for (final part in eveningPlanSurfaceParts(turn.surface))
          part['component'] as String?,
    ];

    test('asks a fresh session its opener, once', () {
      final plan = empty.askOpenCard();

      expect(plan.turns.single.fromApp, isTrue);
      expect(plan.turns.single.step, EveningPlanStep.opener.name);
      expect(cards(plan), [EveningPlanParts.opener]);
      expect(plan.askOpenCard(), plan);
    });

    test('asks the must-do with the day beside it once the opener is done', () {
      final plan = empty.askOpenCard().copyWith(openerDone: true).askOpenCard();

      expect(cards(plan), [
        EveningPlanParts.opener,
        EveningPlanParts.dayShape,
        EveningPlanParts.mustDo,
      ]);
    });

    test('asks each estimate for its own item', () {
      final plan = empty
          .copyWith(openerDone: true)
          .chooseMustDo(report)
          .askOpenCard();

      final estimate = eveningPlanSurfaceParts(plan.turns.last.surface).single;
      expect(estimate, {
        'component': EveningPlanParts.estimate,
        EveningPlanParts.itemProp: 'report',
        'id': 'p0',
      });
    });

    test('asks nothing when the agent already showed the open card', () {
      final plan = empty
          .copyWith(openerDone: true)
          .addTurn(
            step: EveningPlanStep.mustDo,
            text: 'What has to happen?',
            fromUser: false,
            parts: [
              eveningPlanPart(EveningPlanParts.mustDo),
              eveningPlanPart(EveningPlanParts.budget),
            ],
          );

      expect(plan.askOpenCard(), plan);
    });

    test('asks nothing of a saved plan', () {
      final plan = empty.copyWith(confirmedAt: DateTime(2024, 3, 15, 21));

      expect(plan.askOpenCard(), plan);
    });
  });

  group('eveningPlanDateFor', () {
    test('an evening plans the next day', () {
      expect(
        eveningPlanDateFor(DateTime(2024, 3, 15, 21, 30)),
        DateTime(2024, 3, 16),
      );
      expect(
        eveningPlanDateFor(DateTime(2024, 3, 15, 4)),
        DateTime(2024, 3, 16),
      );
    });

    test('past midnight the evening still belongs to the day before', () {
      expect(
        eveningPlanDateFor(DateTime(2024, 3, 16, 0, 20)),
        DateTime(2024, 3, 16),
      );
      expect(
        eveningPlanDateFor(DateTime(2024, 3, 16, 3, 59)),
        DateTime(2024, 3, 16),
      );
    });

    test('the last evening of a month plans the first of the next', () {
      expect(
        eveningPlanDateFor(DateTime(2024, 12, 31, 22)),
        DateTime(2025),
      );
    });
  });
}
