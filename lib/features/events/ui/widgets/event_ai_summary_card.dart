import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/features/agents/model/agent_report_provenance.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/event_agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/ui/agent_internals_panel.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/assign_agent_cta_part.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/tldr_section_part.dart';
import 'package:lotti/features/agents/ui/task_agent_model_identity.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_shell.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_status_pill.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/callouts/design_system_inline_callout.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/state/event_inference_setting.dart';
import 'package:lotti/features/events/ui/widgets/event_consent_card.dart';
import 'package:lotti/features/events/ui/widgets/event_passive_summary_card.dart';
import 'package:lotti/features/events/ui/widgets/event_suggestions_band.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/async_value_settled.dart';
import 'package:material_ui/material_ui.dart';

/// The event agent's living recap, on the page in the card the task,
/// project and goal agents use ([AgentCardShell]): the recap's TLDR, the
/// agent's proposals ([EventSuggestionsBand]) under it, and the full recap
/// behind *more*. Before the first recap the awaiting hint stands in the
/// TLDR's place; a report that fails to load says so instead.
///
/// Each piece watches its own provider, so a recap the agent finishes in the
/// background lands in place without a rebuild of the page.
///
/// With no event agent attached it shows [fallbackSummary] on the plain
/// [EventPassiveSummaryCard], when there is one, above the same *Assign Agent*
/// row a task without an agent offers — so an event created before its
/// category had a default event agent can still be given one.
///
/// Under either, while the event's category withholds automatic inference —
/// its switch off, or no profile that analyses a photo or transcribes a
/// recording on its own — [EventInferenceWithheldCallout] says so, and opens
/// the category to change it.
///
/// An event no model may read yet shows [consent] instead of all that.
///
/// The event's **rating and cover are never shown or touched here** — the agent
/// has no authority over them, so this card never surfaces or edits them.
class EventAiSummaryCard extends ConsumerWidget {
  const new({
    required this.eventId,
    this.categoryId,
    this.fallbackSummary,
    this.consent,
    super.key,
  });

  final String eventId;

  /// The question whether a model may read the event, while it is open
  /// ([EventConsentCard]). Then nothing else about an agent is shown.
  final Widget? consent;

  /// The event's category, whose settings decide whether its media are
  /// analysed and transcribed on their own. Null: no category, no callout.
  final String? categoryId;

  /// The passive summary, shown only when no event agent is attached.
  final String? fallbackSummary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (consent case final consent?) {
      final summary = fallbackSummary?.trim() ?? '';
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: context.designTokens.spacing.step3,
        children: [
          consent,
          if (summary.isNotEmpty) EventPassiveSummaryCard(summary: summary),
        ],
      );
    }
    final categoryId = this.categoryId;
    final callout = categoryId == null
        ? null
        : EventInferenceWithheldCallout(
            eventId: eventId,
            categoryId: categoryId,
          );
    final agentAsync = ref.watch(eventAgentProvider(eventId));
    final agent = agentAsync.value?.mapOrNull(agent: (a) => a);
    if (agent != null) {
      // One parent either way, so a category set or cleared under an open
      // recap never remounts it and folds it shut.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _EventAgentRecapCard(identity: agent, eventId: eventId),
          ?callout,
        ],
      );
    }

    // While the lookup runs, the event may well have an agent, whose recap
    // would replace what is shown here a frame later.
    if (!agentAsync.isSettled && callout == null) {
      return const SizedBox.shrink();
    }
    final fallback = fallbackSummary?.trim();
    final passive =
        !agentAsync.isSettled || fallback == null || fallback.isEmpty
        ? null
        : EventPassiveSummaryCard(summary: fallback);
    // Only a lookup that settled on "no agent" offers one: while it loads or
    // after it failed, the event may well have an agent, and an offer that
    // vanishes a frame later is noise.
    final settled = agentAsync.hasValue && !agentAsync.hasError;
    if (!settled && callout == null) {
      return passive ?? const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?passive,
        if (settled) ...[
          if (passive != null)
            SizedBox(height: context.designTokens.spacing.step3),
          AssignAgentCta.event(eventId: eventId),
        ],
        ?callout,
      ],
    );
  }
}

/// Says that the event's photos and voice memos will not be analysed or
/// transcribed on their own under its category's settings
/// ([eventInferenceWithheldProvider]), with *Edit category* to change them.
/// It reports a choice, never overrides it, and is absent while automatic
/// inference runs or the answer is still being read.
class EventInferenceWithheldCallout extends ConsumerWidget {
  const new({
    required this.eventId,
    required this.categoryId,
    super.key,
  });

  final String eventId;
  final String categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // `.value`: a category edit re-reading the answer keeps the callout up.
    final withheld = ref
        .watch(
          eventInferenceWithheldProvider((
            eventId: eventId,
            categoryId: categoryId,
          )),
        )
        .value;
    if (withheld == null) return const SizedBox.shrink();
    final messages = context.messages;
    return Padding(
      padding: EdgeInsets.only(top: context.designTokens.spacing.step3),
      child: DesignSystemInlineCallout(
        icon: LottiIcons.warning,
        text: switch (withheld) {
          EventInferenceWithheld.switchedOff =>
            messages.eventsAutomaticInferenceOff,
          EventInferenceWithheld.noProfile =>
            messages.eventsAutomaticInferenceNoProfile,
        },
        actions: [
          DesignSystemButton(
            label: messages.settingsCategoriesDetailsLabel,
            variant: DesignSystemButtonVariant.secondary,
            size: DesignSystemButtonSize.medium,
            onPressed: () => beamToNamed('/settings/categories/$categoryId'),
          ),
        ],
      ),
    );
  }
}

/// The recap card [EventAiSummaryCard] shows while an event agent is
/// attached.
class _EventAgentRecapCard extends ConsumerStatefulWidget {
  const new({
    required this.identity,
    required this.eventId,
  });

  final AgentIdentityEntity identity;
  final String eventId;

  @override
  ConsumerState<_EventAgentRecapCard> createState() =>
      _EventAgentRecapCardState();
}

class _EventAgentRecapCardState extends ConsumerState<_EventAgentRecapCard> {
  bool _expanded = false;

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
    final additionalReport = resolveReportAdditional(report);
    final hasReportContent = tldr.isNotEmpty;

    // The agent's profile picks the voice: its read-aloud model, in the
    // event's language. Read aloud exactly what the body shows: the TLDR
    // when collapsed, the TLDR followed by the full recap once expanded.
    final cloudRoute = SummaryReadAloudButton.taskVoice(
      ref,
      context,
      agentId: agentId,
      taskId: widget.eventId,
    );
    final spokenText = _expanded && additionalReport != null
        ? '$tldr\n\n$additionalReport'
        : tldr;
    void openInternals() => AgentInternalsPanel.show(
      context: context,
      agentId: agentId,
      agentName: agentName,
    );

    final hasMore = additionalReport?.trim().isNotEmpty ?? false;
    final Widget summary;
    if (hasReportContent) {
      summary = TldrBody(
        disclosureKey: const ValueKey('eventAgentReportDisclosure'),
        tldr: tldr,
        expanded: _expanded,
        onToggle: hasMore ? () => setState(() => _expanded = !_expanded) : null,
      );
    } else {
      // A load that failed says so; otherwise the agent simply has nothing
      // to narrate yet. A first load in flight shows neither.
      final hint = reportAsync.hasError
          ? context.messages.eventsRecapUnavailable
          : reportAsync.hasValue
          ? context.messages.eventsRecapAwaitingContent
          : '';
      summary = Text(
        hint,
        style: tokens.typography.styles.body.bodySmall.copyWith(
          color: tokens.colors.aiCard.metaText,
        ),
      );
    }

    return AgentCardShell(
      name: context.messages.aiCardTitle,
      voice: AgentCardVoice(
        sourceId: widget.eventId,
        text: spokenText,
        cloudRoute: cloudRoute,
      ),
      freshness: AgentCardFreshness(
        hasReport: hasReportContent,
        isRunning: isRunning,
        // A photo or note added since the recap queues a wake behind the
        // coalescing window: that deadline is the only trace of the change
        // until it fires, and the recap is just as behind meanwhile.
        isStale: state?.isReportBehindAt(clock.now()) ?? false,
        updatedAt: report?.createdAt,
        nextWakeAt: inferenceAvailable ? state?.nextWakeAt : null,
        onUpdate: inferenceAvailable
            ? () =>
                  ref.read(eventAgentServiceProvider).triggerReanalysis(agentId)
            : null,
      ),
      onOpenDetails: openInternals,
      summary: summary,
      bands: [
        // What the agent proposes — a person the event names, a follow-up —
        // in the task card's rows, under the summary they come from; the
        // history of what was decided shows with the full recap, as on a
        // task.
        EventSuggestionsBand(
          eventId: widget.eventId,
          showHistory: _expanded,
        ),
        if (_expanded && hasMore) AgentReportDetail(report: additionalReport),
      ],
    );
  }
}
