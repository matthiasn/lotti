import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/state/skill_trigger_providers.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/model/goal_timeline_item.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_checkin_panel_providers.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/state/goal_task_providers.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_panel_card.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_week.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/widgets/transcript/recording_transcript.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../relationships/helpers/check_in_speech_fakes.dart';
import '../../helpers/goal_check_in_fixtures.dart';

class _Profile extends Fake implements ResolvedProfile;

void main() {
  setUpAll(registerAllFallbackValues);

  late GoalRecordingStore store;
  late GoalHabitDays habits;
  late FakeAudioRecorderController recorder;
  late MockWakeOrchestrator orchestrator;
  late MockNavService nav;
  late Map<String, String> summaries;
  late StreamController<bool> coachRuns;

  setUp(() async {
    nav = MockNavService();
    await setUpTestGetIt(
      additionalSetup: () => getIt.registerSingleton<NavService>(nav),
    );
    store = GoalRecordingStore([
      goalRecording(
        'said-13',
        DateTime(2026, 8, 13, 19),
        words: 'I keep coming back to the north ridge.',
      ),
    ]);
    habits = GoalHabitDays({13});
    recorder = FakeAudioRecorderController();
    orchestrator = MockWakeOrchestrator();
    when(
      () => orchestrator.requestContentWake(
        agentId: any(named: 'agentId'),
        reason: any(named: 'reason'),
        triggerTokens: any(named: 'triggerTokens'),
      ),
    ).thenReturn(true);
    when(() => nav.activeRoute).thenReturn('/goals/$kJournalAgentId');
    summaries = {};
    coachRuns = StreamController<bool>.broadcast();
  });
  tearDown(() async {
    await coachRuns.close();
    await tearDownTestGetIt();
  });

  Finder key(String name) => find.byKey(ValueKey(name));
  Finder dayTile(int day) =>
      key('goal-panel-day-${DateTime(2026, 8, day).toIso8601String()}');
  Finder pick(int day) =>
      key('goal-panel-pick-${DateTime(2026, 8, day).toIso8601String()}');

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<ProviderContainer> pump(
    WidgetTester tester, {
    GoalSpecVersionEntity? spec,
    AgentConfig config = const AgentConfig(),
    double textScale = 1,
    ValueNotifier<bool>? onScreen,
    ValueNotifier<bool>? open,
    Future<String?> Function()? goalEntry,
    List<Override> more = const [],
    bool wordsFailed = false,
  }) async {
    final shown = onScreen ?? ValueNotifier(true);
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        ValueListenableBuilder(
          valueListenable: shown,
          builder: (context, enabled, child) =>
              TickerMode(enabled: enabled, child: child!),
          child: ValueListenableBuilder(
            valueListenable: open ?? ValueNotifier(true),
            builder: (context, open, _) => open
                ? const GoalCheckInPanelCard(agentId: kJournalAgentId)
                : const SizedBox.shrink(),
          ),
        ),
        mediaQueryData: MediaQueryData(
          size: const Size(420, 1200),
          textScaler: TextScaler.linear(textScale),
        ),
        overrides: [
          journalRepositoryProvider.overrideWithValue(store),
          goalHabitCompletionServiceProvider.overrideWithValue(habits),
          wakeOrchestratorProvider.overrideWithValue(orchestrator),
          audioRecorderControllerProvider.overrideWith(() => recorder),
          navServiceProvider.overrideWithValue(nav),
          habitsNowProvider.overrideWithValue(() => kJournalNow),
          goalRecordableHabitIdsProvider.overrideWithValue({kJournalHabitId}),
          goalHealthWith(spec ?? journalSpec()),
          agentIdentityProvider(
            kJournalAgentId,
          ).overrideWith((ref) async => journalIdentity(config: config)),
          goalCheckInEntriesProvider(kJournalAgentId).overrideWith((ref) {
            store.entries.addListener(ref.invalidateSelf);
            ref.onDispose(
              () => store.entries.removeListener(ref.invalidateSelf),
            );
            return store.entries.value;
          }),
          goalAgentProgressViewForSpanProvider.overrideWith(
            (ref, request) async => spec?.criteria is GoalCriterionCheckInTime
                ? GoalProgressView(today: DateTime.utc(2026, 8, 16))
                : journalProgress(habits.done),
          ),
          goalTasksProvider(
            kJournalAgentId,
          ).overrideWith((ref) async => const []),
          goalEntryIdProvider(
            kJournalAgentId,
          ).overrideWithValue(kJournalGoalId),
          goalCaptureTargetProvider(kJournalAgentId).overrideWith(
            (ref) => (goalEntry ?? () async => kJournalGoalId)(),
          ),
          goalCategoryIdProvider(
            kJournalAgentId,
          ).overrideWith((ref) async => 'cat-1'),
          goalAgentProfileProvider(
            kJournalAgentId,
          ).overrideWith((ref) async => _Profile()),
          goalAudioTranscriptionFailedProvider.overrideWith(
            (ref, id) async => wordsFailed,
          ),
          goalCheckInSummaryTextProvider.overrideWith(
            (ref, key) async => summaries[key.entryId],
          ),
          agentIsRunningProvider(
            kJournalAgentId,
          ).overrideWith((ref) => coachRuns.stream),
          ...more,
        ],
      ),
    );
    await settle(tester);
    return ProviderScope.containerOf(
      tester.element(find.byType(GoalCheckInPanelCard)),
    );
  }

  /// Runs [body] on the evening of the fixtures' Sunday.
  Future<void> onSunday(Future<void> Function() body) =>
      withClock(Clock.fixed(kJournalNow), body);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await settle(tester);
  }

  /// What the text under [name] says.
  String? said(WidgetTester tester, String name) =>
      tester.widget<Text>(key(name)).data;

  /// What the journal holds after a take for [day] ended as [id].
  JournalAudio taken(String id, int day, {String? words}) => goalRecording(
    id,
    kJournalNow,
    day: DateTime(2026, 8, day),
    unconfirmed: true,
    words: words,
  );

  testWidgets('a day is picked, spoken for, reviewed and counted: the '
      'recording is for the chosen day throughout, and counts only once '
      'confirmed', (tester) async {
    await onSunday(() async {
      await pump(tester);
      expect(find.text('Record for today'), findsOneWidget);
      expect(find.text('1 of the last 7 days'), findsOneWidget);

      await tap(tester, dayTile(15));
      expect(find.text('Yesterday, August 15'), findsOneWidget);
      // Picking a day records nothing.
      expect(recorder.recordCalls, isEmpty);

      await tap(tester, find.text('Record for yesterday'));
      expect(recorder.recordDays, [DateTime(2026, 8, 15)]);
      expect(recorder.recordCalls.single.linkedId, kJournalGoalId);
      expect(find.text('Yesterday, August 15'), findsOneWidget);
      expect(said(tester, 'goal-panel-take-day'), 'Recording for yesterday');

      final stopAt = tester.getRect(find.byIcon(LottiIconsFilled.square));
      // Another day tapped meanwhile neither moves nor ends the take.
      await tap(tester, dayTile(16));
      expect(find.text('Yesterday, August 15'), findsOneWidget);
      expect(
        said(tester, 'goal-panel-take-day'),
        'You can move it after you stop.',
      );
      // On the day and beside the words: the answer never hides that it runs.
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is GoalCheckInMarkIcon &&
              widget.mark == GoalCheckInMark.recording,
        ),
        findsNWidgets(2),
      );
      expect(tester.getRect(find.byIcon(LottiIconsFilled.square)), stopAt);
      expect(recorder.stopCalls, 0);
      await tap(tester, dayTile(15));
      expect(said(tester, 'goal-panel-take-day'), 'Recording for yesterday');
      await tap(tester, dayTile(16));
      // Pausing is the next change: the answer has been read.
      await tap(tester, key('pause_resume_button'));
      expect(said(tester, 'goal-panel-take-day'), 'Paused for yesterday');
      expect(tester.getRect(find.byIcon(LottiIconsFilled.square)), stopAt);

      recorder.stopResult = 'take';
      await tap(tester, find.byIcon(LottiIconsFilled.square));
      // The review is there before the recording is read back, and before
      // there are words.
      expect(find.text('Saved. Confirm to count it.'), findsOneWidget);
      store.put(taken('take', 15));
      await settle(tester);
      expect(find.text('Confirm for yesterday'), findsOneWidget);
      expect(find.byType(RecordingTranscript), findsOneWidget);
      expect(find.text('1 of the last 7 days'), findsOneWidget);
      expect(habits.done, {13});
      expect(goalCheckInFrom(store.recording('take')), isNull);

      await tap(tester, key('goal-panel-confirm'));
      expect(find.text('Counted for yesterday'), findsOneWidget);
      expect(find.text('2 of the last 7 days'), findsOneWidget);
      expect(habits.done, {13, 15});
      expect(
        goalCheckInFrom(store.recording('take'))?.day,
        DateTime(2026, 8, 15),
      );
    });
  });

  testWidgets('the second tap of a double tap on Stop does not confirm what '
      'nobody has looked at', (tester) async {
    await onSunday(() async {
      recorder.stopResult = 'take';
      await pump(tester);
      await tap(tester, key('goal-panel-record'));
      await tester.tap(find.byIcon(LottiIconsFilled.square));
      await tester.pump();
      store.put(taken('take', 16, words: 'The ridge.'));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(key('goal-panel-confirm'));
      await settle(tester);
      expect(isUnconfirmedCheckIn(store.recording('take')), isTrue);
      expect(habits.done, {13});

      // A moment later the same button confirms.
      await tap(tester, key('goal-panel-confirm'));
      expect(isUnconfirmedCheckIn(store.recording('take')), isFalse);
      expect(habits.done, {13, 16});
    });
  });

  testWidgets(
    "*Don't count* makes the recording wait again and takes the count "
    'back',
    (tester) async {
      await onSunday(() async {
        store.put(taken('take', 15, words: 'The ridge.'));
        await pump(tester);
        // It opens on the recording that waits.
        await tap(tester, find.text('Confirm for yesterday'));
        await tap(tester, find.text('Don’t count'));

        expect(find.text('Confirm for yesterday'), findsOneWidget);
        expect(habits.done, {13});
        expect(isUnconfirmedCheckIn(store.recording('take')), isTrue);
      });
    },
  );

  testWidgets('a confirmation that could not be stored says so and leaves '
      'the review', (tester) async {
    await onSunday(() async {
      store
        ..put(taken('take', 15, words: 'The ridge.'))
        ..fails = true;
      await pump(tester);
      await tap(tester, key('goal-panel-confirm'));

      expect(find.text('Confirm for yesterday'), findsOneWidget);
      expect(find.textContaining('save'), findsWidgets);
      expect(habits.done, {13});
      await tester.pump(const Duration(seconds: 10));
      await settle(tester);
    });
  });

  /// The error is told, then gone.
  Future<void> expectSaveError(WidgetTester tester) async {
    expect(find.textContaining('try again'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await settle(tester);
  }

  testWidgets('what could not be stored says so and changes nothing: moving, '
      'discarding, marking done, taking a count back', (tester) async {
    await onSunday(() async {
      store
        ..put(taken('take', 15, words: 'The ridge.'))
        ..fails = true;
      await pump(tester);
      await tap(tester, key('goal-panel-move-take'));
      await tap(tester, pick(14));
      expect(find.text('Confirm for yesterday'), findsOneWidget);
      await expectSaveError(tester);

      await tap(tester, key('goal-panel-discard'));
      await tap(tester, find.text('Discard').last);
      expect(find.text('Confirm for yesterday'), findsOneWidget);
      await expectSaveError(tester);

      store.fails = false;
      await tap(tester, key('goal-panel-confirm'));
      expect(habits.done, {13, 15});
      store.fails = true;
      await tap(tester, key('goal-panel-undo'));
      expect(habits.done, {13, 15});
      expect(isUnconfirmedCheckIn(store.recording('take')), isFalse);
      await expectSaveError(tester);
    });
  });

  testWidgets('a recording just moved, then deleted elsewhere, leaves no '
      'review behind', (tester) async {
    await onSunday(() async {
      store.put(taken('take', 15, words: 'The ridge.'));
      await pump(tester);
      await tap(tester, key('goal-panel-move-take'));
      await tap(tester, pick(14));
      expect(find.text('Confirm for Friday'), findsOneWidget);

      await store.deleteJournalEntity('take');
      await settle(tester);
      expect(key('goal-panel-confirm'), findsNothing);
      expect(key('goal-panel-record'), findsOneWidget);
    });
  });

  testWidgets('a day that could not be marked done says so', (tester) async {
    await onSunday(() async {
      store.put(goalRecording('said-12', DateTime(2026, 8, 12, 19)));
      habits.fails = true;
      await pump(tester);
      await tap(tester, dayTile(12));
      await tap(tester, key('goal-panel-mark-done'));
      expect(habits.done, {13});
      await expectSaveError(tester);
    });
  });

  testWidgets('without the goal at hand nothing records and nothing is '
      'confirmed', (tester) async {
    await onSunday(() async {
      Future<String?> Function() goalEntry = () async => null;
      await pump(tester, goalEntry: () => goalEntry());
      await tap(tester, key('goal-panel-record'));
      expect(recorder.recordCalls, isEmpty);
      expect(key('goal-panel-record'), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));

      store.put(taken('take', 16, words: 'The ridge.'));
      await settle(tester);
      await tap(tester, key('goal-panel-confirm'));
      expect(isUnconfirmedCheckIn(store.recording('take')), isTrue);
      await expectSaveError(tester);

      goalEntry = () async => throw StateError('journal gone');
      ProviderScope.containerOf(
        tester.element(find.byType(GoalCheckInPanelCard)),
      ).invalidate(goalCaptureTargetProvider(kJournalAgentId));
      await settle(tester);
      await tap(tester, key('goal-panel-confirm'));
      expect(isUnconfirmedCheckIn(store.recording('take')), isTrue);
      await expectSaveError(tester);
    });
  });

  testWidgets('words that could not be written are asked for again', (
    tester,
  ) async {
    await onSunday(() async {
      store.put(taken('take', 16));
      final asked = <String>[];
      await pump(
        tester,
        wordsFailed: true,
        more: [
          triggerSkillProvider.overrideWith(
            (ref, params) async => asked.add(params.entityId),
          ),
        ],
      );
      await tap(tester, key('transcript-retry-take'));
      expect(asked, ['take']);
    });
  });

  testWidgets('a written check-in is read and opened from its day', (
    tester,
  ) async {
    await onSunday(() async {
      store.put(goalNote('note', DateTime(2026, 8, 12, 20), 'Fog all day.'));
      habits.done.add(12);
      await pump(tester);
      await tap(tester, dayTile(12));
      expect(find.text('Fog all day.'), findsOneWidget);
      await tap(tester, find.text('Open note'));
      verify(
        () => nav.beamToNamed(
          any(that: contains('note')),
          data: any(named: 'data'),
        ),
      ).called(1);
    });
  });

  testWidgets('Move recording moves the waiting recording, still unconfirmed', (
    tester,
  ) async {
    await onSunday(() async {
      store.put(taken('take', 15, words: 'The ridge.'));
      await pump(tester);
      await tap(tester, key('goal-panel-move-take'));
      expect(find.text('Which day?'), findsOneWidget);
      expect(
        find.text('Nothing is replaced. You confirm it afterwards.'),
        findsOne,
      );
      await tap(tester, pick(14));

      expect(find.text('Confirm for Friday'), findsOneWidget);
      expect(habits.done, {13});
      expect(
        GoalAudioCheckIn(store.recording('take')).day,
        DateTime(2026, 8, 14),
      );
    });
  });

  testWidgets('a counted recording on the wrong day is moved from its day, '
      'and its count with it', (tester) async {
    await onSunday(() async {
      await pump(tester);
      await tap(tester, dayTile(13));
      expect(find.text('Thursday, August 13'), findsOneWidget);
      await tap(tester, key('goal-panel-move-said-13'));
      await tap(tester, pick(12));

      expect(find.text('Wednesday, August 12'), findsOneWidget);
      expect(habits.done, {12});
    });
  });

  testWidgets('several recordings of a day are told apart by their time, and '
      'each opens and moves on its own', (tester) async {
    await onSunday(() async {
      store.put(
        goalRecording('second-13', DateTime(2026, 8, 13, 21), words: 'Later.'),
      );
      await pump(tester);
      await tap(tester, dayTile(13));

      expect(find.text('7:00\u202fPM, 02:14'), findsOneWidget);
      expect(find.text('9:00\u202fPM, 02:14'), findsOneWidget);
      expect(key('goal-panel-open-said-13'), findsOneWidget);
      expect(key('goal-panel-open-second-13'), findsOneWidget);

      await tap(tester, key('goal-panel-move-second-13'));
      await tap(tester, pick(12));
      expect(
        goalCheckInFrom(store.recording('second-13'))?.day,
        DateTime(2026, 8, 12),
      );
      expect(
        goalCheckInFrom(store.recording('said-13'))?.day,
        DateTime(2026, 8, 13),
      );
    });
  });

  testWidgets('while a recording waits, every other day leads back to it, and '
      'an empty one can take it', (tester) async {
    await onSunday(() async {
      store.put(taken('take', 15, words: 'The ridge.'));
      await pump(tester);

      await tap(tester, dayTile(13));
      // The day itself still reads.
      expect(find.textContaining('north ridge'), findsOneWidget);
      // A day that counts already is one to read, not to move it to.
      expect(key('goal-panel-move-here'), findsNothing);
      await tap(tester, find.text('Review recording for yesterday'));
      expect(find.text('Confirm for yesterday'), findsOneWidget);
      expect(key('goal-panel-waiting'), findsNothing);

      await tap(tester, dayTile(16));
      await tap(tester, find.text('Move it to today'));
      expect(find.text('Confirm for today'), findsOneWidget);
      expect(habits.done, {13});
    });
  });

  testWidgets('a recording left unconfirmed before the week is still offered, '
      'by its date', (tester) async {
    await onSunday(() async {
      store.put(
        goalRecording(
          'old',
          DateTime(2026, 8, 3, 19),
          unconfirmed: true,
          words: 'Long ago.',
        ),
      );
      await pump(tester);

      expect(find.text('Monday, August 3'), findsOneWidget);
      await tap(tester, dayTile(16));
      expect(
        find.text('Review recording for August 3'),
        findsOneWidget,
      );
    });
  });

  testWidgets('of two recordings waiting on a day the newest take is reviewed '
      'first, and confirming one says so before the next', (tester) async {
    await onSunday(() async {
      store.put(taken('first', 16, words: 'Counted krill.'));
      final container = await pump(tester);
      final panel = container.read(
        goalCheckInPanelControllerProvider(kJournalAgentId).notifier,
      )..record(DateTime(2026, 8, 16));
      store.put(
        goalRecording(
          'second',
          kJournalNow.add(const Duration(minutes: 5)),
          unconfirmed: true,
          words: 'And one more thing.',
        ),
      );
      panel.ended('second');
      await settle(tester);

      expect(find.text('Saved. 1 of 2 to confirm.'), findsOneWidget);
      expect(find.textContaining('one more thing'), findsOneWidget);
      await tap(tester, key('goal-panel-confirm'));

      expect(isUnconfirmedCheckIn(store.recording('second')), isFalse);
      expect(find.text('Counted for today'), findsOneWidget);
      // What counts already stays within reach while the other waits.
      expect(key('goal-panel-open-second'), findsOneWidget);
      expect(find.textContaining('Counted krill.'), findsOneWidget);
      expect(find.text('Saved, but not added yet.'), findsOneWidget);
      expect(find.text('Already counted'), findsOneWidget);
      expect(find.text('Add to today'), findsOneWidget);
      // The one that counts says how it begins, to tell the two apart.
      expect(find.text('And one more thing.'), findsOneWidget);
    });
  });

  testWidgets('a recording moved, or no longer counted, stays the one shown '
      'where an older one waits too', (tester) async {
    await onSunday(() async {
      store
        ..put(taken('older', 16, words: 'Counted krill.'))
        ..put(
          goalRecording(
            'newer',
            kJournalNow.add(const Duration(minutes: 5)),
            day: DateTime(2026, 8, 15),
            unconfirmed: true,
            words: 'And one more thing.',
          ),
        );
      await pump(tester);
      await tap(tester, dayTile(15));
      await tap(tester, key('goal-panel-move-newer'));
      await tap(tester, pick(16));
      expect(find.textContaining('one more thing'), findsOneWidget);
      expect(find.textContaining('Counted krill.'), findsNothing);

      await tap(tester, key('goal-panel-confirm'));
      expect(isUnconfirmedCheckIn(store.recording('newer')), isFalse);
      expect(isUnconfirmedCheckIn(store.recording('older')), isTrue);

      await tap(tester, key('goal-panel-undo'));
      expect(find.textContaining('one more thing'), findsOneWidget);
      expect(find.textContaining('Counted krill.'), findsNothing);
    });
  });

  testWidgets('a counted recording moved to a day with a later one is the one '
      'read there', (tester) async {
    await onSunday(() async {
      store.put(
        goalRecording(
          'said-12',
          DateTime(2026, 8, 13, 21),
          day: DateTime(2026, 8, 12),
          words: 'Counted krill.',
        ),
      );
      habits.done.add(12);
      await pump(tester);
      await tap(tester, dayTile(13));
      await tap(tester, key('goal-panel-move-said-13'));
      await tap(tester, pick(12));
      expect(key('goal-panel-read-said-13'), findsOneWidget);
    });
  });

  testWidgets('Discard asks, keeps on No, and deletes on Yes', (tester) async {
    await onSunday(() async {
      store.put(taken('take', 15, words: 'The ridge.'));
      await pump(tester);

      await tap(tester, key('goal-panel-discard'));
      expect(
        find.text('02:14 recorded. It cannot be brought back.'),
        findsOneWidget,
      );
      await tap(tester, find.text('Keep it'));
      expect(find.text('Confirm for yesterday'), findsOneWidget);

      await tap(tester, key('goal-panel-discard'));
      await tap(tester, find.text('Discard').last);
      expect(find.text('Record for yesterday'), findsOneWidget);
      expect([for (final it in store.entries.value) it.meta.id], ['said-13']);
    });
  });

  group('the words on a day', () {
    Future<void> confirmed(WidgetTester tester, {AgentConfig? config}) async {
      store.put(taken('take', 15, words: 'The ridge it is.'));
      await pump(tester, config: config ?? const AgentConfig());
      await tap(tester, key('goal-panel-confirm'));
    }

    testWidgets("are the user's own until the coach's summary replaces "
        'them', (tester) async {
      await onSunday(() async {
        await confirmed(tester);
        expect(
          find.text('In your words. A summary is on its way.'),
          findsOneWidget,
        );
        expect(find.textContaining('The ridge it is.'), findsOneWidget);

        summaries['take'] = 'You settled on the ridge.';
        ProviderScope.containerOf(
          tester.element(find.byType(GoalCheckInPanelCard)),
        ).invalidate(goalCheckInSummaryTextProvider);
        await settle(tester);
        expect(find.text('Summary'), findsOneWidget);
        expect(find.text('You settled on the ridge.'), findsOneWidget);
        expect(find.textContaining('The ridge it is.'), findsNothing);
        expect(key('goal-panel-open-take'), findsOneWidget);
      });
    });

    testWidgets('promise no summary once the coach ran and wrote '
        'none', (tester) async {
      await onSunday(() async {
        await confirmed(tester);
        coachRuns.add(true);
        await settle(tester);
        coachRuns.add(false);
        await settle(tester);
        expect(find.text('In your words'), findsOneWidget);
      });
    });

    testWidgets('promise none for a coach that may not run by '
        'itself', (tester) async {
      await onSunday(() async {
        await confirmed(
          tester,
          config: const AgentConfig(automaticUpdatesEnabled: false),
        );
        expect(find.text('In your words'), findsOneWidget);
      });
    });
  });

  testWidgets('a past day that counts offers to record today while today is '
      'open', (tester) async {
    await onSunday(() async {
      await pump(tester);
      await tap(tester, dayTile(13));
      await tap(tester, find.text('Record for today'));
      expect(recorder.recordDays, [DateTime(2026, 8, 16)]);
      expect(find.text('Today, August 16'), findsOneWidget);
    });
  });

  testWidgets('a day done without a recording says so and still takes '
      'one', (tester) async {
    await onSunday(() async {
      habits.done.add(12);
      await pump(tester);
      await tap(tester, dayTile(12));
      expect(find.text('Marked done without a check-in.'), findsOneWidget);
      expect(find.text('Record for Wednesday'), findsOneWidget);
    });
  });

  testWidgets('a day talked about but not counted can be marked '
      'done', (tester) async {
    await onSunday(() async {
      habits.done.clear();
      await pump(tester);
      await tap(tester, dayTile(13));
      await tap(tester, key('goal-panel-mark-done'));
      expect(habits.done, {13});
      expect(key('goal-panel-mark-done'), findsNothing);
      expect(find.text('1 of the last 7 days'), findsOneWidget);
    });
  });

  testWidgets('a take keeps its day when the goal is opened again, and one '
      'that failed to start is told', (tester) async {
    await onSunday(() async {
      recorder.recordFailure = AudioRecordingFailure.startFailed;
      await pump(tester);
      await tap(tester, key('goal-panel-record'));
      expect(key('goal-panel-take-day'), findsNothing);
      expect(key('goal-panel-record'), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
      await settle(tester);
    });
  });

  testWidgets('leaving the page hands a running take to the strip, and '
      'coming back takes it over again', (tester) async {
    await onSunday(() async {
      final onScreen = ValueNotifier(true);
      addTearDown(onScreen.dispose);
      await pump(tester, onScreen: onScreen);
      await tap(tester, key('goal-panel-record'));
      expect(recorder.inlineHostVisibleLog.last, isTrue);

      onScreen.value = false;
      await settle(tester);
      expect(recorder.inlineHostVisibleLog.last, isFalse);
      expect(recorder.stopCalls, 0);

      onScreen.value = true;
      await settle(tester);
      expect(recorder.inlineHostVisibleLog.last, isTrue);
      expect(said(tester, 'goal-panel-take-day'), 'Recording for today');

      // Closed altogether, the take runs on where it can be seen.
      await tester.pumpWidget(const SizedBox.shrink());
      await settle(tester);
      expect(recorder.inlineHostVisibleLog.last, isFalse);
      expect(recorder.stopCalls, 0);
    });
  });

  testWidgets('a take stopped on the strip while another page covers the goal '
      'is reviewed on return; nothing records untold', (tester) async {
    await onSunday(() async {
      final onScreen = ValueNotifier(true);
      addTearDown(onScreen.dispose);
      await pump(tester, onScreen: onScreen);
      await tap(tester, dayTile(15));
      await tap(tester, key('goal-panel-record'));
      onScreen.value = false;
      await settle(tester);
      store.put(taken('take', 15, words: 'The ridge.'));
      await recorder.stop();
      await settle(tester);

      onScreen.value = true;
      await settle(tester);
      expect(recorder.recordCalls, hasLength(1));
      expect(key('goal-panel-recorder'), findsNothing);
      expect(find.text('Confirm for yesterday'), findsOneWidget);
    });
  });

  group('a take that outlives the page', () {
    /// Records for yesterday, then closes the page. With [rowKeeps] the goal's
    /// row on the Goals list keeps the panel's state meanwhile.
    Future<ValueNotifier<bool>> leaveRecording(
      WidgetTester tester, {
      required bool rowKeeps,
    }) async {
      final open = ValueNotifier(true);
      addTearDown(open.dispose);
      final container = await pump(tester, open: open);
      if (rowKeeps) {
        final row = container.listen(
          goalCheckInPanelProvider(kJournalAgentId),
          (_, _) {},
        );
        addTearDown(row.close);
      }
      await tap(tester, dayTile(15));
      await tap(tester, key('goal-panel-record'));
      open.value = false;
      await settle(tester);
      expect(recorder.recordCalls, hasLength(1));
      return open;
    }

    testWidgets('and is stopped on the strip is reviewed on return; nothing '
        'records untold', (tester) async {
      await onSunday(() async {
        final open = await leaveRecording(tester, rowKeeps: true);
        store.put(taken('take', 15, words: 'The ridge.'));
        await recorder.stop();
        await settle(tester);

        open.value = true;
        await settle(tester);
        expect(recorder.recordCalls, hasLength(1));
        expect(key('goal-panel-recorder'), findsNothing);
        expect(find.text('Confirm for yesterday'), findsOneWidget);
      });
    });

    testWidgets('and is stopped after the return is the one reviewed, before '
        'an older one', (tester) async {
      await onSunday(() async {
        final open = await leaveRecording(tester, rowKeeps: false);
        store.put(
          goalRecording(
            'older',
            DateTime(2026, 8, 15, 9),
            unconfirmed: true,
            words: 'Counted krill.',
          ),
        );
        open.value = true;
        await settle(tester);
        expect(said(tester, 'goal-panel-take-day'), 'Recording for yesterday');

        recorder
          ..stopResult = 'take'
          ..saveGate = Completer();
        await tap(tester, key('stop_recording'));
        store.put(taken('take', 15, words: 'The ridge.'));
        recorder.saveGate!.complete();
        await settle(tester);
        expect(recorder.recordCalls, hasLength(1));
        expect(find.textContaining('The ridge.'), findsOneWidget);
        expect(find.textContaining('Counted krill.'), findsNothing);
      });
    });
  });

  testWidgets('a day tells a screen reader its date, how it stands and '
      'whether it is chosen', (tester) async {
    await onSunday(() async {
      store.put(taken('take', 15));
      await pump(tester);
      final handle = tester.ensureSemantics();
      await tester.pump();
      expect(
        tester.getSemantics(dayTile(13)),
        isSemantics(
          label: 'Thursday, August 13, Counted',
          isButton: true,
          isSelected: false,
        ),
      );
      expect(
        tester.getSemantics(dayTile(15)),
        isSemantics(
          label: 'Saturday, August 15, Saved. Confirm to count it.',
          isSelected: true,
        ),
      );
      handle.dispose();
    });
  });

  testWidgets('at large text what changes the recording gets a line of its '
      'own, from the same edge as the day', (tester) async {
    await onSunday(() async {
      store.put(taken('take', 15, words: 'The ridge.'));
      await pump(tester, textScale: 1.5);
      expect(
        tester.getTopLeft(find.byIcon(LottiIcons.calendarEdit)).dx,
        moreOrLessEquals(
          tester.getTopLeft(key('goal-panel-day-title')).dx,
          epsilon: 1,
        ),
      );
      await tap(tester, key('goal-panel-confirm'));
      // What was just said to count keeps its line; the way back is under it.
      expect(
        tester.getTopLeft(key('goal-panel-undo')).dy,
        greaterThanOrEqualTo(
          tester.getBottomLeft(find.text('Counted for yesterday')).dy,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('a goal that is not about checking in has no panel', (
    tester,
  ) async {
    await onSunday(() async {
      await pump(tester, spec: journalSpec(checkInsAreSubstance: null));
      expect(key('goal-checkin-panel'), findsNothing);
    });
  });

  testWidgets('a goal for the time spent counts a confirmed recording by its '
      'day, with no habit to mark', (tester) async {
    await onSunday(() async {
      store.put(taken('take', 15, words: 'The ridge.'));
      await pump(
        tester,
        spec: journalSpec(criteria: journalTime, checkInsAreSubstance: null),
      );
      expect(find.text('1 of the last 7 days'), findsOneWidget);
      await tap(tester, key('goal-panel-confirm'));
      expect(find.text('2 of the last 7 days'), findsOneWidget);
      expect(habits.done, {13});
    });
  });
}
