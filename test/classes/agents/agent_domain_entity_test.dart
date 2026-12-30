import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/agents/attention_negotiation.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/day_agent_plan_models.dart';
import 'package:lotti/classes/day_briefing_data.dart';
import 'package:lotti/classes/day_directive_models.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/classes/g_counter.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/classes/relationship_trigger_tokens.dart';
import 'package:lotti/classes/vector_clock.dart';

import '../../features/agents/test_data/soul_factories.dart';

void main() {
  final createdAt = DateTime(2026, 2, 20);
  final updatedAt = DateTime(2026, 2, 20, 12);
  const vectorClock = VectorClock({'host-a': 3, 'host-b': 1});

  AgentDomainEntity roundtrip(AgentDomainEntity original) {
    final json =
        jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>;
    return AgentDomainEntity.fromJson(json);
  }

  group('AgentDomainEntity serialization roundtrip', () {
    test(
      'query events preserve independent chat identity and delete choice',
      () {
        final original = AgentDomainEntity.queryChatEvent(
          id: 'delete-event',
          agentId: 'task-agent',
          chatId: 'feeder-chat',
          data: const QueryChatEventData.deleted(forget: true),
          createdAt: createdAt,
          vectorClock: vectorClock,
        );
        expect(roundtrip(original), original);
        expect(original.toJson()['runtimeType'], 'queryChatEvent');
      },
    );
    test('an evening plan keeps its day, its items and what they came to', () {
      final original = AgentDomainEntity.eveningPlan(
        id: 'evening_plan:dayplan-2026-05-26',
        agentId: 'daily_os_planner',
        dayId: 'dayplan-2026-05-26',
        data: EveningPlanData(
          planDate: DateTime(2026, 5, 26),
          sessionId: 'session-1',
          confirmedAt: createdAt,
          freeMinutes: 240,
          openerDone: true,
          items: const [
            EveningPlanItem(
              id: 'tax',
              title: 'Tax return',
              taskId: 'task-1',
              estimateMinutes: 60,
              startCue: 'After coffee',
              firstStep: 'Open the folder',
              outcome: EveningPlanItemOutcome.done,
            ),
          ],
          carryOvers: [
            EveningCarryOver(
              id: 'left',
              title: 'Old report',
              decision: EveningCarryOverDecision.move,
              movedTo: DateTime(2026, 5, 28),
            ),
          ],
        ),
        createdAt: createdAt,
        updatedAt: updatedAt,
        vectorClock: vectorClock,
      );

      expect(roundtrip(original), original);
      expect(original.toJson()['runtimeType'], 'eveningPlan');
    });

    test('the lines of a day keep their task and their day', () {
      final original = AgentDomainEntity.dayTaskNotes(
        id: 'day_task_notes:dayplan-2026-05-26',
        agentId: 'daily_os_planner',
        dayId: 'dayplan-2026-05-26',
        lines: const {'task-1': 'Patched the feeder.', 'task-2': ''},
        createdAt: createdAt,
        updatedAt: createdAt,
        vectorClock: const VectorClock({'node-1': 1}),
      );

      expect(roundtrip(original), original);
      expect(original.toJson()['runtimeType'], 'dayTaskNotes');
    });

    test('the briefing of a day keeps its words, lines and hours', () {
      final original = AgentDomainEntity.dayBriefing(
        id: 'day_briefing:dayplan-2026-05-26',
        agentId: 'daily_os_planner',
        dayId: 'dayplan-2026-05-26',
        data: const DayBriefingData(
          lead: 'The feeder comes first.',
          mayNamePrivate: true,
          taskLines: {'task-1': 'One screw is missing.'},
          goalLines: {'goal-1': 'There is room after lunch.'},
          goalsFrom: {'goal-1': 1200},
        ),
        createdAt: createdAt,
        updatedAt: createdAt,
        vectorClock: const VectorClock({'node-1': 1}),
      );

      expect(roundtrip(original), original);
      expect(original.toJson()['runtimeType'], 'dayBriefing');
    });

    group('AgentIdentityEntity (agent variant)', () {
      test('roundtrips all fields', () {
        final original = AgentDomainEntity.agent(
          id: 'entity-001',
          agentId: 'agent-001',
          kind: 'journalAssistant',
          displayName: 'Journal Assistant',
          lifecycle: AgentLifecycle.active,
          mode: AgentInteractionMode.autonomous,
          allowedCategoryIds: {'cat-001', 'cat-002'},
          currentStateId: 'state-001',
          config: const AgentConfig(),
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: vectorClock,
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        expect(roundtripped, isA<AgentIdentityEntity>());
      });

      test('roundtrips with optional deletedAt and destroyedAt set', () {
        final original = AgentDomainEntity.agent(
          id: 'entity-002',
          agentId: 'agent-002',
          kind: 'taskPlanner',
          displayName: 'Task Planner',
          lifecycle: AgentLifecycle.destroyed,
          mode: AgentInteractionMode.hybrid,
          allowedCategoryIds: {'cat-010'},
          currentStateId: 'state-002',
          config: const AgentConfig(),
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: null,
          deletedAt: DateTime(2026, 2, 20, 18),
          destroyedAt: DateTime(2026, 2, 20, 19),
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        final identity = roundtripped as AgentIdentityEntity;
        expect(identity.deletedAt, equals(DateTime(2026, 2, 20, 18)));
        expect(identity.destroyedAt, equals(DateTime(2026, 2, 20, 19)));
      });

      test('runtimeType discriminator key is "agent"', () {
        final entity = AgentDomainEntity.agent(
          id: 'entity-003',
          agentId: 'agent-003',
          kind: 'assistant',
          displayName: 'Assistant',
          lifecycle: AgentLifecycle.created,
          mode: AgentInteractionMode.interactive,
          allowedCategoryIds: const {},
          currentStateId: 'state-003',
          config: const AgentConfig(),
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: null,
        );

        final json = entity.toJson();
        expect(json['runtimeType'], equals('agent'));
      });
    });

    group('AgentStateEntity (agentState variant)', () {
      test('roundtrips all fields including optional timestamps', () {
        final original = AgentDomainEntity.agentState(
          id: 'state-001',
          agentId: 'agent-001',
          revision: 7,
          slots: const AgentSlots(activeTaskId: 'task-abc'),
          updatedAt: updatedAt,
          vectorClock: vectorClock,
          lastWakeAt: DateTime(2026, 2, 20, 8),
          nextWakeAt: DateTime(2026, 2, 20, 20),
          sleepUntil: DateTime(2026, 2, 20, 15),
          recentHeadMessageId: 'msg-head-001',
          latestSummaryMessageId: 'msg-summary-001',
          consecutiveFailureCount: 2,
          wakeCounter: const GCounter({'test-host': 14}),
          processedCounterByHost: {'host-a': 5, 'host-b': 9},
          toolCounterByKey: {'day_agent_set_next_wake:2026-02-20': 3},
          reportStaleAt: DateTime(2026, 2, 20, 9),
          reportFreshAt: DateTime(2026, 2, 20, 8, 30),
          lastWakeFailedAt: DateTime.utc(2026, 2, 20, 7, 45),
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        expect(roundtripped, isA<AgentStateEntity>());
        expect(
          (roundtripped as AgentStateEntity).lastWakeFailedAt,
          DateTime.utc(2026, 2, 20, 7, 45),
        );
      });

      test('roundtrips project agent slots', () {
        final original = AgentDomainEntity.agentState(
          id: 'state-proj-001',
          agentId: 'agent-proj-001',
          revision: 3,
          slots: AgentSlots(
            activeProjectId: 'project-abc',
            lastDailyWakeAt: DateTime(2026, 3, 15, 8),
            lastWeeklyReviewAt: DateTime(2026, 3, 10, 14),
            weeklyReviewCount: const GCounter({'test-host': 5}),
          ),
          updatedAt: updatedAt,
          vectorClock: vectorClock,
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        final state = roundtripped as AgentStateEntity;
        expect(state.slots.activeProjectId, equals('project-abc'));
        expect(
          state.slots.lastDailyWakeAt,
          equals(DateTime(2026, 3, 15, 8)),
        );
        expect(
          state.slots.lastWeeklyReviewAt,
          equals(DateTime(2026, 3, 10, 14)),
        );
        expect(state.slots.weeklyReviewCount.value, equals(5));
      });

      test('roundtrips day agent slots', () {
        final original = AgentDomainEntity.agentState(
          id: 'state-day-001',
          agentId: 'agent-day-001',
          revision: 2,
          slots: const AgentSlots(activeDayId: 'dayplan-2026-05-25'),
          updatedAt: updatedAt,
          vectorClock: vectorClock,
          scheduledWakeAt: DateTime(2026, 5, 25, 6, 30),
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        final state = roundtripped as AgentStateEntity;
        expect(state.slots.activeDayId, equals('dayplan-2026-05-25'));
        expect(state.scheduledWakeAt, equals(DateTime(2026, 5, 25, 6, 30)));
      });

      test('roundtrips with defaults for optional int/map fields', () {
        final original = AgentDomainEntity.agentState(
          id: 'state-002',
          agentId: 'agent-001',
          revision: 1,
          slots: const AgentSlots(),
          updatedAt: updatedAt,
          vectorClock: null,
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        final state = roundtripped as AgentStateEntity;
        expect(state.consecutiveFailureCount, equals(0));
        expect(state.wakeCounter.value, equals(0));
        expect(state.processedCounterByHost, isEmpty);
        expect(state.toolCounterByKey, isEmpty);
        expect(state.reportStaleAt, isNull);
        expect(state.reportFreshAt, isNull);
        expect(state.isReportStale, isFalse);
        expect(state.lastWakeFailedAt, isNull);
        expect(state.lastWakeFailed, isFalse);
      });

      test('the last wake failed when the failed watermark is the newer of '
          'the two outcome watermarks', () {
        final base = AgentDomainEntity.agentState(
          id: 'state-outcome',
          agentId: 'agent-001',
          slots: const AgentSlots(),
          updatedAt: updatedAt,
          vectorClock: null,
        ) as AgentStateEntity;
        final at = DateTime.utc(2026, 2, 20, 9);

        expect(base.copyWith(lastWakeAt: at).lastWakeFailed, isFalse);
        expect(base.copyWith(lastWakeFailedAt: at).lastWakeFailed, isTrue);
        expect(
          base
              .copyWith(
                lastWakeAt: at,
                lastWakeFailedAt: at.add(const Duration(seconds: 1)),
              )
              .lastWakeFailed,
          isTrue,
        );
        expect(
          base
              .copyWith(
                lastWakeAt: at.add(const Duration(seconds: 1)),
                lastWakeFailedAt: at,
              )
              .lastWakeFailed,
          isFalse,
        );
        // A row written before the watermark existed: a count alone never
        // decides it (it is last-writer-wins across devices).
        expect(
          base.copyWith(consecutiveFailureCount: 3).lastWakeFailed,
          isFalse,
        );
      });

      test('an unmet request stands while it is newer than the last clear, '
          'and a clear in the same instant clears it', () {
        final at = DateTime.utc(2026, 2, 20, 9);
        final later = at.add(const Duration(seconds: 1));
        bool standing({DateTime? raisedAt, DateTime? clearedAt}) =>
            (AgentDomainEntity.agentState(
              id: 'state-unmet',
              agentId: 'agent-001',
              slots: AgentSlots(
                unmetRequestAt: raisedAt,
                unmetRequestClearedAt: clearedAt,
              ),
              updatedAt: updatedAt,
              vectorClock: null,
            ) as AgentStateEntity).hasOpenUnmetRequest;

        expect(standing(), isFalse);
        // A clear with nothing ever flagged stands for nothing.
        expect(standing(clearedAt: at), isFalse);
        expect(standing(raisedAt: at), isTrue);
        expect(standing(raisedAt: later, clearedAt: at), isTrue);
        expect(standing(raisedAt: at, clearedAt: later), isFalse);
        expect(standing(raisedAt: at, clearedAt: at), isFalse);
      });

      test('the conservative read, for a reader that only shortens a '
          'deadline: the count decides while no failed wake has stamped the '
          'row, and never once one has', () {
        final base = AgentDomainEntity.agentState(
          id: 'state-outcome',
          agentId: 'agent-001',
          slots: const AgentSlots(),
          updatedAt: updatedAt,
          vectorClock: null,
        ) as AgentStateEntity;
        final at = DateTime.utc(2026, 2, 20, 9);

        expect(base.lastWakeMayHaveFailed, isFalse);
        expect(
          base.copyWith(consecutiveFailureCount: 3).lastWakeMayHaveFailed,
          isTrue,
        );
        expect(
          base
              .copyWith(lastWakeAt: at, consecutiveFailureCount: 1)
              .lastWakeMayHaveFailed,
          isTrue,
        );
        expect(
          base.copyWith(lastWakeFailedAt: at).lastWakeMayHaveFailed,
          isTrue,
        );
        // Stamped since the watermark existed: the watermarks decide, the
        // count does not — a newer completed wake clears it.
        expect(
          base
              .copyWith(
                lastWakeAt: at.add(const Duration(seconds: 1)),
                lastWakeFailedAt: at,
                consecutiveFailureCount: 3,
              )
              .lastWakeMayHaveFailed,
          isFalse,
        );
      });

      test(
        'derives freshness from monotonic change and refresh watermarks',
        () {
          final base = AgentDomainEntity.agentState(
            id: 'state-freshness',
            agentId: 'agent-001',
            slots: const AgentSlots(),
            updatedAt: updatedAt,
            vectorClock: null,
          ) as AgentStateEntity;
          final refresh = DateTime(2026, 2, 20, 9);

          expect(
            base.copyWith(reportStaleAt: refresh).isReportStale,
            isTrue,
          );
          expect(
            base
                .copyWith(
                  reportStaleAt: refresh.subtract(const Duration(seconds: 1)),
                  reportFreshAt: refresh,
                )
                .isReportStale,
            isFalse,
          );
          expect(
            base
                .copyWith(reportStaleAt: refresh, reportFreshAt: refresh)
                .isReportStale,
            isTrue,
          );
          expect(
            base
                .copyWith(
                  reportStaleAt: refresh.add(const Duration(seconds: 1)),
                  reportFreshAt: refresh,
                )
                .isReportStale,
            isTrue,
          );
        },
      );

      test(
        'a report is behind while a change waits out its throttle deadline',
        () {
          final base = AgentDomainEntity.agentState(
            id: 'state-behind',
            agentId: 'agent-001',
            slots: const AgentSlots(),
            updatedAt: updatedAt,
            vectorClock: null,
          ) as AgentStateEntity;
          final now = DateTime(2026, 2, 20, 9);
          final deadline = now.add(const Duration(seconds: 90));

          // Nothing queued, nothing stale: current.
          expect(base.isReportBehindAt(now), isFalse);
          // A queued change never touched the stale watermark, yet the
          // report is behind from the moment the countdown is armed.
          final pending = base.copyWith(nextWakeAt: deadline);
          expect(pending.isReportStale, isFalse);
          expect(pending.isReportBehindAt(now), isTrue);
          // Once the deadline has passed the wake has fired (or been
          // cleared); the countdown alone no longer claims staleness.
          expect(pending.isReportBehindAt(deadline), isFalse);
          expect(
            pending.isReportBehindAt(deadline.add(const Duration(seconds: 1))),
            isFalse,
          );
          // A stale watermark is behind regardless of any countdown.
          expect(
            base.copyWith(reportStaleAt: now).isReportBehindAt(now),
            isTrue,
          );
        },
      );

      test('runtimeType discriminator key is "agentState"', () {
        final entity = AgentDomainEntity.agentState(
          id: 'state-003',
          agentId: 'agent-001',
          slots: const AgentSlots(),
          updatedAt: updatedAt,
          vectorClock: null,
        );

        final json = entity.toJson();
        expect(json['runtimeType'], equals('agentState'));
      });
    });

    group('AgentMessageEntity (agentMessage variant)', () {
      test('roundtrips all fields', () {
        final original = AgentDomainEntity.agentMessage(
          id: 'msg-001',
          agentId: 'agent-001',
          threadId: 'thread-001',
          kind: AgentMessageKind.action,
          createdAt: createdAt,
          vectorClock: vectorClock,
          prevMessageId: 'msg-000',
          contentEntryId: 'entry-001',
          triggerSourceId: 'trigger-001',
          summaryStartMessageId: 'msg-start-001',
          summaryEndMessageId: 'msg-end-001',
          summaryDepth: 2,
          tokensApprox: 512,
          metadata: const AgentMessageMetadata(
            runKey: 'run-key-001',
            toolName: 'search_journal',
            operationId: 'op-001',
          ),
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        expect(roundtripped, isA<AgentMessageEntity>());
      });

      test('roundtrips with policy denied metadata', () {
        final original = AgentDomainEntity.agentMessage(
          id: 'msg-002',
          agentId: 'agent-001',
          threadId: 'thread-001',
          kind: AgentMessageKind.toolResult,
          createdAt: createdAt,
          vectorClock: null,
          metadata: const AgentMessageMetadata(
            policyDenied: true,
            denialReason: 'Access not permitted for category',
          ),
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        final msg = roundtripped as AgentMessageEntity;
        expect(msg.metadata.policyDenied, isTrue);
        expect(
          msg.metadata.denialReason,
          equals('Access not permitted for category'),
        );
      });

      test('roundtrips each AgentMessageKind variant', () {
        for (final kind in AgentMessageKind.values) {
          final original = AgentDomainEntity.agentMessage(
            id: 'msg-kind-${kind.name}',
            agentId: 'agent-001',
            threadId: 'thread-001',
            kind: kind,
            createdAt: createdAt,
            vectorClock: null,
            metadata: const AgentMessageMetadata(),
          );

          final roundtripped = roundtrip(original);

          expect(roundtripped, equals(original), reason: 'kind: $kind');
          expect((roundtripped as AgentMessageEntity).kind, equals(kind));
        }
      });

      test('runtimeType discriminator key is "agentMessage"', () {
        final entity = AgentDomainEntity.agentMessage(
          id: 'msg-003',
          agentId: 'agent-001',
          threadId: 'thread-001',
          kind: AgentMessageKind.user,
          createdAt: createdAt,
          vectorClock: null,
          metadata: const AgentMessageMetadata(),
        );

        final json = entity.toJson();
        expect(json['runtimeType'], equals('agentMessage'));
      });
    });

    group('AgentMessagePayloadEntity (agentMessagePayload variant)', () {
      test('roundtrips all fields with nested content map', () {
        final original = AgentDomainEntity.agentMessagePayload(
          id: 'payload-001',
          agentId: 'agent-001',
          createdAt: createdAt,
          vectorClock: vectorClock,
          content: {
            'role': 'assistant',
            'text': 'Here is my analysis.',
            'tokens': 128,
          },
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        expect(roundtripped, isA<AgentMessagePayloadEntity>());
      });

      test('roundtrips with default contentType', () {
        final original = AgentDomainEntity.agentMessagePayload(
          id: 'payload-002',
          agentId: 'agent-001',
          createdAt: createdAt,
          vectorClock: null,
          content: {'key': 'value'},
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        expect(
          (roundtripped as AgentMessagePayloadEntity).contentType,
          equals('application/json'),
        );
      });

      test('runtimeType discriminator key is "agentMessagePayload"', () {
        final entity = AgentDomainEntity.agentMessagePayload(
          id: 'payload-003',
          agentId: 'agent-001',
          createdAt: createdAt,
          vectorClock: null,
          content: {},
        );

        final json = entity.toJson();
        expect(json['runtimeType'], equals('agentMessagePayload'));
      });
    });

    group('AgentReportEntity (agentReport variant)', () {
      test('roundtrips all fields', () {
        final original = AgentDomainEntity.agentReport(
          id: 'report-001',
          agentId: 'agent-001',
          scope: 'weekly-summary',
          createdAt: createdAt,
          vectorClock: vectorClock,
          content: '# Weekly Summary\n\nCompleted 5 tasks this week.',
          tldr: 'Completed 5 tasks this week.',
          oneLiner: 'Stable week, cleanup and release next',
          confidence: 0.92,
          provenance: {'model': 'gemini-3.1-pro-preview', 'wakeId': 'wake-042'},
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        expect(roundtripped, isA<AgentReportEntity>());
        final report = roundtripped as AgentReportEntity;
        expect(report.tldr, 'Completed 5 tasks this week.');
        expect(report.oneLiner, 'Stable week, cleanup and release next');
      });

      test('roundtrips with null confidence and empty provenance', () {
        final original = AgentDomainEntity.agentReport(
          id: 'report-002',
          agentId: 'agent-001',
          scope: 'daily',
          createdAt: createdAt,
          vectorClock: null,
          content: 'Nothing to report.',
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        final report = roundtripped as AgentReportEntity;
        expect(report.confidence, isNull);
        expect(report.provenance, isEmpty);
      });

      test('roundtrips with default empty content', () {
        final original = AgentDomainEntity.agentReport(
          id: 'report-003',
          agentId: 'agent-001',
          scope: 'test',
          createdAt: createdAt,
          vectorClock: null,
        );

        final roundtripped = roundtrip(original);
        expect(roundtripped, equals(original));
        final report = roundtripped as AgentReportEntity;
        expect(report.content, isEmpty);
      });

      test('runtimeType discriminator key is "agentReport"', () {
        final entity = AgentDomainEntity.agentReport(
          id: 'report-004',
          agentId: 'agent-001',
          scope: 'test',
          createdAt: createdAt,
          vectorClock: null,
        );

        final json = entity.toJson();
        expect(json['runtimeType'], equals('agentReport'));
      });
    });

    group('AgentReportHeadEntity (agentReportHead variant)', () {
      test('roundtrips all fields', () {
        final original = AgentDomainEntity.agentReportHead(
          id: 'head-001',
          agentId: 'agent-001',
          scope: 'weekly-summary',
          reportId: 'report-001',
          updatedAt: updatedAt,
          vectorClock: vectorClock,
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        expect(roundtripped, isA<AgentReportHeadEntity>());
      });

      test('roundtrips with deletedAt set', () {
        final original = AgentDomainEntity.agentReportHead(
          id: 'head-002',
          agentId: 'agent-001',
          scope: 'daily',
          reportId: 'report-010',
          updatedAt: updatedAt,
          vectorClock: null,
          deletedAt: DateTime(2026, 2, 20, 23, 59),
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        expect(
          (roundtripped as AgentReportHeadEntity).deletedAt,
          equals(DateTime(2026, 2, 20, 23, 59)),
        );
      });

      test('runtimeType discriminator key is "agentReportHead"', () {
        final entity = AgentDomainEntity.agentReportHead(
          id: 'head-003',
          agentId: 'agent-001',
          scope: 'test',
          reportId: 'report-000',
          updatedAt: updatedAt,
          vectorClock: null,
        );

        final json = entity.toJson();
        expect(json['runtimeType'], equals('agentReportHead'));
      });
    });

    group('PlannerKnowledgeEntity (plannerKnowledge variant)', () {
      test('roundtrips all fields', () {
        final original = AgentDomainEntity.plannerKnowledge(
          id: 'pk-1',
          agentId: 'daily_os_planner',
          key: 'deep-work-earliest-start',
          hook: 'no deep work before 10',
          statementText: 'Never schedule deep work before 10:00.',
          source: KnowledgeSource.userStated,
          status: KnowledgeStatus.confirmed,
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: vectorClock,
          value: '10:00 local',
          scope: 'category:focus',
          supersedesId: 'pk-0',
          confirmedAt: updatedAt,
          reviewAfter: DateTime(2026, 7, 15),
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        expect(roundtripped, isA<PlannerKnowledgeEntity>());
      });

      test('defaults value/scope and tolerates absent optionals', () {
        final original = AgentDomainEntity.plannerKnowledge(
          id: 'pk-2',
          agentId: 'daily_os_planner',
          key: 'k',
          hook: 'h',
          statementText: 's',
          source: KnowledgeSource.agentInferred,
          status: KnowledgeStatus.proposed,
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: null,
        );

        final roundtripped = roundtrip(original) as PlannerKnowledgeEntity;

        expect(roundtripped.value, isEmpty);
        expect(roundtripped.scope, 'global');
        expect(roundtripped.supersedesId, isNull);
        expect(roundtripped.confirmedAt, isNull);
        expect(roundtripped.reviewAfter, isNull);
      });

      test('runtimeType discriminator key is "plannerKnowledge"', () {
        final json = AgentDomainEntity.plannerKnowledge(
          id: 'pk-3',
          agentId: 'daily_os_planner',
          key: 'k',
          hook: 'h',
          statementText: 's',
          source: KnowledgeSource.userStated,
          status: KnowledgeStatus.confirmed,
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: null,
        ).toJson();
        expect(json['runtimeType'], equals('plannerKnowledge'));
      });
    });

    group('ScheduledWakeEntity (scheduledWake variant)', () {
      test('roundtrips all fields', () {
        final original = AgentDomainEntity.scheduledWake(
          id: 'scheduled_wake:agent-001:day:dayplan-2026-05-25',
          agentId: 'agent-001',
          scheduledAt: DateTime(2026, 5, 25, 8, 30),
          status: ScheduledWakeStatus.pending,
          reason: 'scheduled',
          updatedAt: updatedAt,
          vectorClock: vectorClock,
          triggerTokens: const ['planning_day:dayplan-2026-05-25'],
          workspaceKey: 'day:dayplan-2026-05-25',
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        expect(roundtripped, isA<ScheduledWakeEntity>());
      });

      test('defaults triggerTokens to empty and tolerates null workspace', () {
        final original = AgentDomainEntity.scheduledWake(
          id: 'scheduled_wake:agent-001:global',
          agentId: 'agent-001',
          scheduledAt: DateTime(2026, 5, 25, 9),
          status: ScheduledWakeStatus.consumed,
          reason: 'scheduled',
          updatedAt: updatedAt,
          vectorClock: null,
          consumedAt: DateTime(2026, 5, 25, 9, 1),
        );

        final roundtripped = roundtrip(original) as ScheduledWakeEntity;

        expect(roundtripped.triggerTokens, isEmpty);
        expect(roundtripped.workspaceKey, isNull);
        expect(roundtripped.status, ScheduledWakeStatus.consumed);
        expect(roundtripped.consumedAt, DateTime(2026, 5, 25, 9, 1));
      });

      test('runtimeType discriminator key is "scheduledWake"', () {
        final json = AgentDomainEntity.scheduledWake(
          id: 'scheduled_wake:agent-001:global',
          agentId: 'agent-001',
          scheduledAt: DateTime(2026, 5, 25, 9),
          status: ScheduledWakeStatus.pending,
          reason: 'scheduled',
          updatedAt: updatedAt,
          vectorClock: null,
        ).toJson();
        expect(json['runtimeType'], equals('scheduledWake'));
      });
    });

    group('Daily OS capture variants', () {
      test('CaptureEntity roundtrips all fields incl. parse completion', () {
        final parseCompletedAt = DateTime(2026, 5, 25, 8, 31);
        final original = AgentDomainEntity.capture(
          id: 'capture-001',
          agentId: 'day-agent-001',
          transcript: 'Prep demo and buy milk',
          capturedAt: DateTime(2026, 5, 25, 8, 30),
          createdAt: createdAt,
          vectorClock: vectorClock,
          dayId: 'dayplan-2026-05-25',
          audioRef: 'audio-001',
          parseCompletedAt: parseCompletedAt,
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        expect(roundtripped, isA<CaptureEntity>());
        expect((roundtripped as CaptureEntity).dayId, 'dayplan-2026-05-25');
        expect(roundtripped.parseCompletedAt, parseCompletedAt);
        expect(roundtripped.toJson()['runtimeType'], equals('capture'));
      });

      test('CaptureEntity from an older peer (no dayId) deserializes', () {
        // A capture synced from a build predating ADR 0022 carries no dayId;
        // the defaulted field must not throw on fromJson.
        final legacyJson = {
          'runtimeType': 'capture',
          'id': 'capture-legacy',
          'agentId': 'day-agent-001',
          'transcript': 'old capture',
          'capturedAt': DateTime(2026, 5, 25, 8, 30).toIso8601String(),
          'createdAt': createdAt.toIso8601String(),
          'vectorClock': null,
        };

        final decoded = AgentDomainEntity.fromJson(legacyJson) as CaptureEntity;

        expect(decoded.dayId, isEmpty);
        expect(decoded.parseCompletedAt, isNull);
        expect(decoded.transcript, 'old capture');
      });

      test('ParsedItemEntity roundtrips optional reconcile fields', () {
        final original = AgentDomainEntity.parsedItem(
          id: 'parsed-001',
          agentId: 'day-agent-001',
          captureId: 'capture-001',
          kind: ParsedItemKind.update,
          title: 'Prep demo',
          categoryId: 'work',
          confidence: ParsedItemConfidence.medium,
          confidenceScore: 0.62,
          createdAt: createdAt,
          vectorClock: vectorClock,
          lowConfidence: true,
          spokenPhrase: 'demo prep',
          matchedTaskId: 'task-001',
          estimateMinutes: 45,
          timeAnchor: 'today afternoon',
          proposedUpdate: 'Move later',
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        final item = roundtripped as ParsedItemEntity;
        expect(item.lowConfidence, isTrue);
        expect(item.confidenceScore, 0.62);
        expect(item.toJson()['runtimeType'], equals('parsedItem'));
      });

      test('DayPlanEntity roundtrips drafted plan fields', () {
        final original = AgentDomainEntity.dayPlan(
          id: 'day_agent_plan:dayplan-2026-05-25',
          agentId: 'day-agent-001',
          dayId: 'dayplan-2026-05-25',
          captureId: 'capture-001',
          planDate: DateTime(2026, 5, 25),
          data: DayPlanData(
            planDate: DateTime(2026, 5, 25),
            status: const DayPlanStatus.draft(),
            dayLabel: 'Focused workday',
            plannedBlocks: [
              PlannedBlock(
                id: 'block-001',
                categoryId: 'work',
                startTime: DateTime(2026, 5, 25, 9),
                endTime: DateTime(2026, 5, 25, 10, 30),
                taskId: 'task-001',
                title: 'Prep demo',
                reason: 'High-energy focus window.',
              ),
            ],
            pinnedTasks: const [
              PinnedTaskRef(taskId: 'task-001', categoryId: 'work'),
            ],
          ),
          energyBands: [
            DayAgentEnergyBand(
              start: DateTime(2026, 5, 25, 9),
              end: DateTime(2026, 5, 25, 12),
              level: DayAgentEnergyLevel.high,
              label: 'HIGH ENERGY',
            ),
          ],
          capacityMinutes: 360,
          scheduledMinutes: 90,
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: vectorClock,
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        final plan = roundtripped as DayPlanEntity;
        expect(plan.toJson()['runtimeType'], equals('dayPlan'));
        expect(plan.data.plannedBlocks.single.reason, isNotEmpty);
        expect(plan.energyBands.single.level, DayAgentEnergyLevel.high);
      });

      test('DayDirectiveEntity roundtrips the full distilled ledger', () {
        final original = AgentDomainEntity.dayDirective(
          id: 'day_directive:dayplan-2026-05-25',
          agentId: 'daily_os_planner',
          dayId: 'dayplan-2026-05-25',
          planDate: DateTime(2026, 5, 25),
          directiveRevisionId: 'rev-abc',
          issuedAt: DateTime(2026, 5, 25, 6),
          commitments: [
            DayDirectiveCommitment(
              id: 'award-001',
              source: DayCommitmentSource.attentionAward,
              title: 'Ship the release notes',
              windowStart: DateTime(2026, 5, 25, 9),
              windowEnd: DateTime(2026, 5, 25, 11),
              minutes: 90,
              evidenceRefs: const ['attention-award-001'],
            ),
            const DayDirectiveCommitment(
              id: 'agreement-001',
              source: DayCommitmentSource.standingAgreement,
              title: 'Gym session',
              minutes: 60,
            ),
          ],
          capacityBudget: DayCapacityBudget(
            availableMinutes: 420,
            alreadyScheduledMinutes: 60,
            energyBands: [
              DayAgentEnergyBand(
                start: DateTime(2026, 5, 25, 9),
                end: DateTime(2026, 5, 25, 12),
                level: DayAgentEnergyLevel.high,
                label: 'HIGH ENERGY',
              ),
            ],
          ),
          carryOver: const [
            DayCarryOverItem(
              title: 'Expense report',
              reason: 'Dropped yesterday for a client emergency.',
              taskId: 'task-042',
            ),
          ],
          constraints: const ['Protect 12:00-13:00 for lunch.'],
          attentionNotes: const [
            "Thursday already carries this week's third big commitment.",
          ],
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: vectorClock,
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        final directive = roundtripped as DayDirectiveEntity;
        expect(directive.toJson()['runtimeType'], equals('dayDirective'));
        expect(
          directive.commitments.first.source,
          DayCommitmentSource.attentionAward,
        );
        expect(directive.commitments[1].windowStart, isNull);
        expect(directive.capacityBudget!.availableMinutes, 420);
        expect(directive.carryOver.single.taskId, 'task-042');
      });

      test('DayDirectiveEntity roundtrips with all optional fields empty', () {
        final original = AgentDomainEntity.dayDirective(
          id: 'day_directive:dayplan-2026-05-26',
          agentId: 'daily_os_planner',
          dayId: 'dayplan-2026-05-26',
          planDate: DateTime(2026, 5, 26),
          directiveRevisionId: 'rev-min',
          issuedAt: DateTime(2026, 5, 26, 6),
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: null,
        );

        final roundtripped = roundtrip(original) as DayDirectiveEntity;

        expect(roundtripped, equals(original));
        expect(roundtripped.commitments, isEmpty);
        expect(roundtripped.capacityBudget, isNull);
        expect(roundtripped.carryOver, isEmpty);
        expect(roundtripped.constraints, isEmpty);
        expect(roundtripped.attentionNotes, isEmpty);
      });

      test('DayStatusEventEntity roundtrips typed status and reasons', () {
        final original = AgentDomainEntity.dayStatusEvent(
          id: 'day_status:dayplan-2026-05-25:event-1',
          agentId: 'day_agent:dayplan-2026-05-25',
          dayId: 'dayplan-2026-05-25',
          status: DayStatusKind.attentionNeeded,
          reasons: const [
            DayStatusReason.overCommitted,
            DayStatusReason.directiveUnsatisfiable,
          ],
          note:
              'Two directive commitments no longer fit after the 14:00 '
              'meeting landed.',
          raisedAt: DateTime(2026, 5, 25, 14, 30),
          createdAt: createdAt,
          vectorClock: vectorClock,
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        final event = roundtripped as DayStatusEventEntity;
        expect(event.toJson()['runtimeType'], equals('dayStatusEvent'));
        expect(event.status, DayStatusKind.attentionNeeded);
        expect(event.reasons, hasLength(2));
      });

      test('WeekRollupEntity roundtrips minute maps and day count', () {
        final original = AgentDomainEntity.weekRollup(
          id: 'week_rollup:2026-05-18',
          agentId: 'daily_os_planner',
          weekStart: DateTime(2026, 5, 18),
          plannedMinutesByCategory: const {'': 60, 'cat-work': 480},
          recordedMinutesByCategory: const {'cat-health': 45, 'cat-work': 310},
          daysWithPlans: 5,
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: vectorClock,
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        final rollup = roundtripped as WeekRollupEntity;
        expect(rollup.toJson()['runtimeType'], equals('weekRollup'));
        expect(
          rollup.plannedMinutesByCategory,
          equals(const {'': 60, 'cat-work': 480}),
          reason: 'The empty-string uncategorized key must survive JSON.',
        );
        expect(rollup.recordedMinutesByCategory['cat-work'], 310);
        expect(rollup.daysWithPlans, 5);
      });

      test('WeekRollupEntity defaults are empty maps and zero days', () {
        final original = AgentDomainEntity.weekRollup(
          id: 'week_rollup:2026-05-11',
          agentId: 'daily_os_planner',
          weekStart: DateTime(2026, 5, 11),
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: null,
        );

        final roundtripped = roundtrip(original) as WeekRollupEntity;

        expect(roundtripped, equals(original));
        expect(roundtripped.plannedMinutesByCategory, isEmpty);
        expect(roundtripped.recordedMinutesByCategory, isEmpty);
        expect(roundtripped.daysWithPlans, 0);
      });

      test('the repair recognizes the v2 register generation too', () {
        // v2 rows always carry weekStart, so they never reach the repair —
        // but a generation the pattern did not know would be rejected as a
        // poison payload rather than repaired, which is the worse failure.
        final original = AgentDomainEntity.weekRollup(
          id: 'week_rollup_v2:2026-05-18',
          agentId: 'daily_os_planner',
          weekStart: DateTime.utc(2026, 5, 18),
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: vectorClock,
        );
        final legacyJson =
            jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>
              ..remove('weekStart');

        expect(AgentDomainEntity.fromJson(legacyJson), equals(original));
      });

      test('WeekRollupEntity repairs a missing weekStart from its id', () {
        final original = AgentDomainEntity.weekRollup(
          id: 'week_rollup:2026-05-18',
          agentId: 'daily_os_planner',
          // UTC-typed: the id is a zone-free calendar key, so resolving it in
          // the reader's zone would make the repaired value reader-relative —
          // the divergence week rollups are canonical to avoid.
          weekStart: DateTime.utc(2026, 5, 18),
          plannedMinutesByCategory: const {'cat-work': 480},
          recordedMinutesByCategory: const {'cat-work': 310},
          daysWithPlans: 5,
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: vectorClock,
        );
        final legacyJson =
            jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>
              ..remove('weekStart');

        final decoded = AgentDomainEntity.fromJson(legacyJson);

        expect(decoded, equals(original));
        expect(legacyJson, isNot(contains('weekStart')));
      });

      test(
        'WeekRollupEntity rejects a missing weekStart with an invalid id',
        () {
          final original = AgentDomainEntity.weekRollup(
            id: 'week_rollup:2026-05-18',
            agentId: 'daily_os_planner',
            weekStart: DateTime(2026, 5, 18),
            createdAt: createdAt,
            updatedAt: updatedAt,
            vectorClock: vectorClock,
          );
          final legacyJson =
              jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>
                ..remove('weekStart')
                ..['id'] =
                    'week_rollup:not-a-date:'
                    '${List.filled(100, 'private-data').join()}';

          expect(
            () => AgentDomainEntity.fromJson(legacyJson),
            throwsA(
              isA<FormatException>()
                  .having(
                    (error) => error.message,
                    'message',
                    'Legacy weekRollup is missing weekStart and its id is not '
                        'a canonical Monday',
                  )
                  .having(
                    (error) => error.toString().length,
                    'bounded diagnostic length',
                    lessThan(150),
                  ),
            ),
          );
        },
      );

      test('AttentionRequestEntity roundtrips bounded bid fields', () {
        final original = AgentDomainEntity.attentionRequest(
          id: 'attention-request-001',
          agentId: 'task-agent-001',
          kind: AttentionRequestKind.task,
          title: 'Prep demo',
          categoryId: 'work',
          requestedMinutes: 45,
          impact: 4,
          urgency: 5,
          energyFit: AttentionEnergyFit.high,
          evidenceRefs: const [
            AttentionEvidenceRef(
              kind: AttentionEvidenceKind.task,
              id: 'task-001',
              label: 'Demo task',
            ),
          ],
          scopeKind: AttentionClaimScopeKind.dateRange,
          rangeStart: DateTime(2026, 5, 25),
          rangeEnd: DateTime(2026, 5, 26),
          earliestStart: DateTime(2026, 5, 25, 9),
          latestEnd: DateTime(2026, 5, 25, 12),
          deadline: DateTime(2026, 5, 25, 11),
          nextReviewAt: DateTime(2026, 5, 24, 18),
          targetId: 'task-001',
          targetKind: 'task',
          rationale: 'Deadline-bound preparation.',
          createdAt: createdAt,
          vectorClock: vectorClock,
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        final request = roundtripped as AttentionRequestEntity;
        expect(request.toJson()['runtimeType'], equals('attentionRequest'));
        expect(request.scopeKind, equals(AttentionClaimScopeKind.dateRange));
        expect(request.status, equals(AttentionRequestStatus.pending));
        expect(request.rangeStart, equals(DateTime(2026, 5, 25)));
        expect(request.rangeEnd, equals(DateTime(2026, 5, 26)));
        expect(request.nextReviewAt, equals(DateTime(2026, 5, 24, 18)));
        expect(request.evidenceRefs.single.kind, AttentionEvidenceKind.task);
      });

      test('AttentionClaimDispositionEntity roundtrips lifecycle fields', () {
        final original = AgentDomainEntity.attentionClaimDisposition(
          id: 'attention-disposition-001',
          agentId: 'planner-agent-001',
          requestId: 'attention-request-001',
          status: AttentionClaimStatus.deferred,
          awardId: 'attention-award-001',
          planId: 'day_agent_plan:dayplan-2026-05-25',
          changeSetId: 'changeset-001',
          reason: 'Needs a clearer window.',
          nextReviewAt: DateTime(2026, 5, 24, 18),
          createdAt: createdAt,
          vectorClock: vectorClock,
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        final disposition = roundtripped as AttentionClaimDispositionEntity;
        expect(
          disposition.toJson()['runtimeType'],
          equals('attentionClaimDisposition'),
        );
        expect(disposition.status, equals(AttentionClaimStatus.deferred));
        expect(disposition.requestId, equals('attention-request-001'));
        expect(disposition.nextReviewAt, equals(DateTime(2026, 5, 24, 18)));
      });

      test('AttentionAwardEntity roundtrips planner award fields', () {
        final original = AgentDomainEntity.attentionAward(
          id: 'attention-award-001',
          agentId: 'day-agent-001',
          requestId: 'attention-request-001',
          dayId: 'dayplan-2026-05-25',
          planId: 'day_agent_plan:dayplan-2026-05-25',
          blockId: 'attention_block:dayplan-2026-05-25:request-001',
          categoryId: 'work',
          title: 'Prep demo',
          startTime: DateTime(2026, 5, 25, 9),
          endTime: DateTime(2026, 5, 25, 9, 45),
          rank: 1,
          utilityScore: 5125,
          taskId: 'task-001',
          rationale: 'Highest utility request.',
          createdAt: createdAt,
          vectorClock: vectorClock,
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        final award = roundtripped as AttentionAwardEntity;
        expect(award.toJson()['runtimeType'], equals('attentionAward'));
        expect(award.status, equals(AttentionAwardStatus.proposed));
        expect(award.utilityScore, greaterThan(0));
      });

      test('StandingAgreementEntity roundtrips durable policy fields', () {
        final original = AgentDomainEntity.standingAgreement(
          id: 'standing-agreement-fitness-weekly',
          agentId: 'fitness-agent-001',
          title: 'Strength training three times per week',
          scope: StandingAgreementScope.fitness,
          cadence: StandingAgreementCadence.weekly,
          enforcement: StandingAgreementEnforcement.nonNegotiable,
          approvalMode: StandingAgreementApprovalMode.autoAccept,
          categoryId: 'health',
          targetId: 'habit-strength',
          targetKind: 'habit',
          minCount: 3,
          minMinutes: 135,
          preferredSessionMinutes: 45,
          canPreempt: true,
          priority: 90,
          preemptibleCategoryIds: const ['admin'],
          protectedCategoryIds: const ['sleep'],
          evidenceRefs: const [
            AttentionEvidenceRef(
              kind: AttentionEvidenceKind.outcome,
              id: 'fitness-outcome-001',
              label: 'Strength target',
            ),
          ],
          activeFrom: DateTime(2026, 5),
          activeUntil: DateTime(2026, 8),
          rationale: 'Protect baseline strength work.',
          createdAt: createdAt,
          updatedAt: updatedAt,
          vectorClock: vectorClock,
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        final agreement = roundtripped as StandingAgreementEntity;
        expect(
          agreement.toJson()['runtimeType'],
          equals('standingAgreement'),
        );
        expect(agreement.scope, equals(StandingAgreementScope.fitness));
        expect(agreement.cadence, equals(StandingAgreementCadence.weekly));
        expect(agreement.minCount, equals(3));
        expect(agreement.minMinutes, equals(135));
        expect(agreement.canPreempt, isTrue);
        expect(
          agreement.evidenceRefs.single.kind,
          equals(AttentionEvidenceKind.outcome),
        );
      });
    });

    group('AgentUnknownEntity fallback (unknown variant)', () {
      test('a future payload retains its envelope across an older peer', () {
        final envelope = <String, dynamic>{
          'runtimeType': 'futureVariantNotYetKnown',
          'id': 'unknown-001',
          'agentId': 'agent-001',
          'createdAt': createdAt.toIso8601String(),
          'vectorClock': {'host-a': 3, 'host-b': 1},
          'deletedAt': '2026-02-22T11:30:00.000Z',
        };

        // The extra field takes the union fallback on the first read.
        // On the next read only the fields retained by the old peer remain.
        final result = AgentDomainEntity.fromJson({
          ...envelope,
          'futurePayload': {'score': 42},
        });
        expect(result, isA<AgentUnknownEntity>());
        expect(result.vectorClock, vectorClock);
        expect(result.deletedAt, DateTime.utc(2026, 2, 22, 11, 30));
        final stored = jsonDecode(jsonEncode(result)) as Map<String, dynamic>;
        expect(stored, envelope);

        final reread = AgentDomainEntity.fromJson(stored);
        expect(reread, result);
        expect(jsonDecode(jsonEncode(reread)), envelope);
      });

      test('explicit unknown variant roundtrips', () {
        final original = AgentDomainEntity.unknown(
          id: 'unknown-002',
          agentId: 'agent-001',
          createdAt: createdAt,
          vectorClock: vectorClock,
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        expect(roundtripped, isA<AgentUnknownEntity>());
      });

      test('unknown variant with vectorClock and deletedAt roundtrips', () {
        final original = AgentDomainEntity.unknown(
          id: 'unknown-003',
          agentId: 'agent-002',
          createdAt: createdAt,
          vectorClock: const VectorClock({'node-x': 7}),
          deletedAt: DateTime(2026, 2, 20, 16, 30),
        );

        final roundtripped = roundtrip(original);

        expect(roundtripped, equals(original));
        final unknown = roundtripped as AgentUnknownEntity;
        expect(unknown.vectorClock, equals(const VectorClock({'node-x': 7})));
        expect(unknown.deletedAt, equals(DateTime(2026, 2, 20, 16, 30)));
      });

      // What an older peer writes when it receives a variant it cannot read:
      // the fallback keeps five fields, and its toJson preserves the ORIGINAL
      // discriminator. Upgrading that peer must not turn every read of the row
      // into a crash.
      Map<String, dynamic> oldPeerRoundTrip(String runtimeType) => jsonDecode(
        jsonEncode(
          AgentDomainEntity.unknown(
            id: 'truncated-001',
            agentId: 'agent-003',
            createdAt: createdAt,
            // ignore: avoid_redundant_argument_values
            vectorClock: null,
          ).toJson()..['runtimeType'] = runtimeType,
        ),
      ) as Map<String, dynamic>;

      for (final variant in const ['relationshipNudge', 'goalNudge']) {
        test(
          "an older peer's truncated $variant round-trip degrades to "
          'unknown instead of throwing',
          () {
            // Reverting the degradation makes this throw ArgumentError from
            // the NudgeStatus converter — required fields the old peer
            // dropped — and takes the whole batched read down with it.
            final decoded = AgentDomainEntity.fromJson(
              oldPeerRoundTrip(variant),
            );

            expect(decoded, isA<AgentUnknownEntity>());
            final unknown = decoded as AgentUnknownEntity;
            expect(unknown.id, equals('truncated-001'));
            expect(unknown.agentId, equals('agent-003'));
            expect(unknown.createdAt, equals(createdAt));
            expect(unknown.toJson()['runtimeType'], variant);
          },
        );
      }

      test(
        "an older peer's truncated weekRollup round-trip with a canonical id "
        'degrades to unknown instead of throwing',
        () {
          // Reverting the ordering lets the legacy repair derive `weekStart`
          // from the canonical id first; the stub then no longer looks like
          // one, and the generated decoder throws a TypeError for the
          // `updatedAt` the old peer dropped — retried, then skipped, for
          // every received version of the row.
          final decoded = AgentDomainEntity.fromJson(
            oldPeerRoundTrip('weekRollup')..['id'] = 'week_rollup:2026-09-28',
          );

          expect(decoded, isA<AgentUnknownEntity>());
          expect(decoded.id, equals('week_rollup:2026-09-28'));
          expect(decoded.agentId, equals('agent-003'));
        },
      );

      test(
        "an older peer's truncated goalSpecVersion round-trip degrades to "
        'unknown instead of throwing',
        () {
          // Reverting the ordering rejects the stub as a goal spec without a
          // `version` — a FormatException for a row that never had one.
          final decoded = AgentDomainEntity.fromJson(
            oldPeerRoundTrip('goalSpecVersion'),
          );

          expect(decoded, isA<AgentUnknownEntity>());
          expect(decoded.id, equals('truncated-001'));
        },
      );

      test('a payload keeping ANY field of its own still throws', () {
        // The degradation must not swallow genuine corruption: a row that
        // still carries part of its real payload is not an old peer's
        // round-trip, so it stays a poison payload sync can classify.
        final partial = oldPeerRoundTrip('relationshipNudge')
          ..['status'] = 'active';

        expect(() => AgentDomainEntity.fromJson(partial), throwsA(anything));
      });

      test('a goal spec synced from a newer peer, holding a criterion kind '
          'this build does not know, decodes with a placeholder instead of '
          'failing the row (ADR 0145)', () {
        final json =
            AgentDomainEntity.goalSpecVersion(
                id: 'agent-goal:spec-v1',
                agentId: 'agent-goal',
                version: 1,
                status: GoalSpecVersionStatus.active,
                authoredBy: 'user',
                title: 'Sleep better',
                statement: 'Sleep better.',
                criteria: const GoalCriterion.habit(
                  criterionId: 'wind-down',
                  habitId: 'habit-1',
                  window: GoalWindow.calendarWeek(),
                  targetCount: 5,
                ),
                createdAt: DateTime(2026, 10, 2),
                vectorClock: null,
              ).toJson()
              ..['criteria'] = {
                'runtimeType': 'allOf',
                'criterionId': 'root',
                'criteria': [
                  {
                    'runtimeType': 'sleepQuality',
                    'criterionId': 'quality',
                    'targetScore': 80,
                  },
                ],
              };

        final decoded = AgentDomainEntity.fromJson(
          jsonDecode(jsonEncode(json)) as Map<String, dynamic>,
        );

        expect(decoded, isA<GoalSpecVersionEntity>());
        final criteria = (decoded as GoalSpecVersionEntity).criteria;
        expect(goalCriterionHasUnsupported(criteria), isTrue);
      });

      test('a future stub can omit the clock and deletion date', () {
        final stub = <String, dynamic>{
          'runtimeType': 'futureEntityType',
          'id': 'x',
          'agentId': 'y',
          'createdAt': createdAt.toIso8601String(),
        };
        final decoded = AgentDomainEntity.fromJson(stub);
        expect(decoded, isA<AgentUnknownEntity>());
        expect(jsonDecode(jsonEncode(decoded)), {
          ...stub,
          'vectorClock': null,
          'deletedAt': null,
        });
      });
    });

    group('ChangeDecisionEntity (changeDecision variant)', () {
      test(
        'user rejection roundtrips with rejectionReason and default actor',
        () {
          final original = AgentDomainEntity.changeDecision(
            id: 'decision-001',
            agentId: 'agent-010',
            changeSetId: 'cs-001',
            itemIndex: 2,
            toolName: 'update_task_priority',
            verdict: ChangeDecisionVerdict.rejected,
            createdAt: createdAt,
            vectorClock: vectorClock,
            taskId: 'task-001',
            rejectionReason: 'Already P1, unnecessary',
            humanSummary: 'Set priority to P1',
            args: const {'priority': 'P1'},
          ) as ChangeDecisionEntity;

          final roundtripped = roundtrip(original) as ChangeDecisionEntity;

          expect(roundtripped, equals(original));
          expect(roundtripped.actor, equals(DecisionActor.user));
          expect(
            roundtripped.rejectionReason,
            equals('Already P1, unnecessary'),
          );
          expect(roundtripped.retractionReason, isNull);
          expect(roundtripped.verdict, equals(ChangeDecisionVerdict.rejected));
        },
      );

      test('agent retraction roundtrips with actor and retractionReason', () {
        final original = AgentDomainEntity.changeDecision(
          id: 'decision-002',
          agentId: 'agent-010',
          changeSetId: 'cs-001',
          itemIndex: 0,
          toolName: 'update_task_priority',
          verdict: ChangeDecisionVerdict.retracted,
          actor: DecisionActor.agent,
          retractionReason: 'Duplicate of open proposal fp=a7c',
          humanSummary: 'Set priority to P1',
          args: const {'priority': 'P1'},
          createdAt: createdAt,
          vectorClock: vectorClock,
          taskId: 'task-001',
        ) as ChangeDecisionEntity;

        final roundtripped = roundtrip(original) as ChangeDecisionEntity;

        expect(roundtripped, equals(original));
        expect(roundtripped.actor, equals(DecisionActor.agent));
        expect(roundtripped.verdict, equals(ChangeDecisionVerdict.retracted));
        expect(
          roundtripped.retractionReason,
          equals('Duplicate of open proposal fp=a7c'),
        );
        expect(roundtripped.rejectionReason, isNull);
      });

      test(
        'deserializing legacy JSON without actor defaults to DecisionActor.user',
        () {
          // Simulates a row persisted before the actor field existed: no
          // `actor` key present in the JSON blob. The @Default on the factory
          // must backfill `DecisionActor.user` so old decisions are still
          // classified as user verdicts.
          final legacyJson = <String, dynamic>{
            'runtimeType': 'changeDecision',
            'id': 'decision-legacy-001',
            'agentId': 'agent-010',
            'changeSetId': 'cs-legacy',
            'itemIndex': 1,
            'toolName': 'set_task_title',
            'verdict': 'confirmed',
            'createdAt': createdAt.toIso8601String(),
            'vectorClock': const {'host-a': 1},
            'taskId': 'task-legacy',
            'humanSummary': 'Set title to "Fix bug"',
          };

          final decoded =
              AgentDomainEntity.fromJson(legacyJson) as ChangeDecisionEntity;

          expect(decoded.actor, equals(DecisionActor.user));
          expect(decoded.verdict, equals(ChangeDecisionVerdict.confirmed));
          expect(decoded.retractionReason, isNull);
          expect(decoded.rejectionReason, isNull);
        },
      );

      test('runtimeType discriminator key is "changeDecision"', () {
        final original = AgentDomainEntity.changeDecision(
          id: 'decision-003',
          agentId: 'agent-010',
          changeSetId: 'cs-001',
          itemIndex: 0,
          toolName: 'update_task_due_date',
          verdict: ChangeDecisionVerdict.confirmed,
          createdAt: createdAt,
          vectorClock: vectorClock,
        ) as ChangeDecisionEntity;

        final json = original.toJson();

        expect(json['runtimeType'], equals('changeDecision'));
      });
    });
  });

  // Merged from soul_document_serialization_test.dart (one test file
  // per source rule).

  group('SoulDocumentEntity serialization', () {
    test('roundtrips through JSON', () {
      final entity = makeTestSoulDocument();
      final json = entity.toJson();
      final decoded = AgentDomainEntity.fromJson(json);
      expect(decoded, equals(entity));
    });

    test('runtimeType is soulDocument', () {
      final entity = makeTestSoulDocument();
      final json = entity.toJson();
      expect(json['runtimeType'], 'soulDocument');
    });

    test('roundtrips through JSON string encoding', () {
      final entity = makeTestSoulDocument(displayName: 'Laura');
      final jsonStr = jsonEncode(entity.toJson());
      final decoded = AgentDomainEntity.fromJson(
        jsonDecode(jsonStr) as Map<String, dynamic>,
      );
      expect(decoded, isA<SoulDocumentEntity>());
      expect((decoded as SoulDocumentEntity).displayName, 'Laura');
    });
  });

  group('SoulDocumentVersionEntity serialization', () {
    test('roundtrips through JSON', () {
      final entity = makeTestSoulDocumentVersion(
        voiceDirective: 'Be warm.',
        toneBounds: 'No sarcasm.',
        coachingStyle: 'Gentle nudges.',
        antiSycophancyPolicy: 'Push back on bad ideas.',
      );
      final json = entity.toJson();
      final decoded = AgentDomainEntity.fromJson(json);
      expect(decoded, equals(entity));
    });

    test('runtimeType is soulDocumentVersion', () {
      final entity = makeTestSoulDocumentVersion();
      final json = entity.toJson();
      expect(json['runtimeType'], 'soulDocumentVersion');
    });

    test('preserves all personality fields', () {
      final entity = makeTestSoulDocumentVersion(
        voiceDirective: 'voice',
        toneBounds: 'bounds',
        coachingStyle: 'style',
        antiSycophancyPolicy: 'policy',
        sourceSessionId: 'session-1',
        diffFromVersionId: 'version-0',
      );
      final json = entity.toJson();
      final decoded =
          AgentDomainEntity.fromJson(json) as SoulDocumentVersionEntity;
      expect(decoded.voiceDirective, 'voice');
      expect(decoded.toneBounds, 'bounds');
      expect(decoded.coachingStyle, 'style');
      expect(decoded.antiSycophancyPolicy, 'policy');
      expect(decoded.sourceSessionId, 'session-1');
      expect(decoded.diffFromVersionId, 'version-0');
    });

    test('defaults empty strings for optional personality fields', () {
      final entity = makeTestSoulDocumentVersion();
      expect(entity.toneBounds, '');
      expect(entity.coachingStyle, '');
      expect(entity.antiSycophancyPolicy, '');
    });
  });

  group('SoulDocumentHeadEntity serialization', () {
    test('roundtrips through JSON', () {
      final entity = makeTestSoulDocumentHead();
      final json = entity.toJson();
      final decoded = AgentDomainEntity.fromJson(json);
      expect(decoded, equals(entity));
    });

    test('runtimeType is soulDocumentHead', () {
      final entity = makeTestSoulDocumentHead();
      final json = entity.toJson();
      expect(json['runtimeType'], 'soulDocumentHead');
    });
  });

  group('SoulAssignmentLink serialization', () {
    test('roundtrips through JSON', () {
      final link = makeTestSoulAssignmentLink();
      final json = link.toJson();
      final decoded = AgentLink.fromJson(json);
      expect(decoded, equals(link));
    });

    test('runtimeType is soulAssignment', () {
      final link = makeTestSoulAssignmentLink();
      final json = link.toJson();
      expect(json['runtimeType'], 'soulAssignment');
    });
  });

  group('GoalNudgeEntity snooze persistence', () {
    final snooze = NudgeSnooze(
      id: 'snooze-1',
      activation: 2,
      snoozedAt: DateTime.utc(2026, 8, 13, 8),
      snoozedUntil: DateTime.utc(2026, 8, 13, 11),
      duration: NudgeBannerSnoozeDuration.threeHours,
      durationMinutes: 180,
      utcOffsetMinutes: 120,
    );
    final dismissal = NudgeDayDismissal(
      id: 'dismiss-1',
      activation: 2,
      dismissedAt: DateTime.utc(2026, 8, 12, 18),
      dismissedUntil: DateTime.utc(2026, 8, 12, 22),
      utcOffsetMinutes: 120,
    );
    final entity = AgentDomainEntity.goalNudge(
      id: 'nudge-1',
      agentId: 'goal-1',
      status: NudgeStatus.active,
      brief: const NudgeBrief(
        headline: 'Take a walk',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'digest',
      createdAt: createdAt,
      updatedAt: updatedAt,
      vectorClock: vectorClock,
      activationCount: 2,
      snoozedUntil: snooze.snoozedUntil,
      lastSnoozeDuration: snooze.duration,
      snoozeHistory: [snooze],
      dismissedForDayAt: DateTime.utc(2026, 8, 12, 18),
      dismissalHistory: [dismissal],
    );

    test('roundtrips current visibility state and timing history', () {
      expect(roundtrip(entity), entity);
    });

    test('rejects a history event whose duration contradicts its interval', () {
      final json =
          jsonDecode(jsonEncode(entity.toJson())) as Map<String, dynamic>;
      final history = json['snoozeHistory']! as List<dynamic>;
      (history.single as Map<String, dynamic>)['durationMinutes'] = 60;

      expect(
        () => AgentDomainEntity.fromJson(json),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('durationMinutes must match'),
          ),
        ),
      );
    });

    test('rejects zone-free snooze history timestamps', () {
      final json =
          jsonDecode(jsonEncode(entity.toJson())) as Map<String, dynamic>;
      final history = json['snoozeHistory']! as List<dynamic>;
      (history.single as Map<String, dynamic>)['snoozedAt'] =
          '2026-08-13T08:00:00';

      expect(
        () => AgentDomainEntity.fromJson(json),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('explicit UTC offset'),
          ),
        ),
      );
    });

    test('rejects malformed day-dismissal history', () {
      final json =
          jsonDecode(jsonEncode(entity.toJson())) as Map<String, dynamic>;
      final history = json['dismissalHistory']! as List<dynamic>;
      (history.single as Map<String, dynamic>)['dismissedUntil'] =
          '2026-08-12T17:00:00Z';

      expect(
        () => AgentDomainEntity.fromJson(json),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('dismissedUntil must be after'),
          ),
        ),
      );
    });
  });

  group('RelationshipNudgeEntity (ADR 0059)', () {
    final snooze = NudgeSnooze(
      id: 'snooze-r1',
      activation: 1,
      snoozedAt: DateTime.utc(2026, 8, 13, 8),
      snoozedUntil: DateTime.utc(2026, 8, 13, 11),
      duration: NudgeBannerSnoozeDuration.threeHours,
      durationMinutes: 180,
      utcOffsetMinutes: 120,
    );
    final entity = AgentDomainEntity.relationshipNudge(
      id: 'rnudge-1',
      agentId: 'relationship-1',
      status: NudgeStatus.active,
      brief: const NudgeBrief(
        headline: 'Check in with Anna — five weeks.',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'digest-r1',
      createdAt: createdAt,
      updatedAt: updatedAt,
      vectorClock: vectorClock,
      triggerRegisterId: 'relationship_health:agent-1',
      snoozedUntil: snooze.snoozedUntil,
      lastSnoozeDuration: snooze.duration,
      snoozeHistory: [snooze],
      ratings: [
        NudgeRating(
          activation: 1,
          ratedAt: DateTime.utc(2026, 8, 13, 12),
          rating: 4,
        ),
      ],
    );

    test('roundtrips with its own runtimeType discriminator', () {
      expect(roundtrip(entity), entity);
      // The wire tag older peers see — they decode it via the `unknown`
      // fallback (pinned below) and never surface it, which is what makes
      // the mixed-fleet rollout safe without converting goalNudge rows.
      expect(entity.toJson()['runtimeType'], 'relationshipNudge');
    });

    test('the shared cross-field gate rejects contradictory ratings under '
        'the relationship label', () {
      final json =
          jsonDecode(jsonEncode(entity.toJson())) as Map<String, dynamic>;
      final ratings = json['ratings']! as List<dynamic>;
      (ratings.single as Map<String, dynamic>)['skipped'] = true;

      expect(
        () => AgentDomainEntity.fromJson(json),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            allOf(
              contains('relationship nudge rating'),
              contains('must not carry a rating'),
            ),
          ),
        ),
      );
    });

    test('rejects zone-free snooze history timestamps like the goal '
        'variant', () {
      final json =
          jsonDecode(jsonEncode(entity.toJson())) as Map<String, dynamic>;
      final history = json['snoozeHistory']! as List<dynamic>;
      (history.single as Map<String, dynamic>)['snoozedAt'] =
          '2026-08-13T08:00:00';

      expect(
        () => AgentDomainEntity.fromJson(json),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('explicit UTC offset'),
          ),
        ),
      );
    });
  });

  group('RelationshipHealthEntity (ADR 0059 Decision 2)', () {
    final entity = AgentDomainEntity.relationshipHealth(
      id: 'relationship_health:relationship_agent:person-1',
      agentId: 'relationship_agent:person-1',
      relationshipId: 'person-1',
      status: RelationshipCadenceStatus.due,
      cadenceDays: 7,
      referenceAt: DateTime.utc(2026, 8, 1, 18),
      dueAt: DateTime.utc(2026, 8, 8),
      createdAt: createdAt,
      updatedAt: updatedAt,
      vectorClock: vectorClock,
      lastCheckInAt: DateTime.utc(2026, 8, 1, 18),
    );

    test('roundtrips the recomputed register with its own discriminator', () {
      expect(roundtrip(entity), entity);
      expect(entity.toJson()['runtimeType'], 'relationshipHealth');
    });

    test('a no-check-in register roundtrips its null baseline marker', () {
      final fresh = (entity as RelationshipHealthEntity).copyWith(
        status: RelationshipCadenceStatus.ok,
        lastCheckInAt: null,
      );
      final decoded = roundtrip(fresh) as RelationshipHealthEntity;
      expect(decoded.lastCheckInAt, isNull);
      expect(decoded.status, RelationshipCadenceStatus.ok);
    });
  });
}
