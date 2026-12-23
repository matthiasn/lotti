import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/audio_highlight.dart';
import 'package:lotti/classes/audio_player_state.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_quote_player.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/audio_player_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../test_utils.dart';

class _AppPlayer extends AudioPlayerController {
  int pauses = 0;

  @override
  AudioPlayerState build() => const AudioPlayerState();

  void playNow() => state = state.copyWith(status: AudioPlayerStatus.playing);

  @override
  Future<void> pause() async {
    pauses++;
    state = state.copyWith(status: AudioPlayerStatus.paused);
  }
}

/// A media_kit player that says where it is when the test tells it to.
class _Voice {
  new() {
    final stream = MockPlayerStream();
    when(() => player.stream).thenReturn(stream);
    when(() => stream.position).thenAnswer((_) => position.stream);
    when(() => stream.completed).thenAnswer((_) => completed.stream);
    when(() => player.setVolume(any())).thenAnswer((it) async {
      volumes.add(it.positionalArguments.single as double);
    });
    when(() => player.open(any())).thenAnswer((it) async {
      opened.add(it.positionalArguments.single as Media);
    });
    when(player.dispose).thenAnswer((_) async {});
  }

  final MockPlayer player = MockPlayer();
  final position = StreamController<Duration>.broadcast();
  final completed = StreamController<bool>.broadcast();
  final volumes = <double>[];
  final opened = <Media>[];
}

void main() {
  setUpAll(registerAllFallbackValues);

  final button = find.byKey(const ValueKey('timeTunnelPlayQuote'));
  final recording = penguinRecording(
    'choir',
    DateTime(2026, 12, 19, 21),
    'We got the third verse.',
    quote: 'We got the third verse.',
  );
  late List<_Voice> voices;
  late _AppPlayer app;
  late MockLoggingService logging;

  Error? openFails;
  Completer<void>? opening;

  setUp(() async {
    await setUpTestGetIt(
      additionalSetup: () => getIt
        ..allowReassignment = true
        ..registerSingleton<Directory>(Directory('/docs')),
    );
    openFails = null;
    opening = null;
    voices = [];
    app = _AppPlayer();
    logging = MockLoggingService();
  });

  tearDown(tearDownTestGetIt);

  Future<void> pump(WidgetTester tester, {AudioHighlight? highlight}) =>
      tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Center(
            child: TunnelQuotePlayer(
              recording: recording,
              highlight: highlight ?? recording.data.highlight!,
            ),
          ),
          overrides: [
            playerFactoryProvider.overrideWithValue(() {
              final voice = _Voice();
              voices.add(voice);
              if (openFails case final error?) {
                when(() => voice.player.open(any())).thenThrow(error);
              }
              if (opening case final pending?) {
                when(
                  () => voice.player.open(any()),
                ).thenAnswer((_) => pending.future);
              }
              return voice.player;
            }),
            audioPlayerControllerProvider.overrideWith(() => app),
            loggingServiceProvider.overrideWithValue(logging),
          ],
        ),
      );

  double ring(WidgetTester tester) => tester
      .widget<CircularProgressIndicator>(find.byType(CircularProgressIndicator))
      .value!;

  test('the voice comes up and goes softly, and is full in between', () {
    const start = Duration(seconds: 20);
    const end = Duration(seconds: 30);
    double at(int ms) =>
        tunnelQuoteVolume(Duration(milliseconds: ms), start, end);
    expect(at(20000), 0);
    expect(at(20175), closeTo(50, 0.01));
    expect(at(20350), 100);
    expect(at(25000), 100);
    expect(at(29825), closeTo(50, 0.01));
    expect(at(30000), 0);
    expect(at(19000), 0);
    expect(tunnelQuoteProgress(const Duration(seconds: 25), start, end), 0.5);
    expect(tunnelQuoteProgress(const Duration(seconds: 40), start, end), 1);
    expect(tunnelQuoteProgress(start, start, start), 0);
  });

  test('only a quote with times can be played', () {
    expect(TunnelQuotePlayer.canPlay(recording.data.highlight), isTrue);
    expect(TunnelQuotePlayer.canPlay(null), isFalse);
    for (final highlight in const [
      AudioHighlight(source: AudioHighlightSource.user),
      AudioHighlight(source: AudioHighlightSource.agent, quote: 'It snowed.'),
    ]) {
      expect(TunnelQuotePlayer.canPlay(highlight), isFalse);
    }
  });

  testWidgets('plays the passage and nothing else of the recording, and the '
      'ring shows how far it is', (tester) async {
    await pump(tester);
    expect(voices, isEmpty);
    expect(ring(tester), 0);

    await tester.tap(button);
    await tester.pump();
    final voice = voices.single;
    final media = voice.opened.single;
    expect(
      media.uri,
      endsWith('/docs${recording.data.audioDirectory}choir.m4a'),
    );
    expect(media.start, const Duration(seconds: 20));
    expect(media.end, const Duration(seconds: 30));
    // Silent before it is opened, so it cannot begin in a click.
    expect(voice.volumes, [0]);
    expect(find.byTooltip('Pause audio'), findsOneWidget);

    voice.position.add(const Duration(seconds: 25));
    await tester.pump();
    expect(ring(tester), 0.5);
    expect(voice.volumes.last, 100);

    voice.completed.add(true);
    await tester.pump();
    expect(ring(tester), 0);
    verify(voice.player.dispose).called(1);
    expect(find.byTooltip('Play audio'), findsOneWidget);
  });

  testWidgets('a second tap stops it, and the next one starts over', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(button);
    await tester.pump();
    voices.single.position.add(const Duration(seconds: 28));
    await tester.pump();

    await tester.tap(button);
    await tester.pump();
    verify(voices.single.player.dispose).called(1);
    expect(ring(tester), 0);

    await tester.tap(button);
    await tester.pump();
    expect(voices, hasLength(2));
    expect(voices.last.opened, hasLength(1));
  });

  testWidgets('stops with its card, and when the passage is swapped', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(button);
    await tester.pump();
    await pump(
      tester,
      highlight: recording.data.highlight!.copyWith(endMilliseconds: 24000),
    );
    verify(voices.single.player.dispose).called(1);

    await tester.tap(button);
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    verify(voices.last.player.dispose).called(1);
  });

  testWidgets('never talks over a recording: it pauses one that plays, and '
      'gives way to one that starts', (tester) async {
    await pump(tester);
    app.playNow();
    await tester.pump();

    await tester.tap(button);
    await tester.pump();
    expect(app.pauses, 1);
    expect(voices.single.opened, hasLength(1));

    app.playNow();
    await tester.pump();
    verify(voices.single.player.dispose).called(1);
    expect(find.byTooltip('Play audio'), findsOneWidget);
  });

  testWidgets('one that fails to open after its card has closed is still '
      'logged', (tester) async {
    final pending = opening = Completer<void>();
    await pump(tester);
    await tester.tap(button);
    await tester.pump();
    await tester.pumpWidget(const SizedBox());

    final broken = StateError('no file');
    pending.completeError(broken);
    await tester.pump();
    verify(
      () => logging.captureException(
        broken,
        domain: 'TIME_TUNNEL',
        subDomain: 'playQuote',
        stackTrace: any<Object?>(named: 'stackTrace', that: isNotNull),
      ),
    ).called(1);
  });

  testWidgets('a recording that cannot be opened leaves the button as it was, '
      'and is logged', (tester) async {
    final broken = openFails = StateError('no file');
    when(
      () => logging.captureException(
        any<Object>(),
        domain: any(named: 'domain'),
        subDomain: any(named: 'subDomain'),
        stackTrace: any<Object?>(named: 'stackTrace'),
      ),
    ).thenAnswer((_) async {});
    await pump(tester);
    await tester.tap(button);
    await tester.pump();

    expect(find.byTooltip('Play audio'), findsOneWidget);
    verify(voices.single.player.dispose).called(1);
    verify(
      () => logging.captureException(
        broken,
        domain: 'TIME_TUNNEL',
        subDomain: 'playQuote',
        stackTrace: any<Object?>(named: 'stackTrace', that: isNotNull),
      ),
    ).called(1);
  });
}
