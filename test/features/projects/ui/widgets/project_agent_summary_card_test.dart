import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/ui/agent_internals_panel.dart';
import 'package:lotti/features/agents/ui/agent_maintenance_section.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/tldr_section_part.dart';
import 'package:lotti/features/agents/ui/query/query_ask_button.dart';
import 'package:lotti/features/agents/ui/task_agent_identity_region.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_shell.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_status_pill.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/design_system/components/buttons/ds_ai_disc_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/projects/state/project_detail_record_provider.dart';
import 'package:lotti/features/projects/state/project_health_metrics.dart';
import 'package:lotti/features/projects/ui/model/project_list_detail_models.dart';
import 'package:lotti/features/projects/ui/widgets/project_agent_summary_card.dart';
import 'package:lotti/features/tasks/ui/widgets/task_showcase_chips.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';
import '../../../agents/agent_card_test_utils.dart';
import '../../../agents/test_utils.dart';
import '../../test_utils.dart';

void main() {
  AgentIdentityEntity makeIdentity() => AgentDomainEntity.agent(
    id: 'identity-1',
    agentId: 'agent-1',
    kind: AgentKinds.projectAgent,
    displayName: 'Project Agent',
    lifecycle: AgentLifecycle.active,
    mode: AgentInteractionMode.autonomous,
    allowedCategoryIds: const {'cat-1'},
    currentStateId: 'state-1',
    config: const AgentConfig(),
    createdAt: DateTime(2026, 4),
    updatedAt: DateTime(2026, 4),
    vectorClock: null,
  ) as AgentIdentityEntity;

  testWidgets('uses task-agent chrome and report body, maintenance behind '
      'the internals panel', (
    tester,
  ) async {
    final record = makeTestProjectRecord(
      healthMetrics: makeTestProjectHealthMetrics(
        band: ProjectHealthBand.atRisk,
        rationale: 'The launch path needs attention.',
      ),
      aiSummary: 'Review the feeder task before launch.',
      reportContent: 'Review the feeder task before launch.\n\nThe remaining work is sequenced.',
    );

    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: ProjectAgentSummaryCard(
            projectId: 'project-1',
            record: record,
            identity: makeIdentity(),
            hasProjectAgent: true,
            isMutating: false,
            actions: const Text('Project agent decisions'),
          ),
        ),
        overrides: [
          agentReportProvider.overrideWith(
            (ref, id) async => makeTestReport(agentId: id),
          ),
          // The pushed internals panel resolves the agent through this
          // provider; without it the panel renders its not-found message
          // instead of the maintenance band.
          agentIdentityProvider.overrideWith((ref, id) async => makeIdentity()),
          taskAgentSetupOptionsProvider.overrideWith(
            (ref) async => const TaskAgentSetupOptions(
              profiles: [],
              models: [],
              providers: [],
            ),
          ),

          agentStateProvider.overrideWith((ref, id) async => null),
          agentIsRunningProvider.overrideWith(
            (ref, id) => Stream.value(false),
          ),
          taskAgentResolvedSetupProvider.overrideWith(
            (ref, id) async => const ResolvedAgentSetup(
              status: AgentSetupResolutionStatus.disabled,
            ),
          ),
          templateForAgentProvider.overrideWith(
            (ref, id) async => makeTestTemplate(
              displayName: '  Project Planner  ',
              kind: AgentTemplateKind.projectAgent,
            ),
          ),
        ],
      ),
    );
    await tester.pump();

    expect(find.byType(AgentCardShell), findsOneWidget);
    expect(find.byType(TldrBody), findsOneWidget);
    // The verdict stands on the card's edge; the agent is named by Agent
    // details, not there.
    expect(find.text('Project Planner'), findsNothing);
    expect(find.text('At Risk'), findsOneWidget);
    expect(find.text('Project agent decisions'), findsOneWidget);
    // The card itself carries no maintenance controls: no switch, no
    // schedule, no model identity.
    expect(find.byType(AgentMaintenanceSection), findsNothing);
    final context = tester.element(find.byType(ProjectAgentSummaryCard));
    expect(
      find.text(context.messages.taskAgentAutomaticUpdatesLabel),
      findsNothing,
    );

    await openAgentCardMenu(tester);
    await tester.tap(agentCardMenuRow('details'));
    await tester.pumpAndSettle();
    final panel = tester.widget<AgentInternalsPanel>(
      find.byType(AgentInternalsPanel),
    );
    expect(panel.agentId, 'agent-1');
    expect(panel.agentName, 'Project Planner');
    // ...and the panel it opens is scoped to this project, so its Update now
    // reaches the project agent service and its setup row edits this
    // project's setup.
    expect(panel.maintenance?.kind, AgentMaintenanceKind.project);
    expect(panel.maintenance?.entityId, 'project-1');
    expect(find.byType(AgentMaintenanceSection), findsOneWidget);
    expect(
      find.text(context.messages.taskAgentAutomaticUpdatesLabel),
      findsOneWidget,
    );

    // No setup is resolved, so the band's identity row says so — and still
    // opens the sheet that fixes it.
    await tester.tap(
      find
          .descendant(
            of: find.byType(TaskAgentIdentityRegion),
            matching: find.byType(InkWell),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(find.text(context.messages.taskAgentSetupTitle), findsWidgets);
    expect(
      find.text(context.messages.taskAgentSetupChoiceHelp),
      findsOneWidget,
    );
  });

  testWidgets(
    'read-only report expands and keeps actions mounted during mutation',
    (
      tester,
    ) async {
      var blockerOpens = 0;
      final record = makeTestProjectRecord(
        aiSummary: 'Launch summary.',
        reportContent: 'Launch summary.\n\nDetailed launch plan.',
        healthMetrics: makeTestProjectHealthMetrics(
          rationale: 'The feeder needs calibration.',
          confidence: 0.8,
        ),
      );
      Future<void> pumpCard({required bool mutating}) => tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: ProjectAgentSummaryCard(
              projectId: 'project-1',
              record: record,
              identity: null,
              hasProjectAgent: true,
              isMutating: mutating,
              onViewBlocker: () => blockerOpens++,
              actions: const Text('Review proposed changes'),
            ),
          ),
        ),
      );
      await pumpCard(mutating: false);
      TldrBody body() => tester.widget(find.byType(TldrBody));
      expect(body().tldr, 'Launch summary.');
      expect(body().expanded, isFalse);
      body().onToggle!();
      await tester.pump();
      expect(body().expanded, isTrue);
      expect(
        tester.widget<AgentReportDetail>(find.byType(AgentReportDetail)).report,
        contains('Detailed launch plan.'),
      );
      expect(find.text('The feeder needs calibration.'), findsOneWidget);
      expect(find.text('Review proposed changes'), findsOneWidget);
      final blocker = find.text('1 task blocked');
      await tester.tap(blocker);
      expect(blockerOpens, 1);

      await pumpCard(mutating: true);
      expect(
        find.text('Review proposed changes'),
        findsOneWidget,
        reason:
            'The host disables the bands; the card must not drop them, '
            'or an in-flight decision loses its row state.',
      );
      await tester.tap(blocker);
      expect(blockerOpens, 1);
    },
  );

  for (final stale in [false, true]) {
    testWidgets(
      'the edge speaks of freshness only while the report is behind '
      '(stale: $stale)',
      (tester) async {
        var refreshes = 0;
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            Scaffold(
              body: ProjectAgentSummaryCard(
                projectId: 'project-1',
                record: makeTestProjectRecord(
                  aiSummary: 'Launch is on track.',
                ),
                identity: makeIdentity(),
                hasProjectAgent: true,
                isMutating: false,
                onRefresh: () => refreshes++,
              ),
            ),
            overrides: [
              agentReportProvider.overrideWith(
                (ref, id) async => makeTestReport(agentId: id),
              ),
              agentIdentityProvider.overrideWith((ref, id) async => null),
              agentStateProvider.overrideWith(
                (ref, id) async => stale
                    ? makeTestState(agentId: id).copyWith(
                        reportStaleAt: DateTime(2026, 9, 4, 12),
                        reportFreshAt: DateTime(2026, 9, 4, 11),
                      )
                    : makeTestState(agentId: id),
              ),
              agentIsRunningProvider.overrideWith(
                (ref, id) => Stream.value(false),
              ),
              taskAgentResolvedSetupProvider.overrideWith(
                (ref, id) async => ResolvedAgentSetup(
                  status: AgentSetupResolutionStatus.resolved,
                  profile: ResolvedProfile(
                    thinkingModelId: testAiModel().providerModelId,
                    thinkingProvider: testInferenceProvider(),
                    thinkingModel: testAiModel(),
                  ),
                ),
              ),
              templateForAgentProvider.overrideWith((ref, id) async => null),
            ],
          ),
        );
        await tester.pumpAndSettle();

        // A current report says nothing about itself — not even that nothing
        // needs doing.
        expect(agentCardStatus, stale ? findsOneWidget : findsNothing);
        if (stale) {
          expect(find.text('Out of date · Update'), findsOneWidget);
          await tester.tap(agentCardStatus);
          expect(refreshes, 1);
        }
      },
    );
  }

  testWidgets('a stale report counts down to its next update slot on Update '
      'now in the menu', (tester) async {
    final now = DateTime(2026, 10, 2, 10, 25);
    await withClock(Clock.fixed(now), () async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: ProjectAgentSummaryCard(
              projectId: 'project-1',
              record: makeTestProjectRecord(aiSummary: 'Launch is on track.'),
              identity: makeIdentity(),
              hasProjectAgent: true,
              isMutating: false,
              onRefresh: () {},
            ),
          ),
          overrides: [
            agentReportProvider.overrideWith(
              (ref, id) async => makeTestReport(agentId: id),
            ),
            agentIdentityProvider.overrideWith((ref, id) async => null),
            agentStateProvider.overrideWith(
              (ref, id) async => makeTestState(agentId: id).copyWith(
                reportStaleAt: DateTime(2026, 10, 2, 10),
                reportFreshAt: DateTime(2026, 10, 2, 9),
              ),
            ),
            projectNextUpdateProvider.overrideWith(
              (ref, id) async => DateTime(2026, 10, 2, 11),
            ),
            agentIsRunningProvider.overrideWith(
              (ref, id) => Stream.value(false),
            ),
            taskAgentResolvedSetupProvider.overrideWith(
              (ref, id) async => ResolvedAgentSetup(
                status: AgentSetupResolutionStatus.resolved,
                profile: ResolvedProfile(
                  thinkingModelId: testAiModel().providerModelId,
                  thinkingProvider: testInferenceProvider(),
                  thinkingModel: testAiModel(),
                ),
              ),
            ),
            templateForAgentProvider.overrideWith((ref, id) async => null),
          ],
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.text('Out of date · Update'), findsOneWidget);
      await openAgentCardMenu(tester);
      expect(
        find.descendant(
          of: agentCardMenuRow('update'),
          matching: find.text('in 35:00'),
        ),
        findsOneWidget,
      );
    });
  });

  testWidgets(
    'a report with no separate summary still counts as content',
    (tester) async {
      // `hasReportContent` reads the summary first and the report body
      // second; a project whose agent wrote only a body must still be able
      // to say that body is out of date.
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: ProjectAgentSummaryCard(
              projectId: 'project-1',
              record: makeTestProjectRecord(
                aiSummary: '',
                reportContent: 'Launch is on track.',
              ),
              identity: makeIdentity(),
              hasProjectAgent: true,
              isMutating: false,
              onRefresh: () {},
            ),
          ),
          overrides: [
            agentReportProvider.overrideWith(
              (ref, id) async => makeTestReport(agentId: id),
            ),
            agentIdentityProvider.overrideWith((ref, id) async => null),
            agentStateProvider.overrideWith(
              (ref, id) async => makeTestState(agentId: id).copyWith(
                reportStaleAt: DateTime(2026, 9, 4, 12),
                reportFreshAt: DateTime(2026, 9, 4, 11),
              ),
            ),
            agentIsRunningProvider.overrideWith(
              (ref, id) => Stream.value(false),
            ),
            taskAgentResolvedSetupProvider.overrideWith(
              (ref, id) async => ResolvedAgentSetup(
                status: AgentSetupResolutionStatus.resolved,
                profile: ResolvedProfile(
                  thinkingModelId: testAiModel().providerModelId,
                  thinkingProvider: testInferenceProvider(),
                  thinkingModel: testAiModel(),
                ),
              ),
            ),
            templateForAgentProvider.overrideWith((ref, id) async => null),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Out of date · Update'), findsOneWidget);
    },
  );

  testWidgets("offers chat in the card's menu, as a task card does", (
    tester,
  ) async {
    final record = makeTestProjectRecord(
      aiSummary: 'Review the feeder task before launch.',
    );
    const scope = QueryScope(
      kind: QueryScopeKind.project,
      id: 'project-1',
    );

    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: ProjectAgentSummaryCard(
            projectId: 'project-1',
            record: record,
            identity: null,
            hasProjectAgent: true,
            isMutating: false,
          ),
        ),
        overrides: [queryChatEnabledProvider.overrideWithValue(true)],
      ),
    );
    await tester.pump();

    expect(find.byType(QueryAskButton), findsNothing);
    await openAgentCardMenu(tester);
    await tester.tap(find.text('Ask about this project'));
    await tester.pump(const Duration(milliseconds: 300));
    final context = tester.element(find.byType(ProjectAgentSummaryCard));
    expect(
      ProviderScope.containerOf(context).read(queryPaneOpenProvider(scope)),
      isTrue,
    );
  });

  testWidgets('keeps chat beside the assignment row before an agent exists', (
    tester,
  ) async {
    const scope = QueryScope(
      kind: QueryScopeKind.project,
      id: 'project-1',
    );
    Future<void> pumpCard({required bool chatEnabled}) async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: ProjectAgentSummaryCard(
              projectId: 'project-1',
              record: makeTestProjectRecord(),
              identity: null,
              hasProjectAgent: false,
              isMutating: false,
              onAssignAgent: () async {},
            ),
          ),
          overrides: [
            queryChatEnabledProvider.overrideWithValue(chatEnabled),
          ],
        ),
      );
      await tester.pump();
    }

    await pumpCard(chatEnabled: false);
    expect(find.byType(QueryAskButton), findsNothing);

    await pumpCard(chatEnabled: true);
    final context = tester.element(find.byType(ProjectAgentSummaryCard));
    expect(
      find.text(context.messages.taskFirstRunAssignAgent),
      findsOneWidget,
    );
    final disc = tester.getRect(find.byType(DsAiDiscButton));
    final assign = tester.getRect(
      find.text(context.messages.taskFirstRunAssignAgent),
    );
    expect(disc.left, greaterThan(assign.right));

    await tester.tap(find.byType(DsAiDiscButton));
    await tester.pump();
    expect(
      ProviderScope.containerOf(context).read(queryPaneOpenProvider(scope)),
      isTrue,
    );
  });

  testWidgets('keeps the task-style assignment row single-flight', (
    tester,
  ) async {
    var requests = 0;
    final completion = Completer<void>();

    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: ProjectAgentSummaryCard(
            projectId: 'project-1',
            record: makeTestProjectRecord(),
            identity: null,
            hasProjectAgent: false,
            isMutating: false,
            onAssignAgent: () {
              requests++;
              return completion.future;
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Assign an agent'));
    await tester.pump();
    await tester.tap(find.text('Assign an agent'));

    expect(requests, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completion.complete();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  group('the brief', () {
    final now = DateTime(2026, 4, 2, 9, 30);

    Task blockedTask(String title) {
      final task = makeTestTask(id: 'blocked-$title', title: title);
      return task.copyWith(
        data: task.data.copyWith(
          status: TaskStatus.blocked(
            id: 'blocked-status-$title',
            createdAt: DateTime(2026, 4),
            utcOffset: 0,
            reason: 'Waiting on telemetry',
          ),
        ),
      );
    }

    Future<void> pumpBrief(
      WidgetTester tester,
      ProjectRecord record, {
      VoidCallback? onViewBlocker,
      bool isMutating = false,
    }) async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: ProjectAgentSummaryCard(
              projectId: 'project-1',
              record: record,
              identity: null,
              hasProjectAgent: true,
              isMutating: isMutating,
              onViewBlocker: onViewBlocker,
            ),
          ),
          overrides: [projectDetailNowProvider.overrideWithValue(() => now)],
        ),
      );
      await tester.pump();
    }

    testWidgets("the verdict stands on the card's edge, and the report's age "
        'waits in the menu', (tester) async {
      await pumpBrief(
        tester,
        makeTestProjectRecord(
          healthMetrics: makeTestProjectHealthMetrics(
            band: ProjectHealthBand.blocked,
          ),
          reportUpdatedAt: DateTime(2026, 4, 2, 7, 30),
        ),
      );

      final pill = find.byKey(const ValueKey('project-brief-health'));
      expect(
        find.descendant(of: pill, matching: find.text('Blocked')),
        findsOneWidget,
      );
      expect(
        tester.getRect(pill).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(TldrBody)).top),
      );
      expect(find.textContaining('ago'), findsNothing);
    });

    testWidgets('without a verdict the card says so and shows no pill', (
      tester,
    ) async {
      await pumpBrief(
        tester,
        makeTestProjectRecord(hasReportTimestamp: false),
      );

      expect(find.byType(AgentCardTagPill), findsNothing);
      final context = tester.element(find.byType(ProjectAgentSummaryCard));
      expect(
        find.text(context.messages.projectHealthEmptyTitle),
        findsOneWidget,
      );
    });

    testWidgets('the health reasoning waits behind Read more', (tester) async {
      await pumpBrief(
        tester,
        makeTestProjectRecord(
          aiSummary: 'Launch is on track.',
          healthMetrics: makeTestProjectHealthMetrics(
            rationale: 'Telemetry is stable.',
            confidence: 0.91,
          ),
        ),
      );

      expect(find.textContaining('Launch is on track.'), findsOneWidget);
      expect(find.text('Telemetry is stable.'), findsNothing);
      expect(find.textContaining('91%'), findsNothing);

      await tester.tap(find.text('Read more'));
      await tester.pump();

      expect(find.text('Telemetry is stable.'), findsOneWidget);
      expect(find.text('Project health · 91% confidence'), findsOneWidget);
    });

    testWidgets('without a report the rationale is the headline and is not '
        'repeated behind the disclosure', (tester) async {
      await pumpBrief(
        tester,
        makeTestProjectRecord(
          aiSummary: '',
          reportContent: '',
          healthMetrics: makeTestProjectHealthMetrics(
            rationale: 'Telemetry is stable.',
            confidence: 0.5,
          ),
        ),
      );

      expect(find.textContaining('Telemetry is stable.'), findsOneWidget);
      await tester.tap(find.text('Read more'));
      await tester.pump();
      expect(find.textContaining('Telemetry is stable.'), findsOneWidget);
      expect(find.text('Project health · 50% confidence'), findsOneWidget);
    });

    testWidgets('a verdict with nothing to explain offers no Read more', (
      tester,
    ) async {
      await pumpBrief(
        tester,
        makeTestProjectRecord(
          aiSummary: 'Launch is on track.',
          blockedTaskCount: 0,
          healthMetrics: makeTestProjectHealthMetrics(rationale: '  '),
        ),
      );

      expect(find.textContaining('Launch is on track.'), findsOneWidget);
      expect(find.text('Read more'), findsNothing);
      expect(find.byIcon(LottiIcons.warning), findsNothing);
    });

    testWidgets('a blocked task is a chip that names it and opens it', (
      tester,
    ) async {
      var opened = 0;
      await pumpBrief(
        tester,
        makeTestProjectRecord(
          blockedTaskCount: 3,
          highlightedTaskSummaries: [
            makeTestTaskSummary(task: makeTestTask(id: 'open-task')),
            makeTestTaskSummary(task: blockedTask('Recalibrate the feeder')),
          ],
        ),
        onViewBlocker: () => opened++,
      );

      final chip = find.textContaining('Recalibrate the feeder');
      expect(
        tester.widget<Text>(chip).textSpan!.toPlainText(),
        'Blocked: Recalibrate the feeder +2 more',
      );
      expect(find.byIcon(LottiIcons.chevronRight), findsOneWidget);
      await tester.tap(chip);
      expect(opened, 1);
    });

    testWidgets('a single blocked task names no others, and the chip is '
        'inert while the page mutates', (tester) async {
      var opened = 0;
      await pumpBrief(
        tester,
        makeTestProjectRecord(
          highlightedTaskSummaries: [
            makeTestTaskSummary(task: blockedTask('Recalibrate the feeder')),
          ],
        ),
        onViewBlocker: () => opened++,
        isMutating: true,
      );

      final chip = find.textContaining('Recalibrate the feeder');
      expect(
        tester.widget<Text>(chip).textSpan!.toPlainText(),
        'Blocked: Recalibrate the feeder',
      );
      expect(find.byIcon(LottiIcons.chevronRight), findsNothing);
      await tester.tap(chip);
      expect(opened, 0);
    });

    testWidgets('a blocked task without a title falls back to the count', (
      tester,
    ) async {
      await pumpBrief(
        tester,
        makeTestProjectRecord(
          highlightedTaskSummaries: [
            makeTestTaskSummary(task: blockedTask(' ')),
          ],
        ),
      );

      expect(find.text('1 task blocked'), findsOneWidget);
      expect(find.textContaining('Blocked:'), findsNothing);
    });

    testWidgets("the chip wears the task list's blocked glyph", (
      tester,
    ) async {
      await pumpBrief(
        tester,
        makeTestProjectRecord(
          highlightedTaskSummaries: [
            makeTestTaskSummary(task: blockedTask('Recalibrate the feeder')),
          ],
        ),
      );

      final glyph = tester.widget<TaskShowcaseStatusGlyph>(
        find.byType(TaskShowcaseStatusGlyph),
      );
      expect(glyph.status, isA<TaskBlocked>());
      expect(find.byIcon(LottiIcons.warning), findsNothing);
    });

    testWidgets('without a blocked task to show the chip keeps a warning '
        'glyph', (tester) async {
      await pumpBrief(tester, makeTestProjectRecord());

      expect(find.text('1 task blocked'), findsOneWidget);
      expect(find.byType(TaskShowcaseStatusGlyph), findsNothing);
      expect(find.byIcon(LottiIcons.warning), findsOneWidget);
    });

    testWidgets('a health read arriving keeps the report where it is', (
      tester,
    ) async {
      await pumpBrief(
        tester,
        makeTestProjectRecord(aiSummary: 'Launch is on track.'),
      );
      final before = tester.element(find.byType(TldrBody));

      await pumpBrief(
        tester,
        makeTestProjectRecord(
          aiSummary: 'Launch is on track.',
          healthMetrics: makeTestProjectHealthMetrics(),
        ),
      );

      expect(
        identical(tester.element(find.byType(TldrBody)), before),
        isTrue,
        reason: 'Its element survives, so a selection in it does too.',
      );
    });

    test('"+N more" agrees in number in Czech and Italian', () async {
      final cs = await AppLocalizations.delegate.load(const Locale('cs'));
      final it = await AppLocalizations.delegate.load(const Locale('it'));
      expect(cs.projectBriefBlockedMore(1), '+1 další');
      expect(cs.projectBriefBlockedMore(3), '+3 další');
      expect(cs.projectBriefBlockedMore(5), '+5 dalších');
      expect(it.projectBriefBlockedMore(1), '+1 altra');
      expect(it.projectBriefBlockedMore(4), '+4 altre');
    });
  });
}
