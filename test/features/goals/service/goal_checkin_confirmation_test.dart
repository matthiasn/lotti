import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/goals/logic/goal_checkin_panel.dart';
import 'package:lotti/features/goals/model/goal_timeline_item.dart';
import 'package:lotti/features/goals/service/goal_checkin_confirmation.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../helpers/goal_check_in_fixtures.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  const journal = (habitId: kJournalHabitId);
  final yesterday = DateTime(2026, 8, 15);
  late MockGoalHabitCompletionService habits;
  late MockWakeOrchestrator orchestrator;

  setUp(() {
    habits = MockGoalHabitCompletionService();
    orchestrator = MockWakeOrchestrator();
    when(
      () => orchestrator.requestContentWake(
        agentId: any(named: 'agentId'),
        reason: any(named: 'reason'),
        triggerTokens: any(named: 'triggerTokens'),
      ),
    ).thenReturn(true);
    when(
      () => habits.markDoneIfOpen(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
      ),
    ).thenAnswer((_) async => GoalHabitWriteResult.saved);
    when(
      () => habits.record(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
        outcome: any(named: 'outcome'),
      ),
    ).thenAnswer((_) async => true);
  });

  JournalAudio recording({bool? unconfirmed = true, String? words}) =>
      goalRecording(
        'a',
        kJournalNow,
        day: yesterday,
        unconfirmed: unconfirmed,
        words: words,
      );

  GoalCheckInConfirmationService service(GoalRecordingStore store) =>
      GoalCheckInConfirmationService(
        journal: store,
        habits: habits,
        orchestrator: orchestrator,
      );

  Future<GoalCheckInConfirmation> confirm(
    GoalRecordingStore store, {
    GoalJournal goal = journal,
  }) => service(store).confirm(
    agentId: kJournalAgentId,
    goalId: kJournalGoalId,
    journal: goal,
    checkIn: GoalAudioCheckIn(store.recording('a')),
  );

  void verifyMarked(DateTime day) => verify(
    () => habits.markDoneIfOpen(
      agentId: kJournalAgentId,
      habitId: kJournalHabitId,
      day: day,
    ),
  ).called(1);

  void verifyCleared(DateTime day) => verify(
    () => habits.record(
      agentId: kJournalAgentId,
      habitId: kJournalHabitId,
      day: day,
      outcome: HabitCompletionType.open,
    ),
  ).called(1);

  /// The habit's days can be marked, but not opened again.
  void clearingFails() => when(
    () => habits.record(
      agentId: any(named: 'agentId'),
      habitId: any(named: 'habitId'),
      day: any(named: 'day'),
      outcome: any(named: 'outcome'),
    ),
  ).thenAnswer((_) async => false);

  void verifyNoWake() => verifyNever(
    () => orchestrator.requestContentWake(
      agentId: any(named: 'agentId'),
      reason: any(named: 'reason'),
      triggerTokens: any(named: 'triggerTokens'),
    ),
  );

  group('confirm', () {
    test('makes the recording count and marks the habit on the day it is '
        'about, not the day it was made', () async {
      final store = GoalRecordingStore.of(recording());
      final result = await confirm(store);

      expect(result, (saved: true, habit: GoalHabitWriteResult.saved));
      expect(isUnconfirmedCheckIn(store.recording('a')), isFalse);
      expect(goalCheckInFrom(store.recording('a'))?.day, yesterday);
      verifyMarked(DateTime.utc(2026, 8, 15));
    });

    test('wakes the coach when the words are there', () async {
      await confirm(
        GoalRecordingStore.of(recording(words: 'The ridge it is.')),
      );
      verify(
        () => orchestrator.requestContentWake(
          agentId: kJournalAgentId,
          reason: WakeReason.transcriptionComplete.name,
          triggerTokens: {kJournalGoalId, 'a'},
        ),
      ).called(1);
    });

    test('without words yet it leaves the wake to their arrival', () async {
      await confirm(GoalRecordingStore.of(recording()));
      verifyNever(
        () => orchestrator.requestContentWake(
          agentId: any(named: 'agentId'),
          reason: any(named: 'reason'),
          triggerTokens: any(named: 'triggerTokens'),
        ),
      );
    });

    test('a recording moved elsewhere meanwhile is not confirmed for the day '
        'the user saw', () async {
      final store = GoalRecordingStore.of(recording());
      final seen = GoalAudioCheckIn(store.recording('a'));
      store.put(
        goalRecording(
          'a',
          kJournalNow,
          day: DateTime(2026, 8, 14),
          unconfirmed: true,
        ),
      );
      final result = await service(store).confirm(
        agentId: kJournalAgentId,
        goalId: kJournalGoalId,
        journal: journal,
        checkIn: seen,
      );
      expect(result, (saved: false, habit: null));
      expect(isUnconfirmedCheckIn(store.recording('a')), isTrue);
      verifyZeroInteractions(habits);
    });

    test('a write that failed counts nothing', () async {
      final store = GoalRecordingStore.of(recording())..fails = true;
      expect(await confirm(store), (saved: false, habit: null));
      verifyNever(
        () => habits.markDoneIfOpen(
          agentId: any(named: 'agentId'),
          habitId: any(named: 'habitId'),
          day: any(named: 'day'),
        ),
      );
    });

    test('stays confirmed when the habit could not be marked', () async {
      when(
        () => habits.markDoneIfOpen(
          agentId: any(named: 'agentId'),
          habitId: any(named: 'habitId'),
          day: any(named: 'day'),
        ),
      ).thenThrow(StateError('habits unavailable'));
      final store = GoalRecordingStore.of(recording());
      expect(
        await confirm(store),
        (saved: true, habit: GoalHabitWriteResult.failed),
      );
      expect(isUnconfirmedCheckIn(store.recording('a')), isFalse);
    });

    test('a goal that counts the time spent has no habit to mark', () async {
      final result = await confirm(
        GoalRecordingStore.of(recording()),
        goal: (habitId: null),
      );
      expect(result, (saved: true, habit: null));
      verifyNever(
        () => habits.markDoneIfOpen(
          agentId: any(named: 'agentId'),
          habitId: any(named: 'habitId'),
          day: any(named: 'day'),
        ),
      );
    });
  });

  group('undo', () {
    Future<GoalRecordingStore> undo({
      required bool marked,
      bool dayKeeps = false,
      bool works = true,
    }) async {
      final store = GoalRecordingStore.of(recording(unconfirmed: null));
      final done = await service(store).undo(
        agentId: kJournalAgentId,
        journal: journal,
        checkIn: GoalAudioCheckIn(store.recording('a')),
        marked: marked,
        dayKeeps: (day) => dayKeeps && day == yesterday,
      );
      expect(done, works);
      return store;
    }

    test('makes the recording wait again and takes back the mark it '
        'made', () async {
      final store = await undo(marked: true);
      expect(isUnconfirmedCheckIn(store.recording('a')), isTrue);
      expect(GoalAudioCheckIn(store.recording('a')).day, yesterday);
      verifyCleared(DateTime.utc(2026, 8, 15));
      // Its own write says it is no check-in, so the coach is told here.
      verify(
        () => orchestrator.requestContentWake(
          agentId: kJournalAgentId,
          reason: any(named: 'reason'),
          triggerTokens: {'a'},
        ),
      ).called(1);
    });

    test('leaves a day that was done before it', () async {
      await undo(marked: false);
      verifyNever(
        () => habits.record(
          agentId: any(named: 'agentId'),
          habitId: any(named: 'habitId'),
          day: any(named: 'day'),
          outcome: any(named: 'outcome'),
        ),
      );
    });

    test('leaves the day done when another check-in counts for it', () async {
      final store = await undo(marked: true, dayKeeps: true);
      expect(isUnconfirmedCheckIn(store.recording('a')), isTrue);
      verifyZeroInteractions(habits);
    });

    test('a day that could not be opened again leaves the recording '
        'counted, to be tried again', () async {
      clearingFails();
      final store = await undo(marked: true, works: false);
      expect(isUnconfirmedCheckIn(store.recording('a')), isFalse);
      verifyNoWake();
    });
  });

  group('move', () {
    Future<bool> move(
      GoalRecordingStore store,
      DateTime day, {
      bool oldDayKeeps = false,
      GoalAudioCheckIn? seen,
    }) => service(store).move(
      agentId: kJournalAgentId,
      journal: journal,
      checkIn: seen ?? GoalAudioCheckIn(store.recording('a')),
      day: day,
      dayKeeps: (day) => oldDayKeeps && day == yesterday,
    );

    test('a waiting recording only changes its day', () async {
      final store = GoalRecordingStore.of(recording());
      expect(await move(store, DateTime(2026, 8, 14)), isTrue);
      expect(GoalAudioCheckIn(store.recording('a')).day, DateTime(2026, 8, 14));
      expect(isUnconfirmedCheckIn(store.recording('a')), isTrue);
      verifyZeroInteractions(habits);
    });

    test('a confirmed one takes its count along', () async {
      final store = GoalRecordingStore.of(recording(unconfirmed: null));
      expect(await move(store, DateTime(2026, 8, 14)), isTrue);
      verifyMarked(DateTime.utc(2026, 8, 14));
      verifyCleared(DateTime.utc(2026, 8, 15));
      verify(
        () => orchestrator.requestContentWake(
          agentId: kJournalAgentId,
          reason: any(named: 'reason'),
          triggerTokens: {'a'},
        ),
      ).called(1);
    });

    test('a new day that could not be marked leaves everything where it '
        'was', () async {
      when(
        () => habits.markDoneIfOpen(
          agentId: any(named: 'agentId'),
          habitId: any(named: 'habitId'),
          day: any(named: 'day'),
        ),
      ).thenAnswer((_) async => GoalHabitWriteResult.failed);
      final store = GoalRecordingStore.of(recording(unconfirmed: null));
      expect(await move(store, DateTime(2026, 8, 14)), isFalse);
      expect(GoalAudioCheckIn(store.recording('a')).day, yesterday);
      verifyNever(
        () => habits.record(
          agentId: any(named: 'agentId'),
          habitId: any(named: 'habitId'),
          day: any(named: 'day'),
          outcome: any(named: 'outcome'),
        ),
      );
      verifyNoWake();
    });

    test('an old day that could not be opened again takes the move '
        'back', () async {
      clearingFails();
      final store = GoalRecordingStore.of(recording(unconfirmed: null));
      expect(await move(store, DateTime(2026, 8, 14)), isFalse);
      expect(GoalAudioCheckIn(store.recording('a')).day, yesterday);
      // The mark just made is taken back as well.
      verifyCleared(DateTime.utc(2026, 8, 15));
      verifyCleared(DateTime.utc(2026, 8, 14));
      verifyNoWake();
    });

    test('goes by the day stored, which may have synced in since the '
        'recording was shown', () async {
      final store = GoalRecordingStore.of(recording(unconfirmed: null));
      final seen = GoalAudioCheckIn(store.recording('a'));
      store.put(goalRecording('a', kJournalNow, day: DateTime(2026, 8, 13)));
      // Back to the day the user still sees.
      expect(await move(store, yesterday, seen: seen), isTrue);
      expect(GoalAudioCheckIn(store.recording('a')).day, yesterday);
      verifyMarked(DateTime.utc(2026, 8, 15));
      verifyCleared(DateTime.utc(2026, 8, 13));
    });

    test('the old day keeps counting when something else is said about '
        'it', () async {
      await move(
        GoalRecordingStore.of(recording(unconfirmed: null)),
        DateTime(2026, 8, 14),
        oldDayKeeps: true,
      );
      verifyMarked(DateTime.utc(2026, 8, 14));
      verifyNoMoreInteractions(habits);
    });

    test('to the day it is on already writes nothing and is no '
        'failure', () async {
      expect(
        await move(
          GoalRecordingStore.of(recording(unconfirmed: null)),
          yesterday,
        ),
        isTrue,
      );
      verifyZeroInteractions(habits);
    });

    test('a failed write is reported and moves no count', () async {
      final store = GoalRecordingStore.of(recording(unconfirmed: null))
        ..fails = true;
      expect(await move(store, DateTime(2026, 8, 14)), isFalse);
      verifyZeroInteractions(habits);
    });
  });
}
