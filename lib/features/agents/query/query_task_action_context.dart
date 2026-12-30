import 'package:lotti/classes/agents/task_chat_line.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/shown_checklist_items.dart';
import 'package:lotti/features/agents/model/task_document_source.dart';
import 'package:lotti/features/agents/query/query_journal_crawler.dart';
import 'package:lotti/features/agents/query/query_source_access.dart';
import 'package:lotti/features/agents/query/query_task_action_planner.dart';
import 'package:lotti/features/agents/tools/change_effect.dart';
import 'package:lotti/features/agents/workflow/change_proposal_filter.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';

/// Loads bounded, live task state for explicit user-requested changes. No
/// report, neighbour body or historical instruction is included. The task's
/// own documents are (ADR 0167), and so are its own notes and the words of
/// its recordings, so the agent asks only what they do not say (ADR 0237):
/// text and all, and the planner decides how much of it fits.
class QueryTaskActionContextLoader {
  const new({
    required this.access,
    this.documents,
    this.readChats,
    this.readSkills,
  });

  final QuerySourceAccess access;

  /// Where the task's documents are read; null leaves them out of the
  /// context, and the planner then offers no document proposal.
  final TaskDocumentSource? documents;

  /// Reads what was said in the task's chats; null leaves it out.
  final TaskChatReader? readChats;

  /// Reads the writing skills a proposed document may name; null leaves them
  /// out, and the user picks one on the proposal.
  final Future<List<DocumentSkill>> Function()? readSkills;

  /// The live documents of [taskId] by id, oldest first, each with its
  /// current text; null without a [documents] source.
  Future<Map<String, TaskDocumentText>?> _documentsOf(String taskId) async {
    final source = documents;
    if (source == null) return null;
    final texts = <String, TaskDocumentText>{};
    for (final summary in await source.documentsOf(taskId)) {
      final text = await source.read(taskId: taskId, documentId: summary.id);
      if (text != null) texts[summary.id] = text;
    }
    return texts;
  }

  /// What the user wrote or said on the task itself, newest first: its own
  /// text, its linked notes, each recording's words — as edited, else as
  /// transcribed last — and their side of its chats.
  static List<Map<String, Object?>> _notesOf(
    Task home,
    Iterable<JournalEntity> linked,
    List<TaskChatLine> chats,
  ) {
    final notes = [
      for (final entry in [home, ...linked.where((e) => e is! Task)])
        if (switch (entry) {
              Task() => ('task description', entry.entryText?.plainText),
              JournalEntry() => ('note', entry.entryText?.plainText),
              JournalAudio() => (
                'recording',
                entry.entryText?.plainText ??
                    entry.newestTranscript?.transcript,
              ),
              _ => null,
            }
            case (final type, final text?) when text.trim().isNotEmpty)
          (
            id: entry.meta.id,
            at: entry.meta.dateFrom,
            type: type,
            text: text.trim(),
          ),
      for (final line in chats)
        if (line.byUser)
          (id: line.id, at: line.at, type: 'chat', text: line.text),
    ]..sort((a, b) => b.at.compareTo(a.at));
    return [
      for (final note in notes)
        {
          'id': note.id,
          'at': note.at.toIso8601String(),
          'type': note.type,
          'text': note.text,
        },
    ];
  }

  static String _preview(String text) =>
      text.length > 200 ? text.substring(0, 200) : text;

  Future<QueryTaskActionContext> load(
    String taskId, {
    Iterable<String> relatedIds = const [],
    String? runningTimerId,
  }) async {
    final homeAccess = await access.load([taskId]);
    final task = homeAccess.entries[taskId];
    if (task is! Task || !homeAccess.allowsEntry(task)) {
      throw const QueryScopeUnavailable();
    }
    final links = await access.journal.linksForEntryIdsBidirectional({taskId});
    // Newest first, so the bound below drops the oldest.
    final linkedIds = <String>{
      for (final link
          in links..sort((a, b) => b.createdAt.compareTo(a.createdAt)))
        if (link.hidden != true && link.deletedAt == null) ...[
          link.fromId,
          link.toId,
        ],
    }..remove(taskId);
    final checklistIds = task.data.checklistIds ?? const <String>[];
    final lists = await access.load(checklistIds);
    // The items each checklist shows: those naming it (ADR 0105).
    final shown = await readShownChecklistItems(access.journal, [
      for (final checklist in lists.entries.values)
        if (checklist is Checklist &&
            lists.allowsEntry(checklist) &&
            checklist.meta.categoryId == task.meta.categoryId)
          checklist,
    ]);
    final itemIds = <String>{
      for (final items in shown.values)
        for (final item in items) item.meta.id,
    };
    final ids = <String>{
      taskId,
      ...checklistIds,
      ...itemIds.take(100),
      ...linkedIds.take(80),
      ...relatedIds.take(80),
    };
    final current = await access.load(ids);
    if (!current.allowsEntry(task)) throw const QueryScopeUnavailable();
    final visible = current.entries.values
        .where(
          (entry) =>
              current.allowsEntry(entry) &&
              entry.meta.categoryId == task.meta.categoryId,
        )
        .toList();
    final home = visible
        .whereType<Task>()
        .where((t) => t.meta.id == taskId)
        .firstOrNull;
    if (home == null) throw const QueryScopeUnavailable();
    final liveItemIds = <String>{
      for (final checklist in visible.whereType<Checklist>())
        if (home.data.checklistIds?.contains(checklist.meta.id) ?? false)
          for (final item in shown[checklist.meta.id] ?? <ChecklistItem>[])
            item.meta.id,
    };
    final checklists = visible
        .whereType<ChecklistItem>()
        .where((entry) => liveItemIds.contains(entry.meta.id))
        .toList();
    final linkedEntries = visible
        .whereType<JournalEntry>()
        .where((entry) => linkedIds.contains(entry.meta.id))
        .toList();
    // Shown to the model: sessions with a length, plus the timer running here.
    final times = linkedEntries
        .where(
          (entry) =>
              entry.meta.dateFrom != entry.meta.dateTo ||
              entry.meta.id == runningTimerId,
        )
        .toList();
    final tasks = visible
        .whereType<Task>()
        .where((t) => t.meta.id != taskId)
        .toList();
    final labels = (await access.journal.getAllLabelDefinitions())
        .where(
          (label) =>
              label.deletedAt == null &&
              (label.private != true || current.showPrivate) &&
              (label.applicableCategoryIds == null ||
                  label.applicableCategoryIds!.isEmpty ||
                  label.applicableCategoryIds!.contains(
                    home.meta.categoryId,
                  )) &&
              !(home.data.aiSuppressedLabelIds?.contains(label.id) ?? false),
        )
        .take(80)
        .toList();
    final chats = await readChats?.call(taskId) ?? const <TaskChatLine>[];
    // What another chat drew on, so that hiding it hides this answer too.
    final chatSources = await access.load({
      for (final line in chats)
        if (line.byUser) ...line.sourceIds,
    });
    final timer = times.where((t) => t.meta.id == runningTimerId).firstOrNull;
    return QueryTaskActionContext(
      taskId: taskId,
      dependencies: [
        for (final entry in chatSources.entries.values)
          if (entry.meta.deletedAt == null) chatSources.reference(entry),
        ...visible.map(current.reference),
      ],
      checklistIds: checklists.map((e) => e.meta.id).toSet(),
      // Wider than what the model is shown: a timer that has not saved an end
      // yet — running on another device, or stopped before it did — is still
      // zero-length, and a text proposal made while it ran must stay
      // approvable wherever and whenever it is confirmed.
      timeEntryIds: linkedEntries.map((e) => e.meta.id).toSet(),
      taskIds: tasks.map((t) => t.meta.id).toSet(),
      labelIds: labels.map((l) => l.id).toSet(),
      runningTimerId: timer?.meta.id,
      metadata: ChangeProposalFilter.taskMetadataOf(home),
      timeEntryFields: {
        for (final entry in linkedEntries)
          entry.meta.id: timeEntryFields(entry),
      },
      documents: await _documentsOf(taskId),
      notes: _notesOf(
        home,
        visible.where((entry) => linkedIds.contains(entry.meta.id)),
        chats,
      ),
      input: {
        'task': {
          'id': taskId,
          'title': home.data.title,
          'status': home.data.status.toDbString,
          'dueDate': home.data.due?.toIso8601String(),
          'estimateMinutes': home.data.estimate?.inMinutes,
          'priority': home.data.priority.name,
          'languageCode': home.data.languageCode,
        },
        'checklistItems': [
          for (final entry in checklists)
            {...entry.data.toJson(), 'id': entry.meta.id},
        ],
        'timeEntries': [
          for (final entry in times)
            {
              'id': entry.meta.id,
              'startTime': entry.meta.dateFrom.toIso8601String(),
              'endTime': entry.meta.dateTo.toIso8601String(),
              'summaryPreview': _preview(entry.entryText?.plainText ?? ''),
              'textTruncated': (entry.entryText?.plainText.length ?? 0) > 200,
            },
        ],
        'runningTimerId': timer?.meta.id,
        'tasks': [
          for (final entry in tasks)
            {'id': entry.meta.id, 'title': entry.data.title},
        ],
        'labels': [
          for (final label in labels) {'id': label.id, 'name': label.name},
        ],
        if (documents != null && readSkills != null)
          'writingSkills': [
            for (final skill in await readSkills!())
              {
                'id': skill.id,
                'name': skill.skill.name,
                'when': skill.skill.description,
              },
          ],
      },
    );
  }
}
