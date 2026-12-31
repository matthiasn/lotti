import 'dart:async';

import 'package:lotti/features/agents/service/agent_service.dart';
import 'package:lotti/features/goals/repository/goal_repository.dart';
import 'package:lotti/services/db_notification.dart';

/// Notices when a goal's check-in changes and tells the agent its standing
/// report is out of date.
///
/// **Stale, not a wake.** Three check-ins in one morning would otherwise be
/// three inference runs. Marking the report stale lets the existing cadence —
/// or an explicit "Update now" — consume everything the user said at once,
/// which is both cheaper and a better read. A goal measured by its check-ins
/// is woken anyway, by its signal subscription rather than by this: Phase A
/// queues one coalesced refresh for a write to its goal row (ADR 0143).
///
/// Listens to the journal's update stream rather than owning a poll: a
/// recording arrives, and later its transcript lands as a second update to the
/// same id, and both should refresh the goal.
///
/// The same goes for the tasks that serve a goal (ADR 0194): one finished,
/// renamed or given a date makes the report's words about the work out of
/// date. A task edit does not notify its goal's row — a goal is not a
/// parent of its tasks — so the notifier keeps each goal's task ids itself,
/// re-read whenever the goal's row is notified, which a link write does.
class GoalCheckInNotifier {
  new({
    required GoalRepository goalRepository,
    required AgentService agentService,
    required UpdateNotifications updateNotifications,
    this._goalTaskIds,
  }) : _goals = goalRepository,
       _agents = agentService,
       _updates = updateNotifications;

  final GoalRepository _goals;
  final AgentService _agents;
  final UpdateNotifications _updates;

  /// The ids of the tasks serving a goal, by the goal's journal id. Null
  /// leaves tasks unwatched.
  final Future<Set<String>> Function(String goalId)? _goalTaskIds;

  StreamSubscription<Set<String>>? _subscription;

  final _byGoalId = <String, String>{};

  final _taskIdsByGoalId = <String, Set<String>>{};

  /// How many task reads were issued per goal ([_readTasks]).
  final _readsIssued = <String, int>{};

  /// Watches [agentIds] — the active goals — for check-in activity.
  ///
  /// Resolving each goal's id up front keeps the hot path a set lookup: the
  /// journal update stream is busy, and this must not query per notification.
  void start(Iterable<String> agentIds) {
    stop();
    _byGoalId
      ..clear()
      ..addEntries(
        agentIds.map(
          (agentId) => MapEntry(_goals.goalIdForAgent(agentId), agentId),
        ),
      );
    _taskIdsByGoalId.clear();
    _byGoalId.keys.forEach(_readTasks);
    _listen();
  }

  /// Adds a goal that appeared after [start] — created here, or synced in
  /// mid-session.
  ///
  /// Without this the watch was a startup snapshot: a goal created while the
  /// app stayed open produced check-ins that never marked its report stale
  /// until the next launch.
  void watch(String agentId) {
    final goalId = _goals.goalIdForAgent(agentId);
    _byGoalId[goalId] = agentId;
    _readTasks(goalId);
    _listen();
  }

  /// Stops watching a goal that is no longer active.
  void unwatch(String agentId) {
    final goalId = _goals.goalIdForAgent(agentId);
    _byGoalId.remove(goalId);
    _taskIdsByGoalId.remove(goalId);
  }

  /// Reads which tasks serve [goalId], off the hot path. A failed read keeps
  /// the ids it had; the next write to the goal's row reads them again.
  Future<void> _readTasks(String goalId) async {
    final read = _goalTaskIds;
    if (read == null) return;
    // Reads for one goal can finish out of order: only the one issued last
    // may store, or an older answer would bring back a removed task or
    // drop a new one.
    final issued = _readsIssued[goalId] = (_readsIssued[goalId] ?? 0) + 1;
    try {
      final taskIds = await read(goalId);
      if (_byGoalId.containsKey(goalId) && _readsIssued[goalId] == issued) {
        _taskIdsByGoalId[goalId] = taskIds;
      }
    } on Object {
      return;
    }
  }

  /// A photo linked to the goal, or a recording not confirmed yet, is no news
  /// to its coach. A failed read counts
  /// as news.
  Future<bool> _onlyUncounted(String goalId, Set<String> affectedIds) async {
    try {
      return await _goals.onlyUncounted(goalId, affectedIds);
    } on Object {
      return false;
    }
  }

  void _listen() {
    if (_byGoalId.isEmpty || _subscription != null) return;
    final byGoalId = _byGoalId;
    _subscription = _updates.updateStream.listen((affectedIds) async {
      // A goal's own id is emitted for its check-ins because the entries are
      // linked to it; a linked write notifies both ends.
      final written = affectedIds.intersection(byGoalId.keys.toSet())
        // A link to or from the goal may be what was written.
        ..forEach(_readTasks);
      final stale = {
        for (final goalId in written)
          if (!await _onlyUncounted(goalId, affectedIds)) goalId,
        for (final MapEntry(key: goalId, value: taskIds)
            in _taskIdsByGoalId.entries)
          if (taskIds.any(affectedIds.contains)) goalId,
      };
      for (final goalId in stale) {
        final agentId = byGoalId[goalId];
        if (agentId == null) continue;
        try {
          await _agents.markReportStale(agentId);
        } on Object {
          // One goal failing to be marked must not silence the others, and a
          // missed mark is recovered by the next check-in or the cadence.
          continue;
        }
      }
    });
  }

  void stop() {
    _subscription?.cancel();
    _subscription = null;
  }
}
