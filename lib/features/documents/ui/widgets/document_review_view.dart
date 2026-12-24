import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_modal_action_bar.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/logic/markdown_block_diff.dart';
import 'package:lotti/features/documents/state/document_review_providers.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_restore.dart';
import 'package:lotti/features/documents/ui/widgets/review_block_row.dart';
import 'package:lotti/features/documents/ui/widgets/review_side_head.dart';
import 'package:lotti/features/documents/ui/widgets/task_document_version_line.dart';
import 'package:lotti/features/keyboard/domain/app_command.dart';
import 'package:lotti/features/keyboard/domain/app_command_handler.dart';
import 'package:lotti/features/keyboard/ui/app_command_scope.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/markdown/markdown_title.dart';
import 'package:lotti/widgets/misc/wolt_modal_config.dart';
import 'package:material_ui/material_ui.dart';

/// Keys the tests find the review's controls by.
abstract final class DocumentReviewViewKeys {
  static const undo = Key('document-review-undo');
  static const ask = Key('document-review-ask');
  static const columnHeads = Key('document-review-column-heads');
  static const counts = Key('document-review-counts');
}

/// The widest gutter-and-columns row a side-by-side review needs: the
/// gutter mark and its gap, two [kReviewColumnMinWidth] columns and the gap
/// between them. Narrower, the review shows one column.
double documentReviewSideBySideMinWidth(DsTokens tokens) =>
    ReviewBlockRow.gutterWidth(tokens) +
    2 * kReviewColumnMinWidth +
    tokens.spacing.step6;

/// The narrowest pane that shows a review side by side: the two columns
/// with their gutter, and the review's own margins either side. The task
/// split hides its list while a review needs that much more than it leaves.
double documentReviewMinPaneWidth(DsTokens tokens) =>
    documentReviewSideBySideMinWidth(tokens) + 2 * tokens.spacing.step5;

/// What a version of a document changed (ADR 0167): the version it was
/// written over beside its own text, row by row. Nothing here is a
/// decision — the version is already the document's, or was — so the glass
/// bar offers the two ways on: restoring the version before it, while the
/// document still shows this one, and asking the agent for changes. The way
/// out is the page's own, on its bar.
///
/// Measured, never a window breakpoint: where the content column holds
/// [documentReviewSideBySideMinWidth] the versions stand side by side under
/// their column heads; narrower — a docked chat, a dragged divider — the
/// same rows stack into one column in reading order.
///
/// The rows are of two versions that never change, so nothing that lands
/// while the review is open moves them ([documentReviewProvider]). A key
/// that names no version of the document closes the review. Escape closes
/// too.
class DocumentReviewView extends ConsumerStatefulWidget {
  const new({
    required this.reviewKey,
    required this.title,
    required this.onClose,
    this.hasAgentChat = true,
    super.key,
  });

  final DocumentReviewKey reviewKey;

  /// The document's title, for the header.
  final String title;
  final VoidCallback onClose;

  /// Whether the document's holder has a chat to ask for changes in: a task
  /// has, an event has not.
  final bool hasAgentChat;

  @override
  ConsumerState<DocumentReviewView> createState() => _DocumentReviewViewState();
}

class _DocumentReviewViewState extends ConsumerState<DocumentReviewView> {
  bool _busy = false;

  DocumentReviewKey get _key => widget.reviewKey;

  QueryScope get _chatScope =>
      QueryScope(kind: QueryScopeKind.task, id: _key.taskId);

  void _askAgent() =>
      ref.read(queryPaneOpenProvider(_chatScope).notifier).open = true;

  /// Restores the version this one was written over
  /// ([restoreTaskDocumentVersion]): nothing is lost, and this version stays
  /// in the history. Refused when another version landed meanwhile, and
  /// says so.
  Future<void> _undo(TaskDocumentVersionEntry base) async {
    if (_busy) return;
    setState(() => _busy = true);
    final written = await restoreTaskDocumentVersion(
      context,
      ref.read(taskDocumentRepositoryProvider),
      versionId: base.id,
      baseVersionId: _key.versionId,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    // The document shows the restored text now.
    if (written) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(documentReviewSnapshotProvider(_key), (_, next) {
      // The key names no version of this document: nothing to review.
      if (next.hasValue && next.value == null) widget.onClose();
    });
    final review = ref.watch(documentReviewProvider(_key));
    // The first load only: once shown, the review stays until it closes.
    if (review == null) return const SizedBox.shrink();
    final snapshot = review.snapshot;
    final tokens = context.designTokens;
    final base = snapshot.baseVersion;
    final baseNumber = base?.data.number;
    final number = snapshot.version.data.number;
    final byAgent = snapshot.version.data.author == TaskDocumentAuthor.agent;
    final pairs = _withoutTitleRow(snapshot.pairs, widget.title);
    final horizontal = tokens.spacing.step5; // see documentReviewMinPaneWidth
    final onUndo = review.isCurrent && base != null && !_busy
        ? () => _undo(base)
        : null;
    final canUndo = review.isCurrent && base != null;
    final canAsk = widget.hasAgentChat && ref.watch(queryChatEnabledProvider);
    final hasBar = canUndo || canAsk;

    return AppCommandScope(
      handlers: {
        AppCommandId.cancel: AppCommandHandler(invoke: (_) => widget.onClose()),
      },
      child: Focus(
        autofocus: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final content = (constraints.maxWidth - 2 * horizontal).clamp(
              0.0,
              kDetailContentMaxWidth,
            );
            final sideBySide =
                content >= documentReviewSideBySideMinWidth(tokens);
            Widget measure(Widget child) => Center(
              child: SizedBox(width: content, child: child),
            );
            return Stack(
              children: [
                CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: measure(
                        _Header(
                          compact: !sideBySide,
                          title: widget.title,
                          snapshot: snapshot,
                          isCurrent: review.isCurrent,
                        ),
                      ),
                    ),
                    // Pinned: however far the rows scroll, it stays clear
                    // which side is which.
                    if (sideBySide)
                      PinnedHeaderSliver(
                        child: ColoredBox(
                          color: tokens.colors.background.level01,
                          child: measure(
                            _ColumnHeads(
                              baseNumber: baseNumber,
                              number: number,
                              byAgent: byAgent,
                            ),
                          ),
                        ),
                      ),
                    SliverPadding(
                      padding: EdgeInsets.only(
                        bottom:
                            (hasBar
                                ? WoltModalConfig.stickyActionBarClearance
                                : 0) +
                            tokens.spacing.step5,
                      ),
                      sliver: SliverList.builder(
                        itemCount: pairs.length,
                        // The rows never change, so a row's index is its
                        // identity for as long as the review is open.
                        findChildIndexCallback: (key) =>
                            key is ValueKey<int> ? key.value : null,
                        itemBuilder: (context, index) => measure(
                          Padding(
                            key: ValueKey(index),
                            padding: EdgeInsets.only(
                              bottom: tokens.spacing.cardItemSpacing,
                            ),
                            child: ReviewBlockRow(
                              pair: pairs[index],
                              baseVersion: baseNumber,
                              version: number,
                              noTextLabel: context.messages.taskDocumentsNoText,
                              stacked: !sideBySide,
                              byAgent: byAgent,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (hasBar)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    // The glass spans the pane; its buttons keep to the
                    // column, on the rows' text edge.
                    child: _Bar(
                      inset: EdgeInsets.only(
                        // Side by side the buttons start past the gutter,
                        // on the columns; in one column the bar is
                        // symmetric, on the page margin.
                        left:
                            (constraints.maxWidth - content) / 2 +
                            (sideBySide
                                ? ReviewBlockRow.gutterWidth(tokens)
                                : 0),
                        right: (constraints.maxWidth - content) / 2,
                      ),
                      compact: !sideBySide,
                      baseNumber: canUndo ? baseNumber : null,
                      onUndo: onUndo,
                      onAsk: canAsk ? _askAgent : null,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const new({
    required this.compact,
    required this.title,
    required this.snapshot,
    required this.isCurrent,
  });

  /// One column: the title and the version line keep to the page margin,
  /// where the page's own title stood, instead of stepping in to the rows'
  /// text edge.
  final bool compact;
  final String title;
  final DocumentReviewSnapshot snapshot;

  /// The document shows the reviewed version.
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final stats = snapshot.stats;
    final summary = snapshot.changeSummary;
    final byAgent = snapshot.version.data.author == TaskDocumentAuthor.agent;
    // The rows' own text edge, so the gutter holds marks only.
    final textEdge = EdgeInsets.only(left: ReviewBlockRow.textEdge(tokens));
    final titleEdge = compact ? EdgeInsets.zero : textEdge;
    // Title, then which version this is and who wrote it, then its own line
    // on what it changes, then the counts the rows bear out — the summary
    // and the counts as the page's notice says them. The way out is the
    // page's, on its bar.
    return Padding(
      // The header stands apart from the table it introduces.
      padding: EdgeInsets.only(
        top: tokens.spacing.step2,
        bottom: tokens.spacing.step6,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: titleEdge,
            child: Text(
              title,
              style: tokens.typography.styles.heading.heading2.copyWith(
                color: tokens.colors.text.highEmphasis,
              ),
            ),
          ),
          SizedBox(height: tokens.spacing.step3),
          Padding(
            padding: titleEdge,
            child: TaskDocumentVersionLine(
              version: snapshot.version,
              current: isCurrent,
            ),
          ),
          SizedBox(height: tokens.spacing.step3),
          if (summary != null) ...[
            _HeaderLine(
              // The agent's own words carry its spark; a restore's or an
              // edit's line is plain.
              icon: byAgent ? LottiIcons.aiSpark : LottiIcons.edit,
              iconColor: byAgent
                  ? tokens.colors.aiCard.accent
                  : tokens.colors.text.mediumEmphasis,
              text: summary,
              style: tokens.typography.styles.body.bodyMedium.copyWith(
                color: tokens.colors.text.highEmphasis,
              ),
            ),
            SizedBox(height: tokens.spacing.step1),
          ],
          // On the text edge, under the line above.
          Padding(
            padding: textEdge,
            child: Text(
              messages.documentReviewCounts(
                stats.added,
                stats.removed,
                stats.rewritten,
              ),
              key: DocumentReviewViewKeys.counts,
              style: tokens.typography.styles.body.bodySmall.copyWith(
                color: tokens.colors.text.mediumEmphasis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Before v3" over the left column and "After v4" over the right
/// ([ReviewSideHead]), on the rows' text edge.
class _ColumnHeads extends StatelessWidget {
  const new({
    required this.baseNumber,
    required this.number,
    required this.byAgent,
  });

  /// Null when the document had no text before this version.
  final int? baseNumber;
  final int number;
  final bool byAgent;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final textEdge = EdgeInsets.only(left: tokens.spacing.cardItemSpacing);
    return Padding(
      key: DocumentReviewViewKeys.columnHeads,
      padding: EdgeInsets.symmetric(vertical: tokens.spacing.step3),
      child: Row(
        children: [
          SizedBox(width: ReviewBlockRow.gutterWidth(tokens)),
          Expanded(
            child: Padding(
              padding: textEdge,
              child: ReviewSideHead.before(number: baseNumber),
            ),
          ),
          SizedBox(width: tokens.spacing.step6),
          Expanded(
            child: Padding(
              padding: textEdge,
              child: ReviewSideHead.after(number: number, byAgent: byAgent),
            ),
          ),
        ],
      ),
    );
  }
}

/// The review's ways on, on glass: asking the agent for changes — the one
/// filled button, where the task's chat is available — and restoring the
/// version before this one, an outlined button under the undo mark: a
/// write, so it reads as a button and never as navigation, and never as
/// the recommended way on.
class _Bar extends StatelessWidget {
  const new({
    required this.inset,
    required this.compact,
    required this.baseNumber,
    required this.onUndo,
    required this.onAsk,
  });

  /// Keeps the buttons to the review's column inside the full-width glass.
  final EdgeInsets inset;

  /// One column, on a narrow pane: a shallower bar.
  final bool compact;

  /// The version restoring lands on; null when there is nothing to go back
  /// to, or the document moved on.
  final int? baseNumber;

  /// Null while a restore runs.
  final VoidCallback? onUndo;

  /// Null where the task's chat is not available.
  final VoidCallback? onAsk;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final baseNumber = this.baseNumber;
    final onAsk = this.onAsk;
    final undo = baseNumber == null
        ? null
        : DesignSystemButton(
            key: DocumentReviewViewKeys.undo,
            label: messages.documentReviewUndo(baseNumber),
            leadingIcon: LottiIcons.undo,
            variant: DesignSystemButtonVariant.outlined,
            size: DesignSystemButtonSize.medium,
            onPressed: onUndo,
          );
    return DesignSystemModalActionBar(
      glass: true,
      layout: DesignSystemModalActionBarLayout.compactPrimary,
      padding: inset.add(
        EdgeInsets.symmetric(
          vertical: compact ? tokens.spacing.step3 : tokens.spacing.step4,
        ),
      ),
      secondary: [if (onAsk != null) ?undo],
      primary: onAsk == null
          ? undo!
          : DesignSystemButton(
              key: DocumentReviewViewKeys.ask,
              label: messages.documentReviewAskForChanges,
              leadingIcon: LottiIcons.chat,
              size: DesignSystemButtonSize.medium,
              onPressed: onAsk,
            ),
    );
  }
}

/// The rows without a leading heading that only repeats the document's
/// title, which the header already shows; kept when the version rewrites it.
List<MarkdownBlockPair> _withoutTitleRow(
  List<MarkdownBlockPair> pairs,
  String title,
) {
  final first = pairs.firstOrNull;
  if (first == null || first.kind != MarkdownBlockChange.same) return pairs;
  final repeatsTitle = withoutRepeatedTitle(
    first.proposed ?? '',
    title,
  ).trim().isEmpty;
  return repeatsTitle ? pairs.sublist(1) : pairs;
}

/// A line of the review's header — the version's summary — its icon in the rows' gutter column and its text on their text edge.
class _HeaderLine extends StatelessWidget {
  const new({
    required this.icon,
    required this.iconColor,
    required this.text,
    required this.style,
  });

  final IconData icon;
  final Color iconColor;
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: IconSizes.m,
          child: Icon(icon, size: IconSizes.m, color: iconColor),
        ),
        SizedBox(width: ReviewBlockRow.textEdge(tokens) - IconSizes.m),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            // A sentence, not a column: held to the reading measure.
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: kProseMeasureWidth),
              child: Text(text, style: style),
            ),
          ),
        ),
      ],
    );
  }
}
