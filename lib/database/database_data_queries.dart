part of 'database.dart';

/// Typed data reads for [JournalDb]: measurements, habit completions,
/// quantitative entries, workouts, and surveys.
mixin _JournalDbDataQueries on _$JournalDb, _JournalDbConfigFlags {
  Future<List<JournalEntity>> getMeasurementsByType({
    required String type,
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) async {
    final res = await measurementsByType(type, rangeStart, rangeEnd).get();
    return res.map(fromDbEntity).toList();
  }

  /// Every measurement of [type] in the window, private ones included.
  ///
  /// For the search reindex that follows a definition edit, not for display:
  /// the private flag is a display preference, and an index rebuilt from the
  /// visible rows only would leave the hidden ones searchable by stale text.
  Future<List<JournalEntity>> getMeasurementsByTypeIncludingPrivate({
    required String type,
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) async {
    final res = await measurementsByTypeAllPrivate(
      type,
      rangeStart,
      rangeEnd,
    ).get();
    return res.map(fromDbEntity).toList();
  }

  /// Returns habit completions for [habitId] in the inclusive
  /// [rangeStart]/[rangeEnd] window.
  ///
  /// Raw database rows are converted to journal entities and collapsed with
  /// [latestHabitCompletionsByDay], so callers get the one completion that
  /// settles each day instead of every stored completion row.
  Future<List<JournalEntity>> getHabitCompletionsByHabitId({
    required String habitId,
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) async {
    final res = await habitCompletionsByHabitId(
      habitId,
      rangeStart,
      rangeEnd,
    ).get();
    return latestHabitCompletionsByDay(res.map(fromDbEntity));
  }

  /// [getHabitCompletionsByHabitId] with private completions included.
  ///
  /// Guards automatic and quick completions against overwriting a private
  /// outcome even when private entries are hidden. Never display these rows.
  Future<List<JournalEntity>> getHabitCompletionsByHabitIdIncludingPrivate({
    required String habitId,
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) async {
    final res = await habitCompletionsByHabitIdAllPrivate(
      habitId,
      rangeStart,
      rangeEnd,
    ).get();
    return latestHabitCompletionsByDay(res.map(fromDbEntity));
  }

  /// Latest habit completion per habit/day since [rangeStart], projected to
  /// the outcome, its attribution, calendar time and winning edit instant.
  ///
  /// Returns one winning row per habit/day — the order of
  /// `compareHabitCompletionPrecedence`: a person's entry above an automatic
  /// one, then the latest write — without ever putting the `serialized`
  /// payload on the wire.
  ///
  /// That payload is the cost. The 2026-06/07 slow-query logs put the
  /// full-entity version at 636 ms average, while the SQL measures ~29 ms on a
  /// comparable 10,000-row / 1,460-result data set. The difference is ~20
  /// columns per row, including the fat JSON blob, crossing the isolate port —
  /// which the interceptor measures, because it wraps the executor on the
  /// calling side. Decoding those blobs into `JournalEntity` then costs the
  /// *calling* isolate more work on top, outside the measurement.
  ///
  /// The day comes from the **serialized** `meta.dateFrom`, not the
  /// `date_from` column. They are the same instant, but not the same wall
  /// clock: the column is stored as a Unix epoch and reconstructed in the
  /// reader's zone, while `meta.dateFrom` is a naive local timestamp that keeps
  /// the wall clock it was recorded with. A completion entered at 23:30 in
  /// Berlin and later read in Auckland reconstructs from the column as 11:30
  /// the *next* day — moving it between heatmap cells, "completed today"
  /// buckets and streak windows.
  ///
  /// The winner is picked in Dart, by `compareHabitCompletionPrecedenceKeys`
  /// over the serialized write times. A window in SQL ranked whole-second
  /// columns and grouped by the column's day, so it settled some days
  /// differently from every other reader of the same rows. A day rarely holds
  /// more than one completion, so the rows that cross are about the winners.
  ///
  /// See `docs/perf/2026-09-05-habit-refreshes.md`.
  Future<List<HabitCompletionRecord>> getHabitCompletionRecordsInRange({
    required DateTime rangeStart,
  }) async {
    final rows = await customSelect(
      r'''
        SELECT
          id,
          created_at,
          updated_at,
          date_to,
          json_extract(serialized, '$.data.habitId') AS habit_id,
          json_extract(serialized, '$.meta.dateFrom') AS recorded_at,
          json_extract(serialized, '$.meta.updatedAt') AS meta_updated_at,
          json_extract(serialized, '$.meta.utcOffset') AS utc_offset,
          json_extract(serialized, '$.meta.createdAt') AS meta_created_at,
          json_extract(serialized, '$.meta.dateTo') AS meta_date_to,
          json_extract(serialized, '$.data.completionType') AS completion_type,
          json_extract(serialized, '$.data.source') AS source,
          json_extract(serialized, '$.data.autoCompleteReason') AS auto_reason
        FROM journal
        WHERE type = 'HabitCompletionEntry'
          AND private IN (
            0,
            (SELECT status FROM config_flags WHERE name = 'private')
          )
          AND date_from >= ?
          AND deleted = FALSE
      ''',
      variables: [Variable<DateTime>(rangeStart)],
      readsFrom: {journal, configFlags},
    ).get();

    // Both projected fields come from `json_extract`, so a row whose payload is
    // missing `data.habitId` or `meta.dateFrom` yields NULL rather than
    // failing the query. Such a row cannot be placed on the heatmap at all, so
    // it is skipped — same principle as an unrecognised completion type: one
    // malformed row must not take out every habit's history. A missing write
    // time falls back to its column.
    final winners =
        <String, (HabitCompletionPrecedence, HabitCompletionRecord)>{};
    for (final row in rows) {
      final habitId = row.readNullable<String>('habit_id');
      final recordedAt = row.readNullable<String>('recorded_at');
      if (habitId == null || recordedAt == null) continue;
      final dateFrom = DateTime.tryParse(recordedAt);
      if (dateFrom == null) continue;
      DateTime written(String json, String column) =>
          DateTime.tryParse(row.readNullable<String>(json) ?? '') ??
          row.read<DateTime>(column);
      final source = _habitCompletionSourceFromDb(
        row.readNullable<String>('source'),
      );
      final precedence = (
        source: source,
        updatedAt: written('meta_updated_at', 'updated_at'),
        utcOffset: row.readNullable<int>('utc_offset'),
        createdAt: written('meta_created_at', 'created_at'),
        dateTo: written('meta_date_to', 'date_to'),
        id: row.read<String>('id'),
      );
      final key = habitDayKey(habitId, dateFrom);
      final existing = winners[key];
      if (existing != null &&
          compareHabitCompletionPrecedenceKeys(existing.$1, precedence) >= 0) {
        continue;
      }
      winners[key] = (
        precedence,
        HabitCompletionRecord(
          habitId: habitId,
          dateFrom: dateFrom,
          writtenAt: editInstant(precedence.updatedAt, precedence.utcOffset),
          completionType: _habitCompletionTypeFromDb(
            row.readNullable<String>('completion_type'),
          ),
          source: source,
          autoCompleteReason: row.readNullable<String>('auto_reason'),
        ),
      );
    }
    return [for (final (_, record) in winners.values) record]..sort((a, b) {
      final byDay = a.dateFrom.compareTo(b.dateFrom);
      return byDay != 0 ? byDay : a.habitId.compareTo(b.habitId);
    });
  }

  /// Maps the serialized enum name back to [HabitCompletionSource]; missing
  /// (pre-field entries) and unknown values are manual, matching the
  /// entity's own JSON default.
  HabitCompletionSource _habitCompletionSourceFromDb(String? value) =>
      HabitCompletionSource.values.firstWhere(
        (source) => source.name == value,
        orElse: () => HabitCompletionSource.manual,
      );

  /// Maps the serialized enum name back to [HabitCompletionType].
  ///
  /// An unknown value decodes to `null` rather than throwing, so one completion
  /// type synced from a newer peer cannot take out the whole heatmap.
  ///
  /// `null` is not a synonym for success. It is the same value legacy entries
  /// written before the field existed already carry, and the consumers treat it
  /// as **recorded, but not a success**: it lands in `allByDay` and the
  /// heatmap's denominator, while staying out of streaks, `successfulByDay`,
  /// `successfulToday` and the heatmap's success numerator. An unknown type
  /// therefore closes the habit for the day without counting toward its
  /// success rate.
  ///
  /// That split is pre-existing behaviour for legacy `null`s, not something
  /// this projection introduced. Giving unknown types their own sentinel with
  /// defined semantics is a product decision, not a read-path one.
  static HabitCompletionType? _habitCompletionTypeFromDb(String? value) {
    if (value == null) return null;
    for (final type in HabitCompletionType.values) {
      if (type.name == value) return type;
    }
    return null;
  }

  Future<List<JournalEntity>> getQuantitativeByType({
    required String type,
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) async {
    final res = await quantitativeByType(type, rangeStart, rangeEnd).get();

    return res.map(fromDbEntity).toList();
  }

  /// Every quantitative entry of [type] in the window, private ones included.
  ///
  /// For the sleep repair sweep, not for display: a repair that walks only
  /// the visible rows leaves the hidden ones unrepaired.
  Future<List<JournalEntity>> getQuantitativeByTypeIncludingPrivate({
    required String type,
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) async {
    final res = await quantitativeByTypeAllPrivate(
      type,
      rangeStart,
      rangeEnd,
    ).get();
    return res.map(fromDbEntity).toList();
  }

  /// The newest stored entry of [type], private ones included: the health
  /// import's checkpoint for its next delta, never shown to the user. Gating
  /// it on the private flag would re-import up to the default window whenever
  /// the newest sample happens to be private.
  Future<QuantitativeEntry?> latestQuantitativeByType(String type) async {
    final dbEntities = await latestQuantByType(type).get();
    if (dbEntities.isEmpty) {
      DevLogger.log(
        name: 'JournalDb',
        message: 'latestQuantitativeByType no result for $type',
      );
      return null;
    }
    return fromDbEntity(dbEntities.first) as QuantitativeEntry;
  }

  /// The newest stored workout, private ones included: the health import's
  /// checkpoint for its next workout delta, never shown to the user.
  Future<WorkoutEntry?> latestWorkout() async {
    final dbEntities = await findLatestWorkout().get();
    if (dbEntities.isEmpty) {
      DevLogger.log(name: 'JournalDb', message: 'no workout found');
      return null;
    }
    return fromDbEntity(dbEntities.first) as WorkoutEntry;
  }

  Future<List<JournalEntity>> getSurveyCompletionsByType({
    required String type,
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) async {
    final res = await surveysByType(type, rangeStart, rangeEnd).get();
    return res.map(fromDbEntity).toList();
  }

  Future<List<JournalEntity>> getWorkouts({
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) async {
    final res = await workouts(rangeStart, rangeEnd).get();
    return res.map(fromDbEntity).toList();
  }

  /// Workouts of one [workoutType] (the raw imported string, stored as the
  /// row's `subtype`) that *started* in `[rangeStart, rangeEnd)`, newest
  /// first — a workout crossing midnight belongs to the day it began.
  Future<List<JournalEntity>> getWorkoutsByType({
    required String workoutType,
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) async {
    final res = await workoutsByType(workoutType, rangeStart, rangeEnd).get();
    return res.map(fromDbEntity).toList();
  }

  /// The distinct workout types present in the journal, sorted. Workout type
  /// strings changed spelling with the import eras, so consumers normalise:
  /// the habit picker canonicalises and de-duplicates (`workoutTypesProvider`)
  /// and the signal reader matches a chosen activity across every spelling.
  Future<List<String>> getWorkoutTypes() async {
    final types = await workoutTypes().get();
    return types.nonNulls.toList();
  }
}
