import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/constants/provider_config.dart';

void main() {
  for (final (type, name) in [
    (InferenceProviderType.sherpa, 'sherpa-onnx'),
    (InferenceProviderType.tinyAsr, 'TinyASR'),
  ]) {
    test('$name defaults to its name and an empty endpoint', () {
      expect(ProviderConfig.defaultBaseUrls[type], '');
      expect(ProviderConfig.defaultNames[type], name);
    });

    test('$name is usable without credentials or an endpoint', () {
      final provider = AiConfigInferenceProvider(
        id: name,
        name: name,
        baseUrl: '',
        apiKey: '',
        createdAt: DateTime(2024),
        inferenceProviderType: type,
      );
      expect(provider.isUsable, isTrue);
      expect(ProviderConfig.usesBaseUrl(type), isFalse);
      expect(ProviderConfig.requiresApiKey(type), isFalse);
    });
  }

  group('ProviderConfig', () {
    group('defaultBaseUrls', () {
      test('should contain all provider types', () {
        expect(
          ProviderConfig.defaultBaseUrls.keys.toSet(),
          containsAll([
            InferenceProviderType.alibaba,
            InferenceProviderType.gemini,
            InferenceProviderType.genericOpenAi,
            InferenceProviderType.lotti,
            InferenceProviderType.melious,
            InferenceProviderType.mistral,

            InferenceProviderType.nebiusAiStudio,
            InferenceProviderType.omlx,
            InferenceProviderType.ollama,
            InferenceProviderType.openAi,
            InferenceProviderType.anthropic,
            InferenceProviderType.openRouter,
            InferenceProviderType.whisper,
            InferenceProviderType.voxtral,
            InferenceProviderType.sherpa,
            InferenceProviderType.tinyAsr,
          ]),
        );
      });

      test('should have valid URLs', () {
        for (final entry in ProviderConfig.defaultBaseUrls.entries) {
          // An embedded engine has no server, and the account's is known at
          // sign-in.
          if (entry.key.isEmbedded ||
              entry.key == InferenceProviderType.lotti) {
            expect(entry.value, isEmpty);
            continue;
          }
          expect(
            entry.value,
            isNotEmpty,
            reason: '${entry.key} should have a non-empty URL',
          );
        }
      });

      test('should have correct URL for alibaba', () {
        expect(
          ProviderConfig.defaultBaseUrls[InferenceProviderType.alibaba],
          equals('https://dashscope-intl.aliyuncs.com/compatible-mode/v1'),
        );
      });

      test('should have correct URL for genericOpenAi', () {
        expect(
          ProviderConfig.defaultBaseUrls[InferenceProviderType.genericOpenAi],
          equals('http://localhost:8002/v1'),
        );
      });

      test('should have correct URL for elevenLabs', () {
        expect(
          ProviderConfig.defaultBaseUrls[InferenceProviderType.elevenLabs],
          equals('https://api.elevenlabs.io/v1'),
        );
      });

      test('should have correct URL for melious', () {
        expect(
          ProviderConfig.defaultBaseUrls[InferenceProviderType.melious],
          equals('https://api.melious.ai/v1'),
        );
      });

      test('should have correct URL for openRouter', () {
        expect(
          ProviderConfig.defaultBaseUrls[InferenceProviderType.openRouter],
          equals('https://openrouter.ai/api/v1'),
        );
      });

      test('should have correct URL for oMLX', () {
        expect(
          ProviderConfig.defaultBaseUrls[InferenceProviderType.omlx],
          equals('http://127.0.0.1:8003/v1'),
        );
      });
    });

    group('defaultNames', () {
      test('should contain all provider types', () {
        expect(
          ProviderConfig.defaultNames.keys.toSet(),
          containsAll([
            InferenceProviderType.alibaba,
            InferenceProviderType.gemini,
            InferenceProviderType.genericOpenAi,
            InferenceProviderType.melious,
            InferenceProviderType.mistral,

            InferenceProviderType.nebiusAiStudio,
            InferenceProviderType.omlx,
            InferenceProviderType.ollama,
            InferenceProviderType.openAi,
            InferenceProviderType.anthropic,
            InferenceProviderType.openRouter,
            InferenceProviderType.whisper,
            InferenceProviderType.voxtral,
            InferenceProviderType.sherpa,
            InferenceProviderType.tinyAsr,
          ]),
        );
      });

      test('should have non-empty names', () {
        for (final entry in ProviderConfig.defaultNames.entries) {
          expect(
            entry.value,
            isNotEmpty,
            reason: '${entry.key} should have a non-empty name',
          );
        }
      });

      test('should have correct name for alibaba', () {
        expect(
          ProviderConfig.defaultNames[InferenceProviderType.alibaba],
          equals('Alibaba Cloud (Qwen)'),
        );
      });

      test('should have correct name for genericOpenAi', () {
        expect(
          ProviderConfig.defaultNames[InferenceProviderType.genericOpenAi],
          equals('AI Proxy (local)'),
        );
      });

      test('should have correct name for elevenLabs', () {
        expect(
          ProviderConfig.defaultNames[InferenceProviderType.elevenLabs],
          equals('ElevenLabs'),
        );
        expect(
          ProviderConfig.requiresApiKey(InferenceProviderType.elevenLabs),
          isTrue,
        );
      });

      test('should have correct name for melious', () {
        expect(
          ProviderConfig.defaultNames[InferenceProviderType.melious],
          equals('Melious.ai'),
        );
      });

      test('should have correct name for openRouter', () {
        expect(
          ProviderConfig.defaultNames[InferenceProviderType.openRouter],
          equals('OpenRouter'),
        );
      });

      test('should have correct name for oMLX', () {
        expect(
          ProviderConfig.defaultNames[InferenceProviderType.omlx],
          equals('oMLX (local)'),
        );
      });
    });

    group('noApiKeyRequired', () {
      test('should include local providers', () {
        expect(
          ProviderConfig.noApiKeyRequired,
          containsAll([
            InferenceProviderType.ollama,

            InferenceProviderType.whisper,
            InferenceProviderType.voxtral,
            InferenceProviderType.sherpa,
            InferenceProviderType.tinyAsr,
          ]),
        );
      });

      test('should not include cloud providers or genericOpenAi', () {
        expect(
          ProviderConfig.noApiKeyRequired,
          isNot(contains(InferenceProviderType.alibaba)),
        );
        expect(
          ProviderConfig.noApiKeyRequired,
          isNot(contains(InferenceProviderType.gemini)),
        );
        expect(
          ProviderConfig.noApiKeyRequired,
          isNot(contains(InferenceProviderType.openAi)),
        );
        expect(
          ProviderConfig.noApiKeyRequired,
          isNot(contains(InferenceProviderType.anthropic)),
        );
        expect(
          ProviderConfig.noApiKeyRequired,
          isNot(contains(InferenceProviderType.melious)),
        );
        // genericOpenAi (OpenAI Compatible) requires API key for authentication
        expect(
          ProviderConfig.noApiKeyRequired,
          isNot(contains(InferenceProviderType.genericOpenAi)),
        );
        // oMLX is local but OpenAI-compatible deployments can be key-protected.
        expect(
          ProviderConfig.noApiKeyRequired,
          isNot(contains(InferenceProviderType.omlx)),
        );
      });
    });

    group('getDefaultBaseUrl', () {
      test('should return correct URL for existing provider', () {
        expect(
          ProviderConfig.getDefaultBaseUrl(InferenceProviderType.genericOpenAi),
          equals('http://localhost:8002/v1'),
        );
        expect(
          ProviderConfig.getDefaultBaseUrl(InferenceProviderType.gemini),
          equals('https://generativelanguage.googleapis.com/v1beta/openai'),
        );
      });
    });

    group('getDefaultName', () {
      test('should return correct name for existing provider', () {
        expect(
          ProviderConfig.getDefaultName(InferenceProviderType.genericOpenAi),
          equals('AI Proxy (local)'),
        );
        expect(
          ProviderConfig.getDefaultName(InferenceProviderType.gemini),
          equals('Gemini'),
        );
      });
    });

    group('requiresApiKey', () {
      test('returns false for every keyless provider type', () {
        for (final type in ProviderConfig.noApiKeyRequired) {
          expect(
            ProviderConfig.requiresApiKey(type),
            isFalse,
            reason: '$type is in noApiKeyRequired and must not require a key',
          );
        }
      });

      test('returns true for every other provider type', () {
        for (final type in InferenceProviderType.values) {
          if (!ProviderConfig.noApiKeyRequired.contains(type)) {
            expect(
              ProviderConfig.requiresApiKey(type),
              isTrue,
              reason: '$type is not keyless and must require a key',
            );
          }
        }
      });
    });

    group('supportsDynamicCatalog', () {
      test('is true exactly for the dynamic-catalog providers', () {
        expect(
          ProviderConfig.dynamicCatalogProviders,
          unorderedEquals([
            InferenceProviderType.gemini,
            InferenceProviderType.melious,
            InferenceProviderType.mistral,
            InferenceProviderType.omlx,
            InferenceProviderType.openAi,
          ]),
        );
        for (final type in InferenceProviderType.values) {
          expect(
            ProviderConfig.supportsDynamicCatalog(type),
            ProviderConfig.dynamicCatalogProviders.contains(type),
            reason: '$type dynamic-catalog support should match the set',
          );
        }
      });

      test('is false for a representative static-catalog provider', () {
        expect(
          ProviderConfig.supportsDynamicCatalog(
            InferenceProviderType.anthropic,
          ),
          isFalse,
        );
      });
    });
  });

  group('AiConfigInferenceProviderUsability.isUsable', () {
    AiConfigInferenceProvider provider({
      required InferenceProviderType type,
      required String apiKey,
      required String baseUrl,
    }) => AiConfig.inferenceProvider(
      id: 'p-1',
      name: 'Provider',
      apiKey: apiKey,
      baseUrl: baseUrl,
      createdAt: DateTime(2024, 3, 15),
      inferenceProviderType: type,
    ) as AiConfigInferenceProvider;

    test('a non-empty API key makes any provider usable', () {
      expect(
        provider(
          type: InferenceProviderType.genericOpenAi,
          apiKey: 'sk-123',
          baseUrl: '',
        ).isUsable,
        isTrue,
      );
    });

    test('a keyless local provider needs its base URL set', () {
      expect(
        provider(
          type: InferenceProviderType.ollama,
          apiKey: '',
          baseUrl: 'http://localhost:11434',
        ).isUsable,
        isTrue,
      );
      // Cleared base URL -> cannot connect -> not usable.
      expect(
        provider(
          type: InferenceProviderType.ollama,
          apiKey: '  ',
          baseUrl: '   ',
        ).isUsable,
        isFalse,
      );
    });

    test('a key-requiring provider without a key is unusable', () {
      expect(
        provider(
          type: InferenceProviderType.genericOpenAi,
          apiKey: '   ',
          baseUrl: 'https://api.example.com/v1',
        ).isUsable,
        isFalse,
      );
    });
  });

  test(
    'a provider runs on this device when its endpoint is this machine, '
    'whatever it needs a key for',
    () {
      AiConfigInferenceProvider provider(
        InferenceProviderType type,
        String baseUrl,
      ) => AiConfigInferenceProvider(
        id: 'p',
        name: 'p',
        baseUrl: baseUrl,
        apiKey: '',
        createdAt: DateTime(2026, 12, 13),
        inferenceProviderType: type,
      );

      for (final (type, baseUrl, local) in [
        (InferenceProviderType.ollama, 'http://localhost:11434', true),
        (InferenceProviderType.omlx, 'http://127.0.0.1:8003/v1', true),
        (InferenceProviderType.genericOpenAi, 'http://[::1]:8002/v1', true),
        (InferenceProviderType.sherpa, '', true),
        (InferenceProviderType.tinyAsr, '', true),
        (InferenceProviderType.ollama, 'http://igloo.lan:11434', false),
        (InferenceProviderType.mistral, 'https://api.mistral.ai/v1', false),
        (InferenceProviderType.ollama, '', false),
      ]) {
        expect(
          ProviderConfig.runsOnThisDevice(provider(type, baseUrl)),
          local,
          reason: '$type at "$baseUrl"',
        );
      }
    },
  );
}
