import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_task_providers.dart';
import 'package:lotti/features/goals/ui/goal_next_step_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../helpers/goal_task_fixtures.dart';

const _agentId = 'agent-1';

void main() {
  late MockGoalNextStepService service;
  late List<String> opened;

  setUp(() {
    service = MockGoalNextStepService();
    opened = [];
  });

  Future<void> pump(
    WidgetTester tester, {
    required FutureOr<List<Task>> Function(Ref ref) tasks,
    bool editable = true,
    bool withService = true,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        SingleChildScrollView(
          child: GoalNextStepCard(
            agentId: _agentId,
            editable: editable,
            openTask: opened.add,
          ),
        ),
        overrides: <Override>[
          goalTasksProvider(_agentId).overrideWith(tasks),
          goalNextStepServiceProvider.overrideWithValue(
            withService ? service : null,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Lets a toast leave, so no timer outlives the test: it counts its time
  /// from the end of its entrance.
  Future<void> leaveToast(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  }

  final shoes = goalTestTask(
    'shoes',
    title: 'Buy running shoes',
    due: DateTime(2027, 1, 9),
  );
  final race = goalTestTask('race', title: 'Sign up for the race');
  final routes = goalTestTask(
    'routes',
    title: 'Plan three routes',
    doneAt: DateTime(2027, 1, 2),
  );

  testWidgets('shows the next step with its due day and how much else '
      'serves the goal', (tester) async {
    await pump(tester, tasks: (_) => [race, routes, shoes]);

    expect(find.text('Next step'), findsOneWidget);
    // The task with a due date leads; the others are counted, not listed.
    expect(find.text('Buy running shoes'), findsOneWidget);
    expect(find.text('By Sat, Jan 9'), findsOneWidget);
    expect(find.text('Sign up for the race'), findsNothing);
    expect(find.text('1 more to do'), findsOneWidget);
    expect(find.text('1 done'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('goal-next-step-empty-cta')),
      findsNothing,
    );
  });

  testWidgets('a single open task shows no counts', (tester) async {
    await pump(tester, tasks: (_) => [race]);

    expect(find.text('Sign up for the race'), findsOneWidget);
    expect(find.textContaining('more to do'), findsNothing);
    expect(find.textContaining('done'), findsNothing);
  });

  testWidgets('a task without a title is still a row that can be opened', (
    tester,
  ) async {
    await pump(tester, tasks: (_) => [goalTestTask('blank', title: '  ')]);

    await tester.tap(find.text('Task without a title'));

    expect(opened, ['/tasks/blank']);
  });

  testWidgets('tapping the next step opens its task', (tester) async {
    await pump(tester, tasks: (_) => [shoes, race]);

    await tester.tap(find.text('Buy running shoes'));

    expect(opened, ['/tasks/shoes']);
    verifyZeroInteractions(service);
  });

  testWidgets('with no task it invites one, and adding opens the new task', (
    tester,
  ) async {
    when(
      () => service.add(agentId: _agentId),
    ).thenAnswer((_) async => goalTestTask('new'));
    await pump(tester, tasks: (_) => const []);

    expect(
      find.text(
        'No next step yet. One small thing you can do this week keeps a '
        'goal moving.',
      ),
      findsOneWidget,
    );
    // The header's add is for a goal that already has a step.
    expect(find.byKey(const ValueKey('goal-next-step-add')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('goal-next-step-empty-cta')));
    await tester.pumpAndSettle();

    verify(() => service.add(agentId: _agentId)).called(1);
    expect(opened, ['/tasks/new']);
  });

  testWidgets('with every task done it asks what comes next', (tester) async {
    await pump(tester, tasks: (_) => [routes]);

    expect(
      find.text('Every step so far is done. What comes next?'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('goal-next-step-empty-cta')), findsOne);
    // The done count belongs beside a next step, not under the question.
    expect(find.text('1 done'), findsNothing);
  });

  testWidgets('the header adds another task beside an open next step', (
    tester,
  ) async {
    when(
      () => service.add(agentId: _agentId),
    ).thenAnswer((_) async => goalTestTask('second'));
    await pump(tester, tasks: (_) => [shoes]);

    await tester.tap(find.byKey(const ValueKey('goal-next-step-add')));
    await tester.pumpAndSettle();

    expect(opened, ['/tasks/second']);
  });

  for (final withService in [true, false]) {
    testWidgets(
      'a task that was not created says so and opens nothing '
      '(${withService ? 'create failed' : 'no journal stack'})',
      (tester) async {
        when(
          () => service.add(agentId: _agentId),
        ).thenAnswer((_) async => null);
        await pump(tester, tasks: (_) => const [], withService: withService);

        await tester.tap(
          find.byKey(const ValueKey('goal-next-step-empty-cta')),
        );
        await tester.pump();

        expect(find.text('Could not add the next step.'), findsOneWidget);
        expect(opened, isEmpty);
        await leaveToast(tester);
        expect(find.text('Could not add the next step.'), findsNothing);
      },
    );
  }

  testWidgets('an add that throws says so too', (tester) async {
    when(
      () => service.add(agentId: _agentId),
    ).thenThrow(StateError('the goal could not be read'));
    await pump(tester, tasks: (_) => const []);

    await tester.tap(find.byKey(const ValueKey('goal-next-step-empty-cta')));
    await tester.pump();

    expect(find.text('Could not add the next step.'), findsOneWidget);
    expect(opened, isEmpty);
    expect(tester.takeException(), isNull);
    await leaveToast(tester);
  });

  group('a dormant goal', () {
    testWidgets('still shows and opens its tasks, but adds none', (
      tester,
    ) async {
      await pump(tester, tasks: (_) => [shoes], editable: false);

      expect(find.byKey(const ValueKey('goal-next-step-add')), findsNothing);
      await tester.tap(find.text('Buy running shoes'));
      expect(opened, ['/tasks/shoes']);
    });

    testWidgets('with every task done offers no button', (tester) async {
      await pump(tester, tasks: (_) => [routes], editable: false);

      expect(
        find.text('Every step so far is done. What comes next?'),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('goal-next-step-empty-cta')),
        findsNothing,
      );
    });

    testWidgets('without tasks renders nothing', (tester) async {
      await pump(tester, tasks: (_) => const [], editable: false);

      expect(find.byKey(const ValueKey('goal-next-step-card')), findsNothing);
      expect(find.text('Next step'), findsNothing);
    });
  });

  testWidgets('renders nothing before the first read', (tester) async {
    final never = Completer<List<Task>>();
    await pump(tester, tasks: (_) => never.future);

    expect(find.byKey(const ValueKey('goal-next-step-card')), findsNothing);
  });

  group('while the tasks are re-read', () {
    late Completer<List<Task>> gate;
    late Element card;

    /// Shows two open tasks, then starts a second read that [gate] holds.
    Future<void> reloading(WidgetTester tester) async {
      var reads = 0;
      gate = Completer<List<Task>>();
      await pump(
        tester,
        tasks: (_) => reads++ == 0 ? [shoes, race] : gate.future,
      );
      card = tester.element(find.byKey(const ValueKey('goal-next-step-card')));
      final container = ProviderScope.containerOf(card)
        ..invalidate(goalTasksProvider(_agentId));
      await tester.pump();
      expect(container.read(goalTasksProvider(_agentId)).isLoading, isTrue);
    }

    testWidgets('the step stays on screen, and the card is replaced in '
        'place when the read lands', (tester) async {
      await reloading(tester);

      expect(card.mounted, isTrue);
      expect(find.text('Buy running shoes'), findsOneWidget);
      expect(find.text('1 more to do'), findsOneWidget);

      gate.complete([race]);
      await tester.pumpAndSettle();

      expect(card.mounted, isTrue);
      expect(find.text('Sign up for the race'), findsOneWidget);
      expect(find.text('Buy running shoes'), findsNothing);
      expect(find.textContaining('more to do'), findsNothing);
    });

    testWidgets('a failed re-read keeps the step it had', (tester) async {
      await reloading(tester);

      gate.completeError(StateError('database is closed'));
      await tester.pumpAndSettle();

      expect(card.mounted, isTrue);
      expect(find.text('Buy running shoes'), findsOneWidget);
      expect(find.text('1 more to do'), findsOneWidget);
    });
  });
}
