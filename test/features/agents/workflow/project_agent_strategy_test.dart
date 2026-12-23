import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/agents/proposal_ledger.dart';
import 'package:lotti/classes/project_data.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/features/agents/memory/agent_memory_recall.dart';
import 'package:lotti/features/agents/model/observation_record.dart';
import 'package:lotti/features/agents/service/suggestion_retraction_service.dart';
import 'package:lotti/features/agents/tools/project_tool_definitions.dart';
import 'package:lotti/features/agents/workflow/deferred_change_items.dart';
import 'package:lotti/features/agents/workflow/episode_paragraph.dart';
import 'package:lotti/features/agents/workflow/project_agent_strategy.dart';
import 'package:lotti/features/ai/conversation/conversation_manager.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

const _agentId = 'agent-001';
const _threadId = 'thread-001';
const _runKey = 'run-key-001';
const _projectId = 'project-001';

ToolCall _makeToolCall({
  required String name,
  required Map<String, dynamic> args,
  String id = 'call-1',
}) {
  return ToolCall(
    id: id,
    type: 'function',
    function: FunctionCall(
      name: name,
      arguments: jsonEncode(args),
    ),
  );
}

void main() {
  late MockAgentSyncService mockSyncService;
  late MockConversationManager mockManager;
  late ProjectAgentStrategy strategy;
  late MockDomainLogger mockDomainLogger;

  setUpAll(registerAllFallbackValues);

  setUp(() {
    mockSyncService = MockAgentSyncService();
    mockManager = MockConversationManager();

    when(() => mockSyncService.upsertEntity(any())).thenAnswer((_) async {});

    mockDomainLogger = MockDomainLogger();
    strategy = ProjectAgentStrategy(
      domainLogger: mockDomainLogger,
      syncService: mockSyncService,
      agentId: _agentId,
      threadId: _threadId,
      runKey: _runKey,
    );
  });

  group('ProjectAgentStrategy', () {
    test('project reads answer the call without staging a change', () async {
      final reader = ProjectAgentStrategy(
        domainLogger: mockDomainLogger,
        syncService: mockSyncService,
        agentId: _agentId,
        threadId: _threadId,
        runKey: _runKey,
        readProjectTasks: (ref) async => 'Briefing for $ref',
      );
      await reader.processToolCalls(
        toolCalls: [
          _makeToolCall(
            name: 'read_project_tasks',
            args: {'reference': 'task-id'},
          ),
        ],
        manager: mockManager,
      );
      verify(
        () => mockManager.addToolResponse(
          toolCallId: 'call-1',
          response: 'Briefing for task-id',
        ),
      ).called(1);
      expect(reader.extractDeferredItems(), isEmpty);
    });

    group('update_project_report', () {
      test('accumulates report content, tldr, and oneLiner', () async {
        final toolCalls = [
          _makeToolCall(
            name: ProjectAgentToolNames.updateProjectReport,
            args: {
              'markdown': '# Project Report\nAll good.',
              'tldr': 'Everything is on track.',
              'one_liner': 'Steady progress; API v2 next.',
              'health_band': 'on_track',
              'health_rationale': 'Recent work is landing cleanly.',
              'health_confidence': 0.82,
            },
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(strategy.extractReportContent(), '# Project Report\nAll good.');
        expect(strategy.extractReportTldr(), 'Everything is on track.');
        expect(
          strategy.extractReportOneLiner(),
          'Steady progress; API v2 next.',
        );
        expect(strategy.extractReportHealthBand(), 'on_track');
        expect(
          strategy.extractReportHealthRationale(),
          'Recent work is landing cleanly.',
        );
        expect(strategy.extractReportHealthConfidence(), 0.82);

        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-1',
            response: 'Report updated successfully.',
          ),
        ).called(1);
      });

      test('keeps the episode of a finished project only', () async {
        final at = DateTime(2026, 5, 20);
        for (final (status, kept) in [
          (ProjectStatus.completed(id: 's', createdAt: at, utcOffset: 0), true),
          (ProjectStatus.active(id: 's', createdAt: at, utcOffset: 0), false),
        ]) {
          final strategy = ProjectAgentStrategy(
            domainLogger: mockDomainLogger,
            syncService: mockSyncService,
            agentId: _agentId,
            threadId: _threadId,
            runKey: _runKey,
            currentProjectStatus: status,
          );
          await strategy.processToolCalls(
            toolCalls: [
              _makeToolCall(
                name: ProjectAgentToolNames.updateProjectReport,
                args: {
                  'markdown': 'All good.',
                  'tldr': 'Done.',
                  'health_band': 'on_track',
                  'health_rationale': 'Landed.',
                  'episode': 'It took a week longer than planned.',
                },
              ),
            ],
            manager: mockManager,
          );
          expect(strategy.extractReportContent(), 'All good.');
          expect(
            strategy.extractReportEpisode(),
            kept ? 'It took a week longer than planned.' : isNull,
            reason: '$status',
          );
        }
      });

      test('asks once for the episode the report before had, of a finished '
          'project only', () async {
        final at = DateTime(2026, 5, 20);
        for (final (status, asked) in [
          (ProjectStatus.completed(id: 's', createdAt: at, utcOffset: 0), true),
          (ProjectStatus.active(id: 's', createdAt: at, utcOffset: 0), false),
        ]) {
          final strategy = ProjectAgentStrategy(
            domainLogger: mockDomainLogger,
            syncService: mockSyncService,
            agentId: _agentId,
            threadId: _threadId,
            runKey: _runKey,
            currentProjectStatus: status,
            hadEpisode: true,
          );
          for (var i = 0; i < 2; i++) {
            await strategy.processToolCalls(
              toolCalls: [
                _makeToolCall(
                  name: ProjectAgentToolNames.updateProjectReport,
                  args: {
                    'markdown': 'All good.',
                    'tldr': 'Done.',
                    'health_band': 'on_track',
                    'health_rationale': 'Landed.',
                  },
                ),
              ],
              manager: mockManager,
            );
          }
          expect(
            verify(
              () => mockManager.addToolResponse(
                toolCallId: any(named: 'toolCallId'),
                response: captureAny(named: 'response'),
              ),
            ).captured,
            [
              if (asked)
                episodeMissingReply
              else
                'Report updated successfully.',
              'Report updated successfully.',
            ],
            reason: '$status',
          );
        }
      });

      test('oneLiner defaults to null when omitted', () async {
        final toolCalls = [
          _makeToolCall(
            name: ProjectAgentToolNames.updateProjectReport,
            args: {
              'markdown': '# Report',
              'tldr': 'Summary here.',
              'health_band': 'on_track',
              'health_rationale': 'All good.',
            },
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(strategy.extractReportOneLiner(), isNull);
      });

      test('oneLiner trims whitespace and ignores blank values', () async {
        final toolCalls = [
          _makeToolCall(
            name: ProjectAgentToolNames.updateProjectReport,
            args: {
              'markdown': '# Report',
              'tldr': 'Summary.',
              'one_liner': '   ',
              'health_band': 'watch',
              'health_rationale': 'Uncertain.',
            },
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(strategy.extractReportOneLiner(), isNull);
      });

      test('returns error when markdown is empty', () async {
        final toolCalls = [
          _makeToolCall(
            name: ProjectAgentToolNames.updateProjectReport,
            args: {
              'markdown': '',
              'tldr': 'Short summary.',
              'health_band': 'watch',
              'health_rationale': 'Progress has slowed down.',
            },
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(strategy.extractReportContent(), isEmpty);

        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-1',
            response: any(
              named: 'response',
              that: contains('required'),
            ),
          ),
        ).called(1);
      });

      test('returns error when health fields are missing', () async {
        final toolCalls = [
          _makeToolCall(
            name: ProjectAgentToolNames.updateProjectReport,
            args: {
              'markdown': 'Some content',
              'tldr': 'Short summary.',
            },
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(strategy.extractReportContent(), isEmpty);
        expect(strategy.extractReportHealthBand(), isNull);

        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-1',
            response: any(
              named: 'response',
              that: contains('health_band'),
            ),
          ),
        ).called(1);
      });

      test('returns error when tldr is missing', () async {
        final toolCalls = [
          _makeToolCall(
            name: ProjectAgentToolNames.updateProjectReport,
            args: {
              'markdown': 'Some content',
              'health_band': 'watch',
              'health_rationale': 'There is still uncertainty.',
            },
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(strategy.extractReportContent(), isEmpty);
        expect(strategy.extractReportTldr(), isNull);

        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-1',
            response: any(
              named: 'response',
              that: contains('tldr'),
            ),
          ),
        ).called(1);
      });
    });

    group('record_observations', () {
      test('accumulates string observations', () async {
        final toolCalls = [
          _makeToolCall(
            name: ProjectAgentToolNames.recordObservations,
            args: {
              'observations': ['First observation', 'Second observation'],
            },
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        final observations = strategy.extractObservations();
        expect(observations, hasLength(2));
        expect(observations[0].text, 'First observation');
        expect(observations[1].text, 'Second observation');
        expect(observations[0].priority, ObservationPriority.routine);
        expect(observations[0].category, ObservationCategory.operational);
      });

      test(
        'accumulates structured observations with priority and category',
        () async {
          final toolCalls = [
            _makeToolCall(
              name: ProjectAgentToolNames.recordObservations,
              args: {
                'observations': [
                  {
                    'text': 'Critical blocker found',
                    'priority': 'critical',
                    'category': 'grievance',
                  },
                  {
                    'text': 'Good progress on delivery',
                    'priority': 'notable',
                    'category': 'excellence',
                  },
                ],
              },
            ),
          ];

          await strategy.processToolCalls(
            toolCalls: toolCalls,
            manager: mockManager,
          );

          final observations = strategy.extractObservations();
          expect(observations, hasLength(2));
          expect(observations[0].text, 'Critical blocker found');
          expect(observations[0].priority, ObservationPriority.critical);
          expect(observations[0].category, ObservationCategory.grievance);
          expect(observations[1].priority, ObservationPriority.notable);
          expect(observations[1].category, ObservationCategory.excellence);
        },
      );

      test('returns error when observations is empty', () async {
        final toolCalls = [
          _makeToolCall(
            name: ProjectAgentToolNames.recordObservations,
            args: {'observations': <String>[]},
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(strategy.extractObservations(), isEmpty);

        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-1',
            response: any(
              named: 'response',
              that: contains('non-empty'),
            ),
          ),
        ).called(1);
      });

      test('skips blank string observations', () async {
        final toolCalls = [
          _makeToolCall(
            name: ProjectAgentToolNames.recordObservations,
            args: {
              'observations': ['   ', 'Valid observation'],
            },
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        final observations = strategy.extractObservations();
        expect(observations, hasLength(1));
        expect(observations[0].text, 'Valid observation');
      });

      test('skips structured observations with empty text', () async {
        final toolCalls = [
          _makeToolCall(
            name: ProjectAgentToolNames.recordObservations,
            args: {
              'observations': [
                {'text': '', 'priority': 'critical'},
                {'text': 'Valid', 'priority': 'routine'},
              ],
            },
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        final observations = strategy.extractObservations();
        expect(observations, hasLength(1));
        expect(observations[0].text, 'Valid');
      });

      test('defaults unknown priority to routine', () async {
        final toolCalls = [
          _makeToolCall(
            name: ProjectAgentToolNames.recordObservations,
            args: {
              'observations': [
                {'text': 'Test', 'priority': 'unknown_value'},
              ],
            },
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(
          strategy.extractObservations()[0].priority,
          ObservationPriority.routine,
        );
      });

      test('defaults unknown category to operational', () async {
        final toolCalls = [
          _makeToolCall(
            name: ProjectAgentToolNames.recordObservations,
            args: {
              'observations': [
                {'text': 'Test', 'category': 'unknown_category'},
              ],
            },
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(
          strategy.extractObservations()[0].category,
          ObservationCategory.operational,
        );
      });
    });

    group('deferred tools', () {
      test('queues recommend_next_steps for user review', () async {
        final toolCalls = [
          _makeToolCall(
            name: ProjectAgentToolNames.recommendNextSteps,
            args: {
              'steps': [
                {
                  'title': 'Prioritize API redesign',
                  'rationale': 'Current API has scaling issues',
                  'priority': 'high',
                },
              ],
            },
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        final deferred = strategy.extractDeferredItems();
        expect(deferred, hasLength(1));
        expect(
          deferred[0]['toolName'],
          ProjectAgentToolNames.recommendNextSteps,
        );
        expect(deferred[0]['args'], isA<Map<String, dynamic>>());

        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-1',
            response: any(
              named: 'response',
              that: contains('Queued'),
            ),
          ),
        ).called(1);
      });

      test('queues update_project_status for user review', () async {
        final toolCalls = [
          _makeToolCall(
            name: ProjectAgentToolNames.updateProjectStatus,
            args: {
              'status': 'at_risk',
              'reason': 'Key dependency delayed',
            },
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        final deferred = strategy.extractDeferredItems();
        expect(deferred, hasLength(1));
        expect(
          deferred[0]['toolName'],
          ProjectAgentToolNames.updateProjectStatus,
        );
      });

      test('queues create_task for user review', () async {
        final toolCalls = [
          _makeToolCall(
            name: ProjectAgentToolNames.createTask,
            args: {
              'title': 'Set up monitoring',
              'description': 'Add alerting for API latency',
              'priority': 'HIGH',
            },
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        final deferred = strategy.extractDeferredItems();
        expect(deferred, hasLength(1));
        expect(deferred[0]['toolName'], ProjectAgentToolNames.createTask);
        final args = deferred[0]['args'] as Map<String, dynamic>;
        expect(args['title'], 'Set up monitoring');
      });

      test('accumulates multiple deferred items', () async {
        final toolCalls = [
          _makeToolCall(
            name: ProjectAgentToolNames.updateProjectStatus,
            args: {'status': 'on_track', 'reason': 'Good progress'},
          ),
          _makeToolCall(
            id: 'call-2',
            name: ProjectAgentToolNames.createTask,
            args: {'title': 'Write docs'},
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(strategy.extractDeferredItems(), hasLength(2));
      });
    });

    group('unknown tools', () {
      test('returns error for unknown tool names', () async {
        final toolCalls = [
          _makeToolCall(
            name: 'nonexistent_tool',
            args: {'foo': 'bar'},
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-1',
            response: any(
              named: 'response',
              that: contains('unknown tool'),
            ),
          ),
        ).called(1);
      });
    });

    group('invalid arguments', () {
      test('returns error for malformed JSON arguments', () async {
        final toolCalls = [
          const ToolCall(
            id: 'call-1',
            type: 'function',
            function: FunctionCall(
              name: ProjectAgentToolNames.updateProjectReport,
              arguments: 'not valid json {{{',
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-1',
            response: any(
              named: 'response',
              that: contains('invalid arguments'),
            ),
          ),
        ).called(1);
        verify(
          () => mockDomainLogger.log(
            LogDomain.agentWorkflow,
            any(
              that: allOf(
                contains('Failed to parse tool call arguments'),
                contains('errorType=FormatException'),
              ),
            ),
            subDomain: 'ProjectAgentStrategy',
            level: InsightLevel.warn,
          ),
        ).called(1);
        verifyNever(
          () => mockDomainLogger.error(
            any(),
            any(),
            stackTrace: any(named: 'stackTrace'),
            subDomain: any(named: 'subDomain'),
            message: any(named: 'message'),
          ),
        );
      });

      test('parses markdown-wrapped JSON arguments', () async {
        const wrappedJson = '''
```json
{
  "markdown": "# Report",
  "tldr": "Quick summary.",
  "health_band": "watch",
  "health_rationale": "There is still some uncertainty."
}
```''';
        final toolCalls = [
          const ToolCall(
            id: 'call-1',
            type: 'function',
            function: FunctionCall(
              name: ProjectAgentToolNames.updateProjectReport,
              arguments: wrappedJson,
            ),
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(strategy.extractReportContent(), '# Report');
        expect(strategy.extractReportHealthBand(), 'watch');
      });
    });

    group('shouldContinue', () {
      test('delegates to manager.canContinue()', () {
        when(() => mockManager.canContinue()).thenReturn(true);
        expect(strategy.shouldContinue(mockManager), isTrue);

        when(() => mockManager.canContinue()).thenReturn(false);
        expect(strategy.shouldContinue(mockManager), isFalse);
      });
    });

    group('getContinuationPrompt', () {
      test('returns prompt when no report has been submitted', () {
        final prompt = strategy.getContinuationPrompt(mockManager);
        expect(prompt, isNotNull);
        expect(prompt, contains('update_project_report'));
      });

      test('returns null after report has been submitted', () async {
        final toolCalls = [
          _makeToolCall(
            name: ProjectAgentToolNames.updateProjectReport,
            args: {
              'markdown': 'Report content',
              'tldr': 'Things are moving.',
              'health_band': 'on_track',
              'health_rationale': 'The work is in a good place.',
            },
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(strategy.getContinuationPrompt(mockManager), isNull);
      });
    });

    group('recordFinalResponse', () {
      test('stores non-empty response', () {
        strategy.recordFinalResponse('Final answer text');
        expect(strategy.finalResponse, 'Final answer text');
      });

      test('ignores null response', () {
        strategy.recordFinalResponse(null);
        expect(strategy.finalResponse, isNull);
      });

      test('ignores empty response', () {
        strategy.recordFinalResponse('');
        expect(strategy.finalResponse, isNull);
      });
    });

    group('processToolCalls return value', () {
      test('always returns continueConversation', () async {
        final toolCalls = [
          _makeToolCall(
            name: ProjectAgentToolNames.updateProjectReport,
            args: {
              'markdown': 'Report',
              'tldr': 'Mixed signals overall.',
              'health_band': 'watch',
              'health_rationale': 'The signal is mixed.',
            },
          ),
        ];

        final action = await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        expect(action, ConversationAction.continueConversation);
      });
    });

    group('message persistence', () {
      test('persists assistant and tool result messages', () async {
        final toolCalls = [
          _makeToolCall(
            name: ProjectAgentToolNames.updateProjectReport,
            args: {
              'markdown': 'Report',
              'tldr': 'Mixed signals overall.',
              'health_band': 'watch',
              'health_rationale': 'The signal is mixed.',
            },
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        // Should persist: assistant message + action message + tool result
        verify(() => mockSyncService.upsertEntity(any())).called(3);
      });

      test('continues processing even if persistence fails', () async {
        when(
          () => mockSyncService.upsertEntity(any()),
        ).thenThrow(Exception('DB error'));

        final toolCalls = [
          _makeToolCall(
            name: ProjectAgentToolNames.updateProjectReport,
            args: {
              'markdown': 'Report',
              'tldr': 'Mixed signals overall.',
              'health_band': 'watch',
              'health_rationale': 'The signal is mixed.',
            },
          ),
        ];

        // Should not throw — persistence errors are caught internally.
        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        // Report should still be accumulated despite persistence failure.
        expect(strategy.extractReportContent(), 'Report');
      });
    });

    group('extractors return unmodifiable collections', () {
      test('extractObservations returns unmodifiable list', () async {
        final toolCalls = [
          _makeToolCall(
            name: ProjectAgentToolNames.recordObservations,
            args: {
              'observations': ['Test observation'],
            },
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        final observations = strategy.extractObservations();
        expect(
          () => observations.add(const ObservationRecord(text: 'extra')),
          throwsUnsupportedError,
        );
      });

      test('extractDeferredItems returns unmodifiable list', () async {
        final toolCalls = [
          _makeToolCall(
            name: ProjectAgentToolNames.createTask,
            args: {'title': 'Test'},
          ),
        ];

        await strategy.processToolCalls(
          toolCalls: toolCalls,
          manager: mockManager,
        );

        final deferred = strategy.extractDeferredItems();
        expect(
          () => deferred.add({'extra': true}),
          throwsUnsupportedError,
        );
      });
    });

    group('redundant status proposals', () {
      /// The strategy as the wake builds it: told what the project's status
      /// is, so it can refuse a proposal that would change nothing.
      ProjectAgentStrategy withStatus(ProjectStatus status) =>
          ProjectAgentStrategy(
            domainLogger: MockDomainLogger(),
            syncService: mockSyncService,
            agentId: _agentId,
            threadId: _threadId,
            runKey: _runKey,
            projectId: _projectId,
            currentProjectStatus: status,
          );

      test('refuses a status the project already has, and says why', () async {
        final active = ProjectStatus.active(
          id: 's1',
          createdAt: DateTime(2026, 9),
          utcOffset: 0,
        );
        final strategy = withStatus(active);

        await strategy.processToolCalls(
          toolCalls: [
            _makeToolCall(
              name: ProjectAgentToolNames.updateProjectStatus,
              // The alias the reported bug came in as.
              args: {'status': 'on_track', 'reason': 'All tasks progressing'},
            ),
          ],
          manager: mockManager,
        );

        expect(
          strategy.extractDeferredItems(),
          isEmpty,
          reason: 'a no-op proposal must never reach the user',
        );
        final response = verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-1',
            response: captureAny(named: 'response'),
          ),
        ).captured.single;
        expect(response, contains('already Active'));

        // Recorded as an ordinary result, not an error: `errorMessage` shows
        // in the agent's activity log in the error colour, and the guard
        // working is not a failure.
        final toolResult =
            verify(
              () => mockSyncService.upsertEntity(captureAny()),
            ).captured.whereType<AgentMessageEntity>().singleWhere(
              (message) => message.kind == AgentMessageKind.toolResult,
            );
        expect(toolResult.metadata.errorMessage, isNull);
      });

      test('queues a status that would actually change the project', () async {
        final strategy = withStatus(
          ProjectStatus.active(
            id: 's1',
            createdAt: DateTime(2026, 9),
            utcOffset: 0,
          ),
        );

        await strategy.processToolCalls(
          toolCalls: [
            _makeToolCall(
              name: ProjectAgentToolNames.updateProjectStatus,
              args: {'status': 'completed', 'reason': 'Shipped'},
            ),
          ],
          manager: mockManager,
        );

        final deferred = strategy.extractDeferredItems().single;
        // The status it was made against, for a late confirmation on another
        // device to compare with (ADR 0097).
        expect(deferred['targetBase'], {'status': 'active', 'status@': 's1'});
        // Which a change item carries.
        expect(
          buildDeferredChangeItems([deferred], (_, _) => '').single.targetBase,
          {'status': 'active', 'status@': 's1'},
        );
      });

      test('queues everything when the wake did not supply a status', () async {
        // A strategy built without the project's status has nothing to compare
        // against; it must not start dropping proposals on a guess.
        await strategy.processToolCalls(
          toolCalls: [
            _makeToolCall(
              name: ProjectAgentToolNames.updateProjectStatus,
              args: {'status': 'active', 'reason': 'Work resumed'},
            ),
          ],
          manager: mockManager,
        );

        // Nothing to record a base from: it applies unconditionally.
        expect(
          strategy.extractDeferredItems().single.containsKey('targetBase'),
          isFalse,
        );
      });

      test('leaves create_task alone', () async {
        final strategy = withStatus(
          ProjectStatus.active(
            id: 's1',
            createdAt: DateTime(2026, 9),
            utcOffset: 0,
          ),
        );

        await strategy.processToolCalls(
          toolCalls: [
            _makeToolCall(
              name: ProjectAgentToolNames.createTask,
              args: {'title': 'Ship it'},
            ),
          ],
          manager: mockManager,
        );

        final deferred = strategy.extractDeferredItems().single;
        expect(deferred.containsKey('targetBase'), isFalse);
      });
    });

    group('search_memory', () {
      Future<String> recallWith(AgentMemoryRecall? recall) async {
        await ProjectAgentStrategy(
          domainLogger: MockDomainLogger(),
          syncService: mockSyncService,
          agentId: _agentId,
          threadId: _threadId,
          runKey: _runKey,
          projectId: _projectId,
          memoryRecall: recall,
        ).processToolCalls(
          toolCalls: [
            _makeToolCall(
              name: agentMemorySearchToolName,
              args: {'from': '2026-03-01', 'to': '2026-03-31'},
            ),
          ],
          manager: mockManager,
        );
        return verify(
              () => mockManager.addToolResponse(
                toolCallId: 'call-1',
                response: captureAny(named: 'response'),
              ),
            ).captured.single
            as String;
      }

      test('answers with what the recall returns for the arguments', () async {
        Map<String, dynamic>? asked;
        final response = await recallWith((args) async {
          asked = args;
          return 'Found 2 memory match(es) for from 2026-03-01 to 2026-03-31';
        });

        expect(asked, {'from': '2026-03-01', 'to': '2026-03-31'});
        expect(response, startsWith('Found 2 memory match(es)'));
      });

      test('says it is unavailable on a wake with no recall wired', () async {
        expect(await recallWith(null), contains('unavailable on this wake'));
      });
    });

    group('retract_suggestions', () {
      late MockAgentRepository repository;
      late ProjectAgentStrategy strategy;

      /// One open proposal on the project, so a retraction has a target.
      ChangeSetEntity openSet(ChangeItem item) => AgentDomainEntity.changeSet(
        id: 'set-1',
        agentId: _agentId,
        taskId: _projectId,
        threadId: _threadId,
        runKey: _runKey,
        status: ChangeSetStatus.pending,
        items: [item],
        createdAt: DateTime(2026, 9),
        vectorClock: null,
      ) as ChangeSetEntity;

      const staleItem = ChangeItem(
        toolName: ProjectAgentToolNames.updateProjectStatus,
        args: {'status': 'active', 'reason': 'stale'},
        humanSummary: 'Update project status to active',
      );

      setUp(() {
        repository = MockAgentRepository();
        when(() => mockSyncService.repository).thenReturn(repository);
        when(
          () => repository.getPendingChangeSets(_agentId, taskId: _projectId),
        ).thenAnswer((_) async => [openSet(staleItem)]);
        when(
          () => repository.getProposalLedger(_agentId, taskId: _projectId),
        ).thenAnswer((_) async => const ProposalLedger.empty());

        strategy = ProjectAgentStrategy(
          domainLogger: MockDomainLogger(),
          syncService: mockSyncService,
          agentId: _agentId,
          threadId: _threadId,
          runKey: _runKey,
          projectId: _projectId,
          retractionService: SuggestionRetractionService(
            syncService: mockSyncService,
          ),
        );
      });

      Future<void> retract(Object proposals) => strategy.processToolCalls(
        toolCalls: [
          _makeToolCall(
            name: ProjectAgentToolNames.retractSuggestions,
            args: {'proposals': proposals},
          ),
        ],
        manager: mockManager,
      );

      String capturedResponse() =>
          verify(
                () => mockManager.addToolResponse(
                  toolCallId: 'call-1',
                  response: captureAny(named: 'response'),
                ),
              ).captured.single
              as String;

      test('stages a matching open proposal without writing it yet', () async {
        await retract([
          {
            'fingerprint': ChangeItem.fingerprint(staleItem),
            'reason': 'the project is already Active',
          },
        ]);

        final staged = strategy.extractStagedRetractions();
        expect(staged, hasLength(1));
        expect(staged.single.item, staleItem);
        expect(staged.single.reason, 'the project is already Active');
        expect(capturedResponse(), contains('retracted'));
        // Nothing is written here: the wake applies staged retractions with
        // the proposals that replace them, so the band never reads empty.
        verifyNever(
          () => mockSyncService.upsertEntity(
            any(that: isA<ChangeDecisionEntity>()),
          ),
        );
        verifyNever(
          () => mockSyncService.upsertEntity(any(that: isA<ChangeSetEntity>())),
        );
      });

      test('reports a fingerprint that matches nothing', () async {
        await retract([
          {'fingerprint': 'not-a-real-fingerprint', 'reason': 'gone stale'},
        ]);

        expect(strategy.extractStagedRetractions(), isEmpty);
        expect(capturedResponse(), contains('not_found'));
      });

      test('stages the same fingerprint only once', () async {
        final request = {
          'fingerprint': ChangeItem.fingerprint(staleItem),
          'reason': 'already covered',
        };
        await retract([request]);
        await retract([request]);

        expect(strategy.extractStagedRetractions(), hasLength(1));
      });

      test('rejects a malformed proposals argument', () async {
        await retract('not a list');

        expect(strategy.extractStagedRetractions(), isEmpty);
        expect(capturedResponse(), contains('non-empty array'));
      });

      test('rejects entries missing a fingerprint or a reason', () async {
        await retract([
          {'reason': 'no fingerprint'},
          {'fingerprint': 'abc'},
          'not an object',
        ]);

        expect(strategy.extractStagedRetractions(), isEmpty);
        final response = capturedResponse();
        expect(response, contains('fingerprint missing'));
        expect(response, contains('reason missing'));
        expect(response, contains('is not an object'));
      });

      test('reports the malformed entries alongside the good ones', () async {
        // A model that gets one entry wrong should still have its valid
        // retraction applied, and be told exactly what it got wrong.
        await retract([
          {
            'fingerprint': ChangeItem.fingerprint(staleItem),
            'reason': 'the project is already Active',
          },
          {'reason': 'no fingerprint here'},
        ]);

        expect(strategy.extractStagedRetractions(), hasLength(1));
        final response = capturedResponse();
        expect(response, contains('retracted'));
        expect(response, contains('Skipped malformed entries'));
      });

      test('a failed read reports back instead of failing the wake', () async {
        // Retraction is the least valuable thing a wake produces; losing the
        // report and the observations with it would be disproportionate.
        when(
          () => repository.getPendingChangeSets(_agentId, taskId: _projectId),
        ).thenThrow(Exception('database unavailable'));

        await expectLater(
          retract([
            {
              'fingerprint': ChangeItem.fingerprint(staleItem),
              'reason': 'stale',
            },
          ]),
          completes,
        );

        expect(strategy.extractStagedRetractions(), isEmpty);
        expect(capturedResponse(), contains('could not be read'));
      });

      test('says so when the tool is not wired up', () async {
        final unwired = ProjectAgentStrategy(
          domainLogger: MockDomainLogger(),
          syncService: mockSyncService,
          agentId: _agentId,
          threadId: _threadId,
          runKey: _runKey,
        );

        await unwired.processToolCalls(
          toolCalls: [
            _makeToolCall(
              name: ProjectAgentToolNames.retractSuggestions,
              args: {
                'proposals': [
                  {'fingerprint': 'abc', 'reason': 'stale'},
                ],
              },
            ),
          ],
          manager: mockManager,
        );

        expect(unwired.extractStagedRetractions(), isEmpty);
        expect(capturedResponse(), contains('not wired up'));
      });

      test('the staged list is unmodifiable', () async {
        expect(
          () => strategy.extractStagedRetractions().clear(),
          throwsUnsupportedError,
        );
      });
    });
  });
}
