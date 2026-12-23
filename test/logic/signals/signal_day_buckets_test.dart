import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/logic/signals/signal_day_buckets.dart';

import 'signal_test_fixtures.dart';

void main() {
  final day = DateTime.utc(2026, 8, 8);

  group('signalDayKey', () {
    test('re-stamps the local calendar date as midnight UTC', () {
      expect(signalDayKey(DateTime(2026, 8, 8, 23, 59)), day);
      expect(signalDayKey(DateTime(2026, 8, 8, 0, 0, 1)), day);
      expect(signalDayKey(DateTime(2026, 8, 9)), isNot(day));
    });
  });

  group('trailingAverageOn', () {
    test('averages recorded values in the inclusive seven-day window', () {
      final values = {
        day.subtract(const Duration(days: 7)): 100,
        day.subtract(const Duration(days: 6)): 20,
        day.subtract(const Duration(days: 3)): 40,
        day: 60,
        day.add(const Duration(days: 1)): 1000,
      };

      expect(trailingAverageOn(values, day: day), 40);
    });

    test('missing days are gaps and an empty window has no average', () {
      expect(
        trailingAverageOn({day.subtract(const Duration(days: 2)): 0}, day: day),
        0,
      );
      expect(
        trailingAverageOn(
          {day.subtract(const Duration(days: 7)): 100},
          day: day,
        ),
        isNull,
      );
    });
  });

  group('bucketQuantitativeByDay', () {
    test('cumulative counters keep the day peak, not the sum', () {
      final byDay = bucketQuantitativeByDay([
        stepsEntity(DateTime(2026, 8, 8, 9), 2000),
        stepsEntity(DateTime(2026, 8, 8, 18), 7412),
        stepsEntity(DateTime(2026, 8, 7, 20), 3000),
      ], 'cumulative_step_count');
      expect(byDay, {day: 7412, DateTime.utc(2026, 8, 7): 3000});
    });

    test('point samples keep the latest reading, id breaks ties', () {
      final at = DateTime(2026, 8, 8, 7);
      final byDay = bucketQuantitativeByDay([
        weightEntity(DateTime(2026, 8, 8, 6), 80),
        weightEntity(at, 81, id: 'b'),
        weightEntity(at, 82, id: 'a'),
      ], 'HealthDataType.WEIGHT');
      // Newest timestamp wins; among equal timestamps the greater id wins.
      expect(byDay, {day: 81});
    });

    test('an unknown type sums the day rather than going silent', () {
      final byDay = bucketQuantitativeByDay([
        stepsEntity(DateTime(2026, 8, 8, 9), 1),
        stepsEntity(DateTime(2026, 8, 8, 10), 2),
      ], 'no_such_type');
      expect(byDay, {day: 3});
    });

    test('a medicine two devices stored a total of is not counted twice', () {
      final byDay = bucketQuantitativeByDay([
        dosesEntity(DateTime(2026, 8, 8), 1),
        dosesEntity(DateTime(2026, 8, 8), 1),
      ], 'Medication.krill');
      expect(byDay, {day: 1});
    });

    test('percentage types are scaled to whole percentages', () {
      expect(
        quantitativeDisplayMultiplier('HealthDataType.BODY_FAT_PERCENTAGE'),
        100,
      );
      expect(quantitativeDisplayMultiplier('HealthDataType.WEIGHT'), 1);
    });
  });

  group('bucketMeasurableTotalsByDay', () {
    test('sums a day and keeps a recorded zero as present', () {
      final byDay = bucketMeasurableTotalsByDay([
        measurementEntity(DateTime(2026, 8, 8, 8), 250),
        measurementEntity(DateTime(2026, 8, 8, 12), 500),
        measurementEntity(DateTime(2026, 8, 7, 12), 0),
      ]);
      expect(byDay, {day: 750, DateTime.utc(2026, 8, 7): 0});
      expect(byDay.containsKey(DateTime.utc(2026, 8, 6)), isFalse);
    });

    test('ignores entities that are not measurements', () {
      expect(
        bucketMeasurableTotalsByDay([stepsEntity(DateTime(2026, 8, 8), 5)]),
        isEmpty,
      );
    });
  });

  group('bucketWorkoutsByDay / workoutSignalValue', () {
    test('groups by start day and keeps every workout', () {
      final morning = workoutEntity(
        DateTime(2026, 8, 8, 7),
        length: const Duration(minutes: 30),
        distance: 5000,
        energy: 320,
      );
      final evening = workoutEntity(
        DateTime(2026, 8, 8, 19),
        length: const Duration(minutes: 45),
      );
      final byDay = bucketWorkoutsByDay([morning, evening]);
      expect(byDay.keys, [day]);
      expect(byDay[day]!.length, 2);
    });

    test('ignores entities that are not workouts', () {
      expect(
        bucketWorkoutsByDay([measurementEntity(DateTime(2026, 8, 8), 1)]),
        isEmpty,
      );
    });

    test('values are minutes, kilometres and kcal', () {
      final workout = workoutEntity(
        DateTime(2026, 8, 8, 7),
        length: const Duration(minutes: 30, seconds: 30),
        distance: 5250,
        energy: 320,
      );
      final data = (workout as WorkoutEntry).data;
      expect(workoutSignalValue(data, WorkoutValueType.duration), 30.5);
      expect(workoutSignalValue(data, WorkoutValueType.distance), 5.25);
      expect(workoutSignalValue(data, WorkoutValueType.energy), 320);
    });

    test('missing distance and energy contribute zero, not a crash', () {
      final data = (workoutEntity(
        DateTime(2026, 8, 8),
        length: const Duration(minutes: 1),
      ) as WorkoutEntry).data;
      expect(workoutSignalValue(data, WorkoutValueType.distance), 0);
      expect(workoutSignalValue(data, WorkoutValueType.energy), 0);
    });
  });

  group('habitSuccessDays', () {
    test('only successes count; skip, fail, open and null do not', () {
      final days = habitSuccessDays([
        habitCompletionEntity(
          DateTime(2026, 8, 8, 9),
          HabitCompletionType.success,
        ),
        habitCompletionEntity(
          DateTime(2026, 8, 7, 9),
          HabitCompletionType.skip,
        ),
        habitCompletionEntity(
          DateTime(2026, 8, 6, 9),
          HabitCompletionType.fail,
        ),
        habitCompletionEntity(
          DateTime(2026, 8, 5, 9),
          HabitCompletionType.open,
        ),
        habitCompletionEntity(DateTime(2026, 8, 4, 9), null),
      ]);
      expect(days, {day});
    });

    test('ignores entities that are not habit completions', () {
      expect(habitSuccessDays([stepsEntity(DateTime(2026, 8, 8), 1)]), isEmpty);
    });
  });

  group('bucketing properties', () {
    glados.Glados3(
      glados.any.dayValues,
      glados.IntAnys(glados.any).intInRange(0, 20),
      glados.IntAnys(glados.any).intInRange(1, 11),
      glados.ExploreConfig(numRuns: 300),
    ).test(
      'a trailing average is null for an empty window, else within its values',
      (valuesByOffset, targetOffset, days) {
        final values = {
          for (final MapEntry(:key, :value) in valuesByOffset.entries)
            day.subtract(Duration(days: key)): value,
        };
        final inWindow = [
          for (final MapEntry(:key, :value) in valuesByOffset.entries)
            if (key >= targetOffset && key < targetOffset + days) value,
        ];
        final average = trailingAverageOn(
          values,
          day: day.subtract(Duration(days: targetOffset)),
          days: days,
        );

        if (inWindow.isEmpty) {
          expect(average, isNull);
        } else {
          expect(
            average,
            canonicalSignalValue(
              inWindow.reduce((a, b) => a + b) / inWindow.length,
            ),
          );
          expect(
            average,
            inInclusiveRange(
              inWindow.reduce((a, b) => a < b ? a : b),
              inWindow.reduce((a, b) => a > b ? a : b),
            ),
          );
        }
      },
      tags: 'glados',
    );

    glados.Glados2(
      glados.any.signalReadings,
      glados.IntAnys(glados.any).intInRange(0, 30),
      glados.ExploreConfig(numRuns: 300),
    ).test(
      'measurement totals keep every value on its midnight-UTC day, in any '
      'order',
      (readings, rotation) {
        final entities = [
          for (final (i, (at, value)) in readings.indexed)
            measurementEntity(at, value, id: 'm$i'),
        ];
        final byDay = bucketMeasurableTotalsByDay(entities);

        expect(
          bucketMeasurableTotalsByDay(_rotated(entities, rotation)),
          byDay,
        );
        expect(bucketMeasurableTotalsByDay(entities.reversed.toList()), byDay);
        expect(
          byDay.values.fold<num>(0, (sum, v) => sum + v),
          readings.fold<num>(0, (sum, r) => sum + r.$2),
        );
        expect(byDay.keys.toSet(), {
          for (final (at, _) in readings) signalDayKey(at),
        });
        for (final key in byDay.keys) {
          expect(key.isUtc, isTrue);
          expect(
            (key.hour, key.minute, key.second, key.millisecond),
            (0, 0, 0, 0),
          );
        }
      },
      tags: 'glados',
    );

    glados.Glados2(
      glados.ListAnys(glados.any).listWithLengthInRange(
        1,
        60,
        glados.IntAnys(glados.any).intInRange(-5000, 5000),
      ),
      glados.IntAnys(glados.any).intInRange(0, 60),
      glados.ExploreConfig(numRuns: 400),
    ).test(
      'a canonical sum of decimals is the exact decimal total, in any order',
      (thousandths, rotation) {
        // What people log: values with at most three decimals, of either
        // sign. Their binary sum depends on the order and misses the decimal
        // total; the canonical sum is the total itself. Cancelling pairs are
        // appended so a zero or near-zero total is always exercised.
        final values = [...thousandths, for (final v in thousandths) -v, 1];
        final exact = values.fold<int>(0, (sum, v) => sum + v) / 1000;
        for (final order in [
          values,
          values.reversed,
          _rotated(values, rotation),
        ]) {
          expect(
            canonicalSignalSum([for (final v in order) v / 1000]),
            exact,
            reason: '$order',
          );
        }
      },
      tags: 'glados',
    );

    test('cancellation cannot leave an order-dependent residue', () {
      // Binary sums: 0.1 + 0.2 - 0.3 is 5.55e-17, and 1e20 - 1e20 + 0.001
      // keeps or loses the thousandth depending on the order.
      for (final values in [
        [0.1, 0.2, -0.3],
        [1e20, -1e20, 0.001],
      ]) {
        final expected = values.last == 0.001 ? 0.001 : 0;
        for (final order in [
          values,
          values.reversed.toList(),
          [values[0], values[2], values[1]],
        ]) {
          expect(canonicalSignalSum(order), expected, reason: '$order');
        }
      }
      // Integers stay integers; values too large to scale fall back.
      expect(canonicalSignalSum([2, 3]), isA<int>());
      expect(canonicalSignalSum([2, 3]), 5);
      expect(canonicalSignalSum([1e300, 1e300]), 2e300);
      expect(canonicalSignalSum(<num>[]), 0);
    });

    glados.Glados(
      glados.any.doubleInRange(-1000000000, 1000000000),
      glados.ExploreConfig(numRuns: 400),
    ).test(
      'canonicalisation is idempotent and moves a value by at most half a '
      'unit in its twelfth significant digit',
      (value) {
        final canonical = canonicalSignalValue(value);
        expect(canonicalSignalValue(canonical), canonical);
        expect(
          (canonical - value).abs(),
          lessThanOrEqualTo(value.abs() * 5e-12),
        );
      },
      tags: 'glados',
    );

    test(
      'integers and non-finite values pass through, tiny values survive',
      () {
        expect(canonicalSignalValue(7), isA<int>());
        expect(canonicalSignalValue(123456789012345), 123456789012345);
        expect(canonicalSignalValue(1e-300), 1e-300);
        expect(canonicalSignalValue(double.infinity), double.infinity);
        expect(canonicalSignalValue(double.nan).isNaN, isTrue);
      },
    );

    glados.Glados2(
      glados.any.signalReadings,
      glados.IntAnys(glados.any).intInRange(0, 30),
      glados.ExploreConfig(numRuns: 300),
    ).test(
      'measurement totals in tenths are exact and independent of order',
      (readings, rotation) {
        final entities = [
          for (final (i, (at, value)) in readings.indexed)
            measurementEntity(at, value / 10, id: 'm$i'),
        ];
        final byDay = bucketMeasurableTotalsByDay(entities);

        expect(
          bucketMeasurableTotalsByDay(_rotated(entities, rotation)),
          byDay,
        );
        expect(bucketMeasurableTotalsByDay(entities.reversed.toList()), byDay);
        for (final MapEntry(key: bucket, :value) in byDay.entries) {
          final tenths = [
            for (final (at, v) in readings)
              if (signalDayKey(at) == bucket) v,
          ].fold<int>(0, (sum, v) => sum + v);
          expect(value, tenths / 10);
        }
      },
      tags: 'glados',
    );

    glados.Glados2(
      glados.any.signalReadings,
      glados.IntAnys(glados.any).intInRange(0, 30),
      glados.ExploreConfig(numRuns: 300),
    ).test(
      'a point-sample day keeps the same latest reading in any order',
      (readings, rotation) {
        final entities = [
          for (final (i, (at, value)) in readings.indexed)
            weightEntity(at, value, id: 'w${i.toString().padLeft(3, '0')}'),
        ];
        final byDay = bucketQuantitativeByDay(
          entities,
          'HealthDataType.WEIGHT',
        );

        expect(
          bucketQuantitativeByDay(
            _rotated(entities, rotation),
            'HealthDataType.WEIGHT',
          ),
          byDay,
        );
        expect(
          bucketQuantitativeByDay(
            entities.reversed.toList(),
            'HealthDataType.WEIGHT',
          ),
          byDay,
        );
        for (final MapEntry(key: bucket, :value) in byDay.entries) {
          final sameDay =
              [
                for (final (i, (at, v)) in readings.indexed)
                  if (signalDayKey(at) == bucket) (at: at, i: i, v: v),
              ]..sort((a, b) {
                final byTime = a.at.compareTo(b.at);
                return byTime != 0 ? byTime : a.i.compareTo(b.i);
              });
          expect(value, sameDay.last.v);
        }
      },
      tags: 'glados',
    );
  });
}

List<T> _rotated<T>(List<T> items, int by) => items.isEmpty
    ? items
    : [...items.skip(by % items.length), ...items.take(by % items.length)];

extension _AnySignalBuckets on glados.Any {
  /// Days before the reference → an integer reading.
  glados.Generator<Map<int, int>> get dayValues => glados.MapAnys(this).map(
    glados.IntAnys(this).intInRange(0, 30),
    glados.IntAnys(this).intInRange(-50, 200),
  );

  /// Local instants over five days at half-hour steps — so several share a
  /// day and some share an instant — each with an integer reading.
  glados.Generator<List<(DateTime, int)>> get signalReadings =>
      glados.ListAnys(this).listWithLengthInRange(
        0,
        12,
        glados.CombinableAny(this).combine2(
          glados.IntAnys(this).intInRange(0, 240),
          glados.IntAnys(this).intInRange(-20, 120),
          (int halfHours, int value) => (
            DateTime(2026, 8, 4).add(Duration(minutes: 30 * halfHours)),
            value,
          ),
        ),
      );
}
