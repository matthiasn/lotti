import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/actual_time_blocks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_missed_work_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/live_task_metadata.dart';

import '../../../widget_test_utils.dart';

final _day = DateTime(2026, 6, 8);
const _category = DayAgentCategory(id: 'c', name: 'Work', colorHex: '3366CC');

TimeBlock _block(
  String taskId,
  int start,
  int end, {
  TimeBlockState state = TimeBlockState.drafted,
}) => TimeBlock(
  id: 'b-$taskId-$start',
  title: 'Planned $taskId',
  taskId: taskId,
  start: _day.add(Duration(hours: start)),
  end: _day.add(Duration(hours: end)),
  type: TimeBlockType.ai,
  state: state,
  category: _category,
);

void main() {
  setUp(setUpTestGetIt);
  tearDown(tearDownTestGetIt);

  /// What is missed at 15:00 and, when [then] is given, at that hour, with the
  /// clock running.
  List<List<DayMissedTask>> missed(
    List<TimeBlock> blocks, {
    Map<String, LiveTaskMetadata> tasks = const {},
    FutureOr<List<TimeBlock>> Function()? recorded,
    DateTime? day,
    int? then,
    DateTime? from,
  }) {
    final seen = <List<DayMissedTask>>[];
    final start = from ?? _day.add(const Duration(hours: 15));
    fakeAsync((async) {
      final container = ProviderContainer(
        overrides: [
          currentDraftPlanProvider.overrideWith(
            (ref, date) async => DraftPlan(
              dayDate: date,
              blocks: blocks,
              bands: const [],
              capacityMinutes: 480,
              scheduledMinutes: 0,
            ),
          ),
          dailyOsActualTimeBlocksProvider.overrideWith(
            (ref, date) async => await recorded?.call() ?? const [],
          ),
          liveTaskMetadataProvider.overrideWith(
            (ref, id) async => tasks[id] ?? LiveTaskMetadata(title: 'Live $id'),
          ),
        ],
      );
      final provider = dayMissedWorkProvider(day ?? _day);
      container.listen(provider, (_, _) {});
      // The tasks are read only once the plan and the recorded time are.
      void settle() {
        for (var i = 0; i < 5; i++) {
          async.elapse(Duration.zero);
        }
      }

      settle();
      seen.add(container.read(provider));
      if (then != null) {
        async.elapse(
          _day.add(Duration(hours: then)).difference(start),
        );
        settle();
        seen.add(container.read(provider));
      }
      container.dispose();
      expect(async.pendingTimers, isEmpty);
    }, initialTime: start);
    return seen;
  }

  test('names open work that went by unrecorded, by its live title and its '
      'last block', () {
    final only = missed([
      _block('ice', 10, 11),
      _block('ice', 13, 14),
      _block('feed', 11, 12),
      _block('walk', 17, 18),
    ], recorded: () => [_block('feed', 11, 12)]).single.single;

    expect(only.taskId, 'ice');
    expect(only.title, 'Live ice');
    expect(only.block.start, DateTime(2026, 6, 8, 13));
  });

  test('a task with no name of its own goes by its block', () {
    final only = missed(
      [_block('ice', 13, 14)],
      tasks: const {'ice': LiveTaskMetadata()},
    ).single.single;
    expect(only.title, 'Planned ice');
  });

  test('leaves out closed and deleted tasks, and dropped or finished '
      'blocks', () {
    expect(
      missed(
        [
          _block('done', 9, 10),
          _block('gone', 10, 11),
          _block('dropped', 11, 12, state: TimeBlockState.dropped),
          _block('finished', 12, 13, state: TimeBlockState.completed),
        ],
        tasks: const {
          'done': LiveTaskMetadata(title: 'Done', closed: true),
          'gone': LiveTaskMetadata(missing: true),
        },
      ).single,
      isEmpty,
    );
  });

  test('claims nothing while the recorded time is still read, nor on another '
      'day', () {
    final blocks = [_block('ice', 10, 11)];
    expect(
      missed(
        blocks,
        recorded: () => Completer<List<TimeBlock>>().future,
      ).single,
      isEmpty,
    );
    expect(missed(blocks, day: DateTime(2026, 6, 7)).single, isEmpty);
  });

  test('a day watched from the evening before is read again once it begins, '
      'and claims nothing once it is over', () {
    final blocks = [_block('ice', 10, 11)];
    final [eve, during] = missed(
      blocks,
      from: DateTime(2026, 6, 7, 21),
      then: 12,
    );
    expect(eve, isEmpty);
    expect(during.single.taskId, 'ice');

    final [evening, after] = missed(blocks, then: 25);
    expect(evening, hasLength(1));
    expect(after, isEmpty);
  });

  test('goes by the block that ended last, not the one that began last', () {
    final only = missed([
      _block('ice', 9, 14),
      _block('ice', 10, 11),
    ]).single.single;
    expect(only.block.end, DateTime(2026, 6, 8, 14));
  });

  test('notices a block that ends while it is watched', () {
    final [before, after] = missed([_block('walk', 16, 17)], then: 18);
    expect(before, isEmpty);
    expect(after.single.taskId, 'walk');
  });
}
