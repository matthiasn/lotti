import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// A photo that is picked with a tap: a ring on it is filled once it is.
class EventPhotoTickTile extends StatelessWidget {
  const new({
    required this.image,
    required this.label,
    required this.isChosen,
    required this.onTap,
    this.badge,
    super.key,
  });

  final ImageProvider image;

  /// What a screen reader says of it.
  final String label;

  /// Laid over its lower edge.
  final Widget? badge;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final colors = tokens.colors;
    return Semantics(
      container: true,
      label: label,
      checked: isChosen,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: isChosen ? colors.surface.selected : colors.surface.enabled,
        borderRadius: BorderRadius.circular(tokens.radii.s),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedPadding(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : MotionDurations.short3,
                padding: EdgeInsets.all(isChosen ? tokens.spacing.step3 : 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    isChosen ? tokens.radii.xs : 0,
                  ),
                  child: Image(
                    image: image,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    errorBuilder: (_, _, _) => Icon(
                      LottiIcons.imageBroken,
                      color: colors.text.lowEmphasis,
                    ),
                  ),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.topEnd,
                child: Padding(
                  padding: EdgeInsets.all(tokens.spacing.step2),
                  child: _Check(isChosen: isChosen),
                ),
              ),
              if (badge case final badge?)
                Align(
                  alignment: AlignmentDirectional.bottomStart,
                  child: Padding(
                    padding: EdgeInsets.all(tokens.spacing.step2),
                    child: badge,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The ring on a photo, filled once it is chosen.
class _Check extends StatelessWidget {
  const new({required this.isChosen});

  final bool isChosen;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final colors = tokens.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isChosen
            ? colors.interactive.enabled
            : dsTokensDark.colors.background.level01.withValues(alpha: 0.4),
        border: Border.all(
          color: isChosen
              ? colors.interactive.enabled
              : dsTokensDark.colors.text.highEmphasis,
          width: tokens.spacing.step1,
        ),
      ),
      child: SizedBox.square(
        dimension: tokens.spacing.step6,
        child: isChosen
            ? Icon(
                LottiIcons.confirm,
                size: tokens.spacing.step5,
                color: colors.text.onInteractiveAlert,
              )
            : null,
      ),
    );
  }
}
