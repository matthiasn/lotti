// ignore_for_file: avoid_redundant_argument_values
import 'dart:io';

import 'package:drift/drift.dart' as drift;
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/journal_page_state.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/journal_db/config_flags.dart';
import 'package:lotti/get_it.dart';
import 'package:mocktail/mocktail.dart';

import '../mocks/mocks.dart';
import 'test_utils.dart';

void main() {
  setUpAll(registerJournalDbTestFallbacks);

  JournalDb? db;
  final mockUpdateNotifications = MockUpdateNotifications();
  final mockLoggingService = MockDomainLogger();
  late Directory testDirectory;

  group('JournalDb task due-date queries - ', () {
    // The expensive ~40-step migration ladder runs once for the whole file;
    // each test re-uses the instance and starts clean via clearAllTables.
    setUpAll(() async {
      db = JournalDb(inMemoryDatabase: true);
    });

    setUp(() async {
      testDirectory = setupTestDirectory();
      reset(mockLoggingService);
      registerJournalDbTestServices(
        updateNotifications: mockUpdateNotifications,
        loggingService: mockLoggingService,
        documentsDirectory: testDirectory,
      );
      await clearAllTables(db!);
      await initConfigFlags(db!, inMemoryDatabase: true);
    });

    tearDown(() async {
      unregisterJournalDbTestServices();
      if (testDirectory.existsSync()) {
        testDirectory.deleteSync(recursive: true);
      }
    });

    tearDownAll(() async {
      await db?.close();
      await getIt.reset();
    });

    group('getOpenTaskIdsForDueFilter -', () {
      // 15:00 local on Wed 3 Jul 2024; "today" is the whole local day.
      final now = DateTime(2024, 7, 3, 15);

      Future<void> seed() async {
        final base = DateTime(2024, 6, 1, 9);
        var n = 0;
        Future<void> add(String id, DateTime? due, {bool done = false}) {
          final at = base.add(Duration(minutes: n++));
          return db!.upsertJournalDbEntity(
            toDbEntity(
              buildTaskEntry(
                id: id,
                timestamp: at,
                status: done
                    ? TaskStatus.done(
                        id: 'status-$id',
                        createdAt: at,
                        utcOffset: at.timeZoneOffset.inMinutes,
                      )
                    : TaskStatus.open(
                        id: 'status-$id',
                        createdAt: at,
                        utcOffset: at.timeZoneOffset.inMinutes,
                      ),
                due: due,
              ),
            ),
          );
        }

        await add('overdue-long-ago', DateTime(2024, 6, 20, 10));
        await add('overdue-last-minute', DateTime(2024, 7, 2, 23, 59));
        await add('today-first-minute', DateTime(2024, 7, 3));
        await add('today-later-than-now', DateTime(2024, 7, 3, 23, 30));
        await add('tomorrow-midnight', DateTime(2024, 7, 4));
        await add('no-due', null);
        await add('done-overdue', DateTime(2024, 7, 1), done: true);
      }

      test('dueToday admits exactly the open tasks due on the local day '
          '— never an overdue one', () async {
        await seed();

        final dueToday = await db!.getOpenTaskIdsForDueFilter(
          TaskDueFilter.dueToday,
          now: now,
        );

        // A due time later than "now" is still today, not future, and the
        // minute before midnight yesterday is not today.
        expect(dueToday, {'today-first-minute', 'today-later-than-now'});
      });

      test('overdue admits open tasks due before today only', () async {
        await seed();

        final overdue = await db!.getOpenTaskIdsForDueFilter(
          TaskDueFilter.overdue,
          now: now,
        );

        // A closed task is never overdue, however old its due date.
        expect(overdue, {'overdue-long-ago', 'overdue-last-minute'});
      });

      test('the two views are disjoint when resolved in one wave', () async {
        await seed();

        // Same microtask wave: both ride one coalesced superset fetch, and
        // splitting it must still keep every overdue task out of Due today.
        final results = await Future.wait([
          db!.getOpenTaskIdsForDueFilter(TaskDueFilter.dueToday, now: now),
          db!.getOpenTaskIdsForDueFilter(TaskDueFilter.overdue, now: now),
        ]);

        expect(results[0].intersection(results[1]), isEmpty);
        expect(results[0], isNot(contains('overdue-last-minute')));
      });

      test('both windows come from one read and agree with the single '
          'window lookups', () async {
        await seed();

        final windows = await db!.getOpenTaskIdsByDueWindow(now: now);

        expect(windows.overdue, {'overdue-long-ago', 'overdue-last-minute'});
        expect(windows.dueToday, {
          'today-first-minute',
          'today-later-than-now',
        });
        expect(
          windows.dueToday,
          await db!.getOpenTaskIdsForDueFilter(
            TaskDueFilter.dueToday,
            now: now,
          ),
        );
      });

      test('all has no due window and is rejected', () {
        expect(
          () => db!.getOpenTaskIdsForDueFilter(TaskDueFilter.all, now: now),
          throwsArgumentError,
        );
      });
    });

    group('Day-agent task queries -', () {
      test(
        'getOpenTasksForDayAgentCorpus returns scoped active tasks',
        () async {
          final base = DateTime(2024, 7, 3, 9);
          final dueOpenTask = buildTaskEntry(
            id: 'day-agent-open-due',
            timestamp: base,
            status: TaskStatus.open(
              id: 'status-open-due',
              createdAt: base,
              utcOffset: base.timeZoneOffset.inMinutes,
            ),
            categoryId: 'cat-day-agent',
            due: DateTime(2024, 7, 4, 12),
          );
          final inProgressTask = buildTaskEntry(
            id: 'day-agent-in-progress',
            timestamp: base.add(const Duration(minutes: 5)),
            status: TaskStatus.inProgress(
              id: 'status-in-progress-corpus',
              createdAt: base.add(const Duration(minutes: 5)),
              utcOffset: base.timeZoneOffset.inMinutes,
            ),
            categoryId: 'cat-day-agent',
          );
          final doneTask = buildTaskEntry(
            id: 'day-agent-done',
            timestamp: base.add(const Duration(minutes: 10)),
            status: TaskStatus.done(
              id: 'status-done-corpus',
              createdAt: base.add(const Duration(minutes: 10)),
              utcOffset: base.timeZoneOffset.inMinutes,
            ),
            categoryId: 'cat-day-agent',
          );
          final otherCategoryTask = buildTaskEntry(
            id: 'day-agent-other-cat',
            timestamp: base.add(const Duration(minutes: 15)),
            status: TaskStatus.open(
              id: 'status-other-corpus',
              createdAt: base.add(const Duration(minutes: 15)),
              utcOffset: base.timeZoneOffset.inMinutes,
            ),
            categoryId: 'cat-other',
            due: DateTime(2024, 7, 3, 10),
          );

          await db!.upsertJournalDbEntity(toDbEntity(dueOpenTask));
          await db!.upsertJournalDbEntity(toDbEntity(inProgressTask));
          await db!.upsertJournalDbEntity(toDbEntity(doneTask));
          await db!.upsertJournalDbEntity(toDbEntity(otherCategoryTask));

          final results = await db!.getOpenTasksForDayAgentCorpus(
            categoryIds: {'cat-day-agent'},
          );

          expect(results.map((task) => task.meta.id), [
            'day-agent-open-due',
            'day-agent-in-progress',
          ]);
        },
      );

      test(
        'getTasksUpdatedSince returns tasks of any status changed since a '
        'moment, still honouring the private gate',
        () async {
          final day = DateTime(2024, 7, 5);
          TaskStatus open(String id, DateTime at) =>
              TaskStatus.open(id: id, createdAt: at, utcOffset: 0);
          final entries = [
            // Completed this morning, reopened since: still a candidate.
            buildTaskEntry(
              id: 'reopened-today',
              timestamp: day.add(const Duration(hours: 10)),
              status: open('s1', day.add(const Duration(hours: 10))),
            ),
            buildTaskEntry(
              id: 'done-today',
              timestamp: day.add(const Duration(hours: 11)),
              status: TaskStatus.done(
                id: 's2',
                createdAt: day.add(const Duration(hours: 11)),
                utcOffset: 0,
              ),
            ),
            buildTaskEntry(
              id: 'open-yesterday',
              timestamp: day.subtract(const Duration(hours: 2)),
              status: open('s3', day.subtract(const Duration(hours: 2))),
            ),
            buildTaskEntry(
              id: 'open-private',
              timestamp: day.add(const Duration(hours: 13)),
              status: open('s4', day.add(const Duration(hours: 13))),
              privateFlag: true,
            ),
          ];
          for (final entry in entries) {
            await db!.upsertJournalDbEntity(toDbEntity(entry));
          }
          await db!.upsertConfigFlag(
            const ConfigFlag(
              name: 'private',
              description: 'Show private entries?',
              status: false,
            ),
          );

          final changed = await db!.getTasksUpdatedSince(day);

          expect(
            changed.map((task) => task.meta.id).toSet(),
            {'reopened-today', 'done-today'},
          );
        },
      );

      test('getInProgressTasks filters category and honors limit', () async {
        final base = DateTime(2024, 7, 4, 9);
        final older = buildTaskEntry(
          id: 'day-agent-progress-old',
          timestamp: base,
          status: TaskStatus.inProgress(
            id: 'status-progress-old',
            createdAt: base,
            utcOffset: base.timeZoneOffset.inMinutes,
          ),
          categoryId: 'cat-day-agent',
        );
        final newer = buildTaskEntry(
          id: 'day-agent-progress-new',
          timestamp: base.add(const Duration(minutes: 5)),
          status: TaskStatus.inProgress(
            id: 'status-progress-new',
            createdAt: base.add(const Duration(minutes: 5)),
            utcOffset: base.timeZoneOffset.inMinutes,
          ),
          categoryId: 'cat-day-agent',
        );
        final otherCategory = buildTaskEntry(
          id: 'day-agent-progress-other',
          timestamp: base.add(const Duration(minutes: 10)),
          status: TaskStatus.inProgress(
            id: 'status-progress-other',
            createdAt: base.add(const Duration(minutes: 10)),
            utcOffset: base.timeZoneOffset.inMinutes,
          ),
          categoryId: 'cat-other',
        );

        await db!.upsertJournalDbEntity(toDbEntity(older));
        await db!.upsertJournalDbEntity(toDbEntity(newer));
        await db!.upsertJournalDbEntity(toDbEntity(otherCategory));

        final results = await db!.getInProgressTasks(
          categoryIds: {'cat-day-agent'},
          limit: 1,
        );

        expect(results.map((task) => task.meta.id), [
          'day-agent-progress-new',
        ]);
      });

      test(
        'getMissedRecurringTasks is explicit no-op until recurrence exists',
        () async {
          final results = await db!.getMissedRecurringTasks(
            asOf: DateTime(2024, 7, 4),
          );

          expect(results, isEmpty);
        },
      );
    });

    group('getTasksDueOnAnyStatus -', () {
      test(
        "returns the day's due tasks of every status and category but "
        'rejected, honouring the private gate',
        () async {
          final day = DateTime(2024, 8, 15);
          final base = DateTime(2024, 8, 10);
          var n = 0;
          JournalEntity task(
            String id,
            DateTime? due,
            TaskStatus Function(String id, DateTime at, int utcOffset) status, {
            String? categoryId,
            bool privateFlag = false,
          }) => buildTaskEntry(
            id: id,
            timestamp: base,
            status: status('status-${n++}', base, 0),
            due: due,
            categoryId: categoryId,
            privateFlag: privateFlag,
          );
          TaskStatus open(String id, DateTime at, int off) =>
              TaskStatus.open(id: id, createdAt: at, utcOffset: off);
          TaskStatus done(String id, DateTime at, int off) =>
              TaskStatus.done(id: id, createdAt: at, utcOffset: off);
          TaskStatus rejected(String id, DateTime at, int off) =>
              TaskStatus.rejected(id: id, createdAt: at, utcOffset: off);
          final entries = [
            task('open-midnight', day, open, categoryId: 'cat-a'),
            task(
              'done-late',
              DateTime(2024, 8, 15, 23, 59),
              done,
              categoryId: 'cat-b',
            ),
            task('rejected', DateTime(2024, 8, 15, 12), rejected),
            task('day-before', DateTime(2024, 8, 14, 23, 59), open),
            task('next-midnight', DateTime(2024, 8, 16), open),
            task('no-due', null, open),
            task(
              'private',
              DateTime(2024, 8, 15, 9),
              open,
              privateFlag: true,
            ),
          ];
          for (final entry in entries) {
            await db!.upsertJournalDbEntity(toDbEntity(entry));
          }

          expect(
            (await db!.getTasksDueOnAnyStatus(day)).map((t) => t.meta.id),
            unorderedEquals(['open-midnight', 'done-late', 'private']),
          );

          await db!.upsertConfigFlag(
            const ConfigFlag(
              name: 'private',
              description: 'Show private entries?',
              status: false,
            ),
          );
          expect(
            (await db!.getTasksDueOnAnyStatus(
              DateTime(2024, 8, 15, 18),
            )).map((t) => t.meta.id),
            unorderedEquals(['open-midnight', 'done-late']),
          );
        },
      );
    });

    test(
      'getTasksDueOnAnyStatus still answers unpinned when its index is gone',
      () async {
        final day = DateTime(2024, 8, 15);
        await db!.upsertJournalDbEntity(
          toDbEntity(
            buildTaskEntry(
              id: 'due',
              timestamp: day,
              status: TaskStatus.open(id: 's', createdAt: day, utcOffset: 0),
              due: day,
            ),
          ),
        );
        await db!.customStatement('DROP INDEX idx_journal_tasks_due');
        // The database is shared by the whole file: put the index back.
        addTearDown(
          () => db!.customStatement(
            'CREATE INDEX idx_journal_tasks_due ON journal(due_at ASC) '
            "WHERE type = 'Task' AND task = 1 AND deleted = FALSE "
            'AND due_at IS NOT NULL',
          ),
        );

        final tasks = await db!.getTasksDueOnAnyStatus(day);

        expect(tasks.map((t) => t.meta.id), ['due']);
      },
    );

    group('getTasksDueOnAnyStatus plan -', () {
      // The shape `getTasksDueOnAnyStatus` emits, with and without the
      // private gate: SQLite must prove the pin to the all-status due index
      // (an unprovable pin is an error), so the read never scans every
      // task.
      for (final gated in [false, true]) {
        test(
          'reads idx_journal_tasks_due (private gate: $gated)',
          () async {
            final plan = await db!
                .customSelect(
                  '''
          EXPLAIN QUERY PLAN
          SELECT * FROM journal INDEXED BY idx_journal_tasks_due
          WHERE type = 'Task'
          AND task = 1
          AND deleted = FALSE
          AND task_status != 'REJECTED'
          AND due_at IS NOT NULL
          AND due_at >= ?1
          AND due_at < ?2
          ${gated ? 'AND private IN (?3) ' : ''}''',
                  variables: [
                    drift.Variable<DateTime>(DateTime(2024, 10, 5)),
                    drift.Variable<DateTime>(DateTime(2024, 10, 6)),
                    if (gated) const drift.Variable<bool>(false),
                  ],
                )
                .get();

            expect(
              plan.map((row) => row.read<String>('detail')).join(' '),
              contains('idx_journal_tasks_due '),
            );
          },
        );
      }
    });

    group('getTasksDueOn -', () {
      test(
        'getTasksDueOn returns only tasks due on the specified date',
        () async {
          final targetDate = DateTime(2024, 8, 15);
          final base = DateTime(2024, 8, 10);

          // Task due on target date (should be included)
          final taskDueOnDate = buildTaskEntry(
            id: 'task-due-on-date',
            timestamp: base,
            status: TaskStatus.inProgress(
              id: 'status-1',
              createdAt: base,
              utcOffset: base.timeZoneOffset.inMinutes,
            ),
            due: DateTime(2024, 8, 15, 14, 30), // Due on target date
          );

          // Task due the day before (should NOT be included)
          final taskDueBefore = buildTaskEntry(
            id: 'task-due-before',
            timestamp: base,
            status: TaskStatus.inProgress(
              id: 'status-2',
              createdAt: base,
              utcOffset: base.timeZoneOffset.inMinutes,
            ),
            due: DateTime(2024, 8, 14, 12), // Due day before
          );

          // Task due the day after (should NOT be included)
          final taskDueAfter = buildTaskEntry(
            id: 'task-due-after',
            timestamp: base,
            status: TaskStatus.inProgress(
              id: 'status-3',
              createdAt: base,
              utcOffset: base.timeZoneOffset.inMinutes,
            ),
            due: DateTime(2024, 8, 16, 9), // Due day after
          );

          // Task with no due date (should NOT be included)
          final taskNoDue = buildTaskEntry(
            id: 'task-no-due',
            timestamp: base,
            status: TaskStatus.inProgress(
              id: 'status-4',
              createdAt: base,
              utcOffset: base.timeZoneOffset.inMinutes,
            ),
            // No due date
          );

          // Completed task due on target date (should NOT be included)
          final taskDoneOnDate = buildTaskEntry(
            id: 'task-done-on-date',
            timestamp: base,
            status: TaskStatus.done(
              id: 'status-5',
              createdAt: base,
              utcOffset: base.timeZoneOffset.inMinutes,
            ),
            due: DateTime(2024, 8, 15, 10),
          );

          await db!.upsertJournalDbEntity(toDbEntity(taskDueOnDate));
          await db!.upsertJournalDbEntity(toDbEntity(taskDueBefore));
          await db!.upsertJournalDbEntity(toDbEntity(taskDueAfter));
          await db!.upsertJournalDbEntity(toDbEntity(taskNoDue));
          await db!.upsertJournalDbEntity(toDbEntity(taskDoneOnDate));

          final results = await db!.getTasksDueOn(targetDate);

          // Only the non-completed task due on the target date should be returned
          expect(results.map((e) => e.meta.id).toList(), ['task-due-on-date']);
        },
      );

      test('getTasksDueOn returns multiple tasks due on same date', () async {
        final targetDate = DateTime(2024, 9, 20);
        final base = DateTime(2024, 9, 15);

        final task1 = buildTaskEntry(
          id: 'task-morning',
          timestamp: base,
          status: TaskStatus.open(
            id: 'status-1',
            createdAt: base,
            utcOffset: base.timeZoneOffset.inMinutes,
          ),
          due: DateTime(2024, 9, 20, 9), // 9 AM
          title: 'Morning task',
        );

        final task2 = buildTaskEntry(
          id: 'task-evening',
          timestamp: base,
          status: TaskStatus.inProgress(
            id: 'status-2',
            createdAt: base,
            utcOffset: base.timeZoneOffset.inMinutes,
          ),
          due: DateTime(2024, 9, 20, 18), // 6 PM
          title: 'Evening task',
        );

        await db!.upsertJournalDbEntity(toDbEntity(task1));
        await db!.upsertJournalDbEntity(toDbEntity(task2));

        final results = await db!.getTasksDueOn(targetDate);

        // Both tasks due on target date should be returned, ordered by due time
        expect(results.length, 2);
        expect(
          results.map((e) => e.meta.id).toList(),
          ['task-morning', 'task-evening'],
        );
      });

      test(
        'getTasksDueOn returns empty list when no tasks due on date',
        () async {
          final targetDate = DateTime(2024, 10, 5);
          final base = DateTime(2024, 10, 1);

          final taskDueDifferentDay = buildTaskEntry(
            id: 'task-different-day',
            timestamp: base,
            status: TaskStatus.inProgress(
              id: 'status-1',
              createdAt: base,
              utcOffset: base.timeZoneOffset.inMinutes,
            ),
            due: DateTime(2024, 10, 10), // Due on different date
          );

          await db!.upsertJournalDbEntity(toDbEntity(taskDueDifferentDay));

          final results = await db!.getTasksDueOn(targetDate);

          expect(results, isEmpty);
        },
      );

      test(
        'open-task due-date queries use idx_journal_tasks_due_open',
        () async {
          // After v41 the hot path reads the denormalized `due_at` column
          // and pins the partial `idx_journal_tasks_due_open`. The composite
          // `idx_journal_tasks_due_active` was dropped in v41.
          //
          // The shape mirrors `_buildSelectTasksDue` in `database.dart`:
          // `private` is bound as IN (?, ?) — one parameter per status —
          // not as a config-flag subquery, so the planner sees the real
          // query shape the production builder emits.
          final endOfDay = DateTime(2024, 10, 5, 23, 59, 59, 999);

          final plan = await db!
              .customSelect(
                '''
          EXPLAIN QUERY PLAN
          SELECT * FROM journal INDEXED BY idx_journal_tasks_due_open
          WHERE type = 'Task'
          AND task = 1
          AND deleted = FALSE
          AND task_status NOT IN ('DONE', 'REJECTED')
          AND due_at IS NOT NULL
          AND due_at <= ?1
          AND private IN (?2, ?3)
          ORDER BY due_at ASC
          ''',
                variables: [
                  drift.Variable<DateTime>(endOfDay),
                  const drift.Variable<bool>(false),
                  const drift.Variable<bool>(true),
                ],
              )
              .get();

          final details = plan
              .map((row) => row.read<String>('detail'))
              .join(' ');
          expect(details, contains('idx_journal_tasks_due_open'));
        },
      );
    });
  });
}
