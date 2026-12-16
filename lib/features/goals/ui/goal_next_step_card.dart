import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_next_step.dart';
import 'package:lotti/features/goals/state/goal_agent_providers.dart';
import 'package:lotti/features/goals/state/goal_task_providers.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:material_ui/material_ui.dart';

/// *Next step*: the one task to do next toward the goal (ADR 0194), with
/// how many more serve it. The step opens its task; the header adds
/// another. With no open task the card invites one, since a goal without a
/// next step is one nobody is acting on.
class GoalNextStepCard extends ConsumerWidget {
  const new({
    required this.agentId,
    required this.editable,
    this.openTask = beamToNamed,
    super.key,
  });

  final String agentId;

  /// False on a dormant goal: its tasks still read and open, but none is
  /// added — the gate the charter card applies.
  final bool editable;

  /// Opens a path; the app's navigation, replaceable in a test.
  final void Function(String path) openTask;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    // `.value` keeps the last tasks on screen while a re-read runs, so a
    // task finished elsewhere never flashes the card empty.
    final tasks = ref.watch(goalTasksProvider(agentId)).value;
    if (tasks == null || (tasks.isEmpty && !editable)) {
      return const SizedBox.shrink();
    }
    final open = goalOpenTasks(tasks);
    final nextStep = open.firstOrNull;
    final done = goalDoneTasks(tasks).length;
    final inset = DesignSystemListItem.contentInset(
      tokens,
      DesignSystemListItemSize.medium,
    );

    Future<void> add() async {
      Task? task;
      try {
        task = await ref
            .read(goalNextStepServiceProvider)
            ?.add(agentId: agentId);
      } on Object catch (error, stackTrace) {
        // Nobody awaits a button's callback: a read that throws would
        // otherwise leave the tap without any answer.
        ref
            .read(domainLoggerProvider)
            .error(
              LogDomain.general,
              error,
              stackTrace: stackTrace,
              subDomain: 'GoalNextStepCard.add',
            );
      }
      if (!context.mounted) return;
      if (task == null) {
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: messages.goalNextStepAddFailed,
        );
        return;
      }
      openTask('/tasks/${task.meta.id}');
    }

    // The card owns the gap above it, so a card that renders nothing leaves
    // no hole in the page's otherwise even stack.
    return Padding(
      padding: EdgeInsets.only(top: tokens.spacing.cardItemSpacing),
      child: DesignSystemSectionCard(
        key: const ValueKey('goal-next-step-card'),
        // The step's row runs edge to edge, as the task cards' rows do, so
        // everything else sits on the row text's edge.
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: inset),
              height: DesignSystemSectionCard.titleRowHeight(context),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      messages.goalNextStepTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.typography.styles.subtitle.subtitle2
                          .copyWith(color: tokens.colors.text.highEmphasis),
                    ),
                  ),
                  if (editable && nextStep != null)
                    DesignSystemIconAction(
                      key: const ValueKey('goal-next-step-add'),
                      onPressed: add,
                      tooltip: messages.goalNextStepAdd,
                      icon: LottiIcons.addCircled,
                      tone: tokens.colors.interactive.enabled,
                    ),
                ],
              ),
            ),
            if (nextStep != null)
              DesignSystemListItem(
                key: ValueKey('goal-next-step-${nextStep.meta.id}'),
                title: _title(context, nextStep),
                titleMaxLines: 3,
                subtitle: _due(context, nextStep),
                trailing: Icon(
                  LottiIcons.chevronRight,
                  color: tokens.colors.text.lowEmphasis,
                ),
                onTap: () => openTask('/tasks/${nextStep.meta.id}'),
              ),
            Padding(
              padding: EdgeInsets.only(
                left: inset,
                right: inset,
                bottom: tokens.spacing.step4,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (nextStep == null) ...[
                    Text(
                      done > 0
                          ? messages.goalNextStepAllDone
                          : messages.goalNextStepEmpty,
                      style: tokens.typography.styles.body.bodySmall.copyWith(
                        color: tokens.colors.text.mediumEmphasis,
                      ),
                    ),
                    if (editable) ...[
                      SizedBox(height: tokens.spacing.step4),
                      DesignSystemButton(
                        key: const ValueKey('goal-next-step-empty-cta'),
                        label: messages.goalNextStepAdd,
                        leadingIcon: LottiIcons.addCircled,
                        variant: DesignSystemButtonVariant.secondary,
                        onPressed: add,
                      ),
                    ],
                  ] else if (open.length > 1 || done > 0)
                    // Two facts side by side, not one sentence: each keeps
                    // its own plural in every language.
                    Wrap(
                      spacing: tokens.spacing.step4,
                      children: [
                        for (final count in [
                          if (open.length > 1)
                            messages.goalNextStepMoreOpen(open.length - 1),
                          if (done > 0) messages.goalNextStepDone(done),
                        ])
                          Text(
                            count,
                            style: tokens.typography.styles.body.bodySmall
                                .copyWith(
                                  color: tokens.colors.text.mediumEmphasis,
                                ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _title(BuildContext context, Task task) {
    final title = task.data.title.trim();
    return title.isEmpty ? context.messages.goalNextStepUntitled : title;
  }

  static String? _due(BuildContext context, Task task) {
    final due = task.data.due;
    if (due == null) return null;
    final locale = Localizations.localeOf(context).toString();
    return context.messages.goalNextStepDue(
      DateFormat.MMMEd(locale).format(due),
    );
  }
}
