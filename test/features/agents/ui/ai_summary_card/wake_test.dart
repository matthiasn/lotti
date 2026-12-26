import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/wake/wake_orchestrator.dart';
import 'package:lotti/features/agents/wake/wake_queue.dart';
import 'package:lotti/features/agents/wake/wake_runner.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../agent_card_test_utils.dart';
import '../../test_data/entity_factories.dart';
import '../../wake/wake_orchestrator_test_helpers.dart';
import 'test_bench.dart';

/// How current the summary is, and what the reader can do about it: a pill
/// on the card's edge while it is behind, its age in the menu otherwise. The
/// schedule, the automatic-updates switch and the model identity live in the
/// agent internals panel, covered by `agent_maintenance_section_test.dart`;
/// the pill's and the menu's own behaviour by the card shell's tests.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);

  Finder thinking() => find.descendant(
    of: agentCardStatus,
    matching: find.text('Thinking…'),
  );

  Finder outOfDate() => find.descendant(
    of: agentCardStatus,
    matching: find.text('Out of date · Update'),
  );

  Finder plainUpdate() => find.descendant(
    of: agentCardStatus,
    matching: find.text('Update'),
  );

  /// A report that has been overtaken by a task change.
  AgentStateEntity staleState() => makeTestState().copyWith(
    reportStaleAt: DateTime(2026, 5, 4, 12),
    reportFreshAt: DateTime(2026, 5, 4, 11),
  );

  group('AiSummaryCard – freshness', () {
    testWidgets('a current summary still offers Update on its edge; its age '
        'is in the menu', (tester) async {
      final taskAgentService = MockTaskAgentService();
      when(() => taskAgentService.triggerReanalysis(any())).thenAnswer((_) {});
      final writtenAt = DateTime(2026, 5, 4, 12);
      await withClock(
        Clock.fixed(writtenAt.add(const Duration(minutes: 20))),
        () async {
          final bench = AgentTestBench(
            report: makeTestReport(tldr: 'Tldr line.', createdAt: writtenAt),
            state: makeTestState(),
            taskAgentService: taskAgentService,
          );

          await tester.pumpWidget(bench.build());
          await tester.pumpAndSettle();

          expect(find.textContaining('Tldr line.'), findsOneWidget);
          expect(plainUpdate(), findsOneWidget);
          expect(outOfDate(), findsNothing);
          await tester.tap(agentCardStatus);
          verify(() => taskAgentService.triggerReanalysis(any())).called(1);
          expect(find.textContaining('ago'), findsNothing);
          // None of the settings that live in the internals panel.
          expect(find.text('Automatic updates'), findsNothing);
          expect(find.textContaining('Test Provider'), findsNothing);

          await openAgentCardMenu(tester);
          expect(find.text('Summary updated 20 min ago'), findsOneWidget);
          await tester.tap(agentCardMenuRow('update'));
          await tester.pumpAndSettle();
          verify(() => taskAgentService.triggerReanalysis(any())).called(1);
        },
      );
    });

    testWidgets('a stale summary says so, and updates on a tap', (
      tester,
    ) async {
      final taskAgentService = MockTaskAgentService();
      when(() => taskAgentService.triggerReanalysis(any())).thenAnswer((_) {});
      final bench = AgentTestBench(
        identity: makeTestIdentity().copyWith(
          config: const AgentConfig(automaticUpdatesEnabled: false),
        ),
        state: staleState(),
        taskAgentService: taskAgentService,
        report: makeTestReport(tldr: 'Old summary.'),
      );

      await tester.pumpWidget(bench.build());
      await tester.pumpAndSettle();

      expect(outOfDate(), findsOneWidget);

      await tester.tap(agentCardStatus);
      verify(() => taskAgentService.triggerReanalysis(any())).called(1);
    });

    testWidgets(
      'a change waiting out its countdown reads Out of date, until it is '
      'due',
      (tester) async {
        // A task change arms the throttle deadline without moving the stale
        // watermark, so before the fix the card stayed silent — looking
        // current — for the whole countdown. Once the deadline is behind
        // `now` (fired or cleared), the countdown alone claims nothing.
        final now = DateTime(2026, 5, 4, 12);
        for (final (deadline, behind) in [
          (now.add(const Duration(seconds: 90)), true),
          (now.subtract(const Duration(seconds: 1)), false),
        ]) {
          final taskAgentService = MockTaskAgentService();
          when(
            () => taskAgentService.triggerReanalysis(any()),
          ).thenAnswer((_) {});
          // A fresh tree per case: re-pumping the same host would keep the
          // row's State and its collapse animation from the previous case.
          await tester.pumpWidget(const SizedBox.shrink());
          await withClock(Clock.fixed(now), () async {
            final bench = AgentTestBench(
              identity: makeTestIdentity().copyWith(
                config: const AgentConfig(automaticUpdatesEnabled: true),
              ),
              state: makeTestState(
                nextWakeAt: deadline,
              ).copyWith(reportFreshAt: DateTime(2026, 5, 4, 11)),
              taskAgentService: taskAgentService,
              report: makeTestReport(tldr: 'Old summary.'),
            );

            await tester.pumpWidget(bench.build());
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 300));
          });

          expect(
            outOfDate(),
            behind ? findsOneWidget : findsNothing,
            reason: 'behind=$behind',
          );
          if (behind) {
            // The reader can act on it straight away instead of waiting.
            await tester.tap(agentCardStatus);
            verify(() => taskAgentService.triggerReanalysis(any())).called(1);
          }
        }
      },
    );

    testWidgets('a card with no report offers only the trigger', (
      tester,
    ) async {
      // Nothing on screen is out of date, so there is no state to report —
      // but the trigger is how the first summary gets written.
      final bench = AgentTestBench(
        identity: makeTestIdentity().copyWith(
          config: const AgentConfig(automaticUpdatesEnabled: false),
        ),
        state: makeTestState().copyWith(
          reportStaleAt: DateTime(2026, 5, 4, 12),
        ),
      );

      await tester.pumpWidget(bench.build());
      await tester.pumpAndSettle();

      expect(outOfDate(), findsNothing);
      expect(
        find.descendant(of: agentCardStatus, matching: find.text('Update')),
        findsOneWidget,
      );
    });

    testWidgets(
      'a running wake reads Thinking…, whichever way it was started, over the '
      'summary it is replacing',
      (tester) async {
        // Both ways a run starts: a scheduled wake firing, and Update now on
        // a report the card already had.
        for (final scheduled in [true, false]) {
          await withClock(Clock.fixed(DateTime(2026, 5, 4, 12)), () async {
            final bench = AgentTestBench(
              identity: makeTestIdentity().copyWith(
                config: AgentConfig(automaticUpdatesEnabled: scheduled),
              ),
              state: makeTestState(
                nextWakeAt: scheduled ? DateTime(2026, 5, 4, 12, 0, 30) : null,
              ).copyWith(reportFreshAt: DateTime(2026, 5, 4, 11)),
              isRunning: true,
              report: makeTestReport(tldr: 'Old summary.'),
            );

            await tester.pumpWidget(bench.build());
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 300));
          });

          final reason = 'scheduled=$scheduled';
          expect(thinking(), findsOneWidget, reason: reason);
          expect(
            find.textContaining('Old summary.'),
            findsOneWidget,
            reason: reason,
          );
          expect(find.textContaining('0:30'), findsNothing, reason: reason);
        }
      },
    );

    testWidgets('Thinking… lasts until the run has ended', (
      tester,
    ) async {
      final runningController = StreamController<bool>.broadcast();
      addTearDown(runningController.close);

      final bench = AgentTestBench(
        identity: makeTestIdentity().copyWith(
          config: const AgentConfig(automaticUpdatesEnabled: true),
        ),
        state: makeTestState().copyWith(
          reportFreshAt: DateTime(2026, 5, 4, 11),
        ),
        report: makeTestReport(tldr: 'Old summary.'),
        isRunningOverride: (ref, agentId) async* {
          yield false;
          yield* runningController.stream;
        },
      );

      await tester.pumpWidget(bench.build());
      await tester.pumpAndSettle();

      // Not stale, not running: current.
      expect(plainUpdate(), findsOneWidget);

      runningController.add(true);
      await tester.pump();
      await tester.pump();
      expect(thinking(), findsOneWidget);

      // The run ends with a state that is not stale: current again.
      runningController.add(false);
      await tester.pump();
      await tester.pump();
      expect(thinking(), findsNothing);
      expect(plainUpdate(), findsOneWidget);
    });

    testWidgets('a recording and an image added together both reach the '
        'summary without another tap', (tester) async {
      const taskId = AgentTestBench.taskId;
      final identity = makeTestIdentity();
      final agentId = identity.agentId;
      var state = makeTestState(agentId: agentId);
      var summary = 'Old summary.';

      final repository = MockAgentRepository();
      stubWakeRepositoryDefaults(repository);
      when(
        () => repository.getAgentState(agentId),
      ).thenAnswer((_) async => state);
      when(() => repository.upsertEntity(any())).thenAnswer((call) async {
        state = call.positionalArguments.single as AgentStateEntity;
      });

      final notifications = UpdateNotifications();
      void refreshCard(String agentId) =>
          notifications.notifyUiOnly({agentId, agentNotification});
      final runner = WakeRunner();
      addTearDown(runner.dispose);
      final firstRun = Completer<void>();
      var runs = 0;
      final orchestrator =
          WakeOrchestrator(
            domainLogger: MockDomainLogger(),
            repository: repository,
            queue: WakeQueue(),
            runner: runner,
            onPersistedStateChanged: refreshCard,
            wakeExecutor: (agentId, runKey, triggers, threadId) async {
              runs++;
              if (runs == 1) await firstRun.future;
              summary = runs == 1
                  ? 'Heard the recording.'
                  : 'Saw the photo too.';
              refreshCard(agentId);
              return {taskId: const VectorClock({})};
            },
          )..addSubscription(
            makeSub(
              agentId: agentId,
              matchEntityIds: {taskId},
              deferPropagatedMatches: false,
            ),
          );
      // Not awaited: closing a stream does not complete on the fake clock.
      addTearDown(() {
        unawaited(orchestrator.dispose());
        unawaited(notifications.dispose());
      });
      unawaited(orchestrator.start(notifications.localUpdateStream));

      T live<T>(Ref ref, String agentId, T value) {
        ref.watch(agentUpdateStreamProvider(agentId));
        return value;
      }

      await tester.pumpWidget(
        AgentTestBench(
          identity: identity,
          stateOverride: (ref, id) => live(ref, id, state),
          reportOverride: (ref, id) =>
              live(ref, id, makeTestReport(agentId: id, tldr: summary)),
          isRunningOverride: agentIsRunning,
          extraOverrides: [
            updateNotificationsProvider.overrideWithValue(notifications),
            wakeRunnerProvider.overrideWithValue(runner),
          ],
        ).build(),
      );
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('Old summary.'), findsOneWidget);

      // The transcript is ready first and starts a run; the image's analysis
      // lands while that run is writing to the task.
      orchestrator.requestContentWake(
        agentId: agentId,
        reason: WakeReason.transcriptionComplete.name,
        triggerTokens: {taskId, 'audio-1'},
      );
      await tester.pump();
      await tester.pump();
      expect(thinking(), findsOneWidget);
      notifications.notify({
        taskId,
        propagatedNotification(taskId),
        imageAnalysisNotification(taskId),
      });
      await tester.pump(const Duration(milliseconds: 100));

      firstRun.complete();
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(runs, 2);
      expect(find.textContaining('Saw the photo too.'), findsOneWidget);
      expect(plainUpdate(), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      // The safety-net timer has to be gone before the test body ends.
      unawaited(orchestrator.stop());
      await tester.pump();
    });

    testWidgets('without a setup a current card keeps its Update, disabled', (
      tester,
    ) async {
      final taskAgentService = MockTaskAgentService();
      await tester.pumpWidget(
        AgentTestBench(
          taskAgentService: taskAgentService,
          state: makeTestState(),
          resolvedSetup: const ResolvedAgentSetup(
            status: AgentSetupResolutionStatus.disabled,
          ),
          report: makeTestReport(tldr: 'Existing report.'),
        ).build(),
      );
      await tester.pumpAndSettle();

      expect(plainUpdate(), findsOneWidget);
      await tester.tap(agentCardStatus, warnIfMissed: false);
      verifyNever(() => taskAgentService.triggerReanalysis(any()));
    });

    testWidgets(
      'without a setup the card says it is behind but offers no update',
      (
        tester,
      ) async {
        final taskAgentService = MockTaskAgentService();
        final bench = AgentTestBench(
          taskAgentService: taskAgentService,
          state: staleState(),
          resolvedSetup: const ResolvedAgentSetup(
            status: AgentSetupResolutionStatus.disabled,
          ),
          report: makeTestReport(tldr: 'Existing report.'),
        );

        await tester.pumpWidget(bench.build());
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: agentCardStatus,
            matching: find.text('Out of date'),
          ),
          findsOneWidget,
        );
        await tester.tap(agentCardStatus, warnIfMissed: false);
        verifyNever(() => taskAgentService.triggerReanalysis(any()));
        // The explanation lives with the setup row, in the internals panel.
        expect(find.byIcon(LottiIcons.info), findsNothing);
      },
    );
  });

  group('AiSummaryCard – skip next update', () {
    final now = DateTime(2026, 5, 4, 12);
    Finder timeOnSkip() => find.descendant(
      of: agentCardMenuRow('skip'),
      matching: find.text('in 1:30'),
    );

    Future<void> skip(WidgetTester tester) async {
      await openAgentCardMenu(tester);
      expect(timeOnSkip(), findsOneWidget);
      await tester.tap(agentCardMenuRow('skip'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    /// A card whose summary is behind a change still waiting out its
    /// 90-second countdown.
    Future<void> pumpCounting(
      WidgetTester tester, {
      required MockTaskAgentService taskAgentService,
      MockDomainLogger? logger,
    }) async {
      final bench = AgentTestBench(
        identity: makeTestIdentity().copyWith(
          config: const AgentConfig(automaticUpdatesEnabled: true),
        ),
        state: makeTestState(
          nextWakeAt: now.add(const Duration(seconds: 90)),
        ).copyWith(reportFreshAt: DateTime(2026, 5, 4, 11)),
        taskAgentService: taskAgentService,
        report: makeTestReport(tldr: 'Old summary.'),
        extraOverrides: [
          if (logger != null) domainLoggerProvider.overrideWithValue(logger),
        ],
      );
      await tester.pumpWidget(bench.build());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets(
      'the menu offers to skip a scheduled update, which cancels just that '
      'run and keeps the summary out of date',
      (tester) async {
        final taskAgentService = MockTaskAgentService();
        when(
          () => taskAgentService.cancelScheduledWake(any()),
        ).thenAnswer((_) async {});

        await withClock(Clock.fixed(now), () async {
          await pumpCounting(tester, taskAgentService: taskAgentService);

          await skip(tester);

          // The offer leaves; the warning does not — the summary is still
          // behind.
          expect(outOfDate(), findsOneWidget);
          await openAgentCardMenu(tester);
          expect(agentCardMenuRow('skip'), findsNothing);
          expect(agentCardMenuRow('update'), findsOneWidget);
        });

        verify(
          () => taskAgentService.cancelScheduledWake(
            makeTestIdentity().agentId,
          ),
        ).called(1);
        verifyNever(() => taskAgentService.triggerReanalysis(any()));
      },
    );

    testWidgets(
      'a skip that failed is logged, toasted, and gives the offer back',
      (tester) async {
        final taskAgentService = MockTaskAgentService();
        final logger = MockDomainLogger();
        when(
          () => taskAgentService.cancelScheduledWake(any()),
        ).thenAnswer((_) async => throw StateError('cancel failed'));

        await withClock(Clock.fixed(now), () async {
          await pumpCounting(
            tester,
            taskAgentService: taskAgentService,
            logger: logger,
          );
          await skip(tester);

          // The wake is still scheduled, so the reader can try again.
          expect(find.text('Error'), findsOneWidget);
          await openAgentCardMenu(tester);
          expect(timeOnSkip(), findsOneWidget);
        });

        verify(
          () => logger.error(
            LogDomain.agentWorkflow,
            any(that: isA<StateError>()),
            stackTrace: any(named: 'stackTrace', that: isNotNull),
            subDomain: 'AiSummaryCard',
            message: 'Failed to cancel scheduled wake',
          ),
        ).called(1);
      },
    );

    testWidgets('a skip failing after the card is gone shows no toast', (
      tester,
    ) async {
      final taskAgentService = MockTaskAgentService();
      final pending = Completer<void>();
      when(
        () => taskAgentService.cancelScheduledWake(any()),
      ).thenAnswer((_) => pending.future);

      await withClock(Clock.fixed(now), () async {
        await pumpCounting(
          tester,
          taskAgentService: taskAgentService,
          logger: MockDomainLogger(),
        );
        await skip(tester);
      });
      await tester.pumpWidget(const SizedBox.shrink());

      pending.completeError(StateError('cancel failed'));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Error'), findsNothing);
    });
  });
}
