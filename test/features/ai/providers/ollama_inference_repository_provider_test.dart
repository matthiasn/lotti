import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/providers/ollama_inference_repository_provider.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../test_utils.dart';

void main() {
  test('the shared client stays open until container disposal', () {
    final client = MockHttpClient();
    final container = ProviderContainer();
    try {
      final first = http.runWithClient(
        () => container.read(httpClientProvider),
        () => client,
      );
      expect(first, same(client));
      expect(container.read(httpClientProvider), same(first));
      verifyNever(client.close);
    } finally {
      container.dispose();
    }
    verify(client.close).called(1);
  });

  test('the cached repository sends chat through the shared client', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      return http.Response(
        '{"message":{"content":"Local reply"},"done":true}\n',
        200,
      );
    });
    addTearDown(client.close);
    final container = ProviderContainer(
      overrides: [httpClientProvider.overrideWithValue(client)],
    );
    addTearDown(container.dispose);
    final repository = container.read(ollamaInferenceRepositoryProvider);
    expect(container.read(ollamaInferenceRepositoryProvider), same(repository));

    final result = await repository
        .generateText(
          prompt: 'Question',
          model: 'llama2',
          temperature: 0.4,
          systemMessage: 'Be brief',
          provider: AiTestDataFactory.createTestProvider(
            type: InferenceProviderType.ollama,
            baseUrl: 'http://ollama.invalid:11434',
            apiKey: '',
          ),
        )
        .toList();

    expect(result.single.textDelta, 'Local reply');
    final request = requests.single;
    expect(request.url, Uri.parse('http://ollama.invalid:11434/api/chat'));
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    expect(body['model'], 'llama2');
    expect(body['messages'], [
      {'role': 'system', 'content': 'Be brief'},
      {'role': 'user', 'content': 'Question'},
    ]);
  });
}
