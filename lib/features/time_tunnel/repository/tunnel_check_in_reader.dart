import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/day_plan.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/daily_os_next/agents/domain/day_agent_slots.dart';
import 'package:lotti/features/goals/model/goal_checkin_summary.dart';
import 'package:lotti/features/goals/model/goal_timeline_item.dart';
import 'package:lotti/features/goals/service/goal_checkin_compactor.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/utils/date_utils_extension.dart';
import 'package:lotti/utils/goal_routes.dart';

/// The owner's mark on [entry].
TunnelMark tunnelMarkOf(JournalEntity entry) => switch (entry.meta.memoryMark) {
  null => TunnelMark.none,
  MemoryMark.mattered => TunnelMark.mattered,
  MemoryMark.quiet => TunnelMark.quiet,
};

/// Where [entry] was recorded, when that was on the day it stands on in the tunnel,
/// [at]. What was filed under another day was said somewhere else than it was.
Geolocation? tunnelPlaceOf(JournalEntity? entry, DateTime at) =>
    switch (entry?.geolocation) {
      final place?
          when place.isPlottable &&
              place.createdAt.toLocal().dayAtMidnight ==
                  at.toLocal().dayAtMidnight =>
        place,
      _ => null,
    };

/// Reads the check-ins of a year with what is stored about them. It writes
/// nothing and asks no model: a summary or a best moment is there because an
/// agent put it there on its own time.
class TunnelCheckInReader {
  const new({required this._db, required this._agents});

  final JournalDb _db;
  final AgentRepository _agents;

  static const _pageSize = 500;
  static const _dayPrefix = 'dayplan-';

  /// The check-ins about the days from [from] up to [to]. [withPeople] are
  /// those of the year, which the tunnel reads anyway, and [names] the people
  /// they may name.
  Future<List<TunnelCheckInSource>> read({
    required DateTime from,
    required DateTime to,
    required List<CheckInEntry> withPeople,
    required Map<String, String> names,
  }) async {
    final all = await (
      _withGoals(from, to),
      _withPeople([
        for (final checkIn in withPeople)
          if (names.containsKey(checkIn.data.relationshipId) &&
              !checkIn.meta.dateFrom.isBefore(from) &&
              checkIn.meta.dateFrom.isBefore(to))
            checkIn,
      ], names),
      _aboutDays(from, to),
    ).wait;
    // A recording filed in two places is one light.
    final seen = <String>{};
    return [
      for (final source in [...all.$1, ...all.$2, ...all.$3])
        if (seen.add(source.id)) source,
    ];
  }

  Future<List<TunnelCheckInSource>> _withGoals(
    DateTime from,
    DateTime to,
  ) async {
    final goals = await _db.getGoals();
    final goalIds = [for (final goal in goals) goal.meta.id];
    final linked = await _linked(goalIds);
    final checkIns = [
      for (final goal in goals)
        for (final entry in linked[goal.meta.id] ?? const <JournalEntity>[])
          if (goalCheckInFrom(entry) case final checkIn?
              when !_shownAt(checkIn).isBefore(from) &&
                  _shownAt(checkIn).isBefore(to))
            (goal: goal, checkIn: checkIn),
    ];
    final agentByGoal = {
      for (final MapEntry(:key, :value) in (await _agents.getLinksToMultiple(
        goalIds,
        type: AgentLinkTypes.agentGoal,
      )).entries)
        if (value.isNotEmpty) key: value.selectPrimary().fromId,
    };
    final summaryIds = {
      for (final (:goal, :checkIn) in checkIns)
        if (agentByGoal[goal.meta.id] case final agentId?)
          checkIn.id: '${goalCheckInSummaryId(agentId, checkIn.id)}:payload',
    };
    final (payloads, lines) = await (
      _agents.getEntitiesByIds(summaryIds.values),
      _oneLiners([
        for (final (goal: _, :checkIn) in checkIns)
          if (checkIn is GoalAudioCheckIn) checkIn.id,
      ]),
    ).wait;
    String? happened(String entryId) {
      final id = summaryIds[entryId];
      final payload = id == null ? null : payloads[id];
      return payload is AgentMessagePayloadEntity
          ? _text(
              GoalCheckInSummary.fromContent(
                payload.id,
                payload.content,
              )?.whatHappened,
            )
          : null;
    }

    return [
      for (final (:goal, :checkIn) in checkIns)
        TunnelCheckInSource(
          id: checkIn.id,
          at: _shownAt(checkIn),
          place: tunnelPlaceOf(checkIn.entity, _shownAt(checkIn)),
          mark: tunnelMarkOf(checkIn.entity),
          checkIn: TunnelCheckIn(
            kind: TunnelCheckInKind.goal,
            name: goal.data.title,
            subjectId: goal.meta.id,
            path: switch (agentByGoal[goal.meta.id]) {
              final agentId? => goalCheckInPath(agentId, checkIn.id),
              null => '/journal/${checkIn.id}',
            },
            summary: lines[checkIn.id] ?? happened(checkIn.id),
            ownWords: _wordsOf(checkIn.entity),
            recording: checkIn is GoalAudioCheckIn ? checkIn.audio : null,
          ),
        ),
    ];
  }

  /// Filed under another day, it stands in the middle of that one.
  static DateTime _shownAt(GoalCheckIn checkIn) =>
      checkIn is GoalAudioCheckIn && checkIn.backfilled
      ? DateTime(checkIn.day.year, checkIn.day.month, checkIn.day.day, 12)
      : checkIn.at;

  Future<List<TunnelCheckInSource>> _withPeople(
    List<CheckInEntry> checkIns,
    Map<String, String> names,
  ) async {
    final linked = await _linked([
      for (final checkIn in checkIns) checkIn.meta.id,
    ]);
    // The newest recording speaks for the check-in, as on the person's page.
    final recordings = {
      for (final MapEntry(:key, :value) in linked.entries)
        if (value.whereType<JournalAudio>().toList() case final audio
            when audio.isNotEmpty)
          key: audio.reduce(
            (a, b) => b.meta.dateFrom.isAfter(a.meta.dateFrom) ? b : a,
          ),
    };
    final lines = await _oneLiners([
      for (final recording in recordings.values) recording.meta.id,
    ]);
    return [
      for (final checkIn in checkIns)
        if ((
              recordings[checkIn.meta.id],
              _wordsOf(recordings[checkIn.meta.id]),
              _wordsOf(checkIn),
            )
            case (final recording, final spoken, final note)
            // A contact somebody only ticked off says nothing.
            when recording != null || note != null)
          TunnelCheckInSource(
            id: checkIn.meta.id,
            at: checkIn.meta.dateFrom,
            place:
                tunnelPlaceOf(recording, checkIn.meta.dateFrom) ??
                tunnelPlaceOf(checkIn, checkIn.meta.dateFrom),
            personId: checkIn.data.relationshipId,
            sentiment: checkIn.data.sentiment,
            mark: tunnelMarkOf(checkIn),
            checkIn: TunnelCheckIn(
              kind: TunnelCheckInKind.person,
              name: names[checkIn.data.relationshipId]!,
              subjectId: checkIn.data.relationshipId,
              path:
                  '/people/${checkIn.data.relationshipId}'
                  '/check-ins/${checkIn.meta.id}',
              // Beside a recording the note is about it, and may be written
              // by the agent.
              summary:
                  (recording == null ? null : lines[recording.meta.id]) ??
                  (spoken == null ? null : note),
              ownWords: spoken ?? note,
              recording: recording,
            ),
          ),
    ];
  }

  /// One light for each day the owner told the planner about, or the planner
  /// summed up.
  Future<List<TunnelCheckInSource>> _aboutDays(
    DateTime from,
    DateTime to,
  ) async {
    final days = [
      for (
        var day = DateTime(from.year, from.month, from.day);
        day.isBefore(to);
        day = DateTime(day.year, day.month, day.day + 1)
      )
        // Where the clocks change, a year can begin an hour off midnight.
        if (_eveningOf(day) case final at
            when !at.isBefore(from) && at.isBefore(to))
          day,
    ];
    final (summaries, linked) = await (
      _agents.getEntitiesByIds([
        for (final day in days) dayAgentSummaryEntityId(dayPlanId(day)),
      ]),
      _linked([for (final day in days) dayPlanId(day)]),
    ).wait;
    final result = <TunnelCheckInSource>[];
    for (final day in days) {
      final dayId = dayPlanId(day);
      final recordings =
          (linked[dayId] ?? const []).whereType<JournalAudio>().toList()
            ..sort((a, b) => a.meta.dateFrom.compareTo(b.meta.dateFrom));
      final recording =
          recordings
              .where((audio) => audio.data.highlight?.quote != null)
              .firstOrNull ??
          recordings.firstOrNull;
      final summary = switch (summaries[dayAgentSummaryEntityId(dayId)]) {
        DaySummaryEntity(:final text) => _text(text),
        _ => null,
      };
      if (recording == null && summary == null) continue;
      result.add(
        TunnelCheckInSource(
          id: recording?.meta.id ?? dayAgentSummaryEntityId(dayId),
          at: _eveningOf(day),
          place: tunnelPlaceOf(recording, day),
          mark: recording == null ? TunnelMark.none : tunnelMarkOf(recording),
          // Not a word of the owner's: it says so once it is tapped.
          staysLight: recording == null,
          checkIn: TunnelCheckIn(
            kind: TunnelCheckInKind.day,
            name: '',
            path: '/calendar/plan/${dayId.substring(_dayPrefix.length)}',
            summary: summary,
            ownWords: recording == null ? null : _wordsOf(recording),
            recording: recording,
            canMark: recording != null,
          ),
        ),
      );
    }
    return result;
  }

  static DateTime _eveningOf(DateTime day) =>
      DateTime(day.year, day.month, day.day, 20);

  /// The one-line summary each of [recordingIds] has, the newest first.
  Future<Map<String, String>> _oneLiners(List<String> recordingIds) async {
    final linked = await _linked(recordingIds);
    final lines = <String, String>{};
    for (final MapEntry(:key, :value) in linked.entries) {
      final summaries =
          value
              .whereType<AiResponseEntry>()
              .where((it) => it.data.type == AiResponseType.audioSummary)
              .toList()
            ..sort((a, b) => b.meta.dateFrom.compareTo(a.meta.dateFrom));
      if (_text(summaries.firstOrNull?.data.oneLiner) case final line?) {
        lines[key] = line;
      }
    }
    return lines;
  }

  Future<Map<String, List<JournalEntity>>> _linked(List<String> ids) async {
    final linked = <String, List<JournalEntity>>{};
    for (var i = 0; i < ids.length; i += _pageSize) {
      linked.addAll(
        await _db.getBulkLinkedEntities(ids.skip(i).take(_pageSize).toSet()),
      );
    }
    return linked;
  }

  static String? _wordsOf(JournalEntity? entry) =>
      _text(entry?.entryText?.plainText);

  static String? _text(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
