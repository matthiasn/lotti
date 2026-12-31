import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fake_async/fake_async.dart';
import 'package:flutter/painting.dart' show Rect;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/service/event_share_exporter.dart';
import 'package:lotti/features/events/state/event_share_controller.dart';
import 'package:lotti/services/share_service.dart';
import 'package:lotti/widgets/map/map_tiles.dart';

import '../../../map/vector_tile_bytes.dart';
import '../../../mocks/mocks.dart';
import '../event_share_fixtures.dart';

const _opened = EventShareChoice(
  photos: {'quay-1', 'hall-1'},
  texts: {'quay-note'},
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the choice', () {
    late ProviderContainer container;
    final provider = eventShareChoiceProvider('gala');
    EventShareChoice choice() => container.read(provider)!;
    late EventShareChoiceController controller;

    setUp(() {
      container = ProviderContainer();
      addTearDown(container.dispose);
      controller = container.read(provider.notifier);
    });

    test('is there once the sheet was opened, and stays as it was left', () {
      controller.togglePhoto('quay-1');
      expect(container.read(provider), isNull);

      controller
        ..open(shareSource)
        ..togglePhoto('quay-1')
        ..open(shareSource);
      expect(choice().photos, {'quay-2', 'square-2', 'hall-1'});
    });

    test('ticks and unticks one at a time', () {
      controller
        ..open(shareSource)
        ..togglePhoto('square-1')
        ..toggleText('quay-note')
        ..toggleText('square-said')
        ..name('quay-1', 'The quay');
      expect(choice().photos, contains('square-1'));
      expect(choice().texts, {'square-said'});
      expect(choice().names, {'quay-1': 'The quay'});
    });

    test('All never ticks a private photo, and None keeps one ticked', () {
      final stop = shareSource.stops[1];
      controller
        ..open(shareSource)
        ..togglePhoto('square-2')
        ..toggleAll(stop);
      expect(choice().photos, contains('square-2'));
      expect(choice().photos, isNot(contains('square-1')));

      controller
        ..togglePhoto('square-1')
        ..toggleAll(stop);
      expect(choice().photos, contains('square-1'));
      expect(choice().photos, isNot(contains('square-2')));
    });
  });

  test('the files are made and handed over by the real ones', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(eventPhotoReaderProvider), readEventPhoto);
    expect(container.read(eventShareFileProvider), eventShareFile);
    // Tests run on a computer.
    expect(container.read(eventShareHandoverProvider), saveEventFile);
    expect(ShareService.instance, isNotNull);
  });

  group('the preview', () {
    late ui.Image photo;
    late List<(String, int)> read;
    setUp(() async {
      photo = await createTestImage(width: 30, height: 20, cache: false);
      read = [];
    });
    tearDown(() => photo.dispose());

    Future<ui.Image?> readPhoto(String path, int longest) async {
      read.add((path, longest));
      return photo.clone();
    }

    EventSharePreview previewOf(
      MapTiles tiles, {
      EventPhotoReader? reader,
      EventShareSource? source,
    }) => EventSharePreview(
      source: source ?? shareSource,
      labels: shareLabels,
      withPeople: (people) => 'with $people',
      tilesFor: (_) => tiles,
      read: reader ?? readPhoto,
    );

    MapTiles tilesFrom(Future<Uint8List> Function(String url) load) {
      final tiles = MapTiles(load, MockDomainLogger());
      addTearDown(tiles.dispose);
      return tiles;
    }

    Future<Uint8List> empty(String _) async => vectorTileBytes(const {});

    test('has the pages with the map, and says how much it is', () async {
      final preview = previewOf(tilesFrom(empty));
      addTearDown(preview.dispose);
      expect(preview.pages, isNull);
      expect(preview.isEmpty, isTrue);

      await preview.show(_opened);

      expect(photosOn(preview.pages!), ['quay-1', 'hall-1']);
      expect(preview.pages!.expand((it) => it.maps), hasLength(1));
      expect(preview.photoCount, 2);
      expect(preview.canMap, isTrue);
      expect(preview.isEmpty, isFalse);

      await preview.show(_opened.copyWith(format: EventShareFormat.story));
      expect(preview.format, EventShareFormat.story);
      expect(preview.pages!.length, greaterThan(2));
    });

    test('reads a photo once, and leaves out one it cannot', () async {
      final preview = previewOf(
        tilesFrom(empty),
        reader: (path, longest) async {
          read.add((path, longest));
          return path.contains('hall') ? null : photo.clone();
        },
      );
      addTearDown(preview.dispose);
      await preview.show(_opened);
      await preview.show(_opened.copyWith(hasCredit: false));

      expect(photosOn(preview.pages!), ['quay-1']);
      expect(preview.drawable(_opened).photos, isNot(contains('hall-1')));
      expect(preview.drawable(_opened).photos, contains('quay-1'));
      expect(read, [('/photos/quay-1.jpg', 640), ('/photos/hall-1.jpg', 640)]);
    });

    test('reads one that is framed again, larger', () async {
      final given = <ui.Image>[];
      final preview = previewOf(
        tilesFrom(empty),
        reader: (path, longest) async {
          read.add((path, longest));
          return (given..add(photo.clone())).last;
        },
      );
      await preview.show(_opened);
      final small = preview.photos['quay-1'];
      read.clear();
      const window = Rect.fromLTWH(0, 0, 0.5, 0.5);
      await preview.show(_opened.zoomed('quay-1', window));
      await preview.show(_opened.cropped('quay-1', window));
      await preview.show(_opened);

      expect(read, [('/photos/quay-1.jpg', 2048)]);
      expect(preview.photos['quay-1'], isNot(same(small)));
      // The small one can still be on the screen.
      expect(small!.debugDisposed, isFalse);
      preview.dispose();
      expect(given.every((it) => it.debugDisposed), isTrue);
    });

    test('of very many photos reads a few at a time, and smaller', () async {
      final source = EventShareSource(
        title: 'Gala',
        when: 'Thu',
        stops: [
          EventShareStop([
            for (var i = 0; i < 50; i++) shareItem('$i', photo: true),
          ]),
        ],
      );
      var open = 0;
      var most = 0;
      final preview = previewOf(
        tilesFrom(empty),
        source: source,
        reader: (path, longest) async {
          read.add((path, longest));
          most = ++open > most ? open : most;
          await null;
          open--;
          return photo.clone();
        },
      );
      addTearDown(preview.dispose);
      await preview.show(
        EventShareChoice(photos: {for (var i = 0; i < 50; i++) '$i'}),
      );

      expect(preview.photoCount, 50);
      expect(most, 4);
      expect(read.map((it) => it.$2).toSet(), {320});
    });

    test('leaves the map out without a connection, and tries again', () async {
      var isOnline = false;
      final preview = previewOf(
        tilesFrom(
          (url) => isOnline
              ? empty(url)
              : Future.error(const SocketException('offline')),
        ),
      );
      addTearDown(preview.dispose);
      await preview.show(_opened);
      expect(preview.canMap, isFalse);
      expect(preview.pages!.expand((it) => it.maps), isEmpty);
      expect(photosOn(preview.pages!), ['quay-1', 'hall-1']);

      isOnline = true;
      // Tiles that failed are left alone for a while, others are not.
      await preview.show(
        const EventShareChoice(photos: {'square-1', 'hall-1'}),
      );
      expect(preview.canMap, isTrue);
      expect(preview.pages!.expand((it) => it.maps), hasLength(1));
    });

    test('changed while the tiles are on their way, the map stays', () async {
      final online = Completer<void>();
      final preview = previewOf(
        tilesFrom((url) => online.future.then((_) => empty(url))),
      );
      addTearDown(preview.dispose);
      unawaited(preview.show(_opened));
      await pumpEventQueue();

      final last = preview.show(_opened.copyWith(names: {'quay-1': 'Quay'}));
      await pumpEventQueue();
      expect(preview.canMap, isTrue);

      online.complete();
      await last;
      expect(preview.canMap, isTrue);
      expect(preview.pages!.expand((it) => it.maps), hasLength(1));
    });

    test('does not wait for ever for a map', () {
      fakeAsync((async) {
        final preview = previewOf(
          tilesFrom((_) => Completer<Uint8List>().future),
        );
        var isSettled = false;
        unawaited(preview.show(_opened).then((_) => isSettled = true));
        async.flushMicrotasks();
        // It is there from the start, and fills up while the tiles come in.
        expect(preview.pages!.expand((it) => it.maps), hasLength(1));
        expect(isSettled, isFalse);

        async.elapse(EventSharePreview.patience);
        expect(isSettled, isTrue);
        expect(preview.canMap, isFalse);
        expect(preview.pages!.expand((it) => it.maps), isEmpty);
        preview.dispose();
      });
    });

    test('keeps the pages while the next photos are read', () async {
      final slow = Completer<ui.Image?>();
      final preview = previewOf(
        tilesFrom(empty),
        reader: (path, longest) =>
            path.contains('square') ? slow.future : readPhoto(path, longest),
      );
      addTearDown(preview.dispose);
      await preview.show(_opened);
      final before = preview.pages;

      unawaited(preview.show(_opened.copyWith(photos: {'square-1'})));
      await pumpEventQueue();
      expect(preview.pages, same(before));

      // Of two changes in a row only the last one is laid out.
      final last = preview.show(_opened.copyWith(photos: {'hall-1'}));
      expect(preview.settled, last);
      await last;
      slow.complete(photo.clone());
      await pumpEventQueue();
      expect(photosOn(preview.pages!), ['hall-1']);
    });

    test('closed while a photo is read, it lets go of it', () async {
      final slow = Completer<ui.Image?>();
      final preview = previewOf(
        tilesFrom(empty),
        reader: (_, _) => slow.future,
      );
      final shown = preview.show(_opened.copyWith(photos: {'hall-1'}));
      preview.dispose();
      final late = photo.clone();
      slow.complete(late);
      await shown;
      expect(late.debugDisposed, isTrue);
      expect(preview.pages, isNull);
    });
  });
}
