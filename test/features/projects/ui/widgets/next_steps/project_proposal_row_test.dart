import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/proposal_row_widgets_part.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/icon_tokens.dart';
import 'package:lotti/features/projects/ui/widgets/next_steps/project_proposal_row.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../test_utils/screenshot_harness.dart' show loadAppFonts;
import '../../../../../widget_test_utils.dart';
import '../../../../agents/test_data/change_set_factories.dart';

void main() {
  // These tests compare positions that depend on text width: pin the bundled
  // fonts so they read the same whichever suite ran first (test/README.md,
  // "Committed per-feature harnesses").
  setUpAll(loadAppFonts);
  const proposedTask = 0;
  const confirmedStatus = 1;
  const rejectedStatus = 2;
  const pendingStatus = 3;
  const untitledTask = 4;
  const describedTask = 5;
  const decidedTask = 6;
  const unknownTool = 7;

  final changeSet = makeTestChangeSet(
    id: 'set-1',
    taskId: 'project-1',
    items: const [
      ChangeItem(
        toolName: 'create_task',
        args: {'title': 'Pack fish'},
        humanSummary: 'Create task',
      ),
      ChangeItem(
        toolName: 'update_project_status',
        args: {'status': 'monitoring'},
        humanSummary: 'Set status',
        status: ChangeItemStatus.confirmed,
      ),
      ChangeItem(
        toolName: 'update_project_status',
        args: {'status': 'on_hold'},
        humanSummary: 'Set status',
        status: ChangeItemStatus.rejected,
      ),
      ChangeItem(
        toolName: 'update_project_status',
        args: {'status': 'monitoring', 'reason': 'Nothing after the demo.'},
        humanSummary: 'Set status',
      ),
      ChangeItem(
        toolName: 'create_task',
        args: {},
        humanSummary: 'Create task',
      ),
      ChangeItem(
        toolName: 'create_task',
        args: {'title': 'Book a slot', 'description': 'Before the roll call.'},
        humanSummary: 'Create task',
      ),
      ChangeItem(
        toolName: 'create_task',
        args: {'title': 'Already added'},
        humanSummary: 'Create task',
        status: ChangeItemStatus.confirmed,
      ),
      ChangeItem(
        toolName: 'rename_project',
        args: {'title': 'Waddle II'},
        humanSummary: 'Rename the project to Waddle II',
      ),
    ],
  );
  const statusSentence = 'Update project status to Monitoring';

  ProjectProposalRow row(
    int itemIndex, {
    bool busy = false,
    bool enabled = true,
    bool canUndo = false,
    String? currentStatusLabel,
    Future<void> Function()? onConfirm,
    Future<void> Function()? onReject,
    VoidCallback? onUndo,
  }) => ProjectProposalRow(
    changeSet: changeSet,
    itemIndex: itemIndex,
    busy: busy,
    enabled: enabled,
    canUndo: canUndo,
    currentStatusLabel: currentStatusLabel,
    onConfirm: onConfirm ?? () async {},
    onReject: onReject ?? () async {},
    onUndo: onUndo,
  );

  Widget subject(ProjectProposalRow row, {double width = 340}) =>
      makeTestableWidget2(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: width, child: row),
        ),
        mediaQueryData: const MediaQueryData(size: Size(1000, 600)),
      );

  DesignSystemButton button(WidgetTester tester, String label) =>
      tester.widget<DesignSystemButton>(
        find.widgetWithText(DesignSystemButton, label),
      );

  group('proposesTask', () {
    test('a task to create joins Up next; a status change does not', () {
      expect(
        ProjectProposalRow.proposesTask(changeSet.items[proposedTask]),
        isTrue,
      );
      expect(
        ProjectProposalRow.proposesTask(changeSet.items[pendingStatus]),
        isFalse,
      );
    });
  });

  group('a proposed task', () {
    testWidgets('reads like a step and decides with Add task and Dismiss', (
      tester,
    ) async {
      var confirmed = 0;
      var rejected = 0;
      await tester.pumpWidget(
        subject(
          row(
            proposedTask,
            onConfirm: () async => confirmed++,
            onReject: () async => rejected++,
          ),
        ),
      );

      expect(find.text('Pack fish'), findsOneWidget);
      expect(
        find.textContaining('Task the agent wants to create'),
        findsOneWidget,
      );
      expect(
        find.byIcon(LottiIcons.aiSpark),
        findsNothing,
        reason: 'An AI mark inside the AI card says nothing; words do.',
      );
      expect(find.text('Apply'), findsNothing);

      await tester.tap(find.text('Add task'));
      await tester.tap(find.text('Dismiss'));
      expect(confirmed, 1);
      expect(rejected, 1);
    });

    testWidgets('without a title it falls back to the sentence', (
      tester,
    ) async {
      await tester.pumpWidget(subject(row(untitledTask)));

      expect(find.text('Create task: ?'), findsOneWidget);
    });

    for (final width in [900.0, 340.0]) {
      testWidgets('its reason line keeps to two lines at $width', (
        tester,
      ) async {
        await tester.pumpWidget(subject(row(proposedTask), width: width));

        final text = tester.widget<Text>(
          find.textContaining('Task the agent wants to create'),
        );
        expect(text.maxLines, 2);
        expect(text.overflow, TextOverflow.ellipsis);
      });
    }

    testWidgets("the agent's description is the reason line", (tester) async {
      await tester.pumpWidget(subject(row(describedTask)));

      final line = find.textContaining('Before the roll call.');
      expect(
        tester.widget<Text>(line).textSpan!.toPlainText(),
        'Proposed · Before the roll call.',
        reason: 'The provenance leads the reason, in words.',
      );
      expect(
        find.textContaining('Task the agent wants to create'),
        findsNothing,
      );
    });

    for (final (priority, label) in [
      ('CRITICAL', 'Urgent'),
      (null, 'Medium'),
    ]) {
      testWidgets("its priority leads like a step's: $label", (tester) async {
        final set = makeTestChangeSet(
          id: 'set-priority',
          taskId: 'project-1',
          items: [
            ChangeItem(
              toolName: 'create_task',
              args: {'title': 'Pack fish', 'priority': ?priority},
              humanSummary: 'Create task',
            ),
          ],
        );
        await tester.pumpWidget(
          subject(
            ProjectProposalRow(
              changeSet: set,
              itemIndex: 0,
              busy: false,
              onConfirm: () async {},
              onReject: () async {},
            ),
          ),
        );

        final glyph = find.byWidgetPredicate(
          (widget) => widget is Semantics && widget.properties.label == label,
        );
        expect(glyph, findsOneWidget);
        expect(
          tester.getRect(glyph).right,
          lessThan(tester.getRect(find.text('Pack fish')).left),
        );
      });
    }

    testWidgets('an unknown priority leaves the glyph column empty', (
      tester,
    ) async {
      final set = makeTestChangeSet(
        id: 'set-odd',
        taskId: 'project-1',
        items: const [
          ChangeItem(
            toolName: 'create_task',
            args: {'title': 'Pack fish', 'priority': 'WHENEVER'},
            humanSummary: 'Create task',
          ),
        ],
      );
      await tester.pumpWidget(
        subject(
          ProjectProposalRow(
            changeSet: set,
            itemIndex: 0,
            busy: false,
            onConfirm: () async {},
            onReject: () async {},
          ),
        ),
      );

      for (final label in ['Urgent', 'High', 'Medium', 'Low']) {
        expect(
          find.byWidgetPredicate(
            (widget) => widget is Semantics && widget.properties.label == label,
          ),
          findsNothing,
        );
      }
    });

    testWidgets('on a wide row the words keep the prose measure', (
      tester,
    ) async {
      await tester.pumpWidget(subject(row(describedTask), width: 1200));

      final line = tester.getRect(find.textContaining('Before the roll call.'));
      final title = tester.getRect(find.text('Book a slot'));
      expect(line.right - title.left, lessThanOrEqualTo(kProseMeasureWidth));
      expect(
        tester.getTopLeft(find.text('Add task')).dx,
        greaterThan(title.left + kProseMeasureWidth),
        reason: 'The actions take the rest of the row beside the words.',
      );
    });

    testWidgets("on a narrow row the actions hang off the title's edge", (
      tester,
    ) async {
      await tester.pumpWidget(subject(row(proposedTask)));

      expect(
        tester.getTopLeft(find.byType(Wrap)).dx,
        tester.getTopLeft(find.text('Pack fish')).dx,
      );
    });
  });

  group('a change to the project', () {
    testWidgets('a status change reads before → after and decides with '
        'Apply and Keep as is', (tester) async {
      var confirmed = 0;
      var rejected = 0;
      await tester.pumpWidget(
        subject(
          row(
            pendingStatus,
            currentStatusLabel: 'Active',
            onConfirm: () async => confirmed++,
            onReject: () async => rejected++,
          ),
          width: 900,
        ),
      );

      // One run of text, so the words share a baseline; the arrow sits
      // between the before and the after.
      final line = find.textContaining('Monitoring');
      expect(line, findsOneWidget);
      final plain = tester.widget<Text>(line).textSpan!.toPlainText();
      // Field label, then before, the arrow, after (U+FFFC marks a widget
      // span: the gap and the arrow).
      expect(plain, 'Status\uFFFCActive\uFFFCMonitoring');
      expect(
        find.byIcon(LottiIcons.close),
        findsNothing,
        reason: 'Keep as is throws nothing away, so it wears no ✕.',
      );
      expect(
        find.descendant(of: line, matching: find.byIcon(LottiIcons.forward)),
        findsOneWidget,
      );
      expect(
        button(tester, 'Apply').variant,
        DesignSystemButtonVariant.primary,
        reason: 'Changing the project is the one primary on the card.',
      );
      expect(find.text('Nothing after the demo.'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.excludeSemantics &&
              widget.properties.label == statusSentence,
        ),
        findsOneWidget,
        reason: 'A screen reader hears the sentence, not the arrow.',
      );

      await tester.tap(find.text('Apply'));
      await tester.tap(find.text('Keep as is'));
      expect(confirmed, 1);
      expect(rejected, 1);
    });

    testWidgets("the target status's glyph leads, on the steps' text edge", (
      tester,
    ) async {
      await tester.pumpWidget(
        subject(row(pendingStatus, currentStatusLabel: 'Active')),
      );

      final glyph = tester.getRect(find.byIcon(LottiIcons.visible));
      final line = tester.getRect(find.textContaining('Monitoring'));
      expect(glyph.right, lessThan(line.left));
      expect(
        tester.getTopLeft(find.text('Apply')).dy,
        greaterThan(line.bottom),
        reason: 'On a narrow row the actions hang under the text.',
      );
      final after =
          tester.widget<Text>(find.textContaining('Monitoring')).textSpan!
              as TextSpan;
      final monitoring = after.children!.whereType<TextSpan>().last;
      expect(monitoring.text, 'Monitoring');
      expect(monitoring.style?.fontWeight, FontWeight.w600);
    });

    testWidgets('a change with no status of its own wears the generic glyph', (
      tester,
    ) async {
      await tester.pumpWidget(subject(row(unknownTool)));

      expect(find.byIcon(LottiIcons.factCheck), findsOneWidget);
    });

    testWidgets('without the current status a status change reads its '
        'sentence', (tester) async {
      await tester.pumpWidget(subject(row(pendingStatus)));

      expect(find.text(statusSentence), findsOneWidget);
      expect(find.byIcon(LottiIcons.forward), findsNothing);
    });

    testWidgets('an unknown tool falls back to the persisted summary', (
      tester,
    ) async {
      await tester.pumpWidget(
        subject(row(unknownTool, currentStatusLabel: 'Active')),
      );

      expect(find.text('Rename the project to Waddle II'), findsOneWidget);
      expect(find.text('Apply'), findsOneWidget);
    });
  });

  group('state', () {
    testWidgets('a disabled row keeps its actions visible and inert', (
      tester,
    ) async {
      var decided = 0;
      await tester.pumpWidget(
        subject(
          row(
            pendingStatus,
            enabled: false,
            onConfirm: () async => decided++,
            onReject: () async => decided++,
          ),
        ),
      );

      expect(button(tester, 'Apply').onPressed, isNull);
      await tester.tap(find.text('Keep as is'));
      expect(decided, 0);
    });

    testWidgets('a busy row shows a spinner instead of its actions', (
      tester,
    ) async {
      await tester.pumpWidget(subject(row(proposedTask, busy: true)));

      expect(find.byType(DesignSystemSpinner), findsOneWidget);
      expect(find.text('Add task'), findsNothing);
      expect(find.text('Dismiss'), findsNothing);
    });

    testWidgets('a decided row keeps its place with the resolved tag', (
      tester,
    ) async {
      await tester.pumpWidget(subject(row(confirmedStatus)));
      expect(find.text(statusSentence), findsOneWidget);
      expect(find.byType(ResolvedTag), findsOneWidget);
      expect(find.text('Confirmed'), findsOneWidget);
      expect(find.text('Apply'), findsNothing);
      expect(find.text('Undo'), findsNothing);

      await tester.pumpWidget(subject(row(rejectedStatus)));
      expect(find.text('Dismissed'), findsOneWidget);
      expect(find.text('Keep as is'), findsNothing);
    });

    testWidgets('a decided row offers Undo while it can, inert when '
        'disabled', (tester) async {
      var undone = 0;
      await tester.pumpWidget(
        subject(row(confirmedStatus, canUndo: true, onUndo: () => undone++)),
      );
      await tester.tap(find.text('Undo'));
      expect(undone, 1);

      await tester.pumpWidget(
        subject(
          row(
            confirmedStatus,
            canUndo: true,
            enabled: false,
            onUndo: () => undone++,
          ),
        ),
      );
      await tester.tap(find.text('Undo'));
      expect(undone, 1);
    });
  });

  group('layout', () {
    testWidgets('the actions sit beside the text only when wide', (
      tester,
    ) async {
      await tester.pumpWidget(subject(row(proposedTask)));
      expect(
        tester.getTopLeft(find.text('Add task')).dy,
        greaterThan(tester.getBottomLeft(find.text('Pack fish')).dy),
        reason: 'On a phone the actions stack under the text.',
      );

      await tester.pumpWidget(subject(row(proposedTask), width: 900));
      expect(
        tester.getTopLeft(find.text('Add task')).dx,
        greaterThan(tester.getTopRight(find.text('Pack fish')).dx),
      );
      expect(
        tester.getTopLeft(find.text('Add task')).dy,
        lessThan(
          tester
              .getBottomLeft(
                find.textContaining('Task the agent wants to create'),
              )
              .dy,
        ),
      );
    });
  });

  group('swipe', () {
    testWidgets('a project change does not swipe either way', (
      tester,
    ) async {
      await tester.pumpWidget(subject(row(pendingStatus)));

      expect(
        find.byType(Dismissible),
        findsNothing,
        reason: 'Changing the project, or keeping it, takes a deliberate tap.',
      );
    });

    for (final (index, label, accept, decline) in [
      (proposedTask, 'Pack fish', 'Add task', 'Dismiss'),
    ]) {
      testWidgets('right accepts and left declines: $label', (tester) async {
        var confirmed = 0;
        var rejected = 0;
        await tester.pumpWidget(
          subject(
            row(
              index,
              onConfirm: () async => confirmed++,
              onReject: () async => rejected++,
            ),
          ),
        );

        await tester.drag(find.text(label), const Offset(400, 0));
        await tester.pumpAndSettle();
        expect((confirmed, rejected), (1, 0), reason: 'Right only accepts.');

        // The parent marks it confirmed: the row stays in place and takes
        // its tag instead of its actions.
        final items = [...changeSet.items];
        items[index] = items[index].copyWith(
          status: ChangeItemStatus.confirmed,
        );
        await tester.pumpWidget(
          subject(
            ProjectProposalRow(
              changeSet: changeSet.copyWith(items: items),
              itemIndex: index,
              busy: false,
              onConfirm: () async {},
              onReject: () async {},
            ),
          ),
        );
        expect(find.text(label), findsOneWidget);
        expect(find.text('Confirmed'), findsOneWidget);
        expect(find.text(accept), findsNothing);

        // A fresh pending row declines to the left.
        await tester.pumpWidget(
          subject(
            row(
              index,
              onConfirm: () async => confirmed++,
              onReject: () async => rejected++,
            ),
          ),
        );
        await tester.drag(find.text(label), const Offset(-400, 0));
        await tester.pumpAndSettle();
        expect((confirmed, rejected), (1, 1), reason: 'Left only declines.');
      });

      testWidgets('the drag names what letting go will do: $label', (
        tester,
      ) async {
        await tester.pumpWidget(subject(row(index)));

        final gesture = await tester.startGesture(
          tester.getCenter(find.text(label)),
        );
        await gesture.moveBy(const Offset(80, 0));
        await tester.pump();
        expect(find.text(accept), findsNWidgets(2));

        await gesture.moveBy(const Offset(-200, 0));
        await tester.pump();
        expect(find.text(decline), findsNWidgets(2));

        await gesture.up();
        await tester.pumpAndSettle();
      });
    }

    testWidgets('a decided, busy or disabled row does not swipe', (
      tester,
    ) async {
      // A decided task: enabled, not busy and a kind that swipes, so only
      // the decided guard keeps it still.
      await tester.pumpWidget(subject(row(decidedTask)));
      expect(find.text('Already added'), findsOneWidget);
      expect(find.byType(Dismissible), findsNothing);

      await tester.pumpWidget(subject(row(proposedTask, busy: true)));
      expect(
        find.byType(Dismissible),
        findsNothing,
        reason: 'A decision already in flight must not be repeated by a drag.',
      );

      await tester.pumpWidget(subject(row(proposedTask, enabled: false)));
      expect(find.byType(Dismissible), findsNothing);
    });
  });
}
