import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/callouts/design_system_inline_callout.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/components/glass_action_bar.dart';
import 'package:lotti/features/design_system/components/glass_strip.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/ds_surface_elevation.dart';
import 'package:lotti/features/documents/logic/document_passages.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/state/document_review_providers.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_copy.dart';
import 'package:lotti/features/documents/ui/task_document_editor.dart';
import 'package:lotti/features/documents/ui/task_document_history.dart';
import 'package:lotti/features/documents/ui/task_document_labels.dart';
import 'package:lotti/features/documents/ui/task_document_page.dart';
import 'package:lotti/features/documents/ui/widgets/document_review_view.dart';
import 'package:lotti/features/documents/ui/widgets/document_toolbar.dart';
import 'package:lotti/features/documents/ui/widgets/task_document_version_line.dart';
import 'package:lotti/features/events/service/chapter_writer.dart';
import 'package:lotti/features/events/state/event_chapters.dart';
import 'package:lotti/features/events/ui/widgets/chapter_labels.dart';
import 'package:lotti/features/events/ui/widgets/chapter_prose.dart';
import 'package:lotti/features/events/ui/widgets/chapter_seal_sheet.dart';
import 'package:lotti/features/events/ui/widgets/chapter_sentence_sheet.dart';
import 'package:lotti/features/events/ui/widgets/event_ai_running.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/journal/ui/create/entry_creation_service.dart';
import 'package:lotti/features/speech/ui/widgets/recording/action_bar_recording.dart';
import 'package:lotti/features/speech/ui/widgets/recording/glass_record_button.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:material_ui/material_ui.dart';

/// The route of chapter [documentId] of event [eventId].
String chapterRoute(String eventId, String documentId) =>
    '/events/$eventId/chapters/$documentId';

/// One chapter about an event (ADR 0217): a document the event holds, for
/// reading, for putting right and for sealing.
///
/// Until it is sealed it is a draft. Each sentence the agent wrote opens the
/// recordings it rests on; one that rests on none is tinted until the user
/// keeps, changes or removes it. What is recorded from this page's bar goes
/// into the draft as soon as it has a transcript; anything else recorded since
/// is offered. The bar ends in the way to seal it.
///
/// Sealing marks the version on show for good. The chapter can still be edited:
/// every change is a version in its history, and the page says that it was
/// changed and leads to the sealed text. The agent and the bar are gone then.
class ChapterPage extends ConsumerStatefulWidget {
  const new({
    required this.eventId,
    required this.documentId,
    this.route,
    super.key,
  });

  final String eventId;
  final String documentId;

  /// The page's own route, where it holds a take; [chapterRoute] unless it is
  /// opened over another tab.
  final String? route;

  static const sealKey = Key('chapter-page-seal');
  static const recordKey = Key('chapter-page-record');
  static const showSealedKey = Key('chapter-page-show-sealed');
  static const unsourcedKey = Key('chapter-unsourced');
  static const addKey = Key('chapter-page-add');

  @override
  ConsumerState<ChapterPage> createState() => _ChapterPageState();
}

class _ChapterPageState extends ConsumerState<ChapterPage> {
  final DateTime _openedAt = clock.now();

  /// Under the page's own messenger, so a toast lands above its bar.
  final _scaffold = GlobalKey<ScaffoldState>();

  /// The recordings that were put into the draft on their own, each tried once.
  final Set<String> _takenIn = {};

  String get _eventId => widget.eventId;
  TaskDocumentKey get _key =>
      (taskId: widget.eventId, documentId: widget.documentId);

  /// What the event holds that the open draft was not written from.
  List<ChapterMaterial> _pending(
    TaskDocumentEntry? document,
    TaskDocumentVersionEntry? version,
    EventMaterial? material,
  ) {
    if (document == null || version == null || document.data.seal != null) {
      return const [];
    }
    final read = {...?version.data.sourceIds};
    return [
      for (final entry in material?.entries ?? const <ChapterMaterial>[])
        if (!read.contains(entry.id)) entry,
    ];
  }

  /// Puts what was said while the page is open into the draft.
  void _takeIn(List<ChapterMaterial> pending) {
    final said = [
      for (final entry in pending)
        if (entry.isSpoken &&
            entry.createdAt.isAfter(_openedAt) &&
            !_takenIn.contains(entry.id))
          entry.id,
    ];
    if (said.isEmpty || ref.read(chapterWritingProvider(_eventId)).isWriting) {
      return;
    }
    _takenIn.addAll(said);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _add();
    });
  }

  Future<void> _add() => ref
      .read(chapterWritingProvider(_eventId).notifier)
      .addTo(widget.documentId);

  /// Stores [markdown] over [version], which it was made from.
  Future<void> _write(
    TaskDocumentVersionEntry version,
    String markdown,
    List<DocumentPassage> passages,
  ) async {
    final result = await ref
        .read(taskDocumentRepositoryProvider)
        .writeVersion(
          documentId: widget.documentId,
          markdown: markdown,
          author: TaskDocumentAuthor.user,
          baseVersionId: version.id,
          passages: passages,
        );
    _report(result.status);
  }

  void _report(TaskDocumentWriteStatus status) {
    if (status == TaskDocumentWriteStatus.written || !mounted) return;
    _scaffold.currentContext?.showToast(
      tone: DesignSystemToastTone.error,
      title: status == TaskDocumentWriteStatus.stale
          ? context.messages.eventChaptersChanged
          : context.messages.saveFailedRetry,
    );
  }

  void _openSentence(TaskDocumentVersionEntry version, int index) {
    final text = version.data.markdown;
    final passages = version.data.passages ?? const <DocumentPassage>[];
    showChapterSentence(
      context,
      eventId: _eventId,
      passage: documentPieces(text, passages)[index].passage!,
      onOpenEntry: (id) => beamToNamed(
        '${chapterRoute(_eventId, widget.documentId)}/entries/$id',
      ),
      onOpenEvent: () => beamToNamed('/events/$_eventId'),
      onKeep: () => _write(version, text, confirmPiece(text, passages, index)),
      onChange: (words) {
        final changed = replacePiece(text, passages, index, words);
        _write(version, changed.markdown, changed.passages);
      },
    );
  }

  Future<void> _seal(
    JournalEvent event,
    TaskDocumentVersionEntry version, {
    required List<String> reminders,
  }) async {
    final before = (
      novelty: event.data.novelty,
      intensity: event.data.intensity,
    );
    final rating = await showChapterSeal(
      context,
      rating: before,
      reminders: reminders,
    );
    if (rating == null || !mounted) return;
    // The page may be left while the seal is stored.
    final entry = ref.read(entryControllerProvider(_eventId).notifier);
    var status = await ref
        .read(taskDocumentRepositoryProvider)
        .seal(documentId: widget.documentId, versionId: version.id);
    if (status == TaskDocumentWriteStatus.written &&
        rating != before &&
        !await entry.updateEventRatings(
          novelty: rating.novelty,
          intensity: rating.intensity,
        )) {
      status = TaskDocumentWriteStatus.failed;
    }
    _report(status);
  }

  Future<void> _delete() async {
    final messages = context.messages;
    final confirmed = await showConfirmationModal(
      context: context,
      title: messages.eventChaptersDeleteTitle,
      message: messages.eventChaptersDeleteMessage,
      confirmLabel: messages.deleteButton,
    );
    if (!confirmed) return;
    await ref.read(taskDocumentRepositoryProvider).delete(widget.documentId);
    if (mounted) await Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final messages = context.messages;
    final document = ref.watch(taskDocumentProvider(_key));
    final gone = ref.watch(taskDocumentGoneProvider(_key));
    final version = ref.watch(taskDocumentCurrentVersionProvider(_key)).value;
    final material = ref.watch(eventMaterialProvider(_eventId)).value;
    final event = ref.watch(entryControllerProvider(_eventId)).value?.entry;
    final writing = ref.watch(chapterWritingProvider(_eventId));
    final review = ref.read(documentReviewOpenProvider(_eventId).notifier);
    final open = ref.watch(documentReviewOpenProvider(_eventId));
    final reviewing = document != null && open?.documentId == widget.documentId
        ? open
        : null;
    final isDraft = document != null && document.data.seal == null;
    final pending = _pending(document, version, material);
    _takeIn(pending);
    final unsourced = [
      for (final passage in version?.data.passages ?? const <DocumentPassage>[])
        if (isUnsourced(passage)) passage,
    ].length;

    return PopScope<void>(
      canPop: reviewing == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) review.close();
      },
      child: ScaffoldMessenger(
        child: Scaffold(
          key: _scaffold,
          backgroundColor: dsPageSurface(context),
          extendBody: true,
          bottomNavigationBar:
              isDraft && version != null && event != null && reviewing == null
              ? _bar(
                  event as JournalEvent,
                  version,
                  reminders: [
                    if (unsourced > 0) messages.eventChaptersToCheck(unsourced),
                    if (pending.isNotEmpty)
                      messages.eventChaptersPending(pending.length),
                  ],
                )
              : null,
          body: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DocumentToolbar(
                  onBack: reviewing == null ? null : review.close,
                  measure: reviewing == null
                      ? kProseMeasureWidth
                      : kDetailContentMaxWidth,
                  actions: reviewing != null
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
                          // A draft has one thing to be done with it, and that
                          // is not here.
                          isEditPrimary: !isDraft,
                          onEdit: () => showTaskDocumentEditor(
                            context,
                            taskId: _eventId,
                            document: document,
                            title: messages.eventChaptersEdit,
                          ),
                          onCopy: version == null
                              ? null
                              : () => copyTaskDocumentMarkdown(
                                  context,
                                  version.data.markdown,
                                ),
                          onHistory: version == null
                              ? null
                              : () => showTaskDocumentHistory(context, _key),
                          onDelete: _delete,
                        ),
                ),
                Expanded(
                  child: reviewing != null
                      ? DocumentReviewView(
                          key: ValueKey(reviewing),
                          reviewKey: reviewing,
                          title: document!.data.title,
                          onClose: review.close,
                          hasAgentChat: false,
                        )
                      : document == null
                      ? Center(
                          child: gone ? Text(messages.eventChaptersGone) : null,
                        )
                      : Builder(
                          builder: (context) => _body(
                            context,
                            document,
                            version,
                            writing: writing,
                            pending: pending.length,
                            unsourced: unsourced,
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

  Widget _body(
    BuildContext context,
    TaskDocumentEntry document,
    TaskDocumentVersionEntry? version, {
    required ChapterWriting writing,
    required int pending,
    required int unsourced,
  }) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final isDraft = document.data.seal == null;
    final passages = version?.data.passages ?? const <DocumentPassage>[];
    final problem = isDraft ? chapterProblemLabel(messages, writing) : null;
    final caption = tokens.typography.styles.body.bodySmall.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    return ListView(
      padding: EdgeInsets.fromLTRB(
        tokens.spacing.step5,
        tokens.spacing.step2,
        tokens.spacing.step5,
        tokens.spacing.step7 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kProseMeasureWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  document.data.title,
                  style: tokens.typography.styles.heading.heading2.copyWith(
                    color: tokens.colors.text.highEmphasis,
                  ),
                ),
                SizedBox(height: tokens.spacing.step3),
                _status(context, document, version),
                if (isDraft && writing.isWriting) ...[
                  SizedBox(height: tokens.spacing.step4),
                  Text(messages.eventChaptersAdding, style: caption),
                ] else if (isDraft && pending > 0) ...[
                  SizedBox(height: tokens.spacing.step4),
                  DesignSystemInlineCallout(
                    icon: LottiIcons.mic,
                    tone: tokens.colors.interactive.enabled,
                    text: messages.eventChaptersPending(pending),
                    trailing: DesignSystemButton(
                      key: ChapterPage.addKey,
                      label: messages.eventChaptersAdd,
                      variant: DesignSystemButtonVariant.tertiary,
                      onPressed: _add,
                    ),
                  ),
                ],
                if (problem != null) ...[
                  SizedBox(height: tokens.spacing.step4),
                  DesignSystemInlineCallout(
                    icon: LottiIcons.error,
                    tone: tokens.colors.alert.error.defaultColor,
                    text: problem,
                    announce: true,
                  ),
                ],
                if (passages.isNotEmpty) ...[
                  SizedBox(height: tokens.spacing.step4),
                  if (isDraft && unsourced > 0 && version != null)
                    // Leads to the first of them, also from a keyboard.
                    Semantics(
                      button: true,
                      child: InkWell(
                        key: ChapterPage.unsourcedKey,
                        borderRadius: BorderRadius.circular(tokens.radii.s),
                        onTap: () => _openSentence(
                          version,
                          documentPieces(
                            version.data.markdown,
                            passages,
                          ).indexWhere(
                            (piece) =>
                                piece.passage != null &&
                                isUnsourced(piece.passage!),
                          ),
                        ),
                        child: Text(
                          messages.eventChaptersUnsourced(unsourced),
                          style: caption,
                        ),
                      ),
                    )
                  else
                    Text(messages.eventChaptersTapSentence, style: caption),
                ],
                SizedBox(height: tokens.spacing.step6),
                if (version != null)
                  ChapterProse(
                    key: ValueKey('chapter-prose-${version.id}'),
                    markdown: version.data.markdown,
                    passages: passages,
                    isDraft: isDraft,
                    onOpenSentence: (index) => _openSentence(version, index),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// A draft with who wrote it last; a sealed chapter with the date, and the
  /// way to its sealed text once that is not the one on show.
  Widget _status(
    BuildContext context,
    TaskDocumentEntry document,
    TaskDocumentVersionEntry? version,
  ) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final seal = document.data.seal;
    if (seal == null) {
      return Row(
        spacing: tokens.spacing.step3,
        children: [
          DsPill(
            variant: DsPillVariant.outline,
            shape: DsPillShape.tag,
            color: tokens.colors.text.mediumEmphasis,
            label: messages.eventChaptersDraft,
          ),
          if (version != null)
            Expanded(child: TaskDocumentVersionLine(version: version)),
        ],
      );
    }
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: tokens.spacing.step3,
      children: [
        Icon(
          LottiIcons.verified,
          size: IconSizes.m,
          color: tokens.colors.interactive.enabled,
        ),
        Text(
          documentSealLabel(messages, document.data)!,
          style: tokens.typography.styles.body.bodyMedium.copyWith(
            color: tokens.colors.text.highEmphasis,
          ),
        ),
        if (isChangedSinceSealed(document.data))
          DesignSystemButton(
            key: ChapterPage.showSealedKey,
            label: messages.eventChaptersShowSealed,
            variant: DesignSystemButtonVariant.tertiary,
            onPressed: () => showTaskDocumentHistory(
              context,
              _key,
              versionId: seal.versionId,
            ),
          ),
      ],
    );
  }

  /// The mic, as on the event's own bar, and the way to seal the chapter.
  Widget _bar(
    JournalEvent event,
    TaskDocumentVersionEntry version, {
    required List<String> reminders,
  }) {
    final linked = [
      for (final entry in ref.watch(
        resolvedOutgoingLinkedEntriesProvider(_eventId),
      ))
        entry.meta.id,
    ];
    return Builder(
      builder: (context) {
        final tokens = context.designTokens;
        final spacing = tokens.spacing;
        return DesignSystemGlassStrip(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              spacing.step5,
              spacing.step4,
              spacing.step5,
              spacing.step4 + MediaQuery.paddingOf(context).bottom,
            ),
            child: ActionBarRecording(
              linkedId: _eventId,
              route: widget.route ?? chapterRoute(_eventId, widget.documentId),
              mic: GlassRecordButton(
                key: ChapterPage.recordKey,
                linkedId: _eventId,
                onPressed: () => ref
                    .read(entryCreationServiceProvider)
                    .startRecording(
                      linkedId: _eventId,
                      categoryId: event.meta.categoryId,
                    ),
              ),
              above: EventAiRunning(eventId: _eventId, entryIds: linked),
              between: EventAiRunning(
                eventId: _eventId,
                entryIds: linked,
                isLabel: true,
              ),
              actions: (context, mic) => Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: spacing.step4,
                runSpacing: spacing.step4,
                children: [
                  DsGlassPill(
                    key: ChapterPage.sealKey,
                    icon: LottiIcons.verified,
                    label: context.messages.eventChaptersSeal,
                    semanticLabel: context.messages.eventChaptersSeal,
                    fillColor: tokens.colors.interactive.enabled,
                    foregroundColor: tokens.colors.text.onInteractiveAlert,
                    onTap: () => _seal(event, version, reminders: reminders),
                  ),
                  ?mic,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
