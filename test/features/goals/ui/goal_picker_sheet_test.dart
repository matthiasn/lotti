import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/ui/goal_picker_sheet.dart';
import 'package:lotti/widgets/modal/sheet_pages.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../../agents/test_data/entity_factories.dart';

void main() {
  late MockGoalRepository goals;
  late MockGoalTaskRepository goalTasks;

  setUp(() {
    goals = MockGoalRepository();
    goalTasks = MockGoalTaskRepository();
    when(() => goals.goalIdForAgent(any())).thenAnswer(
      (invocation) => 'goal-${invocation.positionalArguments.single}',
    );
  });

  List<Override> overrides({bool withJournal = true}) => [
    goalRepositoryProvider.overrideWithValue(withJournal ? goals : null),
    activeGoalAgentsProvider.overrideWith(
      (ref) async => [
        makeTestIdentity(
          id: 'sleep',
          agentId: 'sleep',
          displayName: 'Sleep by eleven',
        ),
        makeTestIdentity(id: 'run', agentId: 'run', displayName: 'Run 10 km'),
      ],
    ),
  ];

  /// Opens the picker from a button and answers what it returned, once it
  /// closed.
  Future<List<Set<String>?>> open(
    WidgetTester tester, {
    Set<String> selected = const {},
    bool withJournal = true,
  }) async {
    final results = <Set<String>?>[];
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => results.add(
              await showGoalPicker(
                context: context,
                title: 'Goals this task is for',
                initialSelectedIds: selected,
              ),
            ),
            child: const Text('open'),
          ),
        ),
        overrides: overrides(withJournal: withJournal),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return results;
  }

  Future<void> apply(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('goal-picker-apply')));
    await tester.pumpAndSettle();
  }

  testWidgets('lists the active goals by name and returns the staged set '
      'on Apply', (tester) async {
    final results = await open(tester, selected: {'goal-run'});

    expect(find.text('Goals this task is for'), findsOneWidget);
    final run = tester.getTopLeft(find.text('Run 10 km'));
    final sleep = tester.getTopLeft(find.text('Sleep by eleven'));
    expect(run.dy, lessThan(sleep.dy));

    await tester.tap(find.text('Sleep by eleven'));
    await tester.pump();
    await apply(tester);

    expect(results, [
      {'goal-run', 'goal-sleep'},
    ]);
  });

  testWidgets('a goal can be taken off again', (tester) async {
    final results = await open(tester, selected: {'goal-run'});

    await tester.tap(find.text('Run 10 km'));
    await tester.pump();
    await apply(tester);

    expect(results, [<String>{}]);
  });

  testWidgets('the search field narrows the list', (tester) async {
    await open(tester);

    await tester.enterText(find.byType(TextField), 'slee');
    await tester.pumpAndSettle();

    expect(find.text('Sleep by eleven'), findsOneWidget);
    expect(find.text('Run 10 km'), findsNothing);
  });

  testWidgets('a goal the task serves that is no longer active stays '
      'selected through Apply', (tester) async {
    final results = await open(tester, selected: {'goal-archived'});

    await tester.tap(find.text('Run 10 km'));
    await tester.pump();
    await apply(tester);

    expect(results, [
      {'goal-archived', 'goal-run'},
    ]);
  });

  testWidgets('dismissing returns nothing, so nothing is written', (
    tester,
  ) async {
    final results = await open(tester, selected: {'goal-run'});

    await tester.tap(find.text('Sleep by eleven'));
    await tester.pump();
    Navigator.of(tester.element(find.text('Sleep by eleven'))).pop();
    await tester.pumpAndSettle();

    expect(results, [null]);
  });

  testWidgets('without a journal stack there is no goal to pick', (
    tester,
  ) async {
    await open(tester, withJournal: false);

    expect(find.text('Run 10 km'), findsNothing);
    expect(find.text('No matches'), findsOneWidget);
  });

  group('editGoalsOfTask', () {
    Future<void> edit(WidgetTester tester, {required bool lands}) async {
      when(
        () => goalTasks.setGoals(
          taskId: any(named: 'taskId'),
          currentIds: any(named: 'currentIds'),
          goalIds: any(named: 'goalIds'),
        ),
      ).thenAnswer((_) async => lands);
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => editGoalsOfTask(
                context: context,
                repository: goalTasks,
                taskId: 'task-1',
                currentIds: {'goal-run'},
                title: 'Goals this task is for',
                saveFailedMessage: 'Could not update the goals.',
              ),
              child: const Text('open'),
            ),
          ),
          overrides: overrides(),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('writes what was picked against what the task had', (
      tester,
    ) async {
      await edit(tester, lands: true);
      await tester.tap(find.text('Sleep by eleven'));
      await tester.pump();
      await apply(tester);

      verify(
        () => goalTasks.setGoals(
          taskId: 'task-1',
          currentIds: {'goal-run'},
          goalIds: {'goal-run', 'goal-sleep'},
        ),
      ).called(1);
      expect(find.text('Could not update the goals.'), findsNothing);
    });

    testWidgets('says so when a write did not land', (tester) async {
      await edit(tester, lands: false);
      await apply(tester);

      expect(find.text('Could not update the goals.'), findsOneWidget);
    });

    testWidgets('says so too from a page of another sheet, which the picker '
        'covered', (tester) async {
      when(
        () => goalTasks.setGoals(
          taskId: any(named: 'taskId'),
          currentIds: any(named: 'currentIds'),
          goalIds: any(named: 'goalIds'),
        ),
      ).thenAnswer((_) async => false);
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => SheetPages.show<void>(
                context: context,
                builder: (pageContext, _) => TextButton(
                  onPressed: () => editGoalsOfTask(
                    context: pageContext,
                    repository: goalTasks,
                    taskId: 'task-1',
                    currentIds: {'goal-run'},
                    title: 'Goals this task is for',
                    saveFailedMessage: 'Could not update the goals.',
                  ),
                  child: const Text('goals'),
                ),
              ),
              child: const Text('open'),
            ),
          ),
          overrides: overrides(),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('goals'));
      await tester.pumpAndSettle();
      await apply(tester);

      expect(find.text('Could not update the goals.'), findsWidgets);
      expect(find.text('goals'), findsOneWidget);
    });

    testWidgets('writes nothing when the sheet is dismissed', (tester) async {
      await edit(tester, lands: true);
      Navigator.of(tester.element(find.text('Run 10 km'))).pop();
      await tester.pumpAndSettle();

      verifyZeroInteractions(goalTasks);
    });
  });
}
