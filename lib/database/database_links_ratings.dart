part of 'database.dart';

typedef LinkedEntityTimeSpan = ({
  String id,
  DateTime dateFrom,
  DateTime dateTo,
});

/// Entry-link and rating query surface for [JournalDb], including the
/// microtask coalescer for basic-link lookups and the guarded
/// [upsertEntryLink] write path.
mixin _JournalDbLinksRatings
    on _$JournalDb, _JournalDbConfigFlags, _JournalDbJournalQueries {
  /// Returns raw links for Sync staging without applying the UI's hidden-link
  /// filter. Hidden links are persisted replication state and must reach a new
  /// device even though ordinary linked-entity views exclude them.
  Future<List<LinkedDbEntry>> linkRowsFromIdsIncludingHidden(
    List<String> fromIds,
  ) {
    return (select(
      linkedEntries,
    )..where((row) => row.fromId.isIn(fromIds))).get();
  }

  Future<List<JournalEntity>> getLinkedEntities(String linkedFrom) async {
    final dbEntities = await _queryWithPrivateFilter(
      allPrivate: () => linkedJournalEntitiesAllPrivate(linkedFrom).get(),
      filtered: (s) => linkedJournalEntities(linkedFrom, s).get(),
    );
    return dbEntities.map(fromDbEntity).toList();
  }

  /// [getLinkedEntities] without the private-entry filter, for bookkeeping
  /// that must reach every entry [linkedFrom] links to and shows none of them.
  Future<List<JournalEntity>> getLinkedEntitiesIncludingPrivate(
    String linkedFrom,
  ) async {
    final dbEntities = await linkedJournalEntitiesAllPrivate(linkedFrom).get();
    return dbEntities.map(fromDbEntity).toList();
  }

  Future<List<JournalDbEntity>> getLinkedToEntities(String linkedTo) {
    return _queryWithPrivateFilter(
      allPrivate: () => linkedToJournalEntities(linkedTo).get(),
      filtered: (s) =>
          linkedToJournalEntitiesByPrivateStatuses(linkedTo, s).get(),
    );
  }

  /// Get linked entities for multiple parent IDs in bulk to avoid N+1 queries
  Future<Map<String, List<JournalEntity>>> getBulkLinkedEntities(
    Set<String> fromIds,
  ) => _bulkLinkedEntities(fromIds, getJournalEntitiesForIdsUnordered);

  /// [getBulkLinkedEntities] without the private-entry filter, for checks
  /// that must see every linked entry and show none of them — whether a
  /// photo hidden as private already has its analysis, say.
  Future<Map<String, List<JournalEntity>>>
  getBulkLinkedEntitiesIncludingPrivate(Set<String> fromIds) =>
      _bulkLinkedEntities(fromIds, (ids) async {
        final rows = await journalEntitiesByIdsUnorderedAllPrivate(
          ids.toList(growable: false),
        ).get();
        return rows.map(fromDbEntity).toList();
      });

  Future<Map<String, List<JournalEntity>>> _bulkLinkedEntities(
    Set<String> fromIds,
    Future<List<JournalEntity>> Function(Set<String> ids) fetch,
  ) async {
    // Early return for empty set
    if (fromIds.isEmpty) {
      return <String, List<JournalEntity>>{};
    }

    // Get all links FROM the parent IDs (matching getLinkedEntities behavior)
    final linkEntries = await linksFromIds(fromIds.toList()).get();
    final links = linkEntries.map(entryLinkFromLinkedDbEntry).toList();

    // Collect all target IDs
    final targetIds = links.map((link) => link.toId).toSet();

    // Fetch all linked entities in one query
    final entities = targetIds.isEmpty
        ? const <JournalEntity>[]
        : await fetch(targetIds);

    // Group by parent ID with deduplication tracking
    final result = <String, List<JournalEntity>>{
      for (final id in fromIds) id: [],
    };
    final seenEntities = <String, Set<String>>{
      for (final id in fromIds) id: {},
    };

    // Create entity lookup map for O(1) access
    final entityMap = <String, JournalEntity>{};
    for (final entity in entities) {
      entityMap[entity.meta.id] = entity;
    }

    // Map entities to their parent IDs using O(1) lookup with deduplication
    for (final link in links) {
      final entity = entityMap[link.toId];
      if (entity != null) {
        // Only add if not already seen for this parent
        if (seenEntities[link.fromId]!.add(entity.meta.id)) {
          result[link.fromId]?.add(entity);
        }
      }
    }

    // Sort each result list by dateFrom descending to match single-parent semantics
    for (final entry in result.entries) {
      entry.value.sort((a, b) => b.meta.dateFrom.compareTo(a.meta.dateFrom));
    }

    return result;
  }

  Future<Map<String, List<LinkedEntityTimeSpan>>> getBulkLinkedTimeSpans(
    Set<String> fromIds,
  ) async {
    if (fromIds.isEmpty) {
      return <String, List<LinkedEntityTimeSpan>>{};
    }

    final fromIdList = fromIds.toList(growable: false);
    final privateStatuses = await _visiblePrivateStatuses();
    final filterPrivate = !_matchesAllPrivateStates(privateStatuses);
    final privateClause = filterPrivate
        ? "AND journal.private IN (${List.filled(privateStatuses.length, '?').join(', ')})"
        : '';

    final result = <String, List<LinkedEntityTimeSpan>>{
      for (final id in fromIds) id: <LinkedEntityTimeSpan>[],
    };
    final seenEntities = <String, Set<String>>{
      for (final id in fromIds) id: <String>{},
    };

    // Chunk the parent ids so a caller fanning out past the DailyOS
    // prefetch window cannot blow past SQLite's bind-variable cap — same
    // pattern as the other bulk-by-id helpers in this library.
    for (var i = 0; i < fromIdList.length; i += _sqliteInListChunk) {
      final chunkEnd = (i + _sqliteInListChunk).clamp(0, fromIdList.length);
      final chunk = fromIdList.sublist(i, chunkEnd);
      final fromPlaceholders = List.filled(chunk.length, '?').join(', ');

      final rows = await customSelect(
        '''
      SELECT
        linked_entries.from_id AS parent_id,
        journal.id AS entity_id,
        journal.date_from AS date_from,
        journal.date_to AS date_to
      FROM linked_entries
      INNER JOIN journal ON journal.id = linked_entries.to_id
      WHERE linked_entries.from_id IN ($fromPlaceholders)
        AND linked_entries.hidden = FALSE
        AND journal.deleted = FALSE
        AND journal.type NOT IN ('Task', 'AiResponse', 'JournalAudio')
        $privateClause
      ''',
        variables: [
          for (final fromId in chunk) Variable<String>(fromId),
          if (filterPrivate)
            for (final privateStatus in privateStatuses)
              Variable<bool>(privateStatus),
        ],
        readsFrom: {linkedEntries, journal},
      ).get();

      for (final row in rows) {
        final parentId = row.read<String>('parent_id');
        final entityId = row.read<String>('entity_id');
        final seenForParent = seenEntities[parentId];
        if (seenForParent == null || !seenForParent.add(entityId)) {
          continue;
        }

        result[parentId]!.add((
          id: entityId,
          dateFrom: row.read<DateTime>('date_from'),
          dateTo: row.read<DateTime>('date_to'),
        ));
      }
    }

    return result;
  }

  /// Find existing rating entity for a target entry and catalog
  /// (for edit/re-open).
  Future<RatingEntry?> getRatingForTimeEntry(
    String targetId, {
    String catalogId = 'session',
  }) async {
    final res = await ratingForTimeEntry(targetId, catalogId).get();
    if (res.isEmpty) return null;
    final entity = fromDbEntity(res.first);
    return entity is RatingEntry ? entity : null;
  }

  Future<List<EntryLink>> linksForEntryIds(Set<String> ids) async {
    if (ids.isEmpty) return <EntryLink>[];
    final entryLinks = await linksForIds(ids.toList()).get();
    return entryLinks.map(entryLinkFromLinkedDbEntry).toList();
  }

  /// Returns only [BasicLink] entries for the given [ids], filtering out
  /// RatingLinks at the SQL level using the `type` column.
  ///
  /// Concurrent callers within the same microtask (e.g. the DailyOS prefetch
  /// window firing `_fetchAllData` per date) share a single round-trip: the
  /// wave merges every caller's id set, issues one `to_id IN (…)` query, and
  /// hands each caller the subset matching its own ids.
  ///
  /// The caller's set is snapshotted before scheduling so the post-query
  /// filter never reads a mutated view if the caller reuses or clears the
  /// set before the coalesced wave fires.
  Future<List<EntryLink>> basicLinksForEntryIds(Set<String> ids) {
    final snapshot = Set<String>.unmodifiable(ids);
    if (snapshot.isEmpty) return Future.syncValue(const <EntryLink>[]);
    return _coalesceBasicLinks(snapshot);
  }

  _PendingLinksWave? _pendingBasicLinksWave;

  /// Query executed by the basic-links coalescer for one merged wave.
  /// Extracted as a protected seam so tests can count DB round-trips without
  /// depending on a query interceptor.
  ///
  /// A wave merges every concurrent caller's ids, so it can hold far more than
  /// SQLite's bind-variable cap (999 by default). The ids are queried in
  /// [_sqliteInListChunk]-sized batches; the wave is a set, so no link is
  /// returned twice.
  @protected
  @visibleForTesting
  Future<List<EntryLink>> runBasicLinksQueryForIds(Set<String> ids) async {
    final idList = ids.toList(growable: false);
    final links = <EntryLink>[];
    for (var i = 0; i < idList.length; i += _sqliteInListChunk) {
      final end = (i + _sqliteInListChunk).clamp(0, idList.length);
      final chunk = idList.sublist(i, end);
      final rows =
          await (select(linkedEntries)..where(
                (t) =>
                    t.toId.isIn(chunk) &
                    t.type.equals('BasicLink') &
                    _linkIsLive,
              ))
              .get();
      links.addAll(rows.map(entryLinkFromLinkedDbEntry));
    }
    return links;
  }

  Future<List<EntryLink>> _coalesceBasicLinks(Set<String> ids) {
    final wave = _pendingBasicLinksWave ??= _PendingLinksWave();
    wave.mergedIds.addAll(ids);
    if (!wave.scheduled) {
      wave.scheduled = true;
      scheduleMicrotask(() async {
        _pendingBasicLinksWave = null;
        try {
          final links = await runBasicLinksQueryForIds(wave.mergedIds);
          wave.completer.complete(links);
        } catch (error, stack) {
          wave.completer.completeError(error, stack);
        }
      });
    }
    return wave.completer.future.then(
      (links) => [
        for (final link in links)
          if (ids.contains(link.toId)) link,
      ],
    );
  }

  /// Returns typed links (e.g. `blocks`, `followsUp`) touching any of [ids]
  /// in either direction, restricted to [types] (the `linked_entries.type`
  /// column values from [linkedDbEntity], e.g. `'BlocksLink'`).
  ///
  /// Two indexed selects — one on `to_id`, one on `from_id`, both scoped by
  /// `type` — unioned and deduplicated by link id in Dart, mirroring the
  /// [basicLinksForEntryIds] discipline. Unlike that method, this is not
  /// microtask-coalesced: callers batch their own id sets, and the type set
  /// is typically small and stable per call site, so a coalescing wave would
  /// add complexity without the fan-out pressure that justifies it there.
  Future<List<EntryLink>> typedLinksForTaskIds(
    Set<String> ids, {
    required Set<String> types,
  }) async {
    if (ids.isEmpty || types.isEmpty) return <EntryLink>[];
    final idList = ids.toList(growable: false);
    final typeList = types.toList(growable: false);

    final toRows =
        await (select(linkedEntries)..where(
              (t) => t.toId.isIn(idList) & t.type.isIn(typeList) & _linkIsLive,
            ))
            .get();
    final fromRows =
        await (select(linkedEntries)..where(
              (t) =>
                  t.fromId.isIn(idList) & t.type.isIn(typeList) & _linkIsLive,
            ))
            .get();

    final seenIds = <String>{};
    final result = <EntryLink>[];
    for (final row in toRows.followedBy(fromRows)) {
      if (seenIds.add(row.id)) {
        result.add(entryLinkFromLinkedDbEntry(row));
      }
    }
    return result;
  }

  /// The people whose timeline holds [entryId]: the sources of the live
  /// `RelationshipLink`s to it (ADR 0138).
  ///
  /// This is how an event knows who was there and a task who it is with. The
  /// link is the person's timeline entry, so the same row answers both "what
  /// did I do with this person" (from the person) and "who is this entry
  /// with" (from the entry), and there is nothing for the two to disagree
  /// about.
  Future<Set<String>> relationshipLinkSources(String entryId) async {
    final links = await typedLinksForTaskIds(
      {entryId},
      types: {entryLinkTypeDbName(EntryLinkType.relationship)},
    );
    return {
      for (final link in links)
        if (link.toId == entryId &&
            link.deletedAt == null &&
            link.hidden != true)
          link.fromId,
    };
  }

  /// The ids of what [goalId]'s live goal links point at: the tasks that
  /// serve the goal (ADR 0194). The targets are not checked to be tasks, or
  /// live — the caller resolves them.
  Future<Set<String>> goalLinkTargets(String goalId) async => {
    for (final link in await _goalLinks(fromId: goalId)) link.toId,
  };

  /// The journal ids of the goals [taskId] serves: the sources of the live
  /// goal links into it (ADR 0194).
  Future<Set<String>> goalLinkSources(String taskId) async => {
    for (final link in await _goalLinks(toId: taskId)) link.fromId,
  };

  /// The live goal links from [fromId] or into [toId] — exactly one of the
  /// two is given. Hidden links are left out: this app never hides a goal
  /// link, so a hidden one is a removal in flight.
  ///
  /// Also a goal link an OLDER build received before this device upgraded
  /// and stored as a `BasicLink`: its id is still the one derived from the
  /// goal type and the pair, which no real basic link can carry, so it is
  /// read as the goal link it is (the [charterLinksToGoal] rule).
  Future<List<EntryLink>> _goalLinks({String? fromId, String? toId}) async {
    assert((fromId == null) != (toId == null), 'give one end, not both');
    final goalType = entryLinkTypeDbName(EntryLinkType.goal);
    final rows =
        await (select(linkedEntries)..where(
              (t) =>
                  (fromId != null
                      ? t.fromId.equals(fromId)
                      : t.toId.equals(toId!)) &
                  t.type.isIn([
                    goalType,
                    entryLinkTypeDbName(EntryLinkType.basic),
                  ]) &
                  (t.hidden.isNull() | t.hidden.equals(false)) &
                  _linkIsLive,
            ))
            .get();
    return [
      for (final row in rows)
        if (row.type == goalType ||
            row.id ==
                entryLinkId(
                  fromId: row.fromId,
                  toId: row.toId,
                  type: goalType,
                ))
          entryLinkFromLinkedDbEntry(row),
    ];
  }

  /// The live charter links into [goalId]: one per charter entry, each
  /// pointing from the entry to the goal (ADR 0140). Served by the
  /// `(to_id, type)` index. Hidden links are left out — a charter link is
  /// never hidden by this app, so a hidden one is a removal in flight.
  ///
  /// Also a charter link an OLDER build received before this device
  /// upgraded: that build decoded the unknown variant as a `BasicLink` and
  /// stored it so, type column and payload both. Its id survives, though —
  /// derived from the charter type and the pair — so a basic row into the
  /// goal carrying exactly that id can only be a folded charter link, and
  /// is read as one. Without this, the entry would stay out of the charter
  /// on that device for good: the row's vector clock stops sync replaying it.
  Future<List<EntryLink>> charterLinksToGoal(String goalId) async {
    final charterType = entryLinkTypeDbName(EntryLinkType.charter);
    final rows =
        await (select(linkedEntries)..where(
              (t) =>
                  t.toId.equals(goalId) &
                  t.type.isIn([
                    charterType,
                    entryLinkTypeDbName(EntryLinkType.basic),
                  ]) &
                  (t.hidden.isNull() | t.hidden.equals(false)) &
                  _linkIsLive,
            ))
            .get();
    return [
      for (final row in rows)
        if (row.type == charterType ||
            row.id ==
                entryLinkId(
                  fromId: row.fromId,
                  toId: goalId,
                  type: charterType,
                ))
          entryLinkFromLinkedDbEntry(row),
    ];
  }

  /// Every stored version of a link from [fromId] to [toId] — of [type]
  /// only, when given — removed links included.
  ///
  /// The write paths need the removed ones: removing a link tombstones the
  /// live rows it finds here, and re-creating a removed link revives its
  /// tombstone rather than minting a second id for the same relationship.
  Future<List<EntryLink>> linksBetween(
    String fromId,
    String toId, {
    String? type,
  }) async {
    final rows =
        await (select(linkedEntries)..where(
              (t) =>
                  t.fromId.equals(fromId) &
                  t.toId.equals(toId) &
                  (type == null ? const Constant(true) : t.type.equals(type)),
            ))
            .get();
    return rows.map(entryLinkFromLinkedDbEntry).toList();
  }

  /// The live links touching any of [ids], in either direction. Removed
  /// links are excluded; see [linksForEntryIdsBidirectionalIncludingRemoved]
  /// for the replication view that keeps them.
  Future<List<EntryLink>> linksForEntryIdsBidirectional(Set<String> ids) =>
      _linksForEntryIdsBidirectional(ids, includeRemoved: false);

  /// Every link touching any of [ids], removed ones included. A journal-entity
  /// sync message embeds this snapshot, so a removal travels with the entry
  /// instead of the link silently dropping out of it.
  Future<List<EntryLink>> linksForEntryIdsBidirectionalIncludingRemoved(
    Set<String> ids,
  ) => _linksForEntryIdsBidirectional(ids, includeRemoved: true);

  Future<List<EntryLink>> _linksForEntryIdsBidirectional(
    Set<String> ids, {
    required bool includeRemoved,
  }) async {
    if (ids.isEmpty) return <EntryLink>[];
    final idList = ids.toList();
    final entryLinks =
        await (select(linkedEntries)..where(
              (t) =>
                  (t.fromId.isIn(idList) | t.toId.isIn(idList)) &
                  (includeRemoved ? const Constant(true) : _linkIsLive),
            ))
            .get();
    return entryLinks.map(entryLinkFromLinkedDbEntry).toList();
  }

  /// Links saved without a vector clock — written before links carried one —
  /// oldest first, removals included. Nothing can order such a link against
  /// another copy of it, so the clock repair stamps each one.
  Future<List<EntryLink>> entryLinksWithNullVectorClock() async {
    final rows =
        await (select(linkedEntries)
              ..where((_) => _linkHasNoClock)
              ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
            .get();
    return rows.map(entryLinkFromLinkedDbEntry).toList();
  }

  /// How many links [entryLinksWithNullVectorClock] would return.
  Future<int> countEntryLinksWithNullVectorClock() async {
    final count = countAll();
    final row =
        await (selectOnly(linkedEntries)
              ..addColumns([count])
              ..where(_linkHasNoClock))
            .getSingle();
    return row.read(count) ?? 0;
  }

  Future<EntryLink?> entryLinkById(String id) async {
    final res = await (select(
      linkedEntries,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (res == null) return null;
    return entryLinkFromLinkedDbEntry(res);
  }

  /// Inserts or updates [link], refusing self-links and versions older than
  /// the stored version of the same link.
  ///
  /// A link is replicated state: the same id arrives from every device, in
  /// no guaranteed order, and every journal-entity message embeds a snapshot
  /// of its entry's links. So a version the stored row already supersedes is
  /// refused (see [_entryLinkIsStale]) — otherwise a late snapshot of a link
  /// taken before its removal would bring the removed link back. Local
  /// updates extend the stored version's clock and are not stamped earlier
  /// than it, so they always rank above what they replace.
  ///
  /// A link is its `(from_id, to_id, type)`, whatever id a version carries.
  /// Links created before ADR 0096, or by a device that predates it, took a
  /// random id, so two devices that created the same link offline hold it
  /// under two ids — and the table keeps one row per triple. The versions of
  /// a triple are therefore ordered against each other by the same rule,
  /// across ids: the greater one takes the row. A removal succeeds the row
  /// its writer held, the greatest version it had seen under any id, so it
  /// outranks every one of them wherever it arrives. Before, a live row
  /// refused another id as a duplicate and a hidden one gave way to any: a
  /// removal was refused where the other id was live, and that device's next
  /// snapshot replaced the tombstone with its live row. When a version whose
  /// id moved to this triple (`JournalRepository.updateLinkType`) loses
  /// here, the row it superseded under its own id goes too, as it does on
  /// the device where the winner displaced that version — and the version
  /// that lost is kept in `entry_link_losses` under its id, so a late copy
  /// of that id no newer than it (the link as it was before the retype, say)
  /// is refused rather than inserted again at the triple it had then. A
  /// newer version of a lost id — the user linking it again — clears the
  /// loss and takes its row.
  ///
  /// The equality pre-read, the recency checks, the tombstone or loser
  /// replacement and the upsert run in one transaction, so two concurrent
  /// creations of the same link — a local one racing the same link arriving
  /// by sync — cannot both pass the checks and then collide on the UNIQUE
  /// constraint. A failing read propagates; it is a database error, not a
  /// reason to write blind.
  Future<int> upsertEntryLink(EntryLink link) async {
    if (link.fromId == link.toId) {
      return 0;
    }
    return transaction(() async {
      // Equality precheck: if an entry with the same id exists and the
      // serialized payload is identical, skip the UPSERT to avoid a no-op
      // UPDATE and downstream log noise.
      final existing = await (select(
        linkedEntries,
      )..where((t) => t.id.equals(link.id))).getSingleOrNull();
      if (existing != null && existing.serialized == jsonEncode(link)) {
        return 0; // no change needed
      }
      if (existing != null &&
          _entryLinkIsStale(link, than: entryLinkFromLinkedDbEntry(existing))) {
        return 0; // the stored version already supersedes this one
      }
      if (existing == null && !await _outranksLoss(link)) {
        return 0; // a version of this id lost its triple; this one is no newer
      }

      // The row holding this link's triple under another id. insertOnConflict-
      // Update only handles primary key conflicts, so it has to give way here
      // or the UNIQUE(from_id, to_id, type) constraint throws.
      final dbLink = linkedDbEntity(link);
      final holder =
          await (select(linkedEntries)..where(
                (t) =>
                    t.fromId.equals(dbLink.fromId) &
                    t.toId.equals(dbLink.toId) &
                    t.type.equals(dbLink.type),
              ))
              .getSingleOrNull();
      if (holder != null && holder.id != dbLink.id) {
        if (_entryLinkIsStale(
          link,
          than: entryLinkFromLinkedDbEntry(holder),
        )) {
          // The triple keeps the other id's version. A row this version
          // superseded under its own id sat at another triple, which it
          // left; the version that lost is remembered under its id.
          if (existing != null) {
            await _deleteLinkRow(existing);
          }
          await _recordLoss(link.id, jsonEncode(link));
          return 0;
        }
        await _deleteLinkRow(holder);
        await _recordLoss(holder.id, holder.serialized);
      }

      final res = await into(linkedEntries).insertOnConflictUpdate(dbLink);

      // Keep the denormalized project_id column in sync whenever a
      // ProjectLink is created or soft-deleted. Use the same "latest
      // non-hidden ProjectLink wins" subquery so late-arriving sync
      // messages and hide-then-restore sequences remain correct.
      if (res != 0 && dbLink.type == 'ProjectLink') {
        await _refreshProjectId(dbLink.toId);
      }
      // A project link this version moved away from its task — retyped, or
      // pointed at another one — leaves that task's project id behind.
      if (res != 0 &&
          existing != null &&
          existing.type == 'ProjectLink' &&
          (dbLink.type != 'ProjectLink' || existing.toId != dbLink.toId)) {
        await _refreshProjectId(existing.toId);
      }

      return res;
    });
  }

  /// Deletes the link [row] replaced by a version of the same link under
  /// another id, and keeps the task's denormalized project id in step.
  Future<void> _deleteLinkRow(LinkedDbEntry row) async {
    await (delete(linkedEntries)..where((t) => t.id.equals(row.id))).go();
    if (row.type == 'ProjectLink') {
      await _refreshProjectId(row.toId);
    }
  }

  /// Remembers that the version [serialized] of link [id] lost its triple to
  /// a version under another id.
  Future<void> _recordLoss(String id, String serialized) =>
      into(
        entryLinkLosses,
      ).insertOnConflictUpdate(
        EntryLinkLossDbEntry(id: id, serialized: serialized),
      );

  /// Whether [link], arriving for an id this device holds no row for, is
  /// newer than the version that id lost its triple at, if any. A newer
  /// version clears the loss and may take a row; an older or equal one is a
  /// late copy of the loser and is refused.
  Future<bool> _outranksLoss(EntryLink link) async {
    final lost = await (select(
      entryLinkLosses,
    )..where((t) => t.id.equals(link.id))).getSingleOrNull();
    if (lost == null) return true;
    final lostLink = EntryLink.fromJson(
      jsonDecode(lost.serialized) as Map<String, dynamic>,
    );
    if (!_entryLinkIsStale(lostLink, than: link)) return false;
    await (delete(entryLinkLosses)..where((t) => t.id.equals(link.id))).go();
    return true;
  }

  Future<void> _refreshProjectId(String taskId) => customStatement(
    'UPDATE journal SET project_id = ($_projectIdSubquery) WHERE id = ?',
    [taskId],
  );
}

/// Whether [incoming] is older than the [than] version of the same link.
///
/// One total order, the same on every device, so every device keeps the same
/// version whatever order the versions arrive in: the later `updatedAt`, then
/// the larger clock under [VectorClock.compareCanonically] (a clockless
/// version as an empty clock), then the larger serialized version. A single lexicographic key is transitive for any mix of versions,
/// clockless legacy copies included, which a dominance check followed by a
/// timestamp fallback is not.
///
/// It agrees with causality because of how a link is edited
/// (`JournalRepository.updateLink`, the project-link tombstone): the edit's
/// clock is the replaced version's plus this host's next counter, and
/// [linkEditTimestamp] never stamps it earlier than the replaced version. So
/// an edit either has the later `updatedAt` or ties on it and ranks higher on
/// the clock.
bool _entryLinkIsStale(EntryLink incoming, {required EntryLink than}) {
  if (incoming.updatedAt != than.updatedAt) {
    return incoming.updatedAt.isBefore(than.updatedAt);
  }
  final byClock = VectorClock.compareCanonically(
    incoming.vectorClock ?? _noClock,
    than.vectorClock ?? _noClock,
  );
  if (byClock != 0) return byClock < 0;
  // Nothing orders the two — the same clock, or none, at the same instant —
  // so pick by content: arbitrary, but the same on every device.
  return jsonEncode(incoming).compareTo(jsonEncode(than)) < 0;
}

const _noClock = VectorClock(<String, int>{});

/// A link row whose serialized payload carries no vector clock.
const Expression<bool> _linkHasNoClock = CustomExpression<bool>(
  r"json_extract(serialized, '$.vectorClock') IS NULL",
);

/// True for a link that has not been removed.
///
/// A removal is a tombstone — the link's next version with `deletedAt` set
/// and `hidden` true — kept in the table so it replicates and outranks late
/// copies of the live version. `deletedAt` lives only in `serialized`, so a
/// read of live links that does not already require `hidden = false` has to
/// test it there. The same predicate guards the live-link queries in
/// `database.drift`.
const Expression<bool> _linkIsLive = CustomExpression<bool>(
  r"json_extract(serialized, '$.deletedAt') IS NULL",
);

/// In-flight coalescing wave for `basicLinksForEntryIds`. Concurrent callers
/// within the same microtask merge their id sets; the wave fires one
/// `to_id IN (…)` query and each caller filters the full result down to
/// its own ids.
class _PendingLinksWave {
  final Set<String> mergedIds = <String>{};
  bool scheduled = false;
  final Completer<List<EntryLink>> completer =
      Completer<List<EntryLink>>.sync();
}
