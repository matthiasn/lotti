import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/day_agent_identity.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/evening_plan.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_config.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_plan_parser.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_shutdown_service.dart';
import 'package:lotti/features/daily_os_next/agents/tools/evening_plan_turn_tool.dart';
import 'package:lotti/features/daily_os_next/logic/day_agent_shutdown_models.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_session.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_thread.dart';
import 'package:lotti/features/daily_os_next/logic/evening_plan_turn.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:openai_dart/openai_dart.dart';

/// One model call of a planning turn: [prompt] in, the tool calls out,
/// billed under [sessionId]. Throws [EveningPlanUnavailableException] when
/// no model is set up to ask.
typedef EveningPlanTurnGenerator = Future<List<ToolCall>> Function({
  required String prompt,
  required String sessionId,
});

/// Thrown when a planning turn has no inference route to run on.
class EveningPlanUnavailableException implements Exception {
  const new();

  @override
  String toString() => 'EveningPlanUnavailableException';
}

/// A session as it opens: the stored or fresh plan, and what is known about
/// its day.
typedef EveningPlanSession = ({
  EveningPlanData plan,
  EveningPlanContext context,
});

/// The backend of the evening planning chat: what a session starts from, the
/// one model call a spoken or typed answer costs, and the writes — a draft
/// while the session runs, the confirmed plan and its task changes when the
/// user says so.
class EveningPlanService {
  new({
    required this._agentRepository,
    required this._syncService,
    required this._journalDb,
    required this._persistenceLogic,
    required this._shutdownService,
    required this._generateTurn,
    required this._newId,
    this._goalSuggestions,
    this._onConfirmed,
    this._onChanged,
    this._config = const DayAgentConfig(),
  });

  /// Leftovers whose task a confirmation wrote before it failed to store the
  /// plan: the stored plan does not vouch for them, so the next confirmation
  /// writes them whatever they say then.
  // shortcut: in memory, so a restart between the failure and the retry
  // forgets it; a marker on the stored carry-over when that is ever seen.
  final _unsettled = <(DateTime, String)>{};

  final AgentRepository _agentRepository;
  final AgentSyncService _syncService;
  final JournalDb _journalDb;
  final PersistenceLogic _persistenceLogic;
  final DayAgentShutdownService _shutdownService;
  final EveningPlanTurnGenerator _generateTurn;
  final String Function() _newId;

  /// Goals that need attention, as optional chips.
  final Future<List<EveningPlanItem>> Function()? _goalSuggestions;

  /// Runs after a plan was confirmed or a confirmed plan changed — what marks
  /// the planning goal done and writes the morning banner.
  final Future<void> Function(EveningPlanEntity plan)? _onConfirmed;

  /// Post-commit UI ping: writes reach the database through the sync
  /// service, which does not notify on its own.
  final void Function()? _onChanged;

  final DayAgentConfig _config;

  /// The stored plan for [planDate], draft or confirmed, or null.
  Future<EveningPlanEntity?> planFor(DateTime planDate) async {
    final stored = await _agentRepository.getEntity(
      eveningPlanEntityId(dayAgentIdForDate(planDate)),
    );
    return stored is EveningPlanEntity && stored.deletedAt == null
        ? stored
        : null;
  }

  /// Opens the session for [planDate]: the stored plan when there is one —
  /// a draft continues at its first unanswered card — else a fresh one that
  /// starts from the day before's leftovers. The day's context is read once,
  /// here.
  Future<EveningPlanSession> open(DateTime planDate) async {
    final day = localDay(planDate);
    final appointments = await _appointments(day);
    final workingDay = _workingDay(day);
    final stored = await planFor(day);
    final plan =
        stored?.data ??
        EveningPlanData(
          planDate: day,
          sessionId: _newId(),
          freeMinutes: _freeMinutes(workingDay, appointments),
          carryOvers: await _leftovers(
            DateTime(day.year, day.month, day.day - 1),
          ),
        );
    return (
      plan: plan,
      context: EveningPlanContext(
        appointments: appointments,
        suggestions: await _suggestions(day, plan),
        workingDay: workingDay,
      ),
    );
  }

  /// Takes one spoken or typed answer: a single model call reads [text]
  /// against the plan, and every card it answers is filled. Something said
  /// off the plan is saved as a note at once.
  ///
  /// Throws [EveningPlanUnavailableException] without a model to ask and
  /// [EveningPlanTurnException] when the answer is unreadable; the plan is
  /// unchanged then, and the words are the caller's to keep.
  Future<EveningPlanTurnResult> answer({
    required EveningPlanData plan,
    required EveningPlanContext context,
    required String text,
  }) async {
    final said = text.trim();
    final step = eveningPlanStep(plan);
    final args = parseEveningPlanTurnCall(
      await _generateTurn(
        prompt: renderEveningPlanTurnPrompt(
          plan: plan,
          context: context,
          said: said,
        ),
        sessionId: plan.sessionId ?? eveningPlanEntityId(_dayId(plan)),
      ),
    );
    final result = applyEveningPlanTurn(
      plan: plan
          .copyWith(openerDone: true)
          .addTurn(step: step, text: said, fromUser: true),
      args: args,
      newItemId: _newId,
      suggestions: context.suggestions,
    );
    var next = result.plan;
    final say = result.say;
    // Words that changed the plan show it, so a decision is on screen as a
    // fact and not only in the agent's paraphrase.
    final parts = result.parts.isEmpty && _changed(plan, next)
        ? [eveningPlanPart(EveningPlanParts.planSoFar)]
        : result.parts;
    if (say != null || parts.isNotEmpty) {
      next = next.addTurn(
        step: step,
        text: say ?? '',
        fromUser: false,
        parts: parts,
      );
    }
    final note = result.note;
    if (note != null) await saveNote(note);
    return EveningPlanTurnResult(
      plan: next,
      say: say,
      parts: parts,
      note: note,
      confirm: result.confirm,
      stop: result.stop,
    );
  }

  static bool _changed(EveningPlanData before, EveningPlanData after) =>
      !const DeepCollectionEquality().equals(before.items, after.items) ||
      !const DeepCollectionEquality().equals(
        before.carryOvers,
        after.carryOvers,
      );

  /// Stores [plan] as it stands — the draft a session leaves behind.
  ///
  /// The write succeeds the row stored now: it carries that row's clock, so
  /// it replaces it on every device instead of competing with it on
  /// timestamps.
  Future<EveningPlanEntity> save(EveningPlanData plan) async {
    final dayId = _dayId(plan);
    final id = eveningPlanEntityId(dayId);
    final stored = await _agentRepository.getEntity(id);
    final now = clock.now();
    final entity = AgentDomainEntity.eveningPlan(
      id: id,
      agentId: dailyOsPlannerAgentId,
      dayId: dayId,
      data: plan,
      createdAt: stored is EveningPlanEntity ? stored.createdAt : now,
      updatedAt: now,
      vectorClock: stored is EveningPlanEntity ? stored.vectorClock : null,
    ) as EveningPlanEntity;
    await _syncService.upsertEntity(entity);
    _onChanged?.call();
    return entity;
  }

  /// Confirms [plan]: the decisions on the leftovers are applied to their
  /// tasks and to the plan they came from — all of them the first time, and
  /// afterwards the ones changed since — and the plan is stored as a new
  /// confirmed revision.
  ///
  /// The task changes go first. They are safe to repeat, so a failure in the
  /// middle leaves a draft whose next confirmation finishes the job, never a
  /// confirmed plan whose decisions were lost.
  Future<EveningPlanData> confirm(EveningPlanData plan) async {
    final stored = (await planFor(plan.planDate))?.data;
    await _applyCarryOvers(
      plan,
      applied: stored != null && stored.isConfirmed
          ? stored.carryOvers
          : const [],
    );
    final confirmed = plan.copyWith(confirmedAt: clock.now());
    final entity = await save(confirmed);
    _unsettled.removeWhere((written) => written.$1 == plan.planDate);
    await _onConfirmed?.call(entity);
    return confirmed;
  }

  /// Keeps [text] — something the user said that is not about the plan — as
  /// a journal entry.
  ///
  /// Throws a [StateError] when the entry was not stored, so the words stay
  /// with the caller.
  Future<void> saveNote(String text) async {
    final now = clock.now();
    final stored = await _persistenceLogic.createDbEntity(
      JournalEntity.journalEntry(
        entryText: EntryText(plainText: text.trim()),
        meta: await _persistenceLogic.createMetadata(
          dateFrom: now,
          dateTo: now,
        ),
      ),
    );
    if (stored != true) throw StateError('the note was not stored');
  }

  String _dayId(EveningPlanData plan) => dayAgentIdForDate(plan.planDate);

  /// The fixed appointments of [day]: its events with a start and an end
  /// that are still on.
  Future<List<EveningAppointment>> _appointments(DateTime day) async {
    final entries = await _journalDb.sortedCalendarEntries(
      rangeStart: day,
      rangeEnd: DateTime(day.year, day.month, day.day + 1),
    );
    return [
      for (final entry in entries)
        if (entry is JournalEvent &&
            entry.meta.deletedAt == null &&
            entry.meta.dateTo.isAfter(entry.meta.dateFrom) &&
            entry.data.status != EventStatus.cancelled &&
            entry.data.status != EventStatus.postponed &&
            entry.data.status != EventStatus.rescheduled)
          (
            title: entry.data.title,
            start: entry.meta.dateFrom,
            end: entry.meta.dateTo,
          ),
    ]..sort((a, b) => a.start.compareTo(b.start));
  }

  /// The working hours of [day], or null when they cannot be read.
  ({DateTime start, DateTime end})? _workingDay(DateTime day) {
    final start = workingHourOn(day, _config.workingHoursStart);
    final end = workingHourOn(day, _config.workingHoursEnd);
    return start == null || end == null ? null : (start: start, end: end);
  }

  /// The [workingDay] less its appointments, or null without one.
  int? _freeMinutes(
    ({DateTime start, DateTime end})? workingDay,
    List<EveningAppointment> appointments,
  ) {
    if (workingDay == null) return null;
    final (:start, :end) = workingDay;
    return eveningPlanFreeMinutes(
      workingStart: start,
      workingMinutes: math.max(0, end.difference(start).inMinutes),
      appointments: [
        for (final appointment in appointments)
          (start: appointment.start, end: appointment.end),
      ],
    );
  }

  /// What [today] leaves unfinished: the open items of its confirmed plan,
  /// then the open tasks that were planned or due on it.
  Future<List<EveningCarryOver>> _leftovers(DateTime today) async {
    final previous = await planFor(today);
    final fromPlan = [
      if (previous != null && previous.data.isConfirmed)
        for (final item in previous.data.items)
          if (item.outcome == EveningPlanItemOutcome.open)
            EveningCarryOver(
              id: item.id,
              title: item.title,
              taskId: item.taskId,
            ),
    ];
    final plannedTaskIds = {
      for (final carryOver in fromPlan) ?carryOver.taskId,
    };
    final day = await _shutdownService.shutdownDay(today);
    return [
      ...fromPlan,
      for (final item in day.carryover)
        if (!plannedTaskIds.contains(item.taskId))
          EveningCarryOver(
            id: item.taskId,
            title: item.title,
            taskId: item.taskId,
          ),
    ];
  }

  /// The optional chips: open tasks due by [day], earliest first, and goals
  /// that need attention — at most [eveningPlanSuggestionLimit], with a
  /// place kept for a goal when there is one.
  Future<List<EveningPlanItem>> _suggestions(
    DateTime day,
    EveningPlanData plan,
  ) async {
    final leftoverTaskIds = {
      for (final carryOver in plan.carryOvers) ?carryOver.taskId,
    };
    final due = (await _journalDb.getTasksDueOnOrBefore(day))
        .where((task) => !leftoverTaskIds.contains(task.meta.id))
        .sortedBy((task) => task.data.due ?? day);
    final tasks = [
      for (final task in due)
        EveningPlanItem(
          id: task.meta.id,
          title: task.data.title,
          taskId: task.meta.id,
          estimateMinutes: switch (task.data.estimate?.inMinutes) {
            final minutes? when minutes > 0 => minutes,
            _ => null,
          },
        ),
    ];
    final goals = await _goalSuggestions?.call() ?? const <EveningPlanItem>[];
    const taskPlaces = eveningPlanSuggestionLimit - 1;
    return [
      ...tasks.take(taskPlaces),
      ...goals.take(1),
      ...tasks.skip(taskPlaces),
      ...goals.skip(1),
    ].take(eveningPlanSuggestionLimit).toList();
  }

  /// Writes the decisions on [plan]'s leftovers that are not in [applied],
  /// the ones an earlier confirmation wrote: a task is re-placed on the
  /// planned day or the picked one, or dropped, and an item that came from
  /// the day before's plan gets its outcome there.
  Future<void> _applyCarryOvers(
    EveningPlanData plan, {
    required List<EveningCarryOver> applied,
  }) async {
    final decided = [
      for (final carryOver in plan.carryOvers)
        if (carryOver.decision != null &&
            (!applied.contains(carryOver) ||
                _unsettled.contains((plan.planDate, carryOver.id))))
          carryOver,
    ];
    if (decided.isEmpty) return;
    final day = localDay(plan.planDate);
    final today = DateTime(day.year, day.month, day.day - 1);
    for (final carryOver in decided) {
      final taskId = carryOver.taskId;
      if (taskId == null) continue;
      _unsettled.add((plan.planDate, carryOver.id));
      await _shutdownService.recordCarryoverDecision(
        forDate: today,
        taskId: taskId,
        action: switch (carryOver.decision!) {
          EveningCarryOverDecision.tomorrow => CarryoverAction.tomorrow,
          EveningCarryOverDecision.move => CarryoverAction.pickDate,
          EveningCarryOverDecision.drop => CarryoverAction.drop,
        },
        when: carryOver.movedTo,
      );
    }
    // Read only now, after the task writes: a revision of that plan synced
    // in meanwhile is the one the outcomes go onto.
    final previous = (await planFor(today))?.data;
    if (previous == null) return;
    var marked = previous;
    for (final carryOver in decided) {
      final item = marked.items.firstWhereOrNull(
        (item) => item.id == carryOver.id,
      );
      if (item == null) continue;
      marked = marked.updateItem(
        item.copyWith(
          outcome: carryOver.decision == EveningCarryOverDecision.drop
              ? EveningPlanItemOutcome.dropped
              : EveningPlanItemOutcome.moved,
        ),
      );
    }
    if (marked != previous) await save(marked);
  }
}
