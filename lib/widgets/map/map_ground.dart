import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:lotti/map/vector_tile.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:lotti/widgets/map/map_tiles.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// The world under whatever a map shows on it: the tiles, the outline of the
/// world where they have not come or it is too far out for them, and the names.
class MapGround {
  const new({
    required this.tiles,
    required this.outline,
    required this.textScaler,
    this.colors = mapDark,
  });

  final MapTiles tiles;

  /// Null until it has been read.
  final WorldOutline? outline;
  final TextScaler textScaler;
  final MapColors colors;

  /// The coastlines are true to a few kilometres. Between these shares of the
  /// world, some 100 and 30 km, they fade: closer up they would be wrong.
  static const double _sharpSpan = 100 / 40075;
  static const double _bluntSpan = 30 / 40075;

  /// How many levels closer up a tile still helps out, on the way to a
  /// continent.
  static const int _closerUp = 5;

  static const int _mostNames = 6;

  static double _smooth(double x) {
    final t = x.clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  static double _scale(Size size, MapView view) =>
      size.shortestSide / view.span;

  /// Where [at] in the units of [worldPoint] is on a map of this [size].
  static Offset toScreen(Offset at, Size size, MapView view) =>
      size.center(Offset.zero) + (at - view.centre) * _scale(size, view);

  void paint(Canvas canvas, Size size, MapView view) {
    final scale = _scale(size, view);
    canvas.drawRect(Offset.zero & size, Paint()..color = colors.land);
    _paintWorld(canvas, size, view, scale);
    _paintTiles(canvas, size, view, scale);
  }

  void _paintWorld(Canvas canvas, Size size, MapView view, double scale) {
    final outline = this.outline;
    final shown = _smooth(
      (view.span - _bluntSpan) / (_sharpSpan - _bluntSpan),
    );
    if (outline == null || shown == 0) return;
    final land = Paint()..color = colors.land.withValues(alpha: shown);
    final border = Paint()
      ..color = colors.tokens.colors.decorative.level02.withValues(
        alpha: colors.tokens.colors.decorative.level02.a * shown,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1 / scale;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = colors.water.withValues(alpha: shown),
    );
    final seen = Rect.fromCenter(
      center: view.centre,
      width: size.width / scale,
      height: size.height / scale,
    );
    // Smaller than this on the screen nothing is seen of it.
    final least = 1.5 / scale;
    for (var turn = seen.left.floor(); turn <= seen.right.floor(); turn++) {
      final inView = seen.translate(-turn.toDouble(), 0);
      bool shows(WorldLine line) =>
          line.bounds.longestSide > least && line.bounds.overlaps(inView);
      canvas
        ..save()
        ..translate(size.width / 2, size.height / 2)
        ..scale(scale)
        ..translate(turn - view.centre.dx, -view.centre.dy);
      // As one, so that a sea inside of a continent stays water.
      final whole = Path()..fillType = PathFillType.evenOdd;
      for (final line in outline.land.where(shows)) {
        whole.addPath(line.path, Offset.zero);
      }
      canvas.drawPath(whole, land);
      for (final line in outline.borders.where(shows)) {
        canvas.drawPath(line.path, border);
      }
      canvas.restore();
    }
  }

  /// The tiles in view. Where one is missing, the ones further out and closer up
  /// that are still here from the way.
  void _paintTiles(Canvas canvas, Size size, MapView view, double scale) {
    final level = mapLevel(view, size);
    if (level == null) return;
    final paint = Paint()..filterQuality = FilterQuality.medium;
    void draw(int level) {
      final side = scale / (1 << level);
      for (final (:tile, :turn) in mapTilesIn(view, size, level)) {
        final ready = tiles[tile];
        if (ready == null) continue;
        final at =
            (Offset(
                  tile.x + turn * (1 << level).toDouble(),
                  tile.y.toDouble(),
                ) *
                side) -
            view.centre * scale +
            size.center(Offset.zero);
        canvas.drawImageRect(
          ready.image,
          Offset.zero &
              Size(
                ready.image.width.toDouble(),
                ready.image.height.toDouble(),
              ),
          // A hair wider, or the ground shows between two of them.
          (at & Size.square(side)).inflate(0.25),
          paint,
        );
      }
    }

    final isWhole = mapTilesIn(
      view,
      size,
      level,
    ).every((it) => tiles[it.tile] != null);
    if (!isWhole) {
      // Further out than this it is only a blur.
      for (
        var out = math.max(mapFurthestLevel, level - 3);
        out < level;
        out++
      ) {
        draw(out);
      }
      for (var near = _closerUp; near > 0; near--) {
        draw(level + near);
      }
    }
    draw(level);
  }

  /// Everywhere something was, in order: a dot on each place and a line from each to
  /// the next. [trail] is in the pixels of the map. [shown] is how much it shows, 0 to
  /// 1, and [dot] the size of the dots by that of others. Returns the room it takes,
  /// for [paintNames].
  List<Rect> paintTrail(
    Canvas canvas,
    List<Offset> trail, {
    double shown = 1,
    double dot = 1,
  }) {
    final spacing = colors.tokens.spacing;
    final color = colors.tokens.colors.interactive.enabled;
    // As one, so that a way gone twice is no brighter.
    final line = Path();
    for (final (before, at) in trail.skip(1).indexed) {
      final from = trail[before];
      final top = topOfWay(from, at);
      line
        ..moveTo(from.dx, from.dy)
        ..quadraticBezierTo(top.dx, top.dy, at.dx, at.dy);
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = color.withValues(alpha: 0.7 * shown)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = spacing.step1,
    );
    final places = trail.toSet();
    for (final at in places) {
      canvas
        ..drawCircle(
          at,
          _dot * dot + spacing.step1 / 2,
          Paint()..color = colors.land.withValues(alpha: shown),
        )
        ..drawCircle(
          at,
          _dot * dot,
          Paint()..color = color.withValues(alpha: shown),
        );
    }
    return [
      for (final at in places) roomOf(at),
    ];
  }

  /// The room of a dot, for [paintNames].
  Rect roomOf(Offset at) =>
      Rect.fromCircle(center: at, radius: colors.tokens.spacing.step5);

  double get _dot =>
      colors.tokens.spacing.step2 + colors.tokens.spacing.step1 / 2;

  /// The place that is looked at, over its dot. [shown] is how much, 0 to 1.
  void paintHere(Canvas canvas, Offset at, double shown) {
    final MapColors(:tokens) = colors;
    final color = tokens.colors.interactive.enabled;
    final light = tokens.colors.text.highEmphasis;
    final glow = _dot * 3;
    canvas
      ..drawCircle(
        at,
        glow,
        Paint()
          ..shader = ui.Gradient.radial(at, glow, [
            color.withValues(alpha: 0.7 * shown),
            color.withValues(alpha: 0),
          ]),
      )
      ..drawCircle(
        at,
        _dot,
        Paint()..color = light.withValues(alpha: light.a * shown),
      );
  }

  /// A few names, the largest places first, that keep clear of what is [taken] and
  /// of the [MapCredit]. [shown] is how much they show, 0 to 1.
  void paintNames(
    Canvas canvas,
    Size size,
    MapView view, {
    required List<Rect> taken,
    double shown = 1,
  }) {
    final scale = _scale(size, view);
    final tokens = colors.tokens;
    final spacing = tokens.spacing;
    final level = mapLevel(view, size);
    if (shown == 0 || level == null) return;
    final count = 1 << level;
    final names = [
      for (final (:tile, :turn) in mapTilesIn(view, size, level))
        for (final (:at, :name, :rank)
            in tiles[tile]?.labels ?? const <VectorTileLabel>[])
          (
            at:
                (Offset(tile.x + at.dx + turn * count, tile.y + at.dy) /
                            count.toDouble() -
                        view.centre) *
                    scale +
                size.center(Offset.zero),
            name: name,
            rank: rank,
          ),
    ]..sort((a, b) => a.rank.compareTo(b.rank));
    final room = (Offset.zero & size).deflate(spacing.step3);
    final occupied = [
      ...taken,
      Rect.fromLTRB(
        size.width - spacing.step11 - spacing.step5,
        size.height - spacing.step5,
        size.width,
        size.height,
      ),
    ];
    var painted = 0;
    for (final (:at, :name, :rank) in names) {
      if (painted == _mostNames) return;
      if (!room.contains(at)) continue;
      final isTown = rank < 4;
      final color = isTown
          ? tokens.colors.text.highEmphasis
          : tokens.colors.text.mediumEmphasis;
      final words = TextPainter(
        text: TextSpan(
          text: name,
          style: tokens.typography.styles.others.caption.copyWith(
            color: color.withValues(alpha: color.a * shown),
            fontWeight: isTown ? tokens.typography.weight.semiBold : null,
          ),
        ),
        textScaler: textScaler,
        textDirection: TextDirection.ltr,
      )..layout();
      final box = Rect.fromCenter(
        center: at,
        width: words.width,
        height: words.height,
      );
      if (room.expandToInclude(box) == room &&
          !occupied.any(box.inflate(spacing.step2).overlaps)) {
        occupied.add(box);
        painted++;
        words.paint(canvas, box.topLeft);
      }
      words.dispose();
    }
  }
}

/// Who the map is from, which leads to the licence: the server's usage policy asks
/// for it, in sight.
class MapCredit extends StatelessWidget {
  const new({this.colors = mapDark, this.isShort = false, super.key});

  final MapColors colors;

  /// Only for a map too small to say it in full.
  final bool isShort;

  @override
  Widget build(BuildContext context) {
    final tokens = colors.tokens;
    final spacing = tokens.spacing;
    return Semantics(
      link: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () async {
          await launchUrl(
            Uri.parse('https://www.openstreetmap.org/copyright'),
            mode: LaunchMode.externalApplication,
          );
        },
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            spacing.step5,
            spacing.step5,
            spacing.step3,
            spacing.step2,
          ),
          child: Text(
            isShort ? '© OSM' : '© OpenStreetMap',
            // As small as it can be read: it says nothing of what the map shows.
            textScaler: const TextScaler.linear(2 / 3),
            style: tokens.typography.styles.others.caption.copyWith(
              color: tokens.colors.text.mediumEmphasis,
            ),
          ),
        ),
      ),
    );
  }
}
