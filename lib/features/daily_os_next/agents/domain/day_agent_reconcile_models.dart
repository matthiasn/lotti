import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';

// Wake trigger-token vocabulary and extractors live in
// `day_agent_trigger_tokens.dart`.

/// FTS-backed task candidate returned by `match_to_corpus`.
class DayAgentCorpusMatch {
  const new({
    required this.taskId,
    required this.title,
    required this.score,
    required this.status,
    required this.categoryId,
    this.due,
    this.estimateMinutes,
  });

  /// Journal task ID.
  final String taskId;

  /// Task title.
  final String title;

  /// Relative score. Higher is better.
  final double score;

  /// Current task status string.
  final String status;

  /// Task category ID, if any.
  final String? categoryId;

  /// Due date, if set.
  final DateTime? due;

  /// The task's estimate, when it has a positive one — what a block for it
  /// should last. Zero is unsized work and is left out, as in the corpus.
  final int? estimateMinutes;

  /// JSON shape returned by direct tools.
  Map<String, Object?> toJson() => {
    'taskId': taskId,
    'title': title,
    'score': score,
    'status': status,
    'categoryId': categoryId,
    'due': due?.toIso8601String(),
    'estimateMinutes': ?estimateMinutes,
  };
}

/// Converts a task row to a corpus-match projection.
DayAgentCorpusMatch corpusMatchFromTask(Task task, double score) {
  return DayAgentCorpusMatch(
    taskId: task.id,
    title: task.data.title,
    score: score,
    status: task.data.status.toDbString,
    categoryId: task.meta.categoryId,
    due: task.data.due,
    estimateMinutes: switch (task.data.estimate?.inMinutes) {
      final minutes? when minutes > 0 => minutes,
      _ => null,
    },
  );
}
