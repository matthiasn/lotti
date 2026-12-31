import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:lotti/classes/audio_transcript_timing.dart';
import 'package:lotti/features/ai/repository/transcription_repository.dart';
import 'package:lotti/features/ai/state/consts.dart';
import 'package:lotti/features/ai/util/lotti_ai_refusal.dart';
import 'package:lotti/features/ai/util/speech_synthesis_model_id.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:openai_dart/openai_dart.dart';
import 'package:uuid/uuid.dart';

/// Repository for handling Mistral transcription via the dedicated
/// `/v1/audio/transcriptions` endpoint.
///
/// Mistral's Voxtral Transcribe 2 (released 2026-02-04) supports M4A, MP3,
/// WAV, FLAC, and OGG up to 1 GB / 3 hours per request via multipart/form-data.
/// This remains the path for transcription-only Voxtral variants and callers
/// that need diarization/timestamps. Instruction-following Voxtral Mini/Small
/// models use temporary MP3 chat audio in `MistralInferenceRepository`.
///
/// Diarization is always enabled (`diarize=true`), providing speaker
/// attribution in the response segments. When multiple speakers are detected,
/// the transcription is formatted with `[Speaker N]` labels.
class MistralTranscriptionRepository extends TranscriptionRepository {
  new({
    required super.domainLogger,
    super.httpClient,
  });

  static const _providerName = 'MistralTranscription';
  static const _uuid = Uuid();

  /// Checks if a model belongs to Mistral's Voxtral family.
  ///
  /// Uses a `voxtral-` prefix check. This is safe because the caller in
  /// `CloudInferenceRepository` also gates on `InferenceProviderType.mistral`
  /// and checks chat-capable models first. This broad fallback therefore keeps
  /// transcription-only and future Voxtral variants on the dedicated endpoint
  /// without affecting local Voxtral providers. Voxtral TTS shares the prefix
  /// but speaks rather than listens, so it is excluded.
  static bool isMistralTranscriptionModel(String model) {
    return model.startsWith('voxtral-') && !isSpeechSynthesisModelId(model);
  }

  /// Transcribes audio using Mistral's transcription API with diarization.
  ///
  /// Sends audio data to Mistral's `/v1/audio/transcriptions` endpoint
  /// using multipart/form-data format with `diarize=true` enabled.
  /// When multiple speakers are detected, the response is formatted with
  /// speaker labels (e.g., `[Speaker 1]`, `[Speaker 2]`).
  ///
  /// [contextBias] is a list of words/phrases (up to 100) that the model
  /// should pay special attention to. Each term is sent as a repeated
  /// `context_bias` multipart text field, preserving phrase boundaries.
  /// [onSegments] receives validated recording-relative timings when requested
  /// by an evidence caller. With [segmentsOptional] a response without usable
  /// timestamps is still a transcript, and [onSegments] is not called.
  Stream<ChatStreamEvent> transcribeAudio({
    required String model,
    required String audioBase64,
    required String baseUrl,
    required String apiKey,
    List<String>? contextBias,
    Duration? timeout,
    void Function(List<AudioTimedSegment>)? onSegments,
    bool segmentsOptional = false,
  }) {
    if (model.isEmpty) {
      throw ArgumentError('Model name cannot be empty');
    }
    if (audioBase64.isEmpty) {
      throw ArgumentError('Audio data cannot be empty');
    }
    if (baseUrl.isEmpty) {
      throw ArgumentError('Base URL cannot be empty');
    }
    if (apiKey.isEmpty) {
      throw ArgumentError('API key cannot be empty');
    }

    final requestTimeout =
        timeout ?? const Duration(seconds: whisperTranscriptionTimeoutSeconds);
    final timeoutDisplay = _formatTimeout(requestTimeout);
    final timeoutErrorMessage =
        'Transcription request timed out after '
        '$timeoutDisplay. '
        'This can happen with very long audio files or slow processing. '
        'Please try with a shorter recording.';

    return Stream.fromFuture(
      () async {
        try {
          domainLogger.log(
            LogDomain.speech,
            'Sending audio transcription request to $_providerName - '
            'audioLength: ${audioBase64.length}, timeout: $timeoutDisplay',
            subDomain: _providerName,
          );

          final audioBytes = base64Decode(audioBase64);

          // Build the transcription endpoint URL from the base URL.
          // Ensures that 'audio/transcriptions' is correctly appended.
          final baseUri = Uri.parse(
            baseUrl.endsWith('/') ? baseUrl : '$baseUrl/',
          );
          final uri = baseUri.resolve('audio/transcriptions');

          final request = http.MultipartRequest('POST', uri)
            // Timing requests must not redirect private audio off HTTPS.
            ..followRedirects = onSegments == null || segmentsOptional
            ..headers['Authorization'] = 'Bearer $apiKey'
            ..files.add(
              http.MultipartFile.fromBytes(
                'file',
                audioBytes,
                filename: 'audio.m4a',
              ),
            )
            ..fields['model'] = model
            ..fields['diarize'] = 'true'
            // Mistral requires timestamp_granularities=['segment'] when
            // diarize is enabled.
            ..fields['timestamp_granularities'] = 'segment';

          if (contextBias != null && contextBias.isNotEmpty) {
            // Mistral documents context_bias as up to 100 words or phrases.
            // Preserve phrase boundaries so names like "Claude Code" remain
            // useful bias terms instead of being reduced to unrelated words.
            final terms = contextBias
                .map((term) => term.trim())
                .where((term) => term.isNotEmpty)
                .toSet()
                .take(100)
                .toList();
            if (terms.isNotEmpty) {
              request.files.addAll(
                terms.map(
                  (term) => http.MultipartFile.fromString('context_bias', term),
                ),
              );
            }
          }

          final streamedResponse = await httpClient
              .send(request)
              .timeout(
                requestTimeout,
                onTimeout: () {
                  throw TranscriptionException(
                    timeoutErrorMessage,
                    provider: _providerName,
                    statusCode: httpStatusRequestTimeout,
                  );
                },
              );

          final response = await http.Response.fromStream(streamedResponse);

          if (response.statusCode != 200) {
            // The body's size, not the body: an error body can echo the
            // request.
            domainLogger.error(
              LogDomain.speech,
              'Failed to transcribe audio: HTTP ${response.statusCode}',
              subDomain: _providerName,
              message: 'body ${response.body.length} chars',
            );
            throw TranscriptionException(
              _parseErrorMessage(response),
              provider: _providerName,
              statusCode: response.statusCode,
            );
          }

          final result = jsonDecode(response.body) as Map<String, dynamic>;

          // Log response structure for diarization diagnostics
          // Only for the log: whoever needs the times parses them below.
          final rawSegments = result['segments'];
          final segments = rawSegments is List<dynamic> ? rawSegments : null;
          final segmentCount = segments?.length ?? 0;
          final speakerKeys =
              segments
                  ?.where(
                    (s) =>
                        s is Map<String, dynamic> &&
                        s.containsKey('speaker_id'),
                  )
                  .length ??
              0;
          final uniqueSpeakers =
              segments
                  ?.where(
                    (s) =>
                        s is Map<String, dynamic> &&
                        s.containsKey('speaker_id'),
                  )
                  .map((s) => (s as Map<String, dynamic>)['speaker_id'])
                  .toSet()
                  .length ??
              0;
          domainLogger.log(
            LogDomain.speech,
            'Response keys: ${result.keys.toList()}, '
            'segments: $segmentCount, '
            'withSpeaker: $speakerKeys, '
            'uniqueSpeakers: $uniqueSpeakers',
            subDomain: _providerName,
          );
          if (segments?.firstOrNull case final Map<String, dynamic> first) {
            domainLogger.log(
              LogDomain.speech,
              'First segment keys: ${first.keys.toList()}',
              subDomain: _providerName,
            );
          }

          if (!result.containsKey('text')) {
            domainLogger.error(
              LogDomain.speech,
              'Invalid response from $_providerName: missing text field',
              subDomain: _providerName,
              message: 'response keys: ${result.keys.join(',')}',
            );
            throw TranscriptionException(
              'Invalid response from transcription service: '
              'missing text field',
              provider: _providerName,
            );
          }

          final text = _extractText(result);
          if (onSegments != null) {
            try {
              onSegments(parseTimedTranscriptSegments(result['segments']));
            } on FormatException {
              if (!segmentsOptional) rethrow;
            }
          }

          domainLogger.log(
            LogDomain.speech,
            'Successfully transcribed audio - '
            'transcriptionLength: ${text.length}',
            subDomain: _providerName,
          );

          return ChatStreamEvent(
            id: 'mistral-transcription-${_uuid.v4()}',
            choices: [
              ChatStreamChoice(
                delta: ChatDelta(
                  content: text,
                ),
                index: 0,
              ),
            ],
            object: 'chat.completion.chunk',
            created: 0,
          );
        } on TranscriptionException {
          rethrow;
        } on TimeoutException catch (e, stackTrace) {
          domainLogger.error(
            LogDomain.speech,
            e,
            stackTrace: stackTrace,
            subDomain: _providerName,
            message: 'Transcription request timed out',
          );
          throw TranscriptionException(
            timeoutErrorMessage,
            provider: _providerName,
            statusCode: httpStatusRequestTimeout,
            originalError: e,
          );
        } on FormatException catch (e, stackTrace) {
          domainLogger.error(
            LogDomain.speech,
            // Not the exception itself: its toString quotes the transcript.
            DomainLogger.withoutSource(e),
            errorType: e.runtimeType,
            stackTrace: stackTrace,
            subDomain: _providerName,
            message:
                'Failed to parse response from $_providerName at offset '
                '${e.offset}',
          );
          throw TranscriptionException(
            'Invalid response format from transcription service',
            provider: _providerName,
            originalError: e,
          );
        } catch (e, stackTrace) {
          domainLogger.error(
            LogDomain.speech,
            e,
            stackTrace: stackTrace,
            subDomain: _providerName,
            message: 'Unexpected error during audio transcription',
          );
          throw TranscriptionException(
            'Failed to transcribe audio: $e',
            provider: _providerName,
            originalError: e,
          );
        }
      }(),
    ).asBroadcastStream();
  }

  /// Extracts text from the response, formatting diarized segments
  /// with speaker labels when multiple speakers are detected.
  ///
  /// Falls back to the plain `text` field when segments are absent,
  /// lack speaker info, or contain only a single speaker.
  static String _extractText(Map<String, dynamic> result) {
    final text = result['text'] as String;
    final segments = result['segments'];

    if (segments is! List<dynamic> || segments.isEmpty) {
      return text;
    }

    // All segments must have speaker info for diarization formatting.
    // Mistral uses 'speaker_id' as the key name.
    final hasSpeakerInfo = segments.every(
      (s) => s is Map<String, dynamic> && s.containsKey('speaker_id'),
    );
    if (!hasSpeakerInfo) {
      return text;
    }

    // Only format with speaker labels when multiple speakers are present
    final speakers = segments
        .map((s) => (s as Map<String, dynamic>)['speaker_id'])
        .toSet();
    if (speakers.length <= 1) {
      return text;
    }

    return _formatDiarizedSegments(segments);
  }

  /// Formats diarized segments as speaker-attributed paragraphs.
  ///
  /// Groups consecutive segments from the same speaker and formats as:
  /// ```text
  /// [Speaker 1]
  /// First speaker's text here.
  ///
  /// [Speaker 2]
  /// Second speaker's text here.
  /// ```
  ///
  /// Assigns 1-based display numbers in order of first appearance.
  static String _formatDiarizedSegments(List<dynamic> segments) {
    final buffer = StringBuffer();
    String? currentSpeaker;
    // Map raw speaker IDs to 1-based display numbers in appearance order.
    final speakerDisplayNumbers = <String, int>{};

    for (final segment in segments) {
      final map = segment as Map<String, dynamic>;
      final speaker = '${map['speaker_id']}';
      final segmentText = (map['text'] as String).trim();

      if (segmentText.isEmpty) continue;

      speakerDisplayNumbers.putIfAbsent(
        speaker,
        () => speakerDisplayNumbers.length + 1,
      );

      if (speaker != currentSpeaker) {
        if (currentSpeaker != null) {
          buffer
            ..writeln()
            ..writeln();
        }
        buffer.writeln('[Speaker ${speakerDisplayNumbers[speaker]}]');
        currentSpeaker = speaker;
      } else {
        buffer.write(' ');
      }

      buffer.write(segmentText);
    }

    return buffer.toString();
  }

  /// Builds a human-readable timeout duration string.
  static String _formatTimeout(Duration timeout) {
    if (timeout.inMinutes == 0) {
      final seconds = timeout.inSeconds;
      return seconds == 1 ? '1 second' : '$seconds seconds';
    }
    final minutes = timeout.inMinutes;
    return minutes == 1 ? '1 minute' : '$minutes minutes';
  }

  /// Attempts to extract a structured error message from an HTTP response.
  static String _parseErrorMessage(http.Response response) {
    final refusal = LottiAiRefusal.fromBody(response.body);
    final fallback =
        'Failed to transcribe audio (HTTP ${response.statusCode}'
        '${refusal == null ? '' : ', ${refusal.tag}'})';
    try {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      if (json['error'] != null) {
        final error = json['error'] as Map<String, dynamic>;
        return error['message'] as String? ?? fallback;
      }
    } catch (_) {
      // Response body is not JSON — use fallback
    }
    return fallback;
  }
}
