// ignore_for_file: specify_nonobvious_property_types

import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:file_selector/file_selector.dart' show XFile;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/audio_transcript_timing.dart';
import 'package:lotti/classes/spoken_take.dart';
import 'package:lotti/classes/transcript_correction.dart';
import 'package:lotti/features/agents/ui/chat/chat_amplitude_history.dart';
import 'package:lotti/features/agents/ui/chat/chat_recorder_state.dart';
import 'package:lotti/features/agents/ui/chat/chat_streamed_take.dart';
import 'package:lotti/features/agents/ui/chat/chat_take_keeper.dart';
import 'package:lotti/features/ai/repository/transcription_exception.dart';
import 'package:lotti/features/ai/services/audio_transcription_service.dart';
import 'package:lotti/features/ai/speech/live_transcriber.dart';
import 'package:lotti/features/ai/util/audio_converter_channel.dart';
import 'package:lotti/features/ai/util/inference_provider_resolver.dart';
import 'package:lotti/features/ai/util/lotti_ai_refusal.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/logic/audio_import.dart';
import 'package:lotti/logic/media/open_video.dart';
import 'package:lotti/logic/repositories/speech_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/platform.dart';
import 'package:lotti/utils/recording_levels.dart';
import 'package:meta/meta.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart' as record;

export 'package:lotti/features/agents/ui/chat/chat_recorder_state.dart';
export 'package:lotti/features/agents/ui/chat/chat_take_keeper.dart'
    show ChatFailedTakeKeeper;

/// Resolves an explicit transcription route immediately before submission.
/// A failing resolver never falls back to automatic model discovery.
typedef ChatTranscriptionTargetResolver =
    Future<ResolvedInferenceProvider> Function();

/// The category whose speech dictionary a take's transcription request
/// carries, resolved when the take stops; null for the terms that apply
/// everywhere.
typedef ChatDictionaryCategoryResolver = Future<String?> Function();

/// Proposes corrections for a finished transcript, which is handed back as
/// heard beside them: what the caller's profile names for the route that
/// heard the words, `heardBy`. One that fails proposes nothing — the
/// recorder never loses a transcript to it.
typedef ChatCorrectionProposer = Future<List<TranscriptCorrection>> Function(
  String transcript,
  ResolvedInferenceProvider heardBy,
);

/// Drives the shared AI voice-input recorder — record to a temp `.m4a` file,
/// then batch-transcribe — exposing a single [ChatRecorderState] to the UI.
///
/// Where the take's model can follow speech as it is spoken
/// ([liveTranscriberProvider]), the take is a [ChatStreamedTake] instead: a
/// temp `.wav` file, with the words so far in
/// [ChatRecorderState.partialTranscript] while recording. Those words are a
/// preview; the transcript comes from the finished file as for any other
/// take, and the file becomes an `.m4a` if it is kept.
///
/// **A take is never thrown away because its words could not be read.** The
/// temp file exists only to be transcribed, and is deleted once its words
/// have been handed back or the user cancelled, unless the caller of [start]
/// asked for it. When transcription fails it
/// is first saved to the journal as a recording
/// ([ChatRecorderState.keptInJournal]), where it can be played and
/// transcribed again; if even that fails the file is moved beside the temp
/// directory, or left in it — which is only ever removed when empty — and
/// stays on disk. The file is handed to that step before it is awaited, so
/// a teardown racing it cannot delete the take either.
///
/// Race model: every recording session captures a monotonically increasing
/// `_operationId` before its first startup await (see [start]). Async callbacks (amplitude
/// ticks, transcription deltas) only mutate state while their
/// captured id still equals `_operationId`. [cancel] bumps the id to orphan any
/// in-flight work, so a stale callback from an aborted session can never write
/// over the next one. Every state mutation also checks `ref.mounted` because
/// the provider is `autoDispose`.
///
/// Constructor parameters are injection seams for tests (recorder factory,
/// clock, temp-dir provider, transcription services); production reads the real
/// services from Riverpod in [build].
class ChatRecorderController extends Notifier<ChatRecorderState> {
  new({
    record.AudioRecorder Function()? recorderFactory,
    int Function()? nowMillisProvider,
    Future<Directory> Function()? tempDirectoryProvider,
    ChatRecorderConfig? config,
    AudioTranscriptionService? transcriptionService,
    ChatFailedTakeKeeper? keepFailedTake,
    this._encodeM4a = convertWavToM4a,
  }) : _keepFailedTakeOverride = keepFailedTake,
       _recorderFactory = recorderFactory ?? record.AudioRecorder.new,
       _nowMillisProvider =
           nowMillisProvider ?? (() => DateTime.now().millisecondsSinceEpoch),
       _tempDirectoryProvider =
           tempDirectoryProvider ?? (() async => getTemporaryDirectory()),
       _config = config ?? const ChatRecorderConfig(),
       _transcriptionServiceOverride = transcriptionService;

  final record.AudioRecorder Function() _recorderFactory;
  final int Function() _nowMillisProvider;
  final Future<Directory> Function() _tempDirectoryProvider;
  final ChatRecorderConfig _config;
  final AudioTranscriptionService? _transcriptionServiceOverride;
  late final AudioTranscriptionService _transcriptionService;
  final ChatFailedTakeKeeper? _keepFailedTakeOverride;
  final AudioPathConverter _encodeM4a;

  late DomainLogger _logger;
  late ChatTakeKeeper _keeper;

  @override
  ChatRecorderState build() {
    _logger = ref.watch(domainLoggerProvider);
    _keeper = ChatTakeKeeper(
      logger: _logger,
      encodeM4a: _encodeM4a,
      keep: _keepFailedTakeOverride ?? _keepInJournal,
    );
    _transcriptionService =
        _transcriptionServiceOverride ??
        ref.read(audioTranscriptionServiceProvider);

    // Riverpod dispose callbacks are synchronous, so start the idempotent
    // asynchronous cleanup and let callers that need determinism await
    // [dispose] explicitly.
    ref.onDispose(() => unawaited(dispose()));

    return const ChatRecorderState.initial();
  }

  record.AudioRecorder? _recorder;
  StreamSubscription<record.Amplitude>? _ampSub;
  Directory? _tempDir;
  String? _filePath;

  /// The running take when its words are followed live, and those words.
  ChatStreamedTake? _streamedTake;
  String? _liveWords;
  bool _isStarting = false;
  Future<void>? _startFuture;
  ChatTranscriptionTargetResolver? _resolveTranscriptionTarget;
  ChatCorrectionProposer? _proposeCorrections;
  ChatDictionaryCategoryResolver? _resolveDictionaryCategory;
  void Function(SpokenTake take)? _onTake;
  int _startedAtMillis = 0;
  int _operationId = 0; // Incremented for each new operation to prevent races
  Future<void>? _disposeFuture;
  Future<void>? _cleanupFuture;
  Future<void>? _cancelFuture;

  /// How long looking for a live model may hold up the microphone.
  static const _liveLookupTimeout = Duration(seconds: 1);
  static const int _cleanupTimeoutSeconds = 2;
  static const int _fileDeleteTimeoutSeconds = 2;

  /// Releases recorder resources and temporary files exactly once.
  Future<void> dispose() => _disposeFuture ??= _disposeResources();

  Future<void> _disposeResources() async {
    _operationId++;
    await _startFuture;
    if (_cleanupFuture case final cleanup?) {
      await cleanup;
      return;
    }
    final ampSub = _ampSub;
    final recorder = _recorder;
    final filePath = _filePath;
    final tempDir = _tempDir;
    final streamedTake = _streamedTake;
    _ampSub = null;
    _recorder = null;
    _filePath = null;
    _tempDir = null;
    _streamedTake = null;

    try {
      await ampSub?.cancel();
    } catch (_) {
      // Teardown: each step runs whether or not the previous one did.
    }
    try {
      await streamedTake?.close();
    } catch (_) {
      // Teardown: each step runs whether or not the previous one did.
    }
    try {
      await recorder?.dispose();
    } catch (_) {
      // Teardown: each step runs whether or not the previous one did.
    }
    try {
      if (filePath != null) {
        await File(filePath).delete();
      }
    } catch (_) {
      // Teardown: each step runs whether or not the previous one did.
    }
    await _deleteDirectoryQuietly(tempDir);
  }

  Future<void> _deleteDirectoryQuietly(Directory? directory) async {
    try {
      // Only when empty: a take that could not be kept elsewhere may
      // still be in it.
      await directory?.delete();
    } catch (_) {
      // Teardown: a leftover temp directory is cleared with the OS temp.
    }
  }

  /// What follows this take's speech as it is spoken, with the route it reads
  /// it by; null when its model cannot, or none is found in time. Never
  /// throws: a route that fails is reported when the take is transcribed.
  @visibleForTesting
  Future<({LiveTranscriber transcribe, ResolvedInferenceProvider route})?>
  findLiveTranscriber(ChatTranscriptionTargetResolver? resolveTarget) async {
    Future<({LiveTranscriber transcribe, ResolvedInferenceProvider route})?>
    find() async {
      // Nobody else waits for a route before the microphone opens.
      if (!await ref.read(canTranscribeLiveProvider)()) return null;
      if (!ref.mounted) return null;
      final route = resolveTarget == null
          ? await _transcriptionService.discoverTarget()
          : await resolveTarget();
      if (!ref.mounted) return null;
      final transcribe = await ref.read(liveTranscriberProvider)(
        route.provider.inferenceProviderType,
        route.model.providerModelId,
      );
      return transcribe == null ? null : (transcribe: transcribe, route: route);
    }

    try {
      return await find().timeout(_liveLookupTimeout, onTimeout: () => null);
    } catch (_) {
      return null;
    }
  }

  /// Begins a batch recording: checks mic permission, records to a temp `.m4a`
  /// file (or a followed `.wav`, see the class), and streams throttled
  /// amplitude into [ChatRecorderState.amplitudeHistory]. The take runs until it is stopped,
  /// as a recording on a task does. No-op unless idle; records an error message if a
  /// start is already in flight. On any failure the partial recording is
  /// cleaned up. An optional [resolveTranscriptionTarget] belongs to this
  /// recording and resolves the caller's current route when recording stops —
  /// a take followed live keeps the route it was followed by;
  /// an optional [proposeCorrections], used only with that route, then says
  /// where those words may be misheard — without it, or that route, sound and
  /// spelling alone do — and an optional
  /// [resolveDictionaryCategory] names the speech dictionary that route's
  /// request carries. With [onTake] the file of a take whose words were read
  /// is handed over with them instead of deleted.
  /// Startup retains local resources until all awaits pass the operation gate;
  /// cancellation/disposal wait for an abandoned startup to release them.
  Future<void> start({
    ChatTranscriptionTargetResolver? resolveTranscriptionTarget,
    ChatCorrectionProposer? proposeCorrections,
    ChatDictionaryCategoryResolver? resolveDictionaryCategory,
    void Function(SpokenTake take)? onTake,
  }) async {
    if (!ref.mounted ||
        _disposeFuture != null ||
        _cleanupFuture != null ||
        _cancelFuture != null) {
      return;
    }
    if (_isStarting) {
      state = state.copyWith(
        error: 'Another operation is in progress',
        errorKind: ChatRecorderErrorKind.busy,
      );
      return;
    }
    if (state.status != ChatRecorderStatus.idle) return;

    _isStarting = true;
    final started = Completer<void>();
    _startFuture = started.future;
    final currentOpId = ++_operationId;
    final recorder = _recorderFactory();
    Directory? tempDir;
    // This startup's own partial file, deleted by name if the startup is
    // abandoned: the directory is only removed when empty.
    String? abandonedPath;
    ChatStreamedTake? streamedTake;
    var nativeStartAttempted = false;
    var transferred = false;
    Object? startError;
    try {
      final hasPerm = await recorder.hasPermission();
      if (!ref.mounted || currentOpId != _operationId) return;
      if (!hasPerm) {
        state = state.copyWith(
          error: 'Microphone permission denied. Please enable it in Settings.',
          errorKind: ChatRecorderErrorKind.permissionDenied,
        );
        return;
      }

      // Use app-scoped temporary directory for better privacy
      final baseTemp = await _tempDirectoryProvider();
      if (!ref.mounted || currentOpId != _operationId) return;
      tempDir = await Directory(
        '${baseTemp.path}/lotti_chat_rec',
      ).create(recursive: true);
      if (!ref.mounted || currentOpId != _operationId) return;
      final live = await findLiveTranscriber(resolveTranscriptionTarget);
      if (!ref.mounted || currentOpId != _operationId) return;
      final fileStem = '${tempDir.path}/chat_${_nowMillisProvider()}';
      var filePath = '$fileStem.m4a';

      // Talking over the voice stops it: the microphone never records what
      // the app itself is saying.
      if (ref.read(ttsPlaybackControllerProvider).isBusy) {
        await ref.read(ttsPlaybackControllerProvider.notifier).stop();
        if (!ref.mounted || currentOpId != _operationId) return;
      }
      await OpenVideo.pause();
      if (!ref.mounted || currentOpId != _operationId) return;

      nativeStartAttempted = true;
      _liveWords = null;
      if (live != null) {
        abandonedPath = '$fileStem.wav';
        streamedTake = await _startStreamedTake(
          recorder,
          abandonedPath,
          live.transcribe,
          currentOpId,
        );
        if (!ref.mounted || currentOpId != _operationId) return;
      }
      if (streamedTake != null) {
        filePath = abandonedPath!;
      } else {
        abandonedPath = filePath;
        await recorder.start(
          record.RecordConfig(
            sampleRate: _config.sampleRate,
            // Not on iOS: see AudioRecorderRepository.startRecording.
            autoGain: !isIOS,
          ),
          path: filePath,
        );
        if (!ref.mounted || currentOpId != _operationId) return;
      }

      _recorder = recorder;
      _tempDir = tempDir;
      _filePath = filePath;
      _streamedTake = streamedTake;
      _resolveTranscriptionTarget = streamedTake == null
          ? resolveTranscriptionTarget
          : () async => live!.route;
      // These belong to the caller's own route, not to a discovered one.
      final ownRoute = resolveTranscriptionTarget != null;
      _proposeCorrections = ownRoute ? proposeCorrections : null;
      _resolveDictionaryCategory = ownRoute ? resolveDictionaryCategory : null;
      _onTake = onTake;
      transferred = true;

      final startedAt = _nowMillisProvider();
      _startedAtMillis = startedAt;

      // Set recording status immediately after successful start
      state = state.copyWith(
        status: ChatRecorderStatus.recording,
        elapsed: Duration.zero,
        amplitudeHistory: [], // Clear old history
        partialTranscript: _liveWords,
      );

      // Amplitude stream (throttled)
      _ampSub = recorder
          .onAmplitudeChanged(
            Duration(milliseconds: _config.amplitudeIntervalMs),
          )
          .listen((event) {
            // Check if this operation is still current and ref is still valid
            if (currentOpId != _operationId) return;
            if (!ref.mounted) return;

            final dBFS = event.current;
            final elapsedMillis = _nowMillisProvider() - startedAt;
            state = state.copyWith(
              status: ChatRecorderStatus.recording,
              elapsed: Duration(milliseconds: math.max(0, elapsedMillis)),
              amplitudeHistory: appendAmplitudeSample(
                state.amplitudeHistory,
                dBFS,
              ),
              partialTranscript: _liveWords,
            );
          });

      // Log start
      _logger.log(
        LogDomain.chat,
        'chat_recording_started',
        subDomain: 'start',
      );
    } catch (e) {
      startError = e;
      if (transferred && currentOpId == _operationId) {
        await _cleanupInternal();
      }
    } finally {
      if (!transferred) {
        if (nativeStartAttempted) {
          try {
            await recorder.stop();
          } catch (_) {
            // Teardown: each step runs whether or not the previous one did.
          }
        }
        try {
          await streamedTake?.close();
        } catch (_) {
          // Teardown: each step runs whether or not the previous one did.
        }
        try {
          await recorder.dispose();
        } catch (_) {
          // Teardown: each step runs whether or not the previous one did.
        }
        try {
          if (abandonedPath != null) await File(abandonedPath).delete();
        } catch (_) {
          // Teardown: the native start may never have created it.
        }
        await _deleteDirectoryQuietly(tempDir);
      }
      if (startError != null && ref.mounted && currentOpId == _operationId) {
        state = state.copyWith(
          status: ChatRecorderStatus.idle,
          error: 'Failed to start recording: $startError',
          errorKind: ChatRecorderErrorKind.startFailed,
        );
      }
      _isStarting = false;
      _startFuture = null;
      started.complete();
    }
  }

  /// Starts a take that is followed as it is spoken; null when this
  /// microphone cannot stream, so the take is recorded the usual way.
  Future<ChatStreamedTake?> _startStreamedTake(
    record.AudioRecorder recorder,
    String path,
    LiveTranscriber transcribe,
    int operationId,
  ) async {
    void report(Object error, StackTrace stackTrace) => _logger.error(
      LogDomain.chat,
      error,
      stackTrace: stackTrace,
      subDomain: 'streamedTake',
    );
    try {
      return await ChatStreamedTake.start(
        recorder: recorder,
        config: record.RecordConfig(
          encoder: record.AudioEncoder.pcm16bits,
          sampleRate: _config.sampleRate,
          numChannels: 1,
          autoGain: !isIOS,
        ),
        path: path,
        transcribe: transcribe,
        onWords: (words) {
          if (operationId != _operationId || !ref.mounted) return;
          _liveWords = words.isEmpty ? null : words;
          if (state.status != ChatRecorderStatus.recording) return;
          state = state.copyWith(partialTranscript: _liveWords);
        },
        onError: report,
        // Ends the take in the open: what was recorded is kept, and said so.
        onCutShort: () {
          if (operationId == _operationId) stopAndTranscribe().ignore();
        },
      );
    } catch (error, stackTrace) {
      report(error, stackTrace);
      try {
        await File(path).delete();
      } catch (_) {
        // The file may never have been made.
      }
      return null;
    }
  }

  /// Stops and transcribes this recording, keeping its recorder, path and
  /// route bound to the captured operation. Cleanup finishes before publishing
  /// idle; a cancelled operation never cleans up a later recording's resources.
  Future<void> stopAndTranscribe() async {
    if (!ref.mounted || state.status != ChatRecorderStatus.recording) return;
    final recorder = _recorder;
    if (recorder == null) return;
    final currentOpId = _operationId;
    final filePath = _filePath;
    final resolveTarget = _resolveTranscriptionTarget;
    final propose = _proposeCorrections;
    final resolveCategory = _resolveDictionaryCategory;
    final onTake = _onTake;
    final startedAtMillis = _startedAtMillis;
    final duration = Duration(
      milliseconds: math.max(0, _nowMillisProvider() - startedAtMillis),
    );
    final ampSub = _ampSub;
    final streamedTake = _streamedTake;
    ChatRecorderState? completed;

    state = state.copyWith(
      status: ChatRecorderStatus.processing,
      partialTranscript: _liveWords,
    );
    try {
      try {
        await ampSub?.cancel();
        if (!ref.mounted || currentOpId != _operationId) return;
        await recorder.stop();
      } catch (e, s) {
        _logger.error(
          LogDomain.chat,
          e,
          stackTrace: s,
          subDomain: 'stopAndTranscribe.stop',
        );
      }
      await streamedTake?.finish();
      if (!ref.mounted || currentOpId != _operationId) return;
      if (filePath == null) {
        completed = state.copyWith(
          status: ChatRecorderStatus.idle,
          error: 'No audio file available',
          errorKind: ChatRecorderErrorKind.noAudioFile,
        );
        return;
      }
      if (streamedTake != null) {
        await _keeper.shrinkLong(filePath);
        if (!ref.mounted || currentOpId != _operationId) {
          // The cleanup may have run before the smaller file took its place.
          await _keeper.discard(filePath);
          return;
        }
      }
      List<AudioTimedSegment>? segments;
      final (:transcript, :corrections, :heardBy) = await _transcribe(
        filePath,
        currentOpId,
        resolveTarget,
        propose,
        resolveCategory,
        onTake == null ? null : (heard) => segments = heard,
      );
      if (currentOpId == _operationId && ref.mounted) {
        completed = state.copyWith(
          status: ChatRecorderStatus.idle,
          transcript: transcript,
          corrections: corrections,
        );
        if (onTake != null && transcript.isNotEmpty) {
          if (_filePath == filePath) _filePath = null;
          final handedPath = await _keeper.handOver(
            filePath,
            wanted: () => currentOpId == _operationId && ref.mounted,
          );
          if (handedPath == null) return;
          onTake(
            SpokenTake(
              filePath: handedPath,
              transcript: transcript,
              startedAt: DateTime.fromMillisecondsSinceEpoch(startedAtMillis),
              duration: duration,
              segments: segments,
              heardBy: heardBy,
            ),
          );
        }
      }
    } catch (e, stackTrace) {
      if (currentOpId != _operationId || !ref.mounted) return;
      _logger.error(
        LogDomain.chat,
        e,
        stackTrace: stackTrace,
        subDomain: 'stopAndTranscribe.transcription',
        message: 'Voice transcription failed',
      );
      // The recording is the user's. From here the keep step owns the file:
      // dropping the path first means neither the cleanup below nor a
      // teardown racing this await can delete it.
      if (_filePath == filePath) _filePath = null;
      final kept = filePath != null && await _keeper.keepFailed(filePath);
      if (currentOpId != _operationId || !ref.mounted) return;
      completed = state.copyWith(
        status: ChatRecorderStatus.idle,
        error: switch (e) {
          TranscriptionException(:final message) => message,
          _ => e.toString(),
        },
        errorKind: switch (LottiAiRefusal.of(e)) {
          LottiAiRefusal.limitReached =>
            ChatRecorderErrorKind.accountLimitReached,
          LottiAiRefusal.signedOut => ChatRecorderErrorKind.accountSignedOut,
          null when e.toString().contains('No audio-capable models') =>
            ChatRecorderErrorKind.noAudioModel,
          null => ChatRecorderErrorKind.transcriptionFailed,
        },
        keptInJournal: kept,
      );
    } finally {
      if (currentOpId == _operationId) {
        await _cleanupInternal();
        if (currentOpId == _operationId && ref.mounted && completed != null) {
          state = completed;
        }
      }
    }
  }

  Future<bool> _keepInJournal(String filePath) async =>
      await importAudioXFiles(
        [XFile(filePath)],
        speechRepository: ref.read(speechRepositoryProvider),
        domainLogger: _logger,
      ) ==
      1;

  /// Cancels the current operation and joins any cancellation already running.
  /// Idle is published only after its resources have been released.
  Future<void> cancel() => _cancelFuture ??= _cancelCurrent().whenComplete(() {
    _cancelFuture = null;
  });

  Future<void> _cancelCurrent() async {
    if (!ref.mounted) return;
    if (!_isStarting &&
        state.status != ChatRecorderStatus.recording &&
        state.status != ChatRecorderStatus.processing) {
      return;
    }

    // Invalidate current operation to prevent any in-flight async work from updating state
    final cancelledOpId = ++_operationId;
    await _startFuture;
    final recorder = _recorder;

    try {
      await _ampSub?.cancel();
    } catch (e, s) {
      _logger.error(
        LogDomain.chat,
        e,
        stackTrace: s,
        subDomain: 'cancel.ampSub',
      );
    }

    try {
      await recorder?.stop();
    } catch (e, s) {
      _logger.error(
        LogDomain.chat,
        e,
        stackTrace: s,
        subDomain: 'cancel.recorder',
      );
    }

    await _cleanupInternal();
    if (ref.mounted && cancelledOpId == _operationId) {
      state = state.copyWith(status: ChatRecorderStatus.idle);
    }
  }

  // Transcribes audio with streaming updates to partialTranscript, then asks
  // which of the finished words may be misheard: the take's own [propose]r
  // for its explicit route, else the service.
  Future<
    ({
      String transcript,
      List<TranscriptCorrection> corrections,
      ResolvedInferenceProvider? heardBy,
    })
  >
  _transcribe(
    String filePath,
    int operationId,
    ChatTranscriptionTargetResolver? resolveTarget,
    ChatCorrectionProposer? propose,
    ChatDictionaryCategoryResolver? resolveCategory,
    void Function(List<AudioTimedSegment>)? onSegments,
  ) async {
    const nothing = (
      transcript: '',
      corrections: <TranscriptCorrection>[],
      heardBy: null,
    );
    final buffer = StringBuffer();
    var chunkCount = 0;

    final target = resolveTarget == null ? null : await resolveTarget();
    if (!ref.mounted || operationId != _operationId) return nothing;
    // The dictionary belongs to the explicit route: discovery keeps the
    // terms that apply everywhere, as it always has.
    final categoryId = target == null || resolveCategory == null
        ? null
        : await resolveCategory();
    if (!ref.mounted || operationId != _operationId) return nothing;
    final stream = switch ((target, categoryId)) {
      (null, _) => _transcriptionService.transcribeStream(
        filePath,
        onSegments: onSegments,
      ),
      (final target?, null) => _transcriptionService.transcribeStream(
        filePath,
        target: target,
        onSegments: onSegments,
      ),
      (final target?, final categoryId?) =>
        _transcriptionService.transcribeStream(
          filePath,
          target: target,
          dictionaryCategoryId: categoryId,
          onSegments: onSegments,
        ),
    };
    await for (final chunk in stream) {
      chunkCount++;
      buffer.write(chunk);

      _logger.log(
        LogDomain.chat,
        'chat_transcription_chunk_received: chunk=$chunkCount, '
        'chunkLen=${chunk.length}, totalLen=${buffer.length}',
        subDomain: 'transcribe',
      );

      // Update partialTranscript for progressive UI feedback
      // Only if this operation is still current and ref is valid
      if (operationId == _operationId && ref.mounted) {
        state = state.copyWith(
          status: ChatRecorderStatus.processing,
          // The words already shown stay until all of them are read again.
          partialTranscript: _liveWords ?? buffer.toString(),
        );
      }
    }

    _logger.log(
      LogDomain.chat,
      'chat_transcription_completed: totalChunks=$chunkCount, '
      'totalLen=${buffer.length}',
      subDomain: 'transcribe',
    );
    // Trimmed here, so the corrections' offsets are into what is handed back.
    final heard = buffer.toString().trim();
    final asHeard = (
      transcript: heard,
      corrections: const <TranscriptCorrection>[],
      heardBy: target,
    );
    if (heard.isEmpty || !ref.mounted || operationId != _operationId) {
      return asHeard;
    }
    try {
      return (
        transcript: heard,
        corrections: propose != null && target != null
            ? await propose(heard, target)
            : await _transcriptionService.proposeCorrections(
                heard,
                dictionaryCategoryId: categoryId,
              ),
        heardBy: target,
      );
    } catch (e, s) {
      _logger.error(
        LogDomain.chat,
        e,
        stackTrace: s,
        subDomain: 'transcribe.correct',
        message: 'Checking the transcript failed; no corrections proposed',
      );
      return asHeard;
    }
  }

  /// Maps the raw dBFS [ChatRecorderState.amplitudeHistory] to the `0..1`
  /// levels the waveform draws — the recorder's own scale ([normaliseDbfs]),
  /// so a voice is as tall in a chat field as on the recording strip.
  List<double> getNormalizedAmplitudeHistory() =>
      state.amplitudeHistory.map(normaliseDbfs).toList();

  Future<void> _cleanupInternal() =>
      _cleanupFuture ??= _cleanupResources().whenComplete(() {
        _cleanupFuture = null;
      });

  Future<void> _cleanupResources() async {
    final ampSub = _ampSub;
    final recorder = _recorder;
    final filePath = _filePath;
    final tempDir = _tempDir;
    final streamedTake = _streamedTake;
    _ampSub = null;
    _recorder = null;
    _filePath = null;
    _tempDir = null;
    _streamedTake = null;
    _liveWords = null;
    try {
      await ampSub?.cancel();
    } catch (e, s) {
      _logger.error(
        LogDomain.chat,
        e,
        stackTrace: s,
        subDomain: 'cleanup.ampSub',
      );
    }
    try {
      await streamedTake?.close();
    } catch (e, s) {
      _logger.error(
        LogDomain.chat,
        e,
        stackTrace: s,
        subDomain: 'cleanup.streamedTake',
      );
    }
    try {
      await recorder?.dispose();
    } catch (e, s) {
      _logger.error(
        LogDomain.chat,
        e,
        stackTrace: s,
        subDomain: 'cleanup.recorder',
      );
    }
    try {
      if (filePath != null) {
        final f = File(filePath);
        try {
          await f.delete().timeout(
            const Duration(seconds: _fileDeleteTimeoutSeconds),
          );
        } on PathNotFoundException catch (e, s) {
          // Log and continue; file already gone
          _logger.error(
            LogDomain.chat,
            e,
            stackTrace: s,
            subDomain: 'cleanup.fileNotFound',
          );
        }
      }
    } catch (e) {
      // Log cleanup errors instead of surfacing to user state
      _logger.error(
        LogDomain.chat,
        e,
        subDomain: 'cleanup',
      );
    }
    try {
      if (tempDir != null) {
        try {
          // Only when empty: a take that could not be kept elsewhere may
          // still be in it, and it is not this cleanup's to delete.
          await tempDir.delete().timeout(
            const Duration(seconds: _cleanupTimeoutSeconds),
          );
        } on PathNotFoundException catch (e, s) {
          // Log and continue; directory already gone
          _logger.error(
            LogDomain.chat,
            e,
            stackTrace: s,
            subDomain: 'cleanup.tempDirNotFound',
          );
        }
      }
    } catch (e, s) {
      _logger.error(
        LogDomain.chat,
        e,
        stackTrace: s,
        subDomain: 'cleanup.tempDir',
      );
    }
    // Keep amplitude history so UI shows a bit of trailing bars until next start
  }

  /// Clears a consumed [ChatRecorderState.transcript] / [ChatRecorderState.error]
  /// while keeping the current status and amplitude history. Called by
  /// `InputArea` after it has read a finished transcript so the same value is
  /// not re-consumed on the next rebuild.
  void clearResult() {
    if (!ref.mounted) return;
    if (state.transcript != null || state.error != null) {
      state = ChatRecorderState(
        status: state.status,
        amplitudeHistory: state.amplitudeHistory,
      );
    }
  }
}

/// App-wide recorder for the chat input mic. `autoDispose` so the recorder,
/// subscriptions, and temp files are torn down when the chat modal closes (see
/// the `ref.onDispose` chain in [ChatRecorderController.build]).
final chatRecorderControllerProvider =
    NotifierProvider.autoDispose<ChatRecorderController, ChatRecorderState>(
      ChatRecorderController.new,
    );
