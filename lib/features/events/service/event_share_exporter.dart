import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/painting.dart';
import 'package:image/image.dart' as img;
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/event_share_marks.dart';
import 'package:lotti/features/events/logic/pictures_to_pdf.dart';
import 'package:lotti/features/events/service/event_share_painter.dart';
import 'package:lotti/features/events/service/event_story_video.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:lotti/services/share_service.dart';
import 'package:lotti/utils/platform.dart';
import 'package:lotti/widgets/map/map_tiles.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Reads the photo at a path, no longer than so many pixels on a side. Null
/// when the device cannot read it.
typedef EventPhotoReader = Future<ui.Image?> Function(String path, int longest);

Future<ui.Image?> readEventPhoto(String path, int longest) async {
  try {
    final buffer = await ui.ImmutableBuffer.fromFilePath(path);
    final codec = await ui.instantiateImageCodecWithSize(
      buffer,
      getTargetSize: (width, height) {
        final scale = math.min(1, longest / math.max(width, height));
        return ui.TargetImageSize(
          width: math.max(1, (width * scale).round()),
          height: math.max(1, (height * scale).round()),
        );
      },
    );
    final photo = (await codec.getNextFrame()).image;
    codec.dispose();
    return photo;
  } on Object {
    return null;
  }
}

/// More of a photo than this is not read. A flight into it takes that much from
/// the start, for all its frames to be made of the same picture.
const _longestRead = 4096;

/// Reads through [read], and keeps the photos that are flown into: a flight is
/// made of hundreds of frames, and reading takes longer than drawing one.
class EventPhotosInFlight {
  new(this._read);

  final EventPhotoReader _read;
  final Map<String, Future<ui.Image?>> _kept = {};

  /// As many as slides are flown over at a time.
  static final int _most = isMobile ? 2 : 4;

  Future<ui.Image?> read(String path, int longest) async {
    if (longest < _longestRead) return _read(path, longest);
    // The one asked for last is the last to go.
    final photo = _kept.remove(path) ?? _read(path, longest);
    _kept[path] = photo;
    if (_kept.length > _most) _forget(_kept.remove(_kept.keys.first)!);
    return (await photo)?.clone();
  }

  void dispose() {
    _kept.values.forEach(_forget);
    _kept.clear();
  }

  static void _forget(Future<ui.Image?> photo) =>
      photo.then((it) => it?.dispose()).ignore();
}

/// How wide a page is as a picture: A4 at 300 dots to an inch.
const _paperWidth = 2480;

/// Draws a page as large as it is shared, which is also what is shown when the
/// user looks at it closely.
///
/// Only pixels are kept of a photo. Where and when it was taken, which the file
/// from the camera says, is not in what is shared.
Future<ui.Image> drawEventPage(
  EventSummaryPage page, {
  required Map<String, String> paths,
  required MapTiles tiles,
  required WorldOutline? outline,
  EventPhotoReader read = readEventPhoto,
}) async {
  final scale = page.size.height == eventSlideSize.height
      ? eventSlideScale
      : _paperWidth / page.size.width;
  final size = Size(
    (page.size.width * scale).roundToDouble(),
    (page.size.height * scale).roundToDouble(),
  );
  final photos = <String, ui.Image>{};
  try {
    // One can be on a page twice, all of it and a detail.
    final wanted = <String, int>{};
    for (final PhotoMark(:id, :box, :part, :isFlown) in page.photos) {
      // Where it is cut to fill the box, it is larger than the box.
      final longest = isFlown
          ? _longestRead
          : math.min(
              _longestRead,
              (box.longestSide * scale * 1.5 / part.shortestSide).ceil(),
            );
      wanted[id] = math.max(longest, wanted[id] ?? 0);
    }
    for (final MapEntry(key: id, value: longest) in wanted.entries) {
      final path = paths[id];
      if (path == null) continue;
      if (await read(path, longest) case final photo?) photos[id] = photo;
    }
    final recorder = ui.PictureRecorder();
    EventSummaryPainter(
      page: page,
      photos: photos,
      tiles: tiles,
      outline: outline,
    ).paint(Canvas(recorder), size);
    final picture = recorder.endRecording();
    try {
      return await picture.toImage(size.width.toInt(), size.height.toInt());
    } finally {
      picture.dispose();
    }
  } finally {
    for (final photo in photos.values) {
      photo.dispose();
    }
  }
}

Future<Uint8List> _jpegOf(ui.Image image) async {
  final (width, height) = (image.width, image.height);
  final pixels = await image.toByteData();
  image.dispose();
  final data = TransferableTypedData.fromList([pixels!]);
  return Isolate.run(() {
    final picture = img.Image.fromBytes(
      width: width,
      height: height,
      bytes: data.materialize(),
      numChannels: 4,
    );
    return img.encodeJpg(picture.convert(numChannels: 3), quality: 88);
  });
}

/// One file to hand over.
typedef EventShareFile = ({String name, Uint8List bytes});

typedef EventShareFileMaker = Future<EventShareFile?> Function(
  List<EventSummaryPage> pages, {
  required EventShareFormat format,
  required String title,
  required EventPageDrawer draw,
  void Function(double done)? onProgress,
  bool Function()? isCancelled,
});

/// The file that [pages] become: a PDF, or a video of the slides. Null once
/// [isCancelled] says that nobody wants it any more.
Future<EventShareFile?> eventShareFile(
  List<EventSummaryPage> pages, {
  required EventShareFormat format,
  required String title,
  required EventPageDrawer draw,
  void Function(double done)? onProgress,
  bool Function()? isCancelled,
}) async {
  final name = eventShareFileName(title);
  if (format == EventShareFormat.story) {
    final video = await eventStoryVideo(
      pages,
      draw: draw,
      onProgress: onProgress,
      isCancelled: isCancelled,
    );
    return video == null ? null : (name: '$name.mp4', bytes: video);
  }
  final jpegs = <Uint8List>[];
  var size = Size.zero;
  // One at a time: a page is some 35 MB until it is a JPEG.
  for (final page in pages) {
    if (isCancelled?.call() ?? false) return null;
    final image = await draw(page);
    size = Size(image.width.toDouble(), image.height.toDouble());
    jpegs.add(await _jpegOf(image));
    onProgress?.call(jpegs.length / pages.length);
  }
  if (isCancelled?.call() ?? false) return null;
  return (
    name: '$name.pdf',
    bytes: picturesToPdf(
      jpegs,
      width: size.width.toInt(),
      height: size.height.toInt(),
      title: title,
    ),
  );
}

/// [title] as every system takes it for the name of a file.
String eventShareFileName(String title) {
  final name = title
      .replaceAll(RegExp(r'[\x00-\x1F\x7F/\\:*?"<>|]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(RegExp(r'^[. ]+|[. ]+$'), '');
  final short = String.fromCharCodes(name.runes.take(60)).trimRight();
  return short.isEmpty ? 'Lotti' : short;
}

/// What came of handing a file over: `name` is the one it was saved under, null
/// where the system's share sheet took over.
typedef EventShareOutcome = ({bool isDone, String? name});

/// Hands a file over: by the share sheet on a phone, [origin] being the button
/// it comes from, and by a save dialog on a computer.
typedef EventShareHandover = Future<EventShareOutcome> Function(
  EventShareFile file, {
  Rect? origin,
});

EventShareHandover get handOverEventShare =>
    isMobile ? shareEventFile : saveEventFile;

/// Share sheets take a file by its path, so it is written to a folder of its
/// own. That is emptied before the next one and not after, because the app it
/// goes to may still be reading.
Future<EventShareOutcome> shareEventFile(
  EventShareFile file, {
  Rect? origin,
}) async {
  final folder = Directory(
    p.join((await getTemporaryDirectory()).path, 'event_share'),
  );
  if (folder.existsSync()) await folder.delete(recursive: true);
  await folder.create(recursive: true);
  final path = p.join(folder.path, file.name);
  await File(path).writeAsBytes(file.bytes, flush: true);
  final isShared = await ShareService.instance.shareFiles(
    [path],
    origin: origin,
  );
  return (isDone: isShared, name: null);
}

Future<EventShareOutcome> saveEventFile(
  EventShareFile file, {
  Rect? origin,
}) async {
  final extension = p.extension(file.name).substring(1);
  final location = await getSaveLocation(
    suggestedName: file.name,
    acceptedTypeGroups: [
      XTypeGroup(label: extension.toUpperCase(), extensions: [extension]),
    ],
  );
  if (location == null) return (isDone: false, name: null);
  await File(location.path).writeAsBytes(file.bytes, flush: true);
  return (isDone: true, name: p.basename(location.path));
}
