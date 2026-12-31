import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/agents/query/query_chat_model.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../ai/test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);
  const scope = QueryScope(kind: QueryScopeKind.task, id: 'task-1');
  const key = (agentId: 'agent', scope: scope);
  final cloud = AiTestDataFactory.createTestProvider(id: 'cloud');
  final local = AiTestDataFactory.createTestProvider(id: 'local');
  final usual = AiTestDataFactory.createTestModel(
    id: 'usual',
    inferenceProviderId: 'cloud',
  );
  final chosen = AiTestDataFactory.createTestModel(
    id: 'chosen',
    inferenceProviderId: 'local',
    providerModelId: 'wire-chosen',
  );
  late Map<String, String> settings;
  late List<AiConfig> configs;
  late StreamController<void> changed;

  ProviderContainer container() {
    final db = MockSettingsDb();
    when(() => db.itemByKey(any())).thenAnswer(
      (call) async => settings[call.positionalArguments.first],
    );
    when(() => db.saveSettingsItem(any(), any())).thenAnswer((call) async {
      settings[call.positionalArguments.first as String] =
          call.positionalArguments.last as String;
      return 1;
    });
    when(() => db.removeSettingsItem(any())).thenAnswer((call) async {
      settings.remove(call.positionalArguments.first);
    });
    final repository = MockAiConfigRepository();
    when(() => repository.watchConfigsByType(any())).thenAnswer((call) async* {
      List<AiConfig> ofType() => [
        for (final config in configs)
          if ((config is AiConfigModel) ==
              (call.positionalArguments.first == AiConfigType.model))
            config,
      ];
      yield ofType();
      yield* changed.stream.map((_) => ofType());
    });
    final container = ProviderContainer(
      overrides: [
        settingsDbProvider.overrideWithValue(db),
        aiConfigRepositoryProvider.overrideWithValue(repository),
        queryProfileProvider(key).overrideWith(
          (ref) async => ResolvedProfile(
            thinkingModelId: 'wire-usual',
            thinkingProvider: cloud,
            thinkingModel: usual,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  setUp(() {
    settings = {};
    configs = [usual, chosen, cloud, local];
    changed = StreamController.broadcast();
    addTearDown(changed.close);
  });

  Future<ResolvedProfile> profile(ProviderContainer container) async {
    final profile = await container.read(queryChatProfileProvider(key).future);
    return profile!;
  }

  test('without a choice the chat answers with the profile', () async {
    expect((await profile(container())).effectiveChatModel, usual);
  });

  test('a choice is remembered for the scope and changes who answers, with '
      'the provider it runs at, and nothing else', () async {
    await container()
        .read(queryChatModelChoiceProvider(scope).notifier)
        .choose('chosen');
    expect(settings, {'query_chat_model:task:task-1': 'chosen'});

    final it = await profile(container());
    expect(it.effectiveChatModel, chosen);
    expect(it.effectiveChatModelId, 'wire-chosen');
    expect(it.effectiveChatProvider, local);
    expect(it.thinkingModel, usual);
  });

  test("going back to the profile's forgets the choice", () async {
    settings['query_chat_model:task:task-1'] = 'chosen';
    final it = container();
    await it.read(queryChatModelChoiceProvider(scope).notifier).choose(null);
    expect(settings, isEmpty);
    expect((await profile(it)).effectiveChatModel, usual);
  });

  test('a chosen model deleted meanwhile gives way to the usual one', () async {
    settings['query_chat_model:task:task-1'] = 'chosen';
    final it = container();
    final shown = it.listen(queryChatProfileProvider(key), (_, _) {});
    addTearDown(shown.close);
    expect((await profile(it)).effectiveChatModel, chosen);

    configs = [usual, cloud, local];
    changed.add(null);
    await pumpEventQueue();
    expect((await profile(it)).effectiveChatModel, usual);
  });

  for (final (name, left) in [
    ('model', <AiConfig>[usual, cloud, local]),
    ('provider', <AiConfig>[usual, chosen, cloud]),
  ]) {
    test("a choice whose $name is gone leaves the profile's", () async {
      settings['query_chat_model:task:task-1'] = 'chosen';
      configs = left;
      expect((await profile(container())).effectiveChatModel, usual);
    });
  }
}
