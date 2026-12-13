import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/daily_os_next/logic/day_due_tasks.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_due_tasks_section.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_section_header.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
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
}) async {
  await withClock(Clock.fixed(now ?? DateTime(2026, 6, 8, 12)), () async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        SingleChildScrollView(child: DayDueTasksSection(date: _day)),
        overrides: [
          dayDueTasksProvider.overrideWith((ref, date) async => due),
        ],
        mediaQueryData: const MediaQueryData(size: Size(1280, 900)),
      ),
    );
    await tester.pump();
  });
}

void main() {
  tearDown(() => beamToNamedOverride = null);

  group('DayDueTasksSection', () {
    testWidgets('shows not done over done, each in the order given', (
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

      final notDone = find.text(messages.dailyOsNextAgendaDueNotDone);
      final done = find.text(messages.dailyOsNextAgendaDueDone);
      expect(notDone, findsOneWidget);
      expect(done, findsOneWidget);
      expect(top(notDone), lessThan(top(find.text('File taxes'))));
      expect(
        top(find.text('File taxes')),
        lessThan(top(find.text('Water plants'))),
      );
      expect(top(find.text('Water plants')), lessThan(top(done)));
      expect(top(done), lessThan(top(find.text('Book flights'))));
      // Each row says its priority.
      expect(find.text(messages.taskPriorityUrgent), findsOneWidget);
      expect(find.text(messages.taskPriorityLow), findsOneWidget);
    });

    testWidgets('a group with nothing in it is left out', (tester) async {
      await _pump(tester, (
        notDone: const <Task>[],
        done: [_task('c', 'Book flights', done: true)],
      ));
      final messages = tester.element(find.byType(DayDueTasksSection)).messages;

      expect(find.text(messages.dailyOsNextAgendaDueNotDone), findsNothing);
      expect(find.text(messages.dailyOsNextAgendaDueDone), findsOneWidget);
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
