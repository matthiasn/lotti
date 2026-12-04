import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/utils/date_utils_extension.dart';
import 'package:lotti/utils/stored_instant.dart';

/// Stable key for the daily last-write-wins habit completion contract.
String habitCompletionDayKey(HabitCompletionEntry entry) =>
    habitDayKey(entry.data.habitId, entry.meta.dateFrom);

/// The habit/day [habitId] recorded at [dateFrom] settles: the day of the
/// recorded wall clock, as every consumer reads it.
String habitDayKey(String habitId, DateTime dateFrom) =>
    '$habitId:${dateFrom.ymd}';

/// The fields that decide which completion settles a habit/day, read from a
/// whole entry ([habitCompletionPrecedenceOf]) or from the columns the
/// heatmap query projects, so both apply one rule.
typedef HabitCompletionPrecedence = ({
  HabitCompletionSource source,
  DateTime updatedAt,
  int? utcOffset,
  DateTime createdAt,
  DateTime dateTo,
  String id,
});

HabitCompletionPrecedence habitCompletionPrecedenceOf(
  HabitCompletionEntry entry,
) => (
  source: entry.data.source,
  updatedAt: entry.meta.updatedAt,
  utcOffset: entry.meta.utcOffset,
  createdAt: entry.meta.createdAt,
  dateTo: entry.meta.dateTo,
  id: entry.meta.id,
);

/// Orders the completions of one habit/day by which one settles the day: a
/// person's own entry above any automatic one, then write recency.
///
/// The auto-completion engine only fills a day it sees empty, but another
/// device may have recorded the day before that record syncs. Pure recency
/// would then let the later automatic success replace the person's skip on
/// every replica — the counterexample `specs/tla/HabitDaySettlement.tla`
/// finds under its "recency" order. Ranking the source first keeps "manual
/// beats auto" true across devices, not only on the one that wrote.
///
/// Write recency is the instant `updatedAt` names ([editInstant]), not its
/// wall clock: an edit stamped 10:00 in Berlin is earlier than one stamped
/// 09:30 in UTC, on every device. Tie-breakers keep legacy rows deterministic
/// even when old imports have coarse timestamps, and the id makes this a
/// total order, so every replica settles the same rows the same way.
/// `getHabitCompletionRecordsInRange` ranks its rows with this comparator.
int compareHabitCompletionPrecedence(
  HabitCompletionEntry a,
  HabitCompletionEntry b,
) => compareHabitCompletionPrecedenceKeys(
  habitCompletionPrecedenceOf(a),
  habitCompletionPrecedenceOf(b),
);

/// [compareHabitCompletionPrecedence] over the deciding fields alone.
int compareHabitCompletionPrecedenceKeys(
  HabitCompletionPrecedence a,
  HabitCompletionPrecedence b,
) {
  final sourceCompare = _sourceRank(a.source).compareTo(_sourceRank(b.source));
  if (sourceCompare != 0) return sourceCompare;

  final updatedAtCompare = editInstant(
    a.updatedAt,
    a.utcOffset,
  ).compareTo(editInstant(b.updatedAt, b.utcOffset));
  if (updatedAtCompare != 0) return updatedAtCompare;

  final createdAtCompare = a.createdAt.compareTo(b.createdAt);
  if (createdAtCompare != 0) return createdAtCompare;

  final dateToCompare = a.dateTo.compareTo(b.dateTo);
  if (dateToCompare != 0) return dateToCompare;

  return a.id.compareTo(b.id);
}

int _sourceRank(HabitCompletionSource source) =>
    source == HabitCompletionSource.auto ? 0 : 1;

/// Returns one habit completion per habit/day: the one that settles it under
/// [compareHabitCompletionPrecedence].
List<HabitCompletionEntry> latestHabitCompletionsByDay(
  Iterable<JournalEntity> entities,
) {
  final latestByDay = <String, HabitCompletionEntry>{};

  for (final entity in entities) {
    if (entity is! HabitCompletionEntry) continue;

    final key = habitCompletionDayKey(entity);
    final existing = latestByDay[key];
    if (existing == null ||
        compareHabitCompletionPrecedence(existing, entity) < 0) {
      latestByDay[key] = entity;
    }
  }

  return latestByDay.values.toList()..sort((a, b) {
    final dateFromCompare = a.meta.dateFrom.compareTo(b.meta.dateFrom);
    if (dateFromCompare != 0) return dateFromCompare;

    return a.data.habitId.compareTo(b.data.habitId);
  });
}
