import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:lotti/features/ai/repository/transcription_exception.dart';
import 'package:lotti/features/ai/speech/speech_model_repository.dart';
import 'package:lotti/features/ai/speech/speech_text_spacing.dart';
import 'package:lotti/features/ai/util/audio_converter_channel.dart';
import 'package:openai_dart/openai_dart.dart';
import 'package:uuid/uuid.dart';

/// Adapts embedded recognition to the same stream used by HTTP transcription.
/// Audio stays on this device; a missing model fails without downloading or
/// selecting another provider. The archived recording is never modified.
abstract class EmbeddedTranscriptionRepository {
  new({
    this.convert = convertM4aBytesToTemporaryWav,
    Directory? temporaryDirectory,
  }) : temporaryDirectory = temporaryDirectory ?? Directory.systemTemp;

  final Future<Uint8List> Function(Uint8List) convert;
  final Directory temporaryDirectory;

  /// The engine's name, for errors and response ids.
  String get engine;

  SpeechModelRepository get models;

  /// The texts heard in the WAV file at [wavPath], in order. A text that
  /// opens with a line break starts a new line or paragraph.
  Stream<String> decodeWav({
    required String wavPath,
    required String modelDirectory,
    required String modelId,
  });

  Stream<ChatStreamEvent> transcribeAudio({
    required String model,
    required String audioBase64,
  }) async* {
    if (!await models.isInstalled(model)) {
      throw TranscriptionException(
        'Download this speech model on this device before transcribing.',
        provider: engine,
      );
    }
    final bytes = base64Decode(audioBase64);
    if (bytes.isEmpty) {
      throw const FormatException('Audio data cannot be empty');
    }
    final isWav =
        bytes.length >= 12 &&
        ascii.decode(bytes.sublist(0, 4), allowInvalid: true) == 'RIFF' &&
        ascii.decode(bytes.sublist(8, 12), allowInvalid: true) == 'WAVE';
    final wav = isWav ? bytes : await convert(bytes);
    final scratch = await temporaryDirectory.createTemp('lotti_speech_');
    try {
      final file = File('${scratch.path}/audio.wav');
      await file.writeAsBytes(wav, flush: true);
      final id = '$engine-${const Uuid().v4()}';
      var before = '';
      await for (final text in decodeWav(
        wavPath: file.path,
        modelDirectory: await models.modelDirectory(model),
        modelId: model,
      )) {
        if (text.trim().isEmpty) continue;
        final content = before.isEmpty
            ? text.trim()
            : text.startsWith('\n')
            ? text.trimRight()
            : '${speechTextGap(before, text.trim())}${text.trim()}';
        yield ChatStreamEvent(
          id: id,
          model: model,
          object: 'chat.completion.chunk',
          created: 0,
          choices: [
            ChatStreamChoice(index: 0, delta: ChatDelta(content: content)),
          ],
        );
        before = content;
      }
      if (before.isEmpty) {
        throw TranscriptionException(
          'No speech was recognized in this recording.',
          provider: engine,
        );
      }
    } finally {
      await scratch.delete(recursive: true);
    }
  }
}
