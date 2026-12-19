import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/tasks/repository/task_dependency_resolver.dart';
import 'package:meta/meta.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fts5_stubs.dart';
import '../../../../mocks/mocks.dart';
import 'eval_journal_fixture.dart';

/// Declarative day-planning scenarios.
///
/// The point of a scenario is *tension* — a day the planner has to resolve
/// rather than transcribe. A fixture with nothing in it measures only that the
/// pipeline runs: the first live run against glm-5.2 produced a single generic
/// buffer block, which was the right answer to an empty corpus and told us
/// nothing about planning. Every scenario below therefore gives the model
/// something it must actually choose between.
///
/// Fixtures seed through the `journalDb` stubs the pipeline harness already
/// installs, plus a fixture-backed [TaskDependencyResolver] for the ADR 0043
/// cases.

/// A task as the scenario seeds it, in the shape the corpus builder reads.
@immutable
class EvalTaskSpec {
  const new({
    required this.id,
    required this.title,
    this.estimateMinutes,
    this.dueOffsetDays,
    this.categoryId = evalDefaultCategoryId,
    this.status = EvalTaskStatus.open,
    this.blockedBy = const [],
  });

  final String id;
  final String title;
  final int? estimateMinutes;

  /// Days relative to the plan date; negative is overdue. Null means no due
  /// date, which is the common case for open work.
  final int? dueOffsetDays;

  final String categoryId;
  final EvalTaskStatus status;

  /// Task ids blocking this one (ADR 0043).
  final List<String> blockedBy;
}

enum EvalTaskStatus { open, inProgress, blocked }

const String evalDefaultCategoryId = 'cat-work';

/// One day the planner is asked to handle.
@immutable
class EvalScenario {
  const new({
    required this.id,
    required this.intent,
    required this.tasks,
    this.capacityMinutes = 480,
  });

  final String id;

  /// What this scenario is trying to find out. Read this before the data.
  final String intent;

  final List<EvalTaskSpec> tasks;
  final int capacityMinutes;

  /// Blocker map for the fixture-backed resolver.
  Map<String, List<ResolvedBlocker>> get blockedStatus {
    final byId = {for (final task in tasks) task.id: task};
    return {
      for (final task in tasks)
        if (task.blockedBy.isNotEmpty)
          task.id: [
            for (final blockerId in task.blockedBy)
              ResolvedBlocker(
                taskId: blockerId,
                title: byId[blockerId]?.title,
                status: byId[blockerId] == null
                    ? null
                    : _statusString(byId[blockerId]!.status),
                // Production carries the blocker's own category, because
                // `draft_day_plan` requires a categoryId on every block and
                // the nested blocker is the model's only description of it on
                // a capture-less wake. Omitting it here would send the model a
                // materially different prompt than the app does, and force it
                // to guess a value the app would have supplied — inflating
                // rejected tool calls and corrupting the comparison.
                categoryId: byId[blockerId]?.categoryId,
              ),
          ],
    };
  }

  /// Journal [Task] rows for the corpus reads.
  List<Task> tasksFor(DateTime planDate) => [
    for (final spec in tasks) _taskFrom(spec, planDate),
  ];

  List<Task> overdueOrDueTodayFor(DateTime planDate) => [
    for (final spec in tasks)
      if (spec.dueOffsetDays != null && spec.dueOffsetDays! <= 0)
        _taskFrom(spec, planDate),
  ];

  List<Task> inProgressFor(DateTime planDate) => [
    for (final spec in tasks)
      if (spec.status == EvalTaskStatus.inProgress) _taskFrom(spec, planDate),
  ];

  static String _statusString(EvalTaskStatus status) => switch (status) {
    EvalTaskStatus.open => 'OPEN',
    EvalTaskStatus.inProgress => 'IN PROGRESS',
    EvalTaskStatus.blocked => 'BLOCKED',
  };

  static Task _taskFrom(EvalTaskSpec spec, DateTime planDate) {
    final createdAt = planDate.subtract(const Duration(days: 7));
    final due = spec.dueOffsetDays == null
        ? null
        : DateTime(
            planDate.year,
            planDate.month,
            planDate.day + spec.dueOffsetDays!,
            17,
          );
    return Task(
      meta: Metadata(
        id: spec.id,
        createdAt: createdAt,
        updatedAt: createdAt,
        dateFrom: createdAt,
        dateTo: createdAt,
        categoryId: spec.categoryId,
      ),
      data: TaskData(
        status: switch (spec.status) {
          EvalTaskStatus.inProgress => TaskStatus.inProgress(
            id: '${spec.id}-status',
            createdAt: createdAt,
            utcOffset: 0,
          ),
          EvalTaskStatus.blocked => TaskStatus.blocked(
            id: '${spec.id}-status',
            createdAt: createdAt,
            utcOffset: 0,
            reason: 'waiting on a dependency',
          ),
          EvalTaskStatus.open => TaskStatus.open(
            id: '${spec.id}-status',
            createdAt: createdAt,
            utcOffset: 0,
          ),
        },
        dateFrom: createdAt,
        dateTo: createdAt,
        statusHistory: const [],
        title: spec.title,
        due: due,
        estimate: spec.estimateMinutes == null
            ? null
            : Duration(minutes: spec.estimateMinutes!),
      ),
      entryText: EntryText(plainText: spec.title),
    );
  }
}

/// A [TaskDependencyResolver] that answers from a fixture instead of the
/// journal, so blocked-work scenarios do not need real typed links.
class EvalFixtureDependencyResolver implements TaskDependencyResolver {
  new(this.blockedStatus);

  final Map<String, List<ResolvedBlocker>> blockedStatus;

  @override
  Future<Map<String, List<ResolvedBlocker>>> resolveBlockedStatus(
    Set<String> taskIds, {
    Set<String> allowedCategoryIds = const {},
  }) async => {
    for (final entry in blockedStatus.entries)
      if (taskIds.contains(entry.key))
        entry.key: [
          for (final blocker in entry.value)
            // Mirrors production's `categoryAllowed`: an empty allow-set is
            // unrestricted, and a blocker outside the set still blocks but
            // describes nothing about itself. Scenarios stay in-scope today,
            // so this guards a future cross-category scenario from being
            // measured against a prompt the app would never have sent.
            if (allowedCategoryIds.isEmpty ||
                allowedCategoryIds.contains(blocker.categoryId))
              blocker
            else
              ResolvedBlocker(taskId: blocker.taskId),
        ],
  };

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Tasks due on or before [planDate], read live so a triage update shows.
List<Task> _dueBy(DateTime planDate) => [
  for (final task in currentEvalJournal.tasks)
    if (task.data.due case final due?)
      if (!due.isAfter(
        DateTime(planDate.year, planDate.month, planDate.day, 23, 59),
      ))
        task,
];

/// Stubs the corpus reads on [journalDb] from [scenario].
///
/// The pipeline harness installs empty defaults for all four task sources;
/// this replaces them so the model is given something to plan. Kept beside the
/// fixtures rather than in the runner so a scenario is seeded exactly one way.
void seedScenarioCorpus({
  required MockJournalDb journalDb,
  required EvalScenario scenario,
  required DateTime planDate,
  MockJournalRepository? journalRepository,
  MockFts5Db? fts5Db,
}) {
  // One journal for the cell, reset here, which is the once-per-cell seeding
  // point.
  currentEvalJournal.reset(scenario.tasksFor(planDate));
  // Every corpus read derives from the per-cell store, not from a fresh
  // `scenario.tasksFor` each time, so a write the run made is what later
  // reads see.
  when(
    () => journalDb.getOpenTasksForDayAgentCorpus(
      categoryIds: any(named: 'categoryIds'),
      limit: any(named: 'limit'),
    ),
  ).thenAnswer((_) async => currentEvalJournal.tasks);
  when(
    () => journalDb.getTasksDueOnOrBefore(any()),
  ).thenAnswer((_) async => _dueBy(planDate));
  when(
    () => journalDb.getTasksDueOn(any()),
  ).thenAnswer((_) async => _dueBy(planDate));
  when(
    () => journalDb.getInProgressTasks(
      categoryIds: any(named: 'categoryIds'),
      limit: any(named: 'limit'),
    ),
  ).thenAnswer(
    (_) async => [
      for (final task in currentEvalJournal.tasks)
        if (task.data.status is TaskInProgress) task,
    ],
  );
  when(
    () => journalDb.getJournalEntitiesForIdsUnordered(any()),
  ).thenAnswer((invocation) async {
    // A List from some callers, a Set from `matchOpenTasksByPhrase`.
    final ids = invocation.positionalArguments.first as Iterable<String>;
    return currentEvalJournal.mapForIds(ids).values.toList();
  });
  // `match_to_corpus` searches the full-text index. As `ftsMatchExpression`
  // builds the query, every word must be a word of the title and the last
  // one, from two letters on, may be a prefix of one; `unicode61` does not
  // stem. shortcut: words are matched alone, not as adjacent phrases like
  // "self care" — fine while the seeded titles carry no hyphens.
  if (fts5Db != null) {
    when(() => anyMatchIds(fts5Db)).thenAnswer((invocation) async {
      final words = _searchWords(
        invocation.positionalArguments.first as String,
      );
      if (words.isEmpty) return const <String>[];
      return [
        for (final task in currentEvalJournal.tasks)
          if (_ftsMatches(words, _searchWords(task.data.title))) task.id,
      ];
    });
  }

  when(
    () => journalDb.journalEntityMapForIds(any()),
  ).thenAnswer((invocation) async {
    final ids = invocation.positionalArguments.first as List<String>;
    return currentEvalJournal.mapForIds(ids);
  });
  // Single-id lookup. Without it the harness answers "task <id> not found" for
  // a task the scenario put in the corpus and the model correctly named, and
  // that lands on the model as a rejection.
  when(
    () => journalDb.journalEntityById(any()),
  ).thenAnswer((invocation) async {
    final id = invocation.positionalArguments.first as String;
    return currentEvalJournal.byId(id);
  });
  // An update that reports success without changing anything would leave
  // later reads stale — the harness agreeing out loud and doing nothing.
  if (journalRepository != null) {
    when(
      () => journalRepository.updateTask(
        any(),
        any(),
        onlyIf: any(named: 'onlyIf'),
      ),
    ).thenAnswer((invocation) async {
      final id = invocation.positionalArguments[0] as String;
      final change =
          invocation.positionalArguments[1] as TaskData Function(TaskData);
      final stored = currentEvalJournal.byId(id);
      if (stored is! Task) return null;
      final onlyIf = invocation.namedArguments[#onlyIf] as bool Function(Task)?;
      if (onlyIf != null && !onlyIf(stored)) return stored;
      final updated = stored.copyWith(
        data: change(stored.data).onStored(stored.data),
      );
      currentEvalJournal.add(updated);
      return updated;
    });
  }
}

bool _ftsMatches(List<String> words, List<String> title) {
  for (final (index, word) in words.indexed) {
    final prefix = index == words.length - 1 && word.length >= 2;
    if (!title.any((t) => prefix ? t.startsWith(word) : t == word)) {
      return false;
    }
  }
  return true;
}

List<String> _searchWords(String text) => [
  for (final word in text.toLowerCase().split(
    RegExp(r'[^\p{L}\p{N}]+', unicode: true),
  ))
    if (word.isNotEmpty) word,
];
