import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/task_progress_state.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_task_totals_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/task_progress_controller.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamedOverride;
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

const _work = DayAgentCategory(id: 'work', name: 'Work', colorHex: '5ED4B7');
const _home = DayAgentCategory(id: 'home', name: 'Home', colorHex: 'E879F9');

TimeBlock _session(
  String id,
  String? taskId,
  String title,
  int minutes, {
  DayAgentCategory category = _work,
}) {
  final start = DateTime(2026, 6, 8, 9);
  return TimeBlock(
    id: id,
    title: title,
    start: start,
    end: start.add(Duration(minutes: minutes)),
    type: TimeBlockType.manual,
    state: TimeBlockState.completed,
    category: category,
    taskId: taskId,
  );
}

const _noBudget = TaskProgressState(
  progress: Duration(minutes: 75),
  estimate: Duration.zero,
);

class _Progress extends TaskProgressController {
  new(super.id, this.byTask);

  final Map<String, FutureOr<TaskProgressState>> byTask;

  @override
  Future<TaskProgressState?> build() async => byTask[id];
}

final _day = DateTime(2026, 6, 8);

Future<void> _pump(
  WidgetTester tester,
  List<TimeBlock> blocks, {
  DateTime? now,
  Map<String, FutureOr<TaskProgressState>> progress = const {},
}) => withClock(Clock.fixed(now ?? DateTime(2026, 6, 8, 18)), () async {
  await tester.pumpWidget(
    makeTestableWidgetNoScroll(
      SingleChildScrollView(
        child: DayTaskTotalsCard(date: _day, blocks: blocks),
      ),
      overrides: [
        taskProgressControllerProvider.overrideWith2(
          (id) => _Progress(id, progress),
        ),
      ],
      mediaQueryData: const MediaQueryData(size: Size(1280, 900)),
    ),
  );
  await tester.pump();
});

void main() {
  tearDown(() => beamToNamedOverride = null);

  group('DayTaskTotalsCard', () {
    testWidgets(
      'one row per task with its summed time, most first, then the time on '
      'no task, so they add up to the sum',
      (tester) async {
        await _pump(tester, [
          _session('a', 't-write', 'Write report', 30),
          _session('b', 't-call', 'Client call', 50, category: _home),
          _session('c', 't-write', 'Write report', 40),
          _session('d', null, 'Workout', 90),
        ]);
        final messages = tester
            .element(find.byType(DayTaskTotalsCard))
            .messages;
        double top(Finder f) => tester.getTopLeft(f).dy;

        expect(
          find.text(messages.dailyOsNextAgendaTimeSpentToday),
          findsOneWidget,
        );
        expect(find.text('3h 30m so far'), findsOneWidget);
        expect(find.text('1h 10m'), findsOneWidget);
        expect(find.text('50m'), findsOneWidget);
        expect(find.text('1h 30m'), findsOneWidget);
        final report = top(find.text('Write report'));
        final call = top(find.text('Client call'));
        expect(report, lessThan(call));
        expect(
          call,
          lessThan(top(find.text(messages.dailyOsNextAgendaTimeNoTask))),
        );
        expect(find.text('Workout'), findsNothing);
        // Each task's row leads with its category's dot.
        final dots = tester
            .widgetList<DayCategoryDot>(find.byType(DayCategoryDot))
            .map((dot) => dot.colorHex);
        expect(dots, [_work.colorHex, _home.colorHex]);
      },
    );

    testWidgets('another day says its sum without "so far"', (tester) async {
      await _pump(tester, [
        _session('a', 't-write', 'Write report', 30),
        _session('b', 't-call', 'Client call', 50),
      ], now: DateTime(2026, 6, 9, 9));
      final messages = tester.element(find.byType(DayTaskTotalsCard)).messages;

      expect(find.text(messages.dailyOsNextAgendaTimeSpent), findsOneWidget);
      expect(find.text('1h 20m'), findsOneWidget);
    });

    testWidgets('a row opens its task', (tester) async {
      String? opened;
      beamToNamedOverride = (path) => opened = path;
      await _pump(tester, [_session('a', 't-write', 'Write report', 30)]);

      await tester.tap(find.text('Write report'));
      expect(opened, '/tasks/t-write');
    });

    testWidgets('nothing recorded renders nothing', (tester) async {
      await _pump(tester, const []);

      expect(find.byKey(const Key('daily_os_task_totals_card')), findsNothing);
      expect(find.byType(DayRowScaffold), findsNothing);
    });

    testWidgets('shows once every task is read, so no row grows under the '
        'reader', (tester) async {
      await setUpTestGetIt();
      addTearDown(tearDownTestGetIt);
      final slow = Completer<TaskProgressState>();
      final blocks = [
        _session('a', 'quick', 'Quick', 40),
        _session('b', 'slow', 'Slow', 30),
      ];
      // One map throughout: it is what the overridden provider reads.
      final progress = <String, FutureOr<TaskProgressState>>{
        'quick': _noBudget,
        'slow': slow.future,
      };
      await _pump(tester, blocks, progress: progress);
      expect(find.text('Quick'), findsNothing);

      slow.complete(_noBudget);
      await tester.pump();
      await tester.pump();
      expect(find.text('Quick'), findsOneWidget);
      expect(find.text('1h 15m in all'), findsNWidgets(2));

      // A task new to the day waits too; the shown rows stay meanwhile.
      final added = Completer<TaskProgressState>();
      progress['new'] = added.future;
      await _pump(
        tester,
        [...blocks, _session('c', 'new', 'New', 20)],
        progress: progress,
      );
      expect(find.text('Quick'), findsOneWidget);
      expect(find.text('New'), findsNothing);
      added.complete(_noBudget);
      await tester.pump();
      await tester.pump();
      expect(find.text('New'), findsOneWidget);
      expect(find.text('1h 15m in all'), findsNWidgets(3));
    });

    testWidgets('under its time a task says all its time and what that '
        'leaves of its estimate, which the bar draws', (tester) async {
      await setUpTestGetIt();
      addTearDown(tearDownTestGetIt);
      await _pump(
        tester,
        [
          _session('a', 'under', 'Under', 40),
          _session('b', 'over', 'Over', 30),
          _session('c', 'even', 'Even', 20),
          _session('d', 'none', 'None', 10),
        ],
        progress: const {
          'under': TaskProgressState(
            progress: Duration(minutes: 150),
            estimate: Duration(hours: 3),
          ),
          'over': TaskProgressState(
            progress: Duration(minutes: 90),
            estimate: Duration(hours: 1),
          ),
          'even': TaskProgressState(
            progress: Duration(hours: 1),
            estimate: Duration(hours: 1),
          ),
          'none': _noBudget,
        },
      );

      for (final words in [
        '2h 30m in all · 30m of budget left',
        '1h 30m in all · 30m over budget',
        '1h in all · budget used up',
        '1h 15m in all',
      ]) {
        expect(find.text(words, findRichText: true), findsOneWidget);
      }
      final tokens = tester
          .element(find.byType(DayTaskTotalsCard))
          .designTokens;
      final bars = tester
          .widgetList<LinearProgressIndicator>(
            find.byType(LinearProgressIndicator),
          )
          .toList();
      // Only a budget has a bar; it is grey until it is overrun.
      expect(bars.map((bar) => bar.value), [150 / 180, 1, 1]);
      expect(bars.map((bar) => bar.color), [
        tokens.colors.text.lowEmphasis,
        tokens.colors.alert.warning.defaultColor,
        tokens.colors.text.lowEmphasis,
      ]);
    });
  });
}
