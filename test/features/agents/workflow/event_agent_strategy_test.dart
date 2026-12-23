import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/database/logging_types.dart';
import 'package:lotti/features/agents/tools/event_language_handler.dart';
import 'package:lotti/features/agents/tools/event_tool_definitions.dart';
import 'package:lotti/features/agents/workflow/episode_paragraph.dart';
import 'package:lotti/features/agents/workflow/event_agent_strategy.dart';
import 'package:lotti/features/agents/workflow/event_duration_evidence.dart';
import 'package:lotti/features/agents/workflow/event_people_directory.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

const _agentId = 'agent-001';
const _threadId = 'thread-001';
const _runKey = 'run-key-001';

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

ToolCall _makeRawToolCall({
  required String name,
  required String rawArguments,
  String id = 'call-1',
}) {
  return ToolCall(
    id: id,
    type: 'function',
    function: FunctionCall(
      name: name,
      arguments: rawArguments,
    ),
  );
}

void main() {
  late MockAgentSyncService mockSyncService;
  late MockConversationManager mockManager;
  late EventAgentStrategy strategy;
  late MockDomainLogger mockDomainLogger;
  late int peopleLoads;
  late Future<EventPeopleDirectory> Function() loadPeople;
  late List<String> languageCalls;
  late Future<EventLanguageResult> Function(String code) setLanguage;
  late Future<bool> Function() hasPendingNote;
  late int followUpLoads;
  late Future<Set<String>> Function() loadFollowUpTitles;
  late Future<EventDurationEvidence> Function() loadDurationEvidence;

  /// Pip is free to suggest; Rocko is with the event already; Oona was
  /// suggested and still waits; Kai was dismissed.
  final directory = EventPeopleDirectory(
    people: const [
      EventKnownPerson(id: 'kai', name: 'Kai'),
      EventKnownPerson(id: 'oona', name: 'Oona'),
      EventKnownPerson(id: 'pip', name: 'Pip Penguin', nickname: 'Pip'),
      EventKnownPerson(id: 'rocko', name: 'Rocko'),
    ],
    withEventIds: {'rocko'},
    suggestedIds: {'oona'},
    dismissedIds: {'kai'},
  );

  setUpAll(registerAllFallbackValues);

  setUp(() {
    mockSyncService = MockAgentSyncService();
    mockManager = MockConversationManager();

    when(() => mockSyncService.upsertEntity(any())).thenAnswer((_) async {});

    mockDomainLogger = MockDomainLogger();
    peopleLoads = 0;
    loadPeople = () async {
      peopleLoads++;
      return directory;
    };
    languageCalls = [];
    hasPendingNote = () async => false;
    followUpLoads = 0;
    loadFollowUpTitles = () async {
      followUpLoads++;
      return {'thank pip for the sardines'};
    };
    loadDurationEvidence = () async => EventDurationEvidence(
      recordings: [
        (
          at: DateTime(2026, 12, 20, 21),
          text: 'The party on the 19th went from three to six.',
        ),
      ],
      photoTimes: const [],
    );
    setLanguage = (code) async => EventLanguageResult(
      success: true,
      didWrite: true,
      message: 'Event language set to "$code".',
    );
    strategy = EventAgentStrategy(
      domainLogger: mockDomainLogger,
      syncService: mockSyncService,
      agentId: _agentId,
      threadId: _threadId,
      runKey: _runKey,
      loadPeople: () => loadPeople(),
      setLanguage: (code) {
        languageCalls.add(code);
        return setLanguage(code);
      },
      hasPendingNote: () => hasPendingNote(),
      loadFollowUpTitles: () => loadFollowUpTitles(),
      loadDurationEvidence: () => loadDurationEvidence(),
      tookPlace: true,
      hadEpisode: false,
    );
  });

  /// Sends one call of [toolName] with [args] and answers what the model
  /// was told.
  Future<String> respond(
    String toolName,
    Map<String, dynamic> args, {
    String id = 'c',
  }) async {
    await strategy.processToolCalls(
      toolCalls: [_makeToolCall(id: id, name: toolName, args: args)],
      manager: mockManager,
    );
    return verify(
          () => mockManager.addToolResponse(
            toolCallId: id,
            response: captureAny(named: 'response'),
          ),
        ).captured.single
        as String;
  }

  group('update_report', () {
    test('accumulates oneLiner, tldr, and content', () async {
      await strategy.processToolCalls(
        toolCalls: [
          _makeToolCall(
            name: EventAgentToolNames.updateReport,
            args: {
              'oneLiner': "Maya's 30th, rooftop at dusk.",
              'tldr': 'A warm rooftop birthday with old friends. 🎂',
              'content': '# The night\nEveryone showed up...',
            },
          ),
        ],
        manager: mockManager,
      );

      expect(strategy.extractReportOneLiner(), "Maya's 30th, rooftop at dusk.");
      expect(
        strategy.extractReportTldr(),
        'A warm rooftop birthday with old friends. 🎂',
      );
      expect(
        strategy.extractReportContent(),
        '# The night\nEveryone showed up...',
      );
      verify(
        () => mockManager.addToolResponse(
          toolCallId: 'call-1',
          response: 'Recap updated successfully.',
        ),
      ).called(1);
    });

    test('keeps the episode, and takes a recap without one', () async {
      Future<void> publish(Map<String, Object?> more) =>
          strategy.processToolCalls(
            toolCalls: [
              _makeToolCall(
                name: EventAgentToolNames.updateReport,
                args: {'oneLiner': 'a', 'tldr': 'b', 'content': 'c', ...more},
              ),
            ],
            manager: mockManager,
          );

      await publish({'episode': ' A Saturday in March,\nin the wrong boots. '});
      expect(
        strategy.extractReportEpisode(),
        'A Saturday in March, in the wrong boots.',
      );
      // The last call of a wake is the one that counts.
      await publish(const {});
      expect(strategy.extractReportContent(), 'c');
      expect(strategy.extractReportEpisode(), isNull);
    });

    EventAgentStrategy telling({
      required bool tookPlace,
      required bool hadEpisode,
    }) => EventAgentStrategy(
      domainLogger: mockDomainLogger,
      syncService: mockSyncService,
      agentId: _agentId,
      threadId: _threadId,
      runKey: _runKey,
      loadPeople: () => loadPeople(),
      setLanguage: (code) => setLanguage(code),
      hasPendingNote: () => hasPendingNote(),
      loadFollowUpTitles: () => loadFollowUpTitles(),
      loadDurationEvidence: () => loadDurationEvidence(),
      tookPlace: tookPlace,
      hadEpisode: hadEpisode,
    );

    Future<void> report(EventAgentStrategy strategy, [String? episode]) =>
        strategy.processToolCalls(
          toolCalls: [
            _makeToolCall(
              name: EventAgentToolNames.updateReport,
              args: {
                'oneLiner': 'a',
                'tldr': 'b',
                'content': 'c',
                'episode': ?episode,
              },
            ),
          ],
          manager: mockManager,
        );

    List<String> answers() => verify(
      () => mockManager.addToolResponse(
        toolCallId: any(named: 'toolCallId'),
        response: captureAny(named: 'response'),
      ),
    ).captured.cast<String>();

    test('asks once for an episode the recap before had', () async {
      final strategy = telling(tookPlace: true, hadEpisode: true);
      await report(strategy);
      expect(answers(), ['Recap updated successfully.']);
      expect(strategy.extractReportContent(), 'c');
      // It gets one more turn for it, and no other when it stays without.
      expect(strategy.getContinuationPrompt(mockManager), episodeMissingPrompt);
      await report(strategy);
      expect(strategy.getContinuationPrompt(mockManager), isNull);
      await report(strategy, 'A Saturday in March.');
      expect(strategy.extractReportEpisode(), 'A Saturday in March.');
      expect(strategy.getContinuationPrompt(mockManager), isNull);
    });

    test('asks for no episode that is there or never was', () async {
      final kept = telling(tookPlace: true, hadEpisode: true);
      await report(kept, 'A Saturday in March.');
      expect(kept.getContinuationPrompt(mockManager), isNull);
      final first = telling(tookPlace: true, hadEpisode: false);
      await report(first);
      expect(first.getContinuationPrompt(mockManager), isNull);
    });

    test('an event that did not take place has no episode', () async {
      final strategy = telling(tookPlace: false, hadEpisode: true);
      await report(strategy, 'A Saturday to come.');
      expect(answers(), ['Recap updated successfully.']);
      expect(strategy.extractReportEpisode(), isNull);
      expect(strategy.extractReportContent(), 'c');
      expect(strategy.getContinuationPrompt(mockManager), isNull);
    });

    for (final missing in EventAgentReportToolArgs.required) {
      test(
        'rejects when "$missing" is blank and keeps the report unset',
        () async {
          final args = {
            'oneLiner': 'tag',
            'tldr': 'summary',
            'content': 'body',
          }..[missing] = '   ';

          await strategy.processToolCalls(
            toolCalls: [
              _makeToolCall(name: EventAgentToolNames.updateReport, args: args),
            ],
            manager: mockManager,
          );

          // No report was published, so a forced-report retry would still fire.
          expect(strategy.extractReportContent(), '');
          final captured =
              verify(
                    () => mockManager.addToolResponse(
                      toolCallId: 'call-1',
                      response: captureAny(named: 'response'),
                    ),
                  ).captured.single
                  as String;
          expect(captured, startsWith('Error:'));
          expect(captured, contains(missing));
        },
      );
    }
  });

  group('record_observations', () {
    test(
      'accepts plain strings and structured items with priority/category',
      () async {
        await strategy.processToolCalls(
          toolCalls: [
            _makeToolCall(
              name: EventAgentToolNames.recordObservations,
              args: {
                'observations': [
                  'send the album link to the group',
                  {
                    'text': 'book the rooftop again next year',
                    'priority': 'notable',
                    'category': 'operational',
                  },
                  {'text': '   '}, // blank → skipped
                ],
              },
            ),
          ],
          manager: mockManager,
        );

        final observations = strategy.extractObservations();
        expect(observations, hasLength(2));
        expect(observations[0].text, 'send the album link to the group');
        expect(observations[0].priority, ObservationPriority.routine);
        expect(observations[1].text, 'book the rooftop again next year');
        expect(observations[1].priority, ObservationPriority.notable);
        expect(observations[1].category, ObservationCategory.operational);
        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-1',
            response: 'Recorded 2 observation(s).',
          ),
        ).called(1);
      },
    );

    test('rejects a non-array observations argument', () async {
      await strategy.processToolCalls(
        toolCalls: [
          _makeToolCall(
            name: EventAgentToolNames.recordObservations,
            args: {'observations': 'not a list'},
          ),
        ],
        manager: mockManager,
      );

      expect(strategy.extractObservations(), isEmpty);
      verify(
        () => mockManager.addToolResponse(
          toolCallId: 'call-1',
          response: 'Error: "observations" must be a non-empty array.',
        ),
      ).called(1);
    });

    test(
      'rejects a non-empty array whose items are all blank/invalid',
      () async {
        await strategy.processToolCalls(
          toolCalls: [
            _makeToolCall(
              name: EventAgentToolNames.recordObservations,
              args: {
                'observations': [
                  '   ',
                  {'text': ''},
                  42, // wrong type
                ],
              },
            ),
          ],
          manager: mockManager,
        );

        // Nothing accepted → reject instead of acknowledging a no-op success.
        expect(strategy.extractObservations(), isEmpty);
        verify(
          () => mockManager.addToolResponse(
            toolCallId: 'call-1',
            response:
                'Error: no valid observations found. '
                'Provide non-empty observation text.',
          ),
        ).called(1);
        verifyNever(
          () => mockManager.addToolResponse(
            toolCallId: 'call-1',
            response: 'Recorded 0 observation(s).',
          ),
        );
      },
    );
  });

  group('suggest_follow_up_task (deferred)', () {
    test('accumulates the proposal and queues it for review', () async {
      await strategy.processToolCalls(
        toolCalls: [
          _makeToolCall(
            name: EventAgentToolNames.suggestFollowUpTask,
            args: {
              'title': 'Share the album with the group',
              'notes': 'Everyone asked for the photos.',
            },
          ),
        ],
        manager: mockManager,
      );

      final deferred = strategy.extractDeferredItems();
      expect(deferred, hasLength(1));
      expect(
        deferred.single['toolName'],
        EventAgentToolNames.suggestFollowUpTask,
      );
      expect(
        (deferred.single['args'] as Map)['title'],
        'Share the album with the group',
      );
      // It is not published as a report — it awaits user review.
      expect(strategy.extractReportContent(), '');
      verify(
        () => mockManager.addToolResponse(
          toolCallId: 'call-1',
          response:
              'Queued the follow-up "Share the album with the group" for '
              'user review.',
        ),
      ).called(1);
    });

    test('refuses a title already linked, awaiting the user or dismissed — '
        'case and spacing aside — queueing nothing', () async {
      final answer = await respond(EventAgentToolNames.suggestFollowUpTask, {
        'title': '  Thank Pip   for the SARDINES ',
      });

      expect(answer, startsWith('Not suggested:'));
      expect(answer, contains('do not suggest it again'));
      expect(strategy.extractDeferredItems(), isEmpty);
    });

    test('refuses the same follow-up twice in one wake, reading the known '
        'titles once', () async {
      await respond(EventAgentToolNames.suggestFollowUpTask, {
        'title': 'Book the next skate',
      }, id: 'a');
      final second = await respond(EventAgentToolNames.suggestFollowUpTask, {
        'title': 'book the next skate',
      }, id: 'b');

      expect(second, contains('already suggested in this wake'));
      expect(strategy.extractDeferredItems(), hasLength(1));
      expect(followUpLoads, 1);
    });

    test('refuses an empty title without reading anything', () async {
      final answer = await respond(EventAgentToolNames.suggestFollowUpTask, {
        'title': '   ',
      });

      expect(answer, 'Error: "title" is required and must not be empty.');
      expect(strategy.extractDeferredItems(), isEmpty);
      expect(followUpLoads, 0);
    });

    test(
      'a failed read refuses, and the next suggestion reads again',
      () async {
        var fail = true;
        loadFollowUpTitles = () async {
          followUpLoads++;
          if (fail) throw StateError('db down');
          return const {};
        };

        final first = await respond(EventAgentToolNames.suggestFollowUpTask, {
          'title': 'Share the album',
        }, id: 'a');
        expect(first, contains('could not be read (StateError)'));
        expect(strategy.extractDeferredItems(), isEmpty);

        fail = false;
        await respond(EventAgentToolNames.suggestFollowUpTask, {
          'title': 'Share the album',
        }, id: 'b');
        expect(strategy.extractDeferredItems(), hasLength(1));
        expect(followUpLoads, 2);
      },
    );
  });

  group('list_event_people', () {
    test('answers the names of the people with the event, from the '
        "wake's one directory read", () async {
      await respond(EventAgentToolNames.listPeople, const {}, id: 'a');
      final answer = await respond(
        EventAgentToolNames.listEventPeople,
        const {},
        id: 'b',
      );

      expect(answer, '- Rocko');
      expect(peopleLoads, 1);
    });

    test('says so when no one is with the event', () async {
      loadPeople = () async => EventPeopleDirectory(
        people: const [EventKnownPerson(id: 'pip', name: 'Pip Penguin')],
      );

      expect(
        await respond(EventAgentToolNames.listEventPeople, const {}),
        'No one is with this event yet.',
      );
    });

    test('a failed read says so', () async {
      loadPeople = () async => throw StateError('db down');

      expect(
        await respond(EventAgentToolNames.listEventPeople, const {}),
        'Error: the people could not be read (StateError).',
      );
    });
  });

  group('list_people', () {
    test('answers the directory, read once per wake', () async {
      for (final id in ['call-1', 'call-2']) {
        await strategy.processToolCalls(
          toolCalls: [
            _makeToolCall(
              id: id,
              name: EventAgentToolNames.listPeople,
              args: const {},
            ),
          ],
          manager: mockManager,
        );
      }

      final responses = verify(
        () => mockManager.addToolResponse(
          toolCallId: any(named: 'toolCallId'),
          response: captureAny(named: 'response'),
        ),
      ).captured.cast<String>();
      expect(responses, hasLength(2));
      expect(responses.first, directory.render());
      expect(responses.first, contains('- pip: Pip Penguin (called "Pip")'));
      expect(peopleLoads, 1);
    });

    test('narrows to a query', () async {
      await strategy.processToolCalls(
        toolCalls: [
          _makeToolCall(
            name: EventAgentToolNames.listPeople,
            args: const {'query': 'pip'},
          ),
        ],
        manager: mockManager,
      );

      verify(
        () => mockManager.addToolResponse(
          toolCallId: 'call-1',
          response: directory.render(query: 'pip'),
        ),
      ).called(1);
    });

    test('a failed read says so, and the next call reads again', () async {
      var fail = true;
      loadPeople = () async {
        peopleLoads++;
        if (fail) throw StateError('db down');
        return directory;
      };

      await strategy.processToolCalls(
        toolCalls: [
          _makeToolCall(name: EventAgentToolNames.listPeople, args: const {}),
        ],
        manager: mockManager,
      );
      verify(
        () => mockManager.addToolResponse(
          toolCallId: 'call-1',
          response: 'Error: the people could not be read (StateError).',
        ),
      ).called(1);

      fail = false;
      await strategy.processToolCalls(
        toolCalls: [
          _makeToolCall(
            id: 'call-2',
            name: EventAgentToolNames.listPeople,
            args: const {},
          ),
        ],
        manager: mockManager,
      );
      verify(
        () => mockManager.addToolResponse(
          toolCallId: 'call-2',
          response: directory.render(),
        ),
      ).called(1);
      expect(peopleLoads, 2);
    });
  });

  group('suggest_person (deferred)', () {
    Future<String> suggest(Map<String, dynamic> args, {String id = 'c'}) async {
      await strategy.processToolCalls(
        toolCalls: [
          _makeToolCall(
            id: id,
            name: EventAgentToolNames.suggestPerson,
            args: args,
          ),
        ],
        manager: mockManager,
      );
      return verify(
            () => mockManager.addToolResponse(
              toolCallId: id,
              response: captureAny(named: 'response'),
            ),
          ).captured.single
          as String;
    }

    test('queues an open person, carrying their name for the row', () async {
      final response = await suggest({
        'personId': ' pip ',
        'mention': 'Pip brought the sardines',
      });

      expect(
        response,
        'Queued the suggestion to add Pip Penguin for user review.',
      );
      expect(strategy.extractDeferredItems(), [
        {
          'toolName': EventAgentToolNames.suggestPerson,
          'args': {
            'personId': 'pip',
            'mention': 'Pip brought the sardines',
            'personName': 'Pip Penguin',
          },
        },
      ]);
    });

    final refusals = {
      'rocko': 'Not suggested: Rocko is already with this event.',
      'oona': 'Not suggested: Oona is already suggested, awaiting the user.',
      'kai':
          'Not suggested: Kai is dismissed by the user for this event — do '
          'not suggest again.',
      'ghost':
          'Error: no person has the id "ghost" — use an id exactly as '
          '`list_people` gave it.',
      '  ': 'Error: "personId" is required — use an id from `list_people`.',
    };
    for (final MapEntry(key: personId, value: refusal) in refusals.entries) {
      test('refuses "$personId", queueing nothing', () async {
        expect(await suggest({'personId': personId}), refusal);
        expect(strategy.extractDeferredItems(), isEmpty);
      });
    }

    test('refuses the same person twice in one wake', () async {
      await suggest({'personId': 'pip'}, id: 'c1');
      final second = await suggest({'personId': 'pip'}, id: 'c2');

      expect(
        second,
        'Not suggested: Pip Penguin is already suggested in this wake.',
      );
      expect(strategy.extractDeferredItems(), hasLength(1));
    });

    test('a failed directory read refuses, queueing nothing', () async {
      loadPeople = () async => throw StateError('db down');

      expect(
        await suggest({'personId': 'pip'}),
        'Error: the people could not be read (StateError).',
      );
      expect(strategy.extractDeferredItems(), isEmpty);
    });
  });

  group('set_event_language', () {
    test(
      'hands the code to the handler and tells the model its answer',
      () async {
        final response = await respond(EventAgentToolNames.setEventLanguage, {
          'languageCode': 'de',
        });

        expect(languageCalls, ['de']);
        expect(response, 'Event language set to "de".');
        // Applied in the conversation, never queued for the user.
        expect(strategy.extractDeferredItems(), isEmpty);
      },
    );

    test('a refused call reaches the model as the refusal', () async {
      setLanguage = (_) async => const EventLanguageResult(
        success: false,
        message: 'Not set: the event has no transcribed voice memo yet.',
      );

      expect(
        await respond(EventAgentToolNames.setEventLanguage, {
          'languageCode': 'de',
        }),
        'Not set: the event has no transcribed voice memo yet.',
      );
    });

    test(
      'a missing code is handed on as empty, for the handler to refuse',
      () async {
        await respond(EventAgentToolNames.setEventLanguage, {});

        expect(languageCalls, ['']);
      },
    );

    test('a handler that throws refuses instead of ending the wake', () async {
      setLanguage = (_) async => throw StateError('db down');

      expect(
        await respond(EventAgentToolNames.setEventLanguage, {
          'languageCode': 'de',
        }),
        'Error: the language could not be set (StateError).',
      );
    });
  });

  group('suggest_note (deferred)', () {
    test('queues the trimmed note for the user to confirm', () async {
      final response = await respond(EventAgentToolNames.suggestNote, {
        'text': '  We skated on the frozen lake until dusk.  ',
      });

      expect(response, 'Queued the note for user review.');
      expect(strategy.extractDeferredItems(), [
        {
          'toolName': EventAgentToolNames.suggestNote,
          'args': {'text': 'We skated on the frozen lake until dusk.'},
        },
      ]);
    });

    test("refuses a note while an earlier wake's note still awaits the "
        'user', () async {
      hasPendingNote = () async => true;

      expect(
        await respond(EventAgentToolNames.suggestNote, {
          'text': 'Another account of the day.',
        }),
        'Not suggested: a note for this event already awaits the user.',
      );
      expect(strategy.extractDeferredItems(), isEmpty);
    });

    test(
      'a failed read of the pending notes refuses, queueing nothing',
      () async {
        hasPendingNote = () async => throw StateError('agent db closed');

        expect(
          await respond(EventAgentToolNames.suggestNote, {
            'text': 'An account of the day.',
          }),
          'Error: the pending suggestions could not be read (StateError).',
        );
        expect(strategy.extractDeferredItems(), isEmpty);
      },
    );

    test('refuses an empty note, queueing nothing', () async {
      expect(
        await respond(EventAgentToolNames.suggestNote, {'text': '   '}),
        'Error: "text" is required and must not be empty.',
      );
      expect(strategy.extractDeferredItems(), isEmpty);
    });

    test('refuses a second note in the same wake', () async {
      await respond(EventAgentToolNames.suggestNote, {
        'text': 'First account of the day.',
      }, id: 'c1');
      final second = await respond(EventAgentToolNames.suggestNote, {
        'text': 'Second account of the day.',
      }, id: 'c2');

      expect(
        second,
        'Not suggested: a note was already suggested in this wake.',
      );
      expect(strategy.extractDeferredItems(), hasLength(1));
    });
  });

  group('suggest_event_duration (deferred)', () {
    const args = {
      'startTime': '2026-12-19T15:00',
      'endTime': '2026-12-19T18:00',
      'firstDay': '2026-12-19',
      'lastDay': '2026-12-19',
      'dateQuote': 'on the 19th',
      'startQuote': 'from three',
      'endQuote': 'to six',
      'rationale': 'You said three to six.',
      // Never taken from the model.
      'statedAt': '2030-01-01T00:00:00.000',
    };

    test('queues what the evidence carries, with when it was said', () async {
      expect(
        await respond(EventAgentToolNames.suggestEventDuration, args),
        'Queued the time for user review.',
      );
      expect(strategy.extractDeferredItems(), [
        {
          'toolName': EventAgentToolNames.suggestEventDuration,
          'args': {
            'startTime': '2026-12-19T15:00:00.000',
            'endTime': '2026-12-19T18:00:00.000',
            'rationale': 'You said three to six.',
            'statedAt': '2026-12-20T21:00:00.000',
          },
        },
      ]);
    });

    test('tells the model why it is refused, queueing nothing', () async {
      expect(
        await respond(EventAgentToolNames.suggestEventDuration, {
          ...args,
          'dateQuote': 'on Christmas Eve',
        }),
        contains('no voice memo of this event says "dateQuote"'),
      );
      expect(strategy.extractDeferredItems(), isEmpty);
      expect(strategy.extractSupersededItems(), isEmpty);
    });

    test('refuses a second time in the same wake', () async {
      await respond(EventAgentToolNames.suggestEventDuration, args, id: 'c1');
      expect(
        await respond(EventAgentToolNames.suggestEventDuration, args, id: 'c2'),
        'Not suggested: a time was already suggested in this wake.',
      );
      expect(strategy.extractDeferredItems(), hasLength(1));
    });

    test('a failed read refuses, queueing nothing', () async {
      loadDurationEvidence = () async => throw StateError('db closed');

      expect(
        await respond(EventAgentToolNames.suggestEventDuration, args),
        "Error: the event's recordings and photos could not be read "
        '(StateError).',
      );
      expect(strategy.extractDeferredItems(), isEmpty);
    });
  });

  group('error handling', () {
    test('responds with an error for an unknown tool', () async {
      await strategy.processToolCalls(
        toolCalls: [
          _makeToolCall(name: 'set_event_cover', args: {'x': 1}),
        ],
        manager: mockManager,
      );

      verify(
        () => mockManager.addToolResponse(
          toolCallId: 'call-1',
          response: 'Error: unknown tool "set_event_cover".',
        ),
      ).called(1);
    });

    test('responds with an error for unparseable arguments', () async {
      await strategy.processToolCalls(
        toolCalls: [
          _makeRawToolCall(
            name: EventAgentToolNames.updateReport,
            rawArguments: 'not json at all',
          ),
        ],
        manager: mockManager,
      );

      final captured =
          verify(
                () => mockManager.addToolResponse(
                  toolCallId: 'call-1',
                  response: captureAny(named: 'response'),
                ),
              ).captured.single
              as String;
      expect(captured, contains('invalid arguments format'));
      expect(strategy.extractReportContent(), '');
      verify(
        () => mockDomainLogger.log(
          LogDomain.agentWorkflow,
          any(
            that: allOf(
              contains('Failed to parse tool call arguments'),
              contains('errorType=FormatException'),
            ),
          ),
          subDomain: 'EventAgentStrategy',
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
  });

  group('continuation + final response', () {
    test('asks for the report until one is published, then stops', () async {
      expect(
        strategy.getContinuationPrompt(mockManager),
        contains('update_report'),
      );

      await strategy.processToolCalls(
        toolCalls: [
          _makeToolCall(
            name: EventAgentToolNames.updateReport,
            args: {'oneLiner': 'a', 'tldr': 'b', 'content': 'c'},
          ),
        ],
        manager: mockManager,
      );

      expect(strategy.getContinuationPrompt(mockManager), isNull);
    });

    test('records a non-empty final response', () {
      strategy.recordFinalResponse('');
      expect(strategy.finalResponse, isNull);
      strategy.recordFinalResponse('done narrating');
      expect(strategy.finalResponse, 'done narrating');
    });

    test('shouldContinue delegates to the manager', () {
      when(() => mockManager.canContinue()).thenReturn(true);
      expect(strategy.shouldContinue(mockManager), isTrue);

      when(() => mockManager.canContinue()).thenReturn(false);
      expect(strategy.shouldContinue(mockManager), isFalse);
    });
  });
}
