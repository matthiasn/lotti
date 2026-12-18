import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_config.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/ai/repository/cloud_inference_wrapper.dart';
import 'package:lotti/features/daily_os_next/agents/tools/day_agent_tool_names.dart';

import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/ai_config_factories.dart';
import '../../../ai/benchmark/request_prefix.dart';
import '../../../ai_consumption/test_utils.dart';
import '../../integration/scripted_conversation_repository.dart';
import 'eval_journal_fixture.dart';
import 'eval_runner.dart';
import 'eval_scenario.dart';
import 'eval_test_setup.dart';

/// The planning-chat eval's read-back helpers: the prompt recorder, the
/// usage roles, the tool-call log and the per-cell journal.
void main() {
  setUpAll(registerAllFallbackValues);

  // Fixed date so plan dates and the anchored clock are deterministic.
  final today = DateTime(2030, 1, 15);

  // Two cells' corpora: the second shares no task with the first.
  const scenario = EvalScenario(
    id: 'journal',
    intent: 'Seeds an overdue and an in-progress task.',
    tasks: [
      EvalTaskSpec(
        id: 'task-overdue-invoice',
        title: 'Send the overdue client invoice',
        dueOffsetDays: -1,
      ),
      EvalTaskSpec(
        id: 'task-inprogress-review',
        title: 'Review the release',
        status: EvalTaskStatus.inProgress,
      ),
    ],
  );
  const other = EvalScenario(
    id: 'journal-other',
    intent: 'A different cell.',
    tasks: [EvalTaskSpec(id: 'task-long-migration', title: 'Long migration')],
  );

  late AiInteractionCaptureTestBench attribution;

  setUp(() async {
    attribution = AiInteractionCaptureTestBench.create();
    await setUpEvalGetIt(attribution);
  });

  tearDown(tearDownTestGetIt);
  group('EvalPromptRecorder', () {
    final inferenceRepo = CloudInferenceWrapper(
      cloudRepository: MockCloudInferenceRepository(),
    );

    test('keeps one transcript per conversation', () async {
      final inner = ScriptedConversationRepository();
      final recorder = EvalPromptRecorder(inner);
      final first = recorder.createConversation(systemMessage: 'system A');
      await recorder.sendMessage(
        conversationId: first,
        message: 'user A1',
        model: 'm',
        provider: testInferenceProvider(id: 'p', apiKey: 'k'),
        inferenceRepo: inferenceRepo,
        consumptionWakeRunKey: 'run-a',
      );
      final second = recorder.createConversation(systemMessage: 'system B');
      await recorder.sendMessage(
        conversationId: second,
        message: 'user B1',
        model: 'm',
        provider: testInferenceProvider(id: 'p', apiKey: 'k'),
        inferenceRepo: inferenceRepo,
        consumptionWakeRunKey: 'run-b',
      );

      expect(recorder.wakes.map((w) => w.systemPrompt), [
        'system A',
        'system B',
      ]);
      expect(recorder.wakes.map((w) => w.userMessages), [
        ['user A1'],
        ['user B1'],
      ]);
      expect(recorder.wakes.map((w) => w.wakeRunKeys), [
        ['run-a'],
        ['run-b'],
      ]);
      expect(
        recorder.wakes.every((w) => !w.forcedRetry),
        isTrue,
        reason:
            'Two conversations with one message each is the durable job '
            'retrying, not the model being forced to call the tool.',
      );
    });

    test('a second message in one conversation is a forced retry', () async {
      final inner = ScriptedConversationRepository();
      final recorder = EvalPromptRecorder(inner);
      final id = recorder.createConversation(systemMessage: 'system');
      for (final message in ['first ask', 'forced follow-up']) {
        await recorder.sendMessage(
          conversationId: id,
          message: message,
          model: 'm',
          provider: testInferenceProvider(id: 'p', apiKey: 'k'),
          inferenceRepo: inferenceRepo,
        );
      }

      final sends = recorder.wakes.single.submissions;
      expect(sends, hasLength(2));
      final pair = sends.last.snapshot.compare(
        sends.first.snapshot,
        RequestPhase.retry,
      );
      expect(pair.firstChanged, RequestSection.messages);
      expect(pair.bytes, greaterThan(pair.previousBytes!));
      final system = pair.sections[RequestSection.system]!;
      expect(system.sharedBytes, system.bytes);
      expect(recorder.wakes.single.forcedRetry, isTrue);
      expect(recorder.wakes.single.userMessages, [
        'first ask',
        'forced follow-up',
      ]);
    });
  });

  group('evalToolCallsFrom', () {
    AgentMessagePayloadEntity payload(
      String id,
      Map<String, dynamic> content,
    ) => AgentDomainEntity.agentMessagePayload(
      id: id,
      agentId: 'agent-1',
      createdAt: today,
      vectorClock: null,
      content: content,
    ) as AgentMessagePayloadEntity;

    AgentMessageEntity message({
      required String id,
      required AgentMessageKind kind,
      String? toolName,
      String? errorMessage,
      String? contentEntryId,
    }) => AgentDomainEntity.agentMessage(
      id: id,
      agentId: 'agent-1',
      threadId: 'thread-1',
      kind: kind,
      createdAt: today,
      vectorClock: null,
      contentEntryId: contentEntryId,
      metadata: AgentMessageMetadata(
        runKey: 'run-1',
        toolName: toolName,
        errorMessage: errorMessage,
      ),
    ) as AgentMessageEntity;

    test('pairs each action with its result and keeps the arguments', () {
      final calls = evalToolCallsFrom([
        payload('payload-1', {'dayId': 'dayplan-2030-01-16'}),
        message(
          id: 'msg-1',
          kind: AgentMessageKind.action,
          toolName: DayAgentToolNames.draftDayPlan,
          contentEntryId: 'payload-1',
        ),
        message(
          id: 'msg-2',
          kind: AgentMessageKind.toolResult,
          toolName: DayAgentToolNames.draftDayPlan,
          errorMessage: 'blocks must stay within the day',
        ),
      ]);

      expect(calls, hasLength(1));
      expect(calls.single.accepted, isFalse);
      expect(calls.single.rejectionMessage, 'blocks must stay within the day');
      expect(calls.single.arguments['dayId'], 'dayplan-2030-01-16');
    });

    test('ignores messages that are not tool traffic', () {
      final calls = evalToolCallsFrom([
        message(id: 'msg-1', kind: AgentMessageKind.thought),
        message(id: 'msg-2', kind: AgentMessageKind.user),
        message(id: 'msg-3', kind: AgentMessageKind.observation),
        message(id: 'msg-4', kind: AgentMessageKind.summary),
        message(id: 'msg-5', kind: AgentMessageKind.system),
      ]);

      expect(calls, isEmpty);
    });

    test(
      'does not attach the previous call arguments to an unpaired result',
      () {
        // A tool call whose arguments fail to parse records a result with no
        // action at all. Pairing blindly would credit it with the last call's
        // arguments and make the log lie about what was sent.
        final calls = evalToolCallsFrom([
          payload('payload-1', {'dayId': 'dayplan-2030-01-16'}),
          message(
            id: 'msg-1',
            kind: AgentMessageKind.action,
            toolName: DayAgentToolNames.draftDayPlan,
            contentEntryId: 'payload-1',
          ),
          message(
            id: 'msg-2',
            kind: AgentMessageKind.toolResult,
            toolName: DayAgentToolNames.draftDayPlan,
          ),
          message(
            id: 'msg-3',
            kind: AgentMessageKind.toolResult,
            toolName: DayAgentToolNames.recordObservations,
            errorMessage: 'Error: invalid arguments format',
          ),
        ]);

        expect(calls, hasLength(2));
        expect(calls.first.arguments, isNotEmpty);
        expect(calls.last.arguments, isEmpty);
        expect(calls.last.accepted, isFalse);
      },
    );

    test('reports an action that never got a result as unaccepted', () {
      final calls = evalToolCallsFrom([
        payload('payload-1', {'dayId': 'dayplan-2030-01-16'}),
        message(
          id: 'msg-1',
          kind: AgentMessageKind.action,
          toolName: DayAgentToolNames.draftDayPlan,
          contentEntryId: 'payload-1',
        ),
      ]);

      expect(calls, hasLength(1));
      expect(calls.single.accepted, isFalse);
      expect(calls.single.rejectionMessage, 'no tool result was recorded');
      expect(calls.single.arguments['dayId'], 'dayplan-2030-01-16');
    });

    test('flushes an orphaned action when the next result is another tool', () {
      final calls = evalToolCallsFrom([
        payload('payload-1', {'dayId': 'dayplan-2030-01-16'}),
        message(
          id: 'msg-1',
          kind: AgentMessageKind.action,
          toolName: DayAgentToolNames.draftDayPlan,
          contentEntryId: 'payload-1',
        ),
        message(
          id: 'msg-2',
          kind: AgentMessageKind.action,
          toolName: DayAgentToolNames.raiseDayStatus,
        ),
        message(
          id: 'msg-3',
          kind: AgentMessageKind.toolResult,
          toolName: DayAgentToolNames.raiseDayStatus,
        ),
      ]);

      expect(calls.map((c) => c.name), [
        DayAgentToolNames.draftDayPlan,
        DayAgentToolNames.raiseDayStatus,
      ]);
      expect(calls.first.accepted, isFalse);
      expect(calls.last.accepted, isTrue);
    });
  });

  group('the eval journal', () {
    test('a task created mid-run becomes findable, as it is in the app', () {
      // DayAgentPlanWriter resolves allowed task references through
      // journalEntityMapForIds, so a created task that is not stored makes the
      // pipeline reject a placement the app would accept — handing the model
      // an id and then denying it exists.
      final journalDb = MockJournalDb();
      seedScenarioCorpus(
        journalDb: journalDb,
        scenario: scenario,
        planDate: today,
      );

      expect(currentEvalJournal.byId('task-overdue-invoice'), isNotNull);
      expect(currentEvalJournal.byId('task-made-later'), isNull);

      currentEvalJournal.add(
        Task(
          meta: Metadata(
            id: 'task-made-later',
            createdAt: today,
            updatedAt: today,
            dateFrom: today,
            dateTo: today,
          ),
          data: TaskData(
            status: TaskStatus.open(id: 's', createdAt: today, utcOffset: 0),
            dateFrom: today,
            dateTo: today,
            statusHistory: const [],
            title: 'Made later',
          ),
          entryText: const EntryText(plainText: 'Made later'),
        ),
      );

      final resolved = currentEvalJournal.mapForIds([
        'task-overdue-invoice',
        'task-made-later',
        'task-never-existed',
      ]);

      expect(resolved.keys, ['task-overdue-invoice', 'task-made-later']);
      expect(resolved['task-made-later']?.id, 'task-made-later');
      expect(
        (resolved['task-overdue-invoice']! as Task).data.title,
        'Send the overdue client invoice',
      );
      expect(
        resolved.containsKey('task-never-existed'),
        isFalse,
        reason:
            'an id with nothing behind it must be absent — DayAgentPlanWriter '
            'reads presence in this map as permission to schedule the task',
      );
    });

    test(
      'an update mutates the store instead of only reporting success',
      () async {
        // apply_triage updates a task through this. A stub that answers true
        // without changing anything leaves the model reading stale state after
        // its own write — the harness agreeing out loud and doing nothing.
        final journalDb = MockJournalDb();
        final journalRepository = MockJournalRepository();
        seedScenarioCorpus(
          journalDb: journalDb,
          scenario: scenario,
          planDate: today,
          journalRepository: journalRepository,
        );

        final updated = await journalRepository.updateTask(
          'task-overdue-invoice',
          (stored) => stored.copyWith(title: 'Renamed by triage'),
        );

        expect(updated?.data.title, 'Renamed by triage');
        expect(currentEvalJournal.byId('task-overdue-invoice'), updated);
        expect(
          await journalRepository.updateTask('task-never-existed', (s) => s),
          isNull,
          reason: 'a write to a task the corpus lacks must fail, not succeed',
        );
      },
    );

    test('corpus reads reflect a task the run updated', () {
      // A model that runs apply_triage and then rechecks pending work must see
      // what it just changed. Rebuilding the lists from the scenario would
      // show a task it marked in-progress as untouched, and every later
      // decision would rest on state the tool said it had changed.
      final journalDb = MockJournalDb();
      seedScenarioCorpus(
        journalDb: journalDb,
        scenario: scenario,
        planDate: today,
      );

      expect(
        journalDb.getInProgressTasks(),
        completion(hasLength(1)),
        reason: 'the fixture seeds exactly one in-progress task',
      );

      final invoice = currentEvalJournal.byId('task-overdue-invoice')! as Task;
      currentEvalJournal.add(
        invoice.copyWith(
          data: invoice.data.copyWith(
            status: TaskStatus.inProgress(
              id: 'moved',
              createdAt: today,
              utcOffset: 0,
            ),
          ),
        ),
      );

      expect(journalDb.getInProgressTasks(), completion(hasLength(2)));
    });

    test('seeding a cell forgets the previous cell tasks', () {
      final journalDb = MockJournalDb();
      seedScenarioCorpus(
        journalDb: journalDb,
        scenario: scenario,
        planDate: today,
      );
      seedScenarioCorpus(
        journalDb: journalDb,
        scenario: other,
        planDate: today,
      );

      expect(
        currentEvalJournal.byId('task-overdue-invoice'),
        isNull,
        reason: 'a cell must not see the previous cell task corpus',
      );
      expect(currentEvalJournal.byId('task-long-migration'), isNotNull);
    });
  });
}
