import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/icon_tokens.dart';
import 'package:lotti/features/goals/repository/goal_task_repository.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/modal/sheet_pages.dart';
import 'package:lotti/widgets/picker/entity_picker_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a sheet for choosing several of the user's active goals, seeded
/// with [initialSelectedIds] — journal ids of goals.
///
/// Rows toggle a staged set; *Apply* returns it, and dismissing returns
/// null, so nothing is written until the user commits.
Future<Set<String>?> showGoalPicker({
  required BuildContext context,
  required String title,
  required Set<String> initialSelectedIds,
}) {
  // Not disposed: the page is still on screen, sliding out, when the answer
  // arrives, and rebuilds its listeners as it goes.
  final staged = ValueNotifier<Set<String>>({...initialSelectedIds});
  return SheetPages.push<Set<String>>(
    context: context,
    title: title,
    padding: EdgeInsets.zero,
    stickyActionBarBuilder: (footerContext, done) => buildPickerApplyFooter(
      context: footerContext,
      label: footerContext.messages.tasksLabelsSheetApply,
      onTap: () => done(staged.value),
      buttonKey: const ValueKey('goal-picker-apply'),
    ),
    builder: (_, _) => GoalPickerSheet(stagedNotifier: staged),
  );
}

/// Picks the goals [taskId] serves and writes only the difference from
/// [currentIds]. A write that did not land raises [saveFailedMessage]; the
/// task's goals provider re-reads the links either way, so the page shows
/// what was actually stored.
Future<void> editGoalsOfTask({
  required BuildContext context,
  required GoalTaskRepository repository,
  required String taskId,
  required Set<String> currentIds,
  required String title,
  required String saveFailedMessage,
}) async {
  // As a sheet's next page the picker unmounts [context].
  final messenger = ScaffoldMessenger.of(context);
  final picked = await showGoalPicker(
    context: context,
    title: title,
    initialSelectedIds: currentIds,
  );
  if (picked == null) return;
  final saved = await repository.setGoals(
    taskId: taskId,
    currentIds: currentIds,
    goalIds: picked,
  );
  if (!saved && messenger.mounted) {
    messenger.showDesignSystemToast(
      tone: DesignSystemToastTone.error,
      title: saveFailedMessage,
    );
  }
}

/// The goals adapter over [EntityPickerSheet]: the active goals by name,
/// filtered by the search field. A goal the task already serves that is no
/// longer active stays in the staged set, so applying never drops it.
class GoalPickerSheet extends ConsumerWidget {
  const new({required this.stagedNotifier, super.key});

  final ValueNotifier<Set<String>> stagedNotifier;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.watch(goalRepositoryProvider);
    final goals =
        [
          ...ref.watch(activeGoalAgentsProvider).value ??
              const <AgentIdentityEntity>[],
        ]..sort(
          (a, b) => a.displayName.toLowerCase().compareTo(
            b.displayName.toLowerCase(),
          ),
        );

    List<PickerItem> entries(String query) {
      if (repository == null) return const [];
      final needle = query.trim().toLowerCase();
      return [
        for (final goal in goals)
          if (goal.displayName.toLowerCase().contains(needle))
            PickerItem(
              id: repository.goalIdForAgent(goal.id),
              rowKey: ValueKey('goal-picker-row-${goal.id}'),
              leading: const Icon(LottiIcons.flag),
              title: goal.displayName,
            ),
      ];
    }

    return EntityPickerSheet(
      mode: PickerMode.multi,
      entriesBuilder: entries,
      searchHintText: context.messages.goalPickerSearchHint,
      emptyMessage: context.messages.filterSelectionNoMatches,
      stagedNotifier: stagedNotifier,
    );
  }
}
