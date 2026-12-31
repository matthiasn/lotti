import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/proposal_ledger.dart';
import 'package:lotti/classes/ai_input.dart';
import 'package:lotti/classes/directed_relation.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/agents/projection/decision_events.dart';
import 'package:lotti/features/agents/service/attention_claim_maintenance_service.dart';
import 'package:lotti/features/agents/sync/agent_sync_service.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/tools/correction_examples_builder.dart';
import 'package:lotti/features/agents/tools/task_agent_tool_gate.dart';
import 'package:lotti/features/agents/tools/task_label_handler.dart';
import 'package:lotti/features/agents/util/agent_error_logging.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/agents/workflow/linked_task_directory.dart';
import 'package:lotti/features/agents/workflow/task_agent_evidence_synthesis.dart';
import 'package:lotti/features/agents/workflow/task_agent_report_policy.dart';
import 'package:lotti/features/agents/workflow/task_project_options.dart';
import 'package:lotti/features/agents/workflow/task_words.dart';
import 'package:lotti/features/ai/repository/ai_input_repository.dart';
import 'package:lotti/logic/repositories/task_progress_repository.dart';
import 'package:lotti/services/time_service.dart';
import 'package:openai_dart/openai_dart.dart';

part 'task_agent_context_builder_formatters.dart';

/// Builds the task-agent wake prompt: attention claims, linked tasks,
/// observation payloads, timer/time-entry sections, tool definitions, and the
/// final user message.
///
/// Extracted from `TaskAgentWorkflow` as a standalone collaborator. Every
/// method here reads from the injected repositories (or transforms its inputs)
/// and produces a context string / object — none mutate workflow state. The
/// workflow holds an instance and delegates to it.
/// How many of its newest observations a task agent's wake reads.
const taskObservationLookback = 20;

/// The opening of the wake payload's `## Project` section, for a task that
/// belongs to no project while its category has some; the projects follow as
/// JSON. See the scaffold's project guidance
/// (`TaskAgentPromptBuilder.projectCueRule`).
const taskNeedsProjectNotice =
    'This task belongs to no project. The projects of its category it could '
    'belong to:';

/// The wake payload's `## Status` section, for an OPEN task with time tracked
/// on it: work has begun. See the scaffolds' status guidance
/// (`TaskAgentPromptBuilder.inProgressCueRule`).
const taskTimeTrackedWhileOpenNotice =
    'This task is still OPEN, but time has been tracked on it, so work on it '
    'has begun.';

/// The wake payload's `## Status` section, for an OPEN task with no time
/// tracked on it yet: a time entry proposed in this wake — a task dictated
/// with its time recording — begins the work.
const taskOpenWithoutTrackedTimeNotice =
    'This task is OPEN and has no time tracked on it yet. A time entry you '
    'propose in this wake for work done on it would begin that work.';

class TaskAgentContextBuilder {
  new({
    required this.agentRepository,
    required this.syncService,
    required this.aiInputRepository,
    required this.journalDb,
    required this.logError,
    this.readAppLocale = platformLocale,
  });

  final AgentRepository agentRepository;
  final AgentSyncService syncService;
  final AiInputRepository aiInputRepository;
  final JournalDb journalDb;
  final LogErrorCallback logError;

  /// The language the app is shown in.
  final AppLocaleReader readAppLocale;

  Future<List<AttentionRequestEntity>> attentionClaimsForTask(
    String taskId,
  ) async {
    try {
      return await agentRepository.getAttentionClaimsForTarget(
        targetKind: 'task',
        targetId: taskId,
        limit: 20,
      );
    } catch (e, s) {
      logError(
        'failed to load task attention requests',
        error: e,
        stackTrace: s,
      );
      return const [];
    }
  }

  Future<({List<AttentionRequestEntity> claims, Task? task})>
  maintainAndLoadAttentionClaims({
    required String agentId,
    required String taskId,
    Task? task,
  }) async {
    var resolvedTask = task;
    try {
      if (resolvedTask == null) {
        final entity = await journalDb.journalEntityById(taskId);
        if (entity is Task) resolvedTask = entity;
      }
      if (resolvedTask != null) {
        await AttentionClaimMaintenanceService(
          agentRepository: agentRepository,
          syncService: syncService,
        ).settleTerminalTaskClaims(agentId: agentId, task: resolvedTask);
      }
    } catch (e, s) {
      logError(
        'failed to maintain task attention requests',
        error: e,
        stackTrace: s,
      );
    }
    return (
      claims: await attentionClaimsForTask(taskId),
      task: resolvedTask,
    );
  }

  /// Builds the wake's `## Linked Tasks` section and the ids it shows.
  ///
  /// Forked from [AiInputRepository.buildLinkedTasksJson] for the task-agent
  /// wake path:
  /// 1. Builds linked task context directly from linked task entities.
  /// 2. Removes legacy `latestSummary` fields.
  /// 3. Adds the one-liner of each linked task's latest task-agent report
  ///    when present — never its TL;DR or body, which the agent reads on
  ///    demand with `get_task_tldr` and `get_task_report`.
  /// 4. Holds the section to its budget ([LinkedTaskDirectory]), however
  ///    many tasks are linked.
  ///
  /// [LinkedTaskDirectory.taskIds] is the allowlist of the drill-down tools.
  /// A failure yields [LinkedTaskDirectory.empty]: no section, nothing to
  /// read.
  Future<LinkedTaskDirectory> buildLinkedTasksContext(String taskId) async {
    try {
      final linkedFrom = await aiInputRepository.buildLinkedFromContext(taskId);
      final linkedTo = await aiInputRepository.buildLinkedToContext(taskId);

      LinkedTaskRow rowOf(AiLinkedTaskContext context) => (
        task: context,
        row: Map<String, dynamic>.from(context.toJson())
          ..remove('latestSummary'),
      );
      final linkedFromRows = linkedFrom.map(rowOf).toList();
      final linkedToRows = linkedTo.map(rowOf).toList();
      final allRows = [
        for (final entry in [...linkedFromRows, ...linkedToRows]) entry.row,
      ];

      if (allRows.isEmpty) {
        return LinkedTaskDirectory.empty;
      }

      await _annotateRelations(taskId, allRows);

      final taskIds = allRows
          .map((row) => row['id'])
          .whereType<String>()
          .where((id) => id.isNotEmpty)
          .toSet();

      // One shared policy picks each linked task's report — its agent links
      // newest first, the first agent with a non-empty current report — so
      // the drill-down tools (`RelatedTaskLookup`) read exactly the report
      // whose one-liner this row shows. Two batched queries, not one per
      // task: the earlier per-row fan-out queued thousands of lookups behind
      // the writer lock (2026-05-10 desktop slow_queries log).
      var reportByTaskId = const <String, AgentReportEntity>{};
      if (taskIds.isNotEmpty) {
        try {
          reportByTaskId = await agentRepository.getUsableTaskReportsForTaskIds(
            taskIds.toList(),
          );
        } catch (e, s) {
          logError(
            'linked task report lookup failed',
            error: e,
            stackTrace: s,
          );
        }
      }

      for (final row in allRows) {
        final linkedTaskId = row['id'];
        if (linkedTaskId is! String || linkedTaskId.isEmpty) {
          continue;
        }

        final linkedReport = reportByTaskId[linkedTaskId];
        if (linkedReport == null) {
          // Static absence marker so the model can distinguish "no report
          // published yet" from "no work" — and so it never has to infer
          // either from missing fields. Static (not derived from createdAt),
          // so it does not churn the prompt.
          row['summaryStatus'] = 'none';
          continue;
        }

        row['summaryStatus'] = 'present';
        row['taskAgentId'] = linkedReport.agentId;
        row[LinkedTaskDirectory.oneLinerKey] = linkedReport.oneLiner;
      }

      return LinkedTaskDirectory.build(
        linkedFrom: linkedFromRows,
        linkedTo: linkedToRows,
      );
    } catch (e, stackTrace) {
      logError(
        'failed to build linked tasks context',
        error: e,
        stackTrace: stackTrace,
      );
      return LinkedTaskDirectory.empty;
    }
  }

  /// Builds the wake's `## People` section: the people the task is with —
  /// those whose timeline holds it, the `RelationshipLink`s the task header
  /// shows — one line each, by name (and the nickname the user calls them,
  /// where it differs), followed by the summary their relationship agent's
  /// latest briefing gives (its TL;DR, else its one-liner) when they have one.
  ///
  /// Private-filtered like the header, so a person hidden from the user is
  /// absent here too; contact channels never enter it. Empty for a task with
  /// nobody, and a failed read degrades to empty rather than failing the
  /// wake.
  Future<String> buildPeopleContext(String taskId) async {
    try {
      final ids = await journalDb.relationshipLinkSources(taskId);
      if (ids.isEmpty) return '';
      final people =
          (await journalDb.getLiveEntitiesOfTypesByIds(
            ids,
            types: const {'Relationship'},
          )).whereType<RelationshipEntry>().toList()..sort(
            (a, b) => a.data.title.toLowerCase().compareTo(
              b.data.title.toLowerCase(),
            ),
          );
      final lines = <String>[];
      for (final person in people) {
        final name = person.data.title.trim();
        final nickname = person.data.nickname?.trim();
        final names = nickname == null || nickname.isEmpty || nickname == name
            ? name
            : '$name ("$nickname")';
        final report = await agentRepository.getLatestReport(
          relationshipAgentIdFor(person.meta.id),
          AgentReportScopes.current,
        );
        final summary =
            [
                  report?.tldr,
                  report?.oneLiner,
                ]
                .map((text) => text?.trim())
                .firstWhere(
                  (text) => text != null && text.isNotEmpty,
                  orElse: () => null,
                );
        lines.add(summary == null ? '- $names' : '- $names: $summary');
      }
      return lines.join('\n');
    } catch (e, s) {
      logError('failed to build people context', error: e, stackTrace: s);
      return '';
    }
  }

  /// Adds a `relations` array to each linked-task row: the directed wire
  /// phrases (ADR 0042) describing how the CURRENT task relates to that row's
  /// task, e.g. `["blocks"]` or `["is_superseded_by", "relates_to"]`.
  ///
  /// One bulk link query; failures leave the rows unannotated rather than
  /// failing the wake. The phrases are the same vocabulary the `link_task`
  /// tool accepts, so the model can read a row's existing relationships in
  /// exactly the terms it would use to propose a new one.
  Future<void> _annotateRelations(
    String taskId,
    List<Map<String, dynamic>> rows,
  ) async {
    try {
      final links = await journalDb.linksForEntryIdsBidirectional({taskId});
      final relationsByOtherId = <String, List<String>>{};
      for (final link in links) {
        if (link.deletedAt != null || link.hidden == true) continue;
        final type = entryLinkTypeOf(link);
        if (type == EntryLinkType.rating || type == EntryLinkType.project) {
          continue;
        }
        // The anchor reads a link it originates as the primary phrase and an
        // incoming one as the inverse phrase — the same swap the UI renders.
        final String otherId;
        final DirectedRelation relation;
        if (link.fromId == taskId) {
          otherId = link.toId;
          relation = DirectedRelation(type);
        } else if (link.toId == taskId) {
          otherId = link.fromId;
          relation = DirectedRelation(type, inverse: true);
        } else {
          continue;
        }
        relationsByOtherId
            .putIfAbsent(otherId, () => <String>[])
            .add(relation.wireName);
      }

      for (final row in rows) {
        final rowTaskId = row['id'];
        if (rowTaskId is! String) continue;
        final relations = relationsByOtherId[rowTaskId];
        if (relations != null && relations.isNotEmpty) {
          row['relations'] = relations;
        }
      }
    } catch (e, s) {
      logError(
        'failed to annotate linked-task relations',
        error: e,
        stackTrace: s,
      );
    }
  }

  /// Renders an "Active Running Timer" section describing whatever timer
  /// is currently running.
  ///
  /// Two shapes:
  ///
  /// - **Same task** — the timer belongs to the task being woken. The agent
  ///   gets the entryId, started time, tracked range, elapsed minutes, and
  ///   current entry text, and is told to propose `update_time_entry` with
  ///   only a summary instead of a parallel `create_time_entry` for that
  ///   ongoing work.
  /// - **Other task** — the timer belongs to a different task. The agent is
  ///   only told the tracked range (no id, no source task, no entry text)
  ///   so it can avoid proposing `create_time_entry` entries for this task
  ///   that overlap with that range. Details about the other task are
  ///   intentionally withheld.
  ///
  /// Returns an empty string when no timer is active.
  ///
  /// [TimeService] says which entry is running and for which task; the entry
  /// itself is read from the database. A text confirmed on another device
  /// arrives by sync and never passes through this device's service, whose
  /// snapshot keeps the text the timer started with until it restarts — the
  /// wake after that confirm must not show the agent the old text and invite
  /// it to propose the new one again. The snapshot stands in when the read
  /// fails.
  Future<String> _buildActiveTimerSection(
    TimeService? timeService,
    String taskId,
  ) async {
    if (timeService == null) return '';
    final snapshot = timeService.getCurrent();
    if (snapshot is! JournalEntry) return '';
    final current = await _storedTimer(snapshot);

    final dateFrom = current.meta.dateFrom;
    final now = clock.now();
    // A running timer's stored `dateTo` is whatever was last persisted — its
    // start, or the moment of its last save; [TimeService.start] emits the
    // live end only on its broadcast stream. Use `now` as the running endpoint
    // so the prompt — and the overlap guard for the cross-task branch —
    // reflects the actual tracked range. If `dateTo` is somehow ahead of
    // `now` (e.g. an injected fixture), respect it as a defensive upper bound.
    final dateTo = current.meta.dateTo.isAfter(now) ? current.meta.dateTo : now;
    final elapsedMinutes = dateTo.difference(dateFrom).inMinutes;
    final isSameTask = timeService.linkedFrom?.id == taskId;

    final buffer = StringBuffer()..writeln('## Active Running Timer');

    if (isSameTask) {
      final entryText = current.entryText?.plainText.trim() ?? '';
      buffer
        ..writeln(
          'A timer is currently running for THIS task. Do NOT propose a '
          'new `create_time_entry` for the work covered by this timer — '
          'propose `update_time_entry` with this entryId and only a richer '
          '`summary` instead; its start and end cannot change while it runs. '
          '`create_time_entry` is still appropriate for clearly distinct '
          'completed sessions that do not overlap this timer.',
        )
        ..writeln('- entryId: ${current.meta.id}')
        ..writeln('- started: ${dateFrom.toIso8601String()}')
        ..writeln(
          '- tracked: ${dateFrom.toIso8601String()} → '
          '${dateTo.toIso8601String()} '
          '(~$elapsedMinutes min elapsed)',
        )
        ..writeln(
          '- current text: '
          '${entryText.isEmpty ? '(empty)' : '"$entryText"'}',
        );
    } else {
      buffer
        ..writeln(
          'A timer is currently running for a DIFFERENT task. Details '
          'about that task are intentionally withheld. Do NOT propose '
          '`create_time_entry` entries on this task whose [startTime, '
          'endTime] interval overlaps the tracked range below — that '
          'time is already being recorded elsewhere. You may still '
          'propose entries for non-overlapping completed intervals. '
          'That timer is not part of this task, so it cannot be updated '
          'from this wake.',
        )
        ..writeln(
          '- tracked elsewhere: ${dateFrom.toIso8601String()} → '
          '${dateTo.toIso8601String()} '
          '(~$elapsedMinutes min elapsed)',
        );
    }

    buffer.writeln();
    return buffer.toString();
  }

  /// The running timer as stored, or [snapshot] when it cannot be read or is
  /// no longer a time entry.
  Future<JournalEntry> _storedTimer(JournalEntry snapshot) async {
    try {
      final stored = await journalDb.journalEntityById(snapshot.meta.id);
      if (stored is JournalEntry) return stored;
    } catch (error, stackTrace) {
      logError(
        'failed to read the running timer',
        error: error,
        stackTrace: stackTrace,
      );
    }
    return snapshot;
  }

  Future<String> _buildEditableTimeEntriesSection(
    TimeService? timeService,
    List<JournalEntity>? snapshot,
    String taskId,
  ) async {
    try {
      final runningId = timeService?.getCurrent()?.meta.id;
      final linkedEntries =
          snapshot ?? await journalDb.getLinkedEntities(taskId);
      final entries =
          linkedEntries
              .whereType<JournalEntry>()
              .where((entry) => entry.meta.id != runningId)
              .toList()
            ..sort((a, b) => b.meta.dateFrom.compareTo(a.meta.dateFrom));

      if (entries.isEmpty) return '';

      final buffer = StringBuffer()
        ..writeln('## Editable Time Entries')
        ..writeln(
          'These completed time-entry IDs are linked from THIS task. Only '
          "pass an `entryId` listed here — or the running timer's from the "
          'Active Running Timer section — to `update_time_entry`.',
        );

      for (final entry in entries) {
        final text = entry.entryText?.plainText.trim() ?? '';
        buffer
          ..writeln('- id: ${entry.meta.id}')
          ..writeln('  dateFrom: ${entry.meta.dateFrom.toIso8601String()}')
          ..writeln('  dateTo: ${entry.meta.dateTo.toIso8601String()}')
          ..writeln('  text: ${jsonEncode(text)}');
      }

      buffer.writeln();
      return buffer.toString();
    } catch (error, stackTrace) {
      logError(
        'failed to build editable time entries section',
        error: error,
        stackTrace: stackTrace,
      );
      return '';
    }
  }

  /// The `## Status` notice for [task], or null when it gets none.
  ///
  /// Only an OPEN task that has never been anything else gets one: a task
  /// the user moved back to OPEN keeps that status, and one BLOCKED or ON
  /// HOLD is not OPEN. It says whether time is tracked on the task — a timer
  /// running for it, or linked entries whose time counts towards its time
  /// spent. A failed read answers null: the cue is optional, the wake is not.
  Future<String?> _openStatusCue(
    Task? task,
    List<JournalEntity>? snapshot,
    TimeService? timeService,
    String taskId,
  ) async {
    if (task == null ||
        task.data.status is! TaskOpen ||
        task.data.statusHistory.any((status) => status is! TaskOpen)) {
      return null;
    }
    if (timeService?.getCurrent() != null &&
        timeService?.linkedFrom?.id == taskId) {
      return taskTimeTrackedWhileOpenNotice;
    }
    try {
      final linked = snapshot ?? await journalDb.getLinkedEntities(taskId);
      return TaskProgressRepository.sumTimeSpentFromEntities(linked) >
              Duration.zero
          ? taskTimeTrackedWhileOpenNotice
          : taskOpenWithoutTrackedTimeNotice;
    } catch (error, stackTrace) {
      logError(
        'failed to read the time tracked on the task',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Converts [AgentToolRegistry.taskAgentTools] to OpenAI-compatible
  /// [Tool] objects.
  ///
  /// [facts] drops tools whose precondition this wake does not meet. It
  /// defaults to permissive, so a caller that does not pass it advertises
  /// exactly what it always has.
  List<Tool> buildToolDefinitions({
    TaskAgentWakeFacts facts = TaskAgentWakeFacts.permissive,
  }) {
    final visible = visibleTaskAgentToolNames(facts);
    return AgentToolRegistry.taskAgentTools
        .where((def) => visible.contains(def.name))
        .map((def) {
          final optimizeReport = def.name == TaskAgentToolNames.updateReport;
          return Tool(
            type: 'function',
            function: FunctionDefinition(
              name: def.name,
              description: TaskAgentEvidenceSynthesis.toolDescription(
                def.name,
                def.description,
              ),
              parameters: optimizeReport
                  ? TaskAgentEvidenceSynthesis.updateReportParameters(
                      def.parameters,
                    )
                  : def.parameters,
            ),
          );
        })
        .toList();
  }

  /// Builds the user message for a wake cycle. [taskDetails] is the compact
  /// markdown task state when the read-flip succeeds, or the full JSON header
  /// (inline log included) for fallback prompts. [hasReport] makes report
  /// existence explicit and selects first-publication or material-change
  /// guidance; the prior report's prose is never injected. [reportFactDrifts]
  /// are the facts that report states that are no longer true, stated as a
  /// material change.
  ///
  /// [categoryKnowledge] is the user-written brief of the task's category
  /// (see `AiInputRepository.buildCategoryKnowledge`); it opens the stable
  /// prefix as a `## Category Knowledge` section and is omitted when blank.
  ///
  /// [agentState] supplies the agent's unmet-request flag, rendered in the
  /// volatile tail as `## Unmet Request` once the agent has ever flagged.
  ///
  /// Returns the full text plus the offsets of the embedded (derivable) log
  /// block, so the persisted prompt record can store only the non-derivable
  /// halves (ADR 0020 v2 prompt records).
  Future<({String text, int? logStart, int? logEnd})> buildUserMessage({
    required String agentId,
    required bool hasReport,
    required List<RecalledObservation> journalObservations,
    required String taskDetails,
    required String projectContextJson,
    required String linkedTasksJson,
    required Set<String> triggerTokens,
    required String taskId,
    List<JournalEntity>? linkedEntries,
    ProposalLedger ledger = const ProposalLedger.empty(),
    List<AttentionRequestEntity> attentionClaims = const [],
    Task? task,
    TimeService? timeService,
    String? compactedTaskLog,
    String? categoryKnowledge,
    String? pullRequestsContext,
    String? documentsContext,
    String? peopleContext,
    List<ReportFactDrift> reportFactDrifts = const [],
    List<TaskProjectOption> projectCandidates = const [],
    AgentStateEntity? agentState,
  }) async {
    final buffer = StringBuffer();

    // Ordering keeps provider prefix caches alive across consecutive wakes.
    // The stable header is the category knowledge brief (typed by the user)
    // and then the compacted task log (append-only between folds), which ends
    // the prefix. A block that is REWRITTEN rather than appended to lives in
    // the volatile tail below, however rarely it changes: one flipped byte
    // voids the cache for every byte after it. That covers the task-state
    // JSON (ticking timeSpent), the parent-project and linked-task summaries
    // (which embed OTHER agents' reports — see ADR 0027), the label lists
    // (rewritten whenever a label is assigned or suppressed), the category's
    // correction examples (newest first, so every correction shifts them),
    // timer, ledger, attention and trigger tokens. Observations append to the
    // log, so they stay in it. (This matches the project agent's ordering.)

    // Label context and correction examples, written into the tail below.
    final labelAndCorrectionContext = StringBuffer();
    // The task as passed, or as read here; the status cue reads it too.
    var resolvedTask = task;
    try {
      final taskEntity = task ?? await journalDb.journalEntityById(taskId);
      if (taskEntity is Task) {
        resolvedTask = taskEntity;
        // Label context for the assign_task_labels tool.
        final labelContext = await TaskLabelHandler.buildLabelContext(
          task: taskEntity,
          journalDb: journalDb,
        );
        if (labelContext.isNotEmpty) {
          labelAndCorrectionContext.write(labelContext);
        }

        // Correction examples for checklist item title accuracy.
        final correctionContext = await CorrectionExamplesBuilder.buildContext(
          task: taskEntity,
          journalDb: journalDb,
        );
        if (correctionContext.isNotEmpty) {
          labelAndCorrectionContext.write(correctionContext);
        }
      }
    } catch (e, s) {
      logError(
        'failed to build label/correction context',
        error: e,
        stackTrace: s,
      );
      // Non-fatal: continue without context.
    }

    // The category brief is shared by every task in the category, so an edit
    // voids each task's cached prefix once — the price of text a person
    // changes by hand, and why it opens the message above the log.
    final trimmedKnowledge = categoryKnowledge?.trim();
    if (trimmedKnowledge != null && trimmedKnowledge.isNotEmpty) {
      buffer
        ..writeln('## Category Knowledge')
        ..writeln()
        ..writeln(trimmedKnowledge)
        ..writeln();
    }

    final useCompactedLog =
        compactedTaskLog != null && compactedTaskLog.trim().isNotEmpty;

    int? logStart;
    int? logEnd;
    if (useCompactedLog) {
      // With compaction on (ADR 0017/0020), the task log is supplied as the
      // active summary + uncovered verbatim event tail from the captured log.
      // It is the largest stable block — the summary changes only at folds and
      // the tail is append-only between them — so it ends the stable prefix.
      // The task STATE moves BELOW it into the volatile tail: its time fields
      // tick on every working wake, and a single byte flipped upstream voids
      // the provider prefix cache for everything after it.
      buffer.writeln('## Task Log');
      logStart = buffer.length;
      buffer.write(compactedTaskLog);
      logEnd = buffer.length;
      buffer
        ..writeln()
        ..writeln();
    } else {
      buffer
        ..writeln('## Current Task Context')
        ..writeln('```json')
        ..writeln(taskDetails)
        ..writeln('```')
        ..writeln();
    }

    // --- Volatile tail: changes most across wakes, so it follows the stable
    // header above to keep that header byte-identical and prefix-cacheable. ---

    // Parent-project and linked-task summaries embed OTHER agents' latest
    // reports (their oneLiner / tldr), which change out-of-band with this
    // task's wakes (ADR 0027). They live here in the volatile tail — never in
    // the stable prefix — so a neighbor's republish cannot void this task's
    // warm log/prefix cache. Placed ahead of the ticking task-state so they
    // remain cacheable within the tail on wakes where no neighbor changed.
    if (projectContextJson.isNotEmpty && projectContextJson != '{}') {
      buffer
        ..writeln('## Parent Project Context')
        ..writeln('```json')
        ..writeln(projectContextJson)
        ..writeln('```')
        ..writeln();
    }

    // The task details never name the task's project, so without this a task
    // in none reads the same as one whose project has no report yet — and the
    // agent only looked for a project when the notes named one. The
    // candidates are listed inline, as the available labels are: a model in a
    // busy wake skips an optional read, and a live eval showed a bare "this
    // task has no project" was not enough to make it look.
    if (projectCandidates.isNotEmpty) {
      buffer
        ..writeln('## Project')
        ..writeln(taskNeedsProjectNotice)
        ..writeln('```json')
        ..writeln(renderTaskProjectOptions(projectCandidates))
        ..writeln('```')
        ..writeln();
    }

    if (linkedTasksJson.isNotEmpty && linkedTasksJson != '{}') {
      buffer
        ..writeln('## Linked Tasks')
        ..writeln('```json')
        ..writeln(linkedTasksJson)
        ..writeln('```')
        ..writeln();
    }

    // Who the task is with, each with their relationship agent's summary —
    // another agent's report, so volatile like the linked-task one-liners.
    if (peopleContext != null && peopleContext.isNotEmpty) {
      buffer
        ..writeln('## People')
        ..writeln(peopleContext)
        ..writeln();
    }

    // The task's pull requests, refreshed for this wake. Volatile like the
    // linked-task summaries — GitHub changes them out-of-band — so they sit
    // in the tail, never in the cached prefix. Their state is shown only
    // when this wake's refresh succeeded, so a checklist suggestion is never
    // derived from stale data.
    if (pullRequestsContext != null && pullRequestsContext.isNotEmpty) {
      buffer
        ..writeln('## Pull Requests')
        ..writeln(pullRequestsContext)
        ..writeln();
    }

    // The task's documents by id and title, never their text (ADR 0167):
    // a rename or a new version rewrites it, so it sits in the tail too.
    if (documentsContext != null && documentsContext.isNotEmpty) {
      buffer
        ..writeln('## Documents')
        ..writeln(documentsContext)
        ..writeln();
    }

    if (useCompactedLog) {
      buffer
        ..writeln('## Current Task Context')
        ..writeln(taskDetails)
        ..writeln();
    }

    buffer.write(labelAndCorrectionContext);

    // Unknown entries say nothing about what the user said, so no claim then.
    if (resolvedTask case final task?
        when task.data.languageCode == null && linkedEntries != null) {
      buffer.write(
        TaskWords(
          task: task,
          linkedEntries: linkedEntries,
        ).languageSection(appLocale: await readAppLocale()),
      );
    }

    final activeTimerSection = await _buildActiveTimerSection(
      timeService,
      taskId,
    );
    if (activeTimerSection.isNotEmpty) {
      buffer.write(activeTimerSection);
    }

    final editableTimeEntriesSection = await _buildEditableTimeEntriesSection(
      timeService,
      linkedEntries,
      taskId,
    );
    if (editableTimeEntriesSection.isNotEmpty) {
      buffer.write(editableTimeEntriesSection);
    }

    final statusCue = await _openStatusCue(
      resolvedTask,
      linkedEntries,
      timeService,
      taskId,
    );
    if (statusCue != null) {
      buffer
        ..writeln('## Status')
        ..writeln(statusCue)
        ..writeln();
    }

    // In compacted mode, resolved verdicts live in the `## Task Log` as
    // decision-tagged events and open proposal details render once in the
    // guard near the final instruction. Legacy fallback mode keeps a bounded
    // resolved-history ledger because it lacks the compacted decision events.
    final proposalLedgerSection = _formatProposalLedger(
      ledger,
      includeResolved: !useCompactedLog,
    );
    if (proposalLedgerSection.isNotEmpty) {
      buffer.write(proposalLedgerSection);
    }

    final attentionSection = _formatTaskAttentionRequests(
      attentionClaims,
      agentId: agentId,
    );
    if (attentionSection.isNotEmpty) {
      buffer.write(attentionSection);
    }

    final unmetRequestSection = _formatUnmetRequest(agentState);
    if (unmetRequestSection.isNotEmpty) {
      buffer.write(unmetRequestSection);
    }

    if (journalObservations.isNotEmpty) {
      // Inject prior critical observations first so the agent addresses
      // grievances and excellence notes before routine work. A note still in
      // the compacted log's tail is already in front of the model, so only
      // the ones folded into its summary are repeated here.
      _writePriorCriticalObservations(buffer, [
        for (final obs in journalObservations)
          if (!useCompactedLog ||
              !compactedTaskLog.contains('(id: ${obs.id}, '))
            obs,
      ]);

      // With compaction on, observations live in the `## Task Log` event tail
      // (interleaved as observation-tagged lines, folded into summaries by
      // the same watermarks) — a separate journal section would duplicate
      // them.
      if (!useCompactedLog) {
        buffer.writeln('## Agent Journal');
        // Recalled newest-first; reversed so the LLM reads them in
        // chronological order.
        for (final obs in journalObservations.reversed) {
          buffer.writeln('- [${obs.at.toIso8601String()}] ${obs.text}');
        }
        buffer.writeln();
      }
    }

    // The prior report's PROSE is deliberately NOT injected: the report is a
    // projection of the task log, not agent memory. Re-reading its own stale
    // conclusions as ground truth creates a feedback loop (a wrong "learning"
    // re-published verbatim every wake), and everything report-worthy is
    // already in the log, the observations, and the task state.
    buffer
      ..write(
        hasReport
            ? TaskAgentReportPolicy.existingReportContext
            : TaskAgentReportPolicy.firstReportContext,
      )
      ..write(
        hasReport && reportFactDrifts.isNotEmpty
            ? TaskAgentReportPolicy.factDriftContext(reportFactDrifts)
            : '',
      )
      ..write(
        TaskAgentReportPolicy.changedEntitiesContext(
          triggerTokens: triggerTokens,
          hasReport: hasReport,
        ),
      );

    final openProposalGuard = _formatOpenProposalGuard(ledger);
    if (openProposalGuard.isNotEmpty) {
      buffer.write(openProposalGuard);
    }

    buffer.writeln(TaskAgentReportPolicy.closingInstruction);

    return (text: buffer.toString(), logStart: logStart, logEnd: logEnd);
  }

  /// Writes a dedicated section for prior critical observations so the
  /// task agent can self-correct on grievances and reinforce excellence.
  static void _writePriorCriticalObservations(
    StringBuffer buffer,
    List<RecalledObservation> observations,
  ) {
    final grievances = <(DateTime, String)>[];
    final excellence = <(DateTime, String)>[];

    for (final obs in observations) {
      if (obs.priority != ObservationPriority.critical) continue;
      if (obs.category == ObservationCategory.excellence) {
        excellence.add((obs.at, obs.text));
      } else {
        // grievance, templateImprovement, or an unrecognized category
        grievances.add((obs.at, obs.text));
      }
    }

    if (grievances.isEmpty && excellence.isEmpty) return;

    buffer
      ..writeln('## Prior Critical Observations (Self-Review)')
      ..writeln(
        'The following critical observations were recorded in your previous '
        'wakes. Review them and adjust your behavior accordingly.',
      )
      ..writeln();

    if (grievances.isNotEmpty) {
      buffer.writeln('### Grievances');
      for (final (timestamp, text) in grievances) {
        buffer.writeln('- [${timestamp.toIso8601String()}] $text');
      }
      buffer.writeln();
    }

    if (excellence.isNotEmpty) {
      buffer.writeln('### Excellence (keep doing this)');
      for (final (timestamp, text) in excellence) {
        buffer.writeln('- [${timestamp.toIso8601String()}] $text');
      }
      buffer.writeln();
    }
  }
}
