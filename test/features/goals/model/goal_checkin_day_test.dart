import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/goals/model/goal_checkin_day.dart';

void main() {
  group('parseGoalDay', () {
    test('reads a calendar day as a local date', () {
      expect(parseGoalDay('2027-01-09'), DateTime(2027, 1, 9));
      expect(parseGoalDay(' 2028-02-29 '), DateTime(2028, 2, 29));
    });

    test('refuses anything that is not a real day', () {
      for (final value in <Object?>[
        '2027-02-31',
        '2027-13-01',
        '2027-1-9',
        '2027-01-09T10:00:00',
        'yesterday',
        '',
        20270109,
        null,
      ]) {
        expect(parseGoalDay(value), isNull, reason: '$value');
      }
    });
  });

  test('goalDayKey writes a day the way parseGoalDay reads it', () {
    expect(goalDayKey(DateTime(2027, 3, 4, 23, 59)), '2027-03-04');
    expect(goalDayKey(DateTime(987, 12, 31)), '0987-12-31');
    expect(
      parseGoalDay(goalDayKey(DateTime(2027, 3, 4))),
      DateTime(2027, 3, 4),
    );
  });

  group('goalCheckInDayChoices', () {
    test('offers the day it was made and the three before, newest first', () {
      expect(goalCheckInDayChoices(DateTime(2027, 3, 4, 22, 15)), [
        DateTime(2027, 3, 4),
        DateTime(2027, 3, 3),
        DateTime(2027, 3, 2),
        DateTime(2027, 3),
      ]);
    });

    test('counts calendar days back across a month and a year', () {
      expect(goalCheckInDayChoices(DateTime(2027, 1, 2, 0, 5)), [
        DateTime(2027, 1, 2),
        DateTime(2027),
        DateTime(2026, 12, 31),
        DateTime(2026, 12, 30),
      ]);
    });
  });

  group('goalCheckInDayToFile', () {
    final recordedAt = DateTime(2027, 3, 4, 8, 30);

    test('files under the one earlier day the words name', () {
      for (final back in [1, 2, 3]) {
        final day = DateTime(2027, 3, 4 - back);
        expect(
          goalCheckInDayToFile(recordedAt: recordedAt, aboutDays: [day]),
          day,
          reason: '$back days back',
        );
      }
    });

    test('reads the same day named twice as one day', () {
      expect(
        goalCheckInDayToFile(
          recordedAt: recordedAt,
          aboutDays: [DateTime(2027, 3, 3), DateTime(2027, 3, 3, 12)],
        ),
        DateTime(2027, 3, 3),
      );
    });

    test('leaves a check-in about its own day where it is', () {
      expect(
        goalCheckInDayToFile(
          recordedAt: recordedAt,
          aboutDays: [DateTime(2027, 3, 4)],
        ),
        isNull,
      );
    });

    test('never picks one of several days', () {
      expect(
        goalCheckInDayToFile(
          recordedAt: recordedAt,
          aboutDays: [DateTime(2027, 3, 3), DateTime(2027, 3, 2)],
        ),
        isNull,
      );
    });

    test('files nothing for a day in reach named beside one further back: '
        'the words are about two days', () {
      expect(
        goalCheckInDayToFile(
          recordedAt: recordedAt,
          aboutDays: [DateTime(2027, 3, 3), DateTime(2027, 2, 20)],
        ),
        isNull,
      );
    });

    test('files nothing for no day, a day further back or a day ahead', () {
      for (final days in [
        <DateTime>[],
        [DateTime(2027, 2, 28)],
        [DateTime(2027, 3, 5)],
      ]) {
        expect(
          goalCheckInDayToFile(recordedAt: recordedAt, aboutDays: days),
          isNull,
          reason: '$days',
        );
      }
    });
  });
}
