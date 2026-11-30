import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/proposal_row_widgets_part.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/icon_tokens.dart';
import 'package:lotti/features/projects/ui/widgets/next_steps/project_proposal_row.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../widget_test_utils.dart';
import '../../../../agents/test_data/change_set_factories.dart';

void main() {
  const proposedTask = 0;
  const confirmedStatus = 1;
  const rejectedStatus = 2;
  const pendingStatus = 3;
  const untitledTask = 4;
  const unknownTool = 5;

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
      expect(find.text('Task the agent wants to create'), findsOneWidget);
      final sparkle = tester.widget<Icon>(find.byIcon(LottiIcons.aiSpark));
      expect(sparkle.semanticLabel, 'Task the agent wants to create');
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

    for (final (width, lines) in [(900.0, 1), (340.0, 2)]) {
      testWidgets('its source line keeps to $lines line(s) at $width', (
        tester,
      ) async {
        await tester.pumpWidget(subject(row(proposedTask), width: width));

        final text = tester.widget<Text>(
          find.text('Task the agent wants to create'),
        );
        expect(text.maxLines, lines);
        expect(text.overflow, TextOverflow.ellipsis);
      });
    }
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

      expect(find.text('Status'), findsOneWidget);
      final before = tester.getRect(find.text('Active'));
      final arrow = tester.getRect(find.byIcon(LottiIcons.forward));
      final after = tester.getRect(find.text('Monitoring'));
      expect(before.right, lessThanOrEqualTo(arrow.left));
      expect(arrow.right, lessThanOrEqualTo(after.left));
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

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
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
          tester.getBottomLeft(find.text('Task the agent wants to create')).dy,
        ),
      );
    });
  });

  group('swipe', () {
    for (final (index, label, accept, decline) in [
      (proposedTask, 'Pack fish', 'Add task', 'Dismiss'),
      (pendingStatus, statusSentence, 'Apply', 'Keep as is'),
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
        expect(confirmed, 1);
        expect(
          find.text(label),
          findsOneWidget,
          reason: 'The row stays in place and takes its tag.',
        );

        await tester.drag(find.text(label), const Offset(-400, 0));
        await tester.pumpAndSettle();
        expect(rejected, 1);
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
      await tester.pumpWidget(subject(row(confirmedStatus)));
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
