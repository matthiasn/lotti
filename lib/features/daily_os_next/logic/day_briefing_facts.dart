import 'package:collection/collection.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/daily_os_next/logic/day_agenda_order.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_plan_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_timeline_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_due_tasks.dart';
import 'package:lotti/features/daily_os_next/logic/day_goals.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/state/goal_progress_view.dart';

/// How many tasks the briefing is told about: the due ones first.
const dayBriefingMaxTasks = 12;

/// How many checklist items of one task the briefing is told about.
const dayBriefingMaxChecklistItems = 8;

/// One task as the day briefing knows it: its title and latest status, when
/// it is planned and due, the minutes worked on it this day and in all beside
/// its estimate, the one line its own agent last said about it, and its
/// checklist items by title.
typedef DayBriefingTask = ({
  String id,
  String title,
  String status,
  String priority,
  bool dueToday,
  bool focus,
  DateTime? due,
  DateTime? plannedAt,
  int? plannedMinutes,
  int spentMinutes,
  int totalMinutes,
  int estimateMinutes,
  String? agentLine,
  List<String> openItems,
  List<String> checkedToday,
});

/// One goal as the day briefing knows it: its title and whether the day met
/// it, and — today only — what it still asks for: the habits open today by
/// name, how far its period is ("1 of 3"), whether it is behind, its next
/// step, and the minute of the day its habits ask to be shown from.
typedef DayBriefingGoal = ({
  String id,
  String title,
  bool met,
  bool needsYou,
  bool behind,
  List<String> openToday,
  ({int done, int target})? count,
  ({String title, bool dueToday})? nextStep,
  int? shownFrom,
});

/// What the day briefing's model may know about a day: titles, statuses,
/// minutes and counts, nothing more.
///
/// The type is the privacy boundary. Nothing here can hold an entry's text,
/// a transcript, a recording or a meeting's notes, so neither can the prompt
/// built from it: tasks give only what [DayBriefingTask] lists, among it the
/// one line their agent wrote for their card, never its report; time only its
/// minutes per task and category (never a block's title, which falls back to
/// an entry's first line), checklists only their items' titles, goals only
/// what [DayBriefingGoal] lists: titles, names and counts.
class DayBriefingFacts {
  const new({
    required this.day,
    required this.now,
    required this.tasks,
    required this.plan,
    required this.minutesByCategory,
    required this.goals,
  });

  /// The facts of [day] as they stand at [now].
  ///
  /// [due] is the agenda's grouping of the day's due tasks; [otherTasks]
  /// the planned and worked-on tasks loaded by id; [checklists] their
  /// checklist items by task id. [goalsToday] is what the goals ask for
  /// today, as the Goals page places them: empty for a day that is not
  /// today. [totals] and [agentLines] are by task id, [shownFrom] by goal.
  factory of({
    required DateTime day,
    required DateTime now,
    required DayDueTasks due,
    required List<Task> otherTasks,
    required DraftPlan draft,
    required List<TimeBlock> actual,
    required DayGoals goals,
    required Map<String, List<ChecklistItem>> checklists,
    String? focusTaskId,
    List<GoalHomeEntry> goalsToday = const [],
    Map<String, ({int spent, int estimate})> totals = const {},
    Map<String, String> agentLines = const {},
    Map<String, int> shownFrom = const {},
    bool namesPrivate = true,
  }) {
    final today = {for (final entry in goalsToday) entry.agentId: entry};
    final spentByTask = <String, int>{};
    final minutesByCategory = <String, int>{};
    for (final block in actual) {
      // Only time already spent: a meeting later today is not recorded yet.
      final end = block.end.isAfter(now) ? now : block.end;
      final minutes = end.difference(block.start).inMinutes;
      if (minutes <= 0) continue;
      minutesByCategory.update(
        block.category.name,
        (sum) => sum + minutes,
        ifAbsent: () => minutes,
      );
      if (block.taskId case final taskId?) {
        spentByTask.update(
          taskId,
          (sum) => sum + minutes,
          ifAbsent: () => minutes,
        );
      }
    }
    final plannedByTask = <String, int>{
      for (final item in draft.agendaItems)
        if ((item.taskId, item.totalEstimateMinutes) case (
          final id?,
          final minutes?,
        ))
          id: minutes,
    };
    final plannedAt = {
      for (final (:item, :start) in agendaItemsByStart(draft).reversed)
        ?item.taskId: ?start,
    };
    final dueIds = {
      for (final task in [...due.notDone, ...due.done]) task.meta.id,
    };
    final relevant = <String, Task>{
      for (final task in [...due.notDone, ...due.done, ...otherTasks])
        task.meta.id: task,
    };
    final briefed = relevantTasks(
      due: due,
      otherTasks: otherTasks,
      focusTaskId: focusTaskId,
    );
    bool sameDay(DateTime? at) =>
        at != null &&
        at.year == day.year &&
        at.month == day.month &&
        at.day == day.day;
    return DayBriefingFacts(
      day: day,
      now: now,
      tasks: [
        for (final task in briefed)
          (
            id: task.meta.id,
            title: task.data.title,
            status: task.data.status.toDbString,
            priority: task.data.priority.short,
            dueToday: dueIds.contains(task.meta.id),
            focus: task.meta.id == focusTaskId,
            due: task.data.due,
            plannedAt: plannedAt[task.meta.id],
            plannedMinutes: plannedByTask[task.meta.id],
            spentMinutes: spentByTask[task.meta.id] ?? 0,
            totalMinutes: totals[task.meta.id]?.spent ?? 0,
            estimateMinutes: totals[task.meta.id]?.estimate ?? 0,
            agentLine: agentLines[task.meta.id],
            openItems: [
              for (final item
                  in checklists[task.meta.id] ?? const <ChecklistItem>[])
                if (!item.data.isChecked && !item.data.isArchived)
                  item.data.title,
            ].take(dayBriefingMaxChecklistItems).toList(),
            checkedToday: [
              for (final item
                  in checklists[task.meta.id] ?? const <ChecklistItem>[])
                if (item.data.isChecked &&
                    sameDay(item.data.checkedAt?.toLocal()))
                  item.data.title,
            ].take(dayBriefingMaxChecklistItems).toList(),
          ),
      ],
      plan: [
        for (final item in draft.agendaItems)
          (
            // A task's own title; a block of no task keeps the plan's label.
            title: relevant[item.taskId]?.data.title ?? item.title,
            minutes: item.totalEstimateMinutes,
            done: item.state == AgendaItemState.done,
          ),
      ],
      minutesByCategory: minutesByCategory,
      goals: [
        for (final goal in [...goals.open, ...goals.achieved])
          (
            id: goal.agentId,
            title: goal.title,
            met: dayGoalAchieved(goal),
            needsYou: today[goal.agentId]?.row.needsYou ?? false,
            behind: today[goal.agentId]?.behind ?? false,
            openToday: [
              for (final habit
                  in today[goal.agentId]?.row.openHabits ??
                      const <GoalHabitProgressView>[])
                habit.name,
            ],
            count: switch (today[goal.agentId]?.row.count) {
              null => null,
              final count => (done: count.done, target: count.target),
            },
            nextStep: switch (today[goal.agentId]?.row) {
              GoalHomeRow(:final nextStep?, :final nextStepDue)
                  when namesPrivate || nextStep.meta.private != true =>
                (
                  title: nextStep.data.title,
                  dueToday: nextStepDue,
                ),
              _ => null,
            },
            shownFrom: shownFrom[goal.agentId],
          ),
      ],
    );
  }

  /// The tasks a briefing names, at most [dayBriefingMaxTasks]: the focus
  /// first, so the cap never drops it, then what is due, then the rest.
  static List<Task> relevantTasks({
    required DayDueTasks due,
    required List<Task> otherTasks,
    String? focusTaskId,
  }) {
    final all = <String, Task>{
      for (final task in [...due.notDone, ...due.done, ...otherTasks])
        task.meta.id: task,
    };
    final focus = all.remove(focusTaskId);
    return [?focus, ...all.values].take(dayBriefingMaxTasks).toList();
  }

  final DateTime day;
  final DateTime now;
  final List<DayBriefingTask> tasks;
  final List<({String title, int? minutes, bool done})> plan;
  final Map<String, int> minutesByCategory;
  final List<DayBriefingGoal> goals;

  /// Nothing due, planned, recorded or aimed at: nothing to brief.
  bool get isEmpty =>
      tasks.isEmpty &&
      plan.isEmpty &&
      minutesByCategory.isEmpty &&
      goals.isEmpty;

  /// The facts as the prompt carries them. Tasks and goals are numbered from
  /// 1, which is how the answer names them: no id goes along.
  Map<String, Object?> toJson() => {
    'day': _date(day),
    'now': '${_date(now)}T${_time(now)}',
    'tasks': [
      for (final (index, task) in tasks.indexed)
        {
          'task': index + 1,
          'title': task.title,
          'status': task.status,
          'priority': task.priority,
          'dueToday': task.dueToday,
          if (task.focus) 'focus': true,
          if (task.due case final due?) 'due': _date(due),
          if (task.plannedAt case final at?) 'plannedAt': _time(at),
          'plannedMinutes': ?task.plannedMinutes,
          'spentMinutesToday': task.spentMinutes,
          if (task.totalMinutes > 0) 'spentMinutesInAll': task.totalMinutes,
          if (task.estimateMinutes > 0) 'estimateMinutes': task.estimateMinutes,
          'itsAgentSays': ?task.agentLine,
          if (task.openItems.isNotEmpty) 'openChecklistItems': task.openItems,
          if (task.checkedToday.isNotEmpty)
            'checkedOffToday': task.checkedToday,
        },
    ],
    'plan': [
      for (final item in plan)
        {'title': item.title, 'minutes': ?item.minutes, 'done': item.done},
    ],
    'minutesRecordedByCategory': minutesByCategory,
    'minutesRecordedTotal': minutesByCategory.values.sum,
    'goals': [
      for (final (index, goal) in goals.indexed)
        {
          'goal': index + 1,
          'title': goal.title,
          'metToday': goal.met,
          if (goal.needsYou) 'needsYouToday': true,
          if (goal.behind) 'behind': true,
          if (goal.openToday.isNotEmpty) 'openToday': goal.openToday,
          if (goal.count case final count?) ...{
            'doneThisPeriod': count.done,
            'targetThisPeriod': count.target,
          },
          if (goal.nextStep case final step?)
            'nextStep': {'title': step.title, 'dueToday': step.dueToday},
          if (goal.shownFrom case final from?)
            'worthRaisingFrom': '${_two(from ~/ 60)}:${_two(from % 60)}',
        },
    ],
  };

  static String _two(int value) => value.toString().padLeft(2, '0');

  static String _time(DateTime at) => '${_two(at.hour)}:${_two(at.minute)}';

  static String _date(DateTime at) =>
      '${at.year}-${_two(at.month)}-${_two(at.day)}';
}
