import 'package:lotti/features/design_system/theme/motion_tokens.dart';

/// How long a just-checked item lingers (showing its checkmark + strike-through)
/// before it leaves the open items. Held a touch past 1s so the completed state
/// is legible — the checkbox doesn't vanish the instant it's ticked — without
/// stalling the list.
const checklistCompletionAnimationDuration = Duration(milliseconds: 1150);
const Duration checklistCompletionFadeDuration = MotionDurations.medium2;
