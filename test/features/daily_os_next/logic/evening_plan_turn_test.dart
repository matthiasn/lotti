import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_session.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_turn.dart';

void main() {
  final empty = EveningPlanData(planDate: DateTime(2024, 3, 16));

  const report = EveningPlanItem(id: 'report', title: 'Finish the report');
  const taxes = EveningPlanItem(id: 'taxes', title: 'Sort the tax papers');

  EveningPlanTurnResult apply(
    EveningPlanData plan,
    Map<String, Object?> args, {
    List<EveningPlanItem> suggestions = const [],
  }) {
    var minted = 0;
    return applyEveningPlanTurn(
      plan: plan,
      args: args,
      newItemId: () => 'new-${++minted}',
      suggestions: suggestions,
    );
  }

  test("a free opener fills every card it answers, in the user's wording", () {
    final plan = empty.copyWith(
      openerDone: true,
      carryOvers: const [
        EveningCarryOver(id: 'old-1', title: 'Water the plants'),
        EveningCarryOver(id: 'old-2', title: 'Old idea'),
      ],
    );

    final result = apply(plan, {
      'say': 'Got it, the report comes first.',
      'items_named': [
        {'title': 'the quarterly report thing', 'minutes': 90},
        {'title': 'ring the plumber'},
      ],
      'carry_overs': [
        {'id': 'old-1', 'decision': 'tomorrow'},
        {'id': 'Old idea', 'decision': 'drop'},
      ],
      'must_do': 'the quarterly report thing',
      'further_items': ['ring the plumber'],
      'estimates': [
        {'item': 'ring the plumber', 'minutes': 15.0},
      ],
      'start_cue': 'after breakfast',
      'first_step': 'open the draft',
    });

    expect(result.say, 'Got it, the report comes first.');
    expect(result.plan.items.map((item) => item.title), [
      'the quarterly report thing',
      'ring the plumber',
    ]);
    expect(result.plan.items.map((item) => item.estimateMinutes), [90, 15]);
    expect(result.plan.mustDo!.startCue, 'after breakfast');
    expect(result.plan.mustDo!.firstStep, 'open the draft');
    expect(result.plan.carryOvers.map((carryOver) => carryOver.decision), [
      EveningCarryOverDecision.tomorrow,
      EveningCarryOverDecision.drop,
    ]);
    expect(eveningPlanStep(result.plan), EveningPlanStep.confirm);
  });

  test('a named item that is already known is not offered twice', () {
    final result = apply(
      empty.copyWith(items: [report], candidates: const [taxes]),
      {
        'items_named': [
          {'title': 'finish the report', 'minutes': 45},
          {'title': 'Sort the tax papers'},
          {'title': 'Renew passport'},
        ],
      },
      suggestions: const [
        EveningPlanItem(id: 'due', title: 'Renew passport', taskId: 'task-1'),
      ],
    );

    expect(result.plan.candidates, const [taxes]);
    expect(result.plan.items.single.estimateMinutes, 45);
  });

  test('picks a suggestion by id and keeps its task link', () {
    final result = apply(
      empty,
      {'must_do': 'due'},
      suggestions: const [
        EveningPlanItem(id: 'due', title: 'Renew passport', taskId: 'task-1'),
      ],
    );

    expect(result.plan.mustDo!.taskId, 'task-1');
    expect(result.plan.mustDo!.title, 'Renew passport');
  });

  test('an unknown must-do is a new item in the words given', () {
    final result = apply(empty, {'must_do': 'Book the dentist'});

    expect(result.plan.mustDo!.id, 'new-1');
    expect(result.plan.mustDo!.title, 'Book the dentist');
  });

  test('an empty further-items list closes the step with no more items', () {
    final result = apply(empty.copyWith(items: [report]), {
      'further_items': <Object?>[],
    });

    expect(result.plan.furtherItemsDone, isTrue);
    expect(result.plan.items, [report]);
  });

  test('further items without a must-do are ignored', () {
    final result = apply(empty, {
      'further_items': ['Sort the tax papers'],
    });

    expect(result.plan.items, isEmpty);
    expect(result.plan.furtherItemsDone, isFalse);
  });

  test('a moved leftover takes its day; a bad date leaves it undecided', () {
    final plan = empty.copyWith(
      carryOvers: const [
        EveningCarryOver(id: 'a', title: 'A', taskId: 'task-a'),
        EveningCarryOver(id: 'b', title: 'B', taskId: 'task-b'),
        EveningCarryOver(id: 'c', title: 'C'),
      ],
    );

    final result = apply(plan, {
      'carry_overs': [
        {'id': 'a', 'decision': 'move', 'moved_to': '2024-03-20'},
        {'id': 'b', 'decision': 'move', 'moved_to': 'next week'},
        // No task behind it: nothing to give a date to.
        {'id': 'c', 'decision': 'move', 'moved_to': '2024-03-20'},
      ],
    });

    expect(result.plan.carryOvers[0].movedTo, DateTime(2024, 3, 20));
    expect(result.plan.carryOvers[0].isDecided, isTrue);
    expect(result.plan.carryOvers[1].isDecided, isFalse);
    expect(result.plan.carryOvers[2], plan.carryOvers[2]);
  });

  test('a model that names an item twice, or more than fit, still leaves '
      'three distinct further items', () {
    final plan = empty.copyWith(
      items: const [report],
      candidates: const [taxes],
    );

    final result = apply(plan, {
      'further_items': ['taxes', 'Sort the tax papers', 'B', 'C', 'D'],
    });

    expect(
      result.plan.items.map((item) => item.title),
      ['Finish the report', 'Sort the tax papers', 'B', 'C'],
    );
    expect(result.plan.candidates.map((item) => item.title), ['D']);
  });

  test('something new that the model names twice is one item', () {
    final plan = empty.copyWith(items: const [report]);

    final result = apply(plan, {
      'further_items': ['Walk', 'walk', 'Read', 'Shop'],
    });

    expect(
      result.plan.items.map((item) => item.title),
      ['Finish the report', 'Walk', 'Read', 'Shop'],
    );
    expect(result.plan.candidates, isEmpty);
  });

  test('an estimate said of a candidate is there when it is chosen', () {
    final plan = empty.copyWith(
      items: const [report],
      candidates: const [taxes],
    );

    final byEstimate = apply(plan, {
      'estimates': [
        {'item': 'Sort the tax papers', 'minutes': 45},
      ],
    }).plan;
    expect(byEstimate.candidates.single.estimateMinutes, 45);
    expect(byEstimate.items, plan.items);

    final byName = apply(plan, {
      'items_named': [
        {'title': 'sort the tax papers', 'minutes': 30},
      ],
    }).plan;
    expect(byName.candidates.single.estimateMinutes, 30);

    final chosen = apply(byEstimate, {
      'further_items': ['taxes'],
    }).plan;
    expect(chosen.items.last.estimateMinutes, 45);
  });

  test('marks outcomes and removes items by title', () {
    final result = apply(empty.copyWith(items: [report, taxes]), {
      'outcomes': [
        {'item': 'Finish the report', 'outcome': 'done'},
      ],
      'remove_items': ['taxes'],
    });

    expect(result.plan.items.single.outcome, EveningPlanItemOutcome.done);
  });

  test('skips malformed parts and keeps the rest', () {
    final plan = empty.copyWith(
      items: [report],
      carryOvers: const [EveningCarryOver(id: 'a', title: 'A')],
    );

    final result = apply(plan, {
      'reply': '   ',
      'items_named': [
        'not a map',
        {'title': ''},
      ],
      'carry_overs': [
        {'id': 'a', 'decision': 'maybe'},
        {'id': 'missing', 'decision': 'drop'},
      ],
      'estimates': [
        {'item': 'report', 'minutes': 0},
        {'item': 'nobody', 'minutes': 30},
        {'item': 'report', 'minutes': 'soon'},
      ],
      'outcomes': [
        {'item': 'report', 'outcome': 'exploded'},
      ],
      'remove_items': ['nobody'],
      'first_step': 'open the draft',
    });

    expect(result.say, isNull);
    expect(result.parts, isEmpty);
    expect(
      result.plan,
      plan.updateItem(report.copyWith(firstStep: 'open the draft')),
    );
  });

  test('a new cue alone keeps the first step that was there, and the '
      'other way round', () {
    final plan = EveningPlanData(
      planDate: DateTime(2024, 3, 16),
      items: [
        report.copyWith(startCue: 'after lunch', firstStep: 'open the draft'),
      ],
    );

    final cue = apply(plan, {'start_cue': 'after breakfast'}).plan.mustDo!;
    expect(cue.startCue, 'after breakfast');
    expect(cue.firstStep, 'open the draft');

    final step = apply(plan, {'first_step': 'find the file'}).plan.mustDo!;
    expect(step.startCue, 'after lunch');
    expect(step.firstStep, 'find the file');
  });

  group('confirm and stop', () {
    final ready = empty.copyWith(
      openerDone: true,
      furtherItemsDone: true,
      items: [
        report.copyWith(
          estimateMinutes: 60,
          startCue: 'after breakfast',
          firstStep: 'open the draft',
        ),
      ],
    );

    test('a yes confirms only a plan that is ready', () {
      expect(apply(ready, {'confirm': true}).confirm, isTrue);
      expect(
        apply(empty.copyWith(openerDone: true), {'confirm': true}).confirm,
        isFalse,
      );
    });

    test('a turn that completes the plan can confirm it at once', () {
      final almost = ready.updateItem(ready.mustDo!.copyWith(firstStep: null));

      final result = apply(almost, {
        'first_step': 'open the draft',
        'confirm': true,
      });

      expect(result.confirm, isTrue);
    });

    test('passes stop and the note through', () {
      final result = apply(ready, {
        'stop': true,
        'note': 'Ask about the invoice',
      });

      expect(result.stop, isTrue);
      expect(result.note, 'Ask about the invoice');
      expect(result.confirm, isFalse);
    });
  });

  group('show', () {
    final planned = empty.copyWith(items: const [report]);

    test('keeps the cards the agent may show, in order', () {
      final result = apply(planned, {
        'say': 'How long will the report take?',
        'show': [
          {'component': 'DayShape'},
          {'component': 'Budget'},
          {
            'component': 'QuickReplies',
            'options': [' An hour ', '', 'Two hours', 'All day', 'More', 4],
          },
        ],
      });

      expect(result.parts, [
        {'component': 'DayShape'},
        {'component': 'Budget'},
        {
          'component': 'QuickReplies',
          'options': ['An hour', 'Two hours', 'All day'],
        },
      ]);
    });

    test('an estimate names its plan item, and quick replies beside a step '
        'card are left out: the card answers for free', () {
      final result = apply(planned, {
        'say': 'How long will the report take?',
        'show': [
          {'component': 'Estimate', 'item': 'Finish the report'},
          {
            'component': 'QuickReplies',
            'options': ['An hour'],
          },
          {'component': 'PlanSoFar'},
        ],
      });

      expect(result.parts, [
        {'component': 'Estimate', 'item': 'report'},
        {'component': 'PlanSoFar'},
      ]);
    });

    test('leaves out what it may not show, one by one', () {
      final result = apply(planned, {
        'say': 'Next?',
        'show': [
          {'component': 'Opener'},
          {'component': 'Chart'},
          {'component': 'Estimate', 'item': 'nobody'},
          {'component': 'QuickReplies', 'options': <String>[]},
          {'component': 7},
          'MustDo',
          {'component': 'MustDo'},
        ],
      });

      expect(result.say, 'Next?');
      expect(result.parts, [
        {'component': 'MustDo'},
      ]);
    });
  });
}
