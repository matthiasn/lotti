import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/ai/ui/animation/ai_running_animation.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/onboarding/ui/widgets/aurora_hero.dart';
import 'package:lotti/features/onboarding/ui/widgets/crystallize_hero.dart';
import 'package:lotti/features/onboarding/ui/widgets/neural_constellation.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_hero.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_speech_bubble.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_stage.dart';
import 'package:lotti/features/onboarding/ui/widgets/waveform_text_hero.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';

void main() {
  // Reduced-motion media query: lets the repeating CustomPainter heroes settle
  // to a single static frame so a bare `pump()` does not hang.
  const reducedMotionMq = MediaQueryData(
    size: Size(390, 844),
    disableAnimations: true,
  );

  // Localized strings for the active app locale (en), resolved once so the
  // expected button/promise text always matches what the widget renders.
  final messages = lookupAppLocalizations(const Locale('en'));

  // The crystallize hero embeds a fixed-width task card whose two checklist
  // rows each overflow by a few pixels under the test font (real fonts are
  // narrower). That is a test-font artifact, not a behavioural defect, so we
  // capture those overflow errors at the source and treat them as harmless
  // while still surfacing any other (genuine) FlutterError.
  bool isHarmlessOverflow(FlutterErrorDetails details) {
    final exception = details.exception;
    return exception is FlutterError &&
        exception.message.contains('A RenderFlex overflowed');
  }

  /// Pumps [widget] with [FlutterError.onError] temporarily routed so that
  /// RenderFlex-overflow errors (a test-font artifact of the crystallize card)
  /// are swallowed, while any other error is re-presented to the original
  /// handler and surfaced to the test. Multiple overflow errors in one frame
  /// would otherwise collapse into a single "Multiple exceptions" aggregate
  /// that defeats `takeException()`.
  Future<void> pumpToleratingOverflow(
    WidgetTester tester,
    Widget widget, {
    Duration? duration,
  }) async {
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      if (isHarmlessOverflow(details)) return;
      previous?.call(details);
    };
    addTearDown(() => FlutterError.onError = previous);

    await tester.pumpWidget(widget);
    await tester.pump(duration);
  }

  // The expected human-readable label for each hero style. Kept in lock-step
  // with `OnboardingHeroStyle.label`.
  const expectedLabels = <OnboardingHeroStyle, String>{
    OnboardingHeroStyle.constellation: 'Constellation',
    OnboardingHeroStyle.crystallize: 'Crystallize',
    OnboardingHeroStyle.aurora: 'Aurora',
    OnboardingHeroStyle.waveform: 'Waveform',
  };

  // Wraps the panel in a bounded box so the infinite-size hero CustomPaint
  // has concrete dimensions to paint into.
  Widget boundedPanel(OnboardingHeroPanel panel) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: panel,
    ),
  );

  /// The design-system button carrying [label] — lets emphasis be asserted by
  /// variant/size rather than by the action's position in the stack.
  DesignSystemButton buttonWithLabel(WidgetTester tester, String label) =>
      tester.widget<DesignSystemButton>(
        find.widgetWithText(DesignSystemButton, label),
      );

  group('OnboardingHeroStyle.label', () {
    test('covers every enum value and matches the expected label', () {
      // Guards against the map drifting from the enum if a value is added.
      expect(expectedLabels.keys.toSet(), OnboardingHeroStyle.values.toSet());

      for (final style in OnboardingHeroStyle.values) {
        final label = style.label;
        expect(label, isNotEmpty);
        expect(label, expectedLabels[style]);
      }
    });
  });

  group('onboardingAuroraColors', () {
    test('returns 3 colours with the accent first', () {
      const accent = Color(0xFF00A3A3);
      final colors = onboardingAuroraColors(accent);

      expect(colors, hasLength(3));
      expect(colors.first, accent);
      // The derived blooms are hue-shifted from the accent, so they differ.
      expect(colors[1], isNot(accent));
      expect(colors[2], isNot(accent));
    });

    test('clamps the lightened bloom even for a fully light accent', () {
      // base.lightness == 1.0 -> (lightness + 0.08) must clamp to 1.0 without
      // throwing, exercising the .clamp branch.
      const lightAccent = Color(0xFFFFFFFF);
      final colors = onboardingAuroraColors(lightAccent);

      expect(colors, hasLength(3));
      expect(colors.first, lightAccent);
    });
  });

  group('buildOnboardingHeroVisual', () {
    test('dark constellation uses the entangled multi-vine variant', () {
      final visual = buildOnboardingHeroVisual(
        OnboardingHeroStyle.constellation,
        tokens: dsTokensDark,
        brightness: Brightness.dark,
      );

      final constellation = visual as NeuralConstellation;
      expect(constellation.vineCount, 3);
      expect(constellation.entanglement, closeTo(0.64, 1e-9));
      expect(constellation.nodeCount, 62);
      expect(constellation.compositionOffset.dy, closeTo(0.02, 1e-9));
    });

    for (final style in OnboardingHeroStyle.values) {
      testWidgets('builds a non-null visual for ${style.label}', (
        tester,
      ) async {
        final visual = buildOnboardingHeroVisual(
          style,
          tokens: dsTokensLight,
          brightness: Brightness.light,
        );
        expect(visual, isNotNull);
        expect(visual, isA<Widget>());

        await pumpToleratingOverflow(
          tester,
          makeTestableWidget(
            Center(
              child: SizedBox(width: 360, height: 264, child: visual),
            ),
            mediaQueryData: reducedMotionMq,
          ),
        );

        // The exact instance returned by the builder is mounted in the tree.
        expect(
          find.descendant(
            of: find.byType(Center),
            matching: find.byWidget(visual),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }

    test('uses decoder bars in light mode and the constellation in dark', () {
      final lightVisual = buildOnboardingHeroVisual(
        OnboardingHeroStyle.constellation,
        tokens: dsTokensLight,
        brightness: Brightness.light,
      );
      expect(lightVisual, isA<OnboardingThinkingBarsHero>());

      final darkVisual = buildOnboardingHeroVisual(
        OnboardingHeroStyle.constellation,
        tokens: dsTokensDark,
        brightness: Brightness.dark,
      ) as NeuralConstellation;
      expect(darkVisual.nodeColor, dsTokensDark.colors.aiProvider.ollama.color);
      expect(
        darkVisual.lineColor,
        dsTokensDark.colors.aiProvider.anthropic.color,
      );
      expect(
        darkVisual.pulseColor,
        dsTokensDark.colors.proposalKind.update.color,
      );
    });

    testWidgets('light welcome reuses the AI decoder-bars treatment', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          const SizedBox(
            width: 390,
            height: 276,
            child: OnboardingThinkingBarsHero(),
          ),
          mediaQueryData: reducedMotionMq,
          theme: DesignSystemTheme.light(),
        ),
      );
      await tester.pump();

      final presence = tester.widget<AiThinkingShaderPresence>(
        find.byType(AiThinkingShaderPresence),
      );
      expect(presence.isRunning, isTrue);
      expect(presence.height, dsTokensLight.spacing.step10);
      expect(presence.primaryColor, dsTokensLight.colors.interactive.enabled);
      expect(
        presence.secondaryColor,
        dsTokensLight.colors.text.highEmphasis,
      );
      expect(
        TickerMode.valuesOf(
          tester.element(find.byType(AiThinkingShaderPresence)),
        ).enabled,
        isFalse,
      );
    });

    test('uses theme-specific visual colours and aurora blending', () {
      for (final theme in [
        (
          tokens: dsTokensLight,
          brightness: Brightness.light,
          blendMode: BlendMode.srcOver,
        ),
        (
          tokens: dsTokensDark,
          brightness: Brightness.dark,
          blendMode: BlendMode.plus,
        ),
      ]) {
        final crystallize = buildOnboardingHeroVisual(
          OnboardingHeroStyle.crystallize,
          tokens: theme.tokens,
          brightness: theme.brightness,
        ) as CrystallizeHero;
        expect(
          crystallize.cardColor,
          theme.tokens.colors.background.level02,
        );
        expect(
          crystallize.onCardColor,
          theme.tokens.colors.text.highEmphasis,
        );

        final aurora = buildOnboardingHeroVisual(
          OnboardingHeroStyle.aurora,
          tokens: theme.tokens,
          brightness: theme.brightness,
        ) as AuroraHero;
        expect(aurora.blendMode, theme.blendMode);

        final waveform = buildOnboardingHeroVisual(
          OnboardingHeroStyle.waveform,
          tokens: theme.tokens,
          brightness: theme.brightness,
        ) as WaveformTextHero;
        expect(
          waveform.textColor,
          theme.tokens.colors.text.highEmphasis,
        );
      }
    });
  });

  group('OnboardingHeroPanel', () {
    for (final theme in [
      (
        name: 'light',
        data: DesignSystemTheme.light(),
        tokens: dsTokensLight,
      ),
      (
        name: 'dark',
        data: DesignSystemTheme.dark(),
        tokens: dsTokensDark,
      ),
    ]) {
      testWidgets('uses the ${theme.name} surface and text tokens', (
        tester,
      ) async {
        tester.view
          ..physicalSize = const Size(390, 1000)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            boundedPanel(
              OnboardingHeroPanel(onConnect: () {}, onSkip: () {}),
            ),
            mediaQueryData: reducedMotionMq,
            theme: theme.data,
          ),
        );
        await tester.pump();

        final surfaces = tester.widgetList<ColoredBox>(
          find.descendant(
            of: find.byType(OnboardingHeroPanel),
            matching: find.byType(ColoredBox),
          ),
        );
        final title = tester.widget<Text>(
          find.text(messages.onboardingWelcomeTitle),
        );

        expect(surfaces.first.color, theme.tokens.colors.background.level01);
        final heroBox = find
            .descendant(
              of: find.byType(OnboardingHeroPanel),
              matching: find.byType(SizedBox),
            )
            .first;
        final artworkSurface = tester.widget<ColoredBox>(
          find.descendant(
            of: heroBox,
            matching: find.byType(ColoredBox),
          ),
        );
        expect(
          artworkSurface.color,
          theme.name == 'light'
              ? theme.tokens.colors.background.level01
              : theme.tokens.colors.aiCard.background,
        );
        expect(title.style?.color, theme.tokens.colors.text.highEmphasis);
        expect(
          title.style?.fontSize,
          theme.tokens.typography.styles.heading.heading2.fontSize,
        );
      });

      testWidgets(
        'uses the ${theme.name} panel hue for transparent hero fade stops',
        (tester) async {
          tester.view
            ..physicalSize = const Size(390, 1000)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          await tester.pumpWidget(
            makeTestableWidgetNoScroll(
              boundedPanel(
                OnboardingHeroPanel(onConnect: () {}, onSkip: () {}),
              ),
              mediaQueryData: reducedMotionMq,
              theme: theme.data,
            ),
          );
          await tester.pump();

          final heroBox = find
              .descendant(
                of: find.byType(OnboardingHeroPanel),
                matching: find.byType(SizedBox),
              )
              .first;
          final gradients = tester
              .widgetList<DecoratedBox>(
                find.descendant(
                  of: heroBox,
                  matching: find.byType(DecoratedBox),
                ),
              )
              .map((box) => (box.decoration as BoxDecoration).gradient)
              .whereType<Gradient>();
          final transparentStops = gradients
              .expand((gradient) => gradient.colors)
              .where((color) => color.a == 0);
          final opaquePanel = theme.tokens.colors.background.level01.withValues(
            alpha: 1,
          );

          expect(transparentStops, isNotEmpty);
          for (final color in transparentStops) {
            expect(
              color.withValues(alpha: 1),
              opaquePanel,
              reason:
                  'Transparent black fades darken light surfaces while their '
                  'alpha is interpolated, creating a visible grey band.',
            );
          }
        },
      );
    }

    for (final style in OnboardingHeroStyle.values) {
      testWidgets('renders promise text, connect + skip for ${style.label}', (
        tester,
      ) async {
        await pumpToleratingOverflow(
          tester,
          makeTestableWidget(
            boundedPanel(
              OnboardingHeroPanel(
                heroStyle: style,
                onConnect: () {},
                onSkip: () {},
              ),
            ),
            mediaQueryData: reducedMotionMq,
          ),
        );

        // Promise copy.
        expect(find.text(messages.onboardingWelcomeTitle), findsOneWidget);
        expect(find.text(messages.onboardingWelcomeMessage), findsOneWidget);

        // Connect + skip CTAs as design-system buttons with their labels.
        expect(find.byType(DesignSystemButton), findsNWidgets(2));
        expect(
          find.text(messages.onboardingWelcomeConnectButton),
          findsOneWidget,
        );
        expect(
          find.text(messages.onboardingWelcomeSkipButton),
          findsOneWidget,
        );

        // Without a demo entry the panel must still have a primary action:
        // connect keeps the slot rather than the panel leading with nothing.
        expect(
          buttonWithLabel(
            tester,
            messages.onboardingWelcomeConnectButton,
          ).variant,
          DesignSystemButtonVariant.primary,
        );

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('leads with the demo and demotes the connect path when '
        'onExploreDemo is wired', (tester) async {
      await pumpToleratingOverflow(
        tester,
        makeTestableWidget(
          boundedPanel(
            OnboardingHeroPanel(
              onConnect: () {},
              onSkip: () {},
              onExploreDemo: () {},
            ),
          ),
          mediaQueryData: reducedMotionMq,
        ),
      );

      final demo = buttonWithLabel(tester, messages.demoOnboardingExplore);
      final connect = buttonWithLabel(
        tester,
        messages.onboardingWelcomeConnectButton,
      );
      final skip = buttonWithLabel(
        tester,
        messages.onboardingWelcomeSkipButton,
      );

      // Emphasis, asserted by variant/size rather than by position: the demo
      // is the filled primary, the AI setup path is the secondary, and skip
      // is unchanged.
      expect(demo.variant, DesignSystemButtonVariant.primary);
      expect(demo.size, DesignSystemButtonSize.large);
      expect(demo.fullWidth, isTrue);
      expect(connect.variant, DesignSystemButtonVariant.secondary);
      expect(connect.size, DesignSystemButtonSize.large);
      expect(skip.variant, DesignSystemButtonVariant.tertiary);
      expect(skip.size, DesignSystemButtonSize.large);

      // …and reading order matches that emphasis.
      final demoTop = tester
          .getTopLeft(
            find.text(messages.demoOnboardingExplore),
          )
          .dy;
      final connectTop = tester
          .getTopLeft(
            find.text(messages.onboardingWelcomeConnectButton),
          )
          .dy;
      final skipTop = tester
          .getTopLeft(
            find.text(messages.onboardingWelcomeSkipButton),
          )
          .dy;
      expect(demoTop, lessThan(connectTop));
      expect(connectTop, lessThan(skipTop));

      expect(tester.takeException(), isNull);
    });

    testWidgets('invokes onConnect when the connect button is tapped', (
      tester,
    ) async {
      var connectCount = 0;
      var skipCount = 0;

      await tester.pumpWidget(
        makeTestableWidget(
          boundedPanel(
            OnboardingHeroPanel(
              onConnect: () => connectCount++,
              onSkip: () => skipCount++,
            ),
          ),
          mediaQueryData: reducedMotionMq,
        ),
      );
      await tester.pump();

      await tester.tap(find.text(messages.onboardingWelcomeConnectButton));
      await tester.pump();

      expect(connectCount, 1);
      expect(skipCount, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the demo entry renders only when onExploreDemo is wired, '
        'and tapping it fires the callback', (tester) async {
      var exploreCount = 0;

      await tester.pumpWidget(
        makeTestableWidget(
          boundedPanel(
            OnboardingHeroPanel(
              onConnect: () {},
              onSkip: () {},
              onExploreDemo: () => exploreCount++,
            ),
          ),
          mediaQueryData: reducedMotionMq,
        ),
      );
      await tester.pump();

      await tester.ensureVisible(find.text(messages.demoOnboardingExplore));
      await tester.pump();
      await tester.tap(find.text(messages.demoOnboardingExplore));
      await tester.pump();

      expect(exploreCount, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('without onExploreDemo the demo entry is absent (gallery '
        'and preview hosts)', (tester) async {
      await pumpToleratingOverflow(
        tester,
        makeTestableWidget(
          boundedPanel(
            OnboardingHeroPanel(onConnect: () {}, onSkip: () {}),
          ),
          mediaQueryData: reducedMotionMq,
        ),
      );

      expect(find.text(messages.demoOnboardingExplore), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('invokes onSkip when the skip button is tapped', (
      tester,
    ) async {
      var connectCount = 0;
      var skipCount = 0;

      await tester.pumpWidget(
        makeTestableWidget(
          boundedPanel(
            OnboardingHeroPanel(
              onConnect: () => connectCount++,
              onSkip: () => skipCount++,
            ),
          ),
          mediaQueryData: reducedMotionMq,
        ),
      );
      await tester.pump();

      // Scroll the skip link into the (800x600) render surface — the display
      // hero title pushes it below the fold in the bare test viewport.
      await tester.ensureVisible(
        find.text(messages.onboardingWelcomeSkipButton),
      );
      await tester.pump();
      await tester.tap(find.text(messages.onboardingWelcomeSkipButton));
      await tester.pump();

      expect(skipCount, 1);
      expect(connectCount, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('honours a custom heroHeight', (tester) async {
      const customHeight = 180.0;

      await tester.pumpWidget(
        makeTestableWidget(
          boundedPanel(
            OnboardingHeroPanel(
              heroHeight: customHeight,
              onConnect: () {},
              onSkip: () {},
            ),
          ),
          mediaQueryData: reducedMotionMq,
        ),
      );
      await tester.pump();

      // The hero occupies the configured height. The first SizedBox under the
      // panel's Column wraps the hero visual.
      final heroBox = tester.widget<SizedBox>(
        find
            .descendant(
              of: find.byType(OnboardingHeroPanel),
              matching: find.byType(SizedBox),
            )
            .first,
      );
      expect(heroBox.height, customHeight);
      expect(tester.takeException(), isNull);
    });

    testWidgets('drives the staggered entrance + animated hero path', (
      tester,
    ) async {
      // No disableAnimations: this exercises the animated StaggeredEntrance
      // fade/rise and the repeating hero painter together.
      await tester.pumpWidget(
        makeTestableWidget(
          boundedPanel(
            OnboardingHeroPanel(
              heroStyle: OnboardingHeroStyle.aurora,
              onConnect: () {},
              onSkip: () {},
            ),
          ),
          mediaQueryData: const MediaQueryData(size: Size(600, 844)),
        ),
      );
      await tester.pump();
      // Advance past the staggered entrance (≈360ms + intervals) without
      // pumpAndSettle, which would never settle the repeating hero.
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(OnboardingHeroPanel), findsOneWidget);
      expect(find.text(messages.onboardingWelcomeTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('OnboardingBackdrop', () {
    Widget boundedBackdrop(OnboardingBackdrop backdrop) => Center(
      child: SizedBox(width: 390, height: 600, child: backdrop),
    );

    testWidgets('renders with the default accent + node count', (tester) async {
      await tester.pumpWidget(
        makeTestableWidget(
          boundedBackdrop(const OnboardingBackdrop()),
          mediaQueryData: reducedMotionMq,
        ),
      );
      await tester.pump();

      expect(find.byType(OnboardingBackdrop), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
      final constellation = tester.widget<NeuralConstellation>(
        find.byType(NeuralConstellation),
      );
      expect(constellation.vineCount, 1);
      expect(constellation.entanglement, 0);
      expect(constellation.glow, closeTo(0.28, 1e-9));
      expect(constellation.compositionOffset.dy, closeTo(-0.18, 1e-9));
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders with a custom accent + node count', (tester) async {
      await tester.pumpWidget(
        makeTestableWidget(
          boundedBackdrop(
            const OnboardingBackdrop(
              accent: Color(0xFFFF6F00),
              nodeCount: 12,
            ),
          ),
          mediaQueryData: reducedMotionMq,
        ),
      );
      await tester.pump();

      expect(find.byType(OnboardingBackdrop), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    for (final theme in [
      (
        name: 'light',
        data: DesignSystemTheme.light(),
        tokens: dsTokensLight,
      ),
      (
        name: 'dark',
        data: DesignSystemTheme.dark(),
        tokens: dsTokensDark,
      ),
    ]) {
      testWidgets(
        'uses the ${theme.name} surface hue for transparent scrim stops',
        (tester) async {
          await tester.pumpWidget(
            makeTestableWidgetNoScroll(
              boundedBackdrop(const OnboardingBackdrop()),
              mediaQueryData: reducedMotionMq,
              theme: theme.data,
            ),
          );
          await tester.pump();

          final gradients = tester
              .widgetList<DecoratedBox>(
                find.descendant(
                  of: find.byType(OnboardingBackdrop),
                  matching: find.byType(DecoratedBox),
                ),
              )
              .map((box) => (box.decoration as BoxDecoration).gradient)
              .whereType<Gradient>();
          final transparentStops = gradients
              .expand((gradient) => gradient.colors)
              .where((color) => color.a == 0);
          final opaqueSurface = theme.tokens.colors.background.level01
              .withValues(alpha: 1);

          expect(transparentStops, isNotEmpty);
          for (final color in transparentStops) {
            expect(color.withValues(alpha: 1), opaqueSurface);
          }
        },
      );
    }
  });

  testWidgets('the companion stands in the hero frame instead of the art', (
    tester,
  ) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        boundedPanel(
          OnboardingHeroPanel(
            onConnect: () {},
            onSkip: () {},
            companion: const ColoredBox(
              key: ValueKey('her'),
              color: Colors.red,
            ),
          ),
        ),
        mediaQueryData: reducedMotionMq,
      ),
    );
    await tester.pump();

    expect(find.byKey(const ValueKey('her')), findsOneWidget);
    expect(find.byType(NeuralConstellation), findsNothing);
    // The promise is hers: a bubble under her, greeting first.
    final bubble = tester.widget<OnboardingSpeechBubble>(
      find.byType(OnboardingSpeechBubble),
    );
    expect(bubble.title, "Hi, I'm Lotti.");
    expect(bubble.text, contains('one key'));
    expect(find.text('Talk. Lotti turns it into a plan.'), findsNothing);
    expect(find.text('Get started with one key'), findsOneWidget);
    expect(find.text('Choose your AI brain'), findsNothing);
    // The bubble sits below her.
    expect(
      tester.getCenter(find.byKey(const ValueKey('her'))).dy,
      lessThan(tester.getTopLeft(find.text("Hi, I'm Lotti.")).dy),
    );
  });

  testWidgets('with her the tray lists the three things in order, the main '
      'button starts on the key, the demo is the link above it and the close '
      'button the way out', (tester) async {
    final calls = <String>[];
    await tester.pumpWidget(
      makeTestableWidget(
        boundedPanel(
          OnboardingHeroPanel(
            onConnect: () => calls.add('connect'),
            onSkip: () => calls.add('skip'),
            onExploreDemo: () => calls.add('demo'),
            companion: const ColoredBox(
              key: ValueKey('her'),
              color: Colors.red,
            ),
          ),
        ),
        mediaQueryData: const MediaQueryData(
          size: Size(480, 1600),
          disableAnimations: true,
        ),
      ),
    );
    await tester.pump();

    final stage = tester.widget<OnboardingStage>(find.byType(OnboardingStage));
    // Nothing is started yet, so no progress is shown.
    expect(stage.progress, isNull);
    expect(find.byType(OnboardingProgressBar), findsNothing);
    expect(find.text(messages.onboardingWelcomeStepsCaption), findsOneWidget);
    final rows = [
      (messages.onboardingWelcomeStepKey, '1'),
      (messages.onboardingWelcomeStepAreas, '2'),
      (messages.onboardingFirstTaskTitle, '3'),
    ];
    var above = tester
        .getBottomLeft(find.text(messages.onboardingWelcomeStepsCaption))
        .dy;
    for (final (title, number) in rows) {
      final row = tester.getRect(find.text(title));
      expect(row.top, greaterThanOrEqualTo(above), reason: title);
      // Its number leads it, on the same line.
      final badge = tester.getRect(find.text(number));
      expect(badge.right, lessThan(row.left));
      expect(badge.center.dy, closeTo(row.center.dy, row.height));
      above = row.bottom;
    }
    expect(
      find.text(messages.onboardingWelcomeStepKeyDetail),
      findsOneWidget,
    );
    expect(
      find.text(messages.onboardingWelcomeStepAreasDetail),
      findsOneWidget,
    );
    expect(
      find.text(messages.onboardingWelcomeStepTaskDetail),
      findsOneWidget,
    );
    expect(find.text(messages.onboardingWelcomeSettingsNote), findsOneWidget);

    // The key leads; the demo is offered without competing with it.
    expect(
      buttonWithLabel(tester, messages.onboardingWelcomeOneKeyButton).variant,
      DesignSystemButtonVariant.primary,
    );
    expect(
      buttonWithLabel(tester, messages.demoOnboardingExplore).variant,
      DesignSystemButtonVariant.tertiary,
    );
    await tester.tap(
      find.text(messages.onboardingWelcomeOneKeyButton),
      warnIfMissed: false,
    );
    await tester.tap(
      find.text(messages.demoOnboardingExplore),
      warnIfMissed: false,
    );
    expect(find.text(messages.onboardingWelcomeSkipButton), findsNothing);
    await tester.tap(find.byIcon(LottiIcons.close));
    expect(calls, ['connect', 'demo', 'skip']);
  });

  testWidgets('with her and no demo wired, the welcome offers none', (
    tester,
  ) async {
    await tester.pumpWidget(
      makeTestableWidget(
        boundedPanel(
          OnboardingHeroPanel(
            onConnect: () {},
            onSkip: () {},
            companion: const ColoredBox(
              key: ValueKey('her'),
              color: Colors.red,
            ),
          ),
        ),
        mediaQueryData: const MediaQueryData(
          size: Size(480, 1600),
          disableAnimations: true,
        ),
      ),
    );
    await tester.pump();

    expect(find.text(messages.demoOnboardingExplore), findsNothing);
    expect(
      tester.widget<OnboardingStage>(find.byType(OnboardingStage)).secondary,
      isNull,
    );
    expect(find.text(messages.onboardingWelcomeOneKeyButton), findsOneWidget);
  });

  testWidgets('with an account on offer the main button is the email, and '
      'the key and the demo are the links above it', (tester) async {
    final calls = <String>[];
    await tester.pumpWidget(
      makeTestableWidget(
        boundedPanel(
          OnboardingHeroPanel(
            onConnect: () => calls.add('key'),
            onSkip: () => calls.add('skip'),
            onExploreDemo: () => calls.add('demo'),
            onEmail: () => calls.add('email'),
            companion: const ColoredBox(
              key: ValueKey('her'),
              color: Colors.red,
            ),
          ),
        ),
        mediaQueryData: const MediaQueryData(
          size: Size(480, 1600),
          disableAnimations: true,
        ),
      ),
    );
    await tester.pump();

    expect(find.text(messages.onboardingWelcomeOneKeyButton), findsNothing);
    expect(find.text(messages.onboardingCompanionEmailOrKey), findsOneWidget);
    expect(find.text(messages.onboardingCompanionOneKey), findsNothing);
    // The first of the three things doesn't ask for a key they may not need.
    expect(find.text(messages.onboardingWelcomeStepAccount), findsOneWidget);
    expect(find.text(messages.onboardingWelcomeStepKey), findsNothing);
    expect(
      buttonWithLabel(tester, messages.onboardingWelcomeEmailButton).variant,
      DesignSystemButtonVariant.primary,
    );
    for (final link in [
      messages.onboardingWelcomeUseKeyButton,
      messages.demoOnboardingExplore,
    ]) {
      expect(
        buttonWithLabel(tester, link).variant,
        DesignSystemButtonVariant.tertiary,
      );
    }
    for (final label in [
      messages.onboardingWelcomeEmailButton,
      messages.onboardingWelcomeUseKeyButton,
      messages.demoOnboardingExplore,
    ]) {
      await tester.tap(find.text(label), warnIfMissed: false);
    }
    await tester.tap(find.byIcon(LottiIcons.close));
    expect(calls, ['email', 'key', 'demo', 'skip']);
  });

  test('her welcome line names the email where an account is on offer', () {
    expect(
      onboardingCompanionWelcomeLine(messages, offersAccount: true),
      '${messages.onboardingCompanionGreeting} '
      '${messages.onboardingCompanionEmailOrKey}',
    );
  });

  test('her welcome line is the words of her bubble', () async {
    final m = await AppLocalizations.delegate.load(const Locale('en'));
    expect(
      onboardingCompanionWelcomeLine(m),
      '${m.onboardingCompanionGreeting} ${m.onboardingCompanionOneKey}',
    );
  });

  testWidgets('without her the panel keeps its own promise and button', (
    tester,
  ) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        boundedPanel(OnboardingHeroPanel(onConnect: () {}, onSkip: () {})),
        mediaQueryData: reducedMotionMq,
      ),
    );
    await tester.pump();

    expect(find.byType(OnboardingSpeechBubble), findsNothing);
    expect(find.text('Talk. Lotti turns it into a plan.'), findsOneWidget);
    expect(find.text('Choose your AI brain'), findsOneWidget);
  });
}
