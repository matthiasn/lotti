import 'dart:typed_data';

import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/widgets/map/map_tiles.dart';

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
