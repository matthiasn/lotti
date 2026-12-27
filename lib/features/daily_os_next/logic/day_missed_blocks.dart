/// The task ids of a day's plan whose time went by untouched as of [now], in
/// plan order: every block of the task has ended and no time was recorded on
/// it that day ([recordedTaskIds]). Whether the task is still open is for the
/// caller to check. Counted, not judged: time spent without a recording is
/// time this cannot see.
List<String> missedTaskIds(
  Iterable<({String? taskId, DateTime end})> blocks, {
  required Set<String> recordedTaskIds,
  required DateTime now,
}) {
  final lastEnds = <String, DateTime>{};
  for (final (:taskId, :end) in blocks) {
    if (taskId == null || taskId.isEmpty) continue;
    final last = lastEnds[taskId];
    if (last == null || end.isAfter(last)) lastEnds[taskId] = end;
  }
  return [
    for (final MapEntry(key: taskId, value: end) in lastEnds.entries)
      if (!end.isAfter(now) && !recordedTaskIds.contains(taskId)) taskId,
  ];
}
