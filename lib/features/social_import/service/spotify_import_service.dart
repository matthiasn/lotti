import 'dart:isolate';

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
  final plays = <String, SpotifyPlay>{};
  var (short, unnamed) = (0, 0);
  var (isHistory, isAccountData) = (false, false);
  try {
    // One by one: two exports give their files the same names.
    for (final path in paths) {
      final archive = SocialArchive.open([path]);
      try {
        if (spotifyHistoryFiles(archive).isEmpty) {
          isAccountData |= isSpotifyAccountData(archive);
          continue;
        }
        isHistory = true;
        final part = parseSpotifyHistory(archive);
        for (final play in part.plays) {
          plays[play.key] = play;
        }
        short += part.short;
        unnamed += part.unnamed;
      } finally {
        archive.close();
      }
    }
  } on FormatException {
    // No ZIP, or one of the files is cut off.
    throw const SpotifyHistoryException(SpotifyHistoryProblem.damaged);
  }
  if (!isHistory) {
    throw SpotifyHistoryException(
      isAccountData
          ? SpotifyHistoryProblem.accountData
          : SpotifyHistoryProblem.unknown,
    );
  }
  return (
    plays: plays.values.toList()..sort((a, b) => a.from.compareTo(b.from)),
    short: short,
    unnamed: unnamed,
  );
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
      try {
        final stored = await _storedOf(batch);
        for (final play in batch) {
          if (isCancelled()) return result(cancelled: true);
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
      } finally {
        // Also when it is stopped or breaks off.
        onProgress(done, result());
      }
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
