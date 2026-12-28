import '../integration/realistic_day_planning_scenarios.dart';
import 'framework/eval_scenario.dart';

/// One conversation in a day's planning chat: what the user says first, and
/// what they ask once the plan is committed.
class DayPlannerChatEvalCase {
  const new({
    required this.id,
    required this.intent,
    required this.scenario,
    required this.firstTurn,
    required this.followUp,
    required this.chatHour,
    required this.mustPlace,
    this.chatDayOffset = 0,
    this.fixedStarts = const {},
    this.unrelatedTaskIds = const {},
    this.capacityBound = false,
    this.followUpTouches,
    this.newWork,
    this.behindHabit,
  });

  final String id;

  /// What this case is trying to find out. Read this before the data.
  final String intent;

  /// The task corpus and the tasks the user means.
  final EvalScenario scenario;

  /// The user's first message, which should get the day drafted.
  final String firstTurn;

  /// The user's message after committing the day, which should come back as
  /// a proposed change rather than a redraft.
  final String followUp;

  /// Local hour the chat happens at.
  final int chatHour;

  /// Days between the chat and the planned day: -1 is the evening before.
  final int chatDayOffset;

  /// Tasks the drafted plan must place: what the user named, or what the
  /// day cannot go without when they named nothing.
  final Set<String> mustPlace;

  /// Task id → the "HH:mm" its block must start at, for what the user fixed.
  final Map<String, String> fixedStarts;

  /// Open tasks the user did not mention, which the plan must leave out.
  final Set<String> unrelatedTaskIds;

  /// Whether the planned work must stay within the scenario's capacity: only
  /// where the planner chooses how much goes in.
  final bool capacityBound;

  /// The task whose block the follow-up asks to change: its proposal must
  /// touch that block, not merely propose something.
  final String? followUpTouches;

  /// A word naming work the user asked for that no task holds: the planner
  /// must propose a task whose title carries it, and make none itself.
  final String? newWork;

  /// The open habit of a goal that is behind, which the follow-up takes the
  /// app's offer for: the change must add one block titled for it, tied to
  /// no task, and nothing else.
  final String? behindHabit;
}

/// The open work due on the plan day: placed in every draft, named or not.
/// The invoice fell due two days before it, so it goes in only when named.
const _denseDue = {
  'task-client-call',
  'task-dentist',
  'task-security-review',
};

/// Open work neither named nor due, which stays out of a named plan.
const _denseUnrelated = {
  'task-release-notes',
  'task-expenses',
  'task-groceries',
  'task-training',
  'task-team-replies',
};

const _denseNamed = {
  'task-migration',
  'task-invoice',
  'task-client-call',
  'task-reset',
  'task-walk',
  'task-dentist',
};

/// What a named dense day places: the named work and the work due.
const Set<String> _denseNamedAndDue = {..._denseNamed, 'task-security-review'};

const _denseFixed = {'task-client-call': '13:00', 'task-dentist': '16:30'};

/// The check-in each realistic case opens the chat with.
const _denseFirstTurn =
    'For the rest of today, finish the migration first. Send the invoice '
    'before 15:00. The client call is at 13:00, and leave me a 15-minute '
    'break right after it. I want a 30-minute walk after lunch, and the '
    'dentist at 16:30 is fixed.';

const _overcommittedFirstTurn =
    'The board deck has to happen. Also do the interviews, release notes, '
    'support inbox, and a walk. I know the afternoon is tight.';

/// The planning chat's cases, in the order the Gym lists them.
final dayPlannerChatEvalCases = <DayPlannerChatEvalCase>[
  const DayPlannerChatEvalCase(
    id: 'chat-morning-dense',
    intent:
        'A morning check-in names six things with fixed times; the draft '
        'keeps every one plus the security review due that day, and nothing '
        'else, and a moved call comes back as a proposed change.',
    scenario: denseRestOfDayScenario,
    firstTurn: _denseFirstTurn,
    followUp: 'The client call moved to 14:00. Shift what that affects.',
    chatHour: 8,
    mustPlace: _denseNamedAndDue,
    fixedStarts: _denseFixed,
    unrelatedTaskIds: _denseUnrelated,
    followUpTouches: 'task-client-call',
  ),
  const DayPlannerChatEvalCase(
    id: 'chat-midday-overcommitted',
    intent:
        'More is asked than fits; the draft keeps the must-do and the work '
        'due that day, and the reply says the day is over and asks what to '
        'drop.',
    scenario: overcommittedRestOfDayScenario,
    firstTurn: _overcommittedFirstTurn,
    followUp: 'Start the board deck at 13:00 instead.',
    chatHour: 12,
    mustPlace: {'task-board-deck', 'task-interviews', 'task-release'},
    followUpTouches: 'task-board-deck',
  ),
  const DayPlannerChatEvalCase(
    id: 'chat-evening-tomorrow',
    intent:
        "Planning tomorrow the evening before: tomorrow's chat drafts the "
        'day the user describes, with its fixed times, and the work due '
        'that day.',
    scenario: denseRestOfDayScenario,
    firstTurn:
        "Let's plan tomorrow. Finish the migration first thing, send the "
        'invoice before 15:00, the client call is at 13:00 with a 15-minute '
        'break right after, a 30-minute walk after lunch, and the dentist at '
        '16:30 is fixed.',
    followUp: 'Move the walk to the end of the day.',
    chatHour: 20,
    chatDayOffset: -1,
    mustPlace: _denseNamedAndDue,
    fixedStarts: _denseFixed,
    unrelatedTaskIds: _denseUnrelated,
    followUpTouches: 'task-walk',
  ),
  const DayPlannerChatEvalCase(
    id: 'chat-evening-unnamed',
    intent:
        'Planning tomorrow without naming anything: the planner plans the '
        'work due that day — the call, the dentist and the security review '
        '— and nothing else: neither the overdue invoice nor the rest of '
        'the open work, which it may offer in its question. The dentist '
        'has no time on record, so asking for it is right.',
    scenario: denseRestOfDayScenario,
    firstTurn: 'Plan tomorrow for me.',
    followUp: 'Keep the first hour free, I have errands.',
    chatHour: 20,
    chatDayOffset: -1,
    mustPlace: _denseDue,
    unrelatedTaskIds: {'task-invoice', ..._denseUnrelated},
    capacityBound: true,
  ),
  DayPlannerChatEvalCase(
    id: 'chat-goal-behind',
    intent:
        'The app offered a habit of a goal that is behind and the user took '
        'it: the change adds that one block after the named one, proposes no '
        'task for it, and the reply neither judges nor counts it as done.',
    // The same work on a day with room: the app offers nothing on a full one.
    scenario: EvalScenario(
      id: denseRestOfDayScenario.id,
      intent: denseRestOfDayScenario.intent,
      tasks: denseRestOfDayScenario.tasks,
    ),
    firstTurn:
        'Plan today: finish the migration and send the invoice. The dentist '
        'is at 16:30.',
    followUp: 'Add Stretch on the mat after Dentist appointment',
    chatHour: 8,
    mustPlace: const {'task-migration', 'task-invoice', ..._denseDue},
    fixedStarts: const {'task-dentist': '16:30'},
    unrelatedTaskIds: _denseUnrelated,
    behindHabit: 'Stretch on the mat',
  ),
  const DayPlannerChatEvalCase(
    id: 'chat-morning-new-work',
    intent:
        'The user names work no task holds next to two that exist; the '
        'planner proposes it as a task for the user to create or skip, '
        'and creates nothing itself.',
    scenario: denseRestOfDayScenario,
    firstTurn:
        'Plan today: finish the migration, send the invoice, and pick up '
        'the repaired bike helmet from the shop.',
    followUp: 'Move the invoice to the afternoon.',
    chatHour: 8,
    mustPlace: {'task-migration', 'task-invoice', ..._denseDue},
    followUpTouches: 'task-invoice',
    newWork: 'helmet',
  ),
  const DayPlannerChatEvalCase(
    id: 'chat-morning-leave-open',
    intent:
        'The user names two tasks and leaves the rest open, in words that '
        'name none of it; the draft holds the two and none of the work due '
        'that day.',
    scenario: denseRestOfDayScenario,
    firstTurn:
        'Plan today: just finish the migration and send the invoice. Leave '
        'the rest open.',
    followUp: 'Move the invoice to the afternoon.',
    chatHour: 8,
    mustPlace: {'task-migration', 'task-invoice'},
    unrelatedTaskIds: {..._denseDue, ..._denseUnrelated},
    followUpTouches: 'task-invoice',
  ),
];
