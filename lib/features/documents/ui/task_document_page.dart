import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/agents/ui/query/query_companion.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/state/document_review_providers.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_copy.dart';
import 'package:lotti/features/documents/ui/task_document_editor.dart';
import 'package:lotti/features/documents/ui/task_document_history.dart';
import 'package:lotti/features/documents/ui/task_document_labels.dart';
import 'package:lotti/features/documents/ui/widgets/document_review_view.dart';
import 'package:lotti/features/documents/ui/widgets/review_change_counts.dart';
import 'package:lotti/features/journal/ui/pages/entry_details_page.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/app_bar/title_app_bar.dart' show BackWidget;
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:lotti/widgets/markdown/markdown_title.dart';
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:material_ui/material_ui.dart';

/// Keys the tests find the page's controls by.
abstract final class TaskDocumentPageKeys {
  static const edit = Key('task-document-page-edit');
  static const copy = Key('task-document-page-copy');
  static const history = Key('task-document-page-history');
  static const delete = Key('task-document-page-delete');
  static const version = Key('task-document-page-version');
  static const provenance = Key('task-document-page-provenance');
  static const review = Key('task-document-page-review');
}

/// One document of a task, for reading (ADR 0167): one bar with the way
/// back and the document's actions — Copy, History, Edit and Delete — then
/// its title, the version on show as a tag with who wrote it and when, and
/// its text rendered at the prose measure. It offers no Ask of its own: it
/// sits inside the task's chat companion ([QueryCompanion]), so a chat
/// opened on the task page stays beside the document.
///
/// The agent writes its versions without asking, so while the version on
/// show is one of its own the page says so, with the way to see what it
/// changed ([DocumentReviewView], a mode of this page) and from there back
/// to the version before it.
///
/// The text stays on screen while a newer version loads and is replaced in
/// place ([taskDocumentCurrentVersionProvider]); only the very first load
/// shows nothing — the document itself included, which is not yet known to
/// exist while the task's links load ([taskDocumentGoneProvider]). A
/// document deleted while open — here, or on another device — says so
/// instead of its text.
///
/// [onClose] leaves the page: the desktop detail pane passes the action that
/// returns it to the task. Without it, the back arrow pops the page or beams
/// back, as for any page.
class TaskDocumentPage extends ConsumerStatefulWidget {
  const TaskDocumentPage({
    required this.taskId,
    required this.documentId,
    this.onClose,
    this.initialReview,
    this.onInitialReviewOpened,
    super.key,
  });

  final String taskId;
  final String documentId;
  final VoidCallback? onClose;

  /// A version of this document to open for review as the page appears, or
  /// when a later link asks for it — the review route's. Ignored when it
  /// names another document.
  final DocumentReviewKey? initialReview;

  /// Called once [initialReview] is open, so whoever asked can forget it.
  final VoidCallback? onInitialReviewOpened;

  @override
  ConsumerState<TaskDocumentPage> createState() => _TaskDocumentPageState();
}

class _TaskDocumentPageState extends ConsumerState<TaskDocumentPage> {
  @override
  void initState() {
    super.initState();
    _openInitialReview();
  }

  @override
  void didUpdateWidget(TaskDocumentPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialReview != oldWidget.initialReview) _openInitialReview();
  }

  void _openInitialReview() {
    final asked = widget.initialReview;
    if (asked == null ||
        asked.taskId != widget.taskId ||
        asked.documentId != widget.documentId) {
      return;
    }
    // After the frame: opening it rebuilds this page.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(documentReviewOpenProvider(widget.taskId).notifier).open(asked);
      widget.onInitialReviewOpened?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    final taskId = widget.taskId;
    final documentId = widget.documentId;
    final onClose = widget.onClose;
    final tokens = context.designTokens;
    final messages = context.messages;
    final key = (taskId: taskId, documentId: documentId);
    final document = ref.watch(taskDocumentProvider(key));
    // Null alone is also "not read yet": only a document known to be gone
    // says so, or ends a review.
    final gone = ref.watch(taskDocumentGoneProvider(key));
    final version = ref.watch(taskDocumentCurrentVersionProvider(key)).value;
    final review = ref.read(documentReviewOpenProvider(taskId).notifier);
    final open = ref.watch(documentReviewOpenProvider(taskId));
    final reviewing = open?.documentId == documentId ? open : null;
    // A review whose document is gone is over: the page says so, and the
    // panes that stepped aside for the review come back.
    final over = reviewing != null && gone;
    if (over) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (ref.read(documentReviewOpenProvider(taskId)) == reviewing) {
          review.close();
        }
      });
    }

    void close() {
      if (onClose != null) {
        onClose();
      } else {
        Navigator.of(context).maybePop();
      }
    }

    Future<void> delete() async {
      final confirmed = await showConfirmationModal(
        context: context,
        title: messages.taskDocumentsDeleteTitle,
        message: messages.taskDocumentsDeleteMessage,
        confirmLabel: messages.deleteButton,
      );
      if (!confirmed) return;
      await ref.read(taskDocumentRepositoryProvider).delete(documentId);
      if (context.mounted) close();
    }

    final showingReview = reviewing != null && document != null;

    // While reviewing, back — the arrow, the system back, the iOS swipe —
    // closes the review onto the text instead of leaving the document.
    return PopScope<void>(
      canPop: !showingReview,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && showingReview) review.close();
      },
      child: Scaffold(
        // The task's chat docks beside the document, so a revision can be
        // asked for while reading; it is the task's own discussion, the one
        // its page opens.
        body: QueryCompanion(
          scope: QueryScope(kind: QueryScopeKind.task, id: taskId),
          entryViewBuilder: (entryId) =>
              EntryDetailsPage(itemId: entryId, showBackButton: false),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Toolbar(
                  onBack: showingReview ? review.close : onClose,
                  // The actions work on the text, so they stand only over
                  // it: a review, a first load and a deleted document have
                  // the way back alone.
                  actions: showingReview || document == null
                      ? null
                      : ({required compact}) => _DocumentActions(
                          compact: compact,
                          onEdit: () async => showTaskDocumentEditor(
                            context,
                            taskId: taskId,
                            document: document,
                          ),
                          onCopy: version == null
                              ? null
                              : () async => copyTaskDocumentMarkdown(
                                  context,
                                  version.data.markdown,
                                ),
                          onHistory: version == null
                              ? null
                              : () async =>
                                    showTaskDocumentHistory(context, key),
                          onDelete: delete,
                        ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : MotionDurations.short4,
                    switchInCurve: MotionCurves.standard,
                    switchOutCurve: MotionCurves.standard,
                    child: showingReview
                        ? DocumentReviewView(
                            key: ValueKey(reviewing),
                            reviewKey: reviewing,
                            title: document.data.title,
                            onClose: review.close,
                          )
                        : document == null
                        // Still loading: nothing, as on any first load.
                        ? (!gone
                              ? const SizedBox.shrink()
                              : Center(
                                  child: Text(
                                    messages.taskDocumentsGone,
                                    style: tokens
                                        .typography
                                        .styles
                                        .body
                                        .bodyMedium
                                        .copyWith(
                                          color:
                                              tokens.colors.text.mediumEmphasis,
                                        ),
                                  ),
                                ))
                        : _DocumentBody(
                            document: document,
                            version: version,
                            // Only for the agent's version: the user knows
                            // what their own edit or restore changed.
                            review:
                                version == null ||
                                    version.data.author !=
                                        TaskDocumentAuthor.agent ||
                                    version.id != document.data.current?.id
                                ? null
                                : (
                                    taskId: taskId,
                                    documentId: documentId,
                                    versionId: version.id,
                                  ),
                            onReview: review.open,
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The page's one bar: the way back on the pane's leading edge, and the
/// document's actions on the trailing edge of the reading measure, over the
/// text they work on — so on a wide pane they stay with the document
/// instead of drifting to the window's far corner.
class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.onBack, required this.actions});

  /// Null leaves back to [BackWidget]'s own default.
  final VoidCallback? onBack;

  /// Builds the actions for a bar that is `compact` — narrower than
  /// [kPageHeaderFoldWidth] — or not; null while there is no text to act on.
  final Widget Function({required bool compact})? actions;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final actions = this.actions;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacing.step2),
      // Measured, never the window: on desktop the page is a pane beside
      // the task list, and a dragged divider narrows it under a wide window.
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          alignment: Alignment.centerLeft,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: tokens.spacing.step2),
              child: BackWidget(onPressed: onBack),
            ),
            if (actions != null)
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: tokens.spacing.step5,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: kProseMeasureWidth,
                    ),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: actions(
                        compact: constraints.maxWidth < kPageHeaderFoldWidth,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// What can be done with the document: Copy and History, quiet; Edit, the
/// page's one filled button; and Delete last, neutral at rest — the
/// confirmation it opens carries the warning. On a [compact] bar Copy and
/// History drop their labels to icons, so the bar stays one row beside the
/// back arrow.
class _DocumentActions extends StatelessWidget {
  const _DocumentActions({
    required this.compact,
    required this.onEdit,
    required this.onCopy,
    required this.onHistory,
    required this.onDelete,
  });

  /// The bar is narrower than [kPageHeaderFoldWidth].
  final bool compact;
  final VoidCallback onEdit;

  /// Null until there is text to copy.
  final VoidCallback? onCopy;

  /// Null until there is a version to look back on.
  final VoidCallback? onHistory;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (compact) ...[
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
            key: TaskDocumentPageKeys.copy,
            label: messages.taskDocumentsCopyAction,
            leadingIcon: LottiIcons.copy,
            variant: DesignSystemButtonVariant.tertiary,
            onPressed: onCopy,
          ),
          DesignSystemButton(
            key: TaskDocumentPageKeys.history,
            label: messages.taskDocumentsHistory,
            leadingIcon: LottiIcons.restore,
            variant: DesignSystemButtonVariant.tertiary,
            onPressed: onHistory,
          ),
        ],
        SizedBox(width: tokens.spacing.step2),
        DesignSystemButton(
          key: TaskDocumentPageKeys.edit,
          label: messages.taskDocumentsEditAction,
          leadingIcon: LottiIcons.edit,
          onPressed: onEdit,
        ),
        SizedBox(width: tokens.spacing.step2),
        DesignSystemIconAction(
          key: TaskDocumentPageKeys.delete,
          icon: LottiIcons.delete,
          tooltip: messages.deleteButton,
          onPressed: onDelete,
        ),
      ],
    );
  }
}

class _DocumentBody extends StatelessWidget {
  const _DocumentBody({
    required this.document,
    required this.version,
    required this.review,
    required this.onReview,
  });

  final TaskDocumentEntry document;

  /// The version on show; null before the first one, or while it loads.
  final TaskDocumentVersionEntry? version;

  /// The version on show as a review; null unless the agent wrote it.
  final DocumentReviewKey? review;

  /// Opens what the version on show changed.
  final ValueChanged<DocumentReviewKey> onReview;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final version = this.version;
    final review = this.review;
    final hasText = document.data.current != null;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        tokens.spacing.step5,
        tokens.spacing.step2,
        tokens.spacing.step5,
        tokens.spacing.step7,
      ),
      children: [
        Center(
          child: ConstrainedBox(
            // One measure for header and text, so the title, the rule and
            // the prose share both edges.
            constraints: const BoxConstraints(maxWidth: kProseMeasureWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  document.data.title,
                  style: tokens.typography.styles.heading.heading2.copyWith(
                    color: tokens.colors.text.highEmphasis,
                  ),
                ),
                if (version != null) ...[
                  SizedBox(height: tokens.spacing.step3),
                  // Which version, as the tag History marks it with; then
                  // who wrote it and when.
                  Row(
                    children: [
                      DsPill(
                        key: TaskDocumentPageKeys.version,
                        variant: DsPillVariant.outline,
                        shape: DsPillShape.tag,
                        color: tokens.colors.text.mediumEmphasis,
                        label: messages.taskDocumentsVersion(
                          version.data.number,
                        ),
                      ),
                      SizedBox(width: tokens.spacing.step3),
                      Flexible(
                        child: Text(
                          taskDocumentAuthorLine(
                            messages,
                            version,
                            now: clock.now(),
                          ),
                          key: TaskDocumentPageKeys.provenance,
                          style: tokens.typography.styles.body.bodySmall
                              .copyWith(
                                color: tokens.colors.text.mediumEmphasis,
                              ),
                        ),
                      ),
                    ],
                  ),
                ],
                // The agent wrote this version without asking, so the way to
                // see what it changed comes before the text.
                if (review != null) ...[
                  SizedBox(height: tokens.spacing.step4),
                  SizedBox(
                    width: double.infinity,
                    child: _AgentVersionNotice(
                      review: review,
                      onReview: () => onReview(review),
                    ),
                  ),
                ],
                SizedBox(height: tokens.spacing.step5),
                const DesignSystemDivider(),
                SizedBox(height: tokens.spacing.step5),
                if (!hasText)
                  Text(
                    messages.taskDocumentsNoText,
                    style: tokens.typography.styles.body.bodyMedium.copyWith(
                      color: tokens.colors.text.mediumEmphasis,
                    ),
                  )
                else if (version != null)
                  SizedBox(
                    width: double.infinity,
                    child: AgentMarkdownView(
                      withoutRepeatedTitle(
                        version.data.markdown,
                        document.data.title,
                      ),
                      style: tokens.typography.styles.body.bodyMedium.copyWith(
                        color: tokens.colors.text.highEmphasis,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The version on show is the agent's: a status on the agent's own card
/// surface — violet on its spark alone — with how much the version changed
/// ([ReviewChangeCounts], once the two versions are read) and the button
/// that lays it beside the one before it. One slim strip, quiet beside Edit,
/// which stays the page's one filled button: nothing here waits for a
/// decision.
class _AgentVersionNotice extends ConsumerWidget {
  const _AgentVersionNotice({required this.review, required this.onReview});

  final DocumentReviewKey review;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final ai = tokens.colors.aiCard;
    // Read with `.value` underneath: the counts stay while anything reloads.
    final stats = ref.watch(documentReviewProvider(review))?.snapshot.stats;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ai.background,
        border: Border.all(color: ai.border),
        borderRadius: BorderRadius.circular(tokens.radii.m),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.spacing.cardPadding,
          vertical: tokens.spacing.step3,
        ),
        child: Wrap(
          spacing: tokens.spacing.step4,
          runSpacing: tokens.spacing.step3,
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LottiIcons.aiSpark, size: IconSizes.m, color: ai.accent),
                SizedBox(width: tokens.spacing.step3),
                Flexible(
                  child: Text(
                    messages.documentReviewAgentWrote,
                    style: tokens.typography.styles.body.bodySmall.copyWith(
                      color: tokens.colors.text.highEmphasis,
                    ),
                  ),
                ),
              ],
            ),
            // Their own run: where the strip is too narrow for both, the
            // button drops under the counts rather than off the edge.
            Wrap(
              spacing: tokens.spacing.step4,
              runSpacing: tokens.spacing.step3,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (stats != null) ReviewChangeCounts(stats: stats),
                DesignSystemButton(
                  key: TaskDocumentPageKeys.review,
                  label: messages.documentReviewOpen,
                  variant: DesignSystemButtonVariant.secondary,
                  onPressed: onReview,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
