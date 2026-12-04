import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/habits/state/habits_state.dart';
import 'package:lotti/features/habits/ui/widgets/habits_summary_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';
import '../../test_utils.dart';

/// Builds a [HabitsState] from the dimensions the card actually reads.
///
/// The card derives `total` from `habitDefinitions.length` and `done` from
/// `completedToday.length`, so a `completedCount` of completed ids and a
/// `definitionCount` of definitions is all that matters here — the concrete
/// habit identities are irrelevant to the rendered KPIs.
HabitsState _state({
  int definitionCount = 0,
  int completedCount = 0,
  int shortStreakCount = 0,
  int longStreakCount = 0,
}) {
  final definitions = List.generate(
    definitionCount,
    (i) => habitFlossing.copyWith(id: 'def-$i'),
  );
  final completed = {for (var i = 0; i < completedCount; i++) 'done-$i'};

  return HabitsState.initial().copyWith(
    habitDefinitions: definitions,
    completedToday: completed,
    shortStreakCount: shortStreakCount,
    longStreakCount: longStreakCount,
  );
}

Future<void> _pump(WidgetTester tester, HabitsState state) async {
  await tester.pumpWidget(
    makeTestableWidgetWithScaffold(
      const HabitsSummaryCard(),
      overrides: [
        habitsControllerProvider.overrideWith(
          () => FakeHabitsController(state),
        ),
      ],
    ),
  );
  await tester.pump();
}

/// A habits controller whose state can be mutated in place so the card's
/// completion animations (count-up, progress fill) can be driven mid-test.
class _ControllableController extends HabitsController {
  _ControllableController(this._initial);

  final HabitsState _initial;

  @override
  HabitsState build() => _initial;

  // ignore: use_setters_to_change_properties
  void emit(HabitsState next) => state = next;
}

void main() {
  group('HabitsSummaryCard', () {
    testWidgets('a narrow phone wraps the streak label inside its pill '
        'rather than overflowing it', (tester) async {
      tester.view.physicalSize = const Size(300, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      // No streak yet: the longest label the pill carries.
      await _pump(tester, _state(definitionCount: 3, completedCount: 1));

      expect(tester.takeException(), isNull);
      expect(find.text('Start a streak today'), findsOneWidget);
    });

    testWidgets('renders the completed-today count as the headline number', (
      tester,
    ) async {
      await _pump(
        tester,
        _state(definitionCount: 3, completedCount: 2),
      );

      // The big accent number is the size of completedToday, not the total.
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsNothing);
    });

    testWidgets('shows "{n} to go" while habits remain, n = total - done', (
      tester,
    ) async {
      // 3 definitions, 1 done -> remaining 2.
      await _pump(
        tester,
        _state(definitionCount: 3, completedCount: 1),
      );

      expect(find.text('2 to go'), findsOneWidget);
      expect(find.text('All done today'), findsNothing);
    });

    testWidgets('visibleHabitIds scopes both total and done — the unified '
        'Goals surface must not count habits it neither shows nor records', (
      tester,
    ) async {
      // 3 definitions, but only def-0/def-1 in scope; done set holds def-1
      // plus an out-of-scope id that must not count.
      final state = _state(definitionCount: 3).copyWith(
        completedToday: {'def-1', 'def-2'},
      );
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          const HabitsSummaryCard(visibleHabitIds: {'def-0', 'def-1'}),
          overrides: [
            habitsControllerProvider.overrideWith(
              () => FakeHabitsController(state),
            ),
          ],
        ),
      );
      await tester.pump();

      // 1 of 2 in scope: headline 1, remaining 1 — never the global 2/3.
      expect(find.text('1'), findsOneWidget);
      expect(find.text('1 to go'), findsOneWidget);
    });

    testWidgets('doneHabitIds overrides the handled-today count — a skip in '
        'completedToday does not read as done', (tester) async {
      final state = _state(definitionCount: 2).copyWith(
        // Legacy handled set says both are done; the success-only override
        // says only def-0 truly is.
        completedToday: {'def-0', 'def-1'},
      );
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          const HabitsSummaryCard(
            visibleHabitIds: {'def-0', 'def-1'},
            doneHabitIds: {'def-0'},
          ),
          overrides: [
            habitsControllerProvider.overrideWith(
              () => FakeHabitsController(state),
            ),
          ],
        ),
      );
      await tester.pump();

      expect(find.text('1'), findsOneWidget);
      expect(find.text('1 to go'), findsOneWidget);
      expect(find.text('All done today'), findsNothing);
    });

    testWidgets('streakCounts overrides the controller-wide badge numbers', (
      tester,
    ) async {
      final state = _state(
        definitionCount: 2,
        shortStreakCount: 5,
        longStreakCount: 3,
      );
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          const HabitsSummaryCard(
            visibleHabitIds: {'def-0', 'def-1'},
            streakCounts: (short: 1, long: 0),
          ),
          overrides: [
            habitsControllerProvider.overrideWith(
              () => FakeHabitsController(state),
            ),
          ],
        ),
      );
      await tester.pump();

      // The scoped count renders, never the controller-wide 5/3.
      expect(find.textContaining('1 on a 3-day streak'), findsOneWidget);
      expect(find.textContaining('5'), findsNothing);
    });

    testWidgets('a SCOPED card with nothing in scope renders nothing — '
        'never a "0 / 0 · All done today" achievement', (tester) async {
      final state = _state(definitionCount: 2);
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          const HabitsSummaryCard(visibleHabitIds: <String>{}),
          overrides: [
            habitsControllerProvider.overrideWith(
              () => FakeHabitsController(state),
            ),
          ],
        ),
      );
      await tester.pump();

      expect(find.text('All done today'), findsNothing);
      expect(find.text('0'), findsNothing);
    });

    testWidgets('shows "All done today" once done == total (total > 0)', (
      tester,
    ) async {
      await _pump(
        tester,
        _state(definitionCount: 3, completedCount: 3),
      );

      expect(find.text('All done today'), findsOneWidget);
      // No "to go" caption should leak through.
      expect(find.textContaining('to go'), findsNothing);
    });

    group('layout', () {
      final title = find.text('Habits done today');
      final streak = find.text('1 on a 3-day streak');
      final toGo = find.text('3 to go');
      final state = _state(
        definitionCount: 4,
        completedCount: 1,
        shortStreakCount: 1,
      );

      Future<void> pumpAt(WidgetTester tester, double width) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await _pump(tester, state);
      }

      testWidgets('is titled in the card-title tier of the cards it shares '
          'a page with', (tester) async {
        await pumpAt(tester, 800);

        final tokens = tester.element(title).designTokens;
        final style = tester.widget<Text>(title).style!;
        final cardTitle = tokens.typography.styles.subtitle.subtitle1;
        expect(style.fontSize, cardTitle.fontSize);
        expect(style.fontWeight, cardTitle.fontWeight);
        expect(style.color, tokens.colors.text.highEmphasis);
      });

      testWidgets('a wide card stands the streak on the title line at its '
          'far edge', (tester) async {
        await pumpAt(tester, 800);

        final titleRect = tester.getRect(title);
        final streakRect = tester.getRect(streak);
        final card = tester.getRect(find.byType(HabitsSummaryCard));
        // Beside the title, not under the fraction's caption.
        expect(streakRect.left, greaterThan(titleRect.right));
        expect(streakRect.center.dy, lessThan(tester.getRect(toGo).top));
        expect(titleRect.center.dy, closeTo(streakRect.center.dy, 8));
        // At the far edge of the card's content.
        expect(streakRect.right, greaterThan(card.right - 40));
      });

      testWidgets('a card too narrow for both drops the streak under the '
          'fraction instead of squeezing it', (tester) async {
        await pumpAt(tester, 300);

        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(streak).top,
          greaterThanOrEqualTo(tester.getRect(toGo).bottom),
        );
      });
    });

    group('streak badge', () {
      // Each case asserts exactly which streak label the badge resolves to,
      // covering the long > short > nudge precedence in one place.
      final cases =
          <
            ({
              String name,
              int shortStreakCount,
              int longStreakCount,
              String expected,
              String absent,
            })
          >[
            (
              name: 'long streak takes precedence and reads the 7-day label',
              shortStreakCount: 4,
              longStreakCount: 2,
              expected: '2 on a 7-day streak',
              absent: '4 on a 3-day streak',
            ),
            (
              name: 'falls back to the 3-day label when only short > 0',
              shortStreakCount: 5,
              longStreakCount: 0,
              expected: '5 on a 3-day streak',
              absent: 'Start a streak today',
            ),
            (
              name: 'nudges to start a streak when both counts are zero',
              shortStreakCount: 0,
              longStreakCount: 0,
              expected: 'Start a streak today',
              absent: 'on a',
            ),
          ];

      for (final c in cases) {
        testWidgets(c.name, (tester) async {
          await _pump(
            tester,
            _state(
              definitionCount: 2,
              completedCount: 1,
              shortStreakCount: c.shortStreakCount,
              longStreakCount: c.longStreakCount,
            ),
          );

          expect(find.text(c.expected), findsOneWidget);
          expect(find.textContaining(c.absent), findsNothing);
        });
      }
    });

    group('progress bar', () {
      testWidgets('widthFactor equals done / total', (tester) async {
        // 1 of 4 done -> 0.25.
        await _pump(
          tester,
          _state(definitionCount: 4, completedCount: 1),
        );

        final box = tester.widget<FractionallySizedBox>(
          find.byType(FractionallySizedBox),
        );
        expect(box.widthFactor, 0.25);
      });

      testWidgets('clamps to 1.0 when fully complete', (tester) async {
        await _pump(
          tester,
          _state(definitionCount: 2, completedCount: 2),
        );

        final box = tester.widget<FractionallySizedBox>(
          find.byType(FractionallySizedBox),
        );
        expect(box.widthFactor, 1.0);
      });

      testWidgets('widthFactor is 0 with no habits and does not crash', (
        tester,
      ) async {
        await _pump(tester, _state());

        final box = tester.widget<FractionallySizedBox>(
          find.byType(FractionallySizedBox),
        );
        expect(box.widthFactor, 0.0);
        expect(tester.takeException(), isNull);
      });

      testWidgets('the fill eases to its new width instead of snapping', (
        tester,
      ) async {
        final controller = _ControllableController(
          _state(definitionCount: 4, completedCount: 1),
        );
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            const HabitsSummaryCard(),
            overrides: [
              habitsControllerProvider.overrideWith(() => controller),
            ],
          ),
        );
        await tester.pump();
        double widthFactor() => tester
            .widget<FractionallySizedBox>(find.byType(FractionallySizedBox))
            .widthFactor!;
        expect(widthFactor(), 0.25);

        // Complete every habit → target 1.0.
        controller.emit(_state(definitionCount: 4, completedCount: 4));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        // Part-way through the 500ms ease, still climbing — not snapped.
        expect(widthFactor(), greaterThan(0.25));
        expect(widthFactor(), lessThan(1.0));

        await tester.pump(const Duration(milliseconds: 600));
        expect(widthFactor(), 1.0);
      });
    });

    group('completion animations', () {
      testWidgets('the headline number counts up rather than snapping', (
        tester,
      ) async {
        final controller = _ControllableController(
          _state(definitionCount: 5, completedCount: 2),
        );
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            const HabitsSummaryCard(),
            overrides: [
              habitsControllerProvider.overrideWith(() => controller),
            ],
          ),
        );
        await tester.pump();
        expect(find.text('2'), findsOneWidget);

        controller.emit(_state(definitionCount: 5, completedCount: 5));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 60));
        // Mid-flight the headline has not yet reached the final 5.
        expect(find.text('5'), findsNothing);

        await tester.pump(const Duration(milliseconds: 700));
        expect(find.text('5'), findsOneWidget);
      });

      testWidgets('all-done caption is emphasised as a reward state', (
        tester,
      ) async {
        await _pump(tester, _state(definitionCount: 2, completedCount: 2));
        final caption = tester.widget<Text>(find.text('All done today'));
        // Semibold accent caption distinguishes the finished state.
        expect(caption.style?.fontWeight, FontWeight.w600);
      });

      testWidgets('all-done glow is held back as a late exhale, then fades', (
        tester,
      ) async {
        final flash = find.byKey(const ValueKey('habit-all-done-flash'));
        final controller = _ControllableController(
          _state(definitionCount: 3, completedCount: 2),
        );
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            const HabitsSummaryCard(),
            overrides: [
              habitsControllerProvider.overrideWith(() => controller),
            ],
          ),
        );
        await tester.pump();
        expect(flash, findsNothing);

        // Logging the last habit flips the day to fully complete → flourish,
        // but the glow is delayed ~350ms so it lands after the row's own beat.
        controller.emit(_state(definitionCount: 3, completedCount: 3));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 40));
        expect(flash, findsNothing);

        // Into the delayed window now.
        await tester.pump(const Duration(milliseconds: 450));
        expect(flash, findsOneWidget);

        await tester.pump(const Duration(milliseconds: 1000));
        expect(flash, findsNothing);
      });

      testWidgets('no all-done glow when the engine finished the day', (
        tester,
      ) async {
        final flash = find.byKey(const ValueKey('habit-all-done-flash'));
        final controller = _ControllableController(
          _state(definitionCount: 3, completedCount: 2),
        );
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            const HabitsSummaryCard(),
            // The last habit to complete ('done-2') was auto-completed.
            overrides: [
              habitsControllerProvider.overrideWith(() => controller),
            ],
          ),
        );
        await tester.pump();

        // The last habit to complete ('done-2') was auto-completed — as the
        // persisted state says, whether this device or a synced peer wrote it.
        controller.emit(
          _state(
            definitionCount: 3,
            completedCount: 3,
          ).copyWith(autoCompletedToday: {'done-2': 'Steps · 7412'}),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(flash, findsNothing);
        await tester.pump(const Duration(milliseconds: 1000));
        expect(flash, findsNothing);
      });

      testWidgets('reduced motion: all-done glow still plays (static)', (
        tester,
      ) async {
        final flash = find.byKey(const ValueKey('habit-all-done-flash'));
        final controller = _ControllableController(
          _state(definitionCount: 2, completedCount: 1),
        );
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            const HabitsSummaryCard(),
            mediaQueryData: phoneMediaQueryData.copyWith(
              disableAnimations: true,
            ),
            overrides: [
              habitsControllerProvider.overrideWith(() => controller),
            ],
          ),
        );
        await tester.pump();

        controller.emit(_state(definitionCount: 2, completedCount: 2));
        await tester.pump();
        // The glow still acknowledges the finish (opacity-only) after its delay.
        await tester.pump(const Duration(milliseconds: 500));
        expect(flash, findsOneWidget);
        expect(find.text('All done today'), findsOneWidget);
      });
    });
  });
}
