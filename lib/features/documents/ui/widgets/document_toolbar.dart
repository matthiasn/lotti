import 'dart:math' as math;

import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/ui/task_document_page.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/app_bar/title_app_bar.dart' show BackWidget;
import 'package:material_ui/material_ui.dart';

/// The page's one bar: the way back on the pane's leading edge, and the
/// document's actions — or a review's way out — on the trailing edge of
/// the column under it ([measure]), over what they work on, so on a wide
/// pane they stay with the document instead of drifting to the window's
/// far corner. The actions keep to the lane beside the way back at every
/// width and text size: they fold to icons where the bar is narrow, and are
/// scaled to fit where even that is too wide.
///
/// Beside its task the document is a panel, not a page over another: there is
/// nothing to go back to, so [onClose] puts a × on the panel's trailing edge
/// in place of the way back.
class DocumentToolbar extends StatelessWidget {
  const new({
    required this.onBack,
    required this.measure,
    required this.actions,
    this.onClose,
    super.key,
  });

  /// Closes a document that stands beside its task; null where it covers the
  /// page it came from, and the bar has the way back instead.
  final VoidCallback? onClose;

  /// Null leaves back to [BackWidget]'s own default.
  final VoidCallback? onBack;

  /// The width of the column under the bar, whose trailing edge the
  /// actions end on.
  final double measure;

  /// Builds what stands on the bar's trailing edge — the document's
  /// actions, or a review's way out — for a bar that is `compact`, narrower
  /// than [kPageHeaderFoldWidth] at the text size in use, or not; null
  /// while there is neither.
  final Widget Function({required bool compact})? actions;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final actions = this.actions;
    final onClose = this.onClose;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacing.step2),
      // Measured, never the window: on desktop the page is a pane beside
      // the task list, and a dragged divider narrows it under a wide window.
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          // Larger text needs the room sooner: the fold moves with it.
          final compact =
              width / MediaQuery.textScalerOf(context).scale(1) <
              kPageHeaderFoldWidth;
          // The trailing edge of the column under the bar, never closer to
          // the pane's edge than the page's own margin.
          final trailing = onClose == null
              ? math.max(tokens.spacing.step5, (width - measure) / 2)
              : math.max<double>(
                  0,
                  (width - measure) / 2 -
                      TapTargets.minimum -
                      tokens.spacing.step2,
                );
          return Row(
            children: [
              if (onClose == null)
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: tokens.spacing.step2,
                  ),
                  child: BackWidget(onPressed: onBack),
                ),
              // What is left beside the way back is the actions' lane: they
              // never reach over it, and where even the compact row is too
              // wide for the lane — a long label at a large text size — it
              // is scaled to fit rather than overflowing either edge.
              if (actions != null)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: trailing),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: actions(compact: compact),
                      ),
                    ),
                  ),
                )
              else if (onClose != null)
                const Spacer(),
              if (onClose != null)
                Padding(
                  padding: EdgeInsets.only(right: tokens.spacing.step2),
                  child: DesignSystemIconAction(
                    key: TaskDocumentPageKeys.close,
                    icon: LottiIcons.close,
                    tooltip: context.messages.taskDocumentsClose,
                    onPressed: onClose,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// What can be done with the document, the rare and final one first and
/// the common one last: Delete (neutral; its confirmation carries the
/// warning), Copy and History, all three one quiet kind, then Edit — the
/// bar's one accent at every width, ending on the measure's trailing edge
/// and as far from Delete as the bar allows. On a [compact] bar the three
/// drop their labels to icons, Delete set a little apart, so the bar stays
/// one row beside the back arrow.
class DocumentActions extends StatelessWidget {
  const new({
    required this.compact,
    required this.onEdit,
    required this.onCopy,
    required this.onHistory,
    required this.onDelete,
    this.isEditPrimary = true,
    super.key,
  });

  /// The bar is narrower than [kPageHeaderFoldWidth] at the text size in
  /// use.
  final bool compact;
  final VoidCallback onEdit;

  /// Null until there is text to copy.
  final VoidCallback? onCopy;

  /// Null until there is a version to look back on.
  final VoidCallback? onHistory;
  final VoidCallback onDelete;

  /// Whether Edit is the page's one accent; false where another control is.
  final bool isEditPrimary;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (compact) ...[
          DesignSystemIconAction(
            key: TaskDocumentPageKeys.delete,
            icon: LottiIcons.delete,
            tooltip: messages.deleteButton,
            onPressed: onDelete,
          ),
          // Apart from the two it could be mistaken for.
          SizedBox(width: tokens.spacing.step4),
          DesignSystemIconAction(
            key: TaskDocumentPageKeys.copy,
            icon: LottiIcons.copy,
            tooltip: messages.taskDocumentsCopy,
            onPressed: onCopy,
          ),
          DesignSystemIconAction(
            key: TaskDocumentPageKeys.history,
            icon: LottiIcons.restore,
            tooltip: messages.taskDocumentsHistory,
            onPressed: onHistory,
          ),
        ] else ...[
          DesignSystemButton(
            key: TaskDocumentPageKeys.delete,
            label: messages.deleteButton,
            leadingIcon: LottiIcons.delete,
            variant: DesignSystemButtonVariant.quiet,
            onPressed: onDelete,
          ),
          DesignSystemButton(
            key: TaskDocumentPageKeys.copy,
            label: messages.taskDocumentsCopyAction,
            leadingIcon: LottiIcons.copy,
            variant: DesignSystemButtonVariant.quiet,
            onPressed: onCopy,
          ),
          DesignSystemButton(
            key: TaskDocumentPageKeys.history,
            label: messages.taskDocumentsHistory,
            leadingIcon: LottiIcons.restore,
            variant: DesignSystemButtonVariant.quiet,
            onPressed: onHistory,
          ),
        ],
        SizedBox(width: tokens.spacing.step3),
        DesignSystemButton(
          key: TaskDocumentPageKeys.edit,
          label: messages.taskDocumentsEditAction,
          leadingIcon: LottiIcons.edit,
          variant: isEditPrimary
              ? DesignSystemButtonVariant.primary
              : DesignSystemButtonVariant.secondary,
          onPressed: onEdit,
        ),
      ],
    );
  }
}
