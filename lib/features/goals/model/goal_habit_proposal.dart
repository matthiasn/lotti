import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/goals/logic/goal_habit_matching.dart';
import 'package:lotti/features/goals/model/goal_checkin_day.dart';
import 'package:lotti/features/goals/workflow/goal_knowledge.dart';

/// How far back a proposal may mark days done: a quarter, which a sentence
/// such as "every day since October" reaches and a misread year does not.
const goalHabitBackfillDays = 90;

/// The longest habit name taken from a model.
const goalHabitTitleLimit = 60;

/// The argument that says the user wants a new habit although they have one
/// of this name.
const goalHabitAsNewArg = 'asNew';

/// One habit the coach proposes for a goal, or a change to one the user
/// has: how often a week, the days already done, and what checks it off.
///
/// The one shape every goal surface proposes habits in: the guided setup, a
/// scheduled run, a check-in and the chat. Nothing of it is written before
/// the user accepts it (`GoalHabitProposalService`).
class GoalHabitProposal {
  const new({
    required this.title,
    this.perWeek = 0,
    this.habitId,
    this.isMedicine = false,
    this.days = const [],
    this.daysSaid = '',
    this.searchWords = const [],
    this.checkedBy,
    this.suggested = false,
  });

  /// The proposal in a change item's arguments, or null when they name no
  /// habit.
  static GoalHabitProposal? fromArgs(Map<String, dynamic> args) {
    final title = args['title'];
    if (title is! String || title.trim().isEmpty) return null;
    AutoCompleteRule? checkedBy;
    if (args['checkedBy'] case final Map<dynamic, dynamic> rule) {
      try {
        checkedBy = AutoCompleteRule.fromJson(Map<String, dynamic>.from(rule));
      } on Object {
        // A rule this build cannot read leaves the habit to be checked off
        // by hand.
      }
    }
    return GoalHabitProposal(
      title: title.trim(),
      perWeek: _perWeek(args['perWeek']),
      habitId: switch (args['habitId']) {
        final String id when id.isNotEmpty => id,
        _ => null,
      },
      isMedicine: args['isMedicine'] == true,
      days: [
        if (args['days'] case final List<dynamic> days)
          for (final day in days) ?parseGoalDay(day),
      ],
      daysSaid: switch (args['daysSaid']) {
        final String said => said,
        _ => '',
      },
      searchWords: _strings(args['searchWords']),
      checkedBy: checkedBy,
    );
  }

  final String title;

  /// How many days a week it is done, 1 to 7; 0 leaves a habit the goal
  /// already counts as it is.
  final int perWeek;

  /// The habit the user has that this means; null for a new one.
  final String? habitId;

  /// Taking a medicine: see `HabitDefinition.isMedicine`.
  final bool isMedicine;

  /// The days it was already done on, oldest first, as local dates.
  final List<DateTime> days;

  /// The words [days] were read from ("every day for the past two weeks"),
  /// shown beside them so the user can check the reading.
  final String daysSaid;

  /// Other names the habit may go by among the user's own.
  final List<String> searchWords;

  /// The measurement or the medication doses that check it off by
  /// themselves; null for one checked off by hand. Chosen by the user or
  /// mapped from a measurable they chose, never made up by the model.
  final AutoCompleteRule? checkedBy;

  /// The coach's idea rather than the user's own commitment.
  final bool suggested;

  /// Whether [other] is the same habit: the one the user has, or one of the
  /// same name.
  bool sameHabit(GoalHabitProposal other) =>
      (habitId != null && habitId == other.habitId) ||
      goalHabitNamesEqual(title, other.title);

  /// This proposal for the habit with [id], which the user has.
  GoalHabitProposal linkedTo(String id) => _forHabit(id);

  /// This proposal for a new habit.
  GoalHabitProposal unlinked() => _forHabit(null);

  GoalHabitProposal _forHabit(String? id) => GoalHabitProposal(
    title: title,
    perWeek: perWeek,
    habitId: id,
    isMedicine: isMedicine,
    days: days,
    daysSaid: daysSaid,
    searchWords: searchWords,
    checkedBy: checkedBy,
    suggested: suggested,
  );

  /// What the user left of this proposal, as the choices a change item is
  /// confirmed with (`AgentToolRegistry.confirmTimeChoices`): every argument,
  /// null for one that is no longer there.
  Map<String, Object?> toChoices() => {
    for (final name in const [
      'perWeek',
      'habitId',
      'isMedicine',
      'days',
      'daysSaid',
      'searchWords',
      'checkedBy',
    ])
      name: null,
    ...toArgs(),
    if (habitId == null) goalHabitAsNewArg: true,
  };

  /// The arguments a pending change item stores.
  Map<String, dynamic> toArgs() => {
    'title': title,
    if (perWeek > 0) 'perWeek': perWeek,
    'habitId': ?habitId,
    if (isMedicine) 'isMedicine': true,
    if (days.isNotEmpty) 'days': [for (final day in days) goalDayKey(day)],
    if (daysSaid.isNotEmpty) 'daysSaid': daysSaid,
    if (searchWords.isNotEmpty) 'searchWords': searchWords,
    'checkedBy': ?checkedBy?.toJson(),
  };
}

/// The fields of a proposed habit in a model's tool call, shared by every
/// tool that proposes one.
const Map<String, dynamic> goalHabitFields = {
  'title': {
    'type': 'string',
    'description':
        'The activity in two to five words, in their language, specific '
        'enough to tell it from their other habits (for example "Publish an '
        'iOS release"). No count, no dates.',
  },
  'timesPerWeek': {
    'type': 'integer',
    'description':
        'How many days a week it is done, 1 to 7: 7 for every day or "at '
        'least one a day", 5 for every weekday, 1 for once a week. Take what '
        'the user said; without a count, suggest a modest one.',
  },
  'countQuote': {
    'type': 'string',
    'description':
        'Their own words that say what is done and how often, copied '
        'exactly (for example "at least one PR a day"). Empty when the '
        'count is your suggestion.',
  },
  'medicine': {
    'type': 'boolean',
    'description': 'True for taking a medicine, a tablet or an injection.',
  },
  'searchWords': {
    'type': 'array',
    'items': {'type': 'string'},
    'description':
        'Up to five short names this habit may already have in their list, '
        'each enough to recognise it on its own (for example "PR", "pull '
        'request"). They are compared on the device to avoid duplicates.',
  },
  'doneDays': {
    'type': 'array',
    'items': {'type': 'string'},
    'description':
        'Single days they said they already did it, as YYYY-MM-DD. Only '
        'days they named; nothing for a plan.',
  },
  'doneFrom': {
    'type': 'string',
    'description':
        'The first day, YYYY-MM-DD, of a stretch they said they did it on '
        'every day ("every day for the past two weeks", "all of last week").',
  },
  'doneTo': {
    'type': 'string',
    'description': 'The last day of that stretch, YYYY-MM-DD.',
  },
  'doneQuote': {
    'type': 'string',
    'description':
        'Their own words that say on which days they did it, copied '
        'exactly.',
  },
};

/// The habit in a model's [json] ([goalHabitFields]), or null without a
/// name. [today] bounds the days: none is in the future or further back
/// than [goalHabitBackfillDays].
///
/// With [said], what the user said, code decides what is theirs: days whose
/// quote does not stand in it are dropped rather than offered as history,
/// and a count without a quote makes the habit the coach's suggestion.
GoalHabitProposal? parseGoalHabit(
  Map<String, dynamic> json, {
  required DateTime today,
  String? said,
}) {
  final title = _string(json['title'], limit: goalHabitTitleLimit);
  if (title.isEmpty) return null;
  final perWeek = _perWeek(json['timesPerWeek']);
  final countQuote = _string(json['countQuote']);
  final doneQuote = _string(json['doneQuote']);
  final days = said == null || standsInWords(doneQuote, said)
      ? _doneDays(json, today)
      : const <DateTime>[];
  return GoalHabitProposal(
    title: title,
    perWeek: perWeek,
    isMedicine: json['medicine'] == true,
    days: days,
    daysSaid: days.isEmpty ? '' : doneQuote,
    searchWords: _strings(json['searchWords']).take(5).toList(),
    suggested:
        said != null &&
        !(standsInWords(countQuote, said) &&
            _countMatches(countQuote, perWeek) &&
            goalHabitNameHeard(title, said)),
  );
}

List<DateTime> _doneDays(Map<String, dynamic> json, DateTime today) {
  final last = DateTime(today.year, today.month, today.day);
  final first = DateTime(
    last.year,
    last.month,
    last.day - goalHabitBackfillDays + 1,
  );
  final days = <DateTime>{
    if (json['doneDays'] case final List<dynamic> named)
      for (final day in named) ?parseGoalDay(day),
  };
  final from = parseGoalDay(json['doneFrom']);
  final to = parseGoalDay(json['doneTo']);
  if (from != null && to != null && !to.isBefore(first)) {
    final start = from.isBefore(first) ? first : from;
    final end = to.isAfter(last) ? last : to;
    // By calendar day, not by 24 hours: a clock change makes a day longer.
    for (
      var day = start;
      !day.isAfter(end);
      day = DateTime(day.year, day.month, day.day + 1)
    ) {
      days.add(day);
    }
  }
  return days
      .where((day) => !day.isBefore(first) && !day.isAfter(last))
      .toList()
    ..sort();
}

/// Whether [quote] allows a count of [perWeek]: the digits in it, if any,
/// hold it, or it is every day and the quote says one ("1 PR a day").
// shortcut: only digits are compared, so "twice" beside a count of 3 is
// believed; compare number words per language if a model ever does that.
bool _countMatches(String quote, int perWeek) {
  final counts = {
    for (final match in _weeklyCount.allMatches(quote)) int.parse(match[0]!),
  };
  return counts.isEmpty ||
      counts.contains(perWeek) ||
      (perWeek == 7 && counts.contains(1));
}

/// A count of 1 to 7 on its own, not a digit of "8,000" or "10".
final _weeklyCount = RegExp(r'(?<!\d|\d[.,])[1-7](?!\d|[.,]\d)');

int _perWeek(Object? value) => switch (value) {
  final num count when count >= 1 && count <= 7 => count.toInt(),
  _ => 0,
};

String _string(Object? value, {int limit = 160}) {
  if (value is! String) return '';
  final trimmed = value.trim();
  return trimmed.length <= limit ? trimmed : trimmed.substring(0, limit);
}

List<String> _strings(Object? value) => [
  if (value is List)
    for (final item in value.whereType<String>())
      if (item.trim().isNotEmpty) item.trim(),
];
