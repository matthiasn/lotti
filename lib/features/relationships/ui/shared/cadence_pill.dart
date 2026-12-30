import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// "The cadence has lapsed" on the person page, drawn as the People row
/// draws it: the warning glyph and the words in the warning ink. The glyph
/// carries the urgency for whoever does not see the colour.
///
/// With [onTap] the line is also the way out of the lapse — the person page
/// opens the meeting sheet from it — and a trailing chevron says so.
Widget relationshipOverdueLine(
  BuildContext context, {
  required String label,
  required Key lineKey,
  VoidCallback? onTap,
}) {
  final tokens = context.designTokens;
  final ink = tokens.colors.alert.warning.ink;
  final line = Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(LottiIcons.warning, size: IconSizes.s, color: ink),
      SizedBox(width: tokens.spacing.step2),
      Flexible(
        child: Text(
          label,
          style: tokens.typography.styles.subtitle.subtitle2.copyWith(
            color: ink,
          ),
        ),
      ),
      if (onTap != null) ...[
        SizedBox(width: tokens.spacing.step1),
        Icon(LottiIcons.chevronRight, size: IconSizes.s, color: ink),
      ],
    ],
  );
  if (onTap == null) return KeyedSubtree(key: lineKey, child: line);
  return Semantics(
    button: true,
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        key: lineKey,
        borderRadius: BorderRadius.circular(tokens.radii.s),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: TapTargets.compact),
          child: line,
        ),
      ),
    ),
  );
}
