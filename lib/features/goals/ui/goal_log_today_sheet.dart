import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/goals/service/goal_habit_completion_service.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Shared submission path for Today and the goal's logging sheet.
/// Derive the date on tap and leave the current content on screen until
/// the updated progress arrives.
Future<GoalHabitWriteResult> markGoalHabitDoneToday(
  WidgetRef ref, {
  required String agentId,
  required String habitId,
}) async {
  final context = ref.context;
  GoalHabitWriteResult result;
  try {
    result = await ref
        .read(goalHabitCompletionServiceProvider)
        .markDoneIfOpen(
          agentId: agentId,
          habitId: habitId,
          day: GoalWindow.dayUtc(clock.now()),
        );
  } on Object {
    result = GoalHabitWriteResult.failed;
  }
  if (!context.mounted) return result;
  if (result != GoalHabitWriteResult.failed) {
    ref
      ..invalidate(goalAgentProgressViewProvider(agentId))
      ..invalidate(goalAgentProgressViewForSpanProvider);
  } else {
    ScaffoldMessenger.maybeOf(context)?.showDesignSystemToast(
      tone: DesignSystemToastTone.error,
      title: context.messages.saveFailedRetry,
      replaceCurrent: true,
    );
  }
  return result;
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
    super.key,
  });

  final String agentId;
  final GoalProgressView progress;
  // The overview owns both live outcomes and pending saves when it
  // presents the sheet. Detail uses the local confirmation below.
  final Set<String> recordedHabitIds;
  final Future<GoalHabitWriteResult> Function(String)? onMarkDone;

  @override
  ConsumerState<GoalLogTodaySheet> createState() => _GoalLogTodaySheetState();
}

class _GoalLogTodaySheetState extends ConsumerState<GoalLogTodaySheet> {
  final Set<String> _saving = {};
  final Set<String> _recorded = {};
  final Set<String> _alreadyRecorded = {};
  Timer? _midnightTimer;

  bool _settled(String id) =>
      widget.recordedHabitIds.contains(id) || _alreadyRecorded.contains(id);

  @override
  void initState() {
    super.initState();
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

  bool _doneToday(GoalHabitProgressView habit) {
    final today = widget.progress.today;
    if (_recorded.contains(habit.habitId)) return true;
    return habit.days.any(
      (entry) => entry.day == today && entry.hasValue,
    );
  }

  Future<void> _markDone(GoalHabitProgressView habit) async {
    if (_saving.contains(habit.habitId) ||
        _settled(habit.habitId) ||
        _doneToday(habit)) {
      return;
    }
    setState(() => _saving.add(habit.habitId));
    final onMarkDone = widget.onMarkDone;
    final result = await (onMarkDone != null
        ? onMarkDone(habit.habitId)
        : markGoalHabitDoneToday(
            ref,
            agentId: widget.agentId,
            habitId: habit.habitId,
          ));
    if (!mounted) return;
    setState(() {
      _saving.remove(habit.habitId);
      if (onMarkDone == null) {
        if (result == GoalHabitWriteResult.saved) _recorded.add(habit.habitId);
        if (result == GoalHabitWriteResult.alreadyRecorded) {
          _alreadyRecorded.add(habit.habitId);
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
                  if (_settled(habit.habitId))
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
                  else if (_doneToday(habit))
                    Semantics(
                      label: context.messages.completeHabitSuccessButton,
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
                      label: context.messages.goalHabitCheckOffAction,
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
                      metric.name,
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
