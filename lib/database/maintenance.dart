import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:lotti/database/agents/agent_database.dart';
import 'package:lotti/database/common.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/editor_db.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/database/sync_db.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/editor_state_service.dart';

/// A database the integrity check covers, under the name its report carries.
typedef MaintainedStore = ({String name, GeneratedDatabase database});

class Maintenance {
  /// The editor and sync databases are resolved on use, and
  /// [agentDatabase] and [editorStateService] may be absent (a build or test
  /// without them). `fts5Db` is the current search
  /// index; `replaceFts5Db` swaps in a fresh one and returns it.
  /// `integrityStores` lists the databases this build has, in check order.
  new({
    required JournalDb journalDb,
    required DomainLogger domainLogger,
    required this._editorDb,
    required this._syncDatabase,
    required this._fts5Db,
    required this._replaceFts5Db,
    required this._integrityStores,
    AgentDatabase? Function()? agentDatabase,
    EditorStateService? Function()? editorStateService,
  }) : _db = journalDb,
       _logger = domainLogger,
       _agentDatabase = agentDatabase ?? _absent,
       _editorStateService = editorStateService ?? _absent;

  static Null _absent() => null;

  final JournalDb _db;
  final DomainLogger _logger;
  final EditorDb Function() _editorDb;
  final SyncDatabase Function() _syncDatabase;
  Fts5Db? _fts5Db;

  final Fts5Db Function() _replaceFts5Db;
  final List<MaintainedStore> Function() _integrityStores;
  final AgentDatabase? Function() _agentDatabase;
  final EditorStateService? Function() _editorStateService;

  final _rebuild = ValueNotifier<Future<void>?>(null);
  var _indexReady = true;

  /// A new future signals the start of a rebuild. A search can wait for
  /// completion without confusing a temporary gap with a guest profile.
  ValueListenable<Future<void>?> get searchRebuild => _rebuild;

  /// Never expose a closed or partially populated index to a search.
  Fts5Db? currentFts5Db() => _indexReady ? _fts5Db : null;

  /// Backs up `agent.sqlite`, closes the registered [AgentDatabase], and
  /// removes the file together with its WAL, shared-memory and rollback
  /// journal companions.
  ///
  /// Closing first matters: an unlinked file stays open for every service
  /// holding the handle, and a `-wal` left beside a freshly created file is
  /// replayed into it on the next launch. Every holder is left with a closed
  /// handle, which is why the caller quits the app right after — the next
  /// launch starts from an empty agent database and the backup.
  Future<void> deleteAgentDb() async {
    final file = await getDatabaseFile(agentDbFileName);
    if (file.existsSync()) {
      await createDbBackup(agentDbFileName);
    } else {
      _logger.log(
        LogDomain.database,
        'Database file $agentDbFileName does not exist',
        subDomain: 'deleteAgentDb',
      );
    }
    await _agentDatabase()?.close();
    // Companions are removed even when the main file is gone: a leftover
    // `-wal` would be replayed into the database created on the next launch.
    _deleteWithCompanions(file);
  }

  /// Drops the drafts the editor holds in memory, cancelling their pending
  /// debounced writes, then empties the drafts database through its live
  /// connection — otherwise a draft the user just discarded would be
  /// restored into the editor, or written back moments later.
  Future<void> clearEditorDb() async {
    // Drop the in-memory drafts first: a debounced write that fired while
    // the rows were being deleted would land after them.
    _editorStateService()?.resetDrafts();
    await _emptyDatabase(_editorDb(), subDomain: 'clearEditorDb');
  }

  /// Empties the sync database — outbox, sequence log, host activity, inbound
  /// queue, queue markers, onboarding rounds and watermarks — through its
  /// live connection.
  Future<void> clearSyncDb() =>
      _emptyDatabase(_syncDatabase(), subDomain: 'clearSyncDb');

  /// Deletes every row of every table in [db] and reclaims the space, on the
  /// connection the app is using.
  ///
  /// Unlinking the file instead would leave every service holding the old
  /// handle writing into a ghost inode until restart, and an orphaned `-wal`
  /// beside the file created on the next launch. Emptying the tables keeps
  /// every handle valid, takes effect immediately, and ends with the same
  /// schema and no rows. Tables come from `sqlite_master`, not Drift's
  /// `allTables`, because the sync watermarks are created by raw migration
  /// SQL and would otherwise be skipped.
  Future<void> _emptyDatabase(
    GeneratedDatabase db, {
    required String subDomain,
  }) async {
    final tables = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name NOT LIKE 'sqlite_%'",
        )
        .get();
    final names = [for (final row in tables) row.read<String>('name')];
    await db.transaction(() async {
      for (final name in names) {
        await db.customStatement('DELETE FROM "$name"');
      }
    });
    await db.customStatement('VACUUM');
    // Raw statements bypass Drift's stream invalidation; tell every watched
    // query (the outbox count behind the sync badge, for one) that its
    // tables changed, or it would show the pre-reset value until the next
    // ordinary write.
    db.notifyUpdates({
      for (final name in names) TableUpdate(name, kind: UpdateKind.delete),
    });
    _logger.log(
      LogDomain.database,
      'Emptied ${names.length} table(s)',
      subDomain: subDomain,
    );
  }

  /// Removes [file] and the `-wal`, `-shm` and `-journal` companions SQLite
  /// keeps beside it. Call only on a closed database.
  static void _deleteWithCompanions(File file) {
    for (final suffix in const ['', '-wal', '-shm', '-journal']) {
      final companion = File('${file.path}$suffix');
      if (companion.existsSync()) {
        companion.deleteSync();
      }
    }
  }

  /// Runs `PRAGMA quick_check` against every registered database and returns
  /// one report per store, in the order checked.
  ///
  /// Nothing here repairs anything: the point is to tell a user whose app is
  /// behaving strangely whether the files under it are sound, and to name the
  /// store that is not. A store that is not registered is skipped rather than
  /// reported, so a build without the agent or embedding databases does not
  /// show phantom results.
  Future<List<DatabaseIntegrityReport>> checkIntegrity() async {
    final reports = <DatabaseIntegrityReport>[];
    for (final (:name, :database) in _integrityStores()) {
      try {
        reports.add(await quickCheck(name, database));
      } catch (e, stackTrace) {
        _logger.error(
          LogDomain.database,
          e,
          stackTrace: stackTrace,
          subDomain: 'checkIntegrity',
        );
        reports.add((database: name, problems: ['$e']));
      }
    }
    return reports;
  }

  /// One-shot purge of `sent` outbox rows older than [retention].
  ///
  /// Deletes in chunks of [chunkSize] so the writer lock is released
  /// between batches and concurrent enqueue/claim/watch can interleave.
  /// Runs `VACUUM` after a non-empty purge to reclaim disk — this is
  /// the user-triggered Maintenance path; the periodic background prune
  /// in `OutboxService.runPrune` skips VACUUM because it typically
  /// releases only a day's worth of rows.
  ///
  /// Surfaces progress via [onProgress] (running deletion total). The
  /// final count is also logged under domain `MAINTENANCE`,
  /// subDomain `purgeSentOutbox` so a single purge run is easy to find
  /// in the log later.
  ///
  /// [now] is forwarded to the underlying chunked prune so tests can
  /// pin the cutoff to a deterministic instant. Production callers
  /// leave it null and pay the real-clock cutoff.
  Future<int> purgeSentOutboxItems({
    Duration retention = const Duration(days: 7),
    int chunkSize = 5000,
    void Function(int deletedSoFar)? onProgress,
    DateTime? now,
  }) async {
    final syncDb = _syncDatabase();
    final deleted = await syncDb.pruneSentOutboxItemsChunked(
      retention: retention,
      chunkSize: chunkSize,
      vacuumWhenDone: true,
      onProgress: onProgress,
      now: now,
    );
    _logger.log(
      LogDomain.database,
      'purgeSentOutbox removed=$deleted '
      'retentionDays=${retention.inDays} '
      'chunkSize=$chunkSize',
      subDomain: 'purgeSentOutbox',
    );
    return deleted;
  }

  /// Removes the FTS index file and its companions. Call only after the
  /// registered [Fts5Db] has been closed; [recreateFts5] does.
  Future<void> deleteFts5Db() async {
    final file = await getDatabaseFile(fts5DbFileName);
    final existed = file.existsSync();
    // Companions go regardless, so an orphaned `-wal` cannot be replayed
    // into the index rebuilt next.
    _deleteWithCompanions(file);
    _logger.log(
      LogDomain.database,
      existed
          ? 'FTS5 database DELETED'
          : 'Database file $fts5DbFileName does not exist',
      subDomain: existed ? 'recreateFts5' : 'deleteFts5Db',
    );
  }

  Future<void> recreateFts5({void Function(double)? onProgress}) async {
    final previous = _fts5Db;
    if (previous == null || _rebuild.value != null) {
      throw StateError('No search index available for rebuild');
    }
    final done = Completer<void>();
    _indexReady = false;
    _rebuild.value = done.future;
    try {
      await _replaceAndPopulate(previous, onProgress);
      _indexReady = true;
    } finally {
      _rebuild.value = null;
      done.complete();
    }
  }

  Future<void> _replaceAndPopulate(
    Fts5Db previous,
    void Function(double)? onProgress,
  ) async {
    // Close before unlinking: a file removed under an open connection keeps
    // being written by that connection until restart.
    await previous.close();
    try {
      await deleteFts5Db();
    } catch (e, stackTrace) {
      _logger.error(
        LogDomain.database,
        e,
        stackTrace: stackTrace,
        subDomain: 'deleteFts5Db',
      );
    }

    final fts5Db = _replaceFts5Db();
    _fts5Db = fts5Db;

    // A fresh index starts its own rebuild (`Fts5Db.migration`); catching up
    // here reports its progress to the maintenance sheet. The batches walk
    // the journal by rowid, and the search index service may run the same
    // catch-up meanwhile: the index serialises both.
    final entryCount = await _db.getJournalCount();
    var lastReportedPercentage = 0;
    await fts5Db.catchUp(
      _db,
      onProgress: (indexed) {
        final progress = entryCount > 0
            ? (indexed / entryCount).clamp(0.0, 1.0)
            : 1.0;
        final percentage = (progress * 100).round();
        if (percentage <= lastReportedPercentage) return;
        lastReportedPercentage = percentage;
        onProgress?.call(progress);
        _logger.log(
          LogDomain.database,
          'Progress: $percentage%, $indexed/$entryCount',
          subDomain: 'recreateFts5',
        );
      },
    );
  }
}
