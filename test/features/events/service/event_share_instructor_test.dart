import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/events/logic/event_share.dart';
import 'package:lotti/features/events/logic/event_share_edit.dart';
import 'package:lotti/features/events/service/event_share_instructor.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../agents/test_data/ai_config_factories.dart';
import '../../goals/helpers/goal_setup_fixtures.dart';
import '../event_share_fixtures.dart';

final EventShareChoice _opened = EventShareChoice.opening(
  shareSource,
).copyWith(names: {'quay-1': ' The quay '});

({String prompt, EventShareHandles handles}) _asked([
  EventShareSource? source,
]) => editSummaryPrompt(
  'Zoom into the clock',
  source: source ?? shareSource,
  choice: _opened,
);

ToolCall _call(Object? arguments, {String name = editSummaryToolName}) =>
    ToolCall(
      id: 'call',
      type: 'function',
      function: FunctionCall(
        name: name,
        arguments: arguments is String ? arguments : jsonEncode(arguments),
      ),
    );

List<EventShareEdit> _parsed(List<Map<String, Object?>> changes) =>
    parseSummaryEdits(
      [
        _call({'changes': changes}),
      ],
      handles: _asked().handles,
      choice: _opened,
    );

void main() {
  setUpAll(registerAllFallbackValues);

  group('what the model is given', () {
    test('is names, times and handles, in the order of the stops', () {
      final (:prompt, :handles) = _asked();
      expect(jsonDecode(prompt), {
        'stops': [
          {
            'stop': 'S1',
            'name': 'The quay',
            'time': '16:05',
            'photos': [
              {'photo': 'P1', 'time': '16:05', 'in': true},
              {'photo': 'P2', 'time': '16:05', 'in': true},
            ],
            'texts': [
              {'text': 'T1', 'time': '16:05', 'in': true},
            ],
          },
          {
            'stop': 'S2',
            'time': '17:30',
            'photos': [
              {'photo': 'P3', 'time': '17:30', 'in': true},
            ],
            'texts': [
              {'text': 'T2', 'time': '16:05', 'in': false},
            ],
          },
          {
            'stop': 'S3',
            'time': '20:10',
            'photos': [
              {'photo': 'P4', 'time': '20:10', 'in': true},
            ],
            'texts': <Object>[],
          },
          {
            'stop': 'S4',
            'time': '16:05',
            'photos': [
              {'photo': 'P5', 'time': '16:05', 'in': false},
            ],
            'texts': [
              {'text': 'T3', 'time': '16:05', 'in': false},
            ],
          },
        ],
        'map': true,
        'report': true,
        'people': false,
        'said': 'Zoom into the clock',
      });
      expect(handles.photos['P3'], 'square-2');
      expect(handles.stops['S2'], 'square-1');
    });

    test('says nothing of a private entry, and not that there is one', () {
      final source = EventShareSource(
        title: 'Gala',
        when: 'Thu',
        stops: [
          EventShareStop([
            shareItem('secret-1', photo: true, isPrivate: true, time: '03:33'),
            shareItem('open-1', photo: true, time: '04:44'),
            shareItem('secret-2', text: 'Hush.', isPrivate: true),
          ]),
          EventShareStop([
            shareItem('secret-3', photo: true, isPrivate: true, time: '05:55'),
          ]),
        ],
      );
      final (:prompt, :handles) = _asked(source);
      expect(handles.photos, {'P1': 'open-1'});
      expect(handles.texts, isEmpty);
      expect(handles.stops, hasLength(1));
      expect(prompt, contains('04:44'));
      expect(prompt, isNot(contains('03:33')));
      expect(prompt, isNot(contains('05:55')));
    });

    test('holds no words, place, title, name or id of an entry', () {
      final source = EventShareSource(
        title: 'Waddle Launch Gala',
        when: 'Thu, 16 Jul 2026',
        report: 'The band was early.',
        people: 'Pip, Oona',
        stops: [
          EventShareStop([
            shareItem(
              'quay-1',
              photo: true,
              place: quay,
              caption: 'Three penguins on a quay.',
              text: 'Crates were late.',
            ),
          ]),
        ],
      );
      final (:prompt, handles: _) = _asked(source);
      for (final secret in [
        'Waddle',
        '16 Jul',
        'band',
        'Pip',
        'penguins',
        'Crates',
        'quay-1',
        '53.17',
        '.jpg',
      ]) {
        expect(prompt, isNot(contains(secret)));
      }
    });
  });

  group('what the model asks for', () {
    test('is told by the handles it was given', () {
      final edits = _parsed([
        {
          'action': 'show_photos',
          'photos': ['P5', 'P99'],
        },
        {
          'action': 'hide_photos',
          'photos': ['P1', 'P2'],
        },
        {
          'action': 'show_texts',
          'texts': ['T2'],
        },
        {
          'action': 'hide_texts',
          'texts': ['T1', 7],
        },
        {
          'action': 'zoom_into_photo',
          'photos': ['P1'],
          'spot': ' the clock ',
        },
        {
          'action': 'crop_photo',
          'photos': ['P4'],
        },
        {
          'action': 'show_whole_photo',
          'photos': ['P2'],
        },
        {
          'action': 'show_caption',
          'photos': ['P3', 'P4'],
        },
        {
          'action': 'hide_caption',
          'photos': ['P3'],
        },
      ]);
      expect(edits, hasLength(10));
      expect(
        [for (final it in edits.whereType<TickPhotos>()) (it.on, it.ids.first)],
        [(true, 'later-1'), (false, 'quay-1')],
      );
      expect((edits.first as TickPhotos).ids, {'later-1'});
      expect(
        [for (final it in edits.whereType<TickTexts>()) (it.on, it.ids.single)],
        [(true, 'square-said'), (false, 'quay-note')],
      );
      expect(
        [
          for (final it in edits.whereType<FramePhoto>())
            (it.id, it.isCrop, it.name, it.window),
        ],
        // Where it is on the photo is not for the model to say.
        [('quay-1', false, 'the clock', null), ('hall-1', true, '', null)],
      );
      expect(edits.whereType<ShowWhole>().single.id, 'quay-2');
      expect(
        [for (final it in edits.whereType<ShowCaption>()) (it.id, it.on)],
        [('square-2', true), ('hall-1', true), ('square-2', false)],
      );
    });

    test('switches', () {
      final edits = _parsed([
        for (final action in [
          'show_map',
          'hide_map',
          'show_report',
          'hide_report',
          'show_people',
          'hide_people',
        ])
          {'action': action},
      ]);
      expect(
        [
          for (final it in edits)
            switch (it) {
              ShowMap(:final on) => ('map', on),
              ShowReport(:final on) => ('report', on),
              ShowPeople(:final on) => ('people', on),
              _ => null,
            },
        ],
        [
          ('map', true),
          ('map', false),
          ('report', true),
          ('report', false),
          ('people', true),
          ('people', false),
        ],
      );
    });

    test('moves a stop that is there', () {
      final moves = _parsed([
        {'action': 'move_stop', 'stop': 'S3', 'before': 'S1'},
        {'action': 'move_stop', 'stop': 'S1', 'before': ''},
        {'action': 'move_stop', 'stop': 'S1', 'before': 'S9'},
        {'action': 'move_stop', 'stop': 'S9'},
      ]).cast<MoveStop>();
      expect(
        [for (final it in moves) (it.id, it.before)],
        [('hall-1', 'quay-1'), ('quay-1', null)],
      );
    });

    test('is a question where it is not clear which photo', () {
      final asks = _parsed([
        {
          'action': 'zoom_into_photo',
          'photos': ['P1', 'P4'],
          'unclear': true,
          'spot': 'the clock',
        },
        {'action': 'hide_photos', 'photos': <String>[], 'unclear': true},
        {'action': 'show_caption'},
      ]).cast<AskWhichPhoto>();
      expect(asks.first.candidates, ['quay-1', 'hall-1']);
      final then = asks.first.then('hall-1') as FramePhoto;
      expect((then.id, then.name), ('hall-1', 'the clock'));
      // Any of those that are in.
      expect(asks[1].candidates, ['quay-1', 'quay-2', 'square-2', 'hall-1']);
      expect((asks[1].then('quay-2') as TickPhotos).ids, {'quay-2'});
      expect(asks, hasLength(3));
    });

    test('with nothing in, any of all photos can be meant', () {
      final ask =
          parseSummaryEdits(
                [
                  _call({
                    'changes': [
                      {'action': 'crop_photo'},
                    ],
                  }),
                ],
                handles: _asked().handles,
                choice: const EventShareChoice(),
              ).single
              as AskWhichPhoto;
      expect(ask.candidates, hasLength(5));
    });

    test('is nothing where a handle was made up', () {
      expect(
        _parsed([
          {
            'action': 'zoom_into_photo',
            'photos': ['P77'],
          },
        ]),
        isEmpty,
      );
    });

    test('is nothing where it makes no sense', () {
      for (final call in [
        _call('{"changes": ['),
        _call([1]),
        _call({'changes': 'all'}),
        _call({
          'changes': [
            'all',
            {'action': 'fly'},
          ],
        }),
        _call({
          'changes': [
            {'action': 'show_map'},
          ],
        }, name: 'other'),
      ]) {
        expect(
          parseSummaryEdits(
            [call],
            handles: _asked().handles,
            choice: _opened,
          ),
          isEmpty,
        );
      }
    });
  });

  group('the call', () {
    final model = testAiModel().copyWith(supportsFunctionCalling: true);
    final provider = testInferenceProvider();
    late MockCloudInferenceRepository repository;

    EventShareInstructor instructor(ResolvedProfile? profile) =>
        EventShareInstructor(
          repository: repository,
          resolveProfile: (eventId) async => profile,
          categoryOf: (eventId) async => 'galas',
        );
    ResolvedProfile profile({AiConfigModel? thinking}) => ResolvedProfile(
      thinkingModelId: 'penguin-1',
      thinkingProvider: provider,
      thinkingModel: thinking ?? model,
    );
    Future<List<EventShareEdit>?> ask(EventShareInstructor instructor) =>
        instructor.editsFor(
          'Leave out the map',
          eventId: 'gala',
          source: shareSource,
          choice: _opened,
        );

    setUp(() => repository = MockCloudInferenceRepository());

    test('goes to the model of the event, with its one tool', () async {
      final sent = stubGoalSetupToolCall(repository, editSummaryToolName, {
        'changes': [
          {'action': 'hide_map'},
        ],
      });
      final edits = await ask(instructor(profile()));
      expect((edits!.single as ShowMap).on, isFalse);
      expect(sent.single.system, editSummarySystemMessage);
      expect(
        jsonDecode(sent.single.prompt),
        containsPair('said', 'Leave out the map'),
      );
      verify(
        () => repository.generate(
          any(),
          model: 'penguin-1',
          temperature: any(named: 'temperature'),
          baseUrl: provider.baseUrl,
          apiKey: provider.apiKey,
          systemMessage: any(named: 'systemMessage'),
          maxCompletionTokens: any(named: 'maxCompletionTokens'),
          provider: provider,
          tools: [editSummaryTool],
          toolChoice: any(named: 'toolChoice', that: isNotNull),
          geminiThinkingMode: any(named: 'geminiThinkingMode'),
          reasoningEffort: any(named: 'reasoningEffort'),
          impactCollector: any(named: 'impactCollector'),
        ),
      ).called(1);
    });

    test('is not made without a model that can use a tool', () async {
      expect(await ask(instructor(null)), isNull);
      expect(
        await ask(
          instructor(
            profile(thinking: model.copyWith(supportsFunctionCalling: false)),
          ),
        ),
        isNull,
      );
      verifyZeroInteractions(repository);
    });
  });
}
