import 'package:intl/intl.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/glass_action_bar.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_aggregate_rounding.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_goal.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_moment_opening.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The date in focus, how far back it is, and the scene goal's value for
/// that week. Three short lines that follow the traveller.
class TunnelReadout extends StatelessWidget {
  const new({
    required this.scene,
    required this.motion,
    super.key,
  });

  final TunnelScene scene;
  final TunnelMotionController motion;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final styles = tokens.typography.styles;
    final locale = Localizations.localeOf(context).toString();
    return ListenableBuilder(
      listenable: motion,
      builder: (context, _) {
        final tau = motion.tau;
        final goal = scene.goalValueAt(tau);
        return Column(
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
            Text(
              tunnelDistance(context, tau),
              style: styles.others.caption.copyWith(
                color: tokens.colors.text.mediumEmphasis,
              ),
            ),
            if (goal != null) _light(context, goal),
          ],
        );
      },
    );
  }

  /// What lights the scene, and how much of it the week in focus had.
  Widget _light(BuildContext context, double value) => Text(
    _goalLine(context, scene.year.goal, value),
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
    style: context.designTokens.typography.styles.others.caption.copyWith(
      color: TunnelSceneHues.warm,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );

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

/// The row at the bottom. Every control has its own place in it, wherever the
/// traveller is: play and pause, calm travel, and today at the end.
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

  /// Sets off from here. A press during a ride is the pause: it reaches the
  /// page first, as every touch that takes over does.
  final VoidCallback onPlay;
  final VoidCallback onNext;
  final VoidCallback onHome;
  final VoidCallback onCalm;

  /// Within this depth of now the traveller has arrived.
  static const double _atNow = 0.3;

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
                child: _kept(
                  visible: stepwise ? motion.nextStop != null : motion.canPlay,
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
            if (plays && !stepwise)
              _Toggle(
                key: const ValueKey('timeTunnelCalm'),
                icon: LottiIcons.eco,
                label: messages.timeTunnelCalm,
                isOn: motion.calm,
                onPressed: onCalm,
              ),
            const Spacer(),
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
          ],
        );
      },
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
