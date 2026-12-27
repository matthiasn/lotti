import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/audio_recorder_constants.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/logic/media/video_facts.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/file_utils.dart';
import 'package:lotti/utils/geohash.dart';
import 'package:lotti/utils/platform.dart';
import 'package:lotti/utils/video_utils.dart';
import 'package:path/path.dart' as p;
import 'package:wechat_assets_picker/wechat_assets_picker.dart';

/// The video files the player opens on every platform.
const videoExtensions = {'mp4', 'mov', 'm4v', 'webm', '3gp', 'mkv', 'avi'};

typedef VideoFactsReader = Future<Duration?> Function(String path);

final videoImporterProvider = Provider<VideoImporter>(
  (ref) => VideoImporter(
    db: ref.watch(journalDbProvider),
    persistence: ref.watch(persistenceLogicProvider),
    logger: ref.watch(domainLoggerProvider),
  ),
  name: 'videoImporterProvider',
);

/// Brings videos into the journal, each as an entry with its own copy of the
/// file.
class VideoImporter {
  const new({
    required this._db,
    required this._persistence,
    required this._logger,
    this._readFacts = readVideoFacts,
  });

  final JournalDb _db;
  final PersistenceLogic _persistence;
  final DomainLogger _logger;
  final VideoFactsReader _readFacts;

  /// Copies the video at [source] into the journal's own folder and stores an
  /// entry for it, linked to [linkedId] when given.
  ///
  /// The entry's id comes from [key], so importing the same video again lands
  /// on the entry it already has. The file is copied as it is, never read into
  /// memory. Null when the file is no video or could not be stored; what was
  /// copied is then removed again.
  Future<JournalVideo?> importFile(
    File source, {
    required String key,
    required DateTime capturedAt,
    String? extension,
    Geolocation? geolocation,
    String? linkedId,
    String? categoryId,
  }) async {
    final type = (extension ?? p.extension(source.path))
        .replaceFirst('.', '')
        .toLowerCase();
    if (!videoExtensions.contains(type)) return null;
    File? copied;
    try {
      final meta = await _persistence.createMetadata(
        dateFrom: capturedAt,
        dateTo: capturedAt,
        uuidV5Input: 'video:$key',
        flag: EntryFlag.import,
        categoryId: categoryId,
      );
      final day = DateFormat(
        AudioRecorderConstants.directoryDateFormat,
      ).format(capturedAt);
      var video = JournalVideo(
        meta: meta,
        data: VideoData(
          capturedAt: capturedAt,
          videoFile: '${meta.id}.$type',
          videoDirectory: '/videos/$day/',
        ),
        geolocation: geolocation,
      );
      final target = File(getFullVideoPath(video));
      if (!target.existsSync()) {
        await createAssetDirectory(video.data.videoDirectory);
        final part = copied = File('${target.path}.part');
        await source.copy(part.path);
        copied = await part.rename(target.path);
      }
      video = video.copyWith.data(duration: await _readFacts(target.path));
      final verdict = await _persistence.createDbEntity(
        video,
        linkedId: linkedId,
        shouldAddGeolocation: false,
      );
      // False is an entry that was there before. Null is a failure, already
      // logged: of the entry, or of its link with the entry stored, and then
      // the file is needed. So it is kept when the journal cannot say.
      if (verdict != null) return video;
      final copy = copied;
      copied = null;
      if (await _db.journalEntityById(meta.id) == null) await copy?.delete();
      return null;
    } catch (exception, stackTrace) {
      _logger.error(
        LogDomain.persistence,
        exception,
        stackTrace: stackTrace,
        subDomain: 'importVideoFile',
      );
      if (copied != null && copied.existsSync()) await copied.delete();
      return null;
    }
  }

  /// Imports the videos among [files], as dropped on the app or picked in a file
  /// dialog. [onImported] runs once for each. Returns how many were stored.
  Future<int> importXFiles(
    List<XFile> files, {
    String? linkedId,
    String? categoryId,
    Future<void> Function(String videoId)? onImported,
  }) async {
    var stored = 0;
    for (final file in files) {
      final source = File(file.path);
      if (!source.existsSync()) continue;
      final stat = source.statSync();
      final video = await importFile(
        source,
        key: '${file.name}:${stat.size}:${stat.modified.toUtc()}',
        capturedAt: stat.modified,
        extension: p.extension(file.name),
        linkedId: linkedId,
        categoryId: categoryId,
      );
      if (video == null) continue;
      stored++;
      await onImported?.call(video.meta.id);
    }
    return stored;
  }

  /// Lets the user add videos from wherever this platform keeps them: the photo
  /// library on macOS and mobile, a file dialog on Linux and Windows.
  Future<void> importForPlatform(
    BuildContext context, {
    String? linkedId,
    String? categoryId,
    Future<void> Function(String videoId)? onImported,
  }) async {
    if (isLinux || isWindows) {
      await importXFiles(
        await openFiles(
          acceptedTypeGroups: [
            XTypeGroup(extensions: videoExtensions.toList(growable: false)),
          ],
        ),
        linkedId: linkedId,
        categoryId: categoryId,
        onImported: onImported,
      );
      return;
    }
    // The gallery picker needs a device, as for photos.
    // coverage:ignore-start
    final access = await PhotoManager.requestPermissionExtend();
    if (!access.hasAccess || !context.mounted) return;
    final assets = await AssetPicker.pickAssets(
      context,
      pickerConfig: const AssetPickerConfig(
        maxAssets: 20,
        requestType: RequestType.video,
        textDelegate: EnglishAssetPickerTextDelegate(),
      ),
    );
    for (final asset in assets ?? const <AssetEntity>[]) {
      final file = await asset.originFile ?? await asset.file;
      if (file == null) continue;
      final place = await asset.latlngAsync();
      final hasPlace =
          place != null && (place.latitude != 0 || place.longitude != 0);
      final video = await importFile(
        file,
        key: '${asset.id}:${asset.createDateTime.toUtc()}',
        capturedAt: asset.createDateTime,
        geolocation: hasPlace
            ? Geolocation(
                createdAt: asset.createDateTime,
                latitude: place.latitude,
                longitude: place.longitude,
                geohashString: getGeoHash(
                  latitude: place.latitude,
                  longitude: place.longitude,
                ),
              )
            : null,
        linkedId: linkedId,
        categoryId: categoryId,
      );
      if (video != null) await onImported?.call(video.meta.id);
    }
    // coverage:ignore-end
  }
}
