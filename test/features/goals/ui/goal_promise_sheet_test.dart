import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/goals/state/goal_promise_providers.dart';
import 'package:lotti/features/goals/ui/goal_promise_sheet.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../../widget_test_utils.dart';

void main() {
  late MockGoalPromiseService service;
  late MockDomainLogger logger;

  final promise = habitFlossing.copyWith(
    id: 'promise-1',
    name: 'I walk for ten minutes',
    cue: 'When I want to skip a swim',
    goalAgentId: 'goal-1',
  );

  setUpAll(registerAllFallbackValues);

  setUp(() {
    service = MockGoalPromiseService();
    logger = MockDomainLogger();
  });

  Future<void> openSheet(
    WidgetTester tester, {
    HabitDefinition? editing,
    bool journalStack = true,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Consumer(
          builder: (context, ref, _) => DesignSystemButton(
            label: 'open',
            onPressed: () => showGoalPromiseSheet(
              context: context,
              ref: ref,
              agentId: 'goal-1',
              promise: editing,
            ),
          ),
        ),
        overrides: <Override>[
          goalPromiseServiceProvider.overrideWithValue(
            journalStack ? service : null,
          ),
          domainLoggerProvider.overrideWithValue(logger),
        ],
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Finder field(String key) => find.descendant(
    of: find.byKey(ValueKey(key)),
    matching: find.byType(TextField),
  );

  DesignSystemButton save(WidgetTester tester) => tester.widget(
    find.byKey(const ValueKey('goal-promise-save')),
  );

  testWidgets('a new promise is saved from its two parts, and the sheet '
      'closes; Save waits until both are written', (tester) async {
    when(
      () => service.save(
        agentId: any(named: 'agentId'),
        when: any(named: 'when'),
        then: any(named: 'then'),
      ),
    ).thenAnswer((_) async => promise);
    await openSheet(tester);

    expect(save(tester).onPressed, isNull);
    // A promise that is not saved yet has nothing to remove.
    expect(find.byKey(const ValueKey('goal-promise-remove')), findsNothing);
    await tester.enterText(field('goal-promise-when'), 'When it rains');
    await tester.pump();
    expect(save(tester).onPressed, isNull);
    await tester.enterText(field('goal-promise-then'), 'I walk indoors');
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('goal-promise-save')));
    await tester.pumpAndSettle();

    verify(
      () => service.save(
        agentId: 'goal-1',
        when: 'When it rains',
        then: 'I walk indoors',
      ),
    ).called(1);
    expect(find.byKey(const ValueKey('goal-promise-save')), findsNothing);
  });

  testWidgets('an existing promise opens on its words and can be removed', (
    tester,
  ) async {
    when(() => service.remove(promise)).thenAnswer((_) async {});
    await openSheet(tester, editing: promise);

    expect(find.text('When I want to skip a swim'), findsOneWidget);
    expect(find.text('I walk for ten minutes'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('goal-promise-remove')));
    await tester.pumpAndSettle();

    verify(() => service.remove(promise)).called(1);
    expect(find.byKey(const ValueKey('goal-promise-save')), findsNothing);
  });

  testWidgets('a save that throws keeps the sheet open on the words, says '
      'so, and is logged; typing clears the message', (tester) async {
    when(
      () => service.save(
        agentId: any(named: 'agentId'),
        when: any(named: 'when'),
        then: any(named: 'then'),
      ),
    ).thenThrow(StateError('disk full'));
    await openSheet(tester, editing: promise);

    await tester.tap(find.byKey(const ValueKey('goal-promise-save')));
    await tester.pumpAndSettle();

    expect(find.text("That didn't save — please try again."), findsOneWidget);
    expect(find.text('I walk for ten minutes'), findsOneWidget);
    verify(
      () => logger.error(
        any(),
        any(),
        stackTrace: any(named: 'stackTrace'),
        subDomain: 'GoalPromiseSheet',
      ),
    ).called(1);

    await tester.enterText(field('goal-promise-then'), 'I walk indoors');
    await tester.pump();
    expect(find.text("That didn't save — please try again."), findsNothing);
  });

  testWidgets('without a journal stack a save fails in place, and Cancel '
      'closes without writing', (tester) async {
    await openSheet(tester, editing: promise, journalStack: false);
    // Nothing to remove with: the action is not offered.
    expect(find.byKey(const ValueKey('goal-promise-remove')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('goal-promise-save')));
    await tester.pumpAndSettle();
    expect(find.text("That didn't save — please try again."), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('goal-promise-cancel')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('goal-promise-save')), findsNothing);
    verifyZeroInteractions(service);
  });
}
