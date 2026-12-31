import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/agents/state/event_agent_providers.dart';
import 'package:lotti/features/categories/ui/widgets/category_picker_sheet.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/ds_surface_elevation.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/events/state/event_page_ready_provider.dart';
import 'package:lotti/features/events/state/event_project_providers.dart';
import 'package:lotti/features/events/state/event_report.dart';
import 'package:lotti/features/events/state/event_share_source.dart';
import 'package:lotti/features/events/state/event_view_mapping.dart';
import 'package:lotti/features/events/ui/pages/event_report_page.dart';
import 'package:lotti/features/events/ui/widgets/event_ai_running.dart';
import 'package:lotti/features/events/ui/widgets/event_ai_summary_card.dart';
import 'package:lotti/features/events/ui/widgets/event_consent_card.dart';
import 'package:lotti/features/events/ui/widgets/event_cover_picker.dart';
import 'package:lotti/features/events/ui/widgets/event_detail_view.dart';
import 'package:lotti/features/events/ui/widgets/event_photo_analysis_sheet.dart';
import 'package:lotti/features/events/ui/widgets/event_project_picker.dart';
import 'package:lotti/features/events/ui/widgets/event_report_section.dart';
import 'package:lotti/features/events/ui/widgets/event_share_sheet.dart';
import 'package:lotti/features/events/ui/widgets/event_status_picker.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/state/entry_summary_providers.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/journal/ui/create/entry_creation_service.dart';
import 'package:lotti/features/journal/ui/widgets/entry_action_bar.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details/entry_datetime_multipage_modal.dart';
import 'package:lotti/features/relationships/repository/person_timeline_repository.dart';
import 'package:lotti/features/relationships/state/entry_people_providers.dart';
import 'package:lotti/features/relationships/ui/widgets/person_picker_sheet.dart';
import 'package:lotti/features/time_tunnel/repository/time_tunnel_repository.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/event_cover.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/project_lookup_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/services/tunnel_way_in.dart';
import 'package:lotti/themes/theme.dart';
import 'package:lotti/utils/color.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:lotti/widgets/layout/first_load_hold.dart';
import 'package:lotti/widgets/modal/language_selection_modal_content.dart';
import 'package:lotti/widgets/modal/modal_action_sheet.dart';
import 'package:lotti/widgets/modal/modal_sheet_action.dart';
import 'package:material_ui/material_ui.dart';

/// Route-level page for a single event's detail view.
///
/// Resolves the [JournalEvent] and its outgoing linked entries, maps them into
/// an [EventDetailView] via [eventDetailDataFromEntities] (dated against
/// `clock.now()`, so a pinned clock pins the labels), and wires the view's
/// inline-edit callbacks to [EntryController] mutations and the shared
/// pickers — so editing an event never leaves this page. Adding to the event
/// happens from the [EntryActionBar] docked along the bottom edge, the same
/// bar an entry's page ends in: a task linked to the event, a voice note, or
/// the Add sheet for everything else. The mobile shell unmounts its launcher
/// on `/events/<uuid>` so that bar docks flush with the home indicator.
///
/// Toasts raised on the page — the delete-failed line, anything the recap or
/// change-set cards show — are scoped to a nested [ScaffoldMessenger] so they
/// float above the bar rather than at the window's bottom edge, which the bar
/// would cover.
class EventDetailPage extends ConsumerWidget {
  const new({required this.eventId, super.key});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => FirstLoadHold(
    subject: eventId,
    ready: eventPageReadyProvider(eventId),
    loading: _loadingShell(context),
    child: _page(context, ref),
  );

  Widget _loadingShell(BuildContext context) => Scaffold(
    backgroundColor: dsPageSurface(context),
    body: const Center(child: CircularProgressIndicator()),
  );

  Widget _page(BuildContext context, WidgetRef ref) {
    final asyncEntry = ref.watch(entryControllerProvider(eventId));

    // A terminal load error shows an error glyph rather than an indefinite
    // spinner; a still-resolving (or genuinely non-event) entry stays on the
    // loading shell.
    if (asyncEntry.hasError && !asyncEntry.hasValue) {
      return Scaffold(
        backgroundColor: dsPageSurface(context),
        body: Center(
          child: Icon(
            LottiIcons.error,
            color: context.colorScheme.error,
          ),
        ),
      );
    }

    final entry = asyncEntry.value?.entry;
    if (entry is! JournalEvent) {
      return _loadingShell(context);
    }

    final linked = ref.watch(resolvedOutgoingLinkedEntriesProvider(eventId));
    final report = ref.watch(eventReportProvider(eventId));
    final hasStarted = ref.watch(eventHasStartedProvider(entry.meta.dateFrom));
    // When each entry was linked to the event — what orders the default
    // cover, since a photo's own entry can be older than its link here.
    final linkedAt = earliestLinkTimes([
      for (final link
          in ref.watch(linkedEntriesControllerProvider(eventId)).value ??
              const <EntryLink>[])
        (link.toId, link.createdAt),
    ]);

    // Each photo's one-line summary, from its newest image analysis. Watched
    // per photo so an analysis landing after the photo re-captions it in
    // place; a photo still analysing (or never analysed) maps to null and
    // keeps its note as the caption.
    final imageSummaries = {
      for (final image in linked.whereType<JournalImage>())
        image.meta.id: imageAnalysisOneLiner(ref, image.meta.id),
    };
    // Each voice memo's one-line summary, from its newest audio summary,
    // watched per memo for the same reason: one landing later shows in place.
    final audioSummaries = {
      for (final audio in linked.whereType<JournalAudio>())
        audio.meta.id: audioSummaryOneLiner(ref, audio.meta.id),
    };
    // The analyses those captions were cut from, for the sheet a tap on a
    // photo opens. The same provider as the captions, so no second read.
    final imageAnalyses = {
      for (final image in linked.whereType<JournalImage>())
        image.meta.id: latestImageAnalysis(ref, image.meta.id),
    };

    // Who the event was with. `.value` keeps the people on screen while a
    // link write or a rename re-reads them, rather than blanking the row.
    final people =
        ref.watch(peopleOnEntryProvider(eventId)).value ??
        const <RelationshipEntry>[];

    // What it was part of; kept on screen through a re-read like the people.
    final project = ref.watch(projectOfEventProvider(eventId)).value;
    final projectsReachable = watchProjectsReachable(ref);

    // Every provider the page depends on is watched above, in its own build.
    // The Builder exists only to hand the resolved view — and the toasts its
    // callbacks raise — a context beneath the nested messenger.
    return ScaffoldMessenger(
      child: Builder(
        builder: (context) => _resolvedView(
          context,
          ref,
          entry: entry,
          linked: linked,
          linkedAt: linkedAt,
          imageSummaries: imageSummaries,
          audioSummaries: audioSummaries,
          imageAnalyses: imageAnalyses,
          recapOneLiner: _recapOneLiner(ref),
          people: people,
          project: project,
          projectsReachable: projectsReachable,
          report: report,
          hasStarted: hasStarted,
        ),
      ),
    );
  }

  /// The event agent's one-line recap of what happened, or null while there
  /// is no agent or it has not written a recap yet. `.value` keeps the last
  /// recap through a background reload, so the hero line never blinks out
  /// while a wake or sync refreshes the report.
  String? _recapOneLiner(WidgetRef ref) {
    final agent = ref
        .watch(eventAgentProvider(eventId))
        .value
        ?.mapOrNull(agent: (a) => a);
    if (agent == null) return null;
    final report = ref
        .watch(agentReportProvider(agent.agentId))
        .value
        ?.mapOrNull(agentReport: (r) => r);
    final oneLiner = report?.oneLiner?.trim();
    return (oneLiner == null || oneLiner.isEmpty) ? null : oneLiner;
  }

  Widget _resolvedView(
    BuildContext context,
    WidgetRef ref, {
    required JournalEvent entry,
    required List<JournalEntity> linked,
    required Map<String, DateTime> linkedAt,
    required Map<String, String?> imageSummaries,
    required Map<String, String?> audioSummaries,
    required Map<String, AiResponseEntry?> imageAnalyses,
    required String? recapOneLiner,
    required List<RelationshipEntry> people,
    required ProjectEntry? project,
    required bool projectsReachable,
    required TaskDocumentEntry? report,
    required bool hasStarted,
  }) {
    final category = getIt<EntitiesCacheService>().getCategoryById(
      entry.meta.categoryId,
    );
    final documentsDirectory = getIt<Directory>().path;
    final controller = ref.read(entryControllerProvider(eventId).notifier);

    final data = eventDetailDataFromEntities(
      event: entry,
      linked: linked,
      linkedAt: linkedAt,
      now: clock.now(),
      locale: Localizations.localeOf(context).toString(),
      categoryColor: colorFromCssHex(category?.color),
      categoryName: category?.name,
      fallbackTitle: context.messages.entryTypeLabelJournalEvent,
      formatTime: (moment) => TimeOfDay.fromDateTime(moment).format(context),
      imageProviderFor: (image) => FileImage(
        File(getFullImagePath(image, documentsDirectory: documentsDirectory)),
      ),
      imagePathFor: (image) =>
          getFullImagePath(image, documentsDirectory: documentsDirectory),
      // A voice memo reads as what was said — its summary, the transcript a
      // tap away — and plays from its entry, which the row opens.
      audioSummaryFor: (audio) => audioSummaries[audio.meta.id],
      imageSummaryFor: (image) => imageSummaries[image.meta.id],
    );

    Future<void> pickCategory() async {
      final result = await showCategoryPicker(
        context: context,
        title: context.messages.habitCategoryLabel,
        currentCategoryId: entry.meta.categoryId,
      );
      if (result is CategoryPicked) {
        await controller.updateCategoryId(result.category.id);
      } else if (result.isExplicitClear) {
        await controller.updateCategoryId(null);
      }
    }

    // The report as stored now, also one still loading or hidden as private.
    Future<TaskDocumentEntry?> readReport() async {
      final report =
          ref.read(eventReportProvider(eventId)) ??
          await ref.read(taskDocumentRepositoryProvider).reportOf(eventId);
      return report?.data.current == null ? null : report;
    }

    bool isHidden(TaskDocumentEntry report) =>
        (report.meta.private ?? false) &&
        !(ref.read(entitiesCacheServiceProvider)?.showPrivateEntries ?? false);

    Future<void> pickStatus() async {
      final status = await showEventStatusPicker(
        context: context,
        current: entry.data.status,
      );
      if (status == null || !context.mounted) return;
      if (status != EventStatus.completed) {
        await controller.updateEventStatus(status);
        return;
      }
      // This write says so when it fails, which the controller's does not.
      final stored = await ref
          .read(journalRepositoryProvider)
          .changeEventData(
            eventId,
            (data) =>
                data.status == status ? null : data.copyWith(status: status),
          );
      if (!context.mounted) return;
      if (!stored) {
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: context.messages.saveFailedRetry,
        );
        return;
      }
      // It is completed either way; a report is only suggested (ADR 0228).
      final report = await readReport();
      if (!context.mounted) return;
      if (report != null && (report.data.isClosed || isHidden(report))) return;
      context.showToast(
        tone: DesignSystemToastTone.success,
        title: context.messages.eventsStatusCompleted,
        description: context.messages.eventReportNudge,
        duration: const Duration(seconds: 8),
        action: ToastAction(
          label: context.messages.eventReportNudgeAction,
          onPressed: () async {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            // Read again: it can have arrived or gone while this was shown.
            final latest = await readReport();
            if (!context.mounted) return;
            if (latest == null) {
              await writeEventReportByHand(context, ref, entry);
            } else if (!isHidden(latest)) {
              beamToNamed(eventReportRoute(eventId, latest.id));
            }
          },
        ),
      );
    }

    // The language every AI-written word about the event is kept in. The
    // user's pick stands over the one the agent read from a voice memo.
    Future<void> pickLanguage() => showLanguageSelectionModal(
      context: context,
      initialLanguageCode: entry.data.languageCode,
      onSelected: (code) async {
        await controller.updateEventLanguage(code);
      },
      headerPadding: EdgeInsets.symmetric(
        vertical: context.designTokens.spacing.step3,
      ),
    );

    Future<void> confirmDelete() async {
      const deleteKey = 'deleteKey';
      final result = await showModalActionSheet<String>(
        context: context,
        title: context.messages.journalDeleteQuestion,
        actions: [
          ModalSheetAction(
            icon: LottiIcons.warning,
            label: context.messages.journalDeleteConfirm,
            key: deleteKey,
            isDestructiveAction: true,
          ),
        ],
      );
      if (result == deleteKey) {
        final deleted = await controller.delete(beamBack: true);
        // Not deleted: the event is still there, and the user is told so.
        if (!deleted && context.mounted) {
          context.showToast(
            tone: DesignSystemToastTone.error,
            title: context.messages.journalDeleteFailed,
          );
        }
      }
    }

    // Opens the shared create-entry menu scoped to this event, so a new photo
    // is linked back to it and — the first one linked — stands in as the cover
    // until the user picks one; a later photo never replaces it. Only the cover affordances use it: everything else the
    // event collects is added from the action bar along the bottom edge.
    // Through the same service as that bar's plus, so the two cannot drift.
    void addLinkedEntry() => ref
        .read(entryCreationServiceProvider)
        .showCreateEntryModal(
          context,
          linkedFromId: eventId,
          categoryId: entry.meta.categoryId,
        );

    // The event's linked photos, any of which can become the cover. Only wired
    // up (via onChangeCover) once a cover exists, which implies at least one
    // linked photo — so the picker always has something to choose from.
    final linkedImages = linked.whereType<JournalImage>().toList();

    final entryIds = [for (final item in linked) item.meta.id];

    // Opens a sheet to pick a different linked photo as the cover (or add a new
    // one).
    void changeCover() {
      showEventCoverPicker(
        context: context,
        currentCoverId: entry.data.coverArtId,
        choices: [
          for (final image in linkedImages)
            EventCoverChoice(
              id: image.meta.id,
              image: FileImage(
                File(
                  getFullImagePath(
                    image,
                    documentsDirectory: documentsDirectory,
                  ),
                ),
              ),
            ),
        ],
        onSelect: controller.updateEventCover,
        onAddPhoto: addLinkedEntry,
      );
    }

    // Picks who was there and writes only the difference.
    Future<void> editPeople() => editPeopleOnEntry(
      context: context,
      timeline: ref.read(personTimelineRepositoryProvider),
      entryId: eventId,
      currentIds: {for (final person in people) person.meta.id},
      title: context.messages.eventsPeoplePickerTitle,
      saveFailedMessage: context.messages.eventsPeopleSaveFailed,
    );

    // Opens the entry inside the Events tab, over this event, so back comes
    // here rather than to the Logbook. The route carries the event, which
    // the entry page gets as its linkedFromId for the confirmed unlink.
    void openTimelineEntry(String entryId) =>
        beamToNamed('/events/$eventId/entries/$entryId');

    // Takes an entry off the event — the wrong photo added — once confirmed,
    // with the question the entry page's Unlink asks. Only the link goes:
    // the entry keeps its category, its analyses and its other links, and
    // the timeline drops its row as the links re-read.
    Future<void> confirmUnlink(String entryId) async {
      const unlinkKey = 'unlinkKey';
      final result = await showModalActionSheet<String>(
        context: context,
        title: context.messages.journalUnlinkQuestion,
        actions: [
          ModalSheetAction(
            icon: LottiIcons.linkOff,
            label: context.messages.journalUnlinkConfirm,
            key: unlinkKey,
            isDestructiveAction: true,
          ),
        ],
      );
      if (result != unlinkKey) return;
      await ref
          .read(linkedEntriesControllerProvider(eventId).notifier)
          .removeLink(toId: entryId);
    }

    // A photo opens what it was seen as — its newest analysis — with the
    // photo's entry one tap further; a photo not analysed yet opens its entry
    // straight away, where the analysis can be run.
    void openPhoto(String imageId) {
      final analysis = imageAnalyses[imageId];
      final photo = data.timeline
          .expand((entry) => entry.photos)
          .where((photo) => photo.id == imageId)
          .firstOrNull;
      final text = analysis?.data.response.trim();
      if (analysis == null || photo == null || text == null || text.isEmpty) {
        openTimelineEntry(imageId);
        return;
      }
      showEventPhotoAnalysis(
        context: context,
        analysis: EventPhotoAnalysis(
          photo: photo,
          analysis: text,
          oneLiner: analysis.data.oneLiner,
        ),
        onOpenEntry: () => openTimelineEntry(imageId),
      );
    }

    Future<void> share() async {
      final reportText = report == null
          ? null
          : ref
                .read(
                  taskDocumentCurrentVersionProvider((
                    taskId: eventId,
                    documentId: report.id,
                  )),
                )
                .value
                ?.data
                .markdown;
      await showEventShareSheet(
        context: context,
        eventId: eventId,
        source: eventShareSourceOf(
          event: entry,
          linked: linked,
          linkedAt: linkedAt,
          people: people,
          report: report,
          reportText: reportText,
          fallbackTitle: context.messages.entryTypeLabelJournalEvent,
          locale: Localizations.localeOf(context).toString(),
          formatTime: (moment) =>
              TimeOfDay.fromDateTime(moment).format(context),
          photoPath: (photo) =>
              getFullImagePath(photo, documentsDirectory: documentsDirectory),
          said: (recording) =>
              audioSummaries[recording.meta.id] ??
              recording.entryText?.plainText,
          captionOf: (photo) => imageSummaries[photo.meta.id],
        ),
      );
    }

    final showInTunnel = watchTunnelWayIn(
      ref,
      tunnelFilterPath(TunnelFilter(TunnelFilterKind.event, eventId)),
    );
    final isInTunnel =
        tunnelHolds(entry, clock.now()) &&
        (!(entry.meta.private ?? false) ||
            (ref.read(entitiesCacheServiceProvider)?.showPrivateEntries ??
                false));

    return EventDetailView(
      data: data,
      people: [for (final person in people) eventPersonFor(person)],
      onOpenPerson: (personId) => beamToNamed('/people/$personId'),
      onEditPeople: editPeople,
      project: project == null
          ? null
          : (id: project.meta.id, title: project.data.title),
      onOpenProject: project != null && projectsReachable
          ? () => beamToNamed('/projects/${project.meta.id}')
          : null,
      // Without the Projects tab there is nothing to put it into, but it can
      // still be taken out.
      onEditProject: project == null && !projectsReachable
          ? null
          : () => showEventProjectPicker(
              context: context,
              eventId: eventId,
              categoryId: entry.meta.categoryId,
              currentProjectId: project?.meta.id,
            ),
      recapOneLiner: recapOneLiner,
      // The agent's recap on the summary card tasks, projects and goals
      // share, with its proposals below.
      aiSummaryCard: EventAiSummaryCard(
        key: const ValueKey('event-ai-summary'),
        eventId: eventId,
        categoryId: entry.meta.categoryId,
        fallbackSummary: data.summary,
        consent: entry.isHeldFromModels
            ? EventConsentCard(event: entry, photoCount: linkedImages.length)
            : null,
      ),
      // Once it has started: a report tells what happened.
      report:
          report != null ||
              entry.data.status == EventStatus.completed ||
              (entry.data.status.tookPlace && hasStarted)
          ? EventReportSection(
              key: const ValueKey('event-report'),
              event: entry,
            )
          : null,
      onBack: () => Navigator.of(context).maybePop(),
      onRenameTitle: controller.updateEventTitle,
      onTapCategory: pickCategory,
      onTapStatus: pickStatus,
      onTapLanguage: pickLanguage,
      onTapDateTime: () =>
          EntryDateTimeMultiPageModal.show(context: context, entry: entry),
      onSetRating: controller.updateRating,
      onSetNovelty: controller.updateEventNovelty,
      onAddCover: addLinkedEntry,
      onChangeCover: data.card.coverImage == null ? null : changeCover,
      onSetCover: controller.updateEventCover,
      onDelete: confirmDelete,
      onShowInTunnel: isInTunnel ? showInTunnel : null,
      onShare: data.timeline.isEmpty && report == null ? null : share,
      onOpenTimelineEntry: openTimelineEntry,
      onOpenPhoto: openPhoto,
      onUnlinkTimelineEntry: confirmUnlink,
      onOpenTask: (taskId) => beamToNamed('/tasks/$taskId'),
      // The one place the event grows from: a task linked to it, a voice
      // memo, or the Add sheet for the rest — the same bar an entry's page
      // ends in, so what was learnt there carries over.
      bottomBar: EntryActionBar(
        entry: entry,
        // The task bar's AI bars and their caption, for a run on anything
        // the event holds: a photo analysed, a voice memo transcribed.
        topSlot: EventAiRunning(eventId: eventId, entryIds: entryIds),
        bottomSlot: EventAiRunning(
          eventId: eventId,
          entryIds: entryIds,
          isLabel: true,
        ),
      ),
    );
  }
}
