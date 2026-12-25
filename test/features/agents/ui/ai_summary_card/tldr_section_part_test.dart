import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_report_section.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/agent_report_sections_view.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/tldr_section_part.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/ds_surface_elevation.dart';
import 'package:lotti/features/tts/ui/widgets/tts_transport.dart';
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../test_utils/wcag_contrast.dart';
import '../../../../widget_test_utils.dart';
import '../../../tts/test_utils.dart';
import '../../test_data/constants.dart';
import '../../test_data/entity_factories.dart';
import 'test_bench.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  AgentReportEntity report({String? tldr, String content = 'Full report.'}) =>
      AgentDomainEntity.agentReport(
        id: 'report-1',
        agentId: 'agent-1',
        scope: AgentReportScopes.current,
        createdAt: kAgentTestDate,
        vectorClock: null,
        content: content,
        tldr: tldr,
      ) as AgentReportEntity;

  group('report text resolution', () {
    test('the summary is the report tldr when it has one', () {
      expect(resolveReportTldr(report(tldr: 'Short.')), 'Short.');
    });

    test('a blank tldr falls back to the full content', () {
      expect(resolveReportTldr(report(tldr: '   ')), 'Full report.');
      expect(resolveReportTldr(report()), 'Full report.');
    });

    test('no report at all resolves to the empty string, not null', () {
      expect(resolveReportTldr(null), '');
    });

    test('the full text sits behind Read more when it differs', () {
      expect(
        resolveReportAdditional(report(tldr: 'Short.')),
        'Full report.',
      );
    });

    test('a full text equal to the tldr is not disclosed again — the same '
        'paragraph twice is what a no-op Read more looks like', () {
      expect(
        resolveReportAdditional(report(tldr: 'Same.', content: 'Same.')),
        isNull,
      );
    });

    test('nothing is disclosed without a separate tldr, without content, or '
        'without a report', () {
      expect(resolveReportAdditional(report()), isNull);
      expect(
        resolveReportAdditional(report(tldr: 'Short.', content: ' ')),
        isNull,
      );
      expect(resolveReportAdditional(null), isNull);
    });
  });

  group('endsInProse', () {
    for (final (text, prose) in [
      ('One sentence.', true),
      ('A list:\n\n- one\n\nThen a closing line.  ', true),
      ('**Bold** and a minus - inside.', true),
      ('', false),
      ('Open:\n\n- one\n- two', false),
      ('Open:\n- one\n  wrapped', false),
      ('1. first', false),
      ('Text.\n\n## Heading', false),
      ('> quoted', false),
      ('| a | b |\n|---|---|\n| 1 | 2 |', false),
      ('Text.\n\n---', false),
      ('```\ncode\n```', false),
      ('Text.\n\n    indented code', false),
    ]) {
      test('${text.replaceAll('\n', '⏎')} → $prose', () {
        expect(endsInProse(text), prose);
      });
    }
  });

  group('TldrBody', () {
    const linkKey = ValueKey('read-more');

    Future<int Function()> pump(
      WidgetTester tester,
      String tldr, {
      bool expanded = false,
      bool hasMore = true,
      double textScale = 1,
      ThemeData? theme,
    }) async {
      var toggles = 0;
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          Align(
            alignment: Alignment.topLeft,
            child: TldrBody(
              tldr: tldr,
              disclosureKey: linkKey,
              expanded: expanded,
              onToggle: hasMore ? () => toggles++ : null,
            ),
          ),
          mediaQueryData: MediaQueryData(
            size: const Size(600, 800),
            textScaler: TextScaler.linear(textScale),
          ),
          theme: theme,
        ),
      );
      return () => toggles;
    }

    for (final textScale in [1.0, 1.3]) {
      testWidgets('Read more follows the last word on its line, at text '
          'scale $textScale', (tester) async {
        final toggles = await pump(
          tester,
          'The feeder is fixed.',
          textScale: textScale,
        );
        final link = tester.getRect(find.byKey(linkKey));
        final body = tester.getRect(find.byType(AgentMarkdownView));
        // One line of text holds both, and the link has the text's size.
        final line = agentReportBodyStyle(
          tester.element(find.byType(TldrBody)),
        );
        expect(
          body.height,
          closeTo(line.fontSize! * line.height! * textScale, 2),
        );
        expect(link.top, greaterThanOrEqualTo(body.top - 1));
        expect(link.bottom, lessThanOrEqualTo(body.bottom + 1));
        expect(link.left, greaterThan(body.left + 50));

        await tester.tap(find.text('Read more'));
        expect(toggles(), 1);
      });
    }

    testWidgets('after a list it stands on a line of its own', (tester) async {
      final toggles = await pump(tester, 'Open:\n\n- the feeder\n- the ice');
      final body = tester.getRect(find.byType(AgentMarkdownView));
      expect(
        tester.getRect(find.byKey(linkKey)).top,
        greaterThanOrEqualTo(body.bottom),
      );
      await tester.tap(find.byKey(linkKey));
      expect(toggles(), 1);
    });

    testWidgets('a screen reader gets a button that says whether the report '
        'is open', (tester) async {
      final semantics = tester.ensureSemantics();
      for (final expanded in [false, true]) {
        final toggles = await pump(
          tester,
          'The feeder is fixed.',
          expanded: expanded,
        );
        final label = expanded ? 'Show less' : 'Read more';
        final node = tester.getSemantics(find.byKey(linkKey));
        expect(node.label, label);
        expect(node.flagsCollection.isButton, isTrue);
        expect(
          node.flagsCollection.isExpanded,
          expanded ? Tristate.isTrue : Tristate.isFalse,
        );
        tester.semantics.tap(find.semantics.byLabel(label));
        expect(toggles(), 1);
      }
      semantics.dispose();
    });

    for (final (name, theme) in [
      ('dark', DesignSystemTheme.dark()),
      ('light', DesignSystemTheme.light()),
    ]) {
      testWidgets('$name: the link wears the primary colour, legible on the '
          'card', (tester) async {
        for (final (expanded, label) in [
          (false, 'Read more'),
          (true, 'Show less'),
        ]) {
          await pump(
            tester,
            'The feeder is fixed.',
            expanded: expanded,
            theme: theme,
          );
          final context = tester.element(find.byType(TldrBody));
          final ink = tester.widget<Text>(find.text(label)).style!.color!;
          expect(ink, Theme.of(context).colorScheme.primary);
          expect(ink, isNot(agentReportBodyStyle(context).color));
          expect(
            contrastRatio(ink, dsCardSurface(context)),
            greaterThan(4.5),
          );
        }
      });
    }

    testWidgets('with nothing more to read there is no link', (tester) async {
      await pump(tester, 'The feeder is fixed.', hasMore: false);
      expect(find.byKey(linkKey), findsNothing);
      expect(find.text('Read more'), findsNothing);
    });

    testWidgets('without a summary the link still opens the detail', (
      tester,
    ) async {
      final toggles = await pump(tester, '  ');
      expect(find.byType(AgentMarkdownView), findsNothing);
      await tester.tap(find.byKey(linkKey));
      expect(toggles(), 1);
    });
  });

  group('AgentReportDetail', () {
    Future<void> pump(WidgetTester tester, AgentReportDetail detail) =>
        tester.pumpWidget(makeTestableWidgetWithScaffold(detail));

    testWidgets('draws the sections in place of the Markdown', (tester) async {
      await pump(
        tester,
        AgentReportDetail(
          report: '## Next actions\n\n- [ ] Ship it',
          sections: const [
            AgentReportSection(
              kind: AgentReportSectionKind.checklist,
              title: 'Next actions',
              items: [AgentReportSectionItem(text: 'Ship it')],
            ),
          ],
          openTodoAction: (item) => Text('act on ${item.text}'),
        ),
      );
      expect(find.byType(AgentReportSectionsView), findsOneWidget);
      // The Markdown's own to-do would be a second one.
      expect(find.text('Ship it'), findsOneWidget);
      expect(find.text('act on Ship it'), findsOneWidget);
    });

    testWidgets('what the host adds follows the report, or stands alone', (
      tester,
    ) async {
      await pump(
        tester,
        const AgentReportDetail(
          report: 'The full report.',
          trailing: Text('Based on 3 notes'),
        ),
      );
      final report = find.byType(AgentMarkdownView);
      expect(
        tester.getRect(find.text('Based on 3 notes')).top,
        greaterThanOrEqualTo(tester.getRect(report).bottom),
      );

      await pump(
        tester,
        const AgentReportDetail(trailing: Text('Based on 3 notes')),
      );
      expect(report, findsNothing);
      expect(find.text('Based on 3 notes'), findsOneWidget);
    });

    testWidgets('keeps the reading measure on a wide card', (tester) async {
      setTestSurfaceSize(tester, const Size(1600, 800));
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(body: AgentReportDetail(report: 'Long words. ' * 80)),
          mediaQueryData: const MediaQueryData(size: Size(1600, 800)),
        ),
      );
      expect(
        tester.getSize(find.byType(AgentMarkdownView)).width,
        lessThanOrEqualTo(TldrBody.maxReadingWidth),
      );
      expect(tester.getSize(find.byType(AgentReportDetail)).width, 1600);
    });
  });

  group('AiSummaryCard playback integration', () {
    testWidgets('hides playback while the feature flag is off', (tester) async {
      final bench = AgentTestBench(
        report: makeTestReport(tldr: 'Tldr line.'),
      );

      await tester.pumpWidget(bench.build());
      await tester.pumpAndSettle();

      expect(find.byType(TtsTransport), findsNothing);
    });

    testWidgets('plays the TL;DR and the full report through the TTS engine', (
      tester,
    ) async {
      final engine = FakeTtsEngine();
      final bench = AgentTestBench(
        enableSummaryTts: true,
        ttsEngine: engine,
        report: makeTestReport(tldr: 'Tldr line.'),
      );

      await tester.pumpWidget(bench.build());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('agent-card-listen')));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }

      expect(
        engine.calls.single.text,
        'Tldr line.\n\nTest Report\n\nEverything is fine.',
      );
      expect(engine.calls.single.voiceId, 'F1');
    });

    testWidgets('reads the full report without its Markdown, collapsed', (
      tester,
    ) async {
      final engine = FakeTtsEngine();
      final bench = AgentTestBench(
        enableSummaryTts: true,
        ttsEngine: engine,
        report: makeTestReport(
          tldr: 'Tldr line.',
          content: '## Goal\nShip the card.\n',
        ),
      );

      await tester.pumpWidget(bench.build());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('agent-card-listen')));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }

      expect(
        engine.calls.single.text,
        'Tldr line.\n\nGoal\nShip the card.',
      );
    });

    testWidgets('a report that opens with its TL;DR reads it once', (
      tester,
    ) async {
      final engine = FakeTtsEngine();
      final bench = AgentTestBench(
        enableSummaryTts: true,
        ttsEngine: engine,
        report: makeTestReport(
          tldr: 'Tldr line.',
          content: 'Tldr line.\n\n## Goal\nShip the card.',
        ),
      );

      await tester.pumpWidget(bench.build());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('agent-card-listen')));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }

      expect(engine.calls.single.text, 'Tldr line.\n\nGoal\nShip the card.');
    });

    testWidgets('a playing summary reports how far it has read', (
      tester,
    ) async {
      final player = FakeTtsAudioPlayer();
      addTearDown(player.dispose);
      final bench = AgentTestBench(
        enableSummaryTts: true,
        ttsAudioPlayer: player,
        report: makeTestReport(tldr: 'Tldr line.'),
      );

      await tester.pumpWidget(bench.build());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('agent-card-listen')));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(player.playCount, 1);

      player
        ..emitDuration(const Duration(seconds: 10))
        ..emitPosition(const Duration(seconds: 4));
      // One pump delivers the player's events, the next paints them.
      await tester.pump();
      await tester.pump();

      final ring = tester.widget<CircularProgressIndicator>(
        find.descendant(
          of: find.byKey(const ValueKey('agent-card-listen')),
          matching: find.byType(CircularProgressIndicator),
        ),
      );
      expect(ring.value, closeTo(0.4, 1e-9));
      expect(find.text('0:04 / 0:10'), findsOneWidget);
      expect(find.bySemanticsLabel('Pause reading'), findsOneWidget);
    });

    testWidgets('shows an error toast when synthesis fails', (tester) async {
      final engine = FakeTtsEngine(throwOnSynthesize: true);
      final bench = AgentTestBench(
        enableSummaryTts: true,
        ttsEngine: engine,
        report: makeTestReport(tldr: 'Tldr line.'),
      );

      await tester.pumpWidget(bench.build());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('agent-card-listen')));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(engine.calls, isEmpty);
      expect(find.text('Error'), findsOneWidget);
    });
  });
}
