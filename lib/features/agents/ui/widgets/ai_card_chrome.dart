import 'package:lotti/features/design_system/components/cards/ds_leading_band.dart';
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
///
/// A card that is its page's main word from the agent can add [AiCardBand],
/// the agent's band down its leading side; the outline alone is the default.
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

/// The agent's band down the leading side of an AI card: [DsLeadingBand] in
/// `aiCard.accent`. Optional — the goal page's read card wears it, the other
/// AI cards keep the outline alone — and placed inside the card's clip
/// ([aiCardRadius]) so it follows the rounded corners.
class AiCardBand extends StatelessWidget {
  const AiCardBand({required this.child, super.key});

  static const Key bandKey = ValueKey('ai-card-band');

  final Widget child;

  @override
  Widget build(BuildContext context) => DsLeadingBand(
    color: context.designTokens.colors.aiCard.accent,
    bandKey: bandKey,
    child: child,
  );
}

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
