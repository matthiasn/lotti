import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai/skill_type.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/features/agents/state/event_agent_providers.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/state/ai_runtime_settings_controller.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/categories/state/categories_list_controller.dart';
import 'package:lotti/features/events/state/event_inference_setting.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../agents/test_utils.dart';

CategoryDefinition _category({bool? automaticInference}) => CategoryDefinition(
  id: 'cat-1',
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  name: 'Penguins',
  vectorClock: null,
  private: false,
  active: true,
  automaticInferenceEnabled: automaticInference,
);

void main() {
  const key = (eventId: 'event-1', categoryId: 'cat-1');

  late MockProfileAutomationService automation;
  late MockAiConfigRepository aiConfigs;
  late StreamController<List<AiConfig>> profiles;
  AgentDomainEntity? agent;

  setUpAll(registerAllFallbackValues);

  setUp(() {
    agent = null;
    automation = MockProfileAutomationService();
    aiConfigs = MockAiConfigRepository();
    profiles = StreamController<List<AiConfig>>.broadcast();
    addTearDown(() => unawaited(profiles.close()));
    when(() => aiConfigs.getDefaultProfileId()).thenAnswer((_) async => null);
    when(
      () => aiConfigs.setDefaultProfileId(any()),
    ).thenAnswer((_) async {});
    when(() => aiConfigs.watchConfigsByType(any())).thenAnswer(
      (invocation) =>
          invocation.positionalArguments.first == AiConfigType.inferenceProfile
          ? profiles.stream
          : Stream.value(const <AiConfig>[]),
    );
  });

  ProviderContainer containerOver(Stream<List<CategoryDefinition>> stream) {
    final container = ProviderContainer(
      overrides: [
        categoriesStreamProvider.overrideWith((ref) => stream),
        profileAutomationServiceProvider.overrideWithValue(automation),
        aiConfigRepositoryProvider.overrideWithValue(aiConfigs),
        eventAgentProvider(key.eventId).overrideWith((ref) => agent),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  void automates(Set<SkillType> types) =>
      when(
        () => automation.hasAutomatedSkillType(
          subjectId: any(named: 'subjectId'),
          skillType: any(named: 'skillType'),
        ),
      ).thenAnswer(
        (invocation) async =>
            types.contains(invocation.namedArguments[#skillType] as SkillType),
      );

  /// The answer, read while listened to — an unlistened provider is paused.
  Future<EventInferenceWithheld?> answerOf(ProviderContainer container) {
    final sub = container.listen(
      eventInferenceWithheldProvider(key),
      (_, _) {},
    );
    addTearDown(sub.close);
    return container.read(eventInferenceWithheldProvider(key).future);
  }

  Future<EventInferenceWithheld?> answerFor(List<CategoryDefinition> list) =>
      answerOf(containerOver(Stream.value(list)));

  test(
    'the category switch off withholds, without asking for a profile',
    () async {
      automates({SkillType.imageAnalysis, SkillType.transcription});

      expect(
        await answerFor([_category(automaticInference: false)]),
        EventInferenceWithheld.switchedOff,
      );
      verifyNever(
        () => automation.hasAutomatedSkillType(
          subjectId: any(named: 'subjectId'),
          skillType: any(named: 'skillType'),
        ),
      );
    },
  );

  test('a switch never set reads as off', () async {
    automates({SkillType.imageAnalysis});

    expect(
      await answerFor([_category()]),
      EventInferenceWithheld.switchedOff,
    );
  });

  test(
    'the switch on with no profile automating either kind withholds',
    () async {
      automates({});

      expect(
        await answerFor([_category(automaticInference: true)]),
        EventInferenceWithheld.noProfile,
      );
      verify(
        () => automation.hasAutomatedSkillType(
          subjectId: 'event-1',
          skillType: SkillType.imageAnalysis,
        ),
      ).called(1);
      verify(
        () => automation.hasAutomatedSkillType(
          subjectId: 'event-1',
          skillType: SkillType.transcription,
        ),
      ).called(1);
    },
  );

  test('either kind automated means it runs: nothing withheld', () async {
    automates({SkillType.transcription});

    expect(await answerFor([_category(automaticInference: true)]), isNull);
  });

  test('a category the app cannot find claims nothing', () async {
    automates({});

    expect(await answerFor(const []), isNull);
  });

  test('switching automatic inference on clears the answer', () async {
    automates({SkillType.imageAnalysis});
    final categories = StreamController<List<CategoryDefinition>>();
    addTearDown(() => unawaited(categories.close()));
    final container = containerOver(categories.stream);
    final answer = answerOf(container);
    categories.add([_category(automaticInference: false)]);
    expect(await answer, EventInferenceWithheld.switchedOff);

    categories.add([_category(automaticInference: true)]);
    await pumpEventQueue();

    expect(
      await container.read(eventInferenceWithheldProvider(key).future),
      isNull,
    );
  });

  group('asked again when the AI setup changes', () {
    Future<ProviderContainer> withheldNoProfile() async {
      automates({});
      final container = containerOver(
        Stream.value([_category(automaticInference: true)]),
      );
      expect(await answerOf(container), EventInferenceWithheld.noProfile);
      // From here on a profile automates image analysis.
      automates({SkillType.imageAnalysis});
      return container;
    }

    test('an agent assigned to the event', () async {
      final container = await withheldNoProfile();

      agent = makeTestIdentity(kind: 'event_agent');
      container.invalidate(eventAgentProvider(key.eventId));
      await pumpEventQueue();

      expect(
        await container.read(eventInferenceWithheldProvider(key).future),
        isNull,
      );
    });

    test('an inference profile edited', () async {
      final container = await withheldNoProfile();

      profiles.add(const <AiConfig>[]);
      await pumpEventQueue();

      expect(
        await container.read(eventInferenceWithheldProvider(key).future),
        isNull,
      );
    });

    test('the Settings default profile chosen', () async {
      final container = await withheldNoProfile();

      await container
          .read(defaultInferenceProfileControllerProvider.notifier)
          .selectProfile('profile-1');
      await pumpEventQueue();

      expect(
        await container.read(eventInferenceWithheldProvider(key).future),
        isNull,
      );
    });
  });
}
