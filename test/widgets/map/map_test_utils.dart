import 'dart:typed_data';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:lotti/widgets/map/map_tiles.dart';
import 'package:material_ui/material_ui.dart';

import '../../map/vector_tile_bytes.dart';
import '../../mocks/mocks.dart';

/// Map tiles without a server: from [load], or empty ones.
Override mapTilesOverride([Future<Uint8List> Function(String url)? load]) =>
    mapTilesProvider.overrideWith((ref, brightness) {
      final tiles = MapTiles(
        load ?? (_) async => vectorTileBytes(const {}),
        MockDomainLogger(),
        MapColors.of(brightness),
      );
      ref.onDispose(tiles.dispose);
      return tiles;
    });

MapCamera _camera(WidgetTester tester) =>
    tester.widget<FlutterMap>(find.byType(FlutterMap)).mapController!.camera;

/// Where the page's map has its dots, in the order they are painted.
List<LatLng> mapDots(WidgetTester tester) =>
    dotOffsets(tester).map(_camera(tester).screenOffsetToLatLng).toList();

/// The same on the map, in pixels.
List<Offset> dotOffsets(WidgetTester tester) {
  final camera = _camera(tester);
  final teal = MapColors.of(
    Theme.brightnessOf(tester.element(find.byType(FlutterMap))),
  ).tokens.colors.interactive.enabled;
  final dots = <Offset>[];
  expect(
    find.byWidgetPredicate((it) => it is CustomPaint && it.size == camera.size),
    paints..everything((method, arguments) {
      if (method == #drawCircle &&
          (arguments[2] as Paint).color.toARGB32() == teal.toARGB32()) {
        dots.add(arguments[0] as Offset);
      }
      return true;
    }),
  );
  return dots;
}

/// Remembers which maps have tiles in it.
class RecordingMapTiles extends MapTiles {
  new() : super((_) async => vectorTileBytes(const {}), MockDomainLogger());

  final Set<Object> maps = {};

  @override
  Future<void> want(Iterable<MapTile> tiles, {required Object by}) {
    maps.add(by);
    return super.want(tiles, by: by);
  }

  @override
  void leave(Object by) {
    maps.remove(by);
    super.leave(by);
  }
}
