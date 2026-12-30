part of 'goal_agent_detail_page.dart';

/// What the chat sheet's header shows. A record, so the page can tell
/// whether anything changed before republishing it.
typedef _GoalChatHeader = ({
  AgentIdentityEntity identity,
  UnifiedGoalStatus? status,
  bool hasStandingAssessment,
  String? recoveryHint,
  String? readingHint,
});

/// The §4b conversation panel, hosted in the shared side sheet on desktop.
/// Its header carries the SAME computed pill as the page — one status
/// vocabulary, one source, so the two can never disagree.
class _GoalChatDrawer extends StatelessWidget {
  const new({
    required this.agentId,
    required this.header,
    required this.onClose,
  });

  final String agentId;
  final _GoalChatHeader header;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final status = header.status;
    final identity = header.identity;
    final hasStandingAssessment = header.hasStandingAssessment;
    final recoveryHint = header.recoveryHint;
    final showPill =
        status != null &&
        !(status == UnifiedGoalStatus.noData && hasStandingAssessment);
    final color = status == null
        ? tokens.colors.text.lowEmphasis
        : unifiedGoalStatusColor(status, tokens.colors);
    // The side sheet owns the panel's edge, width and the scrim behind it;
    // this is only the surface and its column.
    return Material(
      color: dsCardSurface(context),
      child: Column(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: tokens.colors.decorative.level01,
                ),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(tokens.spacing.step3),
              child: Row(
                children: [
                  NudgeBannerPersonaChip(
                    monogram: NudgeBannerPersonaChip.monogramFor(
                      identity.displayName,
                    ),
                    fill: color.withValues(alpha: SurfaceAlphas.washChip),
                  ),
                  SizedBox(width: tokens.spacing.step3),
                  Expanded(
                    child: Wrap(
                      spacing: tokens.spacing.step3,
                      runSpacing: tokens.spacing.step1,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          identity.displayName,
                          // User-authored and unbounded; above an
                          // Expanded chat pane a many-line name would
                          // overflow the drawer's column, so two lines
                          // is the ceiling (the page app bar's rule).
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: tokens.typography.styles.subtitle.subtitle2
                              .copyWith(
                                color: tokens.colors.text.highEmphasis,
                              ),
                        ),
                        if (showPill)
                          UnifiedGoalStatusMark(
                            status: status,
                            recoveryHint: recoveryHint,
                            readingHint: header.readingHint,
                          ),
                      ],
                    ),
                  ),
                  DesignSystemIconAction(
                    key: const ValueKey('goal-chat-drawer-close'),
                    icon: LottiIcons.close,
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    onPressed: onClose,
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: GoalAgentChatPane(agentId: agentId, showHeader: false),
          ),
        ],
      ),
    );
  }
}

class _GoalHeader extends StatelessWidget {
  const new({
    required this.identity,
    required this.health,
    required this.healthAvailable,
    required this.progress,
    required this.spec,
    required this.hasStandingAssessment,
    required this.showStatement,
    super.key,
  });

  final AgentIdentityEntity identity;
  final GoalAgentHealth? health;
  final bool healthAvailable;

  /// The goal's dimensions, for what the status leaves out.
  final GoalProgressView? progress;
  final GoalSpecVersionEntity? spec;

  /// Whether the header renders the goal statement. False on an active
  /// goal (the definition lives behind Edit goal); true on a dormant one,
  /// where no Edit doorway exists and this is the statement's only surface.
  final bool showStatement;

  /// Whether the agent has already published an assessment of this goal.
  /// Suppresses the "No data" pill, which would otherwise sit directly
  /// above a report that plainly does assess the goal.
  final bool hasStandingAssessment;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    // The SAME four-pill vocabulary as the unified Goals list (§4b: the
    // page pill and the drawer pill can never disagree, and neither may the
    // list's) — with the same display rules: only a resolved health carries
    // a verdict, and a "No data" pill must not sit directly above a
    // standing assessment that plainly contains data-driven judgement.
    final status = healthAvailable
        ? unifiedGoalStatusOf(health?.trackStatus)
        : null;
    final showPill =
        status != null &&
        !(status == UnifiedGoalStatus.noData && hasStandingAssessment);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The goal's category above its name, changeable in place — the
        // person page's selector, so a category reads and moves the same
        // way on every page an agent serves.
        Consumer(
          builder: (context, ref, _) {
            final agentId = identity.agentId;
            final categoryAsync = ref.watch(goalCategoryIdProvider(agentId));
            if (!categoryAsync.hasValue) {
              return const SizedBox(height: TapTargets.compact);
            }
            // The container, not this widget's ref: the crumb's Undo can run
            // after the user has left the page.
            final container = ProviderScope.containerOf(context);
            return CategoryCrumb(
              key: const ValueKey('goal-category-crumb'),
              entryId: ref.watch(goalEntryIdProvider(agentId)),
              categoryId: categoryAsync.value,
              onMoved: (_) =>
                  container.invalidate(goalCategoryIdProvider(agentId)),
            );
          },
        ),
        SizedBox(height: tokens.spacing.step1),
        // The title starts on the gutter, under the category, as the
        // person's name does: the agent is named on its card, and a letter
        // disc here read as a second category.
        Wrap(
          spacing: tokens.spacing.step3,
          runSpacing: tokens.spacing.step2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            // The person page's name tier: both pages title their
            // subject alike, a step above their section headings.
            Text(
              spec?.title ?? identity.displayName,
              style: calmPageTitleStyle(tokens),
            ),
            if (showPill)
              UnifiedGoalStatusMark(
                status: status,
                recoveryHint: goalRecoveryHint(
                  messages,
                  deficit: health?.deficit,
                  progress: progress,
                ),
                readingHint: goalReadingHint(messages, progress),
              ),
            // Gated on the RAW health: with too little data to judge
            // the goal, a green "Trending up" was the most confident
            // statement in the header and the least supported by the
            // evidence under it.
            if (unifiedGoalStatusOf(health?.trackStatus) !=
                UnifiedGoalStatus.noData)
              if (health?.direction case final direction?)
                GoalHealthDirectionChip(direction: direction),
          ],
        ),
        if (showStatement)
          if (spec?.statement case final statement?) ...[
            SizedBox(height: tokens.spacing.step3),
            Text(
              statement,
              style: tokens.typography.styles.body.bodyMedium.copyWith(
                color: tokens.colors.text.mediumEmphasis,
              ),
            ),
          ],
      ],
    );
  }
}

/// The goal agent's read, in the card every agent's summary wears
/// ([AgentCardShell]).
///
/// Deterministic numbers on this page are never stale by construction; the
/// narrative IS allowed to age. Its age heads the card's menu, and when the
/// runtime marks the report stale the pill on the edge says so and offers the
/// update (the §4b freshness contract). The goal's status stands beside it.
/// The standing preference for automatic updates lives in the page's menu.
class _AgentReadCard extends ConsumerStatefulWidget {
  const new({
    required this.agentId,
    required this.identity,
    required this.agentState,
    required this.canRefresh,
    required this.healthAsync,
    required this.report,
    super.key,
  });

  final String agentId;
  final AgentIdentityEntity identity;
  final AgentStateEntity? agentState;
  final bool canRefresh;
  final AsyncValue<GoalAgentHealth> healthAsync;
  final AgentReportEntity? report;

  @override
  ConsumerState<_AgentReadCard> createState() => _AgentReadCardState();
}

class _AgentReadCardState extends ConsumerState<_AgentReadCard> {
  /// Whether the report's *more* is open: the card shows the sections
  /// behind it, and the read-aloud control speaks them.
  bool _reportExpanded = false;

  void _openInternals() {
    AgentInternalsPanel.show(
      context: context,
      agentId: widget.agentId,
      agentName: widget.identity.displayName,
      subjectEntityId: ref.read(goalEntryIdProvider(widget.agentId)),
    );
  }

  /// The failure's own words, minus executor wrapping. The provider error
  /// ("Insufficient balance…", a timeout, an HTTP status) is the actionable
  /// part — a bare "failed" would leave the user exactly as stranded as the
  /// silence this line replaces.
  static String _failureReason(WakeRunCompletion completion) {
    // A provider's own words first: an empty balance names where to top up.
    final providerMessage = AiErrorUtils.providerMessage(
      wakeFailureCause(completion.error),
    );
    if (providerMessage != null) return providerMessage;
    final raw = completion.error?.toString().trim();
    if (raw == null || raw.isEmpty) return '';
    const wrappers = [
      'Bad state: ',
      'StateError: ',
      'TimeoutException: ',
      'Exception: ',
    ];
    var reason = raw;
    for (final wrapper in wrappers) {
      if (reason.startsWith(wrapper)) {
        reason = reason.substring(wrapper.length);
      }
    }
    return reason;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final report = widget.report;
    final oneLiner = widget.healthAsync.value?.reportOneLiner;
    // Staleness is a judgement OF a displayed read: with no report and no
    // one-liner there is nothing whose freshness could be out of date, and
    // "Out of date" directly above "No report yet" reads as a contradiction.
    final hasReadContent =
        report != null || (oneLiner?.trim().isNotEmpty ?? false);
    final isRefreshing =
        ref.watch(agentIsRunningProvider(widget.agentId)).value ?? false;
    // The last decisive report-wake outcome, so a refresh that DIED
    // (provider out of credits, network down, the executor timeout) tells
    // the user instead of leaving a dead button under an eternal "Out of
    // date". A later successful update emits a completed outcome and clears
    // the line. While a RETRY is in flight the running state takes the
    // stage — scoped to the report-refresh workspace, so an unrelated chat
    // run or Phase A subscription tick for the same agent cannot blink the
    // error away. And a success that arrives by SYNC (another device
    // refreshed) outranks an older local failure: `reportFreshAt` records
    // the successful run's START, so it is compared against this failure's
    // start — a refresh that began after ours began saw at least our
    // evidence, even when its watermark predates our finish.
    final lastOutcome = ref
        .watch(goalReportWakeOutcomeProvider(widget.agentId))
        .value;
    final reportRefreshInFlight =
        ref.watch(goalReportWakeInFlightProvider(widget.agentId)).value ??
        false;
    final reportFreshAt = widget.agentState?.reportFreshAt;
    final failureAnchor = lastOutcome?.startedAt ?? lastOutcome?.finishedAt;
    // Two ways durable evidence outranks the in-process failure: the
    // freshness watermark advanced (a successful refresh, local or synced —
    // start-to-start comparison, see above), or the DISPLAYED report itself
    // was published after this failure began — the timed-out executor's
    // future is deliberately allowed to finish late, and its report arrives
    // by notification without any completed outcome or fresh watermark.
    final supersededByNewerEvidence =
        failureAnchor != null &&
        ((reportFreshAt != null && reportFreshAt.isAfter(failureAnchor)) ||
            (report != null && report.createdAt.isAfter(failureAnchor)));
    final updateFailure =
        !reportRefreshInFlight &&
            lastOutcome != null &&
            lastOutcome.status != WakeRunStatus.completed &&
            !supersededByNewerEvidence
        ? lastOutcome
        : null;
    final nextWakeAt = widget.agentState?.nextWakeAt;
    final automaticUpdatesEnabled = GoalAgentService.automaticUpdatesEnabled(
      widget.identity,
    );
    // The companion reads this report aloud under its own utterance, and
    // stands in for the badge in the goal's own pose (as on the Goals list).
    final sourceId = goalReportSpeechSourceId(widget.agentId);
    // The whole report the card shows, not its first paragraph: the
    // summary, what it made of the check-ins, what comes next, and — while
    // *more* is open — the sections behind it.
    final spokenText = goalReportSpokenText(
      report: report,
      fallback: oneLiner,
      expanded: _reportExpanded,
      messages: messages,
      // Its blocks say what they draw, from the goal as it stands now.
      surfaceSpoken: switch (goalReportStoredSurface(report)) {
        null => null,
        final surface => goalSurfaceSpokenText(surface, (
          messages: messages,
          locale: Localizations.localeOf(context).toLanguageTag(),
          today: GoalWindow.dayUtc(ref.watch(habitsNowProvider)()),
          entries: [
            (
              agentId: widget.agentId,
              title: widget.identity.displayName,
              row: ref.watch(goalHomeRowProvider(widget.agentId)).row,
              behind: ref.watch(goalHomeRowProvider(widget.agentId)).behind,
            ),
          ],
        )),
      },
    );
    // Goals carry no language of their own: the app's language picks the
    // voice of the goal agent's read-aloud model.
    final cloudRoute = TtsCloudRoute.fromProfile(
      ref.watch(goalAgentResolvedSetupProvider(widget.agentId)).value?.profile,
      languageCode: Localizations.localeOf(context).languageCode,
    );
    final pose = goalCompanionPose(
      widget.healthAsync.value?.trackStatus,
      resolved: widget.healthAsync.hasValue,
    );
    // By the Goals list's rule: only a resolved health carries a verdict, and
    // "no data" beside a standing read carries none.
    final status = widget.healthAsync.hasValue
        ? unifiedGoalStatusChip(
            widget.healthAsync.value?.trackStatus,
            hasStandingAssessment: true,
          )
        : null;

    // Before the first report there is nothing to read: no card, until the
    // coach writes, asks for a decision or could not.
    final asks =
        widget.canRefresh &&
        (ref
                .watch(selfTargetedSuggestionListProvider(widget.agentId))
                .value
                ?.open
                .isNotEmpty ??
            false);
    if (!hasReadContent &&
        !asks &&
        // Only a run that writes a read: a chat turn or a tick would show a
        // card with nothing in it and take it away again.
        !reportRefreshInFlight &&
        updateFailure == null &&
        !widget.healthAsync.hasError) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(top: tokens.spacing.cardItemSpacing),
      child: AgentCardShell(
        key: const ValueKey('goal-agent-read-card'),
        name: messages.goalCoachTitle,
        // The companion stands in the goal's own pose, as on the Goals list.
        voice: AgentCardVoice(
          sourceId: sourceId,
          text: spokenText,
          cloudRoute: cloudRoute,
          mood: pose.mood,
          holding: pose.gesture,
        ),
        tag: switch (status) {
          null => null,
          final status => switch (unifiedGoalStatusGlyph(
            status,
            tokens.colors,
          )) {
            null => null,
            (final icon, final color) => AgentCardTag(
              key: const ValueKey('goal-agent-read-status'),
              icon: icon,
              color: color,
              label: unifiedGoalStatusLabel(messages, status),
            ),
          },
        },
        // A goal that is no longer active keeps its last read as it stands:
        // nothing calls it out of date, and nothing updates it.
        freshness: AgentCardFreshness(
          hasReport: hasReadContent || !widget.canRefresh,
          isRunning:
              widget.canRefresh && (isRefreshing || reportRefreshInFlight),
          isStale:
              widget.canRefresh && (widget.agentState?.isReportStale ?? false),
          updatedAt: report?.createdAt,
          nextWakeAt: widget.canRefresh && automaticUpdatesEnabled
              ? nextWakeAt
              : null,
          onUpdate: widget.canRefresh
              ? () => ref
                    .read(goalHabitCompletionServiceProvider)
                    .requestReportRefresh(widget.agentId)
              : null,
          onSkip: () async {
            ref
                .read(goalAgentServiceProvider)
                .skipPendingReportRefresh(widget.agentId);
            return true;
          },
          onWakeDue: () => ref.invalidate(agentStateProvider(widget.agentId)),
        ),
        onOpenDetails: _openInternals,
        summary: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: tokens.spacing.step3,
          children: [
            _GoalReportSummary(
              report: report,
              fallback:
                  oneLiner ??
                  (widget.healthAsync.hasError
                      ? messages.goalDetailHealthUnavailable
                      : messages.goalDetailNoReport),
              fallbackMuted: oneLiner == null,
              expanded: _reportExpanded,
              onToggle: () =>
                  setState(() => _reportExpanded = !_reportExpanded),
            ),
            if (updateFailure != null)
              Row(
                key: const ValueKey('goal-agent-update-failed'),
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: tokens.spacing.step1,
                children: [
                  Icon(
                    LottiIcons.error,
                    size: tokens.typography.styles.body.bodySmall.fontSize,
                    color: tokens.colors.alert.error.ink,
                  ),
                  Expanded(
                    child: Text(
                      switch (lottiAiRefusalMessage(
                            messages,
                            wakeFailureCause(updateFailure.error),
                          ) ??
                          _failureReason(updateFailure)) {
                        '' => messages.goalDetailUpdateFailed,
                        final reason =>
                          messages.goalDetailUpdateFailedWithReason(
                            reason,
                          ),
                      },
                      style: tokens.typography.styles.others.caption.copyWith(
                        color: tokens.colors.alert.error.ink,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
          ],
        ),
        bands: [
          // What the coach asks the user to decide — a habit check-off for a
          // day they named (ADR 0201), a next step, a revision — in the task
          // card's rows, under the read they come from; the history of what
          // was decided shows with the full read, as on a task.
          if (widget.canRefresh)
            GoalSuggestionsBand(
              agentId: widget.agentId,
              showHistory: _reportExpanded,
            ),
          if (_reportExpanded && report != null && goalReportExpandable(report))
            _GoalReportDetail(report: report),
        ],
      ),
    );
  }
}

/// The "back in the bar" caption under a banner that is snoozed or dismissed
/// from the shell dock. A live countdown (the shared [WakeCountdownState]
/// second-tick, TickerMode-aware) rather than a static estimate, and it
/// renders nothing once the deadline passes — at that instant the dock shows
/// the banner again and the caption would be stating a falsehood.
class _GoalBannerShellReturnCountdown extends StatefulWidget {
  const new({required this.hiddenUntil});

  final DateTime hiddenUntil;

  @override
  State<_GoalBannerShellReturnCountdown> createState() =>
      _GoalBannerShellReturnCountdownState();
}

class _GoalBannerShellReturnCountdownState
    extends State<_GoalBannerShellReturnCountdown>
    with WakeCountdownState<_GoalBannerShellReturnCountdown> {
  @override
  DateTime get nextWakeAt => widget.hiddenUntil;

  @override
  void didUpdateWidget(covariant _GoalBannerShellReturnCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hiddenUntil != widget.hiddenUntil) resyncCountdown();
  }

  @override
  void onCountdownExpired() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (countdownSeconds <= 0) return const SizedBox.shrink();
    final tokens = context.designTokens;
    return Row(
      key: const ValueKey('goal-banner-shell-return-countdown'),
      children: [
        Icon(
          LottiIcons.snooze,
          size: tokens.typography.styles.others.caption.fontSize,
          color: tokens.colors.text.lowEmphasis,
        ),
        SizedBox(width: tokens.spacing.step1),
        Expanded(
          child: Text(
            // Wraps freely: the countdown value sits at the END of the
            // sentence in most locales, and a one-line ellipsis would cut
            // off the exact return time this caption exists to state.
            context.messages.goalBannerHiddenFromBar(
              formatCountdown(countdownSeconds),
            ),
            style: tokens.typography.styles.others.caption.copyWith(
              color: tokens.colors.text.lowEmphasis,
            ),
          ),
        ),
      ],
    );
  }
}

/// The check-ins as the split's timeline column: their own scroll axis
/// beside the dashboard, so a long history never drags the cards with it.
class _CheckInRail extends StatelessWidget {
  const new({required this.card});

  final Widget card;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        // The section is set on the rail itself, not in a card with a
        // padding of its own, so the rail keeps it off the divider.
        tokens.spacing.step5,
        // The column runs from the top of the page, beside the goal's own
        // app bar, as a person's timeline does.
        tokens.spacing.step5 + MediaQuery.paddingOf(context).top,
        tokens.spacing.step5,
        // The page no longer cuts the device's bottom inset off (its bar
        // spends it), so the rail clears it here.
        tokens.spacing.step5 + MediaQuery.paddingOf(context).bottom,
      ),
      child: card,
    );
  }
}
