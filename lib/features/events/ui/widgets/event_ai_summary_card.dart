import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/model/agent_report_provenance.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/event_agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/ui/agent_automation_row.dart';
import 'package:lotti/features/agents/ui/agent_internals_panel.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/assign_agent_cta_part.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/companion_report_layout.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/companion_stage_page.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/tldr_section_part.dart';
import 'package:lotti/features/agents/ui/task_agent_model_identity.dart';
import 'package:lotti/features/agents/ui/widgets/ai_card_chrome.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/callouts/design_system_inline_callout.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/state/event_inference_setting.dart';
import 'package:lotti/features/events/ui/widgets/event_passive_summary_card.dart';
import 'package:lotti/features/events/ui/widgets/event_suggestions_band.dart';
import 'package:lotti/features/tts/ui/playback_failure_toast.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

/// The event agent's living recap, on the page as the same summary card the
/// task, project and goal agents use.
///
/// [AgentSummaryCardSurface] gives it the shared AI surface — the faint fill,
/// violet outline and radius, and no shadow — and the reading order is the
/// task card's: the identity header (the agent's name opens its internals,
/// the read-aloud disc on its trailing edge), the recap's TLDR (its
/// disclosure opens the full recap), then the freshness strip with *Update
/// now*, which re-wakes the agent, then the agent's proposals in the task
/// card's rows ([EventSuggestionsBand]). Before the first recap the body is
/// the awaiting hint; a report that fails to load says so instead.
///
/// While the companion is switched on and there is a recap to read aloud,
/// she wears the card as on a task ([CompanionReportScaffold]): her bust in
/// the header's badge on a narrow card, her full figure beside the recap on
/// a wide one, and a tap on her stands her up large, reading the recap.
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
/// The event's **rating and cover are never shown or touched here** — the agent
/// has no authority over them, so this card never surfaces or edits them.
class EventAiSummaryCard extends ConsumerWidget {
  const new({
    required this.eventId,
    this.categoryId,
    this.fallbackSummary,
    super.key,
  });

  final String eventId;

  /// The event's category, whose settings decide whether its media are
  /// analysed and transcribed on their own. Null: no category, no callout.
  final String? categoryId;

  /// The passive summary, shown only when no event agent is attached.
  final String? fallbackSummary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

    final fallback = fallbackSummary?.trim();
    final passive = fallback == null || fallback.isEmpty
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
    final playbackControl =
        hasReportContent && SummaryReadAloudButton.canSpeak(ref, cloudRoute)
        ? SummaryReadAloudButton(
            sourceId: widget.eventId,
            text: spokenText,
            cloudRoute: cloudRoute,
          )
        : null;
    // The companion is the face of the read-aloud control, so she comes and
    // goes with it, and speaks the same utterance: this event's.
    final showCompanion =
        playbackControl != null &&
        (ref.watch(configFlagProvider(enableCompanionFlag)).value ?? false);
    // Surface a toast when playback fails for this card's recap.
    listenForPlaybackFailure(ref, context, widget.eventId);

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
        additionalReport: additionalReport,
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
        CompanionReportScaffold(
          companion: showCompanion
              ? (framing) => CompanionSpeaker(
                  key: const ValueKey('eventAgentCompanion'),
                  sourceId: widget.eventId,
                  framing: framing,
                )
              : null,
          // Her bust, or her card-sized figure, is too small to watch her
          // mouth: a tap stands her up large, still speaking this recap.
          onFigureTap: () => openCompanionStage(
            context,
            sourceId: widget.eventId,
            spokenText: spokenText,
            cloudRoute: cloudRoute,
          ),
          header: (slot) => TldrHeader(
            agentName: agentName,
            onAgentTap: openInternals,
            figure: slot.figure,
            onFigureTap: slot.onFigureTap,
            figureLabel: context.messages.aiCardCompanionOpenFullScreen,
            badge: slot.badge,
            trailing: playbackControl,
          ),
          body: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: tokens.spacing.cardPadding,
            ),
            child: body,
          ),
          // The freshness word and the manual trigger, on the summary's
          // leading edge; the card pays the bottom inset, as the task card
          // does.
          footer: Padding(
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
