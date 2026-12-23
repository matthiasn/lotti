import 'dart:convert';

import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/agents/proposal_ledger.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/features/agents/projection/compaction_summary.dart';
import 'package:lotti/features/agents/projection/content_digest.dart';
import 'package:lotti/features/agents/projection/input_capture.dart';
import 'package:lotti/features/agents/tools/project_tool_definitions.dart';
import 'package:lotti/features/agents/util/agent_error_logging.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/agents/workflow/agent_system_prompt.dart';
import 'package:lotti/features/agents/workflow/episode_paragraph.dart';
import 'package:lotti/features/agents/workflow/project_episode_facts.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/logic/repositories/task_progress_repository.dart';
import 'package:lotti/widgets/charts/utils.dart';
import 'package:openai_dart/openai_dart.dart';

/// Prompt/context assembly and payload-resolution collaborator of the
/// Project Agent wake cycle.
///
/// Extracted from `ProjectAgentWorkflow` as a standalone collaborator: every
/// method here reads from the injected repositories (or transforms its inputs)
/// and builds a prompt string / context object. None of them mutate workflow
/// state. The workflow holds an instance and delegates to it.
/// How many of its newest observations a project agent's wake reads.
const projectObservationLookback = 20;

/// How many of the project's own entries a wake without the compacted log
/// lists — the most recent; the log, when on, carries them all.
const projectEntriesLimit = 50;

class ProjectAgentContextBuilder {
  new({
    required this.agentRepository,
    required this.journalRepository,
    required this.taskProgressRepository,
    required this.logError,
  });

  final AgentRepository agentRepository;
  final JournalRepository journalRepository;
  final TaskProgressRepository taskProgressRepository;
  final LogErrorCallback logError;

  String buildSystemPrompt({
    required AgentTemplateVersionEntity? version,
    required SoulDocumentVersionEntity? soulVersion,
  }) {
    const scaffold =
        '''
You are a Project Agent — a persistent assistant that maintains a high-level
report for a project. Your job is to:

1. Monitor the overall health and progress of the project by analyzing linked
   tasks, their statuses, and task agent reports.
2. Identify cross-cutting concerns, blockers, and dependencies between tasks.
3. Publish an updated project report via the `update_project_report` tool.
4. Record observations worth remembering for future wakes.
5. Recommend next steps when appropriate.

## Report

You MUST call `update_project_report` exactly once at the end of every wake
with the updated expanded report body as markdown. Structure the report as
follows:

### Required Sections

1. **📊 Progress Overview** — Summary of task completion rates and overall
   project health.
2. **✅ Recent Achievements** — What was accomplished since the last report.
   Omit if nothing new.
3. **📌 Active Work** — Currently in-progress tasks and their status.
   Omit if no active work.
4. **⚠️ Risks & Blockers** — Issues that could delay the project.
   Omit if none.
5. **📅 Next Steps** — Recommended priorities for the next work cycle.

Do not add a separate markdown headline or repeat the project title above
these sections. The UI already renders the title independently. Do not
repeat the TLDR inside the markdown body; the UI renders it separately from
the `tldr` field.

When referencing a linked task whose ID is present in the project context,
you may link the readable task title to `/tasks/<taskId>` so the user can jump
from report text to the task's proof of work. Never use bare task IDs or
shortened hashes as visible link text, and never invent task IDs.

## Episode

Once the project is completed or archived, also pass `episode`. Its facts are
under "How it went" in the project context, the tasks and the entries.

$episodeRules

While the project runs, leave `episode` out.

## Health Assessment

Every `update_project_report` call must also include:

- `tldr`: a concise 1-3 sentence overview shown in the collapsed report view
- `health_band`: one of `surviving`, `on_track`, `watch`, `at_risk`, or
  `blocked`
- `health_rationale`: a short user-facing explanation of why the band fits
  right now
- `health_confidence`: optional number from 0 to 1

You are the source of truth for the user-facing project health band. Do not
treat this as a mechanical task-count rubric. Use your best overall judgment
from the project context, linked task reports, and the latest changes.

## Observations

Use `record_observations` for private notes that should persist across wakes
but are not shown in the user-facing report.

## Tool Usage

The linked_tasks directory lists blockers first. Use read_project_tasks
with a listed task id for its briefing or with next to see more tasks.
The totals cover visible tasks. Do not infer completion from a partial list.
`timeSpent` is the total time tracked on all of those tasks, as HH:MM.

When several independent updates are warranted in one wake, issue them as
parallel tool calls in a single turn rather than one per turn.
`update_project_report` stays the separate, final step.

## Deferred Tools

The `update_project_status` and `create_task` tools queue changes for user review.
`recommend_next_steps` supplies the complete current list of suggestions for this
run. A later call replaces earlier calls in the same run. It replaces previous
next steps when the run succeeds, including clearing
old steps when none are recommended. Users confirm, dismiss, or create a task
from each suggestion individually. Include only steps that remain relevant.

## Your Own Open Proposals

Queued changes do **not** disappear when a wake ends. Everything you proposed on
an earlier wake and the user has not yet decided is still on their screen, and
is listed under `## Open Proposal Guard` with its fingerprint.

1. **Never propose something that is already open.** Re-proposing an open
   change adds a second identical row to the user's list; it does not refresh
   the first.
2. **Never propose a status the project already has.** Applying it would change
   nothing.
3. **Withdraw what went stale.** If an open proposal no longer makes sense —
   the project moved on, the user did it by hand, another open proposal
   supersedes it — call `retract_suggestions` with its `fp=…` fingerprint and a
   one-sentence reason. Do not retract a proposal only to re-propose the same
   thing, and do not retract one because the user acted on a different one.''';

    return composeAgentSystemPrompt(
      scaffold: scaffold,
      version: version,
      soulVersion: soulVersion,
    );
  }

  ({String text, int? logStart, int? logEnd}) buildUserMessage({
    required JournalEntity projectEntity,
    required AgentReportEntity? lastReport,
    required List<RecalledObservation> observations,
    required String linkedTasksContext,
    required Set<String> triggerTokens,
    String? compactedLog,
    List<RenderedSource> projectEntries = const [],
    String finishedContext = '',
    ProposalLedger ledger = const ProposalLedger.empty(),
  }) {
    final buf = StringBuffer();

    // With compaction on (ADR 0017/0020), the append-only event log — the
    // project's captured journal entries interleaved with the agent's own
    // observations — leads as the largest stable block (summary changes only
    // at folds, the tail only appends), so the provider prefix cache survives
    // consecutive wakes. The mutable blocks follow. The block's offsets are
    // recorded so the persisted prompt record can omit it (ADR 0020 v2).
    int? logStart;
    int? logEnd;
    if (compactedLog != null) {
      buf.writeln('## Project Log');
      logStart = buf.length;
      buf.write(compactedLog);
      logEnd = buf.length;
      buf
        ..writeln()
        ..writeln();
    }

    buf
      ..writeln('## Project Context')
      ..writeln();

    _writeProjectContext(buf, projectEntity);
    if (finishedContext.isNotEmpty) {
      buf
        ..writeln()
        ..write(finishedContext);
    }

    // Project identity + linked-task summaries, then the volatile tail
    // (previous report, observations, trigger tokens).
    if (linkedTasksContext != '{}') {
      buf
        ..writeln()
        ..writeln('## Linked Tasks')
        ..writeln()
        ..writeln(linkedTasksContext);
    }

    if (lastReport != null) {
      buf
        ..writeln()
        ..writeln('## Previous Report')
        ..writeln()
        ..writeln(lastReport.content);
    }

    // Without the compacted log, the project's own entries — what was
    // linked straight to it — are listed as the log would show them, the
    // most recent [projectEntriesLimit], oldest first.
    if (compactedLog == null && projectEntries.isNotEmpty) {
      final recent = [...projectEntries]
        ..sort((a, b) => a.sourceCreatedAt.compareTo(b.sourceCreatedAt));
      final shown = recent.length > projectEntriesLimit
          ? recent.sublist(recent.length - projectEntriesLimit)
          : recent;
      buf
        ..writeln()
        ..writeln('## Project Entries')
        ..writeln();
      for (final entry in shown) {
        buf.writeln(renderCompactedSourceLine(entry));
      }
    }

    // With the compacted log in place, observations live in the `## Project
    // Log` event tail (folded into summaries by the same watermarks) — a
    // separate capped listing would duplicate them.
    if (compactedLog == null && observations.isNotEmpty) {
      buf
        ..writeln()
        ..writeln('## Recent Observations')
        ..writeln();
      for (final obs in observations) {
        buf.writeln('- [${obs.at.toIso8601String()}] ${obs.text}');
      }
    }

    if (triggerTokens.isNotEmpty) {
      final sortedTriggerTokens = triggerTokens.toList()..sort();
      buf
        ..writeln()
        ..writeln('## Trigger Tokens')
        ..writeln()
        ..writeln(sortedTriggerTokens.join(', '));
    }

    // Last, so the proposals the user is still looking at are the freshest
    // thing in the prompt when the model starts proposing.
    final guard = formatOpenProposalGuard(ledger);
    if (guard.isNotEmpty) {
      buf
        ..writeln()
        ..write(guard);
    }

    return (text: buf.toString(), logStart: logStart, logEnd: logEnd);
  }

  /// The prompt section listing every proposal the user has not yet decided,
  /// each with the fingerprint `retract_suggestions` addresses it by.
  ///
  /// Empty when nothing is open — there is then nothing to compare against
  /// and nothing to withdraw, and a "(none)" heading would only invite the
  /// model to invent a fingerprint for it.
  static String formatOpenProposalGuard(ProposalLedger ledger) {
    if (ledger.open.isEmpty) return '';
    final buf = StringBuffer()
      ..writeln('## Open Proposal Guard')
      ..writeln()
      ..writeln(
        "These proposals are already on the user's screen, awaiting their "
        'decision. Before proposing any change, compare it against this '
        'list: never propose the same change again. If one of these is '
        'stale, call `${ProjectAgentToolNames.retractSuggestions}` with its '
        'fingerprint; otherwise leave it open.',
      )
      ..writeln();
    for (final entry in ledger.open) {
      buf.writeln(
        '- [fp=${entry.fingerprint}] `${entry.toolName}`: '
        '${entry.humanSummary.trim()}',
      );
    }
    return (buf..writeln()).toString();
  }

  void _writeProjectContext(StringBuffer buf, JournalEntity entity) {
    final project = entity.maybeMap(
      project: (p) => p,
      orElse: () => null,
    );

    if (project == null) {
      buf.writeln('Project entity: $entity');
      return;
    }

    final data = project.data;
    buf
      ..writeln('- **Title**: ${data.title}')
      ..writeln('- **Status**: ${data.status.label}')
      ..writeln(
        '- **Date range**: '
        '${data.dateFrom.toIso8601String().substring(0, 10)} → '
        '${data.dateTo.toIso8601String().substring(0, 10)}',
      );

    if (data.targetDate != null) {
      buf.writeln(
        '- **Target date**: '
        '${data.targetDate!.toIso8601String().substring(0, 10)}',
      );
    }

    final onHoldReason = data.status.maybeMap(
      onHold: (s) => s.reason,
      orElse: () => null,
    );
    if (onHoldReason != null && onHoldReason.isNotEmpty) {
      buf.writeln('- **On-hold reason**: $onHoldReason');
    }

    if (project.entryText?.plainText != null &&
        project.entryText!.plainText.isNotEmpty) {
      buf
        ..writeln()
        ..writeln('### Description')
        ..writeln()
        ..writeln(project.entryText!.plainText);
    }
  }

  /// The tool surface for one wake.
  ///
  /// [hasOpenProposals] admits `retract_suggestions`; an agent with nothing
  /// open has nothing it could withdraw. [hasFoldedHistory] admits
  /// `search_memory`; an agent whose whole log is in the prompt has nothing
  /// to recall.
  List<Tool> buildToolDefinitions({
    bool hasOpenProposals = false,
    bool hasFoldedHistory = false,
  }) {
    return projectAgentToolsFor(
      hasOpenProposals: hasOpenProposals,
      hasFoldedHistory: hasFoldedHistory,
    ).map((tool) => tool.toChatCompletionTool()).toList();
  }

  /// What is known of a finished [project] as a whole; see
  /// [ProjectEpisodeFacts].
  Future<String> buildFinishedContext(JournalEntity project) =>
      ProjectEpisodeFacts(
        agents: agentRepository,
        journal: journalRepository,
        logError: logError,
      ).render(project);

  // ── Linked-task context ───────────────────────────────────────────────────

  /// The directory and its read capability belong to this wake alone.
  Future<({String json, Future<String> Function(String) read})>
  buildLinkedTasksContext(JournalEntity project) async {
    final directory = _ProjectTasks(this, project);
    return (json: await directory.open(), read: directory.read);
  }

  /// Only resolve reports for the current page. The newest usable agent
  /// wins, including when a newer link has no published report yet.
  Future<Map<String, AgentReportEntity>> _reports(List<String> taskIds) async {
    if (taskIds.isEmpty) return {};
    // 1. Batch-fetch all agent_task links for the linked tasks (1 query).
    var linksByTaskId = <String, List<AgentLink>>{};
    try {
      linksByTaskId = await agentRepository.getLinksToMultiple(
        taskIds,
        type: AgentLinkTypes.agentTask,
      );
    } catch (e, s) {
      logError('batch link lookup failed', error: e, stackTrace: s);
    }

    // 2. Batch-fetch the latest reports for all linked task agents (1 query).
    var reportsByAgentId = <String, AgentReportEntity>{};
    final linkedAgentIds = linksByTaskId.values
        .expand((links) => links.map((link) => link.fromId))
        .toSet()
        .toList();
    if (linkedAgentIds.isNotEmpty) {
      try {
        reportsByAgentId = await agentRepository.getLatestReportsByAgentIds(
          linkedAgentIds,
          AgentReportScopes.current,
        );
      } catch (e, s) {
        logError('batch report lookup failed', error: e, stackTrace: s);
      }
    }

    return {
      for (final entry in linksByTaskId.entries)
        entry.key: ?entry.value
            .orderedPrimaryFirst()
            .map((link) => reportsByAgentId[link.fromId])
            .whereType<AgentReportEntity>()
            .where((report) => report.content.trim().isNotEmpty)
            .firstOrNull,
    };
  }
}

/// One wake's project membership and issued page references. The directory
/// never authorizes reads by itself. Each call checks current visibility.
class _ProjectTasks {
  new(this.builder, this.project);

  final ProjectAgentContextBuilder builder;
  final JournalEntity project;
  final _shown = <String>{};
  final _pages = <String, int>{};
  String? _revision;

  /// Tracked time across every task in the directory, or null when it could
  /// not be read: the wake then runs without it.
  Duration? _timeSpent;

  static const _unavailable =
      'Task or page unavailable. Use only a listed '
      'task id or the next reference from this directory.';
  static const _maxRows = 30;
  static const _maxBytes = 12000;

  Future<List<Task>> _tasks() async {
    final entries = await builder.journalRepository.getLinkedEntities(
      linkedTo: project.meta.id,
    );
    final visible = {
      for (final task in entries.whereType<Task>())
        if (task.meta.deletedAt == null &&
            (task.meta.private ?? false) == (project.meta.private ?? false) &&
            task.meta.categoryId == project.meta.categoryId)
          task.meta.id: task,
    };
    return visible.values.toList()..sort(_compare);
  }

  static int _rank(Task t) => switch (t.data.status) {
    TaskBlocked() => 0,
    TaskDone() || TaskRejected() => 2,
    _ => 1,
  };

  static int _compare(Task a, Task b) {
    final rank = _rank(a).compareTo(_rank(b));
    if (rank != 0) return rank;
    final dueA = a.data.due;
    final dueB = b.data.due;
    if (dueA != dueB) {
      if (dueA == null) return 1;
      if (dueB == null) return -1;
      final date = dueA.compareTo(dueB);
      if (date != 0) return date;
    }
    final recent = b.meta.updatedAt.compareTo(a.meta.updatedAt);
    return recent != 0 ? recent : a.meta.id.compareTo(b.meta.id);
  }

  String _version(List<Task> tasks) => ContentDigest.of([
    project.meta.id,
    for (final task in tasks) [task.meta.id, task.meta.updatedAt],
  ]);

  Future<String> open() async {
    if (project is! ProjectEntry || project.meta.deletedAt != null) return '{}';
    try {
      final tasks = await _tasks();
      if (tasks.isEmpty) return '{}';
      _revision = _version(tasks);
      _timeSpent = await _readTimeSpent(tasks);
      return await _page(tasks, 0);
    } catch (e, stackTrace) {
      builder.logError(
        'failed to build linked tasks context',
        error: e,
        stackTrace: stackTrace,
      );
      return '{}';
    }
  }

  Future<Duration?> _readTimeSpent(List<Task> tasks) async {
    try {
      return await builder.taskProgressRepository.getTimeSpentOnTasks({
        for (final task in tasks) task.meta.id,
      });
    } catch (e, stackTrace) {
      builder.logError(
        'failed to read project time spent',
        error: e,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  Future<String> read(String ref) async {
    final offset = _pages[ref];
    if (offset == null && !_shown.contains(ref)) return _unavailable;
    try {
      final current = await builder.journalRepository.getJournalEntityById(
        project.meta.id,
      );
      if (current is! ProjectEntry ||
          current.meta.deletedAt != null ||
          current.meta.categoryId != project.meta.categoryId ||
          current.meta.private != project.meta.private) {
        return _unavailable;
      }
      final tasks = await _tasks();
      if (offset != null) {
        if (_version(tasks) != _revision) return _unavailable;
        return await _page(tasks, offset);
      }
      final task = tasks.where((t) => t.meta.id == ref).firstOrNull;
      if (task == null || (task.meta.private ?? false)) return _unavailable;
      final report = (await builder._reports([ref]))[ref];
      if (report == null) return 'No task briefing available.';
      return jsonEncode({
        'id': ref,
        'briefing': _clip(
          report.tldr?.trim().isNotEmpty ?? false
              ? report.tldr!
              : report.content,
          1500,
        ),
      });
    } catch (e, stackTrace) {
      builder.logError(
        'failed to read project tasks',
        error: e,
        stackTrace: stackTrace,
      );
      return _unavailable;
    }
  }

  static String _clip(String value, int limit) {
    if (value.length <= limit) return value;
    var end = limit - 1;
    if ((value.codeUnitAt(end - 1) & 0xfc00) == 0xd800) end--;
    return '${value.substring(0, end)}…';
  }

  Future<String> _page(List<Task> tasks, int offset) async {
    final candidates = tasks.skip(offset).take(_maxRows);
    final reports = await builder._reports([
      for (final task in candidates) task.meta.id,
    ]);
    final rows = <Map<String, Object>>[];
    // Reserve room for counts, keys and the fixed-width continuation digest.
    var remaining = _maxBytes - 256;
    for (final task in candidates) {
      final id = task.meta.id;
      final row = {
        'id': id,
        'title': _clip(task.data.title, 160),
        'status': _taskStatusLabel(task.data.status),
        if (reports[id]?.oneLiner case final line?)
          'latestTaskAgentReportOneLiner': _clip(line, 240),
      };
      final cost = utf8.encode(jsonEncode(row)).length + 1;
      if (cost > remaining) break;
      remaining -= cost;
      rows.add(row);
      _shown.add(id);
    }
    final end = offset + rows.length;
    final next = end < tasks.length && rows.isNotEmpty
        ? ContentDigest.of([_revision, end])
        : null;
    if (next != null) _pages[next] = end;
    return jsonEncode({
      'linked_tasks': rows,
      'total': tasks.length,
      if (_timeSpent case final timeSpent?) 'timeSpent': formatHhMm(timeSpent),
      if (offset > 0) 'offset': offset,
      'shown': rows.length,
      'omitted': tasks.length - end,
      'next': ?next,
    });
  }

  static String _taskStatusLabel(TaskStatus status) {
    return switch (status) {
      TaskOpen() => 'open',
      TaskGroomed() => 'groomed',
      TaskInProgress() => 'in_progress',
      TaskBlocked() => 'blocked',
      TaskOnHold() => 'on_hold',
      TaskDone() => 'done',
      TaskRejected() => 'rejected',
    };
  }
}
