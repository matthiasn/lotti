import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// The violet-tinted surface of a message from an agent that is not its
/// summary card: the question a goal's coach leaves above the action bar.
///
/// The fill is the neutral card surface with a trace of the agent's violet
/// in it (`aiCard.background`: 5 % of the accent over `background.level02`).
/// The summary cards wear `AgentCardShell`'s neutral surface instead.
BoxDecoration aiCardDecoration(BuildContext context) {
  final ai = context.designTokens.colors.aiCard;
  return BoxDecoration(
    color: ai.background,
    borderRadius: BorderRadius.circular(context.designTokens.radii.l),
    border: Border.all(color: ai.border),
  );
}
