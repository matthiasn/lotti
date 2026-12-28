import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_goal_offer.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goal_offer_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_missed_work_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_planner_chat_controller.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_planner_opener.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/live_task_metadata.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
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

/// Keeps the answers to a goal's offer.
class _RecordingChat extends DayPlannerChatController {
  new() : super(_day);

  final List<(String, String?)> answers = [];

  /// Thrown instead of keeping an answer.
  Error? error;

  @override
  Future<void> answerGoalOffer(String goalId, {String? words}) async {
    if (error case final error?) throw error;
    answers.add((goalId, words));
  }
}

void main() {
  late List<String> replies;
  late List<String> drafts;
  late _RecordingChat chat;

  Future<void> pump(
    WidgetTester tester,
    List<Task> due, {
    bool fails = false,
    DraftPlan? plan,
    List<DayMissedTask> missed = const [],
    DateTime? now,
    DayGoalOffer? offer,
  }) => withClock(Clock.fixed(now ?? _day), () async {
    replies = [];
    drafts = [];
    chat = _RecordingChat();
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: DayPlannerOpener(
            day: _day,
            onReply: replies.add,
            onDraft: drafts.add,
          ),
        ),
        overrides: [
          currentDraftPlanProvider.overrideWith((ref, date) async => plan),
          dayMissedWorkProvider.overrideWith((ref, date) => missed),
          dayGoalOfferProvider.overrideWith((ref, date) => offer),
          dayPlannerChatControllerProvider(_day).overrideWith(() => chat),
          dayOpenDueTasksProvider.overrideWith(
            (ref, date) async =>
                fails ? throw StateError('no tasks today') : due,
          ),
          liveTaskMetadataProvider.overrideWith(
            (ref, id) async => LiveTaskMetadata(
              title: id == 'live' ? 'Feed the emperors' : null,
            ),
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

  group('a goal that is behind', () {
    DayGoalOffer offer({
      GoalHomeCount? count = const (
        done: 1,
        target: 3,
        window: GoalWindow.calendarWeek(),
      ),
      ({DateTime start, TimeBlock? after})? spot,
    }) => (
      goal: (
        goalId: 'goal-fit',
        title: 'Fit for the ice',
        count: count,
        item: 'Stretch',
        task: null,
      ),
      spot: spot,
    );
    final four = _day.add(const Duration(hours: 16));
    final plan = _plan([_block('Feed', 9, 15)]);

    testWidgets('is offered with its count after a block, in place of the '
        'other questions, and yes says so in words that stand alone', (
      tester,
    ) async {
      await pump(
        tester,
        const [],
        plan: plan,
        offer: offer(spot: (start: four, after: _block('Feed', 9, 15))),
      );
      expect(find.text('6h is planned and 2h is free.'), findsOneWidget);
      expect(
        find.text(
          'Fit for the ice is behind, 1 of 3 this week. '
          'Shall I add Stretch after Feed?',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('day_planner_opener_leave')), findsNothing);

      await tester.tap(find.byKey(const Key('day_planner_goal_yes')));
      expect(chat.answers, [('goal-fit', 'Add Stretch after Feed')]);
      expect(replies, isEmpty);
    });

    testWidgets("names the block by its task's title of now", (tester) async {
      await setUpTestGetIt();
      addTearDown(tearDownTestGetIt);
      await pump(
        tester,
        const [],
        plan: plan,
        offer: offer(
          spot: (
            start: four,
            after: _block('Old name', 9, 15).copyWith(taskId: 'live'),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('day_planner_goal_yes')));
      expect(chat.answers.single.$2, 'Add Stretch after Feed the emperors');
    });

    testWidgets('names the hour with no block to follow, and "not today" '
        'sends nothing', (tester) async {
      await pump(
        tester,
        const [],
        plan: plan,
        offer: offer(count: null, spot: (start: four, after: null)),
      );
      final text = tester
          .widgetList<Text>(find.byType(Text))
          .map((text) => text.data)
          .firstWhere((text) => text?.startsWith('Fit') ?? false);
      expect(
        text,
        matches(
          r'^Fit for the ice is behind\. Shall I add Stretch at 4:00.PM\?$',
        ),
      );
      await tester.tap(find.byKey(const Key('day_planner_goal_yes')));
      await tester.tap(find.byKey(const Key('day_planner_goal_not_today')));
      expect(chat.answers.first.$2, matches(r'^Add Stretch at 4:00.PM$'));
      expect(chat.answers.last, ('goal-fit', null));
    });

    testWidgets('an answer that could not be kept says so and stays to be '
        'tapped again', (tester) async {
      await pump(tester, const [], plan: plan, offer: offer());
      chat.error = StateError('no plan');
      final notToday = find.byKey(const Key('day_planner_goal_not_today'));
      await tester.tap(notToday);
      await tester.pump();

      expect(
        find.text(tester.element(notToday).messages.dailyOsNextGenericError),
        findsOneWidget,
      );
      expect(notToday, findsOneWidget);
    });

    testWidgets('on a full day it says so and adds nothing', (tester) async {
      await pump(tester, const [], plan: plan, offer: offer());
      expect(
        find.text(
          'Fit for the ice is behind, 1 of 3 this week. '
          "There's no room left for it today.",
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('day_planner_goal_yes')), findsNothing);
      await tester.tap(find.byKey(const Key('day_planner_goal_not_today')));
      expect(chat.answers, [('goal-fit', null)]);
    });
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
