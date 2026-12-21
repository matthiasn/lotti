import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:lotti/features/companion/model/companion_look.dart';
import 'package:lotti/features/companion/model/companion_pose.dart';
import 'package:lotti/features/companion/model/hand_shape.dart';
import 'package:lotti/features/companion/model/mouth_shape.dart';
import 'package:lotti/features/companion/rig/companion_painter.dart';
import 'package:lotti/features/companion/rig/rig_frame.dart';
import 'package:lotti/features/design_system/theme/generated/design_tokens.g.dart';

/// The width of a portrait in pixels: 96 points at 3x.
const companionPortraitPixels = 288;

/// What the companion is doing in a portrait for the home screen widgets.
/// [name] is the key the widget extension reads the picture under.
enum CompanionPortrait {
  /// Just her, smiling.
  companion,

  /// At a microphone on its stand: the voice capture button.
  voice,

  /// Writing in a ring-bound notebook: the note button.
  note,

  /// Holding up a stack of pictures: the photo button.
  photo,

  /// Adding a line to a list: the task button.
  task,
}

/// A still of the companion as [look] on a clear background, as PNG bytes,
/// [pixels] wide. The home screen widgets cannot draw her rig, so the app
/// hands them these pictures of the one the user chose.
///
/// Her plain portrait is a square of head and shoulders. On a capture
/// portrait she stands small at the bottom and holds the tool up above her.
/// It is drawn here after the glyph the app itself uses for that kind of entry
/// (`LottiIcons.mic`, `note`, `photoLibrary`, `addTask`): the tool tells the
/// buttons apart and must never cover her, she presents it.
Future<Uint8List> renderCompanionPortrait(
  CompanionLook look, {
  CompanionPortrait portrait = CompanionPortrait.companion,
  int pixels = companionPortraitPixels,
}) async {
  final plain = portrait == CompanionPortrait.companion;
  final width = pixels.toDouble();
  final height = plain ? pixels : (pixels * _captureAspect).round();
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final square = ui.Size.square(width);
  if (!plain) {
    // Down into the bottom left corner, leaving the rest to the tool.
    canvas
      ..translate(-width * _captureInset, height - width * _captureScale)
      ..scale(_captureScale);
  }
  CompanionPainter(
    pose: _pose(portrait),
    look: look,
    framing: CompanionFraming.bust,
  ).paint(canvas, square);
  if (!plain) {
    final (scale, offset) = CompanionPainter.fit(square, CompanionFraming.bust);
    canvas
      ..translate(offset.dx, offset.dy)
      ..scale(scale)
      ..translate(
        _grip(portrait).dx + _toolOffset(portrait).dx,
        pelvisY + _grip(portrait).dy + _toolOffset(portrait).dy,
      )
      ..scale(_toolScale);
    _paintTool(canvas, portrait);
  }
  final picture = recorder.endRecording();
  final image = await picture.toImage(pixels, height);
  picture.dispose();
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return bytes!.buffer.asUint8List();
}

/// Height over width of a capture portrait: the room a button has under its
/// label.
const _captureAspect = 1.35;

/// How large she stands in a capture portrait, as a share of its width, and
/// how far past its left edge her frame starts.
const _captureScale = 0.62;
const _captureInset = 0.04;

/// Where her raised hand is, in the torso frame: beside her for the
/// microphone's stand, up over her head for a sheet, which rests on it. Both
/// are within her arm's reach of the shoulder.
ui.Offset _grip(CompanionPortrait portrait) =>
    portrait == CompanionPortrait.voice
    ? const ui.Offset(118, -168)
    : const ui.Offset(82, -198);

/// How much larger than life the tool is drawn: it fills the picture above
/// her head, up to the button's label, and never comes down over her.
const _toolScale = 3.0;

/// Where a tool's foot stands relative to her hand: the stand in it, a sheet
/// a little above and inward, so every tool keeps the same clearance from
/// the right edge.
ui.Offset _toolOffset(CompanionPortrait portrait) =>
    portrait == CompanionPortrait.voice
    ? ui.Offset.zero
    : const ui.Offset(9, -6);

CompanionPose _pose(CompanionPortrait portrait) {
  final holding = ArmPose(
    wrist: _grip(portrait) + const ui.Offset(0, 8),
    handAngle: -math.pi / 2,
    hand: HandPose.cup.shape,
    lift: 5,
  );
  return switch (portrait) {
    CompanionPortrait.companion => const CompanionPose(smile: 0.6),
    CompanionPortrait.voice => CompanionPose(
      smile: 0.5,
      headRoll: 0.06,
      browRaise: 0.3,
      gaze: const ui.Offset(0.6, 0),
      mouth: const MouthShape(open: 5, halfWidth: 9),
      right: holding,
    ),
    CompanionPortrait.note => CompanionPose(
      smile: 0.5,
      headRoll: 0.05,
      gaze: const ui.Offset(0.6, -0.1),
      right: holding,
    ),
    CompanionPortrait.photo => CompanionPose(
      smile: 0.7,
      wink: 1,
      headRoll: 0.07,
      right: holding,
    ),
    CompanionPortrait.task => CompanionPose(
      smile: 0.7,
      browRaise: 0.4,
      headRoll: 0.04,
      gaze: const ui.Offset(0.6, -0.1),
      right: holding,
    ),
  };
}

ui.Paint _fill(ui.Color color) => ui.Paint()..color = color;

ui.Paint _line(ui.Color color, double width) => ui.Paint()
  ..color = color
  ..style = ui.PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = ui.StrokeCap.round
  ..strokeJoin = ui.StrokeJoin.round;

ui.RRect _box(double left, double top, double width, double height, double r) =>
    ui.RRect.fromRectAndRadius(
      ui.Rect.fromLTWH(left, top, width, height),
      ui.Radius.circular(r),
    );

/// Paints [portrait]'s tool standing on the origin: about 80 units wide and
/// 100 tall, y up, every tool to the same top line.
///
/// One picture serves the light and the dark home screen, so a tool is ink
/// on its own paper: a sheet carries its paper, and a line outside a sheet
/// is drawn over a paper edge.
void _paintTool(ui.Canvas canvas, CompanionPortrait portrait) {
  final colors = dsTokensLight.colors;
  final ink = colors.text.highEmphasis.withValues(alpha: 1);
  final quiet = colors.text.lowEmphasis;
  final paper = colors.background.level01;
  final accent = colors.interactive.enabled;
  void sheet(ui.RRect shape) => canvas
    ..drawRRect(shape, _fill(paper))
    ..drawRRect(shape, _line(ink, 2.4));
  void rule(double x1, double x2, double y, ui.Color color) =>
      canvas.drawLine(ui.Offset(x1, y), ui.Offset(x2, y), _line(color, 2.8));
  void bar(ui.Offset from, ui.Offset to, ui.Color color, double width) => canvas
    ..drawLine(from, to, _line(paper, width + 3))
    ..drawLine(from, to, _line(color, width));

  switch (portrait) {
    case CompanionPortrait.companion:
      return;
    case CompanionPortrait.voice:
      // A capsule in its cradle on a stand, as the app's mic glyph.
      const cradle = ui.Rect.fromLTWH(-28, -90, 56, 60);
      bar(ui.Offset.zero, const ui.Offset(0, -30), ink, 4.5);
      canvas
        ..drawArc(cradle, 0, math.pi, false, _line(paper, 7))
        ..drawArc(cradle, 0, math.pi, false, _line(ink, 4));
      sheet(_box(-17, -102, 34, 58, 17));
      rule(-8, 8, -86, quiet);
      rule(-8, 8, -76, quiet);
      rule(-8, 8, -66, quiet);
      rule(-10, 10, -55, accent);
    case CompanionPortrait.note:
      // A ring-bound notebook and the pen that writes in it.
      sheet(_box(-36, -100, 62, 80, 6));
      for (final y in const [-86.0, -68.0, -50.0, -32.0]) {
        bar(ui.Offset(-42, y), ui.Offset(-30, y), ink, 2.4);
      }
      rule(-18, 14, -78, quiet);
      rule(-18, 14, -62, quiet);
      rule(-18, -2, -46, quiet);
      bar(const ui.Offset(34, -92), const ui.Offset(8, -44), accent, 7);
      bar(const ui.Offset(8, -44), const ui.Offset(4, -37), ink, 4);
    case CompanionPortrait.photo:
      // Two pictures, one over the other, as the app's library glyph.
      sheet(_box(-26, -100, 66, 58, 7));
      sheet(_box(-40, -78, 66, 58, 7));
      canvas
        ..drawCircle(const ui.Offset(-24, -62), 6, _fill(accent))
        ..drawPath(
          ui.Path()
            ..moveTo(-34, -30)
            ..lineTo(-15, -48)
            ..lineTo(-4, -38)
            ..lineTo(6, -47)
            ..lineTo(20, -30),
          _line(accent, 3.6),
        );
    case CompanionPortrait.task:
      // A checklist with a plus: a task being added, not a page of writing.
      sheet(_box(-38, -100, 76, 80, 7));
      for (final y in const [-80.0, -60.0]) {
        canvas
          ..drawRRect(_box(-27, y - 6, 12, 12, 3), _line(ink, 2.4))
          ..drawPath(
            ui.Path()
              ..moveTo(-24, y)
              ..lineTo(-21.5, y + 3)
              ..lineTo(-17.5, y - 3),
            _line(accent, 2.4),
          );
        rule(-6, 24, y, ink);
      }
      canvas
        ..drawLine(
          const ui.Offset(-29, -38),
          const ui.Offset(-13, -38),
          _line(accent, 4),
        )
        ..drawLine(
          const ui.Offset(-21, -46),
          const ui.Offset(-21, -30),
          _line(accent, 4),
        );
      rule(-6, 14, -38, quiet);
  }
}
