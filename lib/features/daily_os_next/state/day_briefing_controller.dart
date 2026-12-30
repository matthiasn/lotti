import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/ai/repository/cloud_inference_repository.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_briefing_writer.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_plan_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_timeline_models.dart';
import 'package:lotti/features/daily_os_next/logic/day_briefing_facts.dart';
import 'package:lotti/features/daily_os_next/state/day_due_tasks_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_goals_provider.dart';
import 'package:lotti/features/goals/logic/goal_home.dart';
import 'package:lotti/features/goals/state/goal_home_providers.dart';
import 'package:lotti/features/habits/state/habits_controller.dart';
import 'package:lotti/logic/repositories/checklist_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/utils/consts.dart';

/// Writes a briefing from a day's facts, in the language with the given
/// code: the planner profile's thinking model, through [writeDayBriefing].
typedef DayBriefingWrite = Future<DayBriefingReport> Function(
  DayBriefingFacts facts,
  String languageCode,
);

/// Raised when no model is set up for the planner to brief with.
class DayBriefingNoModelException implements Exception {
  const new();
}

final Provider<DayBriefingWrite> dayBriefingWriterProvider =
    Provider<DayBriefingWrite>(
      (ref) => (facts, languageCode) async {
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
          writtenAt: clock.now(),
        );
      },
      name: 'dayBriefingWriterProvider',
    );

/// A day's briefing: the last one written, whether one is being written,
/// and why the last try failed. One written while private entries were shown
/// may name them, so it is not shown while they are hidden.
typedef DayBriefingState = ({
  DayBriefingReport? report,
  bool writing,
  Object? error,
  bool mayNamePrivate,
});

/// Keep-alive per day: the briefing stays until it is written again.
///
/// shortcut: kept for the session only, not stored or synced; store it as
/// the day agent's report when it should survive a restart or reach other
/// devices.
final NotifierProviderFamily<DayBriefingController, DayBriefingState, DateTime>
dayBriefingControllerProvider =
    NotifierProvider.family<DayBriefingController, DayBriefingState, DateTime>(
      DayBriefingController.new,
      name: 'dayBriefingControllerProvider',
    );

/// Writes a day's briefing when asked, from what is known about the day at
/// that moment.
class DayBriefingController extends Notifier<DayBriefingState> {
  new(this._day);

  final DateTime _day;

  @override
  DayBriefingState build() =>
      (report: null, writing: false, error: null, mayNamePrivate: false);

  /// Gathers the day's facts and has them briefed; a briefing already shown
  /// stays until the new one replaces it, and stays when writing fails.
  Future<void> write({
    required DraftPlan draft,
    required List<TimeBlock> actual,
    required String languageCode,
    String? focusTaskId,
  }) async {
    if (state.writing) return;
    state = (
      report: state.report,
      writing: true,
      error: null,
      mayNamePrivate: state.mayNamePrivate,
    );
    try {
      final showsPrivate = await ref
          .read(journalDbProvider)
          .getConfigFlag(privateFlag);
      final facts = await _facts(
        showsPrivate: showsPrivate,
        draft: draft,
        actual: actual,
        focusTaskId: focusTaskId,
      );
      // The day emptied since the tap: nothing to brief, nothing sent.
      if (facts.isEmpty) {
        if (ref.mounted) {
          state = (
            report: state.report,
            writing: false,
            error: null,
            mayNamePrivate: state.mayNamePrivate,
          );
        }
        return;
      }
      final report = await ref.read(dayBriefingWriterProvider)(
        facts,
        languageCode,
      );
      if (!ref.mounted) return;
      state = (
        report: report,
        writing: false,
        error: null,
        mayNamePrivate: showsPrivate,
      );
    } on Object catch (error) {
      if (!ref.mounted) return;
      state = (
        report: state.report,
        writing: false,
        error: error,
        mayNamePrivate: state.mayNamePrivate,
      );
    }
  }

  Future<DayBriefingFacts> _facts({
    required bool showsPrivate,
    required DraftPlan draft,
    required List<TimeBlock> actual,
    String? focusTaskId,
  }) async {
    final due = await ref.read(dayDueTasksProvider(_day).future);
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
        ? ref.read(goalHomeSettledEntriesProvider)
        : null;
    final goalsToday = home != null && home.resolved
        ? home.entries
        : const <GoalHomeEntry>[];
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
        if (await db.journalEntityById(id) case final Task task) task,
    ];
    // An event that is private, or gone, is left out by the name the plan
    // stored for it, unless private entries are shown.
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
    return DayBriefingFacts.of(
      day: _day,
      now: clock.now(),
      due: due,
      otherTasks: otherTasks,
      draft: draft.copyWith(
        agendaItems: [
          for (final item in draft.agendaItems)
            if (item.eventId == null || namedEventIds.contains(item.eventId))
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
    );
  }
}
