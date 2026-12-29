import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/social_import/logic/spotify_history_parser.dart';
import 'package:lotti/features/social_import/service/spotify_import_service.dart';
import 'package:lotti/features/social_import/service/zip_picker.dart';
import 'package:lotti/features/social_import/state/social_import_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:meta/meta.dart';

/// Where an import stands. It outlives its page, which the user can leave.
@immutable
sealed class SpotifyImportState {
  const new();
}

/// Nothing chosen yet, or [problem] with what was.
class SpotifyImportStart extends SpotifyImportState {
  const new({this.files = const [], this.problem});

  final List<PickedZip> files;
  final SpotifyHistoryProblem? problem;
}

class SpotifyImportReading extends SpotifyImportState {
  const new();
}

/// The history is read and can be imported.
class SpotifyImportPreview extends SpotifyImportState {
  new({
    required this.files,
    required this.history,
    required this.plan,
    this.fromYear,
  }) : plays = [
         for (final play in plan.fresh)
           if (fromYear == null || play.from.year >= fromYear) play,
       ];

  final List<PickedZip> files;
  final SpotifyHistory history;
  final SpotifyImportPlan plan;

  /// What is older stays out. All of it is imported when null.
  final int? fromYear;

  /// What is imported.
  final List<SpotifyPlay> plays;
}

class SpotifyImportRunning extends SpotifyImportState {
  const new(this.preview, {this.done = 0, this.isStopping = false});

  final SpotifyImportPreview preview;
  final int done;
  final bool isStopping;
}

class SpotifyImportFinished extends SpotifyImportState {
  const new(
    this.preview, {
    required this.added,
    required this.failed,
    required this.done,
    required this.end,
  });

  final SpotifyImportPreview preview;

  /// Over every run of the import.
  final int added;

  /// In the last one.
  final int failed;

  /// How many of the plays are taken care of.
  final int done;
  final SocialImportEnd end;
}

final spotifyImportServiceProvider = Provider<SpotifyImportService>(
  (ref) => SpotifyImportService(
    db: ref.watch(journalDbProvider),
    persistence: ref.watch(persistenceLogicProvider),
  ),
  name: 'spotifyImportServiceProvider',
);

final spotifyHistoryReaderProvider =
    Provider<Future<SpotifyHistory> Function(List<String> paths)>(
      (ref) => readSpotifyHistory,
      name: 'spotifyHistoryReaderProvider',
    );

final spotifyImportControllerProvider =
    NotifierProvider<SpotifyImportController, SpotifyImportState>(
      SpotifyImportController.new,
      name: 'spotifyImportControllerProvider',
    );

class SpotifyImportController extends Notifier<SpotifyImportState> {
  bool _stop = false;
  List<PickedZip> _files = const [];

  /// The files being read. Another choice has to keep them, or Android deletes
  /// its copies. After that the history is in memory.
  List<PickedZip> get filesInUse => _files;

  @override
  SpotifyImportState build() => const SpotifyImportStart();

  /// Lets the user choose the ZIPs and reads them.
  Future<void> chooseFiles() async {
    final before = state;
    // Android copies what was chosen before it answers, which takes a while.
    state = const SpotifyImportReading();
    var files = const <PickedZip>[];
    try {
      files = await ref
          .read(zipPickerProvider)
          .pick(
            keeping: ref
                .read(socialImportControllerProvider.notifier)
                .filesInUse,
          );
      if (files.isEmpty) {
        state = before;
        return;
      }
      _files = files;
      final SpotifyHistory history;
      try {
        history = await ref.read(spotifyHistoryReaderProvider)([
          for (final file in files) file.path,
        ]);
      } finally {
        // They hold IP addresses and more that is not to stay.
        _files = const [];
        await _forget(files);
      }
      state = SpotifyImportPreview(
        files: files,
        history: history,
        plan: await ref.read(spotifyImportServiceProvider).plan(history.plays),
      );
    } on SpotifyHistoryException catch (exception) {
      state = SpotifyImportStart(files: files, problem: exception.problem);
    } on Object catch (exception, stackTrace) {
      _log(exception, stackTrace, 'read');
      state = SpotifyImportStart(
        files: files,
        problem: SpotifyHistoryProblem.damaged,
      );
    }
  }

  /// Leaves out what is older than [year], or nothing.
  void importFrom(int? year) {
    if (state case final SpotifyImportPreview preview) {
      state = SpotifyImportPreview(
        files: preview.files,
        history: preview.history,
        plan: preview.plan,
        fromYear: year,
      );
    }
  }

  /// Starts the import, or goes on with one that ended early.
  Future<void> run() async {
    final (preview, before) = switch (state) {
      final SpotifyImportPreview preview => (preview, 0),
      SpotifyImportFinished(:final preview, :final added) => (preview, added),
      _ => (null, 0),
    };
    if (preview == null) return;
    _stop = false;
    var done = 0;
    var result = (added: 0, failed: 0, cancelled: false);
    SocialImportEnd end;
    state = SpotifyImportRunning(preview);
    try {
      result = await ref
          .read(spotifyImportServiceProvider)
          .store(
            preview.plays,
            isCancelled: () => _stop,
            onProgress: (stored, soFar) {
              done = stored;
              result = soFar;
              state = SpotifyImportRunning(
                preview,
                done: done,
                isStopping: _stop,
              );
            },
          );
      end = result.cancelled
          ? SocialImportEnd.stopped
          : SocialImportEnd.complete;
    } on Object catch (exception, stackTrace) {
      _log(exception, stackTrace, 'store');
      end = SocialImportEnd.broken;
    }
    state = SpotifyImportFinished(
      preview,
      added: before + result.added,
      failed: result.failed,
      done: done,
      end: end,
    );
  }

  Future<void> _forget(List<PickedZip> files) async {
    try {
      await ref.read(zipPickerProvider).forget(files);
    } on Object catch (exception, stackTrace) {
      _log(exception, stackTrace, 'forget');
    }
  }

  /// Ends the import once the play it is working on is stored.
  void stop() {
    if (state case SpotifyImportRunning(:final preview, :final done)) {
      _stop = true;
      state = SpotifyImportRunning(preview, done: done, isStopping: true);
    }
  }

  void startOver() => state = const SpotifyImportStart();

  void _log(Object exception, StackTrace stackTrace, String step) => ref
      .read(domainLoggerProvider)
      .error(
        LogDomain.persistence,
        exception,
        stackTrace: stackTrace,
        subDomain: 'spotifyImport.$step',
      );
}
