import 'day_agent_workflow_test_harness.dart';

/// A plan service whose day has no draft or change waiting for the user.
MockDayAgentPlanService planServiceNothingWaiting() {
  final service = MockDayAgentPlanService();
  when(
    () => service.pendingPlanDiffsForDay(
      agentId: any(named: 'agentId'),
      dayId: any(named: 'dayId'),
    ),
  ).thenAnswer((_) async => const []);
  return service;
}

void main() {
  configureDayAgentWorkflowTestSuite();

  // Owns capture, drafting context, prompt ordering, and planning-window behavior.
  group('DayAgentWorkflow', () {
    test(
      'records observations, schedules wake, and persists wake output',
      () async {
        final observationPayload = makeTestMessagePayload(
          id: 'payload-old-observation',
          agentId: agentId,
          createdAt: now.subtract(const Duration(hours: 2)),
          content: const {'text': 'Earlier wake was too late.'},
        );
        final observationMessage = makeTestMessage(
          id: 'old-observation',
          agentId: agentId,
          threadId: 'old-thread',
          kind: AgentMessageKind.observation,
          createdAt: now.subtract(const Duration(hours: 2)),
          contentEntryId: observationPayload.id,
          metadata: const AgentMessageMetadata(runKey: 'old-run'),
        );
        currentState = state(
          toolCounterByKey: const {
            'day_agent_set_next_wake:2026-05-24': 4,
            'unrelated_tool:host-a': 9,
          },
        );
        conversationRepository
          ..toolCalls = [
            toolCall(
              name: DayAgentToolNames.recordObservations,
              args: {
                'observations': [
                  {
                    'text': 'Morning planning wake was useful.',
                    'priority': 'notable',
                    'category': 'operational',
                  },
                ],
              },
            ),
            toolCall(
              id: 'call-set-wake',
              name: DayAgentToolNames.setNextWake,
              args: {
                'at': '2026-05-25T08:30:00',
                'reason': 'Check whether capture has started.',
              },
            ),
          ]
          ..finalResponse = 'Captured the morning planning state.'
          ..usage = const InferenceUsage(inputTokens: 11, outputTokens: 7);
        when(
          () => repository.getMessagesByKind(
            agentId,
            AgentMessageKind.observation,
            limit: any(named: 'limit'),
          ),
        ).thenAnswer((_) async => [observationMessage]);
        when(
          () => repository.getEntitiesByIds({observationPayload.id}),
        ).thenAnswer((_) async => {observationPayload.id: observationPayload});

        final result = await execute(workflow());

        expect(result.success, isTrue);
        expect(conversationRepository.deletedConversationCount, 1);
        expect(
          conversationRepository.lastTools.map((tool) => tool.function.name),
          containsAll([
            DayAgentToolNames.recordObservations,
            DayAgentToolNames.setNextWake,
          ]),
        );
        expect(
          conversationRepository.lastSystemMessage,
          contains('General day-agent directive.'),
        );
        expect(
          conversationRepository.lastSystemMessage,
          contains('Report day-agent directive.'),
        );
        expect(
          conversationRepository.lastSystemMessage,
          contains('current_local_time'),
        );

        final userPayload = sentPrompt();
        expect(userPayload.section('day_id'), dayId);
        expect(userPayload.section('plan_date'), '2026-05-25T00:00:00.000');
        expect(
          userPayload.section('current_local_time'),
          '2026-05-25T08:00:00.000',
        );
        // Volatile wall-clock must be the trailing section so the rest of the
        // payload stays a stable prefix across wakes (prefix/KV-cache reuse).
        expect(userPayload.tagsInOrder.last, 'current_local_time');
        expect(userPayload.json('trigger_tokens'), [
          dayAgentPlanningDayToken(dayId),
        ]);
        expect(userPayload.json('recent_observations'), [
          {
            'createdAt': '2026-05-25T06:00:00.000',
            'text': 'Earlier wake was too late.',
          },
        ]);

        // set_next_wake persists a day-scoped ScheduledWakeEntity record
        // (ADR 0022 Decision 12) rather than the clobberable state slot.
        final scheduledRecord = upsertedEntities
            .whereType<ScheduledWakeEntity>()
            .single;
        expect(scheduledRecord.scheduledAt, DateTime(2026, 5, 25, 8, 30));
        expect(scheduledRecord.status, ScheduledWakeStatus.pending);
        expect(scheduledRecord.workspaceKey, dayAgentWorkspaceKey(dayId));
        expect(
          scheduledRecord.triggerTokens,
          contains(dayAgentPlanningDayToken(dayId)),
        );
        expect(
          scheduledRecord.id,
          scheduledWakeRecordId(
            agentId,
            workspaceKey: dayAgentWorkspaceKey(dayId),
          ),
        );
        // No state carries scheduledWakeAt anymore; the cap counter is
        // re-keyed by (dayId, date) and the stale prior-date entry is GC'd.
        final scheduledState = upsertedEntities
            .whereType<AgentStateEntity>()
            .firstWhere(
              (state) => state.toolCounterByKey.keys.any(
                (k) => k.startsWith('day_agent_set_next_wake:'),
              ),
            );
        expect(scheduledState.scheduledWakeAt, isNull);
        expect(scheduledState.toolCounterByKey, {
          'unrelated_tool:host-a': 9,
          'day_agent_set_next_wake:$dayId:2026-05-25': 1,
        });
        expect(scheduledState.processedCounterByHost, isEmpty);

        final finalState = upsertedEntities.whereType<AgentStateEntity>().last;
        expect(finalState.lastWakeAt, now);
        expect(finalState.consecutiveFailureCount, 0);
        expect(finalState.wakeCounter.value, 1);
        // The completed wake event-sources lastWakeAt (PR 4, B2).
        expect(capturedMilestones(syncService), [AgentMilestone.wakeCompleted]);

        final payloads = upsertedEntities
            .whereType<AgentMessagePayloadEntity>();
        expect(
          payloads.map((payload) => payload.content['text']),
          containsAll([
            contains('Morning planning wake was useful.'),
            'Captured the morning planning state.',
          ]),
        );
        expect(
          upsertedEntities.whereType<WakeTokenUsageEntity>().single.modelId,
          'models/day',
        );
        expect(changedTokens, [agentId, agentId, dayId]);
      },
    );

    test('set_next_wake normalizes a Z-suffixed time to naive-local so the due '
        'query orders it consistently against a local now', () async {
      currentState = state();
      conversationRepository
        ..toolCalls = [
          toolCall(
            id: 'call-set-wake-utc',
            name: DayAgentToolNames.setNextWake,
            args: {
              // A UTC-suffixed instant, two days out so it clears the minimum
              // lead time regardless of the test machine's timezone.
              'at': '2026-05-27T12:00:00Z',
              'reason': 'Pre-warm the next morning.',
            },
          ),
        ]
        ..finalResponse = 'Scheduled.'
        ..usage = const InferenceUsage(inputTokens: 5, outputTokens: 3);

      final result = await execute(workflow());

      expect(result.success, isTrue);
      final rec = upsertedEntities.whereType<ScheduledWakeEntity>().single;
      // Persisted naive-local (no `Z`), so getDueScheduledWakeRecords'
      // lexicographic compare against a naive-local `now` stays correct —
      // and identical across devices in different timezones.
      expect(rec.scheduledAt.isUtc, isFalse);
      expect(rec.scheduledAt, DateTime.parse('2026-05-27T12:00:00Z').toLocal());
    });

    test(
      'propagates the resolved model geminiThinkingMode to the wrapper',
      () async {
        when(
          () => aiConfigRepository.getConfigById('profile-day'),
        ).thenAnswer((_) async => testInferenceProfile(id: 'profile-day'));
        when(
          () => aiConfigRepository.getConfigsByType(AiConfigType.model),
        ).thenAnswer(
          (_) async => [
            testAiModel(
              id: 'gemini-flash',
              inferenceProviderId: 'provider-day',
            ),
          ],
        );
        conversationRepository.finalResponse = 'Day-agent wake completed.';

        final result = await execute(workflow());

        expect(result.success, isTrue);
        expect(
          conversationRepository.sendMessageCalls.single.model,
          'models/gemini-3-flash-preview',
        );
        final traced =
            conversationRepository.sendMessageCalls.single.inferenceRepo;
        expect(traced, isA<DayAgentTracingInferenceRepository>());
        final inferenceRepo =
            (traced as DayAgentTracingInferenceRepository).delegate;
        expect(inferenceRepo, isA<DayAgentTimeoutInferenceRepository>());
        final bounded = inferenceRepo as DayAgentTimeoutInferenceRepository;
        expect(bounded.wakeKind, DayAgentWakeKind.general);
        expect(bounded.timeout, const Duration(seconds: 60));
        expect(
          bounded.delegate,
          isA<DayAgentOutputBudgetInferenceRepository>(),
        );
        final outputBudget =
            bounded.delegate as DayAgentOutputBudgetInferenceRepository;
        expect(outputBudget.wakeKind, DayAgentWakeKind.general);
        expect(outputBudget.maxCompletionTokens, 4096);
        expect(outputBudget.delegate, isA<CloudInferenceWrapper>());
        final wrapper = outputBudget.delegate as CloudInferenceWrapper;
        // testAiModel defaults to AiConfigModel.geminiThinkingMode == low.
        expect(wrapper.geminiThinkingMode, GeminiThinkingMode.low);

        // No AiInteractionCapture is registered, so the consumption gate
        // stays closed and no owner ids are forwarded to sendMessage.
        final call = conversationRepository.sendMessageCalls.single;
        expect(call.consumptionAgentId, isNull);
        expect(call.consumptionWakeRunKey, isNull);
        expect(call.consumptionThreadId, isNull);
      },
    );

    test('passes consumption owner ids to sendMessage when an '
        'AiInteractionCapture is registered', () async {
      getIt.registerSingleton<AiInteractionCapture>(MockAiInteractionCapture());
      addTearDown(() {
        if (getIt.isRegistered<AiInteractionCapture>()) {
          getIt.unregister<AiInteractionCapture>();
        }
      });
      conversationRepository.finalResponse = 'Day-agent wake completed.';

      final result = await execute(workflow());

      expect(result.success, isTrue);
      // Day agents are day-level: only agent/run/thread ownership is
      // attributed (no per-task or per-category owner).
      final call = conversationRepository.sendMessageCalls.single;
      expect(call.consumptionAgentId, agentId);
      expect(call.consumptionWakeRunKey, runKey);
      expect(call.consumptionThreadId, threadId);
    });

    test('states a planning floor the model can build on for today', () async {
      final planService = planServiceNothingWaiting();
      stubPlanReads(planService);
      stubSuccessfulDraftToolCall(planService);

      final result = await withClock(
        // Mid-afternoon on the plan day, a few milliseconds past the minute —
        // the shape that had every sampled model start at 15:00 and be
        // rejected for it.
        Clock.fixed(DateTime(2026, 5, 25, 15, 0, 0, 5, 877)),
        () => workflow(planService: planService).execute(
          agentIdentity: identity(),
          runKey: runKey,
          triggerTokens: {dayAgentPlanningDayToken(dayId)},
          threadId: threadId,
        ),
      );

      expect(result.success, isTrue, reason: result.error);
      final window =
          sentPrompt().json('planning_window')! as Map<String, dynamic>;
      expect(window['earliestStart'], '2026-05-25T15:05:00.000');
      expect(window.containsKey('closed'), isFalse);
    });

    test(
      'captures the planning snapshot after pre-prompt context awaits',
      () async {
        final planService = planServiceNothingWaiting();
        final knowledgeService = MockDayAgentKnowledgeService();
        final weekContextService = MockDayAgentWeekContextService();
        var currentTime = DateTime(2026, 5, 25, 23, 50);
        when(
          () => knowledgeService.activeFor(dailyOsPlannerAgentId),
        ).thenAnswer((_) async {
          // Simulate a slow context read crossing midnight, closing the plan
          // day, before the prompt is rendered.
          currentTime = DateTime(2026, 5, 26, 0, 1);
          return [
            AgentDomainEntity.plannerKnowledge(
              id: 'knowledge-crossed-boundary',
              agentId: dailyOsPlannerAgentId,
              key: 'late-day-check',
              hook: 're-check late-day assumptions',
              statementText: 'Confirm this still applies before planning.',
              source: KnowledgeSource.userStated,
              status: KnowledgeStatus.confirmed,
              createdAt: DateTime(2026, 5, 20),
              updatedAt: DateTime(2026, 5, 20),
              reviewAfter: DateTime(2026, 5, 25, 23, 55),
              vectorClock: null,
            ) as PlannerKnowledgeEntity,
          ];
        });
        when(
          () => weekContextService.buildForDay(
            planDate: any(named: 'planDate'),
            now: any(named: 'now'),
          ),
        ).thenAnswer((_) async => null);
        stubSuccessfulDraftToolCall(planService);

        final result = await withClock(
          Clock(() => currentTime),
          () =>
              workflow(
                planService: planService,
                knowledgeService: knowledgeService,
                weekContextService: weekContextService,
              ).execute(
                agentIdentity: identity(),
                runKey: runKey,
                triggerTokens: {dayAgentPlanningDayToken(dayId)},
                threadId: threadId,
              ),
        );

        expect(result.success, isTrue, reason: result.error);
        final window =
            sentPrompt().json('planning_window')! as Map<String, dynamic>;
        expect(window, {'closed': true});
        expect(
          sentPrompt().section('current_local_time'),
          '2026-05-26T00:01:00.000',
        );
        expect(
          sentPrompt().section('knowledge_statements'),
          contains('please re-confirm'),
        );
        verify(
          () => weekContextService.buildForDay(
            planDate: DateTime(2026, 5, 25),
            now: currentTime,
          ),
        ).called(1);
        verify(
          () => planService.executeTool(
            agentId: agentId,
            threadId: threadId,
            runKey: runKey,
            toolName: DayAgentToolNames.draftDayPlan,
            args: any(named: 'args'),
            planningConfig: any(named: 'planningConfig'),
            planningSnapshotAt: currentTime,
            // The slow read returned no baseline.
            // ignore: avoid_redundant_argument_values
            planningBaselinePlan: null,
          ),
        ).called(1);
      },
    );

    test('rebuilds time-sensitive context when its own await crosses the '
        'planning boundary', () async {
      final planService = planServiceNothingWaiting();
      final weekContextService = MockDayAgentWeekContextService();
      var currentTime = DateTime(2026, 5, 25, 23, 50);
      var weekContextCalls = 0;
      stubPlanReads(planService);
      when(
        () => weekContextService.buildForDay(
          planDate: any(named: 'planDate'),
          now: any(named: 'now'),
        ),
      ).thenAnswer((_) async {
        weekContextCalls++;
        if (weekContextCalls == 1) {
          currentTime = DateTime(2026, 5, 26, 0, 1);
        }
        return null;
      });
      stubSuccessfulDraftToolCall(planService);

      final result = await withClock(
        Clock(() => currentTime),
        () =>
            workflow(
              planService: planService,
              weekContextService: weekContextService,
            ).execute(
              agentIdentity: identity(),
              runKey: runKey,
              triggerTokens: {dayAgentPlanningDayToken(dayId)},
              threadId: threadId,
            ),
      );

      expect(result.success, isTrue, reason: result.error);
      expect(sentPrompt().json('planning_window'), {'closed': true});
      expect(
        sentPrompt().section('current_local_time'),
        '2026-05-26T00:01:00.000',
      );
      final contextSnapshots = verify(
        () => weekContextService.buildForDay(
          planDate: DateTime(2026, 5, 25),
          now: captureAny(named: 'now'),
        ),
      ).captured.cast<DateTime>();
      expect(contextSnapshots, [
        DateTime(2026, 5, 25, 23, 50),
        DateTime(2026, 5, 26, 0, 1),
      ]);
      verify(
        () => planService.executeTool(
          agentId: agentId,
          threadId: threadId,
          runKey: runKey,
          toolName: DayAgentToolNames.draftDayPlan,
          args: any(named: 'args'),
          planningConfig: any(named: 'planningConfig'),
          planningSnapshotAt: currentTime,
          // ignore: avoid_redundant_argument_values
          planningBaselinePlan: null,
        ),
      ).called(1);
    });

    test('rebuilds and replaces the durable prompt when a pre-inference await '
        'crosses the planning boundary', () async {
      final planService = planServiceNothingWaiting();
      final weekContextService = MockDayAgentWeekContextService();
      var currentTime = DateTime(2026, 5, 25, 23, 50);
      stubPlanReads(planService);
      when(
        () => weekContextService.buildForDay(
          planDate: any(named: 'planDate'),
          now: any(named: 'now'),
        ),
      ).thenAnswer((_) async => null);
      when(
        () => repository.updateWakeRunTemplate(
          any(),
          any(),
          any(),
          resolvedModelId: any(named: 'resolvedModelId'),
          soulId: any(named: 'soulId'),
          soulVersionId: any(named: 'soulVersionId'),
        ),
      ).thenAnswer((_) async {
        currentTime = DateTime(2026, 5, 26, 0, 1);
      });
      stubSuccessfulDraftToolCall(planService);

      final result = await withClock(
        Clock(() => currentTime),
        () =>
            workflow(
              planService: planService,
              weekContextService: weekContextService,
            ).execute(
              agentIdentity: identity(),
              runKey: runKey,
              triggerTokens: {dayAgentPlanningDayToken(dayId)},
              threadId: threadId,
            ),
      );

      expect(result.success, isTrue, reason: result.error);
      expect(sentPrompt().json('planning_window'), {'closed': true});
      expect(
        sentPrompt().section('current_local_time'),
        '2026-05-26T00:01:00.000',
      );
      final contextSnapshots = verify(
        () => weekContextService.buildForDay(
          planDate: DateTime(2026, 5, 25),
          now: captureAny(named: 'now'),
        ),
      ).captured.cast<DateTime>();
      expect(contextSnapshots, [
        DateTime(2026, 5, 25, 23, 50),
        DateTime(2026, 5, 26, 0, 1),
      ]);
      final userMessages = upsertedEntities
          .whereType<AgentMessageEntity>()
          .where((entity) => entity.kind == AgentMessageKind.user)
          .toList();
      final userPayloads = upsertedEntities
          .whereType<AgentMessagePayloadEntity>()
          .where(
            (entity) =>
                entity.content.containsKey('text') ||
                entity.content.containsKey('promptRecordVersion'),
          )
          .toList();
      expect(userMessages, hasLength(2));
      expect(userMessages.map((entity) => entity.id).toSet(), hasLength(1));
      expect(userPayloads, hasLength(2));
      expect(userPayloads.map((entity) => entity.id).toSet(), hasLength(1));
      verify(
        () => planService.executeTool(
          agentId: agentId,
          threadId: threadId,
          runKey: runKey,
          toolName: DayAgentToolNames.draftDayPlan,
          args: any(named: 'args'),
          planningConfig: any(named: 'planningConfig'),
          planningSnapshotAt: currentTime,
          // ignore: avoid_redundant_argument_values
          planningBaselinePlan: null,
        ),
      ).called(1);
    });

    test('states the floor on a wake that builds no mode context', () async {
      // A scheduled planning_day wake builds neither drafting nor refine
      // context, yet draft_day_plan stays exposed and the writer still guards
      // it. Keying this on the mode sections left those wakes deriving the
      // threshold from the raw instant — the original bug.
      final result = await withClock(
        Clock.fixed(DateTime(2026, 5, 25, 15, 0, 0, 5, 877)),
        () => workflow().execute(
          agentIdentity: identity(),
          runKey: runKey,
          triggerTokens: {dayAgentPlanningDayToken(dayId)},
          threadId: threadId,
        ),
      );

      expect(result.success, isTrue, reason: result.error);
      final window =
          sentPrompt().json('planning_window')! as Map<String, dynamic>;
      expect(window['earliestStart'], '2026-05-25T15:05:00.000');
    });

    test('states the minutes the day actually has left', () async {
      final result = await withClock(
        Clock.fixed(DateTime(2026, 5, 25, 20)),
        () => workflow().execute(
          agentIdentity: identity(),
          runKey: runKey,
          triggerTokens: {dayAgentPlanningDayToken(dayId)},
          threadId: threadId,
        ),
      );

      expect(result.success, isTrue, reason: result.error);
      final window =
          sentPrompt().json('planning_window')! as Map<String, dynamic>;
      // 20:05 to midnight, not the 480 of capacity the planning defaults
      // carry. Deriving that gap is what models were getting wrong.
      expect(window['availableMinutes'], 235);
      expect(window['earliestStart'], '2026-05-25T20:05:00.000');
      // No working day ends at 17:00 any more.
      expect(window.containsKey('latestEnd'), isFalse);
      expect(
        conversationRepository.lastSystemMessage,
        isNot(contains('latestEnd')),
      );
      expect(
        conversationRepository.lastSystemMessage,
        contains('availableMinutes'),
      );
      expect(
        conversationRepository.lastSystemMessage,
        contains('unsized, not free'),
      );
    });

    test('a chat turn budgets against the plan it is editing', () async {
      // propose_plan_diff applies changes on top of an existing plan, so its
      // budget is what that plan has left. Advertising a fresh day here told
      // the model another 300 minutes would fit into a 360-minute plan that
      // already held 300.
      final planService = planServiceNothingWaiting();
      when(
        () => planService.draftPlanForDay(agentId: agentId, dayId: dayId),
      ).thenAnswer(
        (_) async => makeTestDayPlan(
          agentId: agentId,
          planDate: DateTime(2026, 5, 25),
          data: DayPlanData(
            planDate: DateTime(2026, 5, 25),
            status: const DayPlanStatus.draft(),
            plannedBlocks: [
              PlannedBlock(
                id: 'block-1',
                categoryId: 'work',
                startTime: DateTime(2026, 5, 25, 9),
                endTime: DateTime(2026, 5, 25, 11),
                title: 'Deep work',
                reason: 'morning',
              ),
            ],
          ),
          capacityMinutes: 360,
          scheduledMinutes: 120,
          createdAt: DateTime(2026, 5, 24, 20),
          updatedAt: DateTime(2026, 5, 24, 20),
        ),
      );

      final result = await withClock(
        Clock.fixed(DateTime(2026, 5, 24, 20)),
        () =>
            workflow(
              planService: planService,
              chatContextService: echoPlanChat(),
            ).execute(
              agentIdentity: identity(),
              runKey: runKey,
              triggerTokens: {
                dayAgentChatMessageToken('msg-1'),
                dayAgentPlanningDayToken(dayId),
              },
              threadId: threadId,
            ),
      );

      expect(result.success, isTrue, reason: result.error);
      final window =
          sentPrompt().json('planning_window')! as Map<String, dynamic>;
      // The two facts a diff needs, not a single "available" number: dropping
      // a 180-minute block to add another is net zero, and reading that
      // against the unused remainder alone would report a conflict that does
      // not exist.
      expect(window['capacityMinutes'], 360);
      expect(window['scheduledMinutes'], 120);
      // Drafted the evening before, so no clock floor applies and the full
      // working day is still ahead. The refine fields sit *beside* the
      // temporal ones rather than replacing them.
      expect(window.containsKey('earliestStart'), isFalse);
      expect(window['availableMinutes'], 480);
    });

    test(
      'a same-day chat turn keeps the clock bounds beside its capacity',
      () async {
        // proposePlanDiff enforces the same past-start guard as drafting, so
        // dropping the temporal fields let a 480-minute baseline advertise room
        // for a 240-minute addition at 15:00 with 115 working minutes left.
        final planService = planServiceNothingWaiting();
        when(
          () => planService.draftPlanForDay(agentId: agentId, dayId: dayId),
        ).thenAnswer(
          (_) async => makeTestDayPlan(
            agentId: agentId,
            planDate: DateTime(2026, 5, 25),
            data: DayPlanData(
              planDate: DateTime(2026, 5, 25),
              status: const DayPlanStatus.draft(),
              plannedBlocks: [
                PlannedBlock(
                  id: 'block-1',
                  categoryId: 'work',
                  startTime: DateTime(2026, 5, 25, 9),
                  endTime: DateTime(2026, 5, 25, 11),
                  title: 'Deep work',
                  reason: 'morning',
                ),
              ],
            ),
            // Matches the config default, and stated so the test reads as a
            // whole-day baseline rather than an accident.
            // ignore: avoid_redundant_argument_values
            capacityMinutes: 480,
            scheduledMinutes: 120,
            createdAt: DateTime(2026, 5, 25, 8),
            updatedAt: DateTime(2026, 5, 25, 8),
          ),
        );

        final result = await withClock(
          Clock.fixed(DateTime(2026, 5, 25, 20)),
          () =>
              workflow(
                planService: planService,
                chatContextService: echoPlanChat(),
              ).execute(
                agentIdentity: identity(),
                runKey: runKey,
                triggerTokens: {
                  dayAgentChatMessageToken('msg-1'),
                  dayAgentPlanningDayToken(dayId),
                },
                threadId: threadId,
              ),
        );

        expect(result.success, isTrue, reason: result.error);
        final window =
            sentPrompt().json('planning_window')! as Map<String, dynamic>;
        expect(window['capacityMinutes'], 480);
        expect(window['scheduledMinutes'], 120);
        expect(window['earliestStart'], '2026-05-25T20:05:00.000');
        expect(window['availableMinutes'], 235);
      },
    );

    test(
      'plan occupancy is recomputed from blocks, not the stored total',
      () async {
        // The denormalized `scheduledMinutes` can drift; the projection and the
        // agenda view both recompute for that reason. A stale zero would expose
        // the full capacity and let a diff double-book the day.
        final planService = planServiceNothingWaiting();
        when(
          () => planService.draftPlanForDay(agentId: agentId, dayId: dayId),
        ).thenAnswer(
          (_) async => makeTestDayPlan(
            agentId: agentId,
            planDate: DateTime(2026, 5, 25),
            data: DayPlanData(
              planDate: DateTime(2026, 5, 25),
              status: const DayPlanStatus.draft(),
              plannedBlocks: [
                PlannedBlock(
                  id: 'block-1',
                  categoryId: 'work',
                  startTime: DateTime(2026, 5, 25, 9),
                  endTime: DateTime(2026, 5, 25, 11),
                  title: 'Deep work',
                  reason: 'morning',
                ),
              ],
            ),
            capacityMinutes: 360,
            // The stale value is the subject of the test, not an oversight.
            // ignore: avoid_redundant_argument_values
            scheduledMinutes: 0,
            createdAt: DateTime(2026, 5, 24, 20),
            updatedAt: DateTime(2026, 5, 24, 20),
          ),
        );

        final result = await withClock(
          Clock.fixed(DateTime(2026, 5, 24, 20)),
          () =>
              workflow(
                planService: planService,
                chatContextService: echoPlanChat(),
              ).execute(
                agentIdentity: identity(),
                runKey: runKey,
                triggerTokens: {
                  dayAgentChatMessageToken('msg-1'),
                  dayAgentPlanningDayToken(dayId),
                },
                threadId: threadId,
              ),
        );

        expect(result.success, isTrue, reason: result.error);
        final window =
            sentPrompt().json('planning_window')! as Map<String, dynamic>;
        expect(window['scheduledMinutes'], 120);
      },
    );

    test(
      'the evening is open: 18:00 has time left, not a closed day',
      () async {
        final result = await withClock(
          Clock.fixed(DateTime(2026, 5, 25, 18)),
          () => workflow().execute(
            agentIdentity: identity(),
            runKey: runKey,
            triggerTokens: {dayAgentPlanningDayToken(dayId)},
            threadId: threadId,
          ),
        );

        expect(result.success, isTrue, reason: result.error);
        final window =
            sentPrompt().json('planning_window')! as Map<String, dynamic>;
        expect(window.containsKey('closed'), isFalse);
        expect(window['earliestStart'], '2026-05-25T18:05:00.000');
        expect(window['availableMinutes'], 355);
      },
    );

    test('the last minutes of today stay open, with no time ahead', () async {
      final result = await withClock(
        Clock.fixed(DateTime(2026, 5, 25, 23, 58)),
        () => workflow().execute(
          agentIdentity: identity(),
          runKey: runKey,
          triggerTokens: {dayAgentPlanningDayToken(dayId)},
          threadId: threadId,
        ),
      );

      expect(result.success, isTrue, reason: result.error);
      final window =
          sentPrompt().json('planning_window')! as Map<String, dynamic>;
      // Earlier hours of today can still be planned; nothing is ahead.
      expect(window, {'availableMinutes': 0});
      // The prompt reads that window as today with nothing ahead, not as a
      // day that has not begun.
      expect(
        conversationRepository.lastSystemMessage,
        contains('`{"availableMinutes": 0}` alone means today has no time'),
      );
    });

    test('reports a past target day as closed after midnight', () async {
      final result = await withClock(
        Clock.fixed(DateTime(2026, 5, 26, 0, 1)),
        () => workflow().execute(
          agentIdentity: identity(),
          runKey: runKey,
          triggerTokens: {dayAgentPlanningDayToken(dayId)},
          threadId: threadId,
        ),
      );

      expect(result.success, isTrue, reason: result.error);
      expect(sentPrompt().json('planning_window'), {'closed': true});
    });

    test('leaves the window empty for a day that has not begun', () async {
      final result = await withClock(
        Clock.fixed(DateTime(2026, 5, 24, 20)),
        () => workflow().execute(
          agentIdentity: identity(),
          runKey: runKey,
          triggerTokens: {dayAgentPlanningDayToken(dayId)},
          threadId: threadId,
        ),
      );

      expect(result.success, isTrue, reason: result.error);
      final window =
          sentPrompt().json('planning_window')! as Map<String, dynamic>;
      // No floor — none of tomorrow is in the past — but it still has a
      // budget, and the whole working day is available.
      expect(window.containsKey('earliestStart'), isFalse);
      expect(window.containsKey('closed'), isFalse);
      expect(window['availableMinutes'], 480);
    });

    test(
      'a general wake neither loads nor shows the plan',
      () async {
        final planService = planServiceNothingWaiting();

        final result = await execute(
          workflow(planService: planService),
          triggerTokens: {dayAgentPlanningDayToken(dayId)},
        );

        expect(result.success, isTrue);
        expect(sentPrompt().has('drafting'), isFalse);
        verifyNever(
          () => planService.draftPlanForDay(
            agentId: any(named: 'agentId'),
            dayId: any(named: 'dayId'),
          ),
        );
      },
    );
  });
}
