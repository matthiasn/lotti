import 'package:clock/clock.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/daily_os_next/logic/day_due_tasks.dart';
import 'package:lotti/features/daily_os_next/state/day_agenda_filter_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_focus_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_done_fold_row.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_due_tasks_section.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_section_header.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tasks/ui/widgets/task_showcase_chips.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamedOverride;
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../widget_test_utils.dart';
import '../../../categories/test_utils.dart';

final _day = DateTime(2026, 6, 8);
final _at = DateTime(2026, 6, 8, 9);

Task _task(
  String id,
  String title, {
  TaskPriority priority = TaskPriority.p2Medium,
  bool done = false,
  String? categoryId,
}) {
  final task = TestTaskFactory.create(
    id: id,
    title: title,
    categoryId: categoryId,
    status: done
        ? TaskStatus.done(id: 's-$id', createdAt: _at, utcOffset: 0)
        : TaskStatus.open(id: 's-$id', createdAt: _at, utcOffset: 0),
  );
  return task.copyWith(data: task.data.copyWith(priority: priority));
}

Future<void> _pump(
  WidgetTester tester,
  DayDueTasks due, {
  DateTime? now,
  String? focusTaskId,
  Set<String> plannedTaskIds = const {},
  bool hasPlannedItems = false,
  List<Override> extra = const [],
}) async {
  await withClock(Clock.fixed(now ?? DateTime(2026, 6, 8, 12)), () async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        SingleChildScrollView(
          child: DayDueTasksSection(
            date: _day,
            plannedTaskIds: plannedTaskIds,
            hasPlannedItems: hasPlannedItems,
          ),
        ),
        overrides: [
          dayDueTasksProvider.overrideWith((ref, date) async => due),
          dayFocusProvider.overrideWith(
            (ref, date) async => focusTaskId == null
                ? null
                : (
                    item: EveningPlanItem(
                      id: 'i',
                      title: 'Focus',
                      taskId: focusTaskId,
                    ),
                    task: null,
                  ),
          ),
          configFlagProvider.overrideWith((ref, name) => Stream.value(false)),
          ...extra,
        ],
        mediaQueryData: const MediaQueryData(size: Size(1280, 900)),
      ),
    );
    await tester.pump();
    await tester.pump();
  });
}

void main() {
  tearDown(() => beamToNamedOverride = null);

  testWidgets('a task the plan has is not listed again, done or not, and the '
      'label says the rest is not planned', (tester) async {
    final due = (
      notDone: [_task('a', 'File taxes'), _task('b', 'Water plants')],
      done: [
        _task('c', 'Book flights', done: true),
        _task('d', 'Feed the penguins', done: true),
      ],
    );
    await _pump(
      tester,
      due,
      plannedTaskIds: {'b', 'c'},
      hasPlannedItems: true,
    );
    final messages = tester.element(find.byType(DayDueTasksSection)).messages;

    expect(find.text(messages.dailyOsNextAgendaDueNotPlanned), findsOneWidget);
    expect(find.text('File taxes'), findsOneWidget);
    expect(find.text('Water plants'), findsNothing);
    expect(find.text(messages.dailyOsNextAgendaDoneOf(1, 2)), findsOneWidget);
    await tester.tap(find.text(messages.dailyOsNextAgendaDoneRun(1)));
    await tester.pump();
    expect(find.text('Feed the penguins'), findsOneWidget);
    expect(find.text('Book flights'), findsNothing);

    // All of it planned: there is no group.
    await tester.pumpWidget(const SizedBox.shrink());
    await _pump(
      tester,
      due,
      plannedTaskIds: {'a', 'b', 'c', 'd'},
      hasPlannedItems: true,
    );
    expect(find.byType(DaySectionHeader), findsNothing);
  });

  testWidgets("under What's left only the open tasks are listed", (
    tester,
  ) async {
    await _pump(
      tester,
      (
        notDone: [_task('a', 'File taxes')],
        done: [_task('c', 'Book flights', done: true)],
      ),
      extra: [dayAgendaLeftOnlyProvider.overrideWithBuild((_, _) => true)],
    );
    final messages = tester.element(find.byType(DayDueTasksSection)).messages;

    expect(find.text('File taxes'), findsOneWidget);
    expect(find.text(messages.dailyOsNextAgendaLeftOf(1, 2)), findsOneWidget);
    expect(find.byType(DayDoneFoldRow), findsNothing);
  });

  group('DayDueTasksSection', () {
    testWidgets('leads with what is not done and folds what is done', (
      tester,
    ) async {
      await _pump(tester, (
        notDone: [
          _task('a', 'File taxes', priority: TaskPriority.p0Urgent),
          _task('b', 'Water plants', priority: TaskPriority.p3Low),
        ],
        done: [_task('c', 'Book flights', done: true)],
      ));
      final messages = tester.element(find.byType(DayDueTasksSection)).messages;
      double top(Finder f) => tester.getTopLeft(f).dy;

      // One group, its tally beside its name.
      final header = find.text(messages.dailyOsNextAgendaDue);
      expect(header, findsOneWidget);
      expect(find.text(messages.dailyOsNextAgendaDoneOf(1, 3)), findsOneWidget);
      expect(top(header), lessThan(top(find.text('File taxes'))));
      expect(
        top(find.text('File taxes')),
        lessThan(top(find.text('Water plants'))),
      );
      // Each row shows its priority in the time column, named by a tooltip.
      expect(
        tester
            .widgetList<TaskShowcasePriorityGlyph>(
              find.byType(TaskShowcasePriorityGlyph),
            )
            .map((glyph) => glyph.priority),
        [TaskPriority.p0Urgent, TaskPriority.p3Low],
      );
      expect(find.byTooltip(messages.taskPriorityUrgent), findsOneWidget);
      expect(find.byTooltip(messages.taskPriorityLow), findsOneWidget);

      // The done task is folded into one row until it is asked for.
      final fold = find.text(messages.dailyOsNextAgendaDoneRun(1));
      expect(fold, findsOneWidget);
      expect(top(find.text('Water plants')), lessThan(top(fold)));
      expect(find.text('Book flights'), findsNothing);

      await tester.tap(fold);
      await tester.pump();
      expect(find.text('Book flights'), findsOneWidget);
      expect(top(fold), lessThan(top(find.text('Book flights'))));

      await tester.tap(fold);
      await tester.pump();
      expect(find.text('Book flights'), findsNothing);
    });

    testWidgets('with everything done, only the fold shows', (tester) async {
      await _pump(tester, (
        notDone: const <Task>[],
        done: [_task('c', 'Book flights', done: true)],
      ));
      final messages = tester.element(find.byType(DayDueTasksSection)).messages;

      expect(find.text(messages.dailyOsNextAgendaDoneOf(1, 1)), findsOneWidget);
      expect(find.text(messages.dailyOsNextAgendaDoneRun(1)), findsOneWidget);
      expect(find.text('Book flights'), findsNothing);
    });

    testWidgets('with nothing done, there is no fold', (tester) async {
      await _pump(tester, (
        notDone: [_task('a', 'File taxes')],
        done: const <Task>[],
      ));

      expect(
        find.byKey(const ValueKey('daily_os_agenda_done_fold')),
        findsNothing,
      );
    });

    testWidgets('nothing due renders nothing', (tester) async {
      await _pump(tester, (notDone: const <Task>[], done: const <Task>[]));

      expect(find.byType(DayRowScaffold), findsNothing);
      expect(find.byType(DaySectionHeader), findsNothing);
    });

    testWidgets('on a day gone by, what is not done is overdue', (
      tester,
    ) async {
      await _pump(
        tester,
        (
          notDone: [_task('a', 'File taxes')],
          done: [_task('c', 'Book flights', done: true)],
        ),
        now: DateTime(2026, 6, 9, 8),
      );
      final messages = tester.element(find.byType(DayDueTasksSection)).messages;

      // On the open row only: a done task owes the day nothing.
      expect(
        find.textContaining(
          messages.dailyOsNextAgendaStateOverdue,
          findRichText: true,
        ),
        findsOneWidget,
      );
    });

    testWidgets('today and days ahead are not overdue', (tester) async {
      for (final now in [DateTime(2026, 6, 8, 23), DateTime(2026, 6, 2)]) {
        await _pump(
          tester,
          (notDone: [_task('a', 'File taxes')], done: const <Task>[]),
          now: now,
        );
        final messages = tester
            .element(find.byType(DayDueTasksSection))
            .messages;
        expect(
          find.textContaining(
            messages.dailyOsNextAgendaStateOverdue,
            findRichText: true,
          ),
          findsNothing,
        );
      }
    });

    testWidgets("the day's focus says so on its row", (tester) async {
      await _pump(
        tester,
        (
          notDone: [
            _task('a', 'File taxes'),
            _task('b', 'Feed the penguins'),
          ],
          done: const <Task>[],
        ),
        focusTaskId: 'b',
      );
      final messages = tester.element(find.byType(DayDueTasksSection)).messages;

      final label = find.textContaining(
        messages.dailyOsNextAgendaFocus,
        findRichText: true,
      );
      expect(label, findsOneWidget);
      // On the focus task's row, under its name.
      expect(
        tester.getTopLeft(label).dy,
        greaterThan(tester.getTopLeft(find.text('Feed the penguins')).dy),
      );
    });

    testWidgets('a row opens its task', (tester) async {
      String? opened;
      beamToNamedOverride = (path) => opened = path;
      await _pump(tester, (
        notDone: [_task('task-7', 'File taxes')],
        done: const <Task>[],
      ));

      await tester.tap(find.text('File taxes'));
      expect(opened, '/tasks/task-7');
    });

    testWidgets("a row leads with its task's live category colour", (
      tester,
    ) async {
      final mocks = await setUpTestGetIt();
      addTearDown(tearDownTestGetIt);
      when(
        () => mocks.updateNotifications.updateStream,
      ).thenAnswer((_) => const Stream.empty());
      final task = _task('task-7', 'File taxes', categoryId: 'cat-home');
      when(
        () => mocks.journalDb.journalEntityById('task-7'),
      ).thenAnswer((_) async => task);
      when(() => mocks.journalDb.getCategoryById('cat-home')).thenAnswer(
        (_) async => CategoryTestUtils.createTestCategory(
          id: 'cat-home',
          name: 'Home',
          color: '#E879F9',
        ),
      );

      await _pump(tester, (notDone: [task], done: const <Task>[]));
      await tester.pump();

      final dot = tester.widget<DayCategoryDot>(find.byType(DayCategoryDot));
      expect(dot.colorHex, '#E879F9');
      expect(dot.name, 'Home');
      final tokens = tester
          .element(find.byType(DayDueTasksSection))
          .designTokens;
      expect(
        tester.getSize(find.byType(DayCategoryDot)),
        Size.square(tokens.spacing.step2),
      );
    });
  });
}
