import 'package:lotti/features/agents/ui/ai_summary_card/tldr_section_part.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// One titled band inside the AI card: a hairline above that spans the
/// card, the heading with its pending count and the band's own actions, then
/// the band's rows — the content capped at the reading measure.
class ProjectCardBand extends StatelessWidget {
  const ProjectCardBand({
    required this.icon,
    required this.title,
    required this.count,
    required this.child,
    this.actions,
    super.key,
  });

  final IconData icon;
  final String title;
  final int count;
  final Widget child;

  /// Controls that act on the whole band, at the header's trailing end.
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    final heading = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: IconSizes.s, color: ai.titleText),
        SizedBox(width: tokens.spacing.step3),
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tokens.typography.styles.subtitle.subtitle1.copyWith(
              color: ai.titleText,
            ),
          ),
        ),
        if (count > 0) ...[
          SizedBox(width: tokens.spacing.step3),
          Text(
            context.messages.changeSetPendingCount(count),
            style: tokens.typography.styles.others.caption.copyWith(
              color: ai.metaText,
            ),
          ),
        ],
      ],
    );
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: ai.borderSoft)),
      ),
      padding: EdgeInsets.fromLTRB(
        tokens.spacing.cardPadding,
        tokens.spacing.step3,
        tokens.spacing.cardPadding,
        tokens.spacing.step4,
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            // The agent report's measure. The rows keep their own text at
            // the prose measure, so this leaves their actions room beside it
            // rather than eating into the words.
            maxWidth: TldrBody.maxReadingWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // One line height for every band, with or without actions, so
              // each heading sits the same distance above its list. The
              // actions follow the heading while they fit, and drop under it
              // on a narrow card.
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: tokens.spacing.step8),
                // A column, not an Align: the wrap must keep the full width
                // to push its actions to the end.
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: tokens.spacing.step3,
                      runSpacing: tokens.spacing.step2,
                      children: [
                        heading,
                        // Inset like the rows' own actions, so the header's controls
                        // share the rows' right edge.
                        if (actions case final actions?)
                          Padding(
                            padding: EdgeInsetsDirectional.only(
                              end: tokens.spacing.step4,
                            ),
                            child: actions,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: tokens.spacing.step3),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// A band's rows as one list: a single rounded frame with hairlines between
/// the rows, instead of a stack of separately framed cards.
class ProjectCardRowList extends StatelessWidget {
  const ProjectCardRowList({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    final radius = BorderRadius.circular(tokens.radii.s);
    return DecoratedBox(
      // Over the rows, not behind them: their fills would hide its edges.
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: ai.rowBorder),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (index, child) in children.indexed) ...[
              if (index > 0) DesignSystemDivider(color: ai.rowBorder),
              child,
            ],
          ],
        ),
      ),
    );
  }
}
