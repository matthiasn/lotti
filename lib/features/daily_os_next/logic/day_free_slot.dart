import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_timeline_models.dart';

/// How long a due task with no estimate is planned for: due work goes in
/// the plan sized or not, and half an hour is a block the user can stretch.
const dueTaskDefaultMinutes = 30;

/// How long [task] takes on the plan: its estimate, or a default.
int plannedMinutesOf(Task task) => switch (task.data.estimate?.inMinutes) {
  final minutes? when minutes > 0 => minutes,
  _ => dueTaskDefaultMinutes,
};

/// The next quarter hour from ten minutes after [now] with [minutes] free
/// between [blocks], or null when none ends by ten at night.
DateTime? nextFreeSlot(
  List<TimeBlock> blocks, {
  required DateTime now,
  required int minutes,
}) {
  final end = DateTime(now.year, now.month, now.day, 22);
  DateTime quarter(DateTime at) {
    final midnight = DateTime(at.year, at.month, at.day);
    final whole = DateTime(at.year, at.month, at.day, at.hour, at.minute);
    final minute = at.hour * 60 + at.minute + (at.isAfter(whole) ? 1 : 0);
    return midnight.copyWith(minute: (minute + 14) ~/ 15 * 15);
  }

  var from = quarter(now.add(const Duration(minutes: 10)));
  final taken = [
    for (final block in blocks)
      if (block.state != TimeBlockState.dropped && block.end.isAfter(from))
        block,
  ]..sort((a, b) => a.start.compareTo(b.start));
  final length = Duration(minutes: minutes);
  for (final block in taken) {
    if (!from.add(length).isAfter(block.start)) break;
    if (block.end.isAfter(from)) from = quarter(block.end);
  }
  return from.add(length).isAfter(end) ? null : from;
}
