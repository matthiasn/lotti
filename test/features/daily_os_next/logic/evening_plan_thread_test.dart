import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_thread.dart';

void main() {
  EveningPlanTurn shows(int index, List<Map<String, Object?>> parts) =>
      EveningPlanTurn(
        step: 'mustDo',
        text: '',
        fromUser: false,
        surface: composeEveningPlanSurface(eveningPlanSurfaceId(index), parts),
      );

  const said = EveningPlanTurn(
    step: 'mustDo',
    text: 'The report',
    fromUser: true,
  );

  test('composes one root over the parts, top to bottom', () {
    final surface = composeEveningPlanSurface('turn-3', [
      eveningPlanPart(EveningPlanParts.dayShape),
      eveningPlanPart(EveningPlanParts.estimate, {
        EveningPlanParts.itemProp: 'report',
      }),
    ]);

    expect(surface, {
      'version': '1.0',
      'createSurface': {
        'surfaceId': 'turn-3',
        'catalogId': eveningPlanCatalogId,
        'components': [
          {
            'id': 'root',
            'component': 'Parts',
            'children': ['p0', 'p1'],
          },
          {'component': 'DayShape', 'id': 'p0'},
          {'component': 'Estimate', 'item': 'report', 'id': 'p1'},
        ],
      },
    });
    expect(eveningPlanSurfaceParts(surface), [
      {'component': 'DayShape', 'id': 'p0'},
      {'component': 'Estimate', 'item': 'report', 'id': 'p1'},
    ]);
  });

  test('reads no parts from words alone or another catalog', () {
    expect(eveningPlanSurfaceParts(null), isEmpty);
    expect(
      eveningPlanSurfaceParts({
        'version': '1.0',
        'createSurface': {
          'surfaceId': 'x',
          'catalogId': 'https://example.com/other.json',
          'components': [
            {'id': 'root', 'component': 'MustDo'},
          ],
        },
      }),
      isEmpty,
    );
    expect(
      eveningPlanSurfaceParts({
        'createSurface': {'catalogId': eveningPlanCatalogId},
      }),
      isEmpty,
    );
  });

  test('a card is told apart by name, an estimate also by its item', () {
    expect(
      eveningPlanCardKey(eveningPlanPart(EveningPlanParts.mustDo)),
      'MustDo',
    );
    expect(
      eveningPlanCardKey(
        eveningPlanPart(EveningPlanParts.estimate, {
          EveningPlanParts.itemProp: 'a',
        }),
      ),
      'Estimate:a',
    );
    expect(
      eveningPlanCardKey(eveningPlanPart(EveningPlanParts.budget)),
      isNull,
    );
    expect(eveningPlanCardKey(const {'component': 7}), isNull);
  });

  test('finds the last card shown and the latest showing of each', () {
    final turns = [
      shows(0, [eveningPlanPart(EveningPlanParts.mustDo)]),
      said,
      shows(2, [
        eveningPlanPart(EveningPlanParts.mustDo),
        eveningPlanPart(EveningPlanParts.startCue),
        eveningPlanPart(EveningPlanParts.budget),
      ]),
      said,
    ];

    expect(eveningPlanLastCardKey(turns), 'StartCue');
    expect(eveningPlanLastCardKey(const [said]), isNull);
    expect(eveningPlanLatestShowing(turns, 'MustDo'), 2);
    expect(eveningPlanLatestShowing(turns, 'StartCue'), 2);
    expect(eveningPlanLatestShowing(turns, 'Review'), isNull);
  });

  test('the agent may show every part but the opener', () {
    expect(eveningPlanShowableNames, isNot(contains(EveningPlanParts.opener)));
    expect(
      {...eveningPlanShowableNames, EveningPlanParts.opener},
      containsAll(EveningPlanParts.stepCards),
    );
  });
}
