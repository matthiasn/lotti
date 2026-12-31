import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/daily_os_next/logic/day_goals.dart';
import 'package:lotti/features/daily_os_next/state/day_agenda_filter_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goals_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_done_fold_row.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_goals_section.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_section_header.dart';
import 'package:lotti/features/design_system/theme/icon_tokens.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamedOverride;
import 'package:lotti/utils/goal_routes.dart';
import 'package:lotti/widgets/day_indicators/day_mark.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../goals/helpers/goal_home_fixtures.dart';

final _day = DateTime(2026, 6, 8);

DayGoal _goal(
  String id,
  String title, {
  DayMarkState? measured,
  DayVerdict? verdict,
  DayGoalProgress? progress,
}) => (
  agentId: id,
  title: title,
  measured: measured,
  verdict: verdict,
  progress: progress,
);

/// [done] of [target] in [window], with the rest owed.
DayGoalProgress _progress(
  num done,
  num target, {
  GoalWindow window = const GoalWindow.calendarWeek(),
  num? owed,
  GoalWindow? owedWindow,
  String? unit,
}) => (
  done: done,
  target: target,
  window: window,
  owed: owed ?? target - done,
  owedWindow: owedWindow ?? window,
  metric: unit == null
      ? null
      : GoalMetricProgressView(
          name: 'Metric',
          target: target,
          days: const [],
          unitName: unit,
        ),
);

Future<void> _pump(
  WidgetTester tester,
  DayGoals? goals, {
  List<Override> extra = const [],
}) => tester.pumpWidget(
  makeTestableWidgetNoScroll(
    SingleChildScrollView(child: DayGoalsSection(date: _day)),
    overrides: [
      dayGoalsProvider.overrideWith(
        (ref, date) async => goals ?? _never(),
      ),
      ...extra,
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

  group('today', () {
    final now = DateTime(2026, 6, 8, 9);
    final swim = goalTestIdentity('swim', 'Swim twice a week');
    final read = goalTestIdentity('read', 'Read nightly');
    final goals = (
      open: [_goal('read', 'Read nightly'), _goal('swim', 'Swim twice a week')],
      achieved: const <DayGoal>[],
    );
    final settings = MockSettingsDb();
    setUp(
      () => when(
        () => settings.itemByKey(any<String>()),
      ).thenAnswer((_) async => null),
    );
    List<Override> today({required bool resolved}) => [
      habitsNowProvider.overrideWithValue(() => now),
      goalHomeEntriesProvider.overrideWithValue((
        resolved: resolved,
        entries: [
          goalTestHomeEntry(
            swim,
            goalTestOpenRow('Swim', today: GoalWindow.dayUtc(now)),
          ),
          goalTestHomeEntry(read, GoalHomeRow.none),
        ],
      )),
      settingsDbProvider.overrideWithValue(settings),
    ];

    testWidgets('a goal that still needs the user leads the others', (
      tester,
    ) async {
      await _pump(tester, goals, extra: today(resolved: true));
      await tester.pump();

      expect(
        tester.getTopLeft(find.text('Swim twice a week')).dy,
        lessThan(tester.getTopLeft(find.text('Read nightly')).dy),
      );
    });

    testWidgets('going through today starts under the list of goals, today '
        'only', (tester) async {
      final start = find.byKey(const ValueKey('goal-today-session-open'));
      await _pump(tester, goals, extra: today(resolved: true));
      // The day it was last gone through is read once the list shows.
      await tester.pump();
      await tester.pump();
      expect(
        tester.getTopLeft(start).dy,
        greaterThan(tester.getBottomLeft(find.text('Read nightly')).dy),
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(
        tester,
        goals,
        extra: [
          habitsNowProvider.overrideWithValue(() => DateTime(2026, 6, 9, 9)),
          ...today(resolved: true).skip(1),
        ],
      );
      await tester.pump();
      await tester.pump();
      expect(start, findsNothing);
    });

    testWidgets('goals that cannot be read still leave going through today', (
      tester,
    ) async {
      await _pump(tester, null, extra: today(resolved: true));
      for (var i = 0; i < 3; i++) {
        await tester.pump();
      }
      expect(
        find.byKey(const ValueKey('goal-today-session-open')),
        findsOneWidget,
      );
      expect(find.byType(DaySectionHeader), findsNothing);
      // The provider's retry.
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('nothing is listed until it is known who needs the user, so '
        'no row shows first and then moves', (tester) async {
      await _pump(tester, goals, extra: today(resolved: false));
      await tester.pump();

      expect(find.text('Read nightly'), findsNothing);
      expect(find.text('Swim twice a week'), findsNothing);
    });

    testWidgets('once shown, the rows and an opened fold stay while a goal '
        'is read again', (tester) async {
      var resolved = true;
      final entries = [
        goalTestHomeEntry(
          swim,
          goalTestOpenRow('Swim', today: GoalWindow.dayUtc(now)),
        ),
        goalTestHomeEntry(read, GoalHomeRow.none),
      ];
      await _pump(
        tester,
        (
          open: goals.open,
          achieved: [
            _goal('walk', 'Walk every day', measured: DayMarkState.full),
          ],
        ),
        extra: [
          habitsNowProvider.overrideWithValue(() => now),
          goalHomeEntriesProvider.overrideWith(
            (ref) => (resolved: resolved, entries: entries),
          ),
        ],
      );
      await tester.pump();
      final messages = tester.element(find.byType(DayGoalsSection)).messages;
      await tester.tap(find.text(messages.dailyOsNextAgendaDoneRun(1)));
      await tester.pump();
      final row = tester.element(find.text('Read nightly'));
      expect(find.text('Walk every day'), findsOneWidget);

      // A new goal arrived: until it is read, the list is not whole.
      resolved = false;
      ProviderScope.containerOf(
        tester.element(find.byType(DayGoalsSection)),
      ).invalidate(goalHomeEntriesProvider);
      await tester.pump();

      expect(tester.element(find.text('Read nightly')), same(row));
      expect(find.text('Walk every day'), findsOneWidget);
    });

    testWidgets('another day lists every goal, whatever today asks for', (
      tester,
    ) async {
      await _pump(
        tester,
        goals,
        extra: [
          habitsNowProvider.overrideWithValue(() => DateTime(2026, 6, 9, 9)),
          ...today(resolved: true).skip(1),
        ],
      );
      await tester.pump();

      expect(find.text('Read nightly'), findsOneWidget);
      expect(find.text('Swim twice a week'), findsOneWidget);
    });
  });

  group('progress', () {
    final open = [
      _goal('swim', 'Swim', progress: _progress(1, 3)),
      _goal(
        'walk',
        'Walk',
        progress: _progress(
          3100,
          8000,
          window: const GoalWindow.day(),
          unit: 'steps',
        ),
      ),
      _goal(
        'read',
        'Read',
        progress: _progress(
          12,
          20,
          window: const GoalWindow.rollingDays(count: 7),
          unit: ' ',
        ),
      ),
      // A daily habit: counted over its week, owed today.
      _goal(
        'pills',
        'Vitamins',
        progress: _progress(
          4,
          6,
          window: const GoalWindow.calendarMonth(),
          owed: 1,
          owedWindow: const GoalWindow.day(),
        ),
      ),
      // Today's part is done, so there is nothing left to say.
      _goal('dive', 'Dive', progress: _progress(299, 300, owed: 0)),
    ];
    final goals = (
      open: open,
      achieved: [_goal('nap', 'Nap', measured: DayMarkState.full)],
    );

    List<String?> words(WidgetTester tester) => [
      for (final row in tester.widgetList<DayRowScaffold>(
        find.byType(DayRowScaffold),
      ))
        if (row.below case final Text below) below.data,
    ];

    testWidgets('each goal says how far it is, as a share, a bar and words', (
      tester,
    ) async {
      await _pump(tester, goals);
      await tester.pump();

      expect(words(tester), [
        '1 of 3 this week',
        '3,100 of 8,000 steps today',
        '12 of 20 in 7 days',
        '4 of 6 this month',
        '299 of 300 this week',
      ]);
      // Rounded down: 299 of 300 is not all of it.
      for (final share in ['33%', '38%', '60%', '66%', '99%']) {
        expect(find.text(share), findsOneWidget);
      }
      expect(
        tester
            .widgetList<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .map((bar) => bar.value),
        [1 / 3, 3100 / 8000, 0.6, 4 / 6, 299 / 300],
      );
      expect(find.text('1 of 6 done'), findsOneWidget);
    });

    testWidgets("under What's left each says what is still to do, and the "
        'achieved ones are not listed', (tester) async {
      await _pump(
        tester,
        goals,
        extra: [dayAgendaLeftOnlyProvider.overrideWithBuild((_, _) => true)],
      );
      await tester.pump();

      expect(words(tester), [
        '2 left this week',
        '4,900 steps left today',
        '8 left · last 7 days',
        '1 left today',
        '299 of 300 this week',
      ]);
      expect(find.text('5 of 6 left'), findsOneWidget);
      expect(find.byType(DayDoneFoldRow), findsNothing);
    });

    testWidgets('what is almost reached never reads as reached', (
      tester,
    ) async {
      final almost = (
        open: [
          _goal(
            'focus',
            'Focus',
            // A window of one day is today.
            progress: _progress(
              0.96,
              1,
              window: const GoalWindow.rollingDays(count: 1),
              owed: 0.04,
              unit: 'hours',
            ),
          ),
        ],
        achieved: const <DayGoal>[],
      );
      await _pump(tester, almost);
      await tester.pump();
      expect(words(tester), ['0.96 of 1 hours today']);

      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(
        tester,
        almost,
        extra: [dayAgendaLeftOnlyProvider.overrideWithBuild((_, _) => true)],
      );
      await tester.pump();
      expect(words(tester), ['0.04 hours left today']);

      await tester.pumpWidget(const SizedBox.shrink());
      await _pump(tester, (
        open: [
          _goal('g', 'Focus', progress: _progress(0.9996, 1, unit: 'hours')),
        ],
        achieved: const <DayGoal>[],
      ));
      await tester.pump();
      expect(words(tester), ['0.9996 of 1 hours this week']);
    });

    testWidgets('a whole share is not cut to the one below it', (tester) async {
      await _pump(tester, (
        open: [
          for (final done in [29, 58])
            _goal('g$done', 'Goal $done', progress: _progress(done, 100)),
        ],
        achieved: const <DayGoal>[],
      ));
      await tester.pump();
      expect(find.text('29%'), findsOneWidget);
      expect(find.text('58%'), findsOneWidget);
    });

    testWidgets("the user's own verdict outranks the count", (tester) async {
      await _pump(tester, (
        open: [
          _goal(
            'swim',
            'Swim',
            verdict: DayVerdict.mixed,
            progress: _progress(1, 3),
          ),
        ],
        achieved: const [],
      ));
      await tester.pump();
      final messages = tester.element(find.byType(DayGoalsSection)).messages;
      expect(words(tester), [messages.goalAssessmentMixed]);
    });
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
