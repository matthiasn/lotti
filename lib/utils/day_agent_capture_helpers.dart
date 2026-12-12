import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:timezone/timezone.dart' as tz;

/// Pure helpers shared across the day-agent capture/corpus/triage
/// collaborators. Kept free of instance state so each collaborator can
/// reuse them without depending on the others.

/// Whether [categoryId] is permitted by the [allowed] set. An empty or
/// null allow-set is treated as unrestricted.
bool categoryAllowed(String? categoryId, Set<String>? allowed) {
  if (allowed == null || allowed.isEmpty) return true;
  return categoryId != null && allowed.contains(categoryId);
}

/// Trims [value] and collapses blank-only strings to `null`.
String? blankToNull(String? value) {
  final trimmed = value?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  return trimmed;
}

/// Whether [task] is in a terminal (done/rejected) state.
bool isClosedTask(Task task) {
  const closedTaskStatuses = {'DONE', 'REJECTED'};
  return closedTaskStatuses.contains(task.data.status.toDbString);
}

/// Last millisecond before the next calendar date in the same zone.
/// Some zones skip the final hour, so 23:59 is not always on this date.
DateTime endOfDay(DateTime date) {
  final nextDay = date.day + 1;
  final midnight = switch (date) {
    tz.TZDateTime(:final location) => tz.TZDateTime(
      location,
      date.year,
      date.month,
      nextDay,
    ),
    _ when date.isUtc => DateTime.utc(date.year, date.month, nextDay),
    _ => DateTime(date.year, date.month, nextDay),
  };
  return midnight.subtract(const Duration(milliseconds: 1));
}
