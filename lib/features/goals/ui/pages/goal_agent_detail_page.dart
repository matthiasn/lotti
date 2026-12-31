import 'dart:async';
import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/ui/agent_chat_button.dart';
import 'package:lotti/features/agents/ui/agent_internals_panel.dart';
import 'package:lotti/features/agents/ui/agent_surface_menu.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/tldr_section_part.dart';
import 'package:lotti/features/agents/ui/wake_countdown_state.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_shell.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_status_pill.dart';
import 'package:lotti/features/agents/wake/wake_orchestrator.dart'
    show WakeRunCompletion;
import 'package:lotti/features/agents/workflow/wake_result.dart'
    show wakeFailureCause;
import 'package:lotti/features/ai/util/ai_error_utils.dart';
import 'package:lotti/features/categories/ui/widgets/category_crumb.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/callouts/design_system_inline_callout.dart';
import 'package:lotti/features/design_system/components/context_menus/design_system_context_menu.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/components/layout/detail_split_view.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/ds_surface_elevation.dart';
import 'package:lotti/features/design_system/theme/typography_helpers.dart';
import 'package:lotti/features/goals/logic/goal_checkin_panel.dart';
import 'package:lotti/features/goals/model/goal_assessment.dart';
import 'package:lotti/features/goals/service/goal_agent_service.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/service/goal_health_refresh_service.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_assessment_state.dart';
import 'package:lotti/features/goals/state/goal_checkin_panel_providers.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/state/goal_page_ready_provider.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/state/goal_promise_providers.dart';
import 'package:lotti/features/goals/ui/a2ui/goal_block_catalog.dart';
import 'package:lotti/features/goals/ui/charter/goal_charter_card.dart';
import 'package:lotti/features/goals/ui/charter/goal_charter_recording.dart';
import 'package:lotti/features/goals/ui/charter/goal_charter_sheet.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_composer.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_panel_card.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_week.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkins_section.dart';
import 'package:lotti/features/goals/ui/goal_action_bar.dart';
import 'package:lotti/features/goals/ui/goal_agent_chat_pane.dart';
import 'package:lotti/features/goals/ui/goal_assessment_widgets.dart';
import 'package:lotti/features/goals/ui/goal_banner_card.dart';
import 'package:lotti/features/goals/ui/goal_create_menu.dart';
import 'package:lotti/features/goals/ui/goal_earlier_days_sheet.dart';
import 'package:lotti/features/goals/ui/goal_health_direction.dart';
import 'package:lotti/features/goals/ui/goal_log_today_sheet.dart';
import 'package:lotti/features/goals/ui/goal_next_step_card.dart';
import 'package:lotti/features/goals/ui/goal_progress_card.dart';
import 'package:lotti/features/goals/ui/goal_promise_card.dart';
import 'package:lotti/features/goals/ui/goal_promise_sheet.dart';
import 'package:lotti/features/goals/ui/goal_suggestions_band.dart';
import 'package:lotti/features/goals/ui/knowledge/goal_knowledge_section.dart';
import 'package:lotti/features/goals/ui/pages/goal_page_state.dart';
import 'package:lotti/features/goals/ui/pages/goal_report_sections.dart';
import 'package:lotti/features/goals/ui/unified/goal_companion.dart';
import 'package:lotti/features/goals/ui/unified/goal_reading_words.dart';
import 'package:lotti/features/goals/ui/unified/goal_today_block.dart';
import 'package:lotti/features/goals/ui/unified/unified_goal_status.dart';
import 'package:lotti/features/goals/workflow/goal_agent_contract.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/habits/ui/widgets/habits_chart_card.dart';
import 'package:lotti/features/nudges/model/nudge_banner_entry.dart';
import 'package:lotti/features/nudges/state/nudge_banner_providers.dart';
import 'package:lotti/features/nudges/ui/nudge_banner_dock.dart';
import 'package:lotti/features/nudges/ui/nudge_banner_exposure_tracker.dart';
import 'package:lotti/features/nudges/ui/nudge_banner_widgets.dart';
import 'package:lotti/features/tasks/state/task_due_day_provider.dart';
import 'package:lotti/features/tts/cloud/tts_cloud_route.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/goal_routes.dart';
import 'package:lotti/widgets/day_indicators/day_mark.dart';
import 'package:lotti/widgets/day_indicators/day_track.dart';
import 'package:lotti/widgets/layout/first_load_hold.dart';
import 'package:lotti/widgets/layout/viewport_stable_animated_size.dart';
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:lotti/widgets/misc/linked_scroll_group.dart';
import 'package:lotti/widgets/misc/timespan_segmented_control.dart';
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:lotti/widgets/modal/side_sheet.dart';
import 'package:lotti/widgets/nav_bar/design_system_bottom_navigation_bar.dart';
import 'package:material_ui/material_ui.dart';

part 'goal_agent_detail_page_cards_part.dart';
part 'goal_agent_detail_page_detail_list_part.dart';
part 'goal_agent_detail_page_report_part.dart';

/// One goal — the §4b dashboard: header (name · unified status pill ·
/// trend), the hero stack (the timestamped Agent's-read card above the
/// deterministic Goal-days card, each at the full content width), active
/// banners and pending proposals, then the Habits and Signals evidence
/// sections.
/// Daily reflections live in the check-ins rail rather than the main
/// column, and the retired-banner timeline is gone — the rail is the one
/// place "what I've said about this goal" is read. Desktop hosts the
/// durable conversation as a non-modal right-overlay drawer; mobile opens
/// the same projection as a pushed page.
class GoalAgentDetailPage extends ConsumerStatefulWidget {
  const new({required this.agentId, super.key});

  final String agentId;

  @override
  ConsumerState<GoalAgentDetailPage> createState() =>
      _GoalAgentDetailPageState();
}

class _GoalAgentDetailPageState extends ConsumerState<GoalAgentDetailPage>
    with GoalHealthRefreshOnEntry {
  final _scrollController = ViewportStableScrollController();
  final ValueNotifier<bool> _appBarTitleVisible = ValueNotifier<bool>(false);
  final GlobalKey _progressSectionKey = GlobalKey();
  final GlobalKey<State<StatefulWidget>> _panelSectionKey = GlobalKey();
  final GlobalKey _headerKey = GlobalKey();
  GoalProgressView? _lastProgress;
  String? _lastProgressSpecId;
  int? _lastProgressSpanDays;
  int? _rangeRecoveryRequestedFor;

  /// Whether the user has explicitly chosen a range on this page. Until they
  /// do, the page runs in AUTO mode: the shared span is driven to the number
  /// of days that exactly fits the content width at the authored day-cell
  /// density — the default fills the card with days instead of leaving dead
  /// space, without stretching cells or gutters, and without a scroller.
  bool _rangePicked = false;

  /// The fitted span already requested, so auto mode issues one controller
  /// write per computed value rather than one per rebuild.
  int? _autoSpanRequestedFor;

  /// AUTO span: drives the shared range to the number of day columns that
  /// fit the content column at the authored pitch, from the PANE's measured
  /// width (the body [LayoutBuilder]'s constraint — the window width lied
  /// whenever a navigation sidebar or the check-in column narrowed the
  /// pane). [railWidth] is the width the check-ins' half of a split pane
  /// takes beside the content, 0 while the pane is not split.
  ///
  /// Called from layout, so the controller write is deferred past the frame;
  /// idempotent per computed value, and a no-op once the user has picked a
  /// preset.
  void _scheduleAutoSpan(
    BuildContext context, {
    required double paneWidth,
    required double railWidth,
  }) {
    if (_rangePicked) return;
    final tokens = context.designTokens;
    final pitch = dayTrackMetrics(context).pitch;
    final contentWidth =
        math.min(
          kUnifiedGoalsContentMaxWidth,
          paneWidth - railWidth - tokens.spacing.step5 * 2,
        ) -
        tokens.spacing.cardPadding * 2;
    final fit = pitch <= 0 || contentWidth <= pitch
        ? 7
        : (contentWidth / pitch).floor().clamp(7, 90);
    if (_autoSpanRequestedFor == fit) return;
    _autoSpanRequestedFor = fit;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _rangePicked) return;
      if (ref.read(habitsControllerProvider).timeSpanDays != fit) {
        ref.read(habitsControllerProvider.notifier).setTimeSpan(fit);
      }
    });
  }

  /// What the desktop chat sheet's header shows, published by every build of
  /// this page. The sheet lives on its own route and does not rebuild with
  /// the page, so it listens here — its status pill and the page's can never
  /// disagree, even when a report lands while the conversation is open.
  final ValueNotifier<_GoalChatHeader?> _chatHeader = ValueNotifier(null);

  /// One scroll group for every extended day track — goal strip, habit
  /// rows, signal bars — so a span longer than the viewport scrolls in
  /// unison and the same date stays aligned down the page.
  final LinkedScrollGroup _trackScrollGroup = LinkedScrollGroup();

  /// Desktop's conversation: the shared side sheet, sliding in over the
  /// dimmed dashboard (which never reflows around it). The draft lives in the
  /// keep-alive chat controller, so closing the sheet loses nothing.
  void _openChat() => showSideSheetPane<void>(
    context: context,
    sideSheet: kAgentChatSideSheet,
    builder: (sheetContext) => ValueListenableBuilder<_GoalChatHeader?>(
      valueListenable: _chatHeader,
      builder: (context, header, _) => header == null
          ? const SizedBox.shrink()
          : _GoalChatDrawer(
              agentId: agentId,
              header: header,
              onClose: () => Navigator.of(sheetContext).pop(),
            ),
    ),
  );

  String get agentId => widget.agentId;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_syncAppBarTitle);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_syncAppBarTitle)
      ..dispose();
    _appBarTitleVisible.dispose();
    _chatHeader.dispose();
    _trackScrollGroup.dispose();
    super.dispose();
  }

  /// The page opens with one title — the H1 in the header. The app bar's
  /// copy only fades in once the header has actually scrolled away (its
  /// laid-out extent, not a fixed offset — a wrapped title or a large text
  /// scale grows the header), so the goal name never reads twice in the
  /// same viewport.
  void _syncAppBarTitle() {
    final headerBox = _headerKey.currentContext?.findRenderObject();
    final threshold = headerBox is RenderBox && headerBox.hasSize
        ? headerBox.size.height
        : context.designTokens.spacing.step12;
    _appBarTitleVisible.value =
        _scrollController.hasClients && _scrollController.offset > threshold;
  }

  /// The banner CTA performs the verb it names: a goal with loggable habit
  /// dimensions opens the one-tap capture sheet; otherwise the CTA anchors
  /// to the evidence — never a navigation to the route the user is on.
  /// Opens a day's reflection sheet.
  ///
  /// Shared by the day strip and the check-in timeline: a reflection beat has
  /// to reopen exactly what the strip does, and two call sites building the
  /// same sheet is how they stop agreeing.
  void _openReflection({
    required GoalSpecVersionEntity spec,
    required GoalProgressView progress,
    required List<GoalAssessmentRecord> assessments,
    required DateTime day,
  }) => showGoalDayAssessmentSheet(
    context,
    agentId: agentId,
    spec: spec,
    progress: progress,
    assessments: assessments,
    day: day,
  );

  /// Opens the writing sheet for a check-in. Speaking needs no sheet: the
  /// bar records in place.
  void _openCheckInComposer({required String goalTitle, String? categoryId}) {
    GoalCheckInComposer.show(
      context,
      agentId: agentId,
      goalTitle: goalTitle,
      categoryId: categoryId,
    );
  }

  /// The bar's **+**: everything that can be added to the goal besides
  /// speaking. The chosen flow opens once the menu is gone, so no sheet
  /// stacks on another.
  Future<void> _addToGoal({
    required Set<GoalCreateChoice> offered,
    required GoalSpecVersionEntity? spec,
    required GoalProgressView? progress,
    required List<GoalAssessmentRecord> assessments,
    GoalCheckInPanel? panel,
  }) async {
    final choice = await showGoalCreateMenu(
      context: context,
      offered: offered,
      recordAnotherLabel: panel == null
          ? null
          : context.messages.goalPanelAnotherFor(
              goalPanelDayWord(panel.selected.day, panel.today.day),
              goalPanelWeekday(context, panel.selected.day, panel.today.day),
            ),
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case GoalCreateChoice.recordAnother:
        final messenger = ScaffoldMessenger.maybeOf(context);
        final failed = context.messages.goalPageLoadFailed;
        final ready = await ref
            .read(goalCheckInPanelControllerProvider(agentId).notifier)
            .recordWhenReady(panel!.selected.day);
        if (!mounted) return;
        if (ready) return _scrollToPanel();
        messenger?.showDesignSystemToast(
          tone: DesignSystemToastTone.error,
          title: failed,
          replaceCurrent: true,
        );
      case GoalCreateChoice.logToday:
        _logToday(progress!);
      case GoalCreateChoice.reflectToday:
        _openReflection(
          spec: spec!,
          progress: progress!,
          assessments: assessments,
          // Today as it is now, not as the page saw it before the menu
          // opened: a menu left open past midnight must not file the
          // reflection under yesterday.
          day: GoalWindow.dayUtc(clock.now()),
        );
      case GoalCreateChoice.earlierDay:
        await showGoalEarlierDaysSheet(context: context, agentId: agentId);
      case GoalCreateChoice.photos:
        await addGoalPhotos(ref, agentId: agentId);
      case GoalCreateChoice.pastePhoto:
        await addGoalPhotos(ref, agentId: agentId, paste: true);
      case GoalCreateChoice.nextStep:
        await addGoalNextStep(context: context, ref: ref, agentId: agentId);
      case GoalCreateChoice.promise:
        await showGoalPromiseSheet(
          context: context,
          ref: ref,
          agentId: agentId,
        );
      case GoalCreateChoice.writeAbout:
        await showGoalCharterSheet(context: context, agentId: agentId);
      case GoalCreateChoice.speakAbout:
        await recordGoalCharterEntry(context, agentId: agentId);
    }
  }

  /// Opens the one-tap capture sheet for [progress]'s habits. The banner CTA
  /// only calls this when there is at least one habit to tick off.
  void _logToday(GoalProgressView progress) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      // A scroll-controlled sheet can reach the top of the screen, and
      // `showModalBottomSheet` strips the top padding from its own subtree —
      // so an inner SafeArea sees nothing and the sheet's first line lands
      // under the status bar clock.
      useSafeArea: true,
      builder: (context) => GoalLogTodaySheet(
        agentId: agentId,
        progress: progress,
      ),
    );
  }

  void _scrollToProgress() => _scrollTo(_progressSectionKey);

  void _scrollToPanel() => _scrollTo(_panelSectionKey);

  void _scrollTo(GlobalKey section) {
    final target = section.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: MotionDurations.medium4,
      curve: MotionCurves.emphasizedDecelerate,
      alignment: 0.02,
    );
  }

  /// §4b's Ask-why: the conversation arrives pre-filled with the current
  /// computed state, so the agent is asked about the exact verdict on
  /// screen. An existing draft is never clobbered — the prefill only fills
  /// an empty composer.
  @override
  Widget build(BuildContext context) => FirstLoadHold(
    subject: agentId,
    ready: goalPageReadyProvider(agentId),
    loading: _popSafe(
      GoalPageState(
        kind: GoalPageStateKind.loading,
        onBack: () => beamToNamed(goalsRootPath),
      ),
    ),
    child: _page(context),
  );

  // EVERY pop — AppBar button, Android system back, iOS gesture — routes
  // through NavService so currentPath and the persisted route return to the
  // Goals root instead of pinning this child.
  Widget _popSafe(Widget child) => PopScope(
    // canPop stays TRUE: false would disable the iOS swipe-back
    // gesture entirely. The route pops normally; the completed pop
    // then persists the surface root through NavService.
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) return;
      // Post-frame: the pop is mid-router-update — persisting the root
      // synchronously would re-enter the delegate while it notifies.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => beamToNamed(goalsRootPath),
      );
    },
    child: child,
  );

  Widget _page(BuildContext context) {
    final tokens = context.designTokens;
    // The page's this-week card, day strips and Today / Yesterday turn over
    // at midnight with no write to say so: rebuild when the day turns.
    ref.watch(taskDueDayProvider);
    final identityAsync = ref.watch(agentIdentityProvider(agentId));
    final healthAsync = ref.watch(goalAgentHealthProvider(agentId));
    final agentState = ref.watch(agentStateProvider(agentId)).value;
    // Stale-while-revalidate: `.value` keeps the last render across
    // background reloads; only a load that has never produced data gets
    // the spinner. An errored load must not claim "no report yet".
    final backToList = BackButton(
      onPressed: () => beamToNamed(goalsRootPath),
    );
    // The error is read before the loading flag throughout: while Riverpod
    // retries a failed read the state is loading AND errored, and the
    // retry's backoff must not read as a load still on its way.
    if ((!healthAsync.hasValue && !healthAsync.hasError) ||
        (!identityAsync.hasValue && !identityAsync.hasError)) {
      return _popSafe(
        GoalPageState(
          kind: GoalPageStateKind.loading,
          onBack: () => beamToNamed(goalsRootPath),
        ),
      );
    }
    // A stale link, a foreign route, OR a FIRST identity load that
    // failed: none of these may mount proposals and history as if the
    // goal were healthy. A background reload error with a retained
    // identity keeps the established page (the no-flash rule).
    final identity = identityAsync.value;
    if (identityAsync.hasError && !identityAsync.hasValue) {
      return _popSafe(
        GoalPageState(
          kind: GoalPageStateKind.failed,
          onBack: () => beamToNamed(goalsRootPath),
          onRetry: () => ref
            ..invalidate(agentIdentityProvider(agentId))
            ..invalidate(goalAgentHealthProvider(agentId)),
        ),
      );
    }
    if (identity is! AgentIdentityEntity ||
        identity.kind != AgentKinds.goalAgent) {
      return _popSafe(
        GoalPageState(
          kind: GoalPageStateKind.notFound,
          onBack: () => beamToNamed(goalsRootPath),
        ),
      );
    }
    final goalIdentity = identity;
    final isActive = goalIdentity.lifecycle == AgentLifecycle.active;
    final health = healthAsync.value;
    final spec = health?.spec;
    // Opening a goal pulls the health signals it watches forward, so the
    // cards are never a day behind the phone's health store.
    refreshHealthSignals(
      [?spec?.criteria],
      habits: ref.watch(
        habitsControllerProvider.select((state) => state.habitDefinitions),
      ),
    );
    // The page's ONE time range: the same shared span the completion chart
    // reads, applied to every day track so any date lines up vertically
    // down the page.
    final timeSpanDays = ref.watch(
      habitsControllerProvider.select((state) => state.timeSpanDays),
    );
    // AUTO span: until the user picks a range here, [_scheduleAutoSpan]
    // (called from the body's LayoutBuilders, where the PANE width is known)
    // drives the shared span to the day count that fits the content width —
    // the completion chart, the heatmap data and every day track then follow
    // the same fitted span, so the page keeps its one-range contract in auto
    // mode too.
    final progressAsync = spec == null
        ? null
        : ref.watch(
            goalAgentProgressViewForSpanProvider((
              agentId: agentId,
              historyDays: timeSpanDays,
            )),
          );
    final progressSettled =
        progressAsync != null &&
        progressAsync.hasValue &&
        !progressAsync.isLoading &&
        !progressAsync.hasError;
    if (spec == null) {
      _lastProgress = null;
      _lastProgressSpecId = null;
      _lastProgressSpanDays = null;
    } else if (progressSettled) {
      _lastProgress = progressAsync.value;
      _lastProgressSpecId = spec.id;
      _lastProgressSpanDays = timeSpanDays;
    }
    final cacheMatchesSpec = spec != null && _lastProgressSpecId == spec.id;
    // A range change selects a different provider-family key. Keep the last
    // settled projection in place while that key loads so 14d → 30d → 90d
    // behaves as stale-while-revalidate instead of blanking the dashboard. If
    // the replacement fails, snap the shared selector back to the last span;
    // never leave old evidence under a new range label.
    final rangeFailed =
        (progressAsync?.hasError ?? false) &&
        !(progressAsync?.hasValue ?? false);
    final fallbackSpanDays = cacheMatchesSpec ? _lastProgressSpanDays : null;
    if (rangeFailed &&
        fallbackSpanDays != null &&
        fallbackSpanDays != timeSpanDays &&
        _rangeRecoveryRequestedFor != timeSpanDays) {
      _rangeRecoveryRequestedFor = timeSpanDays;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref
            .read(habitsControllerProvider.notifier)
            .setTimeSpan(fallbackSpanDays);
      });
    } else if (!rangeFailed) {
      _rangeRecoveryRequestedFor = null;
    }
    final progress = progressSettled
        ? progressAsync.value
        : cacheMatchesSpec
        ? _lastProgress
        : null;
    final renderedTimeSpanDays = rangeFailed && fallbackSpanDays != null
        ? fallbackSpanDays
        : timeSpanDays;
    final assessments =
        ref.watch(goalAssessmentHistoryProvider(agentId)).value ?? const [];
    // Same render-time staleness contract as the strip: retained data
    // from a failed deadline reload keeps fresh banners (no-flash) but
    // never expired copy — whose tracker would keep counting exposure.
    final locallySnoozed = ref.watch(locallySnoozedNudgeDeadlinesProvider);
    // Unlike the shell dock, this page applies NO snooze filter: snoozing
    // quiets the rotating bar, but the goal's own page always shows the
    // current banner — captioned with when it returns to the bar, so the
    // banner never just vanishes without explanation.
    final nudges = [
      for (final entry
          in ref.watch(activeGoalNudgesProvider).value ??
              const <NudgeBannerEntry>[])
        if (entry.nudge.agentId == agentId &&
            (entry.nudge.staleAt == null ||
                clock.now().isBefore(entry.nudge.staleAt!)))
          (
            entry: entry,
            shellHiddenUntil: nudgeBannerShellHiddenUntil(
              entry,
              locallySnoozedDeadlines: locallySnoozed,
            ),
          ),
    ];
    final report = ref.watch(agentReportProvider(agentId)).value;
    AgentReportEntity? latestReport;
    if (report is AgentReportEntity &&
        report.scope == AgentReportScopes.current &&
        report.deletedAt == null) {
      final reportSpecId = report.provenance['specVersionId'];
      final matchesSpec =
          spec != null &&
          (reportSpecId is String
              ? reportSpecId == spec.id
              : !report.createdAt.isBefore(spec.createdAt));
      if (matchesSpec) {
        latestReport = report;
      }
    }
    final hasStandingAssessment =
        (latestReport?.tldr?.trim().isNotEmpty ?? false) ||
        latestReport?.content.trim().isNotEmpty == true ||
        (health?.reportOneLiner?.trim().isNotEmpty ?? false);
    final unifiedStatus = healthAsync.hasValue
        ? unifiedGoalStatusOf(health?.trackStatus)
        : null;
    final goalTitle = spec?.title ?? goalIdentity.displayName;
    // Watched, not read at tap time: an unwatched lookup is still loading.
    final goalCategoryId = ref.watch(goalCategoryIdProvider(agentId)).value;
    final panel = ref.watch(goalCheckInPanelProvider(agentId));
    void openComposer() => _openCheckInComposer(
      goalTitle: goalTitle,
      // The goal row's category, so a check-in is filed with its goal.
      categoryId: goalCategoryId,
    );

    Widget checkInsCard({int? maxBeats}) => GoalCheckInsSection(
      agentId: agentId,
      maxBeats: maxBeats,
      onSeeAll: maxBeats == null
          ? null
          : () => beamToNamed(goalTimelinePath(agentId)),
      onOpenReflection: !(isActive && spec != null && progress != null)
          ? null
          : (day) => _openReflection(
              spec: spec,
              progress: progress,
              assessments: assessments,
              day: day,
            ),
    );

    final inputs = (
      tokens: tokens,
      healthAsync: healthAsync,
      agentState: agentState,
      goalIdentity: goalIdentity,
      isActive: isActive,
      health: health,
      spec: spec,
      rangeFailed: rangeFailed,
      progress: progress,
      renderedTimeSpanDays: renderedTimeSpanDays,
      assessments: assessments,
      nudges: nudges,
      hasStandingAssessment: hasStandingAssessment,
      latestReport: latestReport,
      openComposer: openComposer,
      checkInsCard: checkInsCard,
      hasPanel: panel != null,
    );

    final desktop = isDesktopLayout(context);
    final chatAvailable = isActive;

    // The page's capture controls, docked in thumb reach as on a task's,
    // an event's and a project's page. A dormant goal takes nothing new, so
    // it has no bar.
    final canReflect = spec != null && progress != null;
    final promise = ref.watch(goalPromiseProvider(agentId));
    final canLogToday = progress != null && progress.habits.isNotEmpty;
    // While the panel records, or asks about a recording, nothing else on
    // the page competes with it.
    final bar = !isActive || (panel?.busy ?? false)
        ? null
        : GoalActionBar(
            agentId: agentId,
            onWrite: openComposer,
            onAdd: () => _addToGoal(
              offered: {
                if (panel != null && panel.selected.checkIns.isNotEmpty)
                  GoalCreateChoice.recordAnother,
                if (canLogToday) ...{
                  GoalCreateChoice.logToday,
                  GoalCreateChoice.earlierDay,
                },
                // The panel is where a goal's daily check-in is, once.
                if (canReflect && panel == null) GoalCreateChoice.reflectToday,
                GoalCreateChoice.photos,
                GoalCreateChoice.pastePhoto,
                GoalCreateChoice.nextStep,
                // One promise a goal; a hidden private one is still one.
                if (promise.hasValue && promise.value == null)
                  GoalCreateChoice.promise,
                GoalCreateChoice.writeAbout,
                GoalCreateChoice.speakAbout,
              },
              spec: spec,
              progress: progress,
              assessments: assessments,
              panel: panel,
            ),
            categoryId: goalCategoryId,
          );
    final appBar = AppBar(
      leading: backToList,
      // The header's H1 owns the goal name at rest; the app bar copy
      // fades in only once the header scrolls away, so the name never
      // reads twice in one viewport.
      title: ValueListenableBuilder<bool>(
        valueListenable: _appBarTitleVisible,
        builder: (context, visible, child) => AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: MotionDurations.short3,
          child: child,
        ),
        // Two lines at a compact size rather than one truncated line.
        // "Blood Pressure managed 🫀" arrived as "Blood Pressure manage…",
        // which is the one thing an app-bar title exists to avoid, and
        // goal names are user-written so they are routinely this long.
        // Two lines of subtitle2 clear the toolbar height; a third would
        // not, so the ellipsis remains as the last resort it should be.
        child: Text(
          spec?.title ?? goalIdentity.displayName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: tokens.typography.styles.subtitle.subtitle2.copyWith(
            color: tokens.colors.text.highEmphasis,
          ),
        ),
      ),
      actions: [
        // The conversation is the feature's second half — its one
        // doorway, here. Speaking is the bar's, at the bottom.
        // Phone: the same labelled doorway the person page's hero
        // carries, opening the conversation's own route.
        if (!desktop && chatAvailable)
          Padding(
            padding: EdgeInsetsDirectional.only(end: tokens.spacing.step1),
            // Half the bar, so "Talk to your coach" reads in full and the
            // goal's name, which scrolls in beside it, keeps the rest.
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width / 2,
              ),
              child: AgentChatButton(
                key: const ValueKey('goal-detail-chat-action'),
                label: context.messages.goalChatTalkToCoach,
                onPressed: () => beamToNamed(goalChatPath(agentId)),
              ),
            ),
          ),
        // Desktop: the conversation's named doorway (§4b header).
        if (desktop && chatAvailable)
          Padding(
            padding: EdgeInsetsDirectional.only(
              end: tokens.spacing.step2,
            ),
            child: AgentChatButton(
              key: const ValueKey('goal-detail-talk-to'),
              label: context.messages.goalChatTalkToCoach,
              onPressed: _openChat,
            ),
          ),
        _GoalActionsMenuButton(
          agentId: agentId,
          agentName: goalIdentity.displayName,
          // Editing rebuilds the criteria from what this build decoded;
          // an unknown kind decoded as its id alone (ADR 0145).
          canEdit:
              isActive &&
              spec != null &&
              !goalCriterionHasUnsupported(spec.criteria),
          onUpdateRead: isActive
              ? () => ref
                    .read(goalHabitCompletionServiceProvider)
                    .requestReportRefresh(agentId)
              : null,
          // The switch the AI card's compact footer no longer carries: a
          // set-once preference belongs behind the kebab, not on the hero
          // card the user re-reads daily.
          automaticUpdatesEnabled: isActive
              ? GoalAgentService.automaticUpdatesEnabled(goalIdentity)
              : null,
        ),
      ],
    );
    // The dashboard column with the app bar over it and the bar docked
    // under it: its own Scaffold, so on a split pane both belong to the
    // goal's column and the check-ins run from the top beside it, as a
    // person's timeline does. extendBody lets the glass blur the content
    // beneath; the list reads the reserved height back as its bottom inset.
    Widget docked({double? contentMaxWidth, bool showRail = false}) => Scaffold(
      appBar: appBar,
      extendBody: true,
      bottomNavigationBar: bar,
      body: Builder(
        builder: (context) => _detailList(
          context,
          inputs,
          contentMaxWidth: contentMaxWidth,
          showRail: showRail,
        ),
      ),
    );

    final chatHeader = (
      identity: goalIdentity,
      status: unifiedStatus,
      hasStandingAssessment: hasStandingAssessment,
      recoveryHint: goalRecoveryHint(
        context.messages,
        deficit: health?.deficit,
        progress: progress,
      ),
      readingHint: goalReadingHint(context.messages, progress),
    );
    if (_chatHeader.value != chatHeader) {
      // After the frame: the sheet listening to it is another route, and
      // notifying it mid-build would rebuild it during this build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _chatHeader.value = chatHeader;
      });
    }

    Widget dashboard(double paneWidth) => DetailSplitView.fits(paneWidth)
        ? DetailSplitView(
            details: docked(
              contentMaxWidth: kUnifiedGoalsContentMaxWidth,
              showRail: true,
            ),
            timeline: _CheckInRail(card: checkInsCard()),
          )
        : docked(
            contentMaxWidth: desktop ? kUnifiedGoalsContentMaxWidth : null,
          );

    return _popSafe(
      Scaffold(
        body: SafeArea(
          // The column's own app bar clears the status bar, and the bar's
          // glass runs into the home-indicator inset, so the top inset is the
          // app bar's and the bottom one the list's and the bar's to spend.
          top: false,
          bottom: false,
          // The desktop reading measure is a property of the pane, not of
          // chat: a dormant goal must not stretch its cards across the whole
          // window, and a narrow pane behind a wide sidebar must not be
          // split. The conversation never takes a column of its own — it
          // slides in over the page as a side sheet.
          child: LayoutBuilder(
            builder: (context, constraints) {
              _scheduleAutoSpan(
                context,
                paneWidth: constraints.maxWidth,
                railWidth: DetailSplitView.fits(constraints.maxWidth)
                    ? constraints.maxWidth / 2
                    : 0,
              );
              return dashboard(constraints.maxWidth);
            },
          ),
        ),
      ),
    );
  }
}
