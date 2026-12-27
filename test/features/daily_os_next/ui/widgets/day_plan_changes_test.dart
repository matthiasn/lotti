import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_service.dart'
    show DayAgentCaptureException;
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_plan_changes.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/diff_row.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_utils.dart';
import '../pages/day_page_test_helpers.dart';

final _day = DateTime(2026, 6, 8);

const _category = DayAgentCategory(id: 'c', name: 'Work', colorHex: '3366CC');

PlanDiff _diff(
  String id, {
  PlanDiffChangeDecision first = PlanDiffChangeDecision.pending,
  bool canUndo = false,
}) {
  PlanDiffChange change(
    int index,
    String title,
    PlanDiffChangeDecision decision,
  ) => PlanDiffChange(
    id: '${id}_$index',
    kind: PlanDiffChangeKind.moved,
    title: title,
    category: _category,
    reason: 'Protect the review.',
    fromStart: DateTime(2026, 6, 8, 13),
    fromEnd: DateTime(2026, 6, 8, 14),
    toStart: DateTime(2026, 6, 8, 13, 30),
    toEnd: DateTime(2026, 6, 8, 14, 30),
    decision: decision,
    itemIndex: index,
    canUndo: canUndo && decision == PlanDiffChangeDecision.accepted,
  );
  return PlanDiff(
    id: id,
    changes: [
      change(0, '$id: sardines later', first),
      change(1, '$id: feeder after the buffer', PlanDiffChangeDecision.pending),
    ],
    updatedPlan: DraftPlan.emptyForDay(_day),
  );
}

void main() {
  late RecordingDayAgent agent;

  setUp(() => agent = RecordingDayAgent());

  Future<void> pump(
    WidgetTester tester,
    Widget child,
    List<PlanDiff> diffs, {
    List<PlanDiff> decided = const [],
  }) => tester
      .pumpWidget(
        wrapDayPage(
          Scaffold(body: SingleChildScrollView(child: child)),
          size: const Size(480, 900),
          overrides: [
            dayAgentProvider.overrideWithValue(agent),
            pendingPlanDiffsProvider(_day).overrideWith((ref) async => diffs),
            // By id, decided sets included — as the stored change set is.
            planDiffProvider.overrideWith(
              (ref, key) async => [
                ...diffs,
                ...decided,
              ].where((diff) => diff.id == key.$2).firstOrNull,
            ),
          ],
        ),
      )
      .then((_) => tester.pump());

  testWidgets('a decided change shows how it was decided, with nothing left '
      'to decide; a pending one waits for Accept or Reject', (tester) async {
    final diff = _diff('a', first: PlanDiffChangeDecision.accepted);
    await pump(tester, DayPlanChanges(day: _day, diffs: [diff]), [diff]);

    final rows = tester.widgetList<DiffRow>(find.byType(DiffRow)).toList();
    expect(rows.map((row) => row.decision), [
      PlanDiffChangeDecision.accepted,
      PlanDiffChangeDecision.pending,
    ]);
    final messages = tester.element(find.byType(DayPlanChanges)).messages;
    expect(find.text(messages.dailyOsNextRefineAccept), findsOneWidget);

    await tester.tap(find.text(messages.changeSetSwipeReject));
    await tester.pump();
    expect(agent.revertIndices, [1]);
  });

  testWidgets('Undo takes back that change; when it cannot, it says so', (
    tester,
  ) async {
    final diff = _diff(
      'a',
      first: PlanDiffChangeDecision.accepted,
      canUndo: true,
    );
    await pump(tester, DayPlanChanges(day: _day, diffs: [diff]), [diff]);
    final messages = tester.element(find.byType(DayPlanChanges)).messages;

    await tester.tap(find.text(messages.designSystemUndoLabel));
    await tester.pump();
    expect(agent.undoIndices, [
      [0],
    ]);
    expect(find.text(messages.dailyOsPlanChangeUndoError), findsNothing);

    agent.undoError = const DayAgentCaptureException('its block has changed');
    await tester.tap(find.text(messages.designSystemUndoLabel));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(messages.dailyOsPlanChangeUndoError), findsOneWidget);

    // A failed save is no reason to give up on it.
    agent.undoError = const FormatException('disk full');
    await tester.tap(find.text(messages.designSystemUndoLabel));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(messages.changeSetConfirmError), findsOneWidget);
    expect(find.text(messages.dailyOsPlanChangeUndoError), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(minutes: 1));
  });

  testWidgets('Accept all takes what waits, and is not offered for one '
      'change', (tester) async {
    final diff = _diff('a');
    await pump(tester, DayPlanChanges(day: _day, diffs: [diff]), [diff]);
    await tester.tap(find.byKey(const Key('day_plan_changes_accept_all')));
    await tester.pump();
    expect(agent.acceptIndices, [0, 1]);

    final one = _diff('b', first: PlanDiffChangeDecision.rejected);
    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester, DayPlanChanges(day: _day, diffs: [one]), [one]);
    expect(find.byKey(const Key('day_plan_changes_accept_all')), findsNothing);
  });

  testWidgets('only what waits, when asked for pending changes only', (
    tester,
  ) async {
    final diff = _diff('a', first: PlanDiffChangeDecision.rejected);
    await pump(
      tester,
      DayPlanChanges(day: _day, diffs: [diff], pendingOnly: true),
      [diff],
    );

    expect(
      tester.widgetList<DiffRow>(find.byType(DiffRow)).map((r) => r.change.id),
      ['a_1'],
    );
  });

  testWidgets("a reply's proposal keeps showing once every change in it is "
      'decided, with how each was decided', (tester) async {
    final decided = PlanDiff(
      id: 'done',
      changes: [
        for (final change in _diff('done').changes)
          PlanDiffChange(
            id: change.id,
            kind: change.kind,
            title: change.title,
            category: change.category,
            reason: change.reason,
            fromStart: change.fromStart,
            fromEnd: change.fromEnd,
            toStart: change.toStart,
            toEnd: change.toEnd,
            decision: PlanDiffChangeDecision.accepted,
            itemIndex: change.itemIndex,
          ),
      ],
      updatedPlan: DraftPlan.emptyForDay(_day),
    );
    await pump(
      tester,
      DayChatProposal(day: _day, proposalId: 'done'),
      const [],
      decided: [decided],
    );

    expect(
      tester.widgetList<DiffRow>(find.byType(DiffRow)).map((r) => r.decision),
      [PlanDiffChangeDecision.accepted, PlanDiffChangeDecision.accepted],
    );
  });

  testWidgets("a reply's proposal shows its own change set alone, and "
      'nothing once the set is gone', (tester) async {
    await pump(
      tester,
      Column(
        children: [
          DayChatProposal(day: _day, proposalId: 'b'),
          DayChatProposal(day: _day, proposalId: 'gone'),
        ],
      ),
      [_diff('a'), _diff('b')],
    );

    expect(
      tester.widgetList<DiffRow>(find.byType(DiffRow)).map((r) => r.change.id),
      ['b_0', 'b_1'],
    );
  });

  testWidgets("a reply's task proposal is drawn as the proposed task, not as "
      'a plan change', (tester) async {
    agent = RecordingDayAgent(
      taskProposals: {
        'day_task:legal': const DayTaskProposal(
          id: 'day_task:legal',
          title: 'Ask Legal whether a penguin is a passenger',
          category: _category,
          decision: PlanDiffChangeDecision.pending,
        ),
      },
    );
    await pump(
      tester,
      DayChatProposal(day: _day, proposalId: 'day_task:legal'),
      [_diff('day_task:legal')],
    );

    final row = tester.widget<DiffRow>(find.byType(DiffRow));
    expect(row.change.kind, PlanDiffChangeKind.newTask);
    expect(row.change.title, 'Ask Legal whether a penguin is a passenger');
    expect(find.text('Create task'), findsOneWidget);
  });
}
