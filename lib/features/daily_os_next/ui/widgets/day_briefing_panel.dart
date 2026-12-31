import 'dart:async';

import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/ui/agent_internals_panel.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/tldr_section_part.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_briefing_writer.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_briefing_entries.dart';
import 'package:lotti/features/daily_os_next/logic/day_category_totals.dart';
import 'package:lotti/features/daily_os_next/logic/day_goal_hours.dart';
import 'package:lotti/features/daily_os_next/logic/day_goals.dart';
import 'package:lotti/features/daily_os_next/state/day_agenda_filter_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_briefing_controller.dart';
import 'package:lotti/features/daily_os_next/state/day_briefing_task_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_focus_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goals_provider.dart';
import 'package:lotti/features/daily_os_next/ui/time_format.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_goals.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_row.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_briefing_task.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_done_fold_row.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_goals_section.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_row_scaffold.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/live_task_metadata.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/typography_helpers.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/ui/unified/goal_home_words.dart';
import 'package:lotti/features/goals/ui/unified/goal_today_block.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart' show beamToNamed;
import 'package:lotti/utils/consts.dart';
import 'package:lotti/utils/device_datetime.dart';
import 'package:lotti/utils/goal_routes.dart';
import 'package:material_ui/material_ui.dart';

/// How old a briefing gets before it says when it was written.
const _outdatedAfter = Duration(hours: 1);

/// The button that unfolds the day briefing on the Agenda's top card, on
/// every day and at every hour.
class DayBriefingButton extends ConsumerWidget {
  const new({required this.draft, super.key});

  final DraftPlan draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = dayBriefingControllerProvider(draft.dayDate);
    final open = ref.watch(provider.select((state) => state.open));
    final focusTaskId = watchDayFocusTaskId(ref.watch, draft.dayDate);
    return MergeSemantics(
      child: Semantics(
        expanded: open,
        child: DesignSystemButton(
          key: const ValueKey('day_briefing_button'),
          label: context.messages.dailyOsBriefingOpen,
          leadingIcon: LottiIcons.aiSpark,
          trailingIcon: open ? LottiIcons.chevronUp : LottiIcons.chevronDown,
          variant: DesignSystemButtonVariant.secondary,
          tapTargetSize: MaterialTapTargetSize.padded,
          onPressed: () => ref
              .read(provider.notifier)
              .toggle(
                draft: draft,
                languageCode: Localizations.localeOf(context).languageCode,
                focusTaskId: focusTaskId,
              ),
        ),
      ),
    );
  }
}

/// The day briefing, unfolded on the page: the planner's words on where the
/// day stands, then every task of the day ([DayBriefingTaskItem]) and the
/// goals worth thinking of at this hour, each with the planner's line on it.
///
/// Only the planner's words are stored (`DayBriefingEntity`); the time
/// spent and what is due are read live, and [dayAgendaLeftOnlyProvider] leaves
/// out what is done. An hour after it was written it says so and offers
/// Update first. A goal the hour is too early for is named under
/// "Later today" only.
class DayBriefingPanel extends ConsumerStatefulWidget {
  const new({
    required this.draft,
    required this.actualBlocks,
    super.key,
  });

  final DraftPlan draft;

  /// The day's recorded sessions.
  final List<TimeBlock> actualBlocks;

  @override
  ConsumerState<DayBriefingPanel> createState() => _DayBriefingPanelState();
}

class _DayBriefingPanelState extends ConsumerState<DayBriefingPanel> {
  /// What is offered and which goals show depend on the minute.
  late final Timer _minute;

  bool _showDoneTasks = false;
  bool _showDoneGoals = false;

  @override
  void initState() {
    super.initState();
    _minute = Timer.periodic(
      const Duration(minutes: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _minute.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final draft = widget.draft;
    final day = draft.dayDate;
    final now = clock.now();
    final state = ref.watch(dayBriefingControllerProvider(day));
    final read = ref.watch(dayBriefingProvider(day));
    // Written while private entries showed: hidden with them.
    final showsPrivate =
        ref.watch(configFlagProvider(privateFlag)).value ?? false;
    final hidden = (read.value?.data.mayNamePrivate ?? false) && !showsPrivate;
    final briefing = hidden ? null : read.value;
    final leftOnly = ref.watch(dayAgendaLeftOnlyProvider);
    final focusTaskId = watchDayFocusTaskId(ref.watch, day);

    final meta = tokens.typography.styles.others.caption.copyWith(
      color: tokens.colors.text.mediumEmphasis,
    );
    // Only the words wait: the tasks and goals are live, and stay.
    final awaited =
        briefing == null &&
        (state.writing || (!read.hasValue && !read.hasError));

    Widget update({required bool leads}) => DesignSystemButton(
      alignsLabelToLeadingEdge: leads,
      key: const ValueKey('day_briefing_update'),
      label: messages.agentCardUpdate,
      leadingIcon: LottiIcons.refresh,
      variant: DesignSystemButtonVariant.quiet,
      tapTargetSize: MaterialTapTargetSize.padded,
      isLoading: state.writing,
      onPressed: () => ref
          .read(dayBriefingControllerProvider(day).notifier)
          .write(
            draft: draft,
            languageCode: Localizations.localeOf(context).languageCode,
            focusTaskId: focusTaskId,
          ),
    );
    final failure = switch (state.error ??
        (read.hasValue || state.writing ? null : read.error)) {
      null => null,
      DayBriefingNoModelException() => messages.dailyOsBriefingNoModel,
      // The model answered, but without a briefing: no internal words shown.
      DayBriefingException() => messages.dailyOsBriefingUnreadable,
      final error => messages.dailyOsBriefingFailed('$error'),
    };
    final outdated = briefing != null && _outdated(briefing, day, now);

    final entries = [
      for (final entry in dayBriefingEntries(
        // A task finished on its own page counts as done here at once.
        draft.copyWith(agendaItems: watchLiveAgendaItems(ref, draft)),
        ref.watch(dayDueTasksProvider(day)).value ??
            const (notDone: [], done: []),
      ))
        if (!(leftOnly && entry.done)) entry,
    ];
    final minutesToday = {
      for (final total in recordedTaskTotalsFor(widget.actualBlocks))
        total.taskId: total.minutes,
    };
    final goals = _goals(
      context,
      briefing,
      now: now,
      leftOnly: leftOnly,
      showsPrivate: showsPrivate,
    );

    // The rows' own lettering, one size up: the one line that leads.
    final body = tokens.typography.styles.body.bodyMedium.copyWith(
      fontWeight: tokens.typography.weight.semiBold,
      color: tokens.colors.text.highEmphasis,
    );
    // The words keep the card's inset, the rows bring their own.
    Widget inset(Widget child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: DayRowScaffold.inset(context)),
      child: child,
    );
    Widget heading(String text) => Padding(
      padding: EdgeInsets.only(
        left: DayRowScaffold.inset(context),
        right: DayRowScaffold.inset(context),
        top: tokens.spacing.step5,
        bottom: tokens.spacing.step2,
      ),
      child: Semantics(
        header: true,
        child: Text(
          text,
          // Quieter than the names under it, which it only sorts.
          style: captionLabelStyle(
            tokens,
            color: tokens.colors.text.mediumEmphasis,
          ),
        ),
      ),
    );
    Widget task(DayBriefingEntry entry) => DayBriefingTaskItem(
      key: ValueKey('day_briefing_task_${entry.taskId}'),
      entry: entry,
      date: draft.dayDate,
      minutesToday: minutesToday[entry.taskId] ?? 0,
      line: briefing?.data.taskLines[entry.taskId],
    );
    final doneTasks = entries.where((entry) => entry.done).length;
    Widget goalRow(({DayGoal goal, GoalHomeRow home}) goal) => _GoalItem(
      key: ValueKey('day_briefing_goal_${goal.goal.agentId}'),
      goal: goal.goal,
      home: goal.home,
      today: GoalWindow.dayUtc(now),
      saysLeft: leftOnly,
      // The line speaks of the hour it was written in.
      line: outdated ? null : briefing?.data.goalLines[goal.goal.agentId],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        inset(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (outdated)
                Padding(
                  padding: EdgeInsets.only(bottom: tokens.spacing.step4),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: tokens.colors.surface.enabled,
                      borderRadius: BorderRadius.circular(tokens.radii.m),
                    ),
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: tokens.spacing.step4,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              messages.dailyOsBriefingOutdated(
                                _writtenAt(context, briefing, day),
                              ),
                              key: const ValueKey('day_briefing_outdated'),
                              style: meta,
                            ),
                          ),
                          update(leads: false),
                        ],
                      ),
                    ),
                  ),
                ),
              if (briefing != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: TldrBody.maxReadingWidth,
                    ),
                    child: Text(
                      briefing.data.lead,
                      key: const ValueKey('day_briefing_lead'),
                      style: body,
                    ),
                  ),
                )
              else if (awaited)
                _Writing(label: messages.dailyOsBriefingWriting)
              else if (failure == null)
                Text(
                  hidden
                      ? messages.dailyOsBriefingIntro
                      : messages.dailyOsBriefingEmpty,
                  key: const ValueKey('day_briefing_hint'),
                  style: meta,
                ),
              if (failure != null)
                Padding(
                  padding: EdgeInsets.only(
                    top: briefing == null ? 0 : tokens.spacing.step3,
                  ),
                  child: Text(
                    failure,
                    key: const ValueKey('day_briefing_failure'),
                    style: meta.copyWith(color: tokens.colors.alert.error.ink),
                  ),
                ),
            ],
          ),
        ),
        if (entries.isNotEmpty) heading(messages.navTabTitleTasks),
        for (final entry in entries)
          if (!entry.done) task(entry),
        if (doneTasks > 0)
          DayDoneFoldRow(
            key: const ValueKey('day_briefing_done_tasks'),
            count: doneTasks,
            expanded: _showDoneTasks,
            onToggle: () => setState(() => _showDoneTasks = !_showDoneTasks),
          ),
        if (_showDoneTasks)
          for (final entry in entries)
            if (entry.done) task(entry),
        if (goals.now.isNotEmpty || goals.done.isNotEmpty)
          heading(messages.dailyOsBriefingGoalsNow),
        ...goals.now.map(goalRow),
        if (goals.done.isNotEmpty)
          DayDoneFoldRow(
            key: const ValueKey('day_briefing_done_goals'),
            count: goals.done.length,
            expanded: _showDoneGoals,
            onToggle: () => setState(() => _showDoneGoals = !_showDoneGoals),
          ),
        if (_showDoneGoals) ...goals.done.map(goalRow),
        if (goals.later.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(
              left: DayRowScaffold.inset(context),
              right: DayRowScaffold.inset(context),
              top: tokens.spacing.step4,
            ),
            child: Text(
              messages.dailyOsBriefingLaterToday(goals.later.join(', ')),
              key: const ValueKey('day_briefing_later'),
              style: meta.copyWith(color: tokens.colors.text.lowEmphasis),
            ),
          ),
        SizedBox(height: tokens.spacing.step3),
        inset(
          _footer(
            context,
            update: outdated ? null : update(leads: true),
            spoken: briefing == null
                ? ''
                : _spoken(
                    briefing,
                    entries,
                    outdated ? const [] : [...goals.now, ...goals.done],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _footer(
    BuildContext context, {
    required Widget? update,
    required String spoken,
  }) {
    final messages = context.messages;
    final voice = SummaryReadAloudButton.taskVoice(
      ref,
      context,
      agentId: dailyOsPlannerAgentId,
      taskId: null,
    );
    return Row(
      children: [
        ?update,
        const Spacer(),
        if (spoken.isNotEmpty && SummaryReadAloudButton.canSpeak(ref, voice))
          SummaryReadAloudButton(
            sourceId: DayBriefingController.speechSourceIdFor(
              widget.draft.dayDate,
            ),
            text: spoken,
            cloudRoute: voice,
            playLabel: messages.dailyOsBriefingReadAloud,
          ),
        DesignSystemIconAction(
          icon: LottiIcons.info,
          tooltip: messages.aiInternalsTitle,
          onPressed: () => AgentInternalsPanel.show(
            context: context,
            agentId: dailyOsPlannerAgentId,
            agentName: messages.dailyOsPlannerChatTitle,
          ),
        ),
      ],
    );
  }

  /// Whether the day went on for [_outdatedAfter] since [briefing].
  static bool _outdated(
    DayBriefingEntity briefing,
    DateTime day,
    DateTime now,
  ) {
    final end = DateTime(day.year, day.month, day.day + 1);
    final until = now.isAfter(end) ? end : now;
    return !now.isBefore(day) &&
        until.difference(briefing.updatedAt) >= _outdatedAfter;
  }

  /// When [briefing] was written: the time, with the date when that was not
  /// on the day itself.
  static String _writtenAt(
    BuildContext context,
    DayBriefingEntity briefing,
    DateTime day,
  ) {
    final at = briefing.updatedAt.toLocal();
    return DateUtils.isSameDay(at, day)
        ? formatClock(context, at)
        : deviceTimestampLabel(context, at);
  }

  /// Today's goals: those worth raising now, the ones that still need the
  /// user first, the achieved ones, and the names of those whose
  /// hour is still to come. None on another day.
  ({
    List<({DayGoal goal, GoalHomeRow home})> now,
    List<({DayGoal goal, GoalHomeRow home})> done,
    List<String> later,
  })
  _goals(
    BuildContext context,
    DayBriefingEntity? briefing, {
    required DateTime now,
    required bool leftOnly,
    required bool showsPrivate,
  }) {
    final day = widget.draft.dayDate;
    final today = watchDayBriefingGoals(context, ref, day);
    final goals = ref.watch(dayGoalsProvider(day)).value;
    if (today == null || !today.resolved || goals == null) {
      return (now: const [], done: const [], later: const []);
    }
    final habits = ref.watch(
      habitsControllerProvider.select((state) => state.habitDefinitions),
    );
    final homes = {
      for (final entry in today.entries)
        entry.agentId: showsPrivate
            ? entry.row
            : entry.row.withoutPrivate(habits),
    };
    final minute = now.hour * 60 + now.minute;
    bool held(DayGoal goal) {
      final home = homes[goal.agentId];
      final from =
          (home == null ? null : goalShownFrom(home, habits)) ??
          briefing?.data.goalsFrom[goal.agentId] ??
          0;
      return from > minute;
    }

    bool needed(DayGoal goal) => homes[goal.agentId]?.needsYou ?? false;
    ({DayGoal goal, GoalHomeRow home}) placed(DayGoal goal) =>
        (goal: goal, home: homes[goal.agentId] ?? GoalHomeRow.none);
    return (
      now: [
        ...goals.open.where(needed).whereNot(held).map(placed),
        ...goals.open.whereNot(needed).whereNot(held).map(placed),
      ],
      done: [if (!leftOnly) ...goals.achieved.map(placed)],
      later: [for (final goal in goals.open.where(held)) goal.title],
    );
  }

  /// The planner's words in the order the page shows them, each line after
  /// the title it stands under.
  String _spoken(
    DayBriefingEntity briefing,
    List<DayBriefingEntry> entries,
    List<({DayGoal goal, GoalHomeRow home})> goals,
  ) => [
    briefing.data.lead,
    // As the rows: a private task is told only while private entries show.
    for (final entry in entries)
      if ((
            ref.watch(dayBriefingTaskProvider(entry.taskId)).value,
            briefing.data.taskLines[entry.taskId],
          )
          case (final task?, final line?)
          when task.meta.private != true ||
              ref.watch(configFlagProvider(privateFlag)).value == true)
        '${task.data.title}: $line',
    for (final (:goal, home: _) in goals)
      if (briefing.data.goalLines[goal.agentId] case final line?)
        '${goal.title}: $line',
  ].join('\n\n');
}

/// Holds the place of the words while the first briefing is written.
class _Writing extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    Widget line(double share) => FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: share,
      child: DesignSystemSkeleton(height: tokens.spacing.step4),
    );
    return Semantics(
      label: label,
      liveRegion: true,
      child: Column(
        key: const ValueKey('day_briefing_writing'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.spacing.step3,
        children: [line(1), line(1), line(0.6)],
      ),
    );
  }
}

/// One goal of the briefing: how much of it is reached, its title and the
/// planner's [line]. Unfolded, also where it stands, what records it for
/// today, and the way to its page.
class _GoalItem extends StatelessWidget {
  const new({
    required this.goal,
    required this.home,
    required this.today,
    required this.saysLeft,
    required this.line,
    super.key,
  });

  final DayGoal goal;
  final GoalHomeRow home;
  final DateTime today;
  final bool saysLeft;
  final String? line;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final words = dayGoalWords(context, goal, saysLeft: saysLeft);
    final stacked = !isDesktopLayout(context);
    final step = home.nextStepDue ? home.nextStep : null;
    final stepLine = step == null
        ? null
        : goalHomeStepLine(
            messages,
            home,
            today: today,
            locale: Localizations.localeOf(context).toLanguageTag(),
          );
    return DayBriefingRow(
      title: goal.title,
      time: dayGoalPercent(context, goal),
      leading: Icon(
        LottiIcons.focus,
        size: tokens.typography.size.caption,
        color: tokens.colors.text.mediumEmphasis,
      ),
      line: line ?? words,
      details: [
        if (line != null && words != null)
          Text(
            words,
            style: tokens.typography.styles.others.caption.copyWith(
              color: tokens.colors.text.mediumEmphasis,
            ),
          ),
        if (step != null && stepLine != null)
          GoalStepDue(step: step, line: stepLine, stacked: stacked),
        if (goalHomeHabitLine(messages, home) != null)
          GoalTodayAction(
            agentId: goal.agentId,
            home: home,
            today: today,
            stacked: stacked,
          ),
        DayBriefingActions([
          DesignSystemButton(
            label: messages.dailyOsBriefingOpenGoal,
            variant: DesignSystemButtonVariant.quiet,
            tapTargetSize: MaterialTapTargetSize.padded,
            onPressed: () => beamToNamed(goalDetailPath(goal.agentId)),
          ),
        ]),
      ],
    );
  }
}
