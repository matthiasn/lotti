part of 'database.dart';

/// Journal-entity read paths for [JournalDb]: by-id lookups (with
/// microtask coalescing), bulk fetches, filtered list queries, calendar
/// range reads (also coalesced), and the vector-clock streams used by
/// sync backfill.
mixin _JournalDbJournalQueries on _$JournalDb, _JournalDbConfigFlags {
  /// Recordings nothing holds: live audio entries dated on or after [since]
  /// that no entry links to and that belong to no Daily OS day, newest
  /// first, at most [limit], as far as the private flag lets the user see.
  ///
  /// A recording made inside a task, an event or a chat is linked from it,
  /// and one made for a day's plan carries that day's id; what is left is a
  /// voice note that only ever reached the logbook. A hidden link still
  /// counts: someone filed the recording and then tidied the link away. A
  /// removed link (a tombstone, `deletedAt` set) does not.
  ///
  /// [excludeIds] are left out before [limit] is applied, so a caller that
  /// hides some of them still gets [limit] rows without over-fetching.
  Future<List<JournalAudio>> getUnlinkedAudioSince(
    DateTime since, {
    required int limit,
    Set<String> excludeIds = const {},
  }) async {
    final privateStatuses = await _visiblePrivateStatuses();
    final variables = <Variable<Object>>[
      Variable<DateTime>(since),
      Variable<int>(limit),
    ];
    final buffer = StringBuffer()
      ..write('SELECT * FROM journal ')
      ..write("WHERE type = 'JournalAudio' ")
      ..write('AND deleted = FALSE ')
      ..write('AND day_id IS NULL ')
      ..write('AND date_from >= ?1 ')
      ..write('AND NOT EXISTS (')
      ..write('SELECT 1 FROM linked_entries ')
      ..write('WHERE linked_entries.to_id = journal.id ')
      // A removed link stays in the table as a tombstone; it holds nothing.
      ..write(r"AND json_extract(linked_entries.serialized, '$.deletedAt') ")
      ..write('IS NULL) ');
    if (!_matchesAllPrivateStates(privateStatuses)) {
      buffer.write('AND private IN (');
      for (var i = 0; i < privateStatuses.length; i++) {
        if (i > 0) buffer.write(', ');
        variables.add(Variable<bool>(privateStatuses[i]));
        buffer.write('?${variables.length}');
      }
      buffer.write(') ');
    }
    if (excludeIds.isNotEmpty) {
      buffer.write('AND id NOT IN (');
      var first = true;
      for (final id in excludeIds) {
        if (!first) buffer.write(', ');
        first = false;
        variables.add(Variable<String>(id));
        buffer.write('?${variables.length}');
      }
      buffer.write(') ');
    }
    buffer.write('ORDER BY date_from DESC LIMIT ?2');
    final rows = await customSelect(
      buffer.toString(),
      variables: variables,
      readsFrom: {journal, linkedEntries},
    ).asyncMap(journal.mapFromRow).get();
    return rows
        .map(fromDbEntity)
        .whereType<JournalAudio>()
        .toList(growable: false);
  }

  /// All live Daily OS audio entries for [dayId] the private flag lets the
  /// user see, served by the denormalized `idx_journal_day_audio` index
  /// rather than scanning serialized rows.
  Future<List<JournalAudio>> getDayAudioEntries(String dayId) async {
    final privateStatuses = await _visiblePrivateStatuses();
    final rows =
        await (select(journal)
              ..where(
                (row) =>
                    row.type.equals('JournalAudio') &
                    row.deleted.equals(false) &
                    row.dayId.equals(dayId) &
                    row.private.isIn(privateStatuses),
              )
              ..orderBy([
                (row) => OrderingTerm.asc(row.dateFrom),
                (row) => OrderingTerm.asc(row.id),
              ]))
            .get();
    return rows.map(fromDbEntity).whereType<JournalAudio>().toList();
  }

  Future<JournalDbEntity?> entityById(String id) async {
    final res =
        await (select(journal)
              ..where((t) => t.id.equals(id))
              ..where((t) => t.deleted.equals(false)))
            .get();

    return res.firstOrNull;
  }

  Future<JournalEntity?> journalEntityById(String id) async {
    final dbEntity = await _coalesceEntityById(id);
    if (dbEntity != null) {
      return fromDbEntity(dbEntity);
    }
    return null;
  }

  /// The stored row for [id], soft-deleted or not.
  ///
  /// A deletion is a version of the entry like any other, so everything that
  /// orders versions — the write decision, the sync receive, backfill —
  /// reads with this rather than with [entityById], which hides it (ADR
  /// 0083). A direct query, never coalesced, so it can run inside a write
  /// transaction.
  Future<JournalDbEntity?> entityByIdIncludingDeleted(String id) {
    return (select(journal)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  /// Whether the live row stored for [id] carries exactly [vectorClock]: the
  /// precondition of a write built on that row, which must not replace a
  /// version that was stored after it was read. A direct query, so it can
  /// run inside the write's transaction.
  Future<bool> isStoredVersion(String id, VectorClock? vectorClock) async {
    final row = await entityById(id);
    return row != null && fromDbEntity(row).meta.vectorClock == vectorClock;
  }

  /// [entityByIdIncludingDeleted], deserialized.
  Future<JournalEntity?> journalEntityByIdIncludingDeleted(String id) async {
    final dbEntity = await entityByIdIncludingDeleted(id);
    return dbEntity == null ? null : fromDbEntity(dbEntity);
  }

  // Microtask-coalescing state for `journalEntityById`. Riverpod
  // `FutureProvider.autoDispose.family` shapes (e.g.
  // `taskLiveDataProvider`) spin up one provider per visible row in a
  // scrolling list; when a tasks page mounts ~30 rows simultaneously,
  // each fires its own single-id read. The cluster shows up in the
  // super-slow log as ~30 nearly-identical `WHERE id = ? AND deleted = ?`
  // selects all reporting the same elapsed time — they're queued behind
  // each other in the read pool, not actually slow per row. The
  // coalescer merges every concurrent caller in one microtask wave into
  // one bulk `journalEntitiesByIdsUnorderedAllPrivate` round-trip; each
  // caller picks its own id out of the resulting map.
  //
  // Only the public `journalEntityById` is coalesced. `entityById` (the
  // internal read used inside `upsertJournalDbEntity`'s pre-write check)
  // stays direct so it sees a strict snapshot rather than joining a
  // microtask wave outside the write transaction.
  _PendingEntityByIdWave? _pendingEntityByIdWave;

  /// Single-shot bulk fetch executed by the entity-by-id coalescer.
  /// Extracted as a protected seam so tests can count DB round-trips
  /// and inject failures without depending on a query interceptor.
  @protected
  @visibleForTesting
  Future<List<JournalDbEntity>> runEntitiesByIdsFetch(Set<String> ids) {
    return journalEntitiesByIdsUnorderedAllPrivate(ids.toList()).get();
  }

  Future<JournalDbEntity?> _coalesceEntityById(String id) {
    final wave = _pendingEntityByIdWave ??= _PendingEntityByIdWave();
    wave.mergedIds.add(id);
    if (!wave.scheduled) {
      wave.scheduled = true;
      scheduleMicrotask(() async {
        _pendingEntityByIdWave = null;
        try {
          final entities = await runEntitiesByIdsFetch(wave.mergedIds);
          wave.completer.complete(<String, JournalDbEntity>{
            for (final entity in entities) entity.id: entity,
          });
        } catch (error, stack) {
          wave.completer.completeError(error, stack);
        }
      });
    }
    return wave.completer.future.then((map) => map[id]);
  }

  /// Bulk-fetches the [JournalEntity] for each id in [ids], returning a
  /// map keyed by entry id. Bypasses the privacy filter (sync needs every
  /// entry, including private ones) and skips deleted rows. Used by the
  /// outbox bundler to avoid an N+1 fan-out when a single bundle covers
  /// up to `SyncTuning.outboxBundleMaxSize` children, and by the inbound
  /// bundle unpacker for the same reason.
  ///
  /// Chunks the id list into [_sqliteInListChunk]-sized batches so a
  /// caller passing a long list (well above what an outbox bundle ever
  /// produces) cannot blow past SQLite's bind-variable cap.
  Future<Map<String, JournalEntity>> journalEntityMapForIds(
    Iterable<String> ids,
  ) async {
    final idList = ids.toSet().toList(growable: false);
    if (idList.isEmpty) {
      return const <String, JournalEntity>{};
    }
    final result = <String, JournalEntity>{};
    for (var i = 0; i < idList.length; i += _sqliteInListChunk) {
      final end = (i + _sqliteInListChunk).clamp(0, idList.length);
      final chunk = idList.sublist(i, end);
      final dbEntities = await journalEntitiesByIdsUnorderedAllPrivate(
        chunk,
      ).get();
      for (final dbEntity in dbEntities) {
        result[dbEntity.id] = fromDbEntity(dbEntity);
      }
    }
    return result;
  }

  /// The live checklist items whose back-link names one of [checklistIds]
  /// first — the items those checklists show, whatever their lists hold
  /// (ADR 0105). Private items included, as for every checklist read. A row
  /// that cannot be read is skipped rather than failing the read. Chunked
  /// like [journalEntityMapForIds].
  Future<List<ChecklistItem>> checklistItemsNaming(
    Iterable<String> checklistIds,
  ) async {
    final idList = checklistIds.toSet().toList(growable: false);
    final result = <ChecklistItem>[];
    for (var i = 0; i < idList.length; i += _sqliteInListChunk) {
      final end = (i + _sqliteInListChunk).clamp(0, idList.length);
      final chunk = idList.sublist(i, end);
      // The expression and the WHERE repeat idx_journal_checklist_item_home's.
      // Pinned: the planner weighs the row's width, and one more column on the
      // table made it walk every checklist item through idx_journal_browse.
      final rows = await customSelect(
        'SELECT * FROM journal INDEXED BY idx_journal_checklist_item_home '
        "WHERE type = 'ChecklistItem' AND deleted = FALSE "
        'AND json_valid(serialized) '
        r"AND json_extract(serialized, '$.data.linkedChecklists[0]') "
        'IN (${List.filled(chunk.length, '?').join(', ')})',
        variables: [for (final id in chunk) Variable.withString(id)],
        readsFrom: {journal},
      ).asyncMap(journal.mapFromRow).get();
      for (final row in rows) {
        try {
          if (fromDbEntity(row) case final ChecklistItem item) result.add(item);
        } catch (_) {
          // An unreadable row names no checklist a reader can show.
        }
      }
    }
    return result;
  }

  /// Bulk-fetches journal entities for outbound sync, including soft-deleted
  /// rows so deletion tombstones can be serialized and delivered to peers.
  ///
  /// Most application reads intentionally hide deleted rows and should use
  /// [journalEntityMapForIds]. The outbox is different: a locally deleted
  /// entity is still a real sync payload. Treating it as absent makes a whole
  /// bundle retry until its cap and increments retries for valid siblings.
  Future<Map<String, JournalEntity>> journalEntityMapForIdsIncludingDeleted(
    Iterable<String> ids,
  ) async {
    final idList = ids.toSet().toList(growable: false);
    if (idList.isEmpty) {
      return const <String, JournalEntity>{};
    }
    final result = <String, JournalEntity>{};
    for (var i = 0; i < idList.length; i += _sqliteInListChunk) {
      final end = (i + _sqliteInListChunk).clamp(0, idList.length);
      final chunk = idList.sublist(i, end);
      final dbEntities = await (select(
        journal,
      )..where((row) => row.id.isIn(chunk))).get();
      for (final dbEntity in dbEntities) {
        result[dbEntity.id] = fromDbEntity(dbEntity);
      }
    }
    return result;
  }

  Future<List<JournalEntity>> getJournalEntities({
    required List<String> types,
    required List<bool> starredStatuses,
    required List<bool> privateStatuses,
    required List<int> flaggedStatuses,
    required List<String>? ids,
    Set<String>? categoryIds,
    int limit = 500,
    int offset = 0,
  }) async {
    final res = await _selectJournalEntities(
      types: types,
      starredStatuses: starredStatuses,
      privateStatuses: privateStatuses,
      flaggedStatuses: flaggedStatuses,
      categoryIds: categoryIds?.toList(),
      ids: ids,
      limit: limit,
      offset: offset,
    ).get();
    return res.map(fromDbEntity).toList();
  }

  /// The live entries of [type] that began from [from] up to [to], newest first.
  Future<List<JournalEntity>> getEntriesMadeBetween({
    required String type,
    required DateTime from,
    required DateTime to,
    required bool showPrivate,
  }) async {
    final rows =
        await (select(journal)
              ..where(
                (row) =>
                    row.deleted.equals(false) &
                    row.type.equals(type) &
                    row.dateFrom.isBiggerOrEqualValue(from) &
                    row.dateFrom.isSmallerThanValue(to) &
                    row.private.isIn([false, if (showPrivate) true]),
              )
              ..orderBy([(row) => OrderingTerm.desc(row.dateFrom)]))
            .get();
    return rows.map(fromDbEntity).toList();
  }

  /// When the first event, check-in, recording or tracked time [before] a date
  /// was, and the calendar years that hold any, the newest first. A recording of
  /// January that is filed under a day of the year before counts for that one.
  /// Imported posts count too, unless [withPosts] is false; with
  /// [onlyPicturedPosts] only those with a photo or a video, and the day of joining.
  Future<({DateTime? first, List<int> years})> getEntryYears({
    required DateTime before,
    required bool showPrivate,
    bool withPosts = true,
    bool onlyPicturedPosts = false,
  }) async {
    // Tracked time is by far the most of it, and has an index of its own that
    // holds all that is asked here.
    final rows = await customSelect(
      r'''
        SELECT
          CAST(COALESCE(
            filed,
            strftime('%Y', date_from, 'unixepoch', 'localtime')
          ) AS INTEGER) AS year,
          MIN(date_from) AS first
        FROM (
          SELECT date_from, NULL AS filed FROM journal INDEXED BY idx_journal_insights_time
          WHERE type = 'JournalEntry' AND deleted = FALSE
            AND date_from < ?1 AND date_to > date_from
            AND private IN (FALSE, ?2)
          UNION ALL
          SELECT date_from, CASE
            WHEN type = 'JournalAudio' AND
              strftime('%m', date_from, 'unixepoch', 'localtime') = '01'
            THEN substr(json_extract(serialized, '$.data.referencedDay'), 1, 4)
          END AS filed
          FROM journal
          WHERE type IN
              ('JournalEvent', 'CheckIn', 'JournalAudio', 'SocialPost')
            AND (type != 'SocialPost' OR ?3 AND (
              NOT ?4
              OR json_extract(serialized, '$.data.kind') = 'joined'
              OR EXISTS (
                SELECT 1 FROM linked_entries
                JOIN journal AS picture ON picture.id = linked_entries.to_id
                WHERE linked_entries.from_id = journal.id
                  AND linked_entries.hidden = FALSE
                  AND picture.type IN ('JournalImage', 'JournalVideo')
                  AND picture.deleted = FALSE
                  AND picture.private IN (FALSE, ?2)
              )
            ))
            AND deleted = FALSE
            AND date_from < ?1
            AND private IN (FALSE, ?2)
        )
        GROUP BY year
        ORDER BY year DESC
      ''',
      variables: [
        Variable<DateTime>(before),
        Variable<bool>(showPrivate),
        Variable<bool>(withPosts),
        Variable<bool>(onlyPicturedPosts),
      ],
      readsFrom: {journal, linkedEntries},
    ).get();
    return (
      first: rows.map((row) => row.read<DateTime>('first')).minOrNull,
      years: [for (final row in rows) row.read<int>('year')],
    );
  }

  /// The events that touch [start] to [end] (exclusive), the first to start
  /// first; private ones only while they are shown.
  Future<List<JournalEvent>> getEventsBetween(
    DateTime start,
    DateTime end,
  ) async {
    final privateStatuses = await _visiblePrivateStatuses();
    final rows =
        await (select(journal)
              ..where(
                (t) =>
                    t.type.equals('JournalEvent') &
                    t.deleted.equals(false) &
                    t.private.isIn(privateStatuses) &
                    t.dateFrom.isSmallerThanValue(end) &
                    // One that ends as the range starts is not in it, one
                    // without a length at that moment is.
                    (t.dateTo.isBiggerThanValue(start) |
                        t.dateFrom.isBiggerOrEqualValue(start)),
              )
              ..orderBy([
                (t) => OrderingTerm.asc(t.dateFrom),
                (t) => OrderingTerm.asc(t.id),
              ]))
            .get();
    return rows.map(fromDbEntity).whereType<JournalEvent>().toList();
  }

  Future<List<JournalEntity>> getJournalEntitiesForIds(
    Set<String> ids,
  ) async {
    if (ids.isEmpty) {
      return const <JournalEntity>[];
    }
    final idList = ids.toList(growable: false);
    final dbEntities =
        await _queryWithPrivateFilter(
            allPrivate: () =>
                journalEntitiesByIdsUnorderedAllPrivate(idList).get(),
            filtered: (s) => journalEntitiesByIdsUnordered(idList, s).get(),
          )
          ..sort((a, b) {
            final dateCompare = b.dateFrom.compareTo(a.dateFrom);
            if (dateCompare != 0) return dateCompare;
            return a.id.compareTo(b.id);
          });
    return dbEntities.map(fromDbEntity).toList();
  }

  /// Fetches journal rows by id including soft-deleted tombstones, whatever
  /// the privacy toggle says.
  ///
  /// Demo reseed protection uses this inventory to distinguish a deleted
  /// seeded row from an untouched world before replacing stale seed content;
  /// the embedding reconciler, to find stored vectors whose entry is gone or
  /// hashes differently now.
  Future<List<JournalEntity>> getJournalEntitiesForIdsIncludingDeleted(
    Set<String> ids,
  ) async {
    if (ids.isEmpty) return const <JournalEntity>[];
    final placeholders = List.filled(ids.length, '?').join(', ');
    final rows = await customSelect(
      'SELECT * FROM journal WHERE id IN ($placeholders)',
      variables: [for (final id in ids) Variable<String>(id)],
      readsFrom: {journal},
    ).asyncMap(journal.mapFromRow).get();
    return rows.map(fromDbEntity).toList(growable: false);
  }

  Future<List<JournalEntity>> getJournalEntitiesForIdsUnordered(
    Set<String> ids,
  ) async {
    if (ids.isEmpty) {
      return const <JournalEntity>[];
    }
    final idList = ids.toList(growable: false);
    final dbEntities = await _queryWithPrivateFilter(
      allPrivate: () => journalEntitiesByIdsUnorderedAllPrivate(idList).get(),
      filtered: (s) => journalEntitiesByIdsUnordered(idList, s).get(),
    );
    return dbEntities.map(fromDbEntity).toList();
  }

  Future<List<String>> getJournalEntityIdsSortedByDateFromDesc(
    Iterable<String> ids,
  ) {
    final idList = ids.toSet().toList(growable: false);
    if (idList.isEmpty) {
      return Future.syncValue(const <String>[]);
    }
    return _queryWithPrivateFilter(
      allPrivate: () => journalEntityIdsByDateFromDescAllPrivate(idList).get(),
      filtered: (s) => journalEntityIdsByDateFromDesc(idList, s).get(),
    );
  }

  /// Stream entries with their vector clocks for populating the sequence log.
  /// Yields batches of records with entry ID and vector clock map.
  /// Uses lightweight JSON extraction to avoid full deserialization.
  Stream<List<({String id, Map<String, int>? vectorClock})>>
  streamEntriesWithVectorClock({int batchSize = 1000}) async* {
    var offset = 0;

    while (true) {
      // Deterministic paging order: without ORDER BY, SQLite gives no
      // stability guarantee across LIMIT/OFFSET batches, which could skip
      // or duplicate rows while populating the sequence log.
      final batch =
          await (select(journal)
                ..orderBy([(t) => OrderingTerm.asc(t.id)])
                ..limit(batchSize, offset: offset))
              .map(
                (row) => (
                  id: row.id,
                  vectorClock: _extractVectorClock(row.serialized),
                ),
              )
              .get();

      if (batch.isEmpty) break;

      yield batch;
      offset += batchSize;
    }
  }

  /// Stream entry links with their vector clocks for populating the sequence log.
  /// Yields batches of records with link ID and vector clock map.
  /// Uses lightweight JSON extraction to avoid full deserialization.
  Stream<List<({String id, Map<String, int>? vectorClock})>>
  streamEntryLinksWithVectorClock({int batchSize = 1000}) async* {
    var offset = 0;

    while (true) {
      // Same deterministic paging order as the journal-entry stream above.
      final batch =
          await (select(linkedEntries)
                ..orderBy([(t) => OrderingTerm.asc(t.id)])
                ..limit(batchSize, offset: offset))
              .map(
                (row) => (
                  id: row.id,
                  vectorClock: _extractEntryLinkVectorClock(row.serialized),
                ),
              )
              .get();

      if (batch.isEmpty) break;

      yield batch;
      offset += batchSize;
    }
  }

  /// Ids of every non-deleted journal row, regardless of type or links.
  ///
  /// Powers the demo reseed guard: "does this world hold anything beyond
  /// the seed manifest" must also see linked/attached entries (recordings,
  /// time entries, images under a seeded task) that the copy-candidate root
  /// scan deliberately excludes.
  Future<List<String>> allNonDeletedJournalEntityIds() async {
    final query = selectOnly(journal)
      ..addColumns([journal.id])
      ..where(journal.deleted.equals(false));
    final rows = await query.get();
    return [for (final row in rows) row.read(journal.id)!];
  }

  /// Count total entries for progress reporting (includes deleted).
  Future<int> countAllJournalEntries() async {
    final count = journal.id.count();
    final query = selectOnly(journal)..addColumns([count]);
    final result = await query.getSingle();
    return result.read(count) ?? 0;
  }

  /// Count total entry links for progress reporting.
  Future<int> countAllEntryLinks() async {
    final count = linkedEntries.id.count();
    final query = selectOnly(linkedEntries)..addColumns([count]);
    final result = await query.getSingle();
    return result.read(count) ?? 0;
  }

  Selectable<JournalDbEntity> _selectJournalEntities({
    required List<String> types,
    required List<bool> starredStatuses,
    required List<bool> privateStatuses,
    required List<int> flaggedStatuses,
    required List<String>? ids,
    required List<String>? categoryIds,
    int limit = 500,
    int offset = 0,
  }) {
    final matchesAllStarredStates =
        starredStatuses.length == 2 &&
        starredStatuses.contains(true) &&
        starredStatuses.contains(false);
    final matchesAllFlagStates =
        flaggedStatuses.length == 2 &&
        flaggedStatuses.contains(0) &&
        flaggedStatuses.contains(1);
    final matchesAllPrivateStates = _matchesAllPrivateStates(privateStatuses);

    if (ids != null) {
      return filteredJournalByIds(
        types,
        ids,
        starredStatuses,
        privateStatuses,
        flaggedStatuses,
        limit,
        offset,
      );
    } else if (categoryIds != null) {
      if (matchesAllStarredStates && matchesAllFlagStates) {
        return matchesAllPrivateStates
            ? filteredJournalByCategoriesFastAllPrivate(
                types,
                categoryIds,
                limit,
                offset,
              )
            : filteredJournalByCategoriesFast(
                types,
                privateStatuses,
                categoryIds,
                limit,
                offset,
              );
      }

      return filteredJournalByCategories(
        types,
        starredStatuses,
        privateStatuses,
        flaggedStatuses,
        categoryIds,
        limit,
        offset,
      );
    } else if (matchesAllStarredStates && matchesAllFlagStates) {
      return matchesAllPrivateStates
          ? filteredJournalFastAllPrivate(
              types,
              limit,
              offset,
            )
          : filteredJournalFast(
              types,
              privateStatuses,
              limit,
              offset,
            );
    } else {
      return filteredJournal(
        types,
        starredStatuses,
        privateStatuses,
        flaggedStatuses,
        limit,
        offset,
      );
    }
  }

  // Microtask-coalescing state for `sortedCalendarEntries`.
  //
  // The DailyOS prefetch window spins up one controller per visible date
  // and each controller fires `sortedCalendarEntries(day, day+1)`
  // independently. With ~22 days in flight (slow_queries log
  // 2026-05-02, 00:04:26) the per-day fan-out shows up as 22 nearly
  // identical date-range queries hitting the same second, each
  // ~750 ms under contention. The coalescer merges concurrent callers
  // into one DB round-trip across the union range; each caller filters
  // the in-memory result down to its own [rangeStart, rangeEnd) window.
  _PendingCalendarEntriesWave? _pendingCalendarEntriesWave;

  /// Single-shot query executed by the calendar-entries coalescer.
  /// Extracted as a protected seam so tests can count round-trips and
  /// inject failures without depending on a query interceptor.
  @protected
  @visibleForTesting
  Future<List<JournalEntity>> runCalendarEntriesFetch({
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) async {
    final dbEntities = await sortedCalenderEntriesInRange(
      rangeStart,
      rangeEnd,
    ).get();
    return dbEntities.map(fromDbEntity).toList(growable: false);
  }

  Future<List<JournalEntity>> sortedCalendarEntries({
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) async {
    final superset = await _coalesceCalendarEntries(rangeStart, rangeEnd);
    return [
      for (final entity in superset)
        if (!entity.meta.dateFrom.isBefore(rangeStart) &&
            !entity.meta.dateTo.isAfter(rangeEnd))
          entity,
    ];
  }

  Future<List<JournalEntity>> _coalesceCalendarEntries(
    DateTime rangeStart,
    DateTime rangeEnd,
  ) {
    final existing = _pendingCalendarEntriesWave;
    if (existing != null) {
      // Widen the union so the superset still covers every joining
      // caller. Per-caller filtering happens client-side, so a wider
      // window costs only one extra DB streaming pass.
      if (rangeStart.isBefore(existing.rangeStart)) {
        existing.rangeStart = rangeStart;
      }
      if (rangeEnd.isAfter(existing.rangeEnd)) {
        existing.rangeEnd = rangeEnd;
      }
      return existing.completer.future;
    }

    final wave = _PendingCalendarEntriesWave(
      rangeStart: rangeStart,
      rangeEnd: rangeEnd,
    );
    _pendingCalendarEntriesWave = wave;
    scheduleMicrotask(() async {
      _pendingCalendarEntriesWave = null;
      try {
        final entities = await runCalendarEntriesFetch(
          rangeStart: wave.rangeStart,
          rangeEnd: wave.rangeEnd,
        );
        wave.completer.complete(entities);
      } catch (error, stack) {
        wave.completer.completeError(error, stack);
      }
    });
    return wave.completer.future;
  }

  Future<int> getJournalCount() async {
    return (await countJournalEntries().get()).first;
  }

  /// Up to [limit] live journal entities after [afterRowId], in rowid order,
  /// with the last one's rowid ([afterRowId] when there are none) — the
  /// keyset the search index rebuild walks. Rowid rather than OFFSET: an
  /// OFFSET page re-scans every row before it, which makes a full walk
  /// quadratic in the journal's size.
  Future<({List<JournalEntity> entities, int lastRowId})>
  liveEntitiesAfterRowId(int afterRowId, int limit) async {
    final rows = await customSelect(
      'SELECT rowid AS rid, * FROM journal '
      'WHERE deleted = 0 AND rowid > ? ORDER BY rowid LIMIT ?',
      variables: [Variable.withInt(afterRowId), Variable.withInt(limit)],
      readsFrom: {journal},
    ).get();
    return (
      entities: [for (final row in rows) fromDbEntity(journal.map(row.data))],
      lastRowId: rows.isEmpty ? afterRowId : rows.last.read<int>('rid'),
    );
  }

  Future<int> getCountImportFlagEntries() async {
    final res = await countImportFlagEntries().get();
    return res.first;
  }
}

/// Lightweight extraction of vector clock from serialized JSON.
/// Avoids full deserialization of the entity.
Map<String, int>? _extractVectorClock(String serialized) {
  try {
    final json = jsonDecode(serialized) as Map<String, dynamic>;
    final meta = json['meta'] as Map<String, dynamic>?;
    if (meta == null) return null;

    final vc = meta['vectorClock'] as Map<String, dynamic>?;
    if (vc == null) return null;

    return vc.map((k, v) => MapEntry(k, (v as num).toInt()));
  } catch (_) {
    return null;
  }
}

/// Lightweight extraction of vector clock from serialized EntryLink JSON.
Map<String, int>? _extractEntryLinkVectorClock(String serialized) {
  try {
    final json = jsonDecode(serialized) as Map<String, dynamic>;
    final vc = json['vectorClock'] as Map<String, dynamic>?;
    if (vc == null) return null;

    // Validate all values are numeric before converting
    for (final v in vc.values) {
      if (v is! num) return null;
    }
    return vc.map((k, v) => MapEntry(k, (v as num).toInt()));
  } catch (_) {
    // Invalid JSON, or a valid document whose top level / vectorClock is
    // not an object — either way the row carries no usable clock. A bad
    // row must yield null instead of aborting the enclosing stream.
    return null;
  }
}

/// In-flight coalescing wave for `journalEntityById`. Concurrent callers
/// within the same microtask merge their ids; the wave fires one bulk
/// `id IN (…)` query and each caller pulls its own row out of the
/// returned map.
class _PendingEntityByIdWave {
  final Set<String> mergedIds = <String>{};
  bool scheduled = false;
  final Completer<Map<String, JournalDbEntity>> completer =
      Completer<Map<String, JournalDbEntity>>.sync();
}

/// In-flight coalescing wave for `sortedCalendarEntries`. Every caller in
/// the same microtask wave joins one fetch covering the union of all
/// requested ranges; each caller then filters the result down to its own
/// `[rangeStart, rangeEnd]` window client-side.
class _PendingCalendarEntriesWave {
  new({
    required this.rangeStart,
    required this.rangeEnd,
  });

  DateTime rangeStart;
  DateTime rangeEnd;
  final Completer<List<JournalEntity>> completer =
      Completer<List<JournalEntity>>.sync();
}
