import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:openai_dart/openai_dart.dart';

/// Exercise the SDK's real serialization and SSE parser without network I/O.
/// Both listeners must see the same ordered deltas from a single request.
Future<Map<String, dynamic>> captureChatRequest(
  Stream<ChatStreamEvent> Function() generate, {
  required String baseUrl,
  required String apiKey,
  required String model,
}) async {
  final requests = <http.Request>[];
  final transport = MockClient((request) async {
    requests.add(request);
    final events = [
      for (final text in ['Hello', ' world'])
        'data: ${jsonEncode({
          'id': 'chatcmpl-test',
          'object': 'chat.completion.chunk',
          'created': 1710500000,
          'model': model,
          'choices': [
            {
              'index': 0,
              'delta': {'content': text},
            },
          ],
        })}',
      'data: [DONE]',
    ];
    return http.Response(
      '${events.join('\n\n')}\n\n',
      200,
      headers: {'content-type': 'text/event-stream'},
    );
  });
  addTearDown(transport.close);

  await http.runWithClient(() async {
    final stream = generate();
    final listeners = await Future.wait([stream.toList(), stream.toList()]);
    for (final events in listeners) {
      expect(events.map((event) => event.textDelta), ['Hello', ' world']);
    }
  }, () => transport);

  final request = requests.single;
  expect(request.method, 'POST');
  expect(request.url, Uri.parse('$baseUrl/chat/completions'));
  if (apiKey.isEmpty) {
    expect(request.headers, isNot(contains('authorization')));
  } else {
    expect(request.headers['authorization'], 'Bearer $apiKey');
  }
  final body = jsonDecode(request.body) as Map<String, dynamic>;
  expect(body['stream'], isTrue);
  expect(body['model'], model);
  return body;
}
