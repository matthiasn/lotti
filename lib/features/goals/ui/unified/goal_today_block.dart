import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/ui/goal_earlier_days_sheet.dart';
import 'package:lotti/features/goals/ui/goal_log_today_sheet.dart';
import 'package:lotti/features/goals/ui/unified/goal_home_words.dart';
import 'package:lotti/features/goals/ui/unified/goal_reading_words.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/day_indicators/day_mark.dart';
import 'package:lotti/widgets/day_indicators/day_mark_strip.dart';
import 'package:lotti/widgets/day_indicators/day_track.dart';
import 'package:material_ui/material_ui.dart';

/// The most slots drawn; a larger target is told by its count alone.
const int _maxSlots = DateTime.daysPerWeek;

/// How a goal's period stands, drawn and in words: one slot per time the
/// goal asks for, filled as they are done, the one today's entry would fill
/// drawn as "not yet", then the count ("2 of 3 this week").
///
/// Returns its pieces rather than a widget so the Goals row can let them
/// share a wrapping line with its status mark.
List<Widget> goalHomeSlots(
  BuildContext context, {
  required GoalHomeCount count,
  required bool openToday,
}) {
  final tokens = context.designTokens;
  return [
    if (count.target <= _maxSlots)
      // The strip takes the width it is given; its slots take this much.
      SizedBox(
        width: dayTrackMetrics(context).pitch * count.target,
        child: DayMarkStrip(
          key: const ValueKey('goal-home-slots'),
          marks: [
            for (var slot = 0; slot < count.target; slot++)
              DayMark(
                state: slot < count.done
                    ? DayMarkState.full
                    : DayMarkState.none,
                isToday: slot == count.done && openToday,
              ),
          ],
        ),
      ),
    Text(
      goalHomeCountLabel(context.messages, count),
      key: const ValueKey('goal-home-count'),
      style: tokens.typography.styles.body.bodySmall.copyWith(
        color: tokens.colors.text.mediumEmphasis,
      ),
    ),
  ];
}

/// What a goal asks for today beside the one button that records it: Done
/// for a single open habit, Log today for several, and — once marked —
/// "Marked done" with Undo. Renders nothing when [home] has neither.
///
/// The button never opens the goal: on the Goals page it sits beside the
/// row's own tap target.
class GoalTodayAction extends ConsumerStatefulWidget {
  const new({
    required this.agentId,
    required this.home,
    required this.today,
    this.primary = false,
    this.enabled = true,
    this.stacked = false,
    this.onWrite,
    super.key,
  });

  /// Whether the button goes under the words, as it does at a large text
  /// size: for a column too narrow for both.
  final bool stacked;

  final String agentId;
  final GoalHomeRow home;
  final DateTime today;

  /// Whether Done is its surface's one filled button.
  final bool primary;

  /// Whether the buttons may be pressed. A page that offers other answers
  /// to the same question holds them while one of its writes is under way.
  final bool enabled;

  /// Runs each write when set, in place of calling it directly.
  final GoalRowWrite? onWrite;

  @override
  ConsumerState<GoalTodayAction> createState() => _GoalTodayActionState();
}

class _GoalTodayActionState extends ConsumerState<GoalTodayAction> {
  /// Set from a tap until the surface hands this widget its answer: the
  /// write is done before the progress it changed has been read again, and
  /// the button must not offer the same entry twice in between.
  bool _saving = false;

  @override
  void didUpdateWidget(GoalTodayAction oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_saving && _signature(widget.home) != _signature(oldWidget.home)) {
      _saving = false;
    }
  }

  static (String, String?) _signature(GoalHomeRow home) => (
    home.openHabits.map((habit) => habit.habitId).join(','),
    home.doneToday?.habitId,
  );

  Future<void> _write(
    Future<GoalHabitWriteResult> Function() write, {
    bool completes = true,
  }) async {
    // Past midnight the row shows yesterday until it is read again, and a
    // write would land on the new day. A page that runs the writes checks
    // the day itself, and can act on it.
    if (widget.onWrite == null &&
        GoalWindow.dayUtc(clock.now()) != widget.today) {
      return;
    }
    final before = _signature(widget.home);
    setState(() => _saving = true);
    final result =
        await (widget.onWrite?.call(write, completes: completes) ?? write());
    if (!mounted) return;
    // Nothing will arrive to end the wait after a failed write, and nothing
    // is left to wait for when the answer came in first.
    if (result == GoalHabitWriteResult.failed ||
        _signature(widget.home) != before) {
      setState(() => _saving = false);
    }
  }

  Future<void> _logSeveral() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => GoalLogTodaySheet(
      agentId: widget.agentId,
      progress: GoalProgressView(
        today: widget.today,
        habits: widget.home.openHabits,
      ),
      onWrite: widget.onWrite,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final home = widget.home;
    final agentId = widget.agentId;
    final line = goalHomeHabitLine(messages, home);
    final held = _saving || !widget.enabled;
    final action = switch ((home.doneToday, home.openHabits)) {
      (final done?, _) => DesignSystemButton(
        key: const ValueKey('goal-today-undo'),
        label: messages.designSystemUndoLabel,
        variant: DesignSystemButtonVariant.tertiary,
        isLoading: _saving,
        onPressed: held
            ? null
            : () => _write(
                () async =>
                    await clearGoalHabitToday(
                      ref,
                      agentId: agentId,
                      habitId: done.habitId,
                    )
                    ? GoalHabitWriteResult.saved
                    : GoalHabitWriteResult.failed,
                completes: false,
              ),
      ),
      (_, [final habit]) => DesignSystemButton(
        key: const ValueKey('goal-today-done'),
        label: goalCheckOffLabel(messages, habit),
        semanticsLabel: '${goalCheckOffLabel(messages, habit)}: ${habit.name}',
        variant: widget.primary
            ? DesignSystemButtonVariant.primary
            : DesignSystemButtonVariant.secondary,
        leadingIcon: LottiIcons.confirm,
        isLoading: _saving,
        onPressed: held
            ? null
            : () => _write(
                () => markGoalHabitDoneToday(
                  ref,
                  agentId: agentId,
                  habitId: habit.habitId,
                ),
              ),
      ),
      (_, []) => null,
      _ => DesignSystemButton(
        key: const ValueKey('goal-today-log'),
        label: messages.goalLogTodayTitle,
        variant: DesignSystemButtonVariant.secondary,
        onPressed: widget.enabled ? _logSeveral : null,
      ),
    };
    if (line == null && action == null) return const SizedBox.shrink();
    final stacked =
        widget.stacked ||
        MediaQuery.textScalerOf(context).scale(1) >= TextScales.large;
    // Beside each other, the item wrapping in what the button leaves; under
    // each other once the text is large.
    return Flex(
      direction: stacked ? Axis.vertical : Axis.horizontal,
      // Stacked, it sits in a scrolling column: it takes its own height.
      mainAxisSize: stacked ? MainAxisSize.min : MainAxisSize.max,
      crossAxisAlignment: stacked
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      spacing: tokens.spacing.step3,
      children: [
        if (line != null)
          Flexible(
            fit: stacked ? FlexFit.loose : FlexFit.tight,
            // Announced when it turns into "Marked done".
            child: Semantics(
              liveRegion: home.doneToday != null,
              child: Text(
                line,
                key: const ValueKey('goal-today-item'),
                style: tokens.typography.styles.body.bodyMedium.copyWith(
                  color: tokens.colors.text.highEmphasis,
                ),
              ),
            ),
          ),
        ?action,
      ],
    );
  }
}

/// A goal's due next step with the button that marks the task done: the one
/// place it is marked done on the pages that show it as the goal's row. The
/// task then leaves the goal's open work, and the row reads the step after
/// it.
class GoalStepDue extends ConsumerStatefulWidget {
  const new({
    required this.step,
    required this.line,
    this.primary = false,
    this.enabled = true,
    this.stacked = false,
    this.onWrite,
    super.key,
  });

  /// As [GoalTodayAction.stacked].
  final bool stacked;

  final Task step;

  /// The step in words, as the row already says it.
  final String line;
  final bool primary;

  /// As [GoalTodayAction.enabled].
  final bool enabled;

  /// As [GoalTodayAction.onWrite].
  final GoalRowWrite? onWrite;

  @override
  ConsumerState<GoalStepDue> createState() => _GoalStepDueState();
}

class _GoalStepDueState extends ConsumerState<GoalStepDue> {
  bool _saving = false;

  /// Whether the write went through, so only the row reading again is
  /// still awaited.
  bool _written = false;

  /// The step as it stood at the tap.
  Task? _marked;

  @override
  void didUpdateWidget(GoalStepDue oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Another step, or this one read again after the write and still here
    // (reopened elsewhere meanwhile): it can be marked again.
    if (widget.step.meta.id != oldWidget.step.meta.id ||
        (_written && widget.step != oldWidget.step)) {
      _saving = false;
      _written = false;
    }
  }

  Future<void> _done() async {
    final marked = widget.step;
    setState(() {
      _saving = true;
      _marked = marked;
    });
    Future<GoalHabitWriteResult> write() => markGoalNextStepDone(ref, marked);
    final result =
        await (widget.onWrite?.call(write, completes: true) ?? write());
    // A step tapped since has its own write under way, and its own wait.
    if (!mounted || !identical(_marked, marked)) return;
    // Written, the row reads again and this step goes. Nothing else ends
    // the wait after a failed write, and nothing is left to wait for when
    // the step was already read again meanwhile.
    final waits =
        result != GoalHabitWriteResult.failed && widget.step == _marked;
    setState(() {
      _written = waits;
      if (!waits) _saving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final stacked =
        widget.stacked ||
        MediaQuery.textScalerOf(context).scale(1) >= TextScales.large;
    return Flex(
      direction: stacked ? Axis.vertical : Axis.horizontal,
      mainAxisSize: stacked ? MainAxisSize.min : MainAxisSize.max,
      crossAxisAlignment: stacked
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      spacing: tokens.spacing.step3,
      children: [
        Flexible(
          fit: stacked ? FlexFit.loose : FlexFit.tight,
          // Whole, never cut: it is the one thing to do next.
          child: Text(
            widget.line,
            key: const ValueKey('unified-goal-row-step'),
            style: tokens.typography.styles.body.bodySmall.copyWith(
              color: tokens.colors.text.highEmphasis,
            ),
          ),
        ),
        DesignSystemButton(
          key: const ValueKey('goal-step-done'),
          label: messages.goalHabitCheckOffAction,
          semanticsLabel:
              '${messages.goalHabitCheckOffAction}: '
              '${widget.step.data.title}',
          variant: widget.primary
              ? DesignSystemButtonVariant.primary
              : DesignSystemButtonVariant.secondary,
          leadingIcon: LottiIcons.confirm,
          isLoading: _saving,
          onPressed: _saving || !widget.enabled ? null : _done,
        ),
      ],
    );
  }
}

/// The top of a goal's own page: how its period stands and what it asks for
/// today, with the same Done and Undo as its row on the Goals page
/// ([goalHomeRowProvider] is the one reading behind both).
///
/// Renders nothing — not even its gap — for a goal with no single count and
/// nothing to record today; an earlier day is then in the bar's **+**.
class GoalTodayCard extends ConsumerWidget {
  const new({required this.agentId, super.key});

  final String agentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final home = ref.watch(goalHomeRowProvider(agentId)).row;
    final count = home.count;
    final hasAction = home.doneToday != null || home.openHabits.isNotEmpty;
    // A goal with a habit can always be told about an earlier day, also
    // once today is settled.
    // The reading the row above was placed from, so nothing is read twice.
    final hasHabit =
        ref
            .watch(
              goalAgentProgressViewForSpanProvider(
                goalHomeProgressRequest(agentId),
              ),
            )
            .value
            ?.habits
            .isNotEmpty ??
        false;
    if (count == null && !hasAction) {
      return const SizedBox.shrink();
    }
    return Padding(
      // The gap travels with the card: absent, it leaves no hole.
      padding: EdgeInsets.only(top: tokens.spacing.cardItemSpacing),
      child: DesignSystemSectionCard(
        key: const ValueKey('goal-today-card'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: tokens.spacing.step3,
          children: [
            if (count != null)
              Wrap(
                spacing: tokens.spacing.step3,
                runSpacing: tokens.spacing.step2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: goalHomeSlots(
                  context,
                  count: count,
                  openToday: home.openHabits.isNotEmpty,
                ),
              ),
            if (hasAction)
              GoalTodayAction(
                agentId: agentId,
                home: home,
                today: GoalWindow.dayUtc(ref.watch(habitsNowProvider)()),
                primary: true,
              ),
            // Yesterday and the days before it, for a habit told late: the
            // buttons above only ever record today.
            if (hasHabit)
              DesignSystemButton(
                key: const ValueKey('goal-today-earlier-day'),
                label: context.messages.goalEarlierDayAction,
                leadingIcon: LottiIcons.calendar,
                variant: DesignSystemButtonVariant.tertiary,
                size: DesignSystemButtonSize.dense,
                alignsLabelToLeadingEdge: true,
                onPressed: () => showGoalEarlierDaysSheet(
                  context: context,
                  agentId: agentId,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
