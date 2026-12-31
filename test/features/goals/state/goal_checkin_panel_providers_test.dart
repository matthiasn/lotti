import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/goals/logic/goal_checkin_panel.dart';
import 'package:lotti/features/goals/service/goal_checkin_compactor.dart';
import 'package:lotti/features/goals/state/goal_checkin_panel_providers.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/tasks/state/task_due_day_provider.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../../relationships/helpers/check_in_speech_fakes.dart';
import '../helpers/goal_check_in_fixtures.dart';

void main() {
  final today = DateTime(2026, 8, 16);
  final yesterday = DateTime(2026, 8, 15);

  /// The panel of the journaling goal over [entries], its providers settled.
  Future<ProviderContainer> read({
    List<JournalEntity> entries = const [],
    AgentLifecycle lifecycle = AgentLifecycle.active,
    FakeAudioRecorderController? recorder,
    List<Override> more = const [],
  }) async {
    final container = ProviderContainer(
      overrides: [
        goalHealthWith(journalSpec()),
        agentIdentityProvider(
          kJournalAgentId,
        ).overrideWith((ref) async => journalIdentity(lifecycle: lifecycle)),
        goalCheckInEntriesProvider(
          kJournalAgentId,
        ).overrideWithValue(entries),
        goalEntryIdProvider(kJournalAgentId).overrideWithValue(kJournalGoalId),
        goalAgentProgressViewForSpanProvider.overrideWith(
          (ref, request) async => journalProgress(const {}),
        ),
        taskDueDayProvider.overrideWithValue(today),
        audioRecorderControllerProvider.overrideWith(
          () => recorder ?? FakeAudioRecorderController(),
        ),
        ...more,
      ],
    );
    addTearDown(container.dispose);
    container.listen(goalCheckInPanelProvider(kJournalAgentId), (_, _) {});
    await container.pump();
    await Future<void>.value();
    await container.pump();
    return container;
  }

  GoalCheckInPanel? panelOf(ProviderContainer container) =>
      container.read(goalCheckInPanelProvider(kJournalAgentId));
  GoalCheckInPanelController choose(ProviderContainer container) =>
      container.read(
        goalCheckInPanelControllerProvider(kJournalAgentId).notifier,
      );

  final waiting = goalRecording(
    'w',
    DateTime(2026, 8, 16, 9),
    day: yesterday,
    unconfirmed: true,
  );

  test('a paused goal has no panel: nothing new is recorded for it', () async {
    expect(
      panelOf(await read(lifecycle: AgentLifecycle.dormant)),
      isNull,
    );
  });

  test('it opens on today, ready to record', () async {
    final panel = panelOf(await read())!;
    expect(panel.selected.day, today);
    expect(panel.stage, GoalCheckInStage.record);
    expect(panel.busy, isFalse);
  });

  test('it opens on the review of a recording that waits, until another day '
      'is chosen', () async {
    final container = await read(entries: [waiting]);
    expect(panelOf(container)!.selected.day, yesterday);
    expect(panelOf(container)!.stage, GoalCheckInStage.review);

    choose(container).select(today);
    final panel = panelOf(container)!;
    expect(panel.selected.day, today);
    expect(panel.stage, GoalCheckInStage.record);
    expect(panel.waitingElsewhere?.day, yesterday);
  });

  test('a running take holds the panel on its own day, whatever is '
      'tapped', () async {
    final recorder = FakeAudioRecorderController();
    final container = await read(recorder: recorder);
    container.listen(audioRecorderControllerProvider, (_, _) {});
    await recorder.record(linkedId: kJournalGoalId, checkInDay: yesterday);
    choose(container).select(today);
    await container.pump();

    final panel = panelOf(container)!;
    expect(panel.selected.day, yesterday);
    expect(panel.stage, GoalCheckInStage.recording);

    await recorder.pause();
    await container.pump();
    expect(
      container.read(goalCheckInTakeProvider(kJournalAgentId)),
      (day: yesterday, paused: true),
    );
  });

  test('a take started elsewhere for no day is for today', () async {
    final recorder = FakeAudioRecorderController();
    final container = await read(recorder: recorder);
    container.listen(audioRecorderControllerProvider, (_, _) {});
    choose(container).select(yesterday);
    await recorder.record(linkedId: kJournalGoalId);
    await container.pump();
    expect(panelOf(container)!.selected.day, today);
    expect(panelOf(container)!.stage, GoalCheckInStage.recording);
  });

  test("a take that ran past the week's edge keeps its day", () async {
    final recorder = FakeAudioRecorderController();
    final container = await read(recorder: recorder);
    container.listen(audioRecorderControllerProvider, (_, _) {});
    final gone = DateTime(2026, 8, 9);
    await recorder.record(linkedId: kJournalGoalId, checkInDay: gone);
    await container.pump();
    expect(panelOf(container)!.selected.day, gone);
    expect(panelOf(container)!.stage, GoalCheckInStage.recording);
  });

  test("another goal's take is not this one's", () async {
    final recorder = FakeAudioRecorderController(runningFor: 'goal-2');
    final container = await read(recorder: recorder);
    expect(container.read(goalCheckInTakeProvider(kJournalAgentId)), isNull);
    expect(panelOf(container)!.stage, GoalCheckInStage.record);
  });

  test('a take just stopped is under review before the journal has '
      'it', () async {
    final container = await read();
    choose(container)
      ..record(yesterday)
      ..ended('new');
    final panel = panelOf(container)!;
    expect(panel.stage, GoalCheckInStage.review);
    expect(panel.justSaved, isTrue);
    expect(panel.selected.day, yesterday);

    // Ended as nothing, the day is as it was.
    choose(container)
      ..record(yesterday)
      ..ended();
    expect(panelOf(container)!.stage, GoalCheckInStage.record);
  });

  test("the coach's summary reads as one paragraph", () async {
    final repository = MockAgentRepository();
    final id = '${goalCheckInSummaryId(kJournalAgentId, 'said')}:payload';
    when(() => repository.getEntity(id)).thenAnswer(
      (_) async => AgentDomainEntity.agentMessagePayload(
        id: id,
        agentId: kJournalAgentId,
        createdAt: today,
        vectorClock: null,
        content: const {
          'sourceEntryId': 'said',
          'recordedAt': '2026-08-16T18:00:00.000',
          'whatHappened': 'You told the colony.\n\nMost were for it.',
        },
      ),
    );
    final container = await read(
      more: [
        agentRepositoryProvider.overrideWithValue(repository),
        agentUpdateStreamProvider(
          kJournalAgentId,
        ).overrideWith((ref) => const Stream.empty()),
      ],
    );
    const key = (agentId: kJournalAgentId, entryId: 'said');
    container.listen(goalCheckInSummaryTextProvider(key), (_, _) {});
    expect(
      await container.read(goalCheckInSummaryTextProvider(key).future),
      'You told the colony. Most were for it.',
    );
  });
}
