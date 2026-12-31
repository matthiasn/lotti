import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/social_import/service/social_export_reader.dart';
import 'package:lotti/features/social_import/service/social_import_service.dart';
import 'package:lotti/features/social_import/service/zip_picker.dart';
import 'package:lotti/features/social_import/state/spotify_import_controller.dart';
import 'package:lotti/map/place_files.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:meta/meta.dart';

/// Where an import stands. It outlives its page, which the user can leave.
@immutable
sealed class SocialImportState {
  const new();
}

/// Nothing chosen yet, or [problem] with what was.
class SocialImportStart extends SocialImportState {
  const new({this.files = const [], this.problem});

  final List<PickedZip> files;
  final SocialExportProblem? problem;
}

class SocialImportReading extends SocialImportState {
  const new();
}

/// The export is read and can be imported.
class SocialImportPreview extends SocialImportState {
  const new({
    required this.files,
    required this.export,
    required this.plan,
    this.categoryId,
  });

  final List<PickedZip> files;
  final SocialExport export;
  final SocialImportPlan plan;
  final String? categoryId;
}

class SocialImportRunning extends SocialImportState {
  const new(this.preview, {this.done = 0, this.isStopping = false});

  final SocialImportPreview preview;
  final int done;
  final bool isStopping;
}

/// How an import ended.
enum SocialImportEnd {
  complete,
  stopped,

  /// It broke off, as with a full disk.
  broken,
}

class SocialImportFinished extends SocialImportState {
  const new(
    this.preview,
    this.result, {
    required this.done,
    required this.end,
  });

  final SocialImportPreview preview;

  /// What was added since the export was read, over every run of the import,
  /// and what the last run had to leave out.
  final SocialImportResult result;

  /// How many of the export's posts are taken care of.
  final int done;
  final SocialImportEnd end;
}

final socialImportServiceProvider = Provider<SocialImportService>(
  (ref) => SocialImportService(
    db: ref.watch(journalDbProvider),
    persistence: ref.watch(persistenceLogicProvider),
  ),
  name: 'socialImportServiceProvider',
);

/// Reads the export in the files at the given paths.
typedef SocialExportReader = Future<SocialExport> Function(
  List<String> paths, {
  required PlaceData? places,
});

final socialExportReaderProvider = Provider<SocialExportReader>(
  (ref) => readSocialExport,
  name: 'socialExportReaderProvider',
);

final socialImportControllerProvider =
    NotifierProvider<SocialImportController, SocialImportState>(
      SocialImportController.new,
      name: 'socialImportControllerProvider',
    );

class SocialImportController extends Notifier<SocialImportState> {
  bool _stop = false;

  List<PickedZip> _files = const [];

  /// The files this import reads from, also while it runs. Another choice has
  /// to keep them, or Android deletes its copies.
  List<PickedZip> get filesInUse => _files;

  /// The photos and videos in the totals, over every run of the import.
  Set<String> _counted = {};

  @override
  SocialImportState build() => const SocialImportStart();

  /// Lets the user choose the ZIPs of an export and reads them. With
  /// [adding], those chosen before stay: a large export comes in parts.
  Future<void> chooseFiles({bool adding = false}) async {
    final stateBefore = state;
    final before = switch (state) {
      SocialImportStart(:final files) ||
      SocialImportPreview(:final files) when adding => files,
      _ => const <PickedZip>[],
    };
    // Android copies what was chosen before it answers, which takes a while.
    state = const SocialImportReading();
    final List<PickedZip> picked;
    try {
      picked = await ref
          .read(zipPickerProvider)
          .pick(
            keeping: [
              ...before,
              ...ref.read(spotifyImportControllerProvider.notifier).filesInUse,
            ],
          );
    } on Object catch (exception, stackTrace) {
      _log(exception, stackTrace, 'pick');
      state = SocialImportStart(
        files: before,
        problem: SocialExportProblem.damaged,
      );
      return;
    }
    if (picked.isEmpty) {
      state = stateBefore;
      return;
    }
    final (kept, replaced) = (<PickedZip>[], <PickedZip>[]);
    for (final old in before) {
      (picked.any((it) => it.name == old.name) ? replaced : kept).add(old);
    }
    if (replaced.isNotEmpty) await _forget(replaced);
    _files = [...kept, ...picked];
    await _read(
      _files,
      categoryId: switch (stateBefore) {
        SocialImportPreview(:final categoryId) when adding => categoryId,
        _ => null,
      },
    );
  }

  Future<void> _read(List<PickedZip> files, {String? categoryId}) async {
    try {
      final export = await ref.read(socialExportReaderProvider)(
        [for (final file in files) file.path],
        places: await _places(),
      );
      final plan = await ref
          .read(socialImportServiceProvider)
          .plan(export.posts);
      state = SocialImportPreview(
        files: files,
        export: export,
        plan: plan,
        categoryId: categoryId,
      );
    } on SocialExportException catch (exception) {
      state = SocialImportStart(files: files, problem: exception.problem);
    } on Object catch (exception, stackTrace) {
      _log(exception, stackTrace, 'read');
      state = SocialImportStart(
        files: files,
        problem: SocialExportProblem.damaged,
      );
    }
  }

  /// Without them posts are imported all the same, only without their town.
  Future<PlaceData?> _places() async {
    try {
      return await ref.read(placeFilesProvider).load();
    } on Object catch (exception, stackTrace) {
      _log(exception, stackTrace, 'places');
      return null;
    }
  }

  /// Puts the posts into the category [id], or into none.
  void selectCategory(String? id) {
    if (state case final SocialImportPreview preview) {
      state = SocialImportPreview(
        files: preview.files,
        export: preview.export,
        plan: preview.plan,
        categoryId: id,
      );
    }
  }

  /// Starts the import, or goes on with one that ended early: what is there
  /// already is passed over.
  Future<void> run() async {
    final (preview, before) = switch (state) {
      final SocialImportPreview preview => (preview, null),
      SocialImportFinished(:final preview, :final result) => (preview, result),
      _ => (null, null),
    };
    if (preview == null) return;
    if (before == null) _counted = {};
    _stop = false;
    var done = 0;
    SocialImportResult sum(SocialImportResult result) => (
      posts: (before?.posts ?? 0) + result.posts,
      photos: (before?.photos ?? 0) + result.photos,
      videos: (before?.videos ?? 0) + result.videos,
      missing: result.missing,
      unreadable: result.unreadable,
      failed: result.failed,
      cancelled: result.cancelled,
    );
    var result = sum(_nothing);
    SocialImportEnd end;
    state = SocialImportRunning(preview);
    try {
      result = sum(
        await ref
            .read(socialImportServiceProvider)
            .store(
              preview.export.posts,
              archivePaths: [for (final file in preview.files) file.path],
              counted: _counted,
              categoryId: preview.categoryId,
              isCancelled: () => _stop,
              onProgress: (stored, soFar) {
                done = stored;
                result = sum(soFar);
                state = SocialImportRunning(
                  preview,
                  done: done,
                  isStopping: _stop,
                );
              },
            ),
      );
      end = result.cancelled
          ? SocialImportEnd.stopped
          : SocialImportEnd.complete;
    } on Object catch (exception, stackTrace) {
      _log(exception, stackTrace, 'store');
      end = SocialImportEnd.broken;
    }
    state = SocialImportFinished(preview, result, done: done, end: end);
    if (end == SocialImportEnd.complete) await _forget(preview.files);
  }

  static const SocialImportResult _nothing = (
    posts: 0,
    photos: 0,
    videos: 0,
    missing: 0,
    unreadable: 0,
    failed: 0,
    cancelled: false,
  );

  /// Ends the import once the posts it is working on are stored.
  void stop() {
    if (state case SocialImportRunning(:final preview, :final done)) {
      _stop = true;
      state = SocialImportRunning(preview, done: done, isStopping: true);
    }
  }

  void startOver() => state = const SocialImportStart();

  Future<void> _forget(List<PickedZip> files) async {
    try {
      await ref.read(zipPickerProvider).forget(files);
    } on Object catch (exception, stackTrace) {
      _log(exception, stackTrace, 'forget');
    }
  }

  void _log(Object exception, StackTrace stackTrace, String step) => ref
      .read(domainLoggerProvider)
      .error(
        LogDomain.persistence,
        exception,
        stackTrace: stackTrace,
        subDomain: 'socialImport.$step',
      );
}
