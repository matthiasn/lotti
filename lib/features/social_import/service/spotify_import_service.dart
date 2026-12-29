import 'dart:isolate';

import 'package:archive/archive.dart';
import 'package:collection/collection.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/social_import/logic/spotify_history_parser.dart';
import 'package:lotti/features/social_import/service/social_archive.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/services/metadata_service.dart';

/// Why the chosen files cannot be imported.
enum SpotifyHistoryProblem {
  /// A file is damaged or no ZIP at all.
  damaged,

  /// The package "Account data" instead of "Extended streaming history".
  accountData,

  /// Spotify did not make it.
  unknown,
}

class SpotifyHistoryException implements Exception {
  const new(this.problem);

  final SpotifyHistoryProblem problem;
}

/// Reads the history in the ZIPs at [paths] on an isolate of its own. Throws a
/// [SpotifyHistoryException] when they hold none.
Future<SpotifyHistory> readSpotifyHistory(List<String> paths) =>
    Isolate.run(() => _read(paths));

SpotifyHistory _read(List<String> paths) {
  final SocialArchive archive;
  try {
    archive = SocialArchive.open(paths);
  } on ArchiveException {
    throw const SpotifyHistoryException(SpotifyHistoryProblem.damaged);
  }
  try {
    if (spotifyHistoryFiles(archive).isEmpty) {
      throw SpotifyHistoryException(
        isSpotifyAccountData(archive)
            ? SpotifyHistoryProblem.accountData
            : SpotifyHistoryProblem.unknown,
      );
    }
    return parseSpotifyHistory(archive);
  } on FormatException {
    // One of the files is cut off.
    throw const SpotifyHistoryException(SpotifyHistoryProblem.damaged);
  } finally {
    archive.close();
  }
}

/// How a history compares with what is in the journal.
typedef SpotifyImportPlan = ({
  /// Those that were never there, the first one first.
  List<SpotifyPlay> fresh,

  /// How many are here from an earlier import.
  int known,

  /// How many of an earlier import the user deleted. They stay deleted.
  int deleted,
});

typedef SpotifyImportResult = ({
  int added,

  /// Entries the journal did not take.
  int failed,
  bool cancelled,
});

/// Stores plays as journal entries. It adds only what was never there: a second
/// import brings nothing back that the user deleted and changes nothing.
class SpotifyImportService {
  const new({required this._db, required this._persistence});

  final JournalDb _db;
  final PersistenceLogic _persistence;

  static const _batch = 500;

  Future<SpotifyImportPlan> plan(List<SpotifyPlay> plays) async {
    final fresh = <SpotifyPlay>[];
    var (known, deleted) = (0, 0);
    for (final batch in plays.slices(_batch)) {
      final stored = await _storedOf(batch);
      for (final play in batch) {
        switch (stored[idOf(play)]) {
          case null:
            fresh.add(play);
          case JournalEntity(isDeleted: true):
            deleted++;
          case _:
            known++;
        }
      }
    }
    return (fresh: fresh, known: known, deleted: deleted);
  }

  /// Stores [plays]. Those that are there by now are passed over, so an import that
  /// ended early goes on by running it again.
  Future<SpotifyImportResult> store(
    List<SpotifyPlay> plays, {
    required void Function(int done, SpotifyImportResult soFar) onProgress,
    required bool Function() isCancelled,
  }) async {
    var (added, failed, done) = (0, 0, 0);
    SpotifyImportResult result({bool cancelled = false}) =>
        (added: added, failed: failed, cancelled: cancelled);
    // As often as it can be seen, not for each of a hundred thousand.
    for (final batch in plays.slices(200)) {
      final stored = await _storedOf(batch);
      for (final play in batch) {
        if (isCancelled()) {
          onProgress(done, result());
          return result(cancelled: true);
        }
        final id = idOf(play);
        if (!stored.containsKey(id)) {
          switch (await _store(id, play)) {
            case true:
              added++;
            // It came by sync since.
            case false when !await _isUnknown(id):
              break;
            case _:
              failed++;
          }
        }
        done++;
      }
      onProgress(done, result());
    }
    return result();
  }

  Future<bool?> _store(String id, SpotifyPlay play) async =>
      _persistence.createDbEntity(
        JournalEntity.listen(
          meta: await _persistence.createMetadata(
            id: id,
            dateFrom: play.from,
            dateTo: play.to,
          ),
          data: play.data,
        ),
        shouldAddGeolocation: false,
        precondition: () => _isUnknown(id),
      );

  Future<bool> _isUnknown(String id) async =>
      (await _db.getJournalEntitiesForIdsIncludingDeleted({id})).isEmpty;

  Future<Map<String, JournalEntity>> _storedOf(
    List<SpotifyPlay> plays,
  ) async => {
    for (final entry in await _db.getJournalEntitiesForIdsIncludingDeleted({
      for (final play in plays) idOf(play),
    }))
      entry.meta.id: entry,
  };

  static String idOf(SpotifyPlay play) =>
      MetadataService.deterministicId('spotify:play:${play.key}');
}
