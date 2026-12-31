import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/day_briefing_data.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_briefing_writer.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_plan_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_briefing_facts.dart';
import 'package:lotti/features/daily_os_next/logic/day_goal_hours.dart';
import 'package:lotti/features/daily_os_next/state/actual_time_blocks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goals_provider.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/task_progress_controller.dart';
import 'package:lotti/utils/consts.dart';

/// Writes a briefing from a day's facts, in the language with the given
/// code: the planner profile's thinking model, through [writeDayBriefing].
typedef DayBriefingWrite = Future<DayBriefingData> Function(
  DayBriefingFacts facts, {
  required String languageCode,
  required bool mayNamePrivate,
});

/// Raised when no model is set up for the planner to brief with.
class DayBriefingNoModelException implements Exception {
  const new();
}

final Provider<DayBriefingWrite> dayBriefingWriterProvider =
    Provider<DayBriefingWrite>(
      (ref) => (facts, {required languageCode, required mayNamePrivate}) async {
        final setup = await ref.read(
          agentResolvedSetupProvider(dailyOsPlannerAgentId).future,
        );
        final profile = setup?.profile;
        if (profile == null) throw const DayBriefingNoModelException();
        return writeDayBriefing(
          repository: ref.read(cloudInferenceRepositoryProvider),
          profile: profile,
          facts: facts,
          languageCode: languageCode,
          mayNamePrivate: mayNamePrivate,
        );
      },
      name: 'dayBriefingWriterProvider',
    );

/// The briefing last written for a day, on this device or another; null when
/// there is none.
final FutureProviderFamily<DayBriefingEntity?, DateTime> dayBriefingProvider =
    FutureProvider.autoDispose.family<DayBriefingEntity?, DateTime>((
      ref,
      day,
    ) async {
      ref.watch(agentUpdateStreamProvider(dailyOsPlannerAgentId));
      final stored = await ref
          .watch(agentRepositoryProvider)
          .getEntity(dayBriefingEntityId(dayAgentIdForDate(day)));
      return stored is DayBriefingEntity && stored.deletedAt == null
          ? stored
          : null;
    }, name: 'dayBriefingProvider');

/// Whether a day's briefing is unfolded on the Agenda, whether it is being
/// written, and why the last try failed.
typedef DayBriefingState = ({bool open, bool writing, Object? error});

/// How long writing waits for the goals to be read.
const _goalsWait = Duration(seconds: 10);

/// Keep-alive per day, so a briefing is finished and stored when the user
/// leaves the day meanwhile.
final NotifierProviderFamily<DayBriefingController, DayBriefingState, DateTime>
dayBriefingControllerProvider =
    NotifierProvider.family<DayBriefingController, DayBriefingState, DateTime>(
      DayBriefingController.new,
      name: 'dayBriefingControllerProvider',
    );

/// Writes a day's briefing when asked, from what is known about the day at
/// that moment, and stores it with the day.
class DayBriefingController extends Notifier<DayBriefingState> {
  new(this._day);

  final DateTime _day;

  /// The read-aloud utterance id of [day]'s written briefing.
  static String speechSourceIdFor(DateTime day) =>
      'day-briefing-report:${DateFormat('yyyy-MM-dd').format(day)}';

  @override
  DayBriefingState build() {
    // What is being read out can name what was just hidden. The voice goes on
    // when the page is left, so this listens on the container: a listener of
    // its own would pause with nothing watching this controller.
    final private = ref.container.listen(configFlagProvider(privateFlag), (
      before,
      next,
    ) {
      if ((before?.value ?? false) && next.value == false) {
        ref
            .read(ttsPlaybackControllerProvider.notifier)
            .stop(sourceId: speechSourceIdFor(_day))
            .ignore();
      }
    });
    ref.onDispose(private.close);
    return (open: false, writing: false, error: null);
  }

  /// Folds the briefing, or unfolds it. Opening a day that has none asks for
  /// one: nothing is written before that tap.
  Future<void> toggle({
    required DraftPlan draft,
    required String languageCode,
    String? focusTaskId,
  }) async {
    final open = !state.open;
    state = (open: open, writing: state.writing, error: state.error);
    if (!open) return;
    await write(
      draft: draft,
      languageCode: languageCode,
      focusTaskId: focusTaskId,
      onlyIfMissing: true,
    );
  }

  /// Gathers the day's facts, has them briefed and stores the answer. The
  /// briefing there is stays until then, and stays when writing fails. With
  /// [onlyIfMissing] a day that has one keeps it.
  Future<void> write({
    required DraftPlan draft,
    required String languageCode,
    String? focusTaskId,
    bool onlyIfMissing = false,
  }) async {
    if (state.writing) return;
    state = (open: state.open, writing: true, error: null);
    // Held while it works: the page that asked may be left meanwhile.
    final reading = ref.container.listen(dayBriefingProvider(_day), (_, _) {});
    Object? failure;
    try {
      // A read that failed is tried again, not answered from its failure.
      if (reading.read().hasError) ref.invalidate(dayBriefingProvider(_day));
      final stored = await ref.read(dayBriefingProvider(_day).future);
      if (stored != null && onlyIfMissing) return;
      final showsPrivate = await ref
          .read(journalDbProvider)
          .getConfigFlag(privateFlag);
      final facts = await _facts(
        showsPrivate: showsPrivate,
        draft: draft,
        focusTaskId: focusTaskId,
      );
      // Nothing to brief, nothing sent.
      if (facts.isEmpty) return;
      final data = await ref.read(dayBriefingWriterProvider)(
        facts,
        languageCode: languageCode,
        mayNamePrivate: showsPrivate,
      );
      final dayId = dayAgentIdForDate(_day);
      final id = dayBriefingEntityId(dayId);
      final now = clock.now();
      // Read again: another device can have written one meanwhile.
      final latest = await ref.read(agentRepositoryProvider).getEntity(id);
      await ref
          .read(agentSyncServiceProvider)
          .upsertEntity(
            AgentDomainEntity.dayBriefing(
              id: id,
              agentId: dailyOsPlannerAgentId,
              dayId: dayId,
              data: data,
              createdAt: latest is DayBriefingEntity ? latest.createdAt : now,
              updatedAt: now,
              vectorClock: latest?.vectorClock,
            ),
          );
      if (!ref.mounted) return;
      ref.invalidate(dayBriefingProvider(_day));
      await ref.read(dayBriefingProvider(_day).future);
    } on Object catch (error) {
      failure = error;
    } finally {
      reading.close();
      if (ref.mounted) {
        state = (open: state.open, writing: false, error: failure);
      }
    }
  }

  /// The goals once each has been read, or as far as they are after
  /// [_goalsWait]: the briefing is kept, so it is worth a moment.
  Future<GoalHomeEntries> _settledGoals() async {
    final whole = Completer<void>();
    final reading = ref.container.listen(goalHomeSettledEntriesProvider, (
      _,
      next,
    ) {
      if (next.resolved && !whole.isCompleted) whole.complete();
    }, fireImmediately: true);
    try {
      await whole.future.timeout(_goalsWait, onTimeout: () {});
      return reading.read();
    } finally {
      reading.close();
    }
  }

  Future<DayBriefingFacts> _facts({
    required bool showsPrivate,
    required DraftPlan draft,
    String? focusTaskId,
  }) async {
    final actual = await ref.read(
      dailyOsActualTimeBlocksProvider(_day).future,
    );
    // Saved with the day, on every device: what is private is told only while
    // private entries show.
    bool told(Task task) => showsPrivate || task.meta.private != true;
    final allDue = await ref.read(dayDueTasksProvider(_day).future);
    final due = (
      notDone: allDue.notDone.where(told).toList(),
      done: allDue.done.where(told).toList(),
    );
    final goals = await ref.read(dayGoalsProvider(_day).future);
    // What the goals ask for is known for today only (the day the goals
    // themselves are read for), and only once every goal has been read:
    // half a list would brief half the goals. It is the reading the card
    // shows above the briefing.
    final today = ref.read(habitsNowProvider)();
    final home =
        _day.year == today.year &&
            _day.month == today.month &&
            _day.day == today.day
        ? await _settledGoals()
        : null;
    final dueIds = {
      for (final task in [...due.notDone, ...due.done]) task.meta.id,
    };
    final otherIds = {
      for (final item in draft.agendaItems) ?item.taskId,
      for (final block in actual) ?block.taskId,
      // The focus can be picked apart from the plan; its facts still count.
      ?focusTaskId,
    }.difference(dueIds);
    final db = ref.read(journalDbProvider);
    final otherTasks = [
      for (final id in otherIds)
        if (await db.journalEntityById(id) case final Task task when told(task))
          task,
    ];
    // A task or an event that is private, or gone, is left out by the name
    // the plan stored for it, unless private entries are shown.
    final namedTaskIds = {
      for (final task in [...due.notDone, ...due.done, ...otherTasks])
        task.meta.id,
    };
    final eventIds = {for (final item in draft.agendaItems) ?item.eventId};
    final namedEventIds = {
      for (final id in eventIds)
        if (showsPrivate)
          id
        else if (await db.journalEntityById(id) case final event?
            when event.meta.private != true)
          id,
    };
    final checklists = ref.read(checklistRepositoryProvider);
    final relevant = DayBriefingFacts.relevantTasks(
      due: due,
      otherTasks: otherTasks,
      focusTaskId: focusTaskId,
    );
    final habits = ref.read(habitsControllerProvider).habitDefinitions;
    // The goals keep their last whole reading while they are read again.
    final goalsToday = [
      if (home != null && home.resolved)
        for (final goal in home.entries)
          (
            agentId: goal.agentId,
            title: goal.title,
            row: showsPrivate ? goal.row : goal.row.withoutPrivate(habits),
            behind: goal.behind,
          ),
    ];
    final reports = await ref
        .read(agentRepositoryProvider)
        .getUsableTaskReportsForTaskIds([
          for (final task in relevant) task.meta.id,
        ]);
    final totals = <String, ({int spent, int estimate})>{};
    for (final Task(meta: Metadata(:id)) in relevant) {
      final progress = await ref.read(
        taskProgressControllerProvider(id).future,
      );
      if (progress == null) continue;
      totals[id] = (
        spent: progress.progress.inMinutes,
        estimate: progress.estimate.inMinutes,
      );
    }
    return DayBriefingFacts.of(
      day: _day,
      now: clock.now(),
      due: due,
      otherTasks: otherTasks,
      draft: draft.copyWith(
        agendaItems: [
          for (final item in draft.agendaItems)
            if ((item.eventId == null ||
                    namedEventIds.contains(item.eventId)) &&
                (showsPrivate ||
                    item.taskId == null ||
                    namedTaskIds.contains(item.taskId)))
              item,
        ],
      ),
      actual: actual,
      goals: goals,
      checklists: {
        for (final task in relevant)
          task.meta.id: await checklists.getChecklistItemsForTask(task: task),
      },
      focusTaskId: focusTaskId,
      goalsToday: goalsToday,
      totals: totals,
      agentLines: {
        for (final MapEntry(key: id, value: report) in reports.entries)
          if (report.oneLiner?.trim() case final line? when line.isNotEmpty)
            id: line,
      },
      shownFrom: {
        for (final goal in goalsToday)
          goal.agentId: ?goalShownFrom(goal.row, habits),
      },
    );
  }
}
