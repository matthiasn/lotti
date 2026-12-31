/// The ready-made habits. They live on the phone: using one tells nobody.
library;

import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import 'plan.dart';

class RecipeHabit {
  const new({
    required this.title,
    required this.hears,
    required this.perWeek,
    required this.small,
    this.weekdays = const {},
    this.moments = const [],
    this.searchWords = const [],
    this.amount,
    this.unit = '',
    this.outcome,
  });

  final String title;

  /// What in the user's words means this habit.
  final String hears;
  final int perWeek;
  final Set<int> weekdays;
  final List<String> moments;
  final String small;
  final List<String> searchWords;
  final num? amount;
  final String unit;

  /// What gets better, asked once a week where a count of days cannot tell.
  final String? outcome;

  PlanHabit toHabit() => PlanHabit(
    title: title,
    perWeek: perWeek,
    weekdays: weekdays,
    moments: moments,
    small: small,
    searchWords: searchWords,
    amount: amount,
    unit: unit,
    outcome: outcome,
    suggestedCount: true,
  );
}

class Recipe {
  const new({
    required this.goal,
    required this.line,
    required this.icon,
    required this.habits,
    this.craving = false,
  });

  final String goal;
  final String line;
  final IconData icon;
  final List<RecipeHabit> habits;

  /// Whether a plan for the craving helps more than a time of day.
  final bool craving;
}

const _weekdays = {1, 2, 3, 4, 5};

const recipes = [
  Recipe(
    goal: 'Less sugar',
    line: 'No sweets, Monday to Friday',
    icon: LottiIcons.eco,
    craving: true,
    habits: [
      RecipeHabit(
        title: 'No sweets or sugary drinks',
        hears: r'\b(sugar\w*|sweets?)\b',
        perWeek: 5,
        weekdays: _weekdays,
        small: 'Swap one sweet thing for fruit',
        outcome: 'Cravings, compared with last week?',
        searchWords: ['No sweets', 'No sugar'],
      ),
    ],
  ),
  Recipe(
    goal: 'Walk more',
    line: 'A morning walk, an evening walk, or both',
    icon: LottiIcons.walk,
    habits: [
      RecipeHabit(
        title: 'Morning walk',
        hears: r'\bmorning walks?\b|\bwalks? in the morning\b',
        perWeek: 3,
        moments: ['After coffee', 'After breakfast', 'On the way to work'],
        small: 'To the corner and back',
        searchWords: ['Walk'],
      ),
      RecipeHabit(
        title: 'Evening walk',
        hears: r'\bevening walks?\b|\bwalks? in the evening\b',
        perWeek: 2,
        moments: ['After work', 'After dinner'],
        small: 'Once around the block',
        searchWords: ['Walk'],
      ),
    ],
  ),
  Recipe(
    goal: 'Healthy gums',
    line: 'Floss five times a week',
    icon: LottiIcons.moodGood,
    habits: [
      RecipeHabit(
        title: 'Floss',
        hears: r'\bfloss\w*\b',
        perWeek: 5,
        moments: ['After brushing', 'After breakfast', 'Before bed'],
        small: 'One tooth',
        outcome: 'Bleeding when you floss, compared with last week?',
        searchWords: ['Flossing', 'Dental floss'],
      ),
    ],
  ),
  Recipe(
    goal: 'Get stronger',
    line: 'Push-ups, and a number that grows',
    icon: LottiIcons.fitness,
    habits: [
      RecipeHabit(
        title: 'Push-ups',
        hears: r'\b(push|press)[- ]?ups?\b',
        perWeek: 7,
        amount: 10,
        unit: 'reps',
        moments: ['After getting up', 'Before the shower', 'After work'],
        small: 'Just one',
        searchWords: ['Press-ups', 'Pushups'],
      ),
    ],
  ),
  Recipe(
    goal: 'Go to the gym',
    line: 'Two visits a week',
    icon: LottiIcons.running,
    habits: [
      RecipeHabit(
        title: 'Go to the gym',
        hears: r'\bgym\b',
        perWeek: 2,
        moments: ['Before work', 'After work'],
        small: 'Shoes on, ten minutes',
        searchWords: ['Gym'],
      ),
    ],
  ),
  Recipe(
    goal: 'Drink more water',
    line: 'A glass with every meal',
    icon: LottiIcons.measure,
    habits: [
      RecipeHabit(
        title: 'Drink water',
        hears: r'\bwater\b',
        perWeek: 7,
        amount: 750,
        unit: 'ml',
        moments: ['With every meal', 'After getting up'],
        small: 'One glass',
        searchWords: ['Water'],
      ),
    ],
  ),
];

/// "Walk" said with no time of day.
const plainWalk = RecipeHabit(
  title: 'Walk',
  hears: r'\bwalk\w*\b',
  perWeek: 3,
  moments: ['After breakfast', 'After lunch', 'After dinner'],
  small: 'To the corner and back',
);
