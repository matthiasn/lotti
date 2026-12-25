import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/utils/date_utils_extension.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class _GeneratedDateTimeParts {
  const new({
    required this.year,
    required this.month,
    required this.daySeed,
    required this.hour,
    required this.minute,
    required this.second,
    required this.millisecond,
  });

  final int year;
  final int month;
  final int daySeed;
  final int hour;
  final int minute;
  final int second;
  final int millisecond;

  int get day => (daySeed % DateTime(year, month + 1, 0).day) + 1;

  DateTime get dateTime =>
      DateTime(year, month, day, hour, minute, second, millisecond);

  String get expectedYmd =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  @override
  String toString() {
    return '_GeneratedDateTimeParts('
        'dateTime: $dateTime, '
        'expectedYmd: $expectedYmd)';
  }
}

extension _AnyDateTimeParts on glados.Any {
  glados.Generator<_GeneratedDateTimeParts> get dateTimeParts =>
      glados.CombinableAny(this).combine7(
        glados.IntAnys(this).intInRange(2000, 2031),
        glados.IntAnys(this).intInRange(1, 13),
        glados.IntAnys(this).intInRange(0, 400),
        glados.IntAnys(this).intInRange(0, 24),
        glados.IntAnys(this).intInRange(0, 60),
        glados.IntAnys(this).intInRange(0, 60),
        glados.IntAnys(this).intInRange(0, 1000),
        (
          int year,
          int month,
          int daySeed,
          int hour,
          int minute,
          int second,
          int millisecond,
        ) => _GeneratedDateTimeParts(
          year: year,
          month: month,
          daySeed: daySeed,
          hour: hour,
          minute: minute,
          second: second,
          millisecond: millisecond,
        ),
      );
}

void main() {
  setUpAll(tz_data.initializeTimeZones);

  group('DateUtilsExtension', () {
    final testDate = DateTime(2024, 7, 27, 18, 30, 15);

    test('dayAtMidnight returns the same date at 00:00', () {
      final expected = DateTime(2024, 7, 27);
      expect(testDate.dayAtMidnight, expected);
    });

    test('dateOnly preserves local and UTC timezone kinds', () {
      final utc = DateTime.utc(2024, 7, 27, 18, 30);

      expect(testDate.dateOnly, DateTime(2024, 7, 27));
      expect(testDate.dateOnly.isUtc, isFalse);
      expect(utc.dateOnly, DateTime.utc(2024, 7, 27));
      expect(utc.dateOnly.isUtc, isTrue);
    });

    test('dateOnlyInZoneOf copies the day into the reference zone', () {
      expect(
        testDate.dateOnlyInZoneOf(DateTime.utc(2000)),
        DateTime.utc(2024, 7, 27),
      );
      expect(
        DateTime.utc(2024, 7, 27, 18).dateOnlyInZoneOf(DateTime(2000)),
        DateTime(2024, 7, 27),
      );
    });

    test('calendar comparison ignores timezone kind and time', () {
      final sameDayUtc = DateTime.utc(2024, 7, 27, 23, 59);
      final nextDayUtc = DateTime.utc(2024, 7, 28);

      expect(testDate.isSameCalendarDay(sameDayUtc), isTrue);
      expect(testDate.isSameCalendarDay(nextDayUtc), isFalse);
      expect(testDate.compareCalendarDay(sameDayUtc), 0);
      expect(testDate.compareCalendarDay(nextDayUtc), isNegative);
      expect(nextDayUtc.compareCalendarDay(testDate), isPositive);
    });

    test('addCalendarDays preserves wall time and timezone kind', () {
      final local = DateTime(2024, 10, 27, 23, 30);
      final utc = DateTime.utc(2024, 10, 27, 23, 30);

      expect(local.addCalendarDays(1), DateTime(2024, 10, 28, 23, 30));
      expect(local.addCalendarDays(1).isUtc, isFalse);
      expect(utc.addCalendarDays(1), DateTime.utc(2024, 10, 28, 23, 30));
      expect(utc.addCalendarDays(1).isUtc, isTrue);
    });

    test('calendar helpers preserve a named timezone across DST fallback', () {
      final berlin = tz.getLocation('Europe/Berlin');
      final beforeFallback = tz.TZDateTime(berlin, 2024, 10, 26, 23, 30);
      final afterFallback = beforeFallback.addCalendarDays(1);

      expect(beforeFallback.timeZoneOffset, const Duration(hours: 2));
      expect(afterFallback, tz.TZDateTime(berlin, 2024, 10, 27, 23, 30));
      expect(afterFallback.timeZoneOffset, const Duration(hours: 1));
      expect(
        afterFallback.difference(beforeFallback),
        const Duration(hours: 25),
      );
      expect(beforeFallback.dateOnly, tz.TZDateTime(berlin, 2024, 10, 26));
      expect(
        DateTime.utc(2024, 10, 27).dateOnlyInZoneOf(beforeFallback),
        tz.TZDateTime(berlin, 2024, 10, 27),
      );
    });

    test('ymd returns date in YYYY-MM-DD format', () {
      expect(testDate.ymd, '2024-07-27');
    });

    group('edge cases', () {
      test('dayAtMidnight strips time component', () {
        final withTime = DateTime(2024, 12, 31, 23, 59, 59, 999);
        expect(withTime.dayAtMidnight, DateTime(2024, 12, 31));
      });

      test('ymd zero-pads single digit month and day', () {
        final date = DateTime(2024, 1, 5);
        expect(date.ymd, '2024-01-05');
      });
    });

    glados.Glados(
      glados.any.dateTimeParts,
      glados.ExploreConfig(numRuns: 160),
    ).test(
      'normalizes generated dates to midnight and YYYY-MM-DD',
      (scenario) {
        final date = scenario.dateTime;

        expect(date.dayAtMidnight, DateTime(date.year, date.month, date.day));
        expect(date.ymd, scenario.expectedYmd, reason: '$scenario');
      },
      tags: 'glados',
    );
  });

  test('isInMonthOf compares the month and its year', () {
    final november = DateTime(2026, 11);
    expect(DateTime(2026, 11, 30, 23, 59).isInMonthOf(november), isTrue);
    expect(DateTime(2026, 12).isInMonthOf(november), isFalse);
    expect(DateTime(2025, 11, 30).isInMonthOf(november), isFalse);
  });

  group('calendarDaysUntil', () {
    test('counts the 23-hour day of a spring-forward as one day', () {
      // Europe/Berlin springs forward on 2026-03-29 (the test lane's TZ).
      final before = DateTime(2026, 3, 29);
      final after = DateTime(2026, 3, 30);

      expect(before.calendarDaysUntil(after), 1);
      expect(after.calendarDaysUntil(before), -1);
      expect(before.calendarDaysUntil(DateTime(2026, 3, 29, 23, 59)), 0);
    });
  });
}
