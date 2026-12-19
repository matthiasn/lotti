import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_report_section.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/agent_report_sections_view.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/tldr_section_part.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tts/ui/widgets/tts_transport.dart';
import 'package:lotti/widgets/markdown/agent_markdown_view.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../test_utils/material_ui_finders.dart';
import '../../../../test_utils/screenshot_harness.dart' show loadAppFonts;
import '../../../../widget_test_utils.dart';
import '../../../tts/test_utils.dart';
import '../../test_data/constants.dart';
import '../../test_data/entity_factories.dart';
import 'test_bench.dart';

class _DisclosureHarness extends StatefulWidget {
  const new({this.onOpenInternals, this.disclosureKey});

  final VoidCallback? onOpenInternals;
  final Key? disclosureKey;

  @override
  State<_DisclosureHarness> createState() => _DisclosureHarnessState();
}

class _DisclosureHarnessState extends State<_DisclosureHarness> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final key = widget.disclosureKey;
    return TldrBody(
      tldr: 'Summary first.',
      expanded: expanded,
      additionalReport: 'Full report details.',
      onToggle: () => setState(() => expanded = !expanded),
      onOpenInternals: widget.onOpenInternals ?? () {},
      disclosureKey: key ?? const ValueKey('taskAgentReportDisclosure'),
    );
  }
}

void main() {
  // Width-driven layout: pin the bundled fonts so the numbers below read
  // the same whether or not another file in this isolate loaded them first
  // (test/README.md, "Committed per-feature harnesses").
  setUpAll(loadAppFonts);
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

  group('TldrHeader.plain', () {
    testWidgets('a plain header wears a neutral tile, not the AI accent', (
      tester,
    ) async {
      Future<Container> badgeFor({required bool plain}) async {
        await tester.pumpWidget(
          makeTestableWidgetWithScaffold(
            TldrHeader(
              agentName: 'No agent for this person',
              icon: LottiIcons.people,
              plain: plain,
            ),
          ),
        );
        return tester.widget<Container>(
          find
              .descendant(
                of: find.byType(TldrHeader),
                matching: find.byType(Container),
              )
              .first,
        );
      }

      DsTokens tokens() => tester.element(find.byType(TldrHeader)).designTokens;
      final plain = await badgeFor(plain: true);
      expect(
        (plain.decoration! as BoxDecoration).color,
        tokens().colors.background.level03,
      );
      expect(
        tester.widget<Icon>(find.byIcon(LottiIcons.people)).color,
        tokens().colors.text.mediumEmphasis,
      );
      final accented = await badgeFor(plain: false);
      expect(
        (accented.decoration! as BoxDecoration).color,
        tokens().colors.aiCard.accentSoft,
      );
      expect(
        tester.widget<Icon>(find.byIcon(LottiIcons.people)).color,
        tokens().colors.aiCard.accent,
      );
    });
  });

  group('TldrHeader semantics', () {
    testWidgets('the badge and title are one labelled node; the subtitle '
        'speaks for itself, live region included', (tester) async {
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          TldrHeader(
            title: 'Briefing',
            agentName: 'Writing the briefing…',
            subtitle: Semantics(
              liveRegion: true,
              child: const Text('Writing the briefing…'),
            ),
            onAgentTap: () {},
          ),
        ),
      );
      // Excluded from the header's own node, the subtitle would be silent;
      // here it is findable — and live — on its own.
      expect(find.bySemanticsLabel('Writing the briefing…'), findsOneWidget);
      final node = tester.getSemantics(find.text('Writing the briefing…'));
      expect(node.flagsCollection.isLiveRegion, isTrue);
      // The header's own node is the title alone: the name is the subtitle's
      // to speak, and folding it into the label would read the status twice.
      expect(find.bySemanticsLabel('Briefing'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Briefing. Writing the briefing…'),
        findsNothing,
      );
    });
  });

  group('TldrHeader badge', () {
    const figureKey = ValueKey('figure');

    testWidgets('a figure stands inside the tile in place of the glyph, the '
        'tile grown to the avatar size, and adds nothing to the label', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidget(
          TldrHeader(
            agentName: 'Laura',
            onAgentTap: () {},
            figure: const SizedBox.expand(key: figureKey),
          ),
        ),
      );

      expect(find.byIcon(LottiIcons.aiSpark), findsNothing);
      final tile = tester.widget<Container>(
        find
            .ancestor(
              of: find.byKey(figureKey),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(tile.clipBehavior, Clip.antiAlias);
      expect(
        tester.getSize(find.byWidget(tile)),
        const Size.square(ControlSizes.avatar),
      );
      expect(
        tester.getRect(find.byKey(figureKey)).right,
        lessThan(tester.getRect(find.text('AI summary')).left),
      );
      expect(find.bySemanticsLabel('AI summary. Laura'), findsOneWidget);
    });

    testWidgets('a figure is not a control: tapping her does nothing, the '
        'title still opens the internals', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        makeTestableWidget(
          TldrHeader(
            agentName: 'Laura',
            onAgentTap: () => taps++,
            figure: const SizedBox.expand(key: figureKey),
          ),
        ),
      );

      await tester.tap(find.byKey(figureKey));
      expect(taps, 0);
      await tester.tap(find.text('AI summary'));
      expect(taps, 1);
    });

    testWidgets('with a figure tap the tile is a control of its own, named, '
        'apart from the title', (tester) async {
      var figureTaps = 0;
      var titleTaps = 0;
      await tester.pumpWidget(
        makeTestableWidget(
          TldrHeader(
            agentName: 'Laura',
            onAgentTap: () => titleTaps++,
            figure: const SizedBox.expand(key: figureKey),
            onFigureTap: () => figureTaps++,
            figureLabel: 'View companion full screen',
          ),
        ),
      );

      await tester.tap(find.byKey(figureKey));
      expect((figureTaps, titleTaps), (1, 0));
      await tester.tap(find.text('AI summary'));
      expect((figureTaps, titleTaps), (1, 1));
      expect(findMaterialTooltip('View companion full screen'), findsOneWidget);
      expect(
        tester.getSemantics(
          find.bySemanticsLabel('View companion full screen'),
        ),
        matchesSemantics(
          label: 'View companion full screen',
          isButton: true,
          hasTapAction: true,
        ),
      );
    });

    testWidgets('a tappable figure tile firms its hairline to the accent '
        'under the pointer', (tester) async {
      await tester.pumpWidget(
        makeTestableWidget(
          TldrHeader(
            agentName: 'Laura',
            figure: const SizedBox.expand(key: figureKey),
            onFigureTap: () {},
            figureLabel: 'View companion full screen',
          ),
        ),
      );
      Color border() =>
          ((tester
                              .widget<Container>(
                                find
                                    .ancestor(
                                      of: find.byKey(figureKey),
                                      matching: find.byType(Container),
                                    )
                                    .first,
                              )
                              .decoration!
                          as BoxDecoration)
                      .border!
                  as Border)
              .top
              .color;
      final tokens = tester.element(find.byType(TldrHeader)).designTokens;
      expect(border(), tokens.colors.decorative.level01);

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer();
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(find.byKey(figureKey)));
      await tester.pump();
      expect(border(), tokens.colors.aiCard.accent);
      await gesture.moveTo(Offset.zero);
      await tester.pumpAndSettle();
    });

    testWidgets('a figure tile sits as far below the top as in from the side', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidget(
          const TldrHeader(
            agentName: 'Laura',
            figure: SizedBox.expand(key: figureKey),
          ),
        ),
      );

      final header = tester.getRect(find.byType(TldrHeader));
      final tile = tester.getRect(
        find
            .ancestor(
              of: find.byKey(figureKey),
              matching: find.byType(Container),
            )
            .first,
      );
      expect(tile.top - header.top, tile.left - header.left);
    });

    testWidgets('without a badge the title starts on the leading inset', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidget(
          TldrHeader(agentName: 'Laura', onAgentTap: () {}, badge: false),
        ),
      );

      expect(find.byIcon(LottiIcons.aiSpark), findsNothing);
      final header = tester.getRect(find.byType(TldrHeader));
      final padding = tester
          .element(find.byType(TldrHeader))
          .designTokens
          .spacing
          .cardPadding;
      expect(
        tester.getRect(find.text('AI summary')).left,
        header.left + padding,
      );
    });
  });

  group('TldrHeader', () {
    testWidgets('a subtitle widget stands in for the name caption, and the '
        'badge can wear another glyph', (tester) async {
      await tester.pumpWidget(
        makeTestableWidget(
          TldrHeader(
            agentName: 'Not shown, not announced',
            title: 'Briefing',
            subtitle: const Text('as of 3 h ago', key: ValueKey('subtitle')),
            icon: LottiIcons.people,
            onAgentTap: () {},
          ),
        ),
      );

      expect(find.byKey(const ValueKey('subtitle')), findsOneWidget);
      expect(find.text('Not shown, not announced'), findsNothing);
      expect(find.byIcon(LottiIcons.people), findsOneWidget);
      expect(find.byIcon(LottiIcons.aiSpark), findsNothing);
      expect(find.bySemanticsLabel('Briefing'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Briefing. Not shown, not announced'),
        findsNothing,
      );
    });

    testWidgets('keeps identity primary and exposes optional playback', (
      tester,
    ) async {
      var agentTaps = 0;
      await tester.pumpWidget(
        makeTestableWidget(
          TldrHeader(
            agentName: 'Task Laura',
            onAgentTap: () => agentTaps++,
            trailing: const SizedBox(
              key: ValueKey('playback'),
              width: 48,
              height: 48,
            ),
          ),
        ),
      );

      expect(find.text('AI summary'), findsOneWidget);
      expect(find.text('Task Laura'), findsOneWidget);
      expect(find.byKey(const ValueKey('playback')), findsOneWidget);
      final agentTarget = tester.getRect(
        find.ancestor(
          of: find.text('Task Laura'),
          matching: find.byType(InkWell),
        ),
      );
      expect(agentTarget.width, greaterThanOrEqualTo(kMinInteractiveDimension));
      expect(
        agentTarget.height,
        greaterThanOrEqualTo(kMinInteractiveDimension),
      );
      await tester.tap(find.text('Task Laura'));
      expect(agentTaps, 1);
    });

    testWidgets('a nameless agent gets the card title alone, in both the '
        'header and its semantics', (tester) async {
      await tester.pumpWidget(
        makeTestableWidget(
          TldrHeader(agentName: '   ', onAgentTap: () {}),
        ),
      );

      // A blank name is no name: the caption row is omitted rather than
      // rendered empty, and the tap target announces only what it opens.
      expect(find.text('AI summary'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(TldrHeader),
          matching: find.byType(Text),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('AI summary'),
        findsOneWidget,
        reason: 'the nameless header announces the card, nothing more',
      );
    });

    testWidgets('the agent name rests in the meta ink and lifts to body ink '
        'under the pointer', (tester) async {
      await tester.pumpWidget(
        makeTestableWidget(
          TldrHeader(agentName: 'Task Laura', onAgentTap: () {}),
        ),
      );

      final ai = tester
          .element(find.byType(TldrHeader))
          .designTokens
          .colors
          .aiCard;
      Color nameColor() => tester
          .renderObject<RenderParagraph>(find.text('Task Laura'))
          .text
          .style!
          .color!;
      expect(nameColor(), ai.metaText);

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer();
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(find.text('Task Laura')));
      await tester.pump();
      // The block answers on its own ink — there is no hover fill to answer
      // with, by design.
      expect(nameColor(), ai.bodyText);
      await gesture.moveTo(Offset.zero);
      await tester.pumpAndSettle();
    });

    testWidgets('without the badge border to answer hover, the name lifts '
        'to the accent instead', (tester) async {
      await tester.pumpWidget(
        makeTestableWidget(
          TldrHeader(agentName: 'Task Laura', onAgentTap: () {}, badge: false),
        ),
      );

      final ai = tester
          .element(find.byType(TldrHeader))
          .designTokens
          .colors
          .aiCard;
      Color nameColor() => tester
          .renderObject<RenderParagraph>(find.text('Task Laura'))
          .text
          .style!
          .color!;
      expect(nameColor(), ai.metaText);

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer();
      addTearDown(gesture.removePointer);
      await gesture.moveTo(tester.getCenter(find.text('Task Laura')));
      await tester.pump();
      expect(nameColor(), ai.accent);
      await gesture.moveTo(Offset.zero);
      await tester.pumpAndSettle();
    });

    testWidgets('the tap target hugs the badge and title, not the whole row', (
      tester,
    ) async {
      const width = 900.0;
      tester.view
        ..physicalSize = const Size(width, 400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        makeTestableWidget(
          TldrHeader(
            agentName: 'Task Laura',
            onAgentTap: () {},
            trailing: const SizedBox(
              key: ValueKey('playback'),
              width: 48,
              height: 48,
            ),
          ),
        ),
      );

      final tokens = tester.element(find.byType(TldrHeader)).designTokens;
      final ink = tester.getRect(
        find.ancestor(
          of: find.text('Task Laura'),
          matching: find.byType(InkWell),
        ),
      );
      final playback = tester.getRect(find.byKey(const ValueKey('playback')));

      // The hover/press layer must stop after the title block instead of
      // running to the playback control at the far end of the header.
      expect(ink.right, lessThan(playback.left - tokens.spacing.step3));
      expect(ink.width, greaterThanOrEqualTo(kMinInteractiveDimension));
      // Shrink-wrapping the button must not unpin the playback control from
      // the card's trailing edge.
      expect(
        playback.right,
        moreOrLessEquals(
          tester.getRect(find.byType(TldrHeader)).right -
              tokens.spacing.cardPadding,
          epsilon: 0.5,
        ),
      );
    });

    testWidgets('a text-bearing trailing slot is bounded to half the header '
        'instead of overflowing it', (tester) async {
      // Regression: the slot was an unbounded, non-flex child of the header
      // Row. A fixed-size playback button never noticed, but the goal read
      // card puts TEXT there — an impact pill plus an "as of …" caption —
      // which grows with the locale and the text scale, and an unbounded
      // trailing child of a Row clips rather than shrinks.
      tester.view
        ..physicalSize = const Size(320, 400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        makeTestableWidget(
          TldrHeader(
            agentName: 'Task Laura',
            onAgentTap: () {},
            // The PRODUCTION shape, not a single ellipsizing Text: the goal
            // read card hands this slot a min-size Row of two facts. Capping
            // the slot bounds the rail, not the children inside it — a Row
            // still lays its non-flex children out at their intrinsic
            // widths — so the fact that yields has to be flexible.
            // The PRODUCTION shape, not a single ellipsizing Text: the goal
            // read card hands this slot TWO facts. Each fits the cap alone;
            // together they do not. A Row would lay both out at their
            // intrinsic widths and clip past the cap — a Wrap drops the
            // second onto its own line instead.
            trailing: const Wrap(
              key: ValueKey('rail'),
              alignment: WrapAlignment.end,
              children: [
                SizedBox(key: ValueKey('rail-pill'), width: 90, height: 16),
                SizedBox(key: ValueKey('rail-age'), width: 90, height: 16),
              ],
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final header = tester.getRect(find.byType(TldrHeader));
      final rail = tester.getRect(find.byKey(const ValueKey('rail')));
      expect(rail.right, lessThanOrEqualTo(header.right));
      expect(
        rail.width,
        lessThanOrEqualTo(header.width / 2 + 1),
        reason: 'the identity block keeps at least half the header',
      );
      // 90 + 90 cannot fit a 160px cap, so the second fact took its own
      // line rather than the pair clipping past the header's edge.
      final pill = tester.getRect(find.byKey(const ValueKey('rail-pill')));
      final age = tester.getRect(find.byKey(const ValueKey('rail-age')));
      expect(age.top, greaterThanOrEqualTo(pill.bottom));
      expect(age.right, lessThanOrEqualTo(header.right));
    });

    testWidgets('a long agent name truncates instead of wrapping', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(320, 400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const longName = 'Task Laura the Extremely Thorough Release Coordinator';
      await tester.pumpWidget(
        makeTestableWidget(
          TldrHeader(agentName: longName, onAgentTap: () {}),
        ),
      );

      // The agent's name is metadata and truncates; the card's own title is
      // allowed a second line rather than being cut to nonsense.
      expect(tester.widget<Text>(find.text(longName)).maxLines, 1);
      expect(
        tester.widget<Text>(find.text(longName)).overflow,
        TextOverflow.ellipsis,
      );
      expect(tester.widget<Text>(find.text('AI summary')).maxLines, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a compound title truncates rather than breaking mid-word', (
      tester,
    ) async {
      // German compounds the title into one unbreakable token,
      // "KI-Zusammenfassung". Given two lines and a slot narrower than that
      // token, Flutter breaks *inside* the word — "KI-Zusammenf / assung" —
      // which reads as a typo, not as shortening. One line and an ellipsis at
      // least tells the reader something was left out.
      Future<void> pumpAt(double width) {
        return tester.pumpWidget(
          makeTestableWidget(
            TldrHeader(agentName: 'Task Laura', onAgentTap: () {}),
            locale: const Locale('de'),
            mediaQueryData: phoneMediaQueryData.copyWith(
              size: Size(width, 400),
              textScaler: const TextScaler.linear(1.3),
            ),
          ),
        );
      }

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // The header measures the longest run between break opportunities, and
      // the hyphen is one: "KI-" / "Zusammenfassung" is a legitimate break, so
      // only a slot narrower than "Zusammenfassung" (200–210 px under Inter
      // at 1.3×) forces the single line. The slot is the surface less 80; a
      // 320 phone still wraps at the hyphen, 270 leaves 190 and cannot.
      await pumpAt(270);
      final title = find.text('KI-Zusammenfassung');
      expect(title, findsOneWidget);
      expect(tester.widget<Text>(title).maxLines, 1);
      expect(
        tester.renderObject<RenderParagraph>(title).didExceedMaxLines,
        isTrue,
        reason: 'the ellipsis is what marks the title as shortened',
      );

      // The fallback is measured, not a narrow-width rule: give the same
      // string a slot its longest run fits in and the second line comes back.
      await pumpAt(730);
      expect(tester.widget<Text>(title).maxLines, 2);
      expect(tester.takeException(), isNull);
    });
  });

  group('TldrHeader title', () {
    testWidgets('defaults to the shared AI card title', (tester) async {
      await tester.pumpWidget(
        makeTestableWidget(
          TldrHeader(agentName: 'Task Laura', onAgentTap: () {}),
        ),
      );

      expect(find.text('AI summary'), findsOneWidget);
    });

    testWidgets('a host that is not an AI summary names itself instead, and '
        'the semantics label follows the visible title', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        makeTestableWidget(
          TldrHeader(
            title: 'Briefing',
            agentName: "Anna's companion",
            onAgentTap: () {},
          ),
        ),
      );

      expect(find.text('Briefing'), findsOneWidget);
      expect(find.text('AI summary'), findsNothing);
      expect(
        find.bySemanticsLabel("Briefing. Anna's companion"),
        findsOneWidget,
      );
      semantics.dispose();
    });

    testWidgets('with no agent name the semantics label is the title alone', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        makeTestableWidget(
          TldrHeader(title: 'Briefing', agentName: null, onAgentTap: () {}),
        ),
      );

      expect(find.bySemanticsLabel('Briefing'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('TldrBody', () {
    testWidgets('expanded, sections replace the Markdown body', (
      tester,
    ) async {
      Widget body({required bool expanded}) => makeTestableWidget(
        TldrBody(
          tldr: 'Summary first.',
          expanded: expanded,
          additionalReport: '## Next actions\n\n- [ ] Run the test',
          sections: const [
            AgentReportSection(
              kind: AgentReportSectionKind.checklist,
              title: 'Next actions',
              items: [AgentReportSectionItem(text: 'Run the test')],
            ),
          ],
          openTodoAction: (item) => SizedBox.square(
            key: ValueKey('action: ${item.text}'),
            dimension: 8,
          ),
          onToggle: () {},
          disclosureKey: const ValueKey('disclosure'),
        ),
      );

      await tester.pumpWidget(body(expanded: false));
      expect(find.byType(AgentReportSectionsView), findsNothing);
      expect(find.text('Read more'), findsOneWidget);

      await tester.pumpWidget(body(expanded: true));
      expect(find.byType(AgentReportSectionsView), findsOneWidget);
      expect(
        find.byKey(const ValueKey('action: Run the test')),
        findsOneWidget,
      );
      expect(find.text('Run the test'), findsOneWidget);
      // Only the summary is still drawn as Markdown.
      expect(find.byType(AgentMarkdownView), findsNWidgets(2));
      expect(find.textContaining('- [ ]'), findsNothing);
    });

    testWidgets('a trailing widget sits after the report and above its '
        'disclosure row', (tester) async {
      await tester.pumpWidget(
        makeTestableWidget(
          TldrBody(
            tldr: 'Summary first.',
            expanded: true,
            additionalReport: 'Full report details.',
            onToggle: () {},
            disclosureKey: const ValueKey('disclosure'),
            trailing: const Text('Sources: 2 check-ins'),
          ),
        ),
      );

      final report = tester.getRect(find.text('Full report details.'));
      final trailing = tester.getRect(find.text('Sources: 2 check-ins'));
      final disclosure = tester.getRect(
        find.byKey(const ValueKey('disclosure')),
      );
      expect(trailing.top, greaterThanOrEqualTo(report.bottom));
      expect(disclosure.top, greaterThanOrEqualTo(trailing.bottom));
    });

    testWidgets('a headline style sets the summary only, not the report', (
      tester,
    ) async {
      const headline = TextStyle(fontSize: 21);
      await tester.pumpWidget(
        makeTestableWidget(
          TldrBody(
            tldr: 'Summary first.',
            expanded: true,
            additionalReport: 'Full report details.',
            headlineStyle: headline,
            onToggle: () {},
            disclosureKey: const ValueKey('disclosure'),
          ),
        ),
      );

      final views = tester
          .widgetList<AgentMarkdownView>(find.byType(AgentMarkdownView))
          .toList();
      expect(views.first.style?.fontSize, 21);
      expect(views.last.style?.fontSize, isNot(21));
    });

    group('expandedDetail', () {
      Widget body({required bool expanded, String? additionalReport}) =>
          makeTestableWidget(
            TldrBody(
              tldr: 'Summary first.',
              expanded: expanded,
              additionalReport: additionalReport,
              onToggle: () {},
              disclosureKey: const ValueKey('disclosure'),
              expandedDetail: const Text('Health reasoning'),
              trailing: const Text('Blocked chip'),
            ),
          );

      testWidgets('earns a Read more on its own and stays hidden while '
          'collapsed', (tester) async {
        await tester.pumpWidget(body(expanded: false));

        expect(find.text('Read more'), findsOneWidget);
        expect(find.text('Health reasoning'), findsNothing);
        expect(find.text('Blocked chip'), findsOneWidget);
      });

      testWidgets('expanded without a report, it follows the summary and '
          'draws no empty report body', (tester) async {
        await tester.pumpWidget(body(expanded: true));

        expect(find.text('Show less'), findsOneWidget);
        // The summary is the only Markdown on the card.
        expect(find.byType(AgentMarkdownView), findsOneWidget);
        final summary = tester.getRect(find.text('Summary first.'));
        final detail = tester.getRect(find.text('Health reasoning'));
        final trailing = tester.getRect(find.text('Blocked chip'));
        expect(detail.top, greaterThan(summary.bottom));
        expect(trailing.top, greaterThanOrEqualTo(detail.bottom));
      });

      testWidgets('expanded with a report, it sits after the report', (
        tester,
      ) async {
        await tester.pumpWidget(
          body(expanded: true, additionalReport: 'Full report details.'),
        );

        final report = tester.getRect(find.text('Full report details.'));
        final detail = tester.getRect(find.text('Health reasoning'));
        expect(detail.top, greaterThan(report.bottom));
      });
    });

    testWidgets('uses editor-aligned bodySmall for all report prose', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidget(const _DisclosureHarness()),
      );

      final context = tester.element(find.byType(TldrBody));
      final styles = context.designTokens.typography.styles.body;
      final collapsedView = tester.widget<AgentMarkdownView>(
        find.byType(AgentMarkdownView),
      );

      expect(collapsedView.style?.fontSize, styles.bodySmall.fontSize);
      expect(collapsedView.style?.fontSize, isNot(styles.bodyMedium.fontSize));

      await tester.tap(find.text('Read more'));
      await tester.pump();

      final expandedViews = tester
          .widgetList<AgentMarkdownView>(find.byType(AgentMarkdownView))
          .toList();
      expect(expandedViews, hasLength(2));
      for (final view in expandedViews) {
        expect(view.style?.fontSize, styles.bodySmall.fontSize);
        expect(view.style?.fontWeight, styles.bodySmall.fontWeight);
        expect(view.style?.fontFamily, styles.bodySmall.fontFamily);
      }
    });

    testWidgets('disclosure has a compact step8 target and reports expansion', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        makeTestableWidget(const _DisclosureHarness()),
      );

      final disclosure = find.byKey(
        const ValueKey('taskAgentReportDisclosure'),
      );
      final context = tester.element(find.byType(TldrBody));
      expect(
        tester.getSize(disclosure).height,
        greaterThanOrEqualTo(context.designTokens.spacing.step8),
      );
      expect(
        tester.getSemantics(disclosure),
        matchesSemantics(
          label: 'Read more',
          isButton: true,
          isFocusable: true,
          hasExpandedState: true,
          hasFocusAction: true,
          hasTapAction: true,
        ),
      );

      await tester.tap(disclosure);
      await tester.pump();

      expect(
        tester.getSemantics(disclosure),
        matchesSemantics(
          label: 'Show less',
          isButton: true,
          isFocusable: true,
          hasExpandedState: true,
          isExpanded: true,
          hasFocusAction: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('places disclosure below its summary and expands in place', (
      tester,
    ) async {
      await tester.pumpWidget(
        makeTestableWidget(const _DisclosureHarness()),
      );

      final summaryBottom = tester
          .getBottomLeft(find.text('Summary first.'))
          .dy;
      final disclosureTop = tester.getTopLeft(find.text('Read more')).dy;
      expect(disclosureTop, greaterThan(summaryBottom));
      expect(find.text('Full report details.'), findsNothing);

      await tester.tap(find.text('Read more'));
      await tester.pump();

      expect(find.text('Full report details.'), findsOneWidget);
      expect(find.text('Show less'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Show less')).dy,
        greaterThan(
          tester.getBottomLeft(find.text('Full report details.')).dy,
        ),
      );
    });

    testWidgets('the disclosure carries the host-supplied key, so a failure '
        'names the surface it happened on', (tester) async {
      await tester.pumpWidget(
        makeTestableWidget(
          const _DisclosureHarness(
            disclosureKey: ValueKey('relationship-briefing-expand'),
          ),
        ),
      );

      expect(
        find.byKey(const ValueKey('relationship-briefing-expand')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('taskAgentReportDisclosure')),
        findsNothing,
      );
    });

    testWidgets('the internals action stands in both disclosure states', (
      tester,
    ) async {
      var internalsTaps = 0;
      await tester.pumpWidget(
        makeTestableWidget(
          _DisclosureHarness(onOpenInternals: () => internalsTaps++),
        ),
      );

      // Collapsed: the link is already there, beside Read more.
      await tester.tap(find.text('Agent details'));
      await tester.pump();
      expect(internalsTaps, 1);

      await tester.tap(find.text('Read more'));
      await tester.pump();
      await tester.tap(find.text('Agent details'));

      expect(internalsTaps, 2);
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
      await tester.tap(find.byKey(const ValueKey('taskAgentReadAloud')));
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
      await tester.tap(find.byKey(const ValueKey('taskAgentReadAloud')));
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
      await tester.tap(find.byKey(const ValueKey('taskAgentReadAloud')));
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
      await tester.tap(find.byKey(const ValueKey('taskAgentReadAloud')));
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
          of: find.byKey(const ValueKey('taskAgentReadAloud')),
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
      await tester.tap(find.byKey(const ValueKey('taskAgentReadAloud')));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(engine.calls, isEmpty);
      expect(find.text('Error'), findsOneWidget);
    });
  });
}
