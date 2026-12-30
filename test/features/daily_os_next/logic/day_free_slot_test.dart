import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_free_slot.dart';

import '../../../helpers/entity_factories.dart';

const minutes10 = Duration(minutes: 10);

DateTime _at(int hour, [int minute = 0]) => DateTime(2026, 6, 8, hour, minute);

TimeBlock _block(
  DateTime start,
  DateTime end, {
  TimeBlockState state = TimeBlockState.committed,
}) => TimeBlock(
  id: '$start',
  title: 'Block',
  start: start,
  end: end,
  type: TimeBlockType.manual,
  state: state,
  category: const DayAgentCategory(id: 'c', name: 'Ops', colorHex: '5ED4B7'),
);

void main() {
  test('a task is planned for its estimate, or half an hour without one', () {
    expect(
      plannedMinutesOf(
        TestTaskFactory.create(estimate: const Duration(minutes: 50)),
      ),
      50,
    );
    expect(
      plannedMinutesOf(TestTaskFactory.create(estimate: Duration.zero)),
      30,
    );
  });

  group('nextFreeSlot', () {
    test('is the first quarter hour at least ten minutes away', () {
      expect(nextFreeSlot([], now: _at(9), minutes: 30), _at(9, 15));
      expect(nextFreeSlot([], now: _at(9, 5), minutes: 30), _at(9, 15));
      expect(nextFreeSlot([], now: _at(9, 6), minutes: 30), _at(9, 30));
      expect(
        nextFreeSlot(
          [],
          now: _at(9, 5).add(const Duration(milliseconds: 500)),
          minutes: 30,
        ),
        _at(9, 30),
      );
    });

    test('passes a gap that is too short, and overlapping blocks, whatever '
        'their order', () {
      final blocks = [
        _block(_at(11), _at(12)),
        _block(_at(9), _at(10, 40)),
        _block(_at(9, 30), _at(10)),
      ];
      expect(nextFreeSlot(blocks, now: _at(9), minutes: 15), _at(10, 45));
      expect(nextFreeSlot(blocks, now: _at(9), minutes: 30), _at(12));
    });

    test('a dropped block takes no time', () {
      expect(
        nextFreeSlot(
          [_block(_at(9), _at(12), state: TimeBlockState.dropped)],
          now: _at(9),
          minutes: 60,
        ),
        _at(9, 15),
      );
    });

    glados.Glados2<List<int>, int>(
      glados.ListAnys(glados.any).listWithLengthInRange(
        0,
        6,
        glados.IntAnys(glados.any).intInRange(0, 14 * 60 * 60 * 1000),
      ),
      glados.IntAnys(glados.any).intInRange(0, 14 * 60 * 60 * 1000),
      glados.ExploreConfig(numRuns: 150),
    ).test(
      'is a quarter hour ten minutes away or more, free, and over by ten',
      (starts, at) {
        final now = _at(8).add(Duration(milliseconds: at));
        final blocks = [
          for (final (index, start) in starts.indexed)
            _block(
              _at(8).add(Duration(milliseconds: start)),
              _at(8).add(
                Duration(milliseconds: start, minutes: 20 + index * 25),
              ),
            ),
        ];
        final slot = nextFreeSlot(blocks, now: now, minutes: 40);
        if (slot == null) return;
        final end = slot.add(const Duration(minutes: 40));
        expect(slot.minute % 15, 0);
        expect(slot, _at(slot.hour, slot.minute));
        expect(slot.difference(now), greaterThanOrEqualTo(minutes10));
        expect(end.isAfter(_at(22)), isFalse);
        for (final block in blocks) {
          expect(
            block.start.isBefore(end) && block.end.isAfter(slot),
            isFalse,
          );
        }
      },
      tags: 'glados',
    );

    test('ends by ten at night, or there is none', () {
      expect(nextFreeSlot([], now: _at(21, 5), minutes: 45), _at(21, 15));
      expect(nextFreeSlot([], now: _at(21, 5), minutes: 60), isNull);
      expect(nextFreeSlot([], now: _at(23, 55), minutes: 15), isNull);
    });
  });
}
