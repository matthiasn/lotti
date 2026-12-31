import 'dart:convert';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_capture_service.dart';
import 'package:lotti/features/daily_os_next/agents/tools/day_agent_tool_names.dart';
import 'package:lotti/features/tasks/repository/task_dependency_resolver.dart';
import 'package:lotti/utils/day_agent_capture_helpers.dart';
import 'package:mocktail/mocktail.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../../../helpers/fallbacks.dart';
import '../../../../helpers/fts5_stubs.dart';
import '../../../../mocks/mocks.dart';
import '../../../agents/test_data/entity_factories.dart';
import '../../../categories/test_utils.dart';

const _agentId = 'day-agent-001';
const _threadId = 'thread-001';
const _runKey = 'run-key-001';

Task _task({
  required String id,
  required String title,
  required TaskStatus status,
  String? categoryId = 'work',
  DateTime? due,
}) {
  return JournalEntity.task(
    meta: Metadata(
      id: id,
      createdAt: DateTime(2026, 5, 20),
      updatedAt: DateTime(2026, 5, 20),
      dateFrom: DateTime(2026, 5, 20),
      dateTo: DateTime(2026, 5, 20, 1),
      categoryId: categoryId,
    ),
    data: TaskData(
      status: status,
      statusHistory: [status],
      dateFrom: DateTime(2026, 5, 20),
      dateTo: DateTime(2026, 5, 20, 1),
      title: title,
      due: due,
    ),
  ) as Task;
}

TaskStatus _openStatus() => TaskStatus.open(
  id: 'status-open',
  createdAt: DateTime(2026, 5, 20),
  utcOffset: 120,
);

TaskStatus _inProgressStatus() => TaskStatus.inProgress(
  id: 'status-progress',
  createdAt: DateTime(2026, 5, 20),
  utcOffset: 120,
);

TaskStatus _doneStatus() => TaskStatus.done(
  id: 'status-done',
  createdAt: DateTime(2026, 5, 20),
  utcOffset: 120,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);

  late MockAgentRepository agentRepository;
  late MockAgentSyncService syncService;
  late MockJournalDb journalDb;
  late MockJournalRepository journalRepository;
  late MockFts5Db fts5Db;
  late MockDomainLogger domainLogger;
  late Map<String, AgentDomainEntity> agentEntities;
  late Map<String, JournalEntity> journalEntities;
  late Map<String, AgentLink> linksById;
  late Map<String, List<AgentLink>> linksByFromAndType;
  late List<AgentDomainEntity> upsertedEntities;
  late List<AgentLink> upsertedLinks;

  DayAgentCaptureService createService() => DayAgentCaptureService(
    agentRepository: agentRepository,
    journalDb: journalDb,
    fts5Db: fts5Db,
    domainLogger: domainLogger,
  );

  setUp(() {
    agentRepository = MockAgentRepository();
    syncService = MockAgentSyncService();
    journalDb = MockJournalDb();
    journalRepository = MockJournalRepository();
    fts5Db = MockFts5Db();
    domainLogger = MockDomainLogger();
    agentEntities = {
      _agentId: makeTestIdentity(
        id: _agentId,
        agentId: _agentId,
        kind: AgentKinds.dayAgent,
        allowedCategoryIds: {'work'},
      ),
    };
    journalEntities = <String, JournalEntity>{};
    linksById = <String, AgentLink>{};
    linksByFromAndType = <String, List<AgentLink>>{};
    upsertedEntities = <AgentDomainEntity>[];
    upsertedLinks = <AgentLink>[];

    when(() => agentRepository.getEntity(any())).thenAnswer((invocation) async {
      return agentEntities[invocation.positionalArguments.single as String];
    });
    when(() => agentRepository.getEntitiesByIds(any())).thenAnswer((
      invocation,
    ) async {
      final ids = invocation.positionalArguments.single as Iterable<String>;
      return {
        for (final id in ids)
          if (agentEntities[id] != null) id: agentEntities[id]!,
      };
    });
    when(() => agentRepository.getLinkById(any())).thenAnswer((
      invocation,
    ) async {
      return linksById[invocation.positionalArguments.single as String];
    });
    when(
      () => agentRepository.getLinksFrom(any(), type: any(named: 'type')),
    ).thenAnswer((invocation) async {
      final fromId = invocation.positionalArguments.single as String;
      final type = invocation.namedArguments[#type] as String?;
      return linksByFromAndType['$fromId:$type'] ?? const <AgentLink>[];
    });
    when(() => syncService.upsertEntity(any())).thenAnswer((invocation) async {
      final entity = invocation.positionalArguments.single as AgentDomainEntity;
      upsertedEntities.add(entity);
      agentEntities[entity.id] = entity;
    });
    when(() => syncService.upsertLink(any())).thenAnswer((invocation) async {
      final link = invocation.positionalArguments.single as AgentLink;
      upsertedLinks.add(link);
      linksById[link.id] = link;
    });
    when(() => journalDb.journalEntityById(any())).thenAnswer((
      invocation,
    ) async {
      return journalEntities[invocation.positionalArguments.single as String];
    });
    when(() => journalDb.journalEntityByIdIncludingDeleted(any())).thenAnswer(
      (invocation) async =>
          journalEntities[invocation.positionalArguments.single as String],
    );
    when(() => agentRepository.getLinkByIdIncludingDeleted(any())).thenAnswer(
      (invocation) async =>
          linksById[invocation.positionalArguments.single as String],
    );
    // Any id names a live category, unless a test says otherwise.
    when(() => journalDb.getCategoryById(any())).thenAnswer(
      (invocation) async => CategoryTestUtils.createTestCategory(
        id: invocation.positionalArguments.single as String,
      ),
    );
    when(
      () => journalDb.getOpenTasksForDayAgentCorpus(
        categoryIds: any(named: 'categoryIds'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => <Task>[]);
    when(() => journalDb.getTasksDueOn(any())).thenAnswer(
      (_) async => <Task>[],
    );
    when(() => journalDb.getTasksDueOnOrBefore(any())).thenAnswer(
      (_) async => <Task>[],
    );
    when(
      () => journalDb.getInProgressTasks(
        categoryIds: any(named: 'categoryIds'),
      ),
    ).thenAnswer((_) async => <Task>[]);
    when(
      () => journalDb.getMissedRecurringTasks(
        asOf: any(named: 'asOf'),
        categoryIds: any(named: 'categoryIds'),
      ),
    ).thenAnswer((_) async => <Task>[]);
    when(
      () => journalDb.getJournalEntitiesForIdsUnordered(any()),
    ).thenAnswer((invocation) async {
      final ids = invocation.positionalArguments.single as Set<String>;
      return [
        for (final id in ids)
          if (journalEntities[id] != null) journalEntities[id]!,
      ];
    });
    // A task write applies its change to the task as stored in
    // [journalEntities], the way `PersistenceLogic.updateTask` does.
    when(
      () => journalRepository.updateTask(
        any(),
        any(),
        onlyIf: any(named: 'onlyIf'),
      ),
    ).thenAnswer((
      invocation,
    ) async {
      final id = invocation.positionalArguments[0] as String;
      final change =
          invocation.positionalArguments[1] as TaskData Function(TaskData);
      final stored = journalEntities[id];
      if (stored is! Task) return null;
      final onlyIf = invocation.namedArguments[#onlyIf] as bool Function(Task)?;
      if (onlyIf != null && !onlyIf(stored)) return stored;
      final updated = stored.copyWith(
        data: change(stored.data).onStored(stored.data),
      );
      journalEntities[id] = updated;
      return updated;
    });
    when(() => anyMatchIds(fts5Db)).thenAnswer(
      (_) async => const <String>[],
    );
  });

  group('DayAgentCaptureService', () {
    test(
      'buildTaskCorpusSnapshot scopes, dedupes, and projects tasks',
      () async {
        final due = _task(
          id: 'task-1',
          title: 'Due work',
          status: _openStatus(),
          due: DateTime(2026, 5, 25, 12),
        );
        final duplicateOpen = due.copyWith(
          data: due.data.copyWith(title: 'Duplicate should not win'),
        );
        final open = _task(
          id: 'task-2',
          title: 'Open work',
          status: _openStatus(),
        );
        final hiddenCategory = _task(
          id: 'task-3',
          title: 'Home',
          status: _openStatus(),
          categoryId: 'home',
        );
        when(() => journalDb.getTasksDueOnOrBefore(any())).thenAnswer(
          (_) async => [hiddenCategory, due],
        );
        when(
          () => journalDb.getOpenTasksForDayAgentCorpus(
            categoryIds: any(named: 'categoryIds'),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer((_) async => [duplicateOpen, open, hiddenCategory]);

        final snapshot = await createService().buildTaskCorpusSnapshot(
          allowedCategoryIds: {'work'},
          day: DateTime(2026, 5, 25, 8),
        );

        expect(snapshot.map((item) => item['taskId']), ['task-1', 'task-2']);
        expect(snapshot.first['title'], 'Due work');
        expect(
          snapshot.first['due'],
          DateTime(2026, 5, 25, 12).toIso8601String(),
        );
      },
    );

    test(
      'buildTaskCorpusSnapshot forwards dependencyResolver to the '
      'underlying corpus service',
      () async {
        final open = _task(
          id: 'task-1',
          title: 'Open work',
          status: _openStatus(),
        );
        when(
          () => journalDb.getTasksDueOnOrBefore(any()),
        ).thenAnswer((_) async => const <Task>[]);
        when(
          () => journalDb.getOpenTasksForDayAgentCorpus(
            categoryIds: any(named: 'categoryIds'),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer((_) async => [open]);

        final resolver = MockTaskDependencyResolver();
        when(
          () => resolver.resolveBlockedStatus({
            'task-1',
          }, allowedCategoryIds: any(named: 'allowedCategoryIds')),
        ).thenAnswer(
          (_) async => {
            'task-1': [
              const ResolvedBlocker(
                taskId: 'blocker-1',
                title: 'Blocker',
                status: 'OPEN',
              ),
            ],
          },
        );

        final snapshot = await createService().buildTaskCorpusSnapshot(
          allowedCategoryIds: {'work'},
          day: DateTime(2026, 5, 25, 8),
          dependencyResolver: resolver,
        );

        expect(snapshot.single['blockedBy'], [
          {'taskId': 'blocker-1', 'title': 'Blocker', 'status': 'OPEN'},
        ]);
      },
    );

    test('matchToCorpus returns open FTS matches in result order', () async {
      journalEntities['task-1'] = _task(
        id: 'task-1',
        title: 'Prep demo',
        status: _openStatus(),
      );
      journalEntities['task-2'] = _task(
        id: 'task-2',
        title: 'Done demo',
        status: _doneStatus(),
      );
      journalEntities['task-3'] = _task(
        id: 'task-3',
        title: 'Home demo',
        status: _openStatus(),
        categoryId: 'home',
      );
      when(() => anyMatchIds(fts5Db, 'demo')).thenAnswer(
        (_) async => ['task-2', 'task-1', 'task-3'],
      );

      final matches = await createService().matchToCorpus(
        agentId: _agentId,
        phrase: 'demo',
      );

      expect(matches.map((match) => match.taskId), ['task-1']);
      expect(matches.single.score, 0.5);
    });

    test(
      'matchToCorpus skips FTS when category hint is outside scope',
      () async {
        final matches = await createService().matchToCorpus(
          agentId: _agentId,
          phrase: 'demo',
          categoryHint: 'home',
        );

        expect(matches, isEmpty);
        verifyNever(() => anyMatchIds(fts5Db));
      },
    );

    // Load named fixtures without resetting the suite's timezone database.
    late tz.Location berlin;
    late tz.Location nuuk;
    setUpAll(() async {
      (berlin, nuuk) = await Isolate.run(() {
        tz_data.initializeTimeZones();
        return (
          tz.getLocation('Europe/Berlin'),
          tz.getLocation('America/Nuuk'),
        );
      });
    });

    test('a skipped final hour does not move a due day to another date', () {
      final due =
          endOfDay(tz.TZDateTime(nuuk, 2026, 3, 28, 12)) as tz.TZDateTime;
      expect(due.location, same(nuuk));
      expect(
        (due.month, due.day, due.hour, due.minute, due.second, due.millisecond),
        (3, 28, 22, 59, 59, 999),
      );
    });

    test('an offset can bring a boundary date into the supported range', () {
      expect(
        dueFromArgument('-271821-04-19T23:30:00-01:00'),
        DateTime.utc(-271821, 4, 20, 0, 30),
      );
      expect(
        () => dueFromArgument('999999-12-01'),
        throwsA(isA<DayAgentCaptureException>()),
      );
    });

    test('the end of a day follows the Berlin calendar and preserves the '
        'zone', () {
      for (final (month, day) in [(3, 29), (10, 26)]) {
        expect(
          endOfDay(tz.TZDateTime(berlin, 2026, month, day, 0, 30)),
          tz.TZDateTime(berlin, 2026, month, day, 23, 59, 59, 999),
        );
      }
    });

    test('a date is due by its end, a date-time at its time', () {
      expect(
        dueFromArgument(' 2026-12-31 '),
        DateTime(2026, 12, 31, 23, 59, 59, 999),
      );
      expect(
        dueFromArgument('2026-12-31T17:00:00'),
        DateTime(2026, 12, 31, 17),
      );
    });

    test('a relative day is refused, not guessed at', () {
      for (final word in ['today', 'Tomorrow', 'next week']) {
        expect(
          () => dueFromArgument(word),
          throwsA(isA<DayAgentCaptureException>()),
        );
      }
    });

    test('rejects date overflow before applying an ISO offset', () {
      for (final input in [
        '2026-02-30',
        '2026-13-01',
        '2026-04-31T23:15:00-03:00',
        '20260229',
        '1900-02-29',
        '2026-01-00',
      ]) {
        expect(
          () => dueFromArgument(input),
          throwsA(isA<DayAgentCaptureException>()),
        );
      }
      expect(
        dueFromArgument('2028-02-29T00:15:00+02:00'),
        DateTime.utc(2028, 2, 28, 22, 15),
      );
    });

    test('executeTool reports an error for unknown tool names', () async {
      final result = await createService().executeTool(
        agentId: _agentId,
        threadId: _threadId,
        runKey: _runKey,
        toolName: 'no_such_tool',
        args: const {},
      );

      expect(result.success, isFalse);
      expect(result.output, contains('unknown tool "no_such_tool"'));
    });

    test('executeTool dispatches matchToCorpus', () async {
      journalEntities['task-1'] = _task(
        id: 'task-1',
        title: 'Prep demo',
        status: _openStatus(),
      );
      when(() => anyMatchIds(fts5Db, 'prep')).thenAnswer(
        (_) async => ['task-1'],
      );

      final result = await createService().executeTool(
        agentId: _agentId,
        threadId: _threadId,
        runKey: _runKey,
        toolName: DayAgentToolNames.matchToCorpus,
        args: const {'phrase': 'prep'},
      );

      expect(result.success, isTrue);
      final decoded = jsonDecode(result.output) as Map<String, dynamic>;
      final candidates = decoded['candidates'] as List<dynamic>;
      expect(candidates, hasLength(1));
      expect(decoded['best'], isNotNull);
    });

    test('matchToCorpus rejects empty phrases', () async {
      await expectLater(
        createService().matchToCorpus(agentId: _agentId, phrase: '   '),
        throwsA(isA<DayAgentCaptureException>()),
      );
    });

    test('matchToCorpus returns empty when FTS has no results', () async {
      when(() => anyMatchIds(fts5Db, 'demo')).thenAnswer(
        (_) async => const <String>[],
      );

      final matches = await createService().matchToCorpus(
        agentId: _agentId,
        phrase: 'demo',
      );

      expect(matches, isEmpty);
    });

    test('buildTaskCorpusSnapshot excludes closed tasks', () async {
      final open = _task(
        id: 'task-open',
        title: 'Open',
        status: _openStatus(),
        due: DateTime(2026, 5, 25, 12),
      );
      final done = _task(
        id: 'task-done',
        title: 'Already done',
        status: _doneStatus(),
        due: DateTime(2026, 5, 24, 12),
      );
      when(() => journalDb.getTasksDueOnOrBefore(any())).thenAnswer(
        (_) async => [done, open],
      );

      final snapshot = await createService().buildTaskCorpusSnapshot(
        allowedCategoryIds: {'work'},
        day: DateTime(2026, 5, 25, 8),
      );

      expect(snapshot.map((item) => item['taskId']), ['task-open']);
    });

    test('buildTaskCorpusSnapshot includes in-progress tasks', () async {
      final inProgress = _task(
        id: 'task-progress',
        title: 'Active work',
        status: _inProgressStatus(),
      );
      when(
        () => journalDb.getOpenTasksForDayAgentCorpus(
          categoryIds: any(named: 'categoryIds'),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => [inProgress]);

      final snapshot = await createService().buildTaskCorpusSnapshot(
        allowedCategoryIds: {'work'},
        day: DateTime(2026, 5, 25, 8),
      );

      // In-progress tasks are not "closed" so they survive into the corpus
      // and carry their live status string through to the snapshot.
      expect(snapshot.map((item) => item['taskId']), ['task-progress']);
      expect(snapshot.single['status'], 'IN PROGRESS');
    });

    // ── id-based tiebreaker when createdAt is equal (line 196) ───────────────

    // ── surfacePendingDecisions: missedRecurring + dueToday (lines 334-335, 338)

    // ── linkCapturePhraseToTask preserves non-newTask kind (line 415) ─────────

    // ── _submitCaptureTool: no capturedAt (line 519/522-523/525) ─────────────

    // ── createTaskFromPhrase: disallowed category (line 612) ─────────────────

    // ── createTaskFromPhrase: dueAnchor 'tomorrow' (lines 622, 907-908) ──────

    // ── createTaskFromPhrase: invalid dueAnchor throws (line 914) ────────────

    // ── createTaskFromPhrase: profileId from category (line 622) ─────────────

    // ── _categoryFilterForHint returns {hint} when hint is allowed (line 939) ─

    test(
      'matchToCorpus restricts to allowed category hint',
      () async {
        // Agent has allowedCategoryIds: {'work'}; hint is also 'work'
        // → _categoryFilterForHint returns {'work'}, FTS runs.
        journalEntities['task-1'] = _task(
          id: 'task-1',
          title: 'Write report',
          status: _openStatus(),
        );
        when(() => anyMatchIds(fts5Db, 'report')).thenAnswer(
          (_) async => ['task-1'],
        );

        final matches = await createService().matchToCorpus(
          agentId: _agentId,
          phrase: 'report',
          categoryHint: 'work',
        );

        expect(matches.map((m) => m.taskId), ['task-1']);
        verify(() => anyMatchIds(fts5Db, 'report')).called(1);
      },
    );

    // ── _categoryFilterForHint: empty allowedCategoryIds → null (line 933) ───

    test(
      'matchToCorpus with no allowed categories and no hint allows all tasks',
      () async {
        // Agent with empty allowedCategoryIds
        agentEntities[_agentId] = makeTestIdentity(
          id: _agentId,
          agentId: _agentId,
          kind: AgentKinds.dayAgent,
          // ignore: avoid_redundant_argument_values
          allowedCategoryIds: const {},
        );
        journalEntities['task-any'] = _task(
          id: 'task-any',
          title: 'Anything',
          status: _openStatus(),
          categoryId: 'other',
        );
        when(() => anyMatchIds(fts5Db, 'any')).thenAnswer(
          (_) async => ['task-any'],
        );

        final matches = await createService().matchToCorpus(
          agentId: _agentId,
          phrase: 'any',
        );

        expect(matches.map((m) => m.taskId), ['task-any']);
      },
    );

    // ── _endOfDay UTC branch (line 957) ──────────────────────────────────────

    // ── createTaskFromPhrase: factory returns null (line 624-626) ────────────

    // ── _defaultTaskFactory delegates to PersistenceLogic (lines 961-987) ─────

    // ── _parseCaptureTool: empty/non-list items (line 534-536) ───────────────

    // ── createTaskFromPhrase without captureItemId (no entity update) ─────────

    // ── buildTaskCorpusSnapshot: limit enforcement ────────────────────────────

    test(
      'buildTaskCorpusSnapshot respects the limit parameter',
      () async {
        final tasks = List.generate(
          5,
          (i) => _task(
            id: 'task-$i',
            title: 'Task $i',
            status: _openStatus(),
          ),
        );
        when(
          () => journalDb.getOpenTasksForDayAgentCorpus(
            categoryIds: any(named: 'categoryIds'),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer((_) async => tasks);

        final snapshot = await createService().buildTaskCorpusSnapshot(
          allowedCategoryIds: {'work'},
          day: DateTime(2026, 5, 25),
          limit: 3,
        );

        expect(snapshot, hasLength(3));
      },
    );

    // ── persistParsedItems: closed matched task is demoted (line 718-724) ────

    // ── persistParsedItems: matched task promotes newTask kind (line 725-727)
  });
}
