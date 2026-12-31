import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/goals/logic/goal_checkin_panel.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_week.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';
import '../../helpers/goal_check_in_fixtures.dart';

void main() {
  final today = DateTime(2026, 8, 16);

  Future<BuildContext> pumpMark(
    WidgetTester tester,
    GoalCheckInMark mark, {
    double textScale = 1,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Center(child: GoalCheckInMarkIcon(mark)),
        mediaQueryData: MediaQueryData(
          size: const Size(390, 844),
          textScaler: TextScaler.linear(textScale),
        ),
      ),
    );
    return tester.element(find.byType(GoalCheckInMarkIcon));
  }

  test('a day is marked by what counts and what still waits', () {
    final waiting = [
      for (final checkIn in goalCheckInDays(
        today: today,
        journal: (habitId: kJournalHabitId),
        entries: [goalRecording('w', today, unconfirmed: true)],
        progress: null,
      ).week.last.waiting)
        checkIn,
    ];
    GoalCheckInMark mark({bool counted = false, bool waits = false}) =>
        goalCheckInMarkOf(
          GoalCheckInDay(
            day: today,
            counted: counted,
            waiting: waits ? waiting : const [],
          ),
        );
    expect(mark(), GoalCheckInMark.none);
    expect(mark(counted: true), GoalCheckInMark.counted);
    expect(mark(waits: true), GoalCheckInMark.waiting);
    expect(mark(counted: true, waits: true), GoalCheckInMark.countedWaiting);
  });

  testWidgets('a day is named by its weekday within the week shown, and by its '
      'date before it', (tester) async {
    final context = await pumpMark(tester, GoalCheckInMark.none);
    expect(goalPanelDayWord(today, today), 'today');
    expect(goalPanelDayWord(DateTime(2026, 8, 15), today), 'yesterday');
    expect(goalPanelDayWord(DateTime(2026, 8, 10), today), 'other');
    expect(goalPanelWeekday(context, DateTime(2026, 8, 10), today), 'Monday');
    expect(goalPanelWeekday(context, DateTime(2026, 8, 9), today), 'August 9');
  });

  testWidgets('every mark says something else', (tester) async {
    final context = await pumpMark(tester, GoalCheckInMark.none);
    final words = {
      for (final mark in GoalCheckInMark.values)
        goalCheckInMarkWords(context.messages, mark),
    };
    expect(words, hasLength(GoalCheckInMark.values.length));
  });

  testWidgets('the marks grow with the text', (tester) async {
    await pumpMark(tester, GoalCheckInMark.waiting);
    final usual = tester.getSize(find.byType(GoalCheckInMarkIcon));
    await pumpMark(tester, GoalCheckInMark.waiting, textScale: 1.3);
    expect(
      tester.getSize(find.byType(GoalCheckInMarkIcon)).width,
      greaterThan(usual.width),
    );
  });
}
