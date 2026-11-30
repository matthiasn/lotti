import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Which side of a review this is, and of which version: "Before" or
/// "After", then the version's number as an outlined tag ("v1") — the one
/// head both layouts use, over a column side by side and over each changed
/// block stacked, so "v1" on the Restore button always names something the
/// screen shows.
///
/// Neutral ink on both sides. The agent's version is told by its spark
/// alone, before "After" ([byAgent]) — violet stays on the spark.
class ReviewSideHead extends StatelessWidget {
  const ReviewSideHead.before({required this.number, super.key})
    : after = false,
      byAgent = false;

  const ReviewSideHead.after({
    required int this.number,
    this.byAgent = false,
    super.key,
  }) : after = true;

  /// The later side; false for the earlier one.
  final bool after;

  /// The side's version; null on the earlier side of a document that had
  /// no text, which then carries no tag.
  final int? number;

  /// The agent wrote the later version.
  final bool byAgent;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final ink = tokens.colors.text.mediumEmphasis;
    final number = this.number;
    return Row(
      children: [
        if (byAgent) ...[
          Icon(
            LottiIcons.aiSpark,
            size: IconSizes.s,
            color: tokens.colors.aiCard.accent,
          ),
          SizedBox(width: tokens.spacing.step2),
        ],
        Flexible(
          child: Text(
            after
                ? messages.documentReviewAfter
                : messages.documentReviewBefore,
            overflow: TextOverflow.ellipsis,
            style: tokens.typography.styles.subtitle.subtitle2.copyWith(
              color: ink,
            ),
          ),
        ),
        if (number != null) ...[
          SizedBox(width: tokens.spacing.step2),
          DsPill(
            variant: DsPillVariant.outline,
            shape: DsPillShape.tag,
            color: ink,
            label: messages.taskDocumentsVersion(number),
          ),
        ],
      ],
    );
  }
}
