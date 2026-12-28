import 'package:lotti/classes/directed_relation.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/components/selection/design_system_selection_row.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

export 'package:lotti/classes/directed_relation.dart';

/// The (primary, inverse) phrasing pair for a directional relationship type,
/// or null for `basic` (symmetric — no phrasing choice). The chips of the add
/// sheet and the headings on the card share them, so a link stands under the
/// words it was added with.
(String primary, String inverse)? relationshipPhrasePair(
  BuildContext context,
  EntryLinkType type,
) {
  switch (type) {
    case EntryLinkType.blocks:
      return (
        context.messages.linkPhraseBlocksPrimary,
        context.messages.linkPhraseBlocksInverse,
      );
    case EntryLinkType.followsUp:
      return (
        context.messages.linkPhraseFollowsUpPrimary,
        context.messages.linkPhraseFollowsUpInverse,
      );
    case EntryLinkType.duplicates:
      return (
        context.messages.linkPhraseDuplicatesPrimary,
        context.messages.linkPhraseDuplicatesInverse,
      );
    case EntryLinkType.fixes:
      return (
        context.messages.linkPhraseFixesPrimary,
        context.messages.linkPhraseFixesInverse,
      );
    case EntryLinkType.supersedes:
      return (
        context.messages.linkPhraseSupersedesPrimary,
        context.messages.linkPhraseSupersedesInverse,
      );
    case EntryLinkType.basic:
    case EntryLinkType.rating:
    case EntryLinkType.project:
    case EntryLinkType.relationship:
    case EntryLinkType.charter:
    case EntryLinkType.goal:
      return null;
  }
}

/// The phrase for one directed relation, e.g. "Blocks" vs "Blocked by": the
/// heading the related task stands under on the card.
String directedRelationLabel(BuildContext context, DirectedRelation relation) {
  final pair = relationshipPhrasePair(context, relation.type);
  if (pair == null) return context.messages.linkPhraseBasic;
  return relation.inverse ? pair.$2 : pair.$1;
}

/// The whole sentence for one directed relation, where the *other* task is
/// "it": "It has to be done before this task".
String directedRelationSentence(
  BuildContext context,
  DirectedRelation relation,
) {
  final messages = context.messages;
  final inverse = relation.inverse;
  return switch (relation.type) {
    EntryLinkType.blocks =>
      inverse
          ? messages.linkSentenceBlocksInverse
          : messages.linkSentenceBlocksPrimary,
    EntryLinkType.followsUp =>
      inverse
          ? messages.linkSentenceFollowsUpInverse
          : messages.linkSentenceFollowsUpPrimary,
    EntryLinkType.fixes =>
      inverse
          ? messages.linkSentenceFixesInverse
          : messages.linkSentenceFixesPrimary,
    EntryLinkType.duplicates =>
      inverse
          ? messages.linkSentenceDuplicatesInverse
          : messages.linkSentenceDuplicatesPrimary,
    EntryLinkType.supersedes =>
      inverse
          ? messages.linkSentenceSupersedesInverse
          : messages.linkSentenceSupersedesPrimary,
    EntryLinkType.basic ||
    EntryLinkType.rating ||
    EntryLinkType.project ||
    EntryLinkType.relationship ||
    EntryLinkType.charter ||
    EntryLinkType.goal => messages.linkSentenceBasic,
  };
}

/// What [showRelationshipSheet] was closed with.
sealed class RelationshipChoice {
  const new();
}

class RelationChosen extends RelationshipChoice {
  const new(this.relation);

  final DirectedRelation relation;
}

class LinkRemovalChosen extends RelationshipChoice {
  const new();
}

/// The order the sheet lists the relations in: those said of the other task
/// before those said of this one, and the common ones first.
const _sheetOrder = [
  DirectedRelation(EntryLinkType.basic),
  DirectedRelation(EntryLinkType.blocks, inverse: true),
  DirectedRelation(EntryLinkType.blocks),
  DirectedRelation(EntryLinkType.followsUp, inverse: true),
  DirectedRelation(EntryLinkType.followsUp),
  DirectedRelation(EntryLinkType.fixes, inverse: true),
  DirectedRelation(EntryLinkType.fixes),
  DirectedRelation(EntryLinkType.duplicates, inverse: true),
  DirectedRelation(EntryLinkType.duplicates),
  DirectedRelation(EntryLinkType.supersedes, inverse: true),
  DirectedRelation(EntryLinkType.supersedes),
];

/// Asks how two tasks belong together, as whole sentences: one tap answers and
/// closes. Null when it is closed without an answer.
///
/// [otherTaskTitle] is the task the sentences call "it", named above them when
/// it exists already. [canRemove] adds "Remove link".
Future<RelationshipChoice?> showRelationshipSheet({
  required BuildContext context,
  required DirectedRelation selected,
  String? otherTaskTitle,
  bool canRemove = false,
}) => ModalUtils.showSinglePageModal<RelationshipChoice>(
  context: context,
  title: context.messages.linkedTasksRelationQuestion,
  padding: EdgeInsets.zero,
  builder: (context) {
    final tokens = context.designTokens;
    final spacing = tokens.spacing;
    void choose(RelationshipChoice choice) => Navigator.of(context).pop(choice);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: spacing.step3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (otherTaskTitle != null)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: spacing.step5,
                vertical: spacing.step3,
              ),
              child: Text(
                otherTaskTitle,
                style: tokens.typography.styles.body.bodyMedium.copyWith(
                  color: tokens.colors.text.mediumEmphasis,
                ),
              ),
            ),
          for (final relation in _sheetOrder)
            DesignSystemSelectionRow(
              key: ValueKey('relation-${relation.id}'),
              title: directedRelationSentence(context, relation),
              titleMaxLines: 2,
              size: DesignSystemListItemSize.small,
              type: DesignSystemSelectionRowType.singleSelect,
              selected: relation == selected,
              onTap: () => choose(RelationChosen(relation)),
            ),
          if (canRemove) ...[
            const DesignSystemDivider(),
            DesignSystemSelectionRow(
              key: const ValueKey('relation-remove'),
              title: context.messages.linkedTasksRemove,
              size: DesignSystemListItemSize.small,
              leading: Icon(
                LottiIcons.linkOff,
                color: tokens.colors.alert.error.defaultColor,
              ),
              type: DesignSystemSelectionRowType.action,
              onTap: () => choose(const LinkRemovalChosen()),
            ),
          ],
        ],
      ),
    );
  },
);
