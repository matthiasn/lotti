import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/ui/widgets/profile_card.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';
import '../../../agents/test_utils.dart';

void main() {
  group('ProfileCard', () {
    testWidgets('displays profile name', (tester) async {
      final profile = testInferenceProfile(
        id: 'p1',
        name: 'My Test Profile',
      );

      await tester.pumpWidget(
        makeTestableWidget(
          ProfileCard(
            profile: profile,
            onTap: () {},
          ),
        ),
      );
      await tester.pump();

      expect(find.text('My Test Profile'), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      final profile = testInferenceProfile(id: 'p1', name: 'Tap Me');
      var tapped = false;

      await tester.pumpWidget(
        makeTestableWidget(
          ProfileCard(
            profile: profile,
            onTap: () => tapped = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tap Me'));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('shows desktop-only chip when desktopOnly is true', (
      tester,
    ) async {
      final profile = testInferenceProfile(
        id: 'p1',
        name: 'Desktop Profile',
        desktopOnly: true,
      );

      await tester.pumpWidget(
        makeTestableWidget(
          ProfileCard(profile: profile, onTap: () {}),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Desktop Only'), findsOneWidget);
    });

    testWidgets('shows lock icon for default profiles', (tester) async {
      final profile = testInferenceProfile(
        id: 'p1',
        name: 'Default Profile',
        isDefault: true,
      );

      await tester.pumpWidget(
        makeTestableWidget(
          ProfileCard(profile: profile, onTap: () {}),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(LottiIcons.lock), findsOneWidget);
    });

    testWidgets('shows thinking model slot', (tester) async {
      final profile = testInferenceProfile(
        id: 'p1',
        name: 'Full Profile',
        thinkingModelId: 'claude-4-sonnet',
      );

      await tester.pumpWidget(
        makeTestableWidget(
          ProfileCard(profile: profile, onTap: () {}),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Default model'), findsOneWidget);
      expect(find.text('claude-4-sonnet'), findsOneWidget);
    });

    testWidgets('shows all configured model slots', (tester) async {
      final profile =
          testInferenceProfile(
            id: 'p1',
            name: 'Multi Slot Profile',
            thinkingModelId: 'thinking-model',
            imageRecognitionModelId: 'vision-model',
            transcriptionModelId: 'audio-model',
            imageGenerationModelId: 'image-gen-model',
          ).copyWith(
            audioPostProcessingModelId: 'post-model',
            speechModelId: 'speech-model',
          );

      await tester.pumpWidget(
        makeTestableWidget(
          ProfileCard(profile: profile, onTap: () {}),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Default model'), findsOneWidget);
      expect(find.text('thinking-model'), findsOneWidget);
      expect(find.text('Image Recognition'), findsOneWidget);
      expect(find.text('vision-model'), findsOneWidget);
      expect(find.text('Transcription'), findsOneWidget);
      expect(find.text('audio-model'), findsOneWidget);
      expect(find.text('Audio post-processing'), findsOneWidget);
      expect(find.text('post-model'), findsOneWidget);
      expect(find.text('Image Generation'), findsOneWidget);
      expect(find.text('image-gen-model'), findsOneWidget);
      expect(find.text('Read aloud'), findsOneWidget);
      expect(find.text('speech-model'), findsOneWidget);
    });

    testWidgets('hides optional slots when not configured', (tester) async {
      final profile = testInferenceProfile(
        id: 'p1',
        name: 'Minimal Profile',
        thinkingModelId: 'thinking-only',
      );

      await tester.pumpWidget(
        makeTestableWidget(
          ProfileCard(profile: profile, onTap: () {}),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Default model'), findsOneWidget);
      expect(find.text('Image Recognition'), findsNothing);
      expect(find.text('Transcription'), findsNothing);
      expect(find.text('Audio post-processing'), findsNothing);
      expect(find.text('Image Generation'), findsNothing);
    });
  });

  group('ProfileSlotRow', () {
    testWidgets('displays label and model ID', (tester) async {
      await tester.pumpWidget(
        makeTestableWidget(
          const ProfileSlotRow(
            label: 'Thinking',
            modelId: 'claude-4-opus',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Thinking'), findsOneWidget);
      expect(find.text('claude-4-opus'), findsOneWidget);
    });

    testWidgets('uses readable caption tracking and mono model metadata', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidget(
          const ProfileSlotRow(
            label: 'Image Recognition',
            modelId: 'model-habitat-vision-pro',
          ),
        ),
      );
      await tester.pump();

      final label = tester.widget<Text>(find.text('Image Recognition'));
      final modelId = tester.widget<Text>(
        find.text('model-habitat-vision-pro'),
      );

      expect(label.style?.letterSpacing, lessThan(1));
      expect(label.maxLines, 1);
      expect(label.softWrap, isFalse);
      expect(modelId.style?.fontFamily, 'Inconsolata');
      expect(modelId.style?.letterSpacing, 0);
      expect(modelId.maxLines, 1);
    });
  });
}
