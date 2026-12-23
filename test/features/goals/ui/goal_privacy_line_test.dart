import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/goals/ui/goal_privacy_line.dart';

import '../../../widget_test_utils.dart';
import '../../agents/test_data/ai_config_factories.dart';

void main() {
  AiConfigInferenceProvider cloud(
    String name, [
    InferenceProviderType type = InferenceProviderType.mistral,
  ]) =>
      testInferenceProvider(id: name, name: name, inferenceProviderType: type);

  Future<void> pump(
    WidgetTester tester,
    ResolvedProfile? profile, {
    bool listens = false,
    bool speaks = false,
  }) => tester.pumpWidget(
    makeTestableWidgetWithScaffold(
      GoalPrivacyLine(profile: profile, listens: listens, speaks: speaks),
    ),
  );

  testWidgets('names each provider outside the device once, and only those '
      'the surface uses', (tester) async {
    final profile = ResolvedProfile(
      thinkingModelId: 'm',
      thinkingProvider: cloud('Melious'),
      transcriptionProvider: cloud('Mistral'),
      // Corrects recordings elsewhere, never a dictation into these fields.
      audioPostProcessingProvider: cloud('Gemini'),
      speechProvider: cloud('ElevenLabs', InferenceProviderType.elevenLabs),
      speechModel: testAiModel(),
    );

    await pump(tester, profile);
    expect(find.text('Sent to Melious'), findsOneWidget);

    await pump(tester, profile, listens: true);
    expect(find.text('Sent to Melious, Mistral'), findsOneWidget);

    await pump(tester, profile, listens: true, speaks: true);
    expect(find.text('Sent to Melious, Mistral, ElevenLabs'), findsOneWidget);
  });

  testWidgets('a model on this device sends nothing; a cloud voice beside it '
      'does', (tester) async {
    final profile = ResolvedProfile(
      thinkingModelId: 'm',
      thinkingProvider: testLocalInferenceProvider(),
      speechProvider: cloud('Mistral'),
      speechModel: testAiModel(),
    );

    await pump(tester, profile, listens: true);
    expect(find.text('Stays on your devices'), findsOneWidget);

    await pump(tester, profile, speaks: true);
    expect(find.text('Sent to Mistral'), findsOneWidget);
  });

  testWidgets('claims nothing while no profile is known', (tester) async {
    await pump(tester, null);
    expect(find.textContaining('Sent to'), findsNothing);
    expect(find.text('Stays on your devices'), findsNothing);
  });
}
