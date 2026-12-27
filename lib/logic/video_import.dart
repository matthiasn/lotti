import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/audio_recorder_constants.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/media/video_facts.dart';
import 'package:lotti/logic/persistence_logic.dart';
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

/// Copies the video at [source] into the journal's own folder and stores an
/// entry for it, linked to [linkedId] when given.
///
/// The entry's id comes from [key], so importing the same video again lands
/// on the entry it already has. The file is copied as it is, never read into
/// memory. Null when the file is no video or could not be stored; what was
/// copied is then removed again.
Future<JournalVideo?> importVideoFile(
  File source, {
  required String key,
  required DateTime capturedAt,
  String? extension,
  Geolocation? geolocation,
  String? linkedId,
  String? categoryId,
  VideoFactsReader readFacts = readVideoFacts,
}) async {
  final type = (extension ?? p.extension(source.path))
      .replaceFirst('.', '')
      .toLowerCase();
  if (!videoExtensions.contains(type)) return null;
  File? copied;
  try {
    final persistence = getIt<PersistenceLogic>();
    final meta = await persistence.createMetadata(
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
    video = video.copyWith.data(duration: await readFacts(target.path));
    await persistence.createDbEntity(
      video,
      linkedId: linkedId,
      shouldAddGeolocation: false,
    );
    return video;
  } catch (exception, stackTrace) {
    getIt<DomainLogger>().error(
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
Future<int> importVideoXFiles(
  List<XFile> files, {
  String? linkedId,
  String? categoryId,
  Future<void> Function(String videoId)? onImported,
  VideoFactsReader readFacts = readVideoFacts,
}) async {
  var stored = 0;
  for (final file in files) {
    final source = File(file.path);
    if (!source.existsSync()) continue;
    final stat = source.statSync();
    final video = await importVideoFile(
      source,
      key: '${file.name}:${stat.size}:${stat.modified.toUtc()}',
      capturedAt: stat.modified,
      extension: p.extension(file.name),
      linkedId: linkedId,
      categoryId: categoryId,
      readFacts: readFacts,
    );
    if (video == null) continue;
    stored++;
    await onImported?.call(video.meta.id);
  }
  return stored;
}

/// Lets the user add videos from wherever this platform keeps them: the photo
/// library on macOS and mobile, a file dialog on Linux and Windows.
Future<void> importVideosForPlatform(
  BuildContext context, {
  String? linkedId,
  String? categoryId,
  Future<void> Function(String videoId)? onImported,
}) async {
  if (isLinux || isWindows) {
    await importVideoXFiles(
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
    final video = await importVideoFile(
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
