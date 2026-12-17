import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/goals/logic/goal_promise.dart';

import '../../../test_data/test_data.dart';

HabitDefinition _promise(
  String id, {
  String agentId = 'goal-1',
  DateTime? updatedAt,
  bool active = true,
  DateTime? deletedAt,
}) => habitFlossing.copyWith(
  id: id,
  name: 'I walk for ten minutes',
  cue: 'When I want to skip a swim',
  goalAgentId: agentId,
  updatedAt: updatedAt ?? DateTime(2027),
  active: active,
  deletedAt: deletedAt,
);

JournalEntity _completion(
  DateTime day, [
  HabitCompletionType type = HabitCompletionType.success,
]) => testHabitCompletionEntry.copyWith(
  meta: testHabitCompletionEntry.meta.copyWith(id: 'c-$day-$type'),
  data: testHabitCompletionEntry.data.copyWith(
    dateFrom: day,
    dateTo: day,
    completionType: type,
  ),
);

void main() {
  test('a habit is a promise once it has a cue', () {
    expect(isGoalPromise(habitFlossing), isFalse);
    expect(isGoalPromise(_promise('p')), isTrue);
  });

  group('goalPromiseOf', () {
    test('finds the promise serving the goal among other habits and other '
        "goals' promises", () {
      final habits = [
        habitFlossing,
        // A habit that names the goal but has no cue is a routine, however
        // lately it changed.
        habitFlossing.copyWith(
          id: 'routine',
          goalAgentId: 'goal-1',
          updatedAt: DateTime(2028),
        ),
        _promise('other', agentId: 'goal-2'),
        _promise('mine'),
      ];
      expect(goalPromiseOf(habits, 'goal-1')?.id, 'mine');
      expect(goalPromiseOf(habits, 'goal-3'), isNull);
    });

    test('takes the one last changed when a sync left two', () {
      final habits = [
        _promise('newer', updatedAt: DateTime(2027, 1, 5)),
        _promise('older', updatedAt: DateTime(2027, 1, 2)),
      ];
      expect(goalPromiseOf(habits, 'goal-1')?.id, 'newer');
      expect(goalPromiseOf(habits.reversed, 'goal-1')?.id, 'newer');
    });

    test('two promises changed at the same instant are told apart by id, '
        'whatever order they are read in', () {
      final a = habitFlossing.copyWith(
        id: 'a',
        cue: 'When',
        goalAgentId: 'goal-1',
      );
      final b = a.copyWith(id: 'b');

      expect(goalPromiseOf([a, b], 'goal-1')?.id, 'b');
      expect(goalPromiseOf([b, a], 'goal-1')?.id, 'b');
    });

    test('a removed or switched-off promise is no promise', () {
      expect(
        goalPromiseOf([_promise('gone', deletedAt: DateTime(2027))], 'goal-1'),
        isNull,
      );
      expect(goalPromiseOf([_promise('off', active: false)], 'goal-1'), isNull);
    });
  });

  group('goalPromiseKept', () {
    // Wednesday; the calendar week began on Monday the 4th.
    final today = DateTime.utc(2027, 1, 6);

    test('counts the days of this week the promise was kept, and says '
        'whether today is one', () {
      final kept = goalPromiseKept([
        _completion(DateTime(2027, 1, 4, 9)),
        _completion(DateTime(2027, 1, 6, 21)),
        // Last week, and an entry that is no success, do not count.
        _completion(DateTime(2027, 1, 3, 9)),
        _completion(DateTime(2027, 1, 5, 9), HabitCompletionType.fail),
        _completion(DateTime(2027, 1, 5, 10), HabitCompletionType.skip),
        testTextEntry,
      ], today);
      expect(kept, (thisWeek: 2, today: true));
    });

    test('nothing kept is zero, and a day kept earlier leaves today open', () {
      expect(goalPromiseKept(const [], today), (thisWeek: 0, today: false));
      expect(
        goalPromiseKept([_completion(DateTime(2027, 1, 5, 9))], today),
        (thisWeek: 1, today: false),
      );
    });
  });

  test('the facts name the situation, the answer to it and the days kept', () {
    expect(goalPromiseFacts(_promise('p'), (thisWeek: 2, today: false)), {
      'when': 'When I want to skip a swim',
      'then': 'I walk for ten minutes',
      'keptDaysThisWeek': 2,
    });
  });
}
