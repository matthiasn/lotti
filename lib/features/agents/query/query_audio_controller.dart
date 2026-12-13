import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/audio_player_state.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/query/query_answer_builder.dart';
import 'package:lotti/features/agents/query/query_audio_excerpt.dart';
import 'package:lotti/features/agents/query/query_audio_timing_service.dart';
import 'package:lotti/features/agents/query/query_audio_timing_writer.dart';
import 'package:lotti/features/agents/query/query_chat_projection.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/query/query_journal_crawler.dart';
import 'package:lotti/features/agents/query/query_source_access.dart';
import 'package:lotti/features/agents/query/query_text_inference.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_controller.dart';
import 'package:lotti/features/lockdown/state/lockdown_controller.dart';
import 'package:lotti/features/tts/cloud/tts_cloud_route.dart';
import 'package:lotti/features/tts/model/tts_playback_state.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/features/tts/state/tts_settings_controller.dart';
import 'package:lotti/providers/audio_player_controller.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/audio_utils.dart';
import 'package:lotti/utils/consts.dart';
import 'package:media_kit/media_kit.dart';

typedef QueryAudioChatKey = ({QueryChatKey home, String chatId});

enum QueryAudioStatus {
  idle,
  preparing,
  playing,
  unmatched,
  unavailable,
  stale,
  missingFile,
  tooLarge,
  failed,
}

class _StaleAudioTiming implements Exception {
  const new();
}

class QueryAudioState {
  const new({
    this.actionId,
    this.status = QueryAudioStatus.idle,
    this.excerpt,
  });
  final String? actionId;
  final QueryAudioStatus status;
  final QueryAudioExcerpt? excerpt;
  bool get busy =>
      status == QueryAudioStatus.preparing ||
      status == QueryAudioStatus.playing;
}

final queryAudioFileProvider = Provider<Future<File> Function(JournalAudio)>(
  (ref) =>
      (entry) async => File(await AudioUtils.getFullAudioPath(entry)),
);

/// The selected chat owns playback. Losing the last UI listener cancels even
/// before auto-disposal, so a delayed native or HTTP result cannot start sound
/// after navigation. Visibility settings also cancel synchronously.
final NotifierProviderFamily<
  QueryAudioController,
  QueryAudioState,
  QueryAudioChatKey
>
queryAudioControllerProvider = NotifierProvider.autoDispose
    .family<QueryAudioController, QueryAudioState, QueryAudioChatKey>(
      QueryAudioController.new,
    );

class QueryAudioController extends Notifier<QueryAudioState> {
  new(this.key);
  final QueryAudioChatKey key;
  QueryCancellation? _run;
  QueryEvidence? _activeEvidence;
  Player? _player;
  StreamSubscription<bool>? _completed;
  TtsPlaybackController? _tts;
  String? _ttsSourceId;
  int _intent = 0;
  bool _attached = true;
  bool _preparationDeferred = false;
  QueryCancellation? _preparationRun;
  ({String sourceId, String text, String voice, String model})? _preparationKey;

  /// The answer this chat last read aloud. The voice keeps a clip that
  /// played to its end for a replay; the chat owns that clip's privacy, so
  /// its stop and detach discard it ([_discardSpoken]).
  String? _spokenSourceId;
  late DomainLogger _logger;

  @override
  QueryAudioState build() {
    _logger = ref.watch(domainLoggerProvider);
    _tts = ref.read(ttsPlaybackControllerProvider.notifier);
    ref
      ..listen(configFlagProvider('private'), (previous, next) {
        if (previous?.value == true && next.value != true) _interrupt();
      })
      ..listen(lockdownControllerProvider, (_, _) => _interrupt())
      ..listen(chatRecorderControllerProvider.select((s) => s.status), (
        _,
        status,
      ) {
        if (status == ChatRecorderStatus.recording) {
          _interrupt();
        } else {
          _schedulePreparation();
        }
      })
      ..listen(configFlagProvider(enableAiSummaryTtsFlag), (_, next) {
        if (next.value != true) {
          _discardPreparation();
          if (_ttsSourceId != null) _interrupt();
        } else {
          _schedulePreparation();
        }
      })
      ..listen(ttsSettingsControllerProvider, (previous, next) {
        if (!next.autoPrepareChatAudio ||
            previous?.voiceId != next.voiceId ||
            previous?.modelId != next.modelId) {
          _discardPreparation();
        }
        _schedulePreparation();
      })
      ..listen(queryChatDataProvider(key.home), (_, next) {
        final data = next.value;
        if (next.hasError || data == null || !_visible(data)) {
          _interrupt();
        } else {
          _schedulePreparation();
        }
      })
      ..listen(audioPlayerControllerProvider.select((s) => s.status), (
        _,
        status,
      ) {
        if (status == AudioPlayerStatus.playing) _interrupt();
      })
      ..listen(ttsPlaybackControllerProvider, (previous, next) {
        if (_preparationDeferred && previous?.isBusy == true && !next.isBusy) {
          _schedulePreparation();
        }
        if (_ttsSourceId == null && _player != null && next.isBusy) {
          _interrupt();
        }
        if (_ttsSourceId == null || !ref.mounted) return;
        if (next.sourceId == _ttsSourceId) {
          state = QueryAudioState(
            actionId: state.actionId,
            status: next.status == TtsPlaybackStatus.error
                ? QueryAudioStatus.failed
                : next.status == TtsPlaybackStatus.playing
                ? QueryAudioStatus.playing
                : QueryAudioStatus.preparing,
          );
        } else if (!next.isBusy && state.busy) {
          state = const QueryAudioState();
        }
      })
      ..onResume(() {
        _attached = true;
        _schedulePreparation();
      })
      ..onCancel(_detach)
      ..onDispose(_detach);
    _schedulePreparation();
    return const QueryAudioState();
  }

  String _answerSourceId(String answerId) =>
      'query:${key.home.agentId}:${key.chatId}:$answerId';

  void _schedulePreparation() {
    final intent = _intent;
    scheduleMicrotask(() {
      if (ref.mounted && _attached && intent == _intent) {
        _prepareLatestAnswer();
      }
    });
  }

  /// Only saved answers enter speech preparation. Streamed drafts and tool
  /// proposals never pass through this projection. Keep only the latest reply
  /// in the selected chat rather than synthesizing its entire history.
  void _prepareLatestAnswer() {
    final settings = ref.read(ttsSettingsControllerProvider);
    final data = ref.read(queryChatDataProvider(key.home));
    if (!settings.autoPrepareChatAudio ||
        ref.read(configFlagProvider(enableAiSummaryTtsFlag)).value != true ||
        ref.read(chatRecorderControllerProvider).status ==
            ChatRecorderStatus.recording ||
        data.hasError ||
        data.value == null ||
        !_visible(data.value!)) {
      _discardPreparation();
      return;
    }
    final chat = data.value!.projection.chats
        .where((c) => c.id == key.chatId)
        .firstOrNull;
    final row = chat?.events.reversed
        .where((e) => e.data is QueryChatAnswer)
        .firstOrNull;
    if (row == null) {
      _discardPreparation();
      return;
    }
    final answer = row.data as QueryChatAnswer;
    final preparationKey = (
      sourceId: _answerSourceId(row.id),
      text: answer.text,
      voice: settings.voiceId,
      model: settings.modelId,
    );
    if (_preparationKey == preparationKey) return;
    if (state.busy || ref.read(ttsPlaybackControllerProvider).isBusy) {
      _preparationDeferred = true;
      return;
    }
    _discardPreparation();
    _preparationKey = preparationKey;
    final run = _preparationRun = QueryCancellation();
    unawaited(
      _tts!.prepare(
        sourceId: preparationKey.sourceId,
        text: answer.text,
        canPrepare: () async {
          try {
            if (!ref.mounted ||
                !_attached ||
                !ref.read(ttsSettingsControllerProvider).autoPrepareChatAudio ||
                ref.read(configFlagProvider(enableAiSummaryTtsFlag)).value !=
                    true) {
              return false;
            }
            // A cloud voice is only ever called on an explicit play, so a
            // chat whose profile names one prepares nothing on the device.
            if (TtsCloudRoute.namesCloudVoice(
              await ref.read(queryProfileProvider(key.home).future),
            )) {
              return false;
            }
            final current = await _authorize(run);
            return current.chat.events.any(
              (e) =>
                  e.id == row.id &&
                  e.data is QueryChatAnswer &&
                  (e.data as QueryChatAnswer).text == answer.text,
            );
          } on Object {
            return false;
          }
        },
      ),
    );
  }

  void _discardPreparation() {
    _preparationDeferred = false;
    _preparationRun?.cancel();
    _preparationRun = null;
    final source = _preparationKey?.sourceId;
    _preparationKey = null;
    if (source != null) _tts?.discardPrepared(sourceId: source);
  }

  bool _visible(QueryChatData data) {
    final chat = data.projection.chats
        .where((c) => c.id == key.chatId)
        .firstOrNull;
    if (chat == null || chat.scope != key.home.scope) return false;
    final access = _live(data.access);
    final evidence = _activeEvidence;
    if (evidence != null) {
      final source = access.entries[evidence.source.id];
      if (source is! JournalAudio ||
          !access.allowsEntry(source) ||
          !chat.events.any(
            (e) =>
                e.data is QueryChatAnswer &&
                (e.data as QueryChatAnswer).evidence.contains(evidence),
          )) {
        return false;
      }
    }
    return access.allowsScope(key.home.scope) &&
        (!chat.private || access.showPrivate) &&
        chat.events.every((e) => access.allowsEvent(e.data));
  }

  QueryAccessSnapshot _live(QueryAccessSnapshot snapshot) =>
      QueryAccessSnapshot(
        showPrivate: ref.read(configFlagProvider('private')).value == true,
        categories: snapshot.categories,
        entries: snapshot.entries,
        lockdown: ref.read(lockdownControllerProvider),
      );

  Future<({QueryChatHistory chat, QueryAccessSnapshot access})> _authorize(
    QueryCancellation run,
  ) async {
    run.check();
    if (ref.read(chatRecorderControllerProvider).status ==
        ChatRecorderStatus.recording) {
      throw const QueryCancelled();
    }
    final store = ref.read(queryChatStoreProvider);
    final projection = await store.load(key.home.agentId);
    run.check();
    final chat = projection.chats.where((c) => c.id == key.chatId).firstOrNull;
    if (chat == null) throw const QueryCancelled();
    final snapshot = await ref.read(querySourceAccessProvider).load({
      key.home.scope.id,
      for (final event in chat.events)
        ...queryEventDependencies(event.data).map((s) => s.id),
    });
    run.check();
    final data = QueryChatData(projection: projection, access: snapshot);
    if (!_visible(data)) throw const QueryCancelled();
    return (chat: chat, access: _live(snapshot));
  }

  Future<JournalAudio> _audio(
    QueryEvidence evidence,
    QueryCancellation run,
  ) async {
    final current = await _authorize(run);
    final belongs = current.chat.events.any(
      (e) =>
          e.data is QueryChatAnswer &&
          (e.data as QueryChatAnswer).evidence.contains(evidence),
    );
    final entry = current.access.entries[evidence.source.id];
    if (!belongs ||
        entry is! JournalAudio ||
        !current.access.allowsEntry(entry)) {
      throw const QueryCancelled();
    }
    return entry;
  }

  Future<void> playEvidence({
    required String actionId,
    required QueryEvidence evidence,
    bool generate = false,
  }) async {
    final run = await _start(actionId);
    if (run == null) return;
    _activeEvidence = evidence;
    try {
      var audio = await _audio(evidence, run);
      final file = await ref.read(queryAudioFileProvider)(audio);
      run.check();
      if (!file.existsSync()) {
        throw const FileSystemException('Recording unavailable');
      }
      if (generate &&
          file.lengthSync() > QueryAudioTimingService.maxUploadBytes) {
        await _error(run, actionId, QueryAudioStatus.tooLarge);
        return;
      }
      final hash = (await sha256.bind(file.openRead()).first).toString();
      run.check();
      var timing = audio.data.transcriptTimings[evidence.fingerprint];
      if (timing == null ||
          timing.audioSha256 != hash ||
          timing.sourceFingerprint != evidence.fingerprint) {
        if (!generate) throw const _StaleAudioTiming();
        if (QuerySourceDocument.fromEntry(audio)?.fingerprint !=
                evidence.fingerprint ||
            audio.meta.categoryId != evidence.source.categoryId) {
          state = QueryAudioState(
            actionId: actionId,
            status: QueryAudioStatus.unmatched,
          );
          return;
        }
        final profile = await ref.read(queryProfileProvider(key.home).future);
        run.check();
        if (!QueryAudioTimingService.supports(profile)) {
          throw const QueryAudioTimingUnavailable();
        }
        final bytes = await file.readAsBytes();
        run.check();
        timing = await ref
            .read(queryAudioTimingServiceProvider)
            .generate(
              profile: profile!,
              audioBytes: bytes,
              evidence: evidence,
              cancellation: run,
              authorize: () async {
                await _audio(evidence, run);
              },
              agentId: key.home.agentId,
              chatId: key.chatId,
            );
        audio = await _audio(evidence, run);
        if (timing.audioSha256 != hash ||
            QuerySourceDocument.fromEntry(audio)?.fingerprint !=
                evidence.fingerprint) {
          throw const QueryCancelled();
        }
        if (!await ref
            .read(queryAudioTimingWriterProvider)
            .save(
              expected: audio,
              timing: timing,
              isCancelled: () => run.isCancelled,
            )) {
          throw const QueryCancelled();
        }
      }
      final latest = await _audio(evidence, run);
      final latestFile = await ref.read(queryAudioFileProvider)(latest);
      run.check();
      if (latestFile.path != file.path) throw const QueryCancelled();
      final latestHash = (await sha256.bind(latestFile.openRead()).first)
          .toString();
      run.check();
      if (latestHash != timing.audioSha256) throw const QueryCancelled();
      final excerpt = queryAudioExcerpt(
        evidence: evidence,
        timing: timing,
        duration: latest.data.duration,
      );
      if (excerpt == null) {
        state = QueryAudioState(
          actionId: actionId,
          status: QueryAudioStatus.unmatched,
        );
        return;
      }
      await _pauseRecording();
      await _tts!.stop();
      await _audio(evidence, run);
      run.check();
      final player = _player = ref.read(playerFactoryProvider)();
      _completed = player.stream.completed.listen((done) {
        if (done) _interrupt();
      });
      await player.open(
        Media(file.path, start: excerpt.start, end: excerpt.end),
        play: false,
      );
      await _audio(evidence, run);
      run.check();
      state = QueryAudioState(
        actionId: actionId,
        status: QueryAudioStatus.playing,
        excerpt: excerpt,
      );
      await player.play();
    } on QueryCancelled {
      if (identical(_run, run)) await stop();
    } on QueryAudioTimingUnavailable {
      await _error(run, actionId, QueryAudioStatus.unavailable);
    } on _StaleAudioTiming {
      await _error(run, actionId, QueryAudioStatus.stale);
    } on FileSystemException {
      await _error(run, actionId, QueryAudioStatus.missingFile);
    } on Object {
      await _error(run, actionId, QueryAudioStatus.failed);
    }
  }

  /// Reads the answer [answerId] aloud. [confirmModelDownload] is asked
  /// before the voice model downloads; see [TtsPlaybackController.speak].
  ///
  /// The chat's profile picks the voice: its read-aloud model in the scope
  /// task's language — [fallbackLanguageCode], the app's, outside a task —
  /// or the on-device voice when it names none.
  Future<void> speakAnswer({
    required String answerId,
    required String fallbackLanguageCode,
    TtsModelDownloadConsent? confirmModelDownload,
  }) async {
    final run = await _start(answerId);
    if (run == null) return;
    try {
      if (ref.read(configFlagProvider(enableAiSummaryTtsFlag)).value != true) {
        throw const QueryCancelled();
      }
      final current = await _authorize(run);
      final row = current.chat.events
          .where((e) => e.id == answerId)
          .firstOrNull;
      if (row?.data case final QueryChatAnswer answer) {
        await _pauseRecording();
        await _tts!.stop();
        final authorized = await _authorize(run);
        final home = authorized.access.entries[key.home.scope.id];
        final cloudRoute = TtsCloudRoute.fromProfile(
          await ref.read(queryProfileProvider(key.home).future),
          languageCode:
              (home is Task ? home.data.languageCode : null) ??
              fallbackLanguageCode,
        );
        run.check();
        final source = _answerSourceId(answerId);
        // Another answer's kept clip goes now: the voice may refuse this
        // one before it would replace that clip itself, and from here on
        // this chat's stop and detach name the new answer.
        if (_spokenSourceId != source) _discardSpoken();
        _ttsSourceId = _spokenSourceId = source;
        await _tts!.speak(
          sourceId: _ttsSourceId!,
          text: answer.text,
          cloudRoute: cloudRoute,
          confirmModelDownload: confirmModelDownload,
          canPlay: () async {
            try {
              await _authorize(run);
              return true;
            } on Object {
              return false;
            }
          },
        );
      } else {
        throw const QueryCancelled();
      }
    } on QueryCancelled {
      if (identical(_run, run)) await stop();
    } on Object {
      await _error(run, answerId, QueryAudioStatus.failed);
    }
  }

  Future<void> _error(
    QueryCancellation run,
    String id,
    QueryAudioStatus status,
  ) async {
    if (!ref.mounted || run.isCancelled || !identical(_run, run)) return;
    run.cancel();
    _beginRelease();
    state = QueryAudioState(actionId: id, status: status);
    await _releasing;
  }

  /// Includes cleanup already started by a synchronous listener.
  Future<void> stop() async {
    _interrupt();
    await _releasing;
  }

  void _interrupt() {
    _intent++;
    _discardPreparation();
    _discardSpoken();
    _cancelCurrent();
  }

  /// Drops the clip the voice kept of this chat's last answer for a replay:
  /// a stop, lost access, lockdown or leaving the chat must not leave a
  /// private answer's audio behind. Playing an answer again goes through
  /// [_cancelCurrent], not here, so a replay still finds it.
  void _discardSpoken() {
    final source = _spokenSourceId;
    _spokenSourceId = null;
    if (source != null) _tts?.discardPrepared(sourceId: source);
  }

  Future<QueryCancellation?> _start(String actionId) async {
    final intent = ++_intent;
    _cancelCurrent();
    await _releasing;
    if (!ref.mounted || intent != _intent) return null;
    final run = _run = QueryCancellation();
    state = QueryAudioState(
      actionId: actionId,
      status: QueryAudioStatus.preparing,
    );
    return run;
  }

  void _cancelCurrent() {
    _run?.cancel();
    _run = null;
    _activeEvidence = null;
    if (ref.mounted) state = const QueryAudioState();
    _beginRelease();
  }

  /// Riverpod forbids provider state writes inside lifecycle callbacks. Abort
  /// owned work immediately, then stop shared speech and reset surviving state
  /// outside that callback. A resumed/new request supersedes the reset.
  void _detach() {
    _attached = false;
    _discardPreparation();
    _discardSpoken();
    final intent = ++_intent;
    _run?.cancel();
    _run = null;
    _activeEvidence = null;
    _beginRelease(deferSpeech: true);
    scheduleMicrotask(() {
      if (ref.mounted && intent == _intent) state = const QueryAudioState();
    });
  }

  // Only _start can acquire playback, and it waits for the previous release.
  // Repeated interruptions must not replace a pending release with a no-op.
  Future<void>? _releasing;

  void _beginRelease({bool deferSpeech = false}) {
    if (_player == null && _ttsSourceId == null && _completed == null) return;
    _releasing = _release(deferSpeech: deferSpeech);
  }

  Future<void> _release({required bool deferSpeech}) async {
    final player = _player;
    _player = null;
    final ttsSource = _ttsSourceId;
    _ttsSourceId = null;
    try {
      final cancellation = _completed?.cancel();
      _completed = null;
      final speech = ttsSource == null
          ? null
          : deferSpeech
          ? Future<void>.microtask(() => _tts?.stop(sourceId: ttsSource))
          : _tts?.stop(sourceId: ttsSource);
      final disposal = player?.dispose();
      await Future.wait<void>([
        ?cancellation,
        ?speech,
        ?disposal,
      ]);
    } catch (error, stackTrace) {
      // Lifecycle callbacks cannot await cleanup; report native failures
      // without letting them escape or retaining ownership of old playback.
      _logger.error(
        LogDomain.speech,
        StateError('Audio excerpt cleanup failed (${error.runtimeType})'),
        subDomain: 'queryAudio.release',
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _pauseRecording() async {
    if (ref.read(audioPlayerControllerProvider).status ==
        AudioPlayerStatus.playing) {
      await ref.read(audioPlayerControllerProvider.notifier).pause();
    }
  }
}
