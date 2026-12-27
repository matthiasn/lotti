import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_moments.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_opened_card.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_photo.dart';
import 'package:lotti/utils/platform.dart';
import 'package:material_ui/material_ui.dart';

import '../../../classes/task_document_fixtures.dart';
import '../../../helpers/test_app.dart';
import '../../../test_utils/screenshot_harness.dart';

const _pink = Color(0xFFF27DB5);

TunnelPlacedMoment _placed({
  String cue = 'Eleven seals before breakfast.',
  String? body = 'Four hours at the far shelf from first light.',
  TunnelMark mark = TunnelMark.none,
  String? photoPath,
  bool isSummary = false,
  TunnelCurrentKind? summaryKind,
  TunnelCheckIn? checkIn,
  TunnelReport? report,
  bool isBodyByAgent = false,
}) => TunnelPlacedMoment(
  moment: TunnelMoment(
    id: 'seals',
    at: DateTime(2026, 11, 5),
    title: 'The far shelf at sunrise',
    cue: cue,
    body: body,
    weight: 0.8,
    mark: mark,
    photoPath: photoPath,
    isSummary: isSummary,
    summaryKind: summaryKind,
    checkIn: checkIn,
    report: report,
    isBodyByAgent: isBodyByAgent,
  ),
  tau: 6,
  anchor: Offset.zero,
  color: _pink,
);

final Finder _mattered = find.byKey(const ValueKey('timeTunnelMark_mattered'));
final Finder _quiet = find.byKey(const ValueKey('timeTunnelMark_quiet'));

/// A perspective transform: the card turning to face the reader.
final Finder _turning = find.byWidgetPredicate(
  (widget) => widget is Transform && widget.transform.entry(3, 2) != 0,
);

void main() {
  // The row fits with the letters of the app, not with those of a test.
  setUpAll(loadAppFonts);

  late List<TunnelMark> marks;

  /// The mark as the year has it: changed at once, back when not saved.
  late ValueNotifier<TunnelMark> stored;

  /// What the save of the next mark answers; set per test.
  late Future<bool> Function() save;

  Future<void> open(
    WidgetTester tester,
    TunnelPlacedMoment placed, {
    bool reduceMotion = false,
    bool settle = true,
    Size size = const Size(390, 780),
    double textScale = 1,
    VoidCallback? onGo,
    List<TunnelAbout> about = const [],
    ValueChanged<TunnelFilter>? onFilter,
    VoidCallback? onPlan,
  }) async {
    marks = [];
    stored = ValueNotifier(placed.moment.mark);
    addTearDown(stored.dispose);
    save = () async => true;
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showTunnelOpenedCard(
                context,
                placed: placed,
                mark: stored,
                kindLine: 'Ice shelf expedition · November 5, 2026',
                onGo: onGo,
                about: about,
                onFilter: onFilter,
                onPlan: onPlan,
                onMark: (mark) async {
                  marks.add(mark);
                  final before = stored.value;
                  stored.value = mark;
                  final saved = await save();
                  if (!saved) stored.value = before;
                  return saved;
                },
              ),
              child: const Text('open'),
            ),
          ),
        ),
        theme: ThemeData.light(),
        mediaQueryData: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
          disableAnimations: reduceMotion,
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    if (settle) await tester.pumpAndSettle();
  }

  /// The chosen mark is lit; the other is as quiet as the close button.
  bool chosen(WidgetTester tester, Finder button) =>
      tester.widget<IconButton>(button).color ==
      dsTokensDark.colors.interactive.enabled;

  testWidgets('leads to the event or the project, where there is a page', (
    tester,
  ) async {
    var gone = 0;
    await open(tester, _placed(), onGo: () => gone++);
    expect(find.text('Open project'), findsNothing);
    await tester.tap(find.text('Open event'));
    expect(gone, 1);

    await tester.pumpWidget(const SizedBox());
    await open(tester, _placed(isSummary: true), onGo: () => gone++);
    expect(find.text('Open event'), findsNothing);
    await tester.tap(find.text('Open project'));
    expect(gone, 2);

    await tester.pumpWidget(const SizedBox());
    await open(tester, _placed());
    expect(find.text('Open event'), findsNothing);
  });

  testWidgets('names who and what it is about, and each leads to their view', (
    tester,
  ) async {
    const pebble = TunnelFilter(TunnelFilterKind.person, 'pebble');
    const about = [
      (filter: pebble, name: 'Pebble', color: _pink),
      (
        filter: TunnelFilter(TunnelFilterKind.project, 'shelf'),
        name: 'Ice shelf',
        color: _pink,
      ),
    ];
    final asked = <TunnelFilter>[];
    await open(tester, _placed(), about: about, onFilter: asked.add);
    expect(find.text('Ice shelf'), findsOneWidget);
    await tester.tap(find.text('Pebble'));
    expect(asked, [pebble]);

    // Over a year that cannot be narrowed they would lead nowhere.
    await tester.pumpWidget(const SizedBox());
    await open(tester, _placed(), about: about);
    expect(find.text('Pebble'), findsNothing);
  });

  testWidgets('its tags sit close together with a mouse, and keep a full '
      'target each on touch', (tester) async {
    final wasDesktop = isDesktop;
    addTearDown(() => isDesktop = wasDesktop);
    final about = [
      for (final name in ['Admiral Pebble', 'Commander Pip', 'Dr. Flaps'])
        (
          filter: TunnelFilter(TunnelFilterKind.person, name),
          name: name,
          color: _pink,
        ),
    ];
    final spacing = dsTokensDark.spacing;
    Rect tag(String name) =>
        tester.getRect(find.widgetWithText(DesignSystemChip, name));

    isDesktop = true;
    await open(tester, _placed(), about: about, onFilter: (_) {});
    expect(tag('Admiral Pebble').height, lessThan(spacing.step6));
    expect(
      tag('Dr. Flaps').top - tag('Admiral Pebble').bottom,
      spacing.step3,
    );

    await tester.pumpWidget(const SizedBox());
    isDesktop = false;
    await open(tester, _placed(), about: about, onFilter: (_) {});
    expect(tag('Admiral Pebble').height, spacing.step9);
    expect(tag('Dr. Flaps').top, tag('Admiral Pebble').bottom);
  });

  testWidgets('leads to everything around an event', (tester) async {
    const around = TunnelFilter(TunnelFilterKind.event, 'seals');
    final asked = <TunnelFilter>[];
    await open(
      tester,
      _placed(),
      about: const [(filter: around, name: 'The far shelf', color: null)],
      onFilter: asked.add,
    );
    await tester.tap(find.text('Everything around it'));
    expect(asked, [around]);
  });

  testWidgets('shows the report before what the agent wrote', (tester) async {
    await open(
      tester,
      _placed(
        isBodyByAgent: true,
        report: (
          document: taskDocumentEntry(
            title: 'Not confirmed yet',
            clock: const {'a': 1},
            // Changed since: what shows is the text that was confirmed.
            current: taskDocumentRef(2, id: 'now'),
            closings: [
              TaskDocumentClosing(
                versionId: 'then',
                title: 'What the light did',
                closedAt: DateTime(2026, 11, 6),
              ),
            ],
          ),
          title: 'What the light did',
          text: 'The light came up behind the seals.',
        ),
      ),
    );
    final inOrder = [
      'Report · Closed on Nov 6, 2026',
      'What the light did',
      'The light came up behind the seals.',
      'Written by the agent',
      'Four hours at the far shelf from first light.',
    ];
    final tops = [
      for (final text in inOrder)
        tester
            .getTopLeft(find.textContaining(text, findRichText: true).first)
            .dy,
    ];
    expect(tops, [...tops]..sort());
    // The report has the room: of the agent's text the first lines show.
    expect(
      tester
          .widget<Text>(
            find.text('Four hours at the far shelf from first light.'),
          )
          .maxLines,
      2,
    );
  });

  testWidgets('a report with the title of its event does not repeat it', (
    tester,
  ) async {
    await open(
      tester,
      _placed(
        report: (
          document: taskDocumentEntry(
            title: 'The far shelf at sunrise',
            clock: const {'a': 1},
            closings: [
              TaskDocumentClosing(
                versionId: 'then',
                title: 'What the light did',
                closedAt: DateTime(2026, 11, 6),
              ),
            ],
          ),
          title: 'The far shelf at sunrise',
          text: 'The light came up behind the seals.',
        ),
      ),
    );
    expect(find.text('The far shelf at sunrise'), findsOneWidget);
  });

  testWidgets('what the owner wrote is not said to be by the agent', (
    tester,
  ) async {
    await open(tester, _placed());
    expect(find.text('Written by the agent'), findsNothing);
  });

  testWidgets('a report in the tunnel of its event shows its text and leads to '
      'it', (tester) async {
    var gone = 0;
    await open(
      tester,
      _placed(
        checkIn: const TunnelCheckIn(
          kind: TunnelCheckInKind.report,
          name: 'The far shelf',
          path: '/events/seals/report/later',
          summary: 'A year on',
          ownWords: 'It meant more than I knew.',
          canMark: false,
        ),
      ),
      onGo: () => gone++,
    );
    expect(find.text('A year on'), findsOneWidget);
    expect(
      find.textContaining('It meant more than I knew.', findRichText: true),
      findsOneWidget,
    );
    expect(_mattered, findsNothing);
    await tester.tap(find.text('Open the report'));
    expect(gone, 1);
  });

  testWidgets('of a person leads on to the next time with them, and has '
      'nothing to mark', (tester) async {
    var planned = 0;
    var gone = 0;
    await open(
      tester,
      _placed(isSummary: true, summaryKind: TunnelCurrentKind.person),
      onGo: () => gone++,
      onPlan: () => planned++,
    );
    expect(_mattered, findsNothing);
    expect(_quiet, findsNothing);
    await tester.tap(
      find.text('Plan a meeting with The far shelf at sunrise'),
    );
    expect(planned, 1);
    await tester.tap(find.text('Open person'));
    expect(gone, 1);
  });

  testWidgets('shows the full text of the memory, dark like the scene', (
    tester,
  ) async {
    await open(tester, _placed());

    expect(
      find.text('Ice shelf expedition · November 5, 2026'),
      findsOneWidget,
    );
    expect(find.text('The far shelf at sunrise'), findsOneWidget);
    expect(
      find.text('Four hours at the far shelf from first light.'),
      findsOneWidget,
    );
    // The body replaces the cue; it is not shown twice.
    expect(find.text('Eleven seals before breakfast.'), findsNothing);
    expect(find.byTooltip('This one mattered'), findsOneWidget);
    expect(find.byTooltip('Keep this quiet'), findsOneWidget);
    final context = tester.element(find.byType(TunnelOpenedCard));
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(find.byType(TunnelPhoto), findsNothing);
  });

  testWidgets('keeps the way out, the marks and close on one row', (
    tester,
  ) async {
    await open(tester, _placed(), onGo: () {});
    final way = tester.getCenter(find.text('Open event'));
    for (final other in [_mattered, _quiet, find.byTooltip('Close')]) {
      expect(tester.getCenter(other).dy, closeTo(way.dy, 1));
      expect(tester.getCenter(other).dx, greaterThan(way.dx));
    }
    // Close is at the far edge, away from the way out.
    final card = tester.getRect(
      find
          .descendant(
            of: find.byType(TunnelOpenedCard),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(
      card.right - tester.getRect(find.byTooltip('Close')).right,
      lessThan(24),
    );
  });

  testWidgets('an event with a cover opens under its photo, on any screen', (
    tester,
  ) async {
    for (final size in [const Size(390, 844), const Size(700, 360)]) {
      await open(tester, _placed(photoPath: '/nowhere/seals.jpg'), size: size);
      expect(tester.getSize(find.byType(Scaffold)), size);
      final photo = tester.getRect(find.byType(TunnelPhoto));
      final title = tester.getRect(find.text('The far shelf at sunrise'));
      expect(photo.height, greaterThan(40), reason: '$size');
      expect(photo.bottom, lessThanOrEqualTo(title.top), reason: '$size');
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();
    }
  });

  testWidgets('falls back to the cue, or shows the title alone', (
    tester,
  ) async {
    await open(tester, _placed(body: null));
    expect(find.text('Eleven seals before breakfast.'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await open(tester, _placed(body: null, cue: ''));
    expect(find.text('The far shelf at sunrise'), findsOneWidget);
    expect(find.text(''), findsNothing);
  });

  testWidgets('on a short screen with large text everything can be reached', (
    tester,
  ) async {
    // Regression: only the body scrolled, so a tall title pushed the marks
    // off the card.
    await open(
      tester,
      _placed(photoPath: '/nowhere/seals.jpg'),
      size: const Size(700, 320),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(_quiet);
    await tester.pumpAndSettle();
    await tester.tap(_quiet);
    await tester.pump();
    expect(marks, [TunnelMark.quiet]);
  });

  testWidgets('follows a mark that changes while the card is open', (
    tester,
  ) async {
    // Regression: opened again during a save that then failed, the card kept
    // the unsaved mark, and a tap on it sent "none" instead of a retry.
    await open(tester, _placed(mark: TunnelMark.mattered));
    stored.value = TunnelMark.none;
    await tester.pump();
    expect(chosen(tester, _mattered), isFalse);
    await tester.tap(_mattered);
    await tester.pump();
    expect(marks, [TunnelMark.mattered]);
  });

  testWidgets('a mark is set with one tap and taken back with another', (
    tester,
  ) async {
    await open(tester, _placed());
    expect(chosen(tester, _mattered), isFalse);
    expect(chosen(tester, _quiet), isFalse);

    await tester.tap(_mattered);
    await tester.pump();
    expect(marks, [TunnelMark.mattered]);
    expect(chosen(tester, _mattered), isTrue);

    await tester.tap(_mattered);
    await tester.pump();
    expect(marks, [TunnelMark.mattered, TunnelMark.none]);
    expect(chosen(tester, _mattered), isFalse);
    // Marking keeps the card open.
    expect(find.byType(TunnelOpenedCard), findsOneWidget);
  });

  testWidgets('a check-in shows its words in place of a title, and leads to '
      'the check-in or the day', (tester) async {
    for (final (kind, label, canMark) in [
      (TunnelCheckInKind.goal, 'Open check-in', true),
      (TunnelCheckInKind.person, 'Open check-in', true),
      (TunnelCheckInKind.day, 'Open day', false),
      (TunnelCheckInKind.recording, 'Open entry', false),
      (TunnelCheckInKind.note, 'Open entry', false),
      (TunnelCheckInKind.photo, 'Open entry', false),
    ]) {
      var gone = 0;
      await open(
        tester,
        _placed(
          checkIn: TunnelCheckIn(
            kind: kind,
            name: 'Ice journal',
            path: '/somewhere',
            summary: 'The choir stayed on.',
            canMark: canMark,
          ),
        ),
        onGo: () => gone++,
      );
      expect(find.text('The choir stayed on.'), findsOneWidget);
      expect(find.text('The far shelf at sunrise'), findsNothing);
      // What is no entry has nothing a mark could sit on.
      expect(_mattered, canMark ? findsOneWidget : findsNothing);
      expect(_quiet, canMark ? findsOneWidget : findsNothing);
      await tester.tap(find.text(label));
      expect(gone, 1);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('the two marks replace each other', (tester) async {
    await open(tester, _placed(mark: TunnelMark.mattered));
    // The mark the memory already carries is shown as chosen.
    expect(chosen(tester, _mattered), isTrue);

    await tester.tap(_quiet);
    await tester.pump();
    expect(marks, [TunnelMark.quiet]);
    expect(chosen(tester, _quiet), isTrue);
    expect(chosen(tester, _mattered), isFalse);
  });

  testWidgets('a mark that was not saved goes back to what is stored', (
    tester,
  ) async {
    // Regression: the card kept showing the unsaved mark as chosen, so the
    // next tap on it sent "none" instead of trying again.
    await open(tester, _placed(mark: TunnelMark.quiet));
    save = () async => false;

    await tester.tap(_mattered);
    await tester.pump();
    await tester.pump();
    expect(marks, [TunnelMark.mattered]);
    expect(chosen(tester, _mattered), isFalse);
    expect(chosen(tester, _quiet), isTrue);

    // The same tap again is the same request again.
    save = () async => true;
    await tester.tap(_mattered);
    await tester.pump();
    await tester.pump();
    expect(marks, [TunnelMark.mattered, TunnelMark.mattered]);
    expect(chosen(tester, _mattered), isTrue);
  });

  testWidgets('one mark is saved at a time', (tester) async {
    await open(tester, _placed());
    final saving = Completer<bool>();
    save = () => saving.future;

    await tester.tap(_mattered);
    await tester.pump();
    // Shown at once, while the save is still running.
    expect(chosen(tester, _mattered), isTrue);

    // A tap during the save is dropped, so two saves cannot cross.
    await tester.tap(_quiet);
    await tester.pump();
    expect(marks, [TunnelMark.mattered]);
    expect(chosen(tester, _quiet), isFalse);

    saving.complete(true);
    await tester.pump();
    await tester.tap(_quiet);
    await tester.pump();
    expect(marks, [TunnelMark.mattered, TunnelMark.quiet]);
  });

  testWidgets('a save that ends after the card closed is ignored', (
    tester,
  ) async {
    await open(tester, _placed());
    final saving = Completer<bool>();
    save = () => saving.future;
    await tester.tap(_mattered);
    await tester.pump();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    saving.complete(false);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('says which mark is on to a screen reader', (tester) async {
    await open(tester, _placed(mark: TunnelMark.quiet));
    Tristate toggled(Finder button) => tester
        .getSemantics(
          find.ancestor(of: button, matching: find.byType(Semantics)).first,
        )
        .getSemanticsData()
        .flagsCollection
        .isToggled;
    expect(toggled(_quiet), Tristate.isTrue);
    expect(toggled(_mattered), Tristate.isFalse);
    expect(find.semantics.byLabel('The far shelf at sunrise'), findsAny);
  });

  testWidgets('closes from its button and from the dark around it', (
    tester,
  ) async {
    await open(tester, _placed());
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(TunnelOpenedCard), findsNothing);
    expect(marks, isEmpty);

    await open(tester, _placed());
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();
    expect(find.byType(TunnelOpenedCard), findsNothing);
  });

  testWidgets('turns to face the reader as it opens', (tester) async {
    await open(tester, _placed(), settle: false);
    await tester.pump(const Duration(milliseconds: 100));
    expect(_turning, findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(TunnelOpenedCard), findsOneWidget);
  });

  testWidgets('with reduced motion it opens with a plain fade', (
    tester,
  ) async {
    await open(tester, _placed(), reduceMotion: true, settle: false);
    await tester.pump(const Duration(milliseconds: 50));
    expect(_turning, findsNothing);
    expect(
      find.ancestor(
        of: find.byType(TunnelOpenedCard),
        matching: find.byType(FadeTransition),
      ),
      findsWidgets,
    );
    await tester.pumpAndSettle();
    expect(find.text('The far shelf at sunrise'), findsOneWidget);
  });
}
