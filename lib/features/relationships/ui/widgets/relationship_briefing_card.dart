import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/model/agent_report_provenance.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/ui/agent_internals_panel.dart';
import 'package:lotti/features/agents/ui/agent_model_sheet.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/tldr_section_part.dart';
import 'package:lotti/features/agents/ui/task_agent_model_identity.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_shell.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_status_pill.dart';
import 'package:lotti/features/agents/ui/widgets/plain_card_header.dart';
import 'package:lotti/features/design_system/components/badges/design_system_badge.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/captions/ds_tiered_text.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/typography_helpers.dart';
import 'package:lotti/features/relationships/model/relationship_health_metrics.dart';
import 'package:lotti/features/relationships/repository/relationship_repository.dart';
import 'package:lotti/features/relationships/runtime/relationship_agent_phase_a.dart';
import 'package:lotti/features/relationships/service/relationship_agent_service.dart';
import 'package:lotti/features/relationships/state/relationship_agent_providers.dart';
import 'package:lotti/features/relationships/ui/model/people_list_model.dart';
import 'package:lotti/features/relationships/ui/shared/ds_choice_pills.dart';
import 'package:lotti/features/relationships/ui/shared/relationship_timestamps.dart';
import 'package:lotti/features/relationships/ui/widgets/relationship_form.dart';
import 'package:lotti/features/relationships/ui/widgets/relationship_suggestions_band.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/async_value_settled.dart';
import 'package:lotti/utils/relative_age_label.dart';
import 'package:material_ui/material_ui.dart';

part 'relationship_briefing_card_relationship_briefing_card_state_part.dart';

/// The AI card for an enrolled person, in one of its agent-owned states, in
/// the shared [AgentCardShell]: the briefing with its proposals under it. A
/// face without a current briefing opens with a status line that says what
/// the agent is doing instead.
class _AgentCard extends StatelessWidget {
  const new({
    required this.state,
    required this.item,
    required this.checkIns,
    required this.report,
    required this.agentState,
    required this.health,
    required this.modelMissing,
    required this.expanded,
    required this.onToggleExpanded,
    required this.onOpenInternals,
    required this.onBrief,
    required this.onChooseModel,
  });

  final RelationshipAgentCardState state;
  final RelationshipListItem item;
  final List<CheckInEntry> checkIns;
  final AgentReportEntity? report;
  final AgentStateEntity? agentState;
  final RelationshipHealthMetrics? health;
  final bool modelMissing;
  final bool expanded;
  final VoidCallback onToggleExpanded;
  final VoidCallback onOpenInternals;
  final VoidCallback? onBrief;
  final VoidCallback onChooseModel;

  /// What the agent is doing, on the faces whose text does not say it: the
  /// first look it waits for, the first briefing being written, a run that
  /// failed. The other faces have the pill on the card's edge.
  _StatusLine? _status(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    final messages = context.messages;
    final failedAt = agentState?.lastWakeFailedAt;
    final due = peopleDueDateOf(item);
    return switch (state) {
      RelationshipAgentCardState.noBriefing => _StatusLine(
        icon: LottiIcons.timer,
        glyphColor: ai.metaText,
        tiers: [
          if (due != null)
            messages.relationshipAgentWatchingNextLook(
              relationshipDayLabelOf(context, due),
            ),
          messages.relationshipAgentWatching,
        ],
        color: ai.bodyText,
        metaColor: ai.metaText,
      ),
      // The edge's Thinking… carries the spinner and the announcement.
      RelationshipAgentCardState.running when report == null => _StatusLine(
        tiers: [messages.relationshipAgentWriting],
        color: ai.bodyText,
      ),
      // How long ago, not a clock time that reads as an appointment.
      RelationshipAgentCardState.failed => _StatusLine(
        icon: LottiIcons.error,
        glyphColor: tokens.colors.alert.error.ink,
        tiers: [
          if (failedAt != null)
            messages.relationshipAgentLastRunFailed(
              relativeAgoLabel(messages, clock.now().difference(failedAt)),
            ),
          messages.relationshipAgentFailedPlain,
        ],
        color: ai.bodyText,
        metaColor: ai.metaText,
        liveRegion: true,
      ),
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final ai = tokens.colors.aiCard;
    final messages = context.messages;
    final report = this.report;
    final additional = resolveReportAdditional(report);
    final failed = state == RelationshipAgentCardState.failed;

    // What the opened reading says about itself: the band and why it says
    // what it does, then what the briefing read. Only a current briefing can
    // say what it was written from — on an out-of-date one the count already
    // includes the check-in it missed. A current one stays so while it is
    // written again: dropping the lines would fold a card the user opened.
    final about =
        switch (state) {
          RelationshipAgentCardState.current => true,
          RelationshipAgentCardState.running =>
            report != null && !(agentState?.isReportStale ?? false),
          _ => false,
        }
        ? _BriefingAbout(health: health, checkInCount: checkIns.length)
        : null;
    final hasMore = (additional?.trim().isNotEmpty ?? false) || about != null;

    final body = tokens.typography.styles.body.bodySmall.copyWith(
      color: ai.bodyText,
    );
    // A failed run says what went wrong and keeps the briefing it failed to
    // replace: the reader came for what to bring up with this person. Beside
    // a kept briefing the error is a caption above it.
    final caption = tokens.typography.styles.others.caption.copyWith(
      color: ai.metaText,
    );
    final note = switch (state) {
      RelationshipAgentCardState.noBriefing =>
        messages.relationshipAgentNoBriefingBody(checkIns.length),
      RelationshipAgentCardState.failed =>
        modelMissing
            ? messages.relationshipAgentFailedNoModel
            : messages.relationshipAgentFailedBody,
      _ => null,
    };

    return AgentCardShell(
      key: const ValueKey('relationship-briefing-card'),
      name: messages.relationshipBriefingTitle,
      voice: AgentCardVoice(
        sourceId: item.relationship.meta.id,
        text: report == null
            ? ''
            : spokenSummary(resolveReportTldr(report), additional),
        // On the device or not at all: a briefing about a person is never
        // sent to a cloud voice, whatever the agent's profile names
        // (ADR 0216).
      ),
      freshness: AgentCardFreshness(
        hasReport: report != null,
        isRunning: state == RelationshipAgentCardState.running,
        isStale: state == RelationshipAgentCardState.outOfDate,
        // A failed run is retried from the same pill.
        alwaysOffersUpdate: failed,
        updatedAt: report?.createdAt,
        onUpdate: modelMissing ? null : onBrief,
      ),
      onOpenDetails: onOpenInternals,
      summary: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: tokens.spacing.step3,
        children: [
          ?_status(context),
          if (note != null)
            Text(
              note,
              key: const ValueKey('relationship-agent-body'),
              style: report == null ? body : caption,
            ),
          // Without a model nothing can be written: the way to one stands
          // where the briefing would.
          if (modelMissing)
            DesignSystemButton(
              key: const ValueKey('relationship-agent-choose-model'),
              label: messages.inferenceProfileChooseModelTitle,
              variant: DesignSystemButtonVariant.secondary,
              size: DesignSystemButtonSize.dense,
              onPressed: onChooseModel,
            ),
          if (failed && report != null)
            Text(
              messages.goalDetailReadAsOf(
                relativeAgoLabel(
                  messages,
                  clock.now().difference(report.createdAt),
                ),
              ),
              key: const ValueKey('relationship-briefing-kept-age'),
              style: caption,
            ),
          if (report != null)
            TldrBody(
              key: const ValueKey('relationship-briefing-body'),
              disclosureKey: const ValueKey('relationship-briefing-expand'),
              tldr: resolveReportTldr(report),
              expanded: expanded,
              onToggle: hasMore ? onToggleExpanded : null,
            ),
        ],
      ),
      bands: [
        RelationshipSuggestionsBand(
          relationshipId: item.relationship.id,
          checkIns: checkIns,
          showHistory: expanded,
        ),
        if (expanded && report != null && hasMore)
          AgentReportDetail(report: additional, trailing: about),
      ],
    );
  }
}
