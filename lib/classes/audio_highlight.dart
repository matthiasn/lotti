import 'package:freezed_annotation/freezed_annotation.dart';

part 'audio_highlight.freezed.dart';
part 'audio_highlight.g.dart';

/// Who chose a recording's best moment.
enum AudioHighlightSource { agent, user }

/// The best moment of a recording: one passage in the speaker's own words.
///
/// It sits on the recording it points into, so it syncs, is hidden and is
/// deleted with it, and leaves the recording itself as it is. One without a
/// [quote] says there is none to show: the user took it away, and no agent
/// chooses another.
@freezed
abstract class AudioHighlight with _$AudioHighlight {
  const factory({
    required AudioHighlightSource source,

    /// Verbatim from the recording's text.
    String? quote,

    /// Where the passage starts and ends in the recording. Null when the
    /// transcriber reported no times: the quote then plays the recording.
    int? startMilliseconds,
    int? endMilliseconds,
  }) = _AudioHighlight;

  factory fromJson(Map<String, dynamic> json) => _$AudioHighlightFromJson(json);
}
