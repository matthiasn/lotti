import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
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
    super.key,
  });

  final TunnelScene scene;
  final TunnelMotionController motion;

  /// How much of the controls shows.
  final Animation<double> controls;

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
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              DateFormat.yMMMd(locale).format(scene.year.dateAt(tau)),
              style: styles.heading.heading3.copyWith(
                color: tokens.colors.text.highEmphasis,
              ),
            ),
            FadeTransition(
              opacity: controls,
              alwaysIncludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    weeks < 1
                        ? context.messages.timeTunnelThisWeek
                        : context.messages.timeTunnelWeeksBack(weeks),
                    style: styles.others.caption.copyWith(
                      color: tokens.colors.text.mediumEmphasis,
                    ),
                  ),
                  if (goal != null)
                    Text(
                      context.messages.timeTunnelStepsPerDay(
                        NumberFormat.decimalPattern(
                          locale,
                        ).format((goal / 100).round() * 100),
                      ),
                      style: styles.others.caption.copyWith(
                        color: TunnelSceneHues.warm,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The whole year at a glance: one bar per week, as wide as the week is
/// deep, so the playhead always matches the bars, and in the colour of what
/// filled the week. Drag along it to jump.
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
            ).format(scene.year.dateAt(tau.clamp(0.0, motion.maxTau)));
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

  /// Month names closer together than this are left out.
  static const double _minLabelGap = 24;

  @override
  void paint(Canvas canvas, Size size) {
    final depths = motion.depths;
    final total = depths.total;
    if (total <= 0) return;
    double xOf(double z) => (1 - z / total) * size.width;

    final weeks = scene.year.weeks;
    final paint = Paint();
    for (var i = 0; i < weeks.length; i++) {
      final left = xOf(depths.boundaries[i + 1]);
      final right = xOf(depths.boundaries[i]);
      final weight = weeks[i].weight;
      final height = barsHeight * ((14 + weight * 30).clamp(14.0, 100.0) / 100);
      final color = scene.weekColors[i];
      // A routine week takes the colour of its season, dimmed.
      paint.color = color == null
          ? style
                .season(scene.year.dateAt(i + 0.5))
                .crest
                .withValues(alpha: 0.4)
          : style.lifted(color, 0.12);
      final wide = math.max(0.5, right - left - 1);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(left, barsHeight - height, wide, height),
          topLeft: Radius.circular(math.min(3, wide / 2)),
          topRight: Radius.circular(math.min(3, wide / 2)),
        ),
        paint,
      );
    }

    // Newest month first, so walk right to left and drop crowded names.
    var lastX = double.infinity;
    for (var i = 0; i < scene.monthStarts.length; i++) {
      final x = xOf(depths.zOf(scene.monthStarts[i].tau));
      final label = labels.stripMonths[i];
      final half = label.width / 2;
      if (lastX - x <= _minLabelGap) continue;
      if (x - half < 0 || x + half > size.width) continue;
      label.paint(canvas, Offset(x - half, barsHeight + labelGap));
      lastX = x;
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
    super.key,
  });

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
          children: [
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
