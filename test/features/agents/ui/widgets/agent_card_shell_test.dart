import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/companion_stage_page.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_menu.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_shell.dart';
import 'package:lotti/features/agents/ui/widgets/agent_card_status_pill.dart';
import 'package:lotti/features/companion/ui/companion_speaker.dart';
import 'package:lotti/features/design_system/components/chips/ds_edge_pill.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/tts/model/tts_playback_state.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../widget_test_utils.dart';
import '../../../companion/companion_overrides.dart';
import '../../../tts/test_utils.dart';

final _now = DateTime(2026, 12, 24, 10);

const _playing = TtsPlaybackState(
  status: TtsPlaybackStatus.playing,
  sourceId: 'card-1',
  position: Duration(seconds: 6),
  duration: Duration(seconds: 130),
);

AgentCardFreshness _freshness({
  bool hasReport = true,
  bool isRunning = false,
  bool isStale = false,
  bool alwaysOffersUpdate = false,
  DateTime? nextWakeAt,
  VoidCallback? onUpdate,
  Future<bool> Function()? onSkip,
  VoidCallback? onWakeDue,
}) => AgentCardFreshness(
  hasReport: hasReport,
  isRunning: isRunning,
  isStale: isStale,
  alwaysOffersUpdate: alwaysOffersUpdate,
  updatedAt: _now.subtract(const Duration(minutes: 20)),
  nextWakeAt: nextWakeAt,
  onUpdate: onUpdate ?? () {},
  onSkip: onSkip,
  onWakeDue: onWakeDue,
);

void main() {
  const summary = Text('The feeder is fixed.', key: ValueKey('summary'));
  const suggestions = SizedBox(key: ValueKey('suggestions'), height: 80);
  // The icon's 44 px box.
  final menu = find.byType(AgentCardMenu);

  Future<void> pump(
    WidgetTester tester, {
    AgentCardFreshness? freshness,
    AgentCardTag? tag,
    TtsPlaybackState playback = const TtsPlaybackState(),
    String text = 'The feeder is fixed. One task is open.',
    bool companion = true,
    double width = 700,
    double textScale = 1,
    Locale? locale,
    ThemeData? theme,
    List<Widget> bands = const [],
    VoidCallback? onOpenDetails,
    bool ttsSupported = true,
  }) async {
    setTestSurfaceSize(tester, Size(width, 900));
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: SingleChildScrollView(
            child: AgentCardShell(
              name: 'AI summary',
              voice: AgentCardVoice(sourceId: 'card-1', text: text),
              summary: summary,
              freshness: freshness,
              tag: tag,
              bands: bands,
              onOpenDetails: onOpenDetails ?? () {},
            ),
          ),
        ),
        mediaQueryData: MediaQueryData(
          size: Size(width, 900),
          textScaler: TextScaler.linear(textScale),
        ),
        locale: locale,
        theme: theme,
        overrides: [
          ...companionVoiceOverrides(
            companion: companion,
            ttsSupported: ttsSupported,
          ),
          ttsPlaybackControllerProvider.overrideWith(
            () => FixedTtsPlayback(playback),
          ),
        ],
      ),
    );
    // The flags load, and then the frame that reads them.
    await tester.pump();
    await tester.pump();
  }

  /// The bordered surface inside the card's box.
  Rect surfaceOf(WidgetTester tester) => tester.getRect(
    find
        .descendant(
          of: find.byType(AgentCardShell),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is DecoratedBox &&
                switch (widget.decoration) {
                  BoxDecoration(boxShadow: [_]) => true,
                  _ => false,
                },
          ),
        )
        .first,
  );

  group('taps above the border', () {
    testWidgets('her head opens the stage', (tester) async {
      await pump(tester, freshness: _freshness());
      final bust = tester.getRect(find.byType(CompanionSpeaker));
      final border = surfaceOf(tester).top;
      // Most of her is above the card, her lower edge level with the pills'.
      expect(bust.height, ControlSizes.companionEdge);
      expect(bust.bottom - border, 14);

      await tester.tapAt(Offset(bust.center.dx, bust.top + 4));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(CompanionStagePage), findsOneWidget);
      expect(
        tester
            .widget<CompanionStagePage>(find.byType(CompanionStagePage))
            .sourceId,
        'card-1',
      );
    });

    for (final companion in [true, false]) {
      testWidgets('the upper half of a pill answers, with the companion '
          '${companion ? 'on' : 'off'}', (tester) async {
        var updates = 0;
        await pump(
          tester,
          companion: companion,
          freshness: _freshness(isStale: true, onUpdate: () => updates++),
        );
        final pill = tester.getRect(find.byType(AgentCardStatusPill));
        final border = surfaceOf(tester).top;
        expect(pill.center.dy, border);
        expect(pill.height, TapTargets.compact);

        await tester.tapAt(Offset(pill.center.dx, pill.top + 2));
        await tester.tapAt(Offset(pill.center.dx, pill.bottom - 2));
        expect(updates, 2);
      });
    }
  });

  group('the freshness pill', () {
    testWidgets('is absent while the summary is current', (tester) async {
      await pump(tester, freshness: _freshness());
      expect(find.byType(AgentCardStatusPill), findsNothing);
    });

    testWidgets('stays as a plain Update where a card cannot tell', (
      tester,
    ) async {
      await pump(tester, freshness: _freshness(alwaysOffersUpdate: true));
      expect(find.text('Update'), findsOneWidget);
      expect(find.textContaining('Out of date'), findsNothing);
    });

    testWidgets('is a plain Update before the first summary', (tester) async {
      await pump(
        tester,
        text: '',
        freshness: _freshness(hasReport: false, isStale: true),
      );
      expect(find.text('Update'), findsOneWidget);
      expect(find.byKey(const ValueKey('agent-card-listen')), findsNothing);
    });

    testWidgets('says Thinking… while the agent writes, and the summary '
        'stays', (tester) async {
      await pump(
        tester,
        freshness: _freshness(isStale: true, isRunning: true),
      );
      expect(find.text('Thinking…'), findsOneWidget);
      expect(find.byKey(const ValueKey('summary')), findsOneWidget);
    });

    testWidgets('a scheduled update already reads as out of date, until it '
        'is due', (tester) async {
      var now = _now;
      var due = 0;
      await withClock(Clock(() => now), () async {
        await pump(
          tester,
          freshness: _freshness(
            nextWakeAt: _now.add(const Duration(seconds: 90)),
            onWakeDue: () => due++,
          ),
        );
        expect(find.byType(AgentCardStatusPill), findsOneWidget);

        now = _now.add(const Duration(seconds: 91));
        await tester.pump(const Duration(seconds: 91));
        expect(due, 1);
        expect(find.byType(AgentCardStatusPill), findsNothing);
      });
    });
  });

  group('skip next update', () {
    late Completer<bool> skipped;
    final wake = _now.add(const Duration(minutes: 2));

    Future<void> openMenu(WidgetTester tester) async {
      await tester.tap(menu);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    Future<void> closeMenu(WidgetTester tester) async {
      await tester.tapAt(const Offset(5, 890));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    final row = find.byKey(const ValueKey('agent-card-menu-skip'));

    Future<void> tapSkip(WidgetTester tester) async {
      skipped = Completer<bool>();
      await pump(
        tester,
        freshness: _freshness(nextWakeAt: wake, onSkip: () => skipped.future),
      );
      await openMenu(tester);
      expect(find.textContaining('2:00'), findsOneWidget);
      await tester.tap(row);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets('withdraws the row at once and keeps the summary out of '
        'date', (tester) async {
      await withClock(Clock.fixed(_now), () async {
        await tapSkip(tester);
        expect(find.byType(AgentCardStatusPill), findsOneWidget);
        await openMenu(tester);
        expect(row, findsNothing);
        expect(
          find.byKey(const ValueKey('agent-card-menu-update')),
          findsOneWidget,
        );
        await closeMenu(tester);
        skipped.complete(true);
        await tester.pump();
        expect(find.byType(AgentCardStatusPill), findsOneWidget);
      });
    });

    testWidgets('the summary stays out of date once the skipped run would '
        'have come', (tester) async {
      var now = _now;
      await withClock(Clock(() => now), () async {
        await tapSkip(tester);
        skipped.complete(true);
        now = wake.add(const Duration(seconds: 1));
        await tester.pump(const Duration(minutes: 2, seconds: 1));
        expect(find.textContaining('Out of date'), findsOneWidget);
      });
    });

    testWidgets('a refused skip gives the row back', (tester) async {
      await withClock(Clock.fixed(_now), () async {
        await tapSkip(tester);
        skipped.complete(false);
        await tester.pump();
        await openMenu(tester);
        expect(row, findsOneWidget);
      });
    });

    testWidgets('a skip that threw gives the row back and is reported', (
      tester,
    ) async {
      await withClock(Clock.fixed(_now), () async {
        await tapSkip(tester);
        skipped.completeError(StateError('database closed'));
        await tester.pump();
        expect(tester.takeException(), isStateError);
        await openMenu(tester);
        expect(row, findsOneWidget);
      });
    });

    testWidgets('a new deadline can be skipped again, whatever the skip '
        'before it answers', (tester) async {
      await withClock(Clock.fixed(_now), () async {
        await tapSkip(tester);
        await pump(
          tester,
          freshness: _freshness(
            nextWakeAt: wake.add(const Duration(minutes: 3)),
            onSkip: () async => true,
          ),
        );
        skipped.complete(false);
        await tester.pump();
        await openMenu(tester);
        expect(
          find.descendant(of: row, matching: find.text('in 5:00')),
          findsOneWidget,
        );
      });
    });

    testWidgets('a skip that answers after the card is gone is ignored', (
      tester,
    ) async {
      await withClock(Clock.fixed(_now), () async {
        await tapSkip(tester);
        await tester.pumpWidget(const SizedBox.shrink());
        skipped.complete(false);
        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    });
  });

  group('the bands under the summary', () {
    testWidgets('neither they nor the summary move between states', (
      tester,
    ) async {
      Future<(double, double)> tops(
        AgentCardFreshness freshness, {
        TtsPlaybackState playback = const TtsPlaybackState(),
        List<Widget> more = const [],
      }) async {
        await tester.pumpWidget(const SizedBox.shrink());
        await pump(
          tester,
          freshness: freshness,
          playback: playback,
          bands: [suggestions, ...more],
        );
        return (
          tester.getTopLeft(find.byKey(const ValueKey('summary'))).dy,
          tester.getTopLeft(find.byKey(const ValueKey('suggestions'))).dy,
        );
      }

      final current = await tops(_freshness());
      expect(await tops(_freshness(isStale: true)), current);
      expect(await tops(_freshness(isRunning: true)), current);
      expect(await tops(_freshness(), playback: _playing), current);
      expect(
        await tops(_freshness(), more: const [SizedBox(height: 200)]),
        current,
      );
    });

    testWidgets('a new summary and state keep a band mounted', (tester) async {
      await pump(
        tester,
        freshness: _freshness(isRunning: true),
        bands: const [suggestions],
      );
      final before = tester.element(find.byKey(const ValueKey('suggestions')));
      await pump(
        tester,
        freshness: _freshness(),
        text: 'A new summary.',
        bands: const [suggestions],
      );
      expect(
        tester.element(find.byKey(const ValueKey('suggestions'))),
        same(before),
      );
    });
  });

  group('who stands on the edge', () {
    testWidgets('switched off, a sparkle takes her place', (tester) async {
      await pump(tester, companion: false, freshness: _freshness());
      expect(find.byType(CompanionSpeaker), findsNothing);
      expect(find.byIcon(LottiIcons.aiSpark), findsOneWidget);
    });

    testWidgets('a device without a voice shows her but no Listen pill', (
      tester,
    ) async {
      await pump(tester, freshness: _freshness(), ttsSupported: false);
      expect(find.byType(CompanionSpeaker), findsOneWidget);
      expect(find.byKey(const ValueKey('agent-card-listen')), findsNothing);
    });
  });

  group('room for the pills', () {
    const goalTag = AgentCardTag(
      icon: LottiIcons.schedule,
      color: Colors.orange,
      label: 'Needs attention',
    );
    for (final locale in const [Locale('de'), Locale('ro')]) {
      for (final scale in [1.0, 1.3, 2.0]) {
        for (final playback in [const TtsPlaybackState(), _playing]) {
          testWidgets(
            '320 px, ${locale.languageCode}, text at $scale, '
            '${playback == _playing ? 'playing' : 'idle'}: nothing overflows',
            (tester) async {
              await pump(
                tester,
                width: 320,
                locale: locale,
                textScale: scale,
                playback: playback,
                tag: goalTag,
                freshness: _freshness(isStale: true),
                bands: const [suggestions],
              );
              // Any overflow would have failed the pump. All of the pills
              // stay inside the card as well.
              expect(tester.takeException(), isNull);
              for (final pill in find.byType(DsEdgePill).evaluate()) {
                final rect = tester.getRect(find.byWidget(pill.widget));
                expect(rect.left, greaterThanOrEqualTo(0));
                expect(rect.right, lessThanOrEqualTo(320));
              }
            },
          );
        }
      }
    }

    testWidgets('large text moves the pills inside the card', (tester) async {
      await pump(
        tester,
        textScale: 2,
        freshness: _freshness(isStale: true),
      );
      final surface = surfaceOf(tester);
      for (final pill in find.byType(DsEdgePill).evaluate()) {
        final rect = tester.getRect(find.byWidget(pill.widget));
        expect(rect.top, greaterThanOrEqualTo(surface.top));
        expect(rect.bottom, lessThanOrEqualTo(surface.bottom));
      }
      expect(find.byType(DsEdgePill), findsNWidgets(2));
    });

    testWidgets('the menu keeps its full target inside a one-line card, in '
        'text set smaller too', (
      tester,
    ) async {
      var opened = 0;
      await withClock(Clock.fixed(_now), () async {
        await pump(
          tester,
          textScale: 0.8,
          freshness: _freshness(),
          onOpenDetails: () => opened++,
        );
        final target = tester.getRect(menu);
        final card = tester.getRect(find.byType(AgentCardShell));
        expect(target.size, const Size.square(TapTargets.compact));
        expect(target.bottom, lessThanOrEqualTo(card.bottom));

        await tester.tapAt(target.bottomCenter - const Offset(0, 2));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Summary updated 20 min ago'), findsOneWidget);
        await tester.tap(find.text('Agent details'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      });
      expect(opened, 1);
    });
  });

  testWidgets('a screen reader hears the name, the summary, the bands, then '
      'the edge and the menu', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(
      tester,
      freshness: _freshness(isStale: true),
      bands: [
        Semantics(
          label: 'Proposed changes',
          child: const SizedBox(height: 40, width: 100),
        ),
      ],
    );
    final order = [
      for (final node in tester.semantics.simulatedAccessibilityTraversal(
        startNode: find.semantics.byLabel('AI summary'),
        endNode: find.semantics.byLabel('View companion full screen'),
      ))
        node.label,
    ];
    expect(order, [
      'AI summary',
      'The feeder is fixed.',
      'Proposed changes',
      'Listen · about 1 min',
      'Out of date. Update now',
      'More actions',
      'View companion full screen',
    ]);
    // Falling behind is news.
    expect(
      tester
          .getSemantics(find.byType(AgentCardStatusPill))
          .flagsCollection
          .isLiveRegion,
      isTrue,
    );
    semantics.dispose();
  });

  for (final (name, theme) in [
    ('dark', DesignSystemTheme.dark()),
    ('light', DesignSystemTheme.light()),
  ]) {
    testWidgets('$name: border and pill text stand out', (tester) async {
      await pump(tester, theme: theme, freshness: _freshness(isStale: true));
      final context = tester.element(find.byType(AgentCardStatusPill));
      final colors = context.designTokens.colors;
      double contrast(Color a, Color b) {
        final x = a.computeLuminance() + 0.05;
        final y = b.computeLuminance() + 0.05;
        return x > y ? x / y : y / x;
      }

      final surface = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(AgentCardStatusPill),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => (box.decoration as BoxDecoration).color!)
          .first;
      // WCAG: 3:1 for the outline of a control, 4.5:1 for its words.
      expect(
        contrast(colors.aiCard.edge, colors.background.level01),
        greaterThan(4.5),
      );
      expect(contrast(colors.aiCard.edge, surface), greaterThan(3));
      expect(
        contrast(colors.interactive.enabled, surface),
        greaterThan(4.5),
      );
      expect(
        contrast(
          Color.alphaBlend(colors.aiCard.bodyText, surface),
          surface,
        ),
        greaterThan(4.5),
      );
    });
  }
}
