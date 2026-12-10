import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/features/agents/model/agent_report_provenance.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/event_agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/ui/agent_automation_row.dart';
import 'package:lotti/features/agents/ui/agent_internals_panel.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/assign_agent_cta_part.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/tldr_section_part.dart';
import 'package:lotti/features/agents/ui/task_agent_model_identity.dart';
import 'package:lotti/features/agents/ui/widgets/ai_card_chrome.dart';
import 'package:lotti/features/design_system/components/ds_quiet_ink.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/ui/widgets/event_passive_summary_card.dart';
import 'package:lotti/features/events/ui/widgets/event_suggestions_band.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

/// The event agent's living recap.
///
/// On the page it is only [EventAiSummaryLabel] — a small sparkle and
/// "AI summary", one target that opens the full recap in a sheet — with the
/// agent's proposals ([EventSuggestionsBand]) below it; the recap's one-liner
/// already reads under the event's title. Each piece watches its own provider,
/// so a recap the agent finishes in the background lands without a rebuild of
/// the page.
///
/// The sheet holds the full recap on the same card the task and project
/// agents use. [AgentSummaryCardSurface] gives it the shared AI surface — the
/// faint fill, violet outline and radius, and no shadow — and the reading order
/// is the task card's: the identity header (the agent's name opens its
/// internals), the recap opened in full (its disclosure folds it back to the
/// TLDR), then the freshness strip
/// with *Update now*, which re-wakes the agent, then the agent's proposals in
/// the task card's rows ([EventSuggestionsBand]). Before the first recap the
/// body is the awaiting hint; a report that fails to load says so instead.
///
/// With no event agent attached it shows [fallbackSummary] on the plain
/// [EventPassiveSummaryCard], when there is one, above the same *Assign Agent*
/// row a task without an agent offers — so an event created before its
/// category had a default event agent can still be given one.
///
/// The event's **rating and cover are never shown or touched here** — the agent
/// has no authority over them, so this card never surfaces or edits them.
class EventAiSummaryCard extends ConsumerWidget {
  const new({
    required this.eventId,
    this.fallbackSummary,
    super.key,
  });

  final String eventId;

  /// The passive summary, shown only when no event agent is attached.
  final String? fallbackSummary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agentAsync = ref.watch(eventAgentProvider(eventId));
    final agent = agentAsync.value?.mapOrNull(agent: (a) => a);
    if (agent != null) {
      // The recap's one-liner already reads under the title, so the page
      // keeps only a quiet way into the whole recap — and, below it, what
      // the agent proposes, which is decided here rather than in a sheet.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EventAiSummaryLabel(
            onTap: () => ModalUtils.showSinglePageModal<void>(
              context: context,
              builder: (_) => _EventAgentRecapCard(
                identity: agent,
                eventId: eventId,
                initiallyExpanded: true,
              ),
            ),
          ),
          EventSuggestionsBand(eventId: eventId),
        ],
      );
    }

    final fallback = fallbackSummary?.trim();
    final passive = fallback == null || fallback.isEmpty
        ? null
        : EventPassiveSummaryCard(summary: fallback);
    // Only a lookup that settled on "no agent" offers one: while it loads or
    // after it failed, the event may well have an agent, and an offer that
    // vanishes a frame later is noise.
    if (!agentAsync.hasValue || agentAsync.hasError) {
      return passive ?? const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (passive != null) ...[
          passive,
          SizedBox(height: context.designTokens.spacing.step3),
        ],
        AssignAgentCta.event(eventId: eventId),
      ],
    );
  }
}

/// The event agent's recap folded to one quiet link on the event page: a small
/// sparkle and "AI summary" in `bodySmall`, the whole row — glyph included —
/// a single target that opens the full recap.
class EventAiSummaryLabel extends StatelessWidget {
  const new({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final label = context.messages.aiCardTitle;
    // The ink's own node carries the tap and focus; the text names it.
    return Semantics(
      button: true,
      child: DsQuietInk(
        onTap: onTap,
        focusRing: true,
        borderRadius: BorderRadius.circular(tokens.radii.s),
        builder: (context, highlighted) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: TapTargets.minimum),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                LottiIcons.aiSpark,
                size: IconSizes.xs,
                color: tokens.colors.aiCard.accent,
              ),
              SizedBox(width: tokens.spacing.step2),
              Text(
                label,
                style: tokens.typography.styles.body.bodySmall.copyWith(
                  color: highlighted
                      ? tokens.colors.aiCard.accent
                      : tokens.colors.text.mediumEmphasis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The full recap card, as [EventAiSummaryLabel] opens it in a sheet.
class _EventAgentRecapCard extends ConsumerStatefulWidget {
  const new({
    required this.identity,
    required this.eventId,
    this.initiallyExpanded = false,
  });

  final AgentIdentityEntity identity;
  final String eventId;
  final bool initiallyExpanded;

  @override
  ConsumerState<_EventAgentRecapCard> createState() =>
      _EventAgentRecapCardState();
}

class _EventAgentRecapCardState extends ConsumerState<_EventAgentRecapCard> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final agentId = widget.identity.agentId;

    // `.value` keeps the last recap through a background reload (a wake, a
    // sync), so the card never drops back to its empty state while the
    // report refreshes.
    final reportAsync = ref.watch(agentReportProvider(agentId));
    final report = reportAsync.value?.mapOrNull(agentReport: (r) => r);
    final isRunning = ref.watch(agentIsRunningProvider(agentId)).value ?? false;
    final state = ref
        .watch(agentStateProvider(agentId))
        .value
        ?.mapOrNull(agentState: (s) => s);
    final setup = ref.watch(taskAgentResolvedSetupProvider(agentId)).value;
    final identityData = TaskAgentModelIdentityViewData.fromResolution(
      setup: setup,
      reportProvenance: report == null
          ? null
          : ReportInferenceProvenance.tryRead(report.provenance),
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
        ? widget.identity.displayName
        : templateName;

    final tldr = resolveReportTldr(report);
    final hasReportContent = tldr.isNotEmpty;

    void openInternals() => AgentInternalsPanel.show(
      context: context,
      agentId: agentId,
      agentName: agentName,
    );

    final Widget body;
    if (hasReportContent) {
      body = TldrBody(
        disclosureKey: const ValueKey('eventAgentReportDisclosure'),
        tldr: tldr,
        expanded: _expanded,
        additionalReport: resolveReportAdditional(report),
        onToggle: () => setState(() => _expanded = !_expanded),
        onOpenInternals: openInternals,
      );
    } else {
      // A load that failed says so; otherwise the agent simply has nothing
      // to narrate yet. A first load in flight shows neither — the header
      // and strip stand alone for that moment, as on a task's card.
      final hint = reportAsync.hasError
          ? context.messages.eventsRecapUnavailable
          : reportAsync.hasValue
          ? context.messages.eventsRecapAwaitingContent
          : null;
      body = hint == null
          ? const SizedBox.shrink()
          : Padding(
              padding: EdgeInsets.only(bottom: tokens.spacing.step3),
              child: Text(
                hint,
                style: tokens.typography.styles.body.bodySmall.copyWith(
                  color: tokens.colors.aiCard.metaText,
                ),
              ),
            );
    }

    return AgentSummaryCardSurface(
      children: [
        TldrHeader(agentName: agentName, onAgentTap: openInternals),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.spacing.cardPadding),
          child: body,
        ),
        // The freshness word and the manual trigger, on the summary's leading
        // edge; the card pays the bottom inset, as the task card does.
        Padding(
          padding: EdgeInsets.only(
            left: tokens.spacing.cardPadding,
            right: tokens.spacing.cardPadding,
            bottom: tokens.spacing.step4,
          ),
          child: AgentAutomationRow.compact(
            inferenceAvailable: inferenceAvailable,
            isRunning: isRunning,
            hasReportContent: hasReportContent,
            // A photo or note added since the recap queues a wake behind
            // the coalescing window: that deadline is the only trace of
            // the change until it fires, and the recap is just as behind
            // meanwhile — so it counts, and its countdown rides Update now,
            // as on a task's card.
            isStale: state?.isReportBehindAt(clock.now()) ?? false,
            nextWakeAt: state?.nextWakeAt,
            reportUpdatedAt: report?.createdAt,
            onRunNow: inferenceAvailable
                ? () => ref
                      .read(eventAgentServiceProvider)
                      .triggerReanalysis(agentId)
                : null,
          ),
        ),
        // What the agent proposes — a person the event names, a follow-up —
        // in the task card's rows, under the summary they come from; the
        // history of what was decided shows with the full recap, as on a
        // task.
        EventSuggestionsBand(
          eventId: widget.eventId,
          showHistory: _expanded,
        ),
      ],
    );
  }
}
