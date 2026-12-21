import 'dart:ui' as ui;

import 'package:lotti/features/ai/ui/animation/ai_state_shader_animation.dart';
import 'package:material_ui/material_ui.dart';

/// GLSL fragment-shader animation of flowing "thinking" lines.
///
/// Loads the fragment program (via [programLoader], defaulting to the bundled
/// shader) and repaints it each frame with the configured [speed], [amplitude],
/// [randomness], [pulse], and [lineCount]. Until the shader has loaded, or if
/// it cannot load, nothing is drawn.
/// [timeOverride] / [programLoader] exist for deterministic golden tests.
class AiThinkingLineShader extends StatefulWidget {
  const new({
    required this.width,
    required this.height,
    required this.primaryColor,
    required this.secondaryColor,
    required this.backgroundColor,
    this.speed = 1,
    this.amplitude = 0.58,
    this.randomness = 0.62,
    this.lineCount = 3,
    this.pulse = 0.42,
    this.opacity = 1,
    this.route = AiThinkingShaderRoute.decoderBars,
    this.timeOverride,
    this.programLoader,
    this.semanticsLabel,
    super.key,
  });

  final double width;
  final double height;
  final double speed;
  final double amplitude;
  final double randomness;
  final int lineCount;
  final double pulse;
  final double opacity;
  final AiThinkingShaderRoute route;
  final Color primaryColor;
  final Color secondaryColor;
  final Color backgroundColor;
  final double? timeOverride;
  final AiShaderProgramLoader? programLoader;
  final String? semanticsLabel;

  @override
  State<AiThinkingLineShader> createState() => _AiThinkingLineShaderState();
}

class _AiThinkingLineShaderState extends State<AiThinkingLineShader>
    with SingleTickerProviderStateMixin {
  static const _animationLoop = Duration(seconds: 40);

  late final AnimationController _controller;
  late Future<ui.FragmentProgram> _programFuture;

  @override
  void initState() {
    super.initState();
    _programFuture = _loadProgram();
    _controller = AnimationController(vsync: this, duration: _animationLoop);
    _syncController();
  }

  @override
  void didUpdateWidget(covariant AiThinkingLineShader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.programLoader != widget.programLoader) {
      _programFuture = _loadProgram();
    }
    _syncController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<ui.FragmentProgram> _loadProgram() {
    final loader =
        widget.programLoader ?? AiStateShaderProgramCache.loadThinkingLine;
    return loader();
  }

  void _syncController() {
    if (widget.timeOverride == null) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
      return;
    }

    if (_controller.isAnimating) {
      _controller.stop();
    }
  }

  double get _timeSeconds {
    return widget.timeOverride ??
        _controller.value * _animationLoop.inMilliseconds / 1000;
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticsLabel,
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: ClipRect(
          child: RepaintBoundary(
            child: FutureBuilder<ui.FragmentProgram>(
              future: _programFuture,
              builder: (context, snapshot) {
                return AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final time = _timeSeconds;
                    final program = snapshot.data;
                    if (program == null) return const SizedBox.shrink();
                    return CustomPaint(
                      painter: AiThinkingLineShaderPainter(
                        program: program,
                        time: time,
                        speed: widget.speed,
                        amplitude: widget.amplitude,
                        randomness: widget.randomness,
                        lineCount: widget.lineCount,
                        pulse: widget.pulse,
                        opacity: widget.opacity,
                        route: widget.route,
                        primaryColor: widget.primaryColor,
                        secondaryColor: widget.secondaryColor,
                        backgroundColor: widget.backgroundColor,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Drives the loaded fragment [program] for [AiThinkingLineShader] — sets the
/// shader uniforms from the animation params and paints it over the canvas.
@visibleForTesting
class AiThinkingLineShaderPainter extends CustomPainter {
  new({
    required this.program,
    required this.time,
    required this.speed,
    required this.amplitude,
    required this.randomness,
    required this.lineCount,
    required this.pulse,
    required this.route,
    required this.primaryColor,
    required this.secondaryColor,
    required this.backgroundColor,
    this.opacity = 1,
  });

  final ui.FragmentProgram program;
  final double time;
  final double speed;
  final double amplitude;
  final double randomness;
  final int lineCount;
  final double pulse;
  final double opacity;
  final AiThinkingShaderRoute route;
  final Color primaryColor;
  final Color secondaryColor;
  final Color backgroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final shader = program.fragmentShader()
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, time)
      ..setFloat(3, amplitude)
      ..setFloat(4, speed)
      ..setFloat(5, randomness)
      ..setFloat(6, lineCount.toDouble())
      ..setFloat(7, pulse)
      ..setFloat(8, route.index.toDouble())
      ..setFloat(9, opacity);
    aiSetShaderColor(shader, 10, primaryColor);
    aiSetShaderColor(shader, 14, secondaryColor);
    aiSetShaderColor(shader, 18, backgroundColor);

    canvas.drawRect(
      Offset.zero & size,
      Paint()..shader = shader,
    );
  }

  @override
  bool shouldRepaint(AiThinkingLineShaderPainter oldDelegate) {
    return oldDelegate.program != program ||
        oldDelegate.time != time ||
        oldDelegate.speed != speed ||
        oldDelegate.amplitude != amplitude ||
        oldDelegate.randomness != randomness ||
        oldDelegate.lineCount != lineCount ||
        oldDelegate.pulse != pulse ||
        oldDelegate.opacity != opacity ||
        oldDelegate.route != route ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.secondaryColor != secondaryColor ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}
