import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/state/day_log_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_task_notes_provider.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_scene.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_goal.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/repository/time_tunnel_repository.dart';
import 'package:lotti/features/time_tunnel/repository/tunnel_goal_reader.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_motion_controller.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_year_controller.dart';
import 'package:lotti/features/time_tunnel/ui/time_tunnel_page.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_cards.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';
import 'package:lotti/widgets/map/map_tiles.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/test_app.dart';
import '../../mocks/mocks.dart';
import '../goals/helpers/goal_task_fixtures.dart';
import 'test_utils.dart';

class _MockRepository extends Mock implements TimeTunnelRepository;

class _MockGoals extends Mock implements TunnelGoalReader;

/// Phone and desktop, the latter as it is beside the sidebar.
const flightPhone = Size(390, 844);
const flightDesktop = Size(960, 800);

TunnelEventSource _event(
  DateTime at,
  String title, {
  String? cue,
  String category = 'colony',
  String? person,
  double stars = 3,
}) => TunnelEventSource(
  id: title,
  at: at,
  title: title,
  oneLiner: cue,
  categoryId: category,
  personIds: [?person],
  stars: stars,
);

/// What the penguins kept of the years before: the last one of them is the day
/// it all begins.
final List<TunnelEventSource> _older = [
  _event(
    DateTime(2025, 11, 29, 18),
    'Night market on the ice',
    cue: 'Pebble bargained for a lamp nobody needed.',
    person: 'pebble',
    stars: 5,
  ),
  _event(
    DateTime(2025, 10, 8, 20),
    'Open-air cinema',
    cue: 'The film broke twice and nobody minded.',
  ),
  _event(
    DateTime(2025, 8, 14, 10),
    'New harbor opens',
    cue: 'Everyone wanted to be the first across.',
  ),
  _event(DateTime(2025, 7, 2, 6), 'Four in the water before six'),
  _event(
    DateTime(2025, 3, 19, 14),
    'The long slope, first try',
    cue: 'Two bruises and one record.',
    person: 'flaps',
    stars: 4,
  ),
  _event(
    DateTime(2025, 1, 25, 12),
    'Lunch for thirty',
    cue: 'The soup was gone in ten minutes.',
  ),
  _event(
    DateTime(2024, 11, 15, 9),
    'The old scrubber, first repair',
    cue: 'It held for two years.',
  ),
  _event(
    DateTime(2024, 9, 28, 15),
    'Sir Flaps-a-Lot moves next door',
    cue: 'With one suitcase and an accordion case.',
    person: 'flaps',
    stars: 5,
  ),
  _event(
    DateTime(2024, 4, 21, 11),
    'Garden dome, opening day',
    cue: 'It smelled of earth.',
  ),
];

/// The tunnel page with the flight, over the real controller and three years of
/// the penguins, of which the two older ones are read as the traveller comes
/// near.
ThemeData? flightTheme;

class FlightBench {
  new({
    TunnelView view = tunnelWholeYear,
    this.size = flightPhone,
    this.isStill = false,
    this.isSpoken = false,
    this.textScale = 1,
    this.photoOf,
    this.placeOf,
    this.placesOf,
    this.loadTile,
    List<DayLogEntry> dayLog = const [],
    this.insets = EdgeInsets.zero,
    this.locale,
    this.showsFilter = true,
    this.canClose = true,
    Map<String, String> stored = const {},
    List<TunnelEventSource>? older,
    DateTime? first,
    List<TunnelCheckInSource>? checkIns,
    TunnelSources Function()? lastYear,
    List<Override> overrides = const [],
  }) : _view = ValueNotifier(view) {
    registerFallbackValue(DateTime(2026));
    registerFallbackValue(TunnelMark.none);
    registerFallbackValue(TunnelPosts.all);
    final past = older ?? _older;
    TunnelSources withPhotos(TunnelSources it) => TunnelSources(
      now: it.now,
      categories: it.categories,
      projects: it.projects,
      people: it.people,
      events: [
        for (final event in it.events)
          TunnelEventSource(
            id: event.id,
            at: event.at,
            title: event.title,
            projectId: event.projectId,
            categoryId: event.categoryId,
            personIds: event.personIds,
            oneLiner: event.oneLiner,
            summary: event.summary,
            mediaCount: event.mediaCount,
            stars: event.stars,
            novelty: event.novelty,
            intensity: event.intensity,
            color: event.color,
            until: event.until,
            postPlaces: event.postPlaces,
            photoPath: photoOf?.call(event.id) ?? event.photoPath,
            places:
                placesOf?.call(event.id) ??
                (placeOf == null ? event.places : [?placeOf?.call(event.id)]),
          ),
      ],
      checkIns: it.checkIns,
      goal: it.goal,
      goalByDay: it.goalByDay,
      daySeconds: it.daySeconds,
      marks: it.marks,
    );
    when(() => repository.load(any())).thenAnswer(
      (_) async => withPhotos(
        lastYear?.call() ??
            penguinTunnelSources(checkIns: checkIns ?? penguinCheckIns()),
      ),
    );
    final now = penguinTunnelSources();
    for (final back in [1, 2]) {
      when(() => repository.load(any(), yearsBack: back)).thenAnswer((_) async {
        final end = penguinTunnelNow.subtract(Duration(days: 364 * back));
        final start = end.subtract(const Duration(days: 364));
        return withPhotos(
          TunnelSources(
            now: end,
            categories: now.categories,
            people: now.people,
            events: [
              for (final event in past)
                if (event.at.isBefore(end) && !event.at.isBefore(start)) event,
            ],
            daySeconds: {
              for (final event in past)
                if (event.at.isBefore(end) && !event.at.isBefore(start))
                  DateTime(event.at.year, event.at.month, event.at.day): const {
                    'colony': 5 * 3600,
                    'habitat': 2 * 3600,
                  },
            },
          ),
        );
      });
    }
    when(() => repository.life(any(), posts: any(named: 'posts'))).thenAnswer(
      (_) async => (
        first: first ?? past.lastOrNull?.at,
        years: {
          2026,
          for (final event in past) event.at.year,
        }.toList(),
      ),
    );
    when(() => repository.loadDay(any())).thenAnswer((_) async => const []);
    when(() => repository.loadAround(any())).thenAnswer((_) async => null);
    when(
      () => repository.setMark(any(), any()),
    ).thenAnswer((_) async => true);
    final goals = _MockGoals();
    when(() => goals.read(any(), any())).thenAnswer(
      (_) async => (goal: const TunnelGoal(), byDay: const <DateTime, num>{}),
    );
    when(goals.choices).thenAnswer(
      (_) async => [goalTestEntry('run', title: 'Run on the ice')],
    );
    when(() => settings.itemByKey(any())).thenAnswer(
      (call) async => stored[call.positionalArguments.first],
    );
    when(
      () => settings.saveSettingsItem(any(), any()),
    ).thenAnswer((_) async => 1);
    final notifications = MockUpdateNotifications();
    when(
      () => notifications.updateStream,
    ).thenAnswer((_) => const Stream.empty());
    container = ProviderContainer(
      overrides: [
        updateNotificationsProvider.overrideWithValue(notifications),
        timeTunnelRepositoryProvider.overrideWithValue(repository),
        loggingServiceProvider.overrideWithValue(MockLoggingService()),
        tunnelGoalReaderProvider.overrideWithValue(goals),
        settingsDbProvider.overrideWithValue(settings),
        domainLoggerProvider.overrideWithValue(MockDomainLogger()),
        dayLogProvider.overrideWith((ref, _) => dayLog),
        mapTilesProvider.overrideWith((ref, brightness) {
          final tiles = MapTiles(
            loadTile ?? (_) => throw const SocketException('offline'),
            MockDomainLogger(),
            MapColors.of(brightness),
          );
          ref.onDispose(tiles.dispose);
          return tiles;
        }),
        dayTaskNotesProvider.overrideWith((ref, day) => const {}),
        ...overrides,
      ],
    );
  }

  final ValueNotifier<TunnelView> _view;
  TunnelView get view => _view.value;
  final Size size;
  final bool isStill;
  final bool isSpoken;
  final double textScale;
  final String? Function(String id)? photoOf;
  final Geolocation? Function(String id)? placeOf;

  /// The same for events that were at more than one place.
  final List<Geolocation> Function(String id)? placesOf;

  /// The map server. There is no connection without it.
  final Future<Uint8List> Function(String url)? loadTile;
  final EdgeInsets insets;
  final Locale? locale;

  /// Whether the page can narrow itself to something else.
  final bool showsFilter;

  /// Whether it is a page of its own, not a tab.
  final bool canClose;
  final TimeTunnelRepository repository = _MockRepository();
  final MockSettingsDb settings = MockSettingsDb();
  late final ProviderContainer container;

  /// Where the page was asked to lead, and how often to close.
  final List<String> went = [];
  int closed = 0;

  Widget get _app => UncontrolledProviderScope(
    container: container,
    child: makeTestableWidget2(
      ValueListenableBuilder(
        valueListenable: _view,
        builder: (context, view, _) => TimeTunnelPage(
          view: view,
          goTo: (path) =>
              () => went.add(path),
          onClose: canClose ? () => closed++ : null,
          // As the router does it.
          onShowAll: () => _view.value = tunnelWholeYear,
          onFilter: showsFilter
              ? (filter) => _view.value = (filter: filter, months: null)
              : null,
          onMonths: (_) {},
        ),
      ),
      locale: locale,
      theme: flightTheme,
      mediaQueryData: MediaQueryData(
        size: size,
        padding: insets,
        disableAnimations: isStill,
        accessibleNavigation: isSpoken,
        textScaler: TextScaler.linear(textScale),
      ),
    ),
  );

  Future<void> pump(WidgetTester tester) async {
    tester.view
      ..physicalSize = size * tester.view.devicePixelRatio
      ..devicePixelRatio = tester.view.devicePixelRatio;
    addTearDown(tester.view.reset);
    addTearDown(container.dispose);
    await tester.pumpWidget(_app);
    await tester.pumpAndSettle();
  }

  TunnelCardLayer _layer(WidgetTester tester) =>
      tester.widget(find.byType(TunnelCardLayer));

  TunnelMotionController motion(WidgetTester tester) => _layer(tester).motion;

  TunnelScene scene(WidgetTester tester) => _layer(tester).scene;

  /// The title of the memory in focus.
  String focus(WidgetTester tester) {
    final id = motion(tester).focused!.id;
    return scene(
      tester,
    ).moments.firstWhere((it) => it.moment.id == id).moment.title;
  }

  /// Flies to the oldest memory of all, however much has been read.
  Future<void> toTheBeginning(WidgetTester tester) async {
    String? at;
    while (at != motion(tester).focused!.id) {
      at = motion(tester).focused!.id;
      motion(tester).flyTo(motion(tester).track!.steps.last.id);
      await tester.pumpAndSettle();
    }
  }
}
