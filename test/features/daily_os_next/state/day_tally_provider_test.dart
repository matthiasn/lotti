import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/daily_os_next/logic/day_goals.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_focus_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goals_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_tally_provider.dart';

import '../../../helpers/entity_factories.dart';

final _day = DateTime(2026, 6, 8);
final _at = DateTime(2026, 6, 8, 9);

Task _task(String id, {bool done = false}) => TestTaskFactory.create(
  id: id,
  title: 'Task $id',
  status: done
      ? TaskStatus.done(id: 's-$id', createdAt: _at, utcOffset: 0)
      : TaskStatus.open(id: 's-$id', createdAt: _at, utcOffset: 0),
);

DayGoal _goal(String id) =>
    (agentId: id, title: id, measured: null, verdict: null, progress: null);

void main() {
  Future<DayTally> tally({
    DayFocus? focus,
    bool loading = false,
  }) async {
    final container = ProviderContainer(
      overrides: [
        dayFocusProvider.overrideWith((ref, date) async => focus),
        configFlagProvider.overrideWith((ref, name) => Stream.value(false)),
        dayDueTasksProvider.overrideWith(
          (ref, date) async => (
            notDone: [_task('a'), _task('b')],
            done: [_task('c', done: true)],
          ),
        ),
        dayGoalsProvider.overrideWith(
          (ref, date) async => (
            open: [_goal('g1')],
            achieved: [_goal('g2'), _goal('g3')],
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    final sub = container.listen(dayTallyProvider(_day), (_, _) {});
    addTearDown(sub.close);
    if (!loading) {
      await container.read(dayFocusProvider(_day).future);
      await container.read(dayDueTasksProvider(_day).future);
      await container.read(dayGoalsProvider(_day).future);
      await pumpEventQueue();
    }
    return container.read(dayTallyProvider(_day));
  }

  test('counts what the agenda shows', () async {
    final result = await tally();

    expect(result.focusTitle, isNull);
    expect(result.focusDone, isFalse);
    expect((result.dueDone, result.dueTotal), (1, 3));
    expect((result.goalsDone, result.goalsTotal), (2, 3));
  });

  test("names the focus by its task's live title, done or not", () async {
    const item = EveningPlanItem(id: 'i', title: 'Old name', taskId: 'c');
    final done = await tally(
      focus: (item: item, task: _task('c', done: true)),
    );
    expect(done.focusTitle, 'Task c');
    expect(done.focusDone, isTrue);

    final gone = await tally(focus: (item: item, task: null));
    expect(gone.focusTitle, 'Old name');
    expect(gone.focusDone, isFalse);
    expect(gone.focusTaskId, 'c');
  });

  test('a focus kept out of sight is left out of the readout', () async {
    const item = EveningPlanItem(id: 'i', title: 'Secret', taskId: 'c');
    final task = _task('c');
    final hidden = await tally(
      focus: (
        item: item,
        task: task.copyWith(meta: task.meta.copyWith(private: true)),
      ),
    );

    expect(hidden.focusTitle, isNull);
    expect(hidden.focusTaskId, isNull);
  });

  test('a part still loading counts as empty', () async {
    final result = await tally(loading: true);

    expect(result.focusTitle, isNull);
    expect((result.dueDone, result.dueTotal), (0, 0));
    expect((result.goalsDone, result.goalsTotal), (0, 0));
  });
}
