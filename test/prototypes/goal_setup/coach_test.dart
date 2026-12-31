import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../prototypes/goal_setup/coach.dart';
import '../../../prototypes/goal_setup/phone.dart';
import '../../../prototypes/goal_setup/plan.dart';
import '../../../prototypes/goal_setup/session.dart';

void main() {
  final phone = Phone(returning: true);

  Plan hear(List<String> says) {
    final plan = Plan();
    for (final words in says) {
      listen(words, plan, phone.today);
    }
    return plan..linkSameNames(phone);
  }

  test('keeps two walks apart, each with its own frequency and days', () {
    final plan = hear(examples[0].says.take(2).toList());
    expect(plan.title, 'Walk more');
    expect(
      [for (final h in plan.habits) (h.title, h.perWeek, h.days.length)],
      [('Morning walk', 5, 3), ('Evening walk', 3, 0)],
    );
    expect(plan.habits.first.days, [
      DateTime(2026, 12, 28),
      DateTime(2026, 12, 29),
      DateTime(2026, 12, 30),
    ]);
    expect(plan.openChoices(phone), 1, reason: 'one Walk, one question');
    plan.habits.first.asNew = true;
    expect(plan.openChoices(phone), 1, reason: 'then it may be the evening');
    plan.habits.first
      ..asNew = false
      ..habitId = 'walk';
    expect(
      plan.openChoices(phone),
      0,
      reason: 'one Walk cannot also be the evening walk',
    );
  });

  test('changes only the habit a correction names', () {
    final plan = hear(examples[0].says);
    expect([for (final h in plan.habits) h.perWeek], [5, 2]);
  });

  test('keeps Monday to Friday and the user’s own name for it', () {
    final plan = hear(examples[1].says);
    final habit = plan.habits.single;
    expect(plan.title, 'Cut out sugar this year');
    expect(habit.title, 'No sweets or sugary drinks');
    expect(oftenWords(habit), 'Monday to Friday');
    expect(plan.promiseWhen, 'When the craving comes in the afternoon');
    expect(plan.promiseThen, 'I eat an apple');
    expect(plan.asksWhichHabit(habit, phone), isTrue);
  });

  test('uses the obstacle: no evening moment is offered any more', () {
    final plan = hear(examples[2].says);
    expect(plan.title, 'Healthy gums');
    expect(plan.habits.single.moments, ['After brushing', 'After breakfast']);
    expect(plan.obstacle, contains('too tired'));
  });

  test('keeps 30 as the aim and finds Press-ups on the phone', () {
    final plan = hear(examples[3].says);
    final habit = plan.habits.single;
    expect((habit.title, habit.amount, habit.perWeek), ('Push-ups', 30, 5));
    expect(
      [for (final n in plan.numbers(habit, phone)) n.displayName],
      [
        'Press-ups',
      ],
    );
  });

  test('a later word takes the place of the first, until taken back', () {
    fakeAsync((async) {
      final session = Session(example: 3);
      void say(String words) {
        session.say(words);
        async.elapse(const Duration(seconds: 1));
      }

      bool stands(String words) => session.statements.any(
        (said) => said.heard.any(
          (part) => said.text.substring(part.start, part.end) == words,
        ),
      );

      examples[3].says.forEach(say);
      expect(stands('every day'), isFalse);
      expect(stands('five times a week'), isTrue);
      session.undo();
      expect(stands('every day'), isTrue);
      expect(session.statements, hasLength(1));
      session.dispose();
    });
  });

  test('asks which habit when days fit two, and marks none', () {
    final plan = hear([examples[0].says.first]);
    final reply = listen('I already did a walk on Tuesday', plan, phone.today);
    expect(reply.daysOfWhich, [DateTime(2026, 12, 29)]);
    expect(plan.habits.expand((h) => h.days), isEmpty);
  });

  test('understands the example on the first page of "Say it once"', () {
    final habit = hear([
      'I want to go to the gym twice a week, after work.',
    ]).habits.single;
    expect(
      (habit.title, habit.perWeek, habit.moment),
      ('Go to the gym', 2, 'After work'),
    );
  });

  test('moves one of two walks when told to', () {
    final plan = hear([
      examples[0].says.first,
      'The evening walk after dinner please',
    ]);
    expect([for (final h in plan.habits) h.moment], [null, 'After dinner']);
  });

  test('takes words it does not know as the habit', () {
    final plan = hear(['I want to play the cello three times a week']);
    expect(plan.habits.single.title, 'Play the cello');
    expect(plan.habits.single.perWeek, 3);
    final more = hear(['I want to read more. Ten pages, four times a week.']);
    expect(more.habits.single.title, 'Read more');
    expect(more.habits.single.perWeek, 4);
  });

  test('marks what was heard inside the text it was given', () {
    for (final example in examples) {
      for (final words in example.says) {
        final plan = hear(example.says);
        for (final part in listen(words, plan, phone.today).heard) {
          expect(part.start, inInclusiveRange(0, part.end));
          expect(part.end, lessThanOrEqualTo(words.length));
        }
      }
    }
  });
}
