import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/tasks/ui/checklists/checklist_sheets.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../test_helper.dart';

void main() {
  Future<void> open(
    WidgetTester tester,
    Future<void> Function(BuildContext context) show,
  ) async {
    await tester.pumpWidget(
      WidgetTestBench(
        child: Builder(
          builder: (context) => TextButton(
            onPressed: () => show(context),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('offers only the given options and answers with the tapped one', (
    tester,
  ) async {
    ChecklistOption? answer;
    await open(tester, (context) async {
      answer = await showChecklistOptions(
        context: context,
        title: 'Pre-launch checks',
        options: {ChecklistOption.rename, ChecklistOption.delete},
      );
    });
    expect(find.text('Pre-launch checks'), findsWidgets);
    expect(find.text('Rename'), findsOneWidget);
    expect(find.text('Reorder items'), findsNothing);
    expect(find.text('Add another checklist'), findsNothing);

    await tester.tap(find.text('Delete checklist'));
    await settle(tester);
    expect(answer, ChecklistOption.delete);
  });

  testWidgets('rename answers with trimmed words and needs some', (
    tester,
  ) async {
    String? name;
    await open(tester, (context) async {
      name = await showChecklistRename(context: context, title: 'Checks');
    });
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      'Checks',
    );

    await tester.enterText(find.byType(TextField), '  ');
    await tester.pump();
    await tester.tap(find.text('Save'), warnIfMissed: false);
    await settle(tester);
    expect(find.byType(TextField), findsOneWidget);

    await tester.enterText(find.byType(TextField), ' Launch ');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(name, 'Launch');
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('reordering reports the whole order after every move', (
    tester,
  ) async {
    final orders = <List<String>>[];
    await open(
      tester,
      (context) => showReorderSheet(
        context: context,
        title: 'Checks',
        entries: const [
          (id: 'a', label: 'Seals'),
          (id: 'b', label: 'Pods'),
          (id: 'c', label: 'Clearance'),
        ],
        onReorder: orders.add,
      ),
    );

    Future<void> move(String label, String action) async {
      // ignore: deprecated_member_use
      tester.binding.pipelineOwner.semanticsOwner!.performAction(
        tester.getSemantics(find.text(label)).id,
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(
          CustomSemanticsAction(label: action),
        ),
      );
      await settle(tester);
    }

    await move('Seals', 'Move down');
    await move('Clearance', 'Move to the start');
    expect(orders, [
      ['b', 'a', 'c'],
      ['c', 'b', 'a'],
    ]);
    expect(
      tester.getTopLeft(find.text('Clearance')).dy,
      lessThan(tester.getTopLeft(find.text('Pods')).dy),
    );
  });
}
