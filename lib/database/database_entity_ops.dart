part of 'database.dart';

/// The coordinates of a journal entry.
typedef EntrySpot = ({String id, double latitude, double longitude});

/// What is at `spot`. The city is empty near no town, and all of the names far
/// from any land.
typedef EntryPlace = ({
  EntrySpot spot,
  String country,
  String region,
  String city,
  String geohash,
});

enum ConflictStatus {
  unresolved,
  resolved,
}

/// Journal-entity write path for [JournalDb]: vector-clock conflict
/// detection, upserts, conflict bookkeeping, and purging of deleted
/// entities and their files.
mixin _JournalDbEntityOps
    on _$JournalDb, _JournalDbJournalQueries, _JournalDbDefinitions {
  // Shell seams: implemented in `database.dart` because they consume the
  // constructor-injected `_loggingService` that lives on the [JournalDb]
  // shell class.

  /// Reports [error] to the domain logger, if one is available.
  void _captureException(
    Object error, {
    required String subDomain,
    required StackTrace? stackTrace,
  });

  /// Reports a diagnostic event to the domain logger, if available.
  void _captureEvent(
    String message, {
    required String subDomain,
  });

  Future<int> upsertJournalDbEntity(JournalDbEntity entry) async {
    return transaction(() async {
      // The place is that of the coordinates: with others it is named anew.
      await customStatement(
        'UPDATE journal SET country = NULL, region = NULL, city = NULL '
        'WHERE id = ? AND country IS NOT NULL '
        'AND (latitude IS NOT ? OR longitude IS NOT ?)',
        [entry.id, entry.latitude, entry.longitude],
      );
      await into(journal).insertOnConflictUpdate(entry);
      // project_id is not in the serialized payload. A link can be stored
      // before its entry — sync delivers them independently, and
      // linked_entries has no foreign key — and the link's own project_id
      // update then finds no row, so derive the column from linked_entries
      // on every upsert.
      // The upsert leaves out what is null, so a removed geolocation would
      // stay in its columns.
      await customStatement(
        'UPDATE journal SET project_id = ($_projectIdSubquery), '
        'latitude = ?, longitude = ?, geohash_string = ? WHERE id = ?',
        [entry.latitude, entry.longitude, entry.geohashString, entry.id],
      );
      return 1;
    });
  }

  /// The entries whose coordinates have not been given a place name yet.
  /// Latitude 0 is a source without a fix, as for the map.
  Future<List<EntrySpot>> entriesWithoutPlace() async => [
    for (final row in await customSelect(
      'SELECT id, latitude, longitude FROM journal '
      'WHERE latitude IS NOT NULL AND country IS NULL '
      'AND latitude != 0 AND abs(latitude) <= 90 AND abs(longitude) <= 180',
      readsFrom: {journal},
    ).get())
      (
        id: row.read<String>('id'),
        latitude: row.read<double>('latitude'),
        longitude: row.read<double>('longitude'),
      ),
  ];

  /// Gives entries the names of their places. One whose coordinates have
  /// changed since they were read keeps none.
  Future<void> storePlaces(Iterable<EntryPlace> places) => batch((batch) {
    for (final (:spot, :country, :region, :city, :geohash) in places) {
      batch.customStatement(
        'UPDATE journal SET country = ?, region = ?, city = ?, '
        "geohash_string = COALESCE(NULLIF(geohash_string, ''), ?) "
        'WHERE id = ? AND latitude = ? AND longitude = ?',
        [
          country,
          region,
          city,
          geohash,
          spot.id,
          spot.latitude,
          spot.longitude,
        ],
        [TableUpdate.onTable(journal, kind: UpdateKind.update)],
      );
    }
  });

  /// Where the entry [id] was recorded, from the town to the country and each
  /// name once; empty without a place or until it has been named.
  Stream<List<String>> watchPlace(String id) =>
      customSelect(
        'SELECT city, region, country FROM journal WHERE id = ?',
        variables: [Variable.withString(id)],
        readsFrom: {journal},
      ).watchSingleOrNull().map(
        (row) => {
          for (final column in ['city', 'region', 'country'])
            if (row?.readNullable<String>(column) case final name?
                when name.isNotEmpty)
              name,
        }.toList(),
      );

  Future<int> addConflict(Conflict conflict) async {
    return into(conflicts).insertOnConflictUpdate(conflict);
  }

  /// Compares the stored [existing] version with the incoming [updated] one
  /// and records a concurrent [updated] as one of the entry's [Conflict]s.
  ///
  /// A version without a vector clock carries no causal information. It
  /// replaces a stored row that has none either, but never a clocked one: a
  /// late copy from before clocks existed would otherwise undo every edit
  /// made since (ADR 0083). Two concurrent deletions are not a conflict:
  /// there is nothing for the user to choose, and [updateJournalEntity]
  /// merges them. Nor are two versions of a pull request entry: their
  /// snapshots are fetched, not written by anyone, and [updateJournalEntity]
  /// keeps the newer observation. Nor are two versions of a task document:
  /// its text lives in immutable version rows, so [updateJournalEntity] only
  /// has to pick which version the document shows. Nor are two copies of one
  /// such version row, written by applying one chat write on two
  /// devices: their text is the same by construction.
  Future<VclockStatus> detectConflict(
    JournalEntity existing,
    JournalEntity updated,
  ) async {
    final vcA = existing.meta.vectorClock;
    final vcB = updated.meta.vectorClock;

    if (vcA != null && vcB != null) {
      final status = VectorClock.compare(vcA, vcB);

      if (status == VclockStatus.concurrent &&
          !_mergesConcurrent(existing, updated)) {
        DevLogger.warning(
          name: 'JournalDb',
          message: 'Conflicting vector clocks: $status',
        );
        await _recordConflict(updated);
      }

      return status;
    }
    return vcA != null ? VclockStatus.a_gt_b : VclockStatus.b_gt_a;
  }

  static bool _bothDeleted(JournalEntity a, JournalEntity b) =>
      a.meta.deletedAt != null && b.meta.deletedAt != null;

  /// Whether two concurrent versions are merged here rather than left to the
  /// user as a conflict.
  static bool _mergesConcurrent(JournalEntity a, JournalEntity b) =>
      _bothDeleted(a, b) || _pullRequestPair(a, b) || _taskDocumentPair(a, b);

  /// Two concurrent versions of one pull request entry. A purge reduces a
  /// deleted pull request to a [JournalEntry] tombstone (ADR 0095), so either
  /// side may be one, as long as the other is still a pull request.
  static bool _pullRequestPair(JournalEntity a, JournalEntity b) =>
      _pairOf<PullRequestEntry>(a, b);

  /// Two concurrent versions of one task document, or two concurrent copies
  /// of one of its version rows (ADR 0167), with the same allowance for a
  /// purge's tombstone on one side.
  static bool _taskDocumentPair(JournalEntity a, JournalEntity b) =>
      _pairOf<TaskDocumentEntry>(a, b) ||
      _pairOf<TaskDocumentVersionEntry>(a, b);

  static bool _pairOf<T extends JournalEntity>(
    JournalEntity a,
    JournalEntity b,
  ) =>
      (a is T || a.isPurgedTombstone) &&
      (b is T || b.isPurgedTombstone) &&
      (a is T || b is T);

  /// The merged row for two concurrent versions [_mergesConcurrent] accepts.
  ///
  /// A pull request pair is decided by observation, deleted or not, so two
  /// unlinks keep the newer snapshot too. A task document pair shows the
  /// newer current version and keeps a deletion from either side; a version
  /// row pair keeps a live copy over a deleted one. Against a
  /// purge's tombstone the deletion wins under the join of both clocks;
  /// [_overStored] then compacts it as it does for every entry type.
  static JournalEntity _mergeConcurrent(
    JournalEntity stored,
    JournalEntity incoming,
  ) {
    if (stored is PullRequestEntry && incoming is PullRequestEntry) {
      return mergeConcurrentPullRequestVersions(stored, incoming);
    }
    if (stored is TaskDocumentEntry && incoming is TaskDocumentEntry) {
      return mergeConcurrentTaskDocumentVersions(stored, incoming);
    }
    if (stored is TaskDocumentVersionEntry &&
        incoming is TaskDocumentVersionEntry) {
      return mergeConcurrentTaskDocumentVersionRows(stored, incoming);
    }
    if (!_pullRequestPair(stored, incoming) &&
        !_taskDocumentPair(stored, incoming)) {
      return _mergeDeletions(stored, incoming);
    }
    final tombstone = stored.isPurgedTombstone ? stored : incoming;
    return tombstone.copyWith(
      meta: tombstone.meta.copyWith(
        vectorClock: VectorClock.merge(
          stored.meta.vectorClock,
          incoming.meta.vectorClock,
        ),
      ),
    );
  }

  /// [_mergeConcurrent] for a test that checks, over histories that can
  /// happen, that a version whose clock holds another's is what the merge
  /// keeps (`specs/lean/LottiMerge/WriteHistory.lean`).
  @visibleForTesting
  JournalEntity mergeConcurrentVersions(
    JournalEntity stored,
    JournalEntity incoming,
  ) => _mergeConcurrent(stored, incoming);

  /// Stores [incoming] as an unresolved conflict of its entry, one row per
  /// version (ADR 0092).
  ///
  /// Nothing is stored when an unresolved conflict already holds the same
  /// version or a newer one: a late copy of an older version must not stand
  /// beside the version the user is shown. An unresolved conflict that
  /// [incoming] follows is replaced by it, since [incoming] includes it. Every
  /// other open conflict stays: a second concurrent version — a third
  /// device's, or this device's own save built on an entry read before a
  /// peer's version landed — is added beside the first instead of replacing
  /// it. A replaced local save was never sent, so replacing it lost it.
  Future<void> _recordConflict(JournalEntity incoming) async {
    final incomingClock = incoming.meta.vectorClock;
    final open = await _unresolvedConflictsOf(incoming.meta.id);
    for (final conflict in open) {
      if (_covers(incomingClock, _conflictClock(conflict))) return;
    }
    for (final conflict in open) {
      if (_covers(_conflictClock(conflict), incomingClock)) {
        await _deleteConflict(conflict);
      }
    }
    final now = clock.now();
    await addConflict(
      Conflict(
        id: incoming.meta.id,
        versionKey: incomingClock?.canonicalKey ?? '',
        createdAt: now,
        updatedAt: now,
        serialized: jsonEncode(incoming),
        schemaVersion: schemaVersion,
        status: ConflictStatus.unresolved.index,
      ),
    );
  }

  /// Marks resolved every unresolved conflict of the entry whose version the
  /// version just written, [written], is or follows — the user's resolution,
  /// or any later version that includes it. A conflict [written] does not
  /// include stays open: marking it resolved would drop the other version
  /// without the user choosing so. A resolution settles every version
  /// the user was shown (ADR 0225) and leaves one that came in since.
  Future<void> _settleConflictCoveredBy(JournalEntity written) async {
    for (final conflict in await _unresolvedConflictsOf(written.meta.id)) {
      final conflictClock = _conflictClock(conflict);
      if (conflictClock == null ||
          _covers(conflictClock, written.meta.vectorClock)) {
        await resolveConflict(conflict);
      }
    }
  }

  /// The open conflict version of [entryId] whose clock is exactly
  /// [vectorClock], or null. A concurrent version a peer asks for by deep
  /// backfill may live here rather than in the row (ADR 0092).
  Future<JournalEntity?> openConflictVersion(
    String entryId,
    VectorClock vectorClock,
  ) async {
    for (final conflict in await _unresolvedConflictsOf(entryId)) {
      final conflictClock = _conflictClock(conflict);
      if (conflictClock != null &&
          VectorClock.compare(conflictClock, vectorClock) ==
              VclockStatus.equal) {
        return fromSerialized(conflict.serialized);
      }
    }
    return null;
  }

  Future<List<Conflict>> _unresolvedConflictsOf(String entryId) async =>
      (await conflictsForEntry(
        entryId,
      )).where((c) => c.status == ConflictStatus.unresolved.index).toList();

  Future<void> _deleteConflict(Conflict conflict) =>
      (delete(conflicts)..where(
            (t) =>
                t.id.equals(conflict.id) &
                t.versionKey.equals(conflict.versionKey),
          ))
          .go();

  /// The vector clock of the version stored in [conflict], or null when it
  /// has none or cannot be read.
  VectorClock? _conflictClock(Conflict conflict) {
    try {
      return JournalEntity.fromJson(
        jsonDecode(conflict.serialized) as Map<String, dynamic>,
      ).meta.vectorClock;
    } catch (error, stackTrace) {
      _captureException(
        error,
        subDomain: 'conflictClock',
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Whether [b] is the version [a] names or a successor of it.
  static bool _covers(VectorClock? a, VectorClock? b) {
    if (a == null || b == null) return false;
    final status = VectorClock.compare(a, b);
    return status == VclockStatus.b_gt_a || status == VclockStatus.equal;
  }

  /// Two concurrent deletions of one entry, merged the same way on every
  /// device: the fields of the later one ([laterConcurrentEdit]), under the
  /// join of both clocks, so the row covers both deletions and every device
  /// holds it. Never chosen by clock: the row carries the joined clock, so
  /// the next deletion would be compared with a clock neither version had.
  /// Either rule broken let three deletions arriving in different orders
  /// leave different fields on different devices (`specs/lean/README.md`).
  static JournalEntity _mergeDeletions(
    JournalEntity stored,
    JournalEntity incoming,
  ) {
    final winner = laterConcurrentEdit(
      stored,
      incoming,
      (e) => concurrentContentKey(e, metaFields: const {'vectorClock'}),
    );
    return winner.copyWith(
      meta: winner.meta.copyWith(
        vectorClock: VectorClock.merge(
          stored.meta.vectorClock,
          incoming.meta.vectorClock,
        ),
      ),
    );
  }

  /// What an applied [written] version leaves stored over [stored], where one
  /// of them is a purge's tombstone (ADR 0095).
  ///
  /// A tombstone applied over a copy that still holds its fields deletes that
  /// copy: the row keeps its own fields — and its files, for this device's
  /// own purge to remove — deleted under the tombstone's clock. A deletion
  /// applied over a tombstone is compacted in turn, so fields a purge removed
  /// do not come back with a peer's copy of the deletion. Anything else — a
  /// live version over a tombstone included — is stored as it came.
  static JournalEntity _overStored(
    JournalEntity stored,
    JournalEntity written,
  ) {
    final deletedAt = written.meta.deletedAt;
    if (deletedAt == null) return written;
    if (written.isPurgedTombstone && !stored.isPurgedTombstone) {
      return stored.copyWith(
        meta: stored.meta.copyWith(
          updatedAt: written.meta.updatedAt,
          vectorClock: written.meta.vectorClock,
          deletedAt: deletedAt,
        ),
      );
    }
    if (stored.isPurgedTombstone && !written.isPurgedTombstone) {
      return written.toPurgedTombstone(stored.meta.purgedAt!);
    }
    return written;
  }

  /// [written] keeping the pull request tracking of [stored] when both are
  /// tasks; any other pair as it is.
  static JournalEntity _keepingTracking(
    JournalEntity stored,
    JournalEntity written,
  ) => switch ((stored, written)) {
    (final Task s, final Task w) => w.copyWith(
      data: w.data.withTrackingOf(s.data),
    ),
    _ => written,
  };

  /// Applies [updated] to the journal after a vector-clock comparison with
  /// the stored row.
  ///
  /// The read of the existing row, the comparison, the upsert, the conflict
  /// bookkeeping and the `labeled` reconciliation run in **one transaction**:
  /// Drift serialises transactions on the write connection, so a concurrent
  /// write to the same id — a local edit racing an inbound sync, or two
  /// pooled readers seeing different snapshots — cannot slip between the
  /// check and the write. A caller that already holds a transaction (the
  /// sync inbound handler) simply nests this one.
  ///
  /// [precondition], when supplied, runs inside that same transaction before
  /// any write. It must only read this journal database, without side effects
  /// or external awaits. Use direct queries, not readers that coalesce calls
  /// across transaction zones. Returning false leaves the row untouched.
  ///
  /// The stored row is read with its soft deletion
  /// ([entityByIdIncludingDeleted]): a deletion is a version like any other,
  /// so a late copy of the version it replaced is refused, and an edit made
  /// concurrently with it is a conflict. A purge's tombstone is such a row
  /// too: [_overStored] keeps it compacted, or applies an incoming one to the
  /// stored copy's own fields (ADR 0095). Only a creation ([overwrite] false)
  /// replaces a deleted row outright, as it always has. Two concurrent
  /// deletions are merged ([_mergeDeletions]), and so are two concurrent
  /// versions of a pull request entry ([mergeConcurrentPullRequestVersions],
  /// `specs/tla/PullRequestSnapshot.tla`) or of a task document
  /// ([mergeConcurrentTaskDocumentVersions], ADR 0167). An applied write marks the
  /// entry's conflict resolved only when it includes the conflict's version
  /// (ADR 0083).
  ///
  /// A version this device wrote ([fromThisDevice]) over a stored task
  /// keeps the task's pull request tracking when the stored row has it
  /// ([TaskDataOnStored.withTrackingOf]): the caller built it from a copy
  /// it may have read before tracking was turned on, and tracking only
  /// turns on. Joined here, inside the transaction, it covers every local
  /// task write, however the caller built its copy. A received version is
  /// stored as it came, so every device holds the same row under one clock.
  ///
  /// The row is the only stored copy of the entity. Sync reads its payload
  /// from here; nothing writes the entity to a file.
  Future<JournalUpdateResult> updateJournalEntity(
    JournalEntity updated, {
    bool overwrite = true,
    bool fromThisDevice = false,
    Future<bool> Function()? precondition,
  }) async {
    var written = updated;
    return transaction(() async {
      var applied = false;
      JournalUpdateSkipReason? skipReason;
      var rowsWritten = 0;

      if (precondition != null && !await precondition()) {
        return JournalUpdateResult.skipped(
          reason: JournalUpdateSkipReason.overwritePrevented,
        );
      }
      final stored = await entityByIdIncludingDeleted(updated.meta.id);
      final existingDbEntity = stored != null && stored.deleted && !overwrite
          ? null
          : stored;

      if (existingDbEntity != null && !overwrite) {
        skipReason = JournalUpdateSkipReason.overwritePrevented;
      } else if (existingDbEntity != null) {
        final existing = fromDbEntity(existingDbEntity);
        final VclockStatus status;
        try {
          status = await detectConflict(existing, updated);
        } catch (error, stackTrace) {
          _captureException(
            error,
            subDomain: 'detectConflict',
            stackTrace: stackTrace,
          );
          // The concurrent version was not recorded. Skipping would let
          // the receive record it as held; failing lets it retry.
          rethrow;
        }

        final merged =
            status == VclockStatus.concurrent &&
            _mergesConcurrent(existing, updated);
        if (merged) {
          written = _mergeConcurrent(existing, updated);
        }

        if (status == VclockStatus.b_gt_a || merged) {
          written = _overStored(existing, written);
          if (fromThisDevice) written = _keepingTracking(existing, written);
          rowsWritten = await upsertJournalDbEntity(_toRow(written));
          applied = true;
          await _settleConflictCoveredBy(written);
        } else {
          _captureEvent(
            status.name,
            subDomain: 'Conflict status',
          );
          skipReason = status == VclockStatus.concurrent
              ? JournalUpdateSkipReason.conflict
              : JournalUpdateSkipReason.olderOrEqual;
        }
      } else {
        rowsWritten = await upsertJournalDbEntity(_toRow(updated));
        applied = true;
      }

      if (applied) {
        await addLabeled(written);
        return JournalUpdateResult.applied(rowsWritten: rowsWritten);
      }

      return JournalUpdateResult.skipped(
        reason: skipReason ?? JournalUpdateSkipReason.olderOrEqual,
      );
    });
  }

  JournalDbEntity _toRow(JournalEntity entity) =>
      toDbEntity(entity).copyWith(updatedAt: clock.now());

  /// Every conflict row of the entry [entryId], resolved or not, newest
  /// first: one per concurrent version (ADR 0092).
  Future<List<Conflict>> conflictsForEntry(String entryId) =>
      conflictsById(entryId).get();

  /// How many soft-deleted rows [purgeDeleted] compacts per transaction.
  /// Keyed on rowid so the walk never re-reads what it has already visited,
  /// and never holds every deleted entity's JSON in memory at once.
  static const int _purgeChunk = 500;

  /// Selects the soft-deleted journal rows a purge has not yet compacted to
  /// tombstones. A tombstone carries `meta.purgedAt`; no other row does. A
  /// row whose JSON does not parse is selected too, without handing it to
  /// `json_extract`, which would fail the whole statement.
  static const String _unpurgedDeleted =
      'deleted = 1 AND CASE WHEN json_valid(serialized) '
      r"THEN json_extract(serialized, '$.meta.purgedAt') END IS NULL";

  /// Reads the next chunk of soft-deleted, not yet purged journal rows after
  /// [afterRowId], in rowid order.
  Future<List<QueryRow>> _unpurgedDeletedChunk(int afterRowId) => customSelect(
    'SELECT rowid AS rid, id, serialized FROM journal '
    'WHERE $_unpurgedDeleted AND rowid > ? ORDER BY rowid LIMIT ?',
    variables: [
      Variable.withInt(afterRowId),
      Variable.withInt(_purgeChunk),
    ],
    readsFrom: {journal},
  ).get();

  /// Compacts every soft-deleted journal row not yet purged to its tombstone
  /// ([JournalEntityTombstone.toPurgedTombstone]), purged at [purgedAt], and
  /// then deletes the files — media and any JSON an older build wrote beside
  /// the entry — of the rows it compacted.
  ///
  /// The tombstone keeps the deletion's id and clock, so it stays the
  /// deletion: backfill serves it to a device that missed it, and a late copy
  /// of an older version is refused (ADR 0095). Nothing is sent — it is the
  /// same version. A row whose JSON no longer parses cannot be compacted and
  /// is removed, as every purge did before.
  ///
  /// Each chunk of [_purgeChunk] rows is read and rewritten in one
  /// transaction, so a row restored, edited or replaced by a newer version
  /// since the read cannot be overwritten with a tombstone of the stale one.
  /// Files are deleted only after the chunk commits, and only for the rows it
  /// compacted: an entry restored meanwhile keeps its media.
  Future<void> _compactDeletedJournalRows(DateTime purgedAt) async {
    var lastRowId = 0;
    while (true) {
      final compacted = await transaction(() async {
        final rows = await _unpurgedDeletedChunk(lastRowId);
        final serialized = <String>[];
        for (final row in rows) {
          lastRowId = row.read<int>('rid');
          final json = row.read<String>('serialized');
          serialized.add(json);
          final JournalEntity entity;
          try {
            entity = JournalEntity.fromJson(
              jsonDecode(json) as Map<String, dynamic>,
            );
          } catch (_) {
            // Reported once, by the file walk below, which reads it too.
            await (delete(
              journal,
            )..where((t) => t.id.equals(row.read<String>('id')))).go();
            continue;
          }
          final tombstone = entity.toPurgedTombstone(purgedAt);
          await upsertJournalDbEntity(_toRow(tombstone));
          await addLabeled(tombstone);
        }
        return serialized;
      });
      if (compacted.isEmpty) return;
      for (final json in compacted) {
        await _deleteFilesOf(json);
      }
    }
  }

  Future<void> _deleteFilesOf(String serialized) async {
    try {
      final journalEntity = JournalEntity.fromJson(
        jsonDecode(serialized) as Map<String, dynamic>,
      );

      await journalEntity.maybeMap(
        journalImage: (JournalImage image) async {
          final fullPath = getFullImagePath(image);
          await _deleteFileIfExists(fullPath);
          await _deleteFileIfExists('$fullPath.json');
        },
        journalAudio: (JournalAudio audio) async {
          final fullPath = await AudioUtils.getFullAudioPath(audio);
          await _deleteFileIfExists(fullPath);
          await _deleteFileIfExists('$fullPath.json');
        },
        journalVideo: (JournalVideo video) async {
          final fullPath = getFullVideoPath(video);
          // The path arrives by sync: nothing outside the app's own folder is
          // ever deleted.
          if (!isInsideDocuments(getDocumentsDirectory().path, fullPath)) {
            return;
          }
          await _deleteFileIfExists(fullPath);
          await _deleteFileIfExists(videoPosterPath(fullPath));
          await _deleteFileIfExists(staysHereMarkerPath(fullPath));
          await _deleteFileIfExists('$fullPath.json');
        },
        orElse: () async {
          // For all other entry types, just delete the JSON file
          final docDir = getDocumentsDirectory();
          await _deleteFileIfExists(entityPath(journalEntity, docDir));
        },
      );
    } catch (e) {
      // Log error but continue with other files
      getIt<DomainLogger>().error(
        LogDomain.database,
        e,
        subDomain: 'purgeDeleted',
      );
    }
  }

  /// Deletes [path] if it exists. A missing media file must not abort the
  /// purge of its sibling JSON descriptor (or vice versa), so deletes are
  /// existence-checked instead of letting [File.delete] throw.
  Future<void> _deleteFileIfExists(String path) async {
    final file = File(path);
    if (file.existsSync()) {
      await file.delete();
    }
  }

  Future<int> _countDeleted(
    TableInfo<Table, Object?> table, {
    String where = 'deleted = 1',
  }) async {
    final row = await customSelect(
      'SELECT COUNT(*) AS c FROM ${table.actualTableName} WHERE $where',
      readsFrom: {table},
    ).getSingle();
    return row.read<int>('c');
  }

  /// Compacts every soft-deleted journal row to its tombstone, deleting the
  /// rows' files, reporting progress as it goes.
  ///
  /// No row is removed: a device that never received a deletion would keep
  /// the entry for good, and a late copy of an older version would bring it
  /// back here (ADR 0095). A journal tombstone holds the id, dates, clock
  /// and deletion and nothing else, and a later purge skips it. Deleted
  /// definitions — dashboards and measurable types among them — stay as the
  /// rows their deletion wrote, like categories, labels and habits always
  /// have: since definitions carry vector clocks (ADR 0125) the row is what
  /// refuses an older copy, and a purge that removed it let any late copy
  /// write the definition back.
  ///
  /// Counts come from `COUNT(*)`, not from loading the rows, and the walk
  /// streams in rowid chunks, so the purge costs the same memory on a
  /// journal with a hundred deleted entries and one with a hundred thousand.
  Stream<double> purgeDeleted({bool backup = true}) async* {
    if (backup) {
      await createDbBackup(journalDbFileName);
    }

    final journalCount = await _countDeleted(journal, where: _unpurgedDeleted);
    if (journalCount > 0) {
      await _compactDeletedJournalRows(clock.now());
    }
    yield 1.0;
  }

  Stream<List<Conflict>> watchConflicts(
    ConflictStatus status, {
    int limit = 1000,
  }) {
    return conflictsByStatus(status.index, limit).watch();
  }

  /// Every conflict row of the entry [id], one per concurrent version,
  /// newest first.
  Stream<List<Conflict>> watchConflictById(String id) {
    return conflictsById(id).watch();
  }

  /// Marks [conflict] — one version of its entry — resolved.
  Future<int> resolveConflict(Conflict conflict) {
    return (update(conflicts)..where(
          (t) =>
              t.id.equals(conflict.id) &
              t.versionKey.equals(conflict.versionKey),
        ))
        .write(conflict.copyWith(status: ConflictStatus.resolved.index));
  }
}
