import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_chat_task_proposal.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/diff_row.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The changes the planner proposed for [day] in [diffs], one card each:
/// a pending change with Accept and Reject, which resolve that one change,
/// and — unless [pendingOnly] — a decided one with how it was decided.
/// Nothing when there is none to show.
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
  String? _resolving;

  Future<void> _resolve(
    PlanDiff diff,
    int index, {
    required bool accept,
  }) async {
    final change = diff.changes[index];
    setState(() => _resolving = change.id);
    // The stored item's index: decided items before it keep their places.
    final itemIndices = [change.itemIndex ?? index];
    final agent = ref.read(dayAgentProvider);
    // A card in a lazy transcript can scroll away and unmount while the
    // verdict is saved; the refresh below must still happen.
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      if (accept) {
        await agent.acceptDiff(diff, itemIndices: itemIndices);
      } else {
        await agent.revertDiff(
          diff: diff,
          originalPlan: diff.updatedPlan,
          itemIndices: itemIndices,
        );
      }
    } on Object {
      // The change stays offered; say it was not applied.
      if (mounted) {
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: context.messages.changeSetConfirmError,
          replaceCurrent: true,
        );
      }
    } finally {
      container
        ..invalidate(pendingPlanDiffsProvider(widget.day))
        ..invalidate(planDiffProvider)
        ..invalidate(currentDraftPlanProvider(widget.day));
      if (mounted) setState(() => _resolving = null);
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.designTokens.spacing.step3,
      children: [
        for (final (:diff, :index) in shown)
          DiffRow(
            key: ValueKey(diff.changes[index].id),
            change: diff.changes[index],
            decision: diff.changes[index].decision,
            resolving: _resolving == diff.changes[index].id,
            onAccept: () => _resolve(diff, index, accept: true).ignore(),
            onReject: () => _resolve(diff, index, accept: false).ignore(),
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
