// ignore_for_file: avoid_redundant_argument_values

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/attention_negotiation.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/classes/relationship_trigger_tokens.dart';
import 'package:lotti/features/agents/sync/agent_lww_timestamp.dart';

import '../test_data/change_set_factories.dart';
import '../test_data/entity_factories.dart';
import '../test_data/evolution_factories.dart';
import '../test_data/soul_factories.dart';
import '../test_data/template_factories.dart';
import '../test_data/wake_factories.dart';

/// Distinct timestamps so a variant that has *both* fields fails the test if it
/// returns `createdAt` where it should return `updatedAt` (or vice versa).
final _created = DateTime(2024, 1, 1);
final _updated = DateTime(2024, 6, 1);

/// One row per `AgentDomainEntity` variant: the entity and the timestamp
/// `effectiveUpdatedAt` must return. Together these exercise every arm of the
/// exhaustive `map` — a wrong field mapping is caught by the distinct dates,
/// and a *missing* variant is caught by the compiler (freezed `map`).
final _cases = <({String label, AgentDomainEntity entity, DateTime expected})>[
  (
    label: 'queryChatEvent',
    entity: AgentDomainEntity.queryChatEvent(
      id: 'query-event',
      agentId: 'agent',
      chatId: 'chat',
      data: const QueryChatEventData.question(text: 'Feeder?'),
      createdAt: _created,
      vectorClock: null,
    ),
    expected: _created,
  ),
  (
    label: 'deleted queryChatEvent',
    entity: AgentDomainEntity.queryChatEvent(
      id: 'deleted-query-event',
      agentId: 'agent',
      chatId: 'chat',
      data: const QueryChatEventData.question(text: 'Feeder?'),
      createdAt: _created,
      deletedAt: _updated,
      vectorClock: null,
    ),
    expected: _updated,
  ),
  (
    label: 'agent',
    entity: makeTestIdentity(createdAt: _created, updatedAt: _updated),
    expected: _updated,
  ),
  (
    label: 'agentState',
    entity: makeTestState(updatedAt: _updated),
    expected: _updated,
  ),
  (
    label: 'agentMessage',
    entity: makeTestMessage(createdAt: _created),
    expected: _created,
  ),
  (
    label: 'agentMessagePayload',
    entity: makeTestMessagePayload(createdAt: _created),
    expected: _created,
  ),
  (
    label: 'agentReport',
    entity: makeTestReport(createdAt: _created),
    expected: _created,
  ),
  (
    label: 'agentReportHead',
    entity: makeTestReportHead(updatedAt: _updated),
    expected: _updated,
  ),
  (
    label: 'scheduledWake',
    entity: AgentDomainEntity.scheduledWake(
      id: 'scheduled_wake:agent-1:global',
      agentId: 'agent-1',
      scheduledAt: _created,
      status: ScheduledWakeStatus.pending,
      reason: 'scheduled',
      updatedAt: _updated,
      vectorClock: null,
    ),
    expected: _updated,
  ),
  (
    label: 'plannerKnowledge',
    entity: AgentDomainEntity.plannerKnowledge(
      id: 'pk-1',
      agentId: 'daily_os_planner',
      key: 'deep-work',
      hook: 'no deep work before 10',
      statementText: 'Never schedule deep work before 10:00.',
      source: KnowledgeSource.userStated,
      status: KnowledgeStatus.confirmed,
      createdAt: _created,
      updatedAt: _updated,
      vectorClock: null,
    ),
    expected: _updated,
  ),
  (
    label: 'capture',
    entity: AgentDomainEntity.capture(
      id: 'capture-1',
      agentId: 'agent-1',
      transcript: 't',
      capturedAt: _created,
      createdAt: _created,
      vectorClock: null,
    ),
    expected: _created,
  ),
  (
    label: 'parsedItem',
    entity: AgentDomainEntity.parsedItem(
      id: 'parsed-1',
      agentId: 'agent-1',
      captureId: 'capture-1',
      kind: ParsedItemKind.newTask,
      title: 'title',
      categoryId: 'cat-1',
      confidence: ParsedItemConfidence.high,
      confidenceScore: 0.9,
      createdAt: _created,
      vectorClock: null,
    ),
    expected: _created,
  ),
  (
    label: 'dayPlan',
    entity: AgentDomainEntity.dayPlan(
      id: 'plan-1',
      agentId: 'agent-1',
      dayId: '2024-06-01',
      planDate: _updated,
      data: DayPlanData(
        planDate: _updated,
        status: const DayPlanStatus.draft(),
      ),
      createdAt: _created,
      updatedAt: _updated,
      vectorClock: null,
    ),
    expected: _updated,
  ),
  (
    label: 'daySummary',
    entity: makeTestDaySummary(createdAt: _created, updatedAt: _updated),
    expected: _updated,
  ),
  (
    label: 'eveningPlan',
    entity: makeTestEveningPlan(createdAt: _created, updatedAt: _updated),
    expected: _updated,
  ),
  (
    label: 'dayTaskNotes',
    entity: makeTestDayTaskNotes(createdAt: _created, updatedAt: _updated),
    expected: _updated,
  ),
  (
    label: 'dayBriefing',
    entity: makeTestDayBriefing(createdAt: _created, updatedAt: _updated),
    expected: _updated,
  ),
  (
    label: 'dayDirective',
    entity: makeTestDayDirective(createdAt: _created, updatedAt: _updated),
    expected: _updated,
  ),
  (
    label: 'dayStatusEvent',
    entity: makeTestDayStatusEvent(createdAt: _created),
    expected: _created,
  ),
  (
    label: 'weekRollup',
    entity: makeTestWeekRollup(createdAt: _created, updatedAt: _updated),
    expected: _updated,
  ),
  (
    label: 'attentionRequest',
    entity: AgentDomainEntity.attentionRequest(
      id: 'attention-request-1',
      agentId: 'agent-1',
      kind: AttentionRequestKind.task,
      title: 'Focus block',
      categoryId: 'work',
      requestedMinutes: 45,
      impact: 4,
      urgency: 3,
      energyFit: AttentionEnergyFit.high,
      evidenceRefs: const [
        AttentionEvidenceRef(kind: AttentionEvidenceKind.task, id: 'task-1'),
      ],
      createdAt: _created,
      vectorClock: null,
    ),
    expected: _created,
  ),
  (
    label: 'attentionClaimDisposition',
    entity: AgentDomainEntity.attentionClaimDisposition(
      id: 'attention-disposition-1',
      agentId: 'day-agent-1',
      requestId: 'attention-request-1',
      status: AttentionClaimStatus.deferred,
      createdAt: _created,
      vectorClock: null,
    ),
    expected: _created,
  ),
  (
    label: 'attentionAward',
    entity: AgentDomainEntity.attentionAward(
      id: 'attention-award-1',
      agentId: 'day-agent-1',
      requestId: 'attention-request-1',
      dayId: 'dayplan-2024-06-01',
      planId: 'day_agent_plan:dayplan-2024-06-01',
      blockId: 'attention_block:dayplan-2024-06-01:attention-request-1',
      categoryId: 'work',
      title: 'Focus block',
      startTime: _updated,
      endTime: _updated.add(const Duration(minutes: 45)),
      rank: 1,
      utilityScore: 4000,
      createdAt: _created,
      vectorClock: null,
    ),
    expected: _created,
  ),
  (
    label: 'standingAgreement',
    entity: AgentDomainEntity.standingAgreement(
      id: 'standing-agreement-1',
      agentId: 'fitness-agent-1',
      title: 'Exercise three times per week',
      scope: StandingAgreementScope.fitness,
      cadence: StandingAgreementCadence.weekly,
      createdAt: _created,
      updatedAt: _updated,
      vectorClock: null,
    ),
    expected: _updated,
  ),
  (
    label: 'agentTemplate',
    entity: makeTestTemplate(createdAt: _created, updatedAt: _updated),
    expected: _updated,
  ),
  (
    label: 'agentTemplateVersion',
    entity: makeTestTemplateVersion(createdAt: _created),
    expected: _created,
  ),
  (
    label: 'agentTemplateHead',
    entity: makeTestTemplateHead(updatedAt: _updated),
    expected: _updated,
  ),
  (
    label: 'evolutionSession',
    entity: makeTestEvolutionSession(createdAt: _created, updatedAt: _updated),
    expected: _updated,
  ),
  (
    label: 'evolutionSessionRecap',
    entity: makeTestEvolutionSessionRecap(createdAt: _created),
    expected: _created,
  ),
  (
    label: 'evolutionNote',
    entity: makeTestEvolutionNote(createdAt: _created),
    expected: _created,
  ),
  (
    label: 'changeSet',
    entity: makeTestChangeSet(createdAt: _created),
    expected: _created,
  ),
  (
    label: 'changeDecision',
    entity: makeTestChangeDecision(createdAt: _created),
    expected: _created,
  ),
  (
    label: 'projectRecommendationRun',
    entity: AgentDomainEntity.projectRecommendationRun(
      id: 'run-1',
      agentId: 'agent-1',
      projectId: 'project-1',
      recommendationIds: ['step-1'],
      createdAt: _created,
      vectorClock: null,
    ),
    expected: _created,
  ),
  (
    label: 'projectRecommendation',
    entity: makeTestProjectRecommendation(
      createdAt: _created,
      updatedAt: _updated,
    ),
    expected: _updated,
  ),
  (
    label: 'wakeTokenUsage',
    entity: makeTestWakeTokenUsage(createdAt: _created),
    expected: _created,
  ),
  (
    label: 'soulDocument',
    entity: makeTestSoulDocument(createdAt: _created, updatedAt: _updated),
    expected: _updated,
  ),
  (
    label: 'soulDocumentVersion',
    entity: makeTestSoulDocumentVersion(createdAt: _created),
    expected: _created,
  ),
  (
    label: 'soulDocumentHead',
    entity: makeTestSoulDocumentHead(updatedAt: _updated),
    expected: _updated,
  ),
  (
    label: 'goalSpecVersion (immutable — createdAt)',
    entity: AgentDomainEntity.goalSpecVersion(
      id: 'goal-spec-v1',
      agentId: 'goal-1',
      version: 1,
      status: GoalSpecVersionStatus.active,
      authoredBy: 'user',
      title: 'Steps',
      statement: 'Average 10,000 steps a day.',
      criteria: const GoalCriterion.habit(
        criterionId: 'c',
        habitId: 'h',
        window: GoalWindow.calendarWeek(),
        targetCount: 3,
      ),
      createdAt: _created,
      vectorClock: null,
    ),
    expected: _created,
  ),
  (
    label: 'goalSpecHead',
    entity: AgentDomainEntity.goalSpecHead(
      id: 'goal_spec_head:goal-1',
      agentId: 'goal-1',
      versionId: 'goal-spec-v1',
      updatedAt: _updated,
      vectorClock: null,
    ),
    expected: _updated,
  ),
  (
    label: 'goalProgress (register — updatedAt)',
    entity: AgentDomainEntity.goalProgress(
      id: 'goal_progress:goal-1:2026-W32',
      agentId: 'goal-1',
      periodKey: '2026-W32',
      trackStatus: GoalTrackStatus.onTrack,
      attainment: 1,
      dataCoverage: 1,
      satisfied: true,
      specVersionId: 'goal-spec-v1',
      createdAt: _created,
      updatedAt: _updated,
      vectorClock: null,
    ),
    expected: _updated,
  ),
  (
    label: 'goalNudge (lifecycle — updatedAt)',
    entity: AgentDomainEntity.goalNudge(
      id: 'nudge-1',
      agentId: 'goal-1',
      status: NudgeStatus.active,
      brief: const NudgeBrief(
        headline: 'The trail is lapping you.',
        tone: NudgeTone.roast,
        animation: NudgeBannerAnimation.typewriter,
      ),
      briefDigest: 'digest-1',
      createdAt: _created,
      updatedAt: _updated,
      vectorClock: null,
    ),
    expected: _updated,
  ),
  (
    label: 'relationshipNudge (lifecycle — updatedAt)',
    entity: AgentDomainEntity.relationshipNudge(
      id: 'rnudge-1',
      agentId: 'relationship-1',
      status: NudgeStatus.active,
      brief: const NudgeBrief(
        headline: 'Check in with Anna — five weeks.',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'digest-r1',
      createdAt: _created,
      updatedAt: _updated,
      vectorClock: null,
    ),
    expected: _updated,
  ),
  (
    label: 'relationshipHealth (register — updatedAt)',
    entity: AgentDomainEntity.relationshipHealth(
      id: 'relationship_health:relationship_agent:person-1',
      agentId: 'relationship_agent:person-1',
      relationshipId: 'person-1',
      status: RelationshipCadenceStatus.ok,
      cadenceDays: 30,
      referenceAt: _created,
      dueAt: _created,
      createdAt: _created,
      updatedAt: _updated,
      vectorClock: null,
    ),
    expected: _updated,
  ),
  (
    label: 'unknown',
    entity: AgentDomainEntity.unknown(
      id: 'unknown-1',
      agentId: 'agent-1',
      createdAt: _created,
      vectorClock: null,
    ),
    expected: _created,
  ),
];

void main() {
  group('AgentDomainEntity.effectiveUpdatedAt', () {
    for (final c in _cases) {
      test('${c.label} resolves to its LWW timestamp', () {
        expect(
          c.entity.effectiveUpdatedAt.isAtSameMomentAs(c.expected),
          isTrue,
          reason: c.label,
        );
      });
    }

    test('covers every AgentDomainEntity variant', () {
      // Guards the data table above: if a variant is added (and classified in
      // the exhaustive `map`), this count must be bumped with a new case.
      // Query events also cover the deletion timestamp independently.
      expect(_cases.length, 45);
    });
  });

  group('a removal ranks at its deletedAt (ADR 0081, addendum)', () {
    final removedAt = DateTime(2024, 9, 1);

    test('an append-only variant, which has no other timestamp to move, is '
        'ordered by its removal', () {
      // Ordered by createdAt, a removal tied with every concurrent edit, and
      // the canonical clock tiebreak could bring the entity back.
      final removed = makeTestReport(
        createdAt: _created,
      ).copyWith(deletedAt: removedAt);

      expect(removed.effectiveUpdatedAt, removedAt);
      expect(makeTestReport(createdAt: _created).effectiveUpdatedAt, _created);
    });

    test('a removal that left updatedAt alone is ordered by its removal', () {
      // Soul, soul-head and version removals set deletedAt alone: ordered by
      // the old updatedAt, a concurrent edit made before the removal won.
      final removed = makeTestReportHead(
        updatedAt: _updated,
      ).copyWith(deletedAt: removedAt);

      expect(removed.effectiveUpdatedAt, removedAt);
    });

    test('a later updatedAt still wins over an earlier removal instant', () {
      final removed = makeTestReportHead(
        updatedAt: _updated,
      ).copyWith(deletedAt: _created);

      expect(removed.effectiveUpdatedAt, _updated);
    });

    test('the floor lifts updatedAt itself, whatever the removal instant', () {
      // A successor's updatedAt never moves back, even when its removal
      // instant already sorts it after the floor.
      final floor = DateTime(2024, 7, 1);
      final removed = makeTestReportHead(
        updatedAt: _updated,
      ).copyWith(deletedAt: removedAt);

      final lifted = removed.withUpdatedAtNotBefore(floor);

      expect(
        (lifted as AgentReportHeadEntity).updatedAt,
        floor.add(const Duration(microseconds: 1)),
      );
      expect(lifted.effectiveUpdatedAt, removedAt);
    });
  });

  group('AgentDomainEntity.withUpdatedAtNotBefore', () {
    final later = DateTime(2025, 1, 1);
    final earlier = DateTime(2023, 1, 1);

    for (final c in _cases) {
      // Exactly the variants ordered by `updatedAt` carry a settable one; a
      // deleted query event is ordered by its deletion, which is not.
      final mutable = c.expected == _updated && !c.label.startsWith('deleted');

      test('${c.label}: ${mutable ? 'lifts' : 'leaves'} an updatedAt not '
          'after the floor to just past it', () {
        expect(c.entity.lwwOnUpdatedAt, mutable, reason: c.label);

        final lifted = c.entity.withUpdatedAtNotBefore(later);
        if (mutable) {
          // Strictly after: a write stamped AT the row it replaces tied it,
          // and a merge broken by content could keep the predecessor (#5239).
          expect(
            lifted.effectiveUpdatedAt,
            later.add(const Duration(microseconds: 1)),
            reason: c.label,
          );
          // Only the timestamp moves.
          expect(lifted.id, c.entity.id);
          expect(lifted.vectorClock, c.entity.vectorClock);
          expect(lifted.runtimeType, c.entity.runtimeType);
        } else {
          expect(lifted, same(c.entity), reason: c.label);
        }

        // A floor equal to the row's own timestamp lifts it past, so the
        // write never ties the row it replaces.
        if (mutable) {
          final atFloor = c.entity.withUpdatedAtNotBefore(
            c.entity.effectiveUpdatedAt,
          );
          expect(
            atFloor.effectiveUpdatedAt,
            c.entity.effectiveUpdatedAt.add(const Duration(microseconds: 1)),
            reason: c.label,
          );
        }

        // A floor below the row's own timestamp changes nothing.
        expect(
          c.entity.withUpdatedAtNotBefore(earlier),
          same(c.entity),
          reason: c.label,
        );
      });
    }
  });
}
