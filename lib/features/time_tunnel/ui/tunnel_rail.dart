import 'dart:math' as math;

import 'package:intl/intl.dart' show DateFormat;
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_rest.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_moment_opening.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// How high [TunnelRail] is at the text size of [context].
double tunnelRailHeight(BuildContext context) =>
    dsTokensDark.spacing.step8 +
    MediaQuery.textScalerOf(context).scale(
      dsTokensDark.typography.lineHeight.caption,
    );

/// The memories of the calendar year in view, each a dot at its date: January
/// at the left, the traveller as a ring. A tap or a drag flies to the memory
/// next to it.
class TunnelRail extends StatefulWidget {
  const new({
    required this.scene,
    required this.motion,
    required this.showsHours,
    super.key,
  });

  final TunnelScene scene;
  final TunnelMotionController motion;

  /// Whether the tracked time of each week stands on it.
  final bool showsHours;

  @override
  State<TunnelRail> createState() => _TunnelRailState();
}

class _TunnelRailState extends State<TunnelRail> {
  late int _year = _yearInView;

  /// Oldest first, as on the rail.
  late List<TunnelPlacedMoment> _memories = _ofYear();

  /// The memory the finger is over: flown to once, not on every move.
  String? _asked;

  int get _yearInView => widget.scene.year.dayAt(widget.motion.tau).year;

  List<TunnelPlacedMoment> _ofYear() => [
    for (final placed in widget.scene.moments.reversed)
      if (placed.moment.at.year == _year &&
          widget.motion.track?[placed.moment.id] != null)
        placed,
  ];

  @override
  void initState() {
    super.initState();
    widget.motion.addListener(_follow);
  }

  @override
  void didUpdateWidget(TunnelRail oldWidget) {
    super.didUpdateWidget(oldWidget);
    _year = _yearInView;
    _memories = _ofYear();
  }

  @override
  void dispose() {
    widget.motion.removeListener(_follow);
    super.dispose();
  }

  void _follow() {
    if (_yearInView == _year) return;
    setState(() {
      _year = _yearInView;
      _memories = _ofYear();
    });
  }

  void _flyTo(double share) {
    if (_memories.isEmpty) return;
    double off(TunnelPlacedMoment it) =>
        (tunnelShareOfYear(it.moment.at) - share).abs();
    final id = _memories.reduce((a, b) => off(b) < off(a) ? b : a).moment.id;
    if (id == _asked) return;
    _asked = id;
    widget.motion.flyTo(id);
  }

  @override
  Widget build(BuildContext context) {
    final TunnelRail(:scene, :motion, :showsHours) = widget;
    final locale = Localizations.localeOf(context).toString();
    final year = DateFormat.y(locale).format(DateTime(_year));
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        void at(Offset local) => _flyTo(local.dx / width);
        return ListenableBuilder(
          listenable: motion,
          builder: (context, child) {
            final id = motion.focused?.id;
            final at = _memories.indexWhere((it) => it.moment.id == id);
            String? named(int index) =>
                at < 0 || index < 0 || index >= _memories.length
                ? null
                : tunnelMomentLabel(context, _memories[index].moment);
            final (older, newer) = (named(at - 1), named(at + 1));
            return Semantics(
              slider: true,
              label: context.messages.timeTunnelRailLabel(year),
              value: named(at) ?? '',
              // Toward now is more, back in time is less, as on the rail.
              increasedValue: newer,
              decreasedValue: older,
              onIncrease: newer == null ? null : () => motion.press(-1),
              onDecrease: older == null ? null : () => motion.press(1),
              child: child,
            );
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) {
              _asked = null;
              at(details.localPosition);
            },
            onHorizontalDragStart: (details) {
              _asked = null;
              at(details.localPosition);
            },
            onHorizontalDragUpdate: (details) => at(details.localPosition),
            child: CustomPaint(
              size: Size(width, tunnelRailHeight(context)),
              painter: TunnelRailPainter(
                scene: scene,
                motion: motion,
                year: _year,
                memories: _memories,
                showsHours: showsHours,
                formatMonth: DateFormat('LLLLL', locale).format,
                textScaler: MediaQuery.textScalerOf(context),
                textDirection: Directionality.of(context),
              ),
            ),
          ),
        );
      },
    );
  }
}

class TunnelRailPainter extends CustomPainter {
  new({
    required this.scene,
    required this.motion,
    required this.year,
    required this.memories,
    required this.showsHours,
    required this.formatMonth,
    required this.textScaler,
    required this.textDirection,
  }) : super(repaint: motion);

  final TunnelScene scene;
  final TunnelMotionController motion;
  final int year;
  final List<TunnelPlacedMoment> memories;
  final bool showsHours;
  final String Function(DateTime month) formatMonth;
  final TextScaler textScaler;
  final TextDirection textDirection;

  static double get _line => dsTokensDark.spacing.step8 / 2;

  /// The ring around the traveller, and the dots: one with a photo is larger.
  static double get _ring =>
      dsTokensDark.spacing.step5 / 2 + dsTokensDark.spacing.step1;
  static double get _photoDot => dsTokensDark.spacing.step3 / 2;
  static double get _dot => dsTokensDark.spacing.step2 / 2;

  @override
  void paint(Canvas canvas, Size size) {
    const tokens = dsTokensDark;
    if (showsHours) _paintHours(canvas, size);
    canvas.drawLine(
      Offset(0, _line),
      Offset(size.width, _line),
      Paint()..color = tokens.colors.decorative.level02,
    );
    for (final TunnelPlacedMoment(:moment, :color) in memories) {
      canvas.drawCircle(
        Offset(tunnelShareOfYear(moment.at) * size.width, _line),
        moment.photoPath == null || moment.checkIn?.isPost == true
            ? _dot
            : _photoDot,
        Paint()..color = color,
      );
    }
    _paintMonths(canvas, size);
    final share = tunnelShareOfYear(scene.year.dayAt(motion.tau));
    canvas.drawCircle(
      Offset((share * size.width).clamp(_ring, size.width - _ring), _line),
      _ring,
      Paint()
        ..color = tokens.colors.text.highEmphasis
        ..style = PaintingStyle.stroke
        ..strokeWidth = tokens.spacing.step1,
    );
  }

  /// The weeks of the year, each as high as the time tracked in it.
  void _paintHours(Canvas canvas, Size size) {
    final weeks = <({double from, double to, List<TunnelTime> times})>[];
    for (final (week, times) in scene.weekTimes.indexed) {
      // Week 0 ends today, and each starts where the one before it ends.
      final from = scene.year.dayAt(week + 1);
      final to = scene.year.dayAt(week.toDouble());
      if (times.isEmpty || to.year < year || from.year > year) continue;
      weeks.add((
        from: from.year < year ? 0 : tunnelShareOfYear(from),
        to: to.year > year ? 1 : tunnelShareOfYear(to),
        times: times,
      ));
    }
    int total(List<TunnelTime> times) =>
        times.fold(0, (sum, time) => sum + time.seconds);
    final most = weeks.fold(0, (it, week) => math.max(it, total(week.times)));
    for (final (:from, :to, :times) in weeks) {
      var bottom = _line;
      for (final time in times) {
        final height = _line * time.seconds / most;
        canvas.drawRect(
          Rect.fromLTRB(
            from * size.width,
            bottom - height,
            math.max(from * size.width + 1, to * size.width - 1),
            bottom,
          ),
          Paint()
            ..color =
                (time.category?.color ?? dsTokensDark.colors.text.lowEmphasis)
                    .withValues(alpha: 0.7),
        );
        bottom -= height;
      }
    }
  }

  void _paintMonths(Canvas canvas, Size size) {
    const tokens = dsTokensDark;
    for (var month = 1; month <= 12; month++) {
      final painter = TextPainter(
        text: TextSpan(
          text: formatMonth(DateTime(year, month)),
          style: tokens.typography.styles.others.caption.copyWith(
            color: tokens.colors.text.mediumEmphasis,
          ),
        ),
        textScaler: textScaler,
        textDirection: textDirection,
      )..layout();
      final middle = tunnelShareOfYear(DateTime(year, month, 15)) * size.width;
      painter
        ..paint(
          canvas,
          Offset(middle - painter.width / 2, tokens.spacing.step8),
        )
        ..dispose();
    }
  }

  @override
  bool shouldRepaint(TunnelRailPainter oldDelegate) =>
      oldDelegate.scene != scene ||
      oldDelegate.motion != motion ||
      oldDelegate.year != year ||
      oldDelegate.showsHours != showsHours ||
      oldDelegate.textScaler != textScaler;
}
