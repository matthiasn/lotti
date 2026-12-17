import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/companion_stage_page.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/logic/goal_today_session.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/ui/pages/goal_today_session_page.dart';
import 'package:lotti/features/goals/ui/unified/goal_coach_card.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';
import '../../../companion/companion_overrides.dart';
import '../../../tts/test_utils.dart';

void main() {
  final today = DateTime.utc(2027, 1, 7);

  GoalHomeEntry running({bool done = false}) {
    const habit = GoalHabitProgressView(
      habitId: 'run',
      name: 'Easy 5 km run',
      targetCount: 3,
      days: [],
      successfulWeeks: null,
    );
    return (
      agentId: 'goal-run',
      title: 'Running',
      behind: false,
      row: GoalHomeRow(
        group: GoalHomeGroup.today,
        count: (
          done: done ? 2 : 1,
          target: 3,
          window: const GoalWindow.calendarWeek(),
        ),
        openHabits: done ? const [] : [habit],
        doneToday: done ? habit : null,
      ),
    );
  }

  Future<void Function(List<GoalHomeEntry>)> pumpCard(
    WidgetTester tester,
    List<GoalHomeEntry> entries, {
    bool companion = false,
    bool readAloud = true,
  }) async {
    final shown = ValueNotifier(entries);
    addTearDown(shown.dispose);
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        ValueListenableBuilder<List<GoalHomeEntry>>(
          valueListenable: shown,
          builder: (_, entries, _) =>
              GoalCoachCard(entries: entries, today: today),
        ),
        overrides: <Override>[
          configFlagProvider.overrideWith(
            (ref, flagName) => Stream.value(switch (flagName) {
              enableCompanionFlag => companion,
              enableAiSummaryTtsFlag => readAloud,
              _ => false,
            }),
          ),
          ttsEngineProvider.overrideWithValue(FakeTtsEngine()),
          spokenTrackLoaderProvider.overrideWithValue(
            (clip, text) async => throw StateError('no voice in tests'),
          ),
          ...companionLookOverrides(),
          goalAgentResolvedSetupProvider(
            'goal-run',
          ).overrideWith((ref) async => null),
        ],
      ),
    );
    // She ticks for as long as she is mounted: pump frames, never settle.
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    return (List<GoalHomeEntry> next) => shown.value = next;
  }

  testWidgets('offers Go through today from Goals while a goal waits, and '
      'no longer once it is marked done', (tester) async {
    final entries = [running()];
    final show = await pumpCard(tester, entries);
    await tester.pump();

    final button = tester.widget<GoalTodaySessionButton>(
      find.byType(GoalTodaySessionButton),
    );
    expect(button.door, GoalTodayDoor.goals);
    expect(button.entries, entries);
    expect(find.text('Go through today'), findsOneWidget);

    show([running(done: true)]);
    await tester.pump();
    expect(find.text('Go through today'), findsNothing);
  });

  testWidgets('says how many goals wait today, and answers a row marked '
      'done in the same frame, announced', (tester) async {
    final handle = tester.ensureSemantics();
    final show = await pumpCard(tester, [running()]);
    expect(find.text('Your coach'), findsOneWidget);
    expect(find.text('One goal needs you today.'), findsOneWidget);

    show([running(done: true)]);
    await tester.pump();

    expect(find.text('That is today done.'), findsOneWidget);
    expect(
      tester
          .getSemantics(find.byKey(const ValueKey('goal-coach-line')))
          .getSemanticsData()
          .flagsCollection
          .isLiveRegion,
      isTrue,
    );
    handle.dispose();
  });

  testWidgets('Play aloud speaks her line and the rows that wait, under the '
      "page's own utterance", (tester) async {
    await pumpCard(tester, [running()]);

    final play = tester.widget<SummaryReadAloudButton>(
      find.byType(SummaryReadAloudButton),
    );
    expect(play.sourceId, goalsCoachSpeechSourceId);
    expect(
      play.text,
      'One goal needs you today. Running. Today: Easy 5 km run.',
    );
    expect(play.playLabel, 'Play aloud');
    expect(play.cloudRoute, isNull);

    // Silent until asked: the page never speaks by itself.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(GoalCoachCard)),
    );
    expect(container.read(ttsPlaybackControllerProvider).isBusy, isFalse);
    await tester.tap(find.byType(SummaryReadAloudButton));
    await tester.pump();
    expect(
      container
          .read(ttsPlaybackControllerProvider)
          .isActiveFor(goalsCoachSpeechSourceId),
      isTrue,
    );
  });

  testWidgets('offers no play control while read aloud is switched off', (
    tester,
  ) async {
    await pumpCard(tester, [running()], readAloud: false);

    expect(find.byType(SummaryReadAloudButton), findsNothing);
    expect(find.text('One goal needs you today.'), findsOneWidget);
  });

  testWidgets('her figure is there with the companion on, mouthing the '
      "page's utterance, and a tap stands her up with the same words", (
    tester,
  ) async {
    await pumpCard(tester, [running()], companion: true);

    final speaker = tester.widget<CompanionSpeaker>(
      find.byType(CompanionSpeaker),
    );
    expect(speaker.sourceId, goalsCoachSpeechSourceId);

    await tester.tap(find.byKey(const ValueKey('goal-coach-figure')));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    final stage = tester.widget<CompanionStagePage>(
      find.byType(CompanionStagePage),
    );
    expect(stage.sourceId, goalsCoachSpeechSourceId);
    expect(
      stage.spokenText,
      'One goal needs you today. Running. Today: Easy 5 km run.',
    );
  });

  testWidgets('has no figure while the companion is off', (tester) async {
    await pumpCard(tester, [running()]);

    expect(find.byType(CompanionSpeaker), findsNothing);
    expect(find.byKey(const ValueKey('goal-coach-figure')), findsNothing);
  });

  testWidgets('the figure is a named button to assistive tech', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpCard(tester, [running()], companion: true);

    final data = tester
        .getSemantics(find.byKey(const ValueKey('goal-coach-figure')))
        .getSemanticsData();
    expect(data.label, 'View companion full screen');
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });
}
