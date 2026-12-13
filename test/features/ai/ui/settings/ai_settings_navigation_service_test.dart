import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/ui/inference_profile_form.dart';
import 'package:lotti/features/ai/ui/settings/ai_settings_navigation_service.dart';
import 'package:lotti/features/ai/ui/settings/document_skills/document_skill_edit_page.dart';
import 'package:lotti/features/ai/ui/settings/inference_model_edit_page.dart';
import 'package:lotti/features/ai/ui/settings/inference_provider_edit_page.dart';
import 'package:lotti/features/design_system/theme/generated/design_tokens.g.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/themes/legacy_material_bridge.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/service_overrides.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../test_utils.dart';

/// Records the most recent push so tests can assert WHICH widget was
/// pushed, not just that *something* happened.
class _PushSpy extends NavigatorObserver {
  final List<Route<dynamic>> pushed = [];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushed.add(route);
    super.didPush(route, previousRoute);
  }
}

void main() {
  group('AiSettingsNavigationService Comprehensive Tests', () {
    late AiSettingsNavigationService service;
    late AiConfig testProvider;
    late AiConfig testModel;

    late MockNavService mockNavService;

    setUpAll(AiTestSetup.registerFallbackValues);

    setUp(() async {
      service = const AiSettingsNavigationService();

      // The v4 navigation service beams URLs (provider/model/profile
      // detail) through `nav_service.beamToNamed`, which calls
      // `getIt<NavService>()`. Tests that exercise `navigateToConfigEdit`
      // for any config kind would otherwise crash with a missing-
      // registration error — register a no-op mock for both arms.
      mockNavService = MockNavService();
      when(() => mockNavService.beamToNamed(any())).thenReturn(null);
      // The provider create/edit forms push onto the root navigator on
      // mobile so they clear the floating bottom nav — default the tests
      // to mobile mode.
      when(() => mockNavService.isDesktopMode).thenReturn(false);
      await setUpTestGetIt(
        additionalSetup: () {
          getIt.registerSingleton<NavService>(mockNavService);
        },
      );

      testProvider = AiTestDataFactory.createTestProvider(
        id: 'test-provider-id',
        description: 'A test provider for navigation testing',
      );

      testModel = AiTestDataFactory.createTestModel(
        id: 'test-model-id',
        description: 'A test model for navigation testing',
      );
    });

    tearDown(tearDownTestGetIt);

    /// Modular coverage for the create-* and provider-edit push flows.
    /// These exercise the actual `_createSlideRoute` builder so the
    /// transition closure body executes (covers the otherwise-orphaned
    /// `navigateToCreateProfile` lines and the new
    /// `navigateToProviderEdit` overload added for the detail page's
    /// edit affordance).
    group('Push routing — concrete page assertions', () {
      late _PushSpy spy;

      setUp(() {
        spy = _PushSpy();
      });

      // The pushed pages (provider/model/profile edit forms) read
      // Riverpod, design tokens, and localizations from their ancestors
      // so the harness wraps the route in a `ProviderScope`, the design
      // tokens theme extension, and the AppLocalizations delegates.
      Widget harness({Widget? child}) {
        return ProviderScope(
          overrides: getItServiceOverrides(),
          child: MaterialApp(
            builder: LegacyMaterialBridge.builder,
            navigatorObservers: [spy],
            theme: ThemeData(
              useMaterial3: true,
              extensions: const <ThemeExtension<dynamic>>[dsTokensLight],
            ),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: child ?? const Center(child: Text('home')),
            ),
          ),
        );
      }

      // Harness with a nested [Navigator] beneath the root MaterialApp
      // navigator. Mirrors the production layout where the AI settings
      // page lives inside a per-tab nested navigator while the bottom
      // nav (and the form that must clear it) belong to the root. The
      // two observers let a test prove WHICH navigator a push landed on.
      Widget nestedHarness({
        required NavigatorObserver rootObserver,
        required NavigatorObserver nestedObserver,
      }) {
        return ProviderScope(
          overrides: getItServiceOverrides(),
          child: MaterialApp(
            builder: LegacyMaterialBridge.builder,
            navigatorObservers: [rootObserver],
            theme: ThemeData(
              useMaterial3: true,
              extensions: const <ThemeExtension<dynamic>>[dsTokensLight],
            ),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Navigator(
              observers: [nestedObserver],
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => const Scaffold(
                  body: Center(child: Text('nested home')),
                ),
              ),
            ),
          ),
        );
      }

      // Each navigateTo* method returns a `Future<void>` that only
      // completes when the pushed route is popped. Tests below DO NOT
      // await that future — instead they fire-and-forget, then
      // `pumpAndSettle` so the widget tree mounts the new page, and
      // assert on what landed in the tree.
      testWidgets(
        'navigateToCreateProvider pushes InferenceProviderEditPage with the '
        'preselected type forwarded into the constructor',
        (tester) async {
          await tester.pumpWidget(harness());
          final ctx = tester.element(find.byType(Scaffold));
          unawaited(
            service.navigateToCreateProvider(
              ctx,
              preselectedType: InferenceProviderType.anthropic,
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byType(InferenceProviderEditPage), findsOneWidget);
          final pushedPage = tester.widget<InferenceProviderEditPage>(
            find.byType(InferenceProviderEditPage),
          );
          expect(pushedPage.preselectedType, InferenceProviderType.anthropic);
          expect(pushedPage.configId, isNull);
          expect(pushedPage.focusApiKey, isFalse);
        },
      );

      testWidgets(
        'navigateToCreateModel without preselection pushes a blank '
        'InferenceModelEditPage — the top-level "+ Add model" FAB takes '
        'this path so the user picks the provider manually',
        (tester) async {
          await tester.pumpWidget(harness());
          final ctx = tester.element(find.byType(Scaffold));
          unawaited(service.navigateToCreateModel(ctx));
          await tester.pumpAndSettle();
          expect(find.byType(InferenceModelEditPage), findsOneWidget);
          final pushed = tester.widget<InferenceModelEditPage>(
            find.byType(InferenceModelEditPage),
          );
          expect(pushed.configId, isNull);
          expect(pushed.preselectedProviderId, isNull);
        },
      );

      testWidgets(
        'navigateToCreateModel with preselectedProviderId pushes the page '
        'with the id forwarded — covers the "Add Model" entry point from '
        'inside a provider detail page, where the new model should inherit '
        'the surrounding provider context instead of starting blank',
        (tester) async {
          await tester.pumpWidget(harness());
          final ctx = tester.element(find.byType(Scaffold));
          unawaited(
            service.navigateToCreateModel(
              ctx,
              preselectedProviderId: 'provider-from-detail',
            ),
          );
          await tester.pumpAndSettle();
          final pushed = tester.widget<InferenceModelEditPage>(
            find.byType(InferenceModelEditPage),
          );
          expect(pushed.configId, isNull);
          expect(pushed.preselectedProviderId, 'provider-from-detail');
        },
      );

      testWidgets(
        'navigateToCreateProfile pushes a blank InferenceProfileForm',
        (tester) async {
          await tester.pumpWidget(harness());
          final ctx = tester.element(find.byType(Scaffold));
          unawaited(service.navigateToCreateProfile(ctx));
          await tester.pumpAndSettle();
          expect(find.byType(InferenceProfileForm), findsOneWidget);
        },
      );

      testWidgets(
        'navigateToProviderEdit with focusApiKey=false pushes the edit page '
        'with the matching configId and the focus flag cleared — used when '
        'the user taps the detail page edit pencil',
        (tester) async {
          await tester.pumpWidget(harness());
          final ctx = tester.element(find.byType(Scaffold));
          unawaited(
            service.navigateToProviderEdit(
              ctx,
              providerId: 'gemini-1',
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byType(InferenceProviderEditPage), findsOneWidget);
          final pushedPage = tester.widget<InferenceProviderEditPage>(
            find.byType(InferenceProviderEditPage),
          );
          expect(pushedPage.configId, 'gemini-1');
          expect(pushedPage.focusApiKey, isFalse);
        },
      );

      testWidgets(
        'navigateToProviderEdit with focusApiKey=true pushes the edit page '
        'with focusApiKey forwarded — covers the Fix-flow overlay path',
        (tester) async {
          await tester.pumpWidget(harness());
          final ctx = tester.element(find.byType(Scaffold));
          unawaited(
            service.navigateToProviderEdit(
              ctx,
              providerId: 'gemini-2',
              focusApiKey: true,
            ),
          );
          await tester.pumpAndSettle();
          final pushedPage = tester.widget<InferenceProviderEditPage>(
            find.byType(InferenceProviderEditPage),
          );
          expect(pushedPage.configId, 'gemini-2');
          expect(pushedPage.focusApiKey, isTrue);
        },
      );

      testWidgets(
        'navigateToCreateProvider pushes the form onto the ROOT navigator on '
        'mobile — lifts it above the shell so the sticky save bar clears the '
        'floating bottom nav (the original "can\'t save the provider" bug)',
        (tester) async {
          when(() => mockNavService.isDesktopMode).thenReturn(false);
          final rootSpy = _PushSpy();
          final nestedSpy = _PushSpy();
          await tester.pumpWidget(
            nestedHarness(rootObserver: rootSpy, nestedObserver: nestedSpy),
          );
          final ctx = tester.element(find.text('nested home'));
          final rootBefore = rootSpy.pushed.length;
          final nestedBefore = nestedSpy.pushed.length;

          unawaited(
            service.navigateToCreateProvider(
              ctx,
              preselectedType: InferenceProviderType.gemini,
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(InferenceProviderEditPage), findsOneWidget);
          // The form landed on the root navigator, not the nested one.
          expect(rootSpy.pushed.length, rootBefore + 1);
          expect(nestedSpy.pushed.length, nestedBefore);
        },
      );

      testWidgets(
        'navigateToProviderEdit pushes onto the NESTED navigator on desktop — '
        'the form overlays only the settings panel, since there is no bottom '
        'nav to escape there',
        (tester) async {
          when(() => mockNavService.isDesktopMode).thenReturn(true);
          final rootSpy = _PushSpy();
          final nestedSpy = _PushSpy();
          await tester.pumpWidget(
            nestedHarness(rootObserver: rootSpy, nestedObserver: nestedSpy),
          );
          final ctx = tester.element(find.text('nested home'));
          final rootBefore = rootSpy.pushed.length;
          final nestedBefore = nestedSpy.pushed.length;

          unawaited(
            service.navigateToProviderEdit(ctx, providerId: 'gemini-desktop'),
          );
          await tester.pumpAndSettle();

          expect(find.byType(InferenceProviderEditPage), findsOneWidget);
          // The form stayed on the nested navigator, leaving the root
          // (the rest of the desktop window) untouched.
          expect(nestedSpy.pushed.length, nestedBefore + 1);
          expect(rootSpy.pushed.length, rootBefore);
        },
      );

      testWidgets(
        'each create/edit push installs a PageRoute via the slide-route '
        'builder — exercises the shared `_createSlideRoute` closure so '
        'the transitionsBuilder branches paint without throwing',
        (tester) async {
          await tester.pumpWidget(harness());
          final initialPushCount = spy.pushed.length;
          final ctx = tester.element(find.byType(Scaffold));

          unawaited(service.navigateToCreateModel(ctx));
          await tester.pump();
          // Mid-transition pump exercises both the incoming and
          // outgoing animations registered in `_createSlideRoute`.
          await tester.pump(const Duration(milliseconds: 100));
          await tester.pumpAndSettle();

          final newPushes = spy.pushed.skip(initialPushCount).toList();
          expect(newPushes, hasLength(1));
          expect(newPushes.first, isA<PageRoute<void>>());
        },
      );

      testWidgets(
        'navigateToConfigEdit for a model config beams to the per-model URL '
        'rather than pushing — desktop master/detail panel swap path',
        (tester) async {
          await tester.pumpWidget(harness());
          final initialPushCount = spy.pushed.length;
          final ctx = tester.element(find.byType(Scaffold));
          await service.navigateToConfigEdit(ctx, testModel);
          await tester.pump();
          verify(
            () =>
                mockNavService.beamToNamed('/settings/ai/model/test-model-id'),
          ).called(1);
          // No new Navigator push beyond the initial route mount.
          expect(spy.pushed.length, initialPushCount);
        },
      );

      testWidgets(
        'navigateToConfigEdit for a profile config beams to the per-profile '
        'URL rather than pushing',
        (tester) async {
          final profile = AiTestDataFactory.createTestProfile(
            id: 'profile-x',
          );
          await tester.pumpWidget(harness());
          final ctx = tester.element(find.byType(Scaffold));
          await service.navigateToConfigEdit(ctx, profile);
          await tester.pump();
          verify(
            () => mockNavService.beamToNamed('/settings/ai/profile/profile-x'),
          ).called(1);
        },
      );

      testWidgets(
        'navigateToDocumentSkill beams to the per-skill URL; creating one '
        'pushes a blank skill page',
        (tester) async {
          await tester.pumpWidget(harness());
          final ctx = tester.element(find.byType(Scaffold));

          service.navigateToDocumentSkill('skill-doc-general-001');
          verify(
            () => mockNavService.beamToNamed(
              '/settings/ai/skill/skill-doc-general-001',
            ),
          ).called(1);

          unawaited(service.navigateToCreateDocumentSkill(ctx));
          await tester.pumpAndSettle();
          expect(
            tester
                .widget<DocumentSkillEditPage>(
                  find.byType(DocumentSkillEditPage),
                )
                .skillId,
            isNull,
          );
        },
      );

      testWidgets(
        'navigateToConfigEdit for a provider config beams to the detail URL '
        '(without focusApiKey) via navigateToProviderDetail',
        (tester) async {
          await tester.pumpWidget(harness());
          final ctx = tester.element(find.byType(Scaffold));
          await service.navigateToConfigEdit(ctx, testProvider);
          await tester.pump();
          verify(
            () => mockNavService.beamToNamed(
              '/settings/ai/provider/test-provider-id',
            ),
          ).called(1);
        },
      );

      testWidgets(
        'navigateToProviderDetail with focusApiKey=true beams the detail URL '
        'with the `?focusApiKey=true` query — Fix-flow entry point',
        (tester) async {
          await tester.pumpWidget(harness());
          final ctx = tester.element(find.byType(Scaffold));
          await service.navigateToProviderDetail(
            ctx,
            providerId: 'p-1',
            focusApiKey: true,
          );
          verify(
            () => mockNavService.beamToNamed(
              '/settings/ai/provider/p-1?focusApiKey=true',
            ),
          ).called(1);
        },
      );

      testWidgets(
        'navigateToConfigEdit for a skill config falls back to the legacy '
        'no-op slide route — skill rows are not yet editable in v2 settings, '
        'so they push an empty placeholder rather than beaming a URL',
        (tester) async {
          await tester.pumpWidget(harness());
          final initialPushCount = spy.pushed.length;
          final ctx = tester.element(find.byType(Scaffold));
          unawaited(
            service.navigateToConfigEdit(
              ctx,
              AiConfig.skill(
                id: 'skill-1',
                name: 'Skill 1',
                createdAt: DateTime(2024, 3, 15),
                skillType: SkillType.transcription,
                requiredInputModalities: const [Modality.audio],
                systemInstructions: '',
                userInstructions: '',
              ),
            ),
          );
          await tester.pumpAndSettle();
          // One additional push (the placeholder slide route).
          expect(spy.pushed.length, initialPushCount + 1);
          // No beam for the skill fallback — it's a Navigator push.
          verifyNever(() => mockNavService.beamToNamed(any()));
        },
      );

      testWidgets(
        'navigateToConfigEdit for a prompt config takes the same legacy '
        'no-op slide route as the skill arm — prompt rows share the '
        '`AiConfigPrompt() || AiConfigSkill()` fallback, pushing an empty '
        'placeholder rather than beaming a URL',
        (tester) async {
          await tester.pumpWidget(harness());
          final initialPushCount = spy.pushed.length;
          final ctx = tester.element(find.byType(Scaffold));
          unawaited(
            service.navigateToConfigEdit(
              ctx,
              AiConfig.prompt(
                id: 'prompt-1',
                name: 'Prompt 1',
                systemMessage: 'You are a helpful assistant.',
                userMessage: 'Summarise this.',
                defaultModelId: 'model-1',
                modelIds: const ['model-1'],
                createdAt: DateTime(2024, 3, 15),
                useReasoning: false,
                requiredInputData: const [InputDataType.task],
                aiResponseType: AiResponseType.imageAnalysis,
              ),
            ),
          );
          await tester.pumpAndSettle();
          // Exactly one additional Navigator push (the placeholder route);
          // the prompt arm must not beam a per-kind URL.
          expect(spy.pushed.length, initialPushCount + 1);
          verifyNever(() => mockNavService.beamToNamed(any()));
        },
      );
    });
  });
}
