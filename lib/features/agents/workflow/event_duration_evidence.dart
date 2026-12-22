import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/agents/agent_repository.dart';
import 'package:lotti/features/agents/service/suggestion_retraction_service.dart';
import 'package:lotti/features/agents/time_entry_datetime.dart';
import 'package:lotti/features/agents/tools/event_tool_definitions.dart';
import 'package:lotti/features/agents/workflow/event_people_directory.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';

/// An earlier suggestion of the event's time. `statedAt` is when the
/// recording it quotes was made, null when it rests on photos alone.
typedef EventDurationProposal = ({
  DateTime? start,
  DateTime? end,
  DateTime? statedAt,
  bool pending,
});

/// What a `suggest_event_duration` call is checked against, read when it is
/// made: the event's recordings, the photos whose time a satellite clock
/// recorded, the time the event has, and what was suggested before.
///
/// The model judges what the words and photos mean; this refuses what they
/// cannot carry — a date or time no recording says, an end no trusted photo
/// is near, a time outside the days named — and keeps what the user said
/// above what was inferred.
class EventDurationEvidence {
  const new({
    required this.recordings,
    required this.photoTimes,
    this.current,
    this.earlier = const [],
    this.pendingItems = const [],
  });

  /// Rounding allowed between a suggested time and the photo it rests on.
  /// Photos closer together than this show a moment, not a duration.
  static const photoSlack = Duration(minutes: 15);

  /// How far into the night after the last named day an event may run.
  static const _nightEndsAtHour = 6;

  /// Each voice memo's transcript, with when it was recorded.
  final List<({DateTime at, String text})> recordings;

  /// Local capture times of the photos with a `gpsTimestamp`. A screenshot,
  /// or a picture a messenger stripped of its EXIF, has none and is not here.
  final List<DateTime> photoTimes;

  /// The time the event has now.
  final ({DateTime start, DateTime end})? current;

  final List<EventDurationProposal> earlier;

  /// The pending items among [earlier], for a suggestion that replaces them.
  final List<StagedRetraction> pendingItems;

  static Future<EventDurationEvidence> load({
    required JournalRepository journalRepository,
    required AgentRepository agentRepository,
    required String agentId,
    required String eventId,
  }) async {
    final event = await journalRepository.getJournalEntityById(eventId);
    final linked = (await journalRepository.getLinkedEntities(
      linkedTo: eventId,
    )).where((entity) => entity.meta.deletedAt == null).toList();
    final pendingItems = [
      for (final changeSet in await agentRepository.getPendingChangeSets(
        agentId,
        taskId: eventId,
        limit: EventPeopleDirectory.historyWindow,
      ))
        for (final (index, item) in changeSet.items.indexed)
          if (item.toolName == EventAgentToolNames.suggestEventDuration &&
              item.status == ChangeItemStatus.pending)
            StagedRetraction(
              changeSet: changeSet,
              itemIndex: index,
              item: item,
              reason: 'Replaced by newer evidence of when the event was.',
            ),
    ];
    final decisions = await agentRepository.getChangeDecisions(
      agentId,
      taskId: eventId,
      limit: EventPeopleDirectory.historyWindow,
    );

    return EventDurationEvidence(
      recordings: [
        for (final audio in linked.whereType<JournalAudio>())
          if (audio.entryText?.plainText.trim() case final text?
              when text.isNotEmpty)
            (at: audio.data.dateFrom, text: text),
      ],
      photoTimes: [
        for (final photo in linked.whereType<JournalImage>())
          if (photo.data.gpsTimestamp case final taken?) taken.toLocal(),
      ],
      current: event == null
          ? null
          : (start: event.meta.dateFrom, end: event.meta.dateTo),
      earlier: [
        for (final pending in pendingItems)
          _proposal(pending.item.args, pending: true),
        for (final decision in decisions)
          if (decision.toolName == EventAgentToolNames.suggestEventDuration &&
              decision.verdict != ChangeDecisionVerdict.retracted)
            _proposal(decision.args ?? const {}, pending: false),
      ],
      pendingItems: pendingItems,
    );
  }

  static EventDurationProposal _proposal(
    Map<String, dynamic> args, {
    required bool pending,
  }) {
    DateTime? time(String key) => DateTime.tryParse('${args[key]}');
    return (
      start: time(EventAgentDurationToolArgs.startTime),
      end: time(EventAgentDurationToolArgs.endTime),
      statedAt: time(EventAgentDurationToolArgs.statedAt),
      pending: pending,
    );
  }

  /// The arguments to queue for the call [raw], or why it is refused.
  ({Map<String, dynamic>? args, String? refusal}) assess(
    Map<String, dynamic> raw,
  ) {
    ({Map<String, dynamic>? args, String? refusal}) refuse(String why) =>
        (args: null, refusal: why);
    String text(String key) => switch (raw[key]) {
      final String value => value.trim(),
      _ => '',
    };

    final start = parseTimeEntryLocalDateTime(
      text(EventAgentDurationToolArgs.startTime),
    );
    final end = parseTimeEntryLocalDateTime(
      text(EventAgentDurationToolArgs.endTime),
    );
    final firstDay = DateTime.tryParse(
      text(EventAgentDurationToolArgs.firstDay),
    );
    final lastDay = DateTime.tryParse(text(EventAgentDurationToolArgs.lastDay));
    if (start == null || end == null || firstDay == null || lastDay == null) {
      return refuse(
        'Error: "startTime" and "endTime" (local, yyyy-MM-ddTHH:mm, no zone) '
        'and "firstDay" and "lastDay" (yyyy-MM-dd) are required.',
      );
    }
    if (!end.isAfter(start)) {
      return refuse('Error: "endTime" must be after "startTime".');
    }
    final rationale = text(EventAgentDurationToolArgs.rationale);
    if (rationale.isEmpty) {
      return refuse('Error: "rationale" is required and must not be empty.');
    }

    if (_recordedAt(text(EventAgentDurationToolArgs.dateQuote)) == null) {
      return refuse(
        'Not suggested: no voice memo of this event says "dateQuote". Without '
        'a recording that names the day, suggest nothing; when a memo was '
        'recorded is not when the event was.',
      );
    }
    final afterLastDay = DateTime(lastDay.year, lastDay.month, lastDay.day + 1);
    if (start.isBefore(DateTime(firstDay.year, firstDay.month, firstDay.day)) ||
        !start.isBefore(afterLastDay) ||
        end.isAfter(
          DateTime(
            afterLastDay.year,
            afterLastDay.month,
            afterLastDay.day,
            _nightEndsAtHour,
          ),
        )) {
      return refuse(
        'Not suggested: the time lies outside the days the recording names. '
        'Photos from other days do not extend the event.',
      );
    }

    DateTime? statedAt;
    final photos = <DateTime>[];
    for (final (name, time) in [
      (EventAgentDurationToolArgs.startQuote, start),
      (EventAgentDurationToolArgs.endQuote, end),
    ]) {
      final quote = text(name);
      if (quote.isEmpty) {
        final photo = _photoNear(time);
        if (photo == null) {
          return refuse(
            'Not suggested: $time is neither stated in a voice memo ("$name") '
            'nor within ${photoSlack.inMinutes} minutes of a photo with '
            'isTimestampFromGps: true.',
          );
        }
        photos.add(photo);
        continue;
      }
      final recordedAt = _recordedAt(quote);
      if (recordedAt == null) {
        return refuse(
          'Not suggested: no voice memo of this event says "$name".',
        );
      }
      if (statedAt == null || recordedAt.isAfter(statedAt)) {
        statedAt = recordedAt;
      }
    }
    if (photos.length == 2 &&
        photos.last.difference(photos.first) < photoSlack) {
      return refuse(
        'Not suggested: photos taken within ${photoSlack.inMinutes} minutes '
        'of each other show a moment, not how long the event was.',
      );
    }

    // What the user stated is taken to the minute; two readings of the same
    // photos may round differently.
    final slack = statedAt == null ? photoSlack : Duration.zero;
    bool same(DateTime? a, DateTime b) =>
        a != null && a.difference(b).abs() <= slack;
    final hasDuration = current != null && current!.end.isAfter(current!.start);
    if (hasDuration && same(current?.start, start) && same(current?.end, end) ||
        earlier.any(
          (e) => e.pending && same(e.start, start) && same(e.end, end),
        )) {
      return refuse(
        'Not suggested: the event already has this time, or it awaits the '
        'user.',
      );
    }
    if (!earlier.every((e) => _replaces(statedAt, e))) {
      return refuse(
        'Not suggested: the user has already been asked or has stated the '
        'time. Only a recording made after that, quoted in "startQuote" or '
        '"endQuote", changes it.',
      );
    }

    return (
      args: {
        EventAgentDurationToolArgs.startTime: start.toIso8601String(),
        EventAgentDurationToolArgs.endTime: end.toIso8601String(),
        EventAgentDurationToolArgs.rationale: rationale,
        EventAgentDurationToolArgs.statedAt: ?statedAt?.toIso8601String(),
      },
      refusal: null,
    );
  }

  /// Whether a suggestion stated in the recording of [statedAt] — or, when
  /// null, inferred from photos — may follow [earlier]. A statement replaces
  /// anything inferred and any older statement; an inference replaces only an
  /// inference the user has not decided yet.
  static bool _replaces(DateTime? statedAt, EventDurationProposal earlier) =>
      statedAt == null
      ? earlier.pending && earlier.statedAt == null
      : earlier.statedAt == null || statedAt.isAfter(earlier.statedAt!);

  /// When the newest recording that says [quote] was made, or null.
  DateTime? _recordedAt(String quote) {
    final words = _normalize(quote);
    if (words.isEmpty) return null;
    DateTime? newest;
    for (final recording in recordings) {
      if (!_normalize(recording.text).contains(words)) continue;
      if (newest == null || recording.at.isAfter(newest)) newest = recording.at;
    }
    return newest;
  }

  static String _normalize(String text) =>
      text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  /// The trusted photo closest to [time], when one is within [photoSlack].
  DateTime? _photoNear(DateTime time) {
    DateTime? nearest;
    for (final photo in photoTimes) {
      final distance = photo.difference(time).abs();
      if (distance <= photoSlack &&
          (nearest == null || distance < nearest.difference(time).abs())) {
        nearest = photo;
      }
    }
    return nearest;
  }
}
