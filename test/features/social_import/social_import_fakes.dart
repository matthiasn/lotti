import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/social_import/logic/spotify_history_parser.dart';
import 'package:lotti/features/social_import/model/social_export.dart';
import 'package:lotti/features/social_import/service/social_export_reader.dart';
import 'package:lotti/features/social_import/service/social_import_service.dart';
import 'package:lotti/features/social_import/service/spotify_import_service.dart';
import 'package:lotti/features/social_import/service/zip_picker.dart';
import 'package:lotti/features/social_import/state/social_import_controller.dart';
import 'package:lotti/map/place_files.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../map/place_test_data.dart';
import '../../mocks/mocks.dart';

PickedZip zip(String name, {int bytes = 412300000}) =>
    (name: name, path: '/zips/$name', bytes: bytes);

class FakeZipPicker implements ZipPicker {
  List<PickedZip> next = [];
  Exception? fault;
  bool keepsCopies = false;

  /// Holds the choice until completed.
  Completer<void>? gate;
  final kept = <List<PickedZip>>[];
  final forgotten = <PickedZip>[];

  @override
  Future<List<PickedZip>> pick({List<PickedZip> keeping = const []}) async {
    kept.add(keeping);
    await gate?.future;
    if (fault case final fault?) throw fault;
    return next;
  }

  @override
  Future<void> forget(List<PickedZip> files) async {
    if (keepsCopies) throw const FileSystemException('busy');
    forgotten.addAll(files);
  }
}

/// Stores each post with a photo, one after the other.
class FakeSocialImportService implements SocialImportService {
  SocialImportPlan planned = (
    newPosts: 3,
    newPhotos: 3,
    newVideos: 0,
    known: 0,
    deleted: 0,
  );

  /// What the import has to leave out.
  ({int missing, int unreadable, int failed}) leftOut = (
    missing: 0,
    unreadable: 0,
    failed: 0,
  );

  /// Holds the import after its first post, or after [holdAt], until
  /// completed.
  Completer<void>? gate;
  int holdAt = 1;

  /// The disk is full once so many posts are stored.
  int? breaksAfter;
  String? categoryId;
  int runs = 0;

  /// The photos counted before each run. Each run counts one, named after it.
  final List<Set<String>> countedBefore = [];
  int _stored = 0;

  @override
  Future<SocialImportPlan> plan(
    List<SocialExportPost> posts,
  ) async => planned;

  @override
  Future<SocialImportResult> store(
    List<SocialExportPost> posts, {
    required List<String> archivePaths,
    required Set<String> counted,
    String? categoryId,
    void Function(int done, SocialImportResult soFar)? onProgress,
    bool Function()? isCancelled,
  }) async {
    runs++;
    countedBefore.add({...counted});
    counted.add('photo $runs');
    this.categoryId = categoryId;
    final before = _stored;
    SocialImportResult result({bool cancelled = false}) => (
      posts: _stored - before,
      photos: _stored - before,
      videos: 0,
      missing: leftOut.missing,
      unreadable: leftOut.unreadable,
      failed: leftOut.failed,
      cancelled: cancelled,
    );
    for (var done = 0; done < posts.length; done++) {
      if (isCancelled?.call() ?? false) return result(cancelled: true);
      if (done == breaksAfter) {
        throw const FileSystemException('No space left on device');
      }
      if (done >= _stored) _stored++;
      onProgress?.call(done + 1, result());
      if (done + 1 == holdAt) await gate?.future;
    }
    return result();
  }
}

/// An export of an invented penguin: joined in 2009, 3 posts until 2014.
SocialExport penguinExport({
  int undated = 0,
  int missingPhotos = 0,
  bool hasLikes = true,
}) => (
  posts: [
    SocialExportPost(
      key: 'joined',
      at: DateTime(2009, 3, 14),
      data: const SocialPostData(
        platform: SocialPlatform.facebook,
        kind: SocialPostKind.joined,
      ),
    ),
    SocialExportPost(
      key: 'fjord',
      at: DateTime(2012, 6),
      text: 'Out on the fjord',
      data: SocialPostData(
        platform: SocialPlatform.facebook,
        place: 'Nuuk, Greenland',
        likes: hasLikes ? 38 : null,
      ),
    ),
    SocialExportPost(
      key: 'ice',
      at: DateTime(2014, 6),
      data: const SocialPostData(platform: SocialPlatform.facebook),
    ),
  ],
  undated: undated,
  missingPhotos: missingPhotos,
  missingVideos: 0,
);

/// Has the sample of the real files.
MockPlaceFiles fakePlaceFiles() {
  final files = MockPlaceFiles();
  when(files.load).thenAnswer((_) async => realPlaces());
  return files;
}

List<Override> socialImportOverrides({
  required FakeZipPicker picker,
  required FakeSocialImportService service,
  SocialExport? export,
  void Function(List<String> paths)? onRead,
  void Function(PlaceData? places)? onPlaces,
  PlaceFiles? placeFiles,
}) => [
  zipPickerProvider.overrideWithValue(picker),
  socialImportServiceProvider.overrideWithValue(service),
  placeFilesProvider.overrideWithValue(placeFiles ?? fakePlaceFiles()),
  domainLoggerProvider.overrideWithValue(MockDomainLogger()),
  socialExportReaderProvider.overrideWithValue((
    paths, {
    required places,
  }) async {
    onRead?.call(paths);
    onPlaces?.call(places);
    if (paths.first.contains('html')) {
      throw const SocialExportException(SocialExportProblem.html);
    }
    if (paths.first.contains('beach')) {
      throw const SocialExportException(SocialExportProblem.unknown);
    }
    if (paths.first.contains('crash')) throw StateError('crash');
    return export ?? penguinExport();
  }),
];

/// Stores plays without a journal.
class FakeSpotifyImportService implements SpotifyImportService {
  /// How many of the plays are in the journal, or were.
  ({int known, int deleted}) there = (known: 0, deleted: 0);
  int failed = 0;

  /// Holds the import after its first play until completed.
  Completer<void>? gate;

  /// The disk is full once so many plays are stored.
  int? breaksAfter;
  final runs = <List<SpotifyPlay>>[];
  int _stored = 0;

  @override
  Future<SpotifyImportPlan> plan(List<SpotifyPlay> plays) async => (
    fresh: plays.skip(there.known + there.deleted).toList(),
    known: there.known,
    deleted: there.deleted,
  );

  @override
  Future<SpotifyImportResult> store(
    List<SpotifyPlay> plays, {
    required void Function(int done, SpotifyImportResult soFar) onProgress,
    required bool Function() isCancelled,
  }) async {
    runs.add(plays);
    final before = _stored;
    SpotifyImportResult result({bool cancelled = false}) =>
        (added: _stored - before, failed: failed, cancelled: cancelled);
    for (var done = 0; done < plays.length; done++) {
      if (isCancelled()) return result(cancelled: true);
      if (done == breaksAfter) {
        throw const FileSystemException('No space left on device');
      }
      if (done >= _stored) _stored++;
      onProgress(done + 1, result());
      if (done == 0) await gate?.future;
    }
    return result();
  }
}
