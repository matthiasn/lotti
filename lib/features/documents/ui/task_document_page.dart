import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/agents/query/query_chat_controller.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/agents/ui/query/query_companion.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/typography_helpers.dart';
import 'package:lotti/features/documents/logic/document_lines.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/state/document_editing.dart';
import 'package:lotti/features/documents/state/document_review_providers.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_copy.dart';
import 'package:lotti/features/documents/ui/task_document_history.dart';
import 'package:lotti/features/documents/ui/widgets/document_ask_bar.dart';
import 'package:lotti/features/documents/ui/widgets/document_edit_view.dart';
import 'package:lotti/features/documents/ui/widgets/document_lines_view.dart';
import 'package:lotti/features/documents/ui/widgets/document_review_view.dart';
import 'package:lotti/features/documents/ui/widgets/document_toolbar.dart';
import 'package:lotti/features/documents/ui/widgets/task_document_byline.dart';
import 'package:lotti/features/journal/ui/pages/entry_details_page.dart';
import 'package:lotti/features/tts/engine/speech_text.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/features/tts/ui/playback_failure_toast.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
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
  static const chat = Key('task-document-page-chat');
  static const menu = Key('task-document-page-menu');
  static const copyText = Key('task-document-page-copy-text');
  static const copyMarkdown = Key('task-document-page-copy-markdown');
  static const readAloud = Key('task-document-page-read-aloud');
  static const byline = Key('task-document-page-byline');
  static const change = Key('task-document-page-change');
  static const undoChange = Key('task-document-page-undo-change');
  static const dismissChange = Key('task-document-page-dismiss-change');
}

/// One document of a task, to be read, talked about and changed where it stands:
/// a bar with the way back and what can be done with it ([DocumentActions]),
/// the title, who it is from ([TaskDocumentByline], which opens its versions),
/// and the text, line by line ([DocumentLinesView]).
///
/// Under it one field asks for a change ([DocumentAskBar]), of the whole text or
/// of the line that was tapped. Whatever changes the text while the page is
/// open — a model, the user, another device — is marked in it, with what it did
/// and Undo above that field, until the user leaves or asks for the next change
/// ([documentChangeShownProvider]). Edit puts the cursor into the page itself
/// ([DocumentEditView]).
///
/// What is asked here goes to the document's chat, which docks beside the page
/// or slides over it ([QueryCompanion]). While it stands beside, it is the one
/// place to ask.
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
  /// What the user is asking for, kept while the field steps aside for the chat.
  final _words = TextEditingController();

  /// On the first line a change touched, to bring it into view.
  final GlobalKey _changed = GlobalKey();

  /// The line the user pointed at.
  DocumentLine? _picked;

  /// The change the page has scrolled to.
  String? _scrolledTo;
  late final DocumentChangeShownController _shownChange;
  late final DocumentEditingController _editing;

  TaskDocumentKey get _key => (
    taskId: widget.taskId,
    documentId: widget.documentId,
  );

  @override
  void initState() {
    super.initState();
    // Read as it opens: on the way out it is too late to.
    _shownChange = ref.read(documentChangeShownProvider.notifier);
    _editing = ref.read(documentEditingProvider.notifier);
    _openInitialReview();
  }

  @override
  void dispose() {
    _words.dispose();
    _leaveChange(widget.documentId);
    super.dispose();
  }

  /// The marks are of what just happened: gone once the user has moved on.
  void _leaveChange(String documentId) {
    final shown = _shownChange;
    Future.microtask(() {
      if (shown.isOf(documentId)) shown.clear();
    });
  }

  /// Marks what [version] changed, unless it went back to an earlier one.
  void _follow(
    TaskDocumentVersionEntry? before,
    TaskDocumentVersionEntry? version,
  ) {
    if (before == null || version == null || before.id == version.id) return;
    setState(() => _picked = null);
    if (version.data.restoredFromVersionId != null ||
        version.data.baseVersionId == null) {
      _shownChange.clear();
    } else {
      _shownChange.show((
        taskId: widget.taskId,
        documentId: widget.documentId,
        versionId: version.id,
      ));
    }
  }

  Future<void> _undo(TaskDocumentVersionEntry version) async {
    final messages = context.messages;
    final result = await ref
        .read(taskDocumentRepositoryProvider)
        .restore(
          versionId: version.data.baseVersionId!,
          baseVersionId: version.id,
        );
    if (!mounted || result.status == TaskDocumentWriteStatus.written) return;
    context.showToast(
      tone: DesignSystemToastTone.error,
      title: result.status == TaskDocumentWriteStatus.stale
          ? messages.documentChangeUndoFailed
          : messages.saveFailedRetry,
    );
  }

  /// Puts [words] that led to nothing back in the field of [documentId], before
  /// whatever was typed since.
  void _giveBack(String documentId, String words) {
    if (!mounted || widget.documentId != documentId) return;
    final now = _words.text;
    _words.text = now.isEmpty ? words : '$words\n$now';
  }

  /// Opens the document's chat, saying [message] there if there is one.
  Future<void> _openChat(
    QueryChatKey chatKey,
    String title, {
    String? message,
  }) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final chat = container.read(queryChatControllerProvider(chatKey).notifier);
    final id = await chat.aboutDocument(widget.documentId, title: title);
    if (id == null || !mounted) return;
    container.read(queryPaneOpenProvider(chatKey.scope).notifier).open = true;
    if (message != null) await chat.send(id, text: message);
  }

  @override
  void didUpdateWidget(TaskDocumentPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialReview != oldWidget.initialReview) _openInitialReview();
    if (widget.documentId != oldWidget.documentId) {
      _leaveChange(oldWidget.documentId);
      _words.clear();
      _picked = null;
    }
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
    final key = _key;
    final document = ref.watch(taskDocumentProvider(key));
    // Null alone is also "not read yet": only a document known to be gone
    // says so, or ends a review.
    final gone = ref.watch(taskDocumentGoneProvider(key));
    final version = ref.watch(taskDocumentCurrentVersionProvider(key)).value;
    ref.listen(
      taskDocumentCurrentVersionProvider(key),
      (before, now) => _follow(before?.value, now.value),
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
    final editing = ref.watch(documentEditingProvider);
    if (document != null && !showingReview && editing?.document == key) {
      return Scaffold(
        body: SafeArea(
          child: DocumentEditView(
            key: ValueKey(key),
            document: document,
            editing: editing!,
            onLeft: close,
          ),
        ),
      );
    }

    final agentId = ref.watch(queryChatEnabledProvider)
        ? ref.watch(queryChatTargetProvider(chat)).value?.agent?.id
        : null;
    final chatKey = agentId == null ? null : (agentId: agentId, scope: chat);
    // Beside the page the chat is where one asks; over it, nobody sees this.
    final isChatBeside =
        ref.watch(queryPaneOpenProvider(chat)) && isDesktopLayout(context);
    // A chat takes one thing at a time, and which one is this document's is not
    // known before it is opened.
    final isAnswering =
        chatKey != null &&
        ref.watch(
          queryChatControllerProvider(chatKey).select(
            (session) => session.chats.values.any(
              (chat) => chat.status == QueryTurnStatus.running,
            ),
          ),
        );
    final shown = ref.watch(documentChangeShownProvider);
    final versions = ref.watch(taskDocumentVersionsProvider(key)).value;
    final change =
        version != null &&
            shown?.documentId == documentId &&
            shown?.versionId == version.id
        ? version
        : null;
    final base = change == null
        ? null
        : versions
              ?.where((it) => it.id == change.data.baseVersionId)
              .firstOrNull;
    final lines = version == null || document == null
        ? const <DocumentLine>[]
        : documentLines(
            withoutRepeatedTitle(version.data.markdown, document.data.title),
            base: base == null
                ? null
                : withoutRepeatedTitle(
                    base.data.markdown,
                    base.data.title ?? document.data.title,
                  ),
          );
    if (base != null && _scrolledTo != change!.id) {
      _scrolledTo = change.id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final at = _changed.currentContext;
        if (at == null || !at.mounted) return;
        Scrollable.ensureVisible(
          at,
          alignment: 0.3,
          duration: MediaQuery.disableAnimationsOf(at)
              ? Duration.zero
              : MotionDurations.medium2,
        );
      });
    }
    final sourceId = 'task-document:$documentId';
    final voice = SummaryReadAloudButton.taskVoice(
      ref,
      context,
      agentId: agentId,
      taskId: taskId,
    );
    final canSpeak = SummaryReadAloudButton.canSpeak(ref, voice);
    listenForPlaybackFailure(ref, context, sourceId);
    final isSpeaking = ref.watch(
      ttsPlaybackControllerProvider.select(
        (state) => state.sourceId == sourceId && state.isBusy,
      ),
    );
    // Nothing can be done with a line while the chat beside it is what one asks.
    final picked = !isChatBeside && lines.contains(_picked) ? _picked : null;

    void edit({DocumentLine? line}) {
      _shownChange.clear();
      setState(() => _picked = null);
      _editing.open(key, line: line);
    }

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
                      : ({required compact}) => Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // While it reads, the way to stop it.
                            if (isSpeaking && version != null)
                              SummaryReadAloudButton(
                                sourceId: sourceId,
                                text: version.data.markdown,
                                cloudRoute: voice,
                              ),
                            DocumentActions(
                              compact: compact,
                              onChat: chatKey == null || isChatBeside
                                  ? null
                                  : () => _openChat(
                                      chatKey,
                                      document.data.title,
                                    ),
                              // The picked line has its own.
                              onEdit: picked != null ? null : edit,
                              onCopy: version == null
                                  ? null
                                  : () async => copyTaskDocumentMarkdown(
                                      context,
                                      version.data.markdown,
                                    ),
                              onCopyText: version == null
                                  ? null
                                  : () async => copyTaskDocumentMarkdown(
                                      context,
                                      withoutMarkdown(
                                        withoutOpenQuestionMarks(
                                          version.data.markdown,
                                        ),
                                      ),
                                      said: messages.queryCopied,
                                    ),
                              onReadAloud: version == null || !canSpeak
                                  ? null
                                  : () => speakMarkdown(
                                      context,
                                      ref.read(
                                        ttsPlaybackControllerProvider.notifier,
                                      ),
                                      sourceId: sourceId,
                                      text: withoutOpenQuestionMarks(
                                        version.data.markdown,
                                      ),
                                      cloudRoute: voice,
                                    ),
                              onHistory: version == null
                                  ? null
                                  : () async =>
                                        showTaskDocumentHistory(context, key),
                              onDelete: delete,
                            ),
                          ],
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
                            documentKey: key,
                            document: document,
                            hasText: version != null,
                            lines: lines,
                            picked: picked,
                            changedKey: _changed,
                            onPick: chatKey == null || isChatBeside
                                ? null
                                : (line) => setState(
                                    () =>
                                        _picked = line == picked ? null : line,
                                  ),
                            canDecide: !isAnswering,
                            onDecide: chatKey == null
                                ? null
                                : (line) => _openChat(
                                    chatKey,
                                    document.data.title,
                                    message:
                                        '“${line.words}”\n'
                                        '${messages.documentDecideMessage}',
                                  ),
                          ),
                  ),
                ),
                if (document != null && !showingReview)
                  _bottom(
                    document,
                    // The chat beside it says the same of its own changes.
                    change:
                        base == null ||
                            isChatBeside &&
                                change!.data.author == TaskDocumentAuthor.agent
                        ? null
                        : change,
                    changedLines: lines.where((line) => line.isChanged).length,
                    chatKey: isChatBeside || version == null ? null : chatKey,
                    picked: picked,
                    onEditLine: (line) => edit(line: line),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// What changed last, with the way back, over the field that asks for the next
  /// change.
  Widget _bottom(
    TaskDocumentEntry document, {
    required TaskDocumentVersionEntry? change,
    required int changedLines,
    required QueryChatKey? chatKey,
    required DocumentLine? picked,
    required ValueChanged<DocumentLine> onEditLine,
  }) {
    if (change == null && chatKey == null) return const SizedBox.shrink();
    final tokens = context.designTokens;
    final messages = context.messages;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.spacing.step4,
        tokens.spacing.step2,
        tokens.spacing.step4,
        tokens.spacing.step4,
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kProseMeasureWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (change != null)
                Semantics(
                  liveRegion: true,
                  child: Container(
                    margin: EdgeInsets.only(bottom: tokens.spacing.step3),
                    padding: EdgeInsetsDirectional.fromSTEB(
                      tokens.spacing.step4,
                      tokens.spacing.step2,
                      tokens.spacing.step2,
                      tokens.spacing.step2,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.colors.surface.enabled,
                      borderRadius: BorderRadius.circular(tokens.radii.m),
                    ),
                    child: Row(
                      key: TaskDocumentPageKeys.change,
                      children: [
                        Expanded(
                          child: Text(
                            change.data.author == TaskDocumentAuthor.agent
                                ? taskDocumentChangeSummary(change) ??
                                      messages
                                          .documentHistoryParagraphsRewritten(
                                            changedLines,
                                          )
                                : change.data.title != null
                                ? messages.documentVersionYouRenamed
                                : messages.documentVersionYouChanged(
                                    changedLines,
                                  ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: tokens.typography.styles.body.bodySmall
                                .copyWith(
                                  color: tokens.colors.text.highEmphasis,
                                ),
                          ),
                        ),
                        SizedBox(width: tokens.spacing.step2),
                        DesignSystemButton(
                          key: TaskDocumentPageKeys.undoChange,
                          label: messages.designSystemUndoLabel,
                          variant: DesignSystemButtonVariant.quiet,
                          onPressed: () => _undo(change),
                        ),
                        // It is saved already: this takes the marks away.
                        DesignSystemIconAction(
                          key: TaskDocumentPageKeys.dismissChange,
                          icon: LottiIcons.close,
                          tooltip: messages.documentChangeHide,
                          onPressed: _shownChange.clear,
                        ),
                      ],
                    ),
                  ),
                ),
              if (chatKey != null)
                DocumentAskBar(
                  key: ValueKey(document.id),
                  chatKey: chatKey,
                  document: _key,
                  title: document.data.title,
                  words: _words,
                  picked: picked,
                  onLetGo: () => setState(() => _picked = null),
                  onEditLine: onEditLine,
                  onAsked: () {
                    _shownChange.clear();
                    setState(() => _picked = null);
                  },
                  onNotAsked: (words) => _giveBack(document.id, words),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DocumentBody extends StatelessWidget {
  const new({
    required this.documentKey,
    required this.document,
    required this.hasText,
    required this.lines,
    required this.picked,
    required this.changedKey,
    required this.onPick,
    required this.onDecide,
    required this.canDecide,
  });

  final TaskDocumentKey documentKey;
  final TaskDocumentEntry document;

  /// Whether the version on show has been read.
  final bool hasText;
  final List<DocumentLine> lines;
  final DocumentLine? picked;
  final Key changedKey;
  final ValueChanged<DocumentLine>? onPick;
  final ValueChanged<DocumentLine>? onDecide;
  final bool canDecide;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final current = document.data.current;
    // A line's own padding sets its highlight off; the words stay on the edge
    // the title stands on.
    final lineInset = tokens.spacing.step3;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        tokens.spacing.step5 - lineInset,
        tokens.spacing.step2,
        tokens.spacing.step5 - lineInset,
        tokens.spacing.step7,
      ),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: kProseMeasureWidth + 2 * lineInset,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: lineInset),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        document.data.title,
                        style: detailPageTitleStyle(tokens),
                      ),
                      if (current != null) ...[
                        SizedBox(height: tokens.spacing.step2),
                        TaskDocumentByline(
                          key: TaskDocumentPageKeys.byline,
                          documentKey: documentKey,
                          current: current,
                          onTap: () =>
                              showTaskDocumentHistory(context, documentKey),
                        ),
                      ],
                      if (current == null) ...[
                        SizedBox(height: tokens.spacing.step5),
                        Text(
                          context.messages.taskDocumentsNoText,
                          style: tokens.typography.styles.body.bodySmall
                              .copyWith(
                                color: tokens.colors.text.mediumEmphasis,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(height: tokens.spacing.step3),
                if (hasText)
                  DocumentLinesView(
                    lines: lines,
                    picked: picked,
                    changedKey: changedKey,
                    onPick: onPick,
                    onDecide: onDecide,
                    canDecide: canDecide,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
