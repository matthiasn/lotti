import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/evening_plan_cards.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../test_utils/material_ui_finders.dart';
import '../../../../widget_test_utils.dart';

const _tax = EveningPlanItem(
  id: 'tax',
  title: 'Tax return',
  estimateMinutes: 60,
);
const _dentist = EveningPlanItem(
  id: 'dentist',
  title: 'Call the dentist',
  estimateMinutes: 30,
);
const _run = EveningPlanItem(
  id: 'goal:run',
  title: 'Run',
  goalId: 'run',
  estimateMinutes: 120,
);
const _report = EveningPlanItem(
  id: 'report',
  title: 'Quarterly report',
  taskId: 'task-9',
  estimateMinutes: 120,
);
const _plants = EveningPlanItem(id: 'plants', title: 'Water the plants');

void main() {
  Future<AppLocalizations> pump(WidgetTester tester, Widget card) async {
    await tester.pumpWidget(makeTestableWidget(Material(child: card)));
    await tester.pump();
    return tester.element(find.byType(Material).last).messages;
  }

  bool selected(WidgetTester tester, Finder chip) =>
      tester.widget<DesignSystemChip>(chip).selected;

  DesignSystemButton button(WidgetTester tester, Key key) =>
      tester.widget<DesignSystemButton>(find.byKey(key));

  testWidgets('an answered card is one line and Change opens it again', (
    tester,
  ) async {
    var changes = 0;
    final messages = await pump(
      tester,
      EveningPlanAnsweredLine(
        label: 'Must-do',
        summary: 'Tax return · 1h',
        onChange: () => changes++,
      ),
    );

    expect(
      find.textContaining('Tax return · 1h', findRichText: true),
      findsOne,
    );
    await tester.tap(find.text(messages.dailyOsEveningPlanChange));
    expect(changes, 1);
  });

  testWidgets('an earlier showing of a card reads answered, without Change', (
    tester,
  ) async {
    final messages = await pump(
      tester,
      const EveningPlanAnsweredLine(label: 'Must-do', summary: 'Tax return'),
    );

    expect(
      find.textContaining('Tax return', findRichText: true),
      findsOne,
    );
    expect(find.text(messages.dailyOsEveningPlanChange), findsNothing);
  });

  testWidgets('a title reads the same with or without a source to open', (
    tester,
  ) async {
    var opened = 0;
    await pump(
      tester,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EveningPlanSourceTitle(title: 'Linked', onOpen: () => opened++),
          const EveningPlanSourceTitle(title: 'Plain'),
        ],
      ),
    );

    TextStyle style(String text) =>
        tester.renderObject<RenderParagraph>(find.text(text)).text.style!;
    expect(style('Linked').fontSize, style('Plain').fontSize);
    expect(style('Linked').fontWeight, style('Plain').fontWeight);
    expect(style('Linked').color, style('Plain').color);
    // One left edge and one row height, so titles line up down a card.
    expect(
      tester.getTopLeft(find.text('Linked')).dx,
      tester.getTopLeft(find.text('Plain')).dx,
    );
    final rows = find.byType(EveningPlanSourceTitle);
    expect(tester.getSize(rows.first).height, tester.getSize(rows.last).height);

    await tester.tap(find.text('Linked'));
    expect(opened, 1);
  });

  group('something else', () {
    testWidgets('takes the typed words as they are, by Enter', (tester) async {
      final answers = <String>[];
      final messages = await pump(
        tester,
        EveningPlanOwnAnswer(onSubmit: answers.add),
      );
      expect(find.byType(TextField), findsNothing);

      await tester.tap(find.text(messages.dailyOsEveningPlanSomethingElse));
      await tester.pump();
      await tester.enterText(find.byType(TextField), '  Water the plants ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(answers, ['Water the plants']);
      // Folded back to the pill, ready for another.
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('takes them by the add button too, and nothing when empty', (
      tester,
    ) async {
      final answers = <String>[];
      final messages = await pump(
        tester,
        EveningPlanOwnAnswer(onSubmit: answers.add),
      );
      await tester.tap(find.text(messages.dailyOsEveningPlanSomethingElse));
      await tester.pump();

      await tester.tap(findMaterialTooltip(messages.dailyOsEveningPlanAdd));
      await tester.pump();
      expect(answers, isEmpty);
      expect(find.byType(TextField), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Read');
      await tester.tap(findMaterialTooltip(messages.dailyOsEveningPlanAdd));
      await tester.pump();
      expect(answers, ['Read']);
    });
  });

  testWidgets('a choice reads its estimate, and what it is only when it was '
      'suggested', (tester) async {
    late BuildContext context;
    await pump(
      tester,
      Builder(
        builder: (inner) {
          context = inner;
          return const SizedBox.shrink();
        },
      ),
    );
    final messages = context.messages;

    expect(eveningPlanChoiceLabel(context, _plants), 'Water the plants');
    expect(eveningPlanChoiceLabel(context, _tax), 'Tax return · 1h');
    expect(eveningPlanChoiceLabel(context, _run), 'Run · 2h');
    expect(
      eveningPlanChoiceLabel(context, _run, suggested: true),
      'Run · 2h · ${messages.dailyOsEveningPlanChipGoal}',
    );
    expect(
      eveningPlanChoiceLabel(context, _report, suggested: true),
      'Quarterly report · 2h · ${messages.dailyOsEveningPlanChipDue}',
    );
  });

  group('leftovers', () {
    final planDate = DateTime(2024, 3, 16);
    late List<(String, EveningCarryOverDecision, DateTime?)> decided;
    late List<String> opened;

    Future<AppLocalizations> pumpCard(
      WidgetTester tester,
      List<EveningCarryOver> carryOvers, {
      VoidCallback? onDone,
    }) {
      decided = [];
      opened = [];
      return pump(
        tester,
        EveningPlanLeftoversCard(
          planDate: planDate,
          carryOvers: carryOvers,
          onDecide: (id, decision, {movedTo}) =>
              decided.add((id, decision, movedTo)),
          onOpenTask: opened.add,
          onDone: onDone,
        ),
      );
    }

    testWidgets('each item is decided by one tap: tomorrow or not at all', (
      tester,
    ) async {
      final messages = await pumpCard(tester, const [
        EveningCarryOver(id: 'a', title: 'Old report', taskId: 'task-1'),
        EveningCarryOver(id: 'b', title: 'Buy stamps'),
      ]);

      final rowA = find.byKey(const ValueKey('evening_plan_leftover_a'));
      final rowB = find.byKey(const ValueKey('evening_plan_leftover_b'));
      await tester.tap(
        find.descendant(
          of: rowA,
          matching: find.text(messages.dailyOsEveningPlanLeftoverTomorrow),
        ),
      );
      await tester.tap(
        find.descendant(
          of: rowB,
          matching: find.text(messages.dailyOsEveningPlanLeftoverDrop),
        ),
      );

      expect(decided, [
        ('a', EveningCarryOverDecision.tomorrow, null),
        ('b', EveningCarryOverDecision.drop, null),
      ]);
      // First answered, the last decision closes the card: no Done button.
      expect(find.text(messages.doneButton), findsNothing);
    });

    testWidgets('moving asks for the day, from the day after the plan day', (
      tester,
    ) async {
      final messages = await pumpCard(tester, const [
        EveningCarryOver(id: 'a', title: 'Old report', taskId: 'task-1'),
      ]);

      await tester.tap(find.text(messages.dailyOsEveningPlanLeftoverMove));
      await tester.pumpAndSettle();
      expect(
        find.text(messages.dailyOsNextShutdownCarryoverPickDate),
        findsOneWidget,
      );
      await tester.tap(find.text(messages.doneButton));
      await tester.pumpAndSettle();

      expect(decided, [
        ('a', EveningCarryOverDecision.move, DateTime(2024, 3, 17)),
      ]);
    });

    testWidgets('another day is offered only where a task can take the '
        'date', (tester) async {
      final messages = await pumpCard(tester, const [
        EveningCarryOver(id: 'a', title: 'Old report', taskId: 'task-1'),
        EveningCarryOver(id: 'b', title: 'Buy stamps'),
      ]);

      Finder moveIn(String id) => find.descendant(
        of: find.byKey(ValueKey('evening_plan_leftover_$id')),
        matching: find.text(messages.dailyOsEveningPlanLeftoverMove),
      );
      expect(moveIn('a'), findsOneWidget);
      expect(moveIn('b'), findsNothing);
      // Tomorrow and Drop stay for both.
      expect(
        find.text(messages.dailyOsEveningPlanLeftoverTomorrow),
        findsNWidgets(2),
      );
      expect(
        find.text(messages.dailyOsEveningPlanLeftoverDrop),
        findsNWidgets(2),
      );
    });

    testWidgets('a decision shows on its chip, a task opens from its title, '
        'and a card opened again has Done', (tester) async {
      var done = 0;
      final messages = await pumpCard(
        tester,
        [
          EveningCarryOver(
            id: 'a',
            title: 'Old report',
            taskId: 'task-1',
            decision: EveningCarryOverDecision.move,
            movedTo: DateTime(2024, 3, 20),
          ),
          const EveningCarryOver(
            id: 'b',
            title: 'Buy stamps',
            decision: EveningCarryOverDecision.drop,
          ),
        ],
        onDone: () => done++,
      );

      final moved = find.widgetWithText(
        DesignSystemChip,
        messages.dailyOsEveningPlanLeftoverMovedTo(DateTime(2024, 3, 20)),
      );
      expect(selected(tester, moved), isTrue);
      final dropped = find.descendant(
        of: find.byKey(const ValueKey('evening_plan_leftover_b')),
        matching: find.widgetWithText(
          DesignSystemChip,
          messages.dailyOsEveningPlanLeftoverDrop,
        ),
      );
      expect(selected(tester, dropped), isTrue);

      await tester.tap(find.text('Old report'));
      expect(opened, ['task-1']);
      await tester.tap(find.text(messages.doneButton));
      expect(done, 1);
    });
  });

  testWidgets('the must-do is one choice among the candidates or own words', (
    tester,
  ) async {
    final chosen = <EveningPlanItem>[];
    final own = <String>[];
    final messages = await pump(
      tester,
      EveningPlanMustDoCard(
        candidates: const [_tax, _run],
        suggestedIds: const {'goal:run'},
        selectedId: 'tax',
        onChoose: chosen.add,
        onOwn: own.add,
      ),
    );

    expect(
      selected(tester, find.byKey(const ValueKey('evening_plan_must_do_tax'))),
      isTrue,
    );
    expect(
      find.text('Run · 2h · ${messages.dailyOsEveningPlanChipGoal}'),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('evening_plan_must_do_goal:run')),
    );
    expect(chosen, [_run]);

    await tester.tap(find.text(messages.dailyOsEveningPlanSomethingElse));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Write the offer');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(own, ['Write the offer']);
  });

  group('the budget meter', () {
    testWidgets('reads planned time against free time', (tester) async {
      final messages = await pump(
        tester,
        const EveningPlanBudgetMeter(plannedMinutes: 90, freeMinutes: 240),
      );

      expect(
        find.text(messages.dailyOsEveningPlanBudget('1h 30m', '4h')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('evening_plan_budget')), findsOneWidget);
      expect(find.byKey(const Key('evening_plan_budget_over')), findsNothing);
    });

    testWidgets('warns by how much the plan is over', (tester) async {
      final messages = await pump(
        tester,
        const EveningPlanBudgetMeter(plannedMinutes: 360, freeMinutes: 240),
      );

      expect(
        find.text(messages.dailyOsEveningPlanBudgetOver('6h', '4h', '2h')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('evening_plan_budget_over')), findsOneWidget);
    });

    testWidgets('reads the total alone while the free time is unknown', (
      tester,
    ) async {
      final messages = await pump(
        tester,
        const EveningPlanBudgetMeter(plannedMinutes: 60, freeMinutes: null),
      );

      expect(
        find.text(messages.dailyOsEveningPlanBudgetNoFree('1h')),
        findsOneWidget,
      );
    });
  });

  group('what else', () {
    late List<List<EveningPlanItem>> done;
    late List<String> own;

    Future<AppLocalizations> pumpCard(
      WidgetTester tester, {
      List<EveningPlanItem> further = const [],
      List<EveningPlanItem> candidates = const [_dentist, _run, _report],
    }) {
      done = [];
      own = [];
      return pump(
        tester,
        EveningPlanFurtherCard(
          plan: EveningPlanData(
            planDate: DateTime(2024, 3, 16),
            freeMinutes: 240,
            items: [_tax, ...further],
          ),
          candidates: candidates,
          suggestedIds: const {'goal:run', 'report'},
          onDone: done.add,
          onOwn: (title) async {
            own.add(title);
            return EveningPlanItem(id: 'own-${own.length}', title: title);
          },
        ),
      );
    }

    Finder chip(String id) => find.byKey(ValueKey('evening_plan_further_$id'));

    testWidgets('the running total starts from the must-do and warns once '
        'the day is over full', (tester) async {
      final messages = await pumpCard(tester);
      expect(
        find.text(messages.dailyOsEveningPlanBudget('1h', '4h')),
        findsOneWidget,
      );

      await tester.tap(chip('dentist'));
      await tester.pump();
      expect(
        find.text(messages.dailyOsEveningPlanBudget('1h 30m', '4h')),
        findsOneWidget,
      );

      await tester.tap(chip('goal:run'));
      await tester.tap(chip('report'));
      await tester.pump();
      expect(
        find.text(
          messages.dailyOsEveningPlanBudgetOver('5h 30m', '4h', '1h 30m'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Done hands back what is ticked, in the order it was ticked', (
      tester,
    ) async {
      final messages = await pumpCard(tester);

      await tester.tap(chip('report'));
      await tester.tap(chip('dentist'));
      await tester.tap(chip('goal:run'));
      await tester.tap(chip('goal:run'));
      await tester.pump();
      await tester.tap(find.text(messages.doneButton));

      expect(done.single, [_report, _dentist]);
    });

    testWidgets('nothing else is an answer too', (tester) async {
      final messages = await pumpCard(tester);

      await tester.tap(find.text(messages.dailyOsEveningPlanFurtherNone));

      expect(done.single, isEmpty);
    });

    testWidgets('three is the most: the rest cannot be ticked until one is '
        'taken off', (tester) async {
      final messages = await pumpCard(
        tester,
        candidates: const [_dentist, _run, _report, _plants],
      );
      await tester.tap(chip('dentist'));
      await tester.tap(chip('goal:run'));
      await tester.tap(chip('report'));
      await tester.pump();

      expect(find.text(messages.dailyOsEveningPlanFurtherLimit(3)), findsOne);
      expect(find.text(messages.dailyOsEveningPlanSomethingElse), findsNothing);
      await tester.tap(chip('plants'), warnIfMissed: false);
      await tester.pump();
      expect(selected(tester, chip('plants')), isFalse);

      await tester.tap(chip('dentist'));
      await tester.pump();
      await tester.tap(chip('plants'));
      await tester.pump();
      expect(selected(tester, chip('plants')), isTrue);
    });

    testWidgets('a card opened again shows its earlier answer ticked', (
      tester,
    ) async {
      await pumpCard(
        tester,
        further: const [_dentist],
        candidates: const [_run],
      );

      expect(selected(tester, chip('dentist')), isTrue);
      expect(selected(tester, chip('goal:run')), isFalse);
    });

    testWidgets('Done waits for own words that are still being added', (
      tester,
    ) async {
      final adding = Completer<EveningPlanItem>();
      final done = <List<EveningPlanItem>>[];
      final messages = await pump(
        tester,
        EveningPlanFurtherCard(
          plan: EveningPlanData(
            planDate: DateTime(2024, 3, 16),
            items: const [_tax],
          ),
          candidates: const [_dentist],
          suggestedIds: const {},
          onDone: done.add,
          onOwn: (_) => adding.future,
        ),
      );
      await tester.tap(find.text(messages.dailyOsEveningPlanSomethingElse));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'Water the plants');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      const doneKey = Key('evening_plan_further_done');
      expect(button(tester, doneKey).onPressed, isNull);

      adding.complete(_plants);
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byKey(doneKey));

      expect(done.single, [_plants]);
    });

    testWidgets('own words become a ticked item', (tester) async {
      final messages = await pumpCard(tester);

      await tester.tap(find.text(messages.dailyOsEveningPlanSomethingElse));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'Water the plants');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      await tester.tap(find.text(messages.doneButton));

      expect(own, ['Water the plants']);
      expect(done.single.single.title, 'Water the plants');
    });
  });

  testWidgets('an estimate is one of four rough sizes', (tester) async {
    final picked = <int>[];
    await pump(
      tester,
      EveningPlanEstimateCard(item: _dentist, onPick: picked.add),
    );

    expect(find.text('Call the dentist'), findsOneWidget);
    for (final label in ['15m', '30m', '1h', '2h']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(
      selected(tester, find.byKey(const ValueKey('evening_plan_estimate_30'))),
      isTrue,
    );

    await tester.tap(find.byKey(const ValueKey('evening_plan_estimate_120')));
    expect(picked, [120]);
  });

  group('the start', () {
    late List<(String, String)> done;

    Future<AppLocalizations> pumpCard(
      WidgetTester tester, {
      EveningPlanItem mustDo = _tax,
    }) {
      done = [];
      return pump(
        tester,
        EveningPlanStartCard(
          mustDo: mustDo,
          cues: const ['After coffee', 'After lunch'],
          onDone: (cue, firstStep) => done.add((cue, firstStep)),
        ),
      );
    }

    const doneKey = Key('evening_plan_start_done');
    const stepKey = Key('evening_plan_first_step');

    testWidgets('needs both a cue and a first step', (tester) async {
      await pumpCard(tester);
      expect(button(tester, doneKey).onPressed, isNull);

      await tester.tap(find.text('After lunch'));
      await tester.pump();
      expect(button(tester, doneKey).onPressed, isNull);

      await tester.enterText(
        find.descendant(
          of: find.byKey(stepKey),
          matching: find.byType(TextField),
        ),
        ' Open the folder ',
      );
      await tester.pump();
      await tester.tap(find.byKey(doneKey));

      expect(done, [('After lunch', 'Open the folder')]);
    });

    testWidgets('a cue in own words becomes the chosen one', (tester) async {
      final messages = await pumpCard(tester);

      await tester.tap(find.text(messages.dailyOsEveningPlanSomethingElse));
      await tester.pump();
      await tester.enterText(
        find.byType(TextField).first,
        'When the kids are out',
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(
        selected(
          tester,
          find.byKey(const ValueKey('evening_plan_cue_When the kids are out')),
        ),
        isTrue,
      );
    });

    testWidgets('opened again it starts from what was answered', (
      tester,
    ) async {
      await pumpCard(
        tester,
        mustDo: _tax.copyWith(
          startCue: 'After coffee',
          firstStep: 'Open the folder',
        ),
      );

      expect(
        selected(
          tester,
          find.byKey(const ValueKey('evening_plan_cue_After coffee')),
        ),
        isTrue,
      );
      expect(find.text('Open the folder'), findsOneWidget);
      await tester.tap(find.byKey(doneKey));
      expect(done, [('After coffee', 'Open the folder')]);
    });
  });
}
