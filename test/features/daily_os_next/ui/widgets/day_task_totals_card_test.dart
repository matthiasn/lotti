import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_task_totals_card.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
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

Future<void> _pump(WidgetTester tester, List<TimeBlock> blocks) =>
    tester.pumpWidget(
      makeTestableWidget2(
        Material(child: DayTaskTotalsCard(blocks: blocks)),
        mediaQueryData: const MediaQueryData(size: Size(1280, 900)),
      ),
    );

void main() {
  tearDown(() => beamToNamedOverride = null);

  group('DayTaskTotalsCard', () {
    testWidgets(
      'one row per task with its summed time, most first, under a total',
      (tester) async {
        await _pump(tester, [
          _session('a', 't-write', 'Write report', 30),
          _session('b', 't-call', 'Client call', 50, category: _home),
          _session('c', 't-write', 'Write report', 40),
          _session('d', null, 'Workout', 45),
        ]);
        final messages = tester
            .element(find.byType(DayTaskTotalsCard))
            .messages;
        double top(Finder f) => tester.getTopLeft(f).dy;

        expect(find.text(messages.dailyOsNextAgendaTaskTotals), findsOneWidget);
        // Time on no task is left out of the rows and the total.
        expect(find.text('Workout'), findsNothing);
        expect(find.text('2h'), findsOneWidget);
        expect(find.text('1h 10m'), findsOneWidget);
        expect(find.text('50m'), findsOneWidget);
        expect(
          top(find.text('Write report')),
          lessThan(top(find.text('Client call'))),
        );
        // Each row leads with its category's dot.
        final dots = tester
            .widgetList<DayCategoryDot>(find.byType(DayCategoryDot))
            .map((dot) => dot.colorHex);
        expect(dots, [_work.colorHex, _home.colorHex]);
      },
    );

    testWidgets('a row opens its task', (tester) async {
      String? opened;
      beamToNamedOverride = (path) => opened = path;
      await _pump(tester, [_session('a', 't-write', 'Write report', 30)]);

      await tester.tap(find.text('Write report'));
      expect(opened, '/tasks/t-write');
    });

    testWidgets('no time on a task renders nothing', (tester) async {
      await _pump(tester, [_session('d', null, 'Workout', 45)]);

      expect(find.byKey(const Key('daily_os_task_totals_card')), findsNothing);
      expect(find.byType(DayRowScaffold), findsNothing);
    });
  });
}
