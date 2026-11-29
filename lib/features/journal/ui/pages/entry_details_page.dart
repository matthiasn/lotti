import 'package:flutter/rendering.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/ai/helpers/automatic_image_analysis_trigger.dart';
import 'package:lotti/features/ai/ui/animation/ai_running_animation.dart';
import 'package:lotti/features/ai/ui/animation/ai_running_label.dart';
import 'package:lotti/features/checklist/ui/correction_undo_snackbar.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/ds_surface_elevation.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/state/journal_detail_slots.dart';
import 'package:lotti/features/journal/state/journal_focus_controller.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/journal/state/task_app_bar_controller.dart';
import 'package:lotti/features/journal/ui/mixins/highlight_scroll_mixin.dart';
import 'package:lotti/features/journal/ui/widgets/entry_action_bar.dart';
import 'package:lotti/features/journal/ui/widgets/entry_detail_linked_from.dart';
import 'package:lotti/features/journal/ui/widgets/entry_details_widget.dart';
import 'package:lotti/features/journal/ui/widgets/journal_app_bar.dart';
import 'package:lotti/features/journal/ui/widgets/linked_entries_with_timer.dart';
import 'package:lotti/features/journal/ui/widgets/linked_from_task_widget.dart';
import 'package:lotti/features/keyboard/domain/app_command.dart';
import 'package:lotti/features/keyboard/domain/app_command_handler.dart';
import 'package:lotti/features/keyboard/ui/app_command_scope.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/media_import.dart';
import 'package:lotti/logic/repositories/speech_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/widgets/layout/empty_scaffold.dart';
import 'package:lotti/widgets/media/media_drop_target.dart';
import 'package:material_ui/material_ui.dart';

/// Full-screen detail view for a single journal entry, keyed by `itemId`.
///
/// Composes the scrollable detail stack: the primary [EntryDetailsWidget],
/// the entry's outgoing links via [LinkedEntriesWithTimer], incoming links via
/// [LinkedFromEntriesWidget], and checklist/task back-references. A sticky
/// [EntryActionBar] sits in the `bottomNavigationBar` slot; `extendBody` lets
/// its glass blur read the scrolling body and a trailing [SliverPadding]
/// reserves the bar's height so the last card can scroll clear of it. Acts as
/// a [MediaDropTarget] so dropped media is imported and linked to this entry.
///
/// Uses [HighlightScrollMixin] to scroll-to and briefly highlight a target
/// entry: it listens to [journalFocusControllerProvider] for focus intents
/// (e.g. navigation from the calendar or a freshly created timer) and resolves
/// each linked entry's [GlobalKey] through `_getEntryKey`. Scroll offset is
/// also forwarded to the task app bar controller and the user-activity service.
class EntryDetailsPage extends ConsumerStatefulWidget {
  const EntryDetailsPage({
    required this.itemId,
    this.showBackButton = true,
    this.linkedFromId,
    this.route,
    super.key,
  });

  final String itemId;

  /// The route this page is shown at, when it is not the entry's own
  /// (`/events/<event>/entries/<entry>`): where its action bar holds a take.
  final String? route;

  /// Optional source whose outgoing link opened this standalone detail page.
  /// Keeping it lets the entry overflow menu detach that link without deleting
  /// the entry itself.
  final String? linkedFromId;

  /// Whether the app bar renders a back affordance.
  ///
  /// True on mobile, where the page is pushed as its own route and back is the
  /// only way out. False in the desktop split pane, where the list stays on
  /// screen beside the details and there is nothing to go back to.
  final bool showBackButton;

  @override
  ConsumerState<EntryDetailsPage> createState() => _EntryDetailsPageState();
}

class _EntryDetailsPageState extends ConsumerState<EntryDetailsPage>
    with HighlightScrollMixin {
  final _scrollController = ScrollController();
  final Map<String, GlobalKey> _entryKeys = {};

  @override
  DomainLogger get highlightScrollLogger => ref.read(domainLoggerProvider);

  @override
  void initState() {
    final listener = getIt<UserActivityService>().updateActivity;
    final provider = taskAppBarControllerProvider(widget.itemId);

    _scrollController
      ..addListener(listener)
      ..addListener(
        () => ref
            .read(provider.notifier)
            .updateOffset(
              _scrollController.offset,
            ),
      );

    super.initState();
  }

  @override
  void dispose() {
    disposeHighlight();
    _scrollController.dispose();
    super.dispose();
  }

  GlobalKey _getEntryKey(String entryId) {
    return _entryKeys.putIfAbsent(
      entryId,
      () => GlobalKey<State>(debugLabel: 'entry_$entryId'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final focusProvider = journalFocusControllerProvider(widget.itemId);

    void handleFocus(JournalFocusIntent? intent, {bool isInitialLoad = false}) {
      if (intent == null) return;
      scrollToEntry(
        intent.entryId,
        intent.alignment,
        getEntryKey: _getEntryKey,
        onScrolled: () => ref.read(focusProvider.notifier).clearIntent(),
        isInitialLoad: isInitialLoad,
      );
    }

    ref.listen<JournalFocusIntent?>(
      focusProvider,
      (_, next) => handleFocus(next),
    );

    final provider = entryControllerProvider(widget.itemId);
    final asyncItem = ref.watch(provider);
    final item = asyncItem.value?.entry;
    final tokens = context.designTokens;

    JournalEntity? linkedFrom;
    EntryLink? sourceLink;
    final linkedFromId = widget.linkedFromId;
    if (linkedFromId != null) {
      final candidate = ref
          .watch(entryControllerProvider(linkedFromId))
          .value
          ?.entry;
      final links = ref
          .watch(linkedEntriesControllerProvider(linkedFromId))
          .value;
      if (candidate != null && links != null) {
        for (final link in links) {
          if (link.toId == widget.itemId) {
            linkedFrom = candidate;
            sourceLink = link;
            break;
          }
        }
      }
    }

    // Only attempt to scroll after entry data is loaded
    if (asyncItem.hasValue && item != null) {
      // Check for pre-existing intent after data is loaded (navigation from calendar)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final intent = ref.read(focusProvider);
        if (intent != null) {
          handleFocus(intent, isInitialLoad: true);
        }
      });
    }

    if (item == null) {
      return const EmptyScaffoldWithTitle('');
    }

    final scaffold = Scaffold(
      // One unified canvas across the whole logbook: the detail page
      // shares the list column's page surface, and the entry body sits on
      // it as a card — the same card-on-canvas recipe as the list rows.
      backgroundColor: dsPageSurface(context),
      // extendBody so the BackdropFilter inside [EntryActionBar]'s glass
      // strip has body content underneath to actually blur. The body's
      // bottom inset is reserved automatically for the bottomNavigationBar
      // slot, so the slivers need no magic-number bottom padding.
      extendBody: true,
      // Always, including in the desktop split pane: this bar creates
      // entries *linked to this one*, which the list pane's button cannot —
      // that one creates a standalone entry. The mobile shell unmounts its
      // launcher on `/journal/<uuid>` (see isLogbookEntryDetailRoute), so the
      // bar docks flush with the home indicator; it pads its own bottom
      // safe inset.
      bottomNavigationBar: EntryActionBar(
        entry: item,
        route: widget.route,
        topSlot: AiRunningDecoderBars(
          entryId: widget.itemId,
          isInteractive: true,
          responseTypes: _aiRunningTypes,
        ),
        bottomSlot: AiRunningLabel(
          entryId: widget.itemId,
          responseTypes: _aiRunningTypes,
        ),
      ),
      // Builder so MediaQuery.paddingOf reads the Scaffold-modified value:
      // with extendBody: true, Scaffold adds the bottomNavigationBar slot
      // height (action bar + inline AI activity slot when running) to
      // padding.bottom on the body's MediaQuery. The trailing SliverPadding
      // consumes that inset so the last card can scroll fully above the bar
      // instead of being hidden behind it.
      body: Builder(
        builder: (context) => CustomScrollView(
          scrollCacheExtent: const ScrollCacheExtent.pixels(4000),
          controller: _scrollController,
          slivers: [
            JournalSliverAppBar(
              entryId: widget.itemId,
              showBackButton: widget.showBackButton,
            ),
            SliverToBoxAdapter(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  // The same reading measure as the tasks detail pane:
                  // in a wide split the text must not run the full pane.
                  constraints: const BoxConstraints(
                    maxWidth: kDetailContentMaxWidth,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: tokens.spacing.step3,
                    ),
                    child:
                        Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: <Widget>[
                            EntryDetailsWidget(
                              itemId: widget.itemId,
                              showTaskDetails: true,
                              showAiEntry: true,
                              linkedFrom: linkedFrom,
                              link: sourceLink,
                            ),
                            // Linked rows carry only the tight step2
                            // embedded card inset; pad the sections up
                            // to the standalone card's step5 rail so
                            // every card on the page shares one exact
                            // left/right edge.
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: tokens.spacing.step4,
                              ),
                              child: Column(
                                children: <Widget>[
                                  LinkedEntriesWithTimer(
                                    item: item,
                                    entryKeyBuilder: _getEntryKey,
                                    highlightedEntryId: highlightedEntryId,
                                  ),
                                  LinkedFromEntriesWidget(item),
                                  if (item is ChecklistItem)
                                    ?ref
                                        .watch(journalDetailSlotsProvider)
                                        .linkedFromChecklist
                                        ?.call(item),
                                  if (item is Checklist)
                                    LinkedFromTaskWidget(item),
                                ],
                              ),
                            ),
                          ],
                        ).animate().fadeIn(
                          duration: MotionDurations.short2,
                        ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom,
              ),
            ),
          ],
        ),
      ),
    );

    return AppCommandScope(
      handlers: {
        AppCommandId.save: AppCommandHandler(
          invoke: (_) => ref.read(provider.notifier).save(),
        ),
      },
      child: MediaDropTarget(
        onFiles: (files) => handleDroppedMediaFiles(
          files,
          linkedId: item.meta.id,
          speechRepository: ref.read(speechRepositoryProvider),
          domainLogger: ref.read(domainLoggerProvider),
          categoryId: item.meta.categoryId,
          analysisTrigger: ref.read(automaticImageAnalysisTriggerProvider),
        ),
        // Scope toasts triggered from inside the entry details subtree to a
        // nested ScaffoldMessenger so SnackBars float above the sticky
        // [EntryActionBar] (the Scaffold's bottomNavigationBar) instead of
        // the screen / window bottom edge, where the bar would cover them.
        child: ScaffoldMessenger(
          child: CorrectionCaptureToastListener(child: scaffold),
        ),
      ),
    );
  }
}

/// The runs an entry's action bar shows as running: its bars, and the line
/// under its controls that names the one in flight.
const Set<AiResponseType> _aiRunningTypes = {
  AiResponseType.imageAnalysis,
  AiResponseType.audioTranscription,
  AiResponseType.audioSummary,
  AiResponseType.promptGeneration,
};
