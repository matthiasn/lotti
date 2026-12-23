import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/habit_completion_record.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/features/goals/ui/unified/goal_reading_words.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/habits/ui/habit_outcome_words.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Shared submission path for Today and the goal's logging sheet.
/// Derive the date on tap and leave the current content on screen until
/// the updated progress arrives.
Future<GoalHabitWriteResult> markGoalHabitDoneToday(
  WidgetRef ref, {
  required String agentId,
  required String habitId,
}) => markGoalHabitDone(
  ref,
  agentId: agentId,
  habitId: habitId,
  day: GoalWindow.dayUtc(clock.now()),
);

/// Marks [habitId] done for [day] when the day is still open: the one write
/// behind Mark done on every goal surface, today's and an earlier day's, and
/// the one an accepted proposal of the goal's coach runs. A failure says so.
Future<GoalHabitWriteResult> markGoalHabitDone(
  WidgetRef ref, {
  required String agentId,
  required String habitId,
  required DateTime day,
}) async {
  final context = ref.context;
  GoalHabitWriteResult result;
  try {
    result = await ref
        .read(goalHabitCompletionServiceProvider)
        .markDoneIfOpen(agentId: agentId, habitId: habitId, day: day);
  } on Object {
    result = GoalHabitWriteResult.failed;
  }
  if (!context.mounted) return result;
  _afterTodayWrite(
    ref,
    agentId: agentId,
    saved: result != GoalHabitWriteResult.failed,
  );
  return result;
}

/// Takes back today's outcome of [habitId]: the Undo beside a row that was
/// just marked done. Returns whether the day is open again.
Future<bool> clearGoalHabitToday(
  WidgetRef ref, {
  required String agentId,
  required String habitId,
}) => clearGoalHabitDay(
  ref,
  agentId: agentId,
  habitId: habitId,
  day: GoalWindow.dayUtc(clock.now()),
);

/// Takes back [day]'s outcome of [habitId]. Returns whether the day is open
/// again; a failure says so.
Future<bool> clearGoalHabitDay(
  WidgetRef ref, {
  required String agentId,
  required String habitId,
  required DateTime day,
}) async {
  final context = ref.context;
  bool cleared;
  try {
    cleared = await ref
        .read(goalHabitCompletionServiceProvider)
        .record(
          agentId: agentId,
          habitId: habitId,
          day: day,
          outcome: HabitCompletionType.open,
        );
  } on Object {
    cleared = false;
  }
  if (!context.mounted) return cleared;
  _afterTodayWrite(ref, agentId: agentId, saved: cleared);
  return cleared;
}

/// Settles today for [habitId] without counting it: the day is skipped,
/// the period's count stays as it is. Only an open day is skipped; one that
/// already has an outcome keeps it and answers `alreadyRecorded`.
Future<GoalHabitWriteResult> skipGoalHabitToday(
  WidgetRef ref, {
  required String agentId,
  required String habitId,
}) async {
  final context = ref.context;
  GoalHabitWriteResult result;
  try {
    result = await ref
        .read(goalHabitCompletionServiceProvider)
        .skipIfOpen(
          agentId: agentId,
          habitId: habitId,
          day: GoalWindow.dayUtc(clock.now()),
        );
  } on Object {
    result = GoalHabitWriteResult.failed;
  }
  if (!context.mounted) return result;
  _afterTodayWrite(
    ref,
    agentId: agentId,
    saved: result != GoalHabitWriteResult.failed,
  );
  return result;
}

/// How a page runs a write of a row's own button: it calls `write` itself,
/// can hold its other answers meanwhile, and learns how it ended.
/// `completes` is false for an Undo, which opens the day again.
typedef GoalRowWrite = Future<GoalHabitWriteResult> Function(
  Future<GoalHabitWriteResult> Function() write, {
  required bool completes,
});

/// Sets [step], a goal's next step, to done, as its own page would. The
/// goal's tasks are read again by the change itself. Answers
/// `alreadyRecorded` for a task that was done or rejected before this
/// write reached it: it is no open step any more, and it is left as it is.
/// A failure says so.
Future<GoalHabitWriteResult> markGoalNextStepDone(
  WidgetRef ref,
  Task step,
) async {
  final context = ref.context;
  Task? stored;
  var settled = false;
  try {
    stored = await ref.read(journalRepositoryProvider).updateTask(
      step.meta.id,
      (data) {
        // As `goalTaskIsOpen`: neither done nor rejected.
        settled = data.status is TaskDone || data.status is TaskRejected;
        return settled ? data : data.withStatus(taskStatusFromString('DONE'));
      },
    );
  } on Object {
    stored = null;
  }
  if (stored == null && context.mounted) {
    ScaffoldMessenger.maybeOf(context)?.showDesignSystemToast(
      tone: DesignSystemToastTone.error,
      title: context.messages.saveFailedRetry,
      replaceCurrent: true,
    );
  }
  if (stored == null) return GoalHabitWriteResult.failed;
  return settled
      ? GoalHabitWriteResult.alreadyRecorded
      : GoalHabitWriteResult.saved;
}

/// Re-reads the goal's progress after a write that went through, and says so
/// when it did not.
void _afterTodayWrite(
  WidgetRef ref, {
  required String agentId,
  required bool saved,
}) {
  if (saved) {
    ref
      ..invalidate(goalAgentProgressViewProvider(agentId))
      ..invalidate(goalAgentProgressViewForSpanProvider);
    return;
  }
  final context = ref.context;
  ScaffoldMessenger.maybeOf(context)?.showDesignSystemToast(
    tone: DesignSystemToastTone.error,
    title: context.messages.saveFailedRetry,
    replaceCurrent: true,
  );
}

/// The banner CTA's capture surface: one row per loggable dimension of the
/// goal, so "Log today" performs the verb it names instead of navigating.
///
/// Habit dimensions get a one-tap Mark done through the shared
/// [GoalHabitCompletionService] path (privacy, sync and reminders included);
/// data dimensions are listed read-only with their update source, so the
/// sheet never pretends a health import can be typed in here.
class GoalLogTodaySheet extends ConsumerStatefulWidget {
  const new({
    required this.agentId,
    required this.progress,
    this.recordedHabitIds = const {},
    this.onMarkDone,
    this.onWrite,
    super.key,
  });

  final String agentId;
  final GoalProgressView progress;
  // The overview owns both live outcomes and pending saves when it
  // presents the sheet. Detail follows the habits controller directly.
  final Set<String> recordedHabitIds;
  final Future<GoalHabitWriteResult> Function(String)? onMarkDone;

  /// Runs the sheet's own write when set, for a page that follows what was
  /// written from it. Unlike [onMarkDone] the sheet still writes and keeps
  /// its own state.
  final GoalRowWrite? onWrite;

  @override
  ConsumerState<GoalLogTodaySheet> createState() => _GoalLogTodaySheetState();
}

enum _TodayStatus { open, recorded, done }

class _GoalLogTodaySheetState extends ConsumerState<GoalLogTodaySheet> {
  final Set<String> _saving = {};
  final _local = <String, _TodayStatus>{};
  var _winners = <String, HabitCompletionRecord>{};
  Timer? _midnightTimer;

  @override
  void initState() {
    super.initState();
    if (widget.onMarkDone == null) {
      // The detail page already keeps this controller alive. Keep the
      // initial progress until a winning edit (including a clear) arrives.
      ref.listenManual(
        habitsControllerProvider.select((state) => state.habitCompletions),
        (_, records) {
          final winners = {
            for (final record in records)
              if (GoalWindow.dayUtc(record.dateFrom) == widget.progress.today)
                record.habitId: record,
          };
          setState(() {
            _local.removeWhere((id, _) => _winners[id] != winners[id]);
            _winners = winners;
          });
        },
        fireImmediately: true,
      );
    }
    // The sheet is a snapshot of ONE day. When the local day rolls over,
    // its rows, date label and recorded set all describe yesterday — close
    // it rather than let a stale surface offer misleading state (the detail
    // page behind it refreshes at the same boundary).
    final now = clock.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    _midnightTimer = Timer(nextMidnight.difference(now), () {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();
    super.dispose();
  }

  _TodayStatus _status(GoalHabitProgressView habit) {
    final id = habit.habitId;
    if (widget.recordedHabitIds.contains(id)) return _TodayStatus.recorded;
    if (_local[id] case final status?) return status;
    final winner = _winners[id];
    final day = habit.days
        .where((d) => d.day == widget.progress.today)
        .firstOrNull;
    if (winner == null && (day?.hasValue ?? false)) return _TodayStatus.done;
    // A null outcome on a winning row explicitly reopens the day.
    return switch (winner == null
        ? day?.habitCompletionType
        : winner.completionType) {
      HabitCompletionType.success => _TodayStatus.done,
      HabitCompletionType.skip ||
      HabitCompletionType.fail => _TodayStatus.recorded,
      HabitCompletionType.open || null => _TodayStatus.open,
    };
  }

  Future<void> _markDone(GoalHabitProgressView habit) async {
    if (_saving.contains(habit.habitId) ||
        _status(habit) != _TodayStatus.open) {
      return;
    }
    final before = _winners[habit.habitId];
    setState(() => _saving.add(habit.habitId));
    final onMarkDone = widget.onMarkDone;
    Future<GoalHabitWriteResult> write() => markGoalHabitDoneToday(
      ref,
      agentId: widget.agentId,
      habitId: habit.habitId,
    );
    final result = await (onMarkDone != null
        ? onMarkDone(habit.habitId)
        : widget.onWrite?.call(write, completes: true) ?? write());
    if (!mounted) return;
    setState(() {
      _saving.remove(habit.habitId);
      if (onMarkDone == null && before == _winners[habit.habitId]) {
        if (result == GoalHabitWriteResult.saved) {
          _local[habit.habitId] = _TodayStatus.done;
        }
        if (result == GoalHabitWriteResult.alreadyRecorded) {
          _local[habit.habitId] = _TodayStatus.recorded;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dateLabel = DateFormat.MMMMEEEEd(
      locale,
    ).format(widget.progress.today);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(tokens.spacing.cardPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.messages.goalLogTodayTitle,
              style: tokens.typography.styles.subtitle.subtitle1.copyWith(
                color: tokens.colors.text.highEmphasis,
              ),
            ),
            SizedBox(height: tokens.spacing.step1),
            Text(
              dateLabel,
              style: tokens.typography.styles.others.caption.copyWith(
                color: tokens.colors.text.lowEmphasis,
              ),
            ),
            SizedBox(height: tokens.spacing.step4),
            for (final habit in widget.progress.habits) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      habit.name,
                      style: tokens.typography.styles.body.bodyMedium.copyWith(
                        color: tokens.colors.text.highEmphasis,
                      ),
                    ),
                  ),
                  SizedBox(width: tokens.spacing.step3),
                  if (_status(habit) == _TodayStatus.recorded)
                    Flexible(
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          context.messages.goalTodayRecorded,
                          style: tokens.typography.styles.body.bodySmall
                              .copyWith(
                                color: tokens.colors.text.mediumEmphasis,
                              ),
                        ),
                      ),
                    )
                  else if (_status(habit) == _TodayStatus.done)
                    Semantics(
                      label:
                          '${habitOutcomeLabel(
                            context.messages,
                            HabitCompletionType.success,
                            isMedicine: habit.isMedicine,
                          )}: ${habit.name}',
                      child: Icon(
                        LottiIcons.confirmCircled,
                        key: ValueKey('goal-log-today-done-${habit.habitId}'),
                        size: IconSizes.s,
                        color: tokens.colors.alert.success.defaultColor,
                      ),
                    )
                  else
                    DesignSystemButton(
                      key: ValueKey('goal-log-today-mark-${habit.habitId}'),
                      label: goalCheckOffLabel(context.messages, habit),
                      semanticsLabel:
                          '${goalCheckOffLabel(context.messages, habit)}: '
                          '${habit.name}',
                      onPressed: _saving.contains(habit.habitId)
                          ? null
                          : () => _markDone(habit),
                      variant: DesignSystemButtonVariant.secondary,
                      size: DesignSystemButtonSize.dense,
                      leadingIcon: LottiIcons.confirm,
                    ),
                ],
              ),
              SizedBox(height: tokens.spacing.step3),
            ],
            for (final metric in widget.progress.metrics) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      goalMetricName(context.messages, metric),
                      style: tokens.typography.styles.body.bodyMedium.copyWith(
                        color: tokens.colors.text.mediumEmphasis,
                      ),
                    ),
                  ),
                  SizedBox(width: tokens.spacing.step3),
                  Text(
                    context.messages.goalLogTodayLinkedHint,
                    style: tokens.typography.styles.others.caption.copyWith(
                      color: tokens.colors.text.lowEmphasis,
                    ),
                  ),
                ],
              ),
              SizedBox(height: tokens.spacing.step3),
            ],
          ],
        ),
      ),
    );
  }
}
