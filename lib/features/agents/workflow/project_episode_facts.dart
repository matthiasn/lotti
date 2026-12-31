import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/features/agents/util/agent_error_logging.dart';
import 'package:lotti/features/agents/workflow/episode_paragraph.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/utils/time_range_utils.dart';

/// What a project agent is told about a finished project as a whole, for its
/// episode: when it ended, the time its tasks took, and its events with who
/// was there. While a project runs none of it is read.
class ProjectEpisodeFacts {
  new({
    required this._agents,
    required this._journal,
    required this._logError,
  });

  /// More would crowd the prompt; the first ones carry the story.
  static const _maxEvents = 40;

  final AgentRepository _agents;
  final JournalRepository _journal;
  final LogErrorCallback _logError;

  /// The section for the prompt, or nothing while [project] runs or when it
  /// cannot be read.
  Future<String> render(JournalEntity project) async {
    if (project is! ProjectEntry || !isFinishedProject(project.data.status)) {
      return '';
    }
    try {
      return await _render(project);
    } catch (e, stackTrace) {
      _logError(
        'failed to read what a finished project was',
        error: e,
        stackTrace: stackTrace,
      );
      return '';
    }
  }

  Future<String> _render(ProjectEntry project) async {
    // A private entry stays out of what is written about a shared project.
    bool mayShow(JournalEntity entity) =>
        entity.meta.deletedAt == null &&
        !entity.isHeldFromModels &&
        (!(entity.meta.private ?? false) || (project.meta.private ?? false));

    final linked = await _journal.getLinkedEntities(linkedTo: project.meta.id);
    final taskIds = {
      for (final task in linked.whereType<Task>())
        if (mayShow(task)) task.meta.id,
    };
    final (ranges, (:lines, :first)) = await (
      _worked(taskIds, mayShow),
      _events(project.meta.id, taskIds, mayShow),
    ).wait;
    final hours = calculateUnionDuration(ranges).inMinutes / 60;
    final days = [
      for (final range in ranges) range.start,
      for (final range in ranges) range.end,
    ]..sort();

    // A project can be created long after the work on it began, and a trip
    // after it is over.
    final started = [
      project.meta.dateFrom,
      ?days.firstOrNull,
      ?first,
    ].reduce((a, b) => b.isBefore(a) ? b : a);

    final buf = StringBuffer()
      ..writeln('### How it went')
      ..writeln()
      ..writeln('- **Started**: ${_day(started)}')
      ..writeln('- **Ended**: ${_day(project.data.end!.createdAt)}');
    if (hours > 0) {
      buf.writeln(
        '- **Time tracked**: ${hours.toStringAsFixed(1)} hours, between '
        '${_day(days.first)} and ${_day(days.last)}',
      );
    }
    if (lines.isNotEmpty) {
      buf.writeln('- **Events**:');
      for (final event in lines) {
        buf.writeln('  - $event');
      }
    }
    // Models skip an optional argument that only the system prompt asks for.
    buf
      ..writeln()
      ..writeln(
        'The project is over: pass `episode` with this report, told from '
        'these facts and in the language of the report.',
      );
    return buf.toString();
  }

  /// When somebody worked on the tasks. Recordings are left out, as they are
  /// made while the time runs.
  Future<List<TimeRange>> _worked(
    Set<String> taskIds,
    bool Function(JournalEntity) mayShow,
  ) async {
    if (taskIds.isEmpty) return const [];
    final byTask = await _journal.getBulkLinkedEntities(taskIds);
    return [
      for (final entries in byTask.values)
        for (final entry in entries.whereType<JournalEntry>())
          if (mayShow(entry) && entry.meta.dateTo.isAfter(entry.meta.dateFrom))
            TimeRange(start: entry.meta.dateFrom, end: entry.meta.dateTo),
    ];
  }

  /// The events that are linked with the project or a task of it, from either
  /// side, and took place: one line each, oldest first, and when the first
  /// was. One that is linked with another project directly belongs there.
  Future<({List<String> lines, DateTime? first})> _events(
    String projectId,
    Set<String> taskIds,
    bool Function(JournalEntity) mayShow,
  ) async {
    final links = await _journal.getTypedLinksForTaskIds(
      {projectId, ...taskIds},
      linkTypes: {entryLinkTypeDbName(EntryLinkType.basic)},
    );
    final found =
        (await _journal.getJournalEntitiesByIds({
              for (final link in links) ...[link.fromId, link.toId],
            }))
            .whereType<JournalEvent>()
            .where(mayShow)
            .where(
              (event) =>
                  event.data.status.tookPlace &&
                  !event.meta.dateFrom.isAfter(clock.now()),
            )
            .toList()
          ..sort((a, b) => a.meta.dateFrom.compareTo(b.meta.dateFrom));
    final projects = await _journal.getProjectsOfEvents({
      for (final event in found) event.meta.id,
    });
    final events = [
      for (final event in found)
        if ((projects[event.meta.id] ?? projectId) == projectId) event,
    ];
    final shown = events.take(_maxEvents).toList();
    if (shown.isEmpty) return (lines: const <String>[], first: null);
    final ids = {for (final event in shown) event.meta.id};
    final ((:people, :withHidden), oneLiners) = await (
      _people(ids, mayShow),
      _lines(ids, mayShow),
    ).wait;
    final lines = [
      for (final event in shown)
        [
          '${_span(event)}: ${event.data.title}',
          if (people[event.meta.id] case final names?)
            'with ${names.join(', ')}',
          // Its agent may have named the one who is left out here.
          if (!withHidden.contains(event.meta.id)) ?oneLiners[event.meta.id],
        ].join(' — '),
      if (events.length > shown.length)
        'and ${events.length - shown.length} more',
    ];
    return (lines: lines, first: shown.first.meta.dateFrom);
  }

  /// Who was at each event, and the events somebody was at who may not be named.
  Future<({Map<String, List<String>> people, Set<String> withHidden})> _people(
    Set<String> eventIds,
    bool Function(JournalEntity) mayShow,
  ) async {
    final links = await _journal.getTypedLinksForTaskIds(
      eventIds,
      linkTypes: {entryLinkTypeDbName(EntryLinkType.relationship)},
    );
    final names = {
      for (final person in await _journal.getRelationships())
        if (mayShow(person)) person.meta.id: person.data.title,
    };
    final byEvent = <String, List<String>>{};
    final withHidden = <String>{};
    for (final link in links) {
      if (!eventIds.contains(link.toId)) continue;
      if (names[link.fromId] case final name?) {
        byEvent.putIfAbsent(link.toId, () => []).add(name);
      } else {
        withHidden.add(link.toId);
      }
    }
    for (final at in byEvent.values) {
      at.sort();
    }
    return (people: byEvent, withHidden: withHidden);
  }

  /// What the agent of each event says it was, in one line. Left out for one
  /// that holds something private: the line may be about just that.
  Future<Map<String, String>> _lines(
    Set<String> eventIds,
    bool Function(JournalEntity) mayShow,
  ) async {
    final links = await _agents.getLinksToMultiple(
      eventIds.toList(),
      type: AgentLinkTypes.agentEvent,
    );
    final agents = {
      for (final MapEntry(:key, :value) in links.entries)
        if (value.isNotEmpty) key: value.selectPrimary().fromId,
    };
    if (agents.isEmpty) return const {};
    final reports = await _agents.getLatestReportsByAgentIds(
      agents.values.toList(),
      AgentReportScopes.current,
    );
    // Also what is hidden right now: the line may be from before.
    final held = await _journal.getBulkLinkedEntitiesIncludingPrivate(
      agents.keys.toSet(),
    );
    return {
      for (final MapEntry(:key, :value) in agents.entries)
        if ((held[key] ?? const []).every(mayShow))
          if (reports[value]?.oneLiner?.trim() case final line?
              when line.isNotEmpty)
            key: line,
    };
  }

  static String _span(JournalEvent event) {
    final from = event.meta.dateFrom;
    final to = event.meta.dateTo;
    if (!to.isAfter(from)) return _day(from);
    // Midnight is the end of the day before.
    final last = _day(to.subtract(const Duration(microseconds: 1)));
    if (to.difference(from) >= const Duration(hours: 23)) {
      return last == _day(from) ? last : '${_day(from)} → $last';
    }
    return _day(to) == _day(from)
        ? '${_day(from)} ${_time(from)} → ${_time(to)}'
        : '${_day(from)} ${_time(from)} → ${_day(to)} ${_time(to)}';
  }

  static String _day(DateTime at) =>
      '${promptWeekday(at)} ${at.toIso8601String().substring(0, 10)}';
  static String _time(DateTime at) => at.toIso8601String().substring(11, 16);
}
