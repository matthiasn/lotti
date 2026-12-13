import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'request_prefix.dart';

void main() {
  RequestSnapshot snapshot(
    String text, {
    String system = 'must stay secret',
    RequestRoute route = RequestRoute.logical,
    String requestId = 'transport-1',
    String? tool,
    int temperature = 1,
  }) => RequestSnapshot.fromBody(route, {
    'requestId': requestId,
    'apiKey': 'api-secret',
    'prompt_cache_key': requestId,
    'messages': [
      {'role': 'system', 'content': system},
      {'role': 'user', 'content': text},
    ],
    'temperature': temperature,
    if (tool != null) 'tools': [tool],
  });

  test('compares bytes inside a multibyte character without decoding', () {
    expect(commonPrefixBytes(utf8.encode('🐧é'), utf8.encode('🐧è')), 5);
    expect(commonPrefixBytes([1], [1, 2]), 1);
    expect(commonPrefixBytes([2], [1, 2]), 0);
    final first = snapshot('🐧é');
    final pair = snapshot('🐧è').compare(first, RequestPhase.opening);
    expect(pair.firstChanged, RequestSection.messages);
    final json = jsonEncode({
      'messages': [
        {'role': 'system', 'content': 'must stay secret'},
        {'role': 'user', 'content': '🐧é'},
      ],
      'temperature': 1,
    });
    expect(pair.bytes, utf8.encode(json).length);
    expect(pair.sharedBytes, utf8.encode(json.split('é').first).length + 1);
  });

  test('transport variation is ignored, ordered sections are measured', () {
    final initial = snapshot('data');
    final same = snapshot(
      'data',
      requestId: 'other',
    ).compare(initial, RequestPhase.opening);
    expect(same.sharedBytes, initial.bytes);
    expect(same.firstChanged, isNull);
    final next = snapshot('data', tool: 'update');
    final added = next.compare(initial, RequestPhase.opening);
    expect(added.firstChanged, RequestSection.tools);
    expect(added.sections[RequestSection.tools]?.previousBytes, 0);
    expect(
      initial.compare(next, RequestPhase.opening).firstChanged,
      RequestSection.tools,
    );
    expect(
      snapshot(
        'data',
        system: 'changed',
      ).compare(initial, RequestPhase.opening).firstChanged,
      RequestSection.system,
    );
    expect(
      snapshot(
        'data',
        temperature: 2,
      ).compare(initial, RequestPhase.opening).firstChanged,
      RequestSection.settings,
    );
    expect(
      () => snapshot(
        'data',
        route: RequestRoute.gemini,
      ).compare(initial, RequestPhase.opening),
      throwsArgumentError,
    );
    final order = RequestSnapshot.fromBody(RequestRoute.logical, {
      'tools': ['a', 'b'],
      'messages': <Object>[],
    });
    for (final body in [
      {
        'messages': <Object>[],
        'tools': ['a', 'b'],
      },
      {
        'tools': ['b', 'a'],
        'messages': <Object>[],
      },
      {'messages': <Object>[]},
    ]) {
      final current = RequestSnapshot.fromBody(RequestRoute.logical, body);
      expect(
        current.compare(order, RequestPhase.opening).sharedBytes,
        lessThan(order.bytes),
      );
      expect(
        current.compare(order, RequestPhase.opening).firstChanged,
        isNotNull,
      );
    }
  });

  test('skips do not affect baselines and auxiliary sends stay separate', () {
    final series = RequestSeries();
    RequestComparison send(
      String input,
      RequestPhase phase, {
      String conversation = 'conversation-secret',
      String fixture = 'fixture-secret',
      String agent = 'agent-secret',
      String model = 'model-secret',
      RequestRoute route = RequestRoute.logical,
    }) => series.record(
      snapshot(input, route: route),
      model: model,
      fixture: fixture,
      agent: agent,
      conversation: conversation,
      phase: phase,
    );
    const open = RequestPhase.opening;
    const follow = RequestPhase.continuation;
    final first = send('user-secret', open);
    expect(first.sharedBytes, isNull);
    final second = send('user-secret plus', follow);
    expect(second.previousBytes, first.bytes);
    expect(send('retry', RequestPhase.retry).previousBytes, second.bytes);
    expect(send('orphan', follow, conversation: 'other').sharedBytes, isNull);
    final editor = send(
      'editor',
      RequestPhase.editor,
      conversation: 'isolated',
    );
    expect(editor.sharedBytes, isNull);
    expect(
      send('fix', RequestPhase.repair, conversation: 'isolated').previousBytes,
      editor.bytes,
    );
    expect(
      send('fold', RequestPhase.fold, conversation: 'summarizer').sharedBytes,
      isNull,
    );
    series.skipWake();
    expect(
      send('user-secret', open, conversation: 'new').sharedBytes,
      first.bytes,
    );
    expect(send('user-secret', open, model: 'other').sharedBytes, isNull);
    expect(send('user-secret', open, agent: 'other').sharedBytes, isNull);
    expect(send('user-secret', open, fixture: 'other').sharedBytes, isNull);
    expect(
      send('user-secret', open, route: RequestRoute.mistral).sharedBytes,
      isNull,
    );
    final report = series.toJson();
    expect(report['requests'], 12);
    expect(report['skippedWakes'], 1);
    expect(report['matched'], 4);
    expect(jsonEncode(report), isNot(contains('secret')));
  });
}
