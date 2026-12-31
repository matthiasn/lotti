import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_modal.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/state/journal_detail_slots.dart';
import 'package:lotti/features/journal/ui/widgets/create/create_entry_items.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/image_analysis_trigger.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/platform.dart';
import 'package:material_ui/material_ui.dart';

/// What a row has done once the sheet it stands in is gone: it closes the sheet
/// with this, and is given the page the sheet was opened from.
typedef CreateEntryFollowUp = Future<void> Function(BuildContext host);

/// The "Add" sheet — the second of the app's two action modals, on the shared
/// [DsActionModal] shell.
///
/// A menu of "create entry" actions (text, checklist, audio, task, event,
/// timer, image import/screenshot/paste), and on a task, documents and pull
/// requests. On a task page it is the one way to the first checklist, linked
/// task, pull request or document.
///
/// `linkedFromId`/`categoryId` are threaded into each action so created
/// entities are linked to and categorized like the host; an
/// `imageAnalysisTrigger`, when given, replaces the automatic image analysis
/// in the image rows. Visibility is
/// resolved *before* the list is assembled — platform gating, config flags,
/// task-host checks all happen in [_CreateEntryMenuList] —
/// so the sheet's rhythm can never be spent on a row that declined to render.
///
/// On a task host the order mirrors the first-run card's writing-first
/// priority (note, checklist, voice note) and the Timer row stands down: the
/// page's Track time pill is the same action under its own name, and one
/// action gets one home — the same dedupe rationale the compact action bar
/// documents.
class CreateEntryModal {
  /// [host], when the caller already holds the entity behind
  /// [linkedFromId], decides the host-dependent rows at once instead of
  /// after a lookup — so no row the host leaves out shows meanwhile.
  static Future<void> show({
    required BuildContext context,
    required String? linkedFromId,
    required String? categoryId,
    ImageAnalysisTrigger? imageAnalysisTrigger,
    JournalEntity? host,
  }) async {
    final then = await DsActionModal.show<CreateEntryFollowUp>(
      context: context,
      title: context.messages.createEntryTitle,
      builder: (modalContext) => _CreateEntryMenuList(
        linkedFromId: linkedFromId,
        categoryId: categoryId,
        imageAnalysisTrigger: imageAnalysisTrigger,
        knownHost: host,
      ),
    );
    if (then != null && context.mounted) await then(context);
  }
}

/// Builds the list of create entry items.
class _CreateEntryMenuList extends ConsumerWidget {
  const new({
    required this.linkedFromId,
    required this.categoryId,
    this.imageAnalysisTrigger,
    this.knownHost,
  });

  final String? linkedFromId;
  final String? categoryId;
  final ImageAnalysisTrigger? imageAnalysisTrigger;

  /// The host as the caller holds it; looked up by [linkedFromId] otherwise.
  final JournalEntity? knownHost;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final linkedFromId = this.linkedFromId;
    final categoryId = this.categoryId;
    // Every visibility decision lands here, before the list exists. Letting
    // an item collapse itself to a SizedBox after being listed is how the
    // sheet used to close on an orphan rule under a row that wasn't there.
    final id = linkedFromId;
    final host =
        knownHost ??
        (id == null
            ? null
            : ref.watch(entryControllerProvider(id)).value?.entry);
    final hostIsTask = host is Task;
    // A project's own page: time is tracked on its tasks, and a task linked
    // from here would not be one of them — the project adds those itself.
    final hostIsProject = host is ProjectEntry;
    final enableEvents =
        ref
            .watch(configFlagProvider(enableEventsFlag))
            .unwrapPrevious()
            .value ??
        false;
    // Rows the features above the journal offer on a task: a document and a
    // pull request. Each builder decides whether its row shows.
    final slots = ref.watch(journalDetailSlotsProvider);
    final taskActions = [
      if (id != null && hostIsTask)
        for (final action in slots.taskCreateActions) ?action(ref, id),
    ];

    return DsActionModalList(
      children: [
        // Writing first — the same priority the task page's first-run card
        // teaches: type it down, structure it, say it. The long tail follows.
        CreateTextItem(linkedFromId, categoryId: categoryId, host: host),
        if (hostIsTask) CreateChecklistItem(linkedFromId),
        CreateAudioItem(linkedFromId, categoryId: categoryId),
        if (id != null && hostIsTask)
          ?slots.linkedTaskAction?.call(ref, id)
        else if (!hostIsProject)
          CreateTaskItem(linkedFromId, categoryId: categoryId),
        if (enableEvents) CreateEventItem(linkedFromId, categoryId: categoryId),
        // A moment stands for itself, so it is only offered where nothing is
        // linked.
        if (enableEvents && linkedFromId == null)
          ?slots.momentAction?.call(ref, categoryId),
        // On a task host the Track time pill IS the timer — offering it here
        // a second time under a different name taxed every user with a
        // synonym.
        if (linkedFromId != null && !hostIsTask && !hostIsProject)
          CreateTimerItem(linkedFromId),
        if (isMacOS || isMobile || isLinux || isWindows)
          ImportImageItem(
            linkedFromId,
            categoryId: categoryId,
            analysisTrigger: imageAnalysisTrigger,
          ),
        if (isMacOS || isMobile || isLinux || isWindows)
          ImportVideoItem(linkedFromId, categoryId: categoryId),
        if (isMacOS || isLinux)
          CreateScreenshotItem(
            linkedFromId,
            categoryId: categoryId,
            analysisTrigger: imageAnalysisTrigger,
          ),
        PasteImageItem(
          linkedFromId,
          categoryId: categoryId,
          analysisTrigger: imageAnalysisTrigger,
        ),
        ...taskActions,
      ],
    );
  }
}
