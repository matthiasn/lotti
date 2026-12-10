import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/event_agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/state/unified_suggestion_providers.dart';
import 'package:lotti/features/agents/ui/agent_automation_row.dart';
import 'package:lotti/features/agents/ui/agent_internals_panel.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/assign_agent_cta_part.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/tldr_section_part.dart';
import 'package:lotti/features/agents/ui/widgets/ai_card_chrome.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/ui/widgets/event_ai_summary_card.dart';
import 'package:lotti/features/events/ui/widgets/event_passive_summary_card.dart';
import 'package:lotti/features/events/ui/widgets/event_suggestions_band.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_utils.dart';

void main() {
  const eventId = 'event-1';
  const agentId = 'agent-1';
  const awaitingHint = 'Add a photo or note and the recap will appear here.';

  final agentIdentity = makeTestIdentity(
    id: agentId,
    agentId: agentId,
    kind: 'event_agent',
    displayName: 'Event Agent',
  );

  /// A model the agent can run on, so Update now is live.
  final resolvedSetup = ResolvedAgentSetup(
    status: AgentSetupResolutionStatus.resolved,
    profile: ResolvedProfile(
      thinkingModelId: 'test-model',
      thinkingProvider: testInferenceProvider(),
      thinkingModel: testAiModel(),
    ),
    source: AgentSetupResolutionSource.baseProfile,
  );

  /// The providers the agent card reads beside the report, settled so a test
  /// only states what it is about.
  List<Override> agentOverrides({
    AgentDomainEntity? agent,
    FutureOr<AgentDomainEntity?> Function()? lookup,
    FutureOr<AgentDomainEntity?> Function()? report,
    bool inferenceDisabled = false,
    AgentDomainEntity? state,
    AgentDomainEntity? template,
    MockEventAgentService? service,
  }) => <Override>[
    // Resolved synchronously, so a data-state test does not transit a
    // loading frame (the loading and error states have their own tests,
    // which pass [lookup]).
    eventAgentProvider(
      eventId,
    ).overrideWith((ref) => lookup != null ? lookup() : agent),
    agentReportProvider(agentId).overrideWith((ref) => report?.call()),
    agentIsRunningProvider(agentId).overrideWith((ref) => Stream.value(false)),
    agentStateProvider(agentId).overrideWith((ref) => state),
    taskAgentResolvedSetupProvider(agentId).overrideWith(
      (ref) => inferenceDisabled
          ? const ResolvedAgentSetup(
              status: AgentSetupResolutionStatus.disabled,
            )
          : resolvedSetup,
    ),
    templateForAgentProvider(agentId).overrideWith((ref) => template),
    // The internals panel resolves the agent through these.
    agentIdentityProvider(agentId).overrideWith((ref) => agent),
    taskAgentSetupOptionsProvider.overrideWith(
      (ref) => const TaskAgentSetupOptions(
        profiles: [],
        models: [],
        providers: [],
      ),
    ),
    if (service != null) eventAgentServiceProvider.overrideWithValue(service),
    // The proposals band inside the card reads its own list; none here.
    eventSuggestionListProvider(
      eventId,
    ).overrideWith((ref) => const UnifiedSuggestionList.empty()),
  ];

  Future<void> pumpCard(
    WidgetTester tester, {
    required List<Override> overrides,
    String? fallbackSummary,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        EventAiSummaryCard(eventId: eventId, fallbackSummary: fallbackSummary),
        overrides: overrides,
      ),
    );
    await tester.pump();
  }

  /// Taps the page's quiet label, which opens the full recap in a sheet.
  Future<void> openRecap(WidgetTester tester) async {
    await tester.tap(find.byType(EventAiSummaryLabel));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  group('no event agent', () {
    testWidgets('the passive summary sits on the plain section card, not the '
        'AI surface', (tester) async {
      await pumpCard(
        tester,
        overrides: agentOverrides(),
        fallbackSummary: 'A passive summary from a linked note.',
      );

      expect(find.byType(EventPassiveSummaryCard), findsOneWidget);
      expect(find.byType(DesignSystemSectionCard), findsOneWidget);
      expect(find.byType(AgentSummaryCardSurface), findsNothing);
      expect(
        find.text('A passive summary from a linked note.'),
        findsOneWidget,
      );
      // The report header in its plain form: no AI accent for text no agent
      // wrote, and no trigger for an agent that is not there.
      expect(tester.widget<TldrHeader>(find.byType(TldrHeader)).plain, isTrue);
      expect(find.byType(AgentAutomationRow), findsNothing);
      // The offer to assign one sits below the passive summary.
      final cta = tester.widget<AssignAgentCta>(find.byType(AssignAgentCta));
      expect(cta.kind, AgentTemplateKind.eventAgent);
      expect(cta.subjectId, eventId);
      expect(
        tester.getTopLeft(find.byType(AssignAgentCta)).dy,
        greaterThan(
          tester.getBottomLeft(find.byType(EventPassiveSummaryCard)).dy,
        ),
      );
    });

    testWidgets('without a fallback the assign offer stands alone', (
      tester,
    ) async {
      await pumpCard(tester, overrides: agentOverrides(), fallbackSummary: ' ');

      expect(find.byType(EventPassiveSummaryCard), findsNothing);
      expect(find.byType(TldrHeader), findsNothing);
      expect(find.text('Assign Agent'), findsOneWidget);
      expect(
        find.text(
          "Writes a recap from the event's photos and notes with built-in AI.",
        ),
        findsOneWidget,
      );
    });

    testWidgets('no offer while the agent lookup is still loading', (
      tester,
    ) async {
      final pending = Completer<AgentDomainEntity?>();
      addTearDown(() => pending.complete(null));

      await pumpCard(
        tester,
        overrides: agentOverrides(lookup: () => pending.future),
        fallbackSummary: 'A passive summary from a linked note.',
      );

      expect(find.byType(EventPassiveSummaryCard), findsOneWidget);
      expect(find.byType(AssignAgentCta), findsNothing);
    });

    testWidgets('no offer when the agent lookup failed', (tester) async {
      await pumpCard(
        tester,
        overrides: agentOverrides(
          lookup: () => Future.error(StateError('db closed')),
        ),
      );

      expect(find.byType(AssignAgentCta), findsNothing);
      expect(find.byType(EventPassiveSummaryCard), findsNothing);
    });
  });

  group('with an event agent', () {
    testWidgets('the page carries only a small "AI summary" link, not the '
        'card', (tester) async {
      await pumpCard(
        tester,
        overrides: agentOverrides(
          agent: agentIdentity,
          report: () => makeTestReport(agentId: agentId, tldr: 'A recap.'),
        ),
      );

      expect(find.byType(EventAiSummaryLabel), findsOneWidget);
      expect(find.byType(AgentSummaryCardSurface), findsNothing);
      expect(find.byType(TldrHeader), findsNothing);
      expect(find.text('A recap.'), findsNothing);

      final context = tester.element(find.byType(EventAiSummaryLabel));
      final tokens = context.designTokens;
      final label = find.descendant(
        of: find.byType(EventAiSummaryLabel),
        matching: find.text('AI summary'),
      );
      expect(
        tester.widget<Text>(label).style?.fontSize,
        tokens.typography.styles.body.bodySmall.fontSize,
      );
      final icon = tester.widget<Icon>(
        find.descendant(
          of: find.byType(EventAiSummaryLabel),
          matching: find.byType(Icon),
        ),
      );
      expect(icon.icon, LottiIcons.aiSpark);
      expect(icon.size, IconSizes.xs);
      // One named button for assistive tech, at least a full tap target tall.
      expect(
        tester.getSemantics(find.byType(EventAiSummaryLabel)),
        matchesSemantics(
          label: 'AI summary',
          isButton: true,
          hasTapAction: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      expect(
        tester.getSize(find.byType(EventAiSummaryLabel)).height,
        greaterThanOrEqualTo(TapTargets.minimum),
      );
    });

    testWidgets('hovering the link turns its words to the AI accent', (
      tester,
    ) async {
      await pumpCard(
        tester,
        overrides: agentOverrides(
          agent: agentIdentity,
          report: () => makeTestReport(agentId: agentId, tldr: 'A recap.'),
        ),
      );
      final words = find.descendant(
        of: find.byType(EventAiSummaryLabel),
        matching: find.text('AI summary'),
      );
      final tokens = tester.element(words).designTokens;
      expect(
        tester.widget<Text>(words).style?.color,
        tokens.colors.text.mediumEmphasis,
      );

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(words));
      await tester.pump();

      expect(
        tester.widget<Text>(words).style?.color,
        tokens.colors.aiCard.accent,
      );
    });

    testWidgets('tapping the sparkle alone opens the full recap', (
      tester,
    ) async {
      await pumpCard(
        tester,
        overrides: agentOverrides(
          agent: agentIdentity,
          report: () => makeTestReport(agentId: agentId, tldr: 'A recap.'),
        ),
      );

      await tester.tap(
        find.descendant(
          of: find.byType(EventAiSummaryLabel),
          matching: find.byType(Icon),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(find.byType(AgentSummaryCardSurface), findsOneWidget);
      expect(find.text('A recap.'), findsOneWidget);
    });

    testWidgets('the proposals stay on the page under the link, without '
        'their history', (tester) async {
      await pumpCard(
        tester,
        overrides: agentOverrides(
          agent: agentIdentity,
          report: () => makeTestReport(agentId: agentId, tldr: 'A recap.'),
        ),
      );

      final band = tester.widget<EventSuggestionsBand>(
        find.byType(EventSuggestionsBand),
      );
      expect(band.eventId, eventId);
      expect(band.showHistory, isFalse);
      expect(
        tester.getTopLeft(find.byType(EventSuggestionsBand)).dy,
        greaterThanOrEqualTo(
          tester.getBottomLeft(find.byType(EventAiSummaryLabel)).dy,
        ),
      );
    });

    testWidgets("wears the task agent's card: shared surface, report header, "
        'TLDR body and freshness strip', (tester) async {
      await pumpCard(
        tester,
        overrides: agentOverrides(
          agent: agentIdentity,
          report: () => makeTestReport(
            agentId: agentId,
            tldr: 'A warm rooftop birthday.',
            content: '# The night\nThe long recap, behind Read more.',
          ),
        ),
      );
      await openRecap(tester);

      expect(find.byType(AgentSummaryCardSurface), findsOneWidget);
      // The shared surface casts no shadow — the slab under the old card is
      // what this card replaced.
      final surface = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(AgentSummaryCardSurface),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect((surface.decoration as BoxDecoration).boxShadow, isNull);

      final header = tester.widget<TldrHeader>(find.byType(TldrHeader));
      expect(header.plain, isFalse);
      expect(header.agentName, 'Event Agent');

      // The sheet is the full recap, so it opens already expanded.
      final body = tester.widget<TldrBody>(find.byType(TldrBody));
      expect(body.tldr, 'A warm rooftop birthday.');
      expect(body.expanded, isTrue);
      expect(body.additionalReport, contains('The long recap'));
      expect(find.byType(AgentAutomationRow), findsOneWidget);

      // The disclosure still folds it back to the TLDR.
      await tester.tap(
        find.byKey(const ValueKey('eventAgentReportDisclosure')),
      );
      await tester.pump();
      expect(tester.widget<TldrBody>(find.byType(TldrBody)).expanded, isFalse);
    });

    testWidgets("the agent's proposals sit inside its card, their history "
        'shown with the full recap', (tester) async {
      await pumpCard(
        tester,
        overrides: agentOverrides(
          agent: agentIdentity,
          report: () => makeTestReport(
            agentId: agentId,
            tldr: 'A warm rooftop birthday.',
            content: '# The night\nThe long recap.',
          ),
        ),
      );
      await openRecap(tester);

      final band = find.descendant(
        of: find.byType(AgentSummaryCardSurface),
        matching: find.byType(EventSuggestionsBand),
      );
      expect(band, findsOneWidget);
      expect(tester.widget<EventSuggestionsBand>(band).eventId, eventId);
      expect(tester.widget<EventSuggestionsBand>(band).showHistory, isTrue);

      await tester.tap(
        find.byKey(const ValueKey('eventAgentReportDisclosure')),
      );
      await tester.pump();

      expect(tester.widget<EventSuggestionsBand>(band).showHistory, isFalse);
    });

    testWidgets('a report without a TLDR reads its body as the summary', (
      tester,
    ) async {
      await pumpCard(
        tester,
        overrides: agentOverrides(
          agent: agentIdentity,
          report: () =>
              makeTestReport(agentId: agentId, content: 'Just a body recap.'),
        ),
      );
      await openRecap(tester);

      final body = tester.widget<TldrBody>(find.byType(TldrBody));
      expect(body.tldr, 'Just a body recap.');
      expect(body.additionalReport, isNull);
    });

    testWidgets('before the first recap the body is the awaiting hint', (
      tester,
    ) async {
      await pumpCard(tester, overrides: agentOverrides(agent: agentIdentity));
      await openRecap(tester);

      expect(find.text(awaitingHint), findsOneWidget);
      expect(find.byType(TldrBody), findsNothing);
      // The agent can still be asked to try.
      expect(find.text('Update now'), findsOneWidget);
    });

    testWidgets('a first load in flight shows neither hint', (tester) async {
      final pending = Completer<AgentDomainEntity?>();
      addTearDown(() => pending.complete(null));

      await pumpCard(
        tester,
        overrides: agentOverrides(
          agent: agentIdentity,
          report: () => pending.future,
        ),
      );

      await openRecap(tester);

      expect(find.byType(TldrHeader), findsOneWidget);
      expect(find.text(awaitingHint), findsNothing);
      expect(find.text("Couldn't load the recap."), findsNothing);
    });

    testWidgets('a report that fails to load says so, not the hint', (
      tester,
    ) async {
      await pumpCard(
        tester,
        overrides: agentOverrides(
          agent: agentIdentity,
          report: () => throw StateError('db down'),
        ),
      );
      await openRecap(tester);

      expect(find.text("Couldn't load the recap."), findsOneWidget);
      expect(find.text(awaitingHint), findsNothing);
    });

    testWidgets('Update now re-wakes the event agent', (tester) async {
      final service = MockEventAgentService();
      when(() => service.triggerReanalysis(any<String>())).thenReturn(null);

      await pumpCard(
        tester,
        overrides: agentOverrides(
          agent: agentIdentity,
          report: () => makeTestReport(agentId: agentId, tldr: 'recap'),
          service: service,
        ),
      );

      await openRecap(tester);

      await tester.tap(find.text('Update now'));
      await tester.pump();

      verify(() => service.triggerReanalysis(agentId)).called(1);
    });

    testWidgets('with its model switched off the agent cannot be woken', (
      tester,
    ) async {
      await pumpCard(
        tester,
        overrides: agentOverrides(
          agent: agentIdentity,
          report: () => makeTestReport(agentId: agentId, tldr: 'recap'),
          inferenceDisabled: true,
        ),
      );
      await openRecap(tester);

      final strip = tester.widget<AgentAutomationRow>(
        find.byType(AgentAutomationRow),
      );
      expect(strip.inferenceAvailable, isFalse);
      expect(strip.onRunNow, isNull);
    });

    testWidgets("the agent's template names the card, unless it is blank", (
      tester,
    ) async {
      await pumpCard(
        tester,
        overrides: agentOverrides(
          agent: agentIdentity,
          report: () => makeTestReport(agentId: agentId, tldr: 'recap'),
          template: makeTestTemplate(
            displayName: '  Trip chronicler  ',
            kind: AgentTemplateKind.eventAgent,
          ),
        ),
      );
      await openRecap(tester);
      expect(
        tester.widget<TldrHeader>(find.byType(TldrHeader)).agentName,
        'Trip chronicler',
      );

      // A fresh scope, so the next tree's overrides are its own.
      await tester.pumpWidget(const SizedBox.shrink());
      await pumpCard(
        tester,
        overrides: agentOverrides(
          agent: agentIdentity,
          report: () => makeTestReport(agentId: agentId, tldr: 'recap'),
          template: makeTestTemplate(
            displayName: '   ',
            kind: AgentTemplateKind.eventAgent,
          ),
        ),
      );
      await openRecap(tester);
      expect(
        tester.widget<TldrHeader>(find.byType(TldrHeader)).agentName,
        'Event Agent',
      );
    });

    testWidgets('a recap behind a newer change reads as out of date', (
      tester,
    ) async {
      final state = makeTestState(agentId: agentId).copyWith(
        reportFreshAt: DateTime(2026, 7, 16, 20),
        reportStaleAt: DateTime(2026, 7, 16, 21),
      );
      await pumpCard(
        tester,
        overrides: agentOverrides(
          agent: agentIdentity,
          report: () => makeTestReport(agentId: agentId, tldr: 'recap'),
          state: state,
        ),
      );
      await openRecap(tester);

      expect(
        tester
            .widget<AgentAutomationRow>(find.byType(AgentAutomationRow))
            .isStale,
        isTrue,
      );
      expect(find.text('Out of date'), findsOneWidget);
    });

    testWidgets('a change queued behind the coalescing window makes the '
        'recap out of date and counts down on Update now', (tester) async {
      final now = DateTime(2026, 7, 16, 22);
      final queued = makeTestState(
        agentId: agentId,
        nextWakeAt: now.add(const Duration(seconds: 42)),
      ).copyWith(reportFreshAt: now.subtract(const Duration(hours: 1)));

      await withClock(Clock.fixed(now), () async {
        await pumpCard(
          tester,
          overrides: agentOverrides(
            agent: agentIdentity,
            report: () => makeTestReport(agentId: agentId, tldr: 'recap'),
            state: queued,
          ),
        );
        await openRecap(tester);

        final strip = tester.widget<AgentAutomationRow>(
          find.byType(AgentAutomationRow),
        );
        // No stale mark was written; the queued wake alone makes it behind.
        expect(queued.isReportStale, isFalse);
        expect(strip.isStale, isTrue);
        expect(strip.nextWakeAt, queued.nextWakeAt);
        expect(find.text('Out of date'), findsOneWidget);
      });
    });

    testWidgets("the agent's name opens this agent's internals", (
      tester,
    ) async {
      await pumpCard(
        tester,
        overrides: agentOverrides(
          agent: agentIdentity,
          report: () => makeTestReport(agentId: agentId, tldr: 'recap'),
        ),
      );
      await openRecap(tester);

      tester.widget<TldrHeader>(find.byType(TldrHeader)).onAgentTap!();
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      final panel = tester.widget<AgentInternalsPanel>(
        find.byType(AgentInternalsPanel),
      );
      expect(panel.agentId, agentId);
      expect(panel.agentName, 'Event Agent');
      // No maintenance scope: the event agent's schedule is not the task's.
      expect(panel.maintenance, isNull);
    });
  });
}
