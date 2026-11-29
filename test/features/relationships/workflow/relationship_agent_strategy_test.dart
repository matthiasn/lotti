import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/features/agents/memory/agent_memory_recall.dart';
import 'package:lotti/features/relationships/model/relationship_health_metrics.dart';
import 'package:lotti/features/relationships/workflow/relationship_agent_contract.dart';
import 'package:lotti/features/relationships/workflow/relationship_agent_strategy.dart';
import 'package:lotti/features/relationships/workflow/relationship_memory.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

ChatCompletionMessageToolCall _call({
  required String name,
  required Map<String, dynamic> args,
  String id = 'call-1',
}) => ChatCompletionMessageToolCall(
  id: id,
  type: ChatCompletionMessageToolCallType.function,
  function: ChatCompletionMessageFunctionCall(
    name: name,
    arguments: jsonEncode(args),
  ),
);

Map<String, dynamic> _reportArgs({
  String band = 'steady',
  String rationale = 'Recent calls felt warm, per your sentiments.',
  String oneLiner = 'Things are in a good rhythm with Anna.',
  String tldr = 'You spoke four days ago; the tone has been warm.',
  String content = 'Full briefing: last call covered her job search…',
}) => {
  'healthBand': band,
  'healthRationale': rationale,
  'oneLiner': oneLiner,
  'tldr': tldr,
  'content': content,
};

void main() {
  late MockAgentSyncService syncService;
  late MockConversationManager manager;
  late RelationshipAgentStrategy strategy;
  late MockDomainLogger domainLogger;

  setUpAll(registerAllFallbackValues);

  setUp(() {
    syncService = MockAgentSyncService();
    manager = MockConversationManager();
    when(() => syncService.upsertEntity(any())).thenAnswer((_) async {});
    domainLogger = MockDomainLogger();
    strategy = RelationshipAgentStrategy(
      domainLogger: domainLogger,
      syncService: syncService,
      agentId: 'relationship_agent:person-1',
      threadId: 'thread-1',
      runKey: 'run-1',
      activeAdIds: {'ad-live'},
      bannerAllowed: true,
      sourceCheckInIds: {'check-in-1'},
    );
  });

  String lastResponse() =>
      (verify(
            () => manager.addToolResponse(
              toolCallId: any(named: 'toolCallId'),
              response: captureAny(named: 'response'),
            ),
          ).captured.last)
          as String;

  group('search_relationship_memory', () {
    RelationshipAgentStrategy withRecall(AgentMemoryRecall? recall) =>
        RelationshipAgentStrategy(
          domainLogger: MockDomainLogger(),
          syncService: syncService,
          agentId: 'relationship_agent:person-1',
          threadId: 'thread-1',
          runKey: 'run-1',
          activeAdIds: const {},
          bannerAllowed: true,
          memoryRecall: recall,
        );

    test('answers with what the recall returns, and takes one more turn — '
        'and only one — to read it', () async {
      Map<String, dynamic>? asked;
      final recalling = withRecall((args) async {
        asked = args;
        return 'Found 1 memory match(es) for "ridge"';
      });

      await recalling.processToolCalls(
        toolCalls: [
          _call(name: 'search_relationship_memory', args: {'query': 'ridge'}),
        ],
        manager: manager,
      );

      expect(asked, {'query': 'ridge'});
      expect(lastResponse(), 'Found 1 memory match(es) for "ridge"');
      expect(
        recalling.getContinuationPrompt(manager),
        relationshipMemoryContinuationPrompt,
      );
      expect(recalling.getContinuationPrompt(manager), isNull);

      // A later batch that recalls nothing does not go on.
      await recalling.processToolCalls(
        toolCalls: [
          _call(name: 'reply_to_user', args: {'message': 'It was the ridge.'}),
        ],
        manager: manager,
      );
      expect(recalling.getContinuationPrompt(manager), isNull);
    });

    test('on a wake it is not wired for, says so and does not go on', () async {
      final bare = withRecall(null);

      await bare.processToolCalls(
        toolCalls: [
          _call(name: 'search_relationship_memory', args: {'query': 'ridge'}),
        ],
        manager: manager,
      );

      expect(lastResponse(), contains('unavailable on this wake'));
      expect(bare.getContinuationPrompt(manager), isNull);
    });
  });

  group('create_and_link_task', () {
    Map<String, dynamic> taskArgs({String source = 'check-in-1'}) => {
      'title': 'Send Pip the launch checklist',
      'description': 'I promised to send the launch checklist.',
      'sourceCheckInId': source,
      'reason': 'An explicit commitment in the check-in.',
    };

    test(
      'queues a task for confirmation without writing a change set',
      () async {
        await strategy.processToolCalls(
          toolCalls: [_call(name: 'create_and_link_task', args: taskArgs())],
          manager: manager,
        );
        expect(strategy.deferredItems.single['args'], taskArgs());
        expect(lastResponse(), contains('confirmation'));
        // Message recording is permitted; domain mutations are not.
        expect(strategy.briefing, isNull);
      },
    );

    test(
      "rejects evidence that is not one of the person's check-ins",
      () async {
        await strategy.processToolCalls(
          toolCalls: [
            _call(
              name: 'create_and_link_task',
              args: taskArgs(source: 'other-person'),
            ),
          ],
          manager: manager,
        );
        expect(strategy.deferredItems, isEmpty);
        expect(lastResponse(), contains('sourceCheckInId'));
      },
    );

    test('rejects empty fields and invalid calendar dates', () async {
      for (final args in [
        {...taskArgs(), 'title': ' '},
        {...taskArgs(), 'description': 42},
        {...taskArgs(), 'reason': ''},
        {...taskArgs(), 'dueDate': '2026-02-30'},
        {...taskArgs(), 'dueDate': 'tomorrow'},
      ]) {
        await strategy.processToolCalls(
          toolCalls: [_call(name: 'create_and_link_task', args: args)],
          manager: manager,
        );
        expect(strategy.deferredItems, isEmpty);
        expect(lastResponse(), startsWith('Error:'));
      }
    });

    test('deduplicates repeated commitments within a wake', () async {
      await strategy.processToolCalls(
        toolCalls: [
          _call(name: 'create_and_link_task', args: taskArgs()),
          _call(
            name: 'create_and_link_task',
            args: {
              ...taskArgs(),
              'title': 'SEND PIP THE LAUNCH CHECKLIST',
              'reason': 'Reworded rationale',
            },
          ),
        ],
        manager: manager,
      );
      expect(strategy.deferredItems, hasLength(1));
      expect(strategy.deferredItems.single['args'], taskArgs());
    });

    test('bounds proposals per wake', () async {
      await strategy.processToolCalls(
        toolCalls: [
          for (var i = 0; i < 5; i++)
            _call(
              name: 'create_and_link_task',
              args: {...taskArgs(), 'title': 'Commitment $i'},
            ),
        ],
        manager: manager,
      );
      expect(strategy.deferredItems, hasLength(3));
      expect(lastResponse(), contains('three'));
    });
  });

  group('record_relationship_observations', () {
    test('keeps the notes for the workflow to persist', () async {
      await strategy.processToolCalls(
        toolCalls: [
          _call(
            name: 'record_relationship_observations',
            args: {
              'observations': [
                {
                  'text': 'Vanja was misheard; the user means Wanja.',
                  'category': 'grievance',
                },
                'Pip gets anxious before launches.',
              ],
            },
          ),
        ],
        manager: manager,
      );

      expect(
        [for (final o in strategy.observations) (o.text, o.category)],
        [
          (
            'Vanja was misheard; the user means Wanja.',
            ObservationCategory.grievance,
          ),
          (
            'Pip gets anxious before launches.',
            ObservationCategory.operational,
          ),
        ],
      );
      expect(lastResponse(), 'Recorded 2 observation(s).');
    });

    test('rejects a call with nothing to record', () async {
      await strategy.processToolCalls(
        toolCalls: [
          _call(
            name: 'record_relationship_observations',
            args: {'observations': <Object>[]},
          ),
        ],
        manager: manager,
      );

      expect(strategy.observations, isEmpty);
      expect(lastResponse(), startsWith('Error:'));
    });
  });

  group('update_relationship_report', () {
    test('accumulates the full briefing with its band', () async {
      await strategy.processToolCalls(
        toolCalls: [
          _call(
            name: RelationshipAgentToolNames.updateRelationshipReport,
            args: _reportArgs(),
          ),
        ],
        manager: manager,
      );
      final briefing = strategy.briefing!;
      expect(briefing.band, RelationshipHealthBand.steady);
      expect(briefing.tldr, contains('four days ago'));
      expect(strategy.hasBriefing, isTrue);
    });

    test('rejects an unknown band or missing slots', () async {
      await strategy.processToolCalls(
        toolCalls: [
          _call(
            name: RelationshipAgentToolNames.updateRelationshipReport,
            args: _reportArgs(band: 'flourishing'),
          ),
        ],
        manager: manager,
      );
      expect(strategy.hasBriefing, isFalse);
      expect(lastResponse(), contains('healthBand'));
    });

    test('rejects a valid band outside the rendered sentiment bound', () async {
      final constrained = RelationshipAgentStrategy(
        domainLogger: MockDomainLogger(),
        syncService: syncService,
        agentId: 'relationship_agent:person-1',
        threadId: 'thread-1',
        runKey: 'run-1',
        activeAdIds: const {},
        bannerAllowed: true,
        allowedHealthBands: const {
          RelationshipHealthBand.needsAttention,
          RelationshipHealthBand.strained,
        },
      );

      await constrained.processToolCalls(
        toolCalls: [
          _call(
            name: RelationshipAgentToolNames.updateRelationshipReport,
            args: _reportArgs(band: 'thriving'),
          ),
        ],
        manager: manager,
      );

      expect(constrained.hasBriefing, isFalse);
      expect(lastResponse(), contains('needsAttention|strained'));
    });

    test('the camelCase band token is banned from prose, while ordinary '
        'English band words stay legal', () async {
      await strategy.processToolCalls(
        toolCalls: [
          _call(
            name: RelationshipAgentToolNames.updateRelationshipReport,
            args: _reportArgs(
              tldr: 'This relationship is needsAttention right now.',
            ),
          ),
        ],
        manager: manager,
      );
      expect(strategy.hasBriefing, isFalse);
      expect(lastResponse(), contains('needsAttention'));

      // "steady" is an ordinary word a legitimate briefing may contain.
      await strategy.processToolCalls(
        toolCalls: [
          _call(
            name: RelationshipAgentToolNames.updateRelationshipReport,
            args: _reportArgs(
              tldr: 'A steady rhythm of calls has held all month.',
            ),
          ),
        ],
        manager: manager,
      );
      expect(strategy.hasBriefing, isTrue);
    });

    // The tool no longer offers healthConfidence, but a model that has seen
    // an older schema may still send one. It is ignored, not rejected: an
    // extra argument must never cost a briefing that is otherwise complete.
    test('a confidence the schema no longer asks for is ignored', () async {
      await strategy.processToolCalls(
        toolCalls: [
          _call(
            name: RelationshipAgentToolNames.updateRelationshipReport,
            args: {..._reportArgs(), 'healthConfidence': 0.9},
          ),
        ],
        manager: manager,
      );
      expect(strategy.hasBriefing, isTrue);
      expect(strategy.briefing!.band, RelationshipHealthBand.steady);
    });
  });

  group('reply_to_user', () {
    test('captures exactly one visible answer', () async {
      await strategy.processToolCalls(
        toolCalls: [
          _call(
            name: RelationshipAgentToolNames.replyToUser,
            args: {'message': 'You last spoke five weeks ago.'},
          ),
          _call(
            name: RelationshipAgentToolNames.replyToUser,
            args: {'message': 'Second answer.'},
            id: 'call-2',
          ),
        ],
        manager: manager,
      );
      expect(strategy.replyToUser, 'You last spoke five weeks ago.');
      expect(lastResponse(), contains('at most once'));
    });
  });

  group('create_relationship_ad', () {
    test('accumulates the brief with the calm default accent', () async {
      await strategy.processToolCalls(
        toolCalls: [
          _call(
            name: RelationshipAgentToolNames.createRelationshipAd,
            args: {
              'headline': "Check in with Anna — it's been 5 weeks.",
              'tagline': 'Last time: her job search.',
              'tone': 'nudge',
              'animation': 'steady',
            },
          ),
        ],
        manager: manager,
      );
      final ad = strategy.createdAds.single;
      expect(ad.brief.headline, contains('5 weeks'));
      expect(ad.brief.accent, NudgeBannerAccent.calm);
      expect(ad.brief.tagline, 'Last time: her job search.');
    });

    test(
      'rejects a second create in-conversation — only one banner can '
      'persist per wake, so a repeat must not be confirmed as queued',
      () async {
        await strategy.processToolCalls(
          toolCalls: [
            _call(
              name: RelationshipAgentToolNames.createRelationshipAd,
              args: {
                'headline': 'Call Anna.',
                'tone': 'nudge',
                'animation': 'steady',
              },
            ),
            _call(
              name: RelationshipAgentToolNames.createRelationshipAd,
              args: {
                'headline': 'A second, silently-dropped banner.',
                'tone': 'nudge',
                'animation': 'steady',
              },
              id: 'call-2',
            ),
          ],
          manager: manager,
        );
        expect(strategy.createdAds, hasLength(1));
        expect(strategy.createdAds.single.brief.headline, 'Call Anna.');
        expect(lastResponse(), contains('at most once'));
      },
    );

    test(
      'rejects a banner while the cadence is not due — the refresh wake a '
      'check-in arms must not chide about someone just contacted',
      () async {
        final notDue = RelationshipAgentStrategy(
          domainLogger: MockDomainLogger(),
          syncService: syncService,
          agentId: 'relationship_agent:person-1',
          threadId: 'thread-1',
          runKey: 'run-1',
          activeAdIds: const {},
          bannerAllowed: false,
        );

        await notDue.processToolCalls(
          toolCalls: [
            _call(
              name: RelationshipAgentToolNames.createRelationshipAd,
              args: {
                'headline': 'Check in with Anna soon.',
                'tone': 'nudge',
                'animation': 'steady',
              },
            ),
          ],
          manager: manager,
        );

        expect(notDue.createdAds, isEmpty);
        expect(lastResponse(), contains('only allowed while the cadence is'));
      },
    );

    test('rejects a missing headline or foreign preset', () async {
      await strategy.processToolCalls(
        toolCalls: [
          _call(
            name: RelationshipAgentToolNames.createRelationshipAd,
            args: {'headline': '', 'tone': 'nudge', 'animation': 'steady'},
          ),
          _call(
            name: RelationshipAgentToolNames.createRelationshipAd,
            args: {
              'headline': 'Call Anna.',
              'tone': 'sarcastic',
              'animation': 'steady',
            },
            id: 'call-2',
          ),
        ],
        manager: manager,
      );
      expect(strategy.createdAds, isEmpty);
    });
  });

  group('snooze_relationship_ad', () {
    test('accumulates a valid snooze of an active banner', () async {
      await withClock(Clock.fixed(DateTime.utc(2026, 8, 16, 12)), () async {
        await strategy.processToolCalls(
          toolCalls: [
            _call(
              name: RelationshipAgentToolNames.snoozeRelationshipAd,
              args: {
                'adId': 'ad-live',
                'until': '2026-08-16T18:00:00+02:00',
                'reason': 'meeting all afternoon',
              },
            ),
          ],
          manager: manager,
        );
        final snooze = strategy.snoozeRequests.single;
        expect(snooze.adId, 'ad-live');
        expect(snooze.until, DateTime.utc(2026, 8, 16, 16));
        expect(snooze.returnUtcOffsetMinutes, 120);
      });
    });

    test(
      'rejects a past instant, a missing offset, and a non-active id',
      () async {
        await withClock(Clock.fixed(DateTime.utc(2026, 8, 16, 12)), () async {
          await strategy.processToolCalls(
            toolCalls: [
              _call(
                name: RelationshipAgentToolNames.snoozeRelationshipAd,
                args: {
                  'adId': 'ad-live',
                  'until': '2026-08-16T10:00:00Z',
                  'reason': 'past',
                },
              ),
              _call(
                name: RelationshipAgentToolNames.snoozeRelationshipAd,
                args: {
                  'adId': 'ad-live',
                  'until': '2026-08-16T18:00:00',
                  'reason': 'zone-free',
                },
                id: 'call-2',
              ),
              _call(
                name: RelationshipAgentToolNames.snoozeRelationshipAd,
                args: {
                  'adId': 'ad-unknown',
                  'until': '2026-08-16T18:00:00Z',
                  'reason': 'foreign id',
                },
                id: 'call-3',
              ),
            ],
            manager: manager,
          );
          expect(strategy.snoozeRequests, isEmpty);
        });
      },
    );

    test(
      'an identical repeated snooze is deduplicated, not queued twice',
      () async {
        await withClock(Clock.fixed(DateTime.utc(2026, 8, 16, 12)), () async {
          final call = _call(
            name: RelationshipAgentToolNames.snoozeRelationshipAd,
            args: {
              'adId': 'ad-live',
              'until': '2026-08-16T18:00:00+02:00',
              'reason': 'meeting all afternoon',
            },
          );
          await strategy.processToolCalls(
            toolCalls: [call, call],
            manager: manager,
          );
          expect(strategy.snoozeRequests, hasLength(1));
        });
      },
    );
  });

  test('the conversation contract: continue while the manager can, and '
      'never nag for output via a continuation prompt', () {
    when(manager.canContinue).thenReturn(true);
    expect(strategy.shouldContinue(manager), isTrue);
    when(manager.canContinue).thenReturn(false);
    expect(strategy.shouldContinue(manager), isFalse);
    expect(strategy.getContinuationPrompt(manager), isNull);
  });

  test('an empty reply_to_user is rejected — a blank visible turn is '
      'worse than none', () async {
    await strategy.processToolCalls(
      toolCalls: [
        _call(
          name: RelationshipAgentToolNames.replyToUser,
          args: {'message': '   '},
        ),
      ],
      manager: manager,
    );
    expect(strategy.replyToUser, isNull);
    expect(lastResponse(), contains('non-empty message'));
  });

  test('an unknown tool and malformed arguments are rejected without '
      'derailing the wake', () async {
    await strategy.processToolCalls(
      toolCalls: [
        _call(name: 'delete_relationship', args: {'id': 'person-1'}),
        const ChatCompletionMessageToolCall(
          id: 'call-2',
          type: ChatCompletionMessageToolCallType.function,
          function: ChatCompletionMessageFunctionCall(
            name: RelationshipAgentToolNames.replyToUser,
            arguments: 'not json',
          ),
        ),
      ],
      manager: manager,
    );
    expect(strategy.replyToUser, isNull);
    expect(strategy.createdAds, isEmpty);
    verify(
      () => domainLogger.log(
        LogDomain.agentWorkflow,
        any(
          that: allOf(
            contains('Failed to parse tool call arguments'),
            contains('errorType=FormatException'),
          ),
        ),
        subDomain: 'RelationshipAgentStrategy',
        level: InsightLevel.warn,
      ),
    ).called(1);
    verifyNever(
      () => domainLogger.error(
        any(),
        any(),
        stackTrace: any(named: 'stackTrace'),
        subDomain: any(named: 'subDomain'),
        message: any(named: 'message'),
      ),
    );
  });

  test('recordFinalResponse keeps the last assistant text as the fallback '
      'reply carrier', () {
    strategy
      ..recordFinalResponse('')
      ..recordFinalResponse('Visible fallback.');
    expect(strategy.finalResponse, 'Visible fallback.');
  });
}
