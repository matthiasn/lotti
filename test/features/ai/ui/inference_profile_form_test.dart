import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai/skill_assignment.dart';
import 'package:lotti/classes/ai/skill_type.dart';
import 'package:lotti/classes/sync/sync_node_profile.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/skills/built_in_skills.dart';
import 'package:lotti/features/ai/state/consts.dart';
import 'package:lotti/features/ai/state/inference_profile_controller.dart';
import 'package:lotti/features/ai/state/paired_sync_nodes_provider.dart';
import 'package:lotti/features/ai/state/settings/ai_config_by_type_controller.dart';
import 'package:lotti/features/ai/ui/inference_profile_form.dart';
import 'package:lotti/features/ai/ui/inference_profile_slot_field.dart';
import 'package:lotti/features/ai/ui/settings/form_bottom_bar.dart';
import 'package:lotti/features/ai/ui/widgets/profile_pinning_selector.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/components/toggles/design_system_toggle.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/widgets/settings/settings_picker_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../../agents/test_utils.dart';
import '../test_utils.dart' show AiTestDataFactory;

DesignSystemToggle _toggleIn(WidgetTester tester, Finder rowFinder) =>
    tester.widget<DesignSystemToggle>(
      find.descendant(of: rowFinder, matching: find.byType(DesignSystemToggle)),
    );

Finder _pickerField(String label) => find.ancestor(
  of: find.text(label, skipOffstage: false),
  matching: find.byType(SettingsPickerField),
);

Finder _pickerTapTarget(String label) => find.descendant(
  of: _pickerField(label),
  matching: find.byType(InkWell),
);

void main() {
  late StreamController<List<AiConfig>> profileStreamController;
  late _FakeInferenceProfileController fakeProfileController;
  late MockAiConfigRepository mockAiConfigRepository;

  setUp(() {
    profileStreamController = StreamController<List<AiConfig>>();
    fakeProfileController = _FakeInferenceProfileController()
      ..streamController = profileStreamController;
    mockAiConfigRepository = MockAiConfigRepository();
  });

  tearDown(() {
    profileStreamController.close();
  });

  Widget buildSubject({
    AiConfigInferenceProfile? existingProfile,
    List<AiConfig> models = const [],
    List<AiConfig>? providers,
    List<SyncNodeProfile> knownNodes = const [],
    Locale? locale,
  }) {
    // Normal model fixtures have an owning provider. Tests for missing or
    // loading providers pass an explicit list instead.
    final resolvedProviders =
        providers ??
        [
          for (final id
              in models
                  .whereType<AiConfigModel>()
                  .map((model) => model.inferenceProviderId)
                  .toSet())
            AiTestDataFactory.createTestProvider(id: id),
        ];
    when(
      () => mockAiConfigRepository.getConfigsByType(AiConfigType.model),
    ).thenAnswer((_) async => models);

    return makeTestableWidgetNoScroll(
      InferenceProfileForm(existingProfile: existingProfile),
      locale: locale,
      overrides: [
        aiConfigRepositoryProvider.overrideWithValue(mockAiConfigRepository),
        inferenceProfileControllerProvider.overrideWith(() {
          return fakeProfileController;
        }),
        aiConfigByTypeControllerProvider(AiConfigType.model).overrideWith(() {
          return _FakeAiConfigByTypeController(models);
        }),
        aiConfigByTypeControllerProvider(
          AiConfigType.inferenceProvider,
        ).overrideWith(() {
          return _FakeAiConfigByTypeController(resolvedProviders);
        }),
        // Stub the pinning selector's data sources so the form's existing
        // tests don't need to register a real sync stack.
        pairedSyncNodesProvider.overrideWith((_) => Stream.value(knownNodes)),
        localVectorClockHostIdProvider.overrideWith((_) async => null),
      ],
    );
  }

  group('InferenceProfileForm', () {
    for (final clear in [false, true]) {
      testWidgets(
        'chat model can be ${clear ? 'cleared' : 'selected'} without changing thinking',
        (tester) async {
          final thinking = testAiModel(
            id: 'thinking-row',
          ).copyWith(name: 'Agent reasoning');
          final chat = testAiModel(id: 'chat-row').copyWith(
            name: 'Fast chat',
            supportsFunctionCalling: false,
            inputModalities: [Modality.text],
            outputModalities: [Modality.text],
          );
          final profile = testInferenceProfile(
            thinkingModelId: thinking.id,
          ).copyWith(chatModelId: clear ? chat.id : null);
          await tester.pumpWidget(
            buildSubject(existingProfile: profile, models: [thinking, chat]),
          );
          await tester.pumpAndSettle();
          final save = find.widgetWithIcon(DesignSystemButton, LottiIcons.save);
          expect(tester.widget<DesignSystemButton>(save).onPressed, isNull);
          if (clear) {
            await tester.tap(
              find.descendant(
                of: _pickerField('Chat model'),
                matching: find.byIcon(LottiIcons.close),
              ),
            );
          } else {
            expect(find.text('Uses default model when unset'), findsOneWidget);
            await tester.tap(_pickerTapTarget('Chat model'));
            await tester.pumpAndSettle();
            await tester.tap(find.text('Fast chat'));
          }
          await tester.pumpAndSettle();
          expect(tester.widget<DesignSystemButton>(save).onPressed, isNotNull);
          await tester.tap(save);
          await tester.pumpAndSettle();
          final saved = fakeProfileController.savedProfiles.single;
          expect(saved.thinkingModelId, thinking.id);
          expect(saved.chatModelId, clear ? isNull : chat.id);
        },
      );
    }

    for (final clear in [false, true]) {
      testWidgets(
        'audio post-processing model can be ${clear ? 'cleared' : 'selected'} '
        'from tool-capable models only, without changing thinking',
        (tester) async {
          final thinking = testAiModel(
            id: 'thinking-row',
          ).copyWith(name: 'Agent reasoning', supportsFunctionCalling: true);
          final postProcessing = testAiModel(
            id: 'post-row',
          ).copyWith(name: 'Careful editor', supportsFunctionCalling: true);
          final toolless = testAiModel(
            id: 'toolless-row',
          ).copyWith(name: 'Plain writer', supportsFunctionCalling: false);
          final audioOnly = testAiModel(id: 'audio-only-row').copyWith(
            name: 'Audio listener',
            supportsFunctionCalling: true,
            inputModalities: [Modality.audio],
          );
          final profile =
              testInferenceProfile(
                thinkingModelId: thinking.id,
              ).copyWith(
                audioPostProcessingModelId: clear ? postProcessing.id : null,
              );
          await tester.pumpWidget(
            buildSubject(
              existingProfile: profile,
              models: [thinking, postProcessing, toolless, audioOnly],
            ),
          );
          await tester.pumpAndSettle();
          final save = find.widgetWithIcon(DesignSystemButton, LottiIcons.save);
          expect(tester.widget<DesignSystemButton>(save).onPressed, isNull);
          await tester.scrollUntilVisible(
            find.text('Audio post-processing'),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          if (clear) {
            await tester.tap(
              find.descendant(
                of: _pickerField('Audio post-processing'),
                matching: find.byIcon(LottiIcons.close),
              ),
            );
          } else {
            expect(
              find.descendant(
                of: _pickerField('Audio post-processing'),
                matching: find.text('Uses default model when unset'),
              ),
              findsOneWidget,
            );
            await tester.tap(_pickerTapTarget('Audio post-processing'));
            await tester.pumpAndSettle();
            // The step reads the transcript as text and publishes through a
            // tool call, so a model lacking either is never offered.
            expect(find.text('Plain writer'), findsNothing);
            expect(find.text('Audio listener'), findsNothing);
            await tester.tap(find.text('Careful editor'));
          }
          await tester.pumpAndSettle();
          expect(tester.widget<DesignSystemButton>(save).onPressed, isNotNull);
          await tester.tap(save);
          await tester.pumpAndSettle();
          final saved = fakeProfileController.savedProfiles.single;
          expect(saved.thinkingModelId, thinking.id);
          expect(
            saved.audioPostProcessingModelId,
            clear ? isNull : postProcessing.id,
          );
        },
      );
    }

    for (final clear in [false, true]) {
      testWidgets(
        'read-aloud model can be ${clear ? 'cleared' : 'selected'} from '
        'audio-output models only',
        (tester) async {
          final thinking = testAiModel(
            id: 'thinking-row',
          ).copyWith(name: 'Agent reasoning');
          final voice = testAiModel(id: 'voice-row').copyWith(
            name: 'Voxtral voice',
            inputModalities: [Modality.text],
            outputModalities: [Modality.audio],
          );
          final listener = testAiModel(id: 'listener-row').copyWith(
            name: 'Voxtral listener',
            inputModalities: [Modality.audio],
            outputModalities: [Modality.text],
          );
          final profile = testInferenceProfile(
            thinkingModelId: thinking.id,
          ).copyWith(speechModelId: clear ? voice.id : null);
          await tester.pumpWidget(
            buildSubject(
              existingProfile: profile,
              models: [thinking, voice, listener],
            ),
          );
          await tester.pumpAndSettle();
          final save = find.widgetWithIcon(DesignSystemButton, LottiIcons.save);
          await tester.scrollUntilVisible(
            find.text('Read aloud'),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          if (clear) {
            await tester.tap(
              find.descendant(
                of: _pickerField('Read aloud'),
                matching: find.byIcon(LottiIcons.close),
              ),
            );
          } else {
            expect(
              find.descendant(
                of: _pickerField('Read aloud'),
                matching: find.text('Uses the on-device voice when unset'),
              ),
              findsOneWidget,
            );
            await tester.tap(_pickerTapTarget('Read aloud'));
            await tester.pumpAndSettle();
            // A transcription model takes audio in; it cannot speak.
            expect(find.text('Voxtral listener'), findsNothing);
            await tester.tap(find.text('Voxtral voice'));
          }
          await tester.pumpAndSettle();
          expect(tester.widget<DesignSystemButton>(save).onPressed, isNotNull);
          await tester.tap(save);
          await tester.pumpAndSettle();
          final saved = fakeProfileController.savedProfiles.single;
          expect(saved.thinkingModelId, thinking.id);
          expect(saved.speechModelId, clear ? isNull : voice.id);
        },
      );
    }

    testWidgets('shows create title when no existing profile', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Create Profile'), findsOneWidget);
    });

    testWidgets('shows edit title when editing existing profile', (
      tester,
    ) async {
      final profile = testInferenceProfile(
        id: 'p1',
        name: 'Existing Profile',
      );

      await tester.pumpWidget(buildSubject(existingProfile: profile));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Edit Profile'), findsOneWidget);
    });

    testWidgets('populates form fields when editing', (tester) async {
      final profile = testInferenceProfile(
        id: 'p1',
        name: 'My Profile',
        desktopOnly: true,
      );

      await tester.pumpWidget(buildSubject(existingProfile: profile));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Name should be pre-filled.
      final nameField = find.widgetWithText(TextFormField, 'My Profile');
      expect(nameField, findsOneWidget);

      // Scroll down to the desktop toggle.
      final desktopToggle = find.widgetWithText(
        ListTile,
        'Desktop Only',
      );
      await tester.scrollUntilVisible(
        desktopToggle,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Desktop toggle should be on.
      final switchTile = _toggleIn(tester, desktopToggle);
      expect(switchTile.value, isTrue);
    });

    testWidgets('shows all eight model slot fields', (tester) async {
      // Tall enough that the lazy list builds every slot.
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(buildSubject());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.byType(ModelSlotField, skipOffstage: false),
        findsNWidgets(8),
      );
      for (final label in [
        'Default model *',
        'Chat model',
        'High-end model',
        'Image Recognition',
        'Transcription',
        'Audio post-processing',
        'Image Generation',
        'Read aloud',
      ]) {
        expect(find.text(label, skipOffstage: false), findsOneWidget);
      }
    });

    testWidgets(
      'Save sits in the sticky bottom bar, not the AppBar, and the form '
      'scrolls above the bar instead of behind it',
      (tester) async {
        await tester.pumpWidget(buildSubject());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        final bar = find.byType(FormBottomBar);
        expect(
          find.descendant(of: bar, matching: find.text('Save')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: bar, matching: find.text('Cancel')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.byType(DesignSystemButton),
          ),
          findsNothing,
        );

        // Anchored to the page's bottom edge, with the form's scroll view
        // ending where the bar begins — Desktop Only and everything below it
        // scroll fully into view above the bar rather than underneath it.
        final page = find.byType(InferenceProfileForm);
        expect(tester.getBottomLeft(bar).dy, tester.getBottomLeft(page).dy);
        final list = find.byType(Scrollable).first;
        expect(tester.getBottomLeft(list).dy, tester.getTopLeft(bar).dy);
      },
    );

    testWidgets(
      'bottom bar shows "No unsaved changes" on a blank form and clears it '
      'once dirty — without pre-blocking Save, whose validation runs on tap',
      (tester) async {
        await tester.pumpWidget(buildSubject());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('No unsaved changes'), findsOneWidget);

        // Only a description: the name is still empty, but the bar does not
        // claim errors — `_save` surfaces them inline when tapped.
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Description'),
          'Just a note',
        );
        await tester.pump();

        expect(find.text('No unsaved changes'), findsNothing);
        expect(find.text('Please fix errors before saving'), findsNothing);
        final save = tester.widget<DesignSystemButton>(
          find.widgetWithIcon(DesignSystemButton, LottiIcons.save),
        );
        expect(save.onPressed, isNotNull);
      },
    );

    testWidgets('bottom bar Cancel leaves the form without saving', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const InferenceProfileForm(),
                    ),
                  ),
                  child: const Text('open-form'),
                ),
              ),
            ),
          ),
          overrides: [
            inferenceProfileControllerProvider.overrideWith(
              () => fakeProfileController,
            ),
            aiConfigByTypeControllerProvider(
              AiConfigType.model,
            ).overrideWith(() => _FakeAiConfigByTypeController(const [])),
            aiConfigByTypeControllerProvider(
              AiConfigType.inferenceProvider,
            ).overrideWith(() => _FakeAiConfigByTypeController(const [])),
            pairedSyncNodesProvider.overrideWith((_) => Stream.value([])),
            localVectorClockHostIdProvider.overrideWith((_) async => null),
          ],
        ),
      );

      await tester.tap(find.text('open-form'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Profile Name'),
        'Discarded',
      );
      await tester.pump();

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.text('Create Profile'), findsNothing);
      expect(find.text('open-form'), findsOneWidget);
      expect(fakeProfileController.savedProfiles, isEmpty);
    });

    testWidgets(
      'AppBar back arrow routes through popAiSettingsDetail — when the '
      'form is pushed onto a navigator, tapping the arrow pops the route '
      'and the outer launcher button is visible again (proves the leading '
      "IconButton is wired to the shared back affordance, not Material's "
      'default `Navigator.maybePop()` which would no-op on desktop '
      'master/detail).',
      (tester) async {
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const InferenceProfileForm(),
                      ),
                    ),
                    child: const Text('open-form'),
                  ),
                ),
              ),
            ),
            overrides: [
              inferenceProfileControllerProvider.overrideWith(
                () => fakeProfileController,
              ),
              aiConfigByTypeControllerProvider(
                AiConfigType.model,
              ).overrideWith(() => _FakeAiConfigByTypeController(const [])),
              aiConfigByTypeControllerProvider(
                AiConfigType.inferenceProvider,
              ).overrideWith(() => _FakeAiConfigByTypeController(const [])),
            ],
          ),
        );

        await tester.tap(find.text('open-form'));
        await tester.pumpAndSettle();

        // The form is now mounted; confirm by finding its create title.
        expect(find.text('Create Profile'), findsOneWidget);

        await tester.tap(find.byIcon(LottiIcons.back));
        await tester.pumpAndSettle();

        // After back-tap the route should have popped: outer button
        // visible again, form gone.
        expect(find.text('open-form'), findsOneWidget);
        expect(find.text('Create Profile'), findsNothing);
      },
    );

    testWidgets('validates name is required', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Save stays disabled until the form is dirty, so dirty it via the
      // description (leaving the name empty), then save — the name validator
      // should reject the empty name.
      await tester.enterText(find.byType(TextFormField).at(1), 'a description');
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('A profile name is required'), findsOneWidget);
    });

    testWidgets('shows desktop-only toggle with description', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Scroll down to the desktop toggle (may be off-screen with 5 slots).
      await tester.scrollUntilVisible(
        find.text('Desktop Only'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Desktop Only'), findsOneWidget);
      expect(
        find.text(
          'Only available on desktop platforms (e.g. for local models)',
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows select model placeholder for empty slots', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Verify each model slot label and its placeholder are present.
      // Use scrollUntilVisible since the ListView may not render all at once.
      for (final label in [
        'Default model *',
        'Chat model',
        'High-end model',
        'Image Recognition',
        'Transcription',
        'Audio post-processing',
        'Image Generation',
      ]) {
        await tester.scrollUntilVisible(
          find.text(label),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text(label), findsOneWidget);
      }
      // At least the visible slots should show placeholders.
      expect(find.text('Choose a model…'), findsAtLeastNWidgets(1));
    });

    testWidgets('shows snackbar when saving without thinking model', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Enter a name to pass validation.
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Profile Name'),
        'Test Profile',
      );
      await tester.pump();

      // Tap save — no thinking model selected.
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.text('A default model is required'),
        findsOneWidget,
      );
    });

    testWidgets('saves profile and pops when thinking model is selected', (
      tester,
    ) async {
      final thinkingModel = AiConfig.model(
        id: 'tm-1',
        name: 'Flash',
        providerModelId: 'models/flash',
        inferenceProviderId: 'prov-1',
        createdAt: DateTime(2024),
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: false,
        supportsFunctionCalling: true,
      ) as AiConfigModel;

      final provider = AiConfig.inferenceProvider(
        id: 'prov-1',
        name: 'Provider',
        baseUrl: 'https://example.com',
        apiKey: 'key',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      ) as AiConfigInferenceProvider;

      await tester.pumpWidget(
        buildSubject(
          models: [thinkingModel],
          providers: [provider],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Enter name.
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Profile Name'),
        'My New Profile',
      );

      // Tap the thinking model slot InkWell to open picker.
      await tester.tap(find.byType(InkWell).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Select the model.
      await tester.tap(find.text('Flash'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Tap save.
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Verify the profile was saved.
      expect(fakeProfileController.savedProfiles, hasLength(1));
      expect(fakeProfileController.savedProfiles.first.name, 'My New Profile');
      expect(
        fakeProfileController.savedProfiles.first.thinkingModelId,
        'tm-1',
      );
      // A new profile summarizes its recordings until switched off.
      expect(fakeProfileController.savedProfiles.first.skillAssignments, const [
        SkillAssignment(skillId: skillAudioSummaryId, automate: true),
      ]);
    });

    testWidgets('shows error snackbar when save fails', (tester) async {
      fakeProfileController.shouldThrowOnSave = true;

      final existingProfile = testInferenceProfile(
        id: 'p1',
        name: 'Existing',
      );

      await tester.pumpWidget(
        buildSubject(existingProfile: existingProfile),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Dirty the form (Save is disabled until then), then trigger the
      // failing save.
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Profile Name'),
        'Existing edited',
      );
      await tester.pump();
      // Tap save — has name and thinking model from existing profile.
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Error snackbar should appear.
      expect(find.text('Error'), findsOneWidget);
    });

    testWidgets('model slot shows selected model name', (tester) async {
      final thinkingModel = AiConfig.model(
        id: 'tm-1',
        name: 'Gemini Pro',
        providerModelId: 'models/gemini-pro',
        inferenceProviderId: 'prov-1',
        createdAt: DateTime(2024),
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: false,
        supportsFunctionCalling: true,
      ) as AiConfigModel;

      // Editing a profile that already has this model selected.
      final profile = testInferenceProfile(
        id: 'p1',
        name: 'My Profile',
        thinkingModelId: 'models/gemini-pro',
      );

      await tester.pumpWidget(
        buildSubject(
          existingProfile: profile,
          models: [thinkingModel],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // The model name should be shown in the thinking slot.
      expect(find.text('Gemini Pro'), findsOneWidget);
    });

    testWidgets(
      'model slot shows unavailable message (not the raw id) when the '
      'model no longer resolves — e.g. its provider was deleted and its '
      'models were cascade-removed',
      (tester) async {
        // Edit a profile whose slot points at a model id that no longer
        // matches any loaded model row, as happens after the model's
        // inference provider is deleted.
        final profile = testInferenceProfile(
          id: 'p1',
          name: 'My Profile',
          thinkingModelId: 'models/unknown-model',
        );

        await tester.pumpWidget(
          buildSubject(existingProfile: profile),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // The dangling slot shows a clear "unavailable" message instead of
        // leaking the raw composite id.
        expect(
          find.text('Model unavailable — its provider may have been removed'),
          findsOneWidget,
        );
        expect(find.text('models/unknown-model'), findsNothing);
      },
    );

    testWidgets(
      'unavailable slot keeps its clear (×) action so the dangling '
      'reference can be reset',
      (tester) async {
        final profile = testInferenceProfile(
          id: 'p1',
          name: 'My Profile',
          thinkingModelId: 'models/unknown-model',
        );

        await tester.pumpWidget(
          buildSubject(existingProfile: profile),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // The unavailable message is shown and a clear button is present.
        expect(
          find.text('Model unavailable — its provider may have been removed'),
          findsOneWidget,
        );
        final field = tester.widget<SettingsPickerField>(
          _pickerField('Default model *'),
        );
        expect(field.enabled, isTrue);

        // Clearing the slot drops the dangling id and reveals the
        // placeholder again.
        await tester.tap(find.byIcon(LottiIcons.close).first);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(
          find.text('Model unavailable — its provider may have been removed'),
          findsNothing,
        );
        expect(find.text('Choose a model…'), findsAtLeastNWidgets(1));
      },
    );

    testWidgets('clear button removes selected model', (tester) async {
      final thinkingModel = AiConfig.model(
        id: 'tm-1',
        name: 'Flash',
        providerModelId: 'models/flash',
        inferenceProviderId: 'prov-1',
        createdAt: DateTime(2024),
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: false,
        supportsFunctionCalling: true,
      ) as AiConfigModel;

      final profile = testInferenceProfile(
        id: 'p1',
        name: 'My Profile',
        thinkingModelId: 'models/flash',
      );

      await tester.pumpWidget(
        buildSubject(
          existingProfile: profile,
          models: [thinkingModel],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Initially the model name is shown.
      expect(find.text('Flash'), findsOneWidget);

      // Tap the clear button.
      await tester.tap(find.byIcon(LottiIcons.close));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Model name should be gone, placeholder shown.
      expect(find.text('Flash'), findsNothing);
      // Should now show placeholder or raw ID gone.
      expect(find.text('Choose a model…'), findsAtLeastNWidgets(1));
    });

    testWidgets('desktop-only toggle changes value', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final desktopToggle = find.widgetWithText(
        ListTile,
        'Desktop Only',
      );

      // Scroll down to make the toggle visible.
      await tester.scrollUntilVisible(
        desktopToggle,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Initially off.
      var switchTile = _toggleIn(tester, desktopToggle);
      expect(switchTile.value, isFalse);

      // Toggle on by tapping the row (ListTile.onTap).
      await tester.tap(desktopToggle);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      switchTile = _toggleIn(tester, desktopToggle);
      expect(switchTile.value, isTrue);

      // Toggle back off by tapping the DesignSystemToggle itself (its
      // onChanged), not the row.
      await tester.tap(
        find.descendant(
          of: desktopToggle,
          matching: find.byType(DesignSystemToggle),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      switchTile = _toggleIn(tester, desktopToggle);
      expect(switchTile.value, isFalse);
    });

    testWidgets(
      'create mode: toggling desktop-only alone marks the form dirty',
      (tester) async {
        await tester.pumpWidget(buildSubject());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        DesignSystemButton saveButton() => tester.widget<DesignSystemButton>(
          find.widgetWithIcon(DesignSystemButton, LottiIcons.save),
        );

        // A blank create form is not dirty -> Save disabled.
        expect(saveButton().onPressed, isNull);

        // Toggle desktop-only without touching the name or any model slot.
        final desktopToggle = find.widgetWithText(ListTile, 'Desktop Only');
        await tester.scrollUntilVisible(
          desktopToggle,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(desktopToggle);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Even though nothing else was set, the form now reports dirty, so Save
        // is enabled (validity is enforced separately, inside _save).
        expect(saveButton().onPressed, isNotNull);
      },
    );

    testWidgets('description field is shown and editable', (tester) async {
      await tester.pumpWidget(buildSubject());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Description'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Description'),
        'A helpful profile',
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('A helpful profile'), findsOneWidget);
    });

    testWidgets('only shows models matching slot filter in picker', (
      tester,
    ) async {
      // Create a model that supports function calling (thinking slot).
      final thinkingModel = AiConfig.model(
        id: 'tm-1',
        name: 'Thinking Model',
        providerModelId: 'models/thinking',
        inferenceProviderId: 'prov-1',
        createdAt: DateTime(2024),
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: false,
        supportsFunctionCalling: true,
      );
      // Create a model that does NOT support function calling.
      final otherModel = AiConfig.model(
        id: 'tm-2',
        name: 'Other Model',
        providerModelId: 'models/other',
        inferenceProviderId: 'prov-1',
        createdAt: DateTime(2024),
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: false,
      );

      await tester.pumpWidget(
        buildSubject(models: [thinkingModel, otherModel]),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Open the thinking model picker by tapping the InkWell wrapping the slot.
      // The first InputDecorator is the thinking slot.
      await tester.tap(find.byType(InkWell).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Only the thinking model should appear (filtered by supportsFunctionCalling).
      expect(find.text('Thinking Model'), findsOneWidget);
      expect(find.text('Other Model'), findsNothing);
    });

    testWidgets('model picker shows branded provider header and wire IDs', (
      tester,
    ) async {
      final thinkingModel = AiConfig.model(
        id: 'tm-1',
        name: 'Flash',
        providerModelId: 'models/flash',
        inferenceProviderId: 'prov-1',
        createdAt: DateTime(2024),
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: false,
        supportsFunctionCalling: true,
      );
      final secondModel = AiConfig.model(
        id: 'tm-2',
        name: 'Pro',
        providerModelId: 'models/pro',
        inferenceProviderId: 'prov-1',
        createdAt: DateTime(2024),
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: false,
        supportsFunctionCalling: true,
      );

      final provider = AiConfig.inferenceProvider(
        id: 'prov-1',
        name: 'Google Gemini',
        baseUrl: 'https://example.com',
        apiKey: 'key',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );

      await tester.pumpWidget(
        buildSubject(
          models: [thinkingModel, secondModel],
          providers: [provider],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Open the thinking model picker.
      await tester.tap(find.byType(InkWell).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Google Gemini'), findsOneWidget);
      expect(find.textContaining('models/flash'), findsOneWidget);
      expect(find.textContaining('models/pro'), findsOneWidget);
    });

    testWidgets('model picker shows checkmark for selected model', (
      tester,
    ) async {
      final thinkingModel = AiConfig.model(
        id: 'tm-1',
        name: 'Flash',
        providerModelId: 'models/flash',
        inferenceProviderId: 'prov-1',
        createdAt: DateTime(2024),
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: false,
        supportsFunctionCalling: true,
      );
      final secondModel = AiConfig.model(
        id: 'tm-2',
        name: 'Pro',
        providerModelId: 'models/pro',
        inferenceProviderId: 'prov-1',
        createdAt: DateTime(2024),
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: false,
        supportsFunctionCalling: true,
      );

      // Editing a profile that already has this model selected.
      final profile = testInferenceProfile(
        id: 'p1',
        name: 'My Profile',
        thinkingModelId: 'models/flash',
      );

      await tester.pumpWidget(
        buildSubject(
          existingProfile: profile,
          models: [thinkingModel, secondModel],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Open the thinking model picker.
      await tester.tap(find.byType(InkWell).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Selected model should show a check icon.
      expect(find.byIcon(LottiIcons.confirm), findsOneWidget);
    });

    group('shared provider/model picker integration', () {
      // Three thinking-eligible models across two providers exercise the
      // provider-first navigation used everywhere model selection appears.
      final flashModel = AiConfig.model(
        id: 'm-1',
        name: 'Gemini Flash',
        providerModelId: 'models/gemini-flash',
        inferenceProviderId: 'prov-google',
        createdAt: DateTime(2024),
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: false,
        supportsFunctionCalling: true,
      );
      final proModel = AiConfig.model(
        id: 'm-2',
        name: 'Gemini Pro',
        providerModelId: 'models/gemini-pro',
        inferenceProviderId: 'prov-google',
        createdAt: DateTime(2024),
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: false,
        supportsFunctionCalling: true,
      );
      final sonnetModel = AiConfig.model(
        id: 'm-3',
        name: 'Claude Sonnet',
        providerModelId: 'models/claude-sonnet',
        inferenceProviderId: 'prov-anthropic',
        createdAt: DateTime(2024),
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: false,
        supportsFunctionCalling: true,
      );

      final googleProvider = AiConfig.inferenceProvider(
        id: 'prov-google',
        name: 'Google Gemini',
        baseUrl: 'https://example.com',
        apiKey: 'key',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.gemini,
      );
      final anthropicProvider = AiConfig.inferenceProvider(
        id: 'prov-anthropic',
        name: 'Anthropic Claude',
        baseUrl: 'https://example.com',
        apiKey: 'key',
        createdAt: DateTime(2024),
        inferenceProviderType: InferenceProviderType.anthropic,
      );

      Future<void> openThinkingPicker(WidgetTester tester) async {
        tester.view.physicalSize = const Size(1000, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.tap(find.byType(InkWell).first);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      }

      testWidgets(
        'opens with provider rows instead of a mixed flat model list',
        (tester) async {
          await tester.pumpWidget(
            buildSubject(
              models: [flashModel, proModel, sonnetModel],
              providers: [googleProvider, anthropicProvider],
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          await openThinkingPicker(tester);

          expect(find.text('Google Gemini'), findsWidgets);
          expect(find.text('Anthropic Claude'), findsOneWidget);
          expect(find.text('Gemini Flash'), findsNothing);
          expect(find.text('Gemini Pro'), findsNothing);
          expect(find.text('Claude Sonnet'), findsNothing);
        },
      );

      testWidgets(
        'choosing a provider shows only that provider models',
        (tester) async {
          await tester.pumpWidget(
            buildSubject(
              models: [flashModel, proModel, sonnetModel],
              providers: [googleProvider, anthropicProvider],
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          await openThinkingPicker(tester);

          await tester.tap(find.text('Google Gemini'));
          await tester.pump(const Duration(milliseconds: 300));

          expect(find.text('Gemini Flash'), findsOneWidget);
          expect(find.text('Gemini Pro'), findsOneWidget);
          expect(find.text('Claude Sonnet'), findsNothing);
        },
      );

      testWidgets(
        'choosing a model closes the picker and updates the slot field',
        (tester) async {
          await tester.pumpWidget(
            buildSubject(
              models: [flashModel, proModel, sonnetModel],
              providers: [googleProvider, anthropicProvider],
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          await openThinkingPicker(tester);

          await tester.tap(find.text('Anthropic Claude'));
          await tester.pump(const Duration(milliseconds: 300));
          final sonnetRow = tester
              .widgetList<DesignSystemListItem>(
                find.byType(DesignSystemListItem),
              )
              .singleWhere((row) => row.title == 'Claude Sonnet');
          sonnetRow.onTap!();
          await tester.pump(const Duration(seconds: 1));

          final thinkingField = tester.widget<SettingsPickerField>(
            _pickerField('Default model *'),
          );
          expect(thinkingField.valueText, 'Claude Sonnet');
          expect(
            find
                .descendant(
                  of: _pickerField('Default model *'),
                  matching: find.text('Choose a model…'),
                )
                .hitTestable(),
            findsNothing,
          );
        },
      );

      testWidgets(
        'provider model page can return to the provider list',
        (tester) async {
          await tester.pumpWidget(
            buildSubject(
              models: [flashModel, proModel, sonnetModel],
              providers: [googleProvider, anthropicProvider],
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          await openThinkingPicker(tester);

          await tester.tap(find.text('Google Gemini'));
          await tester.pump(const Duration(milliseconds: 300));
          final backButton = tester.widget<IconButton>(
            find
                .ancestor(
                  of: find.byIcon(LottiIcons.back).last,
                  matching: find.byType(IconButton),
                )
                .first,
          );
          backButton.onPressed!();
          // The first frame starts Wolt's page transition; the second lets the
          // newly active page become interactive.
          await tester.pump(const Duration(milliseconds: 300));
          await tester.pump(const Duration(milliseconds: 300));

          final providerRows = tester
              .widgetList<DesignSystemListItem>(
                find.byType(DesignSystemListItem),
              )
              .where(
                (row) =>
                    row.title == 'Google Gemini' ||
                    row.title == 'Anthropic Claude',
              )
              .toList();
          expect(
            providerRows.map((row) => row.title),
            containsAll(<String>['Google Gemini', 'Anthropic Claude']),
          );
          expect(find.text('Gemini Flash').hitTestable(), findsNothing);
        },
      );
    });

    testWidgets('saves profile with description', (tester) async {
      final thinkingModel = AiConfig.model(
        id: 'tm-1',
        name: 'Flash',
        providerModelId: 'models/flash',
        inferenceProviderId: 'prov-1',
        createdAt: DateTime(2024),
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: false,
        supportsFunctionCalling: true,
      ) as AiConfigModel;

      await tester.pumpWidget(
        buildSubject(models: [thinkingModel]),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Enter name.
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Profile Name'),
        'Described Profile',
      );

      // Enter description.
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Description'),
        'A test description',
      );

      // Select thinking model.
      await tester.tap(find.byType(InkWell).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Flash'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Save.
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(fakeProfileController.savedProfiles, hasLength(1));
      expect(
        fakeProfileController.savedProfiles.first.description,
        'A test description',
      );
    });

    testWidgets('saves profile with desktop-only enabled', (tester) async {
      final thinkingModel = AiConfig.model(
        id: 'tm-1',
        name: 'Flash',
        providerModelId: 'models/flash',
        inferenceProviderId: 'prov-1',
        createdAt: DateTime(2024),
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: false,
        supportsFunctionCalling: true,
      ) as AiConfigModel;

      await tester.pumpWidget(
        buildSubject(models: [thinkingModel]),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Enter name.
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Profile Name'),
        'Desktop Profile',
      );

      // Select thinking model.
      await tester.tap(find.byType(InkWell).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Flash'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Scroll down and enable desktop-only toggle.
      final desktopToggle = find.widgetWithText(
        ListTile,
        'Desktop Only',
      );
      await tester.scrollUntilVisible(
        desktopToggle,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(desktopToggle);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Scroll back up to Save button.
      await tester.scrollUntilVisible(
        find.text('Save'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Save.
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(fakeProfileController.savedProfiles, hasLength(1));
      expect(fakeProfileController.savedProfiles.first.desktopOnly, isTrue);
    });

    testWidgets(
      'preserves pinnedHostId on save when the form has no pin selector yet',
      (tester) async {
        // Regression guard: PR4 will add an explicit pinning selector, but
        // until then every form save must carry through whatever pin the
        // user (or sync) stored on the profile — otherwise an unrelated edit
        // (rename, description tweak, slot change) silently disables the
        // synced-audio auto-trigger for this profile.
        final profile = testInferenceProfile(
          id: 'pinned-profile',
          name: 'Pinned Studio',
          pinnedHostId: 'host-uuid-abc',
        );

        await tester.pumpWidget(buildSubject(existingProfile: profile));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Make an unrelated edit (rename) so Save enables, then save — the
        // pin must still carry through.
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Profile Name'),
          'Pinned Studio renamed',
        );
        await tester.pump();
        await tester.tap(find.text('Save'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(fakeProfileController.savedProfiles, hasLength(1));
        expect(
          fakeProfileController.savedProfiles.first.pinnedHostId,
          'host-uuid-abc',
        );
      },
    );

    group('skill assignments', () {
      testWidgets('shows skill assignment section with skill names', (
        tester,
      ) async {
        await tester.pumpWidget(buildSubject());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Scroll down to find the skills section.
        await tester.scrollUntilVisible(
          find.text('Automated Skills'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Automated Skills'), findsOneWidget);

        // All transcription and imageAnalysis skills should be listed.
        final relevantSkills = builtInSkills.where(
          (s) =>
              s.skillType == SkillType.transcription ||
              s.skillType == SkillType.imageAnalysis,
        );
        for (final skill in relevantSkills) {
          expect(find.text(skill.name), findsOneWidget);
        }
      });

      testWidgets('skill toggle disabled when required model slot is empty', (
        tester,
      ) async {
        await tester.pumpWidget(buildSubject());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Scroll to skill assignments.
        await tester.scrollUntilVisible(
          find.text('Automated Skills'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // All skill toggles should be disabled (no model set).
        // Find skill tiles (not the desktop-only toggle).
        final skillTiles = tester
            .widgetList<DesignSystemToggle>(find.byType(DesignSystemToggle))
            .where((t) => !t.enabled)
            .toList();

        // All skill tiles should be disabled since no model slots are set.
        final relevantSkillCount = builtInSkills
            .where(
              (s) =>
                  s.skillType == SkillType.transcription ||
                  s.skillType == SkillType.imageAnalysis ||
                  s.skillType == SkillType.audioSummary,
            )
            .length;
        expect(skillTiles.length, relevantSkillCount);
      });

      testWidgets(
        'skill toggle enabled when required model slot is populated',
        (tester) async {
          // Profile with transcription model set.
          final profile = testInferenceProfile(
            id: 'p1',
            name: 'With Transcription',
            transcriptionModelId: 'models/whisper',
          );

          await tester.pumpWidget(buildSubject(existingProfile: profile));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          // Scroll to skill assignments.
          await tester.scrollUntilVisible(
            find.text('Automated Skills'),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          // Transcription skill tiles should be enabled.
          final transcriptionSkills = builtInSkills.where(
            (s) => s.skillType == SkillType.transcription,
          );
          for (final skill in transcriptionSkills) {
            final tileFinder = find.widgetWithText(ListTile, skill.name);
            expect(tileFinder, findsOneWidget);
            final tile = _toggleIn(tester, tileFinder);
            expect(tile.enabled, isTrue);
          }
        },
      );

      testWidgets(
        'toggling skill on and saving includes it in skillAssignments',
        (
          tester,
        ) async {
          // Need a thinking model for save to work, plus a transcription model.
          final thinkingModel = AiConfig.model(
            id: 'tm-1',
            name: 'Flash',
            providerModelId: 'models/flash',
            inferenceProviderId: 'prov-1',
            createdAt: DateTime(2024),
            inputModalities: const [Modality.text],
            outputModalities: const [Modality.text],
            isReasoningModel: false,
            supportsFunctionCalling: true,
          ) as AiConfigModel;

          final profile = testInferenceProfile(
            id: 'p1',
            name: 'Skill Test',
            transcriptionModelId: 'models/whisper',
          );

          await tester.pumpWidget(
            buildSubject(
              existingProfile: profile,
              models: [thinkingModel],
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          // Scroll to the first transcription skill.
          final firstTranscriptionSkill = builtInSkills.firstWhere(
            (s) => s.skillType == SkillType.transcription,
          );
          await tester.scrollUntilVisible(
            find.text(firstTranscriptionSkill.name),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          // Toggle the skill on.
          await tester.tap(
            find.widgetWithText(ListTile, firstTranscriptionSkill.name),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          // Scroll back to Save.
          await tester.scrollUntilVisible(
            find.text('Save'),
            -200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          // Save.
          await tester.tap(find.text('Save'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

          expect(fakeProfileController.savedProfiles, hasLength(1));
          final saved = fakeProfileController.savedProfiles.first;
          expect(
            saved.skillAssignments.any(
              (a) => a.skillId == firstTranscriptionSkill.id && a.automate,
            ),
            isTrue,
          );
        },
      );

      testWidgets('preserves existing skill assignments when editing', (
        tester,
      ) async {
        const existingAssignment = SkillAssignment(
          skillId: skillTranscribeId,
          automate: true,
        );

        final profile = testInferenceProfile(
          id: 'p1',
          name: 'With Skills',
          transcriptionModelId: 'models/whisper',
          skillAssignments: [existingAssignment],
        );

        await tester.pumpWidget(buildSubject(existingProfile: profile));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Scroll to skill assignments.
        await tester.scrollUntilVisible(
          find.text('Automated Skills'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // The toggle for the transcribe skill should be on.
        final tileFinder = find.widgetWithText(
          ListTile,
          'Transcribe Audio',
        );
        expect(tileFinder, findsOneWidget);
        final tile = _toggleIn(tester, tileFinder);
        expect(tile.value, isTrue);

        // Scroll back to Save.
        await tester.scrollUntilVisible(
          find.text('Save'),
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Scroll back to the name field, make an unrelated edit so Save
        // enables, then save — the existing skill assignment must survive.
        await tester.scrollUntilVisible(
          find.widgetWithText(TextFormField, 'Profile Name'),
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Profile Name'),
          'With Skills renamed',
        );
        await tester.pump();
        await tester.tap(find.text('Save'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(fakeProfileController.savedProfiles, hasLength(1));
        final saved = fakeProfileController.savedProfiles.first;
        expect(
          saved.skillAssignments.any(
            (a) => a.skillId == skillTranscribeId && a.automate,
          ),
          isTrue,
        );
      });

      testWidgets('shows "Requires" subtitle when model slot is empty', (
        tester,
      ) async {
        await tester.pumpWidget(buildSubject());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Scroll to skill assignments.
        await tester.scrollUntilVisible(
          find.text('Automated Skills'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Should show "Requires Transcription model to be set".
        expect(
          find.text('Requires Transcription model to be set'),
          findsAtLeastNWidgets(1),
        );
      });

      testWidgets('shows "Uses" subtitle when model slot is populated', (
        tester,
      ) async {
        final profile = testInferenceProfile(
          id: 'p1',
          name: 'With Transcription',
          transcriptionModelId: 'models/whisper',
        );

        await tester.pumpWidget(buildSubject(existingProfile: profile));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Scroll to skill assignments.
        await tester.scrollUntilVisible(
          find.text('Automated Skills'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Should show "Uses Transcription model".
        expect(
          find.text('Uses the Transcription slot'),
          findsAtLeastNWidgets(1),
        );
      });
    });

    testWidgets('shows high-end thinking model when editing profile', (
      tester,
    ) async {
      final thinkingModel = AiConfig.model(
        id: 'tm-1',
        name: 'Flash',
        providerModelId: 'models/flash',
        inferenceProviderId: 'prov-1',
        createdAt: DateTime(2024),
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: false,
        supportsFunctionCalling: true,
      ) as AiConfigModel;

      final proModel = AiConfig.model(
        id: 'tm-2',
        name: 'Gemini Pro',
        providerModelId: 'models/gemini-pro',
        inferenceProviderId: 'prov-1',
        createdAt: DateTime(2024),
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: true,
      ) as AiConfigModel;

      final profile = testInferenceProfile(
        id: 'p1',
        name: 'My Profile',
        thinkingModelId: 'models/flash',
        thinkingHighEndModelId: 'models/gemini-pro',
      );

      await tester.pumpWidget(
        buildSubject(
          existingProfile: profile,
          models: [thinkingModel, proModel],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // The regular thinking model should be shown.
      expect(find.text('Flash'), findsOneWidget);

      // Scroll to the high-end slot and verify the model name is shown.
      await tester.scrollUntilVisible(
        find.text('Gemini Pro'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Gemini Pro'), findsOneWidget);
    });

    testWidgets('saves profile with high-end thinking model', (tester) async {
      final thinkingModel = AiConfig.model(
        id: 'tm-1',
        name: 'Flash',
        providerModelId: 'models/flash',
        inferenceProviderId: 'prov-1',
        createdAt: DateTime(2024),
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: false,
        supportsFunctionCalling: true,
      ) as AiConfigModel;

      final proModel = AiConfig.model(
        id: 'tm-2',
        name: 'Gemini Pro',
        providerModelId: 'models/gemini-pro',
        inferenceProviderId: 'prov-1',
        createdAt: DateTime(2024),
        inputModalities: const [Modality.text],
        outputModalities: const [Modality.text],
        isReasoningModel: true,
      ) as AiConfigModel;

      // Editing a profile that already has thinking model set.
      final profile = testInferenceProfile(
        id: 'p1',
        name: 'Pro Profile',
      );

      await tester.pumpWidget(
        buildSubject(
          existingProfile: profile,
          models: [thinkingModel, proModel],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Scroll to the high-end slot and select a model.
      await tester.scrollUntilVisible(
        find.text('High-end model', skipOffstage: false),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Tap the high-end thinking slot (second InkWell).
      await tester.tap(_pickerTapTarget('High-end model').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Select Gemini Pro.
      await tester.tap(find.text('Gemini Pro'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Scroll back to Save.
      await tester.scrollUntilVisible(
        find.text('Save'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Save.
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(fakeProfileController.savedProfiles, hasLength(1));
      final saved = fakeProfileController.savedProfiles.first;
      expect(saved.thinkingHighEndModelId, 'tm-2');
    });

    testWidgets('preserves existing profile ID when editing', (tester) async {
      final existingProfile = testInferenceProfile(
        id: 'existing-uuid',
        name: 'Original',
      );

      await tester.pumpWidget(
        buildSubject(existingProfile: existingProfile),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Make an unrelated edit (rename) so Save enables, then save — the ID
      // must be preserved.
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Profile Name'),
        'Original renamed',
      );
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Verify the saved profile kept the original ID.
      expect(fakeProfileController.savedProfiles, hasLength(1));
      expect(fakeProfileController.savedProfiles.first.id, 'existing-uuid');
    });
  });

  group('model slot onModelSelected callbacks', () {
    // Shared models for each slot type.
    final imageRecognitionModel = AiConfig.model(
      id: 'ir-1',
      name: 'Vision Model',
      providerModelId: 'models/vision',
      inferenceProviderId: 'prov-1',
      createdAt: DateTime(2024),
      inputModalities: const [Modality.text, Modality.image],
      outputModalities: const [Modality.text],
      isReasoningModel: false,
    ) as AiConfigModel;

    final transcriptionModel = AiConfig.model(
      id: 'tr-1',
      name: 'Whisper',
      providerModelId: 'models/whisper',
      inferenceProviderId: 'prov-1',
      createdAt: DateTime(2024),
      inputModalities: const [Modality.audio],
      outputModalities: const [Modality.text],
      isReasoningModel: false,
    ) as AiConfigModel;

    final imageGenerationModel = AiConfig.model(
      id: 'ig-1',
      name: 'Imagen',
      providerModelId: 'models/imagen',
      inferenceProviderId: 'prov-1',
      createdAt: DateTime(2024),
      inputModalities: const [Modality.text],
      outputModalities: const [Modality.image],
      isReasoningModel: false,
    ) as AiConfigModel;

    final thinkingModel = AiConfig.model(
      id: 'tm-1',
      name: 'Flash',
      providerModelId: 'models/flash',
      inferenceProviderId: 'prov-1',
      createdAt: DateTime(2024),
      inputModalities: const [Modality.text],
      outputModalities: const [Modality.text],
      isReasoningModel: false,
      supportsFunctionCalling: true,
    ) as AiConfigModel;

    testWidgets(
      'selecting image recognition model sets imageRecognitionModelId on save',
      (tester) async {
        final profile = testInferenceProfile(
          id: 'p1',
          name: 'IR Profile',
        );

        await tester.pumpWidget(
          buildSubject(
            existingProfile: profile,
            models: [thinkingModel, imageRecognitionModel],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Scroll to the Image Recognition slot.
        await tester.scrollUntilVisible(
          find.text('Image Recognition', skipOffstage: false),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Open the image recognition picker.
        final irSlot = _pickerTapTarget('Image Recognition').first;
        await tester.ensureVisible(irSlot);
        await tester.tap(irSlot);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Select the vision model.
        await tester.tap(find.text('Vision Model'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Scroll back to save.
        await tester.scrollUntilVisible(
          find.text('Save'),
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        await tester.tap(find.text('Save'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(fakeProfileController.savedProfiles, hasLength(1));
        // Slots persist the canonical AiConfigModel.id, not the wire-level
        // providerModelId.
        expect(
          fakeProfileController.savedProfiles.first.imageRecognitionModelId,
          'ir-1',
        );
      },
    );

    testWidgets(
      'selecting transcription model sets transcriptionModelId on save',
      (tester) async {
        final profile = testInferenceProfile(
          id: 'p2',
          name: 'Transcription Profile',
        );

        await tester.pumpWidget(
          buildSubject(
            existingProfile: profile,
            models: [thinkingModel, transcriptionModel],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Scroll to the Transcription slot.
        await tester.scrollUntilVisible(
          find.text('Transcription', skipOffstage: false),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Open the transcription picker.
        final trSlot = _pickerTapTarget('Transcription').first;
        await tester.ensureVisible(trSlot);
        await tester.tap(trSlot);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Select the whisper model.
        await tester.tap(find.text('Whisper'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Scroll back to save.
        await tester.scrollUntilVisible(
          find.text('Save'),
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        await tester.tap(find.text('Save'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(fakeProfileController.savedProfiles, hasLength(1));
        // Slots persist the canonical AiConfigModel.id, not the wire-level
        // providerModelId.
        expect(
          fakeProfileController.savedProfiles.first.transcriptionModelId,
          'tr-1',
        );
      },
    );

    testWidgets(
      'selecting image generation model sets imageGenerationModelId on save',
      (tester) async {
        final profile = testInferenceProfile(
          id: 'p3',
          name: 'Image Gen Profile',
        );

        await tester.pumpWidget(
          buildSubject(
            existingProfile: profile,
            models: [thinkingModel, imageGenerationModel],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Scroll to the Image Generation slot.
        await tester.scrollUntilVisible(
          find.text('Image Generation', skipOffstage: false),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Open the image generation picker.
        final igSlot = _pickerTapTarget('Image Generation').first;
        await tester.ensureVisible(igSlot);
        await tester.tap(igSlot);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Select the imagen model.
        await tester.tap(find.text('Imagen'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Scroll back to save.
        await tester.scrollUntilVisible(
          find.text('Save'),
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        await tester.tap(find.text('Save'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(fakeProfileController.savedProfiles, hasLength(1));
        // Slots persist the canonical AiConfigModel.id, not the wire-level
        // providerModelId.
        expect(
          fakeProfileController.savedProfiles.first.imageGenerationModelId,
          'ig-1',
        );
      },
    );
  });

  group('save-time slot normalization', () {
    final visionModel = AiConfig.model(
      id: 'vision-row',
      name: 'Vision Model',
      providerModelId: 'models/vision',
      inferenceProviderId: 'prov-1',
      createdAt: DateTime(2024),
      inputModalities: const [Modality.text, Modality.image],
      outputModalities: const [Modality.text],
      isReasoningModel: false,
      supportsFunctionCalling: true,
    ) as AiConfigModel;

    AiConfigModel duplicateThinkingModel(String id) => AiConfig.model(
      id: id,
      name: 'Dup $id',
      providerModelId: 'models/dup-thinking',
      inferenceProviderId: 'prov-1',
      createdAt: DateTime(2024),
      inputModalities: const [Modality.text],
      outputModalities: const [Modality.text],
      isReasoningModel: false,
      supportsFunctionCalling: true,
    ) as AiConfigModel;

    testWidgets(
      'keeps image-analysis automation enabled when the slot resolves',
      (tester) async {
        final imageSkill = builtInSkills.firstWhere(
          (s) => s.skillType == SkillType.imageAnalysis,
        );
        final profile = testInferenceProfile(
          id: 'p-img-skill',
          name: 'Image Skill Profile',
          thinkingModelId: 'vision-row',
          imageRecognitionModelId: 'vision-row',
          skillAssignments: [
            SkillAssignment(skillId: imageSkill.id, automate: true),
          ],
        );

        await tester.pumpWidget(
          buildSubject(existingProfile: profile, models: [visionModel]),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Make an unrelated edit (rename) so Save enables, then save.
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Profile Name'),
          'Image Skill Profile renamed',
        );
        await tester.pump();
        await tester.tap(find.text('Save'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(fakeProfileController.savedProfiles, hasLength(1));
        final saved = fakeProfileController.savedProfiles.first;
        // The slot resolves to a real model row, so the automated
        // image-analysis assignment survives the save-time sanitizer.
        final assignment = saved.skillAssignments.singleWhere(
          (a) => a.skillId == imageSkill.id,
        );
        expect(assignment.automate, isTrue);
      },
    );

    testWidgets(
      'aborts the save with a toast when the thinking slot value is an '
      'ambiguous legacy id',
      (tester) async {
        // Two model rows share the legacy providerModelId the profile's
        // thinking slot still stores — persisting either would pick an
        // arbitrary row, so the save must force a re-selection instead.
        final profile = testInferenceProfile(
          id: 'p-ambiguous',
          name: 'Ambiguous Profile',
          thinkingModelId: 'models/dup-thinking',
        );

        await tester.pumpWidget(
          buildSubject(
            existingProfile: profile,
            models: [
              duplicateThinkingModel('dup-a'),
              duplicateThinkingModel('dup-b'),
            ],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Make an unrelated edit (rename) so Save enables, then save — the
        // ambiguous thinking slot must still abort the save.
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Profile Name'),
          'Ambiguous Profile renamed',
        );
        await tester.pump();
        await tester.tap(find.text('Save'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(fakeProfileController.savedProfiles, isEmpty);
        expect(find.text('A default model is required'), findsOneWidget);
      },
    );
  });

  testWidgets(
    'ProfilePinningSelector onChanged updates pinnedHostId on save',
    (tester) async {
      // Provide a sync node so the pinning dropdown has an eligible option.
      final knownNode = SyncNodeProfile(
        hostId: 'host-device-x',
        displayName: 'Device X',
        platform: 'macos',
        // No capabilities → eligible when profile has no local-only models.
        capabilities: const [],
        updatedAt: DateTime(2024),
      );

      final profile = testInferenceProfile(
        id: 'pinning-profile',
        name: 'Pinning Test',
      );

      await tester.pumpWidget(
        buildSubject(
          existingProfile: profile,
          knownNodes: [knownNode],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Scroll to the pinning dropdown.
      await tester.scrollUntilVisible(
        find.text('Not pinned (no auto-trigger)'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Open the dropdown and pick Device X.
      await tester.tap(find.text('Not pinned (no auto-trigger)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('Device X').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Scroll to save button.
      await tester.scrollUntilVisible(
        find.text('Save'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(fakeProfileController.savedProfiles, hasLength(1));
      expect(
        fakeProfileController.savedProfiles.first.pinnedHostId,
        'host-device-x',
      );
    },
  );

  group('_sanitizedSkillAssignments edge cases', () {
    // A thinking model used for save to succeed.
    final thinkingModel = AiConfig.model(
      id: 'tm-1',
      name: 'Flash',
      providerModelId: 'models/flash',
      inferenceProviderId: 'prov-1',
      createdAt: DateTime(2024),
      inputModalities: const [Modality.text],
      outputModalities: const [Modality.text],
      isReasoningModel: false,
      supportsFunctionCalling: true,
    ) as AiConfigModel;

    testWidgets(
      'unknown skillId is preserved as-is in saved skillAssignments',
      (tester) async {
        // An assignment with a skill ID that is NOT in builtInSkills —
        // exercises the `unknown.add(a)` path (line 342).
        const unknownAssignment = SkillAssignment(
          skillId: 'skill-unknown-999',
          automate: true,
        );

        final profile = testInferenceProfile(
          id: 'unk-p',
          name: 'Unknown Skill',
          skillAssignments: [unknownAssignment],
        );

        await tester.pumpWidget(
          buildSubject(
            existingProfile: profile,
            models: [thinkingModel],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Make an unrelated edit (rename) so Save enables, then save.
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Profile Name'),
          'Unknown Skill renamed',
        );
        await tester.pump();
        await tester.tap(find.text('Save'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(fakeProfileController.savedProfiles, hasLength(1));
        final saved = fakeProfileController.savedProfiles.first;
        // The unknown assignment must survive sanitization unchanged.
        expect(
          saved.skillAssignments.any(
            (a) => a.skillId == 'skill-unknown-999' && a.automate,
          ),
          isTrue,
        );
      },
    );

    // The form showed no toggle for the summary and wrote it as off on every
    // save, so a Gemini profile stopped summarizing its recordings.
    testWidgets('recording summary stays on through a save', (tester) async {
      final profile = testInferenceProfile(
        id: 'summary-p',
        name: 'Summary',
        thinkingModelId: 'tm-1',
        skillAssignments: const [
          SkillAssignment(skillId: skillAudioSummaryId, automate: true),
        ],
      );
      await tester.pumpWidget(
        buildSubject(existingProfile: profile, models: [thinkingModel]),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Profile Name'),
        'Summary renamed',
      );
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        fakeProfileController.savedProfiles.single.skillAssignments,
        const [SkillAssignment(skillId: skillAudioSummaryId, automate: true)],
      );
    });

    // The rows read their titles from the catalog, so a German user sees
    // German, the switch's screen-reader label included.
    testWidgets('skill rows are titled from the catalog', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          buildSubject(
            existingProfile: testInferenceProfile(
              id: 'de-p',
              name: 'Profil',
              thinkingModelId: 'tm-1',
            ),
            models: [thinkingModel],
            locale: const Locale('de'),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.scrollUntilVisible(
          find.text('Aufnahme-Zusammenfassung'),
          200,
          scrollable: find.byType(Scrollable).first,
        );

        expect(find.text('Summarize Recording'), findsNothing);
        expect(find.text('Audiotranskription'), findsOneWidget);
        expect(find.text('Bildanalyse (Aufgabenkontext)'), findsOneWidget);
        expect(
          find.bySemanticsLabel('Aufnahme-Zusammenfassung'),
          findsWidgets,
        );
      } finally {
        handle.dispose();
      }
    });

    testWidgets('recording summary toggle switches it off', (tester) async {
      final profile = testInferenceProfile(
        id: 'summary-off-p',
        name: 'Summary',
        thinkingModelId: 'tm-1',
        skillAssignments: const [
          SkillAssignment(skillId: skillAudioSummaryId, automate: true),
        ],
      );
      await tester.pumpWidget(
        buildSubject(existingProfile: profile, models: [thinkingModel]),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final tile = find.ancestor(
        of: find.text('Summarize Recording'),
        matching: find.byType(ListTile),
      );
      await tester.scrollUntilVisible(
        tile,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.descendant(
          of: tile,
          matching: find.text('Uses the Default model slot'),
        ),
        findsOneWidget,
      );
      expect(_toggleIn(tester, tile).value, isTrue);
      expect(_toggleIn(tester, tile).enabled, isTrue);

      await tester.tap(tile);
      await tester.pump();
      expect(_toggleIn(tester, tile).value, isFalse);
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        fakeProfileController.savedProfiles.single.skillAssignments,
        const [SkillAssignment(skillId: skillAudioSummaryId)],
      );
    });

    testWidgets(
      'automated skill with model present is kept automated after save',
      (tester) async {
        // automate: true + model slot populated → `if (hasModel) return a`
        // path (line 357) — assignment is preserved as automated.
        const transcribeAssignment = SkillAssignment(
          skillId: skillTranscribeId,
          automate: true,
        );

        final profile = testInferenceProfile(
          id: 'has-model-p',
          name: 'Has Model',
          transcriptionModelId: 'models/whisper',
          skillAssignments: [transcribeAssignment],
        );

        await tester.pumpWidget(
          buildSubject(
            existingProfile: profile,
            models: [thinkingModel],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Make an unrelated edit (rename) so Save enables, then save.
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Profile Name'),
          'Has Model renamed',
        );
        await tester.pump();
        await tester.tap(find.text('Save'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(fakeProfileController.savedProfiles, hasLength(1));
        final saved = fakeProfileController.savedProfiles.first;
        // The assignment must remain automate: true because the model slot
        // is populated.
        expect(
          saved.skillAssignments.any(
            (a) => a.skillId == skillTranscribeId && a.automate,
          ),
          isTrue,
        );
      },
    );

    testWidgets(
      'automated skill whose model slot is empty is reset to manual on save',
      (tester) async {
        // automate: true but no transcription model → `hasModel` is false, so
        // the assignment is rebuilt without automation (line 373).
        const transcribeAssignment = SkillAssignment(
          skillId: skillTranscribeId,
          automate: true,
        );

        // No transcriptionModelId: the automated skill has lost its slot
        // (e.g. a migrated/stale profile).
        final profile = testInferenceProfile(
          id: 'no-model-p',
          name: 'No Model',
          skillAssignments: [transcribeAssignment],
        );

        await tester.pumpWidget(
          buildSubject(
            existingProfile: profile,
            models: [thinkingModel],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Make an unrelated edit (rename) so Save enables, then save.
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Profile Name'),
          'No Model renamed',
        );
        await tester.pump();
        await tester.tap(find.text('Save'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(fakeProfileController.savedProfiles, hasLength(1));
        final saved = fakeProfileController.savedProfiles.first;
        // The assignment survives sanitization but is no longer automated.
        final assignment = saved.skillAssignments.firstWhere(
          (a) => a.skillId == skillTranscribeId,
        );
        expect(assignment.automate, isFalse);
      },
    );
  });

  group('_toggleSkillAssignment', () {
    final thinkingModel = AiConfig.model(
      id: 'tm-1',
      name: 'Flash',
      providerModelId: 'models/flash',
      inferenceProviderId: 'prov-1',
      createdAt: DateTime(2024),
      inputModalities: const [Modality.text],
      outputModalities: const [Modality.text],
      isReasoningModel: false,
      supportsFunctionCalling: true,
    ) as AiConfigModel;

    testWidgets(
      'toggling a skill OFF removes its automate flag — exercises else '
      'branch (line 379) and saves assignment with automate: false',
      (tester) async {
        // Start with the transcription skill enabled.
        const transcribeAssignment = SkillAssignment(
          skillId: skillTranscribeId,
          automate: true,
        );

        final profile = testInferenceProfile(
          id: 'toggle-off-p',
          name: 'Toggle Off',
          transcriptionModelId: 'models/whisper',
          skillAssignments: [transcribeAssignment],
        );

        await tester.pumpWidget(
          buildSubject(
            existingProfile: profile,
            models: [thinkingModel],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Scroll to skill assignments.
        await tester.scrollUntilVisible(
          find.text('Automated Skills'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Verify the toggle is currently ON.
        final tileFinder = find.widgetWithText(
          ListTile,
          'Transcribe Audio',
        );
        var tile = _toggleIn(tester, tileFinder);
        expect(tile.value, isTrue);

        // Toggle it OFF.
        await tester.tap(tileFinder);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        tile = _toggleIn(tester, tileFinder);
        expect(tile.value, isFalse);

        // Scroll to save.
        await tester.scrollUntilVisible(
          find.text('Save'),
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        await tester.tap(find.text('Save'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(fakeProfileController.savedProfiles, hasLength(1));
        final saved = fakeProfileController.savedProfiles.first;
        // The assignment must exist but with automate: false.
        expect(
          saved.skillAssignments.any(
            (a) => a.skillId == skillTranscribeId && !a.automate,
          ),
          isTrue,
        );
        expect(
          saved.skillAssignments.any(
            (a) => a.skillId == skillTranscribeId && a.automate,
          ),
          isFalse,
        );
      },
    );

    testWidgets(
      'toggling a second same-type skill ON removes the first — exercises '
      'the removeWhere same-type path (line 376) ensuring mutual exclusion',
      (tester) async {
        // Both transcription skills exist; start with skillTranscribeId ON.
        const transcribeAssignment = SkillAssignment(
          skillId: skillTranscribeId,
          automate: true,
        );

        final profile = testInferenceProfile(
          id: 'mutual-excl-p',
          name: 'Mutual Exclusion',
          transcriptionModelId: 'models/whisper',
          skillAssignments: [transcribeAssignment],
        );

        await tester.pumpWidget(
          buildSubject(
            existingProfile: profile,
            models: [thinkingModel],
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Scroll to the skills section.
        await tester.scrollUntilVisible(
          find.text('Automated Skills'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Find the "Transcribe (Task Context)" tile and toggle it ON.
        // That skill is the same SkillType.transcription, so the first
        // skill must be removed (line 376).
        final contextTileFinder = find.widgetWithText(
          ListTile,
          'Transcribe (Task Context)',
        );
        await tester.ensureVisible(contextTileFinder);
        await tester.tap(contextTileFinder);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Scroll to save.
        await tester.scrollUntilVisible(
          find.text('Save'),
          -200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        await tester.tap(find.text('Save'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(fakeProfileController.savedProfiles, hasLength(1));
        final saved = fakeProfileController.savedProfiles.first;

        // Only skillTranscribeContextId should be automated now.
        expect(
          saved.skillAssignments.any(
            (a) => a.skillId == skillTranscribeContextId && a.automate,
          ),
          isTrue,
        );
        // The original skill must NOT be automated.
        expect(
          saved.skillAssignments.any(
            (a) => a.skillId == skillTranscribeId && a.automate,
          ),
          isFalse,
        );
      },
    );
  });

  /// Modular coverage for the URL-driven entry point. Each test
  /// exercises ONE branch of the `aiConfigByIdProvider.when(...)` switch
  /// (loading / error / not-a-profile data / matching profile data) by
  /// driving the upstream Riverpod future via an override.

  group('thinking level per slot', () {
    final melious = AiTestDataFactory.createTestProvider(
      id: 'melious',
      type: InferenceProviderType.melious,
    );
    final mistral = AiTestDataFactory.createTestProvider(
      id: 'mistral',
      type: InferenceProviderType.mistral,
    );
    final deepseek = testAiModel(
      id: 'deepseek-row',
      providerModelId: 'deepseek-v4.1-flash-1017',
      inferenceProviderId: 'melious',
      name: 'DeepSeek V4.1 Flash',
    ).copyWith(supportsFunctionCalling: true);
    final glm = testAiModel(
      id: 'glm-row',
      providerModelId: 'glm-5.2',
      inferenceProviderId: 'melious',
      name: 'GLM 5.2',
    ).copyWith(supportsFunctionCalling: true);
    final large = testAiModel(
      id: 'large-row',
      providerModelId: 'mistral-large-4-0',
      inferenceProviderId: 'mistral',
      name: 'Mistral Large 4',
    );

    Future<AiConfigInferenceProfile> save(WidgetTester tester) async {
      await tester.tap(
        find.widgetWithIcon(DesignSystemButton, LottiIcons.save),
      );
      await tester.pumpAndSettle();
      return fakeProfileController.savedProfiles.single;
    }

    testWidgets('DeepSeek on Melious gets a think switch, off until switched '
        'on, and the profile saves its level', (tester) async {
      await tester.pumpWidget(
        buildSubject(
          existingProfile: testInferenceProfile(thinkingModelId: deepseek.id),
          models: [deepseek],
          providers: [melious],
        ),
      );
      await tester.pumpAndSettle();
      final row = find.widgetWithText(ListTile, 'Think before answering');
      expect(_toggleIn(tester, row).value, isFalse);

      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(_toggleIn(tester, row).value, isTrue);

      expect((await save(tester)).thinkingLevels, {
        ProfileThinkingSlot.thinking: GeminiThinkingMode.high,
      });
    });

    testWidgets('Mistral Large 4 offers only the levels it takes', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildSubject(
          existingProfile: testInferenceProfile(
            thinkingModelId: glm.id,
          ).copyWith(thinkingHighEndModelId: large.id),
          models: [glm, large],
          providers: [melious, mistral],
        ),
      );
      await tester.pumpAndSettle();
      // GLM on Melious keeps the provider's own thinking: no control.
      expect(find.text('Think before answering'), findsNothing);

      await tester.scrollUntilVisible(
        _pickerField('Thinking level'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(_pickerTapTarget('Thinking level').first);
      await tester.pumpAndSettle();
      expect(find.text('Minimal'), findsNothing);
      await tester.tap(find.text('High'));
      await tester.pumpAndSettle();

      expect((await save(tester)).thinkingLevels, {
        ProfileThinkingSlot.thinkingHighEnd: GeminiThinkingMode.high,
      });
    });

    testWidgets("choosing another model drops the slot's level", (
      tester,
    ) async {
      await tester.pumpWidget(
        buildSubject(
          existingProfile:
              testInferenceProfile(
                thinkingModelId: deepseek.id,
              ).copyWith(
                thinkingLevels: const {
                  ProfileThinkingSlot.thinking: GeminiThinkingMode.high,
                },
              ),
          models: [deepseek, glm],
          providers: [melious],
        ),
      );
      await tester.pumpAndSettle();
      expect(
        _toggleIn(
          tester,
          find.widgetWithText(ListTile, 'Think before answering'),
        ).value,
        isTrue,
      );

      await tester.tap(_pickerTapTarget('Default model *').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('GLM 5.2'));
      await tester.pumpAndSettle();
      expect(find.text('Think before answering'), findsNothing);

      final saved = await save(tester);
      expect(saved.thinkingModelId, glm.id);
      expect(saved.thinkingLevels, isEmpty);
    });

    testWidgets('Gemini 3 Pro gets the level picker and shows the level '
        'it is sent', (tester) async {
      final gemini = AiTestDataFactory.createTestProvider(
        id: 'gemini',
        type: InferenceProviderType.gemini,
      );
      final pro = testAiModel(
        id: 'pro-row',
        providerModelId: 'gemini-3.1-pro-preview',
        inferenceProviderId: 'gemini',
        name: 'Gemini 3.1 Pro',
      ).copyWith(supportsFunctionCalling: true);
      await tester.pumpWidget(
        buildSubject(
          existingProfile: testInferenceProfile(thinkingModelId: pro.id)
              .copyWith(
                thinkingLevels: const {
                  ProfileThinkingSlot.thinking: GeminiThinkingMode.medium,
                },
              ),
          models: [pro],
          providers: [gemini],
        ),
      );
      await tester.pumpAndSettle();

      // Both levels think, so no on/off switch; medium is sent as high.
      expect(find.text('Think before answering'), findsNothing);
      expect(
        find.descendant(
          of: _pickerField('Thinking level'),
          matching: find.text('High'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Mistral 5 gets the level picker, not a switch, since its '
        'low level still reasons', (tester) async {
      final flash = testAiModel(
        id: 'flash-row',
        providerModelId: 'mistral-5-0-flash',
        inferenceProviderId: 'mistral',
        name: 'Mistral 5 Flash',
      ).copyWith(supportsFunctionCalling: true);
      await tester.pumpWidget(
        buildSubject(
          existingProfile: testInferenceProfile(thinkingModelId: flash.id),
          models: [flash],
          providers: [mistral],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Think before answering'), findsNothing);
      expect(
        find.descendant(
          of: _pickerField('Thinking level'),
          matching: find.text('Low'),
        ),
        findsOneWidget,
      );
    });

    testWidgets("picking the slot's own model again keeps its level", (
      tester,
    ) async {
      await tester.pumpWidget(
        buildSubject(
          existingProfile:
              testInferenceProfile(
                thinkingModelId: deepseek.id,
              ).copyWith(
                thinkingLevels: const {
                  ProfileThinkingSlot.thinking: GeminiThinkingMode.high,
                },
              ),
          models: [deepseek],
          providers: [melious],
        ),
      );
      await tester.pumpAndSettle();
      final row = find.widgetWithText(ListTile, 'Think before answering');

      // With one candidate the picker hands back that model without opening.
      await tester.tap(_pickerTapTarget('Default model *').first);
      await tester.pumpAndSettle();
      expect(_toggleIn(tester, row).value, isTrue);
    });
  });
}

class _FakeInferenceProfileController extends InferenceProfileController {
  StreamController<List<AiConfig>>? streamController;
  final savedProfiles = <AiConfigInferenceProfile>[];
  bool shouldThrowOnSave = false;

  @override
  Stream<List<AiConfig>> build() {
    return streamController?.stream ?? const Stream.empty();
  }

  @override
  Future<void> saveProfile(AiConfigInferenceProfile profile) async {
    if (shouldThrowOnSave) {
      throw Exception('Save failed');
    }
    savedProfiles.add(profile);
  }
}

class _FakeAiConfigByTypeController extends AiConfigByTypeController {
  new(this._data);

  final List<AiConfig> _data;

  @override
  Stream<List<AiConfig>> build() {
    return Stream.value(_data);
  }
}
