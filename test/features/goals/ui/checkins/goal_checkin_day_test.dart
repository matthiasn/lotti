import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_row.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_checkin_panel.dart';
import 'package:lotti/features/goals/model/goal_timeline_item.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_checkin_panel_providers.dart';
import 'package:lotti/features/goals/state/goal_checkin_providers.dart';
import 'package:lotti/features/goals/ui/checkins/goal_checkin_day.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../helpers/goal_check_in_fixtures.dart';

void main() {
  final recordedAt = DateTime(2027, 3, 4, 8, 30);
  late MockJournalRepository journal;

  setUpAll(registerAllFallbackValues);
  setUp(() => journal = MockJournalRepository());

  GoalAudioCheckIn checkIn({DateTime? referencedDay}) => GoalAudioCheckIn(
    JournalAudio(
      meta: Metadata(
        id: 'a1',
        createdAt: recordedAt,
        updatedAt: recordedAt,
        dateFrom: recordedAt,
        dateTo: recordedAt.add(const Duration(seconds: 40)),
      ),
      data: AudioData(
        dateFrom: recordedAt,
        dateTo: recordedAt.add(const Duration(seconds: 40)),
        audioFile: 'a1.m4a',
        audioDirectory: '/audio/',
        duration: const Duration(seconds: 40),
        referencedDay: referencedDay,
      ),
    ),
  );

  Future<void> pump(WidgetTester tester, GoalAudioCheckIn shown) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        GoalCheckInDayAction(agentId: 'agent-1', checkIn: shown),
        overrides: [
          journalRepositoryProvider.overrideWithValue(journal),
          // A goal without the check-in panel.
          goalCheckInDaysProvider('agent-1').overrideWithValue(null),
        ],
      ),
    );
    await tester.pump();
  }

  Finder choice(DateTime day) =>
      find.byKey(ValueKey('goal-checkin-day-pick-${day.toIso8601String()}'));

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('goal-checkin-day-a1')));
    await tester.pumpAndSettle();
  }

  /// The store holding [held] (the recording as first shown, otherwise):
  /// the write asks its guard about it, as the real one does, and answers
  /// whether the day was stored.
  void stubStore({JournalAudio? held, bool stored = true}) =>
      when(
        () => journal.setAudioReferencedDay(
          any(),
          any(),
          onlyIf: any(named: 'onlyIf'),
        ),
      ).thenAnswer(
        (invocation) async =>
            (invocation.namedArguments[#onlyIf] as bool Function(JournalAudio))(
              held ?? checkIn().audio,
            ) &&
            stored,
      );

  testWidgets('the control says what it does', (tester) async {
    await pump(tester, checkIn());

    // A short label to read, the whole sentence for a screen reader.
    expect(find.text('Move recording'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Change the day this check-in is about'),
      findsOneWidget,
    );
  });

  testWidgets('offers the day it was recorded and the three before it, each '
      'by its full date, the current one marked', (tester) async {
    await pump(tester, checkIn());
    await open(tester);

    expect(find.text('Which day?'), findsOneWidget);
    for (final date in [
      'Thursday, March 4',
      'Wednesday, March 3',
      'Tuesday, March 2',
      'Monday, March 1',
    ]) {
      expect(find.text(date), findsOneWidget);
    }
    expect(find.text('Sunday, February 28'), findsNothing);
    // Only the day of the recording is named as such.
    expect(find.text('The day it was recorded'), findsOneWidget);
    expect(
      tester.widget<DsActionRow>(choice(DateTime(2027, 3, 4))).subtitle,
      'The day it was recorded',
    );
    DsActionRow row(DateTime day) => tester.widget<DsActionRow>(choice(day));
    expect(row(DateTime(2027, 3, 4)).tone, DsActionRowTone.accent);
    expect(row(DateTime(2027, 3, 4)).icon, LottiIcons.confirm);
    expect(row(DateTime(2027, 3, 3)).tone, DsActionRowTone.neutral);
  });

  testWidgets('picking an earlier day files the recording under it', (
    tester,
  ) async {
    stubStore();
    await pump(tester, checkIn());
    await open(tester);

    await tester.tap(choice(DateTime(2027, 3, 2)));
    await tester.pumpAndSettle();

    verify(
      () => journal.setAudioReferencedDay(
        'a1',
        DateTime(2027, 3, 2),
        onlyIf: any(named: 'onlyIf'),
      ),
    ).called(1);
    expect(find.text('Which day?'), findsNothing);
  });

  testWidgets('a recording filed under an earlier day marks that day, and '
      'can be put back on the day it was made', (tester) async {
    stubStore();
    await pump(tester, checkIn(referencedDay: DateTime.utc(2027, 3, 2)));
    await open(tester);

    expect(
      tester.widget<DsActionRow>(choice(DateTime(2027, 3, 2))).tone,
      DsActionRowTone.accent,
    );
    await tester.tap(choice(DateTime(2027, 3, 4)));
    await tester.pumpAndSettle();

    // Stored, not cleared: a day the user chose is not filed again by the
    // coach.
    verify(
      () => journal.setAudioReferencedDay(
        'a1',
        DateTime(2027, 3, 4),
        onlyIf: any(named: 'onlyIf'),
      ),
    ).called(1);
  });

  testWidgets('the day it was made, chosen for a recording nobody filed, is '
      'stored: the coach does not file it under another day afterwards', (
    tester,
  ) async {
    stubStore();
    await pump(tester, checkIn());
    await open(tester);
    await tester.tap(choice(DateTime(2027, 3, 4)));
    await tester.pumpAndSettle();

    verify(
      () => journal.setAudioReferencedDay(
        'a1',
        DateTime(2027, 3, 4),
        onlyIf: any(named: 'onlyIf'),
      ),
    ).called(1);
  });

  testWidgets('picking the day it is already filed under stores nothing '
      'and reports no failure; backing out asks nothing', (tester) async {
    final filed = checkIn(referencedDay: DateTime.utc(2027, 3, 2));
    stubStore(held: filed.audio);
    await pump(tester, filed);
    await open(tester);
    await tester.tap(choice(DateTime(2027, 3, 2)));
    await tester.pumpAndSettle();

    // Asked of the store, which declined: it holds that day already.
    final guard =
        verify(
              () => journal.setAudioReferencedDay(
                'a1',
                DateTime(2027, 3, 2),
                onlyIf: captureAny(named: 'onlyIf'),
              ),
            ).captured.single
            as bool Function(JournalAudio);
    expect(guard(filed.audio), isFalse);
    expect(find.textContaining('try again'), findsNothing);

    await open(tester);
    Navigator.of(tester.element(find.text('Which day?'))).pop();
    await tester.pumpAndSettle();

    verifyNever(
      () => journal.setAudioReferencedDay(
        any(),
        any(),
        onlyIf: any(named: 'onlyIf'),
      ),
    );
  });

  testWidgets('whether it is filed there already is asked of the entry as '
      'stored, not of the row as it was when the picker opened', (
    tester,
  ) async {
    // The row shows the 2nd; the 3rd synced in while the picker was open.
    // Picking the 2nd is a real change and is stored.
    stubStore(
      held: checkIn(referencedDay: DateTime.utc(2027, 3, 3)).audio,
    );
    await pump(tester, checkIn(referencedDay: DateTime.utc(2027, 3, 2)));
    await open(tester);
    await tester.tap(choice(DateTime(2027, 3, 2)));
    await tester.pumpAndSettle();

    verify(
      () => journal.setAudioReferencedDay(
        'a1',
        DateTime(2027, 3, 2),
        onlyIf: any(named: 'onlyIf'),
      ),
    ).called(1);
    expect(find.textContaining('try again'), findsNothing);
  });

  testWidgets('a day picked after the row left the page is still stored: the '
      'coach filing the recording meanwhile moves its row', (tester) async {
    stubStore();
    final picked = Completer<DateTime?>();
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        GoalCheckInDayAction(
          agentId: 'agent-1',
          checkIn: checkIn(),
          pickDay: ({required context, required checkIn}) => picked.future,
        ),
        overrides: [
          journalRepositoryProvider.overrideWithValue(journal),
          // A goal without the check-in panel.
          goalCheckInDaysProvider('agent-1').overrideWithValue(null),
        ],
      ),
    );
    await tester.tap(find.byKey(const ValueKey('goal-checkin-day-a1')));
    await tester.pump();

    // The row is gone while the picker is still open.
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        const SizedBox.shrink(),
        overrides: [
          journalRepositoryProvider.overrideWithValue(journal),
          // A goal without the check-in panel.
          goalCheckInDaysProvider('agent-1').overrideWithValue(null),
        ],
      ),
    );
    picked.complete(DateTime(2027, 3, 2));
    await tester.pump();

    expect(tester.takeException(), isNull);
    verify(
      () => journal.setAudioReferencedDay(
        'a1',
        DateTime(2027, 3, 2),
        onlyIf: any(named: 'onlyIf'),
      ),
    ).called(1);
  });

  testWidgets('the pick is stored only while it is still within reach of '
      'the recording as stored: a recording time that synced in while the '
      'picker was open can leave it out', (tester) async {
    stubStore();
    await pump(tester, checkIn());
    await open(tester);
    await tester.tap(choice(DateTime(2027, 3, 2)));
    await tester.pumpAndSettle();

    final onlyIf =
        verify(
              () => journal.setAudioReferencedDay(
                'a1',
                DateTime(2027, 3, 2),
                onlyIf: captureAny(named: 'onlyIf'),
              ),
            ).captured.single
            as bool Function(JournalAudio);
    final stored = checkIn().audio;
    expect(onlyIf(stored), isTrue);
    // Still the 2nd's recording when moved to the 5th; out of reach when
    // moved to the 6th, and when moved back before the day picked.
    JournalAudio movedTo(DateTime at) =>
        stored.copyWith(meta: stored.meta.copyWith(dateFrom: at));
    expect(onlyIf(movedTo(DateTime(2027, 3, 5, 23, 59))), isTrue);
    expect(onlyIf(movedTo(DateTime(2027, 3, 6))), isFalse);
    expect(onlyIf(movedTo(DateTime(2027, 3, 1, 23, 59))), isFalse);
  });

  testWidgets('a day that could not be stored says so', (tester) async {
    stubStore(stored: false);
    await pump(tester, checkIn());
    await open(tester);

    await tester.tap(choice(DateTime(2027, 3, 3)));
    await tester.pumpAndSettle();

    expect(find.textContaining('try again'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  group('on a goal with the check-in panel', () {
    late GoalRecordingStore store;
    late GoalHabitDays habits;

    final week = [
      for (var day = 10; day <= 16; day++)
        GoalCheckInDay(day: DateTime(2026, 8, day)),
    ];
    Finder pick(int day) => find.byKey(
      ValueKey('goal-panel-pick-${DateTime(2026, 8, day).toIso8601String()}'),
    );

    Future<void> openPicker(WidgetTester tester) async {
      store = GoalRecordingStore([
        goalRecording('a1', DateTime(2026, 8, 13, 19), words: 'The ridge.'),
      ]);
      habits = GoalHabitDays({13});
      final orchestrator = MockWakeOrchestrator();
      when(
        () => orchestrator.requestContentWake(
          agentId: any(named: 'agentId'),
          reason: any(named: 'reason'),
          triggerTokens: any(named: 'triggerTokens'),
        ),
      ).thenReturn(true);
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          GoalCheckInDayAction(
            agentId: kJournalAgentId,
            checkIn: GoalAudioCheckIn(store.recording('a1')),
          ),
          overrides: [
            journalRepositoryProvider.overrideWithValue(store),
            goalHabitCompletionServiceProvider.overrideWithValue(habits),
            wakeOrchestratorProvider.overrideWithValue(orchestrator),
            goalCheckInEntriesProvider(
              kJournalAgentId,
            ).overrideWithValue(store.entries.value),
            goalJournalProvider(
              kJournalAgentId,
            ).overrideWithValue((habitId: kJournalHabitId)),
            goalCheckInDaysProvider(
              kJournalAgentId,
            ).overrideWithValue((week: week, older: const [])),
          ],
        ),
      );
      await tester.pump();
      await open(tester);
    }

    testWidgets("offers the panel's days, and the count moves along", (
      tester,
    ) async {
      await openPicker(tester);
      expect(pick(10), findsOneWidget);
      await tester.tap(pick(11));
      await tester.pumpAndSettle();
      expect(
        GoalAudioCheckIn(store.recording('a1')).day,
        DateTime(2026, 8, 11),
      );
      expect(habits.done, {11});
    });

    testWidgets('its own day keeps the count where it is', (tester) async {
      await openPicker(tester);
      await tester.tap(pick(13));
      await tester.pumpAndSettle();
      expect(
        GoalAudioCheckIn(store.recording('a1')).day,
        DateTime(2026, 8, 13),
      );
      expect(habits.done, {13});
    });

    testWidgets('the day still shown is picked again after another synced '
        'in', (tester) async {
      await openPicker(tester);
      store.put(
        goalRecording(
          'a1',
          DateTime(2026, 8, 13, 19),
          day: DateTime(2026, 8, 11),
          words: 'The ridge.',
        ),
      );
      habits.done
        ..clear()
        ..add(11);
      await tester.tap(pick(13));
      await tester.pumpAndSettle();
      expect(
        GoalAudioCheckIn(store.recording('a1')).day,
        DateTime(2026, 8, 13),
      );
      expect(habits.done, {13});
    });

    testWidgets('a move that could not be stored says so', (tester) async {
      await openPicker(tester);
      store.fails = true;
      await tester.tap(pick(11));
      await tester.pumpAndSettle();
      expect(habits.done, {13});
      expect(find.textContaining('try again'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });
  });
}
