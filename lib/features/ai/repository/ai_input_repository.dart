import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/task_chat_line.dart';
import 'package:lotti/classes/ai_input.dart';
import 'package:lotti/classes/checklist_item_data.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/agents/agent_database.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/database/conversions.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/shown_checklist_items.dart';
import 'package:lotti/features/ai/repository/linked_task_context_builder.dart';
import 'package:lotti/features/ai/repository/task_summary_resolver.dart';
import 'package:lotti/features/ai/state/task_chat_reader_provider.dart';
import 'package:lotti/features/ai/util/image_ai_responses.dart';
import 'package:lotti/features/categories/domain/category_knowledge_brief.dart';
import 'package:lotti/features/labels/utils/assigned_labels_util.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/repositories/project_repository.dart';
import 'package:lotti/logic/repositories/task_progress_repository.dart';
import 'package:lotti/providers/agent_repository_providers.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/utils/entry_tools.dart';
import 'package:lotti/utils/task_state_markdown.dart';
import 'package:lotti/widgets/charts/utils.dart';

/// Repository for preparing AI input data from journal entities.
///
/// This repository is responsible for data construction only - it returns
/// pure data structures without any prompt-specific semantics (e.g., notes
/// about how to use the data). Prompt semantics belong in `PromptBuilderHelper`.
///
/// ## Performance Considerations
///
/// The linked task context methods use **batched database queries** to avoid
/// N+1 query problems. When processing multiple linked tasks:
/// - A single call to [JournalDb.getBulkLinkedEntities] fetches all linked
///   entities for all tasks
/// - Time spent and latest summaries are derived from this pre-fetched data
/// - Labels are resolved via O(1) cache lookups from [EntitiesCacheService]
class AiInputRepository {
  new(
    this.ref, {
    required this._taskSummaryResolver,
    required this._projectRepository,
    this._agentRepository,
    this._domainLogger,
    this._readTaskChat,
  });

  final JournalDb _db = getIt<JournalDb>();
  late final LinkedTaskContextBuilder _linkedTaskContextBuilder =
      LinkedTaskContextBuilder(
        db: _db,
        taskSummaryResolver: _taskSummaryResolver,
        entitiesCache: getIt<EntitiesCacheService>(),
      );
  final Ref ref;
  final TaskSummaryResolver _taskSummaryResolver;
  final ProjectRepository _projectRepository;
  final AgentRepository? _agentRepository;
  final DomainLogger? _domainLogger;

  /// Reads what was said in a task's chats; null leaves it out.
  final TaskChatReader? _readTaskChat;

  Future<JournalEntity?> getEntity(String id) async {
    return _db.journalEntityById(id);
  }

  Future<AiResponseEntry?> createAiResponseEntry({
    required AiResponseData data,
    required DateTime start,
    String? linkedId,
    String? categoryId,
    String? id,
  }) async {
    return ref
        .read(persistenceLogicProvider)
        .createAiResponseEntry(
          data: data,
          dateFrom: start,
          linkedId: linkedId,
          categoryId: categoryId,
          id: id,
        );
  }

  /// Creates a directed link from [fromId] to [toId].
  ///
  /// Used to give a generated response a second parent beyond the one
  /// established at creation time — e.g. a coding prompt is created linked to
  /// its parent task and then additionally linked from the source audio/text
  /// entry so it surfaces in both linked-entries lists.
  Future<bool> createLink({
    required String fromId,
    required String toId,
  }) async {
    return ref
        .read(persistenceLogicProvider)
        .createLink(fromId: fromId, toId: toId);
  }

  Future<AiInputTaskObject?> generate(String id) async {
    final task = await getEntity(id);
    return task is Task ? _taskInput(task, includeLogEntries: true) : null;
  }

  Future<List<AiInputLogEntryObject>> _logEntries(String id) async {
    final logEntries = <AiInputLogEntryObject>[];
    final linkedEntities = await _db.getLinkedEntities(id);
    final aiResponsesByImageId = await fetchAiResponsesForImages(
      getBulkLinkedEntities: _db.getBulkLinkedEntities,
      linkedEntities: linkedEntities,
    );

    for (final linked in linkedEntities) {
      if (linked is JournalEntry ||
          linked is JournalImage ||
          linked is JournalAudio) {
        String? audioTranscript;
        String? transcriptLanguage;
        String? entryType;
        List<AiInputAiResponseObject>? aiResponses;
        final editedText = linked.entryText?.plainText;
        // An explicit edit (even to empty string) takes precedence over transcript
        final hasEditedText = editedText != null;

        if (linked is JournalAudio) {
          entryType = 'audio';
          // Only include original transcript if user hasn't edited the text.
          // When entryText exists, it represents the user's corrections and
          // should take precedence over the raw transcript.
          if (!hasEditedText) {
            final transcripts = linked.data.transcripts;
            if (transcripts != null && transcripts.isNotEmpty) {
              final latestTranscript = transcripts.last;
              audioTranscript = latestTranscript.transcript;
              transcriptLanguage = latestTranscript.detectedLanguage;
            }
          }
        } else if (linked is JournalImage) {
          entryType = 'image';
          // Nest all AI analyses (summary, OCR, …) so the model can reason
          // over extracted image content — dates, names, amounts — that
          // lives only in those responses, not on the image entry itself.
          final analysisEntries = aiResponsesByImageId[linked.meta.id];
          if (analysisEntries != null) {
            aiResponses = [
              for (final response in analysisEntries)
                AiInputAiResponseObject(
                  model: response.data.model,
                  generatedAt: response.meta.dateFrom,
                  text: response.data.response,
                ),
            ];
          }
        } else if (linked is JournalEntry) {
          entryType = 'text';
        }

        logEntries.add(
          AiInputLogEntryObject(
            creationTimestamp: linked.meta.dateFrom,
            loggedDuration: formatHhMm(entryDuration(linked)),
            text: editedText ?? '',
            audioTranscript: audioTranscript,
            transcriptLanguage: transcriptLanguage,
            entryType: entryType,
            aiResponses: aiResponses,
          ),
        );
      }
    }

    for (final line
        in await _readTaskChat?.call(id) ?? const <TaskChatLine>[]) {
      logEntries.add(
        AiInputLogEntryObject(
          creationTimestamp: line.at,
          loggedDuration: formatHhMm(Duration.zero),
          text: line.text,
          entryType: line.entryType,
        ),
      );
    }

    return logEntries;
  }

  Future<AiInputTaskObject> _taskInput(
    Task task, {
    required bool includeLogEntries,
  }) async {
    final progressRepository = ref.read(taskProgressRepositoryProvider);
    final timeSpent = await calculateTimeSpentWithRepo(
      task.id,
      progressRepository,
    );

    final logEntries = includeLogEntries
        ? await _logEntries(task.id)
        : const <AiInputLogEntryObject>[];
    final checklistIds = task.data.checklistIds ?? [];

    final checklists = [
      for (final checklistId in checklistIds)
        if (await _db.journalEntityById(checklistId) case final Checklist c) c,
    ];
    // The items each checklist shows: those naming it (ADR 0105), so an item
    // two checklists list reaches the model once.
    final shown = await readShownChecklistItems(_db, checklists);
    final checklistItems = <ChecklistItemData>[
      for (final checklist in checklists)
        for (final item in shown[checklist.meta.id] ?? <ChecklistItem>[])
          item.data.copyWith(id: item.meta.id),
    ];

    final actionItems = checklistItems
        .map(
          (item) => AiActionItem(
            title: item.title,
            completed: item.isChecked,
            isArchived: item.isArchived,
            id: item.id,
            checkedBy: item.checkedBy.name,
            checkedAt: item.checkedAt,
            checkedStateApproval: switch (item.checkedStateApproval) {
              final approval? => AiChecklistApproval(
                isChecked: item.isChecked,
                approvedAt: approval.approvedAt,
                approvalMode: approval.approvalMode,
              ),
              null => null,
            },
            titleApproval: _promptApproval(item.titleApproval),
            archivedStateApproval: _promptApproval(item.archivedStateApproval),
          ),
        )
        .toList();

    final aiInput = AiInputTaskObject(
      title: task.data.title,
      status: task.data.status.map(
        open: (_) => 'OPEN',
        groomed: (_) => 'GROOMED',
        inProgress: (_) => 'IN PROGRESS',
        blocked: (_) => 'BLOCKED',
        onHold: (_) => 'ON HOLD',
        done: (_) => 'DONE',
        rejected: (_) => 'REJECTED',
      ),
      priority: task.data.priority.short,
      creationDate: task.meta.createdAt,
      dueDate: task.data.due,
      actionItems: actionItems,
      logEntries: logEntries,
      estimatedDuration: formatHhMm(task.data.estimate ?? Duration.zero),
      timeSpent: formatHhMm(timeSpent),
      languageCode: task.data.languageCode,
    );

    return aiInput;
  }

  Future<String?> buildTaskDetailsJson({
    required String id,
    bool includeLogEntries = true,
  }) async {
    final aiInput = await generate(id);

    if (aiInput == null) {
      return null;
    }

    // Start with the base task JSON
    final base = aiInput.toJson();

    // Agent wakes with compaction enabled (ADR 0020/0017) drop the inline log
    // entries here: the verbatim/distilled log is supplied separately from the
    // captured input frontier + summary, so it isn't duplicated in this header.
    if (!includeLogEntries) {
      base.remove('logEntries');
    }

    // Extend with assigned labels [{id,name}] when available
    try {
      final entity = await _db.journalEntityById(id);
      if (entity is Task) {
        final ids = entity.meta.labelIds ?? const <String>[];
        if (ids.isNotEmpty) {
          base['labels'] = await buildAssignedLabelTuples(db: _db, ids: ids);
        } else {
          base['labels'] = <Map<String, String>>[];
        }

        // Phase 3: include suppressed label IDs for transparency
        final suppressed = entity.data.aiSuppressedLabelIds;
        if (suppressed != null && suppressed.isNotEmpty) {
          base['aiSuppressedLabelIds'] = suppressed.toList();
        } else {
          base['aiSuppressedLabelIds'] = <String>[];
        }
      }
    } catch (_) {
      // On lookup failure, omit labels extension silently
    }

    const encoder = JsonEncoder.withIndent('    ');
    final jsonString = encoder.convert(base);
    return jsonString;
  }

  /// Builds the compact markdown task-**state** block agent wakes use instead
  /// of [buildTaskDetailsJson] when compaction is on (ADR 0017/0020): the log
  /// is supplied separately from the captured event log, so this carries only
  /// the mutable task facts (status, time, due, labels, checklist with item
  /// ids). Returns null when [id] does not resolve to a task.
  ///
  /// Materialize once per wake. Defer the visible variant until the wake
  /// passes the unchanged-input gate, without querying the log or images.
  Future<({String fingerprint, String Function() prompt})?>
  buildTaskStateMarkdown(String id) async {
    final entity = await getEntity(id);
    if (entity is! Task) return null;
    final aiInput = await _taskInput(entity, includeLogEntries: false);

    var labels = const <Map<String, String>>[];
    var suppressedLabelIds = const <String>[];
    try {
      final ids = entity.meta.labelIds ?? const <String>[];
      if (ids.isNotEmpty) {
        labels = await buildAssignedLabelTuples(db: _db, ids: ids);
      }
      suppressedLabelIds =
          entity.data.aiSuppressedLabelIds?.toList() ?? const <String>[];
    } catch (_) {
      // On lookup failure, omit the labels extension silently (the same
      // contract as buildTaskDetailsJson).
    }
    String render({required bool includeTimeSpent}) => renderTaskStateMarkdown(
      aiInput,
      labels: labels,
      suppressedLabelIds: suppressedLabelIds,
      includeTimeSpent: includeTimeSpent,
    );
    return (
      fingerprint: render(includeTimeSpent: false),
      prompt: () => render(includeTimeSpent: true),
    );
  }

  /// The knowledge brief of [taskId]'s category, or null when the task has
  /// no category or the category carries no brief.
  ///
  /// The one seam both injectors share — the task-agent wake and the coding
  /// prompt — so they can never disagree on what the brief says. The category
  /// is read past the private-entries gate (`getCategoryByIdForIntegrity`):
  /// the task itself arrives through the unfiltered `journalEntityById`, and a
  /// wake for a task in a private category must not silently lose its brief
  /// because private entries happen to be hidden on screen. Never throws: a
  /// prompt without the brief is still a usable prompt.
  Future<String?> buildCategoryKnowledge(String taskId) async {
    try {
      final entity = await _db.journalEntityById(taskId);
      final categoryId = entity?.meta.categoryId;
      if (categoryId == null) return null;
      return categoryKnowledgeBriefOf(
        await _db.getCategoryByIdForIntegrity(categoryId),
      );
    } catch (error, stackTrace) {
      _domainLogger?.error(
        LogDomain.ai,
        error,
        message: 'buildCategoryKnowledge failed',
        stackTrace: stackTrace,
        subDomain: 'AiInputRepository',
      );
      return null;
    }
  }

  /// Build parent project context for a task-agent wake.
  ///
  /// Embeds the parent project agent's report as a compact `oneLiner`/`tldr`
  /// summary rather than its full markdown body, to keep each wake's prompt
  /// (and prefill cost) small. Returns `{}` when the task is not linked to a
  /// project, or — unless [requireReport] is false, as for a task document,
  /// which still wants the project's state — when no usable current
  /// project-agent report exists; the report is then left out.
  Future<String> buildProjectContextJsonForTask(
    String taskId, {
    bool requireReport = true,
  }) async {
    try {
      final project = await _projectRepository.getProjectForTask(taskId);
      if (project == null) return '{}';

      final report = await _agentRepository?.getLatestProjectReportForProjectId(
        project.id,
      );
      if (report == null && requireReport) return '{}';

      final data = <String, dynamic>{
        'project': <String, dynamic>{
          'id': project.id,
          'title': project.data.title,
          'status': project.data.status.toDbString,
          'targetDate': project.data.targetDate?.toIso8601String(),
          'categoryId': project.meta.categoryId,
        },
        if (report != null)
          'latestProjectAgentReport': <String, dynamic>{
            'agentId': report.agentId,
            'createdAt': report.createdAt.toIso8601String(),
            'oneLiner': report.oneLiner,
            'tldr': report.tldr,
            // Full `content` intentionally omitted: embedding another agent's
            // full report body inflated every wake's prefill. The compact
            // `oneLiner`/`tldr` carry current state; detail can be fetched on
            // demand via a `read_full_report` tool if added later.
          },
      };

      const encoder = JsonEncoder.withIndent('    ');
      return encoder.convert(data);
    } catch (error, stackTrace) {
      _domainLogger?.error(
        LogDomain.ai,
        error,
        message: 'buildProjectContextJsonForTask failed',
        stackTrace: stackTrace,
        subDomain: 'AiInputRepository',
      );
      return '{}';
    }
  }

  /// Build label tuples from the cache service.
  ///
  /// Uses [EntitiesCacheService] for O(1) lookups per label, avoiding
  /// additional database queries. Falls back to the ID as the name if
  /// a label definition is not found in cache.

  /// Build context for tasks that link TO this task (children/subtasks).
  /// These are tasks where the current task is the target of the link.
  ///
  /// Shared by [buildLinkedTasksJson] and Task Agent context assembly.
  Future<List<AiLinkedTaskContext>> buildLinkedFromContext(
    String taskId, {
    bool includeSummaries = false,
  }) async {
    // Get entities that link TO this task (where toId = taskId)
    final linkedEntities = await _db.getLinkedToEntities(taskId);
    final tasks =
        linkedEntities
            .map(fromDbEntity)
            .whereType<Task>()
            .where((t) => t.meta.deletedAt == null)
            .toList()
          ..sort(_byCreationThenId);

    return _linkedTaskContextBuilder.buildBatched(
      tasks,
      includeSummaries: includeSummaries,
    );
  }

  // Linked tasks created together can arrive in different orders after sync.
  static int _byCreationThenId(Task a, Task b) {
    final byDate = a.meta.createdAt.compareTo(b.meta.createdAt);
    return byDate != 0 ? byDate : a.id.compareTo(b.id);
  }

  /// Build context for tasks this task links TO (parents/epics).
  /// These are tasks where the current task is the source of the link.
  ///
  /// Shared by [buildLinkedTasksJson] and Task Agent context assembly.
  Future<List<AiLinkedTaskContext>> buildLinkedToContext(
    String taskId, {
    bool includeSummaries = false,
  }) async {
    // Get entities that this task links TO (where fromId = taskId)
    final linkedEntities = await _db.getLinkedEntities(taskId);
    final tasks =
        linkedEntities
            .whereType<Task>()
            .where((t) => t.meta.deletedAt == null)
            .toList()
          ..sort(_byCreationThenId);

    return _linkedTaskContextBuilder.buildBatched(
      tasks,
      includeSummaries: includeSummaries,
    );
  }

  // Legacy `_getLatestSummaryFromEntities` removed — summary resolution
  // (agent report → legacy AI response) is now handled by TaskSummaryResolver.

  /// Build the full linked tasks JSON for a task.
  ///
  /// Returns a JSON object with:
  /// - `linked_from`: Child/subtask contexts (tasks that link TO this task)
  /// - `linked_to`: Parent/epic contexts (tasks this task links TO)
  ///
  /// **Note**: This method returns pure data only. Prompt-specific semantics
  /// (e.g., notes about using web search for external links) are added by
  /// `PromptBuilderHelper._buildLinkedTasksJson()` to maintain separation of
  /// concerns between data construction and prompt building.
  Future<String> buildLinkedTasksJson(String taskId) async {
    final linkedFrom = await buildLinkedFromContext(
      taskId,
      includeSummaries: true,
    );
    final linkedTo = await buildLinkedToContext(taskId, includeSummaries: true);

    final data = <String, dynamic>{
      'linked_from': linkedFrom.map((c) => c.toJson()).toList(),
      'linked_to': linkedTo.map((c) => c.toJson()).toList(),
    };

    const encoder = JsonEncoder.withIndent('    ');
    return encoder.convert(data);
  }
}

/// Only the approval's time and gesture reach the prompt; the approved value
/// is the item's current one, already on the action item.
AiChecklistApproval? _promptApproval(ChecklistItemProvenance? approval) =>
    approval == null
    ? null
    : AiChecklistApproval(
        approvedAt: approval.approvedAt,
        approvalMode: approval.approvalMode,
      );

final aiInputRepositoryProvider = Provider<AiInputRepository>(
  aiInputRepository,
  name: 'aiInputRepositoryProvider',
);
AiInputRepository aiInputRepository(Ref ref) {
  final agentRepository = getIt.isRegistered<AgentDatabase>()
      ? AgentRepository(ref.read(agentDatabaseProvider))
      : null;
  return AiInputRepository(
    ref,
    taskSummaryResolver: TaskSummaryResolver(
      agentRepository,
      domainLogger: ref.watch(domainLoggerProvider),
    ),
    projectRepository: ref.read(projectRepositoryProvider),
    agentRepository: agentRepository,
    domainLogger: ref.watch(domainLoggerProvider),
    // Read when a task is: the reader is the agents feature's, wired at the
    // composition root.
    readTaskChat: (taskId) => ref.read(taskChatReaderProvider)(taskId),
  );
}
