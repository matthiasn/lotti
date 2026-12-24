part of 'goal_agent_detail_page.dart';

/// The goal's report at a glance (ADR 0201): the blocks the coach chose, its
/// summary, and the first thing that comes next. The rest of what it wrote is
/// one tap away in [_GoalReportDetail], never dropped.
class _GoalReportSummary extends StatelessWidget {
  const new({
    required this.report,
    required this.fallback,
    required this.fallbackMuted,
    required this.expanded,
    required this.onToggle,
  });

  final AgentReportEntity? report;
  final String fallback;
  final bool fallbackMuted;

  /// Whether Read more is open. Held by the read card, whose read-aloud
  /// control speaks what the card shows ([goalReportSpokenText]).
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final report = this.report;
    final tldr = report?.tldr?.trim() ?? '';
    final content = report?.content.trim() ?? '';
    final surface = goalReportStoredSurface(report);
    final actions = goalReportActions(goalReportSections(report));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Drawn from the goal block catalog. A read without a surface, or
        // with one this build cannot draw, is its words below, which say
        // the same.
        if (surface != null) ...[
          GoalSurfaceView(
            key: const ValueKey('goal-report-surface'),
            surface: surface,
          ),
          SizedBox(height: tokens.spacing.step3),
        ],
        if (tldr.isEmpty && content.isEmpty && fallbackMuted)
          Text(
            fallback,
            style: agentReportBodyStyle(
              context,
            ).copyWith(color: tokens.colors.aiCard.metaText),
          )
        else
          TldrBody(
            disclosureKey: const ValueKey('goal-report-disclosure'),
            tldr: [tldr, content, fallback].firstWhere(
              (text) => text.isNotEmpty,
              orElse: () => '',
            ),
            expanded: expanded,
            onToggle: goalReportExpandable(report) ? onToggle : null,
          ),
        // The first action sits with the summary, not behind Read more: the
        // one part of a standing report that asks something of you is not
        // gated behind the part that only informs.
        if (actions != null) ...[
          const _GoalReportRule(),
          // Named, so the briefing's weight reads at a glance: what stands
          // is a sentence above; what comes next is this list.
          Text(
            context.messages.goalReportSectionNext,
            key: const ValueKey('goal-report-next-heading'),
            style: _goalReportHeading(tokens),
          ),
          SizedBox(height: tokens.spacing.step1),
          SelectionArea(
            child: AgentMarkdownView(
              '- ${actions.first}',
              style: agentReportBodyStyle(context),
            ),
          ),
        ],
      ],
    );
  }
}

TextStyle _goalReportHeading(DsTokens tokens) => tokens
    .typography
    .styles
    .subtitle
    .subtitle2
    .copyWith(color: tokens.colors.text.highEmphasis);

/// What Read more opens on a goal: the other actions, what the agent made of
/// the user's check-ins, and the sections behind the numbers.
class _GoalReportDetail extends StatelessWidget {
  const new({required this.report});

  final AgentReportEntity report;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final sections = goalReportSections(report);
    final reflection = goalReportReflection(sections);
    final more = goalReportActions(sections)?.skip(1).toList() ?? const [];
    final body = agentReportBodyStyle(context);
    return AgentCardBand(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The list goes on where the first action left off.
          if (more.isNotEmpty) ...[
            SelectionArea(
              child: AgentMarkdownView(
                [for (final action in more) '- $action'].join('\n'),
                key: const ValueKey('goal-report-more-actions'),
                style: body,
              ),
            ),
            const _GoalReportRule(),
          ],
          // What the user said, answered: the part of the report written
          // about the person's own words instead of the numbers.
          if (reflection != null) ...[
            Text(
              messages.goalReportSectionReflection,
              key: const ValueKey('goal-report-reflection-heading'),
              style: _goalReportHeading(tokens),
            ),
            // Which of their words it answers, so "From your check-ins" is
            // checkable rather than taken on trust.
            if (_answeredOf(report) case final answered?)
              Text(
                messages.goalReportReflectionAnswers(
                  answered
                      .map(DateFormat.MMMd(messages.localeName).format)
                      .join(', '),
                ),
                key: const ValueKey('goal-report-reflection-answers'),
                style: tokens.typography.styles.others.caption.copyWith(
                  color: tokens.colors.text.mediumEmphasis,
                ),
              ),
            SizedBox(height: tokens.spacing.step1),
            SelectionArea(child: AgentMarkdownView(reflection, style: body)),
            const _GoalReportRule(),
          ],
          // Sections when the report carries them, the flat text when it
          // does not. The sentences are model-authored in the user's own
          // language, so the composer cannot wrap them in headings without
          // injecting English — the headings are added here instead, which
          // also means they follow the app language rather than whichever
          // one the report was written in.
          SelectionArea(
            child: sections != null
                ? _GoalReportSections(sections: sections)
                : AgentMarkdownView(report.content.trim(), style: body),
          ),
        ],
      ),
    );
  }
}

enum _GoalDetailMenuAction {
  edit,
  updateRead,
  automaticUpdates,
  internals,
  delete,
}

class _GoalActionsMenuButton extends ConsumerWidget {
  const new({
    required this.agentId,
    required this.agentName,
    required this.canEdit,
    required this.onUpdateRead,
    required this.automaticUpdatesEnabled,
  });

  final String agentId;
  final String agentName;
  final bool canEdit;

  /// Requests a report refresh (§4b overflow: "Update read"); null while
  /// the goal is not active.
  final VoidCallback? onUpdateRead;

  /// Current automatic-updates preference, or null while the goal is not
  /// active (the item is then omitted). The AI card carries
  /// only freshness and the manual trigger; this menu is where the standing
  /// preference lives.
  final bool? automaticUpdatesEnabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = context.messages;

    Future<void> run(_GoalDetailMenuAction action) async {
      switch (action) {
        case _GoalDetailMenuAction.edit:
          beamToNamed(goalEditPath(agentId));
        case _GoalDetailMenuAction.updateRead:
          onUpdateRead?.call();
        case _GoalDetailMenuAction.automaticUpdates:
          final enabled = automaticUpdatesEnabled;
          if (enabled != null) {
            try {
              await ref
                  .read(goalAgentServiceProvider)
                  .updateAutomaticUpdates(
                    agentId: agentId,
                    enabled: !enabled,
                  );
            } catch (_) {
              if (!context.mounted) return;
              ScaffoldMessenger.maybeOf(context)?.showDesignSystemToast(
                tone: DesignSystemToastTone.error,
                title: messages.saveFailedRetry,
                replaceCurrent: true,
              );
            }
          }
        case _GoalDetailMenuAction.internals:
          await AgentInternalsPanel.show(
            context: context,
            agentId: agentId,
            agentName: agentName,
            subjectEntityId: ref.read(goalEntryIdProvider(agentId)),
          );
        case _GoalDetailMenuAction.delete:
          await _confirmAndDelete(context, ref);
      }
    }

    VoidCallback runs(_GoalDetailMenuAction action) =>
        // run answers its own failures (the automatic-updates write shows
        // a snackbar); the menu row only starts it.
        () => run(action);

    // The shared agent-surface menu: the goal's own action, then the
    // agent's, internals last among them, delete at the bottom — the same
    // surface, order and rows as the person page's menu.
    return AgentSurfaceMenuButton(
      key: const ValueKey('goal-menu'),
      semanticsLabel: MaterialLocalizations.of(context).showMenuTooltip,
      items: [
        if (canEdit)
          DesignSystemContextMenuItem(
            key: const ValueKey('goal-menu-edit'),
            icon: LottiIcons.edit,
            label: messages.goalFormEditTitle,
            onTap: runs(_GoalDetailMenuAction.edit),
          ),
        if (onUpdateRead != null)
          DesignSystemContextMenuItem(
            key: const ValueKey('goal-menu-update'),
            icon: LottiIcons.refresh,
            label: messages.taskAgentUpdateNow,
            onTap: runs(_GoalDetailMenuAction.updateRead),
            startsGroup: true,
          ),
        if (automaticUpdatesEnabled case final enabled?)
          DesignSystemContextMenuItem(
            key: const ValueKey('goal-menu-automatic-updates'),
            label: messages.taskAgentAutomaticUpdatesLabel,
            checked: enabled,
            onTap: runs(_GoalDetailMenuAction.automaticUpdates),
            startsGroup: onUpdateRead == null,
          ),
        agentInternalsMenuItem(
          context: context,
          key: const ValueKey('goal-menu-internals'),
          onTap: runs(_GoalDetailMenuAction.internals),
          startsGroup: onUpdateRead == null && automaticUpdatesEnabled == null,
        ),
        DesignSystemContextMenuItem(
          key: const ValueKey('goal-menu-delete'),
          icon: LottiIcons.delete,
          label: messages.goalDeleteMenuItem,
          isDestructive: true,
          onTap: runs(_GoalDetailMenuAction.delete),
          startsGroup: true,
        ),
      ],
      triggerBuilder: (context, open) => DesignSystemIconAction(
        key: const ValueKey('goal-menu-trigger'),
        tooltip: MaterialLocalizations.of(context).showMenuTooltip,
        icon: LottiIcons.moreVertical,
        onPressed: open,
      ),
    );
  }

  Future<void> _confirmAndDelete(BuildContext context, WidgetRef ref) async {
    final messages = context.messages;
    final confirmed = await showConfirmationModal(
      context: context,
      title: messages.goalDeleteDialogTitle,
      message: messages.goalDeleteDialogContent,
      cancelLabel: messages.cancelButton,
      confirmLabel: messages.goalDeleteConfirmButton,
    );
    if (confirmed) {
      try {
        final deleted = await ref
            .read(goalAgentServiceProvider)
            .deleteGoalAgent(agentId);
        if (!deleted || !context.mounted) return;
        beamToNamed(goalsRootPath);
      } catch (_) {
        if (!context.mounted) return;
        ScaffoldMessenger.maybeOf(context)?.showDesignSystemToast(
          tone: DesignSystemToastTone.error,
          title: context.messages.saveFailedRetry,
          replaceCurrent: true,
        );
      }
    }
  }
}

/// The local dates of the check-ins the report's reflection says it answers,
/// oldest first and one per day, or null when it names none — a report from
/// before the record existed, or one whose reflection answered no check-in.
List<DateTime>? _answeredOf(AgentReportEntity? report) {
  final raw = report?.provenance[GoalReportProvenanceKeys.checkInsAnswered];
  if (raw is! List) return null;
  final days = <DateTime>{
    for (final value in raw)
      if (value is String)
        if (DateTime.tryParse(value)?.toLocal() case final at?)
          DateTime(at.year, at.month, at.day),
  };
  return days.isEmpty ? null : (days.toList()..sort());
}

/// The expanded report, rendered as titled sections.
///
/// Headings come from the app's catalogs rather than the model, so they read
/// in the user's language whatever language the report was written in, and a
/// section the model left empty is simply absent rather than a heading with
/// nothing beneath it.
class _GoalReportSections extends StatelessWidget {
  const new({required this.sections});

  final Map<String, Object?> sections;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ordered = goalReportExpandedSections(sections, context.messages);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, (heading, body)) in ordered.indexed) ...[
          if (index > 0) const _GoalReportRule(),
          Text(
            heading,
            style: tokens.typography.styles.subtitle.subtitle2.copyWith(
              color: tokens.colors.text.highEmphasis,
            ),
          ),
          SizedBox(height: tokens.spacing.step1),
          // bodySmall, like the summary above and every other AI card and
          // check-in: at bodyMedium the bodies were LARGER than the
          // subtitle2 headings labelling them — an inverted ramp.
          AgentMarkdownView(
            body,
            style: tokens.typography.styles.body.bodySmall.copyWith(
              color: tokens.colors.text.highEmphasis,
            ),
          ),
        ],
      ],
    );
  }
}

/// The rule between the parts of a report — summary, reflection, next steps
/// and each expanded section — so they read as separate blocks rather than
/// one run of text.
class _GoalReportRule extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacing.step3),
      child: const DesignSystemDivider(),
    );
  }
}
