import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_focus_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goals_provider.dart';

/// Where one day stands, for its readout: its one thing (null when none is
/// set, or when [dayFocusVisible] keeps it out of sight), its task's id and whether that is done, and
/// how many of its due tasks and goals are done.
typedef DayTally = ({
  String? focusTitle,
  String? focusTaskId,
  bool focusDone,
  int dueDone,
  int dueTotal,
  int goalsDone,
  int goalsTotal,
});

/// The [DayTally] of the local day `date`, from the same providers the
/// agenda's one thing, due tasks and goals show, so the readout and the
/// agenda never disagree. A part still loading counts as empty.
final ProviderFamily<DayTally, DateTime> dayTallyProvider = Provider.autoDispose
    .family<DayTally, DateTime>((ref, date) {
      final watched = ref.watch(dayFocusProvider(date)).value;
      final focus = watched != null && watchDayFocusVisible(ref.watch, watched)
          ? watched
          : null;
      final due = ref.watch(dayDueTasksProvider(date)).value;
      final goals = ref.watch(dayGoalsProvider(date)).value;
      final dueDone = due?.done.length ?? 0;
      final goalsDone = goals?.achieved.length ?? 0;
      return (
        focusTitle: focus == null
            ? null
            : focus.task?.data.title ?? focus.item.title,
        focusTaskId: focus?.item.taskId,
        focusDone: focus?.task?.data.status is TaskDone,
        dueDone: dueDone,
        dueTotal: dueDone + (due?.notDone.length ?? 0),
        goalsDone: goalsDone,
        goalsTotal: goalsDone + (goals?.open.length ?? 0),
      );
    });
