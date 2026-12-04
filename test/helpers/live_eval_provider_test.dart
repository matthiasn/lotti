import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';

import 'live_eval_provider.dart';

void main() {
  AiConfigInferenceProvider read(
    Map<String, String> environment, {
    InferenceProviderType defaultType = InferenceProviderType.melious,
  }) => liveEvalProvider(
    'X_EVAL',
    defaultType: defaultType,
    environment: environment,
  );

  test('with nothing set it is the default type at its default address, '
      'without a key', () {
    final provider = read({});

    expect(provider.inferenceProviderType, InferenceProviderType.melious);
    expect(
      provider.baseUrl,
      ProviderConfig.defaultBaseUrls[InferenceProviderType.melious],
    );
    expect(provider.apiKey, isEmpty);
    expect(
      read({}, defaultType: InferenceProviderType.omlx).inferenceProviderType,
      InferenceProviderType.omlx,
    );
  });

  test('the harness names its provider before the setting for every '
      'harness, and that before the default', () {
    const everywhere = {
      'LOTTI_EVAL_PROVIDER_TYPE': 'mistral',
      'LOTTI_EVAL_BASE_URL': 'https://everywhere.example/v1',
      'LOTTI_EVAL_API_KEY': 'key-everywhere',
    };
    final shared = read(everywhere);
    expect(shared.inferenceProviderType, InferenceProviderType.mistral);
    expect(shared.baseUrl, 'https://everywhere.example/v1');
    expect(shared.apiKey, 'key-everywhere');

    final own = read({
      ...everywhere,
      'X_EVAL_PROVIDER_TYPE': 'openRouter',
      'X_EVAL_BASE_URL': 'http://127.0.0.1:9000/v1',
      'X_EVAL_API_KEY': 'key-own',
    });
    expect(own.inferenceProviderType, InferenceProviderType.openRouter);
    expect(own.baseUrl, 'http://127.0.0.1:9000/v1');
    expect(own.apiKey, 'key-own');
  });

  test('a provider brings its own key and address: the variables named '
      'after its type, and never those of another provider', () {
    const keys = {
      'MELIOUS_API_KEY': 'key-melious',
      'MELIOUS_BASE_URL': 'https://melious.example/v1',
      'MISTRAL_API_KEY': 'key-mistral',
      'OPEN_ROUTER_API_KEY': 'key-open-router',
    };

    final mistral = read({...keys, 'X_EVAL_PROVIDER_TYPE': 'mistral'});
    expect(mistral.apiKey, 'key-mistral');
    expect(
      mistral.baseUrl,
      ProviderConfig.defaultBaseUrls[InferenceProviderType.mistral],
    );

    final melious = read(keys);
    expect(melious.apiKey, 'key-melious');
    expect(melious.baseUrl, 'https://melious.example/v1');

    // A two-word type is spelled in upper snake case.
    expect(
      read({...keys, 'X_EVAL_PROVIDER_TYPE': 'openRouter'}).apiKey,
      'key-open-router',
    );
  });

  test('a blank setting is no setting', () {
    final provider = read({
      'X_EVAL_PROVIDER_TYPE': '  ',
      'X_EVAL_API_KEY': '',
      'LOTTI_EVAL_API_KEY': 'key-everywhere',
    });

    expect(provider.inferenceProviderType, InferenceProviderType.melious);
    expect(provider.apiKey, 'key-everywhere');
  });

  test('an unknown type fails, naming the variable it came from', () {
    expect(
      () => read({'X_EVAL_PROVIDER_TYPE': 'hologram'}),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          'Unknown X_EVAL_PROVIDER_TYPE "hologram".',
        ),
      ),
    );
    expect(
      () => read({'LOTTI_EVAL_PROVIDER_TYPE': 'hologram'}),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('LOTTI_EVAL_PROVIDER_TYPE'),
        ),
      ),
    );
  });

  test('a key is missing only for a provider that takes one', () {
    // A hosted provider without a key cannot run.
    expect(
      liveEvalKeyMissing(read({'X_EVAL_PROVIDER_TYPE': 'mistral'})),
      isTrue,
    );
    expect(
      liveEvalKeyMissing(
        read({'X_EVAL_PROVIDER_TYPE': 'mistral', 'MISTRAL_API_KEY': 'k'}),
      ),
      isFalse,
    );
    // A local server that takes no key starts without one.
    expect(
      liveEvalKeyMissing(read({'X_EVAL_PROVIDER_TYPE': 'ollama'})),
      isFalse,
    );
  });
}
