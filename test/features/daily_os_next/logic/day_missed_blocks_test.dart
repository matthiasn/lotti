import 'package:flutter_test/flutter_test.dart';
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

  test('a block that ends right now is over; one without a task never '
      'counts', () {
    expect(missed([block('ice', 15), block(null, 11), block('', 11)]), ['ice']);
  });
}
