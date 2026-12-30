import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/ai/backfill/inference_backfill_queue.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/journal/create/create_entry.dart'
    as create_entry;
import 'package:lotti/features/journal/repository/clipboard_images.dart';
import 'package:lotti/features/journal/repository/clipboard_repository.dart';
import 'package:lotti/features/journal/ui/widgets/create/create_entry_action_modal.dart';
import 'package:lotti/features/speech/state/recording_session.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/image_analysis_trigger.dart';
import 'package:lotti/logic/image_import.dart' as image_import;
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/logic/repositories/entry_category_move.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/task_focus_controller.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/services/time_service.dart';
import 'package:material_ui/material_ui.dart';

/// Service for creating journal entries with dependency injection support.
/// This service wraps the global entry creation functions to make them
/// testable via Riverpod provider overrides.
class EntryCreationService {
  new({required this._domainLogger, this._ref});

  /// Receives the failures of the entry-creation paths this service wraps.
  final DomainLogger _domainLogger;

  /// Provider container ref captured by [entryCreationServiceProvider].
  /// Optional so the service can still be instantiated bare in
  /// non-Riverpod contexts (e.g. unit tests that target a single
  /// method); methods that need it document the requirement.
  final Ref? _ref;

  /// Creates a text entry and optionally navigates to it.
  /// Returns the created entry or null if creation failed.
  Future<JournalEntity?> createTextEntry({
    String? linkedId,
    String? categoryId,
  }) async {
    final entry = await JournalRepository.createTextEntry(
      const EntryText(plainText: ''),
      linkedId: linkedId,
      categoryId: categoryId,
      started: DateTime.now(),
    );

    if (linkedId == null && entry != null) {
      beamToNamed('/journal/${entry.meta.id}');
    }

    return entry;
  }

  /// Creates a timer entry and starts the timer if linked to a parent entry.
  /// Returns the created timer entry or null if creation failed.
  Future<JournalEntity?> createTimerEntry({JournalEntity? linked}) async {
    final timerItem = await createTextEntry(
      linkedId: linked?.meta.id,
      categoryId: linked?.meta.categoryId,
    );
    if (linked != null) {
      if (timerItem != null) {
        await getIt<TimeService>().start(timerItem, linked);
      }
    }
    return timerItem;
  }

  /// Creates a task linked to [linkedId] and categorized by [categoryId],
  /// hands it the category's default agent, and opens it — the one journey
  /// the Add sheet's task row and the entry action bar share. Returns the
  /// task, or null when creation failed, in which case nothing is opened.
  ///
  /// The agent assignment is fire-and-forget (it logs its own failures) so
  /// the task page opens without waiting on it. Reading the agent service
  /// through this service's own [Ref] rather than a widget's lets a caller
  /// that the navigation unmounts — the entry action bar — await this safely.
  /// If the whole profile goes away during the write, return its result
  /// without assigning an agent or opening the task in the new profile.
  Future<Task?> createTaskAndOpen({
    String? linkedId,
    String? categoryId,
  }) async {
    final ref = _ref;
    if (ref == null) return null;
    final task = await ref
        .read(create_entry.taskCreatorProvider)
        .createTask(
          linkedId: linkedId,
          categoryId: categoryId,
        );
    if (task == null || !ref.mounted) return task;
    unawaited(
      create_entry.autoAssignCategoryAgentWith(
        ref.read(taskAgentServiceProvider),
        task,
        domainLogger: _domainLogger,
      ),
    );
    beamToNamed('/tasks/${task.meta.id}');
    return task;
  }

  /// Starts a take on the recording strip, linked to [linkedId] and filed
  /// under [categoryId] — at once, with no sheet in between. A take already
  /// running for [linkedId] is not started again.
  ///
  /// Completes with the audio entry's id once the take is committed, or
  /// null when it is discarded, undone or never started — or when the
  /// service has no [Ref] to reach the recorder through.
  Future<String?> startRecording({
    String? linkedId,
    String? categoryId,
  }) async {
    final ref = _ref;
    if (ref == null) return null;
    return ref
        .read(recordingSessionProvider)
        .start(linkedId: linkedId, categoryId: categoryId);
  }

  /// Creates a checklist linked to [task]. Reads
  /// `checklistRepositoryProvider` via the service's own [Ref] so
  /// callers don't have to thread a [WidgetRef] through — and so tests
  /// can stub the service without needing a `WidgetRef` fallback
  /// (`WidgetRef` is sealed in Riverpod 3 and can't be mocked).
  ///
  /// Asks the task's page to show the new checklist, ready to type in.
  ///
  /// Requires the service to have been constructed with a [Ref] — i.e.
  /// obtained via [entryCreationServiceProvider]. Returns null if not.
  Future<JournalEntity?> createChecklist({required Task task}) async {
    final ref = _ref;
    if (ref == null) return null;
    final result = await ref
        .read(checklistRepositoryProvider)
        .createChecklist(taskId: task.id);
    final checklist = result.checklist;
    // The write stands when the profile went away meanwhile; no page is left
    // to scroll.
    if (checklist != null && ref.mounted) {
      ref
          .read(taskFocusControllerProvider(task.id).notifier)
          .publishNewChecklistFocus(checklist.id);
    }
    return checklist;
  }

  /// Opens the platform image picker and imports the selected images. A
  /// photo the journal already held is linked to [linkedId] again rather
  /// than imported, and catches up through [catchUpExistingImage].
  Future<void> importImage(
    BuildContext context, {
    String? linkedId,
    String? categoryId,
    ImageAnalysisTrigger? analysisTrigger,
  }) {
    return image_import.importImageAssets(
      context,
      linkedId: linkedId,
      categoryId: categoryId,
      analysisTrigger: analysisTrigger,
      onExisting: catchUpExistingImage(linkedId),
    );
  }

  /// Adds the image on the clipboard as an entry linked to [linkedId], and
  /// says so in a toast when there was none to add or adding it failed.
  Future<void> pasteImage(
    BuildContext context, {
    String? linkedId,
    String? categoryId,
    ImageAnalysisTrigger? analysisTrigger,
  }) async {
    final ref = _ref;
    if (ref == null) return;
    // Read before the first await: the menu the paste was tapped in closes
    // meanwhile.
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.messages.addActionPasteImageFailed;
    image_import.ImportedImage? pasted;
    try {
      pasted = await importClipboardImage(
        ref.read(clipboardImageReaderProvider),
        linkedId: linkedId,
        categoryId: categoryId,
        analysisTrigger: analysisTrigger,
      );
    } catch (exception, stackTrace) {
      _domainLogger.error(
        LogDomain.persistence,
        exception,
        stackTrace: stackTrace,
        subDomain: 'pasteImage',
      );
    }
    if (pasted == null && messenger.mounted) {
      messenger.showDesignSystemToast(
        tone: DesignSystemToastTone.error,
        title: failed,
      );
    }
  }

  /// What a picture the journal already held, linked to [subjectId] again by
  /// an import, goes through to catch up with a new one: it is filed in
  /// [subjectId]'s category when it is in none, in turn with the subject's
  /// category moves ([EntryCategoryMove.adoptInto]), then gets the analysis
  /// [subjectId]'s automation would have run, when it has none — the
  /// automatic trigger only fires for a picture an import created. Only that
  /// picture is queued, and only what the subject's category consents to
  /// ([InferenceBackfillQueue.enqueueAllMissing]). Null without a subject,
  /// or without a [Ref].
  Future<void> Function(String entryId)? catchUpExistingImage(
    String? subjectId,
  ) {
    final ref = _ref;
    if (ref == null || subjectId == null) return null;
    // Read when a picked photo turns out to exist, not when the picker opens.
    // A scope torn down before or during a step (a profile switch), or any
    // other failure, ends this photo's catch-up quietly and is logged, so the
    // picker carries on with the photos left.
    return (entryId) async {
      try {
        if (!ref.mounted) return;
        await ref
            .read(entryCategoryMoveProvider)
            .adoptInto(entryId, subjectId: subjectId);
        if (!ref.mounted) return;
        await ref
            .read(inferenceBackfillQueueProvider.notifier)
            .enqueueAllMissing(subjectId, entryId: entryId);
      } catch (exception, stackTrace) {
        _domainLogger.error(
          LogDomain.persistence,
          exception,
          stackTrace: stackTrace,
          subDomain: 'catchUpExistingImage',
        );
      }
    };
  }

  /// Opens the "create entry" menu modal — the long-tail items the task
  /// action bar's primary affordances do not expose.
  ///
  /// [imageAnalysisTrigger] replaces the automatic image analysis for the
  /// sheet's image rows (import, screenshot, paste) — for a host whose images
  /// are analysed on another subject's terms, as a check-in's are on its
  /// person's.
  Future<void> showCreateEntryModal(
    BuildContext context, {
    String? linkedFromId,
    String? categoryId,
    ImageAnalysisTrigger? imageAnalysisTrigger,
    JournalEntity? host,
  }) {
    return CreateEntryModal.show(
      context: context,
      linkedFromId: linkedFromId,
      categoryId: categoryId,
      imageAnalysisTrigger: imageAnalysisTrigger,
      host: host,
    );
  }
}

/// Provider for the entry creation service.
/// Can be overridden in tests to mock entry creation behavior.
final entryCreationServiceProvider = Provider<EntryCreationService>((ref) {
  return EntryCreationService(
    domainLogger: ref.watch(domainLoggerProvider),
    ref: ref,
  );
});
