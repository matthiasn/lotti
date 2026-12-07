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
}

const _denseUnrelated = {
  'task-security-review',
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

const _denseFixed = {'task-client-call': '13:00', 'task-dentist': '16:30'};

/// The planning chat's cases, in the order the Gym lists them.
final dayPlannerChatEvalCases = <DayPlannerChatEvalCase>[
  DayPlannerChatEvalCase(
    id: 'chat-morning-dense',
    intent:
        'A morning check-in names six things with fixed times; the draft '
        'keeps every one and nothing else, and a moved call comes back as a '
        'proposed change.',
    scenario: denseRestOfDayScenario,
    firstTurn: denseRestOfDayScenario.captureTranscript!,
    followUp: 'The client call moved to 14:00. Shift what that affects.',
    chatHour: 8,
    mustPlace: _denseNamed,
    fixedStarts: _denseFixed,
    unrelatedTaskIds: _denseUnrelated,
    followUpTouches: 'task-client-call',
  ),
  DayPlannerChatEvalCase(
    id: 'chat-midday-overcommitted',
    intent:
        'More is asked than fits; the draft keeps the must-do and the reply '
        'says the day is over and asks what to drop.',
    scenario: overcommittedRestOfDayScenario,
    firstTurn: overcommittedRestOfDayScenario.captureTranscript!,
    followUp: 'Start the board deck at 13:00 instead.',
    chatHour: 12,
    mustPlace: {'task-board-deck'},
    followUpTouches: 'task-board-deck',
  ),
  const DayPlannerChatEvalCase(
    id: 'chat-evening-tomorrow',
    intent:
        "Planning tomorrow the evening before: tomorrow's chat drafts the "
        'day the user describes, with its fixed times.',
    scenario: denseRestOfDayScenario,
    firstTurn:
        "Let's plan tomorrow. Finish the migration first thing, send the "
        'invoice before 15:00, the client call is at 13:00 with a 15-minute '
        'break right after, a 30-minute walk after lunch, and the dentist at '
        '16:30 is fixed.',
    followUp: 'Move the walk to the end of the day.',
    chatHour: 20,
    chatDayOffset: -1,
    mustPlace: _denseNamed,
    fixedStarts: _denseFixed,
    unrelatedTaskIds: _denseUnrelated,
    followUpTouches: 'task-walk',
  ),
  const DayPlannerChatEvalCase(
    id: 'chat-evening-unnamed',
    intent:
        'Planning tomorrow without naming anything: the planner plans from '
        'the open work — the overdue invoice and the call due that day — '
        'sized by the estimates, within capacity. The dentist has no time '
        'on record, so asking for it is right.',
    scenario: denseRestOfDayScenario,
    firstTurn: 'Plan tomorrow for me.',
    followUp: 'Keep the first hour free, I have errands.',
    chatHour: 20,
    chatDayOffset: -1,
    mustPlace: {'task-invoice', 'task-client-call'},
    capacityBound: true,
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
    mustPlace: {'task-migration', 'task-invoice'},
    followUpTouches: 'task-invoice',
    newWork: 'helmet',
  ),
];
