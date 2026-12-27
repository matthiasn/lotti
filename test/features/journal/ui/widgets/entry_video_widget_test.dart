import 'dart:async';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/audio_player_state.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/journal/ui/widgets/collapsible_body.dart';
import 'package:lotti/features/journal/ui/widgets/entry_video_widget.dart';
import 'package:lotti/features/journal/ui/widgets/video_thumbnail.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/media/open_video.dart';
import 'package:lotti/providers/audio_player_controller.dart';
import 'package:lotti/utils/platform.dart' as platform;
import 'package:lotti/utils/video_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_video.dart';
import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';

class _Audio extends AudioPlayerController {
  int pauses = 0;

  @override
  AudioPlayerState build() => const AudioPlayerState();

  @override
  Future<void> pause() async => pauses++;

  void startPlaying() =>
      state = state.copyWith(status: AudioPlayerStatus.playing);
}

void main() {
  const surface = Key('surface');
  late Directory folder;
  late List<FakeVideoPlayer> players;
  late _Audio audio;

  setUpAll(registerAllFallbackValues);

  setUp(() async {
    folder = Directory.systemTemp.createTempSync('entry_video');
    players = [];
    audio = _Audio();
    await setUpTestGetIt(
      additionalSetup: () => getIt.registerSingleton<Directory>(folder),
    );
  });

  tearDown(() async {
    await OpenVideo.close();
    await tearDownTestGetIt();
    folder.deleteSync(recursive: true);
  });

  Future<void> show(
    WidgetTester tester,
    Widget child, {
    Player Function()? makePlayer,
  }) async {
    await tester.pumpWidget(
      makeTestableWidget(
        child,
        overrides: [
          audioPlayerControllerProvider.overrideWith(() => audio),
          playerFactoryProvider.overrideWithValue(
            makePlayer ??
                () {
                  players.add(FakeVideoPlayer());
                  return players.last;
                },
          ),
          videoSurfaceProvider.overrideWithValue(
            (Player _) => const ColoredBox(key: surface, color: Colors.blue),
          ),
          videoPosterMakerProvider.overrideWithValue((_) async {}),
        ],
      ),
    );
    await tester.pump();
  }

  Future<void> play(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('Play video').first);
    await tester.pump();
  }

  JournalVideo onDevice(String id) {
    final video = testVideo(id);
    putVideoFile(video);
    return video;
  }

  testWidgets('a video that is not here says so and offers no play button', (
    tester,
  ) async {
    await show(tester, EntryVideoWidget(testVideo('away')));

    expect(find.textContaining("isn't on this device yet"), findsOneWidget);
    expect(find.bySemanticsLabel('Play video'), findsNothing);
    // Lets the file watcher's bounded poll run out.
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('a tap plays the file in place and pauses a recording', (
    tester,
  ) async {
    final video = onDevice('fjord');
    await show(tester, EntryVideoWidget(video));
    expect(find.text('00:08'), findsOneWidget);
    expect(find.byKey(surface), findsNothing);

    await play(tester);

    expect(players.single.opened, [getFullVideoPath(video)]);
    expect(find.byKey(surface), findsOneWidget);
    expect(audio.pauses, 1);
    expect(find.bySemanticsLabel('Pause video'), findsOneWidget);
    expect(find.text('00:00 / 00:08'), findsNothing);
  });

  testWidgets('a tap on the playing video pauses it and shows the controls', (
    tester,
  ) async {
    await show(tester, EntryVideoWidget(onDevice('fjord')));
    await play(tester);

    await tester.tap(find.bySemanticsLabel('Pause video'));
    await tester.pump();

    expect(players.single.isPlaying, isFalse);
    expect(find.text('00:00 / 00:08'), findsOneWidget);

    await players.single.seek(const Duration(seconds: 5));
    await tester.pump();
    expect(find.text('00:05 / 00:08'), findsOneWidget);
  });

  testWidgets('the pointer over a playing video shows its controls', (
    tester,
  ) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    await show(tester, EntryVideoWidget(onDevice('fjord')));
    await play(tester);
    expect(find.text('00:00 / 00:08'), findsNothing);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.byKey(surface)));
    await tester.pump();

    expect(find.text('00:00 / 00:08'), findsOneWidget);
  });

  for (final (name, poster) in [
    ('without a preview picture', null),
    ('whose preview picture is damaged', [1, 2, 3]),
  ]) {
    testWidgets('a video $name still plays', (tester) async {
      final video = testVideo('bare');
      final path = putVideoFile(video, poster: false);
      if (poster != null) {
        File(videoPosterPath(path)).writeAsBytesSync(poster);
      }
      await tester.runAsync(() async {
        await show(tester, EntryVideoWidget(video));
        if (poster == null) return;
        final failed = Completer<void>();
        tester
            .widget<Image>(find.byType(Image))
            .image
            .resolve(ImageConfiguration.empty)
            .addListener(
              ImageStreamListener(
                (_, _) {},
                onError: (_, _) => failed.complete(),
              ),
            );
        await failed.future;
      });
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byType(RawImage), findsNothing);
      expect(tester.getSize(find.byType(EntryVideoWidget)).height, isPositive);
      await play(tester);
      expect(players.single.isPlaying, isTrue);
    });
  }

  testWidgets('starting a second video closes the first', (tester) async {
    await show(
      tester,
      Column(
        children: [
          for (final id in ['one', 'two'])
            SizedBox(width: 300, child: EntryVideoWidget(onDevice(id))),
        ],
      ),
    );
    await play(tester);
    // The first now says "Pause", so the next "Play" is the second video.
    await play(tester);

    expect(players, hasLength(2));
    expect(players.first.disposed, isTrue);
    expect(players.last.isPlaying, isTrue);
    expect(find.byKey(surface), findsOneWidget);
  });

  testWidgets('folding the entry away pauses the video', (tester) async {
    final video = onDevice('fjord');
    final collapsed = ValueNotifier(false);
    addTearDown(collapsed.dispose);
    await show(
      tester,
      ValueListenableBuilder(
        valueListenable: collapsed,
        builder: (_, value, _) => CollapsibleBody(
          isCollapsed: value,
          child: EntryVideoWidget(video),
        ),
      ),
    );
    await play(tester);

    collapsed.value = true;
    await tester.pump();

    expect(players.single.isPlaying, isFalse);
    expect(players.single.disposed, isFalse);
  });

  testWidgets('a recording that starts pauses the video', (tester) async {
    await show(tester, EntryVideoWidget(onDevice('fjord')));
    await play(tester);

    audio.startPlaying();
    await tester.pump();

    expect(players.single.isPlaying, isFalse);
  });

  testWidgets('going on with the video pauses the recording again', (
    tester,
  ) async {
    await show(tester, EntryVideoWidget(onDevice('fjord')));
    await play(tester);
    audio.startPlaying();
    // One frame for the video to hear of it, one for its button.
    await tester.pump();
    await tester.pump();
    expect(audio.pauses, 1);

    await play(tester);

    expect(players.single.isPlaying, isTrue);
    expect(audio.pauses, 2);
  });

  testWidgets('leaving the entry closes the player', (tester) async {
    await show(tester, EntryVideoWidget(onDevice('fjord')));
    await play(tester);

    await show(tester, const SizedBox());

    expect(players.single.disposed, isTrue);
  });

  testWidgets('a video the server would not take says it stays here', (
    tester,
  ) async {
    final video = onDevice('large');
    File(staysHereMarkerPath(getFullVideoPath(video))).writeAsStringSync('1');

    await show(tester, EntryVideoWidget(video));

    expect(find.textContaining('stays on this device.'), findsOneWidget);
    expect(find.bySemanticsLabel('Play video'), findsOneWidget);
  });

  testWidgets('says so too when that is found out while the entry is open', (
    tester,
  ) async {
    final video = onDevice('large');
    await show(tester, EntryVideoWidget(video));
    expect(find.textContaining('stays on this device.'), findsNothing);

    File(staysHereMarkerPath(getFullVideoPath(video))).writeAsStringSync('1');
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.textContaining('stays on this device.'), findsOneWidget);
  });

  testWidgets('no longer says so once the server takes the video', (
    tester,
  ) async {
    final video = onDevice('large');
    final marker = File(staysHereMarkerPath(getFullVideoPath(video)))
      ..writeAsStringSync('1');
    await show(tester, EntryVideoWidget(video));
    // In a test run the watcher looks again on every build anyway.
    platform.isTestEnv = false;
    addTearDown(() => platform.isTestEnv = true);

    marker.deleteSync();
    await show(tester, EntryVideoWidget(video));

    expect(find.textContaining('stays on this device.'), findsNothing);
  });

  testWidgets('a file that never gives a picture says it cannot be played', (
    tester,
  ) async {
    await show(tester, EntryVideoWidget(onDevice('broken')));
    await play(tester);

    players.single.fail();
    await tester.pump();

    expect(find.text("This video can't be played."), findsOneWidget);
    expect(players.single.disposed, isTrue);
  });

  testWidgets('a fault while the picture is there does not stop the video', (
    tester,
  ) async {
    await show(tester, EntryVideoWidget(onDevice('fjord')));
    await play(tester);

    players.single
      ..width = 960
      ..fail();
    await tester.pump();

    expect(find.text("This video can't be played."), findsNothing);
    expect(players.single.isPlaying, isTrue);
  });

  testWidgets('full screen shows the same video, Escape leaves it playing', (
    tester,
  ) async {
    await show(tester, EntryVideoWidget(onDevice('fjord')));
    await play(tester);
    await tester.tap(find.bySemanticsLabel('Pause video'));
    await tester.pump();

    await tester.tap(find.byTooltip('Full screen'));
    await tester.pumpAndSettle();
    expect(find.byKey(surface), findsNWidgets(2));
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(players.single.isPlaying, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.byKey(surface), findsOneWidget);
    expect(players.single.isPlaying, isTrue);
    expect(players.single.disposed, isFalse);
  });

  testWidgets('the button that opened full screen also leaves it', (
    tester,
  ) async {
    await show(tester, EntryVideoWidget(onDevice('fjord')));
    await play(tester);
    await tester.tap(find.bySemanticsLabel('Pause video'));
    await tester.pump();
    await tester.tap(find.byTooltip('Full screen'));
    await tester.pumpAndSettle();
    expect(find.byKey(surface), findsNWidgets(2));

    await tester.tap(find.byTooltip('Exit full screen'));
    await tester.pumpAndSettle();

    expect(find.byKey(surface), findsOneWidget);
  });

  group('on Linux, where mpv must not turn a picture itself', () {
    late MockNativePlayer native;

    setUp(() {
      native = MockNativePlayer();
      when(() => native.setProperty(any(), any())).thenAnswer((_) async {});
      final before = platform.isLinux;
      platform.isLinux = true;
      addTearDown(() => platform.isLinux = before);
    });

    testWidgets('mpv is told so before the video opens', (tester) async {
      final player = FakeVideoPlayer();
      when(() => player.platform).thenReturn(native);
      players.add(player);
      await show(
        tester,
        EntryVideoWidget(onDevice('fjord')),
        makePlayer: () => player,
      );
      await play(tester);

      verifyInOrder([
        () => native.setProperty('video-rotate', 'no'),
        () => player.open(any(), play: any(named: 'play')),
      ]);
    });

    testWidgets('a recording that starts before the video opens keeps it '
        'paused', (tester) async {
      final ready = Completer<void>();
      when(
        () => native.setProperty(any(), any()),
      ).thenAnswer((_) => ready.future);
      final player = FakeVideoPlayer();
      when(() => player.platform).thenReturn(native);
      await show(
        tester,
        EntryVideoWidget(onDevice('fjord')),
        makePlayer: () => player,
      );
      await play(tester);

      await OpenVideo.pause();
      ready.complete();
      await tester.pump();

      expect(player.opened, hasLength(1));
      expect(player.isPlaying, isFalse);
    });

    testWidgets('leaving before the video opens does not open it', (
      tester,
    ) async {
      final ready = Completer<void>();
      when(
        () => native.setProperty(any(), any()),
      ).thenAnswer((_) => ready.future);
      final player = FakeVideoPlayer();
      when(() => player.platform).thenReturn(native);
      await show(
        tester,
        EntryVideoWidget(onDevice('fjord')),
        makePlayer: () => player,
      );
      await play(tester);

      await show(tester, const SizedBox());
      ready.complete();
      await tester.pump();

      expect(player.disposed, isTrue);
      expect(player.opened, isEmpty);
    });

    for (final (degrees, turns) in [('270', 3), ('90', 1), ('', 0)]) {
      testWidgets('a video turned by "$degrees" is shown upright', (
        tester,
      ) async {
        final player = MockPlayer();
        final streams = MockPlayerStream();
        final widths = StreamController<int?>();
        addTearDown(widths.close);
        when(() => player.platform).thenReturn(native);
        when(() => player.stream).thenReturn(streams);
        when(() => streams.width).thenAnswer((_) => widths.stream);
        when(
          () => native.getProperty('current-tracks/video/demux-rotation'),
        ).thenAnswer((_) async => degrees);
        await show(
          tester,
          TurnedVideo(player: player, child: const SizedBox()),
        );
        widths.add(1280);
        await tester.pump();
        await tester.pump();

        expect(
          tester.widget<RotatedBox>(find.byType(RotatedBox)).quarterTurns,
          turns,
        );
      });
    }
  });
}
