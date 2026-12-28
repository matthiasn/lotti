import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/features/daily_os_next/logic/day_missed_blocks.dart';

void main() {
  final now = DateTime(2026, 6, 8, 15);
  ({String? taskId, DateTime end}) block(String? taskId, int endHour) =>
      (taskId: taskId, end: DateTime(2026, 6, 8, endHour));

  List<String> missed(
    List<({String? taskId, DateTime end})> blocks, {
    Set<String> recorded = const {},
  }) => missedTaskIds(blocks, recordedTaskIds: recorded, now: now);

  test('names the tasks whose time is over with nothing recorded, in plan '
      'order', () {
    expect(
      missed(
        [block('ice', 14), block('feed', 11), block('walk', 17)],
        recorded: {'feed'},
      ),
      ['ice'],
    );
    expect(missed([block('ice', 14), block('feed', 11)]), ['ice', 'feed']);
  });

  test('a task with a block still ahead is not missed yet, and one with two '
      'behind it is named once', () {
    expect(missed([block('ice', 11), block('ice', 17)]), isEmpty);
    expect(missed([block('ice', 11), block('ice', 14)]), ['ice']);
  });

  glados.Glados<List<int>>(
    glados.ListAnys(glados.any).listWithLengthInRange(
      1,
      6,
      glados.IntAnys(glados.any).intInRange(0, 24),
    ),
    glados.ExploreConfig(numRuns: 120),
  ).test(
    'in any order, a task is missed only when every block is over and nothing '
    'was recorded on it',
    (ends) {
      final blocks = [for (final hour in ends) block('ice', hour)];
      final over = ends.every((hour) => hour <= now.hour);
      expect(missed(blocks), over ? ['ice'] : isEmpty);
      expect(missed(blocks, recorded: {'ice'}), isEmpty);
    },
    tags: 'glados',
  );

  test('a block that ends right now is over; one without a task never '
      'counts', () {
    expect(missed([block('ice', 15), block(null, 11), block('', 11)]), ['ice']);
  });
}
