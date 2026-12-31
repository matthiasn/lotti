/// The simulated coach: a handful of rules that stand in for the language
/// model, so the prototype runs without one.
///
/// shortcut: knows the example resolutions, English and simple corrections,
/// replace with `propose_goal_setup` when a route is built for real.
library;

import 'package:lotti/features/goals/logic/goal_habit_matching.dart';

import 'plan.dart';
import 'recipes.dart';

/// A stretch of the user's words that ended up in the plan.
/// `sets` names what it decided, so that a later word on the same thing
/// takes its place.
typedef Heard = ({int start, int end, String? sets});

/// What the coach made of one thing said.
class Reply {
  final List<Heard> heard = [];

  /// What changed, in words, for a route that answers.
  final List<String> changes = [];

  /// Days said to be done with no habit named while there are several.
  List<DateTime> daysOfWhich = [];
  String daysSaid = '';
  bool wantsStart = false;
}

const _numbers = {
  'once': 1, 'one': 1, 'twice': 2, 'two': 2, 'three': 3, 'four': 4,
  'five': 5, 'six': 6, 'seven': 7, //
};
const _weekdayNames = [
  'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday',
  'sunday', //
];

final _often = RegExp(
  r'\b(?:every (?:single )?(?:day|morning|evening)|daily|each day'
  '|(?:on )?weekdays|(?:from )?monday (?:to|through) friday'
  '|(?:on )?(once|twice|one|two|three|four|five|six|seven|[1-7])'
  '(?: days?| times?)?(?: an?| per| each| every) week'
  r'|(once|twice|one|two|three|four|five|six|seven|[1-7]) (?:days|times))\b',
  caseSensitive: false,
);
final _amount = RegExp(
  r'\b(\d{1,4})\s*(?:push|press|ml|reps|glasses)',
  caseSensitive: false,
);
final _promise = RegExp(
  r"\bwhen(?:ever)? (.+?),? i(?:'ll| will)? (?!want)(.+)",
  caseSensitive: false,
);
final _past = RegExp(
  r'\b(already|did|done|was|have been|walked|flossed)\b',
  caseSensitive: false,
);
final _lately = RegExp(
  'every day (?:for|in) the (?:past|last) (?:(two) )?weeks?',
  caseSensitive: false,
);
final _obstacle = RegExp(
  r'\b(too tired|too busy|no time|forget|hard to|gets in the way)\b',
  caseSensitive: false,
);
final _want = RegExp(
  r"\bi(?: want|'d like| would like)(?: to)? (.+?)(?=[,.!]|$)",
  caseSensitive: false,
);
final _named = RegExp(
  r'\bno [a-z -]+?(?= from\b| on\b| every\b| monday\b|[,.!]|$)',
  caseSensitive: false,
);
final _moment = RegExp(
  r'\b(?:after|before) (?:getting up|coffee|breakfast|the shower|work|lunch|dinner|bed)\b',
  caseSensitive: false,
);
final _drop = RegExp(
  r'\b(remove|drop|leave out|without|skip)\b',
  caseSensitive: false,
);
final _start = RegExp(
  r"^(yes|start|go|let's go|looks good|ok(ay)?)\b[^a-z]*(start)?[^a-z]*$",
  caseSensitive: false,
);

String _capital(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// Reads [text] into [plan].
Reply listen(String text, Plan plan, DateTime today) {
  final reply = Reply();
  if (_start.hasMatch(text.trim())) {
    reply.wantsStart = true;
    return reply;
  }
  for (final part in RegExp('[^.!?]+').allMatches(text)) {
    _listenTo(part[0]!, part.start, plan, today, reply);
  }
  if (plan.habits.isEmpty) {
    // Nothing known in it: the user's own words are the habit.
    var words = text.trim().replaceAll(RegExp(r'[.!?]+$'), '');
    final often = _often.firstMatch(words);
    final habit = PlanHabit(title: words, small: 'Two minutes of it')
      ..suggestedCount = often == null
      ..moments = ['In the morning', 'After lunch', 'After dinner'];
    if (often != null) {
      _setOften(habit, often);
      words = words.replaceRange(often.start, often.end, '');
    }
    words = words
        .replaceFirst(
          RegExp("^i(?: want|'d like)(?: to)? ", caseSensitive: false),
          '',
        )
        .trim();
    words = words
        .split(RegExp('[.!?]'))
        .first
        .replaceAll(RegExp(r'[,\s]+$'), '');
    habit.title = _capital(
      words.length > 60 ? '${words.substring(0, 57).trim()}…' : words,
    );
    plan.habits.add(habit);
    if (plan.title.isEmpty) plan.title = habit.title;
    reply.changes.add(habit.title);
    reply.heard.add((start: 0, end: text.length, sets: null));
  }
  return reply;
}

void _listenTo(
  String said,
  int at,
  Plan plan,
  DateTime today,
  Reply reply,
) {
  void heard(Match match, [String? sets]) => reply.heard.add((
    start: at + match.start,
    end: at + match.end,
    sets: sets,
  ));

  final often = _often.allMatches(said).toList();

  if (_promise.firstMatch(said) case final match?) {
    plan
      ..promiseWhen = 'When ${match[1]!}'
      ..promiseThen = 'I ${match[2]!.trim()}';
    reply.changes.add('${plan.promiseWhen}: ${plan.promiseThen}');
    heard(match);
    return;
  }
  if (_past.hasMatch(said)) {
    final days = _days(said, today);
    if (days.isNotEmpty) {
      heard(RegExp('.+').firstMatch(said)!);
      final habit = _about(said, plan);
      if (habit == null) {
        reply
          ..daysOfWhich = days
          ..daysSaid = said.trim();
      } else {
        habit
          ..days = {...habit.days, ...days}.toList()
          ..daysSaid = said.trim();
        habit.days.sort();
        reply.changes.add('${habit.title}: ${days.length} days already done');
      }
      return;
    }
  }
  if (_obstacle.hasMatch(said)) {
    plan.obstacle = said.trim();
    final evening = RegExp('evening|night').hasMatch(said.toLowerCase());
    if (evening) {
      for (final habit in plan.habits) {
        habit.moments = [
          for (final moment in habit.moments)
            if (!RegExp('bed|dinner').hasMatch(moment)) moment,
        ];
      }
    }
    heard(RegExp('.+').firstMatch(said)!);
    return;
  }
  if (plan.habits.length > 1 && _drop.hasMatch(said)) {
    final habit = _about(said, plan);
    if (habit != null) {
      plan.habits.remove(habit);
      reply.changes.add('${habit.title} is out');
      heard(RegExp('.+').firstMatch(said)!);
      return;
    }
  }

  // The habits it names, in the order they come.
  final named = <({Match match, RecipeHabit habit, Recipe? recipe})>[
    for (final recipe in recipes)
      for (final habit in recipe.habits)
        if (RegExp(habit.hears, caseSensitive: false).firstMatch(said)
            case final match?)
          (match: match, habit: habit, recipe: recipe),
  ];
  if (named.isEmpty &&
      !plan.habits.any((habit) => habit.title.endsWith('walk'))) {
    final match = RegExp(
      plainWalk.hears,
      caseSensitive: false,
    ).firstMatch(said);
    // "I want to walk more" is the goal; the walks may follow.
    if (match != null && !said.contains('more')) {
      named.add((match: match, habit: plainWalk, recipe: recipes[1]));
    }
  }
  named.sort((a, b) => a.match.start.compareTo(b.match.start));

  if (plan.title.isEmpty) {
    if (_want.firstMatch(said) case final want?) {
      final goal = want[1]!;
      final plain = !_often.hasMatch(goal) && !_amount.hasMatch(goal);
      plan.title = plain
          ? _capital(goal)
          : (named.firstOrNull?.recipe?.goal ?? _capital(goal));
      if (plain) heard(want);
    } else if (named.firstOrNull?.recipe case final recipe?) {
      plan.title = recipe.goal;
    }
  }

  void takeMoment(PlanHabit habit) {
    final moment = _moment.firstMatch(said);
    if (moment == null) return;
    habit.moment = _capital(moment[0]!.toLowerCase());
    heard(moment, '${habit.small} moment');
    reply.changes.add('${habit.title}: ${habit.moment!.toLowerCase()}');
  }

  if (named.isEmpty) {
    // A correction: "make it four times a week".
    final habit = _about(said, plan);
    if (habit == null) return;
    if (often.isNotEmpty) {
      _setOften(habit, often.first);
      heard(often.first, '${habit.small} often');
      reply.changes.add('${habit.title}: ${oftenWords(habit)}');
    }
    final amount = _amount.firstMatch(said);
    if (amount != null) habit.amount = int.parse(amount[1]!);
    takeMoment(habit);
    return;
  }

  for (final (index, mention) in named.indexed) {
    final recipe = mention.habit;
    var habit = plan.habits.where((habit) => _same(habit, recipe)).firstOrNull;
    final known = habit != null;
    if (habit == null) {
      habit = recipe.toHabit();
      plan.habits.add(habit);
      reply.changes.add(habit.title);
    }
    final next = index + 1 < named.length
        ? named[index + 1].match.start
        : said.length;
    final previous = index == 0 ? 0 : named[index - 1].match.end;
    final count =
        often
            .where((o) => o.start >= mention.match.end && o.end <= next)
            .firstOrNull ??
        often
            .where((o) => o.start >= previous && o.end <= mention.match.start)
            .lastOrNull;
    if (count != null) {
      final before = oftenWords(habit);
      _setOften(habit, count);
      heard(count, '${habit.small} often');
      if (known && before != oftenWords(habit)) {
        reply.changes.add('${habit.title}: ${oftenWords(habit)}');
      }
    }
    if (_amount.firstMatch(said) case final amount?
        when recipe.amount != null) {
      habit.amount = int.parse(amount[1]!);
      heard(amount);
    }
    final own = _named.firstMatch(said);
    if (own != null && recipe.title.startsWith('No ')) {
      habit.title = _capital(own[0]!);
      heard(own);
    } else {
      heard(mention.match);
    }
  }
  if (named.length == 1) {
    takeMoment(plan.habits.firstWhere((own) => _same(own, named.first.habit)));
  }
  if (RegExp('see the number go up|number go(?:es)? up').firstMatch(said)
      case final wish?) {
    heard(wish);
  }
}

bool _same(PlanHabit habit, RecipeHabit recipe) =>
    habit.searchWords.isNotEmpty &&
    habit.small == recipe.small &&
    habit.unit == recipe.unit;

void _setOften(PlanHabit habit, Match often) {
  final words = often[0]!.toLowerCase();
  final weekdays = words.contains('monday') || words.contains('weekday');
  final number = often[1] ?? often[2];
  habit
    ..suggestedCount = false
    ..weekdays = weekdays ? {1, 2, 3, 4, 5} : {}
    ..perWeek = weekdays
        ? 5
        : number == null
        ? 7
        : _numbers[number.toLowerCase()] ?? int.parse(number);
}

/// The one habit [said] is about: the only one there is, or the one that
/// shares most words with it. Null when that is a tie.
PlanHabit? _about(String said, Plan plan) {
  if (plan.habits.length <= 1) return plan.habits.firstOrNull;
  int shared(PlanHabit habit) => [
    for (final word in habit.title.split(' '))
      if (goalHabitNameHeard(word, said)) word,
  ].length;
  final ranked = [...plan.habits]
    ..sort((a, b) => shared(b).compareTo(shared(a)));
  return shared(ranked[0]) > shared(ranked[1]) ? ranked[0] : null;
}

/// The past days [said] names, never a day it does not.
List<DateTime> _days(String said, DateTime today) {
  DateTime ago(int days) => DateTime(today.year, today.month, today.day - days);
  final lately = _lately.firstMatch(said);
  if (lately != null) {
    return [
      for (var day = lately[1] == null ? 7 : 14; day > 0; day--) ago(day),
    ];
  }
  final words = said.toLowerCase();
  return [
    for (final (index, name) in _weekdayNames.indexed)
      if (words.contains(name)) ago((today.weekday - index - 2) % 7 + 1),
    if (words.contains('yesterday')) ago(1),
    if (words.contains('today')) today,
  ]..sort();
}

const _short = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// How often, as the user put it: named weekdays stay named.
String oftenWords(PlanHabit habit) {
  if (habit.weekdays.isNotEmpty) {
    final days = habit.weekdays.toList()..sort();
    if (days.join() == '12345') return 'Monday to Friday';
    return days.map((day) => _short[day - 1]).join(', ');
  }
  return switch (habit.perWeek) {
    7 => 'Every day',
    1 => 'Once a week',
    final count => '$count times a week',
  };
}

/// "Mon, Tue and Wed", or a count once there are too many to read.
String dayWords(List<DateTime> days) {
  if (days.length > 4) return '${days.length} days';
  final names = [for (final day in days) _short[day.weekday - 1]];
  return names.length < 2
      ? names.join()
      : '${names.take(names.length - 1).join(', ')} and ${names.last}';
}
