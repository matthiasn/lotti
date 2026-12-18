import 'day_agent_workflow_test_harness.dart';

void main() {
  configureDayAgentWorkflowTestSuite();

  // Owns week context, summaries, and dependency-aware planning context.
  group('DayAgentWorkflow', () {
    group('week context', () {
      MockDayAgentWeekContextService weekContextStub({WeekContext? context}) {
        final service = MockDayAgentWeekContextService();
        when(
          () => service.buildForDay(
            planDate: any(named: 'planDate'),
            now: any(named: 'now'),
          ),
        ).thenAnswer((_) async => context);
        return service;
      }

      const sampleContext = WeekContext(
        recentDays:
            'Sun Jun 7 — no plan. Work: 9h recorded. '
            'Total recorded: 9h.',
        weekAhead: 'Fri Jun 12 — draft plan: Work 4h.',
      );

      test('omits the sections when the service yields null', () async {
        final result = await execute(
          workflow(weekContextService: weekContextStub()),
        );

        expect(result.success, isTrue);
        final sent = sentPrompt();
        expect(sent.has('recent_days'), isFalse);
        expect(sent.has('week_ahead'), isFalse);
      });

      test('absorbs an unexpected service throw (sections absent, wake '
          'succeeds)', () async {
        final service = MockDayAgentWeekContextService();
        when(
          () => service.buildForDay(
            planDate: any(named: 'planDate'),
            now: any(named: 'now'),
          ),
        ).thenThrow(StateError('service bug'));

        final result = await execute(workflow(weekContextService: service));

        expect(result.success, isTrue);
        final sent = sentPrompt();
        expect(sent.has('recent_days'), isFalse);
        expect(sent.has('week_ahead'), isFalse);
      });

      test('omits each section independently', () async {
        const historyOnly = WeekContext(
          recentDays: 'Sun Jun 7 — no plan. Nothing recorded.',
          weekAhead: null,
        );
        final result = await execute(
          workflow(weekContextService: weekContextStub(context: historyOnly)),
        );

        expect(result.success, isTrue);
        final sent = sentPrompt();
        expect(sent.section('recent_days'), historyOnly.recentDays);
        expect(sent.has('week_ahead'), isFalse);
      });

      test('renders recent_days + week_ahead after knowledge statements and '
          'in canonical order', () async {
        final knowledgeService = MockDayAgentKnowledgeService();
        when(
          () => knowledgeService.activeFor(dailyOsPlannerAgentId),
        ).thenAnswer(
          (_) async => [
            AgentDomainEntity.plannerKnowledge(
              id: 'k-global',
              agentId: agentId,
              key: 'deep-work',
              hook: 'no deep work before 10',
              statementText: 'Never schedule deep work before 10:00.',
              source: KnowledgeSource.userStated,
              status: KnowledgeStatus.confirmed,
              createdAt: DateTime(2026, 5, 20),
              updatedAt: DateTime(2026, 5, 20),
              vectorClock: null,
            ) as PlannerKnowledgeEntity,
          ],
        );
        when(
          () => repository.getAttentionPlanningInputsForWindow(
            start: any(named: 'start'),
            end: any(named: 'end'),
          ),
        ).thenAnswer(
          (_) async => AttentionPlanningInputs(
            claims: [
              AgentDomainEntity.attentionRequest(
                id: 'attn-1',
                agentId: 'task-agent',
                kind: AttentionRequestKind.task,
                title: 'Focus block',
                categoryId: 'work',
                requestedMinutes: 45,
                impact: 3,
                urgency: 3,
                energyFit: AttentionEnergyFit.high,
                evidenceRefs: const [],
                createdAt: DateTime(2026, 5, 24),
                vectorClock: null,
              ) as AttentionRequestEntity,
            ],
            standingAgreements: const [],
          ),
        );

        final result = await execute(
          workflow(
            knowledgeService: knowledgeService,
            weekContextService: weekContextStub(context: sampleContext),
          ),
          triggerTokens: {dayAgentPlanningDayToken(dayId)},
        );

        expect(result.success, isTrue);
        final sent = sentPrompt();
        expect(sent.section('recent_days'), sampleContext.recentDays);
        expect(sent.section('week_ahead'), sampleContext.weekAhead);
        // Volatility ordering (the plan-mandated chain): day-stable
        // attention claims, then per-wake knowledge statements, then the
        // week context (its today-so-far line churns with tracked time).
        expect(
          sent.indexOf('attention_planning'),
          lessThan(sent.indexOf('knowledge_statements')),
        );
        expect(
          sent.indexOf('knowledge_statements'),
          lessThan(sent.indexOf('recent_days')),
        );
        expect(
          sent.indexOf('recent_days'),
          lessThan(sent.indexOf('week_ahead')),
        );
        expectCanonicalSectionOrder(sent);
      });

      test('builds week context for the wake-resolved plan date', () async {
        final service = weekContextStub(context: sampleContext);

        await execute(workflow(weekContextService: service));

        verify(
          () => service.buildForDay(
            planDate: DateTime(2026, 5, 25),
            // The wake's own clock read is passed through so the section's
            // day classification matches current_local_time.
            now: now,
          ),
        ).called(1);
      });

      test(
        'write_day_summary dispatches to the service, bypassing the blanket '
        'workspace-day guard (wall-clock window is the service contract)',
        () async {
          final service = weekContextStub(context: sampleContext);
          when(
            () => service.executeTool(
              agentId: agentId,
              toolName: DayAgentToolNames.writeDaySummary,
              args: any(named: 'args'),
            ),
          ).thenAnswer(
            (_) async => DayAgentDirectToolResult.success(const {
              'dayId': 'dayplan-2026-05-24',
              'updated': false,
            }),
          );
          // The summary targets YESTERDAY relative to the wake clock — a
          // different day than the wake workspace. The blanket guard would
          // reject it; the week-context branch must run first.
          conversationRepository.toolCalls = [
            toolCall(
              name: DayAgentToolNames.writeDaySummary,
              args: const {
                'dayId': 'dayplan-2026-05-24',
                'text': 'Calm day; finished early.',
              },
            ),
          ];

          final result = await execute(workflow(weekContextService: service));

          expect(result.success, isTrue);
          expect(
            conversationRepository.toolResponses.single,
            isNot(contains('does not match the wake workspace')),
          );
          expect(
            conversationRepository.toolResponses.single,
            contains('dayplan-2026-05-24'),
          );
          final captured =
              verify(
                    () => service.executeTool(
                      agentId: agentId,
                      toolName: DayAgentToolNames.writeDaySummary,
                      args: captureAny(named: 'args'),
                    ),
                  ).captured.single
                  as Map<String, dynamic>;
          expect(captured['text'], 'Calm day; finished early.');
        },
      );

      test('other day-scoped tools still hit the blanket guard even with the '
          'week-context service configured', () async {
        final service = weekContextStub(context: sampleContext);
        final planService = MockDayAgentPlanService();
        conversationRepository.toolCalls = [
          toolCall(
            name: DayAgentToolNames.draftDayPlan,
            args: const {'dayId': 'dayplan-2026-05-26', 'blocks': <Object?>[]},
          ),
        ];

        final result = await execute(
          workflow(planService: planService, weekContextService: service),
        );

        expect(result.success, isTrue);
        expect(
          conversationRepository.toolResponses.single,
          contains('does not match the wake workspace'),
        );
      });

      test('write_day_summary returns a tool error when the service is not '
          'configured', () async {
        conversationRepository.toolCalls = [
          toolCall(
            name: DayAgentToolNames.writeDaySummary,
            args: const {'dayId': 'dayplan-2026-05-25', 'text': 'note'},
          ),
        ];

        final result = await execute(workflow());

        expect(result.success, isTrue);
        expect(
          conversationRepository.toolResponses.single,
          contains('week-context tools are not configured'),
        );
      });

      test('offers the write_day_summary tool only when configured', () async {
        await execute(workflow(weekContextService: weekContextStub()));
        expect(
          conversationRepository.lastTools.map((t) => t.function.name),
          contains(DayAgentToolNames.writeDaySummary),
        );
        expect(
          conversationRepository.lastSystemMessage,
          contains('Week context'),
        );
        expect(
          conversationRepository.lastSystemMessage,
          contains('Sustainability beats'),
        );

        // The gated block keeps exactly one blank line on each seam.
        expect(
          conversationRepository.lastSystemMessage,
          contains('self-evident.\n\nWeek context'),
        );
        expect(
          conversationRepository.lastSystemMessage,
          contains('contradiction.\n\nYour memory'),
        );

        await execute(workflow());
        expect(
          conversationRepository.lastTools.map((t) => t.function.name),
          isNot(contains(DayAgentToolNames.writeDaySummary)),
        );
        expect(
          conversationRepository.lastSystemMessage,
          isNot(contains('Week context')),
        );
        // No double blank line where the gated block collapsed to nothing.
        expect(
          conversationRepository.lastSystemMessage,
          contains('self-evident.\n\nYour memory'),
        );
      });
    });

    test(
      'includes soul sections in the system prompt when one is assigned',
      () async {
        final soulService = MockSoulDocumentService();
        when(
          () => soulService.resolveActiveSoulForTemplate(templateId),
        ).thenAnswer(
          (_) async => makeTestSoulDocumentVersion(
            voiceDirective: 'Use the Shepherd voice.',
            toneBounds: 'Stay candid.',
            coachingStyle: 'Ask for one concrete next action.',
            antiSycophancyPolicy: 'Do not flatter.',
          ),
        );

        final result = await execute(
          workflow(soulDocumentService: soulService),
        );

        expect(result.success, isTrue);
        expect(
          conversationRepository.lastSystemMessage,
          contains('## Personality'),
        );
        expect(
          conversationRepository.lastSystemMessage,
          contains('Use the Shepherd voice.'),
        );
        expect(
          conversationRepository.lastSystemMessage,
          contains('## Tone Bounds'),
        );
        expect(
          conversationRepository.lastSystemMessage,
          contains('Stay candid.'),
        );
        expect(
          conversationRepository.lastSystemMessage,
          contains('## Coaching Style'),
        );
        expect(
          conversationRepository.lastSystemMessage,
          contains('## Anti-Sycophancy Policy'),
        );
      },
    );

    group('dependency-aware planning (ADR 0043)', () {
      test('adds Blocked-work rules to the system prompt only when a '
          'dependencyResolver is configured', () async {
        final resolver = MockTaskDependencyResolver();

        await execute(workflow(dependencyResolver: resolver));
        expect(
          conversationRepository.lastSystemMessage,
          contains('Blocked-work rules (ADR 0043)'),
        );
        // The gated block keeps exactly one blank line on the seam.
        expect(
          conversationRepository.lastSystemMessage,
          contains('self-evident.\n\nBlocked-work rules'),
        );
        // The resolver marks a blocker the task blocks in turn (ADR 0106),
        // and the rules say what that marker means.
        expect(
          conversationRepository.lastSystemMessage,
          contains(
            '- A blocker marked `"cycle": true` is blocked by the task it '
            'blocks, directly\n',
          ),
        );

        await execute(workflow());
        expect(
          conversationRepository.lastSystemMessage,
          isNot(contains('Blocked-work rules')),
        );
      });

      test('the digest gains its blocked-dependency bullet only when both '
          'directiveService and dependencyResolver are configured', () async {
        final directiveService = MockDayAgentDirectiveService();
        when(
          () => directiveService.directiveForDay(any()),
        ).thenAnswer((_) async => null);
        when(
          () => repository.getDayStatusEventsSince(
            any(),
            limit: any(named: 'limit'),
          ),
        ).thenAnswer((_) async => const []);
        final resolver = MockTaskDependencyResolver();

        Future<WakeResult> executeDigest(DayAgentWorkflow sut) {
          stubCoordinatorReads();
          return withClock(
            Clock.fixed(now),
            () => sut.execute(
              agentIdentity: makeTestIdentity(
                id: dailyOsPlannerAgentId,
                agentId: dailyOsPlannerAgentId,
                kind: AgentKinds.dayAgent,
                displayName: 'Shepherd',
                currentStateId: 'state-$dailyOsPlannerAgentId',
                config: const AgentConfig(
                  profileId: 'profile-day',
                  maxTurnsPerWake: 5,
                ),
                createdAt: now,
                updatedAt: now,
              ),
              runKey: runKey,
              triggerTokens: {dayAgentDigestToken(dayId)},
              threadId: threadId,
            ),
          );
        }

        // directiveService alone: base digest text present, new bullet
        // absent.
        final withoutResolver = await executeDigest(
          workflow(directiveService: directiveService),
        );
        expect(withoutResolver.success, isTrue, reason: withoutResolver.error);
        expect(
          conversationRepository.lastSystemMessage,
          contains('Digest rules'),
        );
        expect(
          conversationRepository.lastSystemMessage,
          isNot(
            contains('A directive commitment on a task blocked for planning'),
          ),
        );

        // Both configured: the new bullet appears, on its own line.
        final withResolver = await executeDigest(
          workflow(
            directiveService: directiveService,
            dependencyResolver: resolver,
          ),
        );
        expect(withResolver.success, isTrue, reason: withResolver.error);
        expect(
          conversationRepository.lastSystemMessage,
          contains(
            'pre-warms.\n'
            '- A directive commitment on a task blocked for planning '
            'should target its\n'
            '  blocker instead',
          ),
        );
      });
    });
  });
}
