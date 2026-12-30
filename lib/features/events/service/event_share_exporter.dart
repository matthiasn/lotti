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

/// How wide a page is as a picture: A4 at 300 dots to an inch, and what story
/// apps ask for.
const _paperWidth = 2480;
const _slideWidth = 1080;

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
  final width = page.size == eventSlideSize ? _slideWidth : _paperWidth;
  final scale = width / page.size.width;
  final size = Size(
    width.toDouble(),
    (page.size.height * scale).roundToDouble(),
  );
  final photos = <String, ui.Image>{};
  try {
    for (final PhotoMark(:id, :box) in page.photos) {
      final path = paths[id];
      if (path == null || photos.containsKey(id)) continue;
      // Where it is cut to fill the box, it is larger than the box.
      final photo = await read(path, (box.longestSide * scale * 1.5).ceil());
      if (photo != null) photos[id] = photo;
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

typedef EventShareFileMaker = Future<List<EventShareFile>> Function(
  List<EventSummaryPage> pages, {
  required EventShareFormat format,
  required String title,
  required Future<ui.Image> Function(EventSummaryPage page) draw,
});

/// The files that [pages] become: one PDF, or a picture for each slide.
Future<List<EventShareFile>> eventShareFiles(
  List<EventSummaryPage> pages, {
  required EventShareFormat format,
  required String title,
  required Future<ui.Image> Function(EventSummaryPage page) draw,
}) async {
  final name = eventShareFileName(title);
  final jpegs = <Uint8List>[];
  var size = Size.zero;
  // One at a time: a page is some 35 MB until it is a JPEG.
  for (final page in pages) {
    final image = await draw(page);
    size = Size(image.width.toDouble(), image.height.toDouble());
    jpegs.add(await _jpegOf(image));
  }
  return switch (format) {
    EventShareFormat.pdf => [
      (
        name: '$name.pdf',
        bytes: picturesToPdf(
          jpegs,
          width: size.width.toInt(),
          height: size.height.toInt(),
          title: title,
        ),
      ),
    ],
    EventShareFormat.story => [
      for (final (index, jpeg) in jpegs.indexed)
        (name: '$name ${index + 1}.jpg', bytes: jpeg),
    ],
  };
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

/// What came of handing files over: `name` is the file or the folder they were
/// saved to, null where the system's share sheet took over.
typedef EventShareOutcome = ({bool isDone, String? name});

/// Hands the files over: by the share sheet on a phone, [origin] being the
/// button it comes from, and by a save dialog on a computer.
typedef EventShareHandover = Future<EventShareOutcome> Function(
  List<EventShareFile> files, {
  Rect? origin,
});

const EventShareOutcome _notDone = (isDone: false, name: null);

EventShareHandover get handOverEventShare =>
    isMobile ? shareEventFiles : saveEventFiles;

/// Share sheets take files by their paths, so they are written to a folder of
/// their own. It is emptied before the next ones and not after, because the
/// app they go to may still be reading.
Future<EventShareOutcome> shareEventFiles(
  List<EventShareFile> files, {
  Rect? origin,
}) async {
  final folder = Directory(
    p.join((await getTemporaryDirectory()).path, 'event_share'),
  );
  if (folder.existsSync()) await folder.delete(recursive: true);
  await folder.create(recursive: true);
  final paths = <String>[];
  for (final (:name, :bytes) in files) {
    final file = File(p.join(folder.path, name));
    await file.writeAsBytes(bytes, flush: true);
    paths.add(file.path);
  }
  final isShared = await ShareService.instance.shareFiles(
    paths,
    origin: origin,
  );
  return (isDone: isShared, name: null);
}

Future<EventShareOutcome> saveEventFiles(
  List<EventShareFile> files, {
  Rect? origin,
}) async {
  if (files case [final file]) {
    final extension = p.extension(file.name).substring(1);
    final location = await getSaveLocation(
      suggestedName: file.name,
      acceptedTypeGroups: [
        XTypeGroup(label: extension.toUpperCase(), extensions: [extension]),
      ],
    );
    if (location == null) return _notDone;
    await File(location.path).writeAsBytes(file.bytes, flush: true);
    return (isDone: true, name: p.basename(location.path));
  }
  final folder = await getDirectoryPath();
  if (folder == null) return _notDone;
  for (final (:name, :bytes) in files) {
    await _freeFile(folder, name).writeAsBytes(bytes, flush: true);
  }
  return (isDone: true, name: p.basename(folder));
}

/// The user picked the folder and not the names, so nothing in it is replaced.
File _freeFile(String folder, String name) {
  var file = File(p.join(folder, name));
  for (var i = 2; file.existsSync(); i++) {
    file = File(
      p.join(
        folder,
        '${p.basenameWithoutExtension(name)} ($i)${p.extension(name)}',
      ),
    );
  }
  return file;
}
