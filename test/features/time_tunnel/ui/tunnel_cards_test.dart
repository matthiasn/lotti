import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_projection.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_cards.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/test_app.dart';
import '../test_utils.dart';

const _pink = Color(0xFFF27DB5);
const _stage = Size(390, 780);

TunnelPlacedMoment _placed({
  String cue = 'Eleven seals before breakfast.',
  bool isSummary = false,
  TunnelMark mark = TunnelMark.none,
}) => TunnelPlacedMoment(
  moment: TunnelMoment(
    id: 'seals',
    at: DateTime(2026, 11, 5),
    title: 'The far shelf at sunrise',
    cue: cue,
    weight: 0.8,
    isSummary: isSummary,
    mark: mark,
  ),
  tau: 6,
  anchor: Offset.zero,
  color: _pink,
);

final Finder _dot = find.byWidgetPredicate(
  (widget) =>
      widget is Container &&
      widget.decoration is BoxDecoration &&
      (widget.decoration! as BoxDecoration).shape == BoxShape.circle,
);

void main() {
  group('TunnelCard', () {
    Future<void> pump(
      WidgetTester tester,
      TunnelPlacedMoment placed, {
      VoidCallback? onTap,
      bool chosen = false,
    }) => tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: Center(
            child: TunnelCard(
              placed: placed,
              order: 0,
              chosen: chosen,
              whenLine: 'Nov 5',
              onTap: onTap ?? () {},
            ),
          ),
        ),
      ),
    );

    testWidgets('shows the date, the title and one cue line', (tester) async {
      await pump(tester, _placed());
      expect(find.text('Nov 5'), findsOneWidget);
      expect(find.text('The far shelf at sunrise'), findsOneWidget);
      final cue = tester.widget<Text>(
        find.text('Eleven seals before breakfast.'),
      );
      expect(cue.style!.fontStyle, FontStyle.italic);
      expect(tester.getSize(find.byType(TunnelCard)).width, tunnelCardWidth);
      // Light paper, edged on the left in the colour of its current.
      final card = tester.getRect(find.byType(TunnelCard));
      final paper = tester.getRect(
        find
            .descendant(
              of: find.byType(TunnelCard),
              matching: find.byWidgetPredicate(
                (w) =>
                    w is Container &&
                    (w.decoration as BoxDecoration?)?.color ==
                        dsTokensLight.colors.background.level01,
              ),
            )
            .first,
      );
      expect(paper.left - card.left, dsTokensLight.spacing.step2);
      expect(paper.top, card.top);
      expect(_dot, findsNothing);
    });

    testWidgets('a summary is wider, with its band across the top', (
      tester,
    ) async {
      await pump(tester, _placed(isSummary: true));
      final card = tester.getRect(find.byType(TunnelCard));
      expect(card.width, tunnelSummaryCardWidth);
      final title = tester.widget<Text>(find.text('The far shelf at sunrise'));
      expect(
        title.style!.fontSize,
        dsTokensLight.typography.styles.subtitle.subtitle1.fontSize,
      );
      final paper = tester.getRect(
        find
            .descendant(
              of: find.byType(TunnelCard),
              matching: find.byWidgetPredicate(
                (w) =>
                    w is Container &&
                    (w.decoration as BoxDecoration?)?.color ==
                        dsTokensLight.colors.background.level01,
              ),
            )
            .first,
      );
      expect(paper.left, card.left);
      expect(paper.top - card.top, 6);
    });

    testWidgets('leaves the cue line out when there is none', (tester) async {
      await pump(tester, _placed(cue: ''));
      expect(
        find.descendant(
          of: find.byType(TunnelCard),
          matching: find.byType(Text),
        ),
        findsNWidgets(2),
      );
    });

    testWidgets('carries a dot once it is marked as one that mattered', (
      tester,
    ) async {
      await pump(tester, _placed(mark: TunnelMark.mattered));
      expect(_dot, findsOneWidget);
      await pump(tester, _placed(mark: TunnelMark.shrink));
      expect(_dot, findsNothing);
    });

    testWidgets('wears a ring while the keyboard has picked it', (
      tester,
    ) async {
      Container card() => tester.widget<Container>(
        find
            .descendant(
              of: find.byType(TunnelCard),
              matching: find.byType(Container),
            )
            .first,
      );
      await pump(tester, _placed());
      expect(card().foregroundDecoration, isNull);
      expect(
        tester.getSemantics(find.byType(TunnelCard)),
        isNot(isSemantics(isSelected: true)),
      );
      final size = tester.getSize(find.byType(TunnelCard));

      await pump(tester, _placed(), chosen: true);
      final ring = card().foregroundDecoration! as BoxDecoration;
      expect(
        (ring.border! as Border).top.color,
        dsTokensLight.colors.interactive.enabled,
      );
      expect(
        tester.getSemantics(find.byType(TunnelCard)),
        isSemantics(isSelected: true, isButton: true),
      );
      // Drawn over the card: the ring moves nothing.
      expect(tester.getSize(find.byType(TunnelCard)), size);
    });

    testWidgets('is one button, labelled with its title and date', (
      tester,
    ) async {
      var taps = 0;
      await pump(tester, _placed(), onTap: () => taps++);

      final node = tester.getSemantics(find.byType(TunnelCard));
      expect(node.label, 'The far shelf at sunrise, Nov 5');
      final data = node.getSemanticsData();
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.hasAction(SemanticsAction.tap), isTrue);

      await tester.tap(find.text('The far shelf at sunrise'));
      expect(taps, 1);
      tester.semantics.tap(
        find.semantics.byLabel('The far shelf at sunrise, Nov 5'),
      );
      expect(taps, 2);
    });
  });

  group('TunnelCardLayer', () {
    late TunnelScene scene;
    late TunnelMotionController motion;
    late List<TunnelPlacedMoment> opened;

    Future<void> pump(WidgetTester tester) async {
      tester.view
        ..physicalSize = _stage
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      scene = TunnelScene(
        penguinTunnelYear(),
        freeMomentColor: const Color(0xFFFFFFFF),
      );
      motion = TunnelMotionController(vsync: tester)
        ..setWeeks(scene.year.weeks);
      addTearDown(motion.dispose);
      opened = [];
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: TunnelCardLayer(
              scene: scene,
              motion: motion,
              whenLineFor: (moment) => 'on ${moment.id}',
              onOpen: opened.add,
            ),
          ),
        ),
      );
    }

    TunnelPlacedMoment placed(String id) =>
        scene.moments.singleWhere((p) => p.moment.id == id);

    testWidgets('draws each card in view where its moment floats', (
      tester,
    ) async {
      await pump(tester);
      expect(find.byType(TunnelCard), findsNWidgets(scene.moments.length));
      expect(find.text('on market'), findsOneWidget);

      final placement = tunnelCardPlacement(
        placed('market'),
        TunnelProjection(size: _stage, cameraZ: motion.cameraZ),
        motion.depths,
      )!;
      final card = find.byKey(const ValueKey('market'));
      final centre = tester.getCenter(card);
      expect(centre.dx, closeTo(placement.centre.dx, 0.01));
      expect(centre.dy, closeTo(placement.centre.dy, 0.01));
      // Drawn smaller than its design size while it is still ahead.
      expect(placement.scale, lessThan(1));
      expect(
        tester.getRect(card).width,
        closeTo(tunnelCardWidth * placement.scale, 0.01),
      );
    });

    testWidgets('only a card in view takes a tap', (tester) async {
      await pump(tester);
      final market = find.text('Winter market with Pebble');
      final wedding = find.text('Pebble’s wedding');
      expect(market.hitTestable(), findsOneWidget);
      // Three months back: still a point of light in the painter.
      expect(wedding, findsOneWidget);
      expect(wedding.hitTestable(), findsNothing);

      await tester.tap(market);
      expect(opened.single.moment.id, 'market');
    });

    testWidgets('travelling brings cards into view and takes them away', (
      tester,
    ) async {
      await pump(tester);
      final wedding = placed('wedding');
      motion.travel(motion.depths.zOf(wedding.tau));
      await tester.pump();

      final title = find.text('Pebble’s wedding');
      expect(title.hitTestable(), findsOneWidget);
      expect(
        find.text('Winter market with Pebble').hitTestable(),
        findsNothing,
      );
      // In focus the card is at its design size.
      expect(
        tester.getRect(find.byKey(const ValueKey('wedding'))).width,
        closeTo(tunnelCardWidth, 0.01),
      );
      await tester.tap(title);
      expect(opened.single.moment.id, 'wedding');
    });

    testWidgets('keeps every card of the year as a button for a screen '
        'reader, newest first', (tester) async {
      await pump(tester);
      for (final moment in scene.moments) {
        expect(
          find.semantics.byLabel(
            '${moment.moment.title}, on ${moment.moment.id}',
          ),
          findsOne,
          reason: moment.moment.id,
        );
      }
      final order = [
        for (final card in tester.widgetList<TunnelCard>(
          find.byType(TunnelCard),
        ))
          card.placed.tau,
      ];
      expect(order, [...order]..sort());
      // The reading order is pinned to the dates: on screen the cards float
      // wherever the projection puts them.
      final orders = [
        for (final moment in scene.moments)
          (tester.getSemantics(find.byKey(ValueKey(moment.moment.id))).sortKey!
                  as OrdinalSortKey)
              .order,
      ];
      expect(orders, [
        for (var i = 0; i < scene.moments.length; i++) i.toDouble(),
      ]);
    });

    testWidgets('the delegate repaints with travel and lays out per year', (
      tester,
    ) async {
      await pump(tester);
      final delegate = TunnelCardFlowDelegate(scene: scene, motion: motion);
      expect(
        delegate.getConstraintsForChild(0, const BoxConstraints()),
        BoxConstraints.tightFor(width: scene.moments.first.cardWidth),
      );
      expect(delegate.getSize(BoxConstraints.tight(_stage)), _stage);
      final same = TunnelCardFlowDelegate(scene: scene, motion: motion);
      expect(delegate.shouldRepaint(same), isFalse);
      expect(delegate.shouldRelayout(same), isFalse);

      final otherScene = TunnelScene(
        penguinTunnelYear(),
        freeMomentColor: const Color(0xFFFFFFFF),
      );
      final otherMotion = TunnelMotionController(vsync: tester);
      addTearDown(otherMotion.dispose);
      expect(
        delegate.shouldRepaint(
          TunnelCardFlowDelegate(scene: scene, motion: otherMotion),
        ),
        isTrue,
      );
      final newYear = TunnelCardFlowDelegate(scene: otherScene, motion: motion);
      expect(delegate.shouldRepaint(newYear), isTrue);
      expect(delegate.shouldRelayout(newYear), isTrue);
    });
  });
}
