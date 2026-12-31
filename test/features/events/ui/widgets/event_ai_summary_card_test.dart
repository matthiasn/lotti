import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/change_set_providers.dart';
import 'package:lotti/features/agents/state/event_agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/state/unified_suggestion_providers.dart';
import 'package:lotti/features/agents/ui/agent_internals_panel.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/assign_agent_cta_part.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/companion_stage_page.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/tldr_section_part.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_shell.dart';
import 'package:lotti/features/agents/ui/widgets/plain_card_header.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/companion/animation/mouth_track.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/design_system/components/callouts/design_system_inline_callout.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/state/event_inference_setting.dart';
import 'package:lotti/features/events/ui/widgets/event_ai_summary_card.dart';
import 'package:lotti/features/events/ui/widgets/event_passive_summary_card.dart';
import 'package:lotti/features/events/ui/widgets/event_suggestions_band.dart';
import 'package:lotti/features/tts/state/tts_audio_player.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/features/tts/state/tts_model_repository.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/agent_card_test_utils.dart';
import '../../../agents/test_utils.dart';
import '../../../tts/test_utils.dart';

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
    String? categoryId,
    Widget? consent,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        EventAiSummaryCard(
          eventId: eventId,
          categoryId: categoryId,
          consent: consent,
          fallbackSummary: fallbackSummary,
        ),
        overrides: overrides,
      ),
    );
    await tester.pump();
  }

  testWidgets('while no model may read it there is the question and the note, '
      'and nothing of an agent', (tester) async {
    await pumpCard(
      tester,
      overrides: agentOverrides(agent: agentIdentity),
      categoryId: 'trips',
      fallbackSummary: 'Place: Ice pad 4',
      consent: const Text('the question'),
    );
    expect(find.text('the question'), findsOneWidget);
    expect(find.text('Place: Ice pad 4'), findsOneWidget);
    expect(find.byType(AgentCardShell), findsNothing);
    expect(find.byType(AssignAgentCta), findsNothing);
    expect(find.byType(DesignSystemInlineCallout), findsNothing);

    await pumpCard(
      tester,
      overrides: agentOverrides(),
      consent: const Text('the question'),
    );
    expect(find.byType(EventPassiveSummaryCard), findsNothing);
  });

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
      expect(find.byType(AgentCardShell), findsNothing);
      expect(
        find.text('A passive summary from a linked note.'),
        findsOneWidget,
      );
      // The plain header: no AI accent for text no agent wrote, and no
      // trigger for an agent that is not there.
      expect(find.byType(PlainCardHeader), findsOneWidget);
      expect(agentCardStatus, findsNothing);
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
      expect(find.byType(PlainCardHeader), findsNothing);
      expect(find.text('Assign Agent'), findsOneWidget);
      expect(
        find.text(
          "Writes a recap from the event's photos and notes with built-in AI.",
        ),
        findsOneWidget,
      );
    });

    testWidgets('nothing while the agent lookup is still loading: an event '
        'with an agent would swap it for the recap', (tester) async {
      final pending = Completer<AgentDomainEntity?>();

      await pumpCard(
        tester,
        overrides: agentOverrides(lookup: () => pending.future),
        fallbackSummary: 'A passive summary from a linked note.',
      );

      expect(find.byType(EventPassiveSummaryCard), findsNothing);
      expect(find.byType(AssignAgentCta), findsNothing);

      pending.complete(null);
      await tester.pumpAndSettle();
      expect(find.byType(EventPassiveSummaryCard), findsOneWidget);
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
    testWidgets('the page shows the summary card itself, not a link to it', (
      tester,
    ) async {
      await pumpCard(
        tester,
        overrides: agentOverrides(
          agent: agentIdentity,
          report: () => makeTestReport(
            agentId: agentId,
            tldr: 'A recap.',
            content: '# The night\nThe long recap.',
          ),
        ),
      );

      // The recap reads on the page, folded to its TLDR — the task card's
      // collapsed state, not a single link.
      expect(find.byType(AgentCardShell), findsOneWidget);
      expect(find.textContaining('A recap.'), findsOneWidget);
      expect(tester.widget<TldrBody>(find.byType(TldrBody)).expanded, isFalse);
      // Nothing opens a sheet: the card is already where the reader is.
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('Read more opens the full recap at the foot of the card', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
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
      expect(find.bySemanticsLabel('AI summary'), findsOneWidget);
      expect(find.byType(AgentReportDetail), findsNothing);

      await tester.tap(
        find.byKey(const ValueKey('eventAgentReportDisclosure')),
      );
      await tester.pump();
      expect(tester.widget<TldrBody>(find.byType(TldrBody)).expanded, isTrue);
      expect(
        tester.widget<AgentReportDetail>(find.byType(AgentReportDetail)).report,
        contains('The long recap'),
      );
      // Under the suggestions, which stay where they were.
      expect(
        tester.getTopLeft(find.byType(AgentReportDetail)).dy,
        greaterThanOrEqualTo(
          tester.getBottomLeft(find.byType(EventSuggestionsBand)).dy,
        ),
      );
      semantics.dispose();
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

      final band = find.descendant(
        of: find.byType(AgentCardShell),
        matching: find.byType(EventSuggestionsBand),
      );
      expect(band, findsOneWidget);
      expect(tester.widget<EventSuggestionsBand>(band).eventId, eventId);
      expect(tester.widget<EventSuggestionsBand>(band).showHistory, isFalse);

      await tester.tap(
        find.byKey(const ValueKey('eventAgentReportDisclosure')),
      );
      await tester.pump();

      expect(tester.widget<EventSuggestionsBand>(band).showHistory, isTrue);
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

      final body = tester.widget<TldrBody>(find.byType(TldrBody));
      expect(body.tldr, 'Just a body recap.');
      expect(body.onToggle, isNull);
    });

    testWidgets('before the first recap the body is the awaiting hint', (
      tester,
    ) async {
      await pumpCard(tester, overrides: agentOverrides(agent: agentIdentity));

      expect(find.text(awaitingHint), findsOneWidget);
      expect(find.byType(TldrBody), findsNothing);
      // The agent can still be asked to try.
      expect(
        find.descendant(of: agentCardStatus, matching: find.text('Update')),
        findsOneWidget,
      );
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

      expect(find.byType(AgentCardShell), findsOneWidget);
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

      await openAgentCardMenu(tester);
      await tester.tap(agentCardMenuRow('update'));
      await tester.pump(const Duration(milliseconds: 300));

      verify(() => service.triggerReanalysis(agentId)).called(1);
    });

    testWidgets('with its model switched off the agent cannot be woken', (
      tester,
    ) async {
      final service = MockEventAgentService();
      await pumpCard(
        tester,
        overrides: agentOverrides(
          agent: agentIdentity,
          report: () => makeTestReport(agentId: agentId, tldr: 'recap'),
          inferenceDisabled: true,
          service: service,
        ),
      );

      expect(agentCardStatus, findsNothing);
      await openAgentCardMenu(tester);
      expect(agentCardMenuRow('details'), findsOneWidget);
      await tester.tap(agentCardMenuRow('update'), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 300));
      verifyNever(() => service.triggerReanalysis(any<String>()));
    });

    testWidgets("the agent's details open under its template's name, or its "
        'own when that is blank', (tester) async {
      for (final (template, name) in [
        ('  Trip chronicler  ', 'Trip chronicler'),
        ('   ', 'Event Agent'),
      ]) {
        // A fresh scope, so each tree's overrides are its own.
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpCard(
          tester,
          overrides: agentOverrides(
            agent: agentIdentity,
            report: () => makeTestReport(agentId: agentId, tldr: 'recap'),
            template: makeTestTemplate(
              displayName: template,
              kind: AgentTemplateKind.eventAgent,
            ),
          ),
        );
        await openAgentCardMenu(tester);
        await tester.tap(agentCardMenuRow('details'));
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        final panel = tester.widget<AgentInternalsPanel>(
          find.byType(AgentInternalsPanel),
        );
        expect(panel.agentId, agentId);
        expect(panel.agentName, name);
        // No maintenance scope: the event agent's schedule is not the task's.
        expect(panel.maintenance, isNull);
      }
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

      expect(find.text('Out of date · Update'), findsOneWidget);
    });

    testWidgets('a change queued behind the coalescing window makes the '
        'recap out of date, with the time left on Update now in the menu', (
      tester,
    ) async {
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

        // No stale mark was written; the queued wake alone makes it behind.
        expect(queued.isReportStale, isFalse);
        expect(find.text('Out of date · Update'), findsOneWidget);
        await openAgentCardMenu(tester);
        expect(
          find.descendant(
            of: agentCardMenuRow('update'),
            matching: find.text('in 0:42'),
          ),
          findsOneWidget,
        );
        // Its queued run cannot be skipped from here.
        expect(agentCardMenuRow('skip'), findsNothing);
      });
    });
  });

  group('the companion and read-aloud', () {
    /// Read-aloud switched on with an on-device voice, and the companion's
    /// flag as [companion] says.
    List<Override> voiceOverrides({required bool companion, bool tts = true}) =>
        [
          configFlagProvider.overrideWith(
            (ref, flagName) => Stream.value(switch (flagName) {
              enableAiSummaryTtsFlag => tts,
              enableCompanionFlag => companion,
              _ => false,
            }),
          ),
          ttsEngineProvider.overrideWithValue(FakeTtsEngine()),
          ttsPlaybackControllerProvider.overrideWith(
            () => TtsPlaybackController(logger: MockDomainLogger()),
          ),
          ttsAudioPlayerProvider.overrideWithValue(FakeTtsAudioPlayer()),
          ttsModelRepositoryProvider.overrideWithValue(
            FakeTtsModelRepository(),
          ),
          // Her mouth track never loads, so her ticker settles on rest.
          spokenTrackLoaderProvider.overrideWithValue(
            (clip, text) => Completer<MouthTrack>().future,
          ),
        ];

    /// Her ticker runs while she is on screen, so pump frames, not settle.
    Future<void> pumpVoiceCard(
      WidgetTester tester, {
      required bool companion,
      bool tts = true,
      String tldr = 'A warm rooftop birthday.',
    }) async {
      await pumpCard(
        tester,
        overrides: [
          ...agentOverrides(
            agent: agentIdentity,
            report: () => makeTestReport(agentId: agentId, tldr: tldr),
          ),
          ...voiceOverrides(companion: companion, tts: tts),
        ],
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
    }

    testWidgets('the card reads the recap aloud', (
      tester,
    ) async {
      await pumpVoiceCard(tester, companion: false);

      final control = tester.widget<SummaryReadAloudTransport>(
        find.byType(SummaryReadAloudTransport),
      );
      expect(control.sourceId, eventId);
      expect(control.text, startsWith('A warm rooftop birthday.'));
      // Without her flag she is not drawn: the sparkle stands in for her.
      expect(find.byType(CompanionSpeaker), findsNothing);
      expect(find.byIcon(LottiIcons.aiSpark), findsOneWidget);
    });

    testWidgets('read-aloud switched off takes the control and her away', (
      tester,
    ) async {
      await pumpVoiceCard(tester, companion: true, tts: false);

      expect(find.byType(SummaryReadAloudTransport), findsNothing);
      expect(find.byType(CompanionSpeaker), findsNothing);
    });

    testWidgets('she wears the card, speaking this event, and a tap stands '
        'her up on her stage', (tester) async {
      await pumpVoiceCard(tester, companion: true);

      final speaker = find.byKey(const ValueKey('agent-card-companion'));
      expect(speaker, findsOneWidget);
      expect(tester.widget<CompanionSpeaker>(speaker).sourceId, eventId);
      expect(
        find.descendant(
          of: find.byType(AgentCardShell),
          matching: speaker,
        ),
        findsOneWidget,
      );

      await tester.tap(speaker);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      final stage = tester.widget<CompanionStagePage>(
        find.byType(CompanionStagePage),
      );
      expect(stage.sourceId, eventId);
      expect(stage.spokenText, 'A warm rooftop birthday.');
    });
  });

  group('automatic inference withheld by the category', () {
    const switchedOffText =
        "Automatic inference is off for this event's category, so its photos "
        "won't be analyzed and its voice memos won't be transcribed on their "
        'own.';
    const noProfileText =
        "This event's category has no AI profile that analyzes photos or "
        'transcribes voice memos automatically, so its photos and voice memos '
        "aren't processed on their own.";

    Override withheld(EventInferenceWithheld? answer) =>
        eventInferenceWithheldProvider((
          eventId: eventId,
          categoryId: 'cat-1',
        )).overrideWith((ref) async => answer);

    testWidgets('the switch off is said under the Assign Agent row, and Edit '
        'category opens that category', (tester) async {
      final paths = <String>[];
      beamToNamedOverride = paths.add;
      addTearDown(() => beamToNamedOverride = null);
      await pumpCard(
        tester,
        categoryId: 'cat-1',
        overrides: [
          ...agentOverrides(),
          withheld(EventInferenceWithheld.switchedOff),
        ],
      );
      await tester.pump();

      expect(find.text(switchedOffText), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(DesignSystemInlineCallout)).dy,
        greaterThan(tester.getTopLeft(find.byType(AssignAgentCta)).dy),
      );

      await tester.tap(find.text('Edit category'));
      expect(paths, ['/settings/categories/cat-1']);
    });

    testWidgets('no profile automating either kind is said under the recap', (
      tester,
    ) async {
      await pumpCard(
        tester,
        categoryId: 'cat-1',
        overrides: [
          ...agentOverrides(agent: agentIdentity),
          withheld(EventInferenceWithheld.noProfile),
        ],
      );
      await tester.pump();

      expect(find.text(noProfileText), findsOneWidget);
      expect(
        tester.getTopLeft(find.byType(DesignSystemInlineCallout)).dy,
        greaterThan(
          tester.getTopLeft(find.byType(AgentCardShell)).dy,
        ),
      );
    });

    testWidgets('an open recap stays open when the event is given a '
        'category', (tester) async {
      final overrides = [
        ...agentOverrides(
          agent: agentIdentity,
          report: () => makeTestReport(
            agentId: agentId,
            tldr: 'A warm rooftop birthday.',
            content: '# The night\nThe long recap.',
          ),
        ),
        withheld(EventInferenceWithheld.switchedOff),
      ];
      await pumpCard(tester, overrides: overrides);
      await tester.tap(
        find.byKey(const ValueKey('eventAgentReportDisclosure')),
      );
      await tester.pump();
      expect(tester.widget<TldrBody>(find.byType(TldrBody)).expanded, isTrue);

      await pumpCard(tester, categoryId: 'cat-1', overrides: overrides);
      await tester.pump();

      expect(find.text(switchedOffText), findsOneWidget);
      expect(tester.widget<TldrBody>(find.byType(TldrBody)).expanded, isTrue);
    });

    testWidgets('automatic inference that runs shows no callout', (
      tester,
    ) async {
      await pumpCard(
        tester,
        categoryId: 'cat-1',
        overrides: [
          ...agentOverrides(agent: agentIdentity),
          withheld(null),
        ],
      );
      await tester.pump();

      expect(find.byType(DesignSystemInlineCallout), findsNothing);
      expect(find.byType(AgentCardShell), findsOneWidget);
    });

    testWidgets('an event without a category shows no callout', (
      tester,
    ) async {
      await pumpCard(
        tester,
        overrides: [
          ...agentOverrides(),
          withheld(EventInferenceWithheld.switchedOff),
        ],
      );
      await tester.pump();

      expect(find.byType(DesignSystemInlineCallout), findsNothing);
      expect(find.byType(AssignAgentCta), findsOneWidget);
    });
  });
}
