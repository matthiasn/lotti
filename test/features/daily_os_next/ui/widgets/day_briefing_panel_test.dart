import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/day_briefing_data.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_progress_state.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/ui/agent_internals_panel.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_briefing_writer.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_due_tasks.dart';
import 'package:lotti/features/daily_os_next/logic/day_goals.dart';
import 'package:lotti/features/daily_os_next/state/day_agenda_filter_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_briefing_controller.dart';
import 'package:lotti/features/daily_os_next/state/day_briefing_task_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_focus_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goals_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_panel.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_task.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/ui/unified/goal_today_block.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/habits/state/habits_state.dart';
import 'package:lotti/features/tasks/state/task_one_liner_provider.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/task_progress_controller.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamedOverride;
import 'package:lotti/utils/consts.dart';
import 'package:lotti/widgets/day_indicators/day_mark.dart';
import 'package:lotti/widgets/day_indicators/day_mark_styles.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../test_utils/material_ui_finders.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/entity_factories.dart';
import '../../../goals/helpers/goal_habit_fixtures.dart';
import '../../../goals/helpers/goal_home_fixtures.dart';
import '../../../goals/helpers/goal_task_fixtures.dart';
import '../../../habits/test_utils.dart';
import '../../../tts/test_utils.dart';

final _day = DateTime(2026, 6, 8);
DateTime _at(int hour, [int minute = 0]) => DateTime(2026, 6, 8, hour, minute);

DayBriefingEntity _briefing({
  required DateTime writtenAt,
  bool mayNamePrivate = false,
  String lead = 'The feeder comes first.',
}) => makeTestDayBriefing(
  dayId: 'dayplan-2026-06-08',
  updatedAt: writtenAt,
  data: DayBriefingData(
    lead: lead,
    mayNamePrivate: mayNamePrivate,
    goalLines: const {
      'swim': 'There is room before lunch.',
      'sleep': 'Lights out by ten.',
    },
    goalsFrom: const {'swim': 0, 'sleep': 20 * 60},
  ),
);

Task _task(String id, String title, {required bool private}) {
  final task = TestTaskFactory.create(id: id, title: title);
  return task.copyWith(meta: task.meta.copyWith(private: private));
}

DayGoal _goal(String id, String title) =>
    (agentId: id, title: title, measured: null, verdict: null, progress: null);

const DayGoal _swim = (
  agentId: 'swim',
  title: 'Swim to the far floe',
  measured: DayMarkState.partial,
  verdict: null,
  progress: null,
);
final DayGoal _sleep = _goal('sleep', 'Sleep eight hours');
final DayGoal _read = _goal('read', 'Read the ice report');

void main() {
  late DayBriefingEntity? stored;
  late Completer<void>? holding;
  late bool unreadable;
  late _Controller controller;
  late AppLocalizations messages;

  setUp(() {
    stored = _briefing(writtenAt: _at(9));
    holding = null;
    unreadable = false;
    controller = _Controller();
  });
  tearDown(() => beamToNamedOverride = null);

  Future<void> pump(
    WidgetTester tester, {
    DateTime? now,
    DayDueTasks? due,
    DayGoals goals = (open: const [], achieved: const []),
    Map<String, GoalHomeRow> homes = const {},
    List<HabitDefinition> habits = const [],
    bool leftOnly = false,
    Set<String> flags = const {},
    bool privateTasks = false,
    bool speaks = false,
    Widget? child,
    String? focusTaskId,
  }) => withClock(Clock.fixed(now ?? _at(9, 30)), () async {
    // A notifier serves one container only.
    controller = _Controller(
      writing: controller.writing,
      error: controller.error,
    );
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: SingleChildScrollView(
            child:
                child ??
                DayBriefingPanel(
                  draft: DraftPlan.emptyForDay(_day),
                  actualBlocks: [
                    TimeBlock(
                      id: 's',
                      title: 'Fix the feeder',
                      start: _at(8),
                      end: _at(8, 35),
                      type: TimeBlockType.manual,
                      state: TimeBlockState.completed,
                      category: const DayAgentCategory(
                        id: 'c',
                        name: 'Ops',
                        colorHex: '5ED4B7',
                      ),
                      taskId: 'feeder',
                    ),
                  ],
                ),
          ),
        ),
        overrides: [
          dayBriefingProvider.overrideWith((ref, day) async {
            await holding?.future;
            if (unreadable) throw StateError('disk gone');
            return stored;
          }),
          dayBriefingControllerProvider.overrideWith2((_) => controller),
          dayDueTasksProvider.overrideWith(
            (ref, day) async =>
                due ??
                (
                  notDone: [TestTaskFactory.create(id: 'feeder')],
                  done: [TestTaskFactory.create(id: 'census')],
                ),
          ),
          taskOneLinerProvider.overrideWith(
            (ref, id) => id == 'feeder' ? 'One screw is missing.' : 'Counted.',
          ),
          dayBriefingTaskProvider.overrideWith(
            (ref, id) async => _task(
              id,
              id == 'feeder' ? 'Fix the feeder' : 'Count the colony',
              private: privateTasks,
            ),
          ),
          taskProgressControllerProvider.overrideWith2(_NoProgress.new),
          dayFocusProvider.overrideWith(
            (ref, day) async => focusTaskId == null
                ? null
                : (
                    item: EveningPlanItem(
                      id: 'i',
                      title: 'Focus',
                      taskId: focusTaskId,
                    ),
                    task: null,
                  ),
          ),
          dayGoalsProvider.overrideWith((ref, day) async => goals),
          habitsNowProvider.overrideWithValue(() => now ?? _at(9, 30)),
          habitsControllerProvider.overrideWith(
            () => FakeHabitsController(
              HabitsState.initial().copyWith(habitDefinitions: habits),
            ),
          ),
          goalHomeEntriesProvider.overrideWithValue((
            resolved: true,
            entries: [
              for (final goal in [...goals.open, ...goals.achieved])
                goalTestHomeEntry(
                  goalTestIdentity(goal.agentId, goal.title),
                  homes[goal.agentId] ?? GoalHomeRow.none,
                ),
            ],
          )),
          agentResolvedSetupProvider.overrideWith((ref, id) async => null),
          configFlagProvider.overrideWith(
            (ref, name) => Stream.value(
              flags.contains(name) ||
                  (speaks && name == enableAiSummaryTtsFlag),
            ),
          ),
          if (speaks) ttsEngineProvider.overrideWithValue(FakeTtsEngine()),
          dayAgendaLeftOnlyProvider.overrideWithBuild((_, _) => leftOnly),
        ],
        mediaQueryData: const MediaQueryData(size: Size(900, 900)),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();
    messages = tester.element(find.byType(Scaffold)).messages;
  });

  /// Unfolds [row], at the hour the panel was pumped at.
  Future<void> unfold(WidgetTester tester, Finder row) =>
      withClock(Clock.fixed(_at(9, 30)), () async {
        await tester.tap(row);
        await tester.pump();
      });

  final doneTasks = find.byKey(const ValueKey('day_briefing_done_tasks'));
  final doneGoals = find.byKey(const ValueKey('day_briefing_done_goals'));
  final lead = find.byKey(const ValueKey('day_briefing_lead'));
  final writing = find.byKey(const ValueKey('day_briefing_writing'));
  final hint = find.byKey(const ValueKey('day_briefing_hint'));
  final outdated = find.byKey(const ValueKey('day_briefing_outdated'));
  final update = find.byKey(const ValueKey('day_briefing_update'));
  final later = find.byKey(const ValueKey('day_briefing_later'));
  double Function(Finder) topIn(WidgetTester tester) =>
      (finder) => tester.getTopLeft(finder).dy;

  testWidgets('says where the day stands, then each task with its own '
      'one-liner, the done ones folded last', (tester) async {
    final top = topIn(tester);
    await pump(tester);

    expect(tester.widget<Text>(lead).data, 'The feeder comes first.');
    expect(find.text('One screw is missing.'), findsOneWidget);
    final order = [
      lead,
      find.text(messages.navTabTitleTasks),
      find.text('Fix the feeder'),
      doneTasks,
      update,
    ].map(top).toList();
    expect(order, [...order]..sort());
    expect(find.text('Count the colony'), findsNothing);

    await unfold(tester, doneTasks);
    await tester.pump();
    expect(
      top(find.text('Count the colony')),
      inInclusiveRange(top(doneTasks), top(update)),
    );
    final done = tester.widget<DayBriefingTaskItem>(
      find.byType(DayBriefingTaskItem).last,
    );
    expect(done.entry.done, isTrue);
    expect(find.text('Counted.'), findsNothing);
    // No goals: no heading over nothing.
    expect(find.text(messages.dailyOsBriefingGoalsNow), findsNothing);
  });

  testWidgets("What's left leaves out what is done", (tester) async {
    await pump(
      tester,
      leftOnly: true,
      goals: (open: [_swim], achieved: [_read]),
    );
    expect(find.text('Fix the feeder'), findsOneWidget);
    expect(doneTasks, findsNothing);
    expect(find.text(_swim.title), findsOneWidget);
    expect(doneGoals, findsNothing);
  });

  group('the first briefing', () {
    testWidgets('holds its place while it is written', (tester) async {
      stored = null;
      controller = _Controller(writing: true);
      await pump(tester);
      expect(writing, findsOneWidget);
      expect(
        find.bySemanticsLabel(messages.dailyOsBriefingWriting),
        findsOneWidget,
      );
      expect(hint, findsNothing);
      expect(find.text('Fix the feeder'), findsOneWidget);
    });

    testWidgets('tried again after a failure, the tasks on screen stay', (
      tester,
    ) async {
      stored = null;
      controller = _Controller(error: 'quota exceeded');
      await pump(tester);
      final task = tester.element(find.byType(DayBriefingTaskItem).first);

      controller.startWriting();
      await tester.pump();
      expect(writing, findsOneWidget);
      expect(find.textContaining('quota exceeded'), findsNothing);
      expect(
        tester.element(find.byType(DayBriefingTaskItem).first),
        same(task),
      );
    });

    testWidgets('one that cannot be read says so and offers Update', (
      tester,
    ) async {
      unreadable = true;
      await pump(tester);
      expect(writing, findsNothing);
      expect(find.textContaining('disk gone'), findsOneWidget);
      expect(find.text('Fix the feeder'), findsOneWidget);
      await tester.tap(update);
      expect(controller.writes, 1);
    });

    testWidgets('a day with nothing to brief says so and offers Update', (
      tester,
    ) async {
      stored = null;
      await pump(tester, due: (notDone: const [], done: const []));
      expect(tester.widget<Text>(hint).data, messages.dailyOsBriefingEmpty);
      expect(find.text(messages.navTabTitleTasks), findsNothing);

      await tester.tap(update);
      expect(controller.writes, 1);
    });

    for (final (name, error, words)
        in <
          (
            String,
            Object,
            String Function(AppLocalizations),
          )
        >[
          (
            'no model',
            const DayBriefingNoModelException(),
            (m) => m.dailyOsBriefingNoModel,
          ),
          (
            'an answer without one',
            const DayBriefingException('no lead'),
            (m) => m.dailyOsBriefingUnreadable,
          ),
          (
            "the provider's own words",
            'quota exceeded',
            (m) => m.dailyOsBriefingFailed('quota exceeded'),
          ),
        ]) {
      testWidgets('failed, it says why, and still lists the tasks: $name', (
        tester,
      ) async {
        stored = null;
        controller = _Controller(error: error);
        await pump(tester);
        expect(find.text(words(messages)), findsOneWidget);
        expect(hint, findsNothing);
        expect(find.text('Fix the feeder'), findsOneWidget);
      });
    }
  });

  testWidgets('an update keeps the words shown until the new ones are '
      'there, and after a failure', (tester) async {
    controller = _Controller(writing: true);
    await pump(tester);
    expect(lead, findsOneWidget);
    expect(writing, findsNothing);
    expect(tester.widget<DesignSystemButton>(update).isLoading, isTrue);

    // Read again: the old words stay mounted while that loads.
    final element = tester.element(lead);
    holding = Completer();
    stored = _briefing(writtenAt: _at(9, 20), lead: 'All done.');
    ProviderScope.containerOf(element).invalidate(dayBriefingProvider(_day));
    await tester.pump();
    expect(tester.element(lead), same(element));
    holding!.complete();
    await tester.pump();
    await tester.pump();
    expect(tester.widget<Text>(lead).data, 'All done.');

    controller.fail('quota exceeded');
    await tester.pump();
    expect(lead, findsOneWidget);
    expect(find.textContaining('quota exceeded'), findsOneWidget);
  });

  group('written a while ago', () {
    testWidgets('it is current for an hour, then says when it was written, '
        'and Update leads', (tester) async {
      final top = topIn(tester);
      await pump(tester, now: _at(9, 59));
      expect(outdated, findsNothing);
      expect(top(update), greaterThan(top(lead)));

      await tester.pumpWidget(const SizedBox.shrink());
      await pump(tester, now: _at(10));
      expect(
        tester.widget<Text>(outdated).data,
        messages.dailyOsBriefingOutdated('9:00 AM'),
      );
      expect(update, findsOneWidget);
      expect(top(update), lessThan(top(lead)));
      await tester.tap(update);
      expect(controller.writes, 1);
    });

    testWidgets('one of the evening before names its date, but only once the '
        'day has begun', (tester) async {
      stored = _briefing(writtenAt: DateTime(2026, 6, 7, 20));
      await pump(tester, now: DateTime(2026, 6, 7, 23));
      expect(outdated, findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await pump(tester, now: _at(7));
      expect(tester.widget<Text>(outdated).data, contains('6/7/2026'));
    });

    testWidgets('one of late in the evening stays the last word on a day that '
        'is over', (tester) async {
      stored = _briefing(writtenAt: _at(23, 10));
      await pump(tester, now: DateTime(2026, 6, 12, 9));
      expect(outdated, findsNothing);
      expect(lead, findsOneWidget);
    });
  });

  testWidgets('written while private entries showed, it is hidden with them', (
    tester,
  ) async {
    stored = _briefing(writtenAt: _at(9), mayNamePrivate: true);
    await pump(tester);
    expect(lead, findsNothing);
    // The task's own words are not the planner's.
    expect(find.text('One screw is missing.'), findsOneWidget);
    expect(tester.widget<Text>(hint).data, messages.dailyOsBriefingIntro);

    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester, flags: {privateFlag});
    expect(lead, findsOneWidget);
  });

  group('goals', () {
    final today = DateTime.utc(2026, 6, 8);

    testWidgets('a goal waits for its hour: sleep is only named in the '
        'morning, and raised in the evening', (tester) async {
      await pump(
        tester,
        goals: (open: [_sleep, _swim], achieved: const []),
        homes: {'swim': goalTestOpenRow('Swim', today: today)},
        habits: [goalTestHabit('Swim', 'Swim')],
      );
      expect(find.text(messages.dailyOsBriefingGoalsNow), findsOneWidget);
      expect(find.text(_swim.title), findsOneWidget);
      expect(find.text('There is room before lunch.'), findsOneWidget);
      expect(find.byType(GoalTodayAction), findsNothing);
      await unfold(tester, find.text(_swim.title));
      expect(
        find.text(
          dayMarkStateLabel(
            tester.element(find.byType(DayBriefingPanel)),
            DayMarkState.partial,
          ),
        ),
        findsOneWidget,
      );
      expect(find.byType(GoalTodayAction), findsOneWidget);
      expect(find.text(_sleep.title), findsNothing);
      expect(
        tester.widget<Text>(later).data,
        messages.dailyOsBriefingLaterToday(_sleep.title),
      );

      await tester.pumpWidget(const SizedBox.shrink());
      stored = _briefing(writtenAt: _at(20, 30));
      await pump(
        tester,
        now: _at(20, 30),
        goals: (open: [_sleep], achieved: const []),
      );
      expect(find.text(_sleep.title), findsOneWidget);
      expect(find.text('Lights out by ten.'), findsOneWidget);
      expect(later, findsNothing);
    });

    testWidgets("a habit's own hour outweighs the planner's", (tester) async {
      HabitDefinition swimsFrom(int hour) =>
          goalTestHabit('Swim', 'Swim').copyWith(
            habitSchedule: HabitSchedule.daily(
              requiredCompletions: 1,
              showFrom: DateTime(2026, 1, 1, hour),
            ),
          );
      for (final (hour, shown) in [(18, findsNothing), (6, findsOneWidget)]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await pump(
          tester,
          goals: (open: [_swim], achieved: const []),
          homes: {'swim': goalTestOpenRow('Swim', today: today)},
          habits: [swimsFrom(hour)],
        );
        expect(find.text(_swim.title), shown);
      }
    });

    testWidgets('the one that needs the user leads, the achieved one ends; '
        'each opens its goal', (tester) async {
      final top = topIn(tester);
      String? opened;
      beamToNamedOverride = (path) => opened = path;
      await pump(
        tester,
        goals: (
          open: [_goal('any', 'Any day'), _swim],
          achieved: [_read],
        ),
        homes: {
          'swim': goalTestOpenRow(
            'Swim',
            today: today,
            nextStep: goalTestTask('goggles', title: 'Buy goggles'),
            nextStepDue: true,
          ),
        },
      );
      final order = [
        find.text(_swim.title),
        find.text('Any day'),
        doneGoals,
      ].map(top).toList();
      expect(order, [...order]..sort());
      await unfold(tester, doneGoals);
      expect(top(find.text(_read.title)), greaterThan(top(doneGoals)));

      await unfold(tester, find.text(_swim.title));
      expect(find.textContaining('Buy goggles'), findsOneWidget);
      await tester.tap(find.text(messages.dailyOsBriefingOpenGoal));
      expect(opened, contains('swim'));
    });

    testWidgets('a private next step shows only while private entries do', (
      tester,
    ) async {
      final step = goalTestTask('gift', title: 'Buy a secret gift');
      for (final flags in [
        {privateFlag},
        <String>{},
      ]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await pump(
          tester,
          flags: flags,
          goals: (open: [_swim], achieved: const []),
          homes: {
            // As read before private entries were hidden.
            'swim': goalTestOpenRow(
              'Swim',
              today: today,
              nextStep: step.copyWith(meta: step.meta.copyWith(private: true)),
              nextStepDue: true,
            ),
          },
        );
        await unfold(tester, find.text(_swim.title));
        expect(
          find.textContaining('Buy a secret gift'),
          flags.isEmpty ? findsNothing : findsOneWidget,
        );
      }
    });

    testWidgets('one asking only for a hidden private step does not lead', (
      tester,
    ) async {
      final step = goalTestTask('gift', title: 'Buy a secret gift');
      await pump(
        tester,
        goals: (open: [_goal('gift', 'Gifts'), _swim], achieved: const []),
        homes: {
          'gift': GoalHomeRow(
            group: GoalHomeGroup.today,
            nextStep: step.copyWith(meta: step.meta.copyWith(private: true)),
            nextStepDue: true,
          ),
          'swim': goalTestOpenRow('Swim', today: today),
        },
        habits: [goalTestHabit('Swim', 'Swim')],
      );
      final top = topIn(tester);
      expect(top(find.text(_swim.title)), lessThan(top(find.text('Gifts'))));
    });

    testWidgets('its line goes once the hour it spoke of has passed', (
      tester,
    ) async {
      await pump(
        tester,
        now: _at(12),
        goals: (open: [_swim], achieved: const []),
      );
      expect(find.text(_swim.title), findsOneWidget);
      expect(find.text('There is room before lunch.'), findsNothing);
      // A task's line stays: the notice says how old it is.
      expect(find.text('One screw is missing.'), findsOneWidget);
    });
  });

  testWidgets('what depends on the hour follows it while the briefing is '
      'open', (tester) async {
    await pump(tester, now: _at(9, 59));
    expect(outdated, findsNothing);
    await withClock(
      Clock.fixed(_at(10)),
      () => tester.pump(const Duration(minutes: 1)),
    );
    expect(outdated, findsOneWidget);
  });

  testWidgets('reads the words aloud, each line after its title', (
    tester,
  ) async {
    await pump(
      tester,
      speaks: true,
      goals: (open: [_swim], achieved: const []),
    );
    final voice = tester.widget<SummaryReadAloudButton>(
      find.byType(SummaryReadAloudButton),
    );
    expect(voice.sourceId, 'day-briefing-report:2026-06-08');
    expect(
      voice.text,
      'The feeder comes first.\n\n'
      'Fix the feeder: One screw is missing.\n\n'
      'Swim to the far floe: There is room before lunch.',
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester);
    expect(find.byType(SummaryReadAloudButton), findsNothing);
  });

  testWidgets('a task made private since is not read aloud by name', (
    tester,
  ) async {
    await pump(tester, speaks: true, privateTasks: true);
    expect(find.text('Fix the feeder'), findsNothing);
    expect(
      tester
          .widget<SummaryReadAloudButton>(find.byType(SummaryReadAloudButton))
          .text,
      'The feeder comes first.',
    );
  });

  testWidgets("opens the planner's details", (tester) async {
    await pump(tester);
    await tester.tap(findMaterialTooltip(messages.aiInternalsTitle));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(
      tester
          .widget<AgentInternalsPanel>(find.byType(AgentInternalsPanel))
          .agentId,
      dailyOsPlannerAgentId,
    );
  });

  testWidgets('the button unfolds the briefing for the day, focus and '
      'language at hand, and says whether it is open', (tester) async {
    await pump(
      tester,
      child: DayBriefingButton(draft: DraftPlan.emptyForDay(_day)),
      focusTaskId: 'feeder',
    );
    final semantics = tester.ensureSemantics();
    final button = find.text(messages.dailyOsBriefingOpen);
    expect(find.byIcon(LottiIcons.chevronDown), findsOneWidget);
    await tester.tap(button);
    await tester.pump();
    expect(controller.toggles.single, ('en', 'feeder'));
    expect(find.byIcon(LottiIcons.chevronUp), findsOneWidget);
    expect(
      tester.getSemantics(button),
      isSemantics(isButton: true, isExpanded: true),
    );
    semantics.dispose();
  });
}

/// Records what is asked of it, in place of writing.
class _Controller extends DayBriefingController {
  new({this.writing = false, this.error}) : super(_day);

  final bool writing;
  final Object? error;
  int writes = 0;
  final List<(String, String?)> toggles = [];

  @override
  DayBriefingState build() => (open: false, writing: writing, error: error);

  void startWriting() => state = (open: true, writing: true, error: null);

  void fail(Object error) => state = (open: true, writing: false, error: error);

  @override
  Future<void> toggle({
    required DraftPlan draft,
    required String languageCode,
    String? focusTaskId,
  }) async {
    toggles.add((languageCode, focusTaskId));
    state = (open: !state.open, writing: false, error: null);
  }

  @override
  Future<void> write({
    required DraftPlan draft,
    required String languageCode,
    String? focusTaskId,
    bool onlyIfMissing = false,
  }) async => writes++;
}

class _NoProgress extends TaskProgressController {
  new(super.id);

  @override
  Future<TaskProgressState?> build() async => null;
}
