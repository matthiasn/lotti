import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/agents/ui/query/query_companion.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/state/document_review_providers.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_copy.dart';
import 'package:lotti/features/documents/ui/task_document_editor.dart';
import 'package:lotti/features/documents/ui/task_document_history.dart';
import 'package:lotti/features/documents/ui/widgets/document_review_view.dart';
import 'package:lotti/features/documents/ui/widgets/task_document_read_aloud.dart';
import 'package:lotti/features/documents/ui/widgets/task_document_version_line.dart';
import 'package:lotti/features/journal/ui/pages/entry_details_page.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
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
  static const closeReview = Key('task-document-page-close-review');
  static const notice = Key('task-document-page-notice');
  static const noticeSummary = Key('task-document-page-notice-summary');
  static const noticeCounts = Key('task-document-page-notice-counts');
  static const review = Key('task-document-page-review');
}

/// One document of a task, for reading (ADR 0167): one bar with the way
/// back and the document's actions — Delete, Copy, History and Edit — then
/// its title, the version on show ([TaskDocumentVersionLine]), and its text
/// rendered at the prose measure. In the header stands the way to hear the
/// text, with the companion who reads it in small ([TaskDocumentReadAloud]),
/// where read aloud is on; while it is read the bar carries the way to stop
/// ([TaskDocumentReadingStop]), and the read ends when the page is left,
/// the document deleted or edited, or another version takes its place. It
/// offers no Ask of its own: it sits
/// inside the task's chat companion ([QueryCompanion]), so a chat opened on
/// the task page stays beside the document.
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
  // Held from the start: the page's end is too late to ask for it.
  late final TtsPlaybackController _voice;

  @override
  void initState() {
    super.initState();
    _voice = ref.read(ttsPlaybackControllerProvider.notifier);
    _openInitialReview();
  }

  @override
  void dispose() {
    // This document's read can only be stopped from its page — the control
    // by the title, the one in the bar, her stage pushed over it — so
    // leaving the page ends the read: after the frame, like every write to
    // the voice from a page on its way out.
    final sourceId = taskDocumentSpeechSourceId(widget.documentId);
    Future.microtask(() => _voice.stop(sourceId: sourceId)).ignore();
    super.dispose();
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
    final speechSourceId = taskDocumentSpeechSourceId(documentId);
    // The words being read are a version's: once the page shows another —
    // an edit saved, a restore, the agent's next one — they are no longer
    // the document's, and the read ends.
    ref.listen(
      taskDocumentCurrentVersionProvider(key).select((v) => v.value?.id),
      (was, now) {
        if (was != null && was != now) _voice.stop(sourceId: speechSourceId);
      },
    );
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
      // Read while the page is surely mounted: the stop below can outlast
      // it.
      final repository = ref.read(taskDocumentRepositoryProvider);
      // A deleted document is not read on.
      await _voice.stop(sourceId: speechSourceId);
      await repository.delete(documentId);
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
                  // On the edge of what is under it: the review's wider
                  // column, or the reading measure.
                  measure: showingReview
                      ? kDetailContentMaxWidth
                      : kProseMeasureWidth,
                  // The actions work on the text, so they stand only over
                  // it; a review has its one way out there instead, and a
                  // first load and a deleted document the way back alone.
                  // Either is led by the way to stop this document's read
                  // while it is read: the bar stays put over a scrolled
                  // text and over a review, where the control by the title
                  // is out of sight.
                  actions: showingReview
                      ? ({required compact}) => Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TaskDocumentReadingStop(
                              documentId: documentId,
                              compact: compact,
                            ),
                            DesignSystemButton(
                              key: TaskDocumentPageKeys.closeReview,
                              label: messages.documentReviewClose,
                              variant: DesignSystemButtonVariant.tertiary,
                              onPressed: review.close,
                            ),
                          ],
                        )
                      : document == null
                      ? null
                      : ({required compact}) => _DocumentActions(
                          compact: compact,
                          documentId: documentId,
                          // The editor covers the page and its way to
                          // stop, and rewrites the words being read.
                          onEdit: () async {
                            await _voice.stop(sourceId: speechSourceId);
                            if (!context.mounted) return;
                            await showTaskDocumentEditor(
                              context,
                              taskId: taskId,
                              document: document,
                            );
                          },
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
                            taskId: taskId,
                            document: document,
                            version: version,
                            // Only for the agent's version: the user knows
                            // what their own edit or restore changed. Of
                            // the version on screen, not the document's
                            // head: while a newer one loads, this one's
                            // text stays, and so does what is said of it.
                            review:
                                version == null ||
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

/// The page's one bar: the way back on the pane's leading edge, and the
/// document's actions — or a review's way out — on the trailing edge of
/// the column under it ([measure]), over what they work on, so on a wide
/// pane they stay with the document instead of drifting to the window's
/// far corner. The actions keep to the lane beside the way back at every
/// width and text size: they fold to icons where the bar is narrow, and are
/// scaled to fit where even that is too wide.
class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.onBack,
    required this.measure,
    required this.actions,
  });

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
          final trailing = math.max(
            tokens.spacing.step5,
            (width - measure) / 2,
          );
          return Row(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: tokens.spacing.step2),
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
/// one row beside the back arrow. While the document is read aloud the row
/// is led by the way to stop it ([TaskDocumentReadingStop]).
class _DocumentActions extends StatelessWidget {
  const _DocumentActions({
    required this.compact,
    required this.documentId,
    required this.onEdit,
    required this.onCopy,
    required this.onHistory,
    required this.onDelete,
  });

  /// The bar is narrower than [kPageHeaderFoldWidth] at the text size in
  /// use.
  final bool compact;

  /// The document, whose read the row's leading control stops.
  final String documentId;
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
        TaskDocumentReadingStop(documentId: documentId, compact: compact),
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
          onPressed: onEdit,
        ),
      ],
    );
  }
}

class _DocumentBody extends StatelessWidget {
  const _DocumentBody({
    required this.taskId,
    required this.document,
    required this.version,
    required this.review,
    required this.onReview,
  });

  final String taskId;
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
        tokens.spacing.step3,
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
                _DocumentHeader(
                  title: document.data.title,
                  version: version,
                  readAloud: version == null || !hasText
                      ? null
                      : ({required labelled}) => TaskDocumentReadAloud(
                          taskId: taskId,
                          documentId: document.id,
                          title: document.data.title,
                          markdown: version.data.markdown,
                          labelled: labelled,
                        ),
                ),
                // The agent wrote this version without asking, so the way to
                // see what it changed comes before the text.
                if (review != null) ...[
                  SizedBox(height: tokens.spacing.step4),
                  SizedBox(
                    width: double.infinity,
                    child: _AgentVersionNotice(
                      version: version!,
                      review: review,
                      onReview: () => onReview(review),
                    ),
                  ),
                ],
                // Air, not a rule: the notice's own edge and the text's first
                // heading already draw their lines.
                SizedBox(height: tokens.spacing.step6),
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

/// The document's title and the version on show, with the way to hear the
/// text ([readAloud]) on the trailing edge — placed by the room the header
/// has, at the text size in use, as the bar above folds
/// ([kPageHeaderFoldWidth]):
///
/// - **wide**, it stands beside the title, in words too (`labelled`),
///   centred on the title's first line, and the version line keeps the
///   whole width under them;
/// - **narrow**, the title keeps the whole width — a heading is not set in
///   two thirds of a phone — and it stands beside the version line,
///   centred on it, without words, as the bar's actions are icons there;
///   past [TextScales.large] the version line keeps the whole width as
///   well, and it takes a row of its own under it, on the trailing edge,
///   in words again.
class _DocumentHeader extends StatelessWidget {
  const _DocumentHeader({
    required this.title,
    required this.version,
    required this.readAloud,
  });

  final String title;

  /// The version on show; null before the first one, or while it loads.
  final TaskDocumentVersionEntry? version;

  /// Builds the way to hear the text; null while there is none to hear.
  final Widget Function({required bool labelled})? readAloud;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final version = this.version;
    final readAloud = this.readAloud;
    final titleStyle = tokens.typography.styles.heading.heading2.copyWith(
      color: tokens.colors.text.highEmphasis,
    );
    final heading = Text(title, style: titleStyle);
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScaler = MediaQuery.textScalerOf(context);
        final compact =
            constraints.maxWidth / textScaler.scale(1) < kPageHeaderFoldWidth;
        if (compact) {
          // At a large text size the version line needs the whole width
          // too: the pair takes a row of its own under it.
          final large = textScaler.scale(1) > TextScales.large;
          // In words where it has a row of its own: it has the room, and
          // larger text is where the words help most.
          final pair = readAloud?.call(labelled: large);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              heading,
              if (version != null) ...[
                SizedBox(height: tokens.spacing.step3),
                if (large) ...[
                  TaskDocumentVersionLine(version: version),
                  if (pair != null) ...[
                    SizedBox(height: tokens.spacing.step2),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: pair,
                    ),
                  ],
                ] else
                  Row(
                    children: [
                      Expanded(
                        child: TaskDocumentVersionLine(version: version),
                      ),
                      // It leads with its own gap from the line.
                      ?pair,
                    ],
                  ),
              ],
            ],
          );
        }
        // Level with the title means centred on its first line, whichever
        // of the two is the taller at this text size.
        final line =
            textScaler.scale(titleStyle.fontSize!) * (titleStyle.height ?? 1);
        final lead = (line - TapTargets.compact) / 2;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: math.max(0, -lead)),
                    child: heading,
                  ),
                ),
                if (readAloud != null)
                  Padding(
                    padding: EdgeInsets.only(top: math.max(0, lead)),
                    child: readAloud(labelled: true),
                  ),
              ],
            ),
            if (version != null) ...[
              SizedBox(height: tokens.spacing.step3),
              TaskDocumentVersionLine(version: version),
            ],
          ],
        );
      },
    );
  }
}

/// The version on show is the agent's: one card on the agent's own
/// surface — violet on its spark alone — that says what the version did, in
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
  const _AgentVersionNotice({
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
    final radius = BorderRadius.circular(tokens.radii.m);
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
      style: tokens.typography.styles.body.bodyMedium.copyWith(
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
            style: tokens.typography.styles.body.bodySmall.copyWith(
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
      color: ai.background,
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
