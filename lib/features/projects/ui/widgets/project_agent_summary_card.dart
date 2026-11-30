import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/agents/model/agent_report_provenance.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/ui/agent_automation_row.dart';
import 'package:lotti/features/agents/ui/agent_internals_panel.dart';
import 'package:lotti/features/agents/ui/agent_maintenance_section.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/tldr_section_part.dart';
import 'package:lotti/features/agents/ui/query/query_ask_button.dart';
import 'package:lotti/features/agents/ui/task_agent_model_identity.dart';
import 'package:lotti/features/agents/ui/widgets/ai_card_chrome.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/projects/state/project_detail_record_provider.dart';
import 'package:lotti/features/projects/state/project_health_metrics.dart';
import 'package:lotti/features/projects/ui/model/project_list_detail_models.dart';
import 'package:lotti/features/projects/ui/widgets/next_steps/project_next_steps_summary.dart';
import 'package:lotti/features/projects/ui/widgets/shared_tag_widgets.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Project-agent report rendered with the exact card and automation grammar
/// used by task agents.
///
/// Project-specific health context and durable actions remain feature-owned,
/// but they live inside this one intelligence surface rather than competing
/// health, report, recommendation, and control cards.
class ProjectAgentSummaryCard extends ConsumerStatefulWidget {
  const ProjectAgentSummaryCard({
    required this.projectId,
    required this.record,
    required this.identity,
    required this.hasProjectAgent,
    required this.isMutating,
    this.onAssignAgent,
    this.onViewBlocker,
    this.onRefresh,
    this.actions,
    this.isRefreshing = false,
    super.key,
  });

  final String projectId;
  final ProjectRecord record;
  final AgentIdentityEntity? identity;
  final bool hasProjectAgent;
  final bool isMutating;
  final Future<void> Function()? onAssignAgent;
  final VoidCallback? onViewBlocker;
  final VoidCallback? onRefresh;

  /// The action bands under the report. Stays mounted while the host
  /// mutates — the host hands it a disabled build instead of dropping it, so
  /// an in-flight decision keeps its row state.
  final Widget? actions;
  final bool isRefreshing;

  @override
  ConsumerState<ProjectAgentSummaryCard> createState() =>
      _ProjectAgentSummaryCardState();
}

class _ProjectAgentSummaryCardState
    extends ConsumerState<ProjectAgentSummaryCard> {
  bool _assigning = false;

  Future<void> _assignAgent() async {
    final assign = widget.onAssignAgent;
    if (assign == null || _assigning || widget.isMutating) return;
    setState(() => _assigning = true);
    try {
      await assign();
    } finally {
      if (mounted) setState(() => _assigning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final identity = widget.identity;
    if (identity == null) {
      if (widget.hasProjectAgent) {
        return _ProjectReportSummary(
          record: widget.record,
          now: ref.watch(projectDetailNowProvider)(),
          actions: widget.actions,
          onViewBlocker: widget.isMutating ? null : widget.onViewBlocker,
        );
      }
      final assignRow = _ProjectAssignAgentRow(
        onTap: widget.onAssignAgent == null ? null : _assignAgent,
        isBusy: _assigning,
      );
      // Chat answers from the project's own data, so it stays reachable
      // before an agent is assigned: the same disc the report card's header
      // carries, beside the row rather than inside its tap target.
      if (!ref.watch(queryChatEnabledProvider)) return assignRow;
      return Row(
        spacing: context.designTokens.spacing.step2,
        children: [
          Expanded(child: assignRow),
          QueryAskButton(
            scope: QueryScope(
              kind: QueryScopeKind.project,
              id: widget.record.project.meta.id,
            ),
            disc: true,
          ),
        ],
      );
    }

    final agentId = identity.agentId;
    final report = ref
        .watch(agentReportProvider(agentId))
        .value
        ?.mapOrNull(agentReport: (value) => value);
    final state = ref
        .watch(agentStateProvider(agentId))
        .value
        ?.mapOrNull(agentState: (value) => value);
    final isRunning =
        (ref.watch(agentIsRunningProvider(agentId)).value ?? false) ||
        widget.isRefreshing;
    // The next update slot: a stale report counts down to it beside
    // "Update now".
    final nextUpdateAt = ref.watch(projectNextUpdateProvider(agentId)).value;
    final setup = ref.watch(taskAgentResolvedSetupProvider(agentId)).value;
    final provenance = report == null
        ? null
        : ReportInferenceProvenance.tryRead(report.provenance);
    final identityData = TaskAgentModelIdentityViewData.fromResolution(
      setup: setup,
      reportProvenance: provenance,
      hasReport: report != null,
    );
    final inferenceAvailable =
        identityData.presentation != TaskAgentIdentityPresentation.disabled &&
        identityData.presentation != TaskAgentIdentityPresentation.broken;
    final template = ref.watch(templateForAgentProvider(agentId)).value;
    final templateName = template is AgentTemplateEntity
        ? template.displayName.trim()
        : null;
    final agentName = templateName == null || templateName.isEmpty
        ? identity.displayName
        : templateName;

    final hasReportContent =
        widget.record.aiSummary.trim().isNotEmpty ||
        widget.record.reportContent.trim().isNotEmpty;

    void openInternals() {
      AgentInternalsPanel.show(
        context: context,
        agentId: agentId,
        agentName: agentName,
        maintenance: AgentMaintenanceScope(
          kind: AgentMaintenanceKind.project,
          entityId: widget.projectId,
        ),
      );
    }

    // The schedule, the automatic-updates switch and the model identity live
    // in the internals panel; the card keeps only the state a reader of the
    // report may want to act on, and the trigger that acts on it.
    final freshnessStrip = AgentAutomationRow.compact(
      inferenceAvailable: inferenceAvailable && !widget.isMutating,
      isRunning: isRunning,
      hasReportContent: hasReportContent,
      isStale: state?.isReportStale ?? false,
      nextWakeAt: nextUpdateAt,
      showsFreshConfirmation: false,
      onRunNow: widget.isMutating ? null : widget.onRefresh,
    );

    return _ProjectReportSummary(
      record: widget.record,
      now: ref.watch(projectDetailNowProvider)(),
      agentName: agentName,
      onOpenInternals: openInternals,
      onViewBlocker: widget.isMutating ? null : widget.onViewBlocker,
      actions: widget.actions,
      freshness: freshnessStrip,
    );
  }
}

class _ProjectReportSummary extends StatefulWidget {
  const _ProjectReportSummary({
    required this.record,
    required this.now,
    required this.actions,
    required this.onViewBlocker,
    this.agentName,
    this.onOpenInternals,
    this.freshness,
  });

  final ProjectRecord record;

  /// The page clock, for the report's age in the header.
  final DateTime now;
  final Widget? actions;
  final VoidCallback? onViewBlocker;
  final String? agentName;
  final VoidCallback? onOpenInternals;

  /// The freshness word and its manual trigger, shown only while the report
  /// is behind. Null on the identity-less card, which has no agent to ask.
  final Widget? freshness;

  @override
  State<_ProjectReportSummary> createState() => _ProjectReportSummaryState();
}

/// The brief reads verdict first: the health band, the agent and the
/// report's age stand in the header, the summary is the headline, a blocked
/// task is a chip that names it, and the health reasoning waits behind Read
/// more — it mostly restates the summary, so it no longer stands above it.
class _ProjectReportSummaryState extends State<_ProjectReportSummary> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final record = widget.record;
    final metrics = record.healthMetrics;
    final summary = record.aiSummary.trim();
    final content = record.reportContent.trim();
    final tldr = summary.isEmpty ? content : summary;
    final additionalReport = summary.isNotEmpty && content != summary
        ? content
        : null;
    final rationale = metrics?.rationale.trim() ?? '';
    // Without a report the health rationale is the only reading there is,
    // so it takes the headline instead of hiding behind the disclosure.
    final headline = tldr.isEmpty ? rationale : tldr;
    final reasoning = tldr.isEmpty ? '' : rationale;
    final confidence = metrics?.confidence;
    final detail = metrics == null || (reasoning.isEmpty && confidence == null)
        ? null
        : _HealthReasoning(rationale: reasoning, confidence: confidence);
    final blocked = record.blockedTaskCount > 0
        ? _BlockedChip(
            count: record.blockedTaskCount,
            title: _firstBlockedTitle(record),
            onTap: widget.onViewBlocker,
          )
        : null;

    return AgentSummaryCardSurface(
      children: [
        TldrHeader(
          agentName: widget.agentName,
          onAgentTap: widget.onOpenInternals,
          subtitle: _BriefHeaderLine(
            band: metrics?.band,
            agentName: widget.agentName,
            updatedAt: record.reportUpdatedAt,
            now: widget.now,
          ),
          // Chat sits in the header's trailing rail, as on a task's card.
          trailing: QueryAskButton(
            scope: QueryScope(
              kind: QueryScopeKind.project,
              id: record.project.meta.id,
            ),
            disc: true,
          ),
        ),
        if (metrics == null)
          Padding(
            padding: EdgeInsets.fromLTRB(
              tokens.spacing.cardPadding,
              0,
              tokens.spacing.cardPadding,
              tokens.spacing.step3,
            ),
            child: const _ProjectEmptyAssessment(),
          ),
        if (headline.isNotEmpty || detail != null || blocked != null)
          Padding(
            padding: EdgeInsets.fromLTRB(
              tokens.spacing.cardPadding,
              0,
              tokens.spacing.cardPadding,
              tokens.spacing.step4,
            ),
            child: TldrBody(
              disclosureKey: const ValueKey('project-report-disclosure'),
              tldr: headline,
              expanded: _expanded,
              additionalReport: additionalReport,
              expandedDetail: detail,
              trailing: blocked == null
                  ? null
                  : Padding(
                      padding: EdgeInsets.only(top: tokens.spacing.step3),
                      child: blocked,
                    ),
              onToggle: () => setState(() => _expanded = !_expanded),
              onOpenInternals: widget.onOpenInternals,
            ),
          ),
        // With the summary it describes, on the shared leading edge. It takes
        // no height at all while the report is current.
        if (widget.freshness != null)
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: tokens.spacing.cardPadding,
            ),
            child: widget.freshness,
          ),
        ?widget.actions,
      ],
    );
  }

  /// The title of the first blocked task in the page's order, which is the
  /// one the chip opens.
  static String? _firstBlockedTitle(ProjectRecord record) {
    for (final summary in record.highlightedTaskSummaries) {
      if (summary.task.data.status is TaskBlocked) {
        final title = summary.task.data.title.trim();
        return title.isEmpty ? null : title;
      }
    }
    return null;
  }
}

/// The header's second line: the health verdict first, then who wrote the
/// report and how long ago, so "is this current?" always has an answer.
class _BriefHeaderLine extends StatelessWidget {
  const _BriefHeaderLine({
    required this.band,
    required this.agentName,
    required this.updatedAt,
    required this.now,
  });

  final ProjectHealthBand? band;
  final String? agentName;
  final DateTime? updatedAt;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final name = agentName?.trim() ?? '';
    final updated = updatedAt;
    final meta = [
      if (name.isNotEmpty) name,
      if (updated != null)
        messages.projectBriefUpdated(
          formatProjectNextStepsAge(messages, now.difference(updated)),
        ),
    ].join(' · ');
    final band = this.band;
    if (band == null && meta.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(top: tokens.spacing.step1),
      child: Wrap(
        spacing: tokens.spacing.step2,
        runSpacing: tokens.spacing.step1,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (band != null) ProjectHealthBandTag(band: band),
          if (meta.isNotEmpty)
            Text(
              meta,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.styles.others.caption.copyWith(
                color: tokens.colors.aiCard.metaText,
              ),
            ),
        ],
      ),
    );
  }
}

/// What the health verdict rests on, behind the brief's Read more: the
/// model's confidence and its rationale.
class _HealthReasoning extends StatelessWidget {
  const _HealthReasoning({required this.rationale, required this.confidence});

  final String rationale;
  final double? confidence;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    final messages = context.messages;
    final confidence = this.confidence;
    final caption = [
      messages.projectHealthSectionTitle,
      if (confidence != null)
        messages.projectHealthConfidence((confidence * 100).round()),
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          caption,
          style: tokens.typography.styles.others.caption.copyWith(
            color: ai.metaText,
          ),
        ),
        if (rationale.isNotEmpty) ...[
          SizedBox(height: tokens.spacing.step1),
          Text(
            rationale,
            style: tokens.typography.styles.body.bodySmall.copyWith(
              color: ai.bodyText,
            ),
          ),
        ],
      ],
    );
  }
}

/// The one thing to act on, named: "Blocked: _task_", opening that task.
/// Without a title to show it falls back to the count.
class _BlockedChip extends StatelessWidget {
  const _BlockedChip({
    required this.count,
    required this.title,
    required this.onTap,
  });

  final int count;
  final String? title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    final messages = context.messages;
    final warning = tokens.colors.alert.warning.ink;
    final caption = tokens.typography.styles.others.caption;
    final radius = BorderRadius.circular(tokens.radii.s);
    final title = this.title;
    final label = title == null
        ? Text(
            messages.projectShowcaseBlockedTaskCount(count),
            style: caption.copyWith(color: ai.titleText),
          )
        : Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${messages.projectBriefBlockedLabel} ',
                  style: caption.copyWith(
                    color: ai.titleText,
                    fontWeight: tokens.typography.weight.semiBold,
                  ),
                ),
                TextSpan(text: title),
                if (count > 1)
                  TextSpan(
                    text: ' ${messages.projectBriefBlockedMore(count - 1)}',
                    style: caption.copyWith(color: ai.metaText),
                  ),
              ],
            ),
            style: caption.copyWith(color: ai.titleText),
          );

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Semantics(
        button: onTap != null,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Ink(
              decoration: BoxDecoration(
                color: ai.row,
                borderRadius: radius,
                border: Border.all(color: ai.rowBorder),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: tokens.spacing.step3,
                vertical: tokens.spacing.step2,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LottiIcons.warning, size: IconSizes.xs, color: warning),
                  SizedBox(width: tokens.spacing.step2),
                  Flexible(child: label),
                  if (onTap != null) ...[
                    SizedBox(width: tokens.spacing.step2),
                    Icon(
                      LottiIcons.chevronRight,
                      size: IconSizes.xs,
                      color: ai.metaText,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProjectEmptyAssessment extends StatelessWidget {
  const _ProjectEmptyAssessment();

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.messages.projectHealthEmptyTitle,
          style: tokens.typography.styles.body.bodyMedium.copyWith(
            color: ai.bodyText,
          ),
        ),
        SizedBox(height: tokens.spacing.step1),
        Text(
          context.messages.projectHealthEmptyBody,
          style: tokens.typography.styles.body.bodySmall.copyWith(
            color: ai.metaText,
          ),
        ),
      ],
    );
  }
}

class _ProjectAssignAgentRow extends StatelessWidget {
  const _ProjectAssignAgentRow({required this.onTap, required this.isBusy});

  final VoidCallback? onTap;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final radius = BorderRadius.circular(tokens.radii.l);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.colors.background.level02,
        borderRadius: radius,
        border: Border.all(color: tokens.colors.decorative.level01),
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: DesignSystemListItem(
          onTap: isBusy ? null : onTap,
          title: context.messages.taskFirstRunAssignAgent,
          titleMaxLines: 2,
          subtitle: context.messages.projectAgentNotProvisioned,
          subtitleMaxLines: 2,
          subtitleEmphasis: tokens.colors.text.lowEmphasis,
          size: DesignSystemListItemSize.small,
          leading: isBusy
              ? SizedBox.square(
                  dimension: tokens.spacing.step5,
                  child: const CircularProgressIndicator.adaptive(),
                )
              : Icon(
                  LottiIcons.aiSpark,
                  size: tokens.spacing.step5,
                  color: tokens.colors.aiCard.accent,
                ),
          trailingExtra: Icon(
            LottiIcons.chevronRight,
            size: tokens.spacing.step4,
            color: tokens.colors.text.lowEmphasis,
          ),
        ),
      ),
    );
  }
}
