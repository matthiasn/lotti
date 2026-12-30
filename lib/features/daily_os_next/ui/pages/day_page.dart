import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/ui/agent_internals_panel.dart';
import 'package:lotti/features/daily_os_next/agents/state/day_agent_providers.dart'
    as agent_providers;
import 'package:lotti/features/daily_os_next/logic/day_agent_interface.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_plan_availability.dart';
import 'package:lotti/features/daily_os_next/services/day_activity_repository.dart';
import 'package:lotti/features/daily_os_next/state/actual_time_blocks_provider.dart';
import 'package:lotti/features/daily_os_next/state/daily_os_inference_providers.dart';
import 'package:lotti/features/daily_os_next/state/daily_os_preferences_controller.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_focus_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_planner_chat_controller.dart';
import 'package:lotti/features/daily_os_next/state/plan_view_provider.dart';
import 'package:lotti/features/daily_os_next/ui/pages/day_page_header.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/agenda_view.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_activity_view.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_agenda_summary.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_block_edit_modal.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_block_event_picker.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_block_task_picker.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_companion.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_strip.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_log_view.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_planner_chat_pane.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_timeline.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_view_side_panel.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/edge_fade.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/knowledge_nudge.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/plan_view_toggle.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/glass_strip.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/typography_helpers.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart' as nav_service;
import 'package:lotti/utils/consts.dart';
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:lotti/widgets/nav_bar/design_system_bottom_navigation_bar.dart';
import 'package:material_ui/material_ui.dart';

part 'day_page_block_actions_part.dart';
part 'day_page_plan_review_strip_part.dart';

class _DayPageState extends ConsumerState<DayPage> {
  /// The projection to render: the user's explicit pick when there is one,
  /// otherwise the Day timeline. The pick lives in
  /// [dailyOsNextPlanViewProvider] so stepping to another day — which re-keys
  /// this page — does not throw it away.
  PlanView get _view => ref.watch(dailyOsNextPlanViewProvider) ?? PlanView.day;

  /// Whether the page is wide enough to keep the planning chat beside the
  /// day; set on each layout. Narrower, the chat opens over the page.
  bool _chatDocks = false;

  /// Opens the day's planning chat — beside the day where it fits, over it
  /// where it does not — and says [words] in it when given.
  void _openChat({String? words}) {
    if (words != null && words.trim().isNotEmpty) {
      unawaited(
        ref
            .read(
              dayPlannerChatControllerProvider(widget.draft.dayDate).notifier,
            )
            .sendText(words),
      );
    }
    ref.read(dayPlannerChatOpenProvider.notifier).open();
  }

  /// Where the chat does not fit beside the day, an open chat is shown over
  /// the page and the navigation; closing it there closes it for good, so a wider window later
  /// does not bring it back unasked.
  bool _pushingChat = false;

  void _showChatOverPage() {
    if (_pushingChat) return;
    _pushingChat = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      ref.read(dayPlannerChatOpenProvider.notifier).close();
      // Over the whole shell, launcher included: the chat's own input owns
      // the bottom edge.
      await Navigator.of(context, rootNavigator: true).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => DayPlannerChatPage(day: widget.draft.dayDate),
        ),
      );
      _pushingChat = false;
    });
  }

  /// A recording kept on the Activity tab is said again in the chat.
  void _useActivityEntry(DayActivityEntry entry) {
    final transcript = entry.transcript?.trim();
    if (transcript == null || transcript.isEmpty) return;
    _openChat(words: transcript);
  }

  /// Resolves the day-agent identity for the current day and opens its
  /// internals in the side panel the goal and person pages use, so the user
  /// can inspect the wake history, conversation log, observations, and
  /// token usage that produced this plan without leaving the day.
  Future<void> _openAgentInternals() async {
    final identity = await ref.read(
      agent_providers.dayAgentProvider(widget.draft.dayDate).future,
    );
    if (!mounted || identity == null) return;
    await AgentInternalsPanel.show(
      context: context,
      agentId: identity.agentId,
      agentName: null,
    );
  }

  /// Confirms intent then soft-deletes the persisted `DayPlanEntity`
  /// for this day via `DayAgentInterface.deletePlanForDate`. The
  /// route-level root watches `currentDraftPlanProvider`, which
  /// auto-invalidates on the agent's update stream, so the screen
  /// flips back to Capture for this date without a manual navigate.
  /// Whether the day is over: its focus can no longer be picked.
  bool get _dayGoneBy {
    final now = clock.now();
    return widget.draft.dayDate.isBefore(
      DateTime(now.year, now.month, now.day),
    );
  }

  /// Whether the day has a focus the user may see, which the menu offers to
  /// clear.
  bool get _focusInSight {
    final focus = ref.watch(dayFocusProvider(widget.draft.dayDate)).value;
    return focus != null && watchDayFocusVisible(ref.watch, focus);
  }

  /// Opens the task picker and makes the picked task the day's focus. The
  /// save is bound first, so a pick still lands if the page rebuilt while
  /// the picker was open.
  Future<void> _pickFocus() async {
    final save = saveDayFocusWith(ref);
    final date = widget.draft.dayDate;
    final task = await ref.read(dayBlockTaskPickerProvider)(context);
    if (task != null) await save(date, task);
  }

  Future<void> _clearFocus() => setDayFocusFor(ref, widget.draft.dayDate, null);

  Future<void> _confirmDeletePlan() async {
    final messages = context.messages;
    final confirmed = await showConfirmationModal(
      context: context,
      title: messages.dailyOsNextDayDeleteDialogTitle,
      message: messages.dailyOsNextDayDeleteDialogBody,
      cancelLabel: messages.dailyOsNextDayDeleteDialogCancel,
      confirmLabel: messages.dailyOsNextDayDeleteDialogConfirm,
    );
    if (!confirmed || !mounted) return;
    final agent = ref.read(dayAgentProvider);
    await agent.deletePlanForDate(widget.draft.dayDate);
  }

  /// Persists an inline rename of a standalone agenda item by renaming
  /// each of its linked blocks, then refreshes the plan projection.
  Future<void> _renameItem(AgendaItem item, String title) async {
    final agent = ref.read(dayAgentProvider);
    try {
      var plan = widget.draft;
      for (final blockId in item.linkedBlockIds) {
        plan = await agent.renameBlock(
          plan: plan,
          blockId: blockId,
          title: title,
        );
      }
    } catch (_) {
      _showRenameFailedToast();
      return;
    } finally {
      // Re-project even on partial failure so the UI reflects whatever
      // was persisted before the error.
      ref.invalidate(currentDraftPlanProvider(widget.draft.dayDate));
    }
  }

  Future<void> _renameBlock(TimeBlock block, String title) async {
    final agent = ref.read(dayAgentProvider);
    try {
      await agent.renameBlock(
        plan: widget.draft,
        blockId: block.id,
        title: title,
      );
    } catch (_) {
      _showRenameFailedToast();
      return;
    }
    ref.invalidate(currentDraftPlanProvider(widget.draft.dayDate));
  }

  Future<void> _openBlockEditor(TimeBlock block) async {
    final categoryOptions = getIt.isRegistered<EntitiesCacheService>()
        ? filterDayPlanCategories(
            getIt<EntitiesCacheService>().sortedCategories,
          )
        : null;
    final result = await DayBlockEditModal.show(
      context: context,
      block: block,
      categoryOptions: categoryOptions,
      actions: _blockActionsFor(block),
    );
    if (!mounted || result == null) return;
    await _persistBlockEdit(block: block, result: result);
  }

  Future<bool> _persistBlockEdit({
    required TimeBlock block,
    required DayBlockEditResult result,
  }) async {
    final agent = ref.read(dayAgentProvider);
    final identityEditable = block.namesItself;
    try {
      await agent.editBlock(
        plan: widget.draft,
        blockId: block.id,
        start: result.start,
        end: result.end,
        title: identityEditable ? result.title : null,
        category: identityEditable ? result.category : null,
      );
    } catch (_) {
      if (mounted) {
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: context.messages.dailyOsNextBlockEditFailed,
          replaceCurrent: true,
        );
      }
      return false;
    }
    ref.invalidate(currentDraftPlanProvider(widget.draft.dayDate));
    if (!mounted) return true;
    context.showToast(
      tone: DesignSystemToastTone.success,
      title: context.messages.dailyOsNextBlockEditSaved,
      action: ToastAction(
        label: context.messages.designSystemUndoLabel,
        onPressed: () {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          unawaited(_undoBlockEdit(block));
        },
      ),
      countdown: true,
      replaceCurrent: true,
    );
    return true;
  }

  Future<bool> _rescheduleBlock(
    TimeBlock block,
    DateTime start,
    DateTime end,
  ) => _persistBlockEdit(
    block: block,
    result: DayBlockEditResult(
      title: block.title,
      category: block.category,
      start: start,
      end: end,
    ),
  );

  Future<void> _undoBlockEdit(TimeBlock original) async {
    final agent = ref.read(dayAgentProvider);
    final identityEditable = original.namesItself;
    try {
      await agent.editBlock(
        plan: widget.draft,
        blockId: original.id,
        start: original.start,
        end: original.end,
        title: identityEditable ? original.title : null,
        category: identityEditable ? original.category : null,
      );
    } catch (_) {
      if (mounted) {
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: context.messages.dailyOsNextBlockEditFailed,
          replaceCurrent: true,
        );
      }
      return;
    }
    ref.invalidate(currentDraftPlanProvider(widget.draft.dayDate));
  }

  void _showRenameFailedToast() {
    if (!mounted) return;
    context.showToast(
      tone: DesignSystemToastTone.error,
      title: context.messages.dailyOsNextRenameFailed,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final bottomNavHeight = DesignSystemBottomNavigationBar.occupiedHeight(
      context,
    );
    // Held so the block editor's actions can read it when a block is opened.
    ref.watch(configFlagProvider(enableEventsFlag));
    final actualBlocks = ref
        .watch(dailyOsActualTimeBlocksProvider(widget.draft.dayDate))
        .value;
    // Kept while the pending changes reload, so the outlines do not blink.
    // Only new blocks: a saved one stays where it is until its move is saved,
    // and two of it on one lane could not be read.
    final waiting =
        ref.watch(pendingPlanDiffsProvider(widget.draft.dayDate)).value ??
        const <PlanDiff>[];
    final proposed = [
      for (final diff in waiting)
        for (final change in diff.changes)
          if (change.kept && change.kind == PlanDiffChangeKind.added)
            ?change.proposedBlock,
    ];
    final prefs = ref.watch(dailyOsPreferencesControllerProvider);
    final setupStatus = ref.watch(dailyOsSetupStatusProvider).value;
    final chatChoice = ref.watch(dayPlannerChatOpenProvider);
    final needsInferenceSetup = setupStatus?.hasInferenceRoute == false;
    // Inline rename is only offered when a real plan backs the surface.
    final onRenameItem = widget.hasPlan
        ? (AgendaItem item, String title) => unawaited(_renameItem(item, title))
        : null;
    final onRenameBlock = widget.hasPlan
        ? (TimeBlock block, String title) =>
              unawaited(_renameBlock(block, title))
        : null;
    final onEditBlock = widget.hasPlan
        ? (TimeBlock block) => unawaited(_openBlockEditor(block))
        : null;
    final onRescheduleBlock = widget.hasPlan ? _rescheduleBlock : null;
    Widget body({required bool chatOpen}) => SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomNavHeight),
        child: Column(
          children: [
            // The masthead keeps to the reading column too, so its actions
            // end where the content does.
            _OnPageColumn(
              child: DayHeader(
                navigation: widget.navigation,
                date: widget.draft.dayDate,
                selectedView: _view,
                hasPlan: widget.hasPlan,
                onViewChanged: ref
                    .read(dailyOsNextPlanViewProvider.notifier)
                    .select,
                onBack: () => Navigator.of(context).maybePop(),
                onInspectAgent: () => unawaited(_openAgentInternals()),
                onSettings: () => nav_service.beamToNamed('/settings/daily-os'),
                onDeletePlan: () => unawaited(_confirmDeletePlan()),
                onPickFocus: _dayGoneBy ? null : _pickFocus,
                onClearFocus: _focusInSight ? _clearFocus : null,
                companion: DayBriefingCompanion(
                  draft: widget.draft,
                  hasPlan: widget.hasPlan,
                ),
              ),
            ),
            // Goal-agent voices now live in the shell-level dock (one
            // rotating slot at the bottom of the content region), not
            // in-page — the day page no longer mounts a banner strip.
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // On a phone the summary scrolls away with every tab,
                  // giving the screen back to the day; over the timeline it
                  // is reduced to its sentence and line. On a wide pane it
                  // stays above every tab but the Agenda, whose own slim
                  // summary always scrolls with it.
                  final compact = !isDesktopLayout(context);
                  final agenda = _view == PlanView.agenda;
                  final pinned = !compact && !agenda;
                  final summary = Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // The day in a sentence and a line, every tab: step4
                      // under the header; the nudge under it hangs from it,
                      // and the list below opens a sectionGap further down.
                      Padding(
                        padding: EdgeInsets.only(
                          left: tokens.spacing.step5,
                          top: tokens.spacing.step4,
                          right: tokens.spacing.step5,
                        ),
                        child: agenda
                            ? DayAgendaSummary(
                                draft: widget.draft,
                                hasPlan: widget.hasPlan,
                                actualBlocks: actualBlocks ?? const [],
                              )
                            : DayBriefingStrip(
                                draft: widget.draft,
                                hasPlan: widget.hasPlan,
                                actualBlocks: actualBlocks ?? const [],
                                dense: compact && _view == PlanView.day,
                              ),
                      ),
                      if (setupStatus?.needsAttention ?? false)
                        _DailyOsSetupNudge(
                          status: setupStatus!,
                          onOpenSettings: () =>
                              nav_service.beamToNamed('/settings/daily-os'),
                        ),
                      // Proposed learnings surface under the briefing;
                      // nothing when there is nothing to confirm. Not over
                      // a phone's timeline, which needs the room — they are
                      // on the other tabs.
                      if (!(compact && _view == PlanView.day))
                        // On the text edge the section headers and the rows'
                        // times share; its tap target's own height is the
                        // small step that ties it to the briefing.
                        Padding(
                          padding: EdgeInsetsDirectional.only(
                            start:
                                tokens.spacing.step5 +
                                DayRowScaffold.inset(context),
                            end: tokens.spacing.step5,
                          ),
                          child: const Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: KnowledgeNudge(),
                          ),
                        ),
                    ],
                  );
                  return Column(
                    children: [
                      // Pinned, the summary never takes more than a third of
                      // the room between header and footer: on a short screen
                      // at large text it scrolls within its third.
                      if (pinned)
                        _OnPageColumn(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight: constraints.maxHeight / 3,
                            ),
                            child: SingleChildScrollView(child: summary),
                          ),
                        ),
                      // A drafted day waits in the chat; beside the day it
                      // is in view already. Never scrolled away: a phone's
                      // timeline opens at the hour, past its header.
                      if (!chatOpen &&
                          waiting.any(
                            (d) => d.isDraft && d.changes.any((c) => c.kept),
                          ))
                        _OnPageColumn(
                          child: _NudgeRow(
                            key: const Key('daily_os_draft_waiting'),
                            icon: LottiIcons.edit,
                            title: context.messages.dailyOsPlanCardWaiting,
                            action: context.messages.dailyOsPlanCardReview,
                            onAction: _openChat,
                          ),
                        ),
                      Expanded(
                        // Rows meeting the fold dissolve instead of resting
                        // razor-cut against the footer's glass edge.
                        child: EdgeFade(
                          rampExtent: tokens.spacing.step7,
                          fadeTop: false,
                          minFraction: 0.04,
                          child: switch (_view) {
                            PlanView.agenda => _OnPageColumn(
                              child: AgendaView(
                                draft: widget.draft,
                                hasPlan: widget.hasPlan,
                                onRenameItem: onRenameItem,
                                header: summary,
                                onStartCheckIn: _openChat,
                                actualBlocks: actualBlocks ?? const [],
                              ),
                            ),
                            // In the reading column like every tab, so the
                            // page keeps one right edge; the lanes sit side
                            // by side wherever the docked panel's would.
                            PlanView.day => _OnPageColumn(
                              child: DayTimeline(
                                header: pinned ? null : summary,
                                // The step5 rail the Agenda and Activity
                                // keep, so the page has one left and one
                                // right edge; the summary keeps its own.
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: tokens.spacing.step5,
                                ),
                                comparisonBreakpoint:
                                    kDayViewSidePanelComparisonBreakpoint,
                                draft: proposed.isEmpty
                                    ? widget.draft
                                    : widget.draft.copyWith(
                                        blocks: [
                                          ...widget.draft.blocks,
                                          ...proposed,
                                        ],
                                      ),
                                actualBlocks: actualBlocks,
                                onRenameBlock: onRenameBlock,
                                onEditBlock: onEditBlock,
                                onRescheduleBlock: onRescheduleBlock,
                                showGestureHint: !prefs.timelineGesturesLearned,
                                onGesturesLearned: ref
                                    .read(
                                      dailyOsPreferencesControllerProvider
                                          .notifier,
                                    )
                                    .markTimelineGesturesLearned,
                              ),
                            ),
                            PlanView.activity => _OnPageColumn(
                              child: DayActivityView(
                                date: widget.draft.dayDate,
                                hasPlan: widget.hasPlan,
                                actualBlocks: actualBlocks ?? const [],
                                onUseEntry: _useActivityEntry,
                                header: pinned ? null : summary,
                              ),
                            ),
                            // As wide as there is room for: it is a map, and
                            // only the list keeps to the reading column.
                            PlanView.map => DayLogView(
                              date: widget.draft.dayDate,
                              header: pinned ? null : summary,
                            ),
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            // On a phone the launcher row carries this step beside the menu
            // and the companion (see dailyOsDockAction).
            if (isDesktopLayout(context))
              _DayFooter(
                chatOpen: chatOpen,
                onOpenChat: _openChat,
                onOpenSetup: () =>
                    nav_service.beamToNamed('/settings/daily-os'),
                needsInferenceSetup: needsInferenceSetup,
              ),
          ],
        ),
      ),
    );
    return Scaffold(
      backgroundColor: tokens.colors.background.level01,
      body: LayoutBuilder(
        builder: (context, constraints) {
          _chatDocks =
              constraints.maxWidth >= kProseMeasureWidth + kAgentChatSheetWidth;
          // Until the user opens or closes it, the chat is there wherever it
          // fits beside the day — ready, not behind a button — once Daily OS
          // is known to have a model that can answer it.
          final chatOpen =
              chatChoice ??
              (_chatDocks && setupStatus?.hasInferenceRoute == true);
          final docked = chatOpen && _chatDocks;
          if (chatOpen && !_chatDocks) _showChatOverPage();
          // One Row either way, the day always its first child, so opening or
          // closing the chat beside it never rebuilds the day.
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: body(chatOpen: docked)),
              if (docked) ...[
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: tokens.colors.decorative.level01,
                ),
                SizedBox(
                  width: kAgentChatSheetWidth,
                  child: SafeArea(
                    left: false,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: bottomNavHeight),
                      child: DayPlannerChatPane(
                        day: widget.draft.dayDate,
                        onClose: ref
                            .read(dayPlannerChatOpenProvider.notifier)
                            .close,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
