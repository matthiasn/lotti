import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/proposal_ledger.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/agents/projection/input_capture.dart';
import 'package:lotti/features/agents/tools/project_tool_definitions.dart';
import 'package:lotti/features/agents/workflow/episode_paragraph.dart';
import 'package:lotti/features/agents/workflow/project_agent_context_builder.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../test_utils.dart';

void main() {
  late MockAgentRepository agentRepository;
  late MockJournalRepository journalRepository;
  late MockTaskProgressRepository taskProgressRepository;
  late List<({String message, Object? error})> loggedErrors;
  late ProjectAgentContextBuilder builder;

  setUpAll(() {
    registerFallbackValue(<String>[]);
    registerFallbackValue(<String>{});
  });

  setUp(() {
    agentRepository = MockAgentRepository();
    journalRepository = MockJournalRepository();
    taskProgressRepository = MockTaskProgressRepository();
    when(
      () => taskProgressRepository.getTimeSpentOnTasks(any()),
    ).thenAnswer((_) async => Duration.zero);
    loggedErrors = [];
    builder = ProjectAgentContextBuilder(
      agentRepository: agentRepository,
      journalRepository: journalRepository,
      taskProgressRepository: taskProgressRepository,
      logError: (message, {error, stackTrace}) =>
          loggedErrors.add((message: message, error: error)),
    );
  });

  JournalEntity projectEntity({
    String title = 'Test Project',
    String? description,
    ProjectStatus? status,
    DateTime? targetDate,
  }) {
    return JournalEntity.project(
      meta: Metadata(
        id: 'project-001',
        createdAt: DateTime(2024, 6, 15),
        updatedAt: DateTime(2024, 6, 15),
        dateFrom: DateTime(2024, 6, 15),
        dateTo: DateTime(2024, 6, 15),
      ),
      entryText: description == null
          ? null
          : EntryText(plainText: description, markdown: description),
      data: ProjectData(
        title: title,
        status:
            status ??
            ProjectStatus.active(
              id: 'status-001',
              createdAt: DateTime(2024, 6, 15),
              utcOffset: 0,
            ),
        dateFrom: DateTime(2024),
        dateTo: DateTime(2024, 12, 31),
        targetDate: targetDate,
      ),
    );
  }

  Task taskEntity({
    String id = 'task-001',
    String title = 'Linked Task',
    TaskStatus? status,
  }) {
    final now = DateTime(2024, 6, 15);
    return Task(
      meta: Metadata(
        id: id,
        createdAt: now,
        updatedAt: now,
        dateFrom: now,
        dateTo: now,
      ),
      data: TaskData(
        title: title,
        status:
            status ?? TaskStatus.open(id: 's', createdAt: now, utcOffset: 0),
        dateFrom: now,
        dateTo: now,
        statusHistory: const [],
      ),
    );
  }

  group('buildSystemPrompt', () {
    test('returns scaffold only when version is null', () {
      final prompt = builder.buildSystemPrompt(
        version: null,
        soulVersion: null,
      );

      expect(prompt, contains('You are a Project Agent'));
      expect(prompt, contains('## Health Assessment'));
      expect(prompt, isNot(contains('## Your Personality')));
      expect(prompt, isNot(contains('## Report Directive')));
    });

    test('asks for the episode of a finished project only', () {
      final prompt = builder.buildSystemPrompt(
        version: null,
        soulVersion: null,
      );

      expect(prompt, contains('Once the project is completed or archived'));
      expect(prompt, contains(episodeRules));
      expect(prompt, contains('While the project runs, leave `episode` out.'));
    });

    test('states the three rules that keep the proposal band clean', () {
      // The deterministic guards drop duplicates whatever the model does, but
      // an agent that is never told stays in a loop of proposing them.
      final prompt = builder.buildSystemPrompt(
        version: null,
        soulVersion: null,
      );

      expect(prompt, contains('## Your Own Open Proposals'));
      expect(
        prompt,
        contains('Never propose something that is already open'),
      );
      expect(
        prompt,
        contains('Never propose a status the project already has'),
      );
      expect(prompt, contains(ProjectAgentToolNames.retractSuggestions));
      expect(prompt, contains('## Open Proposal Guard'));
    });

    test('appends legacy combined heading when only directives is set', () {
      final version = makeTestTemplateVersion(
        directives: 'Be terse and direct.',
      );

      final prompt = builder.buildSystemPrompt(
        version: version,
        soulVersion: null,
      );

      expect(prompt, contains('## Your Personality & Directives'));
      expect(prompt, contains('Be terse and direct.'));
    });

    test('renders report directive section when reportDirective is set', () {
      final version = makeTestTemplateVersion(
        reportDirective: 'Always include a risk table.',
        generalDirective: 'Stay focused on outcomes.',
      );

      final prompt = builder.buildSystemPrompt(
        version: version,
        soulVersion: null,
      );

      expect(prompt, contains('## Report Directive'));
      expect(prompt, contains('Always include a risk table.'));
      // No soul: general directive uses combined legacy heading.
      expect(prompt, contains('## Your Personality & Directives'));
      expect(prompt, contains('Stay focused on outcomes.'));
    });

    test('separates personality from directives when soul is assigned', () {
      final version = makeTestTemplateVersion(
        generalDirective: 'Prioritize blockers.',
        reportDirective: 'List achievements first.',
      );
      final soul = makeTestSoulDocumentVersion(
        voiceDirective: 'Speak with calm confidence.',
        toneBounds: 'Never condescending.',
      );

      final prompt = builder.buildSystemPrompt(
        version: version,
        soulVersion: soul,
      );

      expect(prompt, contains('## Your Personality'));
      expect(prompt, contains('Speak with calm confidence.'));
      expect(prompt, contains('Never condescending.'));
      expect(prompt, contains('## Your Operational Directives'));
      expect(prompt, contains('Prioritize blockers.'));
      // Soul path never emits the legacy combined heading.
      expect(prompt, isNot(contains('## Your Personality & Directives')));
    });

    test(
      'falls back to version.directives when generalDirective empty but '
      'reportDirective present and no soul',
      () {
        final version = makeTestTemplateVersion(
          directives: 'Legacy fallback text.',
          reportDirective: 'Report directive text.',
        );

        final prompt = builder.buildSystemPrompt(
          version: version,
          soulVersion: null,
        );

        expect(prompt, contains('Report directive text.'));
        expect(prompt, contains('## Your Personality & Directives'));
        expect(prompt, contains('Legacy fallback text.'));
      },
    );
  });

  group('buildUserMessage', () {
    RenderedSource entry(int minute) => RenderedSource(
      contentEntryId: 'note-$minute',
      sourceCreatedAt: DateTime(2026, 11, 1, 9, minute),
      content: {'entryType': 'text', 'text': 'note $minute'},
    );

    test('without the log, lists the most recent project entries, oldest '
        'first, as the log would show them', () {
      // One more than the limit, newest first, so the oldest is dropped and
      // the rest are reordered.
      final entries = [
        for (var m = projectEntriesLimit; m >= 0; m--) entry(m),
      ];
      final text = builder
          .buildUserMessage(
            projectEntity: projectEntity(),
            lastReport: null,
            observations: const [],
            linkedTasksContext: '{}',
            triggerTokens: const {},
            projectEntries: entries,
          )
          .text;

      expect(text, contains('## Project Entries'));
      expect(text, isNot(contains('note 0 ')));
      expect(text, isNot(contains(') note 0\n')));
      expect(
        text.indexOf(') note 1\n'),
        lessThan(text.indexOf(') note $projectEntriesLimit\n')),
      );
      expect(
        ') note '.allMatches(text).length,
        projectEntriesLimit,
      );
    });

    test('with the log, the entries are in it, never listed twice', () {
      final text = builder
          .buildUserMessage(
            projectEntity: projectEntity(),
            lastReport: null,
            observations: const [],
            linkedTasksContext: '{}',
            triggerTokens: const {},
            compactedLog: '- [2026-11-01T09:01:00.000] (id: note-1, text) a',
            projectEntries: [entry(1)],
          )
          .text;

      expect(text, isNot(contains('## Project Entries')));
    });

    test('omits project log block and offsets when compactedLog is null', () {
      final result = builder.buildUserMessage(
        projectEntity: projectEntity(),
        lastReport: null,
        observations: const [],
        linkedTasksContext: '{}',
        triggerTokens: const {},
      );

      expect(result.logStart, isNull);
      expect(result.logEnd, isNull);
      expect(result.text, isNot(contains('## Project Log')));
      expect(result.text, contains('## Project Context'));
      expect(result.text, contains('**Title**: Test Project'));
    });

    test('records project-log offsets that bracket the compacted log', () {
      const log = 'event one\nevent two';
      final result = builder.buildUserMessage(
        projectEntity: projectEntity(),
        lastReport: null,
        observations: const [],
        linkedTasksContext: '{}',
        triggerTokens: const {},
        compactedLog: log,
      );

      final logStart = result.logStart;
      final logEnd = result.logEnd;
      expect(logStart, isNotNull);
      expect(logEnd, isNotNull);
      expect(result.text.substring(logStart!, logEnd), log);
    });

    test('renders linked tasks, previous report and sorted trigger tokens', () {
      final result = builder.buildUserMessage(
        projectEntity: projectEntity(),
        lastReport: makeTestReport(content: 'Prior body.'),
        observations: const [],
        linkedTasksContext: '{"linked_tasks": []}',
        triggerTokens: const {'tok-2', 'tok-1'},
      );

      expect(result.text, contains('## Linked Tasks'));
      expect(result.text, contains('"linked_tasks": []'));
      expect(result.text, contains('## Previous Report'));
      expect(result.text, contains('Prior body.'));
      expect(result.text, contains('## Trigger Tokens'));
      expect(result.text, contains('tok-1, tok-2'));
    });

    test('lists recent observations only when no compacted log is present', () {
      final observation = makeTestRecalledObservation(
        'Noticed a blocker.',
        at: DateTime(2026, 9, 1, 9),
      );

      final withoutLog = builder.buildUserMessage(
        projectEntity: projectEntity(),
        lastReport: null,
        observations: [observation],
        linkedTasksContext: '{}',
        triggerTokens: const {},
      );
      expect(withoutLog.text, contains('## Recent Observations'));
      expect(
        withoutLog.text,
        contains('- [2026-09-01T09:00:00.000] Noticed a blocker.'),
      );

      // With a compacted log, observations live in the log tail and the
      // separate section is suppressed to avoid duplication.
      final withLog = builder.buildUserMessage(
        projectEntity: projectEntity(),
        lastReport: null,
        observations: [observation],
        linkedTasksContext: '{}',
        triggerTokens: const {},
        compactedLog: 'folded log',
      );
      expect(withLog.text, isNot(contains('## Recent Observations')));
    });

    test('writes on-hold reason and description for project context', () {
      final result = builder.buildUserMessage(
        projectEntity: projectEntity(
          description: 'Migration project description.',
          status: ProjectStatus.onHold(
            id: 'status-onhold',
            createdAt: DateTime(2024, 6, 15),
            utcOffset: 0,
            reason: 'Waiting on vendor.',
          ),
          targetDate: DateTime(2024, 11, 30),
        ),
        lastReport: null,
        observations: const [],
        linkedTasksContext: '{}',
        triggerTokens: const {},
      );

      expect(result.text, contains('**On-hold reason**: Waiting on vendor.'));
      expect(result.text, contains('**Target date**: 2024-11-30'));
      expect(result.text, contains('### Description'));
      expect(result.text, contains('Migration project description.'));
    });

    test('writes raw entity string when entity is not a project', () {
      final result = builder.buildUserMessage(
        projectEntity: taskEntity(),
        lastReport: null,
        observations: const [],
        linkedTasksContext: '{}',
        triggerTokens: const {},
      );

      expect(result.text, contains('Project entity:'));
    });
  });

  group('buildToolDefinitions', () {
    test('maps every project tool to a function tool with matching name', () {
      final tools = builder.buildToolDefinitions();

      expect(tools, isNotEmpty);
      final names = tools.map((t) => t.function.name).toSet();
      expect(names, contains('update_project_report'));
      for (final tool in tools) {
        expect(tool.type, 'function');
      }
    });

    test('withholds retract_suggestions when nothing is open', () {
      // Offering it with nothing to withdraw invites a hallucinated
      // fingerprint and a wasted turn.
      expect(
        builder.buildToolDefinitions().map((t) => t.function.name),
        isNot(contains(ProjectAgentToolNames.retractSuggestions)),
      );
    });

    test('offers retract_suggestions when proposals are open', () {
      final tools = builder.buildToolDefinitions(hasOpenProposals: true);
      expect(
        tools.map((t) => t.function.name),
        contains(ProjectAgentToolNames.retractSuggestions),
      );
      final retract = tools.firstWhere(
        (t) => t.function.name == ProjectAgentToolNames.retractSuggestions,
      );
      final parameters = retract.function.parameters!;
      expect(parameters['required'], ['proposals']);
      final proposals = (parameters['properties']! as Map)['proposals']! as Map;
      expect(
        (proposals['items']! as Map)['required']! as List,
        containsAll(<String>['fingerprint', 'reason']),
        reason: 'a retraction without a reason leaves no audit trail',
      );
    });
  });

  group('open proposal guard', () {
    LedgerEntry entry(String summary, {String status = 'active'}) {
      final item = ChangeItem(
        toolName: ProjectAgentToolNames.updateProjectStatus,
        args: {'status': status},
        humanSummary: summary,
      );
      return LedgerEntry(
        changeSetId: 'set-1',
        itemIndex: 0,
        toolName: item.toolName,
        args: item.args,
        humanSummary: item.humanSummary,
        fingerprint: ChangeItem.fingerprint(item),
        status: ChangeItemStatus.pending,
        createdAt: DateTime(2026, 9),
      );
    }

    test('renders nothing when no proposal is open', () {
      expect(
        ProjectAgentContextBuilder.formatOpenProposalGuard(
          const ProposalLedger.empty(),
        ),
        isEmpty,
      );
    });

    test(
      'lists each open proposal with the fingerprint it is retracted by',
      () {
        final open = entry('Update project status to Active');
        final guard = ProjectAgentContextBuilder.formatOpenProposalGuard(
          ProposalLedger(open: [open], resolved: const []),
        );

        expect(guard, contains('## Open Proposal Guard'));
        expect(guard, contains('fp=${open.fingerprint}'));
        expect(guard, contains('Update project status to Active'));
        expect(
          guard,
          contains(ProjectAgentToolNames.retractSuggestions),
          reason: 'the guard must name the tool that acts on it',
        );
      },
    );

    test('the wake message carries the guard for the model to compare', () {
      final open = entry('Update project status to Active');
      final result = builder.buildUserMessage(
        projectEntity: projectEntity(),
        lastReport: null,
        observations: const [],
        linkedTasksContext: '{}',
        triggerTokens: const {'entity-a'},
        ledger: ProposalLedger(open: [open], resolved: const []),
      );

      expect(result.text, contains('fp=${open.fingerprint}'));
      expect(
        result.text.indexOf('## Open Proposal Guard'),
        greaterThan(result.text.indexOf('## Project Context')),
        reason: 'the guard is the freshest thing before the model proposes',
      );
    });

    test('a wake with no open proposals carries no guard', () {
      final result = builder.buildUserMessage(
        projectEntity: projectEntity(),
        lastReport: null,
        observations: const [],
        linkedTasksContext: '{}',
        triggerTokens: const {},
      );

      expect(result.text, isNot(contains('Open Proposal Guard')));
    });
  });

  group('buildLinkedTasksContext', () {
    test(
      'the row boundary and counts exclude hidden, deleted and duplicate tasks',
      () async {
        final task = taskEntity();
        final tasks = [
          for (var i = 0; i < 30; i++) taskEntity(id: 'visible-$i'),
          taskEntity(id: 'visible-0'),
          task.copyWith(meta: task.meta.copyWith(id: 'hidden', private: true)),
          task.copyWith(
            meta: task.meta.copyWith(id: 'removed', deletedAt: DateTime(2026)),
          ),
          task.copyWith(
            meta: task.meta.copyWith(id: 'other', categoryId: 'other'),
          ),
        ];
        when(() => journalRepository.getLinkedEntities(linkedTo: 'project-001'))
            .thenAnswer((_) async => tasks);
        final directory = await builder.buildLinkedTasksContext(
          projectEntity(),
        );
        final first = jsonDecode(directory.json) as Map<String, dynamic>;
        expect(first['total'], 30);
        expect(first['shown'], 30);
        expect(first['omitted'], 0);
        expect(first, isNot(contains('next')));
        expect(directory.json, isNot(contains('hidden')));
        expect(await directory.read('hidden'), contains('unavailable'));
        tasks.add(taskEntity(id: 'visible-30'));
        final more = await builder.buildLinkedTasksContext(projectEntity());
        final page = jsonDecode(more.json) as Map<String, dynamic>;
        expect(page['shown'], 30);
        expect(page['omitted'], 1);
        expect(page['next'], isA<String>());
      },
    );

    test(
      'carries the time tracked on every visible task, shown or not',
      () async {
        final hidden = taskEntity(id: 'hidden');
        when(() => journalRepository.getLinkedEntities(linkedTo: 'project-001'))
            .thenAnswer(
              (_) async => [
                for (var i = 0; i < 40; i++) taskEntity(id: 'task-$i'),
                hidden.copyWith(meta: hidden.meta.copyWith(private: true)),
              ],
            );
        when(
          () => taskProgressRepository.getTimeSpentOnTasks({
            for (var i = 0; i < 40; i++) 'task-$i',
          }),
        ).thenAnswer((_) async => const Duration(hours: 127, minutes: 5));

        final directory = await builder.buildLinkedTasksContext(
          projectEntity(),
        );

        final page = jsonDecode(directory.json) as Map<String, dynamic>;
        expect(page['shown'], 30);
        expect(page['timeSpent'], '127:05');
        expect(
          builder.buildSystemPrompt(version: null, soulVersion: null),
          contains('`timeSpent` is the total time tracked'),
        );
      },
    );

    test(
      'a failed time read leaves the total out and keeps the tasks',
      () async {
        when(() => journalRepository.getLinkedEntities(linkedTo: 'project-001'))
            .thenAnswer((_) async => [taskEntity()]);
        when(
          () => agentRepository.getLinksToMultiple(
            any(),
            type: AgentLinkTypes.agentTask,
          ),
        ).thenAnswer((_) async => {});
        when(
          () => taskProgressRepository.getTimeSpentOnTasks(any()),
        ).thenAnswer((_) async => throw StateError('db closed'));

        final directory = await builder.buildLinkedTasksContext(
          projectEntity(),
        );

        final page = jsonDecode(directory.json) as Map<String, dynamic>;
        final row = (page['linked_tasks'] as List<dynamic>).single as Map;
        expect(row['id'], 'task-001');
        expect(row['status'], 'open');
        expect(page, isNot(contains('timeSpent')));
        expect(
          loggedErrors.single.message,
          'failed to read project time spent',
        );
      },
    );

    test('bounds a shuffled directory and puts blockers first', () async {
      final tasks = [
        for (var i = 0; i < 300; i++)
          taskEntity(id: 'task-$i', title: '🐧' * 110),
        taskEntity(
          id: 'blocker',
          status: TaskStatus.blocked(
            id: 'blocked',
            createdAt: DateTime(2024),
            utcOffset: 0,
            reason: 'Missing ice',
          ),
        ),
      ];
      when(() => journalRepository.getLinkedEntities(linkedTo: 'project-001'))
          .thenAnswer((_) async => tasks);
      final directory = await builder.buildLinkedTasksContext(projectEntity());
      final page = directory.json;
      final decoded = jsonDecode(page) as Map<String, dynamic>;
      final rows = decoded['linked_tasks'] as List<dynamic>;
      expect(rows.length, inInclusiveRange(1, 30));
      expect((rows.first as Map<String, dynamic>)['id'], 'blocker');
      expect(utf8.encode(page).length, lessThanOrEqualTo(12000));
      expect(decoded['omitted'], tasks.length - rows.length);
      expect(decoded['total'], tasks.length);
      expect(decoded['shown'], rows.length);
      when(() => journalRepository.getLinkedEntities(linkedTo: 'project-001'))
          .thenAnswer((_) async => tasks.reversed.toList());
      expect(
        (await builder.buildLinkedTasksContext(projectEntity())).json,
        page,
      );
      when(() => journalRepository.getJournalEntityById('project-001'))
          .thenAnswer((_) async => projectEntity());
      final next = decoded['next'] as String;
      final second =
          jsonDecode(await directory.read(next)) as Map<String, dynamic>;
      expect(second['omitted'] as int, lessThan(decoded['omitted'] as int));
      expect(second['linked_tasks'].toString(), isNot(contains('blocker')));
      tasks.removeLast();
      expect(await directory.read(next), contains('unavailable'));
    });

    test('returns empty object when no tasks are linked', () async {
      when(
        () => journalRepository.getLinkedEntities(linkedTo: 'project-001'),
      ).thenAnswer((_) async => <JournalEntity>[]);

      final json = (await builder.buildLinkedTasksContext(projectEntity()))
          .json;

      expect(json, '{}');
    });

    void stubLinkedTask(Task task) {
      when(
        () => journalRepository.getLinkedEntities(linkedTo: 'project-001'),
      ).thenAnswer((_) async => [task]);
      when(
        () => agentRepository.getLinksToMultiple(
          any(),
          type: AgentLinkTypes.agentTask,
        ),
      ).thenAnswer(
        (_) async => {
          'task-001': [
            makeTestAgentTaskLink(fromId: 'agent-9'),
          ],
        },
      );
      when(() => journalRepository.getJournalEntityById('project-001'))
          .thenAnswer((_) async => projectEntity());
    }

    test('puts the earliest deadline first and undated tasks last in either input order', () async {
      Task due(String id, int day) {
        final task = taskEntity(id: id);
        return task.copyWith(
          data: task.data.copyWith(due: DateTime(2026, 12, day)),
        );
      }

      final tasks = [taskEntity(id: 'a'), due('b', 14), due('c', 13)];
      when(
        () => agentRepository.getLinksToMultiple(
          any(),
          type: AgentLinkTypes.agentTask,
        ),
      ).thenAnswer((_) async => {});
      for (final input in [tasks, tasks.reversed.toList()]) {
        when(() => journalRepository.getLinkedEntities(linkedTo: 'project-001'))
            .thenAnswer((_) async => input);
        final directory = await builder.buildLinkedTasksContext(
          projectEntity(),
        );
        final result = jsonDecode(directory.json) as Map<String, dynamic>;
        final rows = (result['linked_tasks'] as List<dynamic>)
            .cast<Map<String, dynamic>>();
        expect(rows.map((row) => row['id']), ['c', 'b', 'a']);
      }
    });

    test('a missing TLDR yields a bounded briefing only on request', () async {
      stubLinkedTask(taskEntity());
      final body = '${'x' * 1498}🐧private tail';
      when(
        () => agentRepository.getLatestReportsByAgentIds(
          any(),
          AgentReportScopes.current,
        ),
      ).thenAnswer(
        (_) async => {
          'agent-9': makeTestReport(
            agentId: 'agent-9',
            content: body,
            tldr: '  ',
          ),
        },
      );
      final directory = await builder.buildLinkedTasksContext(projectEntity());
      expect(directory.json, isNot(contains('xxx')));
      final answer = jsonDecode(await directory.read('task-001'));
      expect(answer, {'id': 'task-001', 'briefing': '${'x' * 1498}…'});
    });

    test(
      'a failed live membership check withholds details and logs the failure',
      () async {
        stubLinkedTask(taskEntity());
        when(
          () => agentRepository.getLatestReportsByAgentIds(
            any(),
            AgentReportScopes.current,
          ),
        ).thenAnswer(
          (_) async => {
            'agent-9': makeTestReport(agentId: 'agent-9', content: 'sensitive'),
          },
        );
        final directory = await builder.buildLinkedTasksContext(
          projectEntity(),
        );
        final failure = StateError('links unavailable');
        when(() => journalRepository.getLinkedEntities(linkedTo: 'project-001'))
            .thenThrow(failure);
        final result = await directory.read('task-001');
        expect(result, contains('unavailable'));
        expect(result, isNot(contains('sensitive')));
        expect(loggedErrors.single.error, same(failure));
        verify(
          () => agentRepository.getLatestReportsByAgentIds(
            any(),
            AgentReportScopes.current,
          ),
        ).called(1);
      },
    );

    test(
      'a failed report lookup preserves the task directory without a briefing',
      () async {
        stubLinkedTask(taskEntity());
        final failure = StateError('reports unavailable');
        when(
          () => agentRepository.getLatestReportsByAgentIds(
            any(),
            AgentReportScopes.current,
          ),
        ).thenThrow(failure);
        final directory = await builder.buildLinkedTasksContext(
          projectEntity(),
        );
        expect(loggedErrors.single.error, same(failure));
        expect(directory.json, contains('task-001'));
        expect(
          directory.json,
          isNot(contains('latestTaskAgentReportOneLiner')),
        );
        expect(await directory.read('task-001'), 'No task briefing available.');
      },
    );

    test('embeds latest task-agent report summary for linked task', () async {
      final task = taskEntity(
        status: TaskStatus.inProgress(
          id: 's',
          createdAt: DateTime(2024, 6, 15),
          utcOffset: 0,
        ),
      );
      stubLinkedTask(task);
      when(
        () => agentRepository.getLatestReportsByAgentIds(
          any(),
          AgentReportScopes.current,
        ),
      ).thenAnswer(
        (_) async => {
          'agent-9': makeTestReport(
            agentId: 'agent-9',
            content: 'Real report body.',
            oneLiner: 'Halfway there.',
            tldr: 'Login done.',
          ),
        },
      );

      final directory = await builder.buildLinkedTasksContext(projectEntity());
      final json = directory.json;
      expect(await directory.read('not-listed'), contains('unavailable'));
      expect(await directory.read('task-001'), contains('Login done.'));
      when(() => journalRepository.getLinkedEntities(linkedTo: 'project-001'))
          .thenAnswer((_) async => []);
      expect(await directory.read('task-001'), contains('unavailable'));
      final decoded = jsonDecode(json) as Map<String, dynamic>;
      final rows = decoded['linked_tasks'] as List<dynamic>;

      expect(rows, hasLength(1));
      final row = rows.first as Map<String, dynamic>;
      expect(row['id'], 'task-001');
      expect(row['status'], 'in_progress');
      expect(row.containsKey('taskAgentId'), isFalse);
      expect(row['latestTaskAgentReportOneLiner'], 'Halfway there.');
      expect(row.containsKey('latestTaskAgentReportTldr'), isFalse);
      expect(row.containsKey('latestTaskAgentReportCreatedAt'), isFalse);
    });

    test(
      'skips empty-bodied reports and leaves the task summary absent',
      () async {
        final task = taskEntity();
        stubLinkedTask(task);
        when(
          () => agentRepository.getLatestReportsByAgentIds(
            any(),
            AgentReportScopes.current,
          ),
        ).thenAnswer(
          (_) async => {
            'agent-9': makeTestReport(agentId: 'agent-9', content: '   '),
          },
        );

        final json = (await builder.buildLinkedTasksContext(projectEntity()))
            .json;
        final decoded = jsonDecode(json) as Map<String, dynamic>;
        final row =
            (decoded['linked_tasks'] as List<dynamic>).first
                as Map<String, dynamic>;

        expect(row.containsKey('latestTaskAgentReportOneLiner'), isFalse);
      },
    );

    test(
      'logs and returns empty object when linked-entity lookup throws',
      () async {
        when(
          () => journalRepository.getLinkedEntities(linkedTo: 'project-001'),
        ).thenThrow(Exception('db down'));

        final json = (await builder.buildLinkedTasksContext(projectEntity()))
            .json;

        expect(json, '{}');
        expect(
          loggedErrors.map((e) => e.message),
          contains('failed to build linked tasks context'),
        );
      },
    );
  });
}
