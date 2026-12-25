import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Tells what kind of thing the tunnel is or can be narrowed to.
IconData tunnelFilterIcon(TunnelFilterKind kind) => switch (kind) {
  TunnelFilterKind.person => LottiIcons.person,
  TunnelFilterKind.project => LottiIcons.folder,
  TunnelFilterKind.category => LottiIcons.category,
  TunnelFilterKind.event || TunnelFilterKind.month => LottiIcons.calendar,
};

/// One step on the way to what the tunnel shows.
typedef TunnelTrailStep = ({TunnelFilter filter, String name});

/// What the tunnel shows, its icon, and what the next step out of it is called.
typedef TunnelNarrowed = ({String name, IconData icon, String widen});

/// What the tunnel is narrowed to at [step], or all of a week beside it.
TunnelNarrowed tunnelNarrowed(
  BuildContext context,
  TunnelTrailStep step, {
  required bool withWeek,
}) {
  final messages = context.messages;
  final (:filter, :name) = step;
  return withWeek
      ? (
          name: messages.timeTunnelThatWeek,
          icon: LottiIcons.calendar,
          widen: messages.timeTunnelShowEverything,
        )
      : (
          name: switch (filter.kind) {
            TunnelFilterKind.person => messages.timeTunnelWith(name),
            TunnelFilterKind.event => messages.timeTunnelAround(name),
            _ => name,
          },
          icon: tunnelFilterIcon(filter.kind),
          // All that a week of it held is there already.
          widen: filter.kind == TunnelFilterKind.month
              ? messages.timeTunnelShowEverything
              : messages.timeTunnelShowThatWeek,
        );
}

/// How the year was narrowed: all of it, then each step taken since. A tap on
/// one goes back to it. The last is what shows now, as a chip: a tap widens it
/// by one rung, first by all of the week in focus, then to the whole year.
class TunnelTrail extends StatelessWidget {
  const new({
    required this.steps,
    required this.withWeek,
    required this.onStep,
    required this.onAll,
    required this.onWeek,
    super.key,
  });

  /// At least one.
  final List<TunnelTrailStep> steps;

  /// Whether all of a week shows beside the last step.
  final bool withWeek;
  final ValueChanged<TunnelFilter> onStep;
  final VoidCallback onAll;
  final VoidCallback onWeek;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final (name: shown, :icon, widen: next) = tunnelNarrowed(
      context,
      steps.last,
      withWeek: withWeek,
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      // A long way shows its end, which is where the user is.
      reverse: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _step(context, messages.timeTunnelTrailAll, onAll),
          for (final step in steps.take(steps.length - (withWeek ? 0 : 1)))
            _step(context, step.name, () => onStep(step.filter)),
          Tooltip(
            message: next,
            child: DesignSystemChip(
              key: const ValueKey('timeTunnelFilter'),
              label: shown,
              semanticsLabel: '$shown, $next',
              leadingIcon: icon,
              trailing: ExcludeSemantics(
                child: Icon(
                  LottiIcons.expandFull,
                  size: IconSizes.xs,
                  color: tokens.colors.text.mediumEmphasis,
                ),
              ),
              outlined: true,
              size: DesignSystemChipSize.compactPillTouch,
              onPressed: withWeek ? onAll : onWeek,
            ),
          ),
        ],
      ),
    );
  }

  Widget _step(BuildContext context, String name, VoidCallback onTap) {
    final tokens = context.designTokens;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(tokens.radii.s),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: kMinInteractiveDimension,
            ),
            child: Center(
              widthFactor: 1,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: tokens.spacing.step2),
                child: Text(
                  name,
                  style: tokens.typography.styles.others.caption.copyWith(
                    color: tokens.colors.text.mediumEmphasis,
                  ),
                ),
              ),
            ),
          ),
        ),
        Icon(
          LottiIcons.chevronRight,
          size: IconSizes.xs,
          color: tokens.colors.text.lowEmphasis,
        ),
        SizedBox(width: tokens.spacing.step1),
      ],
    );
  }
}
