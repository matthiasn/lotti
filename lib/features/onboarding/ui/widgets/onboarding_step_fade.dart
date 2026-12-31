import 'package:lotti/features/design_system/theme/motion_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Fades from one onboarding step to the next, whenever [child] comes with
/// another key: the one way the welcome changes what it shows.
class OnboardingStepFade extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: MotionDurations.medium4,
      switchInCurve: MotionCurves.emphasizedDecelerate,
      switchOutCurve: MotionCurves.emphasizedDecelerate,
      // Outgoing steps are pinned top at their own (loose) height — NOT
      // Positioned.fill, which would stretch a taller outgoing step into a
      // shorter incoming box and overflow it while the height eases.
      layoutBuilder: (currentChild, previousChildren) => Stack(
        alignment: Alignment.topCenter,
        children: [
          for (final child in previousChildren)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              // Several steps (e.g. the welcome hero and the connect
              // page) run their own continuous particle-animation
              // backdrop. Left running, an outgoing step's backdrop
              // paints every frame right alongside the incoming step's —
              // twice the continuous custom-painting cost for the
              // duration of the crossfade, which is enough to visibly
              // stutter on slower renderers (the iOS Simulator's Metal
              // translation in particular). `TickerMode(enabled: false)`
              // freezes every ticker in the subtree (all
              // `AnimationController`s) the instant a step becomes
              // "previous" -- it still fades out via the outer
              // `AnimatedSwitcher`'s opacity animation, just on its last
              // painted frame instead of a live one.
              child: TickerMode(enabled: false, child: child),
            ),
          ?currentChild,
        ],
      ),
      child: child,
    );
  }
}
