/// Deterministic manual screenshots of the Spotify history import: where it
/// begins, what it says about a history before it stores anything, and the
/// songs of a day — at phone and desktop sizes, light and dark.
///
/// Opt in with `LOTTI_SCREENSHOT_DIR=<external-dir>`; generated PNGs are never
/// committed here.
library;

import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/listen_data.dart';
import 'package:lotti/features/daily_os_next/logic/day_log.dart';
import 'package:lotti/features/daily_os_next/state/day_log_provider.dart';
import 'package:lotti/features/daily_os_next/state/day_task_notes_provider.dart';
import 'package:lotti/features/daily_os_next/ui/widgets/day_log_view.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/social_import/service/zip_picker.dart';
import 'package:lotti/features/social_import/state/spotify_import_controller.dart';
import 'package:lotti/features/social_import/ui/pages/spotify_import_page.dart';
import 'package:lotti/features/social_import/ui/widgets/posts_per_year_chart.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/widgets/map/map_tiles.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../classes/listen_fixtures.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../../daily_os_next/day_log_fixtures.dart';
import '../../daily_os_next/screenshot_harness.dart';
import '../social_import_fakes.dart';
import '../spotify_fixtures.dart';

/// Plays per year since the penguin joined.
const _playsPerYear = [812, 2140, 3388, 4120, 3951, 4460, 5215, 6018, 5530];

/// Songs of invented bands, whose names are the same in every language.
const _songs = [
  ('Thin Ice', 'The Emperors'),
  ('Long Way to the Water', 'Adélie & the Drift'),
  ('Midnight Sun', 'The Emperors'),
  ('Krill Season', 'Rockhopper Parade'),
  ('Slow Glacier', 'Macaroni Quartet'),
];

DayLogEntry _sitting(int hour, Iterable<(String, String)> songs) =>
    DayLogEntry.listening([
      for (final (index, (title, artist)) in songs.indexed)
        listenEntry(
          id: 'song-$hour-$index',
          at: logAt(hour, 4 * index),
          data: ListenData(
            title: title,
            artist: artist,
            uri: 'spotify:track:$hour$index',
          ),
        ),
    ]);

void main() {
  if (!screenshotCaptureEnabled) {
    test(
      'spotify import manual screenshot harness (opt-in)',
      () {},
      skip: 'Set LOTTI_SCREENSHOT_DIR to capture manual screenshots.',
    );
    return;
  }

  setUpAll(loadScreenshotFonts);
  setUp(() async {
    final cache = MockEntitiesCacheService();
    when(() => cache.getCategoryById(any())).thenReturn(null);
    when(() => cache.showPrivateEntries).thenReturn(true);
    await setUpTestGetIt(
      additionalSetup: () => getIt
        ..registerSingleton<UserActivityService>(UserActivityService())
        ..registerSingleton<EntitiesCacheService>(cache),
    );
  });
  tearDown(tearDownTestGetIt);

  for (final device in [proDevice, desktopDevice]) {
    for (final brightness in Brightness.values) {
      final viewport = device.isPhone ? 'mobile' : 'desktop';

      Future<void> show(
        WidgetTester tester,
        Widget page,
        List<Override> overrides,
      ) async {
        applyScreenshotDevice(tester, device);
        await tester.pumpWidget(
          RepaintBoundary(
            key: screenshotBoundaryKey,
            child: makeTestableWidgetNoScroll(
              page,
              theme: brightness == Brightness.dark
                  ? DesignSystemTheme.dark()
                  : DesignSystemTheme.light(),
              locale: manualScreenshotLocale,
              overrides: overrides,
            ),
          ),
        );
        await settleFrames(tester);
      }

      Future<void> capture(WidgetTester tester, String surface) =>
          captureScreenshot(
            tester,
            'spotify_import_${surface}_${viewport}_${brightness.name}',
            subdir: 'manual',
          );

      testWidgets('$viewport spotify import — ${brightness.name}', (
        tester,
      ) async {
        await show(tester, const SpotifyImportPage(), [
          zipPickerProvider.overrideWithValue(
            FakeZipPicker()
              ..next = [zip('my_spotify_data.zip', bytes: 18300000)],
          ),
          spotifyImportServiceProvider.overrideWithValue(
            FakeSpotifyImportService(),
          ),
          spotifyHistoryReaderProvider.overrideWithValue(
            (_) async => spotifyHistory(
              [
                for (final (year, count) in _playsPerYear.indexed)
                  for (var i = 0; i < count; i++)
                    spotifyPlay(
                      DateTime(
                        2016 + year,
                      ).add(Duration(minutes: i * 500000 ~/ count)),
                    ),
              ],
              short: 6213,
              unnamed: 41,
            ),
          ),
        ]);
        final messages = tester
            .element(find.byType(SpotifyImportPage))
            .messages;
        expect(find.text(messages.spotifyImportStep2Title), findsOneWidget);
        expect(find.text(messages.socialImportChooseFiles), findsOneWidget);
        await capture(tester, 'start');

        await ProviderScope.containerOf(
          tester.element(find.byType(SpotifyImportPage)),
        ).read(spotifyImportControllerProvider.notifier).chooseFiles();
        await settleFrames(tester);
        final plays = _playsPerYear.sum;
        expect(find.text('my_spotify_data.zip'), findsOneWidget);
        expect(find.text(messages.spotifyImportCount(plays)), findsOneWidget);
        expect(find.byType(PostsPerYearChart), findsOneWidget);
        expect(
          find.byType(DesignSystemChip),
          findsNWidgets(_playsPerYear.length),
        );
        expect(find.text(messages.spotifyImportStart(plays)), findsOneWidget);
        await capture(tester, 'preview');
      });

      testWidgets('$viewport songs of a day — ${brightness.name}', (
        tester,
      ) async {
        await show(tester, Scaffold(body: DayLogView(date: logDay)), [
          dayLogProvider.overrideWith(
            (ref, _) => [
              _sitting(9, _songs),
              DayLogEntry(
                logNote(
                  'swim',
                  logAt(16),
                  manualScreenshotText(
                    en: 'Swam out to the second floe and back.',
                    de: 'Zur zweiten Scholle geschwommen und zurück.',
                    fr: 'Nagé jusqu’à la deuxième banquise et retour.',
                    it: 'A nuoto fino al secondo lastrone e ritorno.',
                    es: 'Nadé hasta el segundo témpano y volví.',
                    cs: 'Plavání k druhé kře a zpátky.',
                    nl: 'Naar de tweede ijsschots gezwommen en terug.',
                    ro: 'Înot până la al doilea sloi și înapoi.',
                    pt: 'Nadei até ao segundo bloco de gelo e voltei.',
                    da: 'Svømmede ud til den anden isflage og tilbage.',
                    sv: 'Simmade ut till det andra isflaket och tillbaka.',
                  ),
                ),
              ),
              _sitting(19, _songs.skip(2).take(2)),
            ],
          ),
          dayTaskNotesProvider.overrideWith((ref, _) => const {}),
          mapTilesProvider.overrideWith((ref, _) {
            final tiles = MapTiles(
              (_) => throw const SocketException('offline'),
              MockDomainLogger(),
            );
            ref.onDispose(tiles.dispose);
            return tiles;
          }),
        ]);
        expect(find.textContaining('Thin Ice'), findsWidgets);
        await capture(tester, 'day');
      });
    }
  }
}
