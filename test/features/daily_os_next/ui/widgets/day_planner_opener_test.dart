import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_planner_opener.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/live_task_metadata.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../widget_test_utils.dart';

final _day = DateTime(2026, 6, 8);

Task _task(String id, String title) {
  final task = TestTaskFactory.create(id: id, title: title);
  return task.copyWith(data: task.data.copyWith(due: _day));
}

void main() {
  late List<String> replies;

  Future<void> pump(
    WidgetTester tester,
    List<Task> due, {
    bool fails = false,
  }) async {
    replies = [];
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Material(
          child: DayPlannerOpener(day: _day, onReply: replies.add),
        ),
        overrides: [
          dayOpenDueTasksProvider.overrideWith(
            (ref, date) async =>
                fails ? throw StateError('no tasks today') : due,
          ),
          liveTaskMetadataProvider.overrideWith(
            (ref, id) async => const LiveTaskMetadata(),
          ),
        ],
        mediaQueryData: const MediaQueryData(size: Size(480, 900)),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('names what is due, says it goes in first, and asks about '
      'fixed appointments', (tester) async {
    await pump(tester, [
      _task('feed', 'Feed the emperor penguins'),
      _task('ice', 'Order the ice blocks'),
    ]);
    final messages = tester.element(find.byType(DayPlannerOpener)).messages;

    expect(find.text(messages.dailyOsPlannerOpenerDue(2)), findsOneWidget);
    expect(find.text('Feed the emperor penguins'), findsOneWidget);
    expect(find.text('Order the ice blocks'), findsOneWidget);
    expect(find.text(messages.dailyOsPlannerOpenerAskWithDue), findsOneWidget);
  });

  testWidgets('one tap answers "no fixed appointments" as the user', (
    tester,
  ) async {
    await pump(tester, [_task('feed', 'Feed the emperor penguins')]);
    final messages = tester.element(find.byType(DayPlannerOpener)).messages;

    await tester.tap(find.byKey(const Key('day_planner_opener_plan_it')));
    await tester.pump();

    expect(replies, [messages.dailyOsPlannerOpenerPlanIt]);
  });

  testWidgets('names five and counts the rest', (tester) async {
    await pump(tester, [
      for (var index = 0; index < 7; index++)
        _task('task-$index', 'Count penguin colony $index'),
    ]);
    final messages = tester.element(find.byType(DayPlannerOpener)).messages;

    expect(find.textContaining('Count penguin colony'), findsNWidgets(5));
    expect(find.text(messages.dailyOsPlannerOpenerMore(2)), findsOneWidget);
  });

  testWidgets('with nothing due, it only asks', (tester) async {
    await pump(tester, const []);
    final messages = tester.element(find.byType(DayPlannerOpener)).messages;

    expect(find.text(messages.dailyOsPlannerOpenerAsk), findsOneWidget);
    expect(find.text(messages.dailyOsPlannerOpenerDue(0)), findsNothing);
    expect(
      find.byKey(const Key('day_planner_opener_plan_it')),
      findsOneWidget,
    );
  });

  testWidgets('a failed read still asks, without the list', (tester) async {
    await pump(tester, const [], fails: true);
    final messages = tester.element(find.byType(DayPlannerOpener)).messages;

    expect(find.text(messages.dailyOsPlannerOpenerAsk), findsOneWidget);
    expect(
      find.byKey(const Key('day_planner_opener_plan_it')),
      findsOneWidget,
    );
  });
}
