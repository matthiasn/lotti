import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/features/agents/model/agent_report_provenance.dart';
import 'package:lotti/features/agents/model/agent_token_usage.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/state/unified_suggestion_providers.dart';
import 'package:lotti/features/agents/ui/agent_internals_panel.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_shell.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/design_system/components/badges/design_system_badge.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/relationships/model/relationship_health_metrics.dart';
import 'package:lotti/features/relationships/repository/relationship_repository.dart';
import 'package:lotti/features/relationships/runtime/relationship_agent_phase_a.dart';
import 'package:lotti/features/relationships/service/contact_launcher.dart';
import 'package:lotti/features/relationships/service/pending_interaction_store.dart';
import 'package:lotti/features/relationships/state/relationship_agent_providers.dart';
import 'package:lotti/features/relationships/state/relationship_proposal_providers.dart';
import 'package:lotti/features/relationships/ui/widgets/relationship_briefing_card.dart';
import 'package:lotti/features/relationships/util/contact_channel_uri.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/agent_card_test_utils.dart';
import '../../../agents/test_data/ai_config_factories.dart';
import '../../../agents/test_data/change_set_factories.dart';
import '../../../agents/test_data/entity_factories.dart';
import '../../../companion/companion_overrides.dart';

class _FakeContactLauncher implements ContactLauncher {
  new({required this.launchable});

  final Set<ContactAction> launchable;
  final List<(ContactChannel, ContactAction)> launched = [];

  @override
  Future<bool> canLaunch(ContactChannel channel, ContactAction action) async =>
      launchable.contains(action) && contactChannelUri(channel, action) != null;

  @override
  Future<bool> launch(ContactChannel channel, ContactAction action) async {
    launched.add((channel, action));
    return true;
  }
}

class _FakePendingInteractionStore implements PendingInteractionStore {
  PendingInteraction? remembered;

  @override
  Future<void> remember({
    required String relationshipId,
    required CheckInInteractionType interactionType,
  }) async {
    remembered = (
      relationshipId: relationshipId,
      interactionType: interactionType,
      startedAt: DateTime(2026, 8, 13, 14),
    );
  }

  @override
  Future<PendingInteraction?> read() async => remembered;

  @override
  Future<void> put(PendingInteraction p) async => remembered = p;

  @override
  Future<void> clear() async => remembered = null;
}

void main() {
  setUpAll(registerAllFallbackValues);

  const relationshipId = 'person-1';
  final agentId = relationshipAgentIdFor(relationshipId);
  // A Thursday afternoon.
  final now = DateTime(2026, 8, 13, 14);
  const mobile = ContactChannel(
    type: ContactChannelType.mobile,
    value: '+15550109999',
  );

  late MockRelationshipAgentService agentService;
  late MockRelationshipRepository repository;
  late _FakePendingInteractionStore store;

  RelationshipEntry relationship({
    bool important = true,
    int? cadenceDays = 7,
    RelationshipStatus? status,
    List<ContactChannel> channels = const [],
  }) => RelationshipEntry(
    meta: Metadata(
      id: relationshipId,
      createdAt: DateTime(2026, 7),
      updatedAt: DateTime(2026, 7),
      dateFrom: DateTime(2026, 7),
      dateTo: DateTime(2026, 7),
    ),
    data: RelationshipData(
      title: 'Commander Pip Frostbeak',
      nickname: 'Pip',
      important: important,
      checkInCadenceDays: cadenceDays,
      contactChannels: channels,
      status:
          status ??
          RelationshipStatus.active(
            id: 'status-1',
            createdAt: DateTime(2026, 7),
            utcOffset: 0,
          ),
    ),
  );

  CheckInEntry checkIn(String id, DateTime at) => CheckInEntry(
    meta: Metadata(
      id: id,
      createdAt: at,
      updatedAt: at,
      dateFrom: at,
      dateTo: at,
    ),
    data: const CheckInData(
      relationshipId: relationshipId,
      interactionType: CheckInInteractionType.call,
    ),
  );

  /// Two check-ins, the latest one yesterday evening: on track, next due
  /// Wed 19 Aug.
  final onTrackCheckIns = [
    checkIn('c2', DateTime(2026, 8, 12, 19, 5)),
    checkIn('c1', DateTime(2026, 8, 5, 9, 30)),
  ];

  /// One check-in twelve days ago: five days over a weekly cadence.
  final lapsedCheckIns = [checkIn('c1', DateTime(2026, 8))];

  AgentReportEntity report({
    String? tldr = 'Pip is in good spirits.',
    String content = 'The **long** version.',
    String? band = 'thriving',
    DateTime? createdAt,
    bool attributed = true,
  }) => AgentDomainEntity.agentReport(
    id: 'report-1',
    agentId: agentId,
    scope: AgentReportScopes.current,
    createdAt: createdAt ?? now.subtract(const Duration(hours: 1)),
    vectorClock: null,
    content: content,
    tldr: tldr,
    provenance: {
      RelationshipReportProvenanceKeys.healthBand: ?band,
      RelationshipReportProvenanceKeys.healthRationale:
          'Two good calls in a row.',
      if (attributed)
        ...ReportInferenceProvenance.executorOnly(
          InferenceRunSnapshot(
            runKey: 'run-1',
            threadId: 'thread-1',
            executor: InferenceRouteSnapshot.fromResolvedProfile(
              ResolvedProfile(
                thinkingModelId: testAiModel().providerModelId,
                thinkingProvider: testInferenceProvider(),
                thinkingModel: testAiModel(),
              ),
            ),
          ),
        ).toReportMap(),
    },
  ) as AgentReportEntity;

  AgentStateEntity agentState({
    DateTime? lastWakeAt,
    DateTime? failedAt,
    int failures = 0,
    DateTime? staleAt,
    DateTime? freshAt,
  }) => makeTestState(
    agentId: agentId,
    lastWakeAt: lastWakeAt,
    lastWakeFailedAt: failedAt,
    consecutiveFailureCount: failures,
  ).copyWith(reportStaleAt: staleAt, reportFreshAt: freshAt);

  ResolvedAgentSetup resolvedSetup() {
    final model = testAiModel();
    return ResolvedAgentSetup(
      status: AgentSetupResolutionStatus.resolved,
      profile: ResolvedProfile(
        thinkingModelId: model.providerModelId,
        thinkingProvider: testInferenceProvider(),
        thinkingModel: model,
      ),
    );
  }

  setUp(() {
    agentService = MockRelationshipAgentService();
    when(() => agentService.requestBriefing(any())).thenAnswer((_) async {});
    repository = MockRelationshipRepository();
    when(
      () => repository.updateRelationship(any()),
    ).thenAnswer((_) async => true);
    store = _FakePendingInteractionStore();
  });

  Future<_FakeContactLauncher> pump(
    WidgetTester tester, {
    RelationshipEntry? entry,
    ValueNotifier<RelationshipEntry>? entryNotifier,
    List<CheckInEntry> checkIns = const [],
    AgentReportEntity? current,
    AgentStateEntity? state,
    bool running = false,
    bool modelResolved = true,
    ResolvedAgentSetup? setup,
    int totalTokens = 0,
    TextScaler textScaler = TextScaler.noScaling,
    List<Override> additionalOverrides = const [],
    TaskAgentSetupOptions setupOptions = const TaskAgentSetupOptions(
      profiles: [],
      models: [],
      providers: [],
    ),
    Set<ContactAction> launchable = const {ContactAction.call},
  }) async {
    final launcher = _FakeContactLauncher(launchable: launchable);
    await withClock(Clock.fixed(now), () async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          mediaQueryData: MediaQueryData(textScaler: textScaler),
          entryNotifier == null
              ? RelationshipBriefingCard(
                  relationship: entry ?? relationship(),
                  checkIns: checkIns,
                )
              : ValueListenableBuilder<RelationshipEntry>(
                  valueListenable: entryNotifier,
                  builder: (context, value, child) => RelationshipBriefingCard(
                    relationship: value,
                    checkIns: checkIns,
                  ),
                ),
          overrides: [
            agentReportProvider.overrideWith((ref, id) async => current),
            agentStateProvider.overrideWith((ref, id) async => state),
            agentIsRunningProvider.overrideWith(
              (ref, id) => Stream.value(running),
            ),
            agentIdentityProvider.overrideWith(
              (ref, id) async => makeTestIdentity(
                agentId: id,
                kind: AgentKinds.relationshipAgent,
                displayName: 'Commander Pip Frostbeak',
              ),
            ),
            taskAgentResolvedSetupProvider.overrideWith(
              (ref, id) async => modelResolved
                  ? setup ?? resolvedSetup()
                  : const ResolvedAgentSetup(
                      status: AgentSetupResolutionStatus.disabled,
                    ),
            ),
            agentTokenUsageSummariesProvider.overrideWith(
              (ref, id) async => [
                if (totalTokens > 0)
                  AgentTokenUsageSummary(
                    modelId: 'model-1',
                    inputTokens: totalTokens,
                  ),
              ],
            ),
            taskAgentSetupOptionsProvider.overrideWith(
              (ref) async => setupOptions,
            ),
            relationshipAgentServiceProvider.overrideWithValue(agentService),
            relationshipRepositoryProvider.overrideWithValue(repository),
            contactLauncherProvider.overrideWithValue(launcher),
            pendingInteractionStoreProvider.overrideWithValue(store),
            ...additionalOverrides,
          ],
        ),
      );
      if (running) {
        // The running face wears a spinner, so nothing ever "settles".
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
      } else {
        await tester.pumpAndSettle();
      }
    });
    return launcher;
  }

  Text statusWidget(WidgetTester tester) => tester.widget<Text>(
    find.byKey(const ValueKey('relationship-agent-status')),
  );
  final statusLine = find.byKey(const ValueKey('relationship-agent-status'));
  // A two-ink status renders as rich text; either way, the words.
  String statusText(WidgetTester tester) {
    final text = statusWidget(tester);
    return text.data ?? text.textSpan!.toPlainText();
  }

  SemanticsNode statusNode(WidgetTester tester) => tester.getSemantics(
    find.byKey(const ValueKey('relationship-agent-status')),
  );

  Finder pillText(String text) =>
      find.descendant(of: agentCardStatus, matching: find.text(text));

  /// Under the fixed clock: a rebuild on the real one would find the fixture
  /// overdue.
  Future<void> expand(WidgetTester tester) => withClock(
    Clock.fixed(now),
    () async {
      await tester.tap(
        find.byKey(const ValueKey('relationship-briefing-expand')),
      );
      await tester.pumpAndSettle();
    },
  );

  group('not enrolled', () {
    testWidgets('is a plain section card, no AI chrome, saying what '
        'important turns on', (tester) async {
      await pump(tester, entry: relationship(important: false));

      expect(find.byType(AgentCardShell), findsNothing);
      expect(find.byType(DesignSystemSectionCard), findsOneWidget);
      // Named for what it turns on, with no status line: *No reminders* is
      // the absence the title already offers to fix.
      expect(find.text('Reminders and briefings'), findsOneWidget);
      expect(find.text('Briefing'), findsNothing);
      expect(
        find.byKey(const ValueKey('relationship-agent-status')),
        findsNothing,
      );
      // The only pills are the interval choice: the status pills live in
      // the header above the card.
      expect(
        tester.widgetList<DsPill>(find.byType(DsPill)).map((p) => p.label),
        ['Weekly', 'Every two weeks', 'Monthly', 'Quarterly'],
      );
      expect(
        find.textContaining('Turn on reminders for Pip'),
        findsOneWidget,
      );
      // Prose in the prose ink, like the enrolled faces.
      final tokens = tester
          .element(find.byType(RelationshipBriefingCard))
          .designTokens;
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('relationship-agent-body')))
            .style
            ?.color,
        tokens.colors.text.highEmphasis,
      );
      // The offer's one action sits inside the card, under the choice it
      // applies — no footer band of its own.
      expect(
        find.byKey(const ValueKey('relationship-agent-footer')),
        findsNothing,
      );
      expect(
        tester
            .getTopLeft(
              find.byKey(const ValueKey('relationship-agent-mark-important')),
            )
            .dy,
        greaterThan(
          tester
              .getBottomLeft(
                find.byKey(const ValueKey('relationship-agent-enrol-cadence')),
              )
              .dy,
        ),
      );
      // One noun for the enrolment axis: the band, the pill and the
      // summary all say *enrolled*, so the control that ends "Not enrolled"
      // says it too rather than naming a second concept ("important") the
      // user has to connect to the first.
      // Secondary and name-free: the bar's Speak stays the one filled
      // control, and the body above already names the person.
      final enrol = tester.widget<DesignSystemButton>(
        find.byKey(const ValueKey('relationship-agent-mark-important')),
      );
      expect(enrol.label, 'Turn on reminders');
      expect(enrol.variant, DesignSystemButtonVariant.secondary);
      expect(find.text('Mark important'), findsNothing);

      // No privacy caption. It read "Only what you start yourself uses AI"
      // and sat beside the control that starts an agent which wakes on a
      // cadence — an unexplained disclaimer in the one place it is about
      // to stop being true.
      expect(
        find.byKey(const ValueKey('relationship-agent-meta')),
        findsNothing,
      );
      expect(find.textContaining('uses AI'), findsNothing);
    });

    testWidgets('Mark important switches the person on through the '
        'repository', (tester) async {
      await pump(tester, entry: relationship(important: false));

      await tester.tap(
        find.byKey(const ValueKey('relationship-agent-mark-important')),
      );
      await tester.pumpAndSettle();

      final saved =
          verify(
                () => repository.updateRelationship(captureAny()),
              ).captured.single
              as RelationshipEntry;
      expect(saved.data.important, isTrue);
      expect(saved.meta.id, relationshipId);
    });

    testWidgets('the one-tap enrol stores the interval the card showed: the '
        'default, preselected, when nothing was picked', (tester) async {
      await pump(
        tester,
        entry: relationship(important: false, cadenceDays: null),
      );

      expect(find.text('How often?'), findsOneWidget);
      expect(
        tester
            .widgetList<DsPill>(find.byType(DsPill))
            .where((pill) => pill.selected)
            .map((pill) => pill.label),
        ['Monthly'],
      );

      await tester.tap(
        find.byKey(const ValueKey('relationship-agent-mark-important')),
      );
      await tester.pumpAndSettle();

      final saved =
          verify(
                () => repository.updateRelationship(captureAny()),
              ).captured.single
              as RelationshipEntry;
      // Stored, not left null for the runtime to substitute unseen.
      expect(saved.data.checkInCadenceDays, relationshipDefaultCadenceDays);
    });

    testWidgets('a stored interval outside the presets is offered as it is '
        'and shown selected — the enrol stores it, so the screen must say '
        'so', (tester) async {
      await pump(
        tester,
        entry: relationship(important: false, cadenceDays: 45),
      );

      final pills = tester.widgetList<DsPill>(find.byType(DsPill)).toList();
      expect(pills.map((pill) => pill.label), [
        'Weekly',
        'Every two weeks',
        'Monthly',
        'Every 45 days',
        'Quarterly',
      ]);
      expect(
        pills.where((pill) => pill.selected).map((pill) => pill.label),
        ['Every 45 days'],
      );

      await tester.tap(
        find.byKey(const ValueKey('relationship-agent-mark-important')),
      );
      await tester.pumpAndSettle();

      final saved =
          verify(
                () => repository.updateRelationship(captureAny()),
              ).captured.single
              as RelationshipEntry;
      expect(saved.data.checkInCadenceDays, 45);
    });

    testWidgets('an interval picked on the card is the one the enrol stores', (
      tester,
    ) async {
      // Opens on the interval this person already had stored.
      await pump(tester, entry: relationship(important: false));
      List<String?> selected() => tester
          .widgetList<DsPill>(find.byType(DsPill))
          .where((pill) => pill.selected)
          .map((pill) => pill.label)
          .toList();
      expect(selected(), ['Weekly']);

      await tester.tap(find.widgetWithText(DsPill, 'Quarterly'));
      await tester.pump();
      expect(selected(), ['Quarterly']);

      await tester.tap(
        find.byKey(const ValueKey('relationship-agent-mark-important')),
      );
      await tester.pumpAndSettle();

      final saved =
          verify(
                () => repository.updateRelationship(captureAny()),
              ).captured.single
              as RelationshipEntry;
      expect(saved.data.important, isTrue);
      expect(saved.data.checkInCadenceDays, 90);
    });

    testWidgets('Mark important also mints the agent, the way the edit form '
        'does — otherwise nothing proactive ever starts', (tester) async {
      when(
        () => agentService.ensureAgentForRelationship(any()),
      ).thenAnswer((_) async => makeTestIdentity(agentId: agentId));
      await pump(tester, entry: relationship(important: false));

      await tester.tap(
        find.byKey(const ValueKey('relationship-agent-mark-important')),
      );
      await tester.pumpAndSettle();

      final ensured =
          verify(
                () => agentService.ensureAgentForRelationship(captureAny()),
              ).captured.single
              as RelationshipEntry;
      expect(ensured.data.important, isTrue);
    });

    testWidgets('a failed agent creation never fails the save the user '
        'watched succeed', (tester) async {
      when(
        () => agentService.ensureAgentForRelationship(any()),
      ).thenThrow(StateError('agent db closed'));
      await pump(tester, entry: relationship(important: false));

      await tester.tap(
        find.byKey(const ValueKey('relationship-agent-mark-important')),
      );
      await tester.pumpAndSettle();

      verify(() => repository.updateRelationship(any())).called(1);
      expect(
        find.text('Could not save the changes. Please try again.'),
        findsNothing,
      );
    });

    testWidgets('a rejected save says so', (tester) async {
      when(
        () => repository.updateRelationship(any()),
      ).thenAnswer((_) async => false);
      await pump(tester, entry: relationship(important: false));

      await tester.tap(
        find.byKey(const ValueKey('relationship-agent-mark-important')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Could not save the changes. Please try again.'),
        findsOneWidget,
      );
    });

    testWidgets('a throwing save says so too', (tester) async {
      when(
        () => repository.updateRelationship(any()),
      ).thenThrow(StateError('db closed'));
      await pump(tester, entry: relationship(important: false));

      await tester.tap(
        find.byKey(const ValueKey('relationship-agent-mark-important')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Could not save the changes. Please try again.'),
        findsOneWidget,
      );
    });

    testWidgets('an important but dormant person is paused, with the status '
        'as the footer and no switch to press', (tester) async {
      await pump(
        tester,
        entry: relationship(
          status: RelationshipStatus.dormant(
            id: 's',
            createdAt: now,
            utcOffset: 0,
          ),
        ),
      );

      expect(
        find.text('Briefings pause while this person is dormant or archived.'),
        findsOneWidget,
      );
      expect(statusText(tester), 'Dormant');
      expect(find.text('Mark important'), findsNothing);
      // Nothing to turn on, so no interval to choose for it.
      expect(find.text('How often?'), findsNothing);
      expect(find.byType(DsPill), findsNothing);
    });
  });

  group('enrolled, no briefing', () {
    testWidgets('says when the agent looks next, counts the check-ins it '
        'would read, and offers the one Update', (tester) async {
      await pump(tester, checkIns: onTrackCheckIns);

      expect(find.byType(AgentCardShell), findsOneWidget);
      expect(statusText(tester), 'Agent watching · next look Wed 19 Aug');
      expect(
        find.text(
          'No briefing yet. Update now writes one from your 2 check-ins; it '
          'never sees the phone number or email.',
        ),
        findsOneWidget,
      );
      expect(pillText('Update'), findsOneWidget);
    });

    testWidgets('with no check-in yet the body says what to do first and the '
        'next look is still known from the tracking start', (tester) async {
      await pump(tester);

      expect(
        find.textContaining('writes one once you have logged a check-in'),
        findsOneWidget,
      );
      expect(statusText(tester), startsWith('Agent watching · next look'));
    });

    // Sending to the configured provider is what the app is for; Agent
    // details names it. No confirmation, and no toast — Thinking… on the
    // card's edge is the acknowledgement.
    testWidgets('Update now requests a first briefing at once — no dialog, '
        'no toast', (tester) async {
      await pump(tester, checkIns: onTrackCheckIns);

      await tester.tap(agentCardStatus);
      await tester.pumpAndSettle();

      verify(
        () => agentService.requestBriefing(relationship()),
      ).called(1);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.byType(Dialog), findsNothing);
      expect(find.textContaining('Briefing requested'), findsNothing);
    });

    testWidgets('a failed request surfaces the error toast', (tester) async {
      when(
        () => agentService.requestBriefing(any()),
      ).thenThrow(StateError('no model'));
      await pump(tester, checkIns: onTrackCheckIns);

      await tester.tap(agentCardStatus);
      await tester.pumpAndSettle();

      expect(find.text('Could not request the briefing.'), findsOneWidget);
    });
  });

  group('running', () {
    testWidgets('a first briefing shows only the writing status — with the '
        'activity log to open', (tester) async {
      await pump(
        tester,
        checkIns: onTrackCheckIns,
        running: true,
        state: agentState(lastWakeAt: DateTime(2026, 8, 13, 13, 41)),
      );

      expect(statusText(tester), 'Writing the briefing…');
      // The spinner says it is running; no body guesses how long.
      expect(find.textContaining('Usually under a minute'), findsNothing);
      expect(
        find.byKey(const ValueKey('relationship-agent-body')),
        findsNothing,
      );
      expect(pillText('Thinking…'), findsOneWidget);
    });

    // An update must not blank the card: the briefing being replaced stays
    // readable under the spinner until the new one lands.
    testWidgets('a refresh keeps the briefing on file in view while it '
        'writes — Thinking… on the edge is the one busy signal', (
      tester,
    ) async {
      await pump(
        tester,
        checkIns: onTrackCheckIns,
        current: report(),
        running: true,
      );

      expect(statusLine, findsNothing);
      expect(pillText('Thinking…'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('relationship-briefing-body')),
        findsOneWidget,
      );
      expect(find.textContaining('Pip is in good spirits.'), findsOneWidget);
      expect(find.textContaining('Usually under a minute'), findsNothing);
    });
  });

  group('failed', () {
    final failedAt = DateTime(2026, 8, 13, 13, 41);

    testWidgets('with no model set up, choosing one is the fix and no '
        'update is offered', (tester) async {
      await pump(
        tester,
        checkIns: onTrackCheckIns,
        modelResolved: false,
        state: agentState(failures: 1, failedAt: failedAt),
      );

      // A past event in the "as of" grammar: how long ago, not a clock
      // time that reads as an appointment — and the alert ink is the
      // state's alone: the age reads in the meta ink.
      expect(statusText(tester), 'Last run failed · 19 min ago');
      final tokens = tester
          .element(find.byType(RelationshipBriefingCard))
          .designTokens;
      final spans = (statusWidget(tester).textSpan! as TextSpan).children!;
      expect((spans.first as TextSpan).text, 'Last run failed');
      expect((spans.last as TextSpan).text, ' · 19 min ago');
      expect(
        (spans.last as TextSpan).style?.color,
        tokens.colors.aiCard.metaText,
      );
      // Announced as the state, not the age.
      expect(statusNode(tester).flagsCollection.isLiveRegion, isTrue);
      expect(statusNode(tester).label, 'Last run failed');
      expect(
        find.textContaining('No model is set up for briefings.'),
        findsOneWidget,
      );
      expect(find.text('Choose a model'), findsOneWidget);
      await tester.tap(agentCardStatus, warnIfMissed: false);
      verifyNever(() => agentService.requestBriefing(any()));
    });

    testWidgets('choosing a model opens the agent setup sheet', (tester) async {
      await pump(
        tester,
        checkIns: onTrackCheckIns,
        modelResolved: false,
        state: agentState(failures: 1, failedAt: failedAt),
      );

      await tester.tap(
        find.byKey(const ValueKey('relationship-agent-choose-model')),
      );
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(RelationshipBriefingCard));
      expect(find.text(context.messages.taskAgentSetupTitle), findsOneWidget);
    });

    testWidgets('a row that counts failures but carries no failed watermark '
        '— written before the watermark existed — is not a failure: the '
        'count is last-writer-wins across devices and never decides the '
        'face', (tester) async {
      await pump(
        tester,
        checkIns: onTrackCheckIns,
        state: agentState(failures: 1),
      );

      expect(find.textContaining('Last run failed'), findsNothing);
      expect(statusText(tester), startsWith('Agent watching'));
    });

    testWidgets('a failed refresh keeps the briefing it failed to replace, '
        'dated, under the failure — an error is a reason to retry, not to '
        'take the notes away', (tester) async {
      await pump(
        tester,
        checkIns: onTrackCheckIns,
        current: report(),
        state: agentState(failures: 1, failedAt: now),
      );

      expect(statusText(tester), startsWith('Last run failed'));
      expect(
        find.textContaining('The provider returned an error'),
        findsOneWidget,
      );
      // The last good briefing is still readable…
      expect(
        find.byKey(const ValueKey('relationship-briefing-body')),
        findsOneWidget,
      );
      // …and says how old it is, since the status line dates the failure.
      expect(
        tester
            .widget<Text>(
              find.byKey(const ValueKey('relationship-briefing-kept-age')),
            )
            .data,
        startsWith('as of '),
      );
      // The age sits with the briefing it dates, not with the error above.
      final error = tester.getRect(
        find.byKey(const ValueKey('relationship-agent-body')),
      );
      final age = tester.getRect(
        find.byKey(const ValueKey('relationship-briefing-kept-age')),
      );
      final briefing = tester.getRect(
        find.byKey(const ValueKey('relationship-briefing-body')),
      );
      expect(error.bottom, lessThanOrEqualTo(age.top));
      expect(age.bottom, lessThanOrEqualTo(briefing.top));
      expect(pillText('Update'), findsOneWidget);
    });

    testWidgets('with no model and a briefing kept, the no-model reason sits '
        'over the kept briefing', (tester) async {
      await pump(
        tester,
        checkIns: onTrackCheckIns,
        current: report(),
        modelResolved: false,
        state: agentState(failures: 1, failedAt: now),
      );

      expect(
        find.textContaining('No model is set up for briefings.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('relationship-briefing-body')),
        findsOneWidget,
      );
      await tester.tap(agentCardStatus, warnIfMissed: false);
      verifyNever(() => agentService.requestBriefing(any()));
    });

    testWidgets('a first briefing that failed has nothing to keep', (
      tester,
    ) async {
      await pump(
        tester,
        checkIns: onTrackCheckIns,
        state: agentState(failures: 1, failedAt: failedAt),
      );

      expect(
        find.byKey(const ValueKey('relationship-briefing-body')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('relationship-briefing-kept-age')),
        findsNothing,
      );
    });

    testWidgets('Agent details in the menu opens the panel, which names the '
        'model and its provider', (tester) async {
      await pump(
        tester,
        checkIns: onTrackCheckIns,
        current: report(),
        state: agentState(failures: 1, failedAt: failedAt),
      );

      await openAgentCardMenu(tester);
      await tester.tap(agentCardMenuRow('details'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(AgentInternalsPanel),
          matching: find.textContaining('Gemini'),
        ),
        findsWidgets,
      );
    });

    testWidgets('with a model, the same Update retries', (tester) async {
      await pump(
        tester,
        checkIns: onTrackCheckIns,
        state: agentState(failures: 2, failedAt: failedAt),
      );

      expect(
        find.text(
          'The provider returned an error before the briefing was written. '
          'Your check-ins are unchanged.',
        ),
        findsOneWidget,
      );
      await tester.tap(agentCardStatus);
      await tester.pumpAndSettle();

      verify(() => agentService.requestBriefing(any())).called(1);
    });
  });

  group('current', () {
    testWidgets('is the briefing alone: no status line, band, pill, cost or '
        'doing verb', (tester) async {
      await pump(
        tester,
        checkIns: onTrackCheckIns,
        current: report(),
        state: agentState(lastWakeAt: now.subtract(const Duration(hours: 1))),
        totalTokens: 38200,
      );

      expect(
        find.textContaining('Pip is in good spirits.'),
        findsOneWidget,
      );
      expect(statusLine, findsNothing);
      expect(agentCardStatus, findsNothing);
      expect(find.byType(DsPill), findsNothing);
      expect(find.byType(DesignSystemButton), findsNothing);
      // Usage and the model live in the agent's details, not on the card.
      expect(find.textContaining('Gemini'), findsNothing);
      expect(find.textContaining('tokens'), findsNothing);
      expect(find.textContaining('38.2K'), findsNothing);
      // Provenance waits behind Read more: collapsed, the summary outweighs
      // its sources.
      expect(find.textContaining('Sources:'), findsNothing);
      await expand(tester);
      expect(
        find.text('Sources: 2 check-ins · contact channels never sent'),
        findsOneWidget,
      );
      // Logging a check-in is the page's verb and lives on its action bar.
      expect(
        find.byKey(const ValueKey('relationship-agent-log-check-in')),
        findsNothing,
      );
    });

    testWidgets('the menu says how old it is and updates it', (tester) async {
      await pump(tester, checkIns: onTrackCheckIns, current: report());

      await withClock(Clock.fixed(now), () async {
        await openAgentCardMenu(tester);
        expect(find.text('Summary updated 1 h ago'), findsOneWidget);
        await tester.tap(agentCardMenuRow('update'));
        await tester.pumpAndSettle();
      });
      verify(() => agentService.requestBriefing(any())).called(1);
    });

    testWidgets('is read aloud on the device, never by the cloud voice its '
        'profile names', (tester) async {
      final model = testAiModel();
      final voiced = ResolvedAgentSetup(
        status: AgentSetupResolutionStatus.resolved,
        profile: ResolvedProfile(
          thinkingModelId: model.providerModelId,
          thinkingProvider: testInferenceProvider(),
          thinkingModel: model,
          speechModelId: 'voxtral-mini-tts-3-0',
          speechProvider: testInferenceProvider(
            inferenceProviderType: InferenceProviderType.mistral,
          ),
          speechModel: testAiModel(providerModelId: 'voxtral-mini-tts-3-0'),
        ),
      );
      for (final onDevice in [true, false]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await pump(
          tester,
          checkIns: onTrackCheckIns,
          current: report(),
          setup: voiced,
          additionalOverrides: companionVoiceOverrides(
            companion: false,
            ttsSupported: onDevice,
          ),
        );
        final listen = find.byType(SummaryReadAloudTransport);
        if (onDevice) {
          expect(
            tester.widget<SummaryReadAloudTransport>(listen).cloudRoute,
            isNull,
          );
        } else {
          // Without a voice on the device there is nothing to listen to.
          expect(listen, findsNothing);
        }
      }
    });

    testWidgets('the failed face ages from its last wake, not from a '
        'briefing it does not have', (tester) async {
      var current = now;
      final failedAt = now.subtract(const Duration(seconds: 58));
      await withClock(Clock(() => current), () async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            RelationshipBriefingCard(
              relationship: relationship(),
              checkIns: onTrackCheckIns,
            ),
            overrides: [
              agentReportProvider(agentId).overrideWith((ref) async => null),
              agentStateProvider(agentId).overrideWith(
                (ref) async => agentState(failures: 1, failedAt: failedAt),
              ),
              agentIsRunningProvider(
                agentId,
              ).overrideWith((ref) => Stream.value(false)),
              agentIdentityProvider(agentId).overrideWith((ref) async => null),
              taskAgentResolvedSetupProvider(
                agentId,
              ).overrideWith((ref) async => resolvedSetup()),
              agentTokenUsageSummariesProvider(
                agentId,
              ).overrideWith((ref) async => const []),
              relationshipAgentServiceProvider.overrideWithValue(agentService),
              relationshipRepositoryProvider.overrideWithValue(repository),
              contactLauncherProvider.overrideWithValue(
                _FakeContactLauncher(launchable: const {}),
              ),
              pendingInteractionStoreProvider.overrideWithValue(store),
            ],
          ),
        );
        await tester.pumpAndSettle();
        expect(statusText(tester), 'Last run failed · just now');

        current = now.add(const Duration(seconds: 5));
        await tester.pump(const Duration(seconds: 5));
        expect(statusText(tester), 'Last run failed · 1 min ago');
      });
    });

    // The contract requires a rationale and the workflow stores it: "Why does
    // it say that about her?" is the question a briefing has to be able to
    // answer.
    testWidgets('the band says why, in the words the briefing wrote — once '
        'the reader opens it', (tester) async {
      await pump(tester, checkIns: onTrackCheckIns, current: report());

      final rationale = find.byKey(
        const ValueKey('relationship-agent-band-rationale'),
      );
      // Collapsed, the summary is the 10-second read.
      expect(rationale, findsNothing);
      await expand(tester);
      expect(rationale, findsOneWidget);
      expect(tester.widget<Text>(rationale).data, 'Two good calls in a row.');
    });

    testWidgets('an essay cannot push the briefing off the card', (
      tester,
    ) async {
      await pump(tester, checkIns: onTrackCheckIns, current: report());
      await expand(tester);

      expect(
        tester
            .widget<Text>(
              find.byKey(
                const ValueKey('relationship-agent-band-rationale'),
              ),
            )
            .maxLines,
        3,
      );
    });

    testWidgets('a briefing with no band says nothing about one', (
      tester,
    ) async {
      await pump(
        tester,
        checkIns: onTrackCheckIns,
        current: report(band: null),
      );

      expect(
        find.byKey(const ValueKey('relationship-agent-band-rationale')),
        findsNothing,
        reason: 'no verdict, nothing to justify',
      );
    });

    // Its count would include the check-in the briefing missed, and its band
    // was decided without it.
    testWidgets('an out-of-date briefing opens to the report alone', (
      tester,
    ) async {
      await pump(
        tester,
        checkIns: onTrackCheckIns,
        current: report(),
        state: agentState(staleAt: DateTime(2026, 8, 12, 19, 6)),
      );
      expect(pillText('Out of date · Update'), findsOneWidget);

      await expand(tester);
      expect(find.text('Show less'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('relationship-agent-band-rationale')),
        findsNothing,
      );
      expect(find.textContaining('Sources:'), findsNothing);
    });

    testWidgets('the band wears its colour as a dot beside its word, centred '
        'on the first line', (tester) async {
      await pump(tester, checkIns: onTrackCheckIns, current: report());
      await expand(tester);
      final dotFinder = find.byKey(
        const ValueKey('relationship-agent-band-dot'),
      );
      // The design system's own presence dot, in the band's tone.
      final dot = tester.widget<DesignSystemBadge>(dotFinder);
      final tokens = tester
          .element(find.byType(RelationshipBriefingCard))
          .designTokens;
      expect(dot.tone, DesignSystemBadgeTone.success);
      expect(
        relationshipHealthBandTone(RelationshipHealthBand.steady),
        DesignSystemBadgeTone.neutral,
      );
      // The dot's offset is the text line less the dot, halved — computed,
      // not a fixed step, so it scales with the text.
      final line = tokens.typography.styles.others.caption;
      final offset = tester
          .widget<Padding>(
            find.ancestor(of: dotFinder, matching: find.byType(Padding)).first,
          )
          .padding
          .resolve(TextDirection.ltr)
          .top;
      expect(
        offset,
        ((line.fontSize! * line.height! - IconSizes.s) / 2).clamp(
          0.0,
          double.infinity,
        ),
      );
    });

    testWidgets('a briefing without a band still says what it read, with no '
        'reason line above it', (tester) async {
      await pump(
        tester,
        checkIns: onTrackCheckIns,
        current: report(tldr: null, band: null),
      );
      await expand(tester);

      expect(
        find.text('Sources: 2 check-ins · contact channels never sent'),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('relationship-agent-band-rationale')),
        findsNothing,
      );
    });

    testWidgets('a briefing without more to read still opens to its sources', (
      tester,
    ) async {
      await pump(
        tester,
        checkIns: onTrackCheckIns,
        current: report(tldr: null),
      );
      await expand(tester);
      expect(
        find.text('Sources: 2 check-ins · contact channels never sent'),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('relationship-agent-band-rationale')),
        findsOneWidget,
      );
    });

    testWidgets('renders the briefing as Markdown, and Read more reveals the '
        'full report', (tester) async {
      await pump(tester, checkIns: onTrackCheckIns, current: report());

      expect(find.byType(AgentMarkdownView), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey('relationship-briefing-expand')),
      );
      await tester.pumpAndSettle();

      final views = tester
          .widgetList<AgentMarkdownView>(find.byType(AgentMarkdownView))
          .map((v) => v.text)
          .toList();
      expect(views.first, startsWith('Pip is in good spirits.'));
      expect(views.last, 'The **long** version.');
      expect(find.text('Show less'), findsOneWidget);
    });

    testWidgets('every band reads as its own label over its reason', (
      tester,
    ) async {
      const bands = {
        'steady': RelationshipHealthBand.steady,
        'needsAttention': RelationshipHealthBand.needsAttention,
        'strained': RelationshipHealthBand.strained,
      };
      for (final entry in bands.entries) {
        await pump(
          tester,
          checkIns: onTrackCheckIns,
          current: report(band: entry.key),
        );
        await expand(tester);
        final context = tester.element(find.byType(RelationshipBriefingCard));
        expect(
          statusText(tester),
          relationshipHealthBandLabel(context, entry.value),
          reason: entry.key,
        );
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('open proposals are counted once — by the band, not the '
        'header too', (tester) async {
      final set = makeTestChangeSet(
        agentId: agentId,
        taskId: relationshipId,
        items: const [
          ChangeItem(
            toolName: 'create_and_link_task',
            args: {'title': 'Send the draft'},
            humanSummary: 'Create task: Send the draft',
          ),
          ChangeItem(
            toolName: 'create_and_link_task',
            args: {'title': 'Book the walkthrough'},
            humanSummary: 'Create task: Book the walkthrough',
          ),
        ],
      );
      await pump(
        tester,
        checkIns: onTrackCheckIns,
        current: report(),
        additionalOverrides: [
          relationshipSuggestionListProvider(relationshipId).overrideWith(
            (ref) async => RelationshipProposalSnapshot(
              suggestions: UnifiedSuggestionList(
                open: [
                  for (var i = 0; i < set.items.length; i++)
                    PendingSuggestion(
                      changeSet: set,
                      itemIndex: i,
                      item: set.items[i],
                      fingerprint: ChangeItem.fingerprint(set.items[i]),
                    ),
                ],
                activity: const [],
              ),
            ),
          ),
        ],
      );

      expect(
        find.byKey(const ValueKey('relationship-briefing-proposals')),
        findsNothing,
      );
      expect(find.text('2 pending'), findsOneWidget);
    });
  });

  testWidgets('being overdue does not change who owns the doing verbs: the '
      'card offers no call or check-in', (tester) async {
    await pump(
      tester,
      entry: relationship(channels: const [mobile]),
      checkIns: lapsedCheckIns,
      current: report(),
    );

    // The sticky bar owns both: two primaries for two different acts would
    // share one viewport otherwise.
    expect(find.text('Call Pip'), findsNothing);
    expect(find.byType(DesignSystemButton), findsNothing);
  });
}
