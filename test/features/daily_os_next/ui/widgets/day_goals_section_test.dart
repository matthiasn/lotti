import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/logic/day_goals.dart';
import 'package:lotti/features/daily_os_next/state/day_goals_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_goals_section.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_section_header.dart';
import 'package:lotti/features/design_system/theme/icon_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamedOverride;
import 'package:lotti/utils/goal_routes.dart';
import 'package:lotti/widgets/day_indicators/day_mark.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

final _day = DateTime(2026, 6, 8);

DayGoal _goal(
  String id,
  String title, {
  DayMarkState? measured,
  DayVerdict? verdict,
}) => (agentId: id, title: title, measured: measured, verdict: verdict);

Future<void> _pump(WidgetTester tester, DayGoals? goals) => tester.pumpWidget(
  makeTestableWidgetNoScroll(
    SingleChildScrollView(child: DayGoalsSection(date: _day)),
    overrides: [
      dayGoalsProvider.overrideWith(
        (ref, date) async => goals ?? _never(),
      ),
    ],
    mediaQueryData: const MediaQueryData(size: Size(1280, 900)),
  ),
);

DayGoals _never() => throw StateError('goals failed to load');

void main() {
  tearDown(() => beamToNamedOverride = null);

  testWidgets('lists the open goals and folds the achieved ones', (
    tester,
  ) async {
    await _pump(tester, (
      open: [
        _goal('read', 'Read nightly', measured: DayMarkState.none),
        _goal('swim', 'Swim twice a week', verdict: DayVerdict.mixed),
      ],
      achieved: [
        _goal('walk', 'Walk every day', measured: DayMarkState.partial),
      ],
    ));
    await tester.pump();
    final messages = tester.element(find.byType(DayGoalsSection)).messages;

    expect(find.text(messages.navTabTitleGoals), findsOneWidget);
    expect(find.text(messages.dailyOsNextAgendaDoneOf(1, 3)), findsOneWidget);
    expect(find.text('Read nightly'), findsOneWidget);
    // How the day went, under each open goal.
    expect(find.text(messages.goalAssessmentMixed), findsOneWidget);
    expect(find.byIcon(LottiIcons.focus), findsNWidgets(2));
    expect(find.text('Walk every day'), findsNothing);

    await tester.tap(find.text(messages.dailyOsNextAgendaDoneRun(1)));
    await tester.pump();
    expect(find.text('Walk every day'), findsOneWidget);
    // A partial day says its target is still building.
    expect(find.text(messages.goalProgressPartial), findsOneWidget);
  });

  testWidgets('a goal opens its page', (tester) async {
    String? opened;
    beamToNamedOverride = (path) => opened = path;
    await _pump(tester, (open: [_goal('swim', 'Swim')], achieved: const []));
    await tester.pump();

    await tester.tap(find.text('Swim'));
    expect(opened, goalDetailPath('swim'));
  });

  testWidgets('no goals, or none loaded, renders nothing', (tester) async {
    await _pump(tester, (open: const [], achieved: const []));
    await tester.pump();
    expect(find.byType(DaySectionHeader), findsNothing);

    await _pump(tester, null);
    await tester.pump();
    expect(find.byType(DaySectionHeader), findsNothing);
  });
}
