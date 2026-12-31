import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/agents/query/query_chat_projection.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/ai/ui/widgets/model_choice.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_modal_action_bar.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/logic/document_lines.dart';
import 'package:lotti/features/documents/state/document_review_providers.dart';
import 'package:lotti/features/documents/state/document_trail.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_labels.dart';
import 'package:lotti/features/documents/ui/task_document_restore.dart';
import 'package:lotti/features/documents/ui/widgets/document_lines_view.dart';
import 'package:lotti/features/documents/ui/widgets/document_review_view.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/markdown/markdown_title.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:lotti/widgets/modal/sticky_action_bar_clearance.dart';
import 'package:material_ui/material_ui.dart';

/// Keys the tests find the history's controls by.
abstract final class TaskDocumentHistoryKeys {
  static Key row(String versionId) => Key('task-document-version-$versionId');
  static const restore = Key('task-document-version-restore');
  static const review = Key('task-document-version-review');
  static const current = Key('task-document-version-current');
  static const closed = Key('task-document-version-closed');
  static const back = Key('task-document-history-back');
  static const author = Key('task-document-version-author');
  static Key agentMark(String versionId) =>
      Key('task-document-version-agent-$versionId');
}

/// Opens the history of the document [key] names: every version, newest
/// first, the current one marked — or, with [versionId], that version. Opening
/// one shows its text in the same sheet, with what can be done with it — going
/// back to it, comparing it — pinned in the sheet's action bar, in reach
/// however long the version runs.
Future<void> showTaskDocumentHistory(
  BuildContext context,
  TaskDocumentKey key, {
  String? versionId,
}) {
  // Shared by the sheet's content and its action bar, which Wolt builds
  // apart. Not disposed: both keep building through the exit animation,
  // after the route's future has completed.
  final open = ValueNotifier<String?>(versionId);
  final clearance = StickyActionBarClearance();
  return ModalUtils.showSinglePageModal<void>(
    context: context,
    title: context.messages.taskDocumentsHistory,
    // The rows bring their own inset.
    padding: ModalUtils.defaultPadding(context).copyWith(left: 0, right: 0),
    // Back to the list, in the sheet's own bar opposite its close — there
    // only while a version is open.
    leadingNavBarWidget: ValueListenableBuilder<String?>(
      valueListenable: open,
      builder: (context, openId, _) => openId == null
          ? const SizedBox.shrink()
          : KeyedSubtree(
              key: TaskDocumentHistoryKeys.back,
              child: ModalUtils.navBarButton(
                context: context,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                icon: LottiIcons.back,
                onPressed: () => open.value = null,
              ),
            ),
    ),
    stickyActionBar: clearance.bar(
      TaskDocumentVersionActions(documentKey: key, open: open),
    ),
    builder: (_) => clearance.content(
      TaskDocumentHistory(documentKey: key, open: open),
    ),
  );
}

/// The versions of a document, and — once one is opened — that version's
/// text, both in the one sheet: opening a row replaces the list with the
/// version, what it changed marked in its text ([DocumentLinesView]), so
/// nothing is stacked over the sheet. The way back to the list is in the
/// sheet's own bar, and the system's back takes it too.
///
/// The list is the document's audit trail, newest first: what each version
/// changed ([documentTrailLabel]), which model or that the user wrote it,
/// exactly when, and what was asked for in the chat. The one the document shows
/// is marked as current, and each one a report was closed with as closed.
/// It follows the document, so a restore — or a version that
/// lands by sync — joins it at the top without a reload, and a version that
/// goes away while open gives its place back to the list.
///
/// [open] holds the id of the version on show, null while the list is; the
/// sheet's action bar ([TaskDocumentVersionActions]) reads the same one. A
/// version opens scrolled to its top, and the list comes back where it was
/// left.
class TaskDocumentHistory extends ConsumerStatefulWidget {
  const new({
    required this.documentKey,
    required this.open,
    super.key,
  });

  final TaskDocumentKey documentKey;
  final ValueNotifier<String?> open;

  @override
  ConsumerState<TaskDocumentHistory> createState() =>
      _TaskDocumentHistoryState();
}

class _TaskDocumentHistoryState extends ConsumerState<TaskDocumentHistory> {
  /// Whether a version was open when [_followOpen] last ran.
  late bool _wasOpen;

  /// How far the list was scrolled when a version was opened from it.
  double _listOffset = 0;

  @override
  void initState() {
    super.initState();
    _wasOpen = widget.open.value != null;
    widget.open.addListener(_followOpen);
  }

  @override
  void dispose() {
    widget.open.removeListener(_followOpen);
    super.dispose();
  }

  /// The list and an opened version share the sheet's one scroll position:
  /// a version opens at its top, whichever row it was opened from, and the
  /// list comes back where it was left.
  void _followOpen() {
    final isOpen = widget.open.value != null;
    final changed = isOpen != _wasOpen;
    _wasOpen = isOpen;
    final position = Scrollable.maybeOf(context)?.position;
    // Nothing to move where nothing scrolls, or when only which version is
    // open changed.
    if (position == null || !changed) return;
    if (isOpen) {
      _listOffset = position.pixels;
      position.jumpTo(0);
    } else {
      // After the frame: the list is laid out again by then.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        position.jumpTo(
          _listOffset.clamp(
            position.minScrollExtent,
            position.maxScrollExtent,
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final documentKey = widget.documentKey;
    final open = widget.open;
    final tokens = context.designTokens;
    final trail = ref.watch(documentTrailProvider(documentKey)).value;
    final versions = [
      for (final step in trail ?? const <DocumentTrailStep>[]) step.version,
    ];
    final document = ref.watch(taskDocumentProvider(documentKey));
    final currentId = document?.data.current?.id;
    final closedIds = {
      for (final closing
          in document?.data.closings ?? const <TaskDocumentClosing>[])
        closing.versionId,
    };

    return ValueListenableBuilder<String?>(
      valueListenable: open,
      builder: (context, openId, _) {
        final shown = versions
            .where((version) => version.id == openId)
            .firstOrNull;
        if (shown == null && openId != null && trail != null) {
          // The open version went away: the list is back, so nothing is
          // open any more — for the sheet's bar and its actions too.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (open.value == openId) open.value = null;
          });
        }
        if (shown != null) {
          // Back — the system's, the swipe — steps to the list, as the
          // sheet's own back does, instead of closing the sheet.
          return PopScope<void>(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) open.value = null;
            },
            child: Padding(
              // On the edge the list's rows keep; the lines add their own.
              padding: EdgeInsets.symmetric(
                horizontal:
                    DesignSystemListItem.contentInset(
                      tokens,
                      DesignSystemListItemSize.small,
                    ) -
                    tokens.spacing.step3,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // What it did, who and when, and its text with that marked —
                  // on the edge the lines' own words stand on.
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: tokens.spacing.step3,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          spacing: tokens.spacing.step3,
                          children: [
                            Expanded(
                              child: Text(
                                documentTrailLabel(
                                  context.messages,
                                  trail!.firstWhere(
                                    (step) => step.version.id == shown.id,
                                  ),
                                ),
                                style: tokens
                                    .typography
                                    .styles
                                    .subtitle
                                    .subtitle2
                                    .copyWith(
                                      color: tokens.colors.text.highEmphasis,
                                    ),
                              ),
                            ),
                            if (shown.id == currentId)
                              _mark(
                                TaskDocumentHistoryKeys.current,
                                context.messages.taskDocumentsCurrent,
                              ),
                          ],
                        ),
                        SizedBox(height: tokens.spacing.step1),
                        Text(
                          taskDocumentAuthorAndTime(
                            context,
                            shown,
                            model: watchTaskDocumentModel(ref, shown)?.name,
                          ),
                          key: TaskDocumentHistoryKeys.author,
                          style: tokens.typography.styles.others.caption
                              .copyWith(
                                color: tokens.colors.text.mediumEmphasis,
                              ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: tokens.spacing.step4),
                  DocumentLinesView(
                    lines: documentLines(
                      withoutRepeatedTitle(
                        shown.data.markdown,
                        document?.data.title,
                      ),
                      base: switch (versions
                          .where((it) => it.id == shown.data.baseVersionId)
                          .firstOrNull) {
                        final base? => withoutRepeatedTitle(
                          base.data.markdown,
                          document?.data.title,
                        ),
                        null => null,
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final step in trail ?? const <DocumentTrailStep>[])
              _row(context, step, currentId: currentId, closedIds: closedIds),
          ],
        );
      },
    );
  }

  /// What the user said in the chat that [version] answers, in one line; null
  /// for one that no chat wrote, or whose chat is not to be shown.
  String? _askedFor(TaskDocumentVersionEntry version) {
    final questionId = _chatQuestion
        .firstMatch(version.data.changeEffectKey ?? '')
        ?.group(1);
    if (questionId == null) return null;
    final scope = QueryScope(
      kind: QueryScopeKind.task,
      id: widget.documentKey.taskId,
    );
    final agentId = ref.watch(queryChatTargetProvider(scope)).value?.agent?.id;
    if (agentId == null) return null;
    final data = ref
        .watch(queryChatDataProvider((agentId: agentId, scope: scope)))
        .value;
    for (final chat in data?.projection.chats ?? const <QueryChatHistory>[]) {
      if (!data!.access.allowsChat(chat)) continue;
      for (final event in chat.questions) {
        if (event.id == questionId) {
          return (event.data as QueryChatQuestion).text
              .replaceFirst(_quotedLine, '')
              .replaceAll(RegExp(r'\s+'), ' ')
              .trim();
        }
      }
    }
    return null;
  }

  /// The version on show, and the confirmed ones, are marked, not just named.
  Widget _mark(Key key, String label) => DsPill(
    key: key,
    variant: DsPillVariant.outline,
    shape: DsPillShape.tag,
    color: context.designTokens.colors.text.mediumEmphasis,
    label: label,
  );

  Widget _row(
    BuildContext context,
    DocumentTrailStep step, {
    required String? currentId,
    required Set<String> closedIds,
  }) {
    final messages = context.messages;
    final tokens = context.designTokens;
    final version = step.version;
    final model = watchTaskDocumentModel(ref, version);
    final marks = [
      if (closedIds.contains(version.id))
        _mark(TaskDocumentHistoryKeys.closed, messages.documentHistoryClosed),
      if (version.id == currentId)
        _mark(TaskDocumentHistoryKeys.current, messages.taskDocumentsCurrent),
    ];
    return DesignSystemListItem(
      key: TaskDocumentHistoryKeys.row(version.id),
      // A first version that is also the current one opens onto nothing the
      // page does not already show.
      onTap: _opens(version, currentId)
          ? () => widget.open.value = version.id
          : null,
      borderRadius: BorderRadius.circular(tokens.radii.m),
      // A model's versions by where it ran, its spark where that is not known;
      // the user's keep the same column, so every title starts on one edge.
      leading: SizedBox(
        width: IconSizes.s,
        child: version.data.author == TaskDocumentAuthor.agent
            ? Icon(
                switch (model?.runsOnThisDevice) {
                  final here? => modelPlaceIcon(runsOnThisDevice: here),
                  null => LottiIcons.aiSpark,
                },
                key: TaskDocumentHistoryKeys.agentMark(version.id),
                size: IconSizes.s,
                color: tokens.colors.aiCard.accent,
              )
            : null,
      ),
      // What happened leads; who did it, when, and what they were asked is
      // under it.
      title: documentTrailLabel(messages, step),
      titleMaxLines: 3,
      subtitle: [
        taskDocumentAuthorAndTime(
          context,
          version,
          model: model?.name,
        ),
        if (_askedFor(version) case final asked?)
          messages.documentVersionYouAsked(asked),
      ].join(' · '),
      subtitleEmphasis: tokens.colors.text.mediumEmphasis,
      subtitleMaxLines: 3,
      size: DesignSystemListItemSize.small,
      trailing: marks.isEmpty
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: tokens.spacing.step1,
              children: marks,
            ),
      // Last on every row that opens, so the chevrons line up.
      trailingExtra: _opens(version, currentId)
          ? Icon(
              LottiIcons.chevronRight,
              size: IconSizes.m,
              color: tokens.colors.text.mediumEmphasis,
            )
          : null,
    );
  }
}

/// The question in the task's chat whose answer wrote a version.
final _chatQuestion = RegExp('^query-chat:(.+):actions:');

/// The line a request pointed at, which the page puts before the request.
final _quotedLine = RegExp(r'^“[^”]*”\s*\n');

/// Whether opening [version] offers anything: a version to restore, or one
/// written over another to compare. Only a first version that is still the
/// current one has neither.
bool _opens(TaskDocumentVersionEntry version, String? currentId) =>
    version.id != currentId || version.data.baseVersionId != null;

/// What can be done with the version open in History, pinned in the sheet's
/// action bar: for an older one "Go back to this version" — its filled button —
/// which writes its text as the next version over the one the document shows
/// ([restoreTaskDocumentVersion]); and for a version written over another
/// "Show side by side", on a window with the room, which lays the two side by
/// side on the document page
/// ([documentReviewOpenProvider]). Both close the sheet, onto the page.
///
/// Nothing while the list is on show, or for a first version that is also
/// the current one: there is nothing to restore or compare.
class TaskDocumentVersionActions extends ConsumerWidget {
  const new({
    required this.documentKey,
    required this.open,
    super.key,
  });

  final TaskDocumentKey documentKey;

  /// The id of the version on show; see [TaskDocumentHistory.open].
  final ValueNotifier<String?> open;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final versions =
        ref.watch(taskDocumentVersionsProvider(documentKey)).value ?? const [];
    final currentId = ref
        .watch(taskDocumentProvider(documentKey))
        ?.data
        .current
        ?.id;

    return ValueListenableBuilder<String?>(
      valueListenable: open,
      builder: (context, openId, _) {
        final version = versions
            .where((version) => version.id == openId)
            .firstOrNull;
        if (version == null) return const SizedBox.shrink();

        Future<void> restore() async {
          final written = await restoreTaskDocumentVersion(
            context,
            ref.read(taskDocumentRepositoryProvider),
            versionId: version.id,
            baseVersionId: currentId,
          );
          // Onto the page, which now shows the restored text — unless the
          // user has meanwhile gone back to the list or opened another
          // version, which a write finishing late does not take from them.
          // The toast has said how it went either way.
          if (written && context.mounted && open.value == version.id) {
            Navigator.of(context).pop();
          }
        }

        void review() {
          ref
              .read(documentReviewOpenProvider(documentKey.taskId).notifier)
              .open((
                taskId: documentKey.taskId,
                documentId: documentKey.documentId,
                versionId: version.id,
              ));
          // Onto the page, which now shows the review.
          Navigator.of(context).pop();
        }

        // Its text has the changes marked: beside the one before it is another
        // view of them only where the two have the room.
        final reviewButton =
            version.data.baseVersionId == null ||
                MediaQuery.sizeOf(context).width <
                    documentReviewMinPaneWidth(tokens)
            ? null
            : DesignSystemButton(
                key: TaskDocumentHistoryKeys.review,
                label: messages.documentReviewOpen,
                trailingIcon: LottiIcons.chevronRight,
                variant: DesignSystemButtonVariant.tertiary,
                size: DesignSystemButtonSize.medium,
                onPressed: review,
              );
        final restoreButton = version.id == currentId
            ? null
            : DesignSystemButton(
                key: TaskDocumentHistoryKeys.restore,
                label: messages.documentVersionGoBack,
                leadingIcon: LottiIcons.undo,
                size: DesignSystemButtonSize.medium,
                onPressed: restore,
              );
        final primary = restoreButton ?? reviewButton;
        if (primary == null) return const SizedBox.shrink();
        return DesignSystemModalActionBar(
          glass: true,
          layout: DesignSystemModalActionBarLayout.compactPrimary,
          padding: EdgeInsets.all(tokens.spacing.step5),
          secondary: [if (restoreButton != null) ?reviewButton],
          primary: primary,
        );
      },
    );
  }
}
