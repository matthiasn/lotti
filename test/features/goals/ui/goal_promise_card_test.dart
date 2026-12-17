import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/goals/logic/goal_promise.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_promise_providers.dart';
import 'package:lotti/features/goals/ui/goal_promise_card.dart';
import 'package:lotti/utils/consts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../../widget_test_utils.dart';

void main() {
  late MockGoalHabitCompletionService completions;

  final now = DateTime(2027, 1, 6, 15);
  final promise = habitFlossing.copyWith(
    id: 'promise-1',
    name: 'I walk for ten minutes',
    cue: 'When I want to skip a swim',
    goalAgentId: 'goal-1',
  );

  setUpAll(registerAllFallbackValues);

  setUp(() {
    completions = MockGoalHabitCompletionService();
    when(
      () => completions.record(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
        outcome: any(named: 'outcome'),
      ),
    ).thenAnswer((_) async => true);
  });

  Future<void> pumpCard(
    WidgetTester tester, {
    HabitDefinition? shown,
    GoalPromiseKept kept = (thisWeek: 0, today: false),
    FutureOr<GoalPromiseKept> Function()? readKept,
    bool editable = true,
    bool privateShown = false,
    Stream<HabitDefinition?>? shownOverTime,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        GoalPromiseCard(agentId: 'goal-1', editable: editable),
        overrides: <Override>[
          goalPromiseProvider(
            'goal-1',
          ).overrideWith((ref) => shownOverTime ?? Stream.value(shown)),
          if (shown != null)
            goalPromiseKeptProvider(
              shown.id,
            ).overrideWith((ref) async => readKept == null ? kept : readKept()),
          configFlagProvider.overrideWith(
            (ref, flagName) =>
                Stream.value(privateShown && flagName == privateFlag),
          ),
          goalHabitCompletionServiceProvider.overrideWithValue(completions),
          goalPromiseServiceProvider.overrideWithValue(
            MockGoalPromiseService(),
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('shows the promise as its situation and the answer to it, '
      'with how often it was kept this week', (tester) async {
    await pumpCard(tester, shown: promise, kept: (thisWeek: 2, today: false));

    expect(find.text('Your promise'), findsOneWidget);
    expect(find.text('When I want to skip a swim'), findsOneWidget);
    expect(find.text('I walk for ten minutes'), findsOneWidget);
    expect(find.text('Kept 2 times this week'), findsOneWidget);
    // The answer is the heavier of the two lines.
    final when = tester.widget<Text>(
      find.byKey(const ValueKey('goal-promise-when')),
    );
    final then = tester.widget<Text>(
      find.byKey(const ValueKey('goal-promise-then')),
    );
    expect(
      then.style!.fontWeight!.value,
      greaterThan(when.style!.fontWeight!.value),
    );
  });

  testWidgets('rewording the promise keeps its count on screen: the days '
      'kept belong to the promise, not to its wording', (tester) async {
    final shown = StreamController<HabitDefinition?>();
    addTearDown(shown.close);
    var reads = 0;
    await pumpCard(
      tester,
      shown: promise,
      shownOverTime: shown.stream,
      readKept: () {
        reads++;
        return (thisWeek: 2, today: false);
      },
    );
    shown.add(promise);
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(find.text('Kept 2 times this week'), findsOneWidget);

    shown.add(
      promise.copyWith(cue: 'When it rains', updatedAt: DateTime(2027, 2)),
    );
    // One frame for the new wording; the count must already be there.
    await tester.pump();
    await tester.pump();

    expect(find.text('When it rains'), findsOneWidget);
    expect(find.text('Kept 2 times this week'), findsOneWidget);
    expect(reads, 1);
  });

  testWidgets('a private promise is hidden while private entries are, and '
      'nothing invites a second one in its place', (tester) async {
    final hidden = promise.copyWith(private: true);
    await pumpCard(tester, shown: hidden);

    expect(find.byKey(const ValueKey('goal-promise-card')), findsNothing);
    expect(find.text('I walk for ten minutes'), findsNothing);
    expect(find.byKey(const ValueKey('goal-promise-add')), findsNothing);
  });

  testWidgets('a private promise is shown once private entries are', (
    tester,
  ) async {
    await pumpCard(
      tester,
      shown: promise.copyWith(private: true),
      privateShown: true,
    );

    expect(find.text('I walk for ten minutes'), findsOneWidget);
  });

  testWidgets('a promise not kept yet shows no count, and "I kept it today" '
      'writes a success for today', (tester) async {
    await pumpCard(tester, shown: promise);
    expect(find.byKey(const ValueKey('goal-promise-kept-count')), findsNothing);

    await withClock(Clock.fixed(now), () async {
      await tester.tap(find.text('I kept it today'));
      await tester.pump();
    });

    verify(
      () => completions.record(
        agentId: 'goal-1',
        habitId: 'promise-1',
        day: DateTime.utc(2027, 1, 6),
        outcome: HabitCompletionType.success,
      ),
    ).called(1);
  });

  testWidgets('once kept today the button is Undo, which clears today; the '
      'count reads once for one day', (tester) async {
    await pumpCard(tester, shown: promise, kept: (thisWeek: 1, today: true));

    expect(find.text('Kept once this week'), findsOneWidget);
    expect(find.text('I kept it today'), findsNothing);
    await withClock(Clock.fixed(now), () async {
      await tester.tap(find.byKey(const ValueKey('goal-promise-undo')));
      await tester.pump();
    });

    verify(
      () => completions.record(
        agentId: 'goal-1',
        habitId: 'promise-1',
        day: DateTime.utc(2027, 1, 6),
        outcome: HabitCompletionType.open,
      ),
    ).called(1);
  });

  testWidgets('a write that does not land says so, whether it answers false '
      'or throws', (tester) async {
    when(
      () => completions.record(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
        outcome: any(named: 'outcome'),
      ),
    ).thenAnswer((_) async => false);
    await pumpCard(tester, shown: promise);

    await tester.tap(find.text('I kept it today'));
    await tester.pump();
    await tester.pump();
    expect(find.text("That didn't save — please try again."), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();

    when(
      () => completions.record(
        agentId: any(named: 'agentId'),
        habitId: any(named: 'habitId'),
        day: any(named: 'day'),
        outcome: any(named: 'outcome'),
      ),
    ).thenThrow(StateError('no database'));
    await tester.tap(find.text('I kept it today'));
    await tester.pump();
    await tester.pump();
    expect(find.text("That didn't save — please try again."), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('the count stays on screen while it is read again', (
    tester,
  ) async {
    final reads = <Completer<GoalPromiseKept>>[];
    await pumpCard(
      tester,
      shown: promise,
      readKept: () {
        final read = Completer<GoalPromiseKept>();
        reads.add(read);
        return read.future;
      },
    );
    reads.single.complete((thisWeek: 2, today: false));
    await tester.pump();
    await tester.pump();
    expect(find.text('Kept 2 times this week'), findsOneWidget);

    // Keeping it re-reads the count; the old one stays until the new lands.
    await tester.tap(find.text('I kept it today'));
    await tester.pump();
    await tester.pump();
    expect(reads, hasLength(2));
    expect(find.text('Kept 2 times this week'), findsOneWidget);

    reads.last.complete((thisWeek: 3, today: true));
    await tester.pump();
    await tester.pump();
    expect(find.text('Kept 3 times this week'), findsOneWidget);
    expect(find.byKey(const ValueKey('goal-promise-undo')), findsOneWidget);
  });

  testWidgets('a goal without a promise invites one, and Add opens the '
      'sheet with both fields empty', (tester) async {
    await pumpCard(tester);

    expect(
      find.textContaining('A promise is what you do when it gets hard'),
      findsOneWidget,
    );
    await tester.tap(find.text('Add a promise'));
    await tester.pumpAndSettle();

    expect(find.text('When it gets hard'), findsOneWidget);
    expect(find.text('What I do then'), findsOneWidget);
  });

  testWidgets('the pencil opens the sheet on the promise', (tester) async {
    await pumpCard(tester, shown: promise);

    await tester.tap(find.byKey(const ValueKey('goal-promise-edit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('goal-promise-save')), findsOneWidget);
    expect(find.byKey(const ValueKey('goal-promise-remove')), findsOneWidget);
  });

  testWidgets('a dormant goal still reads its promise but offers no '
      'writes, even for a day it was kept', (tester) async {
    await pumpCard(
      tester,
      shown: promise,
      kept: (thisWeek: 1, today: true),
      editable: false,
    );
    expect(find.text('I walk for ten minutes'), findsOneWidget);
    expect(find.text('Kept once this week'), findsOneWidget);
    expect(find.text('I kept it today'), findsNothing);
    expect(find.byKey(const ValueKey('goal-promise-undo')), findsNothing);
    expect(find.byKey(const ValueKey('goal-promise-edit')), findsNothing);
  });

  testWidgets('a dormant goal whose promise was not kept this week shows '
      'the promise alone, with no empty row under it', (tester) async {
    await pumpCard(tester, shown: promise, editable: false);
    expect(find.text('I walk for ten minutes'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('goal-promise-card')),
        matching: find.byType(Wrap),
      ),
      findsNothing,
    );
  });

  testWidgets('a dormant goal without a promise shows no card', (tester) async {
    await pumpCard(tester, editable: false);
    expect(find.byKey(const ValueKey('goal-promise-card')), findsNothing);
  });
}
