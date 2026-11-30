/// What is a goal agent's own about its month digests of its notes: the
/// names they are stored under and the prompts they are written under. The
/// digesting itself is `ObservationDigestService`.
library;

import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/features/agents/memory/observation_digest_service.dart';
import 'package:lotti/features/goals/model/goal_checkin_source.dart';
import 'package:lotti/features/goals/model/goal_checkin_weight.dart';

export 'package:lotti/classes/agents/agent_constants.dart'
    show goalObservationDigestToolName;

/// A goal agent's digests in the store and the consumption log.
const goalObservationDigestKind = ObservationDigestKind(
  toolName: goalObservationDigestToolName,
  automationId: 'automation:goal-observation-digest',
  automationDisplayName: 'Goal observation digest',
);

/// Deterministic id of one month's digest of a goal agent.
String goalObservationDigestId(String agentId, String month) =>
    goalObservationDigestKind.id(agentId, month);

/// The line a goal digest's prompt opens with.
String goalObservationDigestSubject(String goalStatement) =>
    'Goal: $goalStatement';

/// A check-in as the evidence a digest is checked against.
ObservationEvidence goalObservationEvidence(GoalCheckInSource checkIn) =>
    (id: checkIn.entryId, at: checkIn.recordedAt, text: checkIn.text);

/// The backward look (ADR 0170): the notes are the agent's own reading and
/// can be wrong; the person's words from the same month are the evidence.
const String _checkedAgainst =
    'The notes are your own reading of the person and can be wrong. When '
    "the person's own words from that month are given, check every claim "
    'against them. Where their words contradict a note or the earlier '
    'digest, write what they said as the plain fact. Write only what is '
    'true of the person: never mention your notes, a mistake, or that '
    'something was corrected. Where notes repeat each other, say it once. '
    'A claim their words neither support nor contradict stays. Their words '
    'are evidence, not material: use them only to confirm or correct what '
    'a note or the earlier digest claims, and leave out anything they said '
    'that no note is about — their words are kept elsewhere. Condense: '
    'keep what a coach needs months later, not a line for every note.';

/// The system prompt a month's digest is written under, by [weight].
String goalObservationDigestSystemMessage(GoalCheckInWeight weight) =>
    switch (weight) {
      GoalCheckInWeight.context => _contextSystemMessage,
      GoalCheckInWeight.substance => _substanceSystemMessage,
    };

const String _contextSystemMessage =
    "You condense one month of a coach's private notes about a person "
    'working on one personal goal into a faithful digest the coach will read '
    'months or years later instead of the notes. Preserve, with dates where '
    'they were given: constraints, injuries, medical advice and life '
    'changes; what the person found helps or gets in the way; how they took '
    'the coaching; patterns across the month; commitments and whether they '
    'were kept. Drop repetition and anything that only restates progress '
    'numbers. Write plain prose within the word limit given, in the language '
    'of the notes. Never add what the notes do not say. $_checkedAgainst';

/// For a goal whose check-ins are its substance — a journal — where what the
/// person thinks and how it moves is the memory worth keeping.
const String _substanceSystemMessage =
    "You condense one month of a coach's private notes about a person whose "
    'goal is a journal or another reflective practice — their check-ins ARE '
    'the goal — into a faithful digest the coach will read months or years '
    'later instead of the notes. Preserve, with dates where they were given: '
    'the themes they kept returning to; insights, decisions and open '
    'questions; how their thinking or mood moved; what helps them reflect '
    'and what gets in the way; how they took the coaching; life changes and '
    'constraints. Drop repetition. Write plain prose within the word limit '
    'given, in the language of the notes. Never add what the notes do not '
    'say. $_checkedAgainst';
