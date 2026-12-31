import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Brightness;

import 'package:clock/clock.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/widgets/map/map_tiles.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fallbacks.dart';
import '../../map/vector_tile_bytes.dart';
import '../../mocks/mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);

  const size = Size(320, 272);
  final gate = worldPoint(52.5163, 13.3777);
  final bytes = vectorTileBytes({
    'place_labels': [
      (tags: {'kind': 'city', 'name': 'Berlin'}, geometry: tileMove(9, 9)),
    ],
  });

  /// So many kilometres of Berlin.
  ({Offset centre, double span}) berlin(double kilometres) =>
      (centre: gate, span: kilometres / 24380);

  group('which tiles', () {
    test('are those of the scale the map is at, 256 to 512 px wide', () {
      expect(mapLevel(berlin(4), size), 12);
      for (final kilometres in [2.0, 5.0, 40.0, 300.0]) {
        final view = berlin(kilometres);
        final level = mapLevel(view, size)!;
        final side = size.shortestSide / view.span / (1 << level);
        expect(side, inInclusiveRange(256, 512));
      }
    });

    test('go over into the next ones before the scale changes', () {
      expect(mapLevelBlend(berlin(4), size), inInclusiveRange(0, 1));
      // From one level to the next: nothing for half of it, and then all.
      final view = berlin(40);
      final level = mapLevel(view, size)!;
      final blends = [
        for (var i = 0; i < 40; i++)
          if ((
                centre: view.centre,
                span:
                    size.shortestSide /
                    256 /
                    (1 << level) /
                    math.pow(2, i / 40),
              )
              case final closer)
            mapLevelBlend(closer, size),
      ];
      expect(blends.take(20), everyElement(0));
      expect(blends, [...blends]..sort());
      expect(blends.last, greaterThan(0.99));
      expect(mapLevelBlend(berlin(0.01), size), 0);
    });

    test('stop where the server has none closer up, and where the outline of '
        'the world does', () {
      expect(mapLevel(berlin(0.01), size), 14);
      expect(mapLevel(berlin(4000), size), isNull);
    });

    test('are all that show, and no other', () {
      final tiles = mapTilesIn(berlin(3), size, 14);
      final around = Rect.fromCenter(
        center: gate,
        width: 3 / 24380 * size.width / size.height,
        height: 3 / 24380,
      );
      for (final (:tile, :turn) in tiles) {
        final (:x, :y, z: _) = tile;
        expect(turn, 0);
        final at = Rect.fromLTWH(x / 16384, y / 16384, 1 / 16384, 1 / 16384);
        expect(at.overlaps(around), isTrue);
      }
      expect(tiles.map((it) => it.tile), contains((z: 14, x: 8800, y: 5373)));
      expect(tiles.map((it) => it.tile).toSet(), hasLength(tiles.length));
    });

    test('go on across the date line, and end at the poles', () {
      final tiles = mapTilesIn(
        (centre: const Offset(1, 0), span: 1 / 32),
        const Size.square(100),
        5,
      );
      expect(tiles, [
        (tile: (z: 5, x: 31, y: 0), turn: 0),
        (tile: (z: 5, x: 0, y: 0), turn: 1),
      ]);
    });
  });

  group('MapTiles', () {
    late MockDomainLogger logger;
    late List<String> asked;
    late Future<Uint8List> Function(String url) load;
    late MapTiles tiles;
    var told = 0;

    setUp(() {
      logger = MockDomainLogger();
      asked = [];
      told = 0;
      load = (_) async => bytes;
      tiles = MapTiles((url) {
        asked.add(url);
        return load(url);
      }, logger)..addListener(() => told++);
    });

    MapTile tile(int x) => (z: 14, x: x, y: 5373);

    test('loads each once, and tells when it is there', () async {
      addTearDown(tiles.dispose);
      unawaited(tiles.want([tile(1), tile(1)], by: 'map'));
      unawaited(tiles.want([tile(1)], by: 'map'));
      expect(asked, [
        'https://vector.openstreetmap.org/shortbread_v1/14/1/5373.mvt',
      ]);
      expect(tiles[tile(1)], isNull);
      await pumpEventQueue();
      expect(told, 1);
      final (:image, :labels, streets: _) = tiles[tile(1)]!;
      expect(image.width, greaterThanOrEqualTo(512));
      expect(labels.single.name, 'Berlin');
      await tiles.want([tile(1)], by: 'map');
      expect(asked, hasLength(1));
    });

    test('without a connection it asks again after a while, and calls it no '
        'error', () async {
      addTearDown(tiles.dispose);
      var now = DateTime(2026, 12, 25);
      load = (_) => throw const SocketException('offline');
      await withClock(Clock(() => now), () async {
        await tiles.want([tile(1)], by: 'map');
        now = now.add(const Duration(seconds: 29));
        await tiles.want([tile(1)], by: 'map');
        expect(asked, hasLength(1));
        now = now.add(const Duration(seconds: 2));
        load = (_) async => bytes;
        await tiles.want([tile(1)], by: 'map');
      });
      expect(asked, hasLength(2));
      expect(tiles[tile(1)], isNotNull);
      verifyZeroInteractions(logger);
    });

    test('a broken tile is logged and leaves the others alone', () async {
      addTearDown(tiles.dispose);
      load = (url) async =>
          url.contains('/1/') ? Uint8List.fromList([255]) : bytes;
      await tiles.want([tile(1), tile(2)], by: 'map');
      expect(tiles[tile(1)], isNull);
      expect(tiles[tile(2)], isNotNull);
      verify(
        () => logger.error(
          LogDomain.general,
          any<Object>(),
          stackTrace: any(named: 'stackTrace'),
          subDomain: 'mapTile',
        ),
      ).called(1);
    });

    test('lets go of the ones used longest ago, but of none in view', () async {
      addTearDown(tiles.dispose);
      final view = [for (var x = 0; x < 30; x++) tile(x)];
      await tiles.want(view, by: 'map');
      expect(view.where((it) => tiles[it] != null), hasLength(30));
      // Every look counts as a use, so the first is the oldest again.
      final first = tiles[tile(0)]!.image;
      final second = tiles[tile(1)]!.image;
      for (final it in [...view.skip(2), tile(0)]) {
        expect(tiles[it], isNotNull);
      }
      await tiles.want([tile(50)], by: 'map');
      expect(tiles[tile(50)], isNotNull);
      expect(second.debugDisposed, isTrue);
      expect(first.debugDisposed, isFalse);
      expect(view.where((it) => tiles[it] != null), hasLength(23));
    });

    test('several maps at once each keep what they show', () async {
      addTearDown(tiles.dispose);
      final one = [for (var x = 0; x < 20; x++) tile(x)];
      final other = [for (var x = 20; x < 40; x++) tile(x)];
      await tiles.want(one, by: 'one');
      await tiles.want(other, by: 'other');
      expect([...one, ...other].where((it) => tiles[it] == null), isEmpty);

      tiles.leave('one');
      expect(other.where((it) => tiles[it] == null), isEmpty);
      expect(one.where((it) => tiles[it] != null), hasLength(4));
    });

    test('a map can leave after the tiles are let go of', () async {
      final view = [for (var x = 0; x < 30; x++) tile(x)];
      await tiles.want(view, by: 'one');
      tiles.dispose();
      expect(() => tiles.leave('one'), returnsNormally);
    });

    test('a tile that comes after the tunnel is left is dropped', () async {
      final late = Completer<Uint8List>();
      load = (_) => late.future;
      unawaited(tiles.want([tile(1)], by: 'map'));
      tiles.dispose();
      late.complete(bytes);
      await pumpEventQueue();
      expect(told, 0);
      verifyZeroInteractions(logger);
    });
  });

  test('the tiles are let go of with the last map', () async {
    final container = ProviderContainer(
      overrides: [domainLoggerProvider.overrideWithValue(MockDomainLogger())],
    );
    addTearDown(container.dispose);
    final map = container.listen(mapTilesProvider(Brightness.dark), (_, _) {});
    final tiles = map.read();
    map.close();
    await container.pump();
    expect(() => tiles.addListener(() {}), throwsFlutterError);
  });

  group('mapTileFrom', () {
    const url = 'https://vector.openstreetmap.org/shortbread_v1/14/1/2.mvt';
    late List<http.Request> requests;
    late Directory folder;
    late CacheManager cache;
    late Uint8List served;
    var isOnline = true;
    final newer = vectorTileBytes(const {'ocean': []});

    setUp(() {
      requests = [];
      isOnline = true;
      served = bytes;
      folder = Directory.systemTemp.createTempSync('tunnel_map_tiles');
      cache = CacheManager(
        Config(
          'tunnel_map_tiles_test',
          repo: JsonCacheInfoRepository.withFile(File('${folder.path}/it')),
          fileSystem: MemoryCacheSystem(),
          fileService: HttpFileService(
            httpClient: MapTileClient(
              MockClient((request) async {
                requests.add(request);
                if (!isOnline) throw const SocketException('offline');
                return http.Response.bytes(
                  served,
                  200,
                  // What the server says.
                  headers: {'cache-control': 'public,max-age=300'},
                );
              }),
            ),
          ),
        ),
      );
    });
    tearDown(() async {
      await cache.dispose();
      folder.deleteSync(recursive: true);
    });

    test('says which app it is, and nothing of the entry', () async {
      expect(await mapTileFrom(cache, url), bytes);
      final request = requests.single;
      expect(request.url.toString(), url);
      expect(request.headers['User-Agent'], 'com.matthiasn.lotti');
      expect(request.headers.keys.map((it) => it.toLowerCase()), [
        'user-agent',
      ]);
      expect(request.body, isEmpty);
    });

    /// Reads the tile so many days after it was fetched first.
    Future<Uint8List> after(int days) => withClock(
      Clock.fixed(DateTime(2026).add(Duration(days: days, hours: 1))),
      () async {
        final tile = await mapTileFrom(cache, url);
        await pumpEventQueue();
        return tile;
      },
    );

    test('comes from the cache for 80 days without asking', () async {
      await after(0);
      served = newer;
      expect(await after(79), bytes);
      expect(requests, hasLength(1));
    });

    test(
      'in the ten days after that it still does, and is renewed for the next '
      'time',
      () async {
        await after(0);
        served = newer;
        expect(await after(81), bytes);
        expect(requests, hasLength(2));
        expect(await after(82), newer);
        // And again for as long.
        expect(await after(160), newer);
        expect(requests, hasLength(2));
      },
    );

    test('without a connection it is renewed another time', () async {
      await after(0);
      served = newer;
      isOnline = false;
      expect(await after(81), bytes);
      isOnline = true;
      expect(await after(82), bytes);
      expect(await after(83), newer);
    });

    test(
      'is a new one after 90 days, but an old one is better than none',
      () async {
        await after(0);
        served = newer;
        isOnline = false;
        expect(await after(91), bytes);
        isOnline = true;
        expect(await after(92), newer);
      },
    );

    test(
      'stays when the new one is broken, and is renewed another time',
      () async {
        await after(0);
        served = Uint8List.fromList('<html>'.codeUnits);
        expect(await after(81), bytes);
        expect(await after(91), bytes);
        isOnline = false;
        expect(await after(92), bytes);
        isOnline = true;
        served = newer;
        expect(await after(93), newer);
      },
    );

    test('is not kept when it is broken', () async {
      served = Uint8List.fromList('<html>'.codeUnits);
      await expectLater(after(0), throwsA(anything));
      served = bytes;
      expect(await after(1), bytes);
      expect(requests, hasLength(2));
    });

    test('without one the error is told', () async {
      isOnline = false;
      await expectLater(
        mapTileFrom(cache, url),
        throwsA(isA<SocketException>()),
      );
    });
  });
}
