/// What a route builds up before anything is made: the goal and its habits.
///
/// The habit is production's [GoalHabitProposal] plus the parts the review
/// found missing from it. Those are listed at [PlanHabit.notInProposal], so
/// the gap between the prototype and the app stays visible.
library;

import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/goals/logic/goal_habit_matching.dart';
import 'package:lotti/features/goals/model/goal_habit_proposal.dart';

import 'phone.dart';

/// One habit of the plan, edited in place until the user starts.
class PlanHabit {
  new({
    required this.title,
    this.perWeek = 3,
    this.weekdays = const {},
    this.days = const [],
    this.daysSaid = '',
    this.searchWords = const [],
    this.habitId,
    this.asNew = false,
    this.moment,
    this.moments = const [],
    this.small,
    this.amount,
    this.unit = '',
    this.wholeAmount = false,
    this.numberId,
    this.numberSettled = false,
    this.suggestedCount = false,
    this.outcome,
  });

  String title;
  int perWeek;

  /// The weekdays it is meant for, 1 (Monday) to 7; empty for any days.
  Set<int> weekdays;
  List<DateTime> days;
  String daysSaid;
  List<String> searchWords;

  /// The habit on the phone this one is; null for a new one.
  String? habitId;

  /// Whether the user said it is a new one although they have one like it.
  bool asNew;

  /// When in the day it is done, as "After breakfast".
  String? moment;
  List<String> moments;

  /// The version that counts on a hard day.
  String? small;

  /// How much is aimed for, in [unit]; null for a habit that is only done.
  num? amount;
  String unit;

  /// Whether only the whole [amount] ticks the habit; otherwise any does.
  bool wholeAmount;

  /// The measurable on the phone the number is kept in; null makes one.
  String? numberId;

  /// Whether the user has said where the number is kept.
  bool numberSettled;

  /// Whether [perWeek] is the prototype's idea and not the user's words.
  bool suggestedCount;

  /// What gets better, asked once a week where a count of days cannot tell.
  String? outcome;

  /// Whether a good day is one without, as "No sweets".
  bool get avoids => title.toLowerCase().startsWith('no ');

  /// What [toProposal] cannot carry today.
  List<String> get notInProposal => [
    if (weekdays.isNotEmpty) 'which weekdays',
    if (moment != null) 'the moment (today only as a separate promise)',
    if (small != null) 'the hard-day version',
    if (amount != null && numberId == null) 'a new measurable',
    if (amount != null && !wholeAmount) 'an aim that does not gate the tick',
  ];

  PlanHabit copy() => PlanHabit(
    title: title,
    perWeek: perWeek,
    weekdays: weekdays,
    days: days,
    daysSaid: daysSaid,
    searchWords: searchWords,
    habitId: habitId,
    asNew: asNew,
    moment: moment,
    moments: moments,
    small: small,
    amount: amount,
    unit: unit,
    wholeAmount: wholeAmount,
    numberId: numberId,
    numberSettled: numberSettled,
    suggestedCount: suggestedCount,
    outcome: outcome,
  );

  /// This habit as the app would be asked to make it.
  GoalHabitProposal toProposal() => GoalHabitProposal(
    title: title,
    perWeek: perWeek,
    habitId: habitId,
    days: days,
    daysSaid: daysSaid,
    searchWords: searchWords,
    checkedBy: numberId == null
        ? null
        : AutoCompleteRule.measurable(
            dataTypeId: numberId!,
            minimum: wholeAmount ? amount : null,
          ),
    suggested: suggestedCount,
  );
}

/// The goal as it stands: nothing in it exists before the user starts it.
class Plan {
  new({
    this.title = '',
    List<PlanHabit>? habits,
    this.promiseWhen,
    this.promiseThen,
    this.obstacle,
    this.askedWhen = false,
  }) : habits = habits ?? [];

  String title;
  List<PlanHabit> habits;
  String? promiseWhen;
  String? promiseThen;

  /// What gets in the way, in the user's words.
  String? obstacle;

  /// Whether the user was asked for a moment, answered or not.
  bool askedWhen;

  Plan copy() => Plan(
    title: title,
    habits: [for (final habit in habits) habit.copy()],
    promiseWhen: promiseWhen,
    promiseThen: promiseThen,
    obstacle: obstacle,
    askedWhen: askedWhen,
  );

  /// The habits on [phone] that [habit] may be, without those another habit
  /// of this plan already is: one habit cannot stand for two walks.
  List<GoalHabitMatch> matches(PlanHabit habit, Phone phone) {
    final taken = {
      for (final other in habits)
        if (!identical(other, habit)) ?other.habitId,
    };
    return [
      for (final match in matchGoalHabits(
        title: habit.title,
        searchWords: habit.searchWords,
        habits: phone.habits,
      ))
        if (!taken.contains(match.habit.id))
          GoalHabitMatch(
            habit: match.habit,
            sameName: match.sameName,
            doneLately: phone.doneLately(match.habit.id),
          ),
    ];
  }

  /// Whether only the user can say if [habit] is one they have. One habit on
  /// the phone is asked about once at a time: the evening walk waits until
  /// the user has said whether "Walk" is the morning one.
  bool asksWhichHabit(PlanHabit habit, Phone phone) {
    bool open(PlanHabit own) =>
        own.habitId == null &&
        !own.asNew &&
        goalHabitNeedsChoice(matches(own, phone));
    if (!open(habit)) return false;
    final about = matches(habit, phone).first.habit.id;
    return !habits
        .takeWhile((other) => !identical(other, habit))
        .any(
          (other) =>
              open(other) && matches(other, phone).first.habit.id == about,
        );
  }

  /// The measurables on [phone] that may already hold [habit]'s number:
  /// those named exactly as the habit or one of its other names.
  List<MeasurableDataType> numbers(PlanHabit habit, Phone phone) => [
    if (habit.amount != null)
      for (final measurable in phone.measurables)
        if ([
          habit.title,
          ...habit.searchWords,
        ].any((name) => goalHabitNamesEqual(name, measurable.displayName)))
          measurable,
  ];

  /// How many choices are left before the plan can start.
  int openChoices(Phone phone) => habits.fold(
    0,
    (open, habit) => open + (asksWhichHabit(habit, phone) ? 1 : 0),
  );

  /// Takes a habit of the very same name for the one the user has, as the
  /// app does (ADR 0215), and keeps a number where the user keeps it already.
  /// The plan says so, and the habit's sheet changes it.
  void linkSameNames(Phone phone) {
    for (final habit in habits) {
      if (!habit.numberSettled) {
        habit.numberId = numbers(habit, phone).firstOrNull?.id;
      }
      if (habit.habitId != null || habit.asNew) continue;
      final same = matches(habit, phone).where((match) => match.sameName);
      if (same.isNotEmpty) habit.habitId = same.first.habit.id;
    }
  }
}
