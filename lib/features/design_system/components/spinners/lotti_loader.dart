import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:clock/clock.dart';
import 'package:flutter/scheduler.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The drawings a [LottiLoader] can show.
enum LottiLoaderKind {
  /// The app icon: the bar slides in, the letters write themselves and the
  /// dot of the i drops and bounces.
  icon(period: 3.6, still: 2.4),

  /// A clock whose hands race while its dial melts, lets a drop go and
  /// springs back.
  clock(period: 4, still: 1.6);

  new({required this.period, required this.still});

  /// Length of one loop in seconds.
  final double period;

  /// The moment of the loop, in seconds, that is held under reduced motion.
  final double still;
}

/// Lotti's own loader for the rare full-screen wait.
///
/// Each wait shows one [LottiLoaderKind] picked at random. A loader mounted
/// within [handover] of another one carries on with the same drawing at the
/// same moment, so a wait that spans two widget trees (seeding the demo world,
/// then the profile switch) looks like one.
///
/// Drawn with plain paths: no assets and no fragment program, so the first
/// frame needs nothing loaded. Holds a still frame under reduced motion.
class LottiLoader extends StatefulWidget {
  const new({
    this.tokens,
    @visibleForTesting this.kind,
    @visibleForTesting this.random,
    super.key,
  });

  /// Colours for a host without an app theme; the theme's tokens when null.
  final DsTokens? tokens;

  /// Overrides the random pick.
  final LottiLoaderKind? kind;

  /// Source of the random pick.
  final math.Random? random;

  /// Side of the square both drawings are laid out in.
  static const double size = 192;

  /// The longest gap between two loaders that still counts as one wait.
  static const handover = Duration(seconds: 1);

  @visibleForTesting
  static void reset() => _LottiLoaderState._last = null;

  @override
  State<LottiLoader> createState() => _LottiLoaderState();
}

typedef _Wait = ({LottiLoaderKind kind, double seconds, DateTime seen});

class _LottiLoaderState extends State<LottiLoader>
    with SingleTickerProviderStateMixin {
  /// Where the latest loader got to. Static because a profile switch replaces
  /// the whole tree and resets getIt, so nothing else survives it.
  static _Wait? _last;

  /// Loaders on screen. While there is one, the wait is still going on, even
  /// if reduced motion keeps it from ticking.
  static int _mounted = 0;

  /// A stalled UI thread holds the drawing for a moment instead of making it
  /// jump.
  static const _maxStep = 0.05;

  late final LottiLoaderKind _kind;
  late final ValueNotifier<double> _seconds;
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;

  @override
  void initState() {
    super.initState();
    final last = _last;
    final carriesOn =
        last != null &&
        (_mounted > 0 ||
            clock.now().difference(last.seen) < LottiLoader.handover);
    _mounted++;
    const kinds = LottiLoaderKind.values;
    _kind =
        widget.kind ??
        (carriesOn
            ? last.kind
            : kinds[(widget.random ?? math.Random()).nextInt(kinds.length)]);
    _seconds = ValueNotifier(
      carriesOn && last.kind == _kind ? last.seconds : 0,
    );
    _ticker = createTicker(_tick);
    _remember();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _ticker.stop();
      _seconds.value = _kind.still;
    } else if (!_ticker.isActive) {
      _lastTick = Duration.zero;
      _ticker.start();
    }
  }

  void _tick(Duration elapsed) {
    final step = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    _seconds.value = (_seconds.value + math.min(step, _maxStep)) % _kind.period;
    _remember();
  }

  void _remember() =>
      _last = (kind: _kind, seconds: _seconds.value, seen: clock.now());

  @override
  void dispose() {
    _mounted--;
    _remember();
    _ticker.dispose();
    _seconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = (widget.tokens ?? context.designTokens).colors;
    return RepaintBoundary(
      child: CustomPaint(
        size: const Size.square(LottiLoader.size),
        painter: switch (_kind) {
          LottiLoaderKind.icon => LottiIconPainter(_seconds, colors),
          LottiLoaderKind.clock => LottiMeltingClockPainter(_seconds, colors),
        },
      ),
    );
  }
}

/// How far [t] has come from [start] to [end], from 0 to 1.
double _span(double t, double start, double end) =>
    ((t - start) / (end - start)).clamp(0.0, 1.0);

/// A spring that goes from 1 back to 0 as [t] runs from 0 to 1.
double _wobble(double t) => math.exp(-5 * t) * math.cos(t * 16) * (1 - t);

/// The app icon, drawn in the 1024-unit space of `assets/icon/`.
@visibleForTesting
class LottiIconPainter extends CustomPainter {
  new(this.seconds, this.colors) : super(repaint: seconds);

  final ValueNotifier<double> seconds;
  final DsColors colors;

  static const double _units = 1024;
  static const double _iconSize = 136;

  /// The icon's bar and its lettering rise by this much per unit of width.
  static const _slope = 0.2466;

  static final _frame = RRect.fromLTRBR(
    0,
    0,
    _units,
    _units,
    const Radius.circular(225),
  );
  static final ui.PathMetric _framePath = (Path()..addRRect(_frame))
      .computeMetrics()
      .single;

  /// Reaches past the icon's left edge, for the overshoot as it slides in.
  static final _bar = Path()
    ..moveTo(-140, 454)
    ..lineTo(740, 248)
    ..cubicTo(755, 244, 767, 243, 780, 243)
    ..cubicTo(871, 243, 944, 317, 944, 408)
    ..cubicTo(944, 475, 892, 572, 815, 592)
    ..lineTo(-140, 832)
    ..close();

  /// Centre lines of the letters before they are slanted by [_slope]: when
  /// each starts, how wide its pen is, and its line.
  static final List<({double start, double pen, ui.PathMetric line})> _strokes =
      [
        _stroke(
          0.5,
          48,
          (p) => p
            ..moveTo(172.5, 503.5)
            ..lineTo(172.5, 699)
            ..lineTo(282, 699),
        ),
        _stroke(
          0.65,
          47,
          (p) => p
            ..addArc(
              Rect.fromCenter(
                center: const Offset(371, 638.5),
                width: 115,
                height: 131,
              ),
              -math.pi / 2,
              2 * math.pi - 0.001,
            ),
        ),
        for (final (start, x) in [(0.8, 0.0), (0.95, 126.0)]) ...[
          _stroke(
            start,
            49,
            (p) => p
              ..moveTo(511 + x, 514)
              ..lineTo(511 + x, 655)
              ..cubicTo(511 + x, 714, 545 + x, 708, 580 + x, 693),
          ),
          _stroke(
            start + 0.2,
            38,
            (p) => p
              ..moveTo(464 + x, 573.4)
              ..lineTo(578 + x, 573.4),
          ),
        ],
        _stroke(
          1.1,
          49,
          (p) => p
            ..moveTo(762.5, 721)
            ..lineTo(762.5, 555),
        ),
      ];

  static ({double start, double pen, ui.PathMetric line}) _stroke(
    double start,
    double pen,
    Path Function(Path) draw,
  ) => (start: start, pen: pen, line: draw(Path()).computeMetrics().single);

  @override
  void paint(Canvas canvas, Size size) {
    final t = seconds.value;
    final period = LottiLoaderKind.icon.period;
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(_iconSize / _units)
      ..translate(-_units / 2, -_units / 2)
      ..save()
      ..clipRRect(_frame);

    // The bar enters from the left edge, where it sits in the icon, and
    // leaves the same way.
    final enter = Curves.easeOutBack.transform(_span(t, 0.05, 0.75));
    final leave = Curves.easeInOut.transform(
      _span(t, period - 0.55, period - 0.05),
    );
    final dx = -(1 - enter) * 960 - leave * 1010;
    canvas
      ..translate(dx, -dx * _slope)
      ..drawPath(
        _bar,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(-60, 0),
            const Offset(900, 0),
            [colors.interactive.pressed, colors.interactive.enabled],
          ),
      )
      ..skew(0, -_slope);
    _paintLettering(canvas, t);
    canvas.restore();

    _paintFrame(canvas, t / period);
    canvas.restore();
  }

  void _paintLettering(Canvas canvas, double t) {
    final ink = Paint()
      ..color = colors.text.onInteractiveAlert
      ..style = PaintingStyle.stroke;
    for (final stroke in _strokes) {
      final p = _span(t, stroke.start, stroke.start + 0.42);
      if (p == 0) continue;
      final written = Curves.easeOutCubic.transform(p);
      final rise = (1 - Curves.easeOutBack.transform(p)) * 70;
      canvas.drawPath(
        stroke.line
            .extractPath(0, stroke.line.length * written)
            .shift(Offset(0, rise)),
        ink..strokeWidth = stroke.pen,
      );
    }

    final fall = _span(t, 1.2, 1.75);
    if (fall == 0) return;
    // Flattens for the instant of the first bounce.
    final squash = math.max(0, 1 - (fall - 0.36).abs() * 9) * 0.25;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
          763,
          ui.lerpDouble(150, 511, Curves.bounceOut.transform(fall))!,
        ),
        width: 60 * (1 + squash),
        height: 56 * (1 - squash),
      ),
      ink..style = PaintingStyle.fill,
    );
  }

  /// The icon's outline, with one bright stretch that keeps going round, so
  /// the hold in the middle of the loop never looks stuck.
  void _paintFrame(Canvas canvas, double turn) {
    final line = Paint()
      ..color = colors.decorative.level02
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round;
    canvas.drawRRect(_frame, line);
    line.color = colors.interactive.enabled;
    final length = _framePath.length;
    final from = length * turn;
    final to = from + length * 0.16;
    canvas.drawPath(_framePath.extractPath(from, math.min(to, length)), line);
    if (to > length) {
      canvas.drawPath(_framePath.extractPath(0, to - length), line);
    }
  }

  @override
  bool shouldRepaint(LottiIconPainter oldDelegate) =>
      oldDelegate.seconds != seconds || oldDelegate.colors != colors;
}

/// A clock whose every point is bent by [_melt] before it is drawn.
@visibleForTesting
class LottiMeltingClockPainter extends CustomPainter {
  new(this.seconds, this.colors) : super(repaint: seconds);

  final ValueNotifier<double> seconds;
  final DsColors colors;

  static const double _radius = 78;
  static const _scale = 0.86;
  static const _dialAlpha = 0.14;

  /// When the dial stops running and springs back.
  static const _release = 2.5;

  @override
  void paint(Canvas canvas, Size size) {
    final t = seconds.value;
    final period = LottiLoaderKind.clock.period;
    final melt = t < _release
        ? Curves.easeInOut.transform(t / _release)
        : _wobble(_span(t, _release, period));

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(_scale)
      ..translate(0, -8);
    final fill = Paint();
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    void segment(double angle, double from, double to, double pen, Color ink) {
      final direction = Offset(math.sin(angle), -math.cos(angle));
      canvas.drawPath(
        Path()..addPolygon([
          for (var i = 0; i <= 16; i++)
            _melt(direction * ui.lerpDouble(from, to, i / 16)!, melt, t),
        ], false),
        line
          ..strokeWidth = pen
          ..color = ink,
      );
    }

    final accent = colors.interactive.enabled;
    final rim = Path()
      ..addPolygon([
        for (var i = 0; i < 96; i++)
          _melt(Offset.fromDirection(math.pi * i / 48, _radius), melt, t),
      ], true);
    canvas
      ..drawPath(rim, fill..color = accent.withValues(alpha: _dialAlpha))
      ..drawPath(
        rim,
        line
          ..strokeWidth = 6
          ..color = accent,
      );

    for (var i = 0; i < 12; i++) {
      final quarter = i % 3 == 0;
      segment(
        math.pi * i / 6,
        quarter ? 56 : 62,
        67,
        quarter ? 4.5 : 2.5,
        colors.text.mediumEmphasis,
      );
    }
    // One round of the hour hand and two of the minute hand close the loop.
    final hour = 2 * math.pi * (t / period + 10 / 12);
    final minute = 2 * math.pi * (2 * t / period + 2 / 12);
    segment(hour, 0, 32, 6.5, colors.text.highEmphasis);
    segment(minute, 0, 49, 4.5, colors.text.highEmphasis);
    canvas.drawCircle(
      _melt(Offset.zero, melt, t),
      5.5,
      fill..color = accent,
    );

    // The drop lets go just before the dial springs back.
    final fall = _span(t, 2.42, 3.15);
    if (fall > 0 && fall < 1) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(21, 98 + 30 * fall * fall),
          width: 12,
          height: 15 + 8 * fall,
        ),
        fill..color = accent.withValues(alpha: 1 - _span(fall, 0.35, 0.95)),
      );
    }
    canvas.restore();
  }

  /// Where [p] of the unmelted dial goes when it has melted by [amount]: the
  /// lower a point, the further it runs, most of all in two streams.
  static Offset _melt(Offset p, double amount, double t) {
    double stream(double centre, double width) =>
        math.exp(-math.pow((p.dx - centre) / width, 2));
    final depth = ((p.dy + _radius) / (2 * _radius)).clamp(0.0, 1.0);
    final run = stream(20, 27) + 0.42 * stream(-40, 17);
    return Offset(
      p.dx * (1 + amount * 0.1 * math.sin(depth * math.pi)) +
          amount * 7 * math.sin(p.dy / 26 + t * 1.6),
      p.dy + amount * (44 * run * math.pow(depth, 2.2) + 10 * depth - 16),
    );
  }

  @override
  bool shouldRepaint(LottiMeltingClockPainter oldDelegate) =>
      oldDelegate.seconds != seconds || oldDelegate.colors != colors;
}
