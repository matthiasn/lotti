import 'package:flutter_test/flutter_test.dart';

import '../../../prototypes/goal_setup/coach.dart';
import '../../../prototypes/goal_setup/phone.dart';
import '../../../prototypes/goal_setup/plan.dart';
import '../../../prototypes/goal_setup/session.dart';

void main() {
  (Phone, Plan) planned(int example, {int says = 1}) {
    final phone = Phone(returning: true);
    final plan = Plan();
    for (final words in examples[example].says.take(says)) {
      listen(words, plan, phone.today);
    }
    return (phone, plan);
  }

  test('a linked habit keeps its history and is not made twice', () {
    final (phone, plan) = planned(0, says: 2);
    final before = phone.habits.length;
    plan.habits[0].habitId = 'walk';
    plan.habits[1].asNew = true;
    phone.start(plan);
    expect(phone.habits.length, before + 1);
    final [morning, evening] = phone.goal!.habits;
    // Fifty-seven recorded and three quoted, two of them the same days.
    expect(phone.total(morning.id), 58);
    expect(phone.total(evening.id), 0);
    expect(phone.goal!.asked.first.habitId, 'walk');
    expect(phone.goal!.asked.first.perWeek, 5);
    expect(phone.goal!.asked.last.perWeek, 3);
  });

  // Three days have press-ups on them already, none with the whole 30.
  test('any amount ticks the habit; the whole one only when asked for', () {
    for (final (whole, first, second) in [(false, 4, 4), (true, 0, 1)]) {
      final (phone, plan) = planned(3);
      plan.habits.single
        ..numberId = 'press-ups'
        ..wholeAmount = whole;
      phone.start(plan);
      final habit = phone.goal!.habits.single;
      phone.log(habit, 5);
      expect(phone.total(habit.id), first, reason: 'whole: $whole');
      phone.log(habit, 25);
      expect(phone.total(habit.id), second, reason: 'whole: $whole');
      expect(phone.sum('press-ups'), 60);
    }
  });

  test('a day without never lowers the total', () {
    final (phone, plan) = planned(2);
    phone.start(plan);
    final habit = phone.goal!.habits.single;
    phone
      ..pass(14, keeping: true)
      ..pass(1);
    final total = phone.total(habit.id);
    phone.pass(30);
    expect(phone.total(habit.id), total);
    expect(total, 10);
    expect(phone.fullWeeks(habit.id, 5), greaterThan(0));
    expect(phone.daysSince(habit.id), greaterThan(27));
  });

  test('a copy is not touched by what happens next', () {
    final (phone, plan) = planned(3);
    final copy = phone.copy();
    phone
      ..start(plan)
      ..log(phone.goal!.habits.single, 5);
    expect(copy.goal, isNull);
    expect(copy.measurables.length, 4);
    expect(copy.sum('press-ups'), 30);
  });
}
