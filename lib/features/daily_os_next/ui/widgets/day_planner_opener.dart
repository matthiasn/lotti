import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/ui/a2ui/agent_quick_reply_button.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/live_task_metadata.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// How many due tasks the opener names before it counts the rest.
const _shownDue = 5;

/// What the day's planner says before anything is said to it: the work due
/// on the day or before it, which it plans in first, and one question — any
/// fixed appointments? — with the answer that needs no typing ("No fixed
/// appointments, plan my day") one tap away. Typing the appointments is the
/// other answer. Either is the user's first message, sent through
/// [onReply]. Drawn at once from local data: no model is waited for.
class DayPlannerOpener extends ConsumerWidget {
  const new({required this.day, required this.onReply, super.key});

  /// The day being planned.
  final DateTime day;

  /// Sends a reply as the user's own message.
  final ValueChanged<String> onReply;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    // A read that failed still asks, without the list.
    final due = switch (ref.watch(dayDueByProvider(day))) {
      AsyncValue(:final value?) => value,
      AsyncError() => const <Task>[],
      _ => null,
    };
    if (due == null) return const SizedBox.shrink();
    final words = tokens.typography.styles.body.bodyMedium.copyWith(
      color: tokens.colors.text.highEmphasis,
    );
    final answer = messages.dailyOsPlannerOpenerPlanIt;
    return SingleChildScrollView(
      key: const Key('day_planner_opener'),
      padding: EdgeInsets.all(tokens.spacing.step5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (due.isNotEmpty) ...[
            Text(messages.dailyOsPlannerOpenerDue(due.length), style: words),
            SizedBox(height: tokens.spacing.step3),
            for (final task in due.take(_shownDue))
              _DueLine(key: ValueKey(task.meta.id), task: task),
            if (due.length > _shownDue)
              Text(
                messages.dailyOsPlannerOpenerMore(due.length - _shownDue),
                style: tokens.typography.styles.others.caption.copyWith(
                  color: tokens.colors.text.lowEmphasis,
                ),
              ),
            SizedBox(height: tokens.spacing.step4),
          ],
          Text(
            due.isEmpty
                ? messages.dailyOsPlannerOpenerAsk
                : messages.dailyOsPlannerOpenerAskWithDue,
            style: words,
          ),
          SizedBox(height: tokens.spacing.step4),
          AgentQuickReplyButton(
            key: const Key('day_planner_opener_plan_it'),
            label: answer,
            suggested: true,
            onPressed: () => onReply(answer),
          ),
        ],
      ),
    );
  }
}

/// One due task in the opener: its category dot and its live title (its
/// own until that loads).
class _DueLine extends ConsumerWidget {
  const new({required this.task, super.key});

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final live = watchLiveTaskMetadata(ref, task.meta.id);
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.spacing.step2),
      child: Row(
        children: [
          DayCategoryDot(
            colorHex: live.categoryColorHex ?? '',
            name: live.categoryName,
          ),
          SizedBox(width: tokens.spacing.step3),
          Expanded(
            child: Text(
              live.title ?? task.data.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.styles.body.bodySmall.copyWith(
                color: tokens.colors.text.highEmphasis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
