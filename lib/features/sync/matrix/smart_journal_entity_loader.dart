// ignore_for_file: avoid_setters_without_getters

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/sync/matrix/descriptor_downloader.dart';
import 'package:lotti/features/sync/matrix/pipeline/attachment_descriptor.dart';
import 'package:lotti/features/sync/matrix/pipeline/attachment_index.dart';
import 'package:lotti/features/sync/matrix/sync_attachment_fetcher.dart';
import 'package:lotti/features/sync/matrix/sync_journal_entity_loader.dart';
import 'package:lotti/features/sync/matrix/utils/attachment_decoding.dart';
import 'package:lotti/features/sync/matrix/vector_clock_validator.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/atomic_write.dart';
import 'package:lotti/utils/audio_utils.dart';
import 'package:lotti/utils/file_utils.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:lotti/utils/video_utils.dart';

/// Smart loader that ensures JSON presence/currency based on an incoming vector
/// clock. Exact-generation envelopes are parsed directly from their referenced
/// Matrix attachment; legacy path-only envelopes use the mutable disk cache and
/// latest-by-path compatibility lookup.
class SmartJournalEntityLoader implements SyncJournalEntityLoader {
  new({
    required this._attachmentIndex,
    required SyncAttachmentFetcher attachmentFetcher,
    required DomainLogger loggingService,
    this.documentsDirectory,
    void Function()? onCachePurge,
  }) : _fetcher = attachmentFetcher,
       _logging = loggingService,
       _fileLoader = FileSyncJournalEntityLoader(
         documentsDirectory: documentsDirectory,
       ) {
    _vectorClockValidator = VectorClockValidator(
      loggingService: loggingService,
    );
    _descriptorDownloader = DescriptorDownloader(
      loggingService: loggingService,
      validator: _vectorClockValidator,
      fetcher: attachmentFetcher,
      onCachePurge: onCachePurge,
    );
  }

  final AttachmentIndex _attachmentIndex;
  final SyncAttachmentFetcher _fetcher;
  final DomainLogger _logging;
  @override
  final Directory? documentsDirectory;
  final FileSyncJournalEntityLoader _fileLoader;
  late final VectorClockValidator _vectorClockValidator;
  late final DescriptorDownloader _descriptorDownloader;

  set onCachePurge(void Function()? listener) {
    _descriptorDownloader.onCachePurge = listener;
  }

  void Function({required String entryId, required String relativePath})?
  _onMissingMedia;

  /// Called when an entry's image or audio file is absent locally and cannot
  /// be repaired from the [AttachmentIndex] — no descriptor for that path has
  /// been observed, or the download failed.
  ///
  /// This is the only signal that a blob is missing. The subscriber
  /// (`MediaRepairService`) turns it into a `SyncMediaRequest`, which is what
  /// makes a gap self-healing instead of silent and permanent: the entry
  /// applies either way, so nothing else would ever notice.
  set onMissingMedia(
    void Function({required String entryId, required String relativePath})?
    listener,
  ) {
    _onMissingMedia = listener;
  }

  @override
  Future<JournalEntity> load({
    required String jsonPath,
    VectorClock? incomingVectorClock,
    String? attachmentEventId,
  }) async {
    final targetFile = _resolveCandidateFile(jsonPath);
    // Build a canonical index key once and reuse it to avoid inconsistencies
    // across platforms (Windows vs. POSIX). The key always uses forward slashes
    // and has a single leading '/'. Any leading '/' or '\\' characters are trimmed.
    final indexKey = _buildIndexKey(jsonPath);
    if (attachmentEventId != null) {
      return _loadExactAttachment(
        jsonPath: jsonPath,
        indexKey: indexKey,
        attachmentEventId: attachmentEventId,
        incomingVectorClock: incomingVectorClock,
      );
    }
    // If we have an incoming vector clock, decide whether a fetch is needed.
    if (incomingVectorClock != null) {
      try {
        final local = await _fileLoader.load(
          jsonPath: jsonPath,
        );
        final localVc = local.meta.vectorClock;
        if (localVc != null) {
          final status = VectorClock.compare(localVc, incomingVectorClock);
          if (status == VclockStatus.a_gt_b || status == VclockStatus.equal) {
            // Repair any missing media even when JSON is current.
            await ensureMedia(local);
            return local; // local is current or newer; no fetch
          }
        }
      } on FileSystemException {
        // Expected when text arrives before the descriptor: treat as a local miss.
        // We fetch via AttachmentIndex below; log as an info event rather than exception.
        _logging.log(
          LogDomain.sync,
          'smart.local.miss path=$jsonPath',
          subDomain: 'SmartLoader.localMiss',
        );
      } catch (e, st) {
        // Unexpected read failure – keep as exception for diagnostics.
        _logging.error(
          LogDomain.sync,
          e,
          stackTrace: st,
          subDomain: 'SmartLoader.localRead',
        );
      }

      // Resolve descriptor via AttachmentIndex
      final eventForPath = _attachmentIndex.find(indexKey);
      if (eventForPath == null) {
        // Descriptor not yet available; let caller retry later.
        _logging.log(
          LogDomain.sync,
          'smart.fetch.miss path=$jsonPath key=$indexKey',
          subDomain: 'SmartLoader.fetch',
        );
        throw FileSystemException(
          'attachment descriptor not yet available',
          jsonPath,
        );
      }
      try {
        final descriptor = await _descriptorDownloader.download(
          descriptor: eventForPath,
          incomingVectorClock: incomingVectorClock,
          jsonPath: jsonPath,
        );
        await saveJson(targetFile.path, descriptor.json);
        _logging.log(
          LogDomain.sync,
          'smart.json.written path=$jsonPath bytes=${descriptor.bytesLength}',
          subDomain: 'SmartLoader.fetch',
        );
      } catch (e, st) {
        _logging.error(
          LogDomain.sync,
          e,
          stackTrace: st,
          subDomain: 'SmartLoader.fetchJson',
        );
        rethrow;
      }
    } else {
      // No incoming vector clock: fetch if file is missing/empty, else read.
      var needsFetch = false;
      try {
        if (!targetFile.existsSync()) {
          needsFetch = true;
        } else {
          needsFetch = targetFile.lengthSync() == 0;
        }
      } catch (_) {
        needsFetch = true;
      }
      if (needsFetch) {
        final eventForPath = _attachmentIndex.find(indexKey);
        if (eventForPath == null) {
          _logging.log(
            LogDomain.sync,
            'smart.fetch.miss(noVc) path=$jsonPath key=$indexKey',
            subDomain: 'SmartLoader.fetch',
          );
          throw FileSystemException(
            'attachment descriptor not yet available',
            jsonPath,
          );
        }
        try {
          final downloadedBytes = await _fetcher.download(
            eventForPath,
            pathForError: jsonPath,
          );
          if (downloadedBytes.isEmpty) {
            throw const FileSystemException('empty attachment bytes');
          }
          final bytes = await decodeAttachmentBytes(
            encoding: eventForPath.encoding,
            downloadedBytes: downloadedBytes,
            relativePath: jsonPath,
            logging: _logging,
          );
          final jsonString = utf8.decode(bytes);
          await saveJson(targetFile.path, jsonString);
          _logging.log(
            LogDomain.sync,
            'smart.json.written(noVc) path=$jsonPath bytes=${bytes.length}',
            subDomain: 'SmartLoader.fetch',
          );
        } catch (e, st) {
          _logging.error(
            LogDomain.sync,
            e,
            stackTrace: st,
            subDomain: 'SmartLoader.fetchJson.noVc',
          );
          rethrow;
        }
      }
    }

    // Read and return the entity from disk (either pre-existing or freshly written).
    final entity = await _fileLoader.load(
      jsonPath: jsonPath,
    );

    // Missing media must not block entity application. The JSON payload is the
    // authoritative state; referenced audio/image files can arrive later via
    // the attachment pipeline or descriptor catch-up.
    await ensureMedia(entity);
    return entity;
  }

  Future<JournalEntity> _loadExactAttachment({
    required String jsonPath,
    required String indexKey,
    required String attachmentEventId,
    required VectorClock? incomingVectorClock,
  }) async {
    final descriptorEvent = _attachmentIndex.findByEventId(attachmentEventId);
    if (descriptorEvent == null) {
      _logging.log(
        LogDomain.sync,
        'smart.fetch.miss.exact path=$jsonPath key=$indexKey '
        'eventId=$attachmentEventId',
        subDomain: 'SmartLoader.fetch',
      );
      throw FileSystemException(
        'attachment descriptor not yet available',
        jsonPath,
      );
    }

    if (_buildIndexKey(descriptorEvent.relativePath) != indexKey) {
      throw FormatException(
        'attachment descriptor path does not match envelope path',
        attachmentEventId,
      );
    }

    final String candidateJson;
    var bytesLength = 0;
    if (incomingVectorClock != null) {
      final descriptor = await _descriptorDownloader.download(
        descriptor: descriptorEvent,
        incomingVectorClock: incomingVectorClock,
        jsonPath: jsonPath,
      );
      candidateJson = descriptor.json;
      bytesLength = descriptor.bytesLength;
    } else {
      final downloadedBytes = await _fetcher.download(
        descriptorEvent,
        pathForError: jsonPath,
      );
      if (downloadedBytes.isEmpty) {
        throw const FileSystemException('empty attachment bytes');
      }
      final bytes = await decodeAttachmentBytes(
        encoding: descriptorEvent.encoding,
        downloadedBytes: downloadedBytes,
        relativePath: jsonPath,
        logging: _logging,
      );
      candidateJson = utf8.decode(bytes);
      bytesLength = bytes.length;
    }

    final decoded =
        (await decodeJsonStringMaybeIsolate(candidateJson))!
            as Map<String, dynamic>;
    final entity = JournalEntity.fromJson(decoded);
    _logging.log(
      LogDomain.sync,
      'smart.fetch.exact path=$jsonPath eventId=$attachmentEventId '
      'bytes=$bytesLength',
      subDomain: 'SmartLoader.fetch',
    );
    await ensureMedia(entity);
    return entity;
  }

  String _buildIndexKey(String rawPath) => normalizeAttachmentIndexKey(rawPath);

  @override
  Future<void> ensureMedia(JournalEntity entity) async {
    // A deleted entry makes no claim on its file: a purge's tombstone keeps
    // the path of a file it deleted on purpose (ADR 0131), and asking peers
    // for it would bring the file back.
    if (entity.meta.deletedAt != null) return;
    switch (entity) {
      case JournalImage():
        await _ensureMediaFile(
          getRelativeImagePath(entity),
          entryId: entity.meta.id,
          mediaType: 'image',
        );
      case JournalAudio():
        await _ensureMediaFile(
          AudioUtils.getRelativeAudioPath(entity),
          entryId: entity.meta.id,
          mediaType: 'audio',
        );
      case JournalVideo():
        await _ensureMediaFile(
          getRelativeVideoPath(entity),
          entryId: entity.meta.id,
          mediaType: 'video',
        );
      default:
        return; // No media to ensure
    }
  }

  /// The tail of the media checks, so each starts after the last.
  Future<void> _mediaTail = Future<void>.value();

  /// One at a time: entries are prepared in parallel, and a photo or a video
  /// is held in memory whole while it downloads.
  Future<void> _ensureMediaFile(
    String relativePath, {
    required String entryId,
    String? mediaType,
  }) {
    final turn = _mediaTail.then(
      (_) => _ensureMediaFileNow(
        relativePath,
        entryId: entryId,
        mediaType: mediaType,
      ),
    );
    _mediaTail = turn.then((_) {}, onError: (_) {});
    return turn;
  }

  Future<void> _ensureMediaFileNow(
    String relativePath, {
    required String entryId,
    String? mediaType,
  }) async {
    final rp = relativePath;
    // Centralized resolution + sandbox enforcement (rejects path traversal).
    final f = _resolveCandidateFile(rp);
    final fp = f.path;
    final descriptorKey = _buildIndexKey(rp);
    final ev = _attachmentIndex.find(descriptorKey);
    try {
      if (f.existsSync()) {
        final length = f.lengthSync();
        final declared = ev?.declaredSize;
        // A file shorter than its attachment declared is a truncated copy —
        // an interrupted write, or one an older build kept — and is fetched
        // again rather than shown cut off.
        if (length > 0 && (declared == null || length >= declared)) return;
        if (length > 0) {
          _logging.log(
            LogDomain.sync,
            'smart.media.truncated path=$rp length=$length declared=$declared',
            subDomain: 'SmartLoader.fetchMedia',
          );
        }
      }
    } catch (e, st) {
      _logging.error(
        LogDomain.sync,
        e,
        stackTrace: st,
        subDomain: 'SmartLoader.pathCheck',
      );
    }

    if (ev == null) {
      _logging.log(
        LogDomain.sync,
        'smart.media.miss path=$rp key=$descriptorKey',
        subDomain: 'SmartLoader.fetchMedia',
      );
      _onMissingMedia?.call(entryId: entryId, relativePath: rp);
      return;
    }
    try {
      Uint8List? downloadedBytes;
      for (var attempt = 0; attempt < 2; attempt++) {
        final bytes = await _fetcher.download(ev, pathForError: rp);
        if (bytes.isNotEmpty) {
          downloadedBytes = bytes;
          break;
        }
        final purged = await _maybePurgeCachedAttachment(ev, rp);
        if (!purged || attempt == 1) {
          throw const FileSystemException('empty attachment bytes');
        }
        _logging.log(
          LogDomain.sync,
          'smart.media.empty_bytes.refresh path=$rp',
          subDomain: 'SmartLoader.fetchMedia',
        );
      }
      final bytes = await decodeAttachmentBytes(
        encoding: ev.encoding,
        downloadedBytes: downloadedBytes!,
        relativePath: rp,
        logging: _logging,
      );
      await atomicWriteBytes(
        bytes: bytes,
        filePath: fp,
        logging: _logging,
        subDomain: 'SmartLoader.writeMedia',
      );
    } catch (e, st) {
      _logging.error(
        LogDomain.sync,
        e,
        stackTrace: st,
        subDomain: 'SmartLoader.fetchMedia',
      );
      _onMissingMedia?.call(entryId: entryId, relativePath: rp);
    }
  }

  File _resolveCandidateFile(String relativePath) {
    final documentsDirectory = this.documentsDirectory;
    return documentsDirectory == null
        ? resolveJsonCandidateFile(relativePath)
        : resolveJsonCandidateFileInDirectory(
            relativePath,
            documentsDirectory,
          );
  }

  Future<bool> _maybePurgeCachedAttachment(
    AttachmentDescriptor descriptor,
    String path,
  ) async {
    try {
      final uri = await _fetcher.purgeCached(descriptor);
      if (uri == null) return false;
      _logging.log(
        LogDomain.sync,
        'smart.media.empty_bytes.purge path=$path mxc=$uri',
        subDomain: 'SmartLoader.fetchMedia',
      );
      return true;
    } catch (e, st) {
      _logging.error(
        LogDomain.sync,
        e,
        stackTrace: st,
        subDomain: 'SmartLoader.fetchMedia.purge',
      );
      return false;
    }
  }
}
