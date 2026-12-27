import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/diff_row.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/themes/theme_text_styles.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

const _category = DayAgentCategory(
  id: 'cat-work',
  name: 'Work',
  colorHex: '3366CC',
);

final _change = PlanDiffChange(
  id: 'diff_0',
  kind: PlanDiffChangeKind.added,
  title: 'Gym session',
  category: _category,
  reason: 'User requested a gym session.',
  toStart: DateTime(2026, 5, 25, 20),
  toEnd: DateTime(2026, 5, 25, 21, 45),
);

Widget _wrap(Widget child, {bool use24Hour = false}) => makeTestableWidget2(
  Material(child: child),
  mediaQueryData: MediaQueryData(
    size: const Size(420, 500),
    alwaysUse24HourFormat: use24Hour,
  ),
);

/// Build a [DiffRow] for each [PlanDiffChangeKind] and return the element.
Future<BuildContext> _pumpKind(
  WidgetTester tester,
  PlanDiffChangeKind kind, {
  DateTime? fromStart,
  DateTime? fromEnd,
  DateTime? toStart,
  DateTime? toEnd,
  bool use24Hour = false,
}) async {
  final change = PlanDiffChange(
    id: 'diff_kind',
    kind: kind,
    title: 'Task title',
    category: _category,
    reason: 'Some reason.',
    fromStart: fromStart,
    fromEnd: fromEnd,
    toStart: toStart,
    toEnd: toEnd,
  );
  await tester.pumpWidget(
    _wrap(
      DiffRow(
        change: change,
        decision: PlanDiffChangeDecision.pending,
        onAccept: () {},
        onReject: () {},
      ),
      use24Hour: use24Hour,
    ),
  );
  await tester.pump();
  return tester.element(find.byType(DiffRow));
}

void main() {
  group('DiffRow', () {
    testWidgets('an accepted change offers its undo in full ink, not while it '
        'is being saved', (tester) async {
      var undone = 0;
      Future<void> pump({bool resolving = false}) => tester.pumpWidget(
        _wrap(
          DiffRow(
            change: _change,
            decision: PlanDiffChangeDecision.accepted,
            resolving: resolving,
            onAccept: () {},
            onReject: () {},
            onUndo: () => undone++,
          ),
        ),
      );
      await pump();
      final undo = find.text(
        tester.element(find.byType(DiffRow)).messages.designSystemUndoLabel,
      );
      expect(
        find.ancestor(of: undo, matching: find.byType(Opacity)),
        findsNothing,
      );
      await tester.tap(undo);
      expect(undone, 1);

      await pump(resolving: true);
      await tester.tap(undo, warnIfMissed: false);
      expect(undone, 1);
    });

    testWidgets('a time that lasts until the day ends shows only its start', (
      tester,
    ) async {
      final context = await _pumpKind(
        tester,
        PlanDiffChangeKind.added,
        toStart: DateTime(2026, 5, 25, 18),
        toEnd: DateTime(2026, 5, 25, 23, 59),
      );
      expect(
        find.text(context.messages.dailyOsPlanChangeFrom('6:00 PM')),
        findsOneWidget,
      );
    });

    testWidgets('a host names the verdicts and offers the category to change '
        'while the change waits; an empty reason shows no line', (
      tester,
    ) async {
      var categoryTaps = 0;
      Widget row(PlanDiffChangeDecision decision) => _wrap(
        DiffRow(
          change: const PlanDiffChange(
            id: 'task_0',
            kind: PlanDiffChangeKind.newTask,
            title: 'Ask Legal',
            category: _category,
            reason: '',
          ),
          decision: decision,
          onAccept: () {},
          onReject: () {},
          acceptLabel: 'Create task',
          rejectLabel: 'Skip',
          onCategoryTap: () => categoryTaps++,
        ),
      );
      await tester.pumpWidget(row(PlanDiffChangeDecision.pending));
      await tester.pump();

      expect(find.text('Create task'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('Accept'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(DiffRow),
          matching: find.byWidgetPredicate(
            (w) => w is Text && (w.data?.isEmpty ?? false),
          ),
        ),
        findsNothing,
      );
      await tester.tap(find.text('Work'));
      expect(categoryTaps, 1);
      expect(find.byIcon(LottiIcons.chevronDown), findsOneWidget);

      await tester.pumpWidget(row(PlanDiffChangeDecision.rejected));
      await tester.pump();
      expect(find.byIcon(LottiIcons.chevronDown), findsNothing);
      await tester.tap(find.text('Work'), warnIfMissed: false);
      expect(categoryTaps, 1);
    });

    testWidgets('shows per-change accept and reject actions', (tester) async {
      var accepted = 0;
      var rejected = 0;
      await tester.pumpWidget(
        _wrap(
          DiffRow(
            change: _change,
            decision: PlanDiffChangeDecision.pending,
            onAccept: () => accepted++,
            onReject: () => rejected++,
          ),
        ),
      );
      await tester.pump();

      final context = tester.element(find.byType(DiffRow));
      final messages = context.messages;
      expect(find.text(messages.dailyOsNextRefineAccept), findsOneWidget);
      expect(find.text(messages.changeSetSwipeReject), findsOneWidget);

      await tester.tap(find.text(messages.dailyOsNextRefineAccept));
      await tester.tap(find.text(messages.changeSetSwipeReject));

      expect(accepted, 1);
      expect(rejected, 1);
    });

    testWidgets("reads on the task cards' tiers: a subtitle2 title, times "
        'with badge figures, design-system buttons', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DiffRow(
            change: _change,
            decision: PlanDiffChangeDecision.pending,
            onAccept: () {},
            onReject: () {},
          ),
        ),
      );
      await tester.pump();

      final tokens = tester.element(find.byType(DiffRow)).designTokens;
      final title = tester.widget<Text>(find.text('Gym session'));
      expect(
        title.style?.fontSize,
        tokens.typography.styles.subtitle.subtitle2.fontSize,
      );
      expect(
        title.style?.fontWeight,
        tokens.typography.styles.subtitle.subtitle2.fontWeight,
      );
      final times = tester
          .widgetList<Text>(
            find.byWidgetPredicate(
              (w) => w is Text && (w.data?.contains(':') ?? false),
            ),
          )
          .toList();
      expect(times, isNotEmpty);
      for (final time in times) {
        expect(time.style?.fontFeatures, numericBadgeFontFeatures);
      }
      expect(find.byType(DesignSystemButton), findsNWidgets(2));
    });

    testWidgets('collapses accepted rows into a confirmation pill', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          DiffRow(
            change: _change,
            decision: PlanDiffChangeDecision.accepted,
            onAccept: () {},
            onReject: () {},
          ),
        ),
      );
      await tester.pump();

      final context = tester.element(find.byType(DiffRow));
      final messages = context.messages;
      expect(find.text(messages.changeSetItemConfirmed), findsOneWidget);
      expect(find.text(messages.dailyOsNextRefineAccept), findsNothing);
      expect(find.text(messages.changeSetSwipeReject), findsNothing);
    });

    testWidgets('long category stays bounded by the production header row', (
      tester,
    ) async {
      const categoryName =
          'A category name that is much wider than a compact phone card';
      const change = PlanDiffChange(
        id: 'diff_long_category',
        kind: PlanDiffChangeKind.added,
        title: 'Task title',
        category: DayAgentCategory(
          id: 'cat-long',
          name: categoryName,
          colorHex: '3366CC',
        ),
        reason: 'Some reason.',
      );

      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 280,
            child: DiffRow(
              change: change,
              decision: PlanDiffChangeDecision.pending,
              onAccept: () {},
              onReject: () {},
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text(categoryName), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    group('badge label per diff kind', () {
      // Covers _overlineFor branches for all three kinds
      for (final kind in PlanDiffChangeKind.values) {
        testWidgets('shows correct badge overline for $kind', (tester) async {
          final context = await _pumpKind(tester, kind);
          final messages = context.messages;
          final expected = switch (kind) {
            PlanDiffChangeKind.moved => messages.dailyOsNextRefineDiffMoved,
            PlanDiffChangeKind.added => messages.dailyOsNextRefineDiffAdded,
            PlanDiffChangeKind.dropped => messages.dailyOsNextRefineDiffDropped,
            PlanDiffChangeKind.newTask => messages.dailyOsNextRefineDiffNewTask,
          };
          expect(find.text(expected), findsOneWidget);
        });
      }
    });

    group('badge icon per diff kind', () {
      // Covers _iconFor branches for all three kinds
      for (final kind in PlanDiffChangeKind.values) {
        testWidgets('shows correct icon for $kind', (tester) async {
          await _pumpKind(tester, kind);
          final expectedIcon = switch (kind) {
            PlanDiffChangeKind.moved => LottiIcons.sort,
            PlanDiffChangeKind.added => LottiIcons.add,
            PlanDiffChangeKind.dropped => LottiIcons.close,
            PlanDiffChangeKind.newTask => LottiIcons.addTask,
          };
          expect(
            find.byWidgetPredicate(
              (w) => w is Icon && w.icon == expectedIcon && w.size == 12,
            ),
            findsWidgets,
          );
        });
      }
    });

    testWidgets('shows rejected decision pill when decision is rejected', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          DiffRow(
            change: _change,
            decision: PlanDiffChangeDecision.rejected,
            onAccept: () {},
            onReject: () {},
          ),
        ),
      );
      await tester.pump();

      final context = tester.element(find.byType(DiffRow));
      final messages = context.messages;
      expect(find.text(messages.changeSetItemRejected), findsOneWidget);
      expect(find.text(messages.dailyOsNextRefineAccept), findsNothing);
      expect(find.text(messages.changeSetSwipeReject), findsNothing);
    });

    testWidgets(
      'shows CircularProgressIndicator when resolving=true (no action buttons)',
      (tester) async {
        await tester.pumpWidget(
          _wrap(
            DiffRow(
              change: _change,
              decision: PlanDiffChangeDecision.pending,
              onAccept: () {},
              onReject: () {},
              resolving: true,
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        final context = tester.element(find.byType(DiffRow));
        final messages = context.messages;
        expect(find.text(messages.dailyOsNextRefineAccept), findsNothing);
        expect(find.text(messages.changeSetSwipeReject), findsNothing);
      },
    );

    group('_TimeChipsRow', () {
      testWidgets(
        'shows from-chip with strikethrough and arrow when both from and to are set',
        (tester) async {
          // from + to times — moved kind shows the arrow + both chips
          final context = await _pumpKind(
            tester,
            PlanDiffChangeKind.moved,
            fromStart: DateTime(2026, 5, 25, 9),
            fromEnd: DateTime(2026, 5, 25, 10),
            toStart: DateTime(2026, 5, 25, 14),
            toEnd: DateTime(2026, 5, 25, 15),
          );
          // Both chips carry the shared Daily OS range format, so a diff row
          // and the timeline block it describes can never disagree.
          expect(
            find.text(
              formatClockRange(
                context,
                DateTime(2026, 5, 25, 9),
                DateTime(2026, 5, 25, 10),
              ),
            ),
            findsOneWidget,
          );
          expect(
            find.text(
              formatClockRange(
                context,
                DateTime(2026, 5, 25, 14),
                DateTime(2026, 5, 25, 15),
              ),
            ),
            findsOneWidget,
          );
          // Arrow icon
          expect(
            find.byWidgetPredicate(
              (w) => w is Icon && w.icon == LottiIcons.forward && w.size == 12,
            ),
            findsOneWidget,
          );
        },
      );

      testWidgets(
        'shows only to-chip when no from times, uses interactive accent for added kind',
        (tester) async {
          // added kind, only toStart/toEnd — no from chip, no arrow
          await _pumpKind(
            tester,
            PlanDiffChangeKind.added,
            toStart: DateTime(2026, 5, 25, 14),
            toEnd: DateTime(2026, 5, 25, 15),
          );
          final context = tester.element(find.byType(DiffRow));
          expect(
            find.text(
              formatClockRange(
                context,
                DateTime(2026, 5, 25, 14),
                DateTime(2026, 5, 25, 15),
              ),
            ),
            findsOneWidget,
          );
          expect(
            find.byWidgetPredicate(
              (w) => w is Icon && w.icon == LottiIcons.forward,
            ),
            findsNothing,
          );
        },
      );

      testWidgets(
        'formats time with minutes when not on the hour (HH:MM format)',
        (tester) async {
          // 9:30am – 10:45am to exercise the non-zero-minute branch
          final context = await _pumpKind(
            tester,
            PlanDiffChangeKind.added,
            toStart: DateTime(2026, 5, 25, 9, 30),
            toEnd: DateTime(2026, 5, 25, 10, 45),
          );
          expect(
            find.text(
              formatClockRange(
                context,
                DateTime(2026, 5, 25, 9, 30),
                DateTime(2026, 5, 25, 10, 45),
              ),
            ),
            findsOneWidget,
          );
        },
      );

      testWidgets('a 12-hour device gets AM/PM chips', (tester) async {
        await _pumpKind(
          tester,
          PlanDiffChangeKind.added,
          toStart: DateTime(2026, 5, 25, 14, 30),
          toEnd: DateTime(2026, 5, 25, 16, 5),
          // Stated even though it is the default: the device clock is the
          // variable under test, so its value belongs in the test body.
          // ignore: avoid_redundant_argument_values
          use24Hour: false,
        );

        // One period for a range within it, written once at the end.
        expect(find.text('2:30–4:05 PM'), findsOneWidget);
      });

      testWidgets('a 24-hour device gets 24-hour chips', (tester) async {
        await _pumpKind(
          tester,
          PlanDiffChangeKind.added,
          toStart: DateTime(2026, 5, 25, 14, 30),
          toEnd: DateTime(2026, 5, 25, 16, 5),
          use24Hour: true,
        );

        // The bug: these chips built their own 12-hour label with a localized
        // meridiem, so they stayed "2:30p" on a 24-hour device — and disagreed
        // with the timeline block behind them, which was pinned to 24-hour.
        expect(find.text('14:30–16:05'), findsOneWidget);
        expect(find.textContaining('PM'), findsNothing);
      });

      testWidgets(
        'formats PM times correctly (noon boundary and after)',
        (tester) async {
          // 12:00pm (noon — h12 == 12 because 12 % 12 == 0) to 1:15pm
          final context = await _pumpKind(
            tester,
            PlanDiffChangeKind.added,
            toStart: DateTime(2026, 5, 25, 12),
            toEnd: DateTime(2026, 5, 25, 13, 15),
          );
          expect(
            find.text(
              formatClockRange(
                context,
                DateTime(2026, 5, 25, 12),
                DateTime(2026, 5, 25, 13, 15),
              ),
            ),
            findsOneWidget,
          );
        },
      );

      testWidgets(
        'shows from-only strikethrough chip without to-chip when toStart is null',
        (tester) async {
          // dropped change: fromStart + fromEnd set, toStart/toEnd null
          final context = await _pumpKind(
            tester,
            PlanDiffChangeKind.dropped,
            fromStart: DateTime(2026, 5, 25, 10),
            fromEnd: DateTime(2026, 5, 25, 11),
          );
          expect(
            find.text(
              formatClockRange(
                context,
                DateTime(2026, 5, 25, 10),
                DateTime(2026, 5, 25, 11),
              ),
            ),
            findsOneWidget,
          );
          // No arrow icon since toStart is null
          expect(
            find.byWidgetPredicate(
              (w) => w is Icon && w.icon == LottiIcons.forward,
            ),
            findsNothing,
          );
        },
      );
    });
  });
}
