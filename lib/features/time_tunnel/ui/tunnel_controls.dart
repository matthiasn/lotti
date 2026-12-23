import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/glass_action_bar.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_aggregate_rounding.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_goal.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_style.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The date in focus, how far back it is, and the scene goal's value for
/// that week. Three short lines that follow the traveller; only the date
/// stays while the controls are out of the way.
class TunnelReadout extends StatelessWidget {
  const new({
    required this.scene,
    required this.motion,
    this.controls = kAlwaysCompleteAnimation,
    this.onLight,
    this.onQuiet,
    this.showsQuiet = false,
    this.trailing,
    super.key,
  });

  final TunnelScene scene;
  final TunnelMotionController motion;

  /// Sits beside the date, or under it when the text is too large for both on
  /// one line. The goal's line below never moves it, however long it is.
  final Widget? trailing;

  /// How much of the controls shows.
  final Animation<double> controls;

  /// Picks the goal that lights the scene. Null without one to pick.
  final VoidCallback? onLight;

  /// Shows the memories that are kept quiet, or hides them again. Null while
  /// there is none.
  final VoidCallback? onQuiet;
  final bool showsQuiet;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final styles = tokens.typography.styles;
    final locale = Localizations.localeOf(context).toString();
    return ListenableBuilder(
      listenable: motion,
      builder: (context, _) {
        final tau = motion.tau;
        final weeks = tau.round();
        final goal = scene.goalValueAt(tau);
        final date = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              // Days would run too fast to read on a ride.
              (motion.isRiding
                      ? DateFormat.yMMM(locale)
                      : DateFormat.yMMMd(locale))
                  .format(scene.year.dayAt(tau)),
              style: styles.heading.heading3.copyWith(
                color: tokens.colors.text.highEmphasis,
              ),
            ),
            _shown(
              Text(
                switch (weeks) {
                  < 1 => context.messages.timeTunnelThisWeek,
                  < 2 * tunnelWeekCount => context.messages.timeTunnelWeeksBack(
                    weeks,
                  ),
                  _ => context.messages.timeTunnelYearsBack(
                    weeks ~/ tunnelWeekCount,
                  ),
                },
                style: styles.others.caption.copyWith(
                  color: tokens.colors.text.mediumEmphasis,
                ),
              ),
            ),
          ],
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              runSpacing: tokens.spacing.step2,
              children: [date, ?trailing],
            ),
            if (goal != null || onLight != null || onQuiet != null)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: goal != null || onLight != null
                          ? _shown(_light(context, goal))
                          : null,
                    ),
                  ),
                  if (onQuiet case final onQuiet?)
                    _shown(
                      _Toggle(
                        key: const ValueKey('timeTunnelShowQuiet'),
                        icon: showsQuiet
                            ? LottiIcons.visible
                            : LottiIcons.hidden,
                        label: context.messages.timeTunnelShowQuiet,
                        isOn: showsQuiet,
                        onPressed: onQuiet,
                      ),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }

  Widget _shown(Widget child) => ListenableBuilder(
    listenable: controls,
    builder: (context, child) => IgnorePointer(
      ignoring: !controls.isForwardOrCompleted,
      child: child,
    ),
    child: FadeTransition(
      opacity: controls,
      alwaysIncludeSemantics: true,
      child: child,
    ),
  );

  /// What lights the scene, and how much of it the week in focus had. A tap
  /// picks something else.
  Widget _light(BuildContext context, double? value) {
    final tokens = context.designTokens;
    final text = Text(
      value == null
          ? context.messages.timeTunnelLightTitle
          : _goalLine(context, scene.year.goal, value),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: tokens.typography.styles.others.caption.copyWith(
        color: TunnelSceneHues.warm,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    if (onLight == null) return text;
    return Semantics(
      button: true,
      hint: context.messages.timeTunnelLightTitle,
      child: InkWell(
        key: const ValueKey('timeTunnelLight'),
        onTap: onLight,
        borderRadius: BorderRadius.circular(tokens.radii.s),
        child: Padding(
          // Room for a finger, without moving the line above.
          padding: EdgeInsets.only(bottom: tokens.spacing.step4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: text),
              const Icon(
                LottiIcons.expand,
                size: IconSizes.xs,
                color: TunnelSceneHues.warm,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _goalLine(
    BuildContext context,
    TunnelGoal goal,
    double value,
  ) {
    final messages = context.messages;
    final numbers = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    );
    String withUnit(String? unit) =>
        [numbers.format(roundGoalAggregate(value)), ?unit].join(' ');
    return switch (goal.unit) {
      TunnelGoalUnit.steps => messages.timeTunnelStepsPerDay(
        numbers.format((value / 100).round() * 100),
      ),
      TunnelGoalUnit.reading => messages.timeTunnelGoalAverage(
        goal.title,
        withUnit(goal.unitName),
      ),
      TunnelGoalUnit.hoursADay => messages.timeTunnelGoalPerDay(
        goal.title,
        withUnit(messages.goalUnitHours),
      ),
      TunnelGoalUnit.minutesADay => messages.timeTunnelGoalPerDay(
        goal.title,
        withUnit(messages.goalUnitMinutes),
      ),
      TunnelGoalUnit.timesAWeek => messages.timeTunnelGoalPerWeek(
        goal.title,
        value.round(),
      ),
    };
  }
}

/// The year around the traveller at a glance: one bar per week, as wide as the week is
/// deep, so the playhead always matches the bars, as high as the time tracked
/// in it, and in the colours of the categories that took it. Drag along it to
/// jump.
class TunnelYearStrip extends StatelessWidget {
  const new({
    required this.scene,
    required this.motion,
    required this.style,
    required this.labels,
    this.mayJump = _always,
    this.month,
    super.key,
  });

  final TunnelScene scene;
  final TunnelMotionController motion;
  final TunnelStyle style;
  final TunnelLabels labels;

  /// Whether a touch on it jumps. The one that stops a ride does not.
  final bool Function() mayJump;

  static bool _always() => true;

  /// The month the visit is about: it is marked.
  final DateTime? month;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final locale = Localizations.localeOf(context).toString();
    return LayoutBuilder(
      builder: (context, constraints) {
        void jump(Offset local) {
          if (!mayJump()) return;
          motion.jumpToFraction(local.dx / constraints.maxWidth);
        }

        return ListenableBuilder(
          listenable: motion,
          builder: (context, child) {
            String dateAt(double tau) => DateFormat.yMMMd(
              locale,
            ).format(scene.year.dayAt(tau.clamp(0.0, motion.maxTau)));
            return Semantics(
              slider: true,
              label: context.messages.timeTunnelYearStripLabel,
              value: dateAt(motion.tau),
              // Toward now is more, back in time is less, as on the strip.
              increasedValue: dateAt(motion.tau - 1),
              decreasedValue: dateAt(motion.tau + 1),
              onIncrease: () => motion.stepWeeks(-1),
              onDecrease: () => motion.stepWeeks(1),
              child: child,
            );
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) => jump(details.localPosition),
            onHorizontalDragStart: (details) => jump(details.localPosition),
            onHorizontalDragUpdate: (details) => jump(details.localPosition),
            child: CustomPaint(
              size: Size(
                constraints.maxWidth,
                tokens.spacing.step8 + tokens.spacing.step6,
              ),
              painter: TunnelYearStripPainter(
                scene: scene,
                motion: motion,
                style: style,
                labels: labels,
                barsHeight: tokens.spacing.step8,
                labelGap: tokens.spacing.step2,
                month: month,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// How much of its light a week keeps that holds nothing of what the year is
/// narrowed to.
const double tunnelUnlitWeek = 0.25;

class TunnelYearStripPainter extends CustomPainter {
  new({
    required this.scene,
    required this.motion,
    required this.style,
    required this.labels,
    required this.barsHeight,
    required this.labelGap,
    this.month,
  }) : super(repaint: motion);

  final TunnelScene scene;
  final TunnelMotionController motion;
  final TunnelStyle style;
  final TunnelLabels labels;
  final double barsHeight;
  final double labelGap;
  final DateTime? month;

  /// How far from the playhead its light falls, as a share of the strip, and
  /// how much of a colour is gone beyond.
  static const double _lightReach = 0.22;
  static const double _dimmest = 0.45;

  /// The handle on the playhead: there to be dragged.
  static const double _handleRadius = 5;

  @override
  void paint(Canvas canvas, Size size) {
    final depths = motion.depths;
    final year = motion.year;
    final start = depths.zOf(year.near);
    final deep = depths.zOf(year.far) - start;
    if (deep <= 0) return;
    double xOf(double z) => (1 - (z - start) / deep) * size.width;

    final weeks = scene.year.weeks;
    final lit = scene.year.litWeeks;
    // The weeks of this year; one it shares with a neighbour is cut off.
    final first = year.near.floor();
    final end = math.min(year.far.ceil(), weeks.length);
    canvas
      ..save()
      ..clipRect(
        Rect.fromLTRB(0, -2 * barsHeight, size.width, size.height + barsHeight),
      );
    final paint = Paint();
    if (month case final month?) {
      double edge(DateTime at) => xOf(
        depths.zOf(
          scene.year.weeksBack(at).clamp(year.near, year.far),
        ),
      );
      final left = edge(month);
      final right = edge(DateTime(month.year, month.month + 1));
      if (right > left) {
        canvas.drawRRect(
          RRect.fromLTRBR(
            left,
            -labelGap,
            right,
            barsHeight,
            Radius.circular(labelGap),
          ),
          paint..color = style.light.withValues(alpha: 0.2),
        );
      }
    }
    Color colorOf(TunnelCurrent? category) => category == null
        ? style.light.withValues(alpha: 0.4)
        : style.lifted(category.color, 0.12);
    final playhead = xOf(depths.zOf(motion.tau));
    // How much of its colour the bar of [week] at [x] keeps, solid, as the parts
    // of a bar lie over each other. Of a narrowed year the weeks that hold
    // something of it are lit, and only they. The whole year is lit where the
    // traveller is, and dims away from there.
    Color shown(Color color, int week, double x) {
      final double dark;
      if (lit != null) {
        dark = lit.contains(week) ? 0 : 1 - tunnelUnlitWeek;
      } else {
        final away = ((x - playhead).abs() / (size.width * _lightReach)).clamp(
          0.0,
          1.0,
        );
        dark = _dimmest * tunnelSmoothStep(away);
      }
      return Color.lerp(color, TunnelSceneHues.space, dark)!;
    }

    int hoursOf(int week) =>
        scene.weekTimes[week].fold(0, (sum, time) => sum + time.seconds);
    var busiest = 0;
    for (var i = first; i < end; i++) {
      busiest = math.max(busiest, hoursOf(i));
    }
    for (var i = first; i < end; i++) {
      final hours = hoursOf(i);
      final left = xOf(depths.boundaries[i + 1]);
      final right = xOf(depths.boundaries[i]);
      final wide = math.max(0.5, right - left - 1);
      final centre = left + wide / 2;
      // The time tracked in the week, or how much it holds in a year without
      // any. A week without either is a low bar in the colour of its season.
      final share = busiest > 0
          ? hours / busiest
          : (weeks[i].weight / 3).clamp(0.0, 1.0);
      final height = barsHeight * (0.14 + 0.86 * share);
      final corner = Radius.circular(math.min(3, wide / 2));
      final times = scene.weekTimes[i];
      // The whole bar in the colour at its top, then the others over it.
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(left, barsHeight - height, wide, height),
          topLeft: corner,
          topRight: corner,
        ),
        paint
          ..color = shown(
            times.isEmpty
                ? style
                      .season(scene.year.dateAt(i + 0.5))
                      .crest
                      .withValues(alpha: 0.4)
                : colorOf(times.last.category),
            i,
            centre,
          ),
      );
      var bottom = barsHeight;
      for (final (:category, :seconds) in times.take(
        math.max(0, times.length - 1),
      )) {
        final part = height * seconds / hours;
        canvas.drawRect(
          Rect.fromLTWH(left, bottom - part, wide, part),
          paint..color = shown(colorOf(category), i, centre),
        );
        bottom -= part;
      }
    }

    canvas.restore();

    // Newest month first, so walk right to left and drop crowded names.
    var free = double.infinity;
    for (var i = 0; i < scene.monthStarts.length; i++) {
      final tau = scene.monthStarts[i].tau;
      if (tau < year.near || tau > year.far) continue;
      final x = xOf(depths.zOf(tau));
      final label = labels.stripMonths[i];
      final half = label.width / 2;
      if (x + half + labelGap > free) continue;
      if (x - half < 0 || x + half > size.width) continue;
      label.paint(canvas, Offset(x - half, barsHeight + labelGap));
      free = x - half;
    }

    final x = playhead;
    canvas
      ..drawLine(
        Offset(x, -6),
        Offset(x, barsHeight + 4),
        Paint()
          ..color = style.light.withValues(alpha: 0.8)
          ..strokeWidth = 6
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      ..drawLine(
        Offset(x, -6),
        Offset(x, barsHeight + 4),
        Paint()
          ..color = style.light
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(Offset(x, -6), _handleRadius, Paint()..color = style.light);
  }

  @override
  bool shouldRepaint(TunnelYearStripPainter oldDelegate) =>
      oldDelegate.scene != scene ||
      oldDelegate.style != style ||
      oldDelegate.labels != labels ||
      oldDelegate.month != month ||
      oldDelegate.motion != motion;
}

/// The row on the year strip, as wide as it. Every control has its own place in
/// it, wherever the traveller is: play and pause, calm travel, what the colours
/// of the strip mean, and today at the end where the strip has it.
///
/// [stepwise] is for a traveller who is not to be flown: the ride becomes one
/// memory after the other, each at a tap.
class TunnelActions extends StatelessWidget {
  const new({
    required this.motion,
    required this.stepwise,
    required this.onPlay,
    required this.onNext,
    required this.onHome,
    required this.onCalm,
    this.legend,
    this.playOpacity = kAlwaysCompleteAnimation,
    this.around = _asIs,
    super.key,
  });

  final TunnelMotionController motion;
  final bool stepwise;

  /// Sets off from here. A press during a ride is the pause: it reaches the
  /// page first, as every touch that takes over does.
  final VoidCallback onPlay;
  final VoidCallback onNext;
  final VoidCallback onHome;
  final VoidCallback onCalm;
  final Widget? legend;

  /// How much of the play button shows. It stays during a ride, as the pause.
  final Animation<double> playOpacity;

  /// Wraps each of the others, which leave for a ride.
  final Widget Function(Widget child) around;

  /// Within this depth of now the traveller has arrived.
  static const double _atNow = 0.3;

  static Widget _asIs(Widget child) => child;

  /// Hidden, a control keeps its place, so nothing moves when it comes back.
  static Widget _kept({required bool visible, required Widget child}) =>
      Visibility(
        visible: visible,
        maintainState: true,
        maintainAnimation: true,
        maintainSize: true,
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final interactive = tokens.colors.interactive;
    return ListenableBuilder(
      listenable: motion,
      builder: (context, _) {
        final atNow = motion.cameraZ < _atNow;
        final plays = motion.hasStops;
        return Row(
          children: [
            if (plays)
              Padding(
                padding: EdgeInsets.only(right: tokens.spacing.step3),
                child: FadeTransition(
                  opacity: playOpacity,
                  child: _kept(
                    visible: stepwise
                        ? motion.nextStop != null
                        : motion.canPlay,
                    child: DsGlassRoundButton(
                      key: const ValueKey('timeTunnelPlay'),
                      icon: motion.isRiding
                          ? LottiIconsFilled.pause
                          : LottiIconsFilled.play,
                      semanticLabel: stepwise
                          ? messages.timeTunnelNextMemory
                          : motion.isRiding
                          ? messages.audioRecordingPause
                          : messages.timeTunnelPlay,
                      backgroundColor: interactive.enabled,
                      iconColor: tokens.colors.text.onInteractiveAlert,
                      onPressed: stepwise ? onNext : onPlay,
                    ),
                  ),
                ),
              ),
            if (plays && !stepwise)
              around(
                _Toggle(
                  key: const ValueKey('timeTunnelCalm'),
                  icon: LottiIcons.eco,
                  label: messages.timeTunnelCalm,
                  isOn: motion.calm,
                  onPressed: onCalm,
                ),
              ),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: legend == null ? null : around(legend!),
              ),
            ),
            around(
              _kept(
                visible: !atNow,
                child: DesignSystemButton(
                  label: messages.dailyOsTodayButton,
                  semanticsLabel: messages.timeTunnelBackToToday,
                  variant: DesignSystemButtonVariant.quiet,
                  size: DesignSystemButtonSize.dense,
                  tapTargetSize: MaterialTapTargetSize.padded,
                  alignsLabelToTrailingEdge: true,
                  onPressed: onHome,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// "Pull down to drift back": shown until the traveller first moves.
class TunnelHint extends StatelessWidget {
  const new({required this.motion, super.key});

  final TunnelMotionController motion;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return IgnorePointer(
      child: ListenableBuilder(
        listenable: motion,
        builder: (context, child) => AnimatedOpacity(
          opacity: motion.hasTravelled ? 0 : 1,
          duration: MotionDurations.long2,
          child: child,
        ),
        // Plain words: only what can be pressed looks like a button.
        child: Text(
          context.messages.timeTunnelHint,
          style: tokens.typography.styles.others.caption.copyWith(
            color: tokens.colors.text.highEmphasis,
          ),
        ),
      ),
    );
  }
}

/// A choice that stays: a ring once it is on, bare until then.
class _Toggle extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.isOn,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String label;
  final bool isOn;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final color = isOn ? context.designTokens.colors.interactive.enabled : null;
    return MergeSemantics(
      child: Semantics(
        toggled: isOn,
        child: DsGlassRoundButton(
          icon: icon,
          semanticLabel: label,
          backgroundColor: isOn ? null : Colors.transparent,
          iconColor: color,
          outlineColor: color,
          onPressed: onPressed,
        ),
      ),
    );
  }
}
