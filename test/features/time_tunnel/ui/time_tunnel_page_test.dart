import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/audio_highlight.dart';
import 'package:lotti/classes/audio_player_state.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/daily_os_next/state/day_task_notes_provider.dart';
import 'package:lotti/features/demo/state/demo_mode_gateway.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_projection.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_year_builder.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_goal.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/repository/time_tunnel_repository.dart';
import 'package:lotti/features/time_tunnel/repository/tunnel_goal_reader.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_calm_controller.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_plan_port.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/features/time_tunnel/ui/time_tunnel_page.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_cards.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_flight_sheets.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_flight_view.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_light_painter.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_opened_card.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_photo.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_rest_view.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_switch.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_trail.dart';
import 'package:lotti/providers/audio_player_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/test_app.dart';
import '../../../mocks/mocks.dart';
import '../../../test_utils/screenshot_harness.dart';
import '../../goals/helpers/goal_task_fixtures.dart';
import '../test_utils.dart';

/// What the fake controller answers and what it was asked to save.
class _Year {
  new(this.loads);

  /// One answer per load; the last one repeats.
  final List<Future<TunnelYear> Function()> loads;
  int loaded = 0;
  final List<(String, TunnelMark)> marks = [];
  final List<(String, AudioHighlight)> highlights = [];
  bool saves = true;
}

/// The app's player, which plays when the test says so.
class _AppPlayer extends AudioPlayerController {
  final List<String> paused = [];

  @override
  AudioPlayerState build() => const AudioPlayerState();

  @override
  Future<void> pauseAudioNote(String audioId) async => paused.add(audioId);
}

class _FakeYearController extends TunnelYearController {
  new(this._year);

  final _Year _year;

  @override
  Future<TunnelYear> build() {
    final index = _year.loaded < _year.loads.length
        ? _year.loaded
        : _year.loads.length - 1;
    _year.loaded++;
    return _year.loads[index]();
  }

  @override
  Future<bool> setHighlight(String id, AudioHighlight highlight) async {
    _year.highlights.add((id, highlight));
    return _year.saves;
  }

  @override
  Future<bool> setMark(String id, TunnelMark mark) async {
    _year.marks.add((id, mark));
    return _year.saves;
  }
}

const List<TunnelDayEntry> _dayEntries = [
  (
    id: 'briefing',
    title: 'Cut the briefing to forty minutes',
    categoryId: 'choir',
    isTask: true,
    seconds: 1800,
  ),
  (
    id: 'soup',
    title: 'Soup for twelve',
    categoryId: 'kitchen',
    isTask: false,
    seconds: 600,
  ),
];

class _MockRepository extends Mock implements TimeTunnelRepository;

class _MockGoals extends Mock implements TunnelGoalReader;

const _phone = Size(390, 844);

final StreamProvider<bool> _peopleOn = StreamProvider.autoDispose<bool>(
  (ref) => Stream.value(true),
);

void main() {
  setUpAll(loadAppFonts);

  late _Year year;
  late ProviderContainer container;

  /// Where the page was asked to lead, and how often to close.
  final went = <String>[];
  var closed = 0;
  String? shut;
  setUp(() {
    went.clear();
    closed = 0;
    shut = null;
  });

  Widget tunnel({
    TunnelView view = (
      filter: null,
      months: null,
    ),
    VoidCallback? onShowAll,
    ValueChanged<TunnelFilter>? onFilter,
    ValueChanged<TunnelMonths>? onMonths,
  }) => TimeTunnelPage(
    view: view,
    goTo: (path) => path == shut ? null : () => went.add(path),
    onClose: () => closed++,
    onShowAll: onShowAll,
    onFilter: onFilter,
    onMonths: onMonths,
  );

  Future<void> pump(
    WidgetTester tester, {
    List<Future<TunnelYear> Function()>? loads,
    Size size = _phone,
    bool reduceMotion = false,
    Widget? page,
    TimeTunnelRepository? repository,
    List<Override> overrides = const [],
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    year = _Year(loads ?? [() async => penguinTunnelYear()]);
    final app = makeTestableWidgetWithContainer(
      page ?? tunnel(),
      overrides: [
        ...overrides,
        tunnelYearControllerProvider.overrideWith(
          () => _FakeYearController(year),
        ),
        tunnelDayEntriesProvider.overrideWith((ref, day) async => _dayEntries),
        dayTaskNotesProvider.overrideWith((ref, day) => const {}),
        if (repository != null) ...[
          timeTunnelRepositoryProvider.overrideWithValue(repository),
          loggingServiceProvider.overrideWithValue(MockLoggingService()),
        ],
      ],
      mediaQueryData: MediaQueryData(
        size: size,
        disableAnimations: reduceMotion,
      ),
      // A failed load stays failed, so the test sees the error state.
      retry: (_, _) => null,
    );
    container = app.container;
    addTearDown(container.dispose);
    await tester.pumpWidget(app.widget);
    await tester.pump();
  }

  final closeButton = find.byTooltip('Close');

  TunnelCardLayer layer(WidgetTester tester) =>
      tester.widget(find.byType(TunnelCardLayer));

  void comeTo(WidgetTester tester, String id) {
    final cards = layer(tester);
    cards.motion.jumpTo(
      cards.scene.moments.singleWhere((placed) => placed.moment.id == id),
    );
  }

  /// [title] on the large card of the memory in focus.
  Finder atRest(String title) => find.descendant(
    of: find.byType(TunnelRestCard),
    matching: find.text(title),
  );

  testWidgets('fills the screen, dark whatever the theme', (tester) async {
    await pump(tester);

    expect(closeButton, findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is TunnelLightPainter,
      ),
      findsOneWidget,
    );
    // The scene is dark whatever the app theme.
    expect(
      Theme.of(tester.element(find.byType(TunnelFlightView))).brightness,
      Brightness.dark,
    );
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      TunnelSceneHues.space,
    );
    expect(find.semantics.byLabel('Time tunnel'), findsAny);
    // On a phone the scene fills the screen.
    expect(find.byType(AspectRatio), findsNothing);
  });

  group('from memory to memory', () {
    Future<TunnelMotionController> pumpFlight(
      WidgetTester tester, {
      bool reduceMotion = false,
    }) async {
      await pump(
        tester,
        reduceMotion: reduceMotion,
      );
      await tester.pumpAndSettle();
      return layer(tester).motion;
    }

    testWidgets('opens at the newest one, large', (tester) async {
      final motion = await pumpFlight(tester);
      expect(motion.track!.nearest(motion.step).id, 'market');
      expect(
        find
            .descendant(
              of: find.byType(TunnelRestCard),
              matching: find.text('Winter market with Pebble'),
            )
            .hitTestable(),
        findsOneWidget,
      );
    });

    testWidgets('the finger, a trackpad, the wheel and the keys go from one to '
        'the next', (tester) async {
      final motion = await pumpFlight(tester);
      int at() => motion.track!.nearestIndex(motion.step);
      final page = find.byType(TimeTunnelPage);

      await tester.timedDrag(
        page,
        const Offset(0, 104 * 3.0),
        const Duration(seconds: 3),
      );
      await tester.pumpAndSettle();
      expect(at(), 3);
      await tester.trackpadFling(page, const Offset(0, -208), 60);
      await tester.pumpAndSettle();
      expect(at(), 2);

      await tester.sendEventToBinding(
        PointerScrollEvent(
          position: tester.getCenter(page),
          scrollDelta: const Offset(0, 100),
        ),
      );
      await tester.pumpAndSettle();
      expect(at(), 3);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(at(), 4);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
      await tester.pumpAndSettle();
      expect(at(), 8);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(at(), 3);

      // Enter opens the one in focus.
      final id = motion.track!.steps[3].id;
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TunnelOpenedCard>(find.byType(TunnelOpenedCard))
            .placed
            .moment
            .id,
        id,
      );
    });

    testWidgets('with reduced motion a flick is there at once', (tester) async {
      final motion = await pumpFlight(tester, reduceMotion: true);
      await tester.fling(
        find.byType(TimeTunnelPage),
        const Offset(0, 60),
        3000,
      );
      final step = motion.step;
      expect(step, motion.track!.nearest(step).step);
      expect(step, greaterThan(0));
      await tester.pump(const Duration(seconds: 1));
      expect(motion.step, step);
    });
  });

  testWidgets('a photo that arrives shows on the card in the tunnel and on the '
      'open one', (tester) async {
    final sources = TunnelSources(
      now: penguinTunnelNow,
      events: [
        TunnelEventSource(
          id: 'treaty',
          at: penguinTunnelNow.subtract(const Duration(days: 2)),
          title: 'The Ice Treaty is signed',
          awaitedPhoto: const (id: 'photo', path: '/tmp/no-such-photo.webp'),
        ),
      ],
    );
    await pump(
      tester,
      loads: [
        () async => buildTunnelYear(sources),
        () async => buildTunnelYear(sources.withArrivedPhotos((_) => true)),
      ],
    );
    await tester.pumpAndSettle();
    await tester.tap(atRest('The Ice Treaty is signed'));
    await tester.pumpAndSettle();
    final open = find.byType(TunnelOpenedCard);
    expect(open, findsOneWidget);
    expect(find.byType(TunnelPhoto), findsNothing);
    final body = find.descendant(
      of: open,
      matching: find.byType(SingleChildScrollView),
    );
    final before = tester.element(body);

    container.invalidate(tunnelYearControllerProvider);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: open, matching: find.byType(TunnelPhoto)),
      findsOneWidget,
    );
    // The text stays where it was read to.
    expect(tester.element(body), same(before));
    await tester.tap(find.descendant(of: open, matching: closeButton));
    await tester.pumpAndSettle();
    expect(open, findsNothing);
    expect(find.byType(TunnelPhoto), findsWidgets);
  });

  testWidgets('a card opens to its full text, and a mark is saved', (
    tester,
  ) async {
    await pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(atRest('Winter market with Pebble'));
    await tester.pumpAndSettle();

    expect(find.byType(TunnelOpenedCard), findsOneWidget);
    // The current it hangs on, then the full date.
    expect(find.text('Pebble · December 12, 2026'), findsOneWidget);
    expect(
      find.textContaining('found each other again at the carousel'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('This one mattered'));
    await tester.pump();
    expect(year.marks, [('market', TunnelMark.mattered)]);
    await tester.tap(
      find.descendant(of: find.byType(TunnelOpenedCard), matching: closeButton),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TunnelOpenedCard), findsNothing);
  });

  testWidgets('an opened card leads to the event or project itself', (
    tester,
  ) async {
    for (final (id, label, path) in [
      ('market', 'Open event', '/events/market'),
      ('ice-shelf', 'Open project', '/projects/ice-shelf'),
    ]) {
      await pump(tester);
      tester
          .widgetList<TunnelCard>(find.byType(TunnelCard))
          .singleWhere((card) => card.placed.moment.id == id)
          .onTap();
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(went.removeLast(), path);
      expect(find.byType(TunnelOpenedCard), findsNothing);
      await tester.pumpWidget(const SizedBox());
    }
  });

  group('an opened check-in', () {
    late _AppPlayer player;

    Future<void> openCheckIn(WidgetTester tester, String id) async {
      player = _AppPlayer();
      await pump(
        tester,
        loads: [() async => penguinTunnelYear(checkIns: penguinCheckIns())],
        overrides: [audioPlayerControllerProvider.overrideWith(() => player)],
      );
      tester
          .widgetList<TunnelCard>(find.byType(TunnelCard))
          .singleWhere((card) => card.placed.moment.id == id)
          .onTap();
      await tester.pumpAndSettle();
    }

    testWidgets('says what it is about and leads to the original', (
      tester,
    ) async {
      for (final (id, about, label, path) in [
        (
          'said-choir',
          'Ice journal · December 19, 2026',
          'Open check-in',
          '/goals/details/coach/entries/said-choir',
        ),
        (
          'call-krill',
          'Captain Krill · November 26, 2026',
          'Open check-in',
          '/people/krill/check-ins/call-krill',
        ),
        (
          'day_agent_summary:dayplan-2026-12-18',
          'Your day · December 18, 2026',
          'Open day',
          '/calendar/plan/2026-12-18',
        ),
      ]) {
        await openCheckIn(tester, id);
        expect(find.text(about), findsOneWidget);
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(went.removeLast(), path);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('saves another best moment on its own recording', (
      tester,
    ) async {
      await openCheckIn(tester, 'said-choir');
      await tester.tap(find.byKey(const ValueKey('timeTunnelRemoveQuote')));
      await tester.pumpAndSettle();
      expect(year.highlights, [
        ('said-choir', const AudioHighlight(source: AudioHighlightSource.user)),
      ]);
    });

    testWidgets('takes its voice with it when it closes', (tester) async {
      await openCheckIn(tester, 'said-choir');
      await tester.tap(
        find.descendant(
          of: find.byType(TunnelOpenedCard),
          matching: closeButton,
        ),
      );
      await tester.pumpAndSettle();
      expect(player.paused, ['said-choir']);
    });
  });

  testWidgets('an opened card leads nowhere while the Events tab is off', (
    tester,
  ) async {
    shut = '/events/market';
    await pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(atRest('Winter market with Pebble'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('This one mattered'), findsOneWidget);
    expect(find.text('Open event'), findsNothing);
  });

  testWidgets('Enter on a focused button presses it, not the card in front', (
    tester,
  ) async {
    await pump(tester);
    await tester.pumpAndSettle();
    final options = find.byKey(const ValueKey('timeTunnelOptions'));
    Focus.of(
      tester.element(
        find.descendant(of: options, matching: find.byType(Icon)),
      ),
    ).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(TunnelOpenedCard), findsNothing);
    expect(find.byType(TunnelViewOptions), findsOneWidget);
  });

  testWidgets('an open card follows the mark the year has', (tester) async {
    await pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(atRest('Winter market with Pebble'));
    await tester.pumpAndSettle();
    final card = tester.widget<TunnelOpenedCard>(find.byType(TunnelOpenedCard));
    expect(card.mark.value, TunnelMark.none);
    container.read(tunnelYearControllerProvider.notifier).state = AsyncData(
      penguinTunnelYear(marks: {'market': TunnelMark.mattered}),
    );
    await tester.pump();
    expect(card.mark.value, TunnelMark.mattered);
  });

  testWidgets('Enter and Space open the card in front', (tester) async {
    // Regression: the keys could travel but not open a memory.
    await pump(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(TunnelOpenedCard),
        matching: find.text('Winter market with Pebble'),
      ),
      findsOneWidget,
    );
    // Its buttons take the keyboard from here.
    await tester.tap(
      find.descendant(of: find.byType(TunnelOpenedCard), matching: closeButton),
    );
    await tester.pumpAndSettle();

    // After travelling, another card is in front.
    await tester.drag(find.byType(TimeTunnelPage), const Offset(0, 380));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(find.byType(TunnelOpenedCard), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(TunnelOpenedCard),
        matching: find.text('Winter market with Pebble'),
      ),
      findsNothing,
    );
  });

  testWidgets('left and right pick among the points of light, so two at one '
      'timestamp can both be opened', (tester) async {
    final at = DateTime(2026, 12, 15, 12);
    await pump(
      tester,
      loads: [
        () async => buildTunnelYear(
          TunnelSources(
            now: penguinTunnelNow,
            events: [
              TunnelEventSource(id: 'dive', at: at, title: 'Morning dive'),
              TunnelEventSource(id: 'nap', at: at, title: 'Long nap'),
            ],
            marks: const {'dive': TunnelMark.quiet, 'nap': TunnelMark.quiet},
          ),
        ),
      ],
    );
    comeTo(tester, 'dive');
    await tester.pumpAndSettle();
    final order = [
      for (final card in tester.widgetList<TunnelCard>(find.byType(TunnelCard)))
        card.placed.moment.id,
    ];
    String title(String id) => id == 'dive' ? 'Morning dive' : 'Long nap';
    String? chosen() => tester
        .widgetList<TunnelCard>(find.byType(TunnelCard))
        .where((card) => card.chosen)
        .map((card) => card.placed.moment.id)
        .singleOrNull;
    Future<void> opens(String id) async {
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(TunnelOpenedCard),
          matching: find.text(title(id)),
        ),
        findsOneWidget,
      );
      await tester.tap(
        find.descendant(
          of: find.byType(TunnelOpenedCard),
          matching: closeButton,
        ),
      );
      await tester.pumpAndSettle();
    }

    // Nothing picked: Enter opens the first, and none has a ring.
    expect(chosen(), isNull);
    await opens(order.first);

    // The first press rings that one; the next one moves on.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(chosen(), order.first);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(chosen(), order.last);
    await opens(order.last);

    // The ends hold.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(chosen(), order.last);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(chosen(), order.first);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(chosen(), order.first);
    await opens(order.first);
  });

  testWidgets('a pick that has left the scene falls back to the memory in '
      'focus', (tester) async {
    await pump(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    final picked = tester
        .widgetList<TunnelCard>(find.byType(TunnelCard))
        .singleWhere((card) => card.chosen)
        .placed
        .moment;

    // Half a year on, that card is long gone.
    await tester.drag(find.byType(TimeTunnelPage), const Offset(0, 1700));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(TunnelOpenedCard), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(TunnelOpenedCard),
        matching: find.text(picked.title),
      ),
      findsNothing,
    );
  });

  testWidgets('Enter does nothing where no card is drawn', (tester) async {
    await pump(
      tester,
      loads: [
        () async => buildTunnelYear(TunnelSources(now: penguinTunnelNow)),
      ],
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(TunnelOpenedCard), findsNothing);
  });

  testWidgets('a mark that is not saved is not left chosen', (tester) async {
    await pump(tester);
    year.saves = false;
    await tester.pumpAndSettle();
    await tester.tap(atRest('Winter market with Pebble'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('This one mattered'));
    await tester.pump();
    await tester.pump();
    expect(year.marks, [('market', TunnelMark.mattered)]);
    expect(
      tester
          .widget<IconButton>(
            find.byKey(const ValueKey('timeTunnelMark_mattered')),
          )
          .color,
      isNot(dsTokensDark.colors.interactive.enabled),
    );
  });

  testWidgets('a moment on no current opens with its date alone', (
    tester,
  ) async {
    await pump(tester);
    comeTo(tester, 'snow');
    await tester.pumpAndSettle();
    await tester.tap(atRest('First snow, ridge walk'));
    await tester.pumpAndSettle();
    expect(find.text('November 29, 2026'), findsOneWidget);
  });

  testWidgets('a summary says what ended and how long it ran', (tester) async {
    await pump(tester);
    // Every card of the year is built; only the lines differ.
    expect(
      [
        for (final card in tester.widgetList<TunnelCard>(
          find.byType(TunnelCard),
        ))
          if (card.placed.moment.isSummary) card.whenLine,
      ],
      unorderedEquals([
        'Project, 14 weeks',
        'Project, 8 weeks',
        'Project, 7 weeks',
        'Trip, 7 weeks',
        'Trip, 7 days',
      ]),
    );

    // A summary opens under the same line instead of a date.
    final summary = tester
        .widgetList<TunnelCard>(find.byType(TunnelCard))
        .firstWhere((card) => card.placed.moment.id == 'ice-shelf');
    summary.onTap();
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(TunnelOpenedCard),
        matching: find.text('Trip, 7 weeks'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a thing that ended within the day ran one day', (tester) async {
    TunnelProjectSource ended(String id, {required bool isTrip}) =>
        TunnelProjectSource(
          id: id,
          title: id,
          color: const Color(0xFF7FA8FF),
          isTrip: isTrip,
          createdAt: DateTime(2026, 12, 10, 9),
          endedAt: DateTime(2026, 12, 10, 17),
          completed: true,
          weekSeconds: List.filled(tunnelWeekCount, 0),
        );
    await pump(
      tester,
      loads: [
        () async => buildTunnelYear(
          TunnelSources(
            now: penguinTunnelNow,
            projects: [
              ended('errand', isTrip: false),
              ended('outing', isTrip: true),
            ],
          ),
        ),
      ],
    );
    expect(
      [
        for (final card in tester.widgetList<TunnelCard>(
          find.byType(TunnelCard),
        ))
          card.whenLine,
      ],
      unorderedEquals(['Project, one day', 'Trip, one day']),
    );
  });

  testWidgets('the close button asks to leave, and is not there where '
      'something else leads out', (tester) async {
    await pump(tester);
    await tester.tap(closeButton);
    expect(closed, 1);

    await pump(tester, page: const TimeTunnelPage());
    expect(find.byType(TunnelFlightView), findsOneWidget);
    expect(closeButton, findsNothing);
  });

  testWidgets('before the year has loaded there is only dark space', (
    tester,
  ) async {
    final loading = Completer<TunnelYear>();
    await pump(tester, loads: [() => loading.future]);

    expect(find.byType(TunnelFlightView), findsNothing);
    expect(
      find.text('The year could not be read on this device.'),
      findsNothing,
    );
    expect(closeButton, findsOneWidget);

    loading.complete(penguinTunnelYear());
    await tester.pump();
    await tester.pump();
    expect(find.byType(TunnelFlightView), findsOneWidget);
  });

  testWidgets('a year that cannot be read says so and can be left', (
    tester,
  ) async {
    await pump(
      tester,
      loads: [() async => throw StateError('no database')],
    );
    await tester.pump();

    expect(
      find.text('The year could not be read on this device.'),
      findsOneWidget,
    );
    expect(find.byType(TunnelFlightView), findsNothing);
    await tester.tap(closeButton);
    expect(closed, 1);
  });

  testWidgets('an empty year invites the first memories', (tester) async {
    await pump(
      tester,
      loads: [
        () async => buildTunnelYear(TunnelSources(now: penguinTunnelNow)),
      ],
    );
    expect(find.textContaining('still open dark space'), findsOneWidget);
    // The controls are there all the same.
    expect(find.byType(TunnelFlightView), findsOneWidget);
    expect(find.byType(TunnelCard), findsNothing);
  });

  testWidgets('an empty year offers the demo while the journal is empty too', (
    tester,
  ) async {
    Future<void> pumpEmpty({required bool journalEmpty}) => pump(
      tester,
      loads: [
        () async => buildTunnelYear(TunnelSources(now: penguinTunnelNow)),
      ],
      overrides: [
        demoJournalEmptyProvider.overrideWith((ref) async => journalEmpty),
      ],
    );

    await pumpEmpty(journalEmpty: true);
    await tester.pump();
    // Hit-testable: the text above it lets the pointer through to the scene.
    expect(find.text('Try the demo').hitTestable(), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await pumpEmpty(journalEmpty: false);
    await tester.pump();
    expect(find.text('Try the demo'), findsNothing);
  });

  testWidgets('the scene stays up while the year reloads, and when a reload '
      'fails', (tester) async {
    final reload = Completer<TunnelYear>();
    await pump(
      tester,
      loads: [
        () async => penguinTunnelYear(),
        () => reload.future,
        () async => throw StateError('no database'),
      ],
    );
    await tester.drag(find.byType(TimeTunnelPage), const Offset(0, 300));
    await tester.pumpAndSettle();
    final layer = tester.element(find.byType(TunnelCardLayer));
    final date = find.textContaining('weeks back');
    expect(date, findsOneWidget);

    // Reloading: nothing is swapped for a loading state.
    container.invalidate(tunnelYearControllerProvider);
    await tester.pump();
    expect(container.read(tunnelYearControllerProvider).isLoading, isTrue);
    expect(tester.element(find.byType(TunnelCardLayer)), same(layer));
    expect(date, findsOneWidget);
    expect(find.text('Winter market with Pebble'), findsOneWidget);

    // The fresh year replaces the old one in place, at the same date.
    reload.complete(
      penguinTunnelYear(marks: {'market': TunnelMark.mattered}),
    );
    await tester.pump();
    await tester.pumpAndSettle();
    expect(tester.element(find.byType(TunnelCardLayer)), same(layer));
    expect(date, findsOneWidget);
    final market = tester
        .widgetList<TunnelCard>(find.byType(TunnelCard))
        .firstWhere((card) => card.placed.moment.id == 'market');
    expect(market.placed.moment.mark, TunnelMark.mattered);

    // A failed reload leaves what is shown.
    container.invalidate(tunnelYearControllerProvider);
    await tester.pump();
    await tester.pump();
    expect(container.read(tunnelYearControllerProvider).hasError, isTrue);
    expect(tester.element(find.byType(TunnelCardLayer)), same(layer));
    expect(
      find.text('The year could not be read on this device.'),
      findsNothing,
    );
    expect(year.loaded, 3);
  });

  testWidgets('a wide window is filled from edge to edge', (tester) async {
    await pump(tester, size: const Size(1280, 800));
    expect(
      tester.getSize(find.byType(TunnelCardLayer)),
      const Size(1280, 800),
    );
  });

  testWidgets('opening a memory stops the travel under it', (tester) async {
    await pump(tester);
    await tester.pumpAndSettle();
    final motion = layer(tester).motion..press(3);
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 160));
    expect(motion.speed, greaterThan(0));
    layer(tester).onOpen(layer(tester).scene.moments.first);
    await tester.pumpAndSettle();
    expect(motion.speed, 0);
    // It came to rest on the memory next to it, not where it was going.
    expect(motion.focused!.step, lessThan(3));
  });

  testWidgets('Calm is a choice that the travel follows', (tester) async {
    await pump(tester);
    final motion = layer(tester).motion;
    expect(motion.calm, isFalse);
    container.read(tunnelCalmProvider.notifier).toggle().ignore();
    await tester.pumpAndSettle();
    expect(motion.calm, isTrue);
    expect(motion.sway, 0);
  });

  testWidgets('a long press keeps a memory quiet, and can be undone', (
    tester,
  ) async {
    await pump(tester);
    await tester.pumpAndSettle();
    await tester.longPress(atRest('Winter market with Pebble'));
    await tester.pump();
    expect(year.marks, [('market', TunnelMark.quiet)]);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('Kept quiet'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pump();
    expect(year.marks.last, ('market', TunnelMark.none));
    await tester.pumpAndSettle();
  });

  testWidgets('a quiet mark that is not saved says nothing', (tester) async {
    await pump(tester);
    year.saves = false;
    await tester.pumpAndSettle();
    await tester.longPress(atRest('Winter market with Pebble'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(year.marks, [('market', TunnelMark.quiet)]);
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('a quiet memory is a point of light that opens on a tap', (
    tester,
  ) async {
    await pump(
      tester,
      loads: [
        () async => buildTunnelYear(
          TunnelSources(
            now: penguinTunnelNow,
            events: [
              TunnelEventSource(
                id: 'nap',
                at: DateTime(2026, 12, 15, 12),
                title: 'Long nap',
              ),
            ],
            marks: const {'nap': TunnelMark.quiet},
          ),
        ),
      ],
    );
    await tester.pumpAndSettle();
    expect(find.text('Long nap'), findsNothing);
    comeTo(tester, 'nap');
    await tester.pumpAndSettle();
    final cards = layer(tester);
    final point = cards.motion.layoutOf(
      cards.scene.moments,
      TunnelProjection(size: _phone, cameraZ: cards.motion.cameraZ),
    )['nap']!;
    await tester.tapAt(point.centre);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(TunnelOpenedCard),
        matching: find.text('Long nap'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the undo works after the tunnel has closed', (tester) async {
    final repository = _MockRepository();
    when(
      () => repository.setMark('market', TunnelMark.none),
    ).thenAnswer((_) async => true);
    await pump(
      tester,
      repository: repository,
      page: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => TimeTunnelPage(
                  onClose: Navigator.of(context).pop,
                ),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.longPress(atRest('Winter market with Pebble'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(closeButton);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(TimeTunnelPage), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pump();
    verify(() => repository.setMark('market', TunnelMark.none)).called(1);
    await tester.pumpAndSettle();
  });

  group('a view of the year', () {
    late ProviderContainer providers;
    late _MockRepository year;
    late List<String> planned;

    /// The page over the real controller, which is what narrows the year.
    Widget app(Widget page, {bool still = false}) => UncontrolledProviderScope(
      container: providers,
      child: makeTestableWidget2(
        page,
        mediaQueryData: MediaQueryData(size: _phone, disableAnimations: still),
      ),
    );

    setUp(() {
      registerFallbackValue(DateTime(2026));
      registerFallbackValue(TunnelMark.none);
      planned = [];
      final repository = year = _MockRepository();
      when(() => repository.load(any())).thenAnswer(
        (_) async => penguinTunnelSources(checkIns: penguinCheckIns()),
      );
      when(
        () => repository.life(any(), withPosts: any(named: 'withPosts')),
      ).thenAnswer((_) async => const (first: null, years: <int>[]));
      when(() => repository.loadDay(any())).thenAnswer((_) async => const []);
      when(() => repository.loadAround(any())).thenAnswer((_) async => null);
      final goals = _MockGoals();
      when(() => goals.read(any(), any())).thenAnswer(
        (_) async => (goal: const TunnelGoal(), byDay: const <DateTime, num>{}),
      );
      when(goals.choices).thenAnswer(
        (_) async => [goalTestEntry('run', title: 'Run on the ice')],
      );
      final settings = MockSettingsDb();
      when(() => settings.itemByKey(any())).thenAnswer((_) async => null);
      when(
        () => settings.saveSettingsItem(any(), any()),
      ).thenAnswer((_) async => 1);
      final notifications = MockUpdateNotifications();
      when(
        () => notifications.updateStream,
      ).thenAnswer((_) => const Stream.empty());
      providers = ProviderContainer(
        overrides: [
          updateNotificationsProvider.overrideWithValue(notifications),
          timeTunnelRepositoryProvider.overrideWithValue(repository),
          loggingServiceProvider.overrideWithValue(MockLoggingService()),
          // As wired in the app: known only a moment after it is first asked.
          tunnelPlannerProvider.overrideWith(
            (ref) => ref.watch(_peopleOn).value ?? false
                ? (_, personId) async => planned.add(personId)
                : null,
          ),
          tunnelGoalReaderProvider.overrideWithValue(goals),
          settingsDbProvider.overrideWithValue(settings),
          domainLoggerProvider.overrideWithValue(MockDomainLogger()),
          dayTaskNotesProvider.overrideWith((ref, day) => const {}),
        ],
      );
    });
    tearDown(() => providers.dispose());

    Future<void> show(WidgetTester tester, Widget page) async {
      tester.view
        ..physicalSize = _phone
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(page));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    TunnelView narrowed(
      TunnelFilterKind kind,
      String id,
    ) => (filter: TunnelFilter(kind, id), months: null);

    Set<String> memories(WidgetTester tester) => {
      for (final placed in layer(tester).scene.moments) placed.moment.id,
    };

    testWidgets('opens at its event', (tester) async {
      await show(
        tester,
        tunnel(
          view: (
            filter: const TunnelFilter(TunnelFilterKind.event, 'summit'),
            months: null,
          ),
        ),
      );
      final cards = layer(tester);
      final event = cards.scene.moments.singleWhere(
        (placed) => placed.moment.id == 'summit',
      );
      expect(event.tau, greaterThan(5));
      expect(cards.motion.tau, closeTo(event.tau, 0.5));
    });

    /// A life of four years: each with an event a month before its end, and one
    /// that is kept quiet.
    void livedLonger({List<int> fails = const []}) {
      when(() => year.life(any(), withPosts: any(named: 'withPosts')))
          .thenAnswer(
            (_) async => (
              first: penguinTunnelNow.subtract(const Duration(days: 1400)),
              years: const [2026, 2025, 2024, 2023],
            ),
          );
      for (final back in [1, 2, 3]) {
        when(() => year.load(any(), yearsBack: back)).thenAnswer((_) async {
          if (fails.contains(back)) throw StateError('damaged');
          final end = penguinTunnelNow.subtract(Duration(days: 364 * back));
          return TunnelSources(
            now: end,
            events: [
              for (final (id, days) in [('choir', 30), ('quiet', 60)])
                TunnelEventSource(
                  id: '$id-$back',
                  at: end.subtract(Duration(days: days)),
                  title: '$id $back',
                ),
            ],
            marks: {'quiet-$back': TunnelMark.quiet},
          );
        });
      }
    }

    testWidgets('flies through years that are not read yet, back to the first '
        'entry', (tester) async {
      livedLonger();
      await show(tester, tunnel());
      await tester.pumpAndSettle();
      // Fewer than two hard flicks away, so all of it is there.
      verify(() => year.load(any(), yearsBack: 3)).called(1);
      final motion = layer(tester).motion;
      final newest = motion.track!.steps.first;
      expect(motion.tau, newest.tau);
      expect(motion.track!.steps.last.id, 'choir-3');
      expect(motion.track!['quiet-3'], isNull);

      final rests = <double>[];
      for (var i = 0; i < 4; i++) {
        await tester.fling(
          find.byType(TimeTunnelPage),
          const Offset(0, 300),
          6000,
        );
        await tester.pumpAndSettle();
        rests.add(motion.step);
      }
      expect(rests.first, greaterThan(15));
      expect(motion.step, motion.track!.end);
      expect(find.text('choir 3').hitTestable(), findsOneWidget);
    });

    testWidgets('reads no further than the flight can get soon', (
      tester,
    ) async {
      livedLonger();
      final now = penguinTunnelNow;
      when(() => year.load(any())).thenAnswer(
        (_) async => TunnelSources(
          now: now,
          events: [
            for (var i = 0; i < 60; i++)
              TunnelEventSource(
                id: 'day-$i',
                at: now.subtract(Duration(days: 6 * i, hours: 1)),
                title: 'Day $i',
              ),
          ],
        ),
      );
      await show(tester, tunnel());
      await tester.pumpAndSettle();
      final motion = layer(tester).motion;
      expect(motion.track!.steps, hasLength(60));
      verifyNever(() => year.load(any(), yearsBack: 1));

      final stop = motion.track!.steps[15];
      motion.jumpToWeek(stop.tau);
      await tester.pumpAndSettle();
      verify(() => year.load(any(), yearsBack: 1)).called(1);
      // It moved nothing.
      expect(motion.step, stop.step);
      expect(motion.track!.nearest(motion.step).id, stop.id);
    });

    testWidgets(
      'has a stop for what was said on the day of an event only while '
      'it is narrowed',
      (tester) async {
        when(() => year.load(any())).thenAnswer(
          (_) async => penguinTunnelSources(checkIns: penguinCheckIns()),
        );
        Set<String> stops() => {
          for (final it in layer(tester).motion.track!.steps) it.id,
        };
        await show(tester, tunnel());
        final whole = stops();
        final points = {
          for (final it in layer(tester).scene.moments)
            if (it.isPoint && !it.moment.staysLight) it.moment.id,
        };
        expect(points, isNotEmpty);
        expect(whole.intersection(points), isEmpty);

        await tester.pumpWidget(
          app(tunnel(view: narrowed(TunnelFilterKind.person, 'pebble'))),
        );
        await tester.pumpAndSettle();
        expect(
          layer(tester).scene.moments.where((it) => it.isCrowded),
          isEmpty,
        );
      },
    );

    testWidgets('that was before the last one is read half a year ahead', (
      tester,
    ) async {
      livedLonger();
      final now = penguinTunnelNow;
      when(() => year.load(any())).thenAnswer(
        (_) async => TunnelSources(
          now: now,
          events: [
            for (var i = 0; i < 180; i++)
              TunnelEventSource(
                id: 'day-$i',
                at: now.subtract(Duration(days: 2 * i, hours: 1)),
                title: 'Day $i',
              ),
          ],
        ),
      );
      await show(tester, tunnel());
      final motion = layer(tester).motion..jumpToWeek(25);
      await tester.pumpAndSettle();
      verifyNever(() => year.load(any(), yearsBack: 1));

      motion.jumpToWeek(27);
      final (:tau, :cameraZ) = (tau: motion.tau, cameraZ: motion.cameraZ);
      await tester.pumpAndSettle();
      // All that the rail shows next, and the traveller stays where they are,
      // with more memories ahead than two hard flicks go through.
      expect(motion.stepsAhead, greaterThan(48));
      verify(() => year.load(any(), yearsBack: 1)).called(1);
      verifyNever(() => year.load(any(), yearsBack: 3));
      expect(motion.tau, tau);
      expect(motion.cameraZ, closeTo(cameraZ, 1e-9));
      expect(memories(tester), contains('choir-1'));
    });

    testWidgets('opens at an event of long ago', (tester) async {
      livedLonger();
      await show(
        tester,
        tunnel(
          view: (
            filter: const TunnelFilter(TunnelFilterKind.event, 'choir-3'),
            months: null,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final it = layer(tester);
      final event = it.scene.moments.singleWhere(
        (placed) => placed.moment.id == 'choir-3',
      );
      expect(event.tau, greaterThan(156));
      expect(it.motion.tau, closeTo(event.tau, 0.5));
      expect(find.text('choir 3'), findsWidgets);
    });

    testWidgets('that looks for a month it cannot get to opens at now', (
      tester,
    ) async {
      livedLonger(fails: [2]);
      final all = <void>[];
      await show(
        tester,
        tunnel(
          onShowAll: () => all.add(null),
          view: (
            filter: TunnelFilter.month(DateTime(2023, 11)),
            months: null,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(layer(tester).motion.step, 0);
      expect(layer(tester).scene.weekCount, 104);
      // Out of the dark again, with the way to all that is there.
      await tester.tap(find.byKey(const ValueKey('timeTunnelWiden')));
      expect(all, hasLength(1));
    });

    testWidgets('does not go to a year when something else was asked for '
        'meanwhile', (tester) async {
      livedLonger();
      final older = Completer<TunnelSources>();
      when(
        () => year.load(any(), yearsBack: 1),
      ).thenAnswer((_) => older.future);
      await show(tester, tunnel());
      await tester.tap(find.text('2025'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpWidget(
        app(
          tunnel(
            view: (
              filter: const TunnelFilter(TunnelFilterKind.event, 'liftoff'),
              months: null,
            ),
          ),
        ),
      );
      await tester.pump();
      older.complete(
        TunnelSources(
          now: penguinTunnelNow.subtract(const Duration(days: 364)),
        ),
      );
      await tester.pumpAndSettle();
      expect(layer(tester).motion.tau, lessThan(52));
      expect(layer(tester).motion.tau, isNot(0));
    });

    testWidgets('is not left in the dark when it is asked for something else '
        'on the way', (tester) async {
      livedLonger();
      final older = Completer<TunnelSources>();
      when(
        () => year.load(any(), yearsBack: 1),
      ).thenAnswer((_) => older.future);
      // Nothing came of it in the last year.
      await show(
        tester,
        tunnel(view: narrowed(TunnelFilterKind.project, 'long-ago')),
      );
      await tester.pumpWidget(app(tunnel()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      double dark() => tester
          .widgetList<FadeTransition>(find.byType(FadeTransition))
          .where((it) => it.child is ColoredBox)
          .single
          .opacity
          .value;
      expect(dark(), 0);

      // Through the dark and out of it works again.
      await tester.tap(find.text('2025'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(dark(), 1);
      older.complete(
        TunnelSources(
          now: penguinTunnelNow.subtract(const Duration(days: 364)),
        ),
      );
      await tester.pumpAndSettle();
      expect(dark(), 0);
    });

    testWidgets('is walked on into years that are not read yet', (
      tester,
    ) async {
      livedLonger();
      when(
        () => year.load(any()),
      ).thenAnswer((_) async => TunnelSources(now: penguinTunnelNow));
      tester.view
        ..physicalSize = _phone
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(tunnel(), still: true));
      await tester.pumpAndSettle();
      // The last year has none at all, so the one before is there already.
      final walked = [layer(tester).motion.focused!.id];
      for (var i = 0; i < 2; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pumpAndSettle();
        walked.add(layer(tester).motion.focused!.id);
      }
      expect(walked, ['choir-1', 'choir-2', 'choir-3']);
    });

    testWidgets('shows quiet memories for as long as it is open', (
      tester,
    ) async {
      livedLonger();
      await show(tester, tunnel());
      expect(layer(tester).motion.track!['quiet-1'], isNull);
      await tester.tap(find.byKey(const ValueKey('timeTunnelOptions')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show quiet memories'));
      await tester.pumpAndSettle();
      expect(layer(tester).motion.track!['quiet-1'], isNotNull);

      // The next visit starts without them, also while the year is still held.
      final held = providers.listen(tunnelYearControllerProvider, (_, _) {});
      await tester.pumpWidget(app(const SizedBox()));
      await tester.pumpWidget(app(tunnel()));
      await tester.pumpAndSettle();
      expect(
        layer(tester).scene.moments
            .singleWhere((it) => it.moment.id == 'quiet-1')
            .isPoint,
        isTrue,
      );
      held.close();
    });

    testWidgets('of a project opens where something last came of it, and holds '
        'only that', (tester) async {
      await show(
        tester,
        tunnel(view: narrowed(TunnelFilterKind.project, 'colony-talk')),
      );
      expect(memories(tester), {'colony-talk', 'rehearsal'});
      // It ended on October 10, ten weeks before now.
      expect(layer(tester).motion.tau, closeTo(10, 1));
      expect(find.text('Colony briefing'), findsWidgets);
    });

    for (final (:quiet, :opensAt) in [
      (quiet: ['ice-shelf', 'feast'], opensAt: 'seals'),
      // With no card to see, it still opens where something was.
      (
        quiet: ['ice-shelf', 'feast', 'seals', 'ridge', 'summit', 'stuck'],
        opensAt: 'ice-shelf',
      ),
    ]) {
      testWidgets('of a project opens at $opensAt with ${quiet.length} of its '
          'memories kept quiet', (tester) async {
        when(() => year.load(any())).thenAnswer(
          (_) async => penguinTunnelSources(
            marks: {for (final id in quiet) id: TunnelMark.quiet},
          ),
        );
        await show(
          tester,
          tunnel(view: narrowed(TunnelFilterKind.project, 'ice-shelf')),
        );
        final start = layer(tester).scene.moments.singleWhere(
          (it) => it.moment.id == opensAt,
        );
        expect(layer(tester).motion.tau, closeTo(start.tau, 0.3));
      });
    }
    testWidgets('of a month holds all of it and nothing else, opens on its '
        'last memory', (tester) async {
      TunnelView november(int month) =>
          (filter: TunnelFilter.month(DateTime(2026, month)), months: null);
      final all = <void>[];
      await show(
        tester,
        tunnel(view: november(11), onShowAll: () => all.add(null)),
      );
      final it = layer(tester);
      expect(it.scene.year.dayAt(it.motion.tau), DateTime(2026, 11, 29));
      expect(
        [for (final placed in it.scene.moments) placed.moment.at.month],
        everyElement(11),
      );
      expect(memories(tester), containsAll(['snow', 'feast']));
      // It never starts by itself.
      await tester.pump(const Duration(seconds: 5));
      expect(it.scene.year.dayAt(it.motion.tau), DateTime(2026, 11, 29));

      // Its weeks are whole already, so the one step out is all of it.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('timeTunnelPlaces')),
          matching: find.text('November 2026'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('timeTunnelWiden')));
      expect(all, hasLength(1));

      await show(tester, tunnel());

      // Also with the tunnel open already, and for one that is not over.
      await show(tester, tunnel(view: november(10)));
      expect(it.scene.year.dayAt(it.motion.tau).month, 10);
      await show(tester, tunnel(view: november(12)));
      expect(layer(tester).motion.step, 0);
    });

    testWidgets('leads to the pages of the months', (tester) async {
      final asked = <TunnelMonths>[];
      final way = find.byType(TunnelSwitch);
      final target = find.text('Months').last;
      await show(tester, tunnel(onMonths: asked.add));
      await tester.pumpAndSettle();
      await tester.tap(target);
      await show(
        tester,
        tunnel(
          view: (
            filter: TunnelFilter.month(DateTime(2026, 11)),
            months: null,
          ),
          onMonths: asked.add,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(target);
      expect(asked, [(year: 2026, month: null), (year: 2026, month: 11)]);

      await show(tester, tunnel());
      expect(way, findsNothing);
    });

    testWidgets('of a person opens at now, with how things are with '
        'them', (tester) async {
      await show(
        tester,
        tunnel(view: narrowed(TunnelFilterKind.person, 'pebble')),
      );
      expect(layer(tester).motion.step, 0);
      expect(memories(tester), isNot(contains('snow')));
      expect(
        find.descendant(
          of: find.byType(TunnelRestCard),
          matching: find.textContaining('The two of you, today'),
        ),
        findsOneWidget,
      );
      expect(atRest('Sings with you every week.'), findsOneWidget);
      expect(find.text('With Pebble'), findsOneWidget);
    });

    testWidgets('of a person leads on to planning the next time with '
        'them', (tester) async {
      await show(
        tester,
        tunnel(view: narrowed(TunnelFilterKind.person, 'pebble')),
      );
      final card = atRest('Sings with you every week.');
      // There is nothing to keep quiet about it.
      await tester.longPress(card);
      await tester.pump();
      verifyNever(() => year.setMark(any(), any()));
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(
        find.text('You sing together. The far floe is next.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Plan a meeting with Pebble'));
      await tester.pumpAndSettle();
      expect(planned, ['pebble']);
      expect(find.byType(TunnelOpenedCard), findsNothing);

      await tester.tap(card);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open person'));
      await tester.pumpAndSettle();
      expect(went, ['/people/pebble']);
    });

    testWidgets('widens by a week, then to everything, at the same '
        'date', (tester) async {
      var widened = 0;
      final view = narrowed(TunnelFilterKind.project, 'waddle');
      Widget page() => tunnel(view: view, onShowAll: () => widened++);
      await show(tester, page());
      final chip = find.byKey(const ValueKey('timeTunnelWiden'));
      Future<void> places() async {
        await tester.tap(find.byKey(const ValueKey('timeTunnelPlaces')));
        await tester.pumpAndSettle();
      }

      final ofLaunch = memories(tester);
      // The launch, in a week that held a dinner too.
      comeTo(tester, 'liftoff');
      await tester.pumpAndSettle();
      final at = layer(tester).motion.tau;

      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(memories(tester), {...ofLaunch, 'dinner'});
      expect(layer(tester).motion.tau, closeTo(at, 0.01));
      expect(widened, 0);
      await places();
      expect(
        find.descendant(
          of: find.byType(TunnelTrail),
          matching: find.text('That week'),
        ),
        findsOneWidget,
      );

      // One step back on the trail is only the project again.
      await tester.tap(
        find.descendant(
          of: find.byType(TunnelTrail),
          matching: find.text('Project Waddle'),
        ),
      );
      await tester.pumpAndSettle();
      expect(memories(tester), ofLaunch);

      await tester.tap(chip);
      await tester.pumpAndSettle();
      await tester.tap(chip);
      expect(widened, 1);
      await show(tester, tunnel());
      expect(chip, findsNothing);
      expect(memories(tester), containsAll([...ofLaunch, 'snow']));
      expect(layer(tester).motion.tau, closeTo(at, 0.01));
    });

    testWidgets('changes with a name on a card, stays at the date, and keeps '
        'the way there', (tester) async {
      TunnelFilter? asked;
      final all = <void>[];
      Widget page(TunnelFilter? filter) => tunnel(
        view: (filter: filter, months: null),
        onFilter: (it) => asked = it,
        onShowAll: () => all.add(null),
      );
      await show(
        tester,
        page(const TunnelFilter(TunnelFilterKind.person, 'pebble')),
      );
      final feast = layer(tester).scene.moments.singleWhere(
        (it) => it.moment.id == 'feast',
      );
      layer(tester).motion.jumpTo(feast);
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('timeTunnelWiden')));
      await tester.pumpAndSettle();
      final at = layer(tester).motion.tau;
      layer(tester).onOpen(feast);
      await tester.pumpAndSettle();
      final card = find.byType(TunnelOpenedCard);
      // What it is narrowed to already is no way to go.
      expect(
        find.descendant(of: card, matching: find.text('Pebble')),
        findsNothing,
      );
      await tester.tap(
        find.descendant(of: card, matching: find.text('Ice shelf expedition')),
      );
      await tester.pumpAndSettle();
      expect(card, findsNothing);
      expect(
        asked,
        const TunnelFilter(TunnelFilterKind.project, 'ice-shelf'),
      );

      await show(tester, page(asked));
      expect(layer(tester).motion.tau, closeTo(at, 0.01));
      await tester.tap(find.byKey(const ValueKey('timeTunnelPlaces')));
      await tester.pumpAndSettle();
      final trail = find.byType(TunnelTrail);
      // The week was one of the view before.
      expect(
        find.descendant(of: trail, matching: find.text('That week')),
        findsNothing,
      );
      List<String> steps() => [
        for (final step in tester.widget<TunnelTrail>(trail).steps) step.name,
      ];
      expect(steps(), ['Pebble', 'Ice shelf expedition']);
      await tester.tap(
        find.descendant(of: trail, matching: find.text('Pebble')),
      );
      await tester.pumpAndSettle();
      expect(asked?.id, 'pebble');
      // Back at a step, what came after it is gone.
      await show(tester, page(asked));
      await tester.tap(find.byKey(const ValueKey('timeTunnelPlaces')));
      await tester.pumpAndSettle();
      expect(steps(), ['Pebble']);
      await tester.tap(find.descendant(of: trail, matching: find.text('All')));
      expect(all, hasLength(1));
    });

    testWidgets('asked for from elsewhere starts where it starts, not at the '
        'old date', (tester) async {
      await show(tester, tunnel());
      layer(tester).motion.jumpToWeek(30);
      await tester.pump();
      await show(
        tester,
        tunnel(view: narrowed(TunnelFilterKind.person, 'pebble')),
      );
      expect(layer(tester).motion.step, 0);
      layer(tester).motion.jumpToWeek(30);
      await tester.pump();
      await show(
        tester,
        tunnel(view: narrowed(TunnelFilterKind.project, 'colony-talk')),
      );
      expect(layer(tester).motion.tau, closeTo(10, 1));
    });

    testWidgets('that changes to an event goes there', (
      tester,
    ) async {
      await show(tester, tunnel());
      expect(layer(tester).motion.step, 0);
      await show(
        tester,
        tunnel(
          view: (
            filter: const TunnelFilter(TunnelFilterKind.event, 'summit'),
            months: null,
          ),
        ),
      );
      expect(layer(tester).motion.tau, greaterThan(5));
    });

    testWidgets('of an event shows all that is told of it, and leads to '
        'each', (tester) async {
      when(
        () => year.loadAround('liftoff'),
      ).thenAnswer((_) async => penguinAround());
      await show(
        tester,
        tunnel(view: narrowed(TunnelFilterKind.event, 'liftoff')),
      );
      expect(memories(tester), {
        'liftoff',
        'plan',
        'report',
        'memo',
      });
      expect(find.text('Around Liftoff'), findsOneWidget);
      final cards = layer(tester);
      final event = cards.scene.moments.singleWhere(
        (placed) => placed.moment.id == 'liftoff',
      );
      expect(cards.motion.tau, closeTo(event.tau, 0.5));
      final report = cards.scene.moments.singleWhere(
        (placed) => placed.moment.id == 'report',
      );
      cards.onOpen(report);
      await tester.pumpAndSettle();
      expect(find.text('Report · May 14, 2026'), findsOneWidget);
      await tester.tap(find.text('Open the report'));
      expect(went, ['/events/liftoff/report/report']);
    });

    testWidgets('of a category says which one, with its sign', (tester) async {
      await show(
        tester,
        tunnel(view: narrowed(TunnelFilterKind.category, 'colony')),
      );
      final chip = find.byKey(const ValueKey('timeTunnelPlaces'));
      for (final inside in [
        find.text('Colony'),
        find.byIcon(LottiIcons.category),
      ]) {
        expect(find.descendant(of: chip, matching: inside), findsOneWidget);
      }
      expect(memories(tester), isNot(contains('market')));
    });

    testWidgets('of something that is gone has no name to show', (
      tester,
    ) async {
      await show(
        tester,
        tunnel(view: narrowed(TunnelFilterKind.person, 'nobody')),
      );
      expect(find.byKey(const ValueKey('timeTunnelWiden')), findsNothing);
    });
  });
}
