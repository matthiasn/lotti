import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/event_share_marks.dart';
import 'package:lotti/features/events/logic/event_share_pages.dart';
import 'package:lotti/features/events/service/event_share_exporter.dart';
import 'package:lotti/logic/video/slide_video.dart';
import 'package:lotti/services/share_service.dart';
import 'package:lotti/utils/platform.dart' as platform;
import 'package:lotti/widgets/map/map_tiles.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:share_plus/share_plus.dart';

import '../../../logic/video/mp4_reader.dart';
import '../../../mocks/mocks.dart';

class _MockSharePlus extends Mock implements SharePlus;

const _red = Color(0xFFFF0000);

/// A photo as a camera writes it: with where it was taken.
Uint8List _cameraPhoto(int width, int height) {
  final photo = img.Image(width: width, height: height)
    ..clear(img.ColorRgb8(255, 0, 0));
  photo.exif.gpsIfd
    ..gpsLatitude = -53.17
    ..gpsLongitude = -70.906;
  photo.exif.imageIfd['Make'] = 'IceCam';
  return img.encodeJpg(photo);
}

EventSummaryPage _page(Size size, {String id = 'a'}) => EventSummaryPage(
  size: size,
  ground: const Color(0xFFFFFFFF),
  marks: [PhotoMark(id, Rect.fromLTWH(0, 0, size.width, size.height / 2))],
  seconds: 1,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory folder;
  late String photo;
  late MapTiles tiles;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('event_share_test_');
    photo = (File(
      '${folder.path}/photo.jpg',
    )..writeAsBytesSync(_cameraPhoto(400, 200))).path;
    tiles = MapTiles((_) async => Uint8List(0), MockDomainLogger());
  });

  tearDown(() {
    tiles.dispose();
    folder.deleteSync(recursive: true);
  });

  Future<ui.Image> draw(EventSummaryPage page) => drawEventPage(
    page,
    paths: {'a': photo},
    tiles: tiles,
    outline: null,
  );

  group('a photo', () {
    test('is read no larger than it is needed', () async {
      final image = (await readEventPhoto(photo, 100))!;
      addTearDown(image.dispose);
      expect((image.width, image.height), (100, 50));
    });

    test('is not blown up', () async {
      final image = (await readEventPhoto(photo, 4000))!;
      addTearDown(image.dispose);
      expect((image.width, image.height), (400, 200));
    });

    test('that is missing or none is null', () async {
      expect(await readEventPhoto('${folder.path}/none.jpg', 100), isNull);
      final text = File('${folder.path}/text.jpg')..writeAsStringSync('hm');
      expect(await readEventPhoto(text.path, 100), isNull);
    });
  });

  test('a page is drawn at 300 dots to an inch, with its photos', () async {
    final image = await draw(_page(EventSummaryPaper.size));
    addTearDown(image.dispose);
    expect(image.width, 2480);
    expect(image.height, closeTo(3507, 1));

    final pixels = (await image.toByteData())!;
    Color at(int x, int y) {
      final offset = 4 * (y * image.width + x);
      return Color.fromARGB(
        pixels.getUint8(offset + 3),
        pixels.getUint8(offset),
        pixels.getUint8(offset + 1),
        pixels.getUint8(offset + 2),
      );
    }

    expect(at(1200, 800).r, closeTo(_red.r, 0.02));
    expect(at(1200, 800).g, closeTo(_red.g, 0.02));
    expect(at(1200, 3000), const Color(0xFFFFFFFF));
  });

  group('the file', () {
    test('of a story is a video', () async {
      final seen = <double>[];
      final (:name, :bytes) = (await eventShareFile(
        [_page(eventSlideSize)],
        format: EventShareFormat.story,
        title: 'Gala',
        draw: (page) => drawEventPage(
          // Small, for it to be quick.
          EventSummaryPage(
            size: const Size(20, 30),
            ground: page.ground,
            marks: page.marks,
          ),
          paths: {'a': photo},
          tiles: tiles,
          outline: null,
        ),
        onProgress: seen.add,
      ))!;

      expect(name, 'Gala.mp4');
      expect(latin1.decode(bytes.sublist(4, 12)), 'ftypisom');
      expect(readMp4(bytes).samples, hasLength(videoFramesPerSecond));
      expect(latin1.decode(bytes), isNot(contains('IceCam')));
      expect(seen, [1]);
    });

    test('is not made to the end if nobody wants it any more', () async {
      for (final format in EventShareFormat.values) {
        var drawn = 0;
        final file = await eventShareFile(
          [for (var i = 0; i < 4; i++) _page(const Size(20, 30))],
          format: format,
          title: 'Gala',
          draw: (page) {
            drawn++;
            return draw(page);
          },
          isCancelled: () => true,
        );
        expect(file, isNull);
        expect(drawn, lessThan(6));
      }
    });

    test(
      'of a PDF is not put together once the last page is not wanted',
      () async {
        var drawn = 0;
        final file = await eventShareFile(
          [for (var i = 0; i < 2; i++) _page(const Size(20, 30))],
          format: EventShareFormat.pdf,
          title: 'Gala',
          draw: (page) {
            drawn++;
            return draw(page);
          },
          isCancelled: () => drawn == 2,
        );
        expect(file, isNull);
      },
    );

    test('of a PDF says nothing of where the photos are from', () async {
      expect(
        img.decodeJpg(File(photo).readAsBytesSync())!.exif.gpsIfd.gpsLatitude,
        isNotNull,
        reason: 'the photo itself says where it was taken',
      );

      final seen = <double>[];
      final file = await eventShareFile(
        [_page(EventSummaryPaper.size), _page(EventSummaryPaper.size)],
        format: EventShareFormat.pdf,
        title: 'Gala: 1/2',
        onProgress: seen.add,
        draw: draw,
      );
      expect(seen.last, 1);

      final (:name, :bytes) = file!;
      expect(name, 'Gala 1 2.pdf');
      final text = latin1.decode(bytes);
      expect(text, startsWith('%PDF'));
      expect(text, contains('/Count 2'));
      expect(text, isNot(contains('IceCam')));
      expect(text, isNot(contains('Exif')));
    });
  });

  group('a file name', () {
    test('has nothing in it that a system refuses', () {
      expect(eventShareFileName(r'a/b\c:d*e?f"g<h>i|j'), 'a b c d e f g h i j');
      expect(eventShareFileName('../../etc/passwd'), 'etc passwd');
      expect(eventShareFileName('.hidden.'), 'hidden');
      expect(eventShareFileName('Gala\n🐧'), 'Gala 🐧');
    });

    test('is never empty and never too long', () {
      expect(eventShareFileName('  '), 'Lotti');
      expect(eventShareFileName('🐧' * 100).runes, hasLength(60));
    });
  });

  group('on a phone', () {
    late ShareService before;
    late _MockSharePlus share;

    setUpAll(() => registerFallbackValue(ShareParams(text: '')));

    setUp(() {
      final paths = MockPathProviderPlatform();
      when(paths.getTemporaryPath).thenAnswer((_) async => folder.path);
      final realPaths = PathProviderPlatform.instance;
      PathProviderPlatform.instance = paths;
      addTearDown(() => PathProviderPlatform.instance = realPaths);
      share = _MockSharePlus();
      before = ShareService.instance;
      ShareService.instance = ShareService(sharePlus: share);
      addTearDown(() => ShareService.instance = before);
    });

    test('it is shared from a folder that only holds the last', () async {
      final shared = <List<String>>[];
      when(() => share.share(any())).thenAnswer((invocation) async {
        final params = invocation.positionalArguments.single as ShareParams;
        shared.add([for (final file in params.files!) file.path]);
        return const ShareResult('', ShareResultStatus.success);
      });

      await shareEventFile((name: 'Old.pdf', bytes: Uint8List(3)));
      final outcome = await shareEventFile(
        (name: 'A.mp4', bytes: Uint8List.fromList([2])),
      );

      expect(outcome, (isDone: true, name: null));
      expect(shared.last.single, endsWith('/A.mp4'));
      expect(File(shared.last.single).readAsBytesSync(), [2]);
      expect(File(shared.first.single).existsSync(), isFalse);
    });

    test('backing out of the share sheet is not done', () async {
      when(() => share.share(any())).thenAnswer(
        (_) async => const ShareResult('', ShareResultStatus.dismissed),
      );
      expect(
        (await shareEventFile((name: 'A.pdf', bytes: Uint8List(1)))).isDone,
        isFalse,
      );
    });
  });

  group('on a computer', () {
    late FakeFileSelectorPlatform dialogs;

    setUp(() {
      dialogs = FakeFileSelectorPlatform();
      final real = FileSelectorPlatform.instance;
      FileSelectorPlatform.instance = dialogs;
      addTearDown(() => FileSelectorPlatform.instance = real);
    });

    test('it is saved where the user says', () async {
      dialogs.saveLocationToReturn = FileSaveLocation(
        '${folder.path}/Mine.pdf',
      );
      final outcome = await saveEventFile(
        (name: 'Gala.pdf', bytes: Uint8List.fromList([1, 2])),
      );

      expect(outcome, (isDone: true, name: 'Mine.pdf'));
      expect(dialogs.lastSuggestedName, 'Gala.pdf');
      expect(dialogs.lastAcceptedTypeGroups!.single.extensions, ['pdf']);
      expect(File('${folder.path}/Mine.pdf').readAsBytesSync(), [1, 2]);
    });

    test('nothing is written when the dialog is closed', () async {
      final before = folder.listSync().length;
      final file = (name: 'Gala.pdf', bytes: Uint8List(1));
      expect((await saveEventFile(file)).isDone, isFalse);
      expect(folder.listSync(), hasLength(before));
    });
  });

  group('of a photo that is looked at closely', () {
    Future<List<int>> readFor(List<PhotoMark> marks) async {
      final read = <int>[];
      final image = await drawEventPage(
        EventSummaryPage(
          size: EventSummaryPaper.size,
          ground: const Color(0xFFFFFFFF),
          marks: marks,
        ),
        paths: {'a': photo},
        tiles: tiles,
        outline: null,
        read: (path, longest) async {
          read.add(longest);
          return null;
        },
      );
      image.dispose();
      return read;
    }

    test('more is read, once for all of it on the page', () async {
      const box = Rect.fromLTWH(0, 0, 100, 100);
      const part = Rect.fromLTWH(0, 0, 0.5, 0.5);
      final whole = await readFor([const PhotoMark('a', box)]);
      final close = await readFor([const PhotoMark('a', box, part: part)]);
      expect(close.single, closeTo(2 * whole.single, 2));
      expect(
        await readFor([
          const PhotoMark('a', box),
          const PhotoMark('a', box, part: part),
        ]),
        close,
      );
      // But never more than a device can hold, and in flight always as much.
      const least = Rect.fromLTWH(0, 0, 0.2, 0.2);
      final most = await readFor([
        PhotoMark('a', Offset.zero & EventSummaryPaper.size, part: least),
      ]);
      expect(most, [4096]);
      expect(
        await readFor([const PhotoMark('a', box, isFlown: true)]),
        most,
      );
    });
  });

  test('a photo in flight is read once, for a few at a time', () async {
    final isMobile = platform.isMobile;
    platform.isMobile = true;
    addTearDown(() => platform.isMobile = isMobile);
    final source = (await readEventPhoto(photo, 100))!;
    addTearDown(source.dispose);
    final read = <String>[];
    final given = <ui.Image>[];
    final photos = EventPhotosInFlight((path, longest) async {
      read.add(path);
      if (path == 'none') return null;
      return (given..add(source.clone())).last;
    });

    Future<void> use(String path, [int longest = 4096]) async =>
        (await photos.read(path, longest))?.dispose();
    await use('a');
    await use('b');
    await use('a');
    expect(read, ['a', 'b']);
    // One that stands is smaller, and nothing to keep.
    await use('a', 500);
    expect(read, ['a', 'b', 'a']);

    // The third is one too many: the one not used for longest goes.
    await use('none');
    await use('a');
    expect(read, ['a', 'b', 'a', 'none']);
    await use('b');
    expect(read.last, 'b');

    photos.dispose();
    await pumpEventQueue();
    expect(given.every((it) => it.debugDisposed), isTrue);
  });
}
