import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_projection.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_track.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_year_builder.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_years.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_cards.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_photo.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/test_app.dart';
import '../test_utils.dart';

const _pink = Color(0xFFF27DB5);
const _stage = Size(390, 780);

TunnelPlacedMoment _placed({
  String cue = 'Eleven seals before breakfast.',
  bool isSummary = false,
  TunnelMark mark = TunnelMark.none,
  String title = 'The far shelf at sunrise',
  String? photoPath,
  bool isCrowded = false,
  TunnelCheckIn? checkIn,
  bool isPerson = false,
}) => TunnelPlacedMoment(
  moment: TunnelMoment(
    id: 'seals',
    at: DateTime(2026, 11, 5),
    title: title,
    cue: cue,
    photoPath: photoPath,
    weight: 0.8,
    isSummary: isSummary || isPerson,
    summaryKind: isPerson ? TunnelCurrentKind.person : null,
    mark: mark,
    checkIn: checkIn,
  ),
  tau: 6,
  anchor: Offset.zero,
  color: _pink,
  isCrowded: isCrowded,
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
      VoidCallback? onQuiet,
      Animation<double> words = kAlwaysCompleteAnimation,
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
              onQuiet: onQuiet ?? () {},
              words: words,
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
      expect(cue.style!.color, dsTokensDark.colors.text.mediumEmphasis);
      expect(
        tester.getSize(find.byType(TunnelCard)).width,
        tunnelCardSize.width,
      );
      // Dark glass, edged in the colour of its current.
      final card = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(TunnelCard),
              matching: find.byType(Container),
            )
            .first,
      );
      final glass = (card.decoration! as BoxDecoration).color!;
      expect(glass.computeLuminance(), lessThan(0.1));
      final edge = card.foregroundDecoration! as BoxDecoration;
      expect((edge.border! as Border).top.color, _pink.withValues(alpha: 0.55));
      expect(find.byType(TunnelPhoto), findsNothing);
      expect(_dot, findsNothing);
    });

    testWidgets('a summary is wider and its title larger', (tester) async {
      await pump(tester, _placed(isSummary: true));
      expect(
        tester.getSize(find.byType(TunnelCard)).width,
        tunnelSummaryCardSize.width,
      );
      final title = tester.widget<Text>(find.text('The far shelf at sunrise'));
      expect(
        title.style!.fontSize,
        dsTokensDark.typography.styles.subtitle.subtitle1.fontSize,
      );
    });

    testWidgets('an event with a cover is its photo and its date', (
      tester,
    ) async {
      await pump(tester, _placed(photoPath: '/nowhere/seals.jpg'));
      final card = tester.getRect(find.byType(TunnelCard));
      expect(card.size, tunnelPhotoCardSize);
      final photo = find.byType(TunnelPhoto);
      expect(tester.widget<TunnelPhoto>(photo).path, '/nowhere/seals.jpg');
      expect(tester.getSize(photo), tunnelPhotoCardSize);
      final date = tester.getRect(find.text('Nov 5'));
      expect(date.top, greaterThan(card.top + card.height * 0.4));
      expect(date.bottom, lessThan(card.bottom));
      // The rest follows on a tap, and a screen reader has the title.
      expect(find.text('The far shelf at sunrise'), findsNothing);
      expect(
        tester.getSemantics(find.byType(TunnelCard)).label,
        startsWith('The far shelf at sunrise'),
      );
    });

    testWidgets('faces stay within the room the layout keeps for them', (
      tester,
    ) async {
      const long =
          'A very long line that certainly runs on past the second '
          'line of any card it is put on, and then some more';
      for (final summary in [false, true]) {
        final placed = _placed(cue: long, title: long, isSummary: summary);
        await pump(tester, placed);
        expect(
          tester.getSize(find.byType(TunnelCard)).height,
          lessThanOrEqualTo(placed.cardSize.height),
          reason: 'summary: $summary',
        );
      }
    });

    testWidgets('the words fit on the photo at the largest text size', (
      tester,
    ) async {
      // Regression: they ran out of the card at the bottom.
      final long = 'word ' * 40;
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: Center(
              child: Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: const TextScaler.linear(3)),
                  child: TunnelCard(
                    placed: _placed(
                      cue: long,
                      title: long,
                      photoPath: '/nowhere/seals.jpg',
                    ),
                    order: 0,
                    whenLine: 'Nov 5',
                    onTap: () {},
                    onQuiet: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final card = tester.getRect(find.byType(TunnelCard));
      for (final text in tester.widgetList<Text>(find.byType(Text))) {
        final words = tester.getRect(find.byWidget(text));
        expect(card.contains(words.topLeft), isTrue, reason: text.data);
        expect(card.contains(words.bottomRight), isTrue, reason: text.data);
      }
    });

    testWidgets('a check-in is the words themselves: a best moment in italics '
        'and quotation marks, a summary plain, neither with an edge', (
      tester,
    ) async {
      const text = 'Nobody wanted to leave the hall.';
      Border border(WidgetTester tester) => tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(TunnelCard),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .map((decoration) => decoration.border)
          .whereType<Border>()
          .first;

      await pump(tester, _placed(title: text));
      expect(border(tester).top.color.a, closeTo(0.55, 0.01));

      TunnelCheckIn said({String? quote}) => TunnelCheckIn(
        kind: TunnelCheckInKind.goal,
        name: 'Ice journal',
        path: '/goals/details/coach/entries/said',
        summary: text,
        recording: penguinRecording(
          'said',
          DateTime(2026, 11, 5),
          text,
          quote: quote,
        ),
      );
      await pump(
        tester,
        _placed(
          title: text,
          checkIn: said(quote: text),
        ),
      );
      expect(find.text('Nov 5'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('“$text”')).style!.fontStyle,
        FontStyle.italic,
      );
      expect(border(tester).top.color.a, 0);

      await pump(tester, _placed(title: text, checkIn: said()));
      expect(
        tester.widget<Text>(find.text(text)).style!.fontStyle,
        isNot(FontStyle.italic),
      );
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
      await pump(tester, _placed());
      expect(_dot, findsNothing);
    });

    testWidgets('kept quiet it shows and says no more than that it is there', (
      tester,
    ) async {
      var taps = 0;
      await pump(
        tester,
        _placed(mark: TunnelMark.quiet, photoPath: '/nowhere/seals.jpg'),
        onTap: () => taps++,
      );
      expect(find.byType(Text), findsNothing);
      expect(find.byType(TunnelPhoto), findsNothing);
      expect(find.semantics.byLabel('Quiet memory, Nov 5'), findsOne);
      expect(
        find.semantics.byLabel(RegExp('The far shelf')),
        findsNothing,
      );
      await tester.tap(find.byType(TunnelCard));
      expect(taps, 1);
    });

    testWidgets('without room for a card it is a point that says its name', (
      tester,
    ) async {
      var taps = 0;
      await pump(tester, _placed(isCrowded: true), onTap: () => taps++);
      expect(find.byType(Text), findsNothing);
      expect(
        find.semantics.byLabel('The far shelf at sunrise, Nov 5'),
        findsOne,
      );
      await tester.tap(find.byType(TunnelCard));
      expect(taps, 1);
    });

    testWidgets('what cannot be marked does not offer to be kept quiet', (
      tester,
    ) async {
      await pump(tester, _placed(isPerson: true));
      expect(
        tester
            .getSemantics(find.byType(TunnelCard))
            .getSemanticsData()
            .hasAction(SemanticsAction.customAction),
        isFalse,
      );
    });

    testWidgets('a long press and a screen reader can keep it quiet', (
      tester,
    ) async {
      var quiets = 0;
      await pump(tester, _placed(), onQuiet: () => quiets++);
      await tester.longPress(find.byType(TunnelCard));
      expect(quiets, 1);
      tester.semantics.customAction(
        find.semantics.byLabel('The far shelf at sunrise, Nov 5'),
        const CustomSemanticsAction(label: 'Keep this quiet'),
      );
      expect(quiets, 2);
    });

    testWidgets('a photo stands alone while its words are away', (
      tester,
    ) async {
      double shown() => tester
          .widget<FadeTransition>(
            find
                .ancestor(
                  of: find.text('Nov 5'),
                  matching: find.byType(FadeTransition),
                )
                .first,
          )
          .opacity
          .value;
      final photo = _placed(photoPath: '/nowhere/seals.jpg');
      await pump(tester, photo, words: const AlwaysStoppedAnimation(0));
      expect(shown(), 0);
      expect(find.byType(TunnelPhoto), findsOneWidget);
      await pump(tester, photo);
      expect(shown(), 1);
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
      final plain = card().foregroundDecoration! as BoxDecoration;
      expect(
        (plain.border! as Border).top.color,
        isNot(dsTokensDark.colors.interactive.enabled),
      );
      expect(
        tester.getSemantics(find.byType(TunnelCard)),
        isNot(isSemantics(isSelected: true)),
      );
      final size = tester.getSize(find.byType(TunnelCard));

      await pump(tester, _placed(), chosen: true);
      final ring = card().foregroundDecoration! as BoxDecoration;
      expect(
        (ring.border! as Border).top.color,
        dsTokensDark.colors.interactive.enabled,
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

    Future<void> pump(WidgetTester tester, {TunnelYear? year}) async {
      tester.view
        ..physicalSize = _stage
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      scene = TunnelScene(
        year ?? penguinTunnelYear(),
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
              onQuiet: (_) {},
            ),
          ),
        ),
      );
    }

    TunnelPlacedMoment placed(String id) =>
        scene.moments.singleWhere((p) => p.moment.id == id);

    testWidgets('of many memories of one moment each can be tapped', (
      tester,
    ) async {
      // Regression: the points without a card shared six places, so only the
      // one on top could be opened.
      await pump(
        tester,
        year: TunnelYear(
          now: DateTime(2026, 12, 22),
          weeks: List.filled(
            52,
            const TunnelWeek(
              weight: 1,
              unmarkedWeight: 1,
              goalLevel: 0.5,
              goalValue: null,
            ),
          ),
          currents: const [
            TunnelCurrent(
              id: 'trip',
              name: 'Ice shelf expedition',
              kind: TunnelCurrentKind.trip,
              color: _pink,
              home: Offset(-60, 40),
            ),
          ],
          moments: [
            for (var i = 0; i < 30; i++)
              TunnelMoment(
                id: 'm$i',
                at: DateTime(2026, 10, 20, 12),
                title: 'm$i',
                cue: '',
                weight: 0.5,
                currentId: 'trip',
                photoPath: '/nowhere/$i.jpg',
              ),
          ],
        ),
      );
      final z = scene.moments.first.depthIn(motion.depths);
      final points = scene.moments.where((p) => p.isPoint).toList();
      expect(points.length, greaterThan(20));
      motion
        ..travel(z - 0.2)
        ..stop();
      await tester.pump();
      final layout = tunnelLayout(
        scene.moments,
        TunnelProjection(size: _stage, cameraZ: motion.cameraZ),
        motion.depths,
      );
      for (final point in points) {
        await tester.tapAt(layout[point.moment.id]!.centre);
      }
      expect(
        opened.map((p) => p.moment.id).toSet(),
        points.map((p) => p.moment.id).toSet(),
      );
    });

    testWidgets('draws each card in view where its moment floats', (
      tester,
    ) async {
      await pump(tester);
      expect(find.byType(TunnelCard), findsNWidgets(scene.moments.length));
      expect(find.text('on market'), findsOneWidget);

      final placement = tunnelLayout(
        scene.moments,
        TunnelProjection(size: _stage, cameraZ: motion.cameraZ),
        motion.depths,
      )['market']!;
      final card = find.byKey(const ValueKey('market'));
      final centre = tester.getCenter(card);
      expect(centre.dx, closeTo(placement.centre.dx, 0.01));
      expect(centre.dy, closeTo(placement.centre.dy, 0.01));
      // Drawn smaller than its design size while it is still ahead.
      expect(placement.scale, lessThan(1));
      expect(
        tester.getRect(card).width,
        closeTo(tunnelCardSize.width * placement.scale, 0.01),
      );
    });

    testWidgets('has the cards of the years in sight, and no others', (
      tester,
    ) async {
      final scene = TunnelScene(
        buildTunnelYears([
          for (var back = 0; back < 3; back++)
            () {
              final now = penguinTunnelNow.subtract(Duration(days: 364 * back));
              return TunnelSources(
                now: now,
                events: [
                  for (final weeks in [2, 5, 50])
                    TunnelEventSource(
                      id: '$back-$weeks',
                      at: now.subtract(Duration(days: 7 * weeks, hours: 1)),
                      title: '$back-$weeks',
                    ),
                ],
              );
            }(),
        ], lifeWeeks: 156),
        freeMomentColor: _pink,
      );
      final motion = TunnelMotionController(vsync: tester)
        ..setWeeks(scene.year.weeks, edges: scene.yearEdges);
      addTearDown(motion.dispose);
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: TunnelCardLayer(
              scene: scene,
              motion: motion,
              whenLineFor: (moment) => '',
              onOpen: (_) {},
              onQuiet: (_) {},
            ),
          ),
        ),
      );
      List<(String, int)> here() => [
        for (final card in tester.widgetList<TunnelCard>(
          find.byType(TunnelCard),
        ))
          (card.placed.moment.id, card.order),
      ];
      const last = [('0-2', 0), ('0-5', 1), ('0-50', 2)];
      const older = [('1-2', 3), ('1-5', 4), ('1-50', 5)];
      expect(here(), last);
      // With nothing in sight for weeks, the year can still be walked.
      motion.jumpToWeek(25);
      await tester.pump();
      expect(here(), last);
      // So can the next, also where nothing of it is in sight yet.
      motion.jumpToWeek(77);
      await tester.pump();
      expect(here(), older);
      // Both are there where one goes over into the other.
      motion.jumpToWeek(49);
      await tester.pump();
      expect(here(), [...last, ...older]);
      motion.jumpToWeek(130);
      await tester.pump();
      expect(here().map((it) => it.$1), isNot(contains('0-2')));
      expect(here().map((it) => it.$1), contains('2-50'));
      motion.jumpToWeek(0);
      await tester.pump();
      expect(here(), last);
    });

    testWidgets('a photo is held only while its card is near', (tester) async {
      tester.view
        ..physicalSize = _stage
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      TunnelScene sceneOf(String path) => TunnelScene(
        buildTunnelYear(
          TunnelSources(
            now: penguinTunnelNow,
            events: [
              for (final (id, weeks) in [('new', 1), ('old', 30)])
                TunnelEventSource(
                  id: id,
                  at: penguinTunnelNow.subtract(Duration(days: 7 * weeks)),
                  title: id,
                  photoPath: '$path/$id.jpg',
                ),
            ],
          ),
        ),
        freeMomentColor: _pink,
      );
      TunnelMotionController motionFor(TunnelScene scene) {
        final motion = TunnelMotionController(vsync: tester)
          ..setWeeks(scene.year.weeks);
        addTearDown(motion.dispose);
        return motion;
      }

      Future<void> show(TunnelScene scene, TunnelMotionController motion) =>
          tester.pumpWidget(
            makeTestableWidgetNoScroll(
              Scaffold(
                body: TunnelCardLayer(
                  scene: scene,
                  motion: motion,
                  whenLineFor: (moment) => '',
                  onOpen: (_) {},
                  onQuiet: (_) {},
                ),
              ),
            ),
          );
      List<String> held() => [
        for (final photo in tester.widgetList<TunnelPhoto>(
          find.byType(TunnelPhoto),
        ))
          photo.path,
      ];

      final scene = sceneOf('/a');
      final motion = motionFor(scene);
      await show(scene, motion);
      expect(held(), ['/a/new.jpg']);

      motion.jumpToFraction(0);
      motion
        ..travel(motion.depths.zOf(30) - motion.cameraZ)
        ..stop();
      await tester.pump();
      expect(held(), ['/a/old.jpg']);

      // A new motion takes over; the old one no longer counts.
      final second = motionFor(scene);
      await show(scene, second);
      expect(held(), ['/a/new.jpg']);
      motion.jumpToFraction(1);
      second
        ..travel(second.depths.zOf(30))
        ..stop();
      await tester.pump();
      expect(held(), ['/a/old.jpg']);
    });

    testWidgets('on a track a photo is there before its card, and earlier the '
        'faster it goes', (tester) async {
      final scene = TunnelScene(
        buildTunnelYear(
          TunnelSources(
            now: penguinTunnelNow,
            events: [
              for (var i = 0; i < 24; i++)
                TunnelEventSource(
                  id: '$i',
                  at: penguinTunnelNow.subtract(Duration(days: 14 * i + 1)),
                  title: '$i',
                  photoPath: '/a/$i.jpg',
                ),
            ],
            checkIns: [
              // Of the day of an event: no stop, so no photo either.
              TunnelCheckInSource(
                id: 'said',
                at: penguinTunnelNow.subtract(const Duration(days: 15)),
                photoPath: '/a/said.jpg',
                checkIn: const TunnelCheckIn(
                  kind: TunnelCheckInKind.day,
                  name: '',
                  path: '',
                  ownWords: 'words',
                ),
              ),
            ],
          ),
        ),
        freeMomentColor: _pink,
        isFlight: true,
      );
      final motion = TunnelMotionController(vsync: tester)
        ..setWeeks(
          scene.year.weeks,
          moments: scene.moments,
          track: TunnelTrack.through(scene.moments),
        );
      addTearDown(motion.dispose);
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Scaffold(
            body: TunnelCardLayer(
              scene: scene,
              motion: motion,
              whenLineFor: (moment) => '',
              onOpen: (_) {},
              onQuiet: (_) {},
            ),
          ),
        ),
      );
      Set<String> held() => {
        for (final photo in tester.widgetList<TunnelPhoto>(
          find.byType(TunnelPhoto),
        ))
          photo.path.split(RegExp('[/.]'))[2],
      };
      await tester.pumpAndSettle();
      expect(held(), {'0', '1', '2', '3'});
      motion.jumpTo(
        scene.moments.singleWhere((it) => it.moment.id == '10'),
      );
      await tester.pumpAndSettle();
      expect(held(), {'8', '9', '10', '11', '12', '13'});

      motion.dragEnd(2500);
      await tester.pump();
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(held().length, greaterThan(7));
      await tester.pumpAndSettle();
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
      motion
        ..travel(motion.depths.zOf(wedding.tau))
        ..stop();
      await tester.pump();

      final title = find.text('Pebble’s wedding');
      expect(title.hitTestable(), findsOneWidget);
      expect(
        find.text('Winter market with Pebble').hitTestable(),
        findsNothing,
      );
      // In focus it has grown into the middle.
      expect(
        tester.getRect(find.byKey(const ValueKey('wedding'))).width,
        closeTo(tunnelCardSize.width * 1.4, 0.01),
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
      final delegate = TunnelCardFlowDelegate(
        moments: scene.moments,
        motion: motion,
      );
      expect(
        delegate.getConstraintsForChild(0, const BoxConstraints()),
        BoxConstraints.tightFor(width: scene.moments.first.cardSize.width),
      );
      expect(delegate.getSize(BoxConstraints.tight(_stage)), _stage);
      final same = TunnelCardFlowDelegate(
        moments: scene.moments,
        motion: motion,
      );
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
          TunnelCardFlowDelegate(moments: scene.moments, motion: otherMotion),
        ),
        isTrue,
      );
      final newYear = TunnelCardFlowDelegate(
        moments: otherScene.moments,
        motion: motion,
      );
      expect(delegate.shouldRepaint(newYear), isTrue);
      expect(delegate.shouldRelayout(newYear), isTrue);
    });
  });
}
