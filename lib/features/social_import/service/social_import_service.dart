import 'dart:io';
import 'dart:isolate';

import 'package:collection/collection.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/audio_recorder_constants.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/social_import/model/social_export.dart';
import 'package:lotti/features/social_import/service/social_archive.dart';
import 'package:lotti/logic/image_import.dart';
import 'package:lotti/logic/media/picture_to_jpeg.dart';
import 'package:lotti/logic/media/video_facts.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/services/metadata_service.dart';
import 'package:lotti/logic/video_import.dart';
import 'package:lotti/utils/entry_utils.dart';
import 'package:lotti/utils/file_utils.dart';
import 'package:path/path.dart' as p;

/// What an import came to.
typedef SocialImportResult = ({
  int posts,
  int photos,
  int videos,

  /// Photos and videos that no ZIP holds.
  int missing,

  /// Those of a kind or size that cannot be stored, or damaged ones.
  int unreadable,

  /// Entries the journal did not take.
  int failed,
  bool cancelled,
});

/// How an export compares with what is in the journal.
typedef SocialImportPlan = ({
  int newPosts,
  int newPhotos,
  int newVideos,

  /// Posts that are here from an earlier import.
  int known,

  /// Posts from an earlier import that the user deleted. They stay deleted.
  int deleted,
});

typedef _Unpack = ({String source, String target});

/// Stores the posts of an export as journal entries, their photos and videos
/// linked from them. It adds only what was never there: a second import brings
/// nothing back that the user deleted, and changes of a post that is here only
/// which photos came with it. Nothing here uses the network or a model.
class SocialImportService {
  const new({
    required this._db,
    required this._persistence,
    this._readVideo = readVideoFacts,
    this._toJpeg = pictureToJpeg,
  });

  final JournalDb _db;
  final PersistenceLogic _persistence;
  final VideoFactsReader _readVideo;
  final Future<bool> Function(String source, String target) _toJpeg;

  static const _postsPerBatch = 50;

  /// Pictures that become a JPEG here, as Flutter cannot show them everywhere.
  static const _converted = {'avif', 'webp'};

  Future<SocialImportPlan> plan(List<SocialExportPost> posts) async {
    var (fresh, photos, videos, known, deleted) = (0, 0, 0, 0, 0);
    final seen = <String>{};
    for (final batch in _batchesOf(posts)) {
      final stored = await _storedOf(batch);
      for (final post in batch) {
        final before = stored[postIdOf(post)];
        if (before == null) {
          fresh++;
        } else if (before.isDeleted) {
          deleted++;
          continue;
        } else {
          known++;
        }
        for (final media in post.media) {
          final id = _mediaId(post, media);
          if (stored.containsKey(id) || !seen.add(id)) continue;
          media.isVideo ? videos++ : photos++;
        }
      }
    }
    return (
      newPosts: fresh,
      newPhotos: photos,
      newVideos: videos,
      known: known,
      deleted: deleted,
    );
  }

  Future<SocialImportResult> store(
    List<SocialExportPost> posts, {
    required List<String> archivePaths,
    String? categoryId,
    void Function(int done, SocialImportResult soFar)? onProgress,
    bool Function()? isCancelled,
  }) async {
    bool isStopped() => isCancelled?.call() ?? false;
    var (added, photos, videos) = (0, 0, 0);
    var (missing, unreadable, failed) = (0, 0, 0);
    var done = 0;
    SocialImportResult result({bool cancelled = false}) => (
      posts: added,
      photos: photos,
      videos: videos,
      missing: missing,
      unreadable: unreadable,
      failed: failed,
      cancelled: cancelled,
    );

    try {
      for (final batch in _batchesOf(posts)) {
        if (isStopped()) return result(cancelled: true);
        final stored = await _storedOf(batch);
        final links = {
          for (final link
              in await _db.linksForEntryIdsBidirectionalIncludingRemoved({
                for (final post in batch) postIdOf(post),
              }))
            (link.fromId, link.toId),
        };
        final wanted = <String, SocialExportMedia>{};
        for (final post in batch) {
          if (stored[postIdOf(post)]?.isDeleted ?? false) continue;
          for (final media in post.media) {
            final id = _mediaId(post, media);
            // The first post that names it says which folder it goes to.
            if (!stored.containsKey(id)) wanted.putIfAbsent(id, () => media);
          }
        }
        final targets = {
          for (final MapEntry(key: id, value: media) in wanted.entries)
            if (_canStore(media))
              id: (
                source: media.path,
                target: p.join(
                  await createAssetDirectory(_directoryOf(media)),
                  '$id.${media.extension}',
                ),
              ),
        };
        final (:unpacked, :absent) = await _unpackInBackground(
          archivePaths,
          targets.values.toList(),
        );

        final here = <String>{};
        // False when it was stopped between two photos, which the next import
        // adds: a photo that is not here yet is added to a post that is.
        Future<bool> storeWhole(SocialExportPost post) async {
          final postId = postIdOf(post);
          if (stored[postId]?.isDeleted ?? false) return true;
          final isNew = stored[postId] == null;
          if (isNew) {
            if (!await _storePost(postId, post, categoryId)) {
              failed++;
              return true;
            }
            added++;
          }
          for (final media in post.media) {
            if (isStopped()) return false;
            final id = _mediaId(post, media);
            // Removed once taken, so one named by two posts is stored once.
            final fresh = wanted.remove(id);
            if (fresh == null) {
              // A link that was there and is gone was removed by the user.
              if ((here.contains(id) || _isHere(stored[id])) &&
                  !links.contains((postId, id))) {
                await _persistence.createLink(fromId: postId, toId: id);
              }
              continue;
            }
            final file = targets[id]?.target;
            if (absent.contains(file)) {
              missing++;
            } else if (!unpacked.contains(file)) {
              unreadable++;
            } else {
              switch (await _storeMedia(id, fresh, file!, postId)) {
                case null:
                  unreadable++;
                case false:
                  failed++;
                case true:
                  here.add(id);
                  media.isVideo ? videos++ : photos++;
              }
            }
          }
          final ids = {
            for (final media in post.media) _mediaId(post, media),
          }.where((id) => here.contains(id) || _isHere(stored[id]));
          if (!isNew && !await _complete(postId, ids, post.place)) failed++;
          return true;
        }

        for (final post in batch) {
          if (isStopped() || !await storeWhole(post)) break;
          done++;
          onProgress?.call(done, result());
        }
        // Unpacked, but no entry came of it.
        for (final id in wanted.keys) {
          final file = targets[id]?.target;
          if (unpacked.contains(file) && await _isUnknown(id)) {
            await _delete(file!);
          }
        }
      }
    } catch (_) {
      // What was stored of a post before it broke off counts too.
      onProgress?.call(done, result());
      rethrow;
    }

    // It can be stopped within the last post, too.
    return result(cancelled: done < posts.length);
  }

  static bool _isHere(JournalEntity? entry) =>
      entry != null && !entry.isDeleted;

  static Iterable<List<SocialExportPost>> _batchesOf(
    List<SocialExportPost> posts,
  ) => posts.slices(_postsPerBatch);

  /// What the journal holds of [posts] and their media, the deleted included.
  Future<Map<String, JournalEntity>> _storedOf(
    List<SocialExportPost> posts,
  ) async => {
    for (final entry in await _db.getJournalEntitiesForIdsIncludingDeleted({
      for (final post in posts) ...[
        postIdOf(post),
        for (final media in post.media) _mediaId(post, media),
      ],
    }))
      entry.meta.id: entry,
  };

  Future<bool> _storePost(
    String id,
    SocialExportPost post,
    String? categoryId,
  ) async =>
      await _persistence.createDbEntity(
        JournalEntity.socialPost(
          meta: await _persistence.createMetadata(
            id: id,
            dateFrom: post.at,
            dateTo: post.at,
            categoryId: categoryId,
          ),
          data: post.data.copyWith(
            mediaIds: [for (final it in post.media) _mediaId(post, it)],
          ),
          entryText: entryTextFromPlain(post.text),
          geolocation: post.place,
        ),
        shouldAddGeolocation: false,
        precondition: () => _isUnknown(id),
      ) ??
      false;

  /// Counts the photos [ids] among those that came with the post, when an album
  /// has grown since its last export, and notes how exact its [place] is
  /// where that is not known yet. All else stays as the user has it.
  Future<bool> _complete(
    String postId,
    Iterable<String> ids,
    Geolocation? place,
  ) => _persistence.updateEntity(
    postId,
    (post) => post is SocialPostEntry
        ? post.copyWith(
            geolocation: switch (post.geolocation) {
              Geolocation(accuracy: null) && final stored
                  when stored.latitude == place?.latitude &&
                      stored.longitude == place?.longitude =>
                stored.copyWith(accuracy: place?.accuracy),
              final stored => stored,
            },
            data: post.data.copyWith(
              mediaIds: {...post.data.mediaIds, ...ids}.toList(),
            ),
          )
        : null,
  );

  /// Whether the journal never had [id]. Asked again as it is written: a
  /// deletion can sync while the files are being unpacked.
  Future<bool> _isUnknown(String id) async =>
      (await _db.getJournalEntitiesForIdsIncludingDeleted({id})).isEmpty;

  /// Null when [file] cannot be shown, and then it is removed again.
  Future<bool?> _storeMedia(
    String id,
    SocialExportMedia media,
    String file,
    String postId,
  ) async {
    var name = p.basename(file);
    if (_converted.contains(media.extension)) {
      name = '$id.jpg';
      final readable = await _toJpeg(file, p.join(p.dirname(file), name));
      await _delete(file);
      if (!readable) return null;
    }
    final meta = await _persistence.createMetadata(
      id: id,
      dateFrom: media.at,
      dateTo: media.at,
    );
    final takenAt = media.takenAt ?? media.at;
    return await _persistence.createDbEntity(
          media.isVideo
              ? JournalEntity.journalVideo(
                  meta: meta,
                  data: VideoData(
                    capturedAt: takenAt,
                    videoFile: name,
                    videoDirectory: _directoryOf(media),
                    duration: await _readVideo(file),
                  ),
                )
              : JournalEntity.journalImage(
                  meta: meta,
                  data: ImageData(
                    capturedAt: takenAt,
                    imageId: id,
                    imageFile: name,
                    imageDirectory: _directoryOf(media),
                  ),
                ),
          linkedId: postId,
          shouldAddGeolocation: false,
          precondition: () => _isUnknown(id),
        ) ??
        false;
  }

  /// A file that cannot be deleted, as Windows keeps one that is still open,
  /// is no reason to stop an import.
  static Future<void> _delete(String file) async {
    try {
      await File(file).delete();
    } on FileSystemException {
      // It stays behind, unused.
    }
  }

  /// The id of the entry that [post] becomes.
  static String postIdOf(SocialExportPost post) =>
      MetadataService.deterministicId(
        'social:${post.data.platform.name}:post:${post.key}',
      );

  static String _mediaId(SocialExportPost post, SocialExportMedia media) =>
      MetadataService.deterministicId(
        'social:${post.data.platform.name}:media:${media.key}',
      );

  static String _directoryOf(SocialExportMedia media) {
    final day = DateFormat(
      AudioRecorderConstants.directoryDateFormat,
    ).format(media.at);
    return media.isVideo
        ? '/videos/$day/'
        : '${ImageImportConstants.directoryPrefix}$day/';
  }

  static bool _canStore(SocialExportMedia media) =>
      media.isVideo ||
      _converted.contains(media.extension) ||
      ImageImportConstants.standardExtensions.contains(media.extension);
}

/// Unpacks [files] in an isolate of its own. `unpacked` are the targets that are
/// there now, `absent` those whose source the ZIPs do not hold; one that is too
/// large or damaged is in neither. A full disk stops the import.
Future<({Set<String> unpacked, Set<String> absent})> _unpackInBackground(
  List<String> archivePaths,
  List<_Unpack> files,
) async {
  if (files.isEmpty) return (unpacked: <String>{}, absent: <String>{});
  return Isolate.run(() {
    final archive = SocialArchive.open(archivePaths);
    try {
      final absent = {
        for (final (:source, :target) in files)
          if (archive.sizeOf(source) == null) target,
      };
      return (
        absent: absent,
        unpacked: {
          for (final (:source, :target) in files)
            if (!absent.contains(target) && _unpack(archive, source, target))
              target,
        },
      );
    } finally {
      archive.close();
    }
  });
}

bool _unpack(SocialArchive archive, String source, String target) {
  final isVideo = videoExtensions.contains(
    p.extension(source).replaceFirst('.', '').toLowerCase(),
  );
  if (!isVideo &&
      archive.sizeOf(source)! > ImageImportConstants.maxFileSizeBytes) {
    return false;
  }
  try {
    archive.extract(source, target);
    return true;
  } on FileSystemException {
    rethrow;
  } on Exception {
    return false;
  }
}
