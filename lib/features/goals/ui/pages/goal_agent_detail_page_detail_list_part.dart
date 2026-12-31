part of 'goal_agent_detail_page.dart';

/// The resolved state one [_GoalDetailList._detailList] build reads, computed
/// once per page build.
typedef _GoalDetailInputs = ({
  DsTokens tokens,
  AsyncValue<GoalAgentHealth> healthAsync,
  AgentDomainEntity? agentState,
  AgentIdentityEntity goalIdentity,
  bool isActive,
  GoalAgentHealth? health,
  GoalSpecVersionEntity? spec,
  bool rangeFailed,
  GoalProgressView? progress,
  int renderedTimeSpanDays,
  List<GoalAssessmentRecord> assessments,
  List<({NudgeBannerEntry entry, DateTime? shellHiddenUntil})> nudges,
  bool hasStandingAssessment,
  AgentReportEntity? latestReport,
  VoidCallback openComposer,
  Widget Function({int? maxBeats}) checkInsCard,
  bool hasPanel,
});

/// The goal detail page's scrolling list of cards, from one build's inputs.
extension _GoalDetailList on _GoalAgentDetailPageState {
  Widget _detailList(
    BuildContext context,
    _GoalDetailInputs inputs, {
    double? contentMaxWidth,
    bool showRail = false,
  }) {
    final (
      :tokens,
      :healthAsync,
      :agentState,
      :goalIdentity,
      :isActive,
      :health,
      :spec,
      :rangeFailed,
      :progress,
      :renderedTimeSpanDays,
      :assessments,
      :nudges,
      :hasStandingAssessment,
      :latestReport,
      :openComposer,
      :checkInsCard,
      :hasPanel,
    ) = inputs;
    final canReflect = isActive && spec != null;
    // What the goal counts was agreed only days ago: nothing in it can be
    // behind yet, and what is empty waits until there is something to show.
    final isNew =
        spec != null &&
        clock.now().difference(spec.createdAt) < const Duration(days: 7);
    final thisWeek =
        !hasPanel &&
            progress != null &&
            !(isNew &&
                progress.compactWindow.every(
                  (day) => day == DayMarkState.none,
                ) &&
                assessments.isEmpty) &&
            GoalThisWeekCard.shouldShow(progress, canReflect: canReflect)
        ? GoalThisWeekCard(
            progress: progress,
            scrollGroup: _trackScrollGroup,
            // The user's own verdict outranks the measurement in the
            // strip: a day they filed as missed must not keep rendering as
            // the neutral grey of a day with no data.
            //
            // Scoped to the ACTIVE spec. Spec versions are immutable and
            // the history keeps them all, so an unscoped map would let a
            // verdict passed on the old criteria colour the same date
            // under the new ones — a judgement of a goal that no longer
            // exists.
            ratingsByDay: spec == null
                ? const {}
                : latestRatingsByDay(
                    assessments,
                    specVersionId: spec.id,
                  ),
            onReflectDay: !canReflect
                ? null
                : (day) => _openReflection(
                    spec: spec,
                    progress: progress,
                    assessments: assessments,
                    day: day,
                  ),
          )
        : null;
    final agentRead = _AgentReadCard(
      key: const ValueKey('goal-section-read'),
      agentId: agentId,
      identity: goalIdentity,
      agentState: agentState is AgentStateEntity ? agentState : null,
      canRefresh: isActive,
      healthAsync: healthAsync,
      report: latestReport,
    );
    final sections = <Widget>[
      _GoalHeader(
        key: _headerKey,
        identity: goalIdentity,
        health: health,
        healthAvailable: healthAsync.hasValue,
        progress: progress,
        spec: spec,
        // An ACTIVE goal's header stays tidy — the title names the goal
        // and the full definition lives behind Edit goal. A dormant goal
        // has no Edit doorway, so the header is the statement's only
        // remaining surface and must keep showing it.
        showStatement: !isActive,
        // Whatever the page is ACTUALLY showing as an assessment — the
        // spec-matched report when there is one, otherwise the one-liner
        // the card falls back to. Keying only off the report let the chip
        // reappear on exactly the surfaces still displaying a summary.
        hasStandingAssessment: hasStandingAssessment,
      ),
      // A goal a newer version measures in a way this one cannot read
      // (ADR 0145): said once, at the top, because everything under it is
      // incomplete — no fresh read, no edit, a dimension missing.
      if (spec != null && goalCriterionHasUnsupported(spec.criteria)) ...[
        SizedBox(height: tokens.spacing.cardItemSpacing),
        DesignSystemInlineCallout(
          key: const ValueKey('goal-unsupported-criterion-callout'),
          icon: LottiIcons.info,
          title: context.messages.goalUnsupportedCriterionTitle,
          text: context.messages.goalUnsupportedCriterionBody,
        ),
      ],
      // The hero stack: the agent's narrative above the deterministic
      // week — the two answers to "how is this going" — each at the
      // full content width, so the day strip and the read never trade
      // legibility for a shared row. Sections of their own, so a read
      // rewritten out of sight does not move the week under it.
      //
      // First what the goal asks for today, with the button that
      // records it: the page's one thing to do before anything to read.
      // Where that is a check-in, the panel is the whole of it: its week, its
      // recording and what was said, in one card.
      if (hasPanel)
        KeyedSubtree(
          key: _panelSectionKey,
          child: GoalCheckInPanelCard(
            key: ValueKey('goal-panel-of-$agentId'),
            agentId: agentId,
          ),
        )
      else if (isActive)
        GoalTodayCard(
          key: const ValueKey('goal-section-today'),
          agentId: agentId,
        ),
      // The read LEADS: the agent's judgement is the page's answer to
      // "how is this going", and the deterministic day strip is its
      // first piece of evidence beneath.
      agentRead,
      if (thisWeek != null) ...[
        SizedBox(height: tokens.spacing.cardItemSpacing),
        KeyedSubtree(
          key: const ValueKey('goal-section-week'),
          child: thisWeek,
        ),
      ],
      // What to do next, and the tasks behind it (ADR 0194) — right under
      // the read, since it is the one thing on the page to act on. Like the
      // charter card it carries its own leading gap and renders nothing
      // while it has nothing to show.
      GoalNextStepCard(
        key: const ValueKey('goal-section-next-step'),
        agentId: agentId,
        editable: isActive,
      ),
      // What the user does when the goal gets hard (ADR 0195), under the
      // step it protects.
      GoalPromiseCard(
        key: const ValueKey('goal-section-promise'),
        agentId: agentId,
        editable: isActive,
      ),
      // Every active banner remains reachable here, uncapped. The shell
      // rotates one slot; this goal-owned surface does not. Banners are an
      // interaction channel, not a replacement for the standing report.
      for (final item in nudges) ...[
        SizedBox(height: tokens.spacing.step3),
        NudgeBannerExposureTracker(
          key: ValueKey(
            '${item.entry.nudge.id}:${item.entry.nudge.activationCount}',
          ),
          nudgeId: item.entry.nudge.id,
          child: GoalBannerCard(
            entry: item.entry,
            // Always non-null: a null callback would fall back to the
            // card's default navigate-to-detail — a self-navigation no-op
            // on this page. While the evidence is still resolving the CTA
            // anchors (or quietly no-ops) and heals when progress lands.
            // Answer the banner with the verb it names. A nudge about a
            // habit still opens the one-tap capture sheet; when there is
            // nothing to tick off, the useful answer is to say something —
            // "can't do it right now? Say when you will" — so the CTA opens
            // the check-in composer instead of doing nothing.
            onCtaPressed: () {
              final resolved = progress;
              if (hasPanel) {
                _scrollToPanel();
              } else if (resolved != null && resolved.habits.isNotEmpty) {
                _logToday(resolved);
              } else if (isActive) {
                openComposer();
              } else {
                _scrollToProgress();
              }
            },
          ),
        ),
        if (item.shellHiddenUntil case final hiddenUntil?) ...[
          SizedBox(height: tokens.spacing.step1),
          _GoalBannerShellReturnCountdown(hiddenUntil: hiddenUntil),
        ],
      ],
      // The panel's week is that one count already.
      if (progress != null && !hasPanel) ...[
        SizedBox(height: tokens.spacing.cardItemSpacing),
        KeyedSubtree(
          key: _progressSectionKey,
          child: GoalProgressCard(
            isNew: isNew,
            progress: progress,
            assessments: assessments,
            specVersionId: spec?.id,
            scrollGroup: _trackScrollGroup,
            // The page-wide range picker rides the first evidence
            // heading — one control for every day track and the chart.
            habitsHeadingTrailing: TimeSpanSegmentedControl(
              // In auto mode the fitted span matches no segment, so none
              // highlights — which is the honest reading: no preset is
              // active until one is chosen.
              timeSpanDays: renderedTimeSpanDays,
              onValueChanged: (days) {
                // An explicit pick ends auto mode for this page instance.
                _rangePicked = true;
                ref.read(habitsControllerProvider.notifier).setTimeSpan(days);
              },
              segments: HabitsChartCard.timeSpans,
            ),
            onHabitOutcomeSelected: !isActive
                ? null
                : ({
                    required day,
                    required habitId,
                    required outcome,
                  }) async {
                    final saved = await ref
                        .read(goalHabitCompletionServiceProvider)
                        .record(
                          agentId: agentId,
                          habitId: habitId,
                          day: day,
                          outcome: outcome,
                        );
                    if (saved) {
                      ref
                        ..invalidate(goalAgentProgressViewProvider(agentId))
                        ..invalidate(goalAgentProgressViewForSpanProvider);
                    }
                    return saved;
                  },
          ),
        ),
      ],
      // The completion-rate chart scoped to THIS goal's habits — same
      // card shell as the habits page, the line computed on the goal's
      // slice of the shared day maps. Gate AND scope from the same
      // retained progress snapshot: during a spec revision the health can
      // carry the new spec while the progress deliberately retains the
      // old one, and mixing the two flashed an empty chart scoped by a
      // habit set the visible rows do not show.
      // Only where the goal is that one habit: a rate over several, or beside
      // readings, is a percentage of nothing the user could act on, and a
      // medicine has none (ADR 0208). The check-in panel has said it already.
      if (!hasPanel &&
          !rangeFailed &&
          progress != null &&
          progress.dimensionCount == 1 &&
          progress.habits.any((habit) => !habit.isMedicine) &&
          !(isNew && progress.habits.single.successesInWindow == 0)) ...[
        SizedBox(height: tokens.spacing.cardItemSpacing),
        HabitsChartCard(
          key: const ValueKey('goal-section-chart'),
          habitIds: {for (final habit in progress.habits) habit.habitId},
          title: context.messages.goalDetailCompletionRateTitle,
          // The page-level picker on the Habits heading governs the range.
          showTimeSpanPicker: false,
        ),
      ],
      // What the goal is FOR, in the user's words (ADR 0140) — under what
      // it counts, which is what the page is opened for.
      GoalCharterCard(
        key: const ValueKey('goal-section-charter'),
        agentId: agentId,
        editable: isActive,
      ),
      // What the agent learned from the user (ADR 0057) — beside what the
      // user wrote the goal is for, and only once there is something.
      GoalKnowledgeSection(
        key: const ValueKey('goal-section-knowledge'),
        agentId: agentId,
      ),
      // Daily reflections deliberately do NOT get a main-column card:
      // they live in the check-ins rail (the flyout on desktop, the
      // check-ins section on phones), where each one is a tight single row.
      //
      // The history comes last, after everything about the goal — the order
      // a person's page keeps, and on a wide pane the same section is the
      // split's timeline column instead.
      if (!showRail) ...[
        SizedBox(height: tokens.spacing.sectionGap),
        // Keyed: the banners above come and go, and an unkeyed section
        // below them would be paired with another by position and built
        // again, folding a check-in the reader had opened.
        KeyedSubtree(
          key: const ValueKey('goal-detail-check-ins'),
          child: checkInsCard(maxBeats: 3),
        ),
      ],
    ];
    // Eager, not lazy: the section count is small and bounded, and the
    // lazily mounted ListView made scrolling janky — heavy cards laid out
    // mid-fling — while also letting scrolled-away sections unmount (which
    // could null out the ensureVisible anchor). A single Column builds the
    // whole page once and scrolls smoothly, and holds the reader's place
    // while a section above it is written.
    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        SliverPadding(
          // The final content clears whatever sits over the page's foot: the
          // docked bar (reserved by its Scaffold as the bottom inset), the
          // device's own inset where there is no bar, and the shell's
          // navigation where that is overlaid.
          // The app's content gutter (`step5`, as a task's and a person's page)
          // holds on small screens, with the centered cap binding on wide ones —
          // the goals list and this page share both numbers with Habits.
          padding: EdgeInsets.fromLTRB(
            tokens.spacing.step5,
            tokens.spacing.step5,
            tokens.spacing.step5,
            tokens.spacing.step5 +
                MediaQuery.paddingOf(context).bottom +
                DesignSystemBottomNavigationBar.occupiedHeight(context),
          ),
          sliver: SliverToBoxAdapter(
            child: ViewportStableColumn(
              key: ValueKey('goal-sections-$agentId'),
              controller: _scrollController,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final section in sections)
                  if (contentMaxWidth == null)
                    section
                  else
                    // The reading measure belongs to the CONTENT, not the scroll
                    // view (constraining the scroll view parks the scrollbar at
                    // the measure's edge, floating mid-pane). CENTERED in the
                    // available width: left-aligned, a wide window carried a
                    // dead right half whenever the chat drawer was closed.
                    //
                    // Each section FILLS the measure: a loose one let a section
                    // narrower than it — the header, sized by its title — shrink
                    // and centre, so the title moved with its length instead of
                    // sharing the cards' left edge.
                    Align(
                      // Derived from the section's key, so a keyed section is still
                      // matched by identity once wrapped — a local key, since a
                      // section's own GlobalKey cannot sit on two widgets.
                      key: switch (section.key) {
                        final key? => ValueKey(key),
                        null => null,
                      },
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: contentMaxWidth),
                        child: SizedBox(width: double.infinity, child: section),
                      ),
                    ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
