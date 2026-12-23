import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_aggregate_rounding.dart';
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
                weeks < 1
                    ? context.messages.timeTunnelThisWeek
                    : context.messages.timeTunnelWeeksBack(weeks),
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
            if (goal != null || onLight != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: _shown(_light(context, goal)),
              ),
          ],
        );
      },
    );
  }

  Widget _shown(Widget child) => FadeTransition(
    opacity: controls,
    alwaysIncludeSemantics: true,
    child: child,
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
        (value * 7).round(),
      ),
    };
  }
}

/// The whole year at a glance: one bar per week, as wide as the week is
/// deep, so the playhead always matches the bars, as high as the time tracked
/// in it, and in the colours of the categories that took it. Drag along it to
/// jump.
class TunnelYearStrip extends StatelessWidget {
  const new({
    required this.scene,
    required this.motion,
    required this.style,
    required this.labels,
    super.key,
  });

  final TunnelScene scene;
  final TunnelMotionController motion;
  final TunnelStyle style;
  final TunnelLabels labels;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final locale = Localizations.localeOf(context).toString();
    return LayoutBuilder(
      builder: (context, constraints) {
        void jump(Offset local) =>
            motion.jumpToFraction(local.dx / constraints.maxWidth);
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
              ),
            ),
          ),
        );
      },
    );
  }
}

class TunnelYearStripPainter extends CustomPainter {
  new({
    required this.scene,
    required this.motion,
    required this.style,
    required this.labels,
    required this.barsHeight,
    required this.labelGap,
  }) : super(repaint: motion);

  final TunnelScene scene;
  final TunnelMotionController motion;
  final TunnelStyle style;
  final TunnelLabels labels;
  final double barsHeight;
  final double labelGap;

  @override
  void paint(Canvas canvas, Size size) {
    final depths = motion.depths;
    final total = depths.total;
    if (total <= 0) return;
    double xOf(double z) => (1 - z / total) * size.width;

    final weeks = scene.year.weeks;
    final paint = Paint();
    Color colorOf(TunnelCurrent? category) => category == null
        ? style.light.withValues(alpha: 0.4)
        : style.lifted(category.color, 0.12);
    final hours = [
      for (final week in scene.weekTimes)
        week.fold(0, (sum, time) => sum + time.seconds),
    ];
    final busiest = hours.fold(0, math.max);
    for (var i = 0; i < weeks.length; i++) {
      final left = xOf(depths.boundaries[i + 1]);
      final right = xOf(depths.boundaries[i]);
      final wide = math.max(0.5, right - left - 1);
      // The time tracked in the week, or how much it holds in a year without
      // any. A week without either is a low bar in the colour of its season.
      final share = busiest > 0
          ? hours[i] / busiest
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
          ..color = times.isEmpty
              ? style
                    .season(scene.year.dateAt(i + 0.5))
                    .crest
                    .withValues(alpha: 0.4)
              : colorOf(times.last.category),
      );
      var bottom = barsHeight;
      for (final (:category, :seconds) in times.take(
        math.max(0, times.length - 1),
      )) {
        final part = height * seconds / hours[i];
        canvas.drawRect(
          Rect.fromLTWH(left, bottom - part, wide, part),
          paint..color = colorOf(category),
        );
        bottom -= part;
      }
    }

    // Newest month first, so walk right to left and drop crowded names.
    var free = double.infinity;
    for (var i = 0; i < scene.monthStarts.length; i++) {
      final x = xOf(depths.zOf(scene.monthStarts[i].tau));
      final label = labels.stripMonths[i];
      final half = label.width / 2;
      if (x + half + labelGap > free) continue;
      if (x - half < 0 || x + half > size.width) continue;
      label.paint(canvas, Offset(x - half, barsHeight + labelGap));
      free = x - half;
    }

    final x = xOf(depths.zOf(motion.tau));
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
      );
  }

  @override
  bool shouldRepaint(TunnelYearStripPainter oldDelegate) =>
      oldDelegate.scene != scene ||
      oldDelegate.style != style ||
      oldDelegate.labels != labels ||
      oldDelegate.motion != motion;
}

/// What to do from here: at now, set off on a ride through the year, calmly
/// or not; anywhere else, go back to now.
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
    this.leading,
    super.key,
  });

  /// Comes before the buttons, in the same row.
  final Widget? leading;

  final TunnelMotionController motion;
  final bool stepwise;
  final VoidCallback onPlay;
  final VoidCallback onNext;
  final VoidCallback onHome;
  final VoidCallback onCalm;

  /// Within this depth of now the traveller has arrived.
  static const double _atNow = 0.3;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    return ListenableBuilder(
      listenable: motion,
      builder: (context, _) {
        final atNow = motion.cameraZ < _atNow;
        return Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: tokens.spacing.step3,
          runSpacing: tokens.spacing.step2,
          children: [
            ?leading,
            if (atNow && motion.canPlay)
              DesignSystemButton(
                label: messages.timeTunnelPlay,
                leadingIcon: LottiIcons.play,
                onPressed: stepwise ? onNext : onPlay,
              ),
            if (atNow && motion.canPlay && !stepwise)
              DesignSystemChip(
                label: messages.timeTunnelCalm,
                leadingIcon: LottiIcons.eco,
                selected: motion.calm,
                size: DesignSystemChipSize.compactPillTouch,
                onPressed: onCalm,
              ),
            if (!atNow && stepwise && motion.nextStop != null)
              DesignSystemButton(
                label: messages.timeTunnelNextMemory,
                onPressed: onNext,
              ),
            if (!atNow)
              DesignSystemButton(
                label: messages.timeTunnelBackToToday,
                variant: DesignSystemButtonVariant.outlined,
                onPressed: onHome,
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
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.colors.text.highEmphasis.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(tokens.radii.badgesPills),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: tokens.spacing.step4,
              vertical: tokens.spacing.step2,
            ),
            child: Text(
              context.messages.timeTunnelHint,
              style: tokens.typography.styles.others.caption.copyWith(
                color: tokens.colors.text.highEmphasis,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
