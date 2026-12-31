import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:http/http.dart' as http;
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/map/vector_tile.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';

/// A tile of the world map: 2^z by 2^z of them cover it.
typedef MapTile = ({int z, int x, int y});

/// A tile on the screen. The world goes on past its edge: `turn` is which one.
typedef MapTilePlace = ({MapTile tile, int turn});

/// A tile that is here: its picture, and the names on it.
typedef ReadyMapTile = ({
  ui.Image image,
  List<VectorTileLabel> labels,
  List<VectorTileStreet> streets,
});

/// The scale of the map's tiles in a [view] of this [size]: one is 256 to 512 px
/// wide on the screen. Null further out than [mapFurthestLevel], where the outline
/// of the world does.
int? mapLevel(MapView view, Size size) {
  final level = (math.log(size.shortestSide / view.span / 256) / math.ln2)
      .floor();
  return level < mapFurthestLevel ? null : math.min(level, _closestLevel);
}

/// How much of the tiles one level closer up there is over those of [mapLevel], for
/// a camera that comes closer: the streets of each are drawn for their own scale, and
/// from one to the other all at once they would jump.
double mapLevelBlend(MapView view, Size size) {
  final level = mapLevel(view, size);
  if (level == null || level == _closestLevel) return 0;
  final share = math.log(size.shortestSide / view.span / 256) / math.ln2;
  final t = ((share - level) * 2 - 1).clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

const int mapFurthestLevel = 5;
const int _closestLevel = 14;

/// The tiles of [level] that a [view] of this [size] shows.
List<MapTilePlace> mapTilesIn(MapView view, Size size, int level) {
  final count = 1 << level;
  final half = size / (2 * size.shortestSide) * view.span;
  int at(double share) => (share * count).floor();
  final Offset(:dx, :dy) = view.centre;
  return [
    for (
      var y = math.max(0, at(dy - half.height));
      y <= math.min(count - 1, at(dy + half.height));
      y++
    )
      for (var x = at(dx - half.width); x <= at(dx + half.width); x++)
        (
          tile: (z: level, x: x % count, y: y),
          turn: (x / count).floor(),
        ),
  ];
}

/// The tiles the maps have, drawn in their [MapColors].
///
/// They come from OpenStreetMap's vector tile server, whose usage policy asks for a
/// name of the app, for tiles to be kept at least a week, and for no more than is
/// looked at. It so learns roughly which areas are.
class MapTiles extends ChangeNotifier {
  new(this._load, this._logger, [this._colors = mapDark]);

  final Future<Uint8List> Function(String url) _load;
  final DomainLogger _logger;
  final MapColors _colors;

  /// Several screens full, at some 2 MB each.
  static const int _most = 24;

  /// Without a connection every tile fails. It is asked for again after this.
  static const Duration patience = Duration(seconds: 30);

  /// The one used last at the end.
  final Map<MapTile, ReadyMapTile> _ready = {};
  final Map<MapTile, Future<void>> _asked = {};

  /// What each map shows: several can be open at once.
  final Map<Object, Set<MapTile>> _wanted = {};
  final Map<MapTile, DateTime> _failed = {};
  bool _isDisposed = false;

  ReadyMapTile? operator [](MapTile tile) {
    final ready = _ready.remove(tile);
    return ready == null ? null : _ready[tile] = ready;
  }

  /// Loads those of [tiles] that are not here yet, and tells the listeners as
  /// each comes. It never fails: a tile that does is asked for again later.
  /// It ends once all of them have come or failed, whoever asked first.
  ///
  /// They stay until the same map, [by], wants others or [leave]s.
  Future<void> want(Iterable<MapTile> tiles, {required Object by}) {
    final wanted = _wanted[by] = tiles.toSet();
    final now = clock.now();
    return Future.wait([
      for (final tile in wanted)
        if (!_ready.containsKey(tile) && !_isRecent(_failed[tile], now))
          _asked[tile] ??= _get(tile).whenComplete(() {
            _asked.remove(tile);
          }),
    ]);
  }

  /// The map [by] is gone, and what only it showed makes room.
  void leave(Object by) {
    _wanted.remove(by);
    if (!_isDisposed) _forget();
  }

  static bool _isRecent(DateTime? failed, DateTime now) =>
      failed != null && now.difference(failed) < patience;

  Future<void> _get(MapTile tile) async {
    final (:z, :x, :y) = tile;
    try {
      final bytes = await _load(
        'https://vector.openstreetmap.org/shortbread_v1/$z/$x/$y.mvt',
      );
      if (_isDisposed) return;
      final VectorTile(:paths, :labels, :streets) = VectorTile.decode(bytes);
      _ready[tile] = (
        image: _drawn(paths, z),
        labels: labels,
        streets: streets,
      );
      _failed.remove(tile);
      _forget();
      notifyListeners();
    } on Object catch (error, stackTrace) {
      _failed[tile] = clock.now();
      // Being offline is no error: the outline of the world stays.
      if (error is SocketException) return;
      _logger.error(
        LogDomain.general,
        error,
        stackTrace: stackTrace,
        subDomain: 'mapTile',
      );
    }
  }

  /// Those in view stay, however many: they would only be asked for again.
  void _forget() {
    final inView = _wanted.values.expand((it) => it).toSet();
    final others = _ready.keys.where((it) => !inView.contains(it)).toList();
    for (final tile in others.take(math.max(0, _ready.length - _most))) {
      _ready.remove(tile)!.image.dispose();
    }
  }

  /// An image, because a town has too many streets to draw them for every frame.
  ui.Image _drawn(Map<VectorTileKind, Path> paths, int level) {
    const side = 768.0;
    final MapColors(:tokens, :land, :water) = _colors;
    final line = tokens.colors.text.highEmphasis;
    // Further out there are more of them.
    final near = ((level - 8) / 5).clamp(0.4, 1.0);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..scale(side)
      ..drawRect(
        Offset.zero & const Size(1, 1),
        Paint()..color = land,
      );
    for (final MapEntry(key: kind, value: path) in paths.entries) {
      final (Color color, double width) = switch (kind) {
        VectorTileKind.green => (
          tokens.colors.interactive.enabled.withValues(alpha: 0.09),
          0,
        ),
        VectorTileKind.water => (water, 0),
        VectorTileKind.minorRoad => (line.withValues(alpha: 0.1 * near), 1.4),
        VectorTileKind.rail => (line.withValues(alpha: 0.1 * near), 1.4),
        VectorTileKind.road => (line.withValues(alpha: 0.2 * near), 2.2),
        VectorTileKind.mainRoad => (line.withValues(alpha: 0.34), 3.2 * near),
      };
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = width == 0 ? PaintingStyle.fill : PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = width / 512,
      );
    }
    final picture = recorder.endRecording();
    final image = picture.toImageSync(side.toInt(), side.toInt());
    picture.dispose();
    return image;
  }

  @override
  void dispose() {
    _isDisposed = true;
    for (final (:image, labels: _, streets: _) in _ready.values) {
      image.dispose();
    }
    super.dispose();
  }
}

/// What a map is drawn with. In dark it is the ground the time tunnel floats in.
class MapColors {
  const new _(this.tokens, this.land);

  factory of(Brightness brightness) =>
      brightness == Brightness.dark ? mapDark : _light;

  static final MapColors _light = ._(
    dsTokensLight,
    dsTokensLight.colors.background.level01,
  );

  final DsTokens tokens;
  final Color land;
  Color get water => Color.alphaBlend(
    tokens.colors.alert.info.defaultColor.withValues(alpha: 0.34),
    land,
  );
}

const MapColors mapDark = ._(dsTokensDark, TunnelSceneHues.space);

final ProviderFamily<MapTiles, Brightness> mapTilesProvider = Provider
    .autoDispose
    .family<MapTiles, Brightness>((ref, brightness) {
      final tiles = MapTiles(
        (url) => mapTileFrom(_tileCache, url),
        ref.watch(domainLoggerProvider),
        MapColors.of(brightness),
      );
      ref.onDispose(tiles.dispose);
      return tiles;
    }, name: 'mapTilesProvider');

/// Apart from the other files the app keeps, which would push the tiles out.
/// A thousand are an estimated 250 MB if all are from the middle of a large city, and
/// those looked at longest ago go first.
final CacheManager _tileCache = CacheManager(
  Config(
    'mapTiles',
    stalePeriod: _keepsFor,
    maxNrOfCacheObjects: 1000,
    fileService: HttpFileService(httpClient: MapTileClient(http.Client())),
  ),
);

/// Streets seldom change, and the server is donated.
const Duration _keepsFor = Duration(days: 90);
const Duration _renewsAfter = Duration(days: 80);

/// The tile at [url], from [cache] for 90 days. In the last ten of them it still comes
/// from there, and a new one is fetched for the next time.
Future<Uint8List> mapTileFrom(BaseCacheManager cache, String url) async {
  Future<Uint8List> fetch() async {
    final fetched = await cache.downloadFile(
      url,
      authHeaders: {'User-Agent': 'com.matthiasn.lotti'},
    );
    return fetched.file.readAsBytes();
  }

  final old = await cache.getFileFromCache(url);
  if (old == null) return fetch();
  // The server calls a tile fresh for minutes only, and the days count from there.
  final age = clock.now().difference(old.validTill);
  if (age >= _keepsFor) {
    try {
      return await fetch();
    } on Object {
      // An old tile is better than none.
    }
  }
  final bytes = await old.file.readAsBytes();
  if (age >= _renewsAfter && age < _keepsFor) {
    // Only now: the new file replaces the old. Without a connection the next time
    // does it.
    fetch().ignore();
  }
  return bytes;
}

/// Lets only tiles through that can be read: in the cache a broken one would take the
/// place of a good one, and stay for as long.
class MapTileClient extends http.BaseClient {
  new(this._client);

  final http.Client _client;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await http.Response.fromStream(
      await _client.send(request),
    );
    if (response.statusCode == 200) VectorTile.decode(response.bodyBytes);
    return http.StreamedResponse(
      Stream.value(response.bodyBytes),
      response.statusCode,
      headers: response.headers,
      request: request,
    );
  }
}
