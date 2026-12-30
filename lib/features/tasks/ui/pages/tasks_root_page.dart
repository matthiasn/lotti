import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/ui/query/query_companion.dart';
import 'package:lotti/features/design_system/components/navigation/desktop_detail_empty_state.dart';
import 'package:lotti/features/design_system/components/navigation/resizable_divider.dart';
import 'package:lotti/features/design_system/state/pane_width_controller.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/state/document_review_providers.dart';
import 'package:lotti/features/documents/ui/task_document_navigation.dart';
import 'package:lotti/features/documents/ui/task_document_page.dart';
import 'package:lotti/features/documents/ui/widgets/document_review_view.dart';
import 'package:lotti/features/keyboard/domain/app_command.dart';
import 'package:lotti/features/keyboard/domain/app_command_handler.dart';
import 'package:lotti/features/keyboard/ui/app_command_scope.dart';
import 'package:lotti/features/keyboard/ui/list_detail_focus_traversal.dart';
import 'package:lotti/features/tasks/ui/header/task_meta_column.dart';
import 'package:lotti/features/tasks/ui/pages/task_details_page.dart';
import 'package:lotti/features/tasks/ui/pages/tasks_tab_page.dart';
import 'package:lotti/features/tasks/ui/widgets/task_detail_back_leading.dart';
import 'package:lotti/features/tasks/ui/widgets/task_showcase_palette.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';

/// Responsive entry point for the tasks feature.
///
/// On non-desktop layouts (per `isDesktopLayout`) it shows the full-width
/// [TasksTabPage]. On desktop it renders a resizable split pane: the
/// [TasksTabPage] list on the left (width driven by `paneWidthControllerProvider`
/// and a [ResizableDivider]) and, on the right, the [TaskDetailsPage] for the
/// task at the top of `NavService.desktopTaskDetailStack`, or a
/// [DesktopDetailEmptyState] when nothing is selected. A selected task enables
/// persisted focus mode, which keeps the list mounted offstage and exposes a
/// separate restore action over every detail state.
///
/// In focus mode the freed width buys a third column rather than a wider
/// task: a persistent [TaskMetaColumn] carries the task's metadata beside it,
/// where the pane is at least [kTaskMetaColumnMinHostWidth] wide. Narrower
/// than that, the metadata stays in its fly-out.
///
/// An open document of the task (`NavService.desktopTaskDocument`) takes that
/// place: it stands beside the task ([_TaskWithDocument]), and the list steps
/// aside, its stored setting untouched, only where the three do not fit.
class TasksRootPage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<TasksRootPage> createState() => _TasksRootPageState();
}

class _TasksRootPageState extends ConsumerState<TasksRootPage> {
  final _tasksTabController = TasksTabPageController();
  late final ValueNotifier<({String taskId, String documentId})?>
  _openDocument = ref.read(navServiceProvider).desktopTaskDocument;

  /// The reader asked for the list back while a document beside its task held
  /// the list's width: the document covers the task until it closes or
  /// another one opens.
  bool _listKeptOverDocument = false;

  /// The width the reader dragged the document to; null until they do. For
  /// the session, as the chat's is.
  double? _documentWidth;

  @override
  void initState() {
    super.initState();
    _openDocument.addListener(_onDocumentChanged);
  }

  void _onDocumentChanged() => setState(() => _listKeptOverDocument = false);

  @override
  void dispose() {
    _openDocument.removeListener(_onDocumentChanged);
    _tasksTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!isDesktopLayout(context)) {
      return const TasksTabPage();
    }

    final paneWidths = ref.watch(paneWidthControllerProvider);
    // Scales the flat default proportionally on large windows so the list
    // pane doesn't stay pinned to a laptop-tuned width while the detail
    // pane grows unbounded — see scaledPaneWidth's doc comment. A no-op once
    // the user has dragged the list pane to any other width.
    final resolvedListPane = resolvedPaneWidth(
      storedWidth: paneWidths.listPaneWidth,
      flatDefault: defaultListPaneWidth,
      minValue: minListPaneWidth,
      maxValue: maxListPaneWidth,
      screenWidth: MediaQuery.sizeOf(context).width,
      onDelta: (delta) => ref
          .read(paneWidthControllerProvider.notifier)
          .updateListPaneWidth(delta, allowWhileCollapsed: true),
    );
    final listPaneWidth = resolvedListPane.width;
    final paneController = ref.read(paneWidthControllerProvider.notifier);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: TaskShowcasePalette.page(context),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // The docked day-view column (see `dayViewColumnAllowance` in
          // the app shell) is clamped, never removed, beside an open task
          // — so on a window that cannot host sidebar, column and a
          // desktop-wide split at once, this split is what gives way.
          // While the column is up and the region has dropped below
          // `kDesktopBreakpoint`, an open task takes the whole region
          // instead of squeezing the task's action bar and controls into
          // whatever the list pane leaves over. This forced hide does not
          // touch the persisted collapse flag, so the list comes straight
          // back once the column hides or the window widens.
          final splitStarved =
              !paneWidths.dayViewPanelHidden &&
              constraints.maxWidth < kDesktopBreakpoint;
          return ValueListenableBuilder<List<String>>(
            valueListenable: ref
                .read(navServiceProvider)
                .desktopTaskDetailStack,
            builder: (context, stack, _) {
              final selectedTaskId = stack.isEmpty ? null : stack.last;
              final queryScope = selectedTaskId == null
                  ? null
                  : QueryScope(kind: QueryScopeKind.task, id: selectedTaskId);
              final queryOpen =
                  queryScope != null &&
                  ref.watch(queryPaneOpenProvider(queryScope));
              // A document's side-by-side review on screen: it needs the
              // width of two columns, so the list and the day column step
              // aside for it as they do for chat.
              final reviewShowing =
                  selectedTaskId != null &&
                  ref.watch(documentReviewShowingProvider(selectedTaskId));
              // Temporary fit-driven suppression preserves the user's
              // stored list preference and the mounted browse state.
              final queryNeedsListSpace =
                  queryOpen &&
                  constraints.maxWidth <
                      listPaneWidth +
                          QueryCompanion.minimumDockedWidth(context);
              final reviewNeedsListSpace =
                  reviewShowing &&
                  constraints.maxWidth <
                      listPaneWidth +
                          documentReviewMinPaneWidth(context.designTokens);
              final document =
                  selectedTaskId != null &&
                      _openDocument.value?.taskId == selectedTaskId
                  ? _openDocument.value
                  : null;
              // Chat and a review need the document's own pane whole, so
              // under them it covers the task.
              final documentMayStandBeside =
                  document != null && !queryOpen && !reviewShowing;
              final besideMinWidth = documentBesideTaskMinWidth(context);
              final documentNeedsListSpace =
                  documentMayStandBeside &&
                  !_listKeptOverDocument &&
                  constraints.maxWidth >= besideMinWidth &&
                  constraints.maxWidth <
                      listPaneWidth +
                          ResizableDivider.layoutWidth +
                          besideMinWidth;
              final canHideListPane = selectedTaskId != null;
              final listPaneVisible =
                  !canHideListPane ||
                  (!paneWidths.listPaneCollapsed &&
                      !(splitStarved && !queryOpen && !reviewShowing) &&
                      !queryNeedsListSpace &&
                      !reviewNeedsListSpace &&
                      !documentNeedsListSpace);
              final detailChild = selectedTaskId != null
                  ? _TaskWithDocument(
                      key: ValueKey(selectedTaskId),
                      taskId: selectedTaskId,
                      document: document,
                      mayStandBeside: documentMayStandBeside,
                      documentWidth: _documentWidth,
                      onDocumentWidthChanged: (width) =>
                          setState(() => _documentWidth = width),
                    )
                  : DesktopDetailEmptyState(
                      key: const ValueKey<String>(
                        'tasks-root-empty-detail',
                      ),
                      message: context.messages.desktopEmptyStateSelectTask,
                    );

              void setListVisible({required bool visible}) {
                if (visible) {
                  if (queryNeedsListSpace) {
                    ref
                            .read(
                              queryPaneOpenProvider(queryScope).notifier,
                            )
                            .open =
                        false;
                  }
                  // Likewise a review holding the list's width closes back
                  // to the document's text.
                  if (reviewNeedsListSpace) {
                    ref
                        .read(
                          documentReviewOpenProvider(selectedTaskId).notifier,
                        )
                        .close();
                  }
                  // A document gives up only its place beside the task: it
                  // stays open, over the task, next to the list. Also one
                  // whose chat or review just closed for the list.
                  if (document != null) {
                    setState(() => _listKeptOverDocument = true);
                  }
                  // Asking for the list while the day-view column is what
                  // starved the split yields the column: the list is the
                  // surface the reader asked for, and merely clearing the
                  // collapse flag would change nothing on screen.
                  if (splitStarved ||
                      (queryNeedsListSpace &&
                          !paneWidths.dayViewPanelHidden &&
                          constraints.maxWidth - paneWidths.dayViewPanelWidth <
                              kDesktopBreakpoint)) {
                    paneController.hideDayViewPanel();
                  }
                  paneController.expandListPane();
                } else {
                  paneController.collapseListPane();
                }
              }

              return AppCommandScope(
                handlers: {
                  AppCommandId.focusSearch: AppCommandHandler(
                    invoke: (_) {
                      setListVisible(visible: true);
                      _tasksTabController.focusSearch();
                    },
                  ),
                },
                child: ListDetailFocusTraversal(
                  debugLabel: 'tasks-split',
                  listPaneVisible: listPaneVisible,
                  canHideListPane: canHideListPane,
                  onListPaneVisibilityChanged: (visible) =>
                      setListVisible(visible: visible),
                  listPane: SizedBox(
                    width: listPaneWidth,
                    child: TasksTabPage(controller: _tasksTabController),
                  ),
                  divider: ResizableDivider(
                    currentValue: listPaneWidth,
                    minValue: minListPaneWidth,
                    maxValue: maxListPaneWidth,
                    onDrag: resolvedListPane.onDrag,
                  ),
                  detailPane: _TasksDetailPane(
                    stackDepth: stack.length,
                    selectedTaskId: selectedTaskId,
                    documentOpen: document != null,
                    documentMayStandBeside: documentMayStandBeside,
                    // The details column is the collapsed-list layout: once the
                    // reader has hidden the list to focus one task, the pane is
                    // wide enough to carry the task's metadata beside it instead
                    // of over it. Null keeps the fly-out as the only host.
                    metaColumnTaskId:
                        listPaneVisible ||
                            queryOpen ||
                            reviewShowing ||
                            document != null
                        ? null
                        : selectedTaskId,
                    detail: AnimatedSwitcher(
                      // Fast cross-fade (200ms): stepping row-by-row through tasks
                      // is the split view's core interaction, and matches the
                      // logbook split so both panes feel identical.
                      duration: MotionDurations.short4,
                      switchInCurve: MotionCurves.standard,
                      switchOutCurve: MotionCurves.standard,
                      layoutBuilder: (currentChild, previousChildren) {
                        return Stack(
                          fit: StackFit.expand,
                          children: <Widget>[
                            ...previousChildren.map(
                              (child) => ExcludeFocus(child: child),
                            ),
                            ?currentChild,
                          ],
                        );
                      },
                      child: detailChild,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// The right half of the tasks split view: the task itself, the "show list"
/// affordance over it while the list is hidden, and — when the pane is wide
/// enough — the persistent [TaskMetaColumn] beside it.
class _TasksDetailPane extends StatelessWidget {
  const new({
    required this.stackDepth,
    required this.detail,
    required this.metaColumnTaskId,
    required this.selectedTaskId,
    required this.documentOpen,
    required this.documentMayStandBeside,
  });

  final bool documentOpen;
  final bool documentMayStandBeside;

  final int stackDepth;
  final Widget detail;

  /// The task on show, whatever the layout — unlike [metaColumnTaskId], which
  /// is null in every state that has no metadata column. The "show list"
  /// affordance reads it to tell whether cover art sits behind it.
  final String? selectedTaskId;

  /// The task whose metadata the column shows, or null when this layout has
  /// no column (list pane visible, or no task selected).
  final String? metaColumnTaskId;

  @override
  Widget build(BuildContext context) {
    final taskId = metaColumnTaskId;
    // The pane's own width, not the window's: the navigation sidebar can be
    // collapsed, and asking MediaQuery would answer the wrong question by up
    // to a sidebar's width.
    //
    // One tree shape in every state — always a Row, with the column as an
    // optional trailing child. Swapping between "body" and "Row(body,
    // column)" would rebuild the task page from scratch on every collapse,
    // losing its scroll position and its state.
    return LayoutBuilder(
      builder: (context, constraints) {
        final showColumn =
            taskId != null &&
            constraints.maxWidth >= kTaskMetaColumnMinHostWidth;
        final documentCoversTask =
            documentOpen &&
            !(documentMayStandBeside &&
                constraints.maxWidth >= documentBesideTaskMinWidth(context));
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: TaskMetaColumnScope(
                visible: showColumn,
                child: _TaskPaneBody(
                  stackDepth: stackDepth,
                  detail: detail,
                  selectedTaskId: selectedTaskId,
                  documentCoversTask: documentCoversTask,
                ),
              ),
            ),
            if (showColumn)
              TaskMetaColumn(
                key: ValueKey('task-meta-column-$taskId'),
                taskId: taskId,
              ),
          ],
        );
      },
    );
  }
}

class _TaskPaneBody extends StatelessWidget {
  const new({
    required this.stackDepth,
    required this.detail,
    required this.selectedTaskId,
    required this.documentCoversTask,
  });

  final int stackDepth;
  final Widget detail;
  final String? selectedTaskId;

  /// The corner under the "show list" affordance is then the document's: its
  /// back arrow stands there, and no cover art.
  final bool documentCoversTask;

  @override
  Widget build(BuildContext context) {
    final splitController = ListDetailFocusTraversal.maybeOf(context);
    final tokens = context.designTokens;
    final horizontalInset =
        tokens.spacing.step2 +
        (stackDepth > 1 || documentCoversTask
            ? TapTargets.minimum + tokens.spacing.step1
            : 0);
    return Stack(
      fit: StackFit.expand,
      children: [
        detail,
        if (splitController?.listPaneVisible == false)
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: EdgeInsets.only(
                  left: horizontalInset,
                  top: tokens.spacing.step2,
                ),
                child: TaskDetailShowListButton(
                  key: const ValueKey('tasks-show-list-pane'),
                  taskId: documentCoversTask ? null : selectedTaskId,
                  onPressed: splitController!.showListPane,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Task [taskId] in the detail pane, with its open [document], if any.
///
/// The document stands beside the task where the pane holds both
/// ([documentBesideTaskMinWidth]), with a divider the reader can drag, so the
/// task can be worked on while reading. Elsewhere — a narrower pane, or
/// [mayStandBeside] false — it covers the task.
///
/// A version the review route asks for (`NavService.taskDocumentReviewRequest`)
/// is handed to that document's page, which opens it for review and clears
/// the request.
///
/// The task page stays mounted under a document that covers it — offstage, its
/// tickers paused and out of focus — so closing the document returns to the
/// task as it was, scroll position and all. Focus moves into the document as
/// it opens and back to where it was as it closes.
class _TaskWithDocument extends ConsumerStatefulWidget {
  const new({
    required this.taskId,
    required this.document,
    required this.mayStandBeside,
    required this.documentWidth,
    required this.onDocumentWidthChanged,
    super.key,
  });

  final String taskId;
  final ({String taskId, String documentId})? document;

  /// False while something else needs the pane whole: chat, or a review.
  final bool mayStandBeside;

  /// The width the reader gave the document beside the task; null for its
  /// reading measure.
  final double? documentWidth;
  final ValueChanged<double> onDocumentWidthChanged;

  @override
  ConsumerState<_TaskWithDocument> createState() => _TaskWithDocumentState();
}

class _TaskWithDocumentState extends ConsumerState<_TaskWithDocument> {
  final _documentFocus = FocusNode(
    debugLabel: 'task-document',
    skipTraversal: true,
  );
  FocusNode? _returnFocus;

  @override
  void initState() {
    super.initState();
    // A link to the document mounts the task with it already open.
    if (widget.document != null) _focusAfterFrame(_documentFocus);
  }

  @override
  void didUpdateWidget(_TaskWithDocument oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.document == oldWidget.document) return;
    final FocusNode? target;
    if (widget.document == null) {
      // Not from under someone who has moved on to the task beside it.
      target = _documentFocus.hasFocus ? _returnFocus : null;
      _returnFocus = null;
    } else {
      // Opened from the document already open, it still goes back to the task.
      if (!_documentFocus.hasFocus) {
        _returnFocus = FocusManager.instance.primaryFocus;
      }
      target = _documentFocus;
    }
    _focusAfterFrame(target);
  }

  void _focusAfterFrame(FocusNode? target) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && target?.context != null && target!.canRequestFocus) {
          target.requestFocus();
        }
      });

  @override
  void dispose() {
    _documentFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final navService = ref.read(navServiceProvider);
    final reviewRequest = navService.taskDocumentReviewRequest;
    final document = widget.document;
    final spacing = context.designTokens.spacing;
    void close() => navService.closeDesktopTaskDocument(widget.taskId);

    return LayoutBuilder(
      builder: (context, constraints) {
        final pane = constraints.maxWidth;
        final isBeside =
            document != null &&
            widget.mayStandBeside &&
            pane >= documentBesideTaskMinWidth(context);
        final covered = document != null && !isBeside;
        final minWidths = documentBesideTaskMinWidths(context);
        final maxDocumentWidth =
            pane - ResizableDivider.layoutWidth - minWidths.task;
        final documentWidth = isBeside
            ? (widget.documentWidth ?? kProseMeasureWidth + 2 * spacing.step5)
                  .clamp(minWidths.document, maxDocumentWidth)
            : pane;
        // One tree shape in every state, so neither page is rebuilt from
        // scratch when the document moves between beside and over the task.
        return Stack(
          children: [
            Positioned.fill(
              right: isBeside
                  ? documentWidth + ResizableDivider.layoutWidth
                  : 0,
              child: Offstage(
                offstage: covered,
                child: TickerMode(
                  enabled: !covered,
                  child: ExcludeFocus(
                    excluding: covered,
                    child: TaskDetailsPage(taskId: widget.taskId),
                  ),
                ),
              ),
            ),
            if (document != null)
              Positioned(
                top: 0,
                bottom: 0,
                right: 0,
                width: documentWidth,
                child: _SlideIn(
                  enabled: isBeside,
                  child: AppCommandScope(
                    // Over the task the page has its back arrow, and chat and
                    // a review inside it close on their own terms. Disabled
                    // rather than absent: a scope without handlers builds
                    // another tree, and the page would lose its state.
                    handlers: {
                      AppCommandId.cancel: AppCommandHandler(
                        invoke: (_) => close(),
                        isEnabled: () => isBeside,
                      ),
                    },
                    child: Focus(
                      focusNode: _documentFocus,
                      child: ListenableBuilder(
                        // The review route asks for a version beside the
                        // document it opens, or for one of the document
                        // already open.
                        listenable: reviewRequest,
                        builder: (context, _) => TaskDocumentPage(
                          key: ValueKey(document.documentId),
                          taskId: widget.taskId,
                          documentId: document.documentId,
                          onClose: close,
                          isBesideTask: isBeside,
                          initialReview: reviewRequest.value,
                          onInitialReviewOpened: () =>
                              reviewRequest.value = null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (isBeside)
              Positioned(
                top: 0,
                bottom: 0,
                right: documentWidth,
                child: ResizableDivider(
                  currentValue: documentWidth,
                  minValue: minWidths.document,
                  maxValue: maxDocumentWidth,
                  reverse: true,
                  onDrag: (delta) => widget.onDocumentWidthChanged(
                    (documentWidth + delta).clamp(
                      minWidths.document,
                      maxDocumentWidth,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Slides [child] in from the trailing edge the first time it appears.
class _SlideIn extends StatelessWidget {
  const new({required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final distance = context.designTokens.spacing.step7;
    return TweenAnimationBuilder<double>(
      tween: Tween(
        begin: enabled && !MediaQuery.disableAnimationsOf(context) ? 0 : 1,
        end: 1,
      ),
      duration: MotionDurations.short4,
      curve: MotionCurves.standard,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset((1 - value) * distance, 0),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
