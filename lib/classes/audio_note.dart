import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lotti/classes/day_audio_context.dart';

part 'audio_note.freezed.dart';

@freezed
abstract class AudioNote with _$AudioNote {
  const factory({
    required DateTime createdAt,
    required String audioFile,
    required String audioDirectory,
    required Duration duration,
    DayAudioContext? dayContext,

    /// The calendar day a goal check-in is recorded for. Saved as the entry's
    /// `referencedDay`, waiting for the user to confirm it.
    DateTime? checkInDay,
  }) = _AudioNote;
}
