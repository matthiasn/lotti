import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

/// Width and height of a card in the world.
const Size yearSpacePhotoSize = Size(1.05, 0.79);
const Size yearSpaceWordsSize = Size(1.05, 0.62);

/// The face is laid out this wide, and painted at [_density] times that.
const double _faceWidth = 320;
const double _density = 2;

bool yearSpaceHasPhoto(TunnelPlacedMoment placed) =>
    placed.moment.photoPath != null;

Size yearSpaceCardSize(TunnelPlacedMoment placed) =>
    yearSpaceHasPhoto(placed) ? yearSpacePhotoSize : yearSpaceWordsSize;

/// Whether the faces of [a] and [b] read the same, so one need not be painted
/// again for the other.
bool yearSpaceSaysTheSame(TunnelPlacedMoment a, TunnelPlacedMoment b) =>
    a.color == b.color &&
    a.moment.title == b.moment.title &&
    a.moment.cue == b.moment.cue &&
    a.moment.photoPath == b.moment.photoPath &&
    a.moment.at == b.moment.at &&
    a.moment.span == b.moment.span &&
    a.moment.summaryKind == b.moment.summaryKind;

/// The memories that get a pane: the strongest first, and none closer to
/// another than [spacing] of depth, so a full year still has room to fly
/// through.
///
/// shortcut: the others do not show at all yet; give them points of light, as
/// on the canvas, before this leaves the prototype.
List<TunnelPlacedMoment> yearSpaceMemories(
  List<TunnelPlacedMoment> moments,
  TunnelDepths depths, {
  double spacing = 0.6,
}) {
  final ranked = [
    for (final placed in moments)
      if (!placed.moment.staysLight) placed,
  ]..sort((a, b) => _paneRank(b.moment).compareTo(_paneRank(a.moment)));
  final kept = <TunnelPlacedMoment>[];
  for (final placed in ranked) {
    final z = placed.depthIn(depths);
    if (kept.every((k) => (k.depthIn(depths) - z).abs() >= spacing)) {
      // Crowding is about room on the canvas; here a pane means a stop.
      kept.add(placed.uncrowded());
    }
  }
  return kept..sort((a, b) => a.tau.compareTo(b.tau));
}

/// What was said has the room that events and projects leave.
double _paneRank(TunnelMoment moment) =>
    tunnelMomentRank(moment) - (moment.checkIn == null ? 0 : 100);

/// The memory beside the traveller at [cameraZ], or null between two.
TunnelPlacedMoment? yearSpaceAtHand(
  List<TunnelPlacedMoment> memories,
  TunnelDepths depths,
  double cameraZ, {
  Set<String>? among,
}) {
  TunnelPlacedMoment? near;
  var best = 1.06;
  for (final placed in memories) {
    if (among != null && !among.contains(placed.moment.id)) continue;
    final away = (placed.depthIn(depths) - cameraZ).abs();
    if (away >= best) continue;
    best = away;
    near = placed;
  }
  return near;
}

/// Paints the face of [placed].
Future<ui.Image> yearSpaceCardFace(
  TunnelPlacedMoment placed,
  String when,
) async {
  final size = yearSpaceCardSize(placed);
  final face = Size(_faceWidth, _faceWidth * size.height / size.width);
  final photo = await _photo(placed.moment.photoPath);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(_density);
  if (photo == null) {
    _paintWords(canvas, face, placed, when);
  } else {
    _paintPhoto(canvas, face, photo, placed.moment.title, when);
  }
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    (face.width * _density).round(),
    (face.height * _density).round(),
  );
  picture.dispose();
  photo?.dispose();
  return image;
}

/// A photo that is not on this device or cannot be read is no photo.
Future<ui.Image?> _photo(String? path) async {
  if (path == null) return null;
  try {
    final buffer = await ui.ImmutableBuffer.fromUint8List(
      await File(path).readAsBytes(),
    );
    final codec = await ui.instantiateImageCodecWithSize(
      buffer,
      getTargetSize: (width, height) {
        final scale = math.min(
          1,
          _faceWidth * _density / math.min(width, height),
        );
        return ui.TargetImageSize(width: (width * scale).round());
      },
    );
    final frame = await codec.getNextFrame();
    codec.dispose();
    return frame.image;
  } on Object {
    return null;
  }
}

void _paintPhoto(
  Canvas canvas,
  Size size,
  ui.Image photo,
  String title,
  String when,
) {
  const tokens = dsTokensDark;
  final styles = tokens.typography.styles;
  paintImage(
    canvas: canvas,
    rect: Offset.zero & size,
    image: photo,
    fit: BoxFit.cover,
  );
  final pad = tokens.spacing.step5;
  canvas.drawRect(
    Offset(0, size.height * 0.5) & Size(size.width, size.height * 0.5),
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, size.height * 0.5),
        Offset(0, size.height),
        [
          TunnelSceneHues.space.withValues(alpha: 0),
          TunnelSceneHues.space.withValues(alpha: 0.7),
        ],
      ),
  );
  final date = _text(when, styles.body.bodyMedium, size.width - 2 * pad);
  final name = _text(
    title,
    styles.heading.heading3,
    size.width - 2 * pad,
    lines: 2,
  );
  date.paint(canvas, Offset(pad, size.height - pad - date.height));
  name.paint(
    canvas,
    Offset(pad, size.height - pad - date.height - name.height),
  );
}

void _paintWords(
  Canvas canvas,
  Size size,
  TunnelPlacedMoment placed,
  String when,
) {
  const tokens = dsTokensDark;
  final styles = tokens.typography.styles;
  final pad = tokens.spacing.step6;
  final width = size.width - 2 * pad;
  final dot = tokens.spacing.step2;
  final date = _text(
    when,
    styles.body.bodyMedium,
    width - 4 * dot,
    color: placed.color,
  );
  canvas.drawCircle(
    Offset(pad + dot, pad + date.height / 2),
    dot,
    Paint()..color = placed.color,
  );
  date.paint(canvas, Offset(pad + 4 * dot, pad));
  final title = _text(
    placed.moment.title,
    styles.heading.heading3,
    width,
    lines: 2,
  );
  final top = pad + date.height + tokens.spacing.step3;
  title.paint(canvas, Offset(pad, top));
  final left = size.height - pad - top - title.height - tokens.spacing.step2;
  final cueStyle = styles.body.bodyMedium;
  final lines = left ~/ (cueStyle.fontSize! * (cueStyle.height ?? 1.4));
  if (lines < 1 || placed.moment.cue.isEmpty) return;
  _text(
    placed.moment.cue,
    cueStyle,
    width,
    lines: lines,
    color: tokens.colors.text.mediumEmphasis,
  ).paint(
    canvas,
    Offset(pad, top + title.height + tokens.spacing.step2),
  );
}

TextPainter _text(
  String text,
  TextStyle style,
  double width, {
  int lines = 1,
  Color? color,
}) => TextPainter(
  text: TextSpan(
    text: text,
    style: style.copyWith(
      color: color ?? dsTokensDark.colors.text.highEmphasis,
    ),
  ),
  // shortcut: faces are left to right only; pass the page's direction when
  // the app gets a right-to-left language.
  textDirection: TextDirection.ltr,
  maxLines: lines,
  ellipsis: '…',
)..layout(maxWidth: width);

/// A month's name in soft light, for the top of its ring.
Future<ui.Image> yearSpaceMonthName(String name) async {
  final heading = dsTokensDark.typography.styles.heading.heading1;
  final size = Size(heading.fontSize! * 7.2, heading.fontSize! * 1.5);
  // The plate stands close as she passes it, so it needs more than a card.
  const density = _density * 1.6;
  final style = heading.copyWith(
    height: 1,
    color: dsTokensDark.colors.text.highEmphasis,
    shadows: [
      Shadow(color: TunnelSceneHues.seasons[1].crest, blurRadius: 13),
    ],
  );
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(density);
  final text = _text(name, style, size.width, color: style.color);
  text.paint(
    canvas,
    Offset((size.width - text.width) / 2, (size.height - text.height) / 2),
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    (size.width * density).round(),
    (size.height * density).round(),
  );
  picture.dispose();
  return image;
}
