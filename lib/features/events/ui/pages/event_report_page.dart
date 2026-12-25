import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/event_status.dart';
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
import 'package:lotti/features/events/service/event_report_writer.dart';
import 'package:lotti/features/events/state/event_report.dart';
import 'package:lotti/features/events/ui/widgets/event_ai_running.dart';
import 'package:lotti/features/events/ui/widgets/event_report_closing_sheet.dart';
import 'package:lotti/features/events/ui/widgets/event_report_labels.dart';
import 'package:lotti/features/events/ui/widgets/event_report_prose.dart';
import 'package:lotti/features/events/ui/widgets/event_report_sentence_sheet.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/journal/ui/create/entry_creation_service.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/ui/widgets/recording/action_bar_recording.dart';
import 'package:lotti/features/speech/ui/widgets/recording/glass_record_button.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:material_ui/material_ui.dart';

/// The route of report [documentId] of event [eventId].
String eventReportRoute(String eventId, String documentId) =>
    '/events/$eventId/report/$documentId';

/// The report on an event (ADR 0217): a document the event holds, for reading, for
/// putting right, and for confirming as final, which closes it.
///
/// Each sentence the agent wrote opens the recordings it rests on. While the
/// report is open, one that rests on none is tinted until the user keeps, changes
/// or removes it, and what is said into this page's bar, a wish or something to
/// add, changes the text as soon as it has a transcript. The bar ends in the way to close it. Anything else recorded
/// since is offered, also on a closed report.
///
/// A closed report can still be edited: every change is a version in its history,
/// the page says that it was changed and leads to the text that was confirmed,
/// and the bar is back to confirm the new one.
class EventReportPage extends ConsumerStatefulWidget {
  const new({
    required this.eventId,
    required this.documentId,
    this.route,
    super.key,
  });

  final String eventId;
  final String documentId;

  /// The page's own route, where it holds a take; [eventReportRoute] unless it is
  /// opened over another tab.
  final String? route;

  static const closeKey = Key('report-page-close');
  static const recordKey = Key('report-page-record');
  static const showClosedKey = Key('report-page-show-closed');
  static const unsourcedKey = Key('report-unsourced');
  static const addKey = Key('report-page-add');

  @override
  ConsumerState<EventReportPage> createState() => _EventReportPageState();
}

class _EventReportPageState extends ConsumerState<EventReportPage> {
  /// Under the page's own messenger, so a toast lands above its bar.
  final _scaffold = GlobalKey<ScaffoldState>();

  /// What was recorded here while the page is open and is not in the draft yet.
  /// Each goes in by itself once; what comes from elsewhere waits for a tap.
  final Set<String> _recorded = {};
  late final StreamSubscription<String?> _takeEnded;

  @override
  void initState() {
    super.initState();
    _takeEnded = ref
        .read(audioRecorderControllerProvider.notifier)
        .takeEnded
        .listen((id) {
          if (id != null) setState(() => _recorded.add(id));
        });
  }

  @override
  void dispose() {
    _takeEnded.cancel();
    super.dispose();
  }

  String get _eventId => widget.eventId;
  TaskDocumentKey get _key =>
      (taskId: widget.eventId, documentId: widget.documentId);

  /// Changes the draft by what was said while the page is open.
  void _takeIn(List<EventReportMaterial> pending) {
    final said = {
      for (final entry in pending)
        if (_recorded.contains(entry.id)) entry.id,
    };
    if (said.isEmpty ||
        ref.read(eventReportWritingProvider(_eventId)).isWriting) {
      return;
    }
    _recorded.removeAll(said);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _add(only: said);
    });
  }

  Future<void> _add({Set<String>? only}) {
    // What goes in on a tap does not go in by itself a second time.
    if (only == null) {
      _recorded.removeAll([
        for (final entry
            in ref.read(eventUntoldProvider(_eventId)) ??
                const <EventReportMaterial>[])
          entry.id,
      ]);
    }
    return ref
        .read(eventReportWritingProvider(_eventId).notifier)
        .addTo(widget.documentId, only: only);
  }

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
          ? context.messages.eventReportChanged
          : context.messages.saveFailedRetry,
    );
  }

  void _openSentence(TaskDocumentVersionEntry version, int index) {
    final text = version.data.markdown;
    final passages = version.data.passages ?? const <DocumentPassage>[];
    showEventReportSentence(
      context,
      eventId: _eventId,
      passage: documentPieces(text, passages)[index].passage!,
      onOpenEntry: (id) => beamToNamed(
        '${eventReportRoute(_eventId, widget.documentId)}/entries/$id',
      ),
      onOpenEvent: () => beamToNamed('/events/$_eventId'),
      onKeep: () => _write(version, text, confirmPiece(text, passages, index)),
      onChange: (words) {
        final changed = replacePiece(text, passages, index, words);
        _write(version, changed.markdown, changed.passages);
      },
    );
  }

  Future<void> _close(
    JournalEvent event,
    TaskDocumentVersionEntry version, {
    required List<String> reminders,
  }) async {
    final before = (
      novelty: event.data.novelty,
      intensity: event.data.intensity,
    );
    final rating = await showEventReportClosing(
      context,
      rating: before,
      reminders: reminders,
    );
    if (rating == null || !mounted) return;
    // The page may be left while the closing is stored.
    final journal = ref.read(journalRepositoryProvider);
    var status = await ref
        .read(taskDocumentRepositoryProvider)
        .close(documentId: widget.documentId, versionId: version.id);
    if (status == TaskDocumentWriteStatus.written &&
        !await journal.changeEventData(_eventId, (stored) {
          final completed = stored.copyWith(
            status: EventStatus.completed,
            // An answer left as it was does not undo one synced meanwhile.
            novelty: rating.novelty == before.novelty
                ? stored.novelty
                : rating.novelty,
            intensity: rating.intensity == before.intensity
                ? stored.intensity
                : rating.intensity,
          );
          return completed == stored ? null : completed;
        })) {
      status = TaskDocumentWriteStatus.failed;
    }
    _report(status);
  }

  Future<void> _delete() async {
    final messages = context.messages;
    final confirmed = await showConfirmationModal(
      context: context,
      title: messages.eventReportDeleteTitle,
      message: messages.eventReportDeleteMessage,
      confirmLabel: messages.deleteButton,
    );
    if (!confirmed) return;
    final deleted = await ref
        .read(taskDocumentRepositoryProvider)
        .delete(widget.documentId);
    if (!mounted) return;
    if (deleted) {
      await Navigator.of(context).maybePop();
    } else {
      _scaffold.currentContext?.showToast(
        tone: DesignSystemToastTone.error,
        title: messages.journalDeleteFailed,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages = context.messages;
    final document = ref.watch(taskDocumentProvider(_key));
    final gone = ref.watch(taskDocumentGoneProvider(_key));
    final version = ref.watch(taskDocumentCurrentVersionProvider(_key)).value;
    final untold = ref.watch(eventUntoldProvider(_eventId));
    final withheld =
        ref.watch(eventMaterialProvider(_eventId)).value?.withheld ?? 0;
    final event = ref.watch(entryControllerProvider(_eventId)).value?.entry;
    final writing = ref.watch(eventReportWritingProvider(_eventId));
    final review = ref.read(documentReviewOpenProvider(_eventId).notifier);
    final open = ref.watch(documentReviewOpenProvider(_eventId));
    final reviewing = document != null && open?.documentId == widget.documentId
        ? open
        : null;
    final isOpen = document != null && !document.data.isClosed;
    final pending = document != null && version != null
        ? untold ?? const <EventReportMaterial>[]
        : const <EventReportMaterial>[];
    if (isOpen) _takeIn(pending);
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
              isOpen && version != null && event != null && reviewing == null
              ? _bar(
                  event as JournalEvent,
                  version,
                  reminders: [
                    if (unsourced > 0) messages.eventReportToCheck(unsourced),
                    if (pending.isNotEmpty)
                      messages.eventReportPending(pending.length),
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
                          // An open one has one thing to be done with it, and
                          // that is not here.
                          isEditPrimary: !isOpen,
                          onEdit: () => showTaskDocumentEditor(
                            context,
                            taskId: _eventId,
                            document: document,
                            title: messages.eventReportEdit,
                          ),
                          onCopy: version == null
                              ? null
                              : () => copyTaskDocumentMarkdown(
                                  _scaffold.currentContext!,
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
                          child: gone ? Text(messages.eventReportGone) : null,
                        )
                      : Builder(
                          builder: (context) => _body(
                            context,
                            document,
                            version,
                            writing: writing,
                            pending: pending.length,
                            withheld: withheld,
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
    required EventReportWriting writing,
    required int pending,
    required int withheld,
    required int unsourced,
  }) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final isOpen = !document.data.isClosed;
    final passages = version?.data.passages ?? const <DocumentPassage>[];
    final problem = eventReportProblemLabel(messages, writing);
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
                if (writing.isWriting) ...[
                  SizedBox(height: tokens.spacing.step4),
                  Text(messages.eventReportAdding, style: caption),
                ] else if (pending > 0) ...[
                  SizedBox(height: tokens.spacing.step4),
                  DesignSystemInlineCallout(
                    icon: LottiIcons.mic,
                    tone: tokens.colors.interactive.enabled,
                    text: messages.eventReportPending(pending),
                    trailing: DesignSystemButton(
                      key: EventReportPage.addKey,
                      label: messages.eventReportAdd,
                      variant: DesignSystemButtonVariant.tertiary,
                      onPressed: _add,
                    ),
                  ),
                ],
                if (isOpen && withheld > 0) ...[
                  SizedBox(height: tokens.spacing.step4),
                  Text(messages.eventReportWithheld(withheld), style: caption),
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
                  if (isOpen && unsourced > 0 && version != null)
                    // Leads to the first of them, also from a keyboard.
                    Semantics(
                      button: true,
                      child: InkWell(
                        key: EventReportPage.unsourcedKey,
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
                          messages.eventReportUnsourced(unsourced),
                          style: caption,
                        ),
                      ),
                    )
                  else
                    Text(messages.eventReportTapSentence, style: caption),
                ],
                if (isOpen && version != null) ...[
                  SizedBox(height: tokens.spacing.step2),
                  Text(messages.eventReportSayChange, style: caption),
                ],
                SizedBox(height: tokens.spacing.step6),
                if (version != null)
                  EventReportProse(
                    key: ValueKey('report-prose-${version.id}'),
                    markdown: version.data.markdown,
                    passages: passages,
                    isDraft: isOpen,
                    onOpenSentence: (index) => _openSentence(version, index),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// A draft with who wrote it last; one that was closed with the date, and the
  /// way to the confirmed text once that is not the one on show.
  Widget _status(
    BuildContext context,
    TaskDocumentEntry document,
    TaskDocumentVersionEntry? version,
  ) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final closing = document.data.closing;
    if (closing == null) {
      return Wrap(
        spacing: tokens.spacing.step3,
        runSpacing: tokens.spacing.step2,
        children: [
          DsPill(
            variant: DsPillVariant.outline,
            shape: DsPillShape.tag,
            color: tokens.colors.text.mediumEmphasis,
            label:
                '${messages.eventReportTitle} · ${messages.eventReportDraft}',
          ),
          if (version != null) TaskDocumentVersionLine(version: version),
        ],
      );
    }
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: tokens.spacing.step3,
      children: [
        Row(
          spacing: tokens.spacing.step3,
          children: [
            Icon(
              LottiIcons.verified,
              size: IconSizes.m,
              color: document.data.isClosed
                  ? tokens.colors.interactive.enabled
                  : tokens.colors.text.mediumEmphasis,
            ),
            Expanded(
              child: Text(
                '${messages.eventReportTitle} · '
                '${documentClosedLabel(messages, document.data)}',
                style: tokens.typography.styles.body.bodyMedium.copyWith(
                  color: tokens.colors.text.highEmphasis,
                ),
              ),
            ),
          ],
        ),
        if (!document.data.isClosed)
          DesignSystemButton(
            key: EventReportPage.showClosedKey,
            label: messages.eventReportShowClosed,
            variant: DesignSystemButtonVariant.tertiary,
            onPressed: () => showTaskDocumentHistory(
              context,
              _key,
              versionId: closing.versionId,
            ),
          ),
      ],
    );
  }

  /// The mic, as on the event's own bar, and the way to close the report.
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
              route:
                  widget.route ?? eventReportRoute(_eventId, widget.documentId),
              mic: GlassRecordButton(
                key: EventReportPage.recordKey,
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
                    key: EventReportPage.closeKey,
                    icon: LottiIcons.verified,
                    label: context.messages.eventReportConfirmClose,
                    semanticLabel: context.messages.eventReportConfirmClose,
                    fillColor: tokens.colors.interactive.enabled,
                    foregroundColor: tokens.colors.text.onInteractiveAlert,
                    onTap: () => _close(event, version, reminders: reminders),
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
