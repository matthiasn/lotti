import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The shared chrome of the app's "intelligence" panels — the task agent
/// section on Task Details and the goal agent's read on Goal Details wear
/// the SAME surface, so a change to the fill, border or radius lands on
/// both in unison.
///
/// The fill is the neutral card surface with a trace of the agent's violet
/// in it (`aiCard.background`: 5 % of the accent over `background.level02`);
/// what says "the agent wrote this" is the violet outline around it and the
/// sparkle inside it. The card used to be violet all through, under a wash
/// of the accent, which made the agent's panel the loudest thing on every
/// page that had one; fully neutral, it stopped reading as the agent's at
/// all (product owner, 2026-12-04).
BoxDecoration aiCardDecoration(BuildContext context) {
  final ai = context.designTokens.colors.aiCard;
  return BoxDecoration(
    color: ai.background,
    borderRadius: aiCardRadius(context),
    border: Border.all(color: ai.border),
  );
}

/// The corner radius both AI panels share (clip children with it too).
BorderRadius aiCardRadius(BuildContext context) =>
    BorderRadius.circular(context.designTokens.radii.l);

/// Shared outer structure for agent summaries across task and project detail.
///
/// Feature-specific cards supply their report, proposal, and footer regions,
/// while this widget keeps the AI surface, clipping, and vertical composition
/// identical. This prevents each domain from inventing its own agent card.
class AgentSummaryCardSurface extends StatelessWidget {
  const AgentSummaryCardSurface({
    required this.children,
    super.key,
  });

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: aiCardDecoration(context),
      child: ClipRRect(
        borderRadius: aiCardRadius(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }
}
