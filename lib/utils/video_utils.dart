import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/utils/file_utils.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:path/path.dart' as p;

String getRelativeVideoPath(JournalVideo video) =>
    '${video.data.videoDirectory}${video.data.videoFile}';

String getFullVideoPath(JournalVideo video, {String? documentsDirectory}) =>
    p.normalize(
      p.join(
        documentsDirectory ?? getDocumentsDirectory().path,
        canonicalImageDirectory(video.data.videoDirectory).substring(1),
        video.data.videoFile,
      ),
    );

/// Where this device keeps the preview picture of the video at [videoPath].
/// It is made on each device and never synced.
String videoPosterPath(String videoPath) => '$videoPath.jpg';

/// The file beside [mediaPath] that says the sync server would not take it,
/// so it stays on this device.
String staysHereMarkerPath(String mediaPath) => '$mediaPath.local';
