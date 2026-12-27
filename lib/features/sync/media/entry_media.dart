import 'dart:io';

import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/audio_utils.dart';
import 'package:lotti/utils/document_path_guard.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:lotti/utils/video_utils.dart';
import 'package:matrix/matrix.dart';

/// The file an image, audio or video entry carries: where this device keeps
/// it, and the documents-relative path it travels under.
typedef EntryMedia = ({File file, String relativePath});

/// The media of [entity], or null for entry types that carry none.
///
/// The one resolution every sync path shares — the enqueue, the upload, the
/// media request answer and the deep-backfill inventory — so the size a
/// device advertises is the size of the file it would send. Pure path
/// resolution: it neither checks that the file exists nor consults the
/// attachment policy. The path of a video arrives by sync, so one that leads
/// out of the documents directory is no media of this app and never sent.
EntryMedia? entryMedia(
  JournalEntity entity, {
  required Directory documentsDirectory,
}) => switch (entity) {
  JournalImage() => (
    file: File(
      getFullImagePath(entity, documentsDirectory: documentsDirectory.path),
    ),
    relativePath: getRelativeImagePath(entity),
  ),
  JournalAudio() => (
    file: File(AudioUtils.getAudioPath(entity, documentsDirectory)),
    relativePath: AudioUtils.getRelativeAudioPath(entity),
  ),
  JournalVideo()
      when !isInsideDocuments(
        documentsDirectory.path,
        getFullVideoPath(entity, documentsDirectory: documentsDirectory.path),
      ) =>
    null,
  JournalVideo() => (
    file: File(
      getFullVideoPath(entity, documentsDirectory: documentsDirectory.path),
    ),
    relativePath: getRelativeVideoPath(entity),
  ),
  _ => null,
};

/// The size of [file] in bytes, or 0 when it is missing or unreadable: sync
/// treats an empty file as no file, the signature of an interrupted write.
Future<int> mediaFileLength(File file) async {
  try {
    return await file.length();
  } on FileSystemException {
    return 0;
  }
}

/// Whether the server takes a file as large as [file]. A larger one stays on
/// this device and its entry is sent without it: retrying would fail every
/// time and hold up the outbox. Asked before the file is read, so a large
/// video is never loaded into memory for nothing. When the limit is unknown
/// the upload itself decides.
///
/// The answer is kept beside the file ([staysHereMarkerPath]), for the entry
/// to say so and for the deep backfill not to offer what cannot be sent.
Future<bool> fitsServer(Client client, File file, DomainLogger logger) async {
  try {
    final limit = (await client.getConfig()).mUploadSize;
    if (limit == null) return true;
    final length = await mediaFileLength(file);
    final fits = length <= limit;
    final marker = File(staysHereMarkerPath(file.path));
    if (fits) {
      if (marker.existsSync()) await marker.delete();
    } else {
      try {
        await marker.writeAsString('$limit');
      } on FileSystemException {
        // A full disk: the entry cannot say so, but the file is still too
        // large to send.
      }
      logger.log(
        LogDomain.sync,
        'media stays on this device: bytes=$length limit=$limit',
        subDomain: 'sendMatrixMsg',
      );
    }
    return fits;
  } catch (_) {
    return true;
  }
}
