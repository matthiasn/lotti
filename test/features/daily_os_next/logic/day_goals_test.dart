import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/logic/day_goals.dart';
import 'package:lotti/widgets/day_indicators/day_mark.dart';

DayGoal _goal(
  String title, {
  DayMarkState? measured,
  DayVerdict? verdict,
}) => (
  agentId: 'goal-$title',
  title: title,
  measured: measured,
  verdict: verdict,
);

void main() {
  group('dayGoalAchieved', () {
    test("without a verdict, a full or partial day did the day's part", () {
      expect(dayGoalAchieved(_goal('a', measured: DayMarkState.full)), isTrue);
      expect(
        dayGoalAchieved(_goal('a', measured: DayMarkState.partial)),
        isTrue,
      );
      for (final state in [
        DayMarkState.none,
        DayMarkState.skipped,
        DayMarkState.missed,
        null,
      ]) {
        expect(dayGoalAchieved(_goal('a', measured: state)), isFalse);
      }
    });

    test("the user's verdict outranks the measurement", () {
      expect(
        dayGoalAchieved(_goal('a', verdict: DayVerdict.met)),
        isTrue,
      );
      for (final verdict in [
        DayVerdict.improving,
        DayVerdict.mixed,
        DayVerdict.missed,
      ]) {
        expect(
          dayGoalAchieved(
            _goal('a', measured: DayMarkState.full, verdict: verdict),
          ),
          isFalse,
        );
      }
    });
  });

  group('dayMarkStateOn', () {
    const window = [DayMarkState.none, DayMarkState.partial, DayMarkState.full];

    test('counts back from today, the last cell', () {
      expect(dayMarkStateOn(window, 0), DayMarkState.full);
      expect(dayMarkStateOn(window, 1), DayMarkState.partial);
      expect(dayMarkStateOn(window, 2), DayMarkState.none);
    });

    test('is null for a day ahead or beyond the window', () {
      expect(dayMarkStateOn(window, -1), isNull);
      expect(dayMarkStateOn(window, 3), isNull);
      expect(dayMarkStateOn(const [], 0), isNull);
    });
  });

  test('groupDayGoals splits open from achieved, each by title', () {
    final grouped = groupDayGoals([
      _goal('walk', measured: DayMarkState.full),
      _goal('Read', measured: DayMarkState.none),
      _goal('Floss', verdict: DayVerdict.met),
      _goal('apnea'),
    ]);

    expect(grouped.open.map((g) => g.title), ['apnea', 'Read']);
    expect(grouped.achieved.map((g) => g.title), ['Floss', 'walk']);
  });
}
