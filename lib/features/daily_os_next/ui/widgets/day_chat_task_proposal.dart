import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/categories/ui/widgets/category_picker_sheet.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_chat_task_row.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/diff_row.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// A task the planner proposed in a reply, as that reply's card: while it
/// waits, its title and category — which can still be changed — with Create
/// task and Skip; once created, the task's own row; skipped, a quiet card
/// saying so. Nothing exists before Create, and only Create starts the
/// task's agent. Nothing once the proposal is gone.
class DayChatTaskProposal extends ConsumerStatefulWidget {
  const new({required this.day, required this.proposalId, super.key});

  final DateTime day;
  final String proposalId;

  @override
  ConsumerState<DayChatTaskProposal> createState() =>
      _DayChatTaskProposalState();
}

class _DayChatTaskProposalState extends ConsumerState<DayChatTaskProposal> {
  var _resolving = false;

  Future<void> _write(Future<void> Function() write) async {
    // One write at a time: a category save finishing must not offer Create
    // again while a Create is still being saved.
    if (_resolving) return;
    setState(() => _resolving = true);
    // A card in a lazy transcript can scroll away and unmount while the
    // verdict is saved; the refresh below must still happen.
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      await write();
    } on Object {
      if (mounted) {
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: context.messages.changeSetConfirmError,
          replaceCurrent: true,
        );
      }
    } finally {
      container
        ..invalidate(taskProposalProvider((widget.day, widget.proposalId)))
        ..invalidate(currentDraftPlanProvider(widget.day));
      if (mounted) setState(() => _resolving = false);
    }
  }

  Future<void> _resolve({required bool create}) => _write(
    () => ref
        .read(dayAgentProvider)
        .resolveTaskProposal(widget.day, widget.proposalId, create: create),
  );

  Future<void> _pickCategory(DayTaskProposal proposal) async {
    final result = await showCategoryPicker(
      context: context,
      title: context.messages.habitCategoryLabel,
      currentCategoryId: proposal.category.id,
      allowCreate: false,
      // A task needs a category: there is nothing to clear it to.
      allowClear: false,
    );
    final picked = result.categoryOrNull;
    if (picked == null || picked.id == proposal.category.id || !mounted) {
      return;
    }
    await _write(
      () => ref
          .read(dayAgentProvider)
          .recategorizeTaskProposal(widget.day, widget.proposalId, picked.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final proposal = ref
        .watch(taskProposalProvider((widget.day, widget.proposalId)))
        .value;
    if (proposal == null) return const SizedBox.shrink();
    if (proposal.createdTaskId case final taskId?) {
      return DayChatTaskRow(taskId: taskId);
    }
    final messages = context.messages;
    return DiffRow(
      change: PlanDiffChange(
        id: proposal.id,
        kind: PlanDiffChangeKind.newTask,
        title: proposal.title,
        category: proposal.category,
        reason: proposal.reason ?? '',
      ),
      decision: proposal.decision,
      resolving: _resolving,
      acceptLabel: messages.dailyOsPlannerTaskProposalCreate,
      rejectLabel: messages.dailyOsPlannerTaskProposalSkip,
      onAccept: () => _resolve(create: true).ignore(),
      onReject: () => _resolve(create: false).ignore(),
      onCategoryTap: () => _pickCategory(proposal).ignore(),
    );
  }
}
