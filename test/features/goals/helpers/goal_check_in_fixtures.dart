import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_enums.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';

import '../../../mocks/mocks.dart';

/// The agent, goal row and habit of the audio journaling goal.
const kJournalAgentId = 'agent-1';
const kJournalGoalId = 'goal-1';
const kJournalHabitId = 'habit-1';

/// A Sunday evening: the check-in panel's week runs Monday the 10th to today.
final kJournalNow = DateTime(2026, 8, 16, 18);

/// A spoken check-in made at [at], filed under [day] when one is given.
JournalAudio goalRecording(
  String id,
  DateTime at, {
  DateTime? day,
  bool? unconfirmed,
  String? words,
  Duration length = const Duration(minutes: 2, seconds: 14),
  DateTime? deletedAt,
}) => JournalAudio(
  meta: Metadata(
    id: id,
    createdAt: at,
    updatedAt: at,
    dateFrom: at,
    dateTo: at.add(length),
    deletedAt: deletedAt,
  ),
  data: AudioData(
    dateFrom: at,
    dateTo: at.add(length),
    audioFile: '$id.m4a',
    audioDirectory: '/audio/',
    duration: length,
    referencedDay: day == null
        ? null
        : DateTime.utc(day.year, day.month, day.day),
    unconfirmed: unconfirmed,
  ),
  entryText: words == null ? null : EntryText(plainText: words),
);

/// A written check-in made at [at].
JournalEntry goalNote(String id, DateTime at, String words) => JournalEntry(
  meta: Metadata(
    id: id,
    createdAt: at,
    updatedAt: at,
    dateFrom: at,
    dateTo: at,
  ),
  entryText: EntryText(plainText: words),
);

/// The goal's definition: a daily habit whose check-ins are its substance,
/// unless told otherwise.
GoalSpecVersionEntity journalSpec({
  GoalCriterion? criteria,
  bool? checkInsAreSubstance = true,
}) => AgentDomainEntity.goalSpecVersion(
  id: '$kJournalAgentId:spec-v1',
  agentId: kJournalAgentId,
  version: 1,
  status: GoalSpecVersionStatus.active,
  authoredBy: 'user',
  title: 'Audio journal every day',
  statement: 'Say how the day on the ice went.',
  checkInsAreSubstance: checkInsAreSubstance,
  criteria: criteria ?? dailyJournalHabit,
  createdAt: DateTime(2026),
  vectorClock: null,
) as GoalSpecVersionEntity;

const dailyJournalHabit = GoalCriterion.habit(
  criterionId: 'c1',
  habitId: kJournalHabitId,
  window: GoalWindow.rollingDays(count: 7),
  targetCount: 7,
);

const journalTime = GoalCriterion.checkInTime(
  criterionId: 'c1',
  window: GoalWindow.rollingDays(count: 7),
  aggregation: GoalAggregation.sum,
  targetMinutes: 70,
);

AgentIdentityEntity journalIdentity({
  AgentLifecycle lifecycle = AgentLifecycle.active,
  AgentConfig config = const AgentConfig(),
}) => AgentDomainEntity.agent(
  id: kJournalAgentId,
  agentId: kJournalAgentId,
  kind: AgentKinds.goalAgent,
  displayName: 'Journal coach',
  lifecycle: lifecycle,
  mode: AgentInteractionMode.autonomous,
  allowedCategoryIds: const {},
  currentStateId: '$kJournalAgentId:state',
  config: config,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  vectorClock: null,
) as AgentIdentityEntity;

/// The habit's last seven days, done on the given days of August 2026.
GoalProgressView journalProgress(Set<int> doneOn) => GoalProgressView(
  today: DateTime.utc(2026, 8, 16),
  habits: [
    GoalHabitProgressView(
      habitId: kJournalHabitId,
      criterionId: 'c1',
      name: 'Record an audio journal',
      targetCount: 7,
      successfulWeeks: 0,
      days: [
        for (var day = 10; day <= 16; day++)
          GoalProgressDay(
            day: DateTime.utc(2026, 8, day),
            value: doneOn.contains(day) ? 1 : 0,
            targetSatisfied: doneOn.contains(day),
          ),
      ],
    ),
  ],
);

/// The goal's entries the way the journal keeps them: a write is stored and
/// read back, unless it [fails].
class GoalRecordingStore extends MockJournalRepository {
  new([List<JournalEntity> entries = const []])
    : entries = ValueNotifier(entries);

  new of(JournalAudio recording) : this([recording]);

  final ValueNotifier<List<JournalEntity>> entries;
  bool fails = false;

  JournalAudio recording(String id) =>
      entries.value.firstWhere((it) => it.meta.id == id) as JournalAudio;

  void put(JournalEntity entity) => entries.value = [
    for (final it in entries.value)
      if (it.meta.id != entity.meta.id) it,
    entity,
  ];

  @override
  Future<bool> updateAudioData(
    String journalEntityId,
    AudioData? Function(JournalAudio stored) change, {
    String subDomain = 'updateAudioData',
  }) async {
    final stored = recording(journalEntityId);
    final data = change(stored);
    if (fails || data == null) return false;
    put(stored.copyWith(data: data));
    return true;
  }

  @override
  Future<bool> setAudioReferencedDay(
    String journalEntityId,
    DateTime day, {
    bool onlyIfUnset = false,
    bool Function(JournalAudio stored)? onlyIf,
  }) => updateAudioData(
    journalEntityId,
    (stored) => (onlyIf?.call(stored) ?? true)
        ? stored.data.copyWith(
            referencedDay: DateTime.utc(day.year, day.month, day.day),
          )
        : null,
  );

  @override
  Future<bool> deleteJournalEntity(
    String journalEntityId, {
    Future<bool> Function()? onlyIf,
  }) async {
    if (fails) return false;
    entries.value = [
      for (final it in entries.value)
        if (it.meta.id != journalEntityId) it,
    ];
    return true;
  }
}

/// The habit's days as the journal keeps them, by day of August 2026.
class GoalHabitDays extends MockGoalHabitCompletionService {
  new(this.done);

  final Set<int> done;
  bool fails = false;

  @override
  Future<GoalHabitWriteResult> markDoneIfOpen({
    required String agentId,
    required String habitId,
    required DateTime day,
  }) async {
    if (fails) return GoalHabitWriteResult.failed;
    return done.add(day.day)
        ? GoalHabitWriteResult.saved
        : GoalHabitWriteResult.alreadyRecorded;
  }

  @override
  Future<bool> record({
    required String agentId,
    required String habitId,
    required DateTime day,
    required HabitCompletionType outcome,
  }) async {
    if (fails) return false;
    outcome == HabitCompletionType.success
        ? done.add(day.day)
        : done.remove(day.day);
    return true;
  }
}

/// The goal's health, on track with [spec].
Override goalHealthWith(GoalSpecVersionEntity spec) =>
    goalAgentHealthProvider(kJournalAgentId).overrideWith(
      (ref) async => (
        trackStatus: GoalTrackStatus.onTrack,
        attainment: 1.0,
        reportOneLiner: null,
        pendingProposals: 0,
        spec: spec,
        direction: null,
        deficit: null,
        buffer: null,
      ),
    );
