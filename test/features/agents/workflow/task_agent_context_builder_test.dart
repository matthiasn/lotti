import 'dart:convert';
import 'dart:ui';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/attention_negotiation.dart';
import 'package:lotti/classes/agents/proposal_ledger.dart';
import 'package:lotti/classes/ai_input.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/agents/workflow/linked_task_directory.dart';
import 'package:lotti/features/agents/workflow/task_agent_context_builder.dart';
import 'package:lotti/features/agents/workflow/task_agent_report_policy.dart';
import 'package:lotti/features/agents/workflow/task_project_options.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../../categories/test_utils.dart';
import '../../relationships/helpers/test_people.dart';
import '../test_utils.dart';

void main() {
  late MockAgentRepository agentRepository;
  late MockAgentSyncService syncService;
  late MockAiInputRepository aiInputRepository;
  late MockJournalDb journalDb;
  late MockTimeService timeService;
  late List<({String message, Object? error})> loggedErrors;
  late TaskAgentContextBuilder builder;

  final clockNow = DateTime(2024, 3, 15, 10);

  setUpAll(() {
    registerFallbackValue(<String>[]);
  });

  setUp(() {
    agentRepository = MockAgentRepository();
    syncService = MockAgentSyncService();
    aiInputRepository = MockAiInputRepository();
    journalDb = MockJournalDb();
    timeService = MockTimeService();
    loggedErrors = [];
    builder = TaskAgentContextBuilder(
      agentRepository: agentRepository,
      syncService: syncService,
      aiInputRepository: aiInputRepository,
      journalDb: journalDb,
      logError: (message, {error, stackTrace}) =>
          loggedErrors.add((message: message, error: error)),
    );
  });

  Task taskEntity({
    String id = 'task-001',
    String title = 'My Task',
    TaskStatus? status,
    List<TaskStatus> statusHistory = const [],
  }) {
    final now = DateTime(2024, 3, 15);
    return Task(
      meta: Metadata(
        id: id,
        createdAt: now,
        updatedAt: now,
        dateFrom: now,
        dateTo: now,
        categoryId: 'cat-1',
      ),
      data: TaskData(
        title: title,
        status:
            status ?? TaskStatus.open(id: 's', createdAt: now, utcOffset: 0),
        dateFrom: now,
        dateTo: now,
        statusHistory: statusHistory,
      ),
    );
  }

  AttentionRequestEntity attentionRequest({
    String id = 'ar-1',
    String agentId = 'agent-self',
  }) {
    return AgentDomainEntity.attentionRequest(
      id: id,
      agentId: agentId,
      kind: AttentionRequestKind.task,
      title: 'Block time',
      categoryId: 'cat-1',
      requestedMinutes: 60,
      impact: 5,
      urgency: 4,
      energyFit: AttentionEnergyFit.high,
      evidenceRefs: const [],
      scopeKind: AttentionClaimScopeKind.dateRange,
      targetId: 'task-001',
      targetKind: 'task',
      rationale: 'Needs a focus block.',
      createdAt: DateTime(2024, 3, 14),
      vectorClock: null,
    ) as AttentionRequestEntity;
  }

  AiLinkedTaskContext linkedContext({
    String id = 'linked-1',
    String title = 'Linked',
  }) {
    return AiLinkedTaskContext(
      id: id,
      title: title,
      status: 'open',
      statusSince: DateTime(2024, 3),
      priority: 'P2',
      estimate: '1h',
      timeSpent: '0m',
      createdAt: DateTime(2024, 3),
      labels: const [],
    );
  }

  group('attentionClaimsForTask', () {
    test('returns claims from the repository', () async {
      final claim = attentionRequest();
      when(
        () => agentRepository.getAttentionClaimsForTarget(
          targetKind: 'task',
          targetId: 'task-001',
          limit: 20,
        ),
      ).thenAnswer((_) async => [claim]);

      final result = await builder.attentionClaimsForTask('task-001');

      expect(result, [claim]);
    });

    test('swallows repository errors and logs', () async {
      when(
        () => agentRepository.getAttentionClaimsForTarget(
          targetKind: any(named: 'targetKind'),
          targetId: any(named: 'targetId'),
          limit: any(named: 'limit'),
        ),
      ).thenThrow(Exception('db'));

      final result = await builder.attentionClaimsForTask('task-001');

      expect(result, isEmpty);
      expect(
        loggedErrors.map((e) => e.message),
        contains('failed to load task attention requests'),
      );
    });
  });

  group('maintainAndLoadAttentionClaims', () {
    test(
      'resolves the task from the db when not provided and returns claims',
      () async {
        final task = taskEntity();
        final claim = attentionRequest();
        when(
          () => journalDb.journalEntityById('task-001'),
        ).thenAnswer((_) async => task);
        when(
          () => agentRepository.getAttentionClaimsForTarget(
            targetKind: 'task',
            targetId: 'task-001',
            limit: 20,
          ),
        ).thenAnswer((_) async => [claim]);

        final result = await builder.maintainAndLoadAttentionClaims(
          agentId: 'agent-self',
          taskId: 'task-001',
        );

        expect(result.task, task);
        expect(result.claims, [claim]);
      },
    );

    test('still loads claims when maintenance throws', () async {
      when(
        () => journalDb.journalEntityById('task-001'),
      ).thenThrow(Exception('boom'));
      when(
        () => agentRepository.getAttentionClaimsForTarget(
          targetKind: 'task',
          targetId: 'task-001',
          limit: 20,
        ),
      ).thenAnswer((_) async => const []);

      final result = await builder.maintainAndLoadAttentionClaims(
        agentId: 'agent-self',
        taskId: 'task-001',
      );

      expect(result.task, isNull);
      expect(result.claims, isEmpty);
      expect(
        loggedErrors.map((e) => e.message),
        contains('failed to maintain task attention requests'),
      );
    });
  });

  group('buildLinkedTasksContext', () {
    test('returns empty object when there are no linked tasks', () async {
      when(
        () => aiInputRepository.buildLinkedFromContext('task-001'),
      ).thenAnswer((_) async => const []);
      when(
        () => aiInputRepository.buildLinkedToContext('task-001'),
      ).thenAnswer((_) async => const []);

      final json = (await builder.buildLinkedTasksContext('task-001')).json;

      expect(json, '{}');
    });

    test('marks rows without a report as summaryStatus none', () async {
      when(
        () => aiInputRepository.buildLinkedFromContext('task-001'),
      ).thenAnswer((_) async => [linkedContext(id: 'child-1')]);
      when(
        () => aiInputRepository.buildLinkedToContext('task-001'),
      ).thenAnswer((_) async => const []);
      when(
        () => agentRepository.getUsableTaskReportsForTaskIds(any()),
      ).thenAnswer((_) async => const {});

      final json = (await builder.buildLinkedTasksContext('task-001')).json;
      final decoded = jsonDecode(json) as Map<String, dynamic>;
      final row =
          (decoded['linked_from'] as List<dynamic>).first
              as Map<String, dynamic>;

      expect(row['summaryStatus'], 'none');
      expect(row.containsKey('latestSummary'), isFalse);
    });

    test('embeds the latest agent report summary for a linked task', () async {
      when(
        () => aiInputRepository.buildLinkedFromContext('task-001'),
      ).thenAnswer((_) async => [linkedContext(id: 'child-1')]);
      when(
        () => aiInputRepository.buildLinkedToContext('task-001'),
      ).thenAnswer((_) async => const []);
      when(
        () => agentRepository.getUsableTaskReportsForTaskIds(['child-1']),
      ).thenAnswer(
        (_) async => {
          'child-1': makeTestReport(
            agentId: 'agent-child',
            content: 'Body.',
            oneLiner: 'On track.',
            tldr: 'Done with phase 1.',
          ),
        },
      );

      final json = (await builder.buildLinkedTasksContext('task-001')).json;
      final decoded = jsonDecode(json) as Map<String, dynamic>;
      final row =
          (decoded['linked_from'] as List<dynamic>).first
              as Map<String, dynamic>;

      expect(row['summaryStatus'], 'present');
      expect(row['taskAgentId'], 'agent-child');
      expect(row['latestTaskAgentReportOneLiner'], 'On track.');
      // The TL;DR and the body are read on demand (get_task_tldr,
      // get_task_report), never carried in the wake.
      expect(row.containsKey('latestTaskAgentReportTldr'), isFalse);
      expect(jsonEncode(decoded), isNot(contains('Done with phase 1.')));
      expect(jsonEncode(decoded), isNot(contains('Body.')));
      expect(row.containsKey('latestTaskAgentReportCreatedAt'), isFalse);
    });

    test(
      'lists the ids it shows, which the drill-down tools may read',
      () async {
        when(
          () => aiInputRepository.buildLinkedFromContext('task-001'),
        ).thenAnswer((_) async => [linkedContext(id: 'child-1')]);
        when(
          () => aiInputRepository.buildLinkedToContext('task-001'),
        ).thenAnswer((_) async => [linkedContext(id: 'parent-1')]);
        when(
          () => agentRepository.getUsableTaskReportsForTaskIds(any()),
        ).thenAnswer((_) async => const {});

        final directory = await builder.buildLinkedTasksContext('task-001');

        expect(directory.taskIds, {'child-1', 'parent-1'});
        expect(directory.omittedCount, 0);
      },
    );

    test('holds many linked tasks to the budget, and lists only the ids it '
        'shows', () async {
      final many = [
        for (var i = 0; i < 120; i++)
          linkedContext(id: 'linked-$i', title: 'A linked task ' * 20),
      ];
      when(
        () => aiInputRepository.buildLinkedFromContext('task-001'),
      ).thenAnswer((_) async => many);
      when(
        () => aiInputRepository.buildLinkedToContext('task-001'),
      ).thenAnswer((_) async => const []);
      when(
        () => agentRepository.getUsableTaskReportsForTaskIds(any()),
      ).thenAnswer((_) async => const {});

      final directory = await builder.buildLinkedTasksContext('task-001');
      final decoded = jsonDecode(directory.json) as Map<String, dynamic>;
      final rows = decoded['linked_from'] as List<dynamic>;

      expect(
        directory.json.length,
        lessThanOrEqualTo(LinkedTaskDirectory.charBudget),
      );
      expect(rows.length, lessThanOrEqualTo(LinkedTaskDirectory.maxRows));
      expect(directory.omittedCount, 120 - rows.length);
      expect((decoded['omitted'] as Map)['count'], directory.omittedCount);
      expect(directory.taskIds, {
        for (final row in rows) (row as Map<String, dynamic>)['id'],
      });
    });

    test('a failing report lookup still lists the rows, without one-liners, '
        'and logs it', () async {
      when(
        () => aiInputRepository.buildLinkedFromContext('task-001'),
      ).thenAnswer((_) async => [linkedContext(id: 'child-1')]);
      when(
        () => aiInputRepository.buildLinkedToContext('task-001'),
      ).thenAnswer((_) async => const []);
      when(
        () => agentRepository.getUsableTaskReportsForTaskIds(any()),
      ).thenThrow(Exception('db down'));

      final directory = await builder.buildLinkedTasksContext('task-001');
      final row =
          ((jsonDecode(directory.json) as Map)['linked_from'] as List).single
              as Map;

      expect(directory.taskIds, {'child-1'});
      expect(row['summaryStatus'], 'none');
      expect(
        loggedErrors.map((e) => e.message),
        contains('linked task report lookup failed'),
      );
    });

    test('a failing read yields no section and nothing to read', () async {
      when(
        () => aiInputRepository.buildLinkedFromContext('task-001'),
      ).thenThrow(Exception('db down'));

      final directory = await builder.buildLinkedTasksContext('task-001');

      expect(directory.json, '{}');
      expect(directory.taskIds, isEmpty);
      expect(
        loggedErrors.map((e) => e.message),
        contains('failed to build linked tasks context'),
      );
    });

    group('relations annotation', () {
      EntryLink link({
        required String fromId,
        required String toId,
        EntryLinkType type = EntryLinkType.basic,
        bool? hidden,
        DateTime? deletedAt,
      }) => type.buildLink(
        id: 'link-$fromId-$toId-${type.name}',
        fromId: fromId,
        toId: toId,
        createdAt: DateTime(2024, 3),
        updatedAt: DateTime(2024, 3),
        vectorClock: null,
        hidden: hidden,
        deletedAt: deletedAt,
      );

      setUp(() {
        when(
          () => aiInputRepository.buildLinkedFromContext('task-001'),
        ).thenAnswer((_) async => [linkedContext(id: 'blocker-1')]);
        when(
          () => aiInputRepository.buildLinkedToContext('task-001'),
        ).thenAnswer((_) async => [linkedContext(id: 'obsolete-1')]);
        when(
          () => agentRepository.getUsableTaskReportsForTaskIds(any()),
        ).thenAnswer((_) async => const {});
      });

      test(
        'annotates each row with the directed phrase read from this task',
        () async {
          when(
            () => journalDb.linksForEntryIdsBidirectional({'task-001'}),
          ).thenAnswer(
            (_) async => [
              // blocker-1 blocks task-001: incoming, reads as the inverse.
              link(
                fromId: 'blocker-1',
                toId: 'task-001',
                type: EntryLinkType.blocks,
              ),
              // task-001 supersedes obsolete-1: outgoing primary phrase,
              // plus a coexisting plain link on the same pair.
              link(
                fromId: 'task-001',
                toId: 'obsolete-1',
                type: EntryLinkType.supersedes,
              ),
              link(fromId: 'task-001', toId: 'obsolete-1'),
            ],
          );

          final json = (await builder.buildLinkedTasksContext('task-001')).json;
          final decoded = jsonDecode(json) as Map<String, dynamic>;
          final blockerRow =
              (decoded['linked_from'] as List<dynamic>).first
                  as Map<String, dynamic>;
          final obsoleteRow =
              (decoded['linked_to'] as List<dynamic>).first
                  as Map<String, dynamic>;

          expect(blockerRow['relations'], ['is_blocked_by']);
          expect(
            obsoleteRow['relations'],
            containsAll(['supersedes', 'relates_to']),
          );
          expect(loggedErrors, isEmpty);
        },
      );

      test(
        'skips tombstoned, hidden, and non-relationship links',
        () async {
          when(
            () => journalDb.linksForEntryIdsBidirectional({'task-001'}),
          ).thenAnswer(
            (_) async => [
              link(
                fromId: 'blocker-1',
                toId: 'task-001',
                type: EntryLinkType.blocks,
                deletedAt: DateTime(2024, 3, 2),
              ),
              link(
                fromId: 'task-001',
                toId: 'obsolete-1',
                type: EntryLinkType.supersedes,
                hidden: true,
              ),
              link(
                fromId: 'task-001',
                toId: 'obsolete-1',
                type: EntryLinkType.project,
              ),
            ],
          );

          final json = (await builder.buildLinkedTasksContext('task-001')).json;
          final decoded = jsonDecode(json) as Map<String, dynamic>;
          final blockerRow =
              (decoded['linked_from'] as List<dynamic>).first
                  as Map<String, dynamic>;
          final obsoleteRow =
              (decoded['linked_to'] as List<dynamic>).first
                  as Map<String, dynamic>;

          expect(blockerRow.containsKey('relations'), isFalse);
          expect(obsoleteRow.containsKey('relations'), isFalse);
        },
      );

      test(
        'a failing link query leaves rows unannotated without failing the '
        'context',
        () async {
          when(
            () => journalDb.linksForEntryIdsBidirectional({'task-001'}),
          ).thenThrow(Exception('db down'));

          final json = (await builder.buildLinkedTasksContext('task-001')).json;
          final decoded = jsonDecode(json) as Map<String, dynamic>;
          final blockerRow =
              (decoded['linked_from'] as List<dynamic>).first
                  as Map<String, dynamic>;

          expect(blockerRow.containsKey('relations'), isFalse);
          expect(
            loggedErrors.map((e) => e.message),
            contains('failed to annotate linked-task relations'),
          );
        },
      );
    });
  });

  group('buildPeopleContext', () {
    void stubPeople(Set<String> ids, List<JournalEntity> people) {
      when(
        () => journalDb.relationshipLinkSources('task-001'),
      ).thenAnswer((_) async => ids);
      when(
        () => journalDb.getLiveEntitiesOfTypesByIds(
          ids,
          types: const {'Relationship'},
        ),
      ).thenAnswer((_) async => people);
    }

    void stubReport(String personId, AgentReportEntity? report) {
      when(
        () => agentRepository.getLatestReport(
          relationshipAgentIdFor(personId),
          AgentReportScopes.current,
        ),
      ).thenAnswer((_) async => report);
    }

    test(
      'lists the people by name, each with their briefing summary — the '
      'TL;DR, else the one-liner — sorted, nickname where it differs',
      () async {
        stubPeople(
          {'p-ben', 'p-ada', 'p-cleo'},
          [
            makeTestPerson(id: 'p-ben', title: 'Ben', nickname: 'Benny'),
            makeTestPerson(id: 'p-cleo', title: 'Cleo', nickname: 'Cleo'),
            makeTestPerson(id: 'p-ada', title: 'Ada'),
          ],
        );
        stubReport(
          'p-ada',
          makeTestReport(tldr: ' Mentor, meets monthly. ', oneLiner: 'Mentor'),
        );
        stubReport('p-ben', makeTestReport(tldr: '  ', oneLiner: 'Old friend'));
        stubReport('p-cleo', null);

        final context = await builder.buildPeopleContext('task-001');

        expect(
          context,
          '- Ada: Mentor, meets monthly.\n'
          '- Ben ("Benny"): Old friend\n'
          '- Cleo',
        );
        expect(loggedErrors, isEmpty);
      },
    );

    test('is empty for a task with nobody, without reading people', () async {
      when(
        () => journalDb.relationshipLinkSources('task-001'),
      ).thenAnswer((_) async => const {});

      expect(await builder.buildPeopleContext('task-001'), isEmpty);
      verifyNever(
        () => journalDb.getLiveEntitiesOfTypesByIds(
          any(),
          types: any(named: 'types'),
        ),
      );
    });

    test('a failed read degrades to no section and is logged', () async {
      when(
        () => journalDb.relationshipLinkSources('task-001'),
      ).thenThrow(StateError('db closed'));

      expect(await builder.buildPeopleContext('task-001'), isEmpty);
      expect(loggedErrors.single.message, 'failed to build people context');
    });
  });

  group('buildToolDefinitions', () {
    test('maps enabled task tools to function tools', () {
      final tools = builder.buildToolDefinitions();

      expect(tools, isNotEmpty);
      for (final tool in tools) {
        expect(tool.type, 'function');
      }
      final names = tools.map((t) => t.function.name).toSet();
      expect(names, contains('update_report'));
    });

    test('uses evidence-first report and mutation authority descriptions', () {
      final toolsByName = {
        for (final tool in builder.buildToolDefinitions())
          tool.function.name: tool.function,
      };
      final report = toolsByName['update_report']!;

      expect(
        toolsByName[TaskAgentToolNames.addMultipleChecklistItems]!.description,
        contains('concrete multi-step plan'),
      );
      expect(
        toolsByName[TaskAgentToolNames.updateTaskDueDate]!.description,
        contains('explicitly asks'),
      );
      expect(
        toolsByName[TaskAgentToolNames.setTaskStatus]!.description,
        contains('explicitly requests'),
      );

      expect(report.description, contains('matching successful'));
      expect(report.description, contains('stale report claims'));
      final parameters = report.parameters!;
      expect(parameters['required'], ['oneLiner', 'tldr', 'sections']);
      expect(parameters['additionalProperties'], isFalse);
      final properties = parameters['properties']! as Map<String, dynamic>;
      expect(properties.keys, containsAll(['oneLiner', 'tldr', 'sections']));
      expect(
        (properties['sections']! as Map<String, dynamic>)['type'],
        'array',
      );
      expect(
        (properties['sections']! as Map<String, dynamic>)['description'],
        contains('as sections, titles in the task language'),
      );
    });
  });

  group('buildUserMessage', () {
    Future<({String text, int? logStart, int? logEnd})> build({
      bool hasReport = true,
      List<RecalledObservation> journalObservations = const [],
      String taskDetails = '{"title":"My Task"}',
      String projectContextJson = '{}',
      String linkedTasksJson = '{}',
      Set<String> triggerTokens = const {},
      ProposalLedger ledger = const ProposalLedger.empty(),
      List<AttentionRequestEntity> attentionClaims = const [],
      Task? task,
      String? compactedTaskLog,
      String? categoryKnowledge,
      String? pullRequestsContext,
      String? documentsContext,
      String? peopleContext,
      List<ReportFactDrift> reportFactDrifts = const [],
      List<TaskProjectOption> projectCandidates = const [],
      AgentStateEntity? agentState,
      List<JournalEntity>? linkedEntries,
    }) {
      return withClock(Clock.fixed(clockNow), () {
        when(() => timeService.getCurrent()).thenReturn(null);
        when(
          () => journalDb.getLinkedEntities('task-001'),
        ).thenAnswer((_) async => const []);
        return builder.buildUserMessage(
          agentId: 'agent-self',
          hasReport: hasReport,
          journalObservations: journalObservations,
          taskDetails: taskDetails,
          projectContextJson: projectContextJson,
          linkedTasksJson: linkedTasksJson,
          triggerTokens: triggerTokens,
          taskId: 'task-001',
          linkedEntries: linkedEntries,
          ledger: ledger,
          attentionClaims: attentionClaims,
          task: task ?? taskEntity(),
          timeService: timeService,
          compactedTaskLog: compactedTaskLog,
          categoryKnowledge: categoryKnowledge,
          pullRequestsContext: pullRequestsContext,
          documentsContext: documentsContext,
          peopleContext: peopleContext,
          reportFactDrifts: reportFactDrifts,
          projectCandidates: projectCandidates,
          agentState: agentState,
        );
      });
    }

    test('opens the stable prefix with the category knowledge brief', () async {
      const log = 'event A\nevent B';
      final result = await build(
        compactedTaskLog: log,
        categoryKnowledge: '  Flutter app.\nRepo at github.com/x.  ',
      );

      final heading = result.text.indexOf('## Category Knowledge');
      expect(heading, isNot(-1));
      // Trimmed, verbatim body under the heading.
      expect(
        result.text,
        contains(
          '## Category Knowledge\n\nFlutter app.\nRepo at github.com/x.\n',
        ),
      );
      // Ahead of the log — it is user-typed and rarer to change than the
      // append-only log, so it must not sit in the volatile tail.
      expect(heading, lessThan(result.text.indexOf('## Task Log')));
      expect(heading, lessThan(result.logStart!));
    });

    test('keeps the label lists and correction examples out of the cached '
        'prefix, so assigning a label leaves it byte-identical', () async {
      LabelDefinition label(String id, String name) => LabelDefinition(
        id: id,
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
        name: name,
        color: '#000000',
        vectorClock: null,
      );
      when(() => journalDb.getAllLabelDefinitions()).thenAnswer(
        (_) async => [label('lbl-fish', 'Fish'), label('lbl-ice', 'Ice')],
      );
      when(() => journalDb.getCategoryById('cat-1')).thenAnswer(
        (_) async => CategoryTestUtils.createTestCategory(
          id: 'cat-1',
          correctionExamples: [
            ChecklistCorrectionExample(
              before: 'water',
              after: 'Waddle',
              capturedAt: DateTime(2024, 5, 2),
            ),
          ],
        ),
      );
      const log = 'event A\nevent B';
      final unlabelled = taskEntity();
      final labelled = unlabelled.copyWith(
        meta: unlabelled.meta.copyWith(labelIds: const ['lbl-fish']),
      );

      final before = await build(compactedTaskLog: log, task: unlabelled);
      final after = await build(compactedTaskLog: log, task: labelled);

      final prefix = before.text.substring(0, before.logEnd);
      expect(after.text.substring(0, after.logEnd), prefix);
      expect(prefix, isNot(contains('## Available Labels')));
      expect(prefix, isNot(contains('## Correction Examples')));
      // Both still reach the model, after the task state.
      for (final result in [before, after]) {
        final state = result.text.indexOf('## Current Task Context');
        expect(result.text.indexOf('## Available Labels'), greaterThan(state));
        expect(
          result.text.indexOf('## Correction Examples'),
          greaterThan(state),
        );
      }
      // The assigned label left the list: the rewrite the move contains.
      expect(before.text, contains('Fish'));
      expect(after.text, isNot(contains('"Fish"')));
    });

    test('names the language of a task without one, after the log', () async {
      const log = 'event A';
      final task = taskEntity(
        title: 'Plan the launch and then write to the team about it',
      );
      final result = await build(
        compactedTaskLog: log,
        task: task,
        linkedEntries: const [],
      );
      expect(
        result.text.indexOf("The user's own words are in English (`en`)"),
        greaterThan(result.logEnd!),
      );

      final chosen = await build(
        task: task.copyWith(data: task.data.copyWith(languageCode: 'de')),
        linkedEntries: const [],
      );
      expect(chosen.text, isNot(contains('## Task Language')));
      // The entries could not be read: that doesn't mean nothing was said.
      final unread = await build(task: task);
      expect(unread.text, isNot(contains('## Task Language')));
    });

    test('writes in the language the app is shown in until the user has said '
        'something', () async {
      final german = TaskAgentContextBuilder(
        agentRepository: agentRepository,
        syncService: syncService,
        aiInputRepository: aiInputRepository,
        journalDb: journalDb,
        logError: (_, {error, stackTrace}) {},
        readAppLocale: () async => const Locale('de'),
      );
      final result = await german.buildUserMessage(
        agentId: 'agent-1',
        hasReport: false,
        journalObservations: const [],
        taskDetails: '{}',
        projectContextJson: '{}',
        linkedTasksJson: '{}',
        triggerTokens: const {},
        taskId: 'task-001',
        task: taskEntity(title: ''),
        linkedEntries: const [],
      );
      expect(result.text, contains('Write in German (`de`)'));
    });

    test(
      'puts the pull requests in the volatile tail: after the compacted log, '
      'never in the cached prefix',
      () async {
        const log = 'event A\nevent B';
        const pullRequests =
            'Pull requests linked to this task.\n\n'
            '### penguin/colony#12 — Waddle faster';
        final withPullRequests = await build(
          compactedTaskLog: log,
          linkedTasksJson: '{"linked_from":[{"id":"t2"}]}',
          pullRequestsContext: pullRequests,
        );
        final without = await build(compactedTaskLog: log);

        final text = withPullRequests.text;
        expect(text, contains('## Pull Requests\n$pullRequests\n'));
        expect(
          text.indexOf('## Pull Requests'),
          greaterThan(withPullRequests.logEnd!),
        );
        expect(
          text.indexOf('## Pull Requests'),
          greaterThan(text.indexOf('## Linked Tasks')),
        );
        // The prefix up to the end of the log is untouched by it.
        expect(
          text.substring(0, withPullRequests.logEnd),
          without.text.substring(0, without.logEnd),
        );
      },
    );

    test(
      'puts the documents after the pull requests, in the volatile tail, '
      'and omits them when the task has none',
      () async {
        const log = 'event A\nevent B';
        const documents =
            'The documents this task holds.\n'
            '- id `doc-1`, title "Launch brief", version 3';
        final withDocuments = await build(
          compactedTaskLog: log,
          pullRequestsContext: 'Pull requests linked to this task.',
          documentsContext: documents,
        );
        final without = await build(compactedTaskLog: log);

        final text = withDocuments.text;
        expect(text, contains('## Documents\n$documents\n'));
        expect(
          text.indexOf('## Documents'),
          greaterThan(text.indexOf('## Pull Requests')),
        );
        expect(
          text.substring(0, withDocuments.logEnd),
          without.text.substring(0, without.logEnd),
        );
        for (final empty in [null, '']) {
          final result = await build(documentsContext: empty);
          expect(result.text, isNot(contains('## Documents')));
        }
      },
    );

    test(
      'puts the people after the linked tasks, in the volatile tail, and '
      'omits them when the task is with nobody',
      () async {
        const log = 'event A\nevent B';
        const people = '- Ada: Mentor, meets monthly.';
        final withPeople = await build(
          compactedTaskLog: log,
          linkedTasksJson: '{"linked":[1]}',
          peopleContext: people,
        );
        final without = await build(compactedTaskLog: log);

        final text = withPeople.text;
        expect(text, contains('## People\n$people\n'));
        expect(
          text.indexOf('## People'),
          greaterThan(text.indexOf('## Linked Tasks')),
        );
        expect(
          text.substring(0, withPeople.logEnd),
          without.text.substring(0, without.logEnd),
        );
        for (final empty in [null, '']) {
          final result = await build(peopleContext: empty);
          expect(result.text, isNot(contains('## People')));
        }
      },
    );

    test('omits the pull requests section when there are none', () async {
      for (final empty in [null, '']) {
        final result = await build(pullRequestsContext: empty);
        expect(result.text, isNot(contains('## Pull Requests')));
      }
    });

    test('omits the category knowledge section when blank or absent', () async {
      final absent = await build();
      final blank = await build(categoryKnowledge: '  \n ');

      expect(absent.text, isNot(contains('## Category Knowledge')));
      expect(blank.text, isNot(contains('## Category Knowledge')));
      // And a brief neither moves nor changes the log offsets.
      const log = 'event A';
      final without = await build(compactedTaskLog: log);
      final withBrief = await build(
        compactedTaskLog: log,
        categoryKnowledge: 'Brief',
      );
      expect(
        withBrief.text.substring(withBrief.logStart!, withBrief.logEnd),
        without.text.substring(without.logStart!, without.logEnd),
      );
    });

    test(
      'uses inline task context and no log offsets without a compacted log',
      () async {
        final result = await build();

        expect(result.logStart, isNull);
        expect(result.logEnd, isNull);
        expect(result.text, contains('## Current Task Context'));
        expect(result.text, isNot(contains('## Task Log')));
      },
    );

    test('records log offsets bracketing the compacted task log', () async {
      const log = 'event A\nevent B';
      final result = await build(compactedTaskLog: log);

      final start = result.logStart;
      final end = result.logEnd;
      expect(start, isNotNull);
      expect(end, isNotNull);
      expect(result.text.substring(start!, end), log);
      expect(result.text, contains('## Task Log'));
    });

    test('includes project and linked-task blocks when present', () async {
      final result = await build(
        projectContextJson: '{"id":"p1"}',
        linkedTasksJson: '{"linked_from":[]}',
      );

      expect(result.text, contains('## Parent Project Context'));
      expect(result.text, contains('"id":"p1"'));
      expect(result.text, contains('## Linked Tasks'));
    });

    test('lists the candidate projects of a task in none, in the tail after '
        'the task log and before the linked tasks', () async {
      const log = 'event A\nevent B';
      final result = await build(
        compactedTaskLog: log,
        linkedTasksJson: '{"linked_from":[]}',
        projectCandidates: const [
          TaskProjectOption(
            id: 'p-habitat',
            title: 'Habitat repairs',
            status: 'ACTIVE',
            oneLiner: 'Fixing the bay walls',
            isCurrent: false,
          ),
        ],
      );

      final section = result.text.indexOf(
        '## Project\n$taskNeedsProjectNotice\n```json\n',
      );
      expect(section, isNonNegative);
      // The same JSON `get_category_projects` answers with, so the model can
      // propose by id without a read.
      expect(result.text, contains('"id": "p-habitat"'));
      expect(result.text, contains('"oneLiner": "Fixing the bay walls"'));
      // Outside the cacheable prefix the log ends …
      expect(section, greaterThan(result.logEnd!));
      // … and in the project slot, ahead of the linked tasks.
      expect(section, lessThan(result.text.indexOf('## Linked Tasks')));
    });

    test('says nothing about a project unless asked to', () async {
      final result = await build();

      expect(result.text, isNot(contains('## Project\n')));
      expect(result.text, isNot(contains(taskNeedsProjectNotice)));
    });

    test('adds first-wake notice and sorted trigger tokens', () async {
      final result = await build(
        hasReport: false,
        triggerTokens: const {'tok-2', 'tok-1'},
      );

      expect(result.text, contains('## First Wake'));
      expect(result.text, isNot(contains('A report already exists')));
      expect(result.text, contains('## Changed Since Last Wake'));
      expect(
        result.text,
        contains('The following entity IDs changed: tok-1, tok-2'),
      );
    });

    for (final compacted in [false, true]) {
      test('distinguishes existing reports from new evidence '
          '(compacted: $compacted)', () async {
        final result = await build(
          compactedTaskLog: compacted
              ? 'The blocker is still unresolved.'
              : null,
          triggerTokens: const {'new-status-note'},
        );

        expect(result.text, isNot(contains('## First Wake')));
        expect(result.text, contains('A report already exists'));
        expect(result.text, contains('new or corrected task fact'));
        expect(result.text, contains('Different wording'));
        expect(result.text, contains('Skip optional label/language tidying'));
        expect(result.text, contains('do not call `update_report`'));
        expect(result.text, contains('new-status-note'));
        expect(result.text, contains('not proof of material progress'));
      });
    }

    test(
      'states wrong report facts after the existing-report guidance, and '
      'only when a report exists',
      () async {
        const drifts = [
          (
            fact: 'due date',
            reported: 'due today (2024-06-15)',
            current: 'overdue: due 2024-06-15, 3 days ago',
          ),
        ];
        final followUp = (await build(reportFactDrifts: drifts)).text;
        final section = TaskAgentReportPolicy.factDriftContext(drifts);

        expect(followUp, contains(section));
        expect(
          followUp.indexOf(section),
          greaterThan(followUp.indexOf('A report already exists')),
        );

        final firstWake = (await build(
          hasReport: false,
          reportFactDrifts: drifts,
        )).text;
        expect(firstWake, isNot(contains('## Material Change')));
        expect(
          (await build()).text,
          isNot(contains('## Material Change')),
        );
      },
    );

    test('renders each open proposal detail only in the guard', () async {
      final ledger = makeProposalLedger(
        open: [makeLedgerEntry(humanSummary: 'Bump priority to P1')],
      );

      final result = await build(ledger: ledger);

      expect(result.text, contains('## Proposal Ledger'));
      expect(result.text, contains('### Open (1)'));
      expect(
        result.text,
        contains('See `## Open Proposal Guard` below'),
      );
      expect(result.text, contains('## Open Proposal Guard'));
      expect(_countOccurrences(result.text, 'Bump priority to P1'), 1);
    });

    test(
      'omits the proposal ledger when the compacted log has verdicts',
      () async {
        final ledger = makeProposalLedger(
          open: [makeLedgerEntry(humanSummary: 'Bump priority to P1')],
        );

        final result = await build(
          compactedTaskLog: '- [decision] user rejected old proposal',
          ledger: ledger,
        );

        expect(result.text, isNot(contains('## Proposal Ledger')));
        expect(result.text, contains('## Open Proposal Guard'));
        expect(_countOccurrences(result.text, 'Bump priority to P1'), 1);
      },
    );

    test('surfaces prior critical observations, grievances and excellence '
        'apart, and lists the journal oldest first', () async {
      final result = await build(
        journalObservations: [
          makeTestRecalledObservation(
            'User praised the summary.',
            id: 'o3',
            at: DateTime(2026, 9, 3),
            priority: ObservationPriority.critical,
            category: ObservationCategory.excellence,
          ),
          makeTestRecalledObservation(
            'User was frustrated by the delay.',
            id: 'o2',
            at: DateTime(2026, 9, 2),
            priority: ObservationPriority.critical,
            category: ObservationCategory.templateImprovement,
          ),
          makeTestRecalledObservation(
            'Routine progress note.',
            id: 'o1',
            at: DateTime(2026, 9),
          ),
        ],
      );

      expect(
        result.text,
        contains(
          '## Prior Critical Observations (Self-Review)\n'
          'The following critical observations were recorded in your previous '
          'wakes. Review them and adjust your behavior accordingly.\n\n'
          '### Grievances\n'
          '- [2026-09-02T00:00:00.000] User was frustrated by the delay.\n\n'
          '### Excellence (keep doing this)\n'
          '- [2026-09-03T00:00:00.000] User praised the summary.\n',
        ),
      );
      expect(
        result.text,
        contains(
          '## Agent Journal\n'
          '- [2026-09-01T00:00:00.000] Routine progress note.\n'
          '- [2026-09-02T00:00:00.000] User was frustrated by the delay.\n'
          '- [2026-09-03T00:00:00.000] User praised the summary.\n',
        ),
      );
    });

    test('with a compacted log, repeats only the critical observations folded '
        'out of its tail', () async {
      final result = await build(
        compactedTaskLog:
            '### Recent entries\n'
            '- [2026-09-02T00:00:00.000] (id: o-tail, observation) '
            'User was frustrated by the delay.',
        journalObservations: [
          makeTestRecalledObservation(
            'User was frustrated by the delay.',
            id: 'o-tail',
            at: DateTime(2026, 9, 2),
            priority: ObservationPriority.critical,
            category: ObservationCategory.grievance,
          ),
          makeTestRecalledObservation(
            'User disliked the duplicate checklist.',
            id: 'o-folded',
            at: DateTime(2026, 8, 2),
            priority: ObservationPriority.critical,
            category: ObservationCategory.grievance,
          ),
        ],
      );

      expect(
        _countOccurrences(result.text, 'User was frustrated by the delay.'),
        1,
      );
      final section = result.text.indexOf('## Prior Critical Observations');
      expect(
        result.text.indexOf('User disliked the duplicate checklist.'),
        greaterThan(section),
      );
    });

    test('renders the attention requests section', () async {
      final result = await build(attentionClaims: [attentionRequest()]);

      expect(result.text, contains('## Attention Requests For This Task'));
      expect(result.text, contains('Block time'));
    });

    group('unmet request', () {
      final raisedAt = DateTime.utc(2026, 11, 6, 9);

      test('says nothing while the agent has never flagged', () async {
        final withoutState = await build();
        final neverFlagged = await build(agentState: makeTestState());

        expect(withoutState.text, isNot(contains('## Unmet Request')));
        expect(neverFlagged.text, isNot(contains('## Unmet Request')));
      });

      test('a standing flag tells the agent not to raise it again', () async {
        final result = await build(
          agentState: makeTestState(
            unmetRequestAt: raisedAt,
            unmetRequestReason: 'I could log only one time block.',
          ),
        );

        expect(result.text, contains('## Unmet Request'));
        expect(
          result.text,
          contains(
            'You flagged at 2026-11-06T09:00:00.000Z that you could not meet '
            'the user\'s request: "I could log only one time block."',
          ),
        );
        expect(result.text, contains('the user has not cleared it'));
        expect(
          result.text,
          contains('Do not call `flag_unmet_request` again for the same'),
        );
      });

      test(
        'a cleared flag says when, and to flag again only on a new ask',
        () async {
          final result = await build(
            agentState: makeTestState(
              unmetRequestAt: raisedAt,
              unmetRequestReason: 'I could log only one time block.',
              unmetRequestClearedAt: DateTime.utc(2026, 11, 6, 10),
            ),
          );

          expect(
            result.text,
            contains('The user cleared it at 2026-11-06T10:00:00.000Z.'),
          );
          expect(
            result.text,
            contains('Flag again only if the user asks again'),
          );
          expect(result.text, isNot(contains('has not cleared it')));
        },
      );
    });

    group('status cue for time tracked while OPEN', () {
      final day = DateTime(2024, 3, 15);
      final open = TaskStatus.open(id: 's0', createdAt: day, utcOffset: 0);

      JournalEntry entry({
        required String id,
        required DateTime from,
        required DateTime to,
      }) => JournalEntry(
        meta: Metadata(
          id: id,
          createdAt: from,
          updatedAt: to,
          dateFrom: from,
          dateTo: to,
        ),
        entryText: const EntryText(plainText: 'Fixed the airlock seal'),
      );

      // 45 minutes of completed work, linked from the task.
      final session = entry(
        id: 'entry-1',
        from: clockNow.subtract(const Duration(hours: 2)),
        to: clockNow.subtract(const Duration(minutes: 75)),
      );

      /// Builds for [task] with [linked] linked from it and, when [timer] is
      /// given, that timer running for it.
      Future<String> buildFor(
        Task task, {
        List<JournalEntity> linked = const [],
        JournalEntry? timer,
        bool failLinkedRead = false,
      }) async {
        final result = await withClock(Clock.fixed(clockNow), () {
          when(() => timeService.getCurrent()).thenReturn(timer);
          when(() => timeService.linkedFrom).thenReturn(task);
          if (timer != null) {
            when(
              () => journalDb.journalEntityById(timer.meta.id),
            ).thenAnswer((_) async => timer);
          }
          when(() => journalDb.getLinkedEntities('task-001')).thenAnswer(
            (_) async =>
                failLinkedRead ? throw StateError('database closed') : linked,
          );
          return builder.buildUserMessage(
            agentId: 'agent-self',
            hasReport: true,
            journalObservations: const [],
            taskDetails: '{"title":"My Task"}',
            projectContextJson: '{}',
            linkedTasksJson: '{}',
            triggerTokens: const {},
            taskId: 'task-001',
            task: task,
            timeService: timeService,
          );
        });
        return result.text;
      }

      const cue = '## Status\n$taskTimeTrackedWhileOpenNotice\n';

      test('an OPEN task with a completed time entry gets the cue, after its '
          'time entries', () async {
        final text = await buildFor(
          taskEntity(status: open, statusHistory: [open]),
          linked: [session],
        );

        expect(text, contains(cue));
        expect(
          text.indexOf(cue),
          greaterThan(text.indexOf('## Editable Time Entries')),
        );
      });

      test('a timer running for the OPEN task is tracked time, even before '
          'it has a duration', () async {
        final timer = entry(id: 'timer-1', from: clockNow, to: clockNow);
        final text = await buildFor(taskEntity(status: open), timer: timer);

        expect(text, contains('## Active Running Timer'));
        expect(text, contains(cue));
      });

      test('a note without a duration is not tracked time: the cue allows '
          'IN PROGRESS only with a time entry proposed in this wake', () async {
        final note = entry(id: 'note-1', from: clockNow, to: clockNow);
        final text = await buildFor(taskEntity(status: open), linked: [note]);

        expect(
          text,
          contains('## Status\n$taskOpenWithoutTrackedTimeNotice\n'),
        );
        expect(text, isNot(contains(taskTimeTrackedWhileOpenNotice)));
      });

      test('reads the task when the caller passes none', () async {
        when(
          () => journalDb.journalEntityById('task-001'),
        ).thenAnswer((_) async => taskEntity(status: open));
        final result = await withClock(Clock.fixed(clockNow), () {
          when(() => timeService.getCurrent()).thenReturn(null);
          when(
            () => journalDb.getLinkedEntities('task-001'),
          ).thenAnswer((_) async => [session]);
          return builder.buildUserMessage(
            agentId: 'agent-self',
            hasReport: true,
            journalObservations: const [],
            taskDetails: '{"title":"My Task"}',
            projectContextJson: '{}',
            linkedTasksJson: '{}',
            triggerTokens: const {},
            taskId: 'task-001',
            timeService: timeService,
          );
        });

        expect(result.text, contains(cue));
      });

      for (final (name, status) in [
        (
          'BLOCKED',
          TaskStatus.blocked(
            id: 's1',
            createdAt: day,
            utcOffset: 0,
            reason: 'Waiting for the spare part',
          ),
        ),
        (
          'ON HOLD',
          TaskStatus.onHold(
            id: 's1',
            createdAt: day,
            utcOffset: 0,
            reason: 'Paused until spring',
          ),
        ),
        (
          'IN PROGRESS',
          TaskStatus.inProgress(id: 's1', createdAt: day, utcOffset: 0),
        ),
      ]) {
        test('a task $name with tracked time gets no cue', () async {
          final text = await buildFor(
            taskEntity(status: status, statusHistory: [open, status]),
            linked: [session],
          );

          expect(text, isNot(contains('## Status\n')));
        });
      }

      test('a task moved back to OPEN keeps that status: no cue', () async {
        final held = TaskStatus.onHold(
          id: 's1',
          createdAt: day,
          utcOffset: 0,
          reason: 'Paused until spring',
        );
        final reopened = TaskStatus.open(
          id: 's2',
          createdAt: day,
          utcOffset: 0,
        );
        final text = await buildFor(
          taskEntity(status: reopened, statusHistory: [open, held, reopened]),
          linked: [session],
        );

        // Not even the time-entry allowance: the user chose OPEN.
        expect(text, isNot(contains('## Status\n')));
      });

      test('a failed read leaves the cue out and is logged', () async {
        final text = await buildFor(
          taskEntity(status: open),
          failLinkedRead: true,
        );

        expect(text, isNot(contains('## Status\n')));
        expect(
          loggedErrors.map((logged) => logged.message),
          contains('failed to read the time tracked on the task'),
        );
      });
    });

    group('active running timer for the same task', () {
      JournalEntry timerEntry({required String text}) => JournalEntry(
        meta: Metadata(
          id: 'timer-1',
          createdAt: clockNow.subtract(const Duration(minutes: 30)),
          updatedAt: clockNow,
          dateFrom: clockNow.subtract(const Duration(minutes: 30)),
          dateTo: clockNow.subtract(const Duration(minutes: 30)),
        ),
        entryText: EntryText(plainText: text),
      );

      // Other sections log their own unstubbed lookups; only the timer read
      // is under test here.
      Iterable<({String message, Object? error})> timerReadErrors() =>
          loggedErrors.where(
            (logged) => logged.message == 'failed to read the running timer',
          );

      /// Builds with [snapshot] running for this task and the database
      /// answering [stored] for it.
      Future<String> buildWithTimer(
        JournalEntry snapshot, {
        required Future<JournalEntity?> Function(Invocation) stored,
      }) async {
        final result = await withClock(Clock.fixed(clockNow), () {
          when(() => timeService.getCurrent()).thenReturn(snapshot);
          when(() => timeService.linkedFrom).thenReturn(taskEntity());
          when(() => journalDb.journalEntityById('timer-1')).thenAnswer(stored);
          when(
            () => journalDb.getLinkedEntities('task-001'),
          ).thenAnswer((_) async => const []);
          return builder.buildUserMessage(
            agentId: 'agent-self',
            hasReport: true,
            journalObservations: const [],
            taskDetails: '{"title":"My Task"}',
            projectContextJson: '{}',
            linkedTasksJson: '{}',
            triggerTokens: const {},
            taskId: 'task-001',
            task: taskEntity(),
            timeService: timeService,
          );
        });
        return result.text;
      }

      test('renders the timer with its stored text', () async {
        final timer = timerEntry(text: 'Working on it');
        final text = await buildWithTimer(timer, stored: (_) async => timer);

        expect(text, contains('## Active Running Timer'));
        expect(text, contains('entryId: timer-1'));
        expect(text, contains('current text: "Working on it"'));
        expect(timerReadErrors(), isEmpty);
      });

      test('reads the timer from the database, not the snapshot', () async {
        // A text confirmed on another device arrives by sync and never
        // passes through this device's TimeService, whose snapshot keeps the
        // text the timer started with — the next wake must not be steered
        // back to it.
        final text = await buildWithTimer(
          timerEntry(text: 'Working on it'),
          stored: (_) async => timerEntry(text: 'Drafted the plan [generated]'),
        );

        expect(text, contains('current text: "Drafted the plan [generated]"'));
        expect(text, isNot(contains('Working on it')));
        expect(timerReadErrors(), isEmpty);
      });

      test('falls back to the snapshot when the stored row is gone', () async {
        final text = await buildWithTimer(
          timerEntry(text: 'Working on it'),
          stored: (_) async => null,
        );

        expect(text, contains('current text: "Working on it"'));
        expect(timerReadErrors(), isEmpty);
      });

      test('falls back to the snapshot when the read fails, logging', () async {
        final text = await buildWithTimer(
          timerEntry(text: 'Working on it'),
          stored: (_) async => throw StateError('database closed'),
        );

        expect(text, contains('current text: "Working on it"'));
        expect(timerReadErrors().single.error, isA<StateError>());
      });
    });
  });
}

int _countOccurrences(String haystack, String needle) {
  if (needle.isEmpty) return 0;
  var count = 0;
  var index = haystack.indexOf(needle);
  while (index != -1) {
    count++;
    index = haystack.indexOf(needle, index + needle.length);
  }
  return count;
}
