import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/companion_stage_page.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/companion/animation/mouth_track.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goal_steps_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_companion.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_coach_section.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/logic/goal_today_session.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/ui/pages/goal_today_session_page.dart';
import 'package:lotti/features/goals/ui/unified/unified_goal_row.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/features/tts/state/tts_model_repository.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../goals/helpers/goal_home_fixtures.dart';
import '../../../tts/test_utils.dart';

final _day = DateTime(2026, 6, 8);

void main() {
  setUpAll(registerAllFallbackValues);

  final now = DateTime(2026, 6, 8, 9);
  final today = GoalWindow.dayUtc(now);
  final swim = goalTestIdentity('goal-swim', 'Swim to the far floe');
  final rest = goalTestIdentity('goal-rest', 'Rest on Sundays');
  final rows = {swim.agentId: goalTestOpenRow('Morning swim', today: today)};
  final pods = TestTaskFactory.create(id: 'pods', title: 'Confirm pods');
  late GoalHomeEntries home;
  late Future<List<Task>> Function() due;
  late MockSettingsDb settings;

  setUp(() {
    home = (
      resolved: true,
      entries: [
        goalTestHomeEntry(swim, rows[swim.agentId]!),
        goalTestHomeEntry(rest, GoalHomeRow.none),
      ],
    );
    due = () async => const [];
    settings = MockSettingsDb();
    when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
  });

  Future<void> pump(
    WidgetTester tester, {
    DateTime? at,
    Map<String, GoalHomeRow>? live,
    List<Override> extra = const [],
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        SingleChildScrollView(child: DayCoachSection(date: _day)),
        overrides: [
          habitsNowProvider.overrideWithValue(() => at ?? now),
          goalHomeEntriesProvider.overrideWith((ref) => home),
          ...goalHomeBlockOverrides([swim, rest], live ?? rows),
          domainLoggerProvider.overrideWithValue(MockDomainLogger()),
          settingsDbProvider.overrideWithValue(settings),
          dayDueTasksProvider(_day).overrideWith(
            (ref) async => (notDone: await due(), done: const <Task>[]),
          ),
          agentResolvedSetupProvider(
            dailyOsPlannerAgentId,
          ).overrideWith((ref) async => null),
          ...extra,
        ],
        mediaQueryData: const MediaQueryData(size: Size(1280, 900)),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  final voice = [
    configFlagProvider.overrideWith(
      (ref, flagName) => Stream.value(switch (flagName) {
        enableAiSummaryTtsFlag || enableCompanionFlag => true,
        _ => false,
      }),
    ),
    ttsEngineProvider.overrideWithValue(FakeTtsEngine()),
    ttsPlaybackControllerProvider.overrideWith(
      () => TtsPlaybackController(logger: MockDomainLogger()),
    ),
    ttsModelRepositoryProvider.overrideWithValue(FakeTtsModelRepository()),
    // Her mouth track never loads, so her ticker settles on rest.
    spokenTrackLoaderProvider.overrideWithValue(
      (clip, text) => Completer<MouthTrack>().future,
    ),
  ];

  testWidgets('her line counts the goals that need the user and the tasks '
      'that wait, and the goals stand under it as their own rows', (
    tester,
  ) async {
    due = () async => [pods];
    await pump(tester);

    expect(
      find.text('One goal needs you today. One task waits on your day.'),
      findsOneWidget,
    );
    expect(find.text('Your goals today'), findsOneWidget);
    // The goal's own row, with the button that records it.
    expect(
      tester
          .widgetList<UnifiedGoalRow>(find.byType(UnifiedGoalRow))
          .map((row) => row.identity.agentId),
      [swim.agentId],
    );
    expect(find.text('Today: Morning swim'), findsOneWidget);

    double top(Finder finder) => tester.getTopLeft(finder).dy;
    final card = top(find.byKey(const ValueKey('day_coach_card')));
    final header = top(find.text('Your goals today'));
    final blocks = top(find.byKey(const ValueKey('day_coach_goal_blocks')));
    expect(card, lessThan(header));
    expect(header, lessThan(blocks));
  });

  testWidgets('Go through today is the one filled button, the same session '
      "as on Goals, opened from the day with the tasks that are not a goal's "
      'own row', (tester) async {
    final step = TestTaskFactory.create(id: 'step', title: 'Buy goggles');
    final withStep = goalTestOpenRow(
      'Morning swim',
      today: today,
      nextStep: step,
      nextStepDue: true,
    );
    home = (
      resolved: true,
      entries: [
        goalTestHomeEntry(swim, withStep),
        goalTestHomeEntry(rest, GoalHomeRow.none),
      ],
    );
    due = () async => [pods, step];
    await pump(tester, live: {swim.agentId: withStep});
    await tester.pump();

    final button = tester.widget<GoalTodaySessionButton>(
      find.byKey(const ValueKey('day_coach_go_through')),
    );
    expect(button.door, GoalTodayDoor.day);
    expect(button.entries, home.entries);
    expect(button.primary, isTrue);
    // Her last line counts the tasks still listed under Due, as they stand
    // when she says it.
    expect(button.dueTasks, dayOpenDueCountProvider(_day));
    expect(
      tester
          .widgetList<DesignSystemButton>(find.byType(DesignSystemButton))
          .where((b) => b.variant == DesignSystemButtonVariant.primary)
          .map((b) => b.label),
      ['Go through today'],
    );
    // The step is the goal's row, so her line counts one task, not two.
    expect(
      find.text('One goal needs you today. One task waits on your day.'),
      findsOneWidget,
    );
  });

  testWidgets('once gone through today the button is gone, her line stays', (
    tester,
  ) async {
    when(
      () => settings.itemByKey(any()),
    ).thenAnswer((_) async => '2026-06-08');
    await pump(tester);
    await tester.pump();

    expect(find.text('One goal needs you today.'), findsOneWidget);
    expect(find.text('Go through today'), findsNothing);
  });

  testWidgets('Play aloud says her line, the goals that wait and the tasks, '
      'and her figure is dressed as the header shows her', (tester) async {
    due = () async => [pods];
    await pump(tester, extra: voice);

    final control = tester.widget<SummaryReadAloudButton>(
      find.byType(SummaryReadAloudButton),
    );
    expect(control.sourceId, DayCoachSection.sourceIdFor(_day));
    expect(
      control.text,
      'One goal needs you today. '
      'Swim to the far floe. Today: Morning swim. '
      'One task waits on your day.',
    );
    final speaker = tester.widget<CompanionSpeaker>(
      find.byType(CompanionSpeaker),
    );
    expect(speaker.sourceId, DayCoachSection.sourceIdFor(_day));
    expect(speaker.dressedFor, DayBriefingCompanion.sourceIdFor(_day));

    // Stood up on her stage she wears what the card shows her in.
    await tester.tap(find.byKey(const ValueKey('goal-coach-figure')));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    final stage = tester.widget<CompanionStagePage>(
      find.byType(CompanionStagePage),
    );
    expect(stage.sourceId, DayCoachSection.sourceIdFor(_day));
    expect(stage.dressedFor, DayBriefingCompanion.sourceIdFor(_day));
    expect(stage.spokenText, control.text);
  });

  testWidgets('the goals and the tasks in her line stay while they are read '
      'again', (tester) async {
    due = () async => [pods];
    await pump(tester);
    final kept = tester.element(find.byType(UnifiedGoalRow));
    const line = 'One goal needs you today. One task waits on your day.';
    expect(find.text(line), findsOneWidget);

    // A goal was added: until it is read, the list is not whole. The due
    // tasks are read again and do not answer yet.
    home = (resolved: false, entries: home.entries);
    final reading = Completer<List<Task>>();
    due = () => reading.future;
    ProviderScope.containerOf(tester.element(find.byType(DayCoachSection)))
      ..invalidate(goalHomeEntriesProvider)
      ..invalidate(dayDueTasksProvider(_day));
    await tester.pump();

    expect(find.text(line), findsOneWidget);
    expect(tester.element(find.byType(UnifiedGoalRow)), same(kept));

    reading.complete(const []);
    await tester.pump();
    await tester.pump();
    expect(find.text('One goal needs you today.'), findsOneWidget);
  });

  testWidgets('a day that is not today draws nothing', (tester) async {
    due = () async => [pods];
    await pump(tester, at: DateTime(2026, 6, 9, 9));

    expect(find.byKey(const ValueKey('day_coach_card')), findsNothing);
    expect(find.byType(UnifiedGoalRow), findsNothing);
  });

  testWidgets('with goals but none under Today she says so, and no goal row '
      'or heading is drawn', (tester) async {
    home = (
      resolved: true,
      entries: [goalTestHomeEntry(rest, GoalHomeRow.none)],
    );
    await pump(tester);

    expect(find.text('Nothing needs you today.'), findsOneWidget);
    expect(find.text('Your goals today'), findsNothing);
    expect(find.byKey(const ValueKey('day_coach_goal_blocks')), findsNothing);
  });

  testWidgets('without a goal she names the tasks that wait, and with '
      'neither the page has no card', (tester) async {
    home = (resolved: true, entries: const []);
    due = () async => [pods];
    await pump(tester);

    expect(find.text('One task waits on your day.'), findsOneWidget);
    expect(find.text('Go through today'), findsNothing);

    due = () async => const [];
    ProviderScope.containerOf(
      tester.element(find.byType(DayCoachSection)),
    ).invalidate(dayDueTasksProvider(_day));
    await tester.pump();
    await tester.pump();

    expect(find.byKey(const ValueKey('day_coach_card')), findsNothing);
  });
}
