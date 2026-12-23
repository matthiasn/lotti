import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_scene/scene.dart'
    show WidgetTexture, WidgetTextureController;
import 'package:lotti/features/companion/animation/companion_animator.dart';
import 'package:lotti/features/companion/model/companion_gesture.dart';
import 'package:lotti/features/companion/model/companion_look.dart';
import 'package:lotti/features/companion/model/companion_mood.dart';
import 'package:lotti/features/companion/model/companion_pose.dart';
import 'package:lotti/features/companion/rig/body_painter.dart';
import 'package:lotti/features/companion/rig/companion_painter.dart';
import 'package:lotti/features/companion/rig/head_painter.dart';
import 'package:lotti/features/companion/rig/rig_frame.dart';

/// The companion, drawn live into a texture for the world to light: the same
/// animator and the same painters as everywhere else in the app.
class YearSpaceCompanion extends ChangeNotifier {
  new({required this.look});

  final CompanionLook look;

  /// The latest drawing. [YearSpaceCompanionDrawing] fills it.
  final WidgetTextureController drawing = WidgetTextureController();

  final CompanionAnimator _animator = CompanionAnimator();
  late CompanionPose _pose = _animator.step(0);

  /// Her height and width in the world, and how far below her feet the
  /// drawing goes on.
  static const double height = 1.72;
  static final double width =
      height *
      CompanionFraming.full.window.width /
      CompanionFraming.full.window.height;
  static const double foot = height * 15 / 485;

  void play(GestureName gesture) => _animator.play(gesture);

  /// Moves her on by [dt]; [lookAt] is where she looks, or null to let her
  /// eyes wander.
  void step(double dt, {Offset? lookAt}) {
    _pose = _animator.step(dt, mood: CompanionMood.bright, lookAt: lookAt);
    notifyListeners();
  }

  @override
  void dispose() {
    drawing.dispose();
    super.dispose();
  }
}

/// Draws [companion] into her texture. It takes no room and shows nothing
/// itself, but has to be in the tree.
class YearSpaceCompanionDrawing extends StatelessWidget {
  const new({required this.companion, super.key});

  final YearSpaceCompanion companion;

  /// Pixels of the drawing itself: sharp when she fills a phone.
  static const Size _size = Size(720, 1092);

  @override
  Widget build(BuildContext context) => WidgetTexture(
    controller: companion.drawing,
    width: _size.width * 1.5,
    height: _size.height,
    child: CustomPaint(
      size: Size(_size.width * 1.5, _size.height),
      painter: _CompanionSheet(companion, _size),
    ),
  );
}

/// The drawing fills the left two thirds. The right third holds her parts,
/// head red, arms green and the rest blue, blurred a little above and a lot
/// below: the shader reads her roundness from them.
class _CompanionSheet extends CustomPainter {
  new(this.companion, this.drawn) : super(repaint: companion);

  final YearSpaceCompanion companion;
  final Size drawn;

  @override
  void paint(Canvas canvas, Size size) {
    final look = companion.look;
    final pose = companion._pose;
    CompanionPainter(pose: pose, look: look).paint(canvas, drawn);
    final half = drawn / 2;
    final parts = _parts(pose, look, half);
    for (final (row, share) in [(0, 0.009), (1, 0.035)]) {
      final blur = half.height * share;
      canvas
        ..save()
        ..translate(drawn.width, row * half.height)
        ..clipRect(Offset.zero & half)
        ..saveLayer(
          Offset.zero & half,
          Paint()
            ..imageFilter = ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        )
        ..drawPicture(parts)
        ..restore()
        ..restore();
    }
    parts.dispose();
  }

  /// Fills a part with one channel of the mask; it is data, not a colour.
  static ColorFilter _channel({double red = 0, double blue = 0}) =>
      ColorFilter.matrix([
        ...[0, 0, 0, 0, red],
        ...[0, 0, 0, 0, 0],
        ...[0, 0, 0, 0, blue],
        ...[0, 0, 0, 1, 0],
      ]);

  ui.Picture _parts(CompanionPose pose, CompanionLook look, Size size) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final (scale, offset) = CompanionPainter.fit(size, CompanionFraming.full);
    canvas
      ..clipRect(Offset.zero & size)
      ..translate(offset.dx, offset.dy)
      ..scale(scale);
    final frame = RigFrame(pose);
    void part(ColorFilter filter, VoidCallback draw) {
      canvas.saveLayer(null, Paint()..colorFilter = filter);
      draw();
      canvas.restore();
    }

    part(_channel(blue: 255), () {
      drawLegs(canvas, frame, look);
      drawNeck(canvas, frame, look);
      drawDress(canvas, frame, look);
    });
    part(_channel(red: 255), () {
      drawBackOfHead(canvas, frame, look);
      drawHead(canvas, frame, look);
    });
    // Sleeves belong to the clothes. They have little blue in them, and skin
    // has plenty.
    part(
      const ColorFilter.matrix([
        ...[0, 0, 0, 0, 0],
        ...[0, 0, 4, 0, -350],
        ...[0, 0, -4, 0, 605],
        ...[0, 0, 0, 1, 0],
      ]),
      () {
        drawArm(canvas, frame, look, pose.left, -1);
        drawArm(canvas, frame, look, pose.right, 1);
      },
    );
    return recorder.endRecording();
  }

  @override
  bool shouldRepaint(_CompanionSheet oldDelegate) =>
      oldDelegate.companion != companion;
}
