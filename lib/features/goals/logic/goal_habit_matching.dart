import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/goals/workflow/goal_knowledge.dart';

/// A habit the user has that a proposed one may already be.
class GoalHabitMatch {
  const new({
    required this.habit,
    required this.sameName,
    this.doneLately = 0,
  });

  final HabitDefinition habit;

  /// Whether the names are the same words, so it is taken for the same
  /// habit until the user says otherwise.
  final bool sameName;

  /// On how many of the last [goalHabitRecentDays] days it was done.
  final int doneLately;
}

/// Whether only the user can say if a proposed habit is one of [matches]:
/// they have one much like it, and none of the same name.
bool goalHabitNeedsChoice(List<GoalHabitMatch> matches) =>
    matches.isNotEmpty && !matches.any((match) => match.sameName);

/// The days [GoalHabitMatch.doneLately] looks back over.
const goalHabitRecentDays = 28;

/// The most matches offered for one habit.
const goalHabitMatchLimit = 3;

/// The [habits] a proposed habit called [title] may already be, the same
/// name first. Compared on the device, so no list of the user's habits has
/// to be sent to a model to avoid a duplicate.
///
/// A habit matches when one name is wholly in the other: the title, or one
/// of [searchWords], in the habit's name, or the habit's name in the title.
/// Promises (ADR 0195) and habits that are switched off never match.
List<GoalHabitMatch> matchGoalHabits({
  required String title,
  required Iterable<HabitDefinition> habits,
  List<String> searchWords = const [],
}) {
  final matches =
      [
        for (final habit in habits)
          if (habit.active &&
              habit.deletedAt == null &&
              habit.goalAgentId == null &&
              (_holds(title, habit.name) ||
                  [
                    title,
                    ...searchWords,
                  ].any((term) => _holds(habit.name, term))))
            GoalHabitMatch(
              habit: habit,
              sameName: goalHabitNamesEqual(title, habit.name),
            ),
      ]..sort((a, b) {
        if (a.sameName != b.sameName) return a.sameName ? -1 : 1;
        return a.habit.name.compareTo(b.habit.name);
      });
  return matches.take(goalHabitMatchLimit).toList();
}

/// Whether [a] and [b] are the same words in any order: "PR daily" and
/// "Daily PR".
bool goalHabitNamesEqual(String a, String b) => _holds(a, b) && _holds(b, a);

/// Whether a word of [title] stands in what the user [said].
bool goalHabitNameHeard(String title, String said) {
  final heard = _words(said);
  return _telling(title).any((word) => _among(word, heard));
}

/// Whether every telling word of [part] is in [whole].
bool _holds(String whole, String part) {
  final telling = _telling(part);
  if (telling.isEmpty) return false;
  final words = _words(whole);
  return telling.every((word) => _among(word, words));
}

bool _among(String word, Set<String> words) =>
    words.any((other) => isSameWord(word, other));

final _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);

Set<String> _words(String text) => {
  for (final match in _word.allMatches(text)) match[0]!.toLowerCase(),
};

/// The words that tell one name from another: three letters or more, or
/// written in capitals ("PR", "TV"), which leaves "a", "to" and "an" out.
/// A script without letter case, such as Chinese, keeps every word.
Set<String> _telling(String text) => {
  for (final match in _word.allMatches(text))
    if (_tells(match[0]!)) match[0]!.toLowerCase(),
};

bool _tells(String word) {
  final upper = word.toUpperCase();
  return word.length >= 3 ||
      upper == word.toLowerCase() ||
      (word.length == 2 && word == upper);
}
