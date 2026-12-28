import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_missed_work_provider.dart';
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

const _category = DayAgentCategory(id: 'c', name: 'Work', colorHex: '3366CC');

TimeBlock _block(
  String title,
  int start,
  int end, {
  TimeBlockType type = TimeBlockType.ai,
}) => TimeBlock(
  id: 'b-$title',
  title: title,
  start: _day.add(Duration(hours: start)),
  end: _day.add(Duration(hours: end)),
  type: type,
  state: TimeBlockState.drafted,
  category: _category,
);

DraftPlan _plan(List<TimeBlock> blocks) => DraftPlan(
  dayDate: _day,
  blocks: blocks,
  bands: const [],
  capacityMinutes: 480,
  scheduledMinutes: 0,
);

DayMissedTask _missed(String title, int start) =>
    (taskId: title, title: title, block: _block(title, start, start + 1));

void main() {
  late List<String> replies;
  late List<String> drafts;

  Future<void> pump(
    WidgetTester tester,
    List<Task> due, {
    bool fails = false,
    DraftPlan? plan,
    List<DayMissedTask> missed = const [],
    DateTime? now,
  }) => withClock(Clock.fixed(now ?? _day), () async {
    replies = [];
    drafts = [];
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Material(
          child: DayPlannerOpener(
            day: _day,
            onReply: replies.add,
            onDraft: drafts.add,
          ),
        ),
        overrides: [
          currentDraftPlanProvider.overrideWith((ref, date) async => plan),
          dayMissedWorkProvider.overrideWith((ref, date) => missed),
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
  });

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

  testWidgets('a planned day says how full it is and asks about leaving; that '
      'answer starts in the composer', (tester) async {
    await pump(tester, const [], plan: _plan([_block('Feed', 9, 15)]));
    final messages = tester.element(find.byType(DayPlannerOpener)).messages;

    expect(
      find.text(
        '6h is planned and 2h is free. Do you have to leave at a set time?',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('day_planner_opener_leave')));
    expect(drafts, ['I have to leave at ']);
    expect(replies, isEmpty);
    await tester.tap(find.text(messages.dailyOsPlannerReplyTooMuch));
    expect(replies, [messages.dailyOsPlannerReplyTooMuch]);
  });

  testWidgets('says when the day is full, over, or ends at a leaving time, '
      'which is no planned work', (tester) async {
    Future<String> sentence(List<TimeBlock> blocks) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await pump(tester, const [], plan: _plan(blocks));
      return tester
          .widgetList<Text>(
            find.descendant(
              of: find.byKey(const Key('day_planner_opener')),
              matching: find.byType(Text),
            ),
          )
          .first
          .data!;
    }

    expect(
      await sentence([_block('Feed', 9, 17)]),
      startsWith('8h is planned'),
    );
    expect(await sentence([_block('Feed', 9, 18)]), contains('1h'));
    final leaving = await sentence([
      _block('Feed', 9, 17),
      _block('Leaving', 18, 24, type: TimeBlockType.buffer),
    ]);
    expect(leaving, allOf(contains('8h'), contains('6:00')));
    expect(find.byKey(const Key('day_planner_opener_leave')), findsNothing);
  });

  testWidgets('what got done is asked of today only', (tester) async {
    final plan = _plan([_block('Feed', 9, 15)]);
    await pump(tester, const [], plan: plan, now: DateTime(2026, 6, 7, 21));
    final messages = tester.element(find.byType(DayPlannerOpener)).messages;
    expect(find.text(messages.dailyOsPlannerReplyDone), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester, const [], plan: plan);
    await tester.tap(find.text(messages.dailyOsPlannerReplyDone));
    expect(replies, [messages.dailyOsPlannerReplyDone]);
  });

  testWidgets('one piece of missed work is named with its time, and one tap '
      'asks to replan', (tester) async {
    await pump(
      tester,
      const [],
      plan: _plan([_block('Feed', 9, 10)]),
      missed: [_missed('Feed', 9)],
    );
    final messages = tester.element(find.byType(DayPlannerOpener)).messages;

    expect(
      find.text(messages.dailyOsPlannerMissedOne('Feed', '9:00 AM')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('day_planner_replan')));
    expect(replies, [messages.dailyOsPlannerReplyReplan]);
  });

  testWidgets('several are listed with their times, five at most', (
    tester,
  ) async {
    await pump(
      tester,
      const [],
      plan: _plan([_block('Feed', 9, 10)]),
      missed: [for (var i = 0; i < 6; i++) _missed('Colony $i', 9 + i)],
    );
    final messages = tester.element(find.byType(DayPlannerOpener)).messages;

    expect(find.text(messages.dailyOsPlannerMissedMany(6)), findsOneWidget);
    expect(find.textContaining('Colony'), findsNWidgets(5));
    expect(find.text('10:00 AM'), findsOneWidget);
    expect(find.text(messages.dailyOsPlannerOpenerMore(1)), findsOneWidget);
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
