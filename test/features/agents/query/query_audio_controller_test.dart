import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/audio_player_state.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/query/query_audio_controller.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai_consumption/service/ai_interaction_capture.dart';
import 'package:lotti/features/lockdown/state/lockdown_controller.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/features/tts/state/tts_settings_controller.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/providers/audio_player_controller.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/utils/consts.dart';
import 'package:media_kit/media_kit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../helpers/service_overrides.dart';
import '../../../mocks/mocks.dart';
import '../../../test_data/test_data.dart';
import '../../../widget_test_utils.dart';
import '../../ai_consumption/test_utils.dart';
import '../../tts/test_utils.dart';
import '../test_data/ai_config_factories.dart';
import '../ui/evolution/widgets/evolution_recorder_test_utils.dart';
import 'query_audio_test_bench.dart';

void main() {
  const key = QueryAudioTestBench.key;
  final provider = queryAudioControllerProvider(key);
  late QueryAudioTestBench bench;
  late ProviderContainer container;
  late ProviderSubscription<QueryAudioState> subscription;
  late QueryAudioController controller;
  setUpAll(registerAllFallbackValues);
  setUp(() async {
    await setUpTestGetIt();
    getIt.registerSingleton<EntitiesCacheService>(MockEntitiesCacheService());
    bench = QueryAudioTestBench();
    container = ProviderContainer(
      overrides: withServiceOverrides(bench.overrides),
    );
    subscription = container.listen(provider, (_, _) {});
    controller = container.read(provider.notifier);
    await container.read(configFlagProvider('private').future);
    await container.read(configFlagProvider(enableAiSummaryTtsFlag).future);
    await container.read(queryChatDataProvider(key.home).future);
  });
  tearDown(() async {
    await controller.stop();
    subscription.close();
    container.dispose();
    await bench.close();
    await tearDownTestGetIt();
  });
  Future<void> enablePreparation() => container
      .read(ttsSettingsControllerProvider.notifier)
      .setAutoPrepareChatAudio(enabled: true);

  test(
    'chat audio stays opt-in, then prepares a published answer without autoplay',
    () async {
      await pumpEventQueue();
      expect(bench.engine.calls, isEmpty);
      await enablePreparation();
      await pumpEventQueue();
      expect(bench.engine.calls, hasLength(1));
      expect(bench.engine.calls.single.text, 'Keep the feeder latch.');
      expect(bench.speechPlayer.playCount, 0);
      expect(container.read(provider).status, QueryAudioStatus.idle);
      // An unrelated projection refresh must not synthesize the same reply again.
      bench.history.add(bench.snapshot());
      await pumpEventQueue();
      expect(bench.engine.calls, hasLength(1));
      await controller.speakAnswer(
        fallbackLanguageCode: 'en',
        answerId: 'answer',
      );
      expect(bench.engine.calls, hasLength(1));
      expect(bench.speechPlayer.playCount, 1);
    },
  );

  ResolvedProfile cloudProfile() {
    final mistral = bench.profile!.thinkingProvider;
    return ResolvedProfile(
      thinkingModelId: 'thinking',
      thinkingProvider: mistral,
      speechModelId: 'voxtral-mini-tts-3-0',
      speechProvider: mistral,
      speechModel: testAiModel(
        id: 'voice-row',
        providerModelId: 'voxtral-mini-tts-3-0',
      ),
    );
  }

  test("a cloud voice reads the answer in the task's language", () async {
    bench.profile = cloudProfile();
    final task = bench.entries['task']! as Task;
    bench.entries['task'] = task.copyWith(
      data: task.data.copyWith(languageCode: 'de'),
    );
    bench.history.add(bench.snapshot());
    await pumpEventQueue();

    await controller.speakAnswer(
      fallbackLanguageCode: 'en',
      answerId: 'answer',
    );

    final call = bench.cloud.calls.single;
    expect(call.text, 'Keep the feeder latch.');
    expect(call.route.model.providerModelId, 'voxtral-mini-tts-3-0');
    expect(call.route.languageCode, 'de');
    expect(bench.engine.calls, isEmpty);
  });

  test('outside a task language the app language picks the voice', () async {
    bench.profile = cloudProfile();
    final task = bench.entries['task']! as Task;
    bench.entries['task'] = task.copyWith(
      data: task.data.copyWith(languageCode: null),
    );
    bench.history.add(bench.snapshot());
    await pumpEventQueue();

    await controller.speakAnswer(
      fallbackLanguageCode: 'fr',
      answerId: 'answer',
    );

    expect(bench.cloud.calls.single.route.languageCode, 'fr');
  });

  test('a cloud voice is never prepared ahead of a play', () async {
    bench.profile = cloudProfile();
    await enablePreparation();
    await pumpEventQueue();

    expect(bench.engine.calls, isEmpty);
    expect(bench.cloud.calls, isEmpty);
  });

  test(
    'only a newly published answer triggers preparation, never a question',
    () async {
      bench.events.removeWhere((e) => e.data is QueryChatAnswer);
      bench.history.add(bench.snapshot());
      await enablePreparation();
      await pumpEventQueue();
      expect(bench.engine.calls, isEmpty);
      bench.addEvent(
        'question-next',
        const QueryChatEventData.question(text: 'And now?'),
      );
      bench.history.add(bench.snapshot());
      await pumpEventQueue();
      expect(bench.engine.calls, isEmpty);
      bench.addEvent(
        'answer-next',
        const QueryChatEventData.answer(
          questionId: 'question-next',
          text: 'The feeder is ready.',
          coverage: QueryCoverage(),
        ),
      );
      bench.history.add(bench.snapshot());
      await pumpEventQueue();
      expect(bench.engine.calls, hasLength(1));
      expect(bench.engine.calls.single.text, 'The feeder is ready.');
      expect(bench.speechPlayer.playCount, 0);
    },
  );

  test(
    'stop invalidates automatic preparation queued for the next microtask',
    () async {
      final saving = enablePreparation();
      await controller.stop();
      await saving;
      await pumpEventQueue();
      expect(bench.engine.calls, isEmpty);
      expect(bench.speechPlayer.playCount, 0);
    },
  );

  group('a finished answer kept for a replay', () {
    MockIoFile clip() {
      final file = MockIoFile();
      when(() => file.path).thenReturn('/tmp/answer.wav');
      when(file.existsSync).thenReturn(true);
      when(file.delete).thenAnswer((_) async => file);
      return file;
    }

    test('replays without reading it again', () async {
      final file = clip();
      bench.engine = FakeTtsEngine(output: file);
      await controller.speakAnswer(
        fallbackLanguageCode: 'en',
        answerId: 'answer',
      );
      bench.speechPlayer.complete();
      await pumpEventQueue();
      await controller.speakAnswer(
        fallbackLanguageCode: 'en',
        answerId: 'answer',
      );
      expect(bench.engine.calls, hasLength(1));
      expect(bench.speechPlayer.playCount, 2);
      verifyNever(file.delete);
    });

    test('is deleted when it finishes just as the chat lets go', () async {
      final file = clip();
      bench.engine = FakeTtsEngine(output: file);
      await controller.speakAnswer(
        fallbackLanguageCode: 'en',
        answerId: 'answer',
      );
      // The completion is already queued when the last listener goes.
      bench.speechPlayer.complete();
      subscription.close();
      await pumpEventQueue();
      verify(file.delete).called(1);
    });

    test("another answer drops the last one's clip, even when the voice "
        'refuses the new one', () async {
      final file = clip();
      final local = bench.profile;
      // No on-device voice on this platform: the cloud reads the first
      // answer, then the profile switches to the local voice.
      bench
        ..engine = FakeTtsEngine(supported: false)
        ..profile = cloudProfile()
        ..cloud.output = file;
      await controller.speakAnswer(
        fallbackLanguageCode: 'en',
        answerId: 'answer',
      );
      bench.speechPlayer.complete();
      await pumpEventQueue();
      verifyNever(file.delete);

      bench
        ..profile = local
        ..addEvent(
          'question-next',
          const QueryChatEventData.question(text: 'And now?'),
        )
        ..addEvent(
          'answer-next',
          const QueryChatEventData.answer(
            questionId: 'question-next',
            text: 'The feeder is ready.',
            coverage: QueryCoverage(),
          ),
        );
      bench.history.add(bench.snapshot());
      container.invalidate(queryProfileProvider(key.home));
      await pumpEventQueue();
      await controller.speakAnswer(
        fallbackLanguageCode: 'en',
        answerId: 'answer-next',
      );
      await pumpEventQueue();
      verify(file.delete).called(1);
    });

    test('is deleted when the chat stops, though nothing is playing', () async {
      final file = clip();
      bench.engine = FakeTtsEngine(output: file);
      await controller.speakAnswer(
        fallbackLanguageCode: 'en',
        answerId: 'answer',
      );
      bench.speechPlayer.complete();
      await pumpEventQueue();
      verifyNever(file.delete);

      await controller.stop();
      await pumpEventQueue();
      verify(file.delete).called(1);
    });
  });

  test('stopping speech does not restart automatic preparation', () async {
    await enablePreparation();
    await pumpEventQueue();
    await controller.speakAnswer(
      fallbackLanguageCode: 'en',
      answerId: 'answer',
    );
    expect(bench.engine.calls, hasLength(1));
    await controller.stop();
    await pumpEventQueue();
    expect(bench.engine.calls, hasLength(1));
    expect(bench.speechPlayer.playCount, 1);
    expect(container.read(provider).status, QueryAudioStatus.idle);
  });

  test(
    'a new reply deferred during playback is prepared after completion',
    () async {
      await enablePreparation();
      await pumpEventQueue();
      await controller.speakAnswer(
        fallbackLanguageCode: 'en',
        answerId: 'answer',
      );
      bench
        ..addEvent(
          'question-next',
          const QueryChatEventData.question(text: 'And now?'),
        )
        ..addEvent(
          'answer-next',
          const QueryChatEventData.answer(
            questionId: 'question-next',
            text: 'The feeder is ready.',
            coverage: QueryCoverage(),
          ),
        );
      bench.history.add(bench.snapshot());
      await pumpEventQueue();
      expect(bench.engine.calls, hasLength(1));
      bench.speechPlayer.complete();
      await pumpEventQueue();
      expect(bench.engine.calls.map((e) => e.text), [
        'Keep the feeder latch.',
        'The feeder is ready.',
      ]);
      expect(bench.speechPlayer.playCount, 1);
    },
  );

  test('play joins preparation already running for the saved answer', () async {
    final pending = Completer<File>();
    final started = Completer<void>();
    bench.engine = FakeTtsEngine(
      pendingSynthesis: pending.future,
      onSynthesize: started.complete,
    );
    await enablePreparation();
    await started.future;
    final speaking = controller.speakAnswer(
      fallbackLanguageCode: 'en',
      answerId: 'answer',
    );
    await pumpEventQueue();
    expect(bench.speechPlayer.playCount, 0);
    pending.complete(File('/tmp/absent-prepared-query.wav'));
    await speaking;
    expect(bench.engine.calls, hasLength(1));
    expect(bench.speechPlayer.playCount, 1);
  });

  for (final reason in [
    'opt-out',
    'feature-disabled',
    'navigation',
    'deleted-chat',
    'hidden-source',
    'lockdown',
  ]) {
    test('$reason discards late automatic audio without playing it', () async {
      final pending = Completer<File>();
      final started = Completer<void>();
      final file = MockIoFile();
      when(file.existsSync).thenReturn(true);
      when(file.delete).thenAnswer((_) async => file);
      bench.engine = FakeTtsEngine(
        pendingSynthesis: pending.future,
        onSynthesize: started.complete,
      );
      await enablePreparation();
      await started.future;
      switch (reason) {
        case 'opt-out':
          await container
              .read(ttsSettingsControllerProvider.notifier)
              .setAutoPrepareChatAudio(enabled: false);
        case 'feature-disabled':
          bench.ttsEnabled.add(false);
        case 'navigation':
          subscription.close();
        case 'deleted-chat':
          bench.events.clear();
          bench.history.add(bench.snapshot());
        case 'hidden-source':
          bench.audio = bench.audio.copyWith(
            meta: bench.audio.meta.copyWith(private: true),
          );
          bench.history.add(bench.snapshot());
        case 'lockdown':
          container
              .read(lockdownControllerProvider.notifier)
              .lockToCategory('other');
      }
      await container.pump();
      pending.complete(file);
      await pumpEventQueue();
      expect(bench.engine.calls, hasLength(1));
      expect(bench.speechPlayer.playCount, 0);
      verify(file.delete).called(1);
    });
  }

  Future<void> play({bool generate = false}) => controller.playEvidence(
    actionId: 'answer:0',
    evidence: bench.evidence,
    generate: generate,
  );

  test(
    'navigation reports native disposal failure without retaining playback',
    () async {
      final logger = MockDomainLogger();
      await getIt.unregister<DomainLogger>();
      getIt.registerSingleton<DomainLogger>(logger);
      final local = ProviderContainer(
        overrides: withServiceOverrides(bench.overrides),
      );
      addTearDown(local.dispose);
      final listener = local.listen(provider, (_, _) {});
      await local.read(configFlagProvider('private').future);
      await local.read(queryChatDataProvider(key.home).future);
      await local
          .read(provider.notifier)
          .playEvidence(
            actionId: 'answer:0',
            evidence: bench.evidence,
          );
      expect(local.read(provider).status, QueryAudioStatus.playing);
      when(
        bench.player.dispose,
      ).thenAnswer((_) async => throw StateError('native disposal failed'));

      listener.close();
      await local.pump();

      verify(bench.player.dispose).called(1);
      verify(
        () => logger.error(
          LogDomain.speech,
          any(),
          subDomain: 'queryAudio.release',
          stackTrace: any(named: 'stackTrace'),
        ),
      ).called(1);
      expect(local.read(provider.exists), isFalse);
    },
  );

  test(
    'default audio providers enrich and play an archived file with attribution',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'lotti_query_audio_',
      );
      addTearDown(() => directory.delete(recursive: true));
      final live = QueryAudioTestBench(useDefaultAudioServices: true);
      addTearDown(live.close);
      final attribution = AiInteractionCaptureTestBench.create();
      getIt
        ..registerSingleton<Directory>(directory)
        ..registerSingleton<PersistenceLogic>(live.persistence)
        ..registerSingleton<AiInteractionCapture>(attribution.capture);
      final recording = File(
        '${directory.path}${live.audio.data.audioDirectory}${live.audio.data.audioFile}',
      );
      await recording.parent.create(recursive: true);
      await recording.writeAsBytes(live.bytes);
      live.audio = live.audio.copyWith(
        data: live.audio.data.copyWith(transcriptTimings: {}),
      );
      final wired = ProviderContainer(
        overrides: withServiceOverrides(live.overrides),
      );
      addTearDown(wired.dispose);
      final listener = wired.listen(provider, (_, _) {});
      addTearDown(listener.close);
      await wired.read(configFlagProvider('private').future);
      await wired.read(queryChatDataProvider(key.home).future);
      final actions = wired.read(provider.notifier);
      await http.runWithClient(
        () => actions.playEvidence(
          actionId: 'answer:0',
          evidence: live.evidence,
          generate: true,
        ),
        live.createTimingClient,
      );
      expect(live.requests, 1);
      expect(live.writes, 1);
      expect(wired.read(provider).status, QueryAudioStatus.playing);
      final media =
          verify(
                () => live.player.open(captureAny(), play: false),
              ).captured.single
              as Media;
      expect(media.uri, recording.path);
      expect(media.start, const Duration(seconds: 95));
      expect(
        attribution.recordedInteractions.single.entryId,
        live.audio.meta.id,
      );
      expect(await recording.readAsBytes(), live.bytes);
      await actions.stop();
    },
  );

  test(
    'cached evidence opens only its bounded original recording without inference',
    () async {
      await play();
      final media =
          verify(
                () => bench.player.open(captureAny(), play: false),
              ).captured.single
              as Media;
      expect(media.uri, bench.file.path);
      expect(media.start, const Duration(seconds: 95));
      expect(media.end, const Duration(seconds: 155));
      verify(bench.player.play).called(1);
      expect(bench.requests, 0);
      expect(bench.writes, 0);
      expect(container.read(provider).status, QueryAudioStatus.playing);
      bench.completion.add(true);
      await container.pump();
      expect(container.read(provider).status, QueryAudioStatus.idle);
      verify(bench.player.dispose).called(1);
    },
  );

  test(
    'explicit enrichment saves timing without changing the original note',
    () async {
      bench.audio = bench.audio.copyWith(
        data: bench.audio.data.copyWith(transcriptTimings: {}),
      );
      final before = bench.audio;
      await play(generate: true);
      expect(bench.requests, 1);
      expect(bench.writes, 1);
      expect(bench.audio.entryText, before.entryText);
      expect(bench.audio.data.transcripts, before.data.transcripts);
      expect(
        bench
            .audio
            .data
            .transcriptTimings[bench.evidence.fingerprint]!
            .sourceFingerprint,
        bench.evidence.fingerprint,
      );
      expect(container.read(provider).status, QueryAudioStatus.playing);
    },
  );

  test(
    'missing timing never uploads automatically and unsupported profiles stay local',
    () async {
      bench.audio = bench.audio.copyWith(
        data: bench.audio.data.copyWith(transcriptTimings: {}),
      );
      await play();
      expect(container.read(provider).status, QueryAudioStatus.stale);
      bench.profile = null;
      await play(generate: true);
      expect(container.read(provider).status, QueryAudioStatus.unavailable);
      expect(bench.requests, 0);
      expect(bench.playerCreations, 0);
    },
  );

  test('changed audio requires another explicit preparation', () async {
    bench.bytes = Uint8List.fromList([4, 5, 6]);
    await play();
    expect(container.read(provider).status, QueryAudioStatus.stale);
    expect(bench.requests, 0);
    await play(generate: true);
    expect(bench.requests, 1);
    expect(container.read(provider).status, QueryAudioStatus.playing);
  });

  test(
    'oversized preparation is rejected before reading or uploading bytes',
    () async {
      bench.audio = bench.audio.copyWith(
        data: bench.audio.data.copyWith(transcriptTimings: {}),
      );
      when(bench.file.lengthSync).thenReturn(500000000);
      await play(generate: true);
      expect(container.read(provider).status, QueryAudioStatus.tooLarge);
      expect(bench.requests, 0);
      verifyNever(bench.file.openRead);
      verifyNever(bench.file.readAsBytes);
    },
  );

  test(
    'missing recordings and unmatched quotes produce specific recoverable states',
    () async {
      when(bench.file.existsSync).thenReturn(false);
      await play();
      expect(container.read(provider).status, QueryAudioStatus.missingFile);
      when(bench.file.existsSync).thenReturn(true);
      final timing =
          bench.audio.data.transcriptTimings[bench.evidence.fingerprint]!;
      bench.audio = bench.audio.copyWith(
        data: bench.audio.data.copyWith(
          transcriptTimings: {
            timing.sourceFingerprint: timing.copyWith(
              segments: [
                timing.segments.single.copyWith(
                  text: 'A different discussion.',
                ),
              ],
            ),
          },
        ),
      );
      await play();
      expect(container.read(provider).status, QueryAudioStatus.unmatched);
      expect(bench.playerCreations, 0);
    },
  );

  test(
    'historical text can play its existing timing but cannot be retranscribed as current text',
    () async {
      final original = bench.audio;
      bench.audio = original.copyWith(
        entryText: const EntryText(plainText: 'Edited note.'),
      );
      await play();
      expect(container.read(provider).status, QueryAudioStatus.playing);
      bench.audio = bench.audio.copyWith(
        data: bench.audio.data.copyWith(transcriptTimings: {}),
      );
      await play(generate: true);
      expect(container.read(provider).status, QueryAudioStatus.unmatched);
      expect(bench.requests, 0);
    },
  );

  for (final hidden in [
    'private source',
    'private category',
    'private chat',
    'private other source',
    'deleted source',
    'missing source',
    'missing home',
    'deleted chat',
    'different scope',
  ]) {
    test('$hidden blocks audio before file or provider access', () async {
      switch (hidden) {
        case 'private source':
          bench.audio = bench.audio.copyWith(
            meta: bench.audio.meta.copyWith(private: true),
          );
        case 'private category':
          bench.categories[0] = bench.categories[0].copyWith(private: true);
        case 'private chat':
          bench.addEvent(
            'private',
            const QueryChatEventData.renamed(
              title: 'Private title',
              private: true,
            ),
          );
        case 'private other source':
          bench.add('other', category: categoryMindfulness.id, private: true);
          bench.addEvent(
            'other-answer',
            QueryChatEventData.answer(
              questionId: 'other-question',
              text: 'hidden',
              coverage: const QueryCoverage(),
              dependencies: [bench.evidence.source.copyWith(id: 'other')],
            ),
          );
        case 'deleted source':
          bench.audio = bench.audio.copyWith(
            meta: bench.audio.meta.copyWith(deletedAt: DateTime(2026, 7, 17)),
          );
        case 'missing source':
          bench.entries.remove('meeting');
        case 'missing home':
          bench.entries.remove('task');
        case 'deleted chat':
          bench.addEvent(
            'deleted',
            const QueryChatEventData.deleted(forget: false),
          );
        case 'different scope':
          bench.events[0] = bench.events[0].copyWith(
            data: const QueryChatEventData.created(
              scope: QueryScope(kind: QueryScopeKind.task, id: 'other'),
              title: 'Other',
            ),
          );
      }
      await play(generate: true);
      expect(container.read(provider).status, QueryAudioStatus.idle);
      expect(bench.requests, 0);
      expect(bench.playerCreations, 0);
      verifyNever(bench.file.openRead);
    });
  }

  test(
    'a caller cannot play evidence that is absent from the saved answer',
    () async {
      await controller.playEvidence(
        actionId: 'forged',
        evidence: bench.evidence.copyWith(summary: 'not saved'),
      );
      expect(bench.playerCreations, 0);
      expect(container.read(provider).status, QueryAudioStatus.idle);
    },
  );

  test('privacy loss during native open prevents the late play call', () async {
    final pending = Completer<void>();
    final started = Completer<void>();
    when(() => bench.player.open(any(), play: any(named: 'play'))).thenAnswer((
      _,
    ) {
      started.complete();
      return pending.future;
    });
    final playing = play();
    await started.future;
    bench.audio = bench.audio.copyWith(
      meta: bench.audio.meta.copyWith(private: true),
    );
    bench.history.add(bench.snapshot());
    await container.pump();
    pending.complete();
    await playing;
    verifyNever(bench.player.play);
    verify(bench.player.dispose).called(1);
    expect(container.read(provider).status, QueryAudioStatus.idle);
  });

  for (final stopAt in ['privacy', 'lockdown', 'navigation']) {
    test(
      '$stopAt cancels pending timing without a write or playback',
      () async {
        final pending = Completer<void>();
        final started = Completer<void>();
        bench.audio = bench.audio.copyWith(
          data: bench.audio.data.copyWith(transcriptTimings: {}),
        );
        bench.beforeResponse = () {
          started.complete();
          return pending.future;
        };
        final playing = play(generate: true);
        await started.future;
        switch (stopAt) {
          case 'privacy':
            bench.audio = bench.audio.copyWith(
              meta: bench.audio.meta.copyWith(private: true),
            );
            bench.history.add(bench.snapshot());
          case 'lockdown':
            container
                .read(lockdownControllerProvider.notifier)
                .lockToCategory('other');
          case 'navigation':
            subscription.close();
        }
        await container.pump();
        pending.complete();
        await playing;
        expect(bench.writes, 0);
        expect(bench.playerCreations, 0);
      },
    );
  }

  test(
    'source edits while timing is generated cannot be overwritten',
    () async {
      bench.audio = bench.audio.copyWith(
        data: bench.audio.data.copyWith(transcriptTimings: {}),
      );
      bench.beforeResponse = () async {
        bench.audio = bench.audio.copyWith(
          entryText: const EntryText(plainText: 'A new decision.'),
        );
      };
      await play(generate: true);
      expect(bench.audio.entryText!.plainText, 'A new decision.');
      expect(bench.writes, 0);
      expect(bench.playerCreations, 0);
    },
  );

  test('a refused timing write never proceeds to playback', () async {
    bench.audio = bench.audio.copyWith(
      data: bench.audio.data.copyWith(transcriptTimings: {}),
    );
    when(
      () => bench.persistence.updateDbEntity(any()),
    ).thenAnswer((_) async => false);
    await play(generate: true);
    expect(bench.requests, 1);
    expect(bench.playerCreations, 0);
  });

  test(
    'native playback failure releases the player and can be retried',
    () async {
      final disposing = Completer<void>();
      final released = Completer<void>();
      when(bench.player.dispose).thenAnswer((_) {
        disposing.complete();
        return released.future;
      });
      when(bench.player.play)
          .thenAnswer((_) async => throw StateError('native failure'));
      var finished = false;
      final playback = play().whenComplete(() => finished = true);
      await disposing.future;
      await pumpEventQueue();
      expect(finished, isFalse);
      released.complete();
      await playback;
      when(bench.player.dispose).thenAnswer((_) async {});
      expect(container.read(provider).status, QueryAudioStatus.failed);
      verify(bench.player.dispose).called(1);
      when(bench.player.play).thenAnswer((_) async {});
      await play();
      expect(container.read(provider).status, QueryAudioStatus.playing);
    },
  );

  test(
    'read aloud uses the saved answer and the local speech engine',
    () async {
      await controller.speakAnswer(
        fallbackLanguageCode: 'en',
        answerId: 'answer',
      );
      expect(bench.engine.calls.single.text, 'Keep the feeder latch.');
      expect(bench.speechPlayer.playCount, 1);
      expect(bench.requests, 0);
      expect(container.read(provider).status, QueryAudioStatus.playing);
      bench.speechPlayer.complete();
      await container.pump();
      expect(container.read(provider).status, QueryAudioStatus.idle);
    },
  );

  test('reading an answer aloud pauses a recording that is playing', () async {
    when(bench.player.pause).thenAnswer((_) async {});
    when(
      () => bench.playerStream.position,
    ).thenAnswer((_) => const Stream<Duration>.empty());
    when(
      () => bench.playerStream.buffer,
    ).thenAnswer((_) => const Stream<Duration>.empty());
    container
        .read(audioPlayerControllerProvider.notifier)
        .stateForTest = container
        .read(audioPlayerControllerProvider)
        .copyWith(status: AudioPlayerStatus.playing);

    await controller.speakAnswer(
      fallbackLanguageCode: 'en',
      answerId: 'answer',
    );

    verify(bench.player.pause).called(1);
    expect(
      container.read(audioPlayerControllerProvider).status,
      AudioPlayerStatus.paused,
    );
    expect(bench.engine.calls.single.text, 'Keep the feeder latch.');
    expect(bench.speechPlayer.playCount, 1);
  });

  test('playing another recording stops the query excerpt', () async {
    final released = Completer<void>();
    when(bench.player.dispose).thenAnswer((_) => released.future);
    await play();
    container
        .read(audioPlayerControllerProvider.notifier)
        .stateForTest = container
        .read(audioPlayerControllerProvider)
        .copyWith(
          status: AudioPlayerStatus.playing,
        );
    await container.pump();
    expect(container.read(provider).status, QueryAudioStatus.idle);
    verify(bench.player.dispose).called(1);
    var stopped = false;
    final stop = controller.stop().whenComplete(() => stopped = true);
    await pumpEventQueue();
    expect(stopped, isFalse);
    released.complete();
    await stop;
    expect(stopped, isTrue);
  });

  test('another surface reading aloud stops the query excerpt', () async {
    await play();
    await container
        .read(ttsPlaybackControllerProvider.notifier)
        .speak(
          sourceId: 'task-summary',
          text: 'Another summary',
        );
    expect(container.read(provider).status, QueryAudioStatus.idle);
    verify(bench.player.dispose).called(1);
    expect(bench.engine.calls.single.text, 'Another summary');
    expect(bench.speechPlayer.playCount, 1);
  });

  test('disabling local speech stops an answer already playing', () async {
    await controller.speakAnswer(
      fallbackLanguageCode: 'en',
      answerId: 'answer',
    );
    final stoppedBefore = bench.speechPlayer.stopCount;
    bench.ttsEnabled.add(false);
    await container.pump();
    expect(container.read(provider).status, QueryAudioStatus.idle);
    expect(bench.speechPlayer.stopCount, stoppedBefore + 1);
  });

  for (final change in ['deleted source', 'failed refresh']) {
    test('$change stops an excerpt already playing', () async {
      await play();
      if (change == 'deleted source') {
        bench.entries.remove('meeting');
        bench.history.add(bench.snapshot());
      } else {
        bench.history.addError(StateError('Source visibility unavailable'));
      }
      await container.pump();
      expect(container.read(provider).status, QueryAudioStatus.idle);
      verify(bench.player.dispose).called(1);
    });
  }

  test(
    'neither audio action can begin while voice input is recording',
    () async {
      final recording = ProviderContainer(
        overrides: withServiceOverrides([
          ...bench.overrides,
          chatRecorderControllerProvider.overrideWith(
            RecordingTestController.new,
          ),
        ]),
      );
      addTearDown(recording.dispose);
      final listener = recording.listen(provider, (_, _) {});
      addTearDown(listener.close);
      await recording.read(configFlagProvider(enableAiSummaryTtsFlag).future);
      final actions = recording.read(provider.notifier);
      await actions.playEvidence(
        actionId: 'clip',
        evidence: bench.evidence,
        generate: true,
      );
      await actions.speakAnswer(fallbackLanguageCode: 'en', answerId: 'answer');
      expect(recording.read(provider).status, QueryAudioStatus.idle);
      expect(bench.requests, 0);
      expect(bench.engine.calls, isEmpty);
      verifyNever(bench.file.openRead);
    },
  );

  test('starting voice input discards automatic preparation', () async {
    final file = MockIoFile();
    when(file.existsSync).thenReturn(true);
    when(file.delete).thenAnswer((_) async => file);
    bench.engine = FakeTtsEngine(output: file);
    final recorder = TranscriptEmittingController();
    final recording = ProviderContainer(
      overrides: withServiceOverrides([
        ...bench.overrides,
        chatRecorderControllerProvider.overrideWith(() => recorder),
      ]),
    );
    addTearDown(recording.dispose);
    final listener = recording.listen(provider, (_, _) {});
    addTearDown(listener.close);
    await recording
        .read(ttsSettingsControllerProvider.notifier)
        .setAutoPrepareChatAudio(enabled: true);
    await pumpEventQueue();
    expect(bench.engine.calls, hasLength(1));
    recorder.emitRecording();
    await recording.pump();
    verify(file.delete).called(1);
    expect(bench.speechPlayer.playCount, 0);
  });

  test(
    'an unexpected failure loading the chat while reading aloud reports a '
    'failed read-aloud',
    () async {
      when(
        () => bench.store.load(any()),
      ).thenAnswer((_) async => throw StateError('store offline'));
      await controller.speakAnswer(
        fallbackLanguageCode: 'en',
        answerId: 'answer',
      );
      expect(container.read(provider).status, QueryAudioStatus.failed);
      expect(container.read(provider).actionId, 'answer');
      expect(bench.engine.calls, isEmpty);
      expect(bench.speechPlayer.playCount, 0);
    },
  );

  test(
    'a listener returning before disposal re-attaches and resumes '
    'automatic preparation',
    () async {
      final saving = enablePreparation();
      // Losing the last listener detaches and discards queued preparation.
      subscription.close();
      subscription = container.listen(provider, (_, _) {});
      await saving;
      await pumpEventQueue();
      expect(bench.engine.calls, hasLength(1));
      expect(bench.engine.calls.single.text, 'Keep the feeder latch.');
    },
  );

  test('synthesis failure becomes a recoverable query audio error', () async {
    bench.engine = FakeTtsEngine(throwOnSynthesize: true);
    await controller.speakAnswer(
      fallbackLanguageCode: 'en',
      answerId: 'answer',
    );
    expect(container.read(provider).status, QueryAudioStatus.failed);
    expect(bench.speechPlayer.playCount, 0);
  });

  test('starting voice input stops an excerpt already playing', () async {
    final recorder = TranscriptEmittingController();
    final recording = ProviderContainer(
      overrides: withServiceOverrides([
        ...bench.overrides,
        chatRecorderControllerProvider.overrideWith(() => recorder),
      ]),
    );
    addTearDown(recording.dispose);
    final listener = recording.listen(provider, (_, _) {});
    addTearDown(listener.close);
    final actions = recording.read(provider.notifier);
    await actions.playEvidence(actionId: 'clip', evidence: bench.evidence);
    expect(recording.read(provider).status, QueryAudioStatus.playing);
    recorder.emitRecording();
    await recording.pump();
    expect(recording.read(provider).status, QueryAudioStatus.idle);
    verify(bench.player.dispose).called(1);
  });

  test(
    'category chat audio validates the category home and plays its saved evidence',
    () async {
      final scope = QueryScope(
        kind: QueryScopeKind.category,
        id: categoryMindfulness.id,
      );
      final home = (agentId: 'agent', scope: scope);
      final audioKey = (home: home, chatId: 'chat');
      bench.events[0] = bench.events[0].copyWith(
        data: QueryChatEventData.created(
          scope: scope,
          title: 'Category discussion',
        ),
      );
      final category = ProviderContainer(
        overrides: withServiceOverrides([
          ...bench.overrides,
          queryChatDataProvider(
            home,
          ).overrideWith((ref) => Stream.value(bench.snapshot())),
        ]),
      );
      addTearDown(category.dispose);
      final audio = queryAudioControllerProvider(audioKey);
      final listener = category.listen(audio, (_, _) {});
      addTearDown(listener.close);
      final actions = category.read(audio.notifier);
      await actions.playEvidence(actionId: 'clip', evidence: bench.evidence);
      expect(category.read(audio).status, QueryAudioStatus.playing);
      verify(bench.player.play).called(1);
      expect(bench.requests, 0);
      await actions.stop();
    },
  );

  test(
    'a disabled speech flag or unknown answer cannot trigger synthesis',
    () async {
      await controller.speakAnswer(
        fallbackLanguageCode: 'en',
        answerId: 'question',
      );
      bench.ttsEnabled.add(false);
      await container.pump();
      await controller.speakAnswer(
        fallbackLanguageCode: 'en',
        answerId: 'answer',
      );
      expect(bench.engine.calls, isEmpty);
      expect(bench.speechPlayer.playCount, 0);
    },
  );

  test(
    'hiding private entries while speech is synthesized discards the late WAV',
    () async {
      final pending = Completer<File>();
      final started = Completer<void>();
      bench
        ..engine = FakeTtsEngine(
          pendingSynthesis: pending.future,
          onSynthesize: started.complete,
        )
        ..showPrivate = true;
      bench.privacy.add(true);
      await container.pump();
      final speaking = controller.speakAnswer(
        fallbackLanguageCode: 'en',
        answerId: 'answer',
      );
      await started.future;
      bench.showPrivate = false;
      bench.privacy.add(false);
      await container.pump();
      pending.complete(File('/tmp/nonexistent-private-query.wav'));
      await speaking;
      expect(bench.speechPlayer.playCount, 0);
      expect(container.read(provider).status, QueryAudioStatus.idle);
    },
  );
}
