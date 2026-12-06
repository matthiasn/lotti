import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/evening_plan.dart';

/// A plan with every field set, shared with the sync test of the service.
final fullEveningPlan = EveningPlanData(
  planDate: DateTime(2024, 3, 16),
  confirmedAt: DateTime(2024, 3, 15, 21, 30),
  freeMinutes: 240,
  items: const [
    EveningPlanItem(
      id: 'report',
      title: 'Finish the report',
      taskId: 'task-1',
      estimateMinutes: 60,
      startCue: 'after breakfast',
      firstStep: 'open the draft',
    ),
    EveningPlanItem(
      id: 'run',
      title: 'Go for a run',
      goalId: 'goal-1',
      estimateMinutes: 30,
      outcome: EveningPlanItemOutcome.done,
    ),
  ],
  candidates: const [EveningPlanItem(id: 'taxes', title: 'Tax papers')],
  carryOvers: [
    EveningCarryOver(
      id: 'old',
      title: 'Water the plants',
      taskId: 'task-2',
      decision: EveningCarryOverDecision.move,
      movedTo: DateTime(2024, 3, 20),
    ),
  ],
  sessionId: 'session-1',
  turns: const [
    EveningPlanTurn(step: 'opener', text: 'Busy day', fromUser: true),
    EveningPlanTurn(
      step: 'mustDo',
      text: '',
      fromUser: false,
      fromApp: true,
      surface: {
        'version': '1.0',
        'createSurface': {
          'surfaceId': 'turn-1',
          'catalogId': 'https://lotti.app/catalogs/evening_plan.json',
          'components': [
            {
              'id': 'root',
              'component': 'Parts',
              'children': ['p0'],
            },
            {'id': 'p0', 'component': 'MustDo'},
          ],
        },
      },
    ),
  ],
  openerDone: true,
  furtherItemsDone: true,
);

void main() {
  test('a plan survives its JSON form with every field', () {
    final decoded = EveningPlanData.fromJson(
      jsonDecode(jsonEncode(fullEveningPlan.toJson())) as Map<String, dynamic>,
    );

    expect(decoded, fullEveningPlan);
    expect(decoded.isConfirmed, isTrue);
    expect(decoded.mustDo!.id, 'report');
  });

  test('a new plan is an empty draft', () {
    final plan = EveningPlanData(planDate: DateTime(2024, 3, 16));

    expect(plan.isConfirmed, isFalse);
    expect(plan.mustDo, isNull);
    expect(plan.openerDone, isFalse);
  });

  test('values a newer build wrote decode without losing the row', () {
    final item = EveningPlanItem.fromJson(const {
      'id': 'report',
      'title': 'Finish the report',
      'outcome': 'delegated',
    });
    final carryOver = EveningCarryOver.fromJson(const {
      'id': 'old',
      'title': 'Water the plants',
      'decision': 'archive',
    });

    expect(item.outcome, EveningPlanItemOutcome.open);
    expect(carryOver.decision, isNull);
  });
}
