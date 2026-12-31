import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/agents/workflow/agent_prompt_cache_key.dart';

import '../test_data/ai_config_factories.dart';

void main() {
  final mistral = testInferenceProvider(
    inferenceProviderType: InferenceProviderType.mistral,
  );

  Future<String?> key({
    String host = 'host-one',
    String? profile = 'profile-one',
    String agent = 'daily-planner',
    AiConfigInferenceProvider? provider,
  }) => agentPromptCacheKey(
    localHost: () async => host,
    provider: provider ?? mistral,
    profileId: profile,
    agentId: agent,
  );

  test('the same route survives renames and credential rotation', () async {
    final original = await key();
    expect(original, matches(r'^[a-f0-9]{64}$'));
    expect(
      await key(
        provider: mistral.copyWith(name: 'renamed', apiKey: 'rotated'),
      ),
      original,
    );
  });

  test('separates worlds, inference profiles, providers and agents', () async {
    final scopes = {
      await key(),
      await key(host: 'guest-host'),
      await key(profile: 'profile-two'),
      await key(profile: null),
      await key(provider: mistral.copyWith(id: 'another-provider')),
      await key(agent: 'another-agent'),
    };
    expect(scopes, hasLength(6));
    expect(scopes, isNot(contains(null)));
  });

  test('other routes skip even the host lookup', () async {
    var lookups = 0;
    for (final type in InferenceProviderType.values) {
      if (type.speaksMistral) continue;
      expect(
        await agentPromptCacheKey(
          localHost: () async {
            lookups++;
            return 'host';
          },
          provider: mistral.copyWith(inferenceProviderType: type),
          profileId: null,
          agentId: 'agent',
        ),
        isNull,
      );
    }
    expect(lookups, 0);
  });

  test('a missing host leaves the request unkeyed', () async {
    expect(await key(host: ''), isNull);
    expect(
      await agentPromptCacheKey(
        localHost: () async => throw StateError('unavailable'),
        provider: mistral,
        profileId: null,
        agentId: 'agent',
      ),
      isNull,
    );
  });

  test("the account's AI shares prompts as Mistral does", () async {
    expect(
      await key(
        provider: mistral.copyWith(
          inferenceProviderType: InferenceProviderType.lotti,
        ),
      ),
      await key(),
    );
    expect(await key(), isNotNull);
  });
}
