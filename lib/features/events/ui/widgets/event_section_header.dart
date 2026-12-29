import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/themes/theme.dart';
import 'package:material_ui/material_ui.dart';

/// The heading of a section on an event's page: its title, how many it holds
/// and, at the far end, the section's own menu.
class EventSectionHeader extends StatelessWidget {
  const new({
    required this.title,
    this.count,
    this.trailing,
    this.leadsColumn = false,
    super.key,
  });

  final String title;
  final int? count;

  /// A control of [TapTargets.minimum] height, such as a
  /// `DesignSystemIconAction`.
  final Widget? trailing;

  /// Whether the section opens its column, with nothing above it to stand
  /// clear of.
  final bool leadsColumn;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final cs = context.colorScheme;
    return Padding(
      // A trailing control is taller than the title by `step3` above and
      // below; taking that off keeps every section's title at the same height.
      padding: EdgeInsets.only(
        top:
            (leadsColumn ? tokens.spacing.step3 : tokens.spacing.step6) -
            (trailing == null ? 0 : tokens.spacing.step3),
        bottom: trailing == null ? tokens.spacing.step3 : 0,
      ),
      child: Row(
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: tokens.typography.styles.heading.heading3.copyWith(
                color: cs.onSurface,
              ),
            ),
          ),
          if (count != null) ...[
            SizedBox(width: tokens.spacing.step2),
            Text(
              '$count',
              style: tokens.typography.styles.subtitle.subtitle1.copyWith(
                color: tokens.colors.text.mediumEmphasis,
              ),
            ),
          ],
          if (trailing != null) ...[const Spacer(), trailing!],
        ],
      ),
    );
  }
}
