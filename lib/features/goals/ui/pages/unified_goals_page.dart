import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_floating_action_button.dart';
import 'package:lotti/features/design_system/components/cards/ds_rows_card.dart';
import 'package:lotti/features/design_system/components/empty_states/design_system_empty_state.dart';
import 'package:lotti/features/design_system/components/headers/ds_page_header_band.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/ds_surface_elevation.dart';
import 'package:lotti/features/design_system/theme/typography_helpers.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/service/goal_health_refresh_service.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/ui/unified/goal_coach_card.dart';
import 'package:lotti/features/goals/ui/unified/unified_goal_row.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/habits/state/habits_state.dart';
import 'package:lotti/features/habits/state/heatmap/habit_heatmap_controller.dart';
import 'package:lotti/features/habits/ui/widgets/habit_action_row.dart';
import 'package:lotti/features/habits/ui/widgets/habits_chart_card.dart';
import 'package:lotti/features/habits/ui/widgets/habits_section_header.dart';
import 'package:lotti/features/habits/ui/widgets/habits_summary_card.dart';
import 'package:lotti/features/habits/ui/widgets/heatmap/habit_heatmap_card.dart';
import 'package:lotti/features/habits/ui/widgets/status_segmented_control.dart';
import 'package:lotti/features/lockdown/state/lockdown_controller.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/async_value_settled.dart';
import 'package:lotti/utils/date_utils_extension.dart';
import 'package:lotti/utils/goal_routes.dart';
import 'package:lotti/widgets/layout/first_load_hold.dart';
import 'package:lotti/widgets/nav_bar/design_system_bottom_navigation_bar.dart';
import 'package:lotti/widgets/nav_bar/mobile_navigation_launcher.dart';
import 'package:material_ui/material_ui.dart';

/// The unified Goals tab (flag: `enable_unified_goals`; design handover
/// "Goals, Unified" §4.2): the title as a band that
/// stays put ([DsPageHeaderBand]), and beneath it one calm centered column
/// in the Habits page's visual language — the day's briefing, the Done-today
/// summary card, the goals as one rows card of [UnifiedGoalRow]s, the
/// archive, the "not in a goal" habit group, then the aggregate Consistency
/// heatmap and Completion-rate chart.
///
/// The habits controller and heatmap controller are read once here, so the
/// daily loop (page-open → + → Record) costs exactly what it costs on the
/// Habits tab. The Due/Later/Recorded/All tabs select the ungrouped habit rows;
/// a goal row carries no habit rows, so the tabs never change what a goal
/// row says.
class UnifiedGoalsPage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<UnifiedGoalsPage> createState() => _UnifiedGoalsPageState();
}

class _UnifiedGoalsPageState extends ConsumerState<UnifiedGoalsPage>
    with GoalHealthRefreshOnEntry {
  final _scrollController = ScrollController();

  /// Fires just past local midnight so the lifecycle-gated sets
  /// (recordable ids, orphan rows, the scoped summary) recompute the moment
  /// a habit's activeFrom/activeUntil boundary passes — a page parked
  /// overnight must not keep offering rows the recording path would reject
  /// the next day. Rescheduled after each fire.
  Timer? _midnightTimer;

  /// One per goal, so a row that changes group moves with its state and
  /// focus instead of being built anew in the other card.
  final _rowKeys = <String, GlobalKey>{};

  /// Whether every goal's health has been read once.
  bool _healthsWereRead = false;

  @override
  void initState() {
    _scrollController.addListener(getIt<UserActivityService>().updateActivity);
    super.initState();
    _scheduleMidnightRebuild();
  }

  void _scheduleMidnightRebuild() {
    final now = ref.read(habitsNowProvider)();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    _midnightTimer?.cancel();
    _midnightTimer = Timer(
      // A second past the boundary so day-granular comparisons land firmly
      // on the new date.
      nextMidnight.difference(now) + const Duration(seconds: 1),
      () {
        if (!mounted) return;
        // The controller's buckets are time-derived too (`showFrom` moves a
        // habit between Due and Later at the boundary) — a bare rebuild
        // would re-gate against yesterday's split. The heatmap projection
        // has no clock of its own either: without this it keeps yesterday's
        // range cap, today-cell and streak baselines until a data event.
        // Both refreshes preserve their established state — never an
        // invalidate, which would flash the grid empty (no-flash rule).
        unawaited(ref.read(habitsControllerProvider.notifier).refreshNow());
        unawaited(
          ref.read(habitHeatmapControllerProvider.notifier).refreshNow(),
        );
        ref.invalidate(goalRecordableHabitIdsProvider);
        setState(() {});
        _scheduleMidnightRebuild();
      },
    );
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final state = ref.watch(habitsControllerProvider);
    final streaks = ref.watch(habitHeatmapControllerProvider).streaksByHabit;
    final agents = ref.watch(activeGoalAgentsProvider);
    final archivedAgents = ref.watch(dormantGoalAgentsProvider);
    // Stale-while-revalidate: background wakes reload the provider
    // constantly; an established list must never flash away. Before the
    // first value the goal section renders nothing — unless that first load
    // FAILED, which must say so instead of silently hiding every goal and
    // ungrouped habit (the agents list's own rule).
    // A goal's category is its identity's allowed-category set (see
    // `goal_timeline_page.dart`); lockdown hides goals outside the locked
    // set. Filtered here rather than in the agent providers, which the
    // runtime watchers share and which must keep every goal alive.
    final lockdown = ref.watch(lockdownControllerProvider);
    bool visibleUnderLockdown(AgentIdentityEntity identity) =>
        !lockdown.isActive || identity.allowedCategoryIds.any(lockdown.allows);
    final identities = (agents.value ?? const <AgentIdentityEntity>[])
        .where(visibleUnderLockdown)
        .toList(growable: false);
    final failedFirstLoad = agents.value == null && agents.hasError;
    final archivedIdentities =
        (archivedAgents.value ?? const <AgentIdentityEntity>[])
            .where(visibleUnderLockdown)
            .toList(growable: false);

    // A quick-complete on any row writes through the shared habit
    // persistence path; the habits controller refetches on the completion
    // notification, but the mounted per-goal progress projections would keep
    // serving their cached pre-completion read. Invalidate them whenever the
    // controller's completion data changes, so each row's count, its place
    // under Today and the coach's line recompute in the same beat — also for
    // a completion that arrived by sync. (The status mark deliberately stays
    // on the evaluator's persisted register until the agent runtime ticks.)
    ref.listen(habitsControllerProvider, (previous, next) {
      if (identical(previous?.habitCompletions, next.habitCompletions)) {
        return;
      }
      ref.invalidate(goalAgentProgressViewForSpanProvider);
    });

    // The due/later/done tabs select habit ROWS; `all` shows every habit
    // that is recordable TODAY. Deliberately the category-UNFILTERED
    // buckets: this page exposes no category-filter control, so it must not
    // silently inherit a selection made on the Habits tab. Every branch
    // additionally intersects with the goal recording path's own lifecycle
    // gate (`GoalHabitCompletionService.isRecordableDay` — active flag AND
    // the activeFrom/activeUntil window): a goal's criteria tree can
    // reference a habit that was deactivated or has aged out of its window,
    // and such a row must not render an actionable quick-complete that the
    // service itself would reject.
    // Lockdown is the one category scope this page does honour: a habit
    // outside the locked category is not recordable here, which keeps it out
    // of the orphan group and out of every goal card's rows alike.
    final gatingNow = ref.watch(habitsNowProvider)();
    final recordableIds = ref.watch(goalRecordableHabitIdsProvider);
    // A skip or miss settles today's decision without earning progress.
    // The three maps resolve corrections to the last outcome for each id.
    final todayYmd = gatingNow.ymd;
    Set<String> visibleToday(Map<String, Set<String>> outcomes) =>
        outcomes[todayYmd]?.intersection(recordableIds) ?? const {};
    final successToday = visibleToday(state.successfulByDay);
    final skippedToday = visibleToday(state.skippedByDay);
    final missedToday = visibleToday(state.failedByDay);
    // A clear leaves a null row in allByDay, but reopens the goal habit.
    final recordedToday = {...successToday, ...skippedToday, ...missedToday};
    final skipped = skippedToday.length;
    final missed = missedToday.length;
    final open = recordableIds.length - recordedToday.length;
    final outcomeCaption = skipped + missed == 0
        ? null
        : [
            messages.habitsToGoCount(open),
            if (skipped > 0)
              '${messages.habitCompletionStatusSkipped} $skipped',
            if (missed > 0) '${messages.goalAssessmentMissed} $missed',
          ].join(' · ');

    // Which habits any goal claims, from the resolved specs' criteria trees.
    // Orphan membership must not flicker while per-goal health is still on
    // its FIRST load, so the group renders only once every health has a
    // value (stale values from a background refresh are fine).
    final healths = [
      for (final identity in identities)
        ref.watch(goalAgentHealthProvider(identity.agentId)),
    ];
    // `agents.hasValue` guards the first load: with no identities resolved
    // yet, `every` on the empty healths list is vacuously true and cached
    // habit state would flash into "not in a goal" before jumping back. A
    // health whose FIRST load errored counts as settled (claiming nothing):
    // its card renders header-only, and one failing goal must not black out
    // the whole ungrouped section indefinitely.
    // Once settled it stays so: a goal added later claims its habits when it
    // is read, and must not take the group away until then.
    final healthsResolved = _healthsWereRead |=
        agents.hasValue && healths.every((health) => health.isSettled);
    final claimedHabitIds = <String>{
      for (final health in healths)
        if (health.value?.spec?.criteria case final criteria?)
          ...goalCriterionHabitIds(criteria),
    };
    // Opening Goals pulls every goal's health signals forward — nothing else
    // on this page imports, so the cards would otherwise be as stale as the
    // last time something else happened to fetch.
    refreshHealthSignals([
      for (final health in healths) ?health.value?.spec?.criteria,
    ]);

    // Where each goal sits today: under Today, any day of its period, or not
    // today. Computed here, once, so the rows, their groups and the coach's
    // line are one reading of the same progress.
    final today = GoalWindow.dayUtc(gatingNow);
    final homes = [
      for (final identity in identities)
        ref.watch(goalHomeRowProvider(identity.agentId)),
    ];
    final entries = <GoalHomeEntry>[
      for (final (index, identity) in identities.indexed)
        (
          agentId: identity.agentId,
          title: healths[index].value?.spec?.title ?? identity.displayName,
          row: homes[index].row,
          behind: homes[index].behind,
        ),
    ];
    // Her line counts goals, so it waits for every goal's first read rather
    // than counting up as they arrive. A goal added later is counted once it
    // is read; until then the last whole reading stays.
    final counted = ref.watch(goalHomeSettledEntriesProvider);

    // The page has one filled button: on the first goal that waits.
    final firstWaiting = entries.indexWhere((entry) => entry.row.needsYou);

    // Keep filters reachable when a selection has zero matches.
    final hasUngrouped =
        healthsResolved &&
        recordableIds.any((id) => !claimedHabitIds.contains(id));

    final orphanSource = switch (state.displayFilter) {
      HabitDisplayFilter.openNow => state.openNowAll,
      HabitDisplayFilter.pendingLater => state.pendingLaterAll,
      HabitDisplayFilter.completed => state.completedAll,
      HabitDisplayFilter.all => [
        ...state.openNowAll,
        ...state.pendingLaterAll,
        ...state.completedAll,
      ],
    };
    // Same lifecycle gate as the goal-owned rows: an orphan row's
    // quick-complete must not offer what the recording path would reject.
    final orphanHabits = hasUngrouped
        ? orphanSource
              .where(
                (habit) =>
                    recordableIds.contains(habit.id) &&
                    !claimedHabitIds.contains(habit.id),
              )
              .toList()
        : const <HabitDefinition>[];

    HabitActionRow buildOrphanRow(HabitDefinition habitDefinition) {
      return HabitActionRow(
        key: Key('unified-orphan-${habitDefinition.id}'),
        habitId: habitDefinition.id,
        completedToday: successToday.contains(habitDefinition.id),
        autoCompleted: state.autoCompletedToday.containsKey(habitDefinition.id),
        autoCompleteReason: state.autoCompletedToday[habitDefinition.id],
        autoCompletedAt: state.autoCompletedAt(habitDefinition.id),
        currentStreak: streaks[habitDefinition.id] ?? 0,
        history: habitHistoryMarks(
          state,
          habitDefinition.id,
          count: habitHistoryDays(context),
        ),
      );
    }

    // While the mobile navigation launcher carries this page's create action
    // on its own row (see [unifiedGoalsDockAction]) the page floats no button
    // of its own — a copy above the launcher would put two create affordances
    // in the same corner — and the list stops reserving that button's
    // footprint at the bottom of its scroll.
    final launcherOwnsCreateAction = mobileNavigationLauncherOwnsPageActions(
      context,
    );

    return Scaffold(
      backgroundColor: dsPageSurface(context),
      floatingActionButton: launcherOwnsCreateAction
          ? null
          : DesignSystemBottomNavigationFabPadding(
              child: DesignSystemFloatingActionButton(
                semanticLabel: messages.goalSetupTitle,
                onPressed: createGoalFromGoalsList,
              ),
            ),
      body: SafeArea(
        child: Column(
          children: [
            DsPageHeaderBand(
              maxContentWidth: kUnifiedGoalsContentMaxWidth,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  messages.navTabTitleGoals,
                  style: calmPageTitleStyle(tokens),
                ),
              ),
            ),
            Expanded(
              // Centered against the ACTUAL pane, not the window: in desktop layout
              // this page renders beside the navigation sidebar, and window-width
              // arithmetic would subtract the sidebar twice (the agents-page idiom).
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth:
                        kUnifiedGoalsContentMaxWidth + tokens.spacing.step5 * 2,
                  ),
                  // A goal's group is known once it is read: shown before, its
                  // row lands under Not today and then moves.
                  child: FirstLoadHold(
                    subject: UnifiedGoalsPage,
                    ready: goalsListReadyProvider,
                    loading: const SizedBox.expand(),
                    child: CustomScrollView(
                      controller: _scrollController,
                      slivers: [
                        SliverPadding(
                          // The side gutter every list page shares — Tasks and
                          // People sit on `step5` too — so the cards line up from
                          // one tab to the next.
                          padding: EdgeInsets.fromLTRB(
                            tokens.spacing.step5,
                            tokens.spacing.sectionGap,
                            tokens.spacing.step5,
                            tokens.spacing.step6 +
                                DesignSystemBottomNavigationBar.occupiedHeight(
                                  context,
                                ) +
                                // The floating button's own footprint — nothing to
                                // clear once the launcher owns the action.
                                (launcherOwnsCreateAction
                                    ? 0
                                    : tokens.spacing.step12),
                          ),
                          // Built whole and kept resident, not a lazy SliverList:
                          // the page is a bounded stack of heavy cards (the goal
                          // cards' progress and assessment reads, the multi-year
                          // heatmap, the chart), and a lazy list built the bottom
                          // ones mid-scroll — a visible stall — and disposed the top
                          // ones off-screen, reloading every goal on the way back.
                          // Everything now builds once when the page opens and stays
                          // until the page itself goes; the app shell already pauses
                          // a hidden tab's tickers, and each goal card's own
                          // animation runs only while it is on screen.
                          sliver: SliverToBoxAdapter(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: _paintedApart([
                                // Her one line about today, above the goals it
                                // counts.
                                if (counted.resolved &&
                                    counted.entries.isNotEmpty) ...[
                                  GoalCoachCard(
                                    entries: counted.entries,
                                    today: today,
                                  ),
                                  SizedBox(height: tokens.spacing.sectionGap),
                                ],
                                // A first load that failed says so and offers the
                                // read again; a failed background reload keeps the
                                // goals it has.
                                if (failedFirstLoad)
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: tokens.spacing.sectionGap,
                                    ),
                                    child: DesignSystemEmptyState(
                                      key: const ValueKey(
                                        'unified-goals-load-failed',
                                      ),
                                      icon: LottiIcons.warning,
                                      title: messages.goalsLoadFailed,
                                      action: DesignSystemButton(
                                        key: const ValueKey(
                                          'unified-goals-retry',
                                        ),
                                        label: messages.goalTryAgain,
                                        variant:
                                            DesignSystemButtonVariant.secondary,
                                        onPressed: () => ref
                                          ..invalidate(activeGoalAgentsProvider)
                                          ..invalidate(
                                            dormantGoalAgentsProvider,
                                          ),
                                      ),
                                    ),
                                  ),
                                // The page's own first run gets the same designed
                                // invitation its sub-states already have: a blank
                                // stretch of chrome with an unexplained FAB is not an
                                // empty state. Gated on a RESOLVED first load — the
                                // no-flash rule: while loading, render nothing here.
                                if (agents.hasValue &&
                                    identities.isEmpty &&
                                    archivedIdentities.isEmpty &&
                                    !failedFirstLoad)
                                  const _NoGoalsYet(),
                                // One rows card per group, as the People and task
                                // lists group their rows: a divider between goals,
                                // no border, no box per goal.
                                for (final group in GoalHomeGroup.values)
                                  if (entries.any(
                                    (entry) => entry.row.group == group,
                                  )) ...[
                                    _GroupHeading(group: group),
                                    DsRowsCard(
                                      key: ValueKey(
                                        'unified-goals-rows-${group.name}',
                                      ),
                                      // The page is `dsPageSurface`; the card one
                                      // step lighter in both themes.
                                      color: dsCardSurface(context),
                                      rows: [
                                        for (final (index, entry)
                                            in entries.indexed)
                                          if (entry.row.group == group)
                                            KeyedSubtree(
                                              key: _rowKeys.putIfAbsent(
                                                entry.agentId,
                                                GlobalKey.new,
                                              ),
                                              child: UnifiedGoalRow(
                                                key: Key(
                                                  'unified-goal-card-${entry.agentId}',
                                                ),
                                                identity: identities[index],
                                                home: entry.row,
                                                today: today,
                                                primary: index == firstWaiting,
                                              ),
                                            ),
                                      ],
                                    ),
                                    SizedBox(
                                      height: tokens.spacing.cardItemSpacing,
                                    ),
                                  ],
                                // What is ticked off today across every habit,
                                // under the goals it belongs to.
                                HabitsSummaryCard(
                                  visibleHabitIds: recordableIds,
                                  doneHabitIds: successToday,
                                  outcomeCaption: outcomeCaption,
                                  // Scoped to the recordable set, from the SAME
                                  // per-habit streaks the visible row chains render —
                                  // a hidden out-of-window habit's streak must not be
                                  // advertised here.
                                  streakCounts: (
                                    short: recordableIds
                                        .where((id) => (streaks[id] ?? 0) >= 3)
                                        .length,
                                    long: recordableIds
                                        .where((id) => (streaks[id] ?? 0) >= 7)
                                        .length,
                                  ),
                                ),
                                SizedBox(height: tokens.spacing.sectionGap),
                                if (archivedIdentities.isNotEmpty) ...[
                                  SizedBox(height: tokens.spacing.step3),
                                  _ArchivedGoalsSection(
                                    identities: archivedIdentities,
                                  ),
                                ],
                                if (hasUngrouped) ...[
                                  HabitsSectionHeader(
                                    label: messages
                                        .unifiedGoalsUngroupedHabitsHeader,
                                    count: orphanHabits.length,
                                  ),
                                  SingleChildScrollView(
                                    key: const ValueKey(
                                      'ungrouped-habit-filter',
                                    ),
                                    scrollDirection: Axis.horizontal,
                                    child: HabitStatusSegmentedControl(
                                      filter: state.displayFilter,
                                      completedLabel:
                                          messages.goalAssessmentRecorded,
                                      onValueChanged: ref
                                          .read(
                                            habitsControllerProvider.notifier,
                                          )
                                          .setDisplayFilter,
                                    ),
                                  ),
                                  SizedBox(height: tokens.spacing.step3),
                                  ...orphanHabits.map(buildOrphanRow),
                                ],
                                SizedBox(height: tokens.spacing.sectionGap),
                                // Unfiltered: the aggregate heatmap must not inherit
                                // the Habits tab's hidden category selection either.
                                const HabitHeatmapCard(
                                  key: ValueKey('goals-heatmap'),
                                  ignoreCategoryFilter: true,
                                ),
                                SizedBox(height: tokens.spacing.sectionGap),
                                const HabitsChartCard(
                                  key: ValueKey('goals-completion-chart'),
                                ),
                              ]),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Each of the resident column's cards in its own layer, as the lazy list it
/// replaced painted them: a scroll frame then only moves layers, rather than
/// repainting every card — the multi-year heatmap's cells, the chart — the
/// column holds. Spacers stay bare; they paint nothing.
List<Widget> _paintedApart(List<Widget> children) => [
  for (final child in children)
    if (child is SizedBox)
      child
    else
      RepaintBoundary(
        key: child.key == null ? null : ValueKey(child.key),
        child: child,
      ),
];

/// "Today", "Any day this week", "Not today": the heading over one group of
/// goals, in the section-heading style the page's other groups use.
class _GroupHeading extends StatelessWidget {
  const new({required this.group});

  final GoalHomeGroup group;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    return Padding(
      padding: EdgeInsets.only(
        left: tokens.spacing.step2,
        bottom: tokens.spacing.step3,
      ),
      child: Semantics(
        header: true,
        child: Text(
          switch (group) {
            GoalHomeGroup.today => messages.goalTodayBriefingTitle,
            GoalHomeGroup.anyDay => messages.goalHomeGroupAnyDay,
            GoalHomeGroup.notToday => messages.goalHomeGroupNotToday,
          },
          key: ValueKey('unified-goals-heading-${group.name}'),
          style: tokens.typography.styles.subtitle.subtitle2.copyWith(
            color: tokens.colors.text.mediumEmphasis,
          ),
        ),
      ),
    );
  }
}

/// An invitation, not an apology (the check-in rail's own empty-state
/// pattern): says what a goal is for and offers the one action that starts
/// one, in the design system's one empty-state grammar.
class _NoGoalsYet extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacing.sectionGap),
      child: DesignSystemEmptyState(
        icon: LottiIcons.flag,
        hint: context.messages.unifiedGoalsEmptyInvitation,
        action: DesignSystemButton(
          key: const ValueKey('unified-goals-empty-cta'),
          label: context.messages.goalSetupTitle,
          leadingIcon: LottiIcons.add,
          variant: DesignSystemButtonVariant.secondary,
          onPressed: createGoalFromGoalsList,
        ),
      ),
    );
  }
}

class _ArchivedGoalsSection extends StatelessWidget {
  const new({required this.identities});

  final List<AgentIdentityEntity> identities;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Material(
      color: tokens.colors.surface.enabled,
      borderRadius: BorderRadius.circular(tokens.radii.l),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        key: const ValueKey('unified-goals-archive'),
        title: Text(
          context.messages.unifiedGoalsArchivedTitle(identities.length),
          style: tokens.typography.styles.subtitle.subtitle2.copyWith(
            color: tokens.colors.text.highEmphasis,
          ),
        ),
        childrenPadding: EdgeInsets.fromLTRB(
          tokens.spacing.cardPadding,
          0,
          tokens.spacing.cardPadding,
          tokens.spacing.cardPadding,
        ),
        children: [
          DsRowsCard(
            color: dsCardSurface(context),
            rows: [
              for (final identity in identities)
                UnifiedGoalRow(
                  key: Key('unified-archived-goal-card-${identity.agentId}'),
                  identity: identity,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Opens the guided setup, which offers the form. The one entry point every create
/// affordance on this page goes through — the floating button, the empty
/// state's inline call to action, and the mobile navigation launcher's
/// docked action — so none of them can drift from the others.
void createGoalFromGoalsList() => beamToNamed(goalSetupPath);

/// The goals list's create action as the mobile navigation launcher shows it.
///
/// Glyph-only, like the floating button it replaces: this page is titled
/// Goals and lists goals, so the plus needs no word to say what it makes.
MobileNavDockAction unifiedGoalsDockAction(
  BuildContext context,
  WidgetRef ref,
) => MobileNavDockAction.glyph(
  label: context.messages.goalSetupTitle,
  icon: LottiIcons.add,
  onPressed: createGoalFromGoalsList,
);
