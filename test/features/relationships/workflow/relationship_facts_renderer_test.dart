import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/classes/relationship_trigger_tokens.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/agents/memory/observation_digest_service.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/relationships/model/relationship_calendar.dart';
import 'package:lotti/features/relationships/runtime/relationship_agent_phase_a.dart';
import 'package:lotti/features/relationships/workflow/relationship_facts_renderer.dart';

import '../../../test_data/test_data.dart';
import '../../agents/test_data/entity_factories.dart';

void main() {
  const renderer = RelationshipFactsRenderer();
  final now = DateTime(2026, 8, 16, 12);
  final testDate = DateTime(2026, 8, 1, 9);

  Metadata meta(String id, {DateTime? dateFrom}) => Metadata(
    id: id,
    createdAt: testDate,
    updatedAt: testDate,
    dateFrom: dateFrom ?? testDate,
    dateTo: dateFrom ?? testDate,
  );

  RelationshipEntry relationship({
    List<ContactChannel>? channels,
    DateTime? birthday,
  }) => RelationshipEntry(
    meta: meta('person-1'),
    data: RelationshipData(
      title: 'Anna',
      nickname: 'Sis',
      birthday: birthday,
      important: true,
      checkInCadenceDays: 7,
      contactChannels:
          channels ??
          const [
            ContactChannel(
              type: ContactChannelType.phone,
              value: '+49 170 555 12 34',
            ),
            ContactChannel(
              type: ContactChannelType.email,
              value: 'anna@example.com',
            ),
          ],
      status: RelationshipStatus.active(
        id: 'status-1',
        createdAt: testDate,
        utcOffset: 0,
      ),
    ),
  );

  CheckInEntry checkIn(
    String id,
    DateTime at, {
    CheckInSentiment? sentiment,
    List<String> topics = const [],
    String? payAttentionTo,
    String? avoid,
    String? narrative,
  }) => CheckInEntry(
    meta: meta(id, dateFrom: at),
    data: CheckInData(
      relationshipId: 'person-1',
      interactionType: CheckInInteractionType.call,
      sentiment: sentiment,
      topics: topics,
      payAttentionTo: payAttentionTo,
      avoid: avoid,
    ),
    entryText: narrative == null ? null : EntryText(plainText: narrative),
  );

  RelationshipCadenceDerivation derivation({
    RelationshipCadenceStatus status = RelationshipCadenceStatus.ok,
    DateTime? lastCheckInAt,
    DateTime? lastCheckInDay,
    DateTime? lastEvidenceAt,
  }) => (
    status: status,
    previousStatus: null,
    cadenceDays: 7,
    referenceAt: lastCheckInAt ?? testDate,
    lastCheckInAt: lastCheckInAt,
    lastCheckInDay:
        lastCheckInDay ??
        (lastCheckInAt == null ? null : relationshipCalendarDay(lastCheckInAt)),
    lastEvidenceAt: lastEvidenceAt ?? lastCheckInAt,
    lastEvidenceKey: null,
    dueDayUtc: DateTime.utc(2026, 8, 21),
    dueDayKey: '2026-08-21',
  );

  String render({
    List<CheckInEntry> checkIns = const [],
    List<Task> tasks = const [],
    AgentReportEntity? previousReport,
    List<RelationshipNudgeEntity> nudges = const [],
    RelationshipCadenceDerivation? d,
    RelationshipCadenceStatus? preTransitionStatus,
    List<RecalledObservation> observations = const [],
    List<ObservationDigestFact> observationDigests = const [],
    List<String> observationDigestMonthsNotShown = const [],
    Map<String, List<JournalEntity>> checkInEntries = const {},
    Map<String, String> imageDescriptions = const {},
    List<JournalEntity> timeline = const [],
    Map<String, String> eventRecaps = const {},
    DateTime? birthday,
    RelationshipEntry? person,
  }) => renderer.render(
    relationship: person ?? relationship(birthday: birthday),
    derivation: d ?? derivation(),
    checkIns: checkIns,
    linkedTasks: tasks,
    previousReport: previousReport,
    nudges: nudges,
    now: now,
    preTransitionStatus: preTransitionStatus,
    observations: observations,
    observationDigests: observationDigests,
    observationDigestMonthsNotShown: observationDigestMonthsNotShown,
    checkInEntries: checkInEntries,
    imageDescriptions: imageDescriptions,
    timelineEntries: timeline,
    eventRecaps: eventRecaps,
  );

  group('relationship goal', () {
    test('an important person carries the contact goal the user set', () {
      expect(
        render(),
        contains(
          'RELATIONSHIP GOAL (what the user set for this person):\n'
          '- stay in touch at least every 7 days, with reminders\n'
          '- status: active\n',
        ),
      );
    });

    test('reminders off and a dormant status are stated, not left out', () {
      final base = relationship();
      final facts = render(
        person: base.copyWith(
          data: base.data.copyWith(
            important: false,
            status: RelationshipStatus.dormant(
              id: 'status-2',
              createdAt: testDate,
              utcOffset: 0,
            ),
          ),
        ),
      );
      expect(facts, contains('- no contact goal: reminders are off'));
      expect(
        facts,
        contains('- status: dormant (kept, not currently nurtured)'),
      );
    });

    test('an archived person reads as closed', () {
      final base = relationship();
      final facts = render(
        person: base.copyWith(
          data: base.data.copyWith(
            status: RelationshipStatus.archived(
              id: 'status-3',
              createdAt: testDate,
              utcOffset: 0,
            ),
          ),
        ),
      );
      expect(facts, contains('- status: archived (closed)'));
      expect(
        facts,
        contains(
          '- stay in touch at least every 7 days; reminders paused while '
          'not active',
        ),
        reason: 'Phase A clears reminders for a person who is not active',
      );
      expect(facts, isNot(contains('with reminders')));
    });
  });

  group('older notes, condensed by month (ADR 0176)', () {
    test('the digests follow the notes they continue, newest month first, '
        'each on one line with how many notes it stands for', () {
      final facts = render(
        observationDigests: const [
          (month: '2026-06', notes: 14, text: 'Her name is Pip,\nnot Pim.'),
          (month: '2026-05', notes: 3, text: 'She moved to the north ridge.'),
        ],
      );

      expect(
        facts,
        contains(
          'YOUR OLDER NOTES, CONDENSED BY MONTH (newest first; the same '
          'status as your notes):\n'
          '- 2026-06 (14 notes): Her name is Pip, not Pim.\n'
          '- 2026-05 (3 notes): She moved to the north ridge.\n',
        ),
      );
      expect(
        facts.indexOf('YOUR OLDER NOTES'),
        greaterThan(facts.indexOf('YOUR OBSERVATIONS')),
      );
    });

    test('months with no room are counted, back to the oldest, and the '
        'recall is named', () {
      expect(
        render(
          observationDigestMonthsNotShown: const ['2026-03', '2025-11'],
        ),
        contains(
          '(Your notes of 2 more months are condensed and not shown, back '
          'to 2025-11. search_relationship_memory reads them.)',
        ),
      );
      expect(
        render(observationDigestMonthsNotShown: const ['2026-03']),
        contains('(Your notes of 1 more month are condensed and not shown'),
      );
    });

    test('says nothing of older notes while there are none', () {
      expect(render(), isNot(contains('YOUR OLDER NOTES')));
      expect(render(), isNot(contains('condensed and not shown')));
    });
  });

  test('descriptions are asked for the photos FACTS carry: every photo in '
      'a listed check-in and the newest timeline photos, nothing else', () {
    JournalEntity photo(String id, DateTime at) =>
        testImageEntry.copyWith(meta: meta(id, dateFrom: at));

    expect(
      relationshipFactsPhotoIds(
        {
          'ci-1': [
            photo('in-check-in', testDate),
            JournalEntity.journalEntry(meta: meta('comment')),
          ],
        },
        [
          for (var n = 0; n <= relationshipTimelineMediaLookback; n++)
            photo('line-$n', testDate.add(Duration(days: n))),
        ],
      ),
      {
        'in-check-in',
        // The oldest timeline photo is past the media window.
        for (var n = 1; n <= relationshipTimelineMediaLookback; n++) 'line-$n',
      },
    );
  });

  group('check-ins past the window (ADR 0175)', () {
    List<CheckInEntry> history(int count) => [
      for (var n = 0; n < count; n++)
        checkIn('ci-$n', DateTime(2026, 3, 2).add(Duration(days: 7 * n))),
    ];

    test('says how many are not listed and when the first was, so the '
        'agent knows there is more to recall', () {
      final facts = render(checkIns: history(13));

      expect(facts, contains('CHECK-INS (newest first, 10 of 13):'));
      expect(
        facts,
        contains(
          '(3 older check-ins are not listed, the first on 2026-03-02. '
          'search_relationship_memory reads them, by words or by period.)',
        ),
      );
      // After the listed check-ins, ahead of the next section.
      expect(
        facts.indexOf('3 older check-ins'),
        inExclusiveRange(
          facts.indexOf('checkInId=ci-3'),
          facts.indexOf('LINKED TASKS'),
        ),
      );
    });

    test('names a single older check-in in the singular', () {
      expect(
        render(checkIns: history(11)),
        contains('(1 older check-in is not listed, the first on 2026-03-02.'),
      );
    });

    test('says nothing while every check-in is listed', () {
      expect(render(checkIns: history(10)), isNot(contains('not listed')));
      expect(render(), isNot(contains('not listed')));
    });
  });

  group("the person's timeline (ADR 0138)", () {
    JournalEntity note(String id, DateTime at, String text, {bool? pinned}) =>
        JournalEntity.journalEntry(
          meta: meta(id, dateFrom: at).copyWith(starred: pinned),
          entryText: EntryText(plainText: text),
        );
    JournalEntity meeting(String id, DateTime at, {EventStatus? status}) =>
        JournalEntity.event(
          meta: meta(
            id,
            dateFrom: at,
          ).copyWith(dateTo: at.add(const Duration(hours: 2))),
          data: EventData(
            title: 'Coffee $id',
            stars: 0,
            status: status ?? EventStatus.planned,
          ),
        );

    String section(String facts, String heading) {
      final start = facts.indexOf(heading);
      expect(start, isNot(-1), reason: 'FACTS carry $heading');
      final rest = facts.substring(start);
      final next = RegExp(r'\n[A-Z][A-Z ]+[(:]').firstMatch(rest.substring(1));
      return next == null ? rest : rest.substring(0, next.start + 1);
    }

    test('an empty timeline says none in every section', () {
      final facts = render();
      expect(section(facts, 'NOTES ABOUT THE PERSON'), contains('- none'));
      expect(section(facts, 'VOICE NOTES AND PHOTOS'), contains('- none'));
      expect(section(facts, 'UPCOMING MEETINGS'), contains('- none'));
      expect(section(facts, 'PAST MEETINGS'), contains('- none'));
    });

    // ADR 0200: the cadence counts from the newest event that took place,
    // so CADENCE names it beside the last check-in.
    test('CADENCE names the newest event that took place as contact, and '
        'no event called off or still ahead', () {
      final facts = render(
        timeline: [
          meeting(
            'dinner',
            DateTime(2026, 8, 14, 19),
            status: EventStatus.completed,
          ),
          meeting(
            'skipped',
            DateTime(2026, 8, 15, 19),
            status: EventStatus.cancelled,
          ),
          meeting('ahead', DateTime(2026, 8, 17, 9)),
        ],
      );

      final cadence = section(facts, 'CADENCE');
      expect(cadence, contains('- lastMeeting: 2026-08-14 (time spent '));
      expect(cadence, contains('- daysSinceLastMeeting: 2'));
    });

    test('CADENCE names no last meeting when no event took place', () {
      expect(render(), isNot(contains('lastMeeting')));
    });

    test('a past meeting is listed as time spent together, with its own '
        'words and its AI recap, even with no check-in recorded', () {
      final dinner = meeting(
        'dinner',
        DateTime(2026, 8, 14, 19),
        status: EventStatus.completed,
      );
      final facts = render(
        timeline: [
          dinner.copyWith(
            entryText: const EntryText(plainText: 'Tried the new place.'),
          ),
        ],
        eventRecaps: {
          'dinner': 'Really nice event going out for dinner.',
        },
      );

      final past = section(facts, 'PAST MEETINGS');
      expect(
        past,
        contains(
          '- 2026-08-14 19:00 | Coffee dinner [completed]\n'
          '  note: Tried the new place.\n'
          '  recap: Really nice event going out for dinner.',
        ),
      );
      expect(
        section(facts, 'UPCOMING MEETINGS'),
        isNot(contains('Coffee dinner')),
      );
    });

    test('a meeting that did not take place is not time spent together', () {
      final facts = render(
        timeline: [
          for (final status in [
            EventStatus.cancelled,
            EventStatus.missed,
            EventStatus.postponed,
          ])
            meeting(status.name, DateTime(2026, 8, 10), status: status),
          meeting(
            'held',
            DateTime(2026, 8, 9),
            status: EventStatus.completed,
          ),
        ],
      );

      final past = section(facts, 'PAST MEETINGS');
      expect(past, contains('Coffee held [completed]'));
      expect(past, isNot(contains('Coffee cancelled')));
      expect(past, isNot(contains('Coffee missed')));
      expect(past, isNot(contains('Coffee postponed')));
    });

    test('past meetings run newest first, bounded, and a meeting without a '
        'recap or words is listed alone', () {
      final facts = render(
        timeline: [
          for (var i = 0; i < relationshipPastMeetingLookback + 2; i++)
            meeting('p$i', DateTime(2026, 7, 1 + i, 18)),
          meeting('ahead', now.add(const Duration(days: 1))),
        ],
      );

      final lines = section(
        facts,
        'PAST MEETINGS',
      ).split('\n').where((l) => l.trim().isNotEmpty).skip(1).toList();
      expect(lines.length, relationshipPastMeetingLookback);
      expect(lines.first, '- 2026-07-12 18:00 | Coffee p11 [planned]');
      expect(lines.every((l) => l.startsWith('- ')), isTrue);
      expect(lines.join('\n'), isNot(contains('Coffee ahead')));
      expect(lines.join('\n'), isNot(contains('Coffee p1 ')));
    });

    test('pinned notes lead, then the newest unpinned ones, each bounded', () {
      final facts = render(
        timeline: [
          note('n-old', DateTime(2026, 5), 'Prefers tea.'),
          note('n-new', DateTime(2026, 8, 10), 'Starts a new job Monday.'),
          note('n-pin', DateTime(2025), 'Met at uni.', pinned: true),
          for (var i = 0; i < relationshipNoteLookback + 3; i++)
            note('bulk-$i', DateTime(2026, 6, 1, i), 'bulk $i'),
        ],
      );

      final notes = section(facts, 'NOTES ABOUT THE PERSON');
      final lines = notes.split('\n').where((l) => l.startsWith('- '));
      expect(lines.first, '- pinned | 2025-01-01 | Met at uni.');
      expect(lines.elementAt(1), '- 2026-08-10 | Starts a new job Monday.');
      expect(lines.length, 1 + relationshipNoteLookback);
      expect(notes, isNot(contains('Prefers tea.')));
    });

    test('a voice note reads with its transcript and a photo with its '
        'description', () {
      final facts = render(
        timeline: [
          testAudioEntry.copyWith(
            meta: meta('voice', dateFrom: DateTime(2026, 8, 12, 19)),
            entryText: const EntryText(plainText: 'Wants a send-off.'),
          ),
          testImageEntry.copyWith(
            meta: meta('photo', dateFrom: DateTime(2026, 8, 11, 9)),
          ),
        ],
        imageDescriptions: {'photo': 'Two penguins on a sled.'},
      );

      final media = section(facts, 'VOICE NOTES AND PHOTOS');
      expect(media, contains('recording'));
      expect(media, contains('Wants a send-off.'));
      expect(media, contains('photo: Two penguins on a sled.'));
      expect(
        media.indexOf('Wants a send-off.'),
        lessThan(media.indexOf('Two penguins')),
        reason: 'newest first',
      );
    });

    test('only meetings ahead within the horizon are upcoming, soonest '
        'first', () {
      final facts = render(
        timeline: [
          meeting('past', now.subtract(const Duration(days: 1))),
          meeting('later', now.add(const Duration(days: 9))),
          meeting('soon', now.add(const Duration(days: 2))),
          meeting(
            'beyond',
            now.add(
              const Duration(days: relationshipUpcomingMeetingDays + 1),
            ),
          ),
        ],
      );

      final upcoming = section(facts, 'UPCOMING MEETINGS');
      expect(upcoming, contains('Coffee soon [planned]'));
      expect(
        upcoming.indexOf('Coffee soon'),
        lessThan(upcoming.indexOf('Coffee later')),
      );
      expect(upcoming, isNot(contains('Coffee past')));
      expect(upcoming, isNot(contains('Coffee beyond')));
    });

    test('at most the soonest few meetings go out, and the rest are counted '
        'rather than listed', () {
      const extra = 2;
      final facts = render(
        timeline: [
          for (var i = 0; i < relationshipUpcomingMeetingLookback + extra; i++)
            meeting('m$i', now.add(Duration(days: i + 1))),
        ],
      );

      final upcoming = section(facts, 'UPCOMING MEETINGS');
      final lines = upcoming.split('\n').where((l) => l.startsWith('- '));
      expect(lines.length, relationshipUpcomingMeetingLookback + 1);
      expect(upcoming, contains('Coffee m0 '));
      expect(upcoming, isNot(contains('Coffee m6 ')));
      expect(lines.last, '- and $extra later');
    });

    test('a meeting is placed by the instant its stored offset names: one '
        'an hour ahead on a clock three hours east of this one has already '
        'begun here', () {
      // The writer's wall clock reads an hour later than this device's,
      // and the writer sat three hours east of it: the instant it names is
      // two hours ago, in whatever zone the test runs.
      final stored = now.add(const Duration(hours: 1));
      final east = JournalEntity.event(
        meta: meta('east', dateFrom: stored).copyWith(
          dateTo: stored.add(const Duration(hours: 1)),
          utcOffset: now.timeZoneOffset.inMinutes + 180,
        ),
        data: const EventData(
          title: 'Coffee east',
          stars: 0,
          status: EventStatus.planned,
        ),
      );

      final upcoming = section(render(timeline: [east]), 'UPCOMING MEETINGS');

      expect(upcoming, isNot(contains('Coffee east')));
      expect(upcoming, contains('- none'));
    });
  });

  group('check-in entries', () {
    JournalEntity comment(String id, DateTime at, String text) =>
        testTextEntry.copyWith(
          meta: testTextEntry.meta.copyWith(id: id, dateFrom: at, dateTo: at),
          entryText: EntryText(plainText: text),
        );
    JournalEntity recording(String id, DateTime at, {String? transcript}) =>
        testAudioEntry.copyWith(
          meta: testAudioEntry.meta.copyWith(id: id, dateFrom: at, dateTo: at),
          data: testAudioEntry.data.copyWith(
            duration: const Duration(minutes: 1, seconds: 5),
          ),
          entryText: transcript == null
              ? null
              : EntryText(plainText: transcript),
        );
    JournalEntity photo(String id, DateTime at, {String? caption}) =>
        testImageEntry.copyWith(
          meta: testImageEntry.meta.copyWith(id: id, dateFrom: at, dateTo: at),
          entryText: caption == null ? null : EntryText(plainText: caption),
        );

    final at = DateTime(2026, 8, 14, 20);

    // Everything a check-in holds reaches the agent, in the order it was
    // added, after the text it was saved with — and a recording or photo
    // without words says so rather than reading as silence.
    test('follow the saved text, oldest first, each with its kind', () {
      final facts = render(
        checkIns: [checkIn('c-1', at, narrative: 'Call with Pip.')],
        checkInEntries: {
          'c-1': [
            recording(
              'r-1',
              at.add(const Duration(minutes: 1)),
              transcript: 'Pip is\nnervous about the launch.',
            ),
            comment('t-1', at.add(const Duration(minutes: 3)), 'Send krill.'),
            recording('r-2', at.add(const Duration(minutes: 4))),
            photo('p-1', at.add(const Duration(minutes: 5))),
            photo(
              'p-2',
              at.add(const Duration(minutes: 6)),
              caption: 'Pip at the launch pad.',
            ),
          ],
        },
      );

      expect(
        facts,
        contains(
          '  narrative: Call with Pip.\n'
          '  2026-08-14 20:01 recording (1:05): Pip is nervous about the '
          'launch.\n'
          '  2026-08-14 20:03 comment: Send krill.\n'
          '  2026-08-14 20:04 recording (1:05): transcript not available yet\n'
          '  2026-08-14 20:05 photo: no description yet\n'
          '  2026-08-14 20:06 photo: Pip at the launch pad.\n',
        ),
      );
    });

    // ADR 0062 Decision 2: the photo's description is its image analysis,
    // not only its own text — the analysis is a response of its own.
    test('a photo reads as its description, then any text of its own', () {
      final facts = render(
        checkIns: [checkIn('c-1', at)],
        checkInEntries: {
          'c-1': [
            photo('p-1', at.add(const Duration(minutes: 1))),
            photo(
              'p-2',
              at.add(const Duration(minutes: 2)),
              caption: 'For the newsletter.',
            ),
            photo('p-3', at.add(const Duration(minutes: 3))),
          ],
        },
        imageDescriptions: {
          'p-1': 'Pip at the launch pad.',
          'p-2': 'Frida holding a krill tin.',
        },
      );

      expect(
        facts,
        contains(
          '  2026-08-14 20:01 photo: Pip at the launch pad.\n'
          '  2026-08-14 20:02 photo: Frida holding a krill tin. · For the '
          'newsletter.\n'
          '  2026-08-14 20:03 photo: no description yet\n',
        ),
      );
    });

    test('are bounded, and the rest counted', () {
      final facts = render(
        checkIns: [checkIn('c-1', at)],
        checkInEntries: {
          'c-1': [
            for (var i = 0; i < relationshipCheckInEntryLookback + 3; i++)
              comment('t-$i', at.add(Duration(minutes: i)), 'Note $i.'),
          ],
        },
      );

      expect(facts, contains('comment: Note 0.'));
      expect(
        facts,
        isNot(contains('Note $relationshipCheckInEntryLookback.')),
      );
      expect(facts, contains('(3 later entries not shown)'));
    });
  });

  // Codex review on #4345: FACTS are authoritative, so a note that says a
  // name was misheard must be told to win over the misheard check-in.
  test("the agent's notes come back with corrections ranked above facts", () {
    final facts = render(
      observations: [
        makeTestRecalledObservation(
          'The user said "Vanja" was misheard;\nthe name is Wanja.',
          at: DateTime(2026, 8, 14, 20),
        ),
        makeTestRecalledObservation(
          'Pip dislikes long calls.',
          at: DateTime(2026, 8, 2, 9),
        ),
      ],
    );

    expect(
      facts,
      contains(
        'YOUR OBSERVATIONS (your private notes from earlier wakes, newest '
        'first). A correction the user made overrides what it corrects; '
        'any other note is context, not evidence:\n'
        '- 2026-08-14: The user said "Vanja" was misheard; the name is '
        'Wanja.\n'
        '- 2026-08-02: Pip dislikes long calls.\n',
      ),
    );
    expect(render(), contains('not evidence:\n- none\n'));
  });

  test('the baseline token is the only way to tell newly-lapsed from '
      'still-overdue (ADR 0059 Decision 3): rendered on a due cadence, and '
      'only when a baseline exists', () {
    final newly = render(
      d: derivation(status: RelationshipCadenceStatus.due),
      preTransitionStatus: RelationshipCadenceStatus.ok,
    );
    expect(newly, contains('lapse: newly lapsed'));

    final still = render(
      d: derivation(status: RelationshipCadenceStatus.due),
      preTransitionStatus: RelationshipCadenceStatus.due,
    );
    expect(still, contains('lapse: still overdue'));

    // No baseline (chat wake, first-ever evaluation) or an ok cadence:
    // no lapse line at all.
    final noBaseline = render(
      d: derivation(status: RelationshipCadenceStatus.due),
    );
    expect(noBaseline, isNot(contains('lapse:')));
    final okCadence = render(
      preTransitionStatus: RelationshipCadenceStatus.ok,
    );
    expect(okCadence, isNot(contains('lapse:')));
  });

  test('CONTACT CHANNELS NEVER REACH MODEL CONTEXT — the ADR 0041 §5 '
      'boundary, held even when the relationship carries them', () {
    final facts = render(
      checkIns: [checkIn('c-1', DateTime(2026, 8, 14))],
    );
    expect(facts, isNot(contains('+49 170 555 12 34')));
    expect(facts, isNot(contains('anna@example.com')));
    expect(facts.toLowerCase(), isNot(contains('phone')));
    expect(facts.toLowerCase(), isNot(contains('email')));
  });

  test('daysSinceLastCheckIn counts calendar days, so a spring-forward '
      'in between is not a day lost', () {
    // 47 hours apart across the night Berlin springs forward: two calendar
    // days. Floored hours made it one — on a host whose own zone switches
    // that night; correct everywhere, discriminating off UTC.
    final facts = renderer.render(
      relationship: relationship(),
      derivation: derivation(lastCheckInAt: DateTime(2026, 3, 28, 10)),
      checkIns: [checkIn('c-1', DateTime(2026, 3, 28, 10))],
      linkedTasks: const [],
      previousReport: null,
      nudges: const [],
      now: DateTime(2026, 3, 30, 10),
    );
    expect(facts, contains('daysSinceLastCheckIn: 2'));
  });

  test('a birthday reads as its month and day and how far off the next one '
      'is — counted for the model, not left to it', () {
    // The fixed clock reads Sun 16 Aug 2026.
    expect(
      render(birthday: DateTime(1990, 8, 20)),
      contains('- birthday: 08-20 (next in 4 days)'),
    );
    expect(
      render(birthday: DateTime(1985, 8, 16)),
      contains('- birthday: 08-16 (next in 0 days)'),
    );
    // Already past this year: the next is next year's.
    expect(
      render(birthday: DateTime(1990, 3, 14)),
      contains('- birthday: 03-14 (next in 210 days)'),
    );
    expect(render(), isNot(contains('birthday')));
  });

  test('the countdown counts calendar days, so a spring-forward between '
      'today and the birthday does not shorten it', () {
    // Europe's 2026 change falls on Sun 29 Mar: from Sat 28 Mar the 30th is
    // two calendar days away, though a local-midnight difference is 47 h.
    final facts = renderer.render(
      relationship: relationship(birthday: DateTime(1990, 3, 30)),
      derivation: derivation(),
      checkIns: const [],
      linkedTasks: const [],
      previousReport: null,
      nudges: const [],
      now: DateTime(2026, 3, 28, 12),
    );
    expect(facts, contains('- birthday: 03-30 (next in 2 days)'));
  });

  test('renders the person, cadence state and recency from the derivation', () {
    final facts = render(
      checkIns: [checkIn('c-1', DateTime(2026, 8, 14, 20))],
      d: derivation(lastCheckInAt: DateTime(2026, 8, 14, 20)),
    );
    expect(facts, contains('name: Anna'));
    expect(facts, contains('nickname: Sis'));
    expect(facts, contains('desiredIntervalDays: 7'));
    expect(facts, contains('status: ok'));
    expect(facts, contains('lastCheckIn: 2026-08-14'));
    expect(facts, contains('daysSinceLastCheckIn: 2'));
  });

  test("lastCheckIn is the check-in's calendar day, not its instant's — a "
      'check-in logged at 00:30 in Tokyo is the 18th on every device, '
      'though its instant falls on the 17th west of there', () {
    // The instant is read through the offset beside the entry, which a
    // touch from another zone moves; the day key is read off the stored
    // components and cannot be moved. Discriminates on any host west of
    // Tokyo, UTC runners included: `toLocal()` on the instant names the
    // 17th there and counts three days.
    final facts = renderer.render(
      relationship: relationship(),
      derivation: derivation(
        lastCheckInAt: DateTime.utc(2026, 8, 17, 15, 30),
        lastCheckInDay: DateTime.utc(2026, 8, 18),
      ),
      checkIns: [checkIn('c-1', DateTime(2026, 8, 18, 0, 30))],
      linkedTasks: const [],
      previousReport: null,
      nudges: const [],
      now: DateTime(2026, 8, 20, 10),
    );
    expect(facts, contains('lastCheckIn: 2026-08-18'));
    expect(facts, contains('daysSinceLastCheckIn: 2'));
  });

  test('check-ins render newest first, bounded to the lookback, with the '
      'user-set sentiment marked as such', () {
    final many = [
      for (var day = 1; day <= 14; day++)
        checkIn(
          'c-$day',
          DateTime(2026, 8, day),
          sentiment: CheckInSentiment.good,
          topics: ['topic-$day'],
        ),
    ];
    final facts = render(checkIns: many);
    expect(facts, contains('CHECK-INS (newest first, 10 of 14):'));
    expect(facts, contains('topic-14'));
    expect(facts, contains('checkInId=c-14'));
    expect(facts, isNot(contains('checkInId=c-4 |')));
    expect(
      facts,
      isNot(contains('topic-4')),
      reason: 'the 11th-newest check-in is outside the bounded window',
    );
    expect(facts, contains('sentiment(user-set)=good'));
  });

  test('the newest negative user rating bounds the health band', () {
    final facts = render(
      checkIns: [
        checkIn(
          'newest',
          DateTime(2026, 8, 14),
          sentiment: CheckInSentiment.difficult,
        ),
        checkIn(
          'older',
          DateTime(2026, 8, 13),
          sentiment: CheckInSentiment.good,
        ),
      ],
    );

    expect(
      facts,
      contains('HEALTH BAND CONSTRAINT (newest user-set sentiment=difficult)'),
    );
    expect(
      facts,
      contains('allowed health verdicts: needs attention, strained'),
    );
    expect(
      facts,
      contains('exact enum only in healthBand; never copy it into prose'),
    );
    expect(facts, isNot(contains('allowed FIELD VALUES: needsAttention')));
    expect(facts, contains('narrative cannot improve this constraint'));
  });

  test('the newest positive user rating bounds the health band upward', () {
    final facts = render(
      checkIns: [
        checkIn(
          'newest',
          DateTime(2026, 8, 14),
          sentiment: CheckInSentiment.delightful,
        ),
        checkIn(
          'older',
          DateTime(2026, 8, 13),
          sentiment: CheckInSentiment.good,
        ),
      ],
    );

    expect(
      facts,
      contains('HEALTH BAND CONSTRAINT (newest user-set sentiment=delightful)'),
    );
    expect(facts, contains('allowed health verdicts: thriving, steady\n'));
  });

  group('a positive newest rating keeps needs attention reachable', () {
    CheckInEntry good(String id, DateTime at) =>
        checkIn(id, at, sentiment: CheckInSentiment.good);

    test('when the cadence has lapsed', () {
      final facts = render(
        checkIns: [good('newest', DateTime(2026, 6, 2))],
        d: derivation(status: RelationshipCadenceStatus.due),
      );

      expect(
        facts,
        contains('allowed health verdicts: thriving, steady, needs attention'),
      );
    });

    test('when an older rating in the window was strained or difficult', () {
      final facts = render(
        checkIns: [
          good('newest', DateTime(2026, 8, 14)),
          checkIn(
            'hard',
            DateTime(2026, 7, 31),
            sentiment: CheckInSentiment.difficult,
          ),
        ],
      );

      expect(
        facts,
        contains('allowed health verdicts: thriving, steady, needs attention'),
      );
    });

    test('but not for a hard rating that fell out of the window', () {
      final facts = render(
        checkIns: [
          for (var day = 1; day <= relationshipCheckInLookback; day++)
            good('good-$day', DateTime(2026, 8, day + 1)),
          checkIn(
            'outside-window',
            DateTime(2026, 7, 31),
            sentiment: CheckInSentiment.strained,
          ),
        ],
      );

      expect(facts, contains('allowed health verdicts: thriving, steady\n'));
    });
  });

  test('an unrated check-in does not invent a health-band constraint', () {
    final facts = render(
      checkIns: [checkIn('unrated', DateTime(2026, 8, 14))],
    );

    expect(facts, isNot(contains('HEALTH BAND CONSTRAINT')));
  });

  test('an unrated newest check-in preserves the newest explicit rating', () {
    final facts = render(
      checkIns: [
        checkIn('unrated', DateTime(2026, 8, 14)),
        checkIn(
          'rated',
          DateTime(2026, 8, 13),
          sentiment: CheckInSentiment.strained,
        ),
      ],
    );

    expect(
      facts,
      contains('HEALTH BAND CONSTRAINT (newest user-set sentiment=strained)'),
    );
    expect(
      facts,
      contains('allowed health verdicts: needs attention, strained'),
    );
  });

  test('guidance fields and the narrative excerpt ride each check-in', () {
    final facts = render(
      checkIns: [
        checkIn(
          'c-1',
          DateTime(2026, 8, 14),
          payAttentionTo: 'her job interview on Friday',
          avoid: 'the inheritance topic',
          narrative: 'Long call about the move. ${'x' * 500}',
        ),
      ],
    );
    expect(facts, contains('payAttentionTo: her job interview on Friday'));
    expect(facts, contains('avoid: the inheritance topic'));
    expect(facts, contains('narrative: Long call about the move.'));
    expect(
      facts,
      contains('…'),
      reason: 'narratives are excerpted, never dumped wholesale',
    );
  });

  test('no check-ins: the tracking-start baseline is stated instead', () {
    final facts = render();
    expect(facts, contains('none recorded yet'));
    expect(facts, contains('2026-08-01'));
  });

  test('every task status renders under its plain-English name', () {
    TaskStatus statusOf(String kind) => switch (kind) {
      'open' => TaskStatus.open(id: 'ts', createdAt: testDate, utcOffset: 0),
      'groomed' => TaskStatus.groomed(
        id: 'ts',
        createdAt: testDate,
        utcOffset: 0,
      ),
      'blocked' => TaskStatus.blocked(
        id: 'ts',
        createdAt: testDate,
        utcOffset: 0,
        reason: 'waiting',
      ),
      'onHold' => TaskStatus.onHold(
        id: 'ts',
        createdAt: testDate,
        utcOffset: 0,
        reason: 'paused',
      ),
      'done' => TaskStatus.done(id: 'ts', createdAt: testDate, utcOffset: 0),
      _ => TaskStatus.rejected(id: 'ts', createdAt: testDate, utcOffset: 0),
    };
    Task task(String kind) => JournalEntity.task(
      meta: meta('task-$kind'),
      data: TaskData(
        status: statusOf(kind),
        dateFrom: testDate,
        dateTo: testDate,
        statusHistory: const [],
        title: 'Task $kind',
      ),
    ) as Task;
    final facts = render(
      tasks: [
        for (final kind in const [
          'open',
          'groomed',
          'blocked',
          'onHold',
          'done',
          'rejected',
        ])
          task(kind),
      ],
    );
    expect(facts, contains('Task open [open]'));
    expect(facts, contains('Task groomed [groomed]'));
    expect(facts, contains('Task blocked [blocked]'));
    expect(facts, contains('Task onHold [on hold]'));
    expect(facts, contains('Task done [done]'));
    expect(facts, contains('Task rejected [rejected]'));
  });

  test('linked tasks carry titles and statuses only', () {
    final task = JournalEntity.task(
      meta: meta('task-1'),
      data: TaskData(
        status: TaskStatus.inProgress(
          id: 'ts-1',
          createdAt: testDate,
          utcOffset: 0,
        ),
        dateFrom: testDate,
        dateTo: testDate,
        statusHistory: const [],
        title: 'Plan the birthday trip',
      ),
    ) as Task;
    final facts = render(tasks: [task]);
    expect(facts, contains('Plan the birthday trip [in progress]'));
  });

  test('a previous briefing renders with its date, and newer check-ins '
      'mark it stale', () {
    final report = AgentDomainEntity.agentReport(
      id: 'report-1',
      agentId: 'agent-1',
      scope: 'current',
      createdAt: DateTime(2026, 8, 10),
      vectorClock: null,
      content: 'full briefing',
      tldr: 'Things are steady with Anna.',
    ) as AgentReportEntity;
    final facts = render(
      checkIns: [checkIn('c-1', DateTime(2026, 8, 14))],
      previousReport: report,
      d: derivation(lastCheckInAt: DateTime(2026, 8, 14)),
    );
    expect(facts, contains('PREVIOUS BRIEFING (2026-08-10):'));
    expect(facts, contains('Things are steady with Anna.'));
    expect(facts, contains('BRIEFING IS STALE'));
  });

  test('a due cadence with no banner marks the nudge REQUIRED; a dismissal '
      'today invokes the quiet window instead', () {
    final due = render(
      d: derivation(status: RelationshipCadenceStatus.due),
    );
    expect(due, contains('a check-in nudge is REQUIRED'));

    final dismissed = AgentDomainEntity.relationshipNudge(
      id: 'ad-1',
      agentId: 'agent-1',
      status: NudgeStatus.dismissed,
      brief: const NudgeBrief(
        headline: 'Check in with Anna.',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'd',
      createdAt: testDate,
      updatedAt: testDate,
      vectorClock: null,
      dismissedAt: now.subtract(const Duration(hours: 2)),
    ) as RelationshipNudgeEntity;
    final quiet = render(
      d: derivation(status: RelationshipCadenceStatus.due),
      nudges: [dismissed],
    );
    expect(quiet, isNot(contains('REQUIRED')));
    expect(quiet, contains('quiet window'));
  });

  test('an active banner renders its adId and snooze state for the snooze '
      'tool', () {
    final active = AgentDomainEntity.relationshipNudge(
      id: 'ad-live',
      agentId: 'agent-1',
      status: NudgeStatus.active,
      brief: const NudgeBrief(
        headline: 'Call Anna.',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'd',
      createdAt: testDate,
      updatedAt: testDate,
      vectorClock: null,
      activatedAt: DateTime(2026, 8, 15),
    ) as RelationshipNudgeEntity;
    final facts = render(nudges: [active]);
    expect(facts, contains('adId=ad-live'));
    expect(facts, contains('"Call Anna."'));
  });

  // ADR 0063: a reminder the user tapped paused itself; FACTS must not read
  // that as the user putting it off.
  for (final (reason, line) in [
    (NudgeSnoozeReason.opened, 'opened by the user, paused until'),
    (NudgeSnoozeReason.chosen, 'snoozed until'),
    (null, 'snoozed until'),
  ]) {
    test('a paused banner says why it is quiet: $reason', () {
      final until = DateTime.utc(2099);
      final base = AgentDomainEntity.relationshipNudge(
        id: 'ad-live',
        agentId: 'agent-1',
        status: NudgeStatus.active,
        brief: const NudgeBrief(
          headline: 'Call Anna.',
          tone: NudgeTone.nudge,
          animation: NudgeBannerAnimation.steady,
        ),
        briefDigest: 'd',
        createdAt: testDate,
        updatedAt: testDate,
        vectorClock: null,
        activatedAt: DateTime(2026, 8, 15),
        snoozedUntil: until,
      ) as RelationshipNudgeEntity;
      final paused = base.copyWith(
        snoozeHistory: [
          NudgeSnooze(
            id: 'snooze-1',
            activation: base.activationCount,
            snoozedAt: testDate,
            snoozedUntil: until,
            duration: NudgeBannerSnoozeDuration.oneHour,
            durationMinutes: 60,
            utcOffsetMinutes: 0,
            reason: reason,
          ),
        ],
      );

      final facts = render(nudges: [paused]);

      expect(facts, contains('| $line ${until.toIso8601String()}'));
      if (reason != NudgeSnoozeReason.opened) {
        expect(facts, isNot(contains('opened by the user')));
      }
    });
  }

  // Codex review on #4356: the deadline in force came from a chosen snooze,
  // so the agent must read it as snoozed, not as opened.
  test('a newer opened pause that lost the deadline reads as snoozed', () {
    final chosenUntil = DateTime.utc(2099);
    final base = AgentDomainEntity.relationshipNudge(
      id: 'ad-live',
      agentId: 'agent-1',
      status: NudgeStatus.active,
      brief: const NudgeBrief(
        headline: 'Call Anna.',
        tone: NudgeTone.nudge,
        animation: NudgeBannerAnimation.steady,
      ),
      briefDigest: 'd',
      createdAt: testDate,
      updatedAt: testDate,
      vectorClock: null,
      activatedAt: DateTime(2026, 8, 15),
      snoozedUntil: chosenUntil,
    ) as RelationshipNudgeEntity;
    NudgeSnooze event(String id, DateTime until, NudgeSnoozeReason reason) =>
        NudgeSnooze(
          id: id,
          activation: base.activationCount,
          snoozedAt: testDate,
          snoozedUntil: until,
          duration: NudgeBannerSnoozeDuration.oneHour,
          durationMinutes: 60,
          utcOffsetMinutes: 0,
          reason: reason,
        );

    final facts = render(
      nudges: [
        base.copyWith(
          snoozeHistory: [
            event('chosen', chosenUntil, NudgeSnoozeReason.chosen),
            event('opened', DateTime.utc(2098), NudgeSnoozeReason.opened),
          ],
        ),
      ],
    );

    expect(facts, contains('| snoozed until ${chosenUntil.toIso8601String()}'));
    expect(facts, isNot(contains('opened by the user')));
  });
}
