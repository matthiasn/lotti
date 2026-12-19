import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/tts/cloud/cloud_speech_synthesizer.dart';
import 'package:lotti/features/tts/cloud/cloud_tts_exception.dart';
import 'package:lotti/features/tts/cloud/growing_speech_clip.dart';
import 'package:lotti/features/tts/cloud/tts_cloud_route.dart';
import 'package:lotti/features/tts/model/tts_model_option.dart';
import 'package:lotti/features/tts/model/tts_playback_state.dart';
import 'package:lotti/features/tts/state/tts_audio_player.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/features/tts/state/tts_model_repository.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/features/tts/state/tts_settings_controller.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../../agents/test_data/ai_config_factories.dart';
import '../test_utils.dart';

final AiConfigInferenceProvider _mistral = testInferenceProvider(
  id: 'mistral',
  inferenceProviderType: InferenceProviderType.mistral,
);
void main() {
  setUp(() async {
    await setUpTestGetIt();
  });
  tearDown(tearDownTestGetIt);

  /// Builds a container wired with the given fakes and records every state.
  ({ProviderContainer container, List<TtsPlaybackState> states}) harness({
    FakeTtsEngine? engine,
    FakeTtsAudioPlayer? player,
    FakeTtsModelRepository? repo,
    FakeCloudSpeechSynthesizer? cloud,
  }) {
    final container = ProviderContainer(
      overrides: withServiceOverrides([
        cloudSpeechSynthesizerProvider.overrideWithValue(
          cloud ?? FakeCloudSpeechSynthesizer(),
        ),
        ttsEngineProvider.overrideWithValue(engine ?? FakeTtsEngine()),
        ttsAudioPlayerProvider.overrideWithValue(
          player ?? FakeTtsAudioPlayer(),
        ),
        ttsModelRepositoryProvider.overrideWithValue(
          repo ?? FakeTtsModelRepository(),
        ),
      ]),
    );
    addTearDown(container.dispose);
    final states = <TtsPlaybackState>[];
    container.listen(
      ttsPlaybackControllerProvider,
      (_, next) => states.add(next),
    );
    return (container: container, states: states);
  }

  TtsPlaybackController controllerOf(ProviderContainer c) =>
      c.read(ttsPlaybackControllerProvider.notifier);

  MockIoFile preparedFile() {
    final file = MockIoFile();
    when(() => file.path).thenReturn('/tmp/tts_clip.wav');
    when(file.existsSync).thenReturn(true);
    when(file.delete).thenAnswer((_) async => file);
    return file;
  }

  final cloudRoute = TtsCloudRoute(
    provider: testInferenceProvider(
      id: 'mistral',
      inferenceProviderType: InferenceProviderType.mistral,
    ),
    model: testAiModel(id: 'voice', providerModelId: 'voxtral-mini-tts-3-0'),
    languageCode: 'de',
  );

  group('a cloud voice that sends its speech while it makes it', () {
    const text = 'Two are overdue. The seam has waited longest.';
    late Directory temp;
    late StreamController<Uint8List> audio;
    late FakeCloudSpeechSynthesizer cloud;
    late FakeTtsAudioPlayer player;
    late ({ProviderContainer container, List<TtsPlaybackState> states}) h;

    // A streamed WAV's header, then samples.
    final header = Uint8List(GrowingSpeechClip.headerBytes);
    Uint8List samples(int bytes) => Uint8List(bytes);
    const lead = GrowingSpeechClip.playableBytes;

    setUp(() {
      temp = Directory.systemTemp.createTempSync('tts_stream_test');
      addTearDown(() => temp.deleteSync(recursive: true));
      audio = StreamController<Uint8List>();
      player = FakeTtsAudioPlayer();
      addTearDown(player.dispose);
    });

    void build({
      File? whole,
      Stream<Uint8List> Function(String text)? streamed,
      Future<void>? handingOver,
    }) {
      cloud = FakeCloudSpeechSynthesizer(
        streamed: streamed ?? (_) => audio.stream,
        streamDirectory: temp,
        output: whole,
        handingOver: handingOver,
      );
      h = harness(player: player, cloud: cloud);
    }

    TtsPlaybackState state() => h.container.read(ttsPlaybackControllerProvider);
    TtsPlaybackController controller() => controllerOf(h.container);

    Future<void> speak({Future<bool> Function()? canPlay}) =>
        controller().speak(
          sourceId: 'her',
          text: text,
          cloudRoute: cloudRoute,
          canPlay: canPlay,
        );

    /// The clip being written, once the request for it has been made.
    Future<GrowingSpeechClip> clip() async {
      while (cloud.growing.isEmpty) {
        await pumpEventQueue();
      }
      return cloud.growing.last;
    }

    /// Completes once the controller reaches [status]. Ending an utterance
    /// deletes its clip on the real file system first, which no number of
    /// [pumpEventQueue] rounds is sure to wait out; the test's own timeout
    /// catches a transition that never comes.
    Future<void> settleOn(TtsPlaybackStatus status) async {
      if (state().status == status) return;
      final reached = Completer<void>();
      final subscription = h.container.listen(ttsPlaybackControllerProvider, (
        _,
        next,
      ) {
        if (next.status == status && !reached.isCompleted) reached.complete();
      });
      try {
        await reached.future;
      } finally {
        subscription.close();
      }
    }

    test(
      'plays as soon as the lead is written — long before the voice has '
      "finished — and the mouth gets the clip's sound once it is whole",
      () async {
        build();
        final speaking = speak();
        final growing = await clip();

        audio.add(Uint8List.fromList([...header, ...samples(1000)]));
        await pumpEventQueue();
        expect(state().status, TtsPlaybackStatus.synthesizing);
        expect(player.playCount, 0);

        audio.add(samples(lead));
        await speaking;
        expect(state().status, TtsPlaybackStatus.playing);
        expect(player.playCount, 1);
        expect(growing.isComplete, isFalse);
        // No file to read a mouth from yet: she goes by the words.
        expect(state().clip, (path: '', text: text));

        await audio.close();
        await growing.done;
        await pumpEventQueue();
        expect(state().clip, (path: growing.file.path, text: text));
        expect(state().status, TtsPlaybackStatus.playing);

        // Played to its end, it is all of the utterance: said again, it is
        // replayed, not made again.
        player.complete();
        await pumpEventQueue();
        expect(state().status, TtsPlaybackStatus.stopped);
        expect(growing.file.existsSync(), isTrue);
        await speak();
        expect(cloud.calls, hasLength(1));
        expect(player.playCount, 2);
        expect(player.startedFrom, [Duration.zero, Duration.zero]);
        // Opened while it was being written, the player waits at its end
        // for more; replayed whole, it is opened as it is.
        expect(player.openedGrowing, [true, false]);
      },
    );

    test('an answer shorter than the lead plays when the voice has '
        'finished it', () async {
      build();
      final speaking = speak();
      final growing = await clip();
      audio.add(Uint8List.fromList([...header, ...samples(1000)]));
      await pumpEventQueue();
      expect(player.playCount, 0);

      await audio.close();
      await speaking;
      await pumpEventQueue();

      expect(player.playCount, 1);
      expect(state().clip, (path: growing.file.path, text: text));
      // Whole before it was opened: nothing to wait for at its end.
      expect(player.openedGrowing, [false]);
    });

    test(
      'a word the voice makes no audio of that way is asked for whole',
      () async {
        final whole = File('${temp.path}/whole.wav')..writeAsBytesSync([1, 2]);
        build(whole: whole, streamed: (_) => const Stream.empty());

        await speak();

        expect([for (final call in cloud.calls) call.sent], [true, true]);
        expect(state().status, TtsPlaybackStatus.playing);
        expect(state().clip, (path: whole.path, text: text));
        expect(player.playCount, 1);
        // What the empty stream left behind is gone.
        expect(cloud.growing.single.file.existsSync(), isFalse);
      },
    );

    test('a stream that fails before there is anything to play ends the '
        'utterance as a failure, and nothing is left behind', () async {
      build();
      final speaking = speak();
      final growing = await clip();
      audio
        ..add(Uint8List.fromList([...header, ...samples(100)]))
        // A server failure: an unreachable voice would fall back to the
        // on-device one instead (see 'an unreachable cloud voice').
        ..addError(
          const CloudTtsException(CloudTtsFailure.server, 'stream broke off'),
        );
      await speaking;

      expect(state().status, TtsPlaybackStatus.error);
      expect(state().errorMessage, contains('stream broke off'));
      expect(player.playCount, 0);
      expect(growing.file.existsSync(), isFalse);
      // Not asked for again whole: it failed, it was not empty.
      expect(cloud.calls, hasLength(1));
    });

    test('a player that reaches the end of what is written before the '
        'voice has finished is opened again where it stopped, once the '
        'rest is there', () async {
      build();
      final speaking = speak();
      final growing = await clip();
      audio.add(Uint8List.fromList([...header, ...samples(lead)]));
      await speaking;
      // The network stalls; the player plays out what it has.
      player
        ..emitPosition(const Duration(milliseconds: 1900))
        ..complete();
      await pumpEventQueue();

      // Still her utterance, not ended.
      expect(state().status, TtsPlaybackStatus.playing);
      expect(state().isActiveFor('her'), isTrue);
      expect(player.playCount, 1);

      audio.add(samples(5000));
      await audio.close();
      await growing.done;
      await pumpEventQueue();
      expect(player.playCount, 2);
      expect(player.startedFrom.last, const Duration(milliseconds: 1900));
      expect(state().status, TtsPlaybackStatus.playing);

      player.complete();
      await pumpEventQueue();
      expect(state().status, TtsPlaybackStatus.stopped);
    });

    test('a seek while it waits out a stall is where it opens again', () async {
      build();
      final speaking = speak();
      final growing = await clip();
      audio.add(Uint8List.fromList([...header, ...samples(lead)]));
      await speaking;
      player
        ..emitPosition(const Duration(milliseconds: 1900))
        ..complete();
      await pumpEventQueue();
      await controllerOf(h.container).seekTo(const Duration(milliseconds: 300));

      audio.add(samples(5000));
      await audio.close();
      await growing.done;
      await pumpEventQueue();
      expect(player.playCount, 2);
      expect(player.startedFrom.last, const Duration(milliseconds: 300));
    });

    test('a reading paused while it waits out a stall is opened again only '
        'when it continues, where the listener left it', () async {
      build();
      final speaking = speak();
      final growing = await clip();
      audio.add(Uint8List.fromList([...header, ...samples(lead)]));
      await speaking;
      player
        ..emitPosition(const Duration(milliseconds: 1900))
        ..complete();
      await pumpEventQueue();
      final controller = controllerOf(h.container);
      await controller.pause();

      audio.add(samples(5000));
      await audio.close();
      await growing.done;
      await pumpEventQueue();
      expect(player.playCount, 1);
      expect(state().status, TtsPlaybackStatus.paused);

      await controller.seekTo(const Duration(milliseconds: 1500));
      await controller.resume();
      expect(player.playCount, 2);
      expect(player.startedFrom.last, const Duration(milliseconds: 1500));
      expect(player.resumeCount, 0);
      expect(state().status, TtsPlaybackStatus.playing);
    });

    test('a speed changed while the player is opened again after a stall is '
        'not overwritten by the rate it reopens at', () async {
      build();
      final speaking = speak();
      final growing = await clip();
      audio.add(Uint8List.fromList([...header, ...samples(lead)]));
      await speaking;
      player
        ..emitPosition(const Duration(milliseconds: 1900))
        ..complete();
      await pumpEventQueue();

      player.opening = Completer<void>();
      audio.add(samples(5000));
      await audio.close();
      await growing.done;
      await pumpEventQueue();
      expect(player.playCount, 2);
      await h.container
          .read(ttsSettingsControllerProvider.notifier)
          .setSpeed(1.75);
      player.opening!.complete();
      await pumpEventQueue();

      expect(player.lastSpeed, 1);
      expect(player.rate, 1.75);
    });

    test('a stream that fails after she began ends the utterance as a '
        'failure when the player has played what there was', () async {
      build();
      final speaking = speak();
      final growing = await clip();
      audio.add(Uint8List.fromList([...header, ...samples(lead)]));
      await speaking;
      audio.addError(StateError('connection reset'));
      await growing.done;
      await pumpEventQueue();
      // What is written is still spoken.
      expect(state().status, TtsPlaybackStatus.playing);

      player.complete();
      await settleOn(TtsPlaybackStatus.error);
      expect(state().status, TtsPlaybackStatus.error);
      expect(state().errorMessage, contains('connection reset'));
      expect(growing.file.existsSync(), isFalse);
      expect(player.playCount, 1);
    });

    test('stopped while the voice is still writing, the stream is let go '
        'and the part of a clip is deleted, never kept for a replay', () async {
      build();
      final speaking = speak();
      final growing = await clip();
      audio.add(Uint8List.fromList([...header, ...samples(lead)]));
      await speaking;

      await controller().stop();

      expect(state().status, TtsPlaybackStatus.stopped);
      expect(audio.hasListener, isFalse);
      expect(growing.file.existsSync(), isFalse);
      // Said again, it is asked for again.
      audio = StreamController<Uint8List>();
      final again = speak();
      await pumpEventQueue();
      expect(cloud.calls, hasLength(2));
      await controller().stop();
      await again;
    });

    test('stopped before there was anything to play, nothing plays and '
        'nothing is left behind', () async {
      build();
      final speaking = speak();
      final growing = await clip();
      audio.add(Uint8List.fromList([...header, ...samples(100)]));
      await pumpEventQueue();

      await controller().stop();
      await speaking;

      expect(player.playCount, 0);
      expect(growing.file.existsSync(), isFalse);
      expect(state().status, TtsPlaybackStatus.stopped);
    });

    test('stopped just as the request is made, the clip that comes back '
        'belongs to nobody: it is let go and deleted', () async {
      final handingOver = Completer<void>();
      build(handingOver: handingOver.future);
      final speaking = speak();
      final growing = await clip();

      await controller().stop();
      handingOver.complete();
      await speaking;

      expect(audio.hasListener, isFalse);
      expect(growing.file.existsSync(), isFalse);
      expect(player.playCount, 0);
    });

    test(
      'text that may not be sent is not sent that way or any other',
      () async {
        build(whole: File('${temp.path}/whole.wav'));

        await speak(canPlay: () async => false);

        expect([for (final call in cloud.calls) call.sent], [false]);
        expect(cloud.growing, isEmpty);
        expect(player.playCount, 0);
        expect(state().status, TtsPlaybackStatus.stopped);
      },
    );

    test('muted between the upload and the first sound, the clip is let go '
        'and deleted', () async {
      build();
      var asked = 0;
      // Allowed to be sent; not allowed to be played.
      final speaking = speak(canPlay: () async => ++asked == 1);
      final growing = await clip();
      audio.add(Uint8List.fromList([...header, ...samples(lead)]));
      await speaking;

      expect(player.playCount, 0);
      expect(growing.file.existsSync(), isFalse);
      expect(audio.hasListener, isFalse);
      expect(state().status, TtsPlaybackStatus.stopped);
    });

    test('a whole clip a stop kept for a replay, while the play was still '
        'being allowed, is not deleted when that answer comes', () async {
      build();
      var hold = false;
      final questions = <Completer<bool>>[];
      Future<bool> canPlay() {
        if (!hold) return Future.syncValue(true);
        final question = Completer<bool>();
        questions.add(question);
        return question.future;
      }

      final speaking = speak(canPlay: canPlay);
      final growing = await clip();
      hold = true;
      audio.add(Uint8List.fromList([...header, ...samples(lead)]));
      await audio.close();
      await growing.done;
      while (questions.isEmpty) {
        await pumpEventQueue();
      }

      // Stopped while the play is asked about: the whole clip is kept.
      final stopping = controller().stop();
      while (questions.length < 2) {
        await pumpEventQueue();
      }
      questions.first.complete(false); // the play: no
      await speaking;
      questions.last.complete(true); // the replay: yes
      await stopping;
      await pumpEventQueue();

      expect(growing.isComplete, isTrue);
      expect(growing.file.existsSync(), isTrue);
      hold = false;
      await speak(canPlay: canPlay);
      expect(player.lastFile?.path, growing.file.path);
      expect(cloud.growing, hasLength(1));
    });

    test('leaving while the voice is still writing lets the stream go and '
        'deletes the part of a clip', () async {
      build();
      final speaking = speak();
      final growing = await clip();
      audio.add(Uint8List.fromList([...header, ...samples(lead)]));
      await speaking;

      h.container.dispose();
      await growing.done;
      await pumpEventQueue();

      expect(audio.hasListener, isFalse);
      expect(growing.file.existsSync(), isFalse);
    });
  });

  test('a cloud route speaks through the cloud voice on a device without '
      'the on-device engine, and never downloads the model', () async {
    final file = preparedFile();
    final cloud = FakeCloudSpeechSynthesizer(output: file);
    final engine = FakeTtsEngine(supported: false);
    final repo = FakeTtsModelRepository(installed: false);
    final player = FakeTtsAudioPlayer();
    addTearDown(player.dispose);
    final h = harness(engine: engine, player: player, repo: repo, cloud: cloud);
    final controller = controllerOf(h.container);
    await h.container
        .read(ttsSettingsControllerProvider.notifier)
        .setCloudVoice(_mistral, 'de', 'v-de-2');
    var asked = false;

    await controller.speak(
      sourceId: 'task-1',
      text: 'Zwei offen.',
      cloudRoute: cloudRoute,
      confirmModelDownload: (_) async => asked = true,
    );

    expect(cloud.calls.single.route, cloudRoute);
    expect(cloud.calls.single.text, 'Zwei offen.');
    expect(cloud.calls.single.voices, {'de': 'v-de-2'});
    expect(engine.calls, isEmpty);
    expect(repo.ensureCount, 0);
    expect(asked, isFalse);
    expect(player.playCount, 1);
    final playing = h.container.read(ttsPlaybackControllerProvider);
    expect(playing.status, TtsPlaybackStatus.playing);
    expect(playing.clip?.path, '/tmp/tts_clip.wav');
    await controller.stop();
    // Kept for a replay, deleted once let go.
    verifyNever(file.delete);
    controller.discardPrepared();
    await pumpEventQueue();
    verify(file.delete).called(1);
  });

  test('a new speed reaches the clip that is playing, and nothing once it '
      'has stopped', () async {
    final player = FakeTtsAudioPlayer();
    addTearDown(player.dispose);
    final h = harness(
      player: player,
      cloud: FakeCloudSpeechSynthesizer(output: preparedFile()),
    );
    final controller = controllerOf(h.container);
    final settings = h.container.read(ttsSettingsControllerProvider.notifier);

    await controller.speak(
      sourceId: 'chat',
      text: 'Zwei offen.',
      cloudRoute: cloudRoute,
    );
    expect(player.lastSpeed, 1);
    await settings.setSpeed(1.25);
    expect(player.speedChanges, [1.25]);

    // Paused, the clip still takes it: it continues at the speed shown.
    await controller.pause();
    await settings.setSpeed(1.5);
    expect(player.speedChanges, [1.25, 1.5]);

    await controller.stop();
    await settings.setSpeed(2);
    expect(player.speedChanges, [1.25, 1.5]);
  });

  test('a speed changed while the clip is being made is the speed it '
      'starts at', () async {
    final player = FakeTtsAudioPlayer();
    addTearDown(player.dispose);
    late ProviderContainer container;
    late Future<void> saving;
    final h = harness(
      player: player,
      engine: FakeTtsEngine(
        output: preparedFile(),
        onSynthesize: () {
          saving = container
              .read(ttsSettingsControllerProvider.notifier)
              .setSpeed(1.5);
        },
      ),
    );
    container = h.container;

    await controllerOf(h.container).speak(sourceId: 'chat', text: 'Answer');
    await saving;

    expect(player.lastSpeed, 1.5);
    expect(player.rate, 1.5);
  });

  test('a speed changed while the player opens the clip is not overwritten '
      'by the rate it opens at', () async {
    final player = FakeTtsAudioPlayer()..opening = Completer<void>();
    addTearDown(player.dispose);
    final h = harness(
      player: player,
      cloud: FakeCloudSpeechSynthesizer(output: preparedFile()),
    );

    final speaking = controllerOf(h.container).speak(
      sourceId: 'chat',
      text: 'Zwei offen.',
      cloudRoute: cloudRoute,
    );
    await pumpEventQueue();
    expect(player.playCount, 1);
    await h.container
        .read(ttsSettingsControllerProvider.notifier)
        .setSpeed(1.75);
    player.opening!.complete();
    await speaking;

    expect(player.lastSpeed, 1);
    expect(player.rate, 1.75);
  });

  Future<MockDomainLogger> mockLogger() async {
    final logger = MockDomainLogger();
    await getIt.unregister<DomainLogger>();
    getIt.registerSingleton<DomainLogger>(logger);
    return logger;
  }

  List<String?> speakErrorMessages(MockDomainLogger logger) => verify(
    () => logger.error(
      LogDomain.speech,
      any(),
      subDomain: 'ttsPlayback.speak',
      stackTrace: any(named: 'stackTrace'),
      message: captureAny(named: 'message'),
    ),
  ).captured.cast<String?>();

  test(
    'a missing cloud voice on a device without the on-device voice ends '
    'in an error for its source, without playback, logged with its route',
    () async {
      final logger = await mockLogger();
      final cloud = FakeCloudSpeechSynthesizer(
        error: const CloudTtsException(
          CloudTtsFailure.noVoice,
          'No voice for language de',
        ),
      );
      final player = FakeTtsAudioPlayer();
      addTearDown(player.dispose);
      final h = harness(
        player: player,
        cloud: cloud,
        engine: FakeTtsEngine(supported: false),
      );

      await controllerOf(
        h.container,
      ).speak(sourceId: 'task-1', text: 'Hallo', cloudRoute: cloudRoute);

      final state = h.container.read(ttsPlaybackControllerProvider);
      expect(state.status, TtsPlaybackStatus.error);
      expect(state.sourceId, 'task-1');
      expect(state.errorMessage, contains('noVoice'));
      expect(player.playCount, 0);
      expect(speakErrorMessages(logger), [
        'Cloud speech failed (${cloudRoute.cacheKey})',
      ]);
    },
  );

  test('a missing cloud voice falls back to the on-device voice where the '
      'device has one: nothing was sent, and it is said, not failed', () async {
    final logger = await mockLogger();
    final engine = FakeTtsEngine();
    final player = FakeTtsAudioPlayer();
    addTearDown(player.dispose);
    final h = harness(
      engine: engine,
      player: player,
      cloud: FakeCloudSpeechSynthesizer(
        error: const CloudTtsException(
          CloudTtsFailure.noVoice,
          'No voice for language el',
        ),
      ),
    );

    await controllerOf(
      h.container,
    ).speak(sourceId: 'task-1', text: 'Γεια', cloudRoute: cloudRoute);

    expect(engine.calls.single.text, 'Γεια');
    expect(player.playCount, 1);
    expect(
      h.container.read(ttsPlaybackControllerProvider).status,
      TtsPlaybackStatus.playing,
    );
    verify(
      () => logger.log(
        LogDomain.speech,
        'No cloud voice for ${cloudRoute.languageCode}; '
        'the on-device voice speaks',
        subDomain: 'ttsPlayback.speak',
      ),
    ).called(1);
  });

  group('an unreachable cloud voice', () {
    for (final failure in [CloudTtsFailure.network, CloudTtsFailure.timeout]) {
      test('(${failure.name}) falls back to the installed on-device voice, '
          'and says why in the log', () async {
        final logger = await mockLogger();
        final engine = FakeTtsEngine();
        final player = FakeTtsAudioPlayer();
        addTearDown(player.dispose);
        final h = harness(
          engine: engine,
          player: player,
          cloud: FakeCloudSpeechSynthesizer(
            error: CloudTtsException(failure, 'offline'),
          ),
        );

        await controllerOf(
          h.container,
        ).speak(sourceId: 'task-1', text: 'Hallo', cloudRoute: cloudRoute);

        expect(engine.calls.single.text, 'Hallo');
        expect(player.playCount, 1);
        expect(
          h.container.read(ttsPlaybackControllerProvider).status,
          TtsPlaybackStatus.playing,
        );
        verify(
          () => logger.log(
            LogDomain.speech,
            'Cloud voice unreachable (${failure.name}); '
            'the on-device voice speaks',
            subDomain: 'ttsPlayback.speak',
          ),
        ).called(1);
      });
    }

    test('is a failure when the on-device model is not installed: its '
        'download is never offered offline', () async {
      final engine = FakeTtsEngine();
      final repo = FakeTtsModelRepository(installed: false);
      var asked = false;
      final h = harness(
        engine: engine,
        repo: repo,
        cloud: FakeCloudSpeechSynthesizer(
          error: const CloudTtsException(CloudTtsFailure.network, 'offline'),
        ),
      );

      await controllerOf(h.container).speak(
        sourceId: 'task-1',
        text: 'Hallo',
        cloudRoute: cloudRoute,
        confirmModelDownload: (_) async => asked = true,
      );

      final state = h.container.read(ttsPlaybackControllerProvider);
      expect(state.status, TtsPlaybackStatus.error);
      expect(state.errorMessage, contains('network'));
      expect(engine.calls, isEmpty);
      expect(asked, isFalse);
      expect(repo.ensureCount, 0);
    });

    test('a provider that answered with a refusal is not unreachable: no '
        'fallback, even with the on-device voice installed', () async {
      final engine = FakeTtsEngine();
      final h = harness(
        engine: engine,
        cloud: FakeCloudSpeechSynthesizer(
          error: const CloudTtsException(
            CloudTtsFailure.unauthorized,
            'missing the permission voices_read',
          ),
        ),
      );

      await controllerOf(
        h.container,
      ).speak(sourceId: 'task-1', text: 'Hallo', cloudRoute: cloudRoute);

      expect(
        h.container.read(ttsPlaybackControllerProvider).status,
        TtsPlaybackStatus.error,
      );
      expect(engine.calls, isEmpty);
    });
  });

  test('the on-device clip a missing cloud voice fell back to is not '
      'replayed for the cloud route: the cloud is asked again', () async {
    final engine = FakeTtsEngine(output: preparedFile());
    final player = FakeTtsAudioPlayer();
    addTearDown(player.dispose);
    final cloud = FakeCloudSpeechSynthesizer(
      error: const CloudTtsException(
        CloudTtsFailure.noVoice,
        'No voice for language el',
      ),
    );
    final h = harness(engine: engine, player: player, cloud: cloud);
    final controller = controllerOf(h.container);
    Future<void> speak() => controller.speak(
      sourceId: 'task-1',
      text: 'Γεια',
      cloudRoute: cloudRoute,
    );

    await speak();
    player.complete();
    await pumpEventQueue();
    await speak();

    expect(cloud.calls, hasLength(2));
    expect(engine.calls, hasLength(2));
  });

  test('a rejected cloud request is not logged twice: the Voxtral client '
      'already logged it with the server detail', () async {
    final logger = await mockLogger();
    final h = harness(
      cloud: FakeCloudSpeechSynthesizer(
        error: const CloudTtsException(
          CloudTtsFailure.rejected,
          'Request rejected by the Mistral API',
          statusCode: 422,
        ),
      ),
    );

    await controllerOf(
      h.container,
    ).speak(sourceId: 'task-1', text: 'Hallo', cloudRoute: cloudRoute);

    expect(
      h.container.read(ttsPlaybackControllerProvider).status,
      TtsPlaybackStatus.error,
    );
    verifyNever(
      () => logger.error(
        any(),
        any(),
        subDomain: 'ttsPlayback.speak',
        stackTrace: any(named: 'stackTrace'),
        message: any(named: 'message'),
      ),
    );
  });

  test('a failed on-device synthesis is logged, not only toasted', () async {
    final logger = await mockLogger();
    final h = harness(engine: FakeTtsEngine(throwOnSynthesize: true));

    await controllerOf(h.container).speak(sourceId: 'task-1', text: 'Hello');

    expect(
      h.container.read(ttsPlaybackControllerProvider).status,
      TtsPlaybackStatus.error,
    );
    expect(speakErrorMessages(logger), ['On-device speech failed']);
  });

  test('a stop while the voice catalog loads keeps the text on the '
      'device', () async {
    final loaded = Completer<void>();
    final cloud = FakeCloudSpeechSynthesizer(
      output: preparedFile(),
      catalogLoaded: loaded.future,
    );
    final player = FakeTtsAudioPlayer();
    addTearDown(player.dispose);
    final h = harness(player: player, cloud: cloud);
    final controller = controllerOf(h.container);

    final speaking = controller.speak(
      sourceId: 'chat',
      text: 'Private answer',
      cloudRoute: cloudRoute,
    );
    await pumpEventQueue();
    await controller.stop();
    loaded.complete();
    await speaking;

    expect(cloud.calls.single.sent, isFalse);
    expect(player.playCount, 0);
    expect(
      h.container.read(ttsPlaybackControllerProvider).status,
      TtsPlaybackStatus.stopped,
    );
  });

  test('a caller that withdraws permission before upload ends the '
      'utterance quietly, without sending', () async {
    final cloud = FakeCloudSpeechSynthesizer(output: preparedFile());
    final player = FakeTtsAudioPlayer();
    addTearDown(player.dispose);
    final h = harness(player: player, cloud: cloud);

    await controllerOf(h.container).speak(
      sourceId: 'chat',
      text: 'Now hidden',
      cloudRoute: cloudRoute,
      canPlay: () async => false,
    );

    expect(cloud.calls.single.sent, isFalse);
    expect(player.playCount, 0);
    final state = h.container.read(ttsPlaybackControllerProvider);
    expect(state.status, TtsPlaybackStatus.stopped);
    expect(state.sourceId, isNull);
  });

  test('preparation never calls a cloud voice', () async {
    final cloud = FakeCloudSpeechSynthesizer(output: preparedFile());
    final engine = FakeTtsEngine();
    final h = harness(engine: engine, cloud: cloud);

    await controllerOf(h.container).prepare(
      sourceId: 'chat',
      text: 'Answer',
      canPrepare: () async => true,
      cloudRoute: cloudRoute,
    );

    expect(cloud.calls, isEmpty);
    expect(engine.calls, isEmpty);
  });

  for (final pending in [false, true]) {
    test(
      'play reuses ${pending ? 'pending' : 'finished'} automatic preparation without autoplay',
      () async {
        final file = preparedFile();
        final ready = Completer<File>();
        final started = Completer<void>();
        final engine = FakeTtsEngine(
          output: file,
          pendingSynthesis: pending ? ready.future : null,
          onSynthesize: started.complete,
        );
        final player = FakeTtsAudioPlayer();
        addTearDown(player.dispose);
        final h = harness(engine: engine, player: player);
        final controller = controllerOf(h.container);
        final preparing = controller.prepare(
          sourceId: 'chat',
          text: 'Done.',
          canPrepare: () async => true,
        );
        await started.future;
        if (!pending) await preparing;
        expect(h.container.read(ttsPlaybackControllerProvider).isBusy, isFalse);
        expect(player.playCount, 0);
        // Query playback stops any previous utterance before claiming the cache.
        await controller.stop();
        final speaking = controller.speak(sourceId: 'chat', text: 'Done.');
        if (pending) ready.complete(file);
        await preparing;
        await speaking;
        expect(engine.calls, hasLength(1));
        expect(player.playCount, 1);
        await controller.stop();
        controller.discardPrepared();
        await pumpEventQueue();
        verify(file.delete).called(1);
      },
    );
  }

  test(
    'discarding in-flight preparation deletes its late result without playback',
    () async {
      final file = preparedFile();
      final ready = Completer<File>();
      final started = Completer<void>();
      final engine = FakeTtsEngine(
        pendingSynthesis: ready.future,
        onSynthesize: started.complete,
      );
      final player = FakeTtsAudioPlayer();
      addTearDown(player.dispose);
      final h = harness(engine: engine, player: player);
      final controller = controllerOf(h.container);
      final preparing = controller.prepare(
        sourceId: 'chat',
        text: 'Answer',
        canPrepare: () async => true,
      );
      await started.future;
      controller
        ..discardPrepared(sourceId: 'another-chat')
        ..discardPrepared(sourceId: 'chat');
      ready.complete(file);
      await preparing;
      expect(engine.calls, hasLength(1));
      expect(player.playCount, 0);
      verify(file.delete).called(1);
    },
  );

  for (final change in ['text', 'voice', 'model', 'language', 'source']) {
    test('a changed $change never plays a stale prepared result', () async {
      final file = preparedFile();
      final engine = FakeTtsEngine(output: file);
      final h = harness(engine: engine);
      final controller = controllerOf(h.container);
      await controller.prepare(
        sourceId: 'chat',
        text: 'First',
        canPrepare: () async => true,
      );
      final settings = h.container.read(ttsSettingsControllerProvider.notifier);
      if (change == 'voice') await settings.setVoice('M2');
      if (change == 'model') await settings.setModel('other');
      await controller.speak(
        sourceId: change == 'source' ? 'other' : 'chat',
        text: change == 'text' ? 'Second' : 'First',
        language: change == 'language' ? 'en' : kDefaultTtsLanguage,
      );
      expect(engine.calls, hasLength(2));
      verify(file.delete).called(1);
    });
  }

  test('prepared playback still checks live permission', () async {
    final file = preparedFile();
    final engine = FakeTtsEngine(output: file);
    final player = FakeTtsAudioPlayer();
    addTearDown(player.dispose);
    final h = harness(engine: engine, player: player);
    final controller = controllerOf(h.container);
    await controller.prepare(
      sourceId: 'chat',
      text: 'Answer',
      canPrepare: () async => true,
    );
    await controller.speak(
      sourceId: 'chat',
      text: 'Answer',
      canPlay: () async => false,
    );
    expect(engine.calls, hasLength(1));
    expect(player.playCount, 0);
    verify(file.delete).called(1);
  });

  test('denied preparation never invokes the engine', () async {
    final engine = FakeTtsEngine();
    final h = harness(engine: engine);
    await controllerOf(
      h.container,
    ).prepare(sourceId: 'chat', text: 'Answer', canPrepare: () async => false);
    expect(engine.calls, isEmpty);
    expect(h.container.read(ttsPlaybackControllerProvider).isBusy, isFalse);
  });

  test(
    'duplicate preparations share one synthesis and speed changes reuse it',
    () async {
      final engine = FakeTtsEngine();
      final player = FakeTtsAudioPlayer();
      addTearDown(player.dispose);
      final h = harness(engine: engine, player: player);
      final controller = controllerOf(h.container);
      await Future.wait([
        controller.prepare(
          sourceId: 'chat',
          text: 'Answer',
          canPrepare: () async => true,
        ),
        controller.prepare(
          sourceId: 'chat',
          text: 'Answer',
          canPrepare: () async => true,
        ),
      ]);
      await h.container
          .read(ttsSettingsControllerProvider.notifier)
          .setSpeed(1.5);
      await controller.speak(sourceId: 'chat', text: 'Answer');
      expect(engine.calls, hasLength(1));
      expect(player.lastSpeed, 1.5);
    },
  );

  test(
    'replacing preparation serializes native work and deletes the superseded WAV',
    () async {
      final file = preparedFile();
      final pending = Completer<File>();
      final started = Completer<void>();
      final engine = FakeTtsEngine(
        pendingSynthesis: pending.future,
        onSynthesize: () {
          if (!started.isCompleted) started.complete();
        },
      );
      final h = harness(engine: engine);
      final controller = controllerOf(h.container);
      final first = controller.prepare(
        sourceId: 'old-chat',
        text: 'First',
        canPrepare: () async => true,
      );
      await started.future;
      final second = controller.prepare(
        sourceId: 'new-chat',
        text: 'Second',
        canPrepare: () async => true,
      );
      await pumpEventQueue();
      expect(engine.calls, hasLength(1));
      pending.complete(file);
      await Future.wait([first, second]);
      expect(engine.calls.map((e) => e.text), ['First', 'Second']);
      verify(file.delete).called(1);
    },
  );

  for (final throws in [false, true]) {
    test(
      'lost permission after synthesis ${throws ? 'throwing' : 'denied'} discards prepared speech',
      () async {
        final file = preparedFile();
        var allowed = true;
        final engine = FakeTtsEngine(
          output: file,
          onSynthesize: () => allowed = false,
        );
        final h = harness(engine: engine);
        await controllerOf(h.container).prepare(
          sourceId: 'chat',
          text: 'Answer',
          canPrepare: () async {
            if (!allowed && throws) throw StateError('Revoked');
            return allowed;
          },
        );
        expect(engine.calls, hasLength(1));
        verify(file.delete).called(1);
        expect(h.container.read(ttsPlaybackControllerProvider).isBusy, isFalse);
      },
    );
  }

  test(
    'silent preparation failure leaves explicit play available to retry',
    () async {
      var authorized = false;
      final engine = FakeTtsEngine();
      final h = harness(engine: engine);
      final controller = controllerOf(h.container);
      await controller.prepare(
        sourceId: 'chat',
        text: 'Answer',
        canPrepare: () async {
          if (!authorized) throw StateError('Storage temporarily unavailable');
          return true;
        },
      );
      expect(h.container.read(ttsPlaybackControllerProvider).isBusy, isFalse);
      authorized = true;
      await controller.speak(
        sourceId: 'chat',
        text: 'Answer',
        canPlay: () async => authorized,
      );
      expect(engine.calls, hasLength(1));
      expect(
        h.container.read(ttsPlaybackControllerProvider).status,
        TtsPlaybackStatus.playing,
      );
    },
  );

  test('disposing the controller removes its prepared file', () async {
    final file = preparedFile();
    final h = harness(engine: FakeTtsEngine(output: file));
    await controllerOf(
      h.container,
    ).prepare(sourceId: 'chat', text: 'Answer', canPrepare: () async => true);
    h.container.dispose();
    await pumpEventQueue();
    verify(file.delete).called(1);
  });

  for (final throws in [false, true]) {
    test(
      'a ${throws ? 'failed' : 'denied'} playback gate deletes synthesized audio without playing it',
      () async {
        final file = MockIoFile();
        when(() => file.path).thenReturn('/tmp/tts_clip.wav');
        when(file.existsSync).thenReturn(true);
        when(file.delete).thenAnswer((_) async => file);
        final player = FakeTtsAudioPlayer();
        addTearDown(player.dispose);
        final h = harness(
          engine: FakeTtsEngine(output: file),
          player: player,
        );
        var gates = 0;
        await controllerOf(h.container).speak(
          sourceId: 'chat',
          text: 'Private answer',
          canPlay: () async {
            gates++;
            if (throws) throw StateError('visibility unavailable');
            return false;
          },
        );
        expect(gates, 1);
        expect(player.playCount, 0);
        verify(file.delete).called(1);
        expect(
          h.container.read(ttsPlaybackControllerProvider).status,
          throws ? TtsPlaybackStatus.error : TtsPlaybackStatus.stopped,
        );
      },
    );
  }

  test('source-specific stop leaves another surface playing', () async {
    final player = FakeTtsAudioPlayer();
    addTearDown(player.dispose);
    final h = harness(player: player);
    final controller = controllerOf(h.container);
    await controller.speak(sourceId: 'task-card', text: 'Summary');
    await controller.stop(sourceId: 'query-chat');
    expect(player.stopCount, 0);
    expect(
      h.container.read(ttsPlaybackControllerProvider).sourceId,
      'task-card',
    );
    await controller.stop(sourceId: 'task-card');
    expect(player.stopCount, 1);
  });

  test('a stopped clip is kept: the same words play again at once, without '
      'synthesizing them again, and a discard deletes it', () async {
    final file = MockIoFile();
    when(() => file.path).thenReturn('/tmp/tts_clip.wav');
    when(file.existsSync).thenReturn(true);
    when(file.delete).thenAnswer((_) async => file);
    final player = FakeTtsAudioPlayer();
    addTearDown(player.dispose);
    final engine = FakeTtsEngine(output: file);
    final h = harness(engine: engine, player: player);
    final controller = controllerOf(h.container);
    await controller.speak(sourceId: 'chat', text: 'Answer');
    await controller.stop();
    expect(player.stopCount, 1);
    verifyNever(file.delete);

    await controller.speak(sourceId: 'chat', text: 'Answer');
    expect(engine.calls, hasLength(1), reason: 'the replay is the kept clip');
    expect(player.playCount, 2);
    expect(
      h.container.read(ttsPlaybackControllerProvider).clip?.path,
      '/tmp/tts_clip.wav',
    );

    await controller.stop();
    controller.discardPrepared();
    await pumpEventQueue();
    verify(file.delete).called(1);
  });

  test('a stopped clip whose owner no longer allows it is deleted', () async {
    final file = MockIoFile();
    when(() => file.path).thenReturn('/tmp/tts_clip.wav');
    when(file.existsSync).thenReturn(true);
    when(file.delete).thenAnswer((_) async => file);
    final player = FakeTtsAudioPlayer();
    addTearDown(player.dispose);
    final engine = FakeTtsEngine(output: file);
    final h = harness(engine: engine, player: player);
    final controller = controllerOf(h.container);
    var allowed = true;
    await controller.speak(
      sourceId: 'chat',
      text: 'Answer',
      canPlay: () async => allowed,
    );
    allowed = false;
    await controller.stop();
    verify(file.delete).called(1);

    allowed = true;
    await controller.speak(
      sourceId: 'chat',
      text: 'Answer',
      canPlay: () async => allowed,
    );
    expect(engine.calls, hasLength(2), reason: 'nothing was kept to replay');
  });

  test(
    'an already removed temporary WAV does not prevent stopping speech',
    () async {
      final file = MockIoFile();
      when(() => file.path).thenReturn('/tmp/tts_clip.wav');
      when(file.existsSync).thenReturn(true);
      when(file.delete).thenThrow(
        const FileSystemException('Already removed', '', OSError('', 2)),
      );
      final player = FakeTtsAudioPlayer();
      addTearDown(player.dispose);
      final h = harness(
        engine: FakeTtsEngine(output: file),
        player: player,
      );
      final controller = controllerOf(h.container);
      await controller.speak(sourceId: 'chat', text: 'Answer');
      await controller.stop();
      controller.discardPrepared();
      await pumpEventQueue();
      expect(
        h.container.read(ttsPlaybackControllerProvider).status,
        TtsPlaybackStatus.stopped,
      );
      expect(player.stopCount, 1);
      verify(file.delete).called(1);
    },
  );

  test(
    'failed native shutdown is reported and still deletes private audio',
    () async {
      final logger = MockDomainLogger();
      await getIt.unregister<DomainLogger>();
      getIt.registerSingleton<DomainLogger>(logger);
      final file = MockIoFile();
      when(() => file.path).thenReturn('/tmp/tts_clip.wav');
      when(file.existsSync).thenReturn(true);
      when(file.delete).thenAnswer((_) async => file);
      final player = FakeTtsAudioPlayer(
        stopError: StateError('native stop failed'),
      );
      addTearDown(player.dispose);
      final h = harness(
        engine: FakeTtsEngine(output: file),
        player: player,
      );
      await controllerOf(
        h.container,
      ).speak(sourceId: 'chat', text: 'Private answer');

      h.container.invalidate(ttsPlaybackControllerProvider);
      await h.container.pump();

      expect(player.stopCount, 1);
      verify(file.delete).called(1);
      verify(
        () => logger.error(
          LogDomain.speech,
          any(),
          subDomain: 'ttsPlayback.stop',
          stackTrace: any(named: 'stackTrace'),
        ),
      ).called(1);
    },
  );

  test(
    'WAV permission failures are reported without disclosing its path',
    () async {
      final logger = MockDomainLogger();
      await getIt.unregister<DomainLogger>();
      getIt.registerSingleton<DomainLogger>(logger);
      final file = MockIoFile();
      when(() => file.path).thenReturn('/tmp/tts_clip.wav');
      when(file.existsSync).thenReturn(true);
      when(file.delete).thenThrow(
        const FileSystemException(
          'Permission denied',
          '/private/answer.wav',
          OSError('Permission denied', 13),
        ),
      );
      final player = FakeTtsAudioPlayer();
      addTearDown(player.dispose);
      final h = harness(
        engine: FakeTtsEngine(output: file),
        player: player,
      );
      final controller = controllerOf(h.container);
      await controller.speak(sourceId: 'chat', text: 'Private answer');
      await controller.stop();
      controller.discardPrepared();
      await pumpEventQueue();

      expect(player.stopCount, 1);
      verify(file.delete).called(1);
      final errors = verify(
        () => logger.error(
          LogDomain.speech,
          captureAny(),
          subDomain: 'ttsPlayback.delete',
          stackTrace: any(named: 'stackTrace'),
        ),
      ).captured;
      expect(errors.single.toString(), contains('13'));
      expect(errors.single.toString(), isNot(contains('/private/answer.wav')));
      expect(
        h.container.read(ttsPlaybackControllerProvider).status,
        TtsPlaybackStatus.stopped,
      );
    },
  );

  test('stopping preparation prevents late synthesis from playing', () async {
    final pending = Completer<File>();
    final started = Completer<void>();
    final player = FakeTtsAudioPlayer();
    addTearDown(player.dispose);
    final h = harness(
      engine: FakeTtsEngine(
        pendingSynthesis: pending.future,
        onSynthesize: started.complete,
      ),
      player: player,
    );
    final controller = controllerOf(h.container);
    final speak = controller.speak(
      sourceId: 'private-chat',
      text: 'private text',
    );
    await started.future;
    await controller.stop();
    pending.complete(File('/tmp/nonexistent-lotti-cancelled-tts.wav'));
    await speak;
    expect(player.playCount, 0);
    expect(
      h.container.read(ttsPlaybackControllerProvider).status,
      TtsPlaybackStatus.stopped,
    );
    expect(h.container.read(ttsPlaybackControllerProvider).sourceId, isNull);
  });

  test('reports an error when the engine is unsupported', () async {
    final h = harness(engine: FakeTtsEngine(supported: false));

    await controllerOf(h.container).speak(sourceId: 'task-1', text: 'Hello');

    final state = h.container.read(ttsPlaybackControllerProvider);
    expect(state.status, TtsPlaybackStatus.error);
    expect(state.errorMessage, isNotNull);
  });

  test('installed model: synthesizes with settings, then plays', () async {
    final engine = FakeTtsEngine();
    final player = FakeTtsAudioPlayer();
    addTearDown(player.dispose);
    final h = harness(engine: engine, player: player);

    await controllerOf(h.container).speak(sourceId: 'task-1', text: 'Read me');

    final state = h.container.read(ttsPlaybackControllerProvider);
    expect(state.status, TtsPlaybackStatus.playing);
    expect(state.isActiveFor('task-1'), isTrue);

    // The engine received the default voice + model directory.
    expect(engine.calls.single.text, 'Read me');
    expect(engine.calls.single.voiceId, 'F1');
    expect(engine.calls.single.modelDirectory, '/tmp/tts_model');

    // Playback ran once at the default speed.
    expect(player.playCount, 1);
    expect(player.lastSpeed, 1.0);

    // Statuses passed through synthesizing before playing.
    expect(
      h.states.map((s) => s.status),
      containsAllInOrder([
        TtsPlaybackStatus.synthesizing,
        TtsPlaybackStatus.playing,
      ]),
    );
  });

  test('transitions to stopped when playback completes', () async {
    final player = FakeTtsAudioPlayer();
    addTearDown(player.dispose);
    final h = harness(player: player);

    await controllerOf(h.container).speak(sourceId: 'task-1', text: 'x');
    expect(
      h.container.read(ttsPlaybackControllerProvider).status,
      TtsPlaybackStatus.playing,
    );

    player.complete();
    await pumpEventQueue();

    final state = h.container.read(ttsPlaybackControllerProvider);
    expect(state.status, TtsPlaybackStatus.stopped);
    expect(state.sourceId, isNull);
  });

  group('replay', () {
    test('a clip that played to its end plays again without a second '
        'synthesis', () async {
      final file = preparedFile();
      final engine = FakeTtsEngine(output: file);
      final player = FakeTtsAudioPlayer();
      addTearDown(player.dispose);
      final h = harness(engine: engine, player: player);
      final controller = controllerOf(h.container);

      await controller.speak(sourceId: 'task-1', text: 'Summary');
      player.complete();
      await pumpEventQueue();
      verifyNever(file.delete);

      await controller.speak(sourceId: 'task-1', text: 'Summary');
      expect(engine.calls, hasLength(1));
      expect(player.playCount, 2);
      expect(
        h.container.read(ttsPlaybackControllerProvider).clip?.path,
        '/tmp/tts_clip.wav',
      );
    });

    test('a cloud voice is not asked again for the same words, but is for '
        'another voice', () async {
      final file = preparedFile();
      final cloud = FakeCloudSpeechSynthesizer(output: file);
      final player = FakeTtsAudioPlayer();
      addTearDown(player.dispose);
      final h = harness(player: player, cloud: cloud);
      final controller = controllerOf(h.container);
      Future<void> speak() => controller.speak(
        sourceId: 'task-1',
        text: 'Zwei offen.',
        cloudRoute: cloudRoute,
      );

      await speak();
      player.complete();
      await pumpEventQueue();
      await speak();
      expect(cloud.calls, hasLength(1));
      expect(player.playCount, 2);

      // A different voice for the language is a different clip.
      player.complete();
      await pumpEventQueue();
      await h.container
          .read(ttsSettingsControllerProvider.notifier)
          .setCloudVoice(_mistral, 'de', 'v-de-2');
      await speak();
      expect(cloud.calls, hasLength(2));
    });

    test('a replay still asks whether it may play, and drops the clip when '
        'it may not', () async {
      final file = preparedFile();
      final player = FakeTtsAudioPlayer();
      addTearDown(player.dispose);
      final h = harness(
        engine: FakeTtsEngine(output: file),
        player: player,
      );
      final controller = controllerOf(h.container);

      await controller.speak(sourceId: 'chat', text: 'Private answer');
      player.complete();
      await pumpEventQueue();
      await controller.speak(
        sourceId: 'chat',
        text: 'Private answer',
        canPlay: () async => false,
      );

      expect(player.playCount, 1);
      verify(file.delete).called(1);
    });

    test('a clip its caller no longer allows when it ends is deleted, not '
        'kept', () async {
      final file = preparedFile();
      final engine = FakeTtsEngine(output: file);
      final player = FakeTtsAudioPlayer();
      addTearDown(player.dispose);
      final h = harness(engine: engine, player: player);
      final controller = controllerOf(h.container);
      var allowed = true;
      Future<void> speak() => controller.speak(
        sourceId: 'chat',
        text: 'Private answer',
        canPlay: () async => allowed,
      );

      await speak();
      // Access is lost while it plays; the owner's cleanup may run before or
      // after the completion, and either way nothing is left behind.
      allowed = false;
      player.complete();
      await pumpEventQueue();
      verify(file.delete).called(1);

      allowed = true;
      await speak();
      expect(engine.calls, hasLength(2));
    });

    test('while its caller is still asked, the clip stays where disposal '
        'reaches it', () async {
      final file = preparedFile();
      final player = FakeTtsAudioPlayer();
      addTearDown(player.dispose);
      final h = harness(
        engine: FakeTtsEngine(output: file),
        player: player,
      );
      var asked = 0;
      // Allowed at play; the question at completion never gets an answer.
      final never = Completer<bool>();
      await controllerOf(h.container).speak(
        sourceId: 'chat',
        text: 'Private answer',
        canPlay: () => ++asked == 1 ? Future.syncValue(true) : never.future,
      );
      player.complete();
      await pumpEventQueue();
      expect(asked, 2);
      verifyNever(file.delete);

      h.container.dispose();
      await pumpEventQueue();
      verify(file.delete).called(1);
    });

    test('other words, or disposal, delete the kept clip', () async {
      final kept = preparedFile();
      final next = MockIoFile();
      when(() => next.path).thenReturn('/tmp/tts_next.wav');
      when(next.existsSync).thenReturn(true);
      when(next.delete).thenAnswer((_) async => next);
      final engine = FakeTtsEngine(output: kept);
      final player = FakeTtsAudioPlayer();
      addTearDown(player.dispose);
      final h = harness(engine: engine, player: player);
      final controller = controllerOf(h.container);

      await controller.speak(sourceId: 'task-1', text: 'Summary');
      player.complete();
      await pumpEventQueue();
      engine.output = next;
      await controller.speak(sourceId: 'task-1', text: 'A new summary');
      await pumpEventQueue();
      verify(kept.delete).called(1);

      player.complete();
      await pumpEventQueue();
      h.container.dispose();
      await pumpEventQueue();
      verify(next.delete).called(1);
    });
  });

  test('missing model: asks with the model, then downloads with progress '
      'before synthesizing', () async {
    final repo = FakeTtsModelRepository(installed: false);
    final h = harness(repo: repo);
    final asked = <TtsModelOption>[];

    await controllerOf(h.container).speak(
      sourceId: 'task-1',
      text: 'x',
      confirmModelDownload: (model) async {
        asked.add(model);
        // Nothing has started downloading while the user is being asked.
        expect(repo.ensureCount, 0);
        return true;
      },
    );

    expect(asked.map((m) => m.id), [kDefaultTtsModelId]);
    expect(repo.ensureCount, 1);
    final statuses = h.states.map((s) => s.status).toList();
    expect(
      statuses,
      containsAllInOrder([
        TtsPlaybackStatus.downloadingModel,
        TtsPlaybackStatus.synthesizing,
        TtsPlaybackStatus.playing,
      ]),
    );
    // Progress was surfaced while downloading.
    final downloadStates = h.states.where(
      (s) => s.status == TtsPlaybackStatus.downloadingModel,
    );
    expect(downloadStates.map((s) => s.downloadProgress), contains(0.5));
  });

  group('missing model without consent', () {
    test(
      'a declined download fetches and speaks nothing, and ends quietly',
      () async {
        final repo = FakeTtsModelRepository(installed: false);
        final engine = FakeTtsEngine();
        final h = harness(repo: repo, engine: engine);

        await controllerOf(h.container).speak(
          sourceId: 'task-1',
          text: 'x',
          confirmModelDownload: (_) async => false,
        );

        expect(repo.ensureCount, 0);
        expect(engine.calls, isEmpty);
        expect(
          h.states.map((s) => s.status),
          isNot(contains(TtsPlaybackStatus.downloadingModel)),
        );
        final state = h.container.read(ttsPlaybackControllerProvider);
        expect(state.status, TtsPlaybackStatus.stopped);
        expect(state.sourceId, isNull);
        expect(state.errorMessage, isNull);
      },
    );

    test('without a way to ask, nothing downloads', () async {
      final repo = FakeTtsModelRepository(installed: false);
      final engine = FakeTtsEngine();
      final h = harness(repo: repo, engine: engine);

      await controllerOf(h.container).speak(sourceId: 'task-1', text: 'x');

      expect(repo.ensureCount, 0);
      expect(engine.calls, isEmpty);
      expect(
        h.container.read(ttsPlaybackControllerProvider).status,
        TtsPlaybackStatus.stopped,
      );
    });

    test('an installed model is never asked about', () async {
      final h = harness();
      var asked = false;

      await controllerOf(h.container).speak(
        sourceId: 'task-1',
        text: 'x',
        confirmModelDownload: (_) async => asked = true,
      );

      expect(asked, isFalse);
      expect(
        h.container.read(ttsPlaybackControllerProvider).status,
        TtsPlaybackStatus.playing,
      );
    });

    test('preparation never downloads the model', () async {
      final repo = FakeTtsModelRepository(installed: false);
      final engine = FakeTtsEngine();
      final h = harness(repo: repo, engine: engine);

      await controllerOf(h.container).prepare(
        sourceId: 'chat',
        text: 'Answer',
        canPrepare: () async => true,
      );

      expect(repo.ensureCount, 0);
      expect(engine.calls, isEmpty);
    });
  });

  test('ignores a second speak while already busy', () async {
    final engine = FakeTtsEngine();
    final player = FakeTtsAudioPlayer();
    addTearDown(player.dispose);
    final h = harness(engine: engine, player: player);

    await controllerOf(h.container).speak(sourceId: 'task-1', text: 'first');
    await controllerOf(h.container).speak(sourceId: 'task-2', text: 'second');

    final state = h.container.read(ttsPlaybackControllerProvider);
    expect(state.sourceId, 'task-1');
    expect(engine.calls, hasLength(1));
  });

  test('stop() stops the player and returns to stopped', () async {
    final player = FakeTtsAudioPlayer();
    addTearDown(player.dispose);
    final h = harness(player: player);

    await controllerOf(h.container).speak(sourceId: 'task-1', text: 'x');
    await controllerOf(h.container).stop();

    expect(player.stopCount, 1);
    expect(
      h.container.read(ttsPlaybackControllerProvider).status,
      TtsPlaybackStatus.stopped,
    );
  });

  test('updates position from the player while playing', () async {
    final player = FakeTtsAudioPlayer();
    addTearDown(player.dispose);
    final h = harness(player: player);

    await controllerOf(h.container).speak(sourceId: 'task-1', text: 'x');
    player.emitPosition(const Duration(seconds: 2));
    await pumpEventQueue();

    expect(
      h.container.read(ttsPlaybackControllerProvider).position,
      const Duration(seconds: 2),
    );
  });

  test('adopts the duration the player reports while playing', () async {
    final player = FakeTtsAudioPlayer();
    addTearDown(player.dispose);
    final h = harness(player: player);

    await controllerOf(h.container).speak(sourceId: 'task-1', text: 'x');
    player.emitDuration(const Duration(seconds: 42));
    await pumpEventQueue();

    expect(
      h.container.read(ttsPlaybackControllerProvider).duration,
      const Duration(seconds: 42),
    );
  });

  group('clip', () {
    // The fake engine writes every utterance to this file.
    const path = '/tmp/fake_tts_output.wav';

    test('names the clip and its words while it plays', () async {
      final player = FakeTtsAudioPlayer();
      addTearDown(player.dispose);
      final h = harness(player: player);

      await controllerOf(
        h.container,
      ).speak(sourceId: 'task-1', text: 'Four things today.');

      final state = h.container.read(ttsPlaybackControllerProvider);
      expect(state.status, TtsPlaybackStatus.playing);
      expect(state.clip, (path: path, text: 'Four things today.'));
    });

    test('is not named before playback starts', () async {
      final player = FakeTtsAudioPlayer();
      addTearDown(player.dispose);
      final h = harness(player: player);

      await controllerOf(h.container).speak(sourceId: 'task-1', text: 'x');

      final beforePlaying = h.states.where(
        (s) => s.status != TtsPlaybackStatus.playing,
      );
      expect(beforePlaying, isNotEmpty);
      expect(beforePlaying.map((s) => s.clip), everyElement(isNull));
    });

    test('is cleared when playback completes', () async {
      final player = FakeTtsAudioPlayer();
      addTearDown(player.dispose);
      final h = harness(player: player);

      await controllerOf(h.container).speak(sourceId: 'task-1', text: 'x');
      player.complete();
      await pumpEventQueue();

      expect(h.container.read(ttsPlaybackControllerProvider).clip, isNull);
    });

    test('is cleared when playback is stopped', () async {
      final player = FakeTtsAudioPlayer();
      addTearDown(player.dispose);
      final h = harness(player: player);

      await controllerOf(h.container).speak(sourceId: 'task-1', text: 'x');
      await controllerOf(h.container).stop();

      expect(h.container.read(ttsPlaybackControllerProvider).clip, isNull);
    });

    test('is cleared when the player fails to play the clip', () async {
      final player = FakeTtsAudioPlayer(playError: StateError('no output'));
      addTearDown(player.dispose);
      final h = harness(player: player);

      await controllerOf(h.container).speak(sourceId: 'task-1', text: 'x');

      final state = h.container.read(ttsPlaybackControllerProvider);
      expect(state.status, TtsPlaybackStatus.error);
      expect(state.clip, isNull);
      // It was named while playback was attempted.
      expect(h.states.map((s) => s.clip), contains((path: path, text: 'x')));
    });
  });

  group('stopReadAloudForRecording', () {
    late MockDomainLogger logger;

    setUp(() => logger = MockDomainLogger());

    /// Runs the helper on a fresh container; [voice] is built first unless
    /// null, as it is once any surface has shown a play control.
    Future<ProviderContainer> run(FixedTtsPlayback? voice) async {
      final silence = FutureProvider<void>(stopReadAloudForRecording);
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          domainLoggerProvider.overrideWithValue(logger),
          if (voice != null)
            ttsPlaybackControllerProvider.overrideWith(() => voice),
        ]),
      );
      addTearDown(container.dispose);
      if (voice != null) container.read(ttsPlaybackControllerProvider);
      await container.read(silence.future);
      return container;
    }

    for (final status in [
      TtsPlaybackStatus.playing,
      TtsPlaybackStatus.synthesizing,
      TtsPlaybackStatus.downloadingModel,
    ]) {
      test('stops a voice that is ${status.name}', () async {
        final voice = FixedTtsPlayback(TtsPlaybackState(status: status));

        await run(voice);

        expect(voice.events, ['tts.stop']);
      });
    }

    for (final status in [
      TtsPlaybackStatus.idle,
      TtsPlaybackStatus.stopped,
      TtsPlaybackStatus.error,
    ]) {
      test('leaves a voice that is ${status.name} alone', () async {
        final voice = FixedTtsPlayback(TtsPlaybackState(status: status));

        await run(voice);

        expect(voice.events, isEmpty);
      });
    }

    test('does not build a voice that was never used', () async {
      final container = await run(null);

      expect(container.read(ttsPlaybackControllerProvider.exists), isFalse);
    });

    // The regression: a clip that just ended could still be releasing the
    // audio session when the recorder took it, and deactivate it under the
    // recording.
    test('waits for the player to let go of the audio session, even after a '
        'clip that already ended', () async {
      final letting = Completer<void>();
      final player = FakeTtsAudioPlayer()..settling = letting;
      final silence = FutureProvider<void>(stopReadAloudForRecording);
      final container = ProviderContainer(
        overrides: withServiceOverrides([
          domainLoggerProvider.overrideWithValue(logger),
          ttsPlaybackControllerProvider.overrideWith(
            () => FixedTtsPlayback(
              const TtsPlaybackState(status: TtsPlaybackStatus.stopped),
            ),
          ),
          ttsAudioPlayerProvider.overrideWithValue(player),
        ]),
      );
      addTearDown(container.dispose);
      container
        ..read(ttsPlaybackControllerProvider)
        ..read(ttsAudioPlayerProvider);
      var done = false;
      unawaited(container.read(silence.future).then((_) => done = true));
      await pumpEventQueue();
      expect(done, isFalse);
      letting.complete();
      await pumpEventQueue();
      expect(done, isTrue);
    });

    test('does not build a player just to wait for it', () async {
      final container = await run(
        FixedTtsPlayback(
          const TtsPlaybackState(status: TtsPlaybackStatus.stopped),
        ),
      );
      expect(container.read(ttsAudioPlayerProvider.exists), isFalse);
    });

    test('logs and swallows a failure to stop', () async {
      final voice = FixedTtsPlayback(
        const TtsPlaybackState(status: TtsPlaybackStatus.playing),
        stopError: StateError('player gone'),
      );

      await run(voice);

      expect(voice.events, ['tts.stop']);
      verify(
        () => logger.log(
          LogDomain.speech,
          any<String>(that: contains('player gone')),
          subDomain: 'stopReadAloudForRecording',
        ),
      ).called(1);
    });
  });

  group('transport', () {
    late FakeTtsAudioPlayer player;
    late ({ProviderContainer container, List<TtsPlaybackState> states}) h;

    TtsPlaybackState state() => h.container.read(ttsPlaybackControllerProvider);
    TtsPlaybackController controller() => controllerOf(h.container);

    /// Speaks a whole clip of 10 s, played to 4 s.
    Future<void> playing({FakeTtsAudioPlayer? using}) async {
      player = using ?? FakeTtsAudioPlayer();
      addTearDown(player.dispose);
      h = harness(player: player);
      await controller().speak(sourceId: 'task-1', text: 'Two items left.');
      player
        ..emitDuration(const Duration(seconds: 10))
        ..emitPosition(const Duration(seconds: 4));
      await pumpEventQueue();
    }

    test('pause holds the utterance, its clip and its place; resume plays '
        'it on', () async {
      await playing();
      final clip = state().clip;

      await controller().pause();
      expect(state().status, TtsPlaybackStatus.paused);
      expect(state().isBusy, isTrue);
      expect(state().isActiveFor('task-1'), isTrue);
      expect(state().clip, clip);
      expect(state().position, const Duration(seconds: 4));
      expect(player.pauseCount, 1);
      expect(player.stopCount, 0);

      // The playhead the player reports while held does not move it.
      player.emitPosition(const Duration(seconds: 5));
      await pumpEventQueue();
      expect(state().position, const Duration(seconds: 4));

      await controller().resume();
      expect(state().status, TtsPlaybackStatus.playing);
      expect(player.resumeCount, 1);
    });

    test('pause and resume do nothing out of turn', () async {
      await playing();
      await controller().resume();
      expect(player.resumeCount, 0);
      await controller().pause();
      await controller().pause();
      expect(player.pauseCount, 1);

      await controller().stop();
      await controller().resume();
      expect(player.resumeCount, 0);
      expect(state().status, TtsPlaybackStatus.stopped);
    });

    test('a paused utterance stops like a playing one', () async {
      await playing();
      await controller().pause();
      await controller().stop();

      expect(state().status, TtsPlaybackStatus.stopped);
      expect(state().isBusy, isFalse);
      expect(state().clip, isNull);
    });

    test('skip moves the playhead by the step, kept within the clip', () async {
      await playing();

      await controller().skip(const Duration(seconds: 15));
      expect(state().position, const Duration(seconds: 10));
      await controller().skip(const Duration(seconds: -15));
      expect(state().position, Duration.zero);
      await controller().seekTo(const Duration(seconds: 3));
      expect(state().position, const Duration(seconds: 3));
      expect(player.seeks, const [
        Duration(seconds: 10),
        Duration.zero,
        Duration(seconds: 3),
      ]);
    });

    test('a paused utterance can be moved and stays paused', () async {
      await playing();
      await controller().pause();
      await controller().skip(const Duration(seconds: -2));

      expect(state().status, TtsPlaybackStatus.paused);
      expect(state().position, const Duration(seconds: 2));
      expect(player.seeks, const [Duration(seconds: 2)]);
    });

    test('a player that refuses leaves the utterance as it was', () async {
      final refusing = _RefusingPlayer();
      await playing(using: refusing);

      await controller().pause();
      expect(state().status, TtsPlaybackStatus.paused);
      await controller().resume();
      expect(state().status, TtsPlaybackStatus.playing);
      await controller().seekTo(const Duration(seconds: 1));
      expect(state().position, const Duration(seconds: 1));
    });

    test('a reading played to its end names its source as finished, which '
        'a stop or another reading forgets', () async {
      await playing();
      player.complete();
      await pumpEventQueue();
      expect(state().status, TtsPlaybackStatus.stopped);
      expect(state().finishedSourceId, 'task-1');

      await controller().speak(sourceId: 'task-2', text: 'Other words.');
      expect(state().finishedSourceId, isNull);
      await controller().stop();
      expect(state().finishedSourceId, isNull);
    });

    test('seeking while nothing plays does nothing', () async {
      player = FakeTtsAudioPlayer();
      addTearDown(player.dispose);
      h = harness(player: player);

      await controller().seekTo(const Duration(seconds: 3));
      await controller().pause();

      expect(player.seeks, isEmpty);
      expect(player.pauseCount, 0);
      expect(state().status, TtsPlaybackStatus.idle);
    });
  });

  group('an on-device voice that writes its speech while it makes it', () {
    const text = 'One sentence. Another one.';
    late Directory temp;
    late StreamController<Uint8List> audio;
    late FakeTtsAudioPlayer player;
    late FakeStreamingTtsEngine engine;
    late ({ProviderContainer container, List<TtsPlaybackState> states}) h;
    const rate = 44100 * 2;

    setUp(() {
      temp = Directory.systemTemp.createTempSync('tts_device_stream_test');
      addTearDown(() => temp.deleteSync(recursive: true));
      audio = StreamController<Uint8List>();
      player = FakeTtsAudioPlayer();
      addTearDown(player.dispose);
      engine = FakeStreamingTtsEngine(
        streamed: (_) => audio.stream,
        directory: temp,
      );
      h = harness(player: player, engine: engine);
    });

    TtsPlaybackState state() => h.container.read(ttsPlaybackControllerProvider);

    test('plays once the lead is written, its length a guess until the clip '
        'is whole, and seeks only within what exists', () async {
      final speaking = controllerOf(
        h.container,
      ).speak(sourceId: 'task-1', text: text);
      while (engine.growing.isEmpty) {
        await pumpEventQueue();
      }
      final growing = engine.growing.single;
      audio.add(Uint8List(GrowingSpeechClip.playableBytes));
      await speaking;

      expect(state().status, TtsPlaybackStatus.playing);
      expect(player.openedGrowing, [true]);
      expect(state().clip, (path: '', text: text));
      expect(state().durationIsFinal, isFalse);
      const written = Duration(
        microseconds:
            (GrowingSpeechClip.playableBytes - GrowingSpeechClip.headerBytes) *
            Duration.microsecondsPerSecond ~/
            rate,
      );
      expect(growing.written, written);
      expect(state().available, written);
      expect(
        state().duration,
        estimatedSpeechLength(text) > written
            ? estimatedSpeechLength(text)
            : written,
      );

      // Not past what exists, less a margin the player needs to play on.
      await controllerOf(h.container).seekTo(const Duration(minutes: 1));
      expect(player.seeks.single, written - const Duration(seconds: 1));

      // The player's own idea of the length of a file still being written
      // is not it.
      player.emitDuration(const Duration(hours: 1));
      await pumpEventQueue();
      expect(state().duration, isNot(const Duration(hours: 1)));

      audio.add(Uint8List(rate));
      await audio.close();
      await growing.done;
      await pumpEventQueue();
      expect(state().clip, (path: growing.file.path, text: text));
      expect(state().durationIsFinal, isTrue);
      expect(state().duration, growing.written);
    });

    test(
      'a synthesis that fails before any audio surfaces as an error',
      () async {
        final speaking = controllerOf(
          h.container,
        ).speak(sourceId: 'task-1', text: text);
        while (engine.growing.isEmpty) {
          await pumpEventQueue();
        }
        audio.addError(StateError('onnx failed'));
        await audio.close();
        await speaking;

        expect(state().status, TtsPlaybackStatus.error);
        expect(player.playCount, 0);
      },
    );

    Future<GrowingSpeechClip> started() async {
      while (engine.growing.isEmpty) {
        await pumpEventQueue();
      }
      return engine.growing.single;
    }

    test('a text the voice makes no audio of ends quietly', () async {
      final speaking = controllerOf(
        h.container,
      ).speak(sourceId: 'task-1', text: text);
      final growing = await started();
      await audio.close();
      await speaking;

      expect(state().status, TtsPlaybackStatus.stopped);
      expect(player.playCount, 0);
      expect(growing.file.existsSync(), isFalse);
    });

    test('a clip that becomes whole while paused is named, and stays '
        'paused', () async {
      final speaking = controllerOf(
        h.container,
      ).speak(sourceId: 'task-1', text: text);
      final growing = await started();
      audio.add(Uint8List(GrowingSpeechClip.playableBytes));
      await speaking;
      await controllerOf(h.container).pause();

      await audio.close();
      await growing.done;
      await pumpEventQueue();
      expect(state().status, TtsPlaybackStatus.paused);
      expect(state().clip, (path: growing.file.path, text: text));
      expect(state().durationIsFinal, isTrue);
    });

    test('a clip that becomes whole after a stop is not named', () async {
      final speaking = controllerOf(
        h.container,
      ).speak(sourceId: 'task-1', text: text);
      final growing = await started();
      audio.add(Uint8List(GrowingSpeechClip.playableBytes));
      await speaking;
      await controllerOf(h.container).stop();

      await audio.close();
      await growing.done;
      await pumpEventQueue();
      expect(state().status, TtsPlaybackStatus.stopped);
      expect(state().clip, isNull);
    });

    test('a stop while the clip is being started never plays it', () async {
      final opening = Completer<void>();
      final slow = FakeStreamingTtsEngine(
        streamed: (_) => audio.stream,
        directory: temp,
        starting: opening.future,
      );
      h = harness(player: player, engine: slow);
      final speaking = controllerOf(
        h.container,
      ).speak(sourceId: 'task-1', text: text);
      while (slow.growing.isEmpty) {
        await pumpEventQueue();
      }
      await controllerOf(h.container).stop();
      opening.complete();
      audio.add(Uint8List(GrowingSpeechClip.playableBytes));
      await audio.close();
      await speaking;
      await pumpEventQueue();

      expect(player.playCount, 0);
      expect(slow.growing.single.file.existsSync(), isFalse);
    });
  });
}

/// A player whose pause, resume and seek all fail.
class _RefusingPlayer extends FakeTtsAudioPlayer {
  @override
  Future<void> pause() async => throw StateError('no pause');

  @override
  Future<void> resume() async => throw StateError('no resume');

  @override
  Future<void> seek(Duration position) async => throw StateError('no seek');
}
