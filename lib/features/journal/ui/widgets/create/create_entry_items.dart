import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/features/ai/helpers/automatic_image_analysis_trigger.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_row.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/create/create_entry.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/state/image_paste_controller.dart';
import 'package:lotti/features/journal/state/journal_focus_controller.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/journal/ui/create/entry_creation_service.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/image_analysis_trigger.dart';
import 'package:lotti/logic/image_import.dart';
import 'package:lotti/logic/video_import.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/task_focus_controller.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

// Constants for timer auto-scroll polling behavior
const _kTimerScrollPollInterval = Duration(milliseconds: 100);
const _kTimerScrollMaxAttempts = 30;
const _kTimerScrollInitialDelay = Duration(milliseconds: 200);

/// Create-menu item that creates an event linked to `linkedFromId`. The
/// `enableEvents` config-flag gate lives in the menu list, which resolves all
/// visibility before assembling rows. On success, navigates to the new
/// event's detail page.
class CreateEventItem extends ConsumerWidget {
  const new(
    this.linkedFromId, {
    this.categoryId,
    super.key,
  });

  final String? linkedFromId;
  final String? categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DsActionRow(
      tone: DsActionRowTone.accent,
      icon: LottiIcons.calendar,
      title: context.messages.addActionAddEvent,
      subtitle: context.messages.addActionAddEventHint,
      // Chevron for the same reason as the task row: creates, then opens.
      trailing: DsActionRowTrailing.chevron,
      onTap: () async {
        final event = await createEvent(
          linkedId: linkedFromId,
          categoryId: categoryId,
        );
        if (!context.mounted) {
          return;
        }
        if (event != null) {
          unawaited(autoAssignCategoryEventAgent(ref, event));
          beamToNamed('/events/${event.meta.id}');
        }
        Navigator.of(context).pop();
      },
    );
  }
}

/// Create-menu item that creates a task linked to `linkedFromId`, kicks off
/// auto-assignment of a category agent, and navigates to the new task — all
/// through `EntryCreationService.createTaskAndOpen`.
class CreateTaskItem extends ConsumerWidget {
  const new(
    this.linkedFromId, {
    this.categoryId,
    super.key,
  });

  final String? linkedFromId;
  final String? categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final linked = linkedFromId != null;
    return DsActionRow(
      tone: DsActionRowTone.accent,
      // `add_task`, not `task_alt`: the row creates a task, and the ticked
      // circle of `task_alt` painted "done" in the accent that elsewhere
      // means "create" — glyph and colour disagreeing about the verb.
      icon: LottiIcons.addTask,
      // The relationship rides the TITLE, not just the subtitle — titles are
      // what get scanned, and inside a task page a bare "Add a task" is
      // ambiguous three ways (sibling? subtask? edit this one?). From the
      // journal list the created task stands alone and "linked" would lie,
      // so unlinked hosts keep the plain verb.
      title: linked
          ? context.messages.addActionCreateLinkedTask
          : context.messages.addActionCreateTask,
      subtitle: linked
          ? context.messages.addActionCreateLinkedTaskHint
          : context.messages.addActionCreateTaskHint,
      // Chevron, not plus: this row navigates to the task it creates, and by
      // the page's own glyph rule an action that takes you somewhere else is
      // chevron-class — the "+" claimed create-in-place for a teleport.
      trailing: DsActionRowTrailing.chevron,
      onTap: () async {
        // Create, assign the category's default agent, open — the same
        // journey the entry action bar's Add a task takes, so the two never
        // drift. The sheet closes behind the task page.
        await ref
            .read(entryCreationServiceProvider)
            .createTaskAndOpen(
              linkedId: linkedFromId,
              categoryId: categoryId,
            );
        if (context.mounted) {
          Navigator.of(context).pop();
        }
      },
    );
  }
}

/// Adds a checklist to the host task. Only renders when the FAB sits on a
/// task detail page — i.e. when the entry resolved from `linkedFromId` is a
/// `Task`. On other surfaces (journal list, non-task entry details) it
/// disappears so the menu doesn't offer an action that would have nowhere
/// to attach.
class CreateChecklistItem extends ConsumerWidget {
  const new(
    this.linkedFromId, {
    super.key,
  });

  final String? linkedFromId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = linkedFromId;
    if (id == null) return const SizedBox.shrink();
    final entry = ref.watch(entryControllerProvider(id)).value?.entry;
    if (entry is! Task) return const SizedBox.shrink();

    return DsActionRow(
      tone: DsActionRowTone.accent,
      icon: LottiIcons.checkAll,
      // The same strings the first-run card uses for the same action — one
      // action, one name AND one explanation, on every surface that offers
      // it.
      title: context.messages.taskFirstRunAddChecklist,
      subtitle: context.messages.taskFirstRunAddChecklistHint,
      trailing: DsActionRowTrailing.add,
      onTap: () async {
        await ref
            .read(entryCreationServiceProvider)
            .createChecklist(task: entry);
        if (!context.mounted) return;
        Navigator.of(context).pop();
      },
    );
  }
}

/// Create-menu item that starts a take on the recording strip for a new
/// audio entry linked to `linkedFromId`.
class CreateAudioItem extends ConsumerWidget {
  const new(
    this.linkedFromId, {
    this.categoryId,
    super.key,
  });

  final String? linkedFromId;
  final String? categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entryCreationService = ref.read(entryCreationServiceProvider);

    return DsActionRow(
      tone: DsActionRowTone.accent,
      icon: LottiIcons.mic,
      // The card's string, its chevron AND its subtitle: the
      // does-tapping-start-recording ambiguity belongs to the action, not to
      // the surface it appears on.
      title: context.messages.taskFirstRunRecordAudio,
      subtitle: context.messages.taskFirstRunRecordAudioHint,
      trailing: DsActionRowTrailing.chevron,
      onTap: () {
        Navigator.of(context).pop();
        entryCreationService
            .startRecording(linkedId: linkedFromId, categoryId: categoryId)
            .ignore();
      },
    );
  }
}

/// Create-menu item that starts a new timer entry linked to `linkedFromId`.
///
/// After creation it polls the parent's linked-entries list and, once the new
/// timer appears, publishes a focus intent to auto-scroll to it — fire-and-
/// forget so navigation is never blocked (see `_waitForTimerAndScroll`).
class CreateTimerItem extends ConsumerWidget {
  const new(
    this.linkedFromId, {
    super.key,
  });

  final String linkedFromId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final linked = ref
        .watch(entryControllerProvider(linkedFromId))
        .value
        ?.entry;
    final entryCreationService = ref.read(entryCreationServiceProvider);

    return DsActionRow(
      tone: DsActionRowTone.accent,
      icon: LottiIcons.timer,
      // Verb + subtitle, because "Timer" alone never said the clock starts
      // the moment the row is tapped.
      title: context.messages.addActionStartTimer,
      subtitle: context.messages.addActionStartTimerHint,
      trailing: DsActionRowTrailing.add,
      onTap: () async {
        final timerEntry = await entryCreationService.createTimerEntry(
          linked: linked,
        );
        if (!context.mounted) return;

        // Capture the container before popping so we can continue to access providers
        // after this widget is disposed
        final container = ProviderScope.containerOf(context, listen: false);

        Navigator.of(context).pop();

        // Auto-scroll to the newly created timer entry
        if (timerEntry != null && linked != null) {
          // Wait for LinkedEntriesController to update with the new timer before scrolling
          // Fire-and-forget: scrolling is a best-effort operation that shouldn't block navigation
          _waitForTimerAndScroll(
            container: container,
            parentId: linked.meta.id,
            timerEntryId: timerEntry.meta.id,
            isTask: linked is Task,
          );
        }
      },
    );
  }
}

/// Create-menu item that creates an empty text entry linked to `linkedFromId`.
class CreateTextItem extends ConsumerWidget {
  const new(
    this.linkedFromId, {
    this.categoryId,
    this.host,
    super.key,
  });

  /// The host as the sheet holds it; looked up by [linkedFromId] otherwise,
  /// which may still be pending when the row is tapped.
  final JournalEntity? host;

  final String? linkedFromId;
  final String? categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entryCreationService = ref.read(entryCreationServiceProvider);
    final id = linkedFromId;
    final host =
        this.host ??
        (id == null
            ? null
            : ref.watch(entryControllerProvider(id)).value?.entry);

    return DsActionRow(
      tone: DsActionRowTone.accent,
      icon: LottiIcons.note,
      // The first-run card's string — "Text Entry" and "Write a note" were
      // the same action wearing two names one tap apart.
      title: context.messages.taskFirstRunWriteNote,
      subtitle: context.messages.taskFirstRunWriteNoteHint,
      trailing: DsActionRowTrailing.add,
      onTap: () async {
        final entry = await entryCreationService.createTextEntry(
          linkedId: linkedFromId,
          categoryId: categoryId,
        );
        // Same journey as the first-run card's row: on a task host the new
        // note lands in the linked entries below the fold, so without the
        // focus publish this label silently minted an off-screen empty note
        // — the documented dead-button flow the card row exists to avoid
        // (task_first_run_actions.dart). Non-task hosts scroll via their own
        // journal focus elsewhere; publishing is task-scoped.
        final id = linkedFromId;
        if (entry != null && id != null && host is Task) {
          ref
              .read(taskFocusControllerProvider(id).notifier)
              .publishTaskFocus(entryId: entry.meta.id);
        }
        // A project's page has no editor to land in: the note opens on its
        // own page, linked to the project and in its timeline.
        if (entry != null && host is ProjectEntry) {
          beamToNamed('/journal/${entry.meta.id}');
        }
        if (context.mounted) {
          Navigator.of(context).pop();
        }
      },
    );
  }
}

/// Create-menu item that imports image(s) from the gallery/file picker as
/// entries linked to `linkedFromId`, passing each through the automatic image
/// analysis trigger. Only listed on macOS and mobile (see the menu list).
class ImportImageItem extends ConsumerWidget {
  const new(
    this.linkedFromId, {
    this.categoryId,
    this.analysisTrigger,
    super.key,
  });

  final String? linkedFromId;
  final String? categoryId;

  /// Replaces the automatic image analysis when given.
  final ImageAnalysisTrigger? analysisTrigger;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DsActionRow(
      tone: DsActionRowTone.accent,
      // Outlined, matching the stroke weight of every other leading glyph in
      // the sheet — the filled library icon was the one row shouting in
      // solid teal.
      icon: LottiIcons.photoLibrary,
      title: context.messages.addActionImportImage,
      subtitle: context.messages.addActionImportImageHint,
      // Chevron: the tap opens a gallery / file picker, not a direct create.
      trailing: DsActionRowTrailing.chevron,
      onTap: () async {
        await importImagesForPlatform(
          context,
          linkedId: linkedFromId,
          categoryId: categoryId,
          analysisTrigger:
              analysisTrigger ??
              ref.read(automaticImageAnalysisTriggerProvider),
          onExisting: ref
              .read(entryCreationServiceProvider)
              .catchUpExistingImage(linkedFromId),
        );
        if (context.mounted) {
          Navigator.of(context).pop();
        }
      },
    );
  }
}

/// Create-menu item that imports videos from the gallery or a file dialog as
/// entries linked to `linkedFromId`.
class ImportVideoItem extends ConsumerWidget {
  const new(this.linkedFromId, {this.categoryId, super.key});

  final String? linkedFromId;
  final String? categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DsActionRow(
      tone: DsActionRowTone.accent,
      icon: LottiIcons.video,
      title: context.messages.addActionImportVideo,
      subtitle: context.messages.addActionImportImageHint,
      trailing: DsActionRowTrailing.chevron,
      onTap: () async {
        await ref
            .read(videoImporterProvider)
            .importForPlatform(
              context,
              linkedId: linkedFromId,
              categoryId: categoryId,
            );
        if (context.mounted) Navigator.of(context).pop();
      },
    );
  }
}

/// Create-menu item that captures a screenshot as an entry linked to
/// `linkedFromId` and runs the automatic image analysis trigger on it. Only
/// listed on the desktop platforms that support capture (macOS, Linux).
class CreateScreenshotItem extends ConsumerWidget {
  const new(
    this.linkedFromId, {
    this.categoryId,
    this.analysisTrigger,
    super.key,
  });

  final String? linkedFromId;
  final String? categoryId;

  /// Replaces the automatic image analysis when given.
  final ImageAnalysisTrigger? analysisTrigger;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DsActionRow(
      tone: DsActionRowTone.accent,
      icon: LottiIcons.screenshot,
      title: context.messages.addActionAddScreenshot,
      // Says what is captured (the screen) and where it goes — the row's
      // one-word ancestor scared cautious users off entirely.
      subtitle: context.messages.addActionAddScreenshotHint,
      trailing: DsActionRowTrailing.add,
      onTap: () {
        // Pop FIRST, then capture: the subtitle promises exactly this order,
        // and capturing with the sheet still up would put the sheet itself
        // in the shot. Values are read before the pop disposes this ref.
        final trigger =
            analysisTrigger ?? ref.read(automaticImageAnalysisTriggerProvider);
        Navigator.of(context).pop();
        unawaited(
          createScreenshot(
            linkedId: linkedFromId,
            categoryId: categoryId,
            analysisTrigger: trigger,
          ),
        );
      },
    );
  }
}

/// Create-menu item that pastes image(s) from the clipboard as entries linked
/// to `linkedFromId`. The clipboard-has-an-image gate lives in the menu list
/// ([ImagePasteController]), which resolves all visibility before assembling
/// rows — this widget only renders when a paste is actually possible.
class PasteImageItem extends ConsumerWidget {
  const new(
    this.linkedFromId, {
    this.categoryId,
    this.analysisTrigger,
    super.key,
  });

  final String? linkedFromId;
  final String? categoryId;

  /// Replaces the automatic image analysis when given.
  final ImageAnalysisTrigger? analysisTrigger;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = imagePasteControllerProvider((
      linkedFromId: linkedFromId,
      categoryId: categoryId,
    ));

    return DsActionRow(
      tone: DsActionRowTone.accent,
      icon: LottiIcons.copy,
      title: context.messages.addActionAddImageFromClipboard,
      subtitle: context.messages.addActionAddImageFromClipboardHint,
      trailing: DsActionRowTrailing.add,
      onTap: () async {
        // Read before the pop disposes this ref.
        final notifier = ref.read(provider.notifier);
        Navigator.of(context).pop();
        await notifier.paste(analysisTrigger: analysisTrigger);
      },
    );
  }
}

/// Waits for the timer entry to appear in LinkedEntriesController, then publishes focus intent
void _waitForTimerAndScroll({
  required ProviderContainer container,
  required String parentId,
  required String timerEntryId,
  required bool isTask,
}) {
  // Poll the LinkedEntriesController to check if the timer entry has appeared
  var attempts = 0;

  void checkAndScroll() {
    if (attempts >= _kTimerScrollMaxAttempts) {
      container
          .read(domainLoggerProvider)
          .log(
            LogDomain.navigation,
            'Failed to find timer entry $timerEntryId after '
            '$_kTimerScrollMaxAttempts attempts',
            subDomain: 'CreateEntryItems',
            level: InsightLevel.warn,
          );
      return;
    }

    attempts++;

    // Check if the timer entry is in the linked entries
    final linkedEntries = container
        .read(linkedEntriesControllerProvider(parentId))
        .value;

    if (linkedEntries != null &&
        linkedEntries.any((link) => link.toId == timerEntryId)) {
      // Timer entry found! Publish focus intent
      if (isTask) {
        container
            .read(taskFocusControllerProvider(parentId).notifier)
            .publishTaskFocus(
              entryId: timerEntryId,
              alignment: kDefaultScrollAlignment,
            );
      } else {
        container
            .read(journalFocusControllerProvider(parentId).notifier)
            .publishJournalFocus(
              entryId: timerEntryId,
              alignment: kDefaultScrollAlignment,
            );
      }
    } else {
      // Not found yet, try again
      Future.delayed(_kTimerScrollPollInterval, checkAndScroll);
    }
  }

  // Start polling after a short delay to allow database write to complete
  Future.delayed(_kTimerScrollInitialDelay, checkAndScroll);
}
