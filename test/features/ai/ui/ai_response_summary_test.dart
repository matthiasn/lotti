import 'package:flutter_test/flutter_test.dart';
import 'package:gpt_markdown/gpt_markdown.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/ai/ui/ai_response_card.dart';
import 'package:lotti/features/ai/ui/ai_response_summary.dart';
import 'package:lotti/features/ai/ui/ai_response_summary_modal.dart';
import 'package:lotti/features/ai/ui/generated_prompt_card.dart';
import 'package:lotti/features/ai_consumption/state/consumption_providers.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../../mocks/mocks.dart';
import '../../../test_helper.dart';

void main() {
  group('AiResponseSummary', () {
    final testDateTime = DateTime(2023);

    final testAiResponseEntry = AiResponseEntry(
      meta: Metadata(
        id: 'test-id',
        dateFrom: testDateTime,
        dateTo: testDateTime,
        createdAt: testDateTime,
        updatedAt: testDateTime,
      ),
      data: const AiResponseData(
        model: 'gpt-4',
        temperature: 0.7,
        systemMessage: 'System message',
        prompt: 'User prompt',
        thoughts: '',
        response: 'AI response',
        type: AiResponseType.imageAnalysis,
      ),
    );
    for (final (type, name) in [
      (AiResponseType.audioSummary, 'Summary'),
      (AiResponseType.imageAnalysis, 'Image analysis'),
      (AiResponseType.audioTranscription, 'Transcription'),
    ]) {
      testWidgets('a nested $type names its job in the agent accent', (
        tester,
      ) async {
        await tester.pumpWidget(
          WidgetTestBench(
            child: AiResponseSummary(
              testAiResponseEntry.copyWith(
                data: testAiResponseEntry.data.copyWith(type: type),
              ),
              fadeOut: false,
            ),
          ),
        );

        final title = find.text(name);
        expect(title, findsOneWidget);
        final accent = tester.element(title).designTokens.colors.aiCard.accent;
        expect(tester.widget<Text>(title).style?.color, accent);
        final sparkle = find.byIcon(LottiIcons.magic);
        expect(tester.widget<Icon>(sparkle).color, accent);
        // The name leads the card, above the response it names.
        expect(
          tester.getTopLeft(title).dy,
          lessThan(tester.getTopLeft(find.text('AI response')).dy),
        );
      });
    }

    testWidgets('shown as its own entry it carries no job row: the entry '
        'card already says what it is', (tester) async {
      await tester.pumpWidget(
        WidgetTestBench(
          child: AiResponseSummary(testAiResponseEntry, fadeOut: true),
        ),
      );

      expect(find.text('Image analysis'), findsNothing);
      expect(find.byIcon(LottiIcons.magic), findsNothing);
      expect(find.text('AI response'), findsOneWidget);
    });

    testWidgets('running text keeps the reading measure in a wide card', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1400, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        WidgetTestBench(
          child: AiResponseSummary(
            testAiResponseEntry.copyWith(
              data: testAiResponseEntry.data.copyWith(
                response: List.filled(60, 'sardine count').join(' '),
              ),
            ),
            fadeOut: false,
          ),
        ),
      );

      final card = tester.getSize(find.byType(AiResponseCard));
      final prose = tester.getSize(find.byType(AgentMarkdownView));
      expect(prose.width, kProseMeasureWidth);
      expect(card.width, greaterThan(kProseMeasureWidth));
    });

    testWidgets('renders GptMarkdown for standard responses', (
      tester,
    ) async {
      const responseText = 'The image shows a beautiful landscape.';

      final aiResponse = testAiResponseEntry.copyWith(
        data: testAiResponseEntry.data.copyWith(
          response: responseText,
          type: AiResponseType.imageAnalysis,
        ),
      );

      await tester.pumpWidget(
        WidgetTestBench(
          child: AiResponseSummary(
            aiResponse,
            fadeOut: false,
          ),
        ),
      );

      expect(find.byType(GptMarkdown), findsOneWidget);

      // The raw response text must be forwarded verbatim to GptMarkdown.data
      // (no pre-processing for non-prompt-generation responses).
      final gptMarkdown = tester.widget<GptMarkdown>(find.byType(GptMarkdown));
      expect(gptMarkdown.data, responseText);
    });

    testWidgets(
      'an analysis made before attribution was recorded still names its model',
      (tester) async {
        await tester.pumpWidget(
          WidgetTestBench(
            overrides: [
              aiAttributionForArtifactProvider.overrideWith(
                (ref, artifact) async => null,
              ),
            ],
            child: AiResponseSummary(testAiResponseEntry, fadeOut: false),
          ),
        );
        await tester.pump();

        expect(find.text('gpt-4 · Provenance not recorded'), findsOneWidget);
      },
    );

    testWidgets('does not filter H1 for non-task summary responses', (
      tester,
    ) async {
      const responseWithH1 = '''
# Analysis Results

The image shows a beautiful landscape with mountains.''';

      final aiResponse = testAiResponseEntry.copyWith(
        data: testAiResponseEntry.data.copyWith(
          response: responseWithH1,
          type: AiResponseType.imageAnalysis,
        ),
      );

      await tester.pumpWidget(
        WidgetTestBench(
          child: AiResponseSummary(
            aiResponse,
            fadeOut: false,
          ),
        ),
      );

      // GptMarkdown should be rendered
      expect(find.byType(GptMarkdown), findsOneWidget);

      // Check that the widget is displaying the content with H1
      final gptMarkdown = tester.widget<GptMarkdown>(find.byType(GptMarkdown));
      expect(gptMarkdown.data.contains('# Analysis Results'), true);
    });

    testWidgets(
      'applies fade out effect when fadeOut is true for non-task summaries',
      (tester) async {
        final aiResponse = testAiResponseEntry.copyWith(
          data: testAiResponseEntry.data.copyWith(
            response: 'Test response content',
            type: AiResponseType
                .imageAnalysis, // Changed to non-task summary type
          ),
        );

        await tester.pumpWidget(
          WidgetTestBench(
            child: AiResponseSummary(
              aiResponse,
              fadeOut: true,
            ),
          ),
        );

        // Check for ShaderMask when fadeOut is true
        expect(find.byType(ShaderMask), findsOneWidget);
        // The preview is clipped to its 200 px height inside the mask.
        final previewHeights = tester
            .widgetList<ConstrainedBox>(
              find.descendant(
                of: find.byType(ShaderMask),
                matching: find.byType(ConstrainedBox),
              ),
            )
            .map((box) => box.constraints.maxHeight);
        expect(previewHeights, contains(200));
      },
    );

    testWidgets('opens modal on double tap for non-task summaries', (
      tester,
    ) async {
      final aiResponse = testAiResponseEntry.copyWith(
        data: testAiResponseEntry.data.copyWith(
          response: 'Test response content',
          type:
              AiResponseType.imageAnalysis, // Changed to non-task summary type
        ),
      );

      await tester.pumpWidget(
        WidgetTestBench(
          child: AiResponseSummary(
            aiResponse,
            fadeOut: false,
          ),
        ),
      );

      // Double tap to open modal
      await tester.pumpAndSettle();
      final gestureDetector = find.byType(GestureDetector).first;
      await tester.tap(gestureDetector);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(gestureDetector);
      await tester.pumpAndSettle();

      expect(find.byType(AiResponseSummaryModalContent), findsOneWidget);
    });

    testWidgets('uses GeneratedPromptCard for prompt generation responses', (
      tester,
    ) async {
      const promptResponse = '''
## Summary
A well-crafted prompt for implementing OAuth authentication.

## Prompt
Help me implement OAuth 2.0 authentication in my Flutter app.
''';

      final aiResponse = testAiResponseEntry.copyWith(
        data: testAiResponseEntry.data.copyWith(
          response: promptResponse,
          type: AiResponseType.promptGeneration,
        ),
      );

      await tester.pumpWidget(
        WidgetTestBench(
          child: AiResponseSummary(
            aiResponse,
            fadeOut: false,
          ),
        ),
      );

      // Should use GeneratedPromptCard for prompt generation
      expect(find.byType(GeneratedPromptCard), findsOneWidget);

      // Any GptMarkdown is nested inside GeneratedPromptCard (the card renders
      // its TLDR via AgentMarkdownView/GptMarkdown), not at the top level.
      expect(
        find.descendant(
          of: find.byType(GeneratedPromptCard),
          matching: find.byType(GptMarkdown),
        ),
        findsWidgets,
      );
    });

    testWidgets(
      'uses GeneratedPromptCard for image prompt generation responses',
      (tester) async {
        const imagePromptResponse = '''
## Summary
A vibrant isometric illustration of a fortress being built.

## Prompt
Digital illustration of a medieval fortress under construction, 60% complete.
Style: isometric digital art. --ar 16:9
''';

        final aiResponse = testAiResponseEntry.copyWith(
          data: testAiResponseEntry.data.copyWith(
            response: imagePromptResponse,
            type: AiResponseType.imagePromptGeneration,
          ),
        );

        await tester.pumpWidget(
          WidgetTestBench(
            child: AiResponseSummary(
              aiResponse,
              fadeOut: false,
            ),
          ),
        );

        // Should use GeneratedPromptCard for image prompt generation
        expect(find.byType(GeneratedPromptCard), findsOneWidget);

        // Any GptMarkdown is nested inside GeneratedPromptCard (the card
        // renders its TLDR via AgentMarkdownView/GptMarkdown), not at the
        // top level.
        expect(
          find.descendant(
            of: find.byType(GeneratedPromptCard),
            matching: find.byType(GptMarkdown),
          ),
          findsWidgets,
        );
      },
    );

    testWidgets('handles link tap in non-task summary responses', (
      tester,
    ) async {
      // Set up mock URL launcher and capture original for cleanup
      final originalPlatform = UrlLauncherPlatform.instance;
      final mockUrlLauncher = MockUrlLauncher();
      registerFallbackValue(FakeLaunchOptions());
      UrlLauncherPlatform.instance = mockUrlLauncher;
      addTearDown(() => UrlLauncherPlatform.instance = originalPlatform);

      when(
        () => mockUrlLauncher.canLaunch(any()),
      ).thenAnswer((_) async => true);
      when(
        () => mockUrlLauncher.launchUrl(any(), any()),
      ).thenAnswer((_) async => true);

      const responseWithLink =
          'Check the [docs](https://docs.flutter.dev) for info.';

      final aiResponse = testAiResponseEntry.copyWith(
        data: testAiResponseEntry.data.copyWith(
          response: responseWithLink,
          type: AiResponseType.imageAnalysis,
        ),
      );

      await tester.pumpWidget(
        WidgetTestBench(
          child: AiResponseSummary(
            aiResponse,
            fadeOut: false,
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find GestureDetector widgets with onTap and manually call the callback
      // to verify the URL launcher integration
      var linkCallbackFound = false;
      final gestureDetectors = tester.widgetList<GestureDetector>(
        find.byType(GestureDetector),
      );
      for (final gd in gestureDetectors) {
        if (gd.onTap != null) {
          // Try to invoke the callback and check if it triggers URL launcher
          gd.onTap!();
          await tester.pumpAndSettle();

          // Check if URL launcher was called with the expected URL
          try {
            verify(
              () => mockUrlLauncher.launchUrl(
                'https://docs.flutter.dev',
                any(),
              ),
            ).called(1);
            linkCallbackFound = true;
            break;
          } catch (_) {
            // This callback didn't trigger the right URL, continue searching
            reset(mockUrlLauncher);
            when(
              () => mockUrlLauncher.canLaunch(any()),
            ).thenAnswer((_) async => true);
            when(
              () => mockUrlLauncher.launchUrl(any(), any()),
            ).thenAnswer((_) async => true);
          }
        }
      }
      expect(linkCallbackFound, isTrue);
    });

    group('summary tiers: collapsed shows the TLDR', () {
      const tldrText =
          'The team chose a flagged rollout so the export flow can ship '
          'without blocking the release.';
      const bodyText = '## Decisions\n- Ship the export flow behind a flag';

      AiResponseEntry buildSummary({
        String? tldr = tldrText,
        String response = bodyText,
      }) => testAiResponseEntry.copyWith(
        data: testAiResponseEntry.data.copyWith(
          response: response,
          tldr: tldr,
          oneLiner: 'Agreed to ship the export flow behind a flag.',
          type: AiResponseType.audioSummary,
        ),
      );

      // The TLDR renders as markdown, so it is found by the view that holds
      // it rather than by a plain `Text`.
      Finder tldrView(String text) => find.byWidgetPredicate(
        (w) => w is AgentMarkdownView && w.text == text,
      );

      Future<void> pumpTiered(
        WidgetTester tester, {
        String? tldr = tldrText,
        String response = bodyText,
        bool collapsible = true,
      }) => tester.pumpWidget(
        WidgetTestBench(
          child: SingleChildScrollView(
            child: AiResponseSummary(
              buildSummary(tldr: tldr, response: response),
              fadeOut: false,
              collapsible: collapsible,
            ),
          ),
        ),
      );

      testWidgets(
        'a collapsed summary shows its TLDR instead of the empty body other '
        'response types collapse to',
        (tester) async {
          await pumpTiered(tester);

          expect(tldrView(tldrText), findsOneWidget);
          expect(tldrView(bodyText), findsNothing);
          expect(find.text('Show more'), findsOneWidget);
        },
      );

      testWidgets('expanding swaps the TLDR for the full markdown body', (
        tester,
      ) async {
        await pumpTiered(tester);

        await tester.tap(find.byKey(AiResponseCard.collapseToggleKey));
        await tester.pump();

        expect(tldrView(bodyText), findsOneWidget);
        expect(tldrView(tldrText), findsNothing);
        expect(find.text('Show less'), findsOneWidget);
      });

      testWidgets(
        'a short summary is still collapsible — the tiers exist so the reader '
        'can choose the short version, however brief the body is',
        (tester) async {
          await pumpTiered(tester, response: 'Tiny body.');

          expect(
            find.byKey(AiResponseCard.collapseToggleKey),
            findsOneWidget,
          );
          expect(tldrView(tldrText), findsOneWidget);
        },
      );

      testWidgets(
        'a summary with no TLDR falls back to the length heuristic, so one '
        'synced from a client that predates the tiers behaves as before',
        (tester) async {
          await pumpTiered(tester, tldr: null, response: 'Tiny body.');

          expect(find.byKey(AiResponseCard.collapseToggleKey), findsNothing);
          expect(find.byType(GptMarkdown), findsOneWidget);
        },
      );

      testWidgets('a whitespace-only TLDR counts as absent, not as a body', (
        tester,
      ) async {
        await pumpTiered(tester, tldr: '   \n  ', response: 'Tiny body.');

        expect(find.byKey(AiResponseCard.collapseToggleKey), findsNothing);
        expect(find.byType(GptMarkdown), findsOneWidget);
      });

      /// Every [TextSpan] the collapsed card painted, flattened.
      List<TextSpan> paintedSpans(WidgetTester tester) {
        final spans = <TextSpan>[];
        for (final rich in tester.widgetList<RichText>(
          find.descendant(
            of: find.byType(AiResponseSummary),
            matching: find.byType(RichText),
          ),
        )) {
          rich.text.visitChildren((span) {
            if (span is TextSpan) spans.add(span);
            return true;
          });
        }
        return spans;
      }

      testWidgets(
        'the collapsed TLDR renders its markdown — bold and italic read as '
        'emphasis, never as literal asterisks',
        (tester) async {
          await pumpTiered(
            tester,
            tldr: 'The **sardine pod** docks at *Bay 7* today.',
          );

          final spans = paintedSpans(tester);
          final painted = spans.map((s) => s.text ?? '').join();
          expect(painted, contains('sardine pod'));
          expect(painted, isNot(contains('*')));

          final bold = spans.firstWhere((s) => s.text == 'sardine pod');
          expect(bold.style?.fontWeight, FontWeight.bold);
          final italic = spans.firstWhere((s) => s.text == 'Bay 7');
          expect(italic.style?.fontStyle, FontStyle.italic);
        },
      );

      testWidgets(
        'a stray hash in the TLDR stays at body size — two sentences must '
        'not outrank the card they sit in',
        (tester) async {
          await pumpTiered(tester, tldr: '# Pod docked');

          final view = tester.widget<AgentMarkdownView>(
            tldrView('# Pod docked'),
          );
          expect(view.subordinateHeadings, isTrue);

          final heading = paintedSpans(
            tester,
          ).firstWhere((s) => s.text?.contains('Pod docked') ?? false);
          expect(
            heading.style?.fontSize,
            dsTokensLight.typography.styles.body.bodySmall.fontSize,
          );
          expect(find.textContaining('#', findRichText: true), findsNothing);
        },
      );
    });

    group('tinted aiCard surface and binary per-card collapse', () {
      // Comfortably above both thresholds (500 chars / 6 newlines).
      final longOcrText = List.generate(
        40,
        (i) =>
            'Cargo line $i: sardine pod docking 05.10.26 14:30 UTC, Bay 7, '
            'Orbital Habitat Waddle One.',
      ).join('\n');
      const shortSummaryText =
          'The placard confirms the sardine pod docks on 05.10.2026 at '
          '14:30 UTC at the orbital penguin habitat.';

      AiResponseEntry buildResponse(String text, {String? tldr}) =>
          testAiResponseEntry.copyWith(
            data: testAiResponseEntry.data.copyWith(
              response: text,
              tldr: tldr,
              type: AiResponseType.imageAnalysis,
            ),
          );

      Future<void> pumpSummary(
        WidgetTester tester, {
        required String text,
        bool collapsible = false,
        bool fadeOut = false,
        String? tldr,
      }) {
        return tester.pumpWidget(
          WidgetTestBench(
            overrides: [
              aiAttributionForArtifactProvider.overrideWith(
                (ref, artifact) async => null,
              ),
            ],
            child: SingleChildScrollView(
              child: AiResponseSummary(
                buildResponse(text, tldr: tldr),
                fadeOut: fadeOut,
                collapsible: collapsible,
              ),
            ),
          ),
        );
      }

      BoxDecoration cardDecoration(WidgetTester tester) {
        final container = tester.widget<Container>(
          find.byWidgetPredicate(
            (w) =>
                w is Container &&
                w.decoration is BoxDecoration &&
                (w.decoration! as BoxDecoration).color ==
                    dsTokensLight.colors.aiCard.background.withValues(
                      alpha: 0.5,
                    ),
          ),
        );
        return container.decoration! as BoxDecoration;
      }

      testWidgets(
        'the body sits at the editor measure, never louder than the entry '
        'text it belongs to',
        (tester) async {
          await pumpSummary(tester, text: shortSummaryText);

          final body = tester.widget<AgentMarkdownView>(
            find.byType(AgentMarkdownView),
          );
          final editorBody = dsTokensLight.typography.styles.body.bodySmall;
          expect(
            body.style?.fontSize,
            editorBody.fontSize,
            reason:
                'An analysis nested in an entry card reads at the same size '
                'as the entry text editor, not larger.',
          );
          expect(body.style?.color, dsTokensLight.colors.aiCard.bodyText);
        },
      );

      testWidgets('a collapsed TLDR reads at the same measure as the body', (
        tester,
      ) async {
        await pumpSummary(
          tester,
          text: longOcrText,
          collapsible: true,
          tldr: 'The short version.',
        );

        final tldr = tester.widget<AgentMarkdownView>(
          find.byWidgetPredicate(
            (w) => w is AgentMarkdownView && w.text == 'The short version.',
          ),
        );
        expect(
          tldr.style?.fontSize,
          dsTokensLight.typography.styles.body.bodySmall.fontSize,
        );
      });

      testWidgets('the nested card spends a tighter inset than a top-level '
          'card', (tester) async {
        await pumpSummary(tester, text: shortSummaryText);

        // Measured, not read off a widget: where the content starts inside
        // the card's edge.
        final cardRect = tester.getRect(find.byType(AiResponseCard));
        final content = tester.getRect(
          find
              .descendant(
                of: find.byType(AiResponseCard),
                matching: find.byType(Column),
              )
              .first,
        );
        expect(
          content.topLeft - cardRect.topLeft,
          // One hairline of border, then the inset.
          Offset(
            dsTokensLight.spacing.step4 + 1,
            dsTokensLight.spacing.step4 + 1,
          ),
          reason:
              'A surface nested inside an entry card should not spend a full '
              'card inset of its own.',
        );
      });

      testWidgets(
        'renders the tinted aiCard surface: background fill, soft accent '
        'hairline, no shadow',
        (tester) async {
          await pumpSummary(tester, text: shortSummaryText);

          final decoration = cardDecoration(tester);
          expect(
            decoration.border!.top.color,
            dsTokensLight.colors.aiCard.borderSoft,
          );
          expect(decoration.boxShadow, isNull);
          expect(decoration.gradient, isNull);
        },
      );

      testWidgets(
        'long collapsible response starts fully collapsed (no body) and '
        'toggles open/closed',
        (tester) async {
          await pumpSummary(tester, text: longOcrText, collapsible: true);

          // Collapsed by default: no body at all, just the toggle.
          expect(
            find.byKey(AiResponseCard.collapseToggleKey),
            findsOneWidget,
          );
          expect(find.text('Show more'), findsOneWidget);
          expect(find.byType(GptMarkdown), findsNothing);

          await tester.tap(find.byKey(AiResponseCard.collapseToggleKey));
          await tester.pump();
          expect(find.text('Show less'), findsOneWidget);
          expect(find.byType(GptMarkdown), findsOneWidget);

          // Expanded content pushes the toggle below the fold — scroll it
          // back into view before collapsing again.
          await tester.ensureVisible(
            find.byKey(AiResponseCard.collapseToggleKey),
          );
          await tester.pump();
          await tester.tap(find.byKey(AiResponseCard.collapseToggleKey));
          await tester.pump();
          expect(find.text('Show more'), findsOneWidget);
          expect(find.byType(GptMarkdown), findsNothing);
        },
      );

      testWidgets('short collapsible response renders fully with no toggle', (
        tester,
      ) async {
        await pumpSummary(tester, text: shortSummaryText, collapsible: true);

        expect(find.byKey(AiResponseCard.collapseToggleKey), findsNothing);
        expect(find.byType(GptMarkdown), findsOneWidget);
        expect(find.byType(ShaderMask), findsNothing);
      });

      testWidgets(
        'non-collapsible long response renders fully with no toggle',
        (tester) async {
          await pumpSummary(tester, text: longOcrText);

          expect(
            find.byKey(AiResponseCard.collapseToggleKey),
            findsNothing,
          );
          expect(find.byType(GptMarkdown), findsOneWidget);
          expect(find.byType(ShaderMask), findsNothing);
        },
      );

      testWidgets('legacy fadeOut keeps the faded preview but never a toggle', (
        tester,
      ) async {
        await pumpSummary(tester, text: longOcrText, fadeOut: true);

        expect(find.byType(ShaderMask), findsOneWidget);
        expect(find.byKey(AiResponseCard.collapseToggleKey), findsNothing);
      });

      testWidgets(
        'framed in the nested tree, unframed as its own entry — the entry '
        'card is already the frame there',
        (tester) async {
          await pumpSummary(tester, text: shortSummaryText);
          expect(
            tester.widget<AiResponseCard>(find.byType(AiResponseCard)).framed,
            isTrue,
          );

          await pumpSummary(tester, text: shortSummaryText, fadeOut: true);
          expect(
            tester.widget<AiResponseCard>(find.byType(AiResponseCard)).framed,
            isFalse,
          );
        },
      );

      testWidgets("a generated prompt's card gets the host's read-aloud", (
        tester,
      ) async {
        Widget readAloud(String text) => const SizedBox.shrink();
        await tester.pumpWidget(
          WidgetTestBench(
            child: AiResponseSummary(
              testAiResponseEntry.copyWith(
                data: testAiResponseEntry.data.copyWith(
                  response: '## Summary\nDock at Bay 7.\n## Prompt\nGo.',
                  type: AiResponseType.promptGeneration,
                ),
              ),
              fadeOut: false,
              readAloud: readAloud,
            ),
          ),
        );
        expect(
          tester
              .widget<GeneratedPromptCard>(find.byType(GeneratedPromptCard))
              .readAloud,
          same(readAloud),
        );
      });

      testWidgets(
        'a generated prompt shown as its own entry drops the frame too',
        (tester) async {
          for (final fadeOut in [false, true]) {
            await tester.pumpWidget(
              WidgetTestBench(
                child: SingleChildScrollView(
                  child: AiResponseSummary(
                    testAiResponseEntry.copyWith(
                      data: testAiResponseEntry.data.copyWith(
                        response: '## Summary\nDock at Bay 7.\n## Prompt\nGo.',
                        type: AiResponseType.promptGeneration,
                      ),
                    ),
                    fadeOut: fadeOut,
                  ),
                ),
              ),
            );
            expect(
              tester
                  .widget<GeneratedPromptCard>(find.byType(GeneratedPromptCard))
                  .framed,
              !fadeOut,
            );
            expect(
              tester.widget<AiResponseCard>(find.byType(AiResponseCard)).framed,
              !fadeOut,
            );
          }
        },
      );

      testWidgets(
        'collapse thresholds: >500 chars OR >6 newlines, boundaries exact',
        (tester) async {
          final cases = <(String, String, bool)>[
            ('exactly 500 chars stays open', 'a' * 500, false),
            ('501 chars collapses', 'a' * 501, true),
            ('exactly 6 newlines stays open', '${'line\n' * 6}end', false),
            ('7 newlines collapses (short text)', '${'line\n' * 7}end', true),
          ];

          for (final (label, text, collapses) in cases) {
            // Fresh element per case — the widget deliberately keeps its
            // collapse state on same-id rebuilds, so cases must not share
            // element state.
            await tester.pumpWidget(const SizedBox.shrink());
            await pumpSummary(tester, text: text, collapsible: true);
            expect(
              find.byKey(AiResponseCard.collapseToggleKey),
              collapses ? findsOneWidget : findsNothing,
              reason: label,
            );
            expect(
              find.byType(GptMarkdown),
              collapses ? findsNothing : findsOneWidget,
              reason: label,
            );
          }
        },
      );

      testWidgets('the toggle renders in the AI accent color', (tester) async {
        await pumpSummary(tester, text: longOcrText, collapsible: true);

        final icon = tester.widget<Icon>(
          find.descendant(
            of: find.byKey(AiResponseCard.collapseToggleKey),
            matching: find.byType(Icon),
          ),
        );
        expect(icon.color, dsTokensLight.colors.aiCard.accent);

        final label = tester.widget<Text>(
          find.descendant(
            of: find.byKey(AiResponseCard.collapseToggleKey),
            matching: find.text('Show more'),
          ),
        );
        expect(label.style?.color, dsTokensLight.colors.aiCard.accent);
      });

      for (final (label, tldr) in [
        ('without a short version', null),
        ('with a short version', 'The short version.'),
      ]) {
        testWidgets(
          'the model shows only while the analysis is open ($label)',
          (tester) async {
            await pumpSummary(
              tester,
              text: longOcrText,
              collapsible: true,
              tldr: tldr,
            );
            final toggle = find.byKey(AiResponseCard.collapseToggleKey);
            expect(find.text('Show more'), findsOneWidget);
            expect(find.textContaining('gpt-4'), findsNothing);

            await tester.tap(toggle);
            await tester.pump();
            await tester.pump();
            expect(find.textContaining('gpt-4'), findsOneWidget);

            await tester.ensureVisible(toggle);
            await tester.pump();
            await tester.tap(toggle);
            await tester.pump();
            expect(find.textContaining('gpt-4'), findsNothing);
          },
        );
      }

      testWidgets(
        'a recycled card re-derives its default for a new response but '
        'keeps user-chosen state on same-id rebuilds',
        (tester) async {
          final responseA = buildResponse(longOcrText);
          final responseB = buildResponse(longOcrText).copyWith(
            meta: responseA.meta.copyWith(id: 'other-response'),
          );

          Future<void> pumpEntry(AiResponseEntry entry) {
            return tester.pumpWidget(
              WidgetTestBench(
                child: SingleChildScrollView(
                  child: AiResponseSummary(
                    entry,
                    fadeOut: false,
                    collapsible: true,
                  ),
                ),
              ),
            );
          }

          await pumpEntry(responseA);
          await tester.tap(find.byKey(AiResponseCard.collapseToggleKey));
          await tester.pump();
          expect(find.text('Show less'), findsOneWidget);

          // Same id, new build (e.g. background refresh): the user's
          // expanded choice must survive.
          await pumpEntry(responseA);
          expect(find.text('Show less'), findsOneWidget);

          // Different response id in the same element: default re-derived,
          // long content starts collapsed again.
          await pumpEntry(responseB);
          expect(find.text('Show more'), findsOneWidget);
          expect(find.byType(GptMarkdown), findsNothing);
        },
      );
    });
  });
}
