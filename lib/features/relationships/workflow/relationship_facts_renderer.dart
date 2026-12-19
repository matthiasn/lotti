import 'dart:convert';

import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/proposal_ledger.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/classes/relationship_trigger_tokens.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/agents/memory/observation_digest_service.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/nudges/logic/nudge_banner_snooze.dart';
import 'package:lotti/features/nudges/model/nudge_entity_view.dart';
import 'package:lotti/features/relationships/model/relationship_calendar.dart';
import 'package:lotti/features/relationships/model/relationship_health_metrics.dart';
import 'package:lotti/features/relationships/model/relationship_meetings.dart';
import 'package:lotti/features/relationships/runtime/relationship_agent_phase_a.dart';

/// How many recent check-ins feed the FACTS block (ADR 0040 Decision 4:
/// bounded context keeps briefings explainable and token budgets fixed).
const relationshipCheckInLookback = 10;

/// How many of a check-in's entries the FACTS block carries, oldest first;
/// the rest are counted so the model knows they exist.
const relationshipCheckInEntryLookback = 8;

/// How many of the agent's own newest observations a wake reads back.
const relationshipObservationLookback = 20;

/// Longest check-in narrative excerpt the FACTS block carries per entry.
const relationshipNarrativeExcerptChars = 400;

/// How many of the person's newest unpinned notes the FACTS block carries;
/// pinned notes — what the user keeps under *About* — always ride along, up
/// to the same bound (ADR 0138 decision 6).
const relationshipNoteLookback = 10;

/// How many of the newest voice notes and photos on the person's timeline
/// the FACTS block carries, each.
const relationshipTimelineMediaLookback = 5;

/// How far ahead the FACTS block looks for meetings with the person.
const relationshipUpcomingMeetingDays = 30;

/// How many of the soonest meetings in that window the FACTS block carries;
/// a dense calendar must not crowd out the evidence the briefing is for.
const relationshipUpcomingMeetingLookback = 5;

/// How many of the person's newest past meetings the FACTS block carries,
/// each with its own words and its event agent's recap.
const relationshipPastMeetingLookback = 10;

/// The meetings on a person's timeline that have already started and took
/// place ([relationshipMeetingHappened]: not cancelled, missed or
/// postponed), newest first, bounded by [relationshipPastMeetingLookback]: time the user spent
/// with the person. The workflow reads event recaps for these only, the way
/// [relationshipTimelineMedia] bounds the photo descriptions it reads.
List<JournalEvent> relationshipPastMeetings(
  List<JournalEntity> entries,
  DateTime now,
) {
  return (entries
          .whereType<JournalEvent>()
          .where((e) => relationshipMeetingHappened(e, now))
          .toList()
        ..sort(
          (a, b) => relationshipMeetingStart(
            b,
          ).compareTo(relationshipMeetingStart(a)),
        ))
      .take(relationshipPastMeetingLookback)
      .toList();
}

/// The voice notes and photos on a person's timeline the FACTS block
/// carries: the newest [relationshipTimelineMediaLookback] of each, newest
/// first. The workflow reads descriptions for these photos only, so the
/// lookup stays as small as what the briefing is sent.
List<JournalEntity> relationshipTimelineMedia(List<JournalEntity> entries) {
  int newestFirst(JournalEntity a, JournalEntity b) =>
      b.meta.dateFrom.compareTo(a.meta.dateFrom);
  List<JournalEntity> newest<T extends JournalEntity>() =>
      (entries.whereType<T>().toList()..sort(newestFirst))
          .take(relationshipTimelineMediaLookback)
          .toList();
  return [...newest<JournalAudio>(), ...newest<JournalImage>()]
    ..sort(newestFirst);
}

/// The health bands one wake may publish, and the newest user-set sentiment
/// they derive from.
typedef RelationshipHealthBandConstraint = ({
  CheckInSentiment sentiment,
  Set<RelationshipHealthBand> bands,
});

/// Returns the health bands allowed by the user's own sentiment ratings in
/// the bounded check-in window, or null when the user supplied no sentiment.
///
/// The newest rating sets the bound, so positive narrative never improves a
/// negative rating. A positive newest rating still permits `needsAttention`
/// when [cadenceStatus] is due or an older rating in the window was strained
/// or difficult: neither a lapse nor a hard stretch is erased by one good
/// conversation.
RelationshipHealthBandConstraint? relationshipHealthBandConstraint({
  required List<CheckInEntry> checkIns,
  required RelationshipCadenceStatus cadenceStatus,
}) {
  final sentiments = relationshipCheckInWindow(checkIns)
      .map((checkIn) => checkIn.data.sentiment)
      .whereType<CheckInSentiment>()
      .toList();
  if (sentiments.isEmpty) return null;
  final newest = sentiments.first;
  final hardStretch = sentiments
      .skip(1)
      .any(
        (sentiment) =>
            sentiment == CheckInSentiment.strained ||
            sentiment == CheckInSentiment.difficult,
      );
  final bands = switch (newest) {
    CheckInSentiment.delightful || CheckInSentiment.good => {
      RelationshipHealthBand.thriving,
      RelationshipHealthBand.steady,
      if (cadenceStatus == RelationshipCadenceStatus.due || hardStretch)
        RelationshipHealthBand.needsAttention,
    },
    CheckInSentiment.neutral => const {
      RelationshipHealthBand.steady,
      RelationshipHealthBand.needsAttention,
    },
    CheckInSentiment.strained || CheckInSentiment.difficult => const {
      RelationshipHealthBand.needsAttention,
      RelationshipHealthBand.strained,
    },
  };
  return (sentiment: newest, bands: bands);
}

/// The photos the FACTS block carries, and no more: a person with hundreds
/// of linked photos is sent five of them, so only those need a description.
Set<String> relationshipFactsPhotoIds(
  Map<String, List<JournalEntity>> checkInEntries,
  List<JournalEntity> timelineEntries,
) => {
  for (final entry in [
    ...checkInEntries.values.expand((entries) => entries),
    ...relationshipTimelineMedia(timelineEntries),
  ])
    if (entry is JournalImage) entry.id,
};

/// Renders the deterministic FACTS block of a relationship-agent Phase B
/// wake (the goal facts-renderer shape).
///
/// The context boundary is ADR 0040 Decision 4, as ADR 0138 widened it: the
/// renderer receives the relationship, its check-ins, linked task
/// titles/statuses, the notes, voice notes, photos and meetings on the
/// person's timeline (each past meeting with its event agent's recap), the
/// previous briefing, and banner state — and nothing else. The person's avatar and banner are not timeline entries, so they
/// never reach it.
///
/// Contact channels and contact refs ride along inside [RelationshipEntry],
/// so the exclusion is a property of this file rather than of its signature:
/// nothing here reads `data.contactChannels` or `data.contactRefs`, and the
/// renderer test renders a person whose channels are populated and fails if
/// any of them reaches the output (ADR 0041 §5). Keep it that way — the
/// boundary is one `writeln` away from being lost.
class RelationshipFactsRenderer {
  const new();

  /// [preTransitionStatus] is the cadence status persisted BEFORE the
  /// transition that armed an escalation wake, recovered from the wake's
  /// baseline trigger token (ADR 0059 Decision 3) — Phase A's own register
  /// write makes it unreconstructable from storage. Null on wakes that
  /// carry no baseline (chat, explicit refresh, first-ever evaluation).
  String render({
    required RelationshipEntry relationship,
    required RelationshipCadenceDerivation derivation,
    required List<CheckInEntry> checkIns,
    required List<Task> linkedTasks,
    required AgentReportEntity? previousReport,
    required List<RelationshipNudgeEntity> nudges,
    required DateTime now,
    RelationshipCadenceStatus? preTransitionStatus,
    ProposalLedger proposals = const ProposalLedger.empty(),
    List<RecalledObservation> observations = const [],
    List<ObservationDigestFact> observationDigests = const [],
    List<String> observationDigestMonthsNotShown = const [],
    Map<String, List<JournalEntity>> checkInEntries = const {},
    Map<String, String> imageDescriptions = const {},
    List<JournalEntity> timelineEntries = const [],
    Map<String, String> eventRecaps = const {},
  }) {
    final data = relationship.data;
    final buffer = StringBuffer()
      ..writeln('FACTS (authoritative, do not recompute):')
      ..writeln('PERSON:')
      ..writeln('- name: ${data.title}');
    if (data.nickname != null && data.nickname!.isNotEmpty) {
      buffer.writeln('- nickname: ${data.nickname}');
    }
    if (data.birthday case final birthday?) {
      // Month and day, with how far off the next one is: the model is told
      // the distance rather than left to count it.
      final today = DateTime(now.year, now.month, now.day);
      var next = DateTime(now.year, birthday.month, birthday.day);
      if (next.isBefore(today)) {
        next = DateTime(now.year + 1, birthday.month, birthday.day);
      }
      final month = birthday.month.toString().padLeft(2, '0');
      final day = birthday.day.toString().padLeft(2, '0');
      // Calendar days, not elapsed hours: a spring-forward between today
      // and the birthday is a 23-hour day, and `.inDays` would drop it.
      final daysOff = relationshipCalendarDaysBetween(today, next);
      buffer.writeln('- birthday: $month-$day (next in $daysOff days)');
    }
    buffer
      ..writeln('- trackingSince: ${_day(relationship.meta.dateFrom)}')
      ..writeln('RELATIONSHIP GOAL (what the user set for this person):')
      ..writeln(
        switch ((data.important, data.status)) {
          (false, _) => '- no contact goal: reminders are off for this person',
          (true, RelationshipActive()) =>
            '- stay in touch at least every ${derivation.cadenceDays} days, '
                'with reminders',
          // Phase A clears reminders for a person who is not active.
          (true, _) =>
            '- stay in touch at least every ${derivation.cadenceDays} days; '
                'reminders paused while not active',
        },
      )
      ..writeln(
        '- status: ${switch (data.status) {
          RelationshipActive() => 'active',
          RelationshipDormant() => 'dormant (kept, not currently nurtured)',
          RelationshipArchived() => 'archived (closed)',
        }}',
      )
      ..writeln('CADENCE:')
      ..writeln('- desiredIntervalDays: ${derivation.cadenceDays}')
      ..writeln('- status: ${derivation.status.name}')
      ..writeln('- dueDay: ${derivation.dueDayKey}');
    if (derivation.status == RelationshipCadenceStatus.due &&
        preTransitionStatus != null) {
      buffer.writeln(
        preTransitionStatus == RelationshipCadenceStatus.due
            ? '- lapse: still overdue — the cadence was already due before '
                  'this episode'
            : '- lapse: newly lapsed — the cadence transitioned to due this '
                  'episode',
      );
    }
    // The check-in's own calendar day, never its instant: the instant is
    // read through the offset of the entry's latest stamp, which a touch
    // from another zone moves, and `toLocal()` on it would then name the
    // wrong day for a check-in near midnight. The day key is the writer's
    // day on every device; the days since are counted to this device's
    // today, as the people list counts them.
    final lastCheckInDay = derivation.lastCheckInDay;
    if (lastCheckInDay == null) {
      buffer.writeln(
        '- lastCheckIn: none recorded yet (tracking started '
        '${_day(relationship.meta.dateFrom)})',
      );
    } else {
      buffer
        ..writeln('- lastCheckIn: ${_dayKey(lastCheckInDay)}')
        ..writeln(
          '- daysSinceLastCheckIn: '
          '${relationshipCalendarDaysBetween(lastCheckInDay, now.toLocal())}',
        );
    }
    // Time spent together is contact: the cadence counts from it as from a
    // check-in (ADR 0200), so the model sees why a person is on track.
    if (relationshipLastMeeting(timelineEntries, now) case final meeting?) {
      final day = relationshipCalendarDay(meeting.meta.dateFrom);
      buffer
        ..writeln(
          '- lastMeeting: ${_dayKey(day)} (time spent together; counts as '
          'contact like a check-in)',
        )
        ..writeln(
          '- daysSinceLastMeeting: '
          '${relationshipCalendarDaysBetween(day, now.toLocal())}',
        );
    }

    final window = relationshipCheckInWindow(checkIns);
    final constraint = relationshipHealthBandConstraint(
      checkIns: window,
      cadenceStatus: derivation.status,
    );
    buffer.writeln(
      'CHECK-INS (newest first, ${window.length} of ${checkIns.length}):',
    );
    if (constraint != null) {
      buffer
        ..writeln(
          'HEALTH BAND CONSTRAINT '
          '(newest user-set sentiment=${constraint.sentiment.name}):',
        )
        ..writeln(
          '- allowed health verdicts: '
          '${RelationshipHealthBand.values.where(constraint.bands.contains).map(_healthBandLabel).join(', ')}',
        )
        ..writeln('- narrative cannot improve this constraint')
        ..writeln(
          '- use the matching exact enum only in healthBand; never copy it '
          'into prose or replies',
        );
    }
    if (window.isEmpty) {
      buffer.writeln('- none recorded');
    }
    for (final checkIn in window) {
      final d = checkIn.data;
      final parts = <String>[
        'checkInId=${checkIn.id}',
        _day(checkIn.meta.dateFrom),
        d.interactionType.name,
        if (d.sentiment != null) 'sentiment(user-set)=${d.sentiment!.name}',
        if (d.topics.isNotEmpty) 'topics=${d.topics.join(', ')}',
      ];
      buffer.writeln('- ${parts.join(' | ')}');
      if (d.payAttentionTo != null && d.payAttentionTo!.trim().isNotEmpty) {
        buffer.writeln('  payAttentionTo: ${d.payAttentionTo!.trim()}');
      }
      if (d.avoid != null && d.avoid!.trim().isNotEmpty) {
        buffer.writeln('  avoid: ${d.avoid!.trim()}');
      }
      // The text a check-in was saved with (every check-in before they held
      // entries) reads first, then its entries in the order they were added.
      final narrative = checkIn.entryText?.plainText.trim() ?? '';
      if (narrative.isNotEmpty) {
        buffer.writeln('  narrative: ${_excerpt(narrative)}');
      }
      final entries = checkInEntries[checkIn.id] ?? const <JournalEntity>[];
      for (final entry in entries.take(relationshipCheckInEntryLookback)) {
        buffer.writeln('  ${_entryLine(entry, imageDescriptions)}');
      }
      if (entries.length > relationshipCheckInEntryLookback) {
        buffer.writeln(
          '  (${entries.length - relationshipCheckInEntryLookback} later '
          'entries not shown)',
        );
      }
    }

    // What lies past the window, so the agent knows there is more to
    // recall and since when (ADR 0175).
    final older = checkIns.length - window.length;
    if (older > 0) {
      final oldest = checkIns
          .map((checkIn) => checkIn.meta.dateFrom)
          .reduce((a, b) => a.isBefore(b) ? a : b);
      buffer.writeln(
        '($older older ${older == 1 ? 'check-in is' : 'check-ins are'} not '
        'listed, the first on ${_day(oldest)}. search_relationship_memory '
        'reads them, by words or by period.)',
      );
    }

    buffer.writeln('LINKED TASKS (titles and statuses only):');
    if (linkedTasks.isEmpty) {
      buffer.writeln('- none');
    }
    for (final task in linkedTasks) {
      buffer.writeln(
        '- ${task.data.title} [${_taskStatusName(task.data.status)}]',
      );
    }

    _renderTimeline(
      buffer,
      timelineEntries,
      imageDescriptions,
      eventRecaps,
      now,
    );

    if (previousReport == null) {
      buffer.writeln('PREVIOUS BRIEFING: none yet — this is the first.');
    } else {
      buffer
        ..writeln(
          'PREVIOUS BRIEFING (${_day(previousReport.createdAt)}):',
        )
        ..writeln(previousReport.tldr ?? previousReport.content);
      if (relationshipEvidenceNewerThan(derivation, previousReport)) {
        buffer.writeln(
          'BRIEFING IS STALE: check-ins or notes changed after it was '
          'written.',
        );
      }
    }

    // The agent's own memory, with an exact status: a correction the user
    // made overrides the check-in or fact it corrects — otherwise a note
    // saying a name was misheard loses to the misheard check-in, since FACTS
    // are authoritative — and every other note is context, never evidence.
    buffer.writeln(
      'YOUR OBSERVATIONS (your private notes from earlier wakes, newest '
      'first). A correction the user made overrides what it corrects; '
      'any other note is context, not evidence:',
    );
    if (observations.isEmpty) buffer.writeln('- none');
    for (final observation in observations) {
      buffer.writeln(
        '- ${_day(observation.at)}: '
        '${observation.text.replaceAll(RegExp(r'\s+'), ' ')}',
      );
    }
    // The notes no longer listed above, a digest per month (ADR 0176).
    if (observationDigests.isNotEmpty) {
      buffer.writeln(
        'YOUR OLDER NOTES, CONDENSED BY MONTH (newest first; the same '
        'status as your notes):',
      );
      for (final digest in observationDigests) {
        buffer.writeln(
          '- ${digest.month} (${digest.notes} notes): '
          '${digest.text.replaceAll(RegExp(r'\s+'), ' ')}',
        );
      }
    }
    if (observationDigestMonthsNotShown.isNotEmpty) {
      buffer.writeln(
        '(Your notes of ${observationDigestMonthsNotShown.length} more '
        '${observationDigestMonthsNotShown.length == 1 ? 'month' : 'months'}'
        ' are condensed and not shown, back to '
        '${observationDigestMonthsNotShown.last}. '
        'search_relationship_memory reads them.)',
      );
    }

    final active = nudges
        .where((n) => n.deletedAt == null && n.status == NudgeStatus.active)
        .toList();
    buffer.writeln('BANNERS:');
    if (active.isEmpty) {
      buffer.writeln('- no active banner');
      if (derivation.status == RelationshipCadenceStatus.due &&
          !_dismissedToday(nudges, now)) {
        buffer.writeln(
          '- cadence is due and no banner is showing: a check-in nudge is '
          'REQUIRED this wake.',
        );
      }
    }
    for (final nudge in active) {
      buffer.writeln(
        '- adId=${nudge.id} | "${nudge.brief.headline}" | activated '
        '${_day(nudge.activatedAt ?? nudge.createdAt)}'
        '${_quiet(nudge, now)}',
      );
    }
    if (_dismissedToday(nudges, now)) {
      buffer.writeln(
        '- the user dismissed a banner today: the rest-of-day quiet window '
        'holds, create no automatic banner.',
      );
    }

    buffer.writeln('PROPOSALS (do not repeat, including paraphrases):');
    for (final entry in [...proposals.open, ...proposals.resolved]) {
      buffer.writeln(
        '- ${entry.status.name} | ${entry.toolName} | '
        '${jsonEncode(entry.args)} | ${entry.humanSummary}',
      );
    }
    if (proposals.isEmpty) buffer.writeln('- none');

    return buffer.toString().trimRight();
  }

  /// The person's timeline beyond check-ins and tasks (ADR 0138): the
  /// user's own notes about them — pinned ones first, as what the user wants
  /// remembered — then recent voice notes and photos, then the meetings
  /// already had, with their recaps, then the meetings ahead. Every section
  /// is bounded and says so.
  void _renderTimeline(
    StringBuffer buffer,
    List<JournalEntity> entries,
    Map<String, String> imageDescriptions,
    Map<String, String> eventRecaps,
    DateTime now,
  ) {
    int newestFirst(JournalEntity a, JournalEntity b) =>
        b.meta.dateFrom.compareTo(a.meta.dateFrom);
    final notes = entries.whereType<JournalEntry>().toList()..sort(newestFirst);
    final pinned = notes
        .where((n) => n.meta.starred ?? false)
        .take(relationshipNoteLookback)
        .toList();
    final recent = notes
        .where((n) => !(n.meta.starred ?? false))
        .take(relationshipNoteLookback)
        .toList();
    buffer.writeln(
      "NOTES ABOUT THE PERSON (the user's own words; pinned first, then "
      'newest):',
    );
    if (pinned.isEmpty && recent.isEmpty) buffer.writeln('- none');
    for (final note in pinned) {
      buffer.writeln(
        '- pinned | ${_day(note.meta.dateFrom)} | '
        '${_excerpt(note.entryText?.plainText ?? '')}',
      );
    }
    for (final note in recent) {
      buffer.writeln(
        '- ${_day(note.meta.dateFrom)} | '
        '${_excerpt(note.entryText?.plainText ?? '')}',
      );
    }

    final media = relationshipTimelineMedia(entries);
    buffer.writeln('VOICE NOTES AND PHOTOS (newest first):');
    if (media.isEmpty) buffer.writeln('- none');
    for (final entry in media) {
      buffer.writeln('- ${_entryLine(entry, imageDescriptions)}');
    }

    // Time spent together: a meeting on the timeline is contact the user
    // had, and its recap is what happened — without this section a person
    // seen last week read as one with nothing on record.
    final past = relationshipPastMeetings(entries, now);
    buffer.writeln(
      'PAST MEETINGS (time spent together, newest first, at most '
      '$relationshipPastMeetingLookback):',
    );
    if (past.isEmpty) buffer.writeln('- none');
    for (final meeting in past) {
      buffer.writeln(
        '- ${_minute(meeting.meta.dateFrom)} | ${meeting.data.title} '
        '[${meeting.data.status.name}]',
      );
      final words = meeting.entryText?.plainText.trim() ?? '';
      if (words.isNotEmpty) buffer.writeln('  note: ${_excerpt(words)}');
      final recap = eventRecaps[meeting.id]?.trim() ?? '';
      if (recap.isNotEmpty) buffer.writeln('  recap: ${_excerpt(recap)}');
    }

    final from = now.toUtc();
    final horizon = from.add(
      const Duration(days: relationshipUpcomingMeetingDays),
    );
    final ahead =
        entries
            .whereType<JournalEvent>()
            .where(
              (e) =>
                  relationshipMeetingStart(e).isAfter(from) &&
                  relationshipMeetingStart(e).isBefore(horizon),
            )
            .toList()
          ..sort(
            (a, b) =>
                relationshipMeetingStart(a)
                    .compareTo(relationshipMeetingStart(b)),
          );
    final meetings = ahead.take(relationshipUpcomingMeetingLookback);
    buffer.writeln(
      'UPCOMING MEETINGS (next $relationshipUpcomingMeetingDays days, '
      'soonest first, at most $relationshipUpcomingMeetingLookback):',
    );
    if (ahead.isEmpty) buffer.writeln('- none');
    for (final meeting in meetings) {
      buffer.writeln(
        '- ${_minute(meeting.meta.dateFrom)}–'
        '${_minute(meeting.meta.dateTo).split(' ').last} | '
        '${meeting.data.title} [${meeting.data.status.name}]',
      );
    }
    final omitted = ahead.length - relationshipUpcomingMeetingLookback;
    if (omitted > 0) buffer.writeln('- and $omitted later');
  }

  /// Whether a banner of this agent was day-dismissed on the local
  /// calendar day of [now] — the ADR 0055 rest-of-day quiet window.
  bool _dismissedToday(List<RelationshipNudgeEntity> nudges, DateTime now) {
    for (final nudge in nudges) {
      final dismissedAt = nudge.dismissedForDayAt ?? nudge.dismissedAt;
      if (dismissedAt == null) continue;
      final local = dismissedAt.toLocal();
      if (local.year == now.year &&
          local.month == now.month &&
          local.day == now.day) {
        return true;
      }
    }
    return false;
  }

  String _taskStatusName(TaskStatus status) => status.map(
    open: (_) => 'open',
    inProgress: (_) => 'in progress',
    groomed: (_) => 'groomed',
    blocked: (_) => 'blocked',
    onHold: (_) => 'on hold',
    done: (_) => 'done',
    rejected: (_) => 'rejected',
  );

  String _healthBandLabel(RelationshipHealthBand band) => switch (band) {
    RelationshipHealthBand.needsAttention => 'needs attention',
    _ => band.name,
  };

  String _day(DateTime value) {
    final local = value.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }

  /// A midnight-UTC day key as the model reads it (`2026-08-18`): its own
  /// components, never through [_day], whose `toLocal()` would name the day
  /// before on a device east of UTC.
  String _dayKey(DateTime day) => const GoalWindow.day().periodKey(day);

  /// One check-in entry as the model reads it: what kind it is, when it was
  /// added, and its words — or, for a recording or photo without words yet,
  /// that they have not arrived, so the model never reads silence as
  /// "nothing was said". A photo's words are its description from
  /// [imageDescriptions] (its image analysis) followed by any text of its
  /// own.
  String _entryLine(
    JournalEntity entry,
    Map<String, String> imageDescriptions,
  ) {
    final at = _minute(entry.meta.dateFrom);
    final words = entry.entryText?.plainText.trim() ?? '';
    return switch (entry) {
      JournalAudio(:final data) =>
        words.isEmpty
            ? '$at recording (${_clock(data.duration)}): transcript not '
                  'available yet'
            : '$at recording (${_clock(data.duration)}): ${_excerpt(words)}',
      JournalImage() => switch ([
        ?imageDescriptions[entry.id],
        if (words.isNotEmpty) words,
      ].join(' · ')) {
        '' => '$at photo: no description yet',
        final described => '$at photo: ${_excerpt(described)}',
      },
      _ => '$at comment: ${_excerpt(words)}',
    };
  }

  String _minute(DateTime value) {
    final local = value.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${_day(local)} $hour:$minute';
  }

  String _clock(Duration duration) {
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    if (duration.inHours == 0) return '${duration.inMinutes}:$seconds';
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    return '${duration.inHours}:$minutes:$seconds';
  }

  String _excerpt(String text) {
    final collapsed = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (collapsed.length <= relationshipNarrativeExcerptChars) return collapsed;
    return '${collapsed.substring(0, relationshipNarrativeExcerptChars)}…';
  }
}

/// The exact evidence window shared by prompt rendering and tool validation.
List<CheckInEntry> relationshipCheckInWindow(List<CheckInEntry> checkIns) {
  final sorted = [...checkIns]
    ..sort((a, b) => b.meta.dateFrom.compareTo(a.meta.dateFrom));
  return sorted.take(relationshipCheckInLookback).toList();
}

/// A banner's pause, as FACTS reads it: whether the user put it off, or
/// opened it — a tapped reminder pauses itself (ADR 0063), and reading that
/// as the reminder being unwanted would teach the agent the wrong thing.
String _quiet(RelationshipNudgeEntity nudge, DateTime now) {
  final until = nudge.snoozedUntil;
  if (until == null || !until.isAfter(now)) return '';
  final inForce = nudgeBannerEffectiveSnooze(NudgeEntityView.of(nudge)!);
  final stamp = until.toIso8601String();
  return inForce?.reason == NudgeSnoozeReason.opened
      ? ' | opened by the user, paused until $stamp'
      : ' | snoozed until $stamp';
}
