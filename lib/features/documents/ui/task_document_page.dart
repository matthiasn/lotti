import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/ui/query/query_companion.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/ds_surface_elevation.dart';
import 'package:lotti/features/design_system/theme/typography_helpers.dart';
import 'package:lotti/features/documents/state/document_review_providers.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_copy.dart';
import 'package:lotti/features/documents/ui/task_document_editor.dart';
import 'package:lotti/features/documents/ui/task_document_history.dart';
import 'package:lotti/features/documents/ui/task_document_labels.dart';
import 'package:lotti/features/documents/ui/widgets/document_review_view.dart';
import 'package:lotti/features/documents/ui/widgets/document_toolbar.dart';
import 'package:lotti/features/documents/ui/widgets/task_document_version_line.dart';
import 'package:lotti/features/journal/ui/pages/entry_details_page.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:lotti/widgets/markdown/markdown_title.dart';
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:material_ui/material_ui.dart';

/// Keys the tests find the page's controls by.
abstract final class TaskDocumentPageKeys {
  static const close = Key('task-document-page-close');
  static const edit = Key('task-document-page-edit');
  static const copy = Key('task-document-page-copy');
  static const history = Key('task-document-page-history');
  static const delete = Key('task-document-page-delete');
  static const closeReview = Key('task-document-page-close-review');
  static const notice = Key('task-document-page-notice');
  static const oneLiner = Key('task-document-page-one-liner');
  static const noticeSummary = Key('task-document-page-notice-summary');
  static const noticeCounts = Key('task-document-page-notice-counts');
  static const review = Key('task-document-page-review');
}

/// One document of a task, for reading (ADR 0167): one bar with the way
/// back and the document's actions — Delete, Copy, History and Edit — then a
/// header set as a task's is (title, one-liner, the version on show as a
/// [TaskDocumentVersionLine]), and its text on a section card, set as a text
/// entry in the task's timeline is. It offers no Ask of its own: it sits
/// inside the task's chat companion ([QueryCompanion]), so a chat opened on
/// the task page stays beside the document.
///
/// The agent writes its versions without asking, so while the version on
/// show is one of its own over an earlier one the page says so, with the way to see what it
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
/// back, as for any page. With [isBesideTask] the task is on screen next to it,
/// and a × takes the back arrow's place ([DocumentToolbar.onClose]).
class TaskDocumentPage extends ConsumerStatefulWidget {
  const new({
    required this.taskId,
    required this.documentId,
    this.onClose,
    this.isBesideTask = false,
    this.initialReview,
    this.onInitialReviewOpened,
    super.key,
  });

  final String taskId;
  final String documentId;
  final VoidCallback? onClose;

  /// Whether the document stands beside its task rather than over it.
  final bool isBesideTask;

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
      final deleted = await ref
          .read(taskDocumentRepositoryProvider)
          .delete(documentId);
      if (!context.mounted) return;
      if (deleted) {
        close();
      } else {
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: messages.journalDeleteFailed,
        );
      }
    }

    final showingReview = reviewing != null && document != null;
    final chat = QueryScope(kind: QueryScopeKind.task, id: taskId);

    // While reviewing, back — the arrow, the system back, the iOS swipe —
    // closes the review onto the text instead of leaving the document. The
    // chat goes first while it is open: it lies over the review, and closes
    // itself.
    return PopScope<void>(
      canPop: !showingReview,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || !showingReview || ref.read(queryPaneOpenProvider(chat))) {
          return;
        }
        review.close();
      },
      child: Scaffold(
        // The task's chat docks beside the document, so a revision can be
        // asked for while reading; it is the task's own discussion, the one
        // its page opens.
        body: QueryCompanion(
          scope: chat,
          entryViewBuilder: (entryId) =>
              EntryDetailsPage(itemId: entryId, showBackButton: false),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DocumentToolbar(
                  onBack: showingReview ? review.close : onClose,
                  onClose: widget.isBesideTask && !showingReview ? close : null,
                  // On the edge of what is under it: the review's wider
                  // column, or the reading measure.
                  measure: showingReview
                      ? kDetailContentMaxWidth
                      : kProseMeasureWidth,
                  // The actions work on the text, so they stand only over
                  // it; a review has its one way out there instead, and a
                  // first load and a deleted document the way back alone.
                  actions: showingReview
                      ? ({required compact}) => DesignSystemButton(
                          key: TaskDocumentPageKeys.closeReview,
                          label: messages.documentReviewClose,
                          variant: DesignSystemButtonVariant.tertiary,
                          onPressed: review.close,
                        )
                      : document == null
                      ? null
                      : ({required compact}) => DocumentActions(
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
                                        .bodySmall
                                        .copyWith(
                                          color:
                                              tokens.colors.text.mediumEmphasis,
                                        ),
                                  ),
                                ))
                        : _DocumentBody(
                            document: document,
                            version: version,
                            oneLiner: watchTaskDocumentOneLiner(
                              ref,
                              key: key,
                              document: document,
                              version: version,
                            ),
                            // Only for an agent's version over an earlier
                            // one: a first version changes nothing, and the
                            // user knows what their own edit changed. Of
                            // the version on screen, not the document's
                            // head: while a newer one loads, this one's
                            // text stays, and so does what is said of it.
                            review:
                                version == null ||
                                    version.data.baseVersionId == null ||
                                    version.data.author !=
                                        TaskDocumentAuthor.agent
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

class _DocumentBody extends StatelessWidget {
  const new({
    required this.document,
    required this.version,
    required this.oneLiner,
    required this.review,
    required this.onReview,
  });

  final TaskDocumentEntry document;

  /// What the text on show is, in a line; null when nothing said so.
  final String? oneLiner;

  /// The version on show; null before the first one, or while it loads.
  final TaskDocumentVersionEntry? version;

  /// The version on show as a review; null unless the agent wrote it over
  /// an earlier one.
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
            // One measure for the header and the cards under it.
            constraints: const BoxConstraints(maxWidth: kProseMeasureWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  document.data.title,
                  style: detailPageTitleStyle(tokens),
                ),
                // What the writing skill said the text is, in the agent's
                // violet, as every AI-written one-liner reads.
                if (oneLiner case final oneLiner?) ...[
                  SizedBox(height: tokens.spacing.step2),
                  Text(
                    oneLiner,
                    key: TaskDocumentPageKeys.oneLiner,
                    style: tokens.typography.styles.body.bodySmall.copyWith(
                      color: tokens.colors.aiCard.accent,
                    ),
                  ),
                ],
                if (version != null) ...[
                  SizedBox(height: tokens.spacing.step3),
                  TaskDocumentVersionLine(version: version),
                ],
                // The agent wrote this version without asking, so the way to
                // see what it changed comes before the text.
                if (review != null) ...[
                  SizedBox(height: tokens.spacing.step5),
                  SizedBox(
                    width: double.infinity,
                    child: _AgentVersionNotice(
                      version: version!,
                      review: review,
                      onReview: () => onReview(review),
                    ),
                  ),
                ],
                SizedBox(height: tokens.spacing.step5),
                if (!hasText || version != null)
                  SizedBox(
                    width: double.infinity,
                    child: DesignSystemSectionCard(
                      child: version == null
                          ? Text(
                              messages.taskDocumentsNoText,
                              style: tokens.typography.styles.body.bodySmall
                                  .copyWith(
                                    color: tokens.colors.text.mediumEmphasis,
                                  ),
                            )
                          : AgentMarkdownView(
                              withoutRepeatedTitle(
                                version.data.markdown,
                                document.data.title,
                              ),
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

/// The version on show is the agent's: one card in the agent cards' fill and
/// violet outline that says what the version did, in
/// the agent's own words where it left a summary ("Corrected the head
/// count…") and as the plain fact where it did not, with how much changed
/// under it as a sentence ("1 added, 0 removed, 2 rewritten"), once the two
/// versions are read — the summary never waits for that: it is the
/// version's own. The whole card opens the review, and "Review changes"
/// names that, its chevron saying it leads somewhere; quiet beside Edit,
/// which stays the page's one filled button — nothing here waits for a
/// decision.
///
/// Measured: where the card holds [kPageHeaderFoldWidth] the button stands
/// beside the words; narrower, the card is two rows — the summary, then
/// the counts with the button on their trailing edge.
class _AgentVersionNotice extends ConsumerWidget {
  const new({
    required this.version,
    required this.review,
    required this.onReview,
  });

  /// The agent's version on show, which carries its own summary.
  final TaskDocumentVersionEntry version;
  final DocumentReviewKey review;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final ai = tokens.colors.aiCard;
    final radius = BorderRadius.circular(tokens.radii.l);
    // Only the counts wait for the two versions to be read and aligned —
    // and stay while anything reloads; the summary is the version's own.
    final stats = ref.watch(documentReviewProvider(review))?.snapshot.stats;
    final spark = Icon(
      LottiIcons.aiSpark,
      size: IconSizes.m,
      color: ai.accent,
    );
    final sparkGap = SizedBox(width: tokens.spacing.step3);
    // The review's header says the same sentence in the same style, so
    // opening the review does not restyle what was just tapped.
    Widget summary({required int maxLines}) => Text(
      taskDocumentChangeSummary(version) ?? messages.documentReviewAgentWrote,
      key: TaskDocumentPageKeys.noticeSummary,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: tokens.typography.styles.body.bodySmall.copyWith(
        color: tokens.colors.text.highEmphasis,
      ),
    );
    final counts = stats == null
        ? null
        : Text(
            messages.documentReviewCounts(
              stats.added,
              stats.removed,
              stats.rewritten,
            ),
            key: TaskDocumentPageKeys.noticeCounts,
            style: tokens.typography.styles.others.caption.copyWith(
              color: tokens.colors.text.mediumEmphasis,
            ),
          );
    final button = DesignSystemButton(
      key: TaskDocumentPageKeys.review,
      label: messages.documentReviewOpen,
      trailingIcon: LottiIcons.chevronRight,
      variant: DesignSystemButtonVariant.tertiary,
      onPressed: onReview,
    );
    return Material(
      color: dsCardSurface(context),
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: ai.border),
      ),
      child: InkWell(
        key: TaskDocumentPageKeys.notice,
        borderRadius: radius,
        onTap: onReview,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spacing.cardPadding,
            vertical: tokens.spacing.step3,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= kPageHeaderFoldWidth) {
                return Row(
                  children: [
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          spark,
                          sparkGap,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                summary(maxLines: 2),
                                if (counts != null) ...[
                                  SizedBox(height: tokens.spacing.step1),
                                  counts,
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: tokens.spacing.step4),
                    button,
                  ],
                );
              }
              // Narrow: the summary, with room for more of it, then the
              // counts and the button. They share a row — unless the text
              // is large, where a shared row squeezes the counts to a word
              // a line, and the button takes a row of its own instead.
              final largeText =
                  MediaQuery.textScalerOf(context).scale(1) > TextScales.large;
              final inset = EdgeInsetsDirectional.only(
                start: IconSizes.m + tokens.spacing.step3,
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      spark,
                      sparkGap,
                      Expanded(child: summary(maxLines: 4)),
                    ],
                  ),
                  if (largeText) ...[
                    if (counts != null) Padding(padding: inset, child: counts),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: button,
                    ),
                  ] else
                    Padding(
                      padding: inset,
                      child: Row(
                        children: [
                          Expanded(child: counts ?? const SizedBox.shrink()),
                          button,
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
