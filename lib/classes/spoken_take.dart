import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/audio_transcript_timing.dart';
import 'package:meta/meta.dart';

/// Words dictated into a chat box, with the file they were spoken into.
/// Whoever is given one owns the file, and keeps or deletes it.
@immutable
class SpokenTake {
  const new({
    required this.filePath,
    required this.transcript,
    required this.startedAt,
    required this.duration,
    this.segments,
    this.heardBy,
  });

  final String filePath;

  /// The words as heard.
  final String transcript;
  final DateTime startedAt;
  final Duration duration;

  /// When each part was spoken, from a transcriber that says so.
  final List<AudioTimedSegment>? segments;

  /// The route that heard the words, when the host named one.
  final ({AiConfigInferenceProvider provider, AiConfigModel model})? heardBy;
}
