import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/habit_completion_record.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/home_widget/model/home_widget_snapshot.dart';
import 'package:lotti/features/home_widget/service/home_widget_snapshot_builder.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';

void main() {
  final now = DateTime(2024, 3, 15, 12);
  final today = DateTime(2024, 3, 15);
  final tomorrow = DateTime(2024, 3, 16);
  late MockJournalDb journalDb;

  Task task(String id, DateTime due, {bool private = false}) =>
      testTask.copyWith(
        meta: testTask.meta.copyWith(id: id, private: private),
        data: testTask.data.copyWith(title: 'Task $id', due: due),
      );

  HabitDefinition habit(
    String id, {
    bool private = false,
    bool active = true,
  }) => habitFlossing.copyWith(id: id, private: private, active: active);

  HabitCompletionRecord record(
    String habitId,
    HabitCompletionType? type, {
    DateTime? at,
  }) => HabitCompletionRecord(
    habitId: habitId,
    dateFrom: at ?? now,
    completionType: type,
  );

  setUp(() {
    journalDb = MockJournalDb();
    when(
      () => journalDb.getTasksDueOnOrBefore(any()),
    ).thenAnswer((_) async => []);
    when(journalDb.getAllHabitDefinitions).thenAnswer((_) async => []);
    when(
      () => journalDb.getHabitCompletionRecordsInRange(
        rangeStart: DateTime(2024, 3, 13),
      ),
    ).thenAnswer((_) async => []);
  });

  Future<List<HomeWidgetDay>> build({bool showTitles = false}) async =>
      (await buildHomeWidgetSnapshot(
        journalDb: journalDb,
        now: now,
        showTitles: showTitles,
        labels: const {},
        more: (count) => '+$count more',
      )).days;

  test('counts every open task and lists the three due longest', () async {
    when(() => journalDb.getTasksDueOnOrBefore(today)).thenAnswer(
      (_) async => [
        task('today', DateTime(2024, 3, 15, 18)),
        task('old', DateTime(2024, 3)),
        task('secret', DateTime(2024, 2), private: true),
        task('yesterday', DateTime(2024, 3, 14, 23, 59)),
        task('tonight', DateTime(2024, 3, 15, 23)),
      ],
    );

    final day = (await build(showTitles: true)).first.toJson();

    expect(day['day'], '2024-03-15');
    expect(day['dueCount'], 4);
    expect(day['overdueCount'], 2);
    expect(day['tasks'], [
      {'id': 'old', 'overdue': true, 'title': 'Task old'},
      {'id': 'yesterday', 'overdue': true, 'title': 'Task yesterday'},
      {'id': 'today', 'overdue': false, 'title': 'Task today'},
    ]);
    expect(day['more'], '+1 more');

    // Without titles the same day is counts only: no task leaves the app.
    final counts = (await build()).first.toJson();
    expect(counts['dueCount'], 4);
    expect(counts['overdueCount'], 2);
    expect(counts['tasks'], isEmpty);
    expect(counts.containsKey('more'), isFalse);
  });

  test(
    "tomorrow has its own block, where today's tasks are overdue",
    () async {
      when(() => journalDb.getTasksDueOnOrBefore(today)).thenAnswer(
        (_) async => [task('today', DateTime(2024, 3, 15, 18))],
      );
      when(() => journalDb.getTasksDueOnOrBefore(tomorrow)).thenAnswer(
        (_) async => [
          task('today', DateTime(2024, 3, 15, 18)),
          task('tomorrow', DateTime(2024, 3, 16, 9)),
        ],
      );
      when(journalDb.getAllHabitDefinitions).thenAnswer(
        (_) async => [habit('done')],
      );
      when(
        () => journalDb.getHabitCompletionRecordsInRange(
          rangeStart: DateTime(2024, 3, 13),
        ),
      ).thenAnswer((_) async => [record('done', HabitCompletionType.success)]);

      final days = await build();

      expect(days.map((day) => day.day), ['2024-03-15', '2024-03-16']);
      expect(days.first.overdueCount, 0);
      expect(days.first.more, isNull);
      expect(days.first.habitsDone, 1);
      expect(days.last.dueCount, 2);
      expect(days.last.overdueCount, 1);
      // Today's completion does not carry over.
      expect(days.last.habitsDone, 0);
      expect(days.last.habitsTotal, 1);
    },
  );

  test('titles are included only when the user allows them', () async {
    when(() => journalDb.getTasksDueOnOrBefore(today)).thenAnswer(
      (_) async => [task('a', now)],
    );

    expect((await build(showTitles: true)).first.toJson()['tasks'], [
      {'id': 'a', 'overdue': false, 'title': 'Task a'},
    ]);
  });

  test('habits count succeeded and skipped as done, not failed', () async {
    when(journalDb.getAllHabitDefinitions).thenAnswer(
      (_) async => [
        habit('done'),
        habit('skipped'),
        habit('failed'),
        habit('open'),
        habit('unknown'),
        habit('pending'),
        habit('secret', private: true),
        habit('retired', active: false),
      ],
    );
    when(
      () => journalDb.getHabitCompletionRecordsInRange(
        rangeStart: DateTime(2024, 3, 13),
      ),
    ).thenAnswer(
      (_) async => [
        record('done', HabitCompletionType.success),
        record('skipped', HabitCompletionType.skip),
        record('failed', HabitCompletionType.fail),
        record('secret', HabitCompletionType.success),
        // Recorded with an outcome this version does not know, or none yet.
        record('unknown', null),
        record('pending', HabitCompletionType.open),
        record(
          'open',
          HabitCompletionType.success,
          at: DateTime(2024, 3, 14),
        ),
      ],
    );

    final day = (await build()).first;

    expect(day.habitsDone, 2);
    expect(day.habitsTotal, 6);
  });
}
