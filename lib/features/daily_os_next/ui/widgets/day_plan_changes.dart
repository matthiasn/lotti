import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_service.dart'
    show DayAgentCaptureException;
import 'package:lotti/features/daily_os_next/logic/day_agent_interface.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_chat_task_proposal.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/diff_row.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The changes the planner proposed for [day] in [diffs], one card each:
/// a pending change with Accept and Reject, which resolve that one change,
/// and — unless [pendingOnly] — a decided one with how it was decided and,
/// while its block is as it left it, Undo. Under several pending ones, one
/// button accepts them all. Nothing when there is none to show.
class DayPlanChanges extends ConsumerStatefulWidget {
  const new({
    required this.day,
    required this.diffs,
    this.pendingOnly = false,
    super.key,
  });

  final DateTime day;
  final List<PlanDiff> diffs;
  final bool pendingOnly;

  @override
  ConsumerState<DayPlanChanges> createState() => _DayPlanChangesState();
}

class _DayPlanChangesState extends ConsumerState<DayPlanChanges> {
  Set<String> _resolving = const {};

  Future<void> _resolve(
    PlanDiff diff,
    int index, {
    required bool accept,
  }) => _run(
    {diff.changes[index].id},
    (agent) => accept
        ? agent.acceptDiff(diff, itemIndices: _stored(diff, [index]))
        : agent.revertDiff(
            diff: diff,
            originalPlan: diff.updatedPlan,
            itemIndices: _stored(diff, [index]),
          ),
  );

  Future<void> _undo(PlanDiff diff, int index) => _run(
    {diff.changes[index].id},
    (agent) => agent.undoDiff(diff, itemIndices: _stored(diff, [index])),
    failure: context.messages.dailyOsPlanChangeUndoError,
  );

  Future<void> _acceptAll(List<({PlanDiff diff, int index})> pending) {
    final byDiff = <PlanDiff, List<int>>{};
    for (final (:diff, :index) in pending) {
      (byDiff[diff] ??= []).add(index);
    }
    return _run(
      {for (final (:diff, :index) in pending) diff.changes[index].id},
      (agent) async {
        for (final MapEntry(key: diff, value: indices) in byDiff.entries) {
          await agent.acceptDiff(diff, itemIndices: _stored(diff, indices));
        }
      },
    );
  }

  /// The stored items' indices: decided items before one keep their places.
  List<int> _stored(PlanDiff diff, List<int> indices) => [
    for (final index in indices) diff.changes[index].itemIndex ?? index,
  ];

  Future<void> _run(
    Set<String> changeIds,
    Future<void> Function(DayAgentInterface agent) verdict, {
    String? failure,
  }) async {
    setState(() => _resolving = changeIds);
    final agent = ref.read(dayAgentProvider);
    // A card in a lazy transcript can scroll away and unmount while the
    // verdict is saved; the refresh below must still happen.
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      await verdict(agent);
    } on Object catch (error) {
      // The change stays as it was; say so.
      if (mounted) {
        context.showToast(
          tone: DesignSystemToastTone.error,
          // Refused for what the plan holds now; anything else may work again.
          title: failure != null && error is DayAgentCaptureException
              ? failure
              : context.messages.changeSetConfirmError,
          replaceCurrent: true,
        );
      }
    } finally {
      container
        ..invalidate(pendingPlanDiffsProvider(widget.day))
        ..invalidate(planDiffProvider)
        ..invalidate(currentDraftPlanProvider(widget.day));
      if (mounted) setState(() => _resolving = const {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final diff in widget.diffs)
        for (var i = 0; i < diff.changes.length; i++)
          if (!widget.pendingOnly ||
              diff.changes[i].decision == PlanDiffChangeDecision.pending)
            (diff: diff, index: i),
    ];
    if (shown.isEmpty) return const SizedBox.shrink();
    final pending = [
      for (final (:diff, :index) in shown)
        if (diff.changes[index].decision == PlanDiffChangeDecision.pending)
          (diff: diff, index: index),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.designTokens.spacing.step3,
      children: [
        for (final (:diff, :index) in shown)
          DiffRow(
            key: ValueKey(diff.changes[index].id),
            change: diff.changes[index],
            decision: diff.changes[index].decision,
            resolving: _resolving.contains(diff.changes[index].id),
            onAccept: () => _resolve(diff, index, accept: true).ignore(),
            onReject: () => _resolve(diff, index, accept: false).ignore(),
            onUndo: diff.changes[index].canUndo
                ? () => _undo(diff, index).ignore()
                : null,
          ),
        if (pending.length > 1)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: DesignSystemButton(
              key: const Key('day_plan_changes_accept_all'),
              label: context.messages.dailyOsPlanChangeAcceptAll(
                pending.length,
              ),
              variant: DesignSystemButtonVariant.outlined,
              onPressed: _resolving.isEmpty
                  ? () => _acceptAll(pending).ignore()
                  : null,
            ),
          ),
      ],
    );
  }
}

/// What a planner reply proposed under [proposalId], as that reply's cards:
/// a change to the plan, or a new task ([DayChatTaskProposal]). Read by id,
/// decided or not, so a decision shows where it was made; nothing once it is
/// gone.
class DayChatProposal extends ConsumerWidget {
  const new({required this.day, required this.proposalId, super.key});

  final DateTime day;
  final String proposalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (isDayTaskProposalId(proposalId)) {
      return DayChatTaskProposal(day: day, proposalId: proposalId);
    }
    final diff = ref.watch(planDiffProvider((day, proposalId))).value;
    return DayPlanChanges(day: day, diffs: [?diff]);
  }
}
