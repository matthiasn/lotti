import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/ui/agent_automation_row.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/companion_stage_page.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/companion/animation/mouth_track.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_briefing_writer.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_briefing_facts.dart';
import 'package:lotti/features/daily_os_next/logic/day_goals.dart';
import 'package:lotti/features/daily_os_next/state/actual_time_blocks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_briefing_controller.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_focus_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goals_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_card.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_companion.dart';
import 'package:lotti/features/tts/state/tts_audio_player.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/features/tts/state/tts_model_repository.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/entity_factories.dart';
import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_utils/material_ui_finders.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/ai_config_factories.dart';
import '../../../tts/test_utils.dart';

final _day = DateTime(2026, 6, 8);
const DayGoals _noGoals = (open: [], achieved: []);

final _draft = DraftPlan(
  dayDate: _day,
  blocks: const [],
  bands: const [],
  capacityMinutes: 480,
  scheduledMinutes: 0,
);

final _plannerSetup = ResolvedAgentSetup(
  status: AgentSetupResolutionStatus.resolved,
  profile: ResolvedProfile(
    thinkingModelId: 'deepseek-v4.1-flash-1017',
    thinkingProvider: testInferenceProvider(
      name: 'Melious',
      inferenceProviderType: InferenceProviderType.melious,
    ),
    thinkingModel: testAiModel(
      name: 'DeepSeek V4.1 Flash',
      providerModelId: 'deepseek-v4.1-flash-1017',
    ),
  ),
);

final DayBriefingReport _written = (
  headline: 'Two due tasks are still open.',
  time: 'The morning went to the fish feeder.',
  progress: const ['The launch review is done.'],
  remaining: const ['Confirm the sardine cargo pods.'],
  writtenAt: DateTime(2026, 6, 8, 12),
);

/// A day whose briefing is already written.
class _Written extends DayBriefingController {
  new() : super(_day);

  @override
  DayBriefingState build() => (report: _written, writing: false, error: null);
}

void main() {
  setUpAll(registerAllFallbackValues);

  late List<DayBriefingFacts> briefed;
  late Future<DayBriefingReport> Function() answer;
  late MockChecklistRepository checklists;
  late List<Task> dueTasks;
  // Set: the next read of the due tasks waits for it.
  Completer<void>? holdDue;

  setUp(() {
    briefed = [];
    dueTasks = const [];
    holdDue = null;
    answer = () async => _written;
    checklists = MockChecklistRepository();
    when(
      () => checklists.getChecklistItemsForTask(task: any(named: 'task')),
    ).thenAnswer((_) async => const []);
  });

  Future<void> pump(
    WidgetTester tester, {
    List<Task> due = const [],
    // Null: recorded time is still loading.
    List<TimeBlock>? actual = const [],
    String? focusTaskId,
    ResolvedAgentSetup? setup,
    List<Override> extra = const [],
    // The card opens folded; the tests of what it holds unfold it first.
    bool open = true,
  }) async {
    dueTasks = due;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        SingleChildScrollView(
          child: DayBriefingCard(draft: _draft),
        ),
        overrides: [
          dayDueTasksProvider(
            _day,
          ).overrideWith((ref) async {
            await holdDue?.future;
            return (notDone: dueTasks, done: const <Task>[]);
          }),
          dayFocusProvider(_day).overrideWith(
            (ref) async => focusTaskId == null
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
          dailyOsActualTimeBlocksProvider(_day).overrideWith(
            (ref) => actual == null
                ? Completer<List<TimeBlock>>().future
                : Future.syncValue(actual),
          ),
          dayGoalsProvider(_day).overrideWith((ref) async => _noGoals),
          agentResolvedSetupProvider(
            dailyOsPlannerAgentId,
          ).overrideWith((ref) async => setup ?? _plannerSetup),
          checklistRepositoryProvider.overrideWithValue(checklists),
          journalDbProvider.overrideWithValue(MockJournalDb()),
          dayBriefingWriterProvider.overrideWithValue((facts, languageCode) {
            briefed.add(facts);
            return answer();
          }),
          ...extra,
        ],
        mediaQueryData: const MediaQueryData(size: Size(1280, 900)),
      ),
    );
    await tester.pump();
    await tester.pump();
    if (!open) return;
    await tester.tap(find.byKey(const ValueKey('day_briefing_fold')));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('a day with nothing due, planned, recorded or aimed at says '
      'so, and sends nothing', (tester) async {
    await pump(tester);
    final messages = tester.element(find.byType(DayBriefingCard)).messages;

    expect(find.text(messages.dailyOsBriefingEmpty), findsOneWidget);
    await tester.tap(find.text(messages.taskAgentUpdateNow));
    await tester.pump();
    expect(briefed, isEmpty);
  });

  testWidgets('Update writes the briefing from the day as it stands, and the '
      'card shows it section by section', (tester) async {
    await pump(
      tester,
      due: [TestTaskFactory.create(id: 'pods', title: 'Confirm pods')],
    );
    final messages = tester.element(find.byType(DayBriefingCard)).messages;

    expect(find.text(messages.dailyOsBriefingIntro), findsOneWidget);
    // The route the facts go to is named before they are sent.
    expect(find.textContaining('DeepSeek V4.1 Flash'), findsOneWidget);
    expect(find.textContaining('Melious'), findsOneWidget);

    await tester.tap(find.text(messages.taskAgentUpdateNow));
    await tester.pump();
    await tester.pump();

    expect(briefed.single.tasks.single.title, 'Confirm pods');
    expect(find.text(_written.headline), findsOneWidget);
    expect(find.text(messages.dailyOsBriefingTimeLabel), findsOneWidget);
    expect(find.text(_written.time!), findsOneWidget);
    expect(find.text(messages.dailyOsBriefingProgressLabel), findsOneWidget);
    expect(find.text('The launch review is done.'), findsOneWidget);
    expect(find.text(messages.dailyOsBriefingRemainingLabel), findsOneWidget);
    expect(find.text('Confirm the sardine cargo pods.'), findsOneWidget);
    expect(find.text(messages.dailyOsBriefingIntro), findsNothing);
  });

  testWidgets('a briefing with nothing done and no time shows only what it '
      'has', (tester) async {
    answer = () async => (
      headline: 'Nothing recorded yet.',
      time: null,
      progress: const <String>[],
      remaining: const ['Confirm the sardine cargo pods.'],
      writtenAt: DateTime(2026, 6, 8, 8),
    );
    await pump(
      tester,
      due: [TestTaskFactory.create(id: 'pods', title: 'Confirm pods')],
    );
    final messages = tester.element(find.byType(DayBriefingCard)).messages;

    await tester.tap(find.text(messages.taskAgentUpdateNow));
    await tester.pump();
    await tester.pump();

    expect(find.text('Nothing recorded yet.'), findsOneWidget);
    expect(find.text(messages.dailyOsBriefingTimeLabel), findsNothing);
    expect(find.text(messages.dailyOsBriefingProgressLabel), findsNothing);
    expect(find.text(messages.dailyOsBriefingRemainingLabel), findsOneWidget);
  });

  testWidgets("a failure says the provider's words and keeps the briefing "
      'shown', (tester) async {
    await pump(
      tester,
      due: [TestTaskFactory.create(id: 'pods', title: 'Confirm pods')],
    );
    final messages = tester.element(find.byType(DayBriefingCard)).messages;
    await tester.tap(find.text(messages.taskAgentUpdateNow));
    await tester.pump();
    await tester.pump();

    answer = () async => throw Exception('quota exceeded');
    await tester.tap(find.text(messages.taskAgentUpdateNow));
    await tester.pump();
    await tester.pump();

    expect(find.text(_written.headline), findsOneWidget);
    expect(find.textContaining('quota exceeded'), findsOneWidget);
  });

  testWidgets('a day emptied after its briefing keeps it shown and sends '
      'nothing more', (tester) async {
    await pump(
      tester,
      due: [TestTaskFactory.create(id: 'pods', title: 'Confirm pods')],
    );
    final messages = tester.element(find.byType(DayBriefingCard)).messages;
    await tester.tap(find.text(messages.taskAgentUpdateNow));
    await tester.pump();
    await tester.pump();

    dueTasks = const [];
    ProviderScope.containerOf(
      tester.element(find.byType(DayBriefingCard)),
    ).invalidate(dayDueTasksProvider(_day));
    await tester.pump();
    await tester.pump();
    // Nothing to brief: Update is off, not merely ignored downstream.
    expect(
      tester
          .widget<AgentAutomationRow>(find.byType(AgentAutomationRow))
          .onRunNow,
      isNull,
    );
    await tester.tap(find.text(messages.taskAgentUpdateNow));
    await tester.pump();

    expect(briefed, hasLength(1));
    expect(find.text(_written.headline), findsOneWidget);
  });

  testWidgets('a day whose only content is its focus can be briefed', (
    tester,
  ) async {
    await pump(tester, focusTaskId: 'shed');
    final messages = tester.element(find.byType(DayBriefingCard)).messages;

    expect(find.text(messages.dailyOsBriefingIntro), findsOneWidget);
    expect(
      tester
          .widget<AgentAutomationRow>(find.byType(AgentAutomationRow))
          .onRunNow,
      isNotNull,
    );
  });

  testWidgets('a day whose only recorded time is still ahead has nothing '
      'to brief, until it begins', (tester) async {
    var now = DateTime(2026, 6, 8, 12, 5);
    await withClock(Clock(() => now), () async {
      final start = DateTime(2026, 6, 8, 15);
      await pump(
        tester,
        actual: [
          TimeBlock(
            id: 'later',
            title: 'Meeting',
            start: start,
            end: start.add(const Duration(hours: 1)),
            type: TimeBlockType.cal,
            state: TimeBlockState.committed,
            category: const DayAgentCategory(
              id: 'ops',
              name: 'Penguin Ops',
              colorHex: '5ED4B7',
            ),
          ),
        ],
      );
      final messages = tester.element(find.byType(DayBriefingCard)).messages;

      expect(find.text(messages.dailyOsBriefingEmpty), findsOneWidget);
      expect(
        tester
            .widget<AgentAutomationRow>(find.byType(AgentAutomationRow))
            .onRunNow,
        isNull,
      );

      // Once the meeting begins it counts, and Update turns on unprompted.
      now = DateTime(2026, 6, 8, 15, 1);
      await tester.pump(const Duration(hours: 3));
      expect(find.text(messages.dailyOsBriefingIntro), findsOneWidget);
      expect(
        tester
            .widget<AgentAutomationRow>(find.byType(AgentAutomationRow))
            .onRunNow,
        isNotNull,
      );
    });
  });

  testWidgets('while recorded time loads, Update sends nothing', (
    tester,
  ) async {
    await pump(
      tester,
      due: [TestTaskFactory.create(id: 'pods', title: 'Confirm pods')],
      actual: null,
    );
    final messages = tester.element(find.byType(DayBriefingCard)).messages;

    await tester.tap(find.text(messages.taskAgentUpdateNow));
    await tester.pump();

    expect(briefed, isEmpty);
  });

  testWidgets('an answer without a briefing says so in words of its own', (
    tester,
  ) async {
    answer = () async =>
        throw const DayBriefingException('no write_day_briefing call');
    await pump(
      tester,
      due: [TestTaskFactory.create(id: 'pods', title: 'Confirm pods')],
    );
    final messages = tester.element(find.byType(DayBriefingCard)).messages;

    await tester.tap(find.text(messages.taskAgentUpdateNow));
    await tester.pump();
    await tester.pump();

    expect(find.text(messages.dailyOsBriefingUnreadable), findsOneWidget);
    expect(find.textContaining('DayBriefingException'), findsNothing);
  });

  testWidgets('without a model for the planner, it says to set one up', (
    tester,
  ) async {
    answer = () async => throw const DayBriefingNoModelException();
    await pump(
      tester,
      due: [TestTaskFactory.create(id: 'pods', title: 'Confirm pods')],
    );
    final messages = tester.element(find.byType(DayBriefingCard)).messages;

    await tester.tap(find.text(messages.taskAgentUpdateNow));
    await tester.pump();
    await tester.pump();

    expect(find.text(messages.dailyOsBriefingNoModel), findsOneWidget);
  });

  testWidgets('the model row opens Daily OS settings', (tester) async {
    final beamed = <String>[];
    beamToNamedOverride = beamed.add;
    addTearDown(() => beamToNamedOverride = null);
    await pump(tester);

    await tester.tap(find.textContaining('DeepSeek V4.1 Flash'));
    await tester.pump();

    expect(beamed, ['/settings/daily-os']);
  });

  testWidgets('written, she speaks the briefing, dressed as the header '
      'is, and a tap stands her up on her stage', (tester) async {
    final player = FakeTtsAudioPlayer();
    addTearDown(player.dispose);
    await pump(
      tester,
      due: [TestTaskFactory.create(id: 'pods', title: 'Confirm pods')],
      extra: [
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
        ttsAudioPlayerProvider.overrideWithValue(player),
        ttsModelRepositoryProvider.overrideWithValue(FakeTtsModelRepository()),
        // Her mouth track never loads, so her ticker settles on rest.
        spokenTrackLoaderProvider.overrideWithValue(
          (clip, text) => Completer<MouthTrack>().future,
        ),
      ],
    );
    final messages = tester.element(find.byType(DayBriefingCard)).messages;
    await tester.tap(find.text(messages.taskAgentUpdateNow));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }

    final sourceId = DayBriefingCard.sourceIdFor(_day);
    final control = tester.widget<SummaryReadAloudButton>(
      find.byType(SummaryReadAloudButton),
    );
    expect(control.sourceId, sourceId);
    expect(control.text, spokenDayBriefing(_written));
    final speaker = tester.widget<CompanionSpeaker>(
      find.byType(CompanionSpeaker),
    );
    expect(speaker.sourceId, sourceId);
    expect(speaker.dressedFor, DayBriefingCompanion.sourceIdFor(_day));

    await tester.tap(find.byType(CompanionSpeaker));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    final stage = tester.widget<CompanionStagePage>(
      find.byType(CompanionStagePage),
    );
    expect(stage.sourceId, sourceId);
    expect(stage.spokenText, spokenDayBriefing(_written));
  });

  testWidgets('opens folded to its header: no text, no model row, no figure, '
      'nothing to play; Read more unfolds it and Show less folds it again', (
    tester,
  ) async {
    answer = () async => _written;
    await pump(
      tester,
      open: false,
      due: [TestTaskFactory.create(id: 'pods', title: 'Confirm pods')],
      extra: [
        configFlagProvider.overrideWith(
          (ref, flagName) => Stream.value(switch (flagName) {
            enableAiSummaryTtsFlag || enableCompanionFlag => true,
            _ => false,
          }),
        ),
        ttsEngineProvider.overrideWithValue(FakeTtsEngine()),
        dayBriefingControllerProvider(_day).overrideWith(_Written.new),
      ],
    );
    final messages = tester.element(find.byType(DayBriefingCard)).messages;

    expect(find.text(messages.dailyOsBriefingTitle), findsOneWidget);
    expect(find.text(_written.headline), findsNothing);
    expect(find.byType(AgentAutomationRow), findsNothing);
    expect(find.byType(CompanionSpeaker), findsNothing);
    expect(find.byType(SummaryReadAloudButton), findsNothing);

    await tester.tap(findMaterialTooltip(messages.aiCardReadMore));
    await tester.pump();
    expect(find.text(_written.headline), findsOneWidget);
    expect(find.byType(AgentAutomationRow), findsOneWidget);
    expect(find.byType(SummaryReadAloudButton), findsOneWidget);

    await tester.tap(findMaterialTooltip(messages.aiCardShowLess));
    await tester.pump();
    expect(find.text(_written.headline), findsNothing);
    expect(find.byType(AgentAutomationRow), findsNothing);
  });

  testWidgets('unfolded and written, it stays unfolded with its text mounted '
      'while the day is read again', (tester) async {
    await pump(
      tester,
      due: [TestTaskFactory.create(id: 'pods', title: 'Confirm pods')],
    );
    final messages = tester.element(find.byType(DayBriefingCard)).messages;
    await tester.tap(find.text(messages.taskAgentUpdateNow));
    await tester.pump();
    await tester.pump();
    final headline = tester.element(find.text(_written.headline));
    final row = tester.element(find.byType(AgentAutomationRow));

    // The due tasks are read again and do not answer yet.
    holdDue = Completer<void>();
    ProviderScope.containerOf(
      tester.element(find.byType(DayBriefingCard)),
    ).invalidate(dayDueTasksProvider(_day));
    await tester.pump();

    expect(tester.element(find.text(_written.headline)), same(headline));
    expect(tester.element(find.byType(AgentAutomationRow)), same(row));

    holdDue!.complete();
    await tester.pump();
    await tester.pump();
    expect(tester.element(find.text(_written.headline)), same(headline));
  });

  test('reads the briefing aloud in the order the card shows it', () {
    expect(
      spokenDayBriefing(_written),
      'Two due tasks are still open.\n'
      'The morning went to the fish feeder.\n'
      'The launch review is done.\n'
      'Confirm the sardine cargo pods.',
    );
  });
}
