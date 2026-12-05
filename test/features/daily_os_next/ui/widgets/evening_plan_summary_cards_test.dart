import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/evening_plan_summary_cards.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../test_utils/material_ui_finders.dart';
import '../../../../widget_test_utils.dart';

const _tax = EveningPlanItem(
  id: 'tax',
  title: 'Tax return',
  taskId: 'task-1',
  estimateMinutes: 60,
  startCue: 'After coffee',
  firstStep: 'Open the folder',
);
const _dentist = EveningPlanItem(
  id: 'dentist',
  title: 'Call the dentist',
  estimateMinutes: 30,
);

EveningPlanData _plan({
  List<EveningPlanItem> items = const [_tax, _dentist],
  int? freeMinutes = 240,
}) => EveningPlanData(
  planDate: DateTime(2024, 3, 16),
  freeMinutes: freeMinutes,
  items: items,
);

void main() {
  Future<AppLocalizations> pump(WidgetTester tester, Widget card) async {
    await tester.pumpWidget(makeTestableWidget(Material(child: card)));
    await tester.pump();
    return tester.element(find.byType(Material).last).messages;
  }

  group('the confirm card', () {
    late List<(String, int)> estimates;
    late List<String> removed;
    late List<EveningPlanItem> opened;
    late int saves;

    Future<AppLocalizations> pumpCard(
      WidgetTester tester,
      EveningPlanData plan,
    ) {
      estimates = [];
      removed = [];
      opened = [];
      saves = 0;
      return pump(
        tester,
        EveningPlanConfirmCard(
          plan: plan,
          day: 'Saturday',
          onEstimate: (id, minutes) => estimates.add((id, minutes)),
          onRemove: removed.add,
          onOpenSource: opened.add,
          onSave: () => saves++,
        ),
      );
    }

    testWidgets('reads the whole plan back: the must-do with its start, the '
        'rest, and the total', (tester) async {
      final messages = await pumpCard(tester, _plan());

      expect(
        find.text(messages.dailyOsEveningPlanPageTitle('Saturday')),
        findsOneWidget,
      );
      expect(find.text(messages.dailyOsEveningPlanMustDoLabel), findsOneWidget);
      expect(find.text('Tax return'), findsOneWidget);
      expect(
        find.text(
          messages.dailyOsEveningPlanStartSummary(
            'After coffee',
            'Open the folder',
          ),
        ),
        findsOneWidget,
      );
      expect(find.text('Call the dentist'), findsOneWidget);
      expect(
        find.text(messages.dailyOsEveningPlanBudget('1h 30m', '4h')),
        findsOneWidget,
      );
    });

    testWidgets('an estimate changes in place on its own chip', (tester) async {
      await pumpCard(tester, _plan());
      expect(
        find.byKey(const ValueKey('evening_plan_estimate_15')),
        findsNothing,
      );

      await tester.tap(
        find.byKey(const ValueKey('evening_plan_confirm_estimate_dentist')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('evening_plan_estimate_15')));
      await tester.pump();

      expect(estimates, [('dentist', 15)]);
      // The chips fold away once one is picked.
      expect(
        find.byKey(const ValueKey('evening_plan_estimate_15')),
        findsNothing,
      );
    });

    testWidgets('a further item comes out with one tap; the must-do has no '
        'such button', (tester) async {
      final messages = await pumpCard(tester, _plan());

      expect(
        find.byKey(const ValueKey('evening_plan_confirm_remove_tax')),
        findsNothing,
      );
      await tester.tap(
        findMaterialTooltip(
          messages.dailyOsEveningPlanRemoveItem('Call the dentist'),
        ),
      );

      expect(removed, ['dentist']);
    });

    testWidgets('an item made from a task opens it, and one button saves', (
      tester,
    ) async {
      final messages = await pumpCard(tester, _plan());

      await tester.tap(find.text('Tax return'));
      expect(opened, [_tax]);

      await tester.tap(find.text(messages.dailyOsEveningPlanSave));
      expect(saves, 1);
    });
  });

  group('the plan view', () {
    late List<(String, EveningPlanItemOutcome)> outcomes;
    late int changes;

    Future<AppLocalizations> pumpView(
      WidgetTester tester,
      EveningPlanData plan,
    ) {
      outcomes = [];
      changes = 0;
      return pump(
        tester,
        EveningPlanDayView(
          plan: plan,
          day: 'Saturday',
          onOutcome: (id, outcome) => outcomes.add((id, outcome)),
          onOpenSource: (_) {},
          onChange: () => changes++,
        ),
      );
    }

    Finder outcome(String id, EveningPlanItemOutcome outcome) =>
        find.byKey(ValueKey('evening_plan_outcome_${id}_${outcome.name}'));

    testWidgets('checks an item off, moves it or drops it with one tap', (
      tester,
    ) async {
      await pumpView(tester, _plan());

      await tester.tap(outcome('tax', EveningPlanItemOutcome.done));
      await tester.tap(outcome('dentist', EveningPlanItemOutcome.moved));
      await tester.tap(outcome('dentist', EveningPlanItemOutcome.dropped));

      expect(outcomes, [
        ('tax', EveningPlanItemOutcome.done),
        ('dentist', EveningPlanItemOutcome.moved),
        ('dentist', EveningPlanItemOutcome.dropped),
      ]);
    });

    testWidgets('shows what each item came to, and the chosen outcome taps '
        'back to open', (tester) async {
      await pumpView(
        tester,
        _plan(
          items: [
            _tax.copyWith(outcome: EveningPlanItemOutcome.done),
            _dentist,
          ],
        ),
      );

      expect(
        tester
            .widget<DesignSystemChip>(
              outcome('tax', EveningPlanItemOutcome.done),
            )
            .selected,
        isTrue,
      );
      expect(
        tester
            .widget<DesignSystemChip>(
              outcome('dentist', EveningPlanItemOutcome.done),
            )
            .selected,
        isFalse,
      );

      await tester.tap(outcome('tax', EveningPlanItemOutcome.done));
      expect(outcomes, [('tax', EveningPlanItemOutcome.open)]);
    });

    testWidgets('counts only what still stands toward the total, and leads '
        'back into the plan', (tester) async {
      final messages = await pumpView(
        tester,
        _plan(
          items: [
            _tax,
            _dentist.copyWith(outcome: EveningPlanItemOutcome.dropped),
          ],
        ),
      );

      expect(
        find.text(messages.dailyOsEveningPlanBudget('1h', '4h')),
        findsOneWidget,
      );
      await tester.tap(find.text(messages.dailyOsEveningPlanChangePlan));
      expect(changes, 1);
    });
  });

  testWidgets('the offer to make it a routine is one button', (tester) async {
    var accepted = 0;
    final messages = await pump(
      tester,
      EveningPlanRemindOffer(onAccept: () => accepted++),
    );

    expect(
      find.text(messages.dailyOsEveningPlanRemindOfferTitle),
      findsOneWidget,
    );
    await tester.tap(find.text(messages.dailyOsEveningPlanRemindOfferAction));
    expect(accepted, 1);
  });
}
