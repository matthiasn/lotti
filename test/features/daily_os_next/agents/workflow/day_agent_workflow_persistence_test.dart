import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/agents/model/agent_reply_surface.dart';
import 'package:lotti/features/agents/sync/agent_concurrent_resolver.dart';
import 'package:lotti/features/daily_os_next/agents/service/day_agent_chat_context_service.dart';

import 'day_agent_workflow_test_harness.dart';

void main() {
  configureDayAgentWorkflowTestSuite();

  // Owns wake-result persistence, scheduling cleanup, and failure accounting.
  group('DayAgentWorkflow', () {
    group('the day planning chat', () {
      late MockDayAgentChatContextService chatContextService;

      setUp(() {
        chatContextService = MockDayAgentChatContextService();
        when(
          () => chatContextService.load(
            agentId: agentId,
            planDate: any(named: 'planDate'),
            now: any(named: 'now'),
            pendingMessageIds: ['msg-1'],
            plan: any(named: 'plan'),
            openTasks: any(named: 'openTasks'),
            allowedCategoryIds: any(named: 'allowedCategoryIds'),
            availableMinutes: any(named: 'availableMinutes'),
          ),
        ).thenAnswer(
          (_) async => const DayChatContext(
            pendingMessages: ['Move lunch later'],
            dialogue: [],
            appointments: [],
            leftovers: [],
          ),
        );
        conversationRepository.toolCalls = [
          toolCall(
            id: 'reply-call',
            name: DayAgentToolNames.replyToUser,
            args: {
              'message': 'Lunch moves to 13:00.',
              'quick_replies': ['Keep it', 'Earlier'],
            },
          ),
        ];
      });

      test('a chat wake on a reasoning model gets the reasoning ceiling, '
          'since its reasoning counts against it', () async {
        when(
          () => aiConfigRepository.getConfigsByType(AiConfigType.model),
        ).thenAnswer(
          (_) async => [
            testAiModel(
              id: 'model-day',
              providerModelId: 'models/day',
              inferenceProviderId: 'provider-day',
            ).copyWith(isReasoningModel: true),
          ],
        );

        await execute(
          workflow(chatContextService: chatContextService),
          triggerTokens: {
            dayAgentChatMessageToken('msg-1'),
            dayAgentPlanningDayToken(dayId),
          },
        );

        final traced =
            conversationRepository.sendMessageCalls.first.inferenceRepo
                as DayAgentTracingInferenceRepository;
        final bounded = traced.delegate as DayAgentTimeoutInferenceRepository;
        final outputBudget =
            bounded.delegate as DayAgentOutputBudgetInferenceRepository;
        expect(outputBudget.wakeKind, DayAgentWakeKind.chat);
        expect(outputBudget.maxCompletionTokens, 32768);
      });

      test("a chat wake reads the user's words and writes the planner's "
          'answer as the reply the chat shows, under stable ids', () async {
        final result = await execute(
          workflow(chatContextService: chatContextService),
          triggerTokens: {
            dayAgentChatMessageToken('msg-1'),
            dayAgentPlanningDayToken(dayId),
          },
        );

        expect(result.success, isTrue);
        expect(
          sentPrompt().json(DayAgentPromptTags.dayChat),
          containsPair('pendingUserMessages', ['Move lunch later']),
        );
        final reply = upsertedEntities
            .whereType<AgentMessageEntity>()
            .singleWhere(
              (m) =>
                  m.kind == AgentMessageKind.action &&
                  m.metadata.toolName == AgentConversationToolNames.replyToUser,
            );
        expect(reply.id, dayChatReplyId(agentId, runKey, 'reply'));
        expect(reply.metadata.runKey, runKey);
        expect(reply.metadata.operationId, 'msg-1');
        final payload = upsertedEntities
            .whereType<AgentMessagePayloadEntity>()
            .singleWhere((p) => p.id == reply.contentEntryId);
        expect(payload.content['text'], 'Lunch moves to 13:00.');
        // Drawn on a surface of the reply's own id: the words, then the
        // replies offered to tap.
        final surface = AgentReplySurface.fromJson(payload.content['surface']);
        expect(surface?.surfaceId, reply.id);
        expect(
          surface?.message,
          AgentReplySurface.compose(
            surfaceId: reply.id,
            text: 'Lunch moves to 13:00.',
            quickReplies: const ['Keep it', 'Earlier'],
          ).message,
        );
        // The chat rules: a new task goes in a listed category, and a
        // request that works against the day is made, then pushed back on.
        final systemPrompt = conversationRepository.lastSystemMessage!;
        expect(systemPrompt, contains('Day chat rules:'));
        expect(systemPrompt, contains('one `buffer` block titled for it'));
        expect(systemPrompt, contains('`missedTasks` are the open tasks'));
        expect(systemPrompt, contains('never bring a goal up unless they do'));
        expect(systemPrompt, contains('Without an estimate it\n    lasts 30'));
        expect(systemPrompt, contains('No other block moves or shrinks'));
        expect(systemPrompt, contains('do not mention the goal'));
        expect(systemPrompt, contains('`id` of one of `categories`'));
        expect(
          systemPrompt,
          contains('Push back when what they ask works against the day'),
        );
        expect(systemPrompt, contains('Say it once'));
        expect(systemPrompt, contains('as `quick_replies`'));
        expect(systemPrompt, contains('shows under your reply as a card'));
        expect(
          systemPrompt,
          contains('`categories` is\n    empty, propose no task'),
        );
        expect(systemPrompt, contains('never say it exists'));
        // A new task is proposed for the user to create, never made here.
        final offered = conversationRepository.sendMessageCalls.first.tools.map(
          (t) => t.function.name,
        );
        expect(offered, contains(DayAgentToolNames.proposeTask));
        // How the day went is kept as the day's note, and a plan whose day
        // has begun changes only by proposal: no sign-off, no Shutdown.
        expect(offered, contains(DayAgentToolNames.writeDaySummary));
        expect(
          systemPrompt,
          contains('When they tell you how the day went'),
        );
        expect(
          systemPrompt,
          contains("Once `planLive` is true — the plan's day has begun"),
        );
        expect(systemPrompt, isNot(contains('Looks good')));
        expect(systemPrompt, isNot(contains('Shutdown')));
        expect(
          systemPrompt,
          contains('even when that time of today is already past'),
        );
      });

      test('a chat wake that ends without a reply fails, so the chat '
          'offers Retry — after one forced request, and with what both '
          'requests cost saved', () async {
        conversationRepository
          ..toolCalls = []
          ..usageByInvocation = const [
            InferenceUsage(inputTokens: 10, outputTokens: 5),
            InferenceUsage(inputTokens: 3, outputTokens: 2),
          ];

        final result = await execute(
          workflow(chatContextService: chatContextService),
          triggerTokens: {
            dayAgentChatMessageToken('msg-1'),
            dayAgentPlanningDayToken(dayId),
          },
        );

        expect(result.success, isFalse);
        expect(result.error, contains('MissingChatReplyException'));
        expect(
          conversationRepository.sendMessageCalls.last.turnBudget,
          1,
        );
        final usage = upsertedEntities.whereType<WakeTokenUsageEntity>().single;
        expect(usage.inputTokens, 13);
        expect(usage.outputTokens, 7);
      });

      test(
        'a chat wake that stopped without a reply is asked once, with '
        'only reply_to_user offered and forced, and its answer lands',
        () async {
          conversationRepository.toolCallsByInvocation = [
            const [],
            [
              toolCall(
                id: 'forced-reply',
                name: DayAgentToolNames.replyToUser,
                args: {'message': 'Lunch moves to 13:00.'},
              ),
            ],
          ];

          final result = await execute(
            workflow(chatContextService: chatContextService),
            triggerTokens: {
              dayAgentChatMessageToken('msg-1'),
              dayAgentPlanningDayToken(dayId),
            },
          );

          expect(result.success, isTrue);
          final forced = conversationRepository.sendMessageCalls.last;
          expect(conversationRepository.sendMessageCalls, hasLength(2));
          expect(forced.toolChoice, isNotNull);
          expect(forced.tools.map((t) => t.function.name), [
            DayAgentToolNames.replyToUser,
          ]);
          final payload = upsertedEntities
              .whereType<AgentMessagePayloadEntity>()
              .singleWhere(
                (p) => p.id == dayChatReplyId(agentId, runKey, 'reply-payload'),
              );
          expect(payload.content['text'], 'Lunch moves to 13:00.');
        },
      );

      test("a chat wake hands the planner the user's open work, from the "
          'same corpus a capture wake reads', () async {
        final captureService = MockDayAgentCaptureService();
        const corpus = [
          {
            'taskId': 'task-1',
            'title': 'Write the report',
            'estimateMinutes': 45,
          },
        ];
        when(
          () => captureService.buildTaskCorpusSnapshot(
            allowedCategoryIds: any(named: 'allowedCategoryIds'),
            day: any(named: 'day'),
            dependencyResolver: any(named: 'dependencyResolver'),
          ),
        ).thenAnswer((_) async => corpus);

        await execute(
          workflow(
            chatContextService: chatContextService,
            captureService: captureService,
          ),
          triggerTokens: {
            dayAgentChatMessageToken('msg-1'),
            dayAgentPlanningDayToken(dayId),
          },
        );

        verify(
          () => chatContextService.load(
            agentId: agentId,
            planDate: any(named: 'planDate'),
            now: any(named: 'now'),
            pendingMessageIds: ['msg-1'],
            plan: any(named: 'plan'),
            openTasks: corpus,
            // The categories a new task may go in follow the agent's own.
            allowedCategoryIds: const <String>{},
            availableMinutes: any(named: 'availableMinutes'),
          ),
        ).called(1);
      });

      test('a wake that answers no chat turn writes no reply, and offers '
          'neither a reply nor a task proposal', () async {
        final result = await execute(
          workflow(chatContextService: chatContextService),
        );

        expect(result.success, isTrue);
        // Only a chat reply carries a proposal to the user.
        final offered = conversationRepository.sendMessageCalls.first.tools.map(
          (t) => t.function.name,
        );
        expect(offered, isNot(contains(DayAgentToolNames.proposeTask)));
        expect(offered, isNot(contains(DayAgentToolNames.replyToUser)));
        expect(
          upsertedEntities.whereType<AgentMessageEntity>().where(
            (m) =>
                m.metadata.toolName == AgentConversationToolNames.replyToUser,
          ),
          isEmpty,
        );
        verifyNever(
          () => chatContextService.load(
            agentId: any(named: 'agentId'),
            planDate: any(named: 'planDate'),
            now: any(named: 'now'),
            pendingMessageIds: any(named: 'pendingMessageIds'),
            plan: any(named: 'plan'),
            openTasks: any(named: 'openTasks'),
            allowedCategoryIds: any(named: 'allowedCategoryIds'),
            availableMinutes: any(named: 'availableMinutes'),
          ),
        );
      });
    });

    test('persists no observation entities when none were recorded', () async {
      // A wake where the model calls no record_observations leaves
      // strategy.extractObservations() empty; _persistObservations must then
      // write nothing while the wake still completes successfully.
      conversationRepository.finalResponse = 'Nothing notable this wake.';

      final result = await execute(workflow());

      expect(result.success, isTrue);
      final observationEntities = upsertedEntities
          .whereType<AgentMessageEntity>()
          .where((m) => m.kind == AgentMessageKind.observation);
      expect(observationEntities, isEmpty);
      // The wake still reached completion (the thought payload is persisted).
      expect(
        upsertedEntities.whereType<AgentMessagePayloadEntity>().map(
          (p) => p.content['text'],
        ),
        contains('Nothing notable this wake.'),
      );
    });

    test('persists no thought when the model returns no final text', () async {
      // The harness defaults finalResponse to null, so the conversation ends
      // with no assistant text. recordFinalResponse(null) leaves the strategy
      // finalResponse null and _persistThought writes nothing — yet the wake
      // still completes successfully.
      expect(conversationRepository.finalResponse, isNull);

      final result = await execute(workflow());

      expect(result.success, isTrue);
      final thoughtMessages = upsertedEntities
          .whereType<AgentMessageEntity>()
          .where((m) => m.kind == AgentMessageKind.thought);
      expect(thoughtMessages, isEmpty);
      // The wake still event-sources its completion.
      expect(
        upsertedEntities.whereType<AgentStateEntity>().last.lastWakeAt,
        now,
      );
    });

    test(
      'includes the newest 20 observations in chronological order',
      () async {
        final payloadsById = <String, AgentMessagePayloadEntity>{};
        final observations = <AgentMessageEntity>[
          for (var index = 0; index < 25; index++)
            AgentDomainEntity.agentMessage(
              id: 'observation-$index',
              agentId: agentId,
              threadId: 'observation-thread',
              kind: AgentMessageKind.observation,
              createdAt: now.subtract(Duration(minutes: 25 - index)),
              vectorClock: null,
              contentEntryId: 'payload-$index',
              metadata: AgentMessageMetadata(
                runKey: 'observation-run-$index',
              ),
            ) as AgentMessageEntity,
        ];
        for (var index = 0; index < observations.length; index++) {
          payloadsById['payload-$index'] =
              AgentDomainEntity.agentMessagePayload(
                id: 'payload-$index',
                agentId: agentId,
                createdAt: observations[index].createdAt,
                vectorClock: null,
                content: {'text': 'Observation $index'},
              ) as AgentMessagePayloadEntity;
        }
        when(
          () => repository.getMessagesByKind(
            agentId,
            AgentMessageKind.observation,
            limit: any(named: 'limit'),
          ),
        ).thenAnswer((_) async => observations);
        when(() => repository.getEntitiesByIds(any())).thenAnswer((
          invocation,
        ) async {
          final ids = invocation.positionalArguments.single as Iterable<String>;
          final payloads = <String, AgentDomainEntity>{};
          for (final id in ids) {
            final payload = payloadsById[id];
            if (payload != null) {
              payloads[id] = payload;
            }
          }
          return payloads;
        });

        final result = await execute(workflow());

        expect(result.success, isTrue);
        final recentObservations =
            sentPrompt().json('recent_observations')! as List<dynamic>;
        expect(recentObservations, hasLength(20));
        expect(recentObservations.first, {
          'createdAt': '2026-05-25T07:40:00.000',
          'text': 'Observation 5',
        });
        expect(recentObservations.last, {
          'createdAt': '2026-05-25T07:59:00.000',
          'text': 'Observation 24',
        });
        expect(
          recentObservations,
          isNot(contains(containsPair('text', 'Observation 4'))),
        );
      },
    );

    test('sorts observations with the same timestamp by stable id', () async {
      final createdAt = now.subtract(const Duration(minutes: 30));
      final payloadA = AgentDomainEntity.agentMessagePayload(
        id: 'payload-a',
        agentId: agentId,
        createdAt: createdAt,
        vectorClock: null,
        content: const {'text': 'A observation'},
      ) as AgentMessagePayloadEntity;
      final payloadB = AgentDomainEntity.agentMessagePayload(
        id: 'payload-b',
        agentId: agentId,
        createdAt: createdAt,
        vectorClock: null,
        content: const {'text': 'B observation'},
      ) as AgentMessagePayloadEntity;
      final observationB = AgentDomainEntity.agentMessage(
        id: 'observation-b',
        agentId: agentId,
        threadId: 'observation-thread',
        kind: AgentMessageKind.observation,
        createdAt: createdAt,
        vectorClock: null,
        contentEntryId: payloadB.id,
        metadata: const AgentMessageMetadata(runKey: 'old-run'),
      ) as AgentMessageEntity;
      final observationA = AgentDomainEntity.agentMessage(
        id: 'observation-a',
        agentId: agentId,
        threadId: 'observation-thread',
        kind: AgentMessageKind.observation,
        createdAt: createdAt,
        vectorClock: null,
        contentEntryId: payloadA.id,
        metadata: const AgentMessageMetadata(runKey: 'old-run'),
      ) as AgentMessageEntity;
      when(
        () => repository.getMessagesByKind(
          agentId,
          AgentMessageKind.observation,
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) async => [observationB, observationA]);
      when(
        () => repository.getEntitiesByIds({payloadA.id, payloadB.id}),
      ).thenAnswer((_) async => {payloadA.id: payloadA, payloadB.id: payloadB});

      final result = await execute(workflow());

      expect(result.success, isTrue);
      final recentObservations =
          sentPrompt().json('recent_observations')! as List<dynamic>;
      expect(
        recentObservations.map(
          (observation) => (observation as Map<String, dynamic>)['text'],
        ),
        ['A observation', 'B observation'],
      );
    });

    test('clears consumed scheduled wakes after a successful wake', () async {
      currentState = state(
        scheduledWakeAt: now.subtract(const Duration(minutes: 1)),
      );

      final result = await execute(workflow());

      expect(result.success, isTrue);
      final finalState = upsertedEntities.whereType<AgentStateEntity>().last;
      expect(finalState.lastWakeAt, now);
      expect(finalState.scheduledWakeAt, isNull);
    });

    test('preserves future scheduled wakes after a successful wake', () async {
      final futureWakeAt = now.add(const Duration(hours: 1));
      currentState = state(scheduledWakeAt: futureWakeAt);

      final result = await execute(workflow());

      expect(result.success, isTrue);
      final finalState = upsertedEntities.whereType<AgentStateEntity>().last;
      expect(finalState.scheduledWakeAt, futureWakeAt);
    });

    test('clears a scheduled wake landing exactly on now', () async {
      // The remaining-wake gate keeps a wake only when it is STRICTLY after
      // now (`isAfter`), so a wake whose time equals the wake instant is
      // treated as already due and cleared — the boundary between the
      // past-clears and future-preserves cases above.
      currentState = state(scheduledWakeAt: now);

      final result = await execute(workflow());

      expect(result.success, isTrue);
      final finalState = upsertedEntities.whereType<AgentStateEntity>().last;
      expect(finalState.scheduledWakeAt, isNull);
    });

    test('continues when user message persistence fails', () async {
      // Match on the entity being written (the `user`-kind message) rather
      // than a positional write count, so the test keeps targeting the
      // user-message write even if the wake gains an earlier write.
      var threwForUserMessage = false;
      when(() => syncService.upsertEntity(any())).thenAnswer((
        invocation,
      ) async {
        final entity =
            invocation.positionalArguments.single as AgentDomainEntity;
        if (entity is AgentMessageEntity &&
            entity.kind == AgentMessageKind.user) {
          threwForUserMessage = true;
          throw StateError('user message write failed');
        }
        upsertedEntities.add(entity);
        if (entity is AgentStateEntity) {
          currentState = entity;
        }
      });

      final result = await execute(workflow());

      expect(result.success, isTrue);
      // The failure was actually injected on the user-message write.
      expect(threwForUserMessage, isTrue);
      verify(
        () => domainLogger.error(
          any(),
          any(),
          message: 'failed to persist day-agent user message',
          stackTrace: any(named: 'stackTrace'),
          subDomain: any(named: 'subDomain'),
        ),
      ).called(1);
      expect(
        upsertedEntities.whereType<AgentStateEntity>().last.lastWakeAt,
        now,
      );
    });

    test('a failed token-usage write does not fail the wake', () async {
      // Usage rows are bookkeeping: losing one must not fail — and so re-run —
      // a wake whose plan work already happened.
      conversationRepository.usage = const InferenceUsage(
        inputTokens: 5,
        outputTokens: 2,
      );
      var threwForUsage = false;
      when(() => syncService.upsertEntity(any())).thenAnswer((
        invocation,
      ) async {
        final entity =
            invocation.positionalArguments.single as AgentDomainEntity;
        if (entity is WakeTokenUsageEntity) {
          threwForUsage = true;
          throw StateError('usage write failed');
        }
        upsertedEntities.add(entity);
        if (entity is AgentStateEntity) {
          currentState = entity;
        }
      });

      final result = await execute(workflow());

      expect(result.success, isTrue);
      expect(threwForUsage, isTrue);
      verify(
        () => domainLogger.error(
          any(),
          any(),
          message: 'failed to persist wake token usage',
          stackTrace: any(named: 'stackTrace'),
          subDomain: any(named: 'subDomain'),
        ),
      ).called(1);
      expect(
        upsertedEntities.whereType<AgentStateEntity>().last.lastWakeAt,
        now,
      );
    });

    for (final scenario in const [
      ToolValidationScenario(
        name: 'rejects missing at',
        args: {'reason': 'Missing time.'},
        expectedResponse: 'ISO-8601 date-time string',
      ),
      ToolValidationScenario(
        name: 'rejects unparsable at',
        args: {'at': 'not-a-date', 'reason': 'Bad parse.'},
        expectedResponse: 'parseable as an ISO-8601',
      ),
      ToolValidationScenario(
        name: 'rejects empty reason',
        args: {'at': '2026-05-25T08:30:00', 'reason': '   '},
        expectedResponse: 'reason',
      ),
      ToolValidationScenario(
        name: 'rejects short lead time',
        args: {'at': '2026-05-25T08:14:59', 'reason': 'Too soon.'},
        expectedResponse: 'at least 15 minutes',
      ),
    ]) {
      test(scenario.name, () async {
        conversationRepository.toolCalls = [
          toolCall(name: DayAgentToolNames.setNextWake, args: scenario.args),
        ];

        final result = await execute(workflow());

        expect(result.success, isTrue);
        expect(
          conversationRepository.toolResponses.single,
          contains(scenario.expectedResponse),
        );
        // A rejected set_next_wake persists no scheduled-wake record.
        expect(upsertedEntities.whereType<ScheduledWakeEntity>(), isEmpty);
      });
    }

    test('rejects scheduled wakes after the daily cap is reached', () async {
      // Cap key is now (dayId, date)-scoped (ADR 0022 Decision 12).
      currentState = state(
        toolCounterByKey: {'day_agent_set_next_wake:$dayId:2026-05-25': 4},
      );
      conversationRepository.toolCalls = [
        toolCall(
          name: DayAgentToolNames.setNextWake,
          args: const {'at': '2026-05-25T08:30:00', 'reason': 'Past the cap.'},
        ),
      ];

      final result = await execute(workflow());

      expect(result.success, isTrue);
      expect(
        conversationRepository.toolResponses.single,
        contains('daily scheduled-wake cap reached'),
      );
      // The cap blocks both the record and any state mutation for the wake.
      expect(upsertedEntities.whereType<ScheduledWakeEntity>(), isEmpty);
    });

    test('refuses to re-arm a wake for a finished day', () async {
      // Currency guard (token-burn fix), defence-in-depth behind the
      // pre-inference gate. A chat turn bypasses that gate (the user asked),
      // so if it ran on a stale day and the model tried to schedule the next
      // wake, set_next_wake must still refuse — otherwise the finished-day
      // record would resurrect itself and re-enter the burn loop.
      const staleDay = 'dayplan-2026-05-10';
      final chat = echoPlanChat();
      conversationRepository.toolCalls = [
        toolCall(
          name: DayAgentToolNames.setNextWake,
          args: const {
            'at': '2026-05-26T08:30:00',
            'reason': 'Re-arm the finished day.',
          },
        ),
        ...conversationRepository.toolCalls,
      ];

      final result = await execute(
        workflow(chatContextService: chat),
        triggerTokens: {
          dayAgentPlanningDayToken(staleDay),
          dayAgentChatMessageToken('msg-1'),
        },
      );

      expect(result.success, isTrue, reason: result.error);
      expect(
        conversationRepository.toolResponses.first,
        contains('that day is already finished'),
      );
      // No record was armed — the loop cannot restart.
      expect(upsertedEntities.whereType<ScheduledWakeEntity>(), isEmpty);
    });

    // ADR 0069: a local write is resolved against the persisted row (ADR
    // 0068). Built from a null clock, a pre-warm moved EARLIER was
    // concurrent with the prior one, and the scheduled-wake resolver keeps
    // the later deadline — the reschedule was resolved straight back.
    test('moving a pending pre-warm earlier replaces it, as the persisted '
        'row resolves it', () async {
      final recordId = scheduledWakeRecordId(
        agentId,
        workspaceKey: dayAgentWorkspaceKey(dayId),
      );
      final prior = AgentDomainEntity.scheduledWake(
        id: recordId,
        agentId: agentId,
        scheduledAt: DateTime(2026, 5, 25, 14),
        status: ScheduledWakeStatus.pending,
        reason: WakeReason.scheduled.name,
        updatedAt: DateTime(2026, 5, 25, 7),
        vectorClock: const VectorClock({'host-a': 3}),
        triggerTokens: [dayAgentPlanningDayToken(dayId)],
        workspaceKey: dayAgentWorkspaceKey(dayId),
      ) as ScheduledWakeEntity;
      when(() => repository.getEntity(recordId)).thenAnswer((_) async => prior);
      conversationRepository.toolCalls = [
        toolCall(
          name: DayAgentToolNames.setNextWake,
          args: const {'at': '2026-05-25T09:00:00', 'reason': 'Sooner.'},
        ),
      ];

      final result = await execute(workflow());

      expect(result.success, isTrue);
      final written = upsertedEntities.whereType<ScheduledWakeEntity>().single;
      expect(written.vectorClock, prior.vectorClock);
      final persisted = resolveLocalAgentWrite(
        persisted: prior,
        write: written,
      ) as ScheduledWakeEntity;
      expect(persisted.scheduledAt, DateTime(2026, 5, 25, 9));
    });

    test(
      'returns a tool error when state disappears during scheduling',
      () async {
        var stateReadCount = 0;
        when(() => repository.getAgentState(agentId)).thenAnswer((_) async {
          stateReadCount++;
          if (stateReadCount == 2) return null;
          return currentState;
        });
        conversationRepository.toolCalls = [
          toolCall(
            name: DayAgentToolNames.setNextWake,
            args: const {'at': '2026-05-25T08:30:00', 'reason': 'State race.'},
          ),
        ];

        final result = await execute(workflow());

        expect(result.success, isTrue);
        expect(
          conversationRepository.toolResponses.single,
          contains('agent state not found'),
        );
        expect(
          upsertedEntities.whereType<AgentStateEntity>().any(
            (state) => state.scheduledWakeAt != null,
          ),
          isFalse,
        );
      },
    );

    test('bumps failure count when conversation execution throws', () async {
      currentState = state(
        consecutiveFailureCount: 2,
        scheduledWakeAt: now.subtract(const Duration(minutes: 1)),
      );
      conversationRepository.errorToThrow = Exception('model failed');

      final result = await execute(workflow());

      expect(result.success, isFalse);
      expect(result.error, 'Day agent workflow failed (_Exception)');
      final failureState = upsertedEntities.whereType<AgentStateEntity>().last;
      expect(failureState.consecutiveFailureCount, 3);
      expect(failureState.scheduledWakeAt, isNull);
      expect(conversationRepository.deletedConversationCount, 1);
      verify(
        () => domainLogger.error(
          any(),
          any(),
          message: 'day-agent wake failed',
          stackTrace: any(named: 'stackTrace'),
          subDomain: any(named: 'subDomain'),
        ),
      ).called(1);
    });

    test('logs when failure-count persistence also fails', () async {
      currentState = state(consecutiveFailureCount: 2);
      conversationRepository.errorToThrow = Exception('model failed');
      when(() => syncService.upsertEntity(any())).thenAnswer((
        invocation,
      ) async {
        final entity =
            invocation.positionalArguments.single as AgentDomainEntity;
        if (entity is AgentStateEntity) {
          throw StateError('state update failed');
        }
        upsertedEntities.add(entity);
      });

      final result = await execute(workflow());

      expect(result.success, isFalse);
      expect(result.error, 'Day agent workflow failed (_Exception)');
      verify(
        () => domainLogger.error(
          any(),
          any(),
          message: 'day-agent wake failed',
          stackTrace: any(named: 'stackTrace'),
          subDomain: any(named: 'subDomain'),
        ),
      ).called(1);
      verify(
        () => domainLogger.error(
          any(),
          any(),
          message: 'failed to update day-agent failure count',
          stackTrace: any(named: 'stackTrace'),
          subDomain: any(named: 'subDomain'),
        ),
      ).called(1);
    });

    test('rejects an unparsable day id from the wake token', () async {
      // A planning_day token whose id is not a parseable dayplan must be
      // rejected before any conversation starts.
      final result = await execute(
        workflow(),
        triggerTokens: {dayAgentPlanningDayToken('not-a-day-plan')},
      );

      expect(result.success, isFalse);
      expect(result.error, contains('Invalid active day ID'));
      expect(conversationRepository.createdConversationCount, 0);
    });
  });
}
