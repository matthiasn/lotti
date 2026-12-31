import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/ui/settings/util/ai_provider_visual.dart';
import 'package:lotti/features/ai/ui/settings/widgets/v2/ai_settings_cards.dart';
import 'package:lotti/features/design_system/components/badges/design_system_badge.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_en.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../../test_utils/material_ui_finders.dart';
import '../../../../../../widget_test_utils.dart';
import 'ai_settings_cards_test_helpers.dart';

void main() {
  group('AiModelCard rendering', () {
    testWidgets(
      'shows the model name, provider model id, and the capability chips '
      'derived from the model flags',
      (tester) async {
        await tester.pumpWidget(
          makeTestableWidget(
            AiModelCard(
              model: hModel(
                providerId: 'p1',
                name: 'Gemini 3 Flash',
                providerModelId: 'gemini-3-flash-preview',
              ),
              providerType: InferenceProviderType.gemini,
              onTap: () {},
            ),
          ),
        );
        await tester.pump();
        expect(find.text('Gemini 3 Flash'), findsOneWidget);
        expect(find.text('gemini-3-flash-preview'), findsOneWidget);
        // Reasoning + image modality should yield two chips.
        expect(find.text('Thinking'), findsOneWidget);
        expect(find.text('Image recognition'), findsOneWidget);
      },
    );

    testWidgets(
      'renders no delete affordance when onDelete is not provided — the '
      'Models tab keeps its `⋯`-menu-only trailing area',
      (tester) async {
        await tester.pumpWidget(
          makeTestableWidget(
            AiModelCard(
              model: hModel(providerId: 'p1'),
              providerType: InferenceProviderType.gemini,
              onTap: () {},
            ),
          ),
        );
        await tester.pump();
        expect(findMaterialTooltip('Delete model'), findsNothing);
        expect(find.byIcon(LottiIcons.delete), findsNothing);
      },
    );

    testWidgets(
      'onDelete renders a trash action that fires the callback without '
      'also triggering the card tap',
      (tester) async {
        var deleteTaps = 0;
        var cardTaps = 0;

        await tester.pumpWidget(
          makeTestableWidget(
            AiModelCard(
              model: hModel(providerId: 'p1'),
              providerType: InferenceProviderType.gemini,
              onTap: () => cardTaps++,
              onDelete: () => deleteTaps++,
            ),
          ),
        );
        await tester.pump();

        final trash = findMaterialTooltip('Delete model');
        expect(trash, findsOneWidget);

        await tester.tap(trash);
        await tester.pump();

        expect(deleteTaps, 1);
        expect(
          cardTaps,
          0,
          reason:
              'The trash tap must not bubble into the row tap — that '
              'would open the edit form under the confirmation modal.',
        );
      },
    );

    testWidgets(
      'does NOT render an on/off toggle — tweak 2 explicitly removed it',
      (tester) async {
        await tester.pumpWidget(
          makeTestableWidget(
            AiModelCard(
              model: hModel(providerId: 'p1'),
              providerType: InferenceProviderType.gemini,
              onTap: () {},
            ),
          ),
        );
        await tester.pump();
        expect(find.byType(Switch), findsNothing);
      },
    );
  });

  group('AiProfileCard rendering', () {
    for (final type in [
      InferenceProviderType.tinyAsr,
      InferenceProviderType.gemini,
    ]) {
      testWidgets('a ${type.name} profile lists a thinking model only when it '
          'has one', (tester) async {
        await tester.pumpWidget(
          makeTestableWidget(
            AiProfileCard(
              profile: hProfile(thinking: 'm', transcription: 'm'),
              isInUse: false,
              providerTypeFor: () => type,
              modelLookup: (id) => 'The model',
              onTap: () {},
            ),
          ),
        );
        await tester.pump();
        final thinks = type == InferenceProviderType.gemini;
        expect(find.text('Thinking'), thinks ? findsOne : findsNothing);
        expect(find.text('Transcription'), findsOne);
        expect(find.text('The model'), findsNWidgets(thinks ? 2 : 1));
      });
    }

    testWidgets(
      'profiles something routes through render the in-use badge',
      (tester) async {
        await tester.pumpWidget(
          makeTestableWidget(
            AiProfileCard(
              profile: hProfile(
                name: 'Gemini Flash',
                description: 'Fast multimodal default',
                isDefault: true,
              ),
              isInUse: true,
              providerTypeFor: () => InferenceProviderType.gemini,
              modelLookup: (id) => 'Gemini 3 Flash',
              onTap: () {},
            ),
          ),
        );
        await tester.pump();
        expect(find.text('Gemini Flash'), findsOneWidget);
        expect(find.text('Fast multimodal default'), findsOneWidget);
        expect(find.text('In use'), findsOneWidget);
      },
    );

    testWidgets(
      'profiles nothing references render without the in-use badge',
      (tester) async {
        await tester.pumpWidget(
          makeTestableWidget(
            AiProfileCard(
              profile: hProfile(name: 'Custom Profile'),
              isInUse: false,
              providerTypeFor: () => InferenceProviderType.gemini,
              modelLookup: (id) => 'Some Model',
              onTap: () {},
            ),
          ),
        );
        await tester.pump();
        expect(find.text('In use'), findsNothing);
      },
    );

    testWidgets(
      'task→model mapping rows render only for assigned slots; unassigned '
      'slots are skipped',
      (tester) async {
        await tester.pumpWidget(
          makeTestableWidget(
            AiProfileCard(
              profile:
                  hProfile(
                    thinking: 'reasoning-id',
                    imageRecognition: 'vision-id',
                    // transcription + imageGeneration left null.
                  ).copyWith(
                    chatModelId: 'chat-id',
                    audioPostProcessingModelId: 'post-id',
                    speechModelId: 'voice-id',
                  ),
              isInUse: false,
              providerTypeFor: () => InferenceProviderType.anthropic,
              modelLookup: (id) => switch (id) {
                'reasoning-id' => 'Reasoning Model',
                'chat-id' => 'Chat Model',
                'post-id' => 'Editing Model',
                'voice-id' => 'Voice Model',
                _ => 'Vision Model',
              },
              onTap: () {},
            ),
          ),
        );
        await tester.pump();
        expect(find.text('Chat model'), findsOneWidget);
        expect(find.text('Chat Model'), findsOneWidget);
        expect(find.text('Audio post-processing'), findsOneWidget);
        expect(find.text('Editing Model'), findsOneWidget);
        expect(find.text('Read aloud'), findsOneWidget);
        expect(find.text('Voice Model'), findsOneWidget);
        expect(find.text('Thinking'), findsOneWidget);
        expect(find.text('Reasoning Model'), findsOneWidget);
        expect(find.text('Image recognition'), findsOneWidget);
        expect(find.text('Vision Model'), findsOneWidget);
        expect(
          find.text('Transcription'),
          findsNothing,
          reason: 'Unassigned slot should not render a row.',
        );
        expect(find.text('Image generation'), findsNothing);
      },
    );

    testWidgets(
      'unresolved model ids render the "missing" placeholder in the warning '
      'tone — surfaces dangling references after a model was deleted',
      (tester) async {
        await tester.pumpWidget(
          makeTestableWidget(
            AiProfileCard(
              profile: hProfile(thinking: 'deleted-model-id'),
              isInUse: false,
              providerTypeFor: () => InferenceProviderType.anthropic,
              modelLookup: (id) => null,
              onTap: () {},
            ),
          ),
        );
        await tester.pump();
        expect(find.text('missing'), findsOneWidget);
        expect(find.text('Chat model'), findsNothing);
      },
    );
  });

  group('modelCapabilityLabels (shared helper)', () {
    test('reasoning flag emits the Thinking chip', () {
      final labels = modelCapabilityLabels(
        messages: AppLocalizationsEn(),
        isReasoning: true,
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
      );
      expect(labels, contains('Thinking'));
    });

    test('image input emits Image recognition', () {
      final labels = modelCapabilityLabels(
        messages: AppLocalizationsEn(),
        isReasoning: false,
        inputModalities: const [Modality.image],
        outputModalities: const [Modality.text],
      );
      expect(labels, contains('Image recognition'));
    });

    test('audio input emits Transcription', () {
      final labels = modelCapabilityLabels(
        messages: AppLocalizationsEn(),
        isReasoning: false,
        inputModalities: const [Modality.audio],
        outputModalities: const [Modality.text],
      );
      expect(labels, contains('Transcription'));
    });

    test('image output emits Image generation', () {
      final labels = modelCapabilityLabels(
        messages: AppLocalizationsEn(),
        isReasoning: false,
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.image],
      );
      expect(labels, contains('Image generation'));
    });

    test('text-only / no-flags model returns no chips', () {
      final labels = modelCapabilityLabels(
        messages: AppLocalizationsEn(),
        isReasoning: false,
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
      );
      expect(labels, isEmpty);
    });
  });

  // Helper assertion the test bodies above lean on: badges render as
  // DesignSystemBadge widgets so they're tappable / styled per DS, not
  // raw Container chips.
  testWidgets('Active + capability chips render as DesignSystemBadge widgets', (
    tester,
  ) async {
    await tester.pumpWidget(
      makeTestableWidget(
        AiProfileCard(
          profile: hProfile(isDefault: true),
          isInUse: true,
          providerTypeFor: () => InferenceProviderType.gemini,
          modelLookup: (id) => 'Mock Model',
          onTap: () {},
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(DesignSystemBadge), findsWidgets);
  });
}
