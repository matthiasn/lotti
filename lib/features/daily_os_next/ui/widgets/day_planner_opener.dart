import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/ui/a2ui/agent_quick_reply_button.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_category_totals.dart';
import 'package:lotti/features/daily_os_next/logic/day_goal_offer.dart';
import 'package:lotti/features/daily_os_next/state/day_agent_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goal_offer_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_missed_work_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_planner_chat_controller.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/live_task_metadata.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/ui/unified/goal_home_words.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// How many tasks the planner names before it counts the rest.
const _shownTasks = 5;

/// What the day's planner says before anything is said to it. Drawn at once
/// from local data: no model is waited for.
///
/// - **No plan yet**: the work due on the day, which it plans in first, and
///   one question — any fixed appointments? — with the answer that needs no
///   typing ("No fixed appointments, plan my day") one tap away.
/// - **A plan whose work went by untouched**: that work, and where it should
///   go ([DayPlannerMissedWork]).
/// - **A plan with a goal behind**: how full the day is, and a place for that
///   goal on it ([DayPlannerGoalOffer]).
/// - **A plan otherwise**: how full the day is, and whether the user has to
///   leave at a set time — or, once the plan knows, what should change.
///
/// A tapped reply is the user's first message, sent through [onReply]; the
/// one that needs a time goes into the composer through [onDraft] instead.
class DayPlannerOpener extends ConsumerWidget {
  const new({
    required this.day,
    required this.onReply,
    required this.onDraft,
    super.key,
  });

  /// The day being planned.
  final DateTime day;

  /// Sends a reply as the user's own message.
  final ValueChanged<String> onReply;

  /// Puts the start of a message into the composer for the user to finish.
  final ValueChanged<String> onDraft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(currentDraftPlanProvider(day));
    if (plan.isLoading && !plan.hasValue) return const SizedBox.shrink();
    final tokens = context.designTokens;
    final draft = plan.value;
    // The same question a day without a plan gets, when its plan is empty.
    final planned =
        draft != null &&
        draft.blocks.any((block) => block.state != TimeBlockState.dropped);
    return SingleChildScrollView(
      key: const Key('day_planner_opener'),
      padding: EdgeInsets.all(tokens.spacing.step5),
      child: !planned
          ? _unplanned(context, ref)
          : ref.watch(dayMissedWorkProvider(day)).isNotEmpty
          ? DayPlannerMissedWork(day: day, onReply: onReply)
          : _planned(context, draft, ref.watch(dayGoalOfferProvider(day))),
    );
  }

  Widget _unplanned(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    // A read that failed still asks, without the list.
    final due = switch (ref.watch(dayOpenDueTasksProvider(day))) {
      AsyncValue(:final value?) => value,
      AsyncError() => const <Task>[],
      _ => null,
    };
    if (due == null) return const SizedBox.shrink();
    final words = _words(context);
    final answer = messages.dailyOsPlannerOpenerPlanIt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (due.isNotEmpty) ...[
          Text(messages.dailyOsPlannerOpenerDue(due.length), style: words),
          SizedBox(height: tokens.spacing.step3),
          for (final task in due.take(_shownTasks))
            _TaskLine(
              key: ValueKey(task.meta.id),
              taskId: task.meta.id,
              title: task.data.title,
            ),
          _More(count: due.length - _shownTasks),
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
    );
  }

  Widget _planned(BuildContext context, DraftPlan draft, DayGoalOffer? offer) {
    final messages = context.messages;
    final tokens = context.designTokens;
    // The figures of the day's own summary, so the two never disagree.
    final minutes = categoryTotalsFor(
      draft,
    ).fold<int>(0, (sum, total) => sum + total.minutes);
    final free = draft.capacityMinutes - minutes;
    final planned = formatMinutesCompact(minutes);
    final leaving = draft.blocks
        .where((block) => block.isLeaving)
        .map((block) => block.start)
        .minOrNull;
    final standing = leaving != null
        ? messages.dailyOsPlannerOpenerLeaving(
            planned,
            formatClock(context, leaving),
          )
        : free > 0
        ? messages.dailyOsPlannerOpenerPlanned(
            planned,
            formatMinutesCompact(free),
          )
        : free == 0
        ? messages.dailyOsPlannerOpenerFull(planned)
        : messages.dailyOsPlannerOpenerOver(
            planned,
            formatMinutesCompact(-free),
          );
    if (offer != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.spacing.step3,
        children: [
          Text(standing, style: _words(context)),
          DayPlannerGoalOffer(day: day, offer: offer),
        ],
      );
    }
    final leave = messages.dailyOsPlannerReplyLeave;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.spacing.step3,
      children: [
        Text(
          [
            standing,
            if (leaving == null)
              messages.dailyOsPlannerOpenerAskLeaving
            else
              messages.dailyOsPlannerOpenerAskChange,
          ].join(' '),
          style: _words(context),
        ),
        if (leaving == null)
          AgentQuickReplyButton(
            key: const Key('day_planner_opener_leave'),
            label: leave,
            onPressed: () => onDraft('${leave.replaceFirst('…', '')} '),
          ),
        AgentQuickReplyButton(
          label: messages.dailyOsPlannerReplyTooMuch,
          onPressed: () => onReply(messages.dailyOsPlannerReplyTooMuch),
        ),
        if (localDay(day) == localDay(clock.now()))
          AgentQuickReplyButton(
            label: messages.dailyOsPlannerReplyDone,
            onPressed: () => onReply(messages.dailyOsPlannerReplyDone),
          ),
      ],
    );
  }
}

TextStyle _words(BuildContext context) => context
    .designTokens
    .typography
    .styles
    .body
    .bodyMedium
    .copyWith(color: context.designTokens.colors.text.highEmphasis);

/// The day's work whose time went by with no time recorded on it
/// ([dayMissedWorkProvider]), where it should go, and the answers to tap.
/// Nothing when there is none.
class DayPlannerMissedWork extends ConsumerWidget {
  const new({
    required this.day,
    required this.onReply,
    this.replanOnly = false,
    super.key,
  });

  final DateTime day;
  final ValueChanged<String> onReply;

  /// Offers the one answer that moves it on, where the conversation above
  /// already leaves less room.
  final bool replanOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final missed = ref.watch(dayMissedWorkProvider(day));
    if (missed.isEmpty) return const SizedBox.shrink();
    final tokens = context.designTokens;
    final messages = context.messages;
    final only = missed.length == 1 ? missed.single : null;
    return Column(
      key: const Key('day_planner_missed_work'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.spacing.step3,
      children: [
        Text(
          only != null
              ? messages.dailyOsPlannerMissedOne(
                  only.title,
                  formatClock(context, only.block.start),
                )
              : messages.dailyOsPlannerMissedMany(missed.length),
          style: _words(context),
        ),
        if (only == null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final task in missed.take(_shownTasks))
                _TaskLine(
                  key: ValueKey(task.taskId),
                  taskId: task.taskId,
                  title: task.title,
                  time: task.block.start,
                ),
              _More(count: missed.length - _shownTasks),
            ],
          ),
        for (final (index, reply) in [
          messages.dailyOsPlannerReplyReplan,
          if (!replanOnly) ...[
            messages.dailyOsPlannerReplyTooMuch,
            messages.dailyOsPlannerReplyDone,
          ],
        ].indexed)
          AgentQuickReplyButton(
            key: index == 0 ? const Key('day_planner_replan') : null,
            label: reply,
            suggested: index == 0,
            onPressed: () => onReply(reply),
          ),
      ],
    );
  }
}

/// A goal that is behind, with its count, and the place on the day the
/// planner would give it — or that the day has no room. Nothing is judged:
/// the count is all it says. Either answer holds for the day.
class DayPlannerGoalOffer extends ConsumerWidget {
  const new({required this.day, required this.offer, super.key});

  final DateTime day;
  final DayGoalOffer offer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = context.messages;
    final (:goal, :spot) = offer;
    final behind = switch (goal.count) {
      final count? => messages.dailyOsPlannerGoalBehindCount(
        goal.title,
        goalHomeCountLabel(messages, count),
      ),
      null => messages.dailyOsPlannerGoalBehind(goal.title),
    };
    // The block as the day shows it: by its task's title of now.
    final block = spot?.after;
    final after =
        watchLiveTaskMetadata(
          ref,
          block?.linkedId,
          isEvent: block?.eventId != null,
        ).title ??
        block?.title;
    final (ask, words) = switch (spot) {
      null => (messages.dailyOsPlannerGoalNoRoom, null),
      (:final start, after: _) when after == null => (
        messages.dailyOsPlannerGoalAskAt(
          goal.item,
          formatClock(context, start),
        ),
        messages.dailyOsPlannerSayAddAt(goal.item, formatClock(context, start)),
      ),
      _ => (
        messages.dailyOsPlannerGoalAskAfter(goal.item, after),
        messages.dailyOsPlannerSayAddAfter(goal.item, after),
      ),
    };
    Future<void> answer([String? words]) async {
      try {
        await ref
            .read(dayPlannerChatControllerProvider(day).notifier)
            .answerGoalOffer(goal.goalId, words: words);
      } on Object {
        if (!context.mounted) return;
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: context.messages.dailyOsNextGenericError,
          replaceCurrent: true,
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.designTokens.spacing.step3,
      children: [
        Text('$behind $ask', style: _words(context)),
        if (words != null)
          AgentQuickReplyButton(
            key: const Key('day_planner_goal_yes'),
            label: messages.dailyOsPlannerReplyAddIt,
            suggested: true,
            onPressed: () => answer(words),
          ),
        AgentQuickReplyButton(
          key: const Key('day_planner_goal_not_today'),
          label: messages.dailyOsPlannerReplyNotToday,
          onPressed: answer,
        ),
      ],
    );
  }
}

/// "and N more" under a shortened list; nothing when it holds everything.
class _More extends StatelessWidget {
  const new({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => count <= 0
      ? const SizedBox.shrink()
      : Text(
          context.messages.dailyOsPlannerOpenerMore(count),
          style: context.designTokens.typography.styles.others.caption.copyWith(
            color: context.designTokens.colors.text.lowEmphasis,
          ),
        );
}

/// One task the planner names: its category dot, its live title ([title]
/// until that loads) and, given one, the [time] it was planned for.
class _TaskLine extends ConsumerWidget {
  const new({
    required this.taskId,
    required this.title,
    this.time,
    super.key,
  });

  final String taskId;
  final String title;
  final DateTime? time;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final live = watchLiveTaskMetadata(ref, taskId);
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
              live.title ?? title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.styles.body.bodySmall.copyWith(
                color: tokens.colors.text.highEmphasis,
              ),
            ),
          ),
          if (time case final time?) ...[
            SizedBox(width: tokens.spacing.step3),
            Text(
              formatClock(context, time),
              style: tokens.typography.styles.others.caption.copyWith(
                color: tokens.colors.text.mediumEmphasis,
                fontFeatures: dayFigures,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
