import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/ai_consumption/ui/widgets/ai_attribution_summary.dart';
import 'package:lotti/features/design_system/components/ds_quiet_ink.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The one surface every AI response renders on — an analysis, a summary, a
/// generated coding or image prompt — so all AI output reads as the same kind
/// of thing.
///
/// A flat, non-elevated card in the `aiCard` color family: a half-strength
/// `background` fill and a `borderSoft` accent hairline, no shadow. It is the
/// same family as the task-agent report cards, without their accent-blended
/// fill and badges, so a response nested inside an entry card is recognizably
/// AI-generated without becoming a second elevated card. Its inset is one
/// step tighter than a top-level card's for the same reason.
///
/// With [framed] false the same content renders without the tinted surface,
/// keeping only the AI text treatment. That is for a response shown as its own
/// entry, where the entry card is already the frame and a second card inside
/// it would only nest boxes.
///
/// Top to bottom it lays out the optional [header], the optional [body], the
/// "Show more"/"Show less" toggle when [collapsed] is non-null, and, unless
/// collapsed, the attribution caption naming the model that wrote the response.
class AiResponseCard extends StatelessWidget {
  const new({
    required this.aiResponse,
    this.header,
    this.headerActions,
    this.body,
    this.collapsed,
    this.onToggleCollapsed,
    this.framed = true,
    super.key,
  }) : assert(
         (collapsed == null) == (onToggleCollapsed == null),
         'collapsed and onToggleCollapsed come together',
       );

  /// Key of the "Show more"/"Show less" toggle — used for testing.
  static const collapseToggleKey = Key('ai_response_card_collapse_toggle');

  /// The response whose attribution the caption names.
  final AiResponseEntry aiResponse;

  /// Row above the body: the title naming what the response is.
  final Widget? header;

  /// Controls belonging to [header], e.g. copy and expand. On the framed
  /// card they sit in its top trailing corner, over the inset rather than
  /// inside the title row, so a card with controls and one without start
  /// their titles at the same height. The header leaves [actionsReserve]
  /// clear for them. Unframed there is no inset to sit over, and the caller
  /// places its controls in the header itself.
  final Widget? headerActions;

  /// The side of one corner control: its glyph inside one card inset on
  /// every side.
  static double actionExtent(DsTokens tokens) =>
      IconSizes.s + 2 * tokens.spacing.step4;

  /// Width a framed [header] keeps clear at its trailing end for [count]
  /// corner controls: their width, less the card inset they overhang.
  static double actionsReserve(DsTokens tokens, {required int count}) =>
      count * actionExtent(tokens) - tokens.spacing.step4;

  /// The response content. Null renders a card that is only the header and the
  /// toggle — a collapsed response with no short version to show.
  final Widget? body;

  /// Whether the response is currently collapsed. Null hides the toggle: the
  /// response has nothing to collapse.
  final bool? collapsed;

  /// Flips [collapsed]; required exactly when [collapsed] is set.
  final VoidCallback? onToggleCollapsed;

  /// Whether to draw the tinted card surface. False renders the content bare,
  /// for a response that is itself an entry inside an entry card.
  final bool framed;

  /// The body text style every AI response uses: the entry editor's
  /// `body.bodySmall` measure in the AI body color, so an analysis never reads
  /// louder than the entry text it belongs to.
  static TextStyle bodyStyle(BuildContext context) {
    final tokens = context.designTokens;
    return tokens.typography.styles.body.bodySmall.copyWith(
      color: tokens.colors.aiCard.bodyText,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    final isCollapsed = collapsed;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ?header,
        ?body,
        if (isCollapsed != null)
          _CollapseToggle(
            collapsed: isCollapsed,
            onTap: onToggleCollapsed!,
          ),
        if (isCollapsed != true)
          AiAttributionSummary(
            artifact: AiArtifactReference(
              type: AiArtifactType.journalAiResponse,
              id: aiResponse.meta.id,
            ),
            attribution: aiResponse.data.aiAttribution,
            asCaption: true,
            // A response older than attribution still names its model.
            unrecordedModel: aiResponse.data.model,
          ),
      ],
    );
    if (!framed) return content;

    return Container(
      // Full width, so sibling responses share both edges whatever the
      // length of their text.
      width: double.infinity,
      decoration: BoxDecoration(
        // Half-strength fill: lets the entry card's surface blend through, so
        // the nested card stays clearly subordinate to its parent; the violet
        // hairline is what marks it as AI.
        color: ai.background.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(tokens.radii.l),
        border: Border.all(color: ai.borderSoft),
      ),
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.all(tokens.spacing.step4),
            child: content,
          ),
          // Centred on the title's first line: the inset plus half a
          // subtitle line, less half a control, is one `step1` from the top.
          if (headerActions case final actions?)
            PositionedDirectional(
              top: tokens.spacing.step1,
              end: 0,
              child: actions,
            ),
        ],
      ),
    );
  }
}

/// A single disclosure row in place of a framed response until it is opened.
/// The job label identifies the icon and doubles as a fallback for older
/// responses without a preview.
class CompactAiResponseRow extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.preview,
    required this.onOpen,
    this.copyAction,
    super.key,
  });

  final IconData icon;
  final String label;
  final String? preview;
  final VoidCallback onOpen;
  final Widget? copyAction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    final line = preview?.trim();
    return Semantics(
      button: true,
      expanded: false,
      child: DsQuietInk(
        onTap: onOpen,
        builder: (context, highlighted) => Row(
          spacing: tokens.spacing.step2,
          children: [
            Icon(
              icon,
              semanticLabel: label,
              size: IconSizes.s,
              color: ai.accent,
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: tokens.spacing.step3),
                child: Text(
                  line == null || line.isEmpty ? label : line,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.typography.styles.body.bodySmall.copyWith(
                    color: highlighted ? ai.accent : ai.bodyText,
                  ),
                ),
              ),
            ),
            ?copyAction,
            Icon(
              LottiIcons.expand,
              size: IconSizes.s,
              color: highlighted ? ai.accent : ai.metaText,
            ),
          ],
        ),
      ),
    );
  }
}

class _CollapseToggle extends StatelessWidget {
  const new({required this.collapsed, required this.onTap});

  final bool collapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final accent = tokens.colors.aiCard.accent;
    final label = collapsed
        ? context.messages.aiResponseShowMore
        : context.messages.aiResponseShowLess;
    return InkWell(
      key: AiResponseCard.collapseToggleKey,
      onTap: onTap,
      borderRadius: BorderRadius.circular(tokens.radii.xs),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: tokens.spacing.step2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              collapsed ? LottiIcons.expand : LottiIcons.collapse,
              size: tokens.spacing.step5,
              color: accent,
            ),
            SizedBox(width: tokens.spacing.step2),
            Text(
              label,
              style: tokens.typography.styles.others.caption.copyWith(
                color: accent,
                fontWeight: tokens.typography.weight.semiBold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
