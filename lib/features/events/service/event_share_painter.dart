import 'dart:ui' as ui;

import 'package:lotti/features/events/logic/event_share_marks.dart';
import 'package:lotti/map/world_outline.dart';
import 'package:lotti/widgets/map/map_ground.dart';
import 'package:lotti/widgets/map/map_tiles.dart';
import 'package:material_ui/material_ui.dart';

/// Draws a page the same way on the screen and into the file, so that what is
/// shared is what was seen.
class EventSummaryPainter extends CustomPainter {
  new({
    required this.page,
    required this.photos,
    required this.tiles,
    required this.outline,
  }) : super(repaint: tiles);

  final EventSummaryPage page;

  /// The photos that have been read, by their ids.
  final Map<String, ui.Image> photos;
  final MapTiles tiles;
  final WorldOutline? outline;

  /// Puts the page over the whole of [size], which has its shape.
  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / page.size.width)
      ..clipRect(Offset.zero & page.size)
      ..drawRect(Offset.zero & page.size, Paint()..color = page.ground);
    for (final mark in page.marks) {
      switch (mark) {
        case final PhotoMark mark:
          _photo(canvas, mark);
        case final MapMark mark:
          _map(canvas, mark);
        case WordsMark(:final words, :final at):
          words.paint(canvas, at);
        case ShadeMark(:final box, :final gradient):
          canvas.drawRect(box, Paint()..shader = gradient.createShader(box));
        case NumberMark(:final words, :final box, :final color):
          final pill = RRect.fromRectAndRadius(
            box,
            Radius.circular(box.height / 2),
          );
          canvas
            // Off the one it may be next to on the map.
            ..drawRRect(pill.inflate(1.5), Paint()..color = page.ground)
            ..drawRRect(pill, Paint()..color = color);
          words.paint(
            canvas,
            box.center - words.size.center(Offset.zero),
          );
      }
    }
    canvas.restore();
  }

  void _photo(Canvas canvas, PhotoMark mark) {
    final photo = photos[mark.id];
    if (photo == null) return;
    final PhotoMark(:box, :radius, :alignment) = mark;
    canvas
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(box, Radius.circular(radius)));
    paintImage(
      canvas: canvas,
      rect: box,
      image: photo,
      fit: BoxFit.cover,
      alignment: alignment,
    );
    canvas.restore();
  }

  void _map(Canvas canvas, MapMark mark) {
    final MapMark(:box, :view, :trail, :taken, :brightness) = mark;
    final ground = MapGround(
      tiles: tiles,
      outline: outline,
      textScaler: TextScaler.noScaling,
      colors: MapColors.of(brightness),
    );
    canvas
      ..save()
      ..clipRRect(RRect.fromRectAndRadius(box, Radius.circular(mark.radius)))
      ..translate(box.left, box.top);
    ground
      ..paint(canvas, box.size, view)
      ..paintTrail(canvas, [for (final at in trail) at - box.topLeft])
      ..paintNames(
        canvas,
        box.size,
        view,
        taken: [for (final rect in taken) rect.shift(-box.topLeft)],
      );
    canvas.restore();
  }

  @override
  bool shouldRepaint(EventSummaryPainter old) =>
      old.page != page || old.photos != photos || old.outline != outline;
}

/// The tiles the maps of a page are made of.
Set<MapTile> eventSummaryTiles(Iterable<EventSummaryPage> pages) => {
  for (final MapMark(:box, :view) in pages.expand((page) => page.maps))
    if (mapLevel(view, box.size) case final level?)
      for (final (:tile, turn: _) in mapTilesIn(view, box.size, level)) tile,
};
