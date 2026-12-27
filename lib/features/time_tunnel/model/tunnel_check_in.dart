import 'package:flutter/foundation.dart';
import 'package:lotti/classes/journal_entities.dart';

/// What a check-in is about: a goal, a person, or the day itself. A post is
/// what the owner said on a social platform. Around an event it is what there is
/// about that: its report, a recording, a note or a photo.
enum TunnelCheckInKind {
  goal,
  person,
  day,
  post,

  /// The day the owner joined a social platform.
  joined,
  report,
  recording,
  note,
  photo,
}

/// Which of the posts imported from social media the tunnel shows.
enum TunnelPosts {
  all,

  /// Those with a photo or a video, and the day the owner joined.
  pictured,
  none,
}

/// Something the owner said, and the way back to the original.
@immutable
class TunnelCheckIn {
  const new({
    required this.kind,
    required this.name,
    required this.path,
    this.subjectId,
    this.summary,
    this.ownWords,
    this.recording,
    this.canMark = true,
  });

  final TunnelCheckInKind kind;

  /// The goal's title, the person's name, the event's title, or where a
  /// post is: its platform, and whose timeline if that is not the owner's own. Empty for a day.
  final String name;

  /// The entry of the goal or the person. Null for the others.
  final String? subjectId;

  /// The page of the original.
  final String path;

  /// The short summary its agent wrote.
  final String? summary;

  /// All that was said or typed. For a person without a recording it is the
  /// note of the check-in, which an agent may have written, so it is only
  /// called the owner's words beside a summary or a quote.
  final String? ownWords;
  final JournalAudio? recording;

  /// Whether it is an entry a mark can sit on.
  final bool canMark;

  /// Whether it was imported from a social platform.
  bool get isPost =>
      kind == TunnelCheckInKind.post || kind == TunnelCheckInKind.joined;

  /// The passage chosen from the recording, in the owner's own words.
  String? get quote => recording?.data.highlight?.quote;

  /// What it shows: the best moment, the summary, or else how it begins.
  /// Null for a recording nobody has written down yet.
  String? get words => quote ?? summary ?? _firstWords;

  /// As much of the owner's words as a card has room for.
  String? get _firstWords {
    final all = ownWords;
    if (all == null || all.length <= _firstWordsLength) return all;
    final cut = all.lastIndexOf(RegExp(r'\s'), _firstWordsLength);
    return '${all.substring(0, cut > 0 ? cut : _firstWordsLength)}…';
  }

  static const _firstWordsLength = 140;

  /// This check-in with [recording] as it is stored now.
  TunnelCheckIn withRecording(JournalAudio recording) => TunnelCheckIn(
    kind: kind,
    name: name,
    path: path,
    subjectId: subjectId,
    summary: summary,
    ownWords: ownWords,
    recording: recording,
    canMark: canMark,
  );
}
