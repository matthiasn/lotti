import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/agents/tools/event_tool_definitions.dart';
import 'package:lotti/features/agents/workflow/event_duration_evidence.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks/mocks.dart';
import '../test_utils.dart';

void main() {
  // A birthday on Saturday the 19th, recapped the evening after.
  final recapAt = DateTime(2026, 12, 20, 21);
  final correctionAt = DateTime(2026, 12, 21, 9);
  const recap = "Pip's birthday was on Saturday the 19th. The cake was huge.";
  const timedRecap =
      "Pip's birthday on Saturday the 19th went from three to "
      'half past six.';
  const correction =
      'Actually, it started half an hour before the first photo and lasted '
      'a little longer.';

  final photos = [
    DateTime(2026, 12, 19, 15, 4, 31),
    DateTime(2026, 12, 19, 16, 40),
    DateTime(2026, 12, 19, 18, 12),
  ];

  EventDurationEvidence evidence({
    Map<DateTime, String>? memos,
    List<DateTime>? photoTimes,
    ({DateTime start, DateTime end})? current,
    List<EventDurationProposal> earlier = const [],
  }) => EventDurationEvidence(
    recordings: [
      for (final MapEntry(:key, :value) in (memos ?? {recapAt: recap}).entries)
        (at: key, text: value),
    ],
    photoTimes: photoTimes ?? photos,
    current: current,
    earlier: earlier,
  );

  Map<String, dynamic> call({
    String start = '2026-12-19T15:00',
    String end = '2026-12-19T18:15',
    String firstDay = '2026-12-19',
    String? lastDay,
    String dateQuote = 'on Saturday the 19th',
    String? startQuote,
    String? endQuote,
    String rationale = 'From the first to the last photo of the party.',
  }) => {
    'startTime': start,
    'endTime': end,
    'firstDay': firstDay,
    'lastDay': lastDay ?? firstDay,
    'dateQuote': dateQuote,
    'startQuote': ?startQuote,
    'endQuote': ?endQuote,
    'rationale': rationale,
  };

  EventDurationProposal earlier({
    String start = '2026-12-19T15:00',
    String end = '2026-12-19T18:15',
    DateTime? statedAt,
    bool pending = true,
  }) => (
    start: DateTime.parse(start),
    end: DateTime.parse(end),
    statedAt: statedAt,
    pending: pending,
  );

  group('the date gate', () {
    test('no suggestion when no recording names the date', () {
      final result = evidence(
        memos: {recapAt: 'The cake was huge and everyone sang.'},
      ).assess(call());

      expect(result.args, isNull);
      expect(result.refusal, contains('no voice memo of this event says'));
      expect(result.refusal, contains('when a memo was recorded is not when'));
    });

    test('nor when the event has photos but no recording', () {
      expect(evidence(memos: {}).assess(call()).args, isNull);
    });

    test('nor when the model leaves the date quote empty', () {
      expect(evidence().assess(call(dateQuote: '  ')).args, isNull);
    });

    test("the day a recap was recorded is not the event's", () {
      // Photos from the evening of the recording, which the memo names no
      // time on.
      final result = evidence(
        photoTimes: [
          DateTime(2026, 12, 20, 19),
          DateTime(2026, 12, 20, 20),
        ],
      ).assess(call(start: '2026-12-20T19:00', end: '2026-12-20T20:00'));

      expect(result.args, isNull);
      expect(result.refusal, contains('outside the days the recording names'));
    });
  });

  group('a time the recording states', () {
    test('is taken as stated, without any photo', () {
      final result =
          evidence(
            memos: {recapAt: timedRecap},
            photoTimes: [],
          ).assess(
            call(
              end: '2026-12-19T18:30',
              startQuote: 'From   three',
              endQuote: 'half past six',
              rationale: ' You said three to half past six. ',
            ),
          );

      expect(result.refusal, isNull);
      expect(result.args, {
        'startTime': '2026-12-19T15:00:00.000',
        'endTime': '2026-12-19T18:30:00.000',
        'rationale': 'You said three to half past six.',
        'statedAt': recapAt.toIso8601String(),
      });
    });

    test('counts from the newest recording that says it', () {
      for (final memos in [
        {recapAt: timedRecap, correctionAt: timedRecap},
        {correctionAt: timedRecap, recapAt: timedRecap},
      ]) {
        final result = evidence(memos: memos).assess(
          call(
            end: '2026-12-19T18:30',
            startQuote: 'from three',
            endQuote: 'half past six',
          ),
        );

        expect(result.args?['statedAt'], correctionAt.toIso8601String());
      }
    });

    test('is refused when no recording says it', () {
      final result = evidence(
        photoTimes: [],
      ).assess(call(startQuote: 'from three', endQuote: 'half past six'));

      expect(result.args, isNull);
      expect(result.refusal, contains('says "startQuote"'));
    });

    test('may give one end while a photo gives the other', () {
      final result = evidence(
        memos: {recapAt: timedRecap},
      ).assess(call(startQuote: 'from three'));

      expect(result.args?['statedAt'], recapAt.toIso8601String());
    });
  });

  group('photo evidence', () {
    test('photos with a GPS time on the named day carry a suggestion', () {
      final result = evidence().assess(call());

      expect(result.refusal, isNull);
      expect(result.args, {
        'startTime': '2026-12-19T15:00:00.000',
        'endTime': '2026-12-19T18:15:00.000',
        'rationale': 'From the first to the last photo of the party.',
      });
    });

    test('an end no trusted photo is near is refused', () {
      final result = evidence().assess(call(end: '2026-12-19T19:30'));

      expect(result.args, isNull);
      expect(result.refusal, contains('isTimestampFromGps: true'));
    });

    test('photos of the days after do not extend the event', () {
      final evidenceWithLater = evidence(
        photoTimes: [...photos, DateTime(2026, 12, 22, 11)],
      );

      expect(
        evidenceWithLater.assess(call(end: '2026-12-22T11:00')).refusal,
        contains('do not extend the event'),
      );
      expect(evidenceWithLater.assess(call()).refusal, isNull);
    });

    test('a party may run into the night, but not into the next day', () {
      final night = evidence(
        photoTimes: [
          DateTime(2026, 12, 19, 21),
          DateTime(2026, 12, 20, 1, 30),
          DateTime(2026, 12, 20, 10),
        ],
      );

      expect(
        night
            .assess(call(start: '2026-12-19T21:00', end: '2026-12-20T01:30'))
            .refusal,
        isNull,
      );
      expect(
        night
            .assess(call(start: '2026-12-19T21:00', end: '2026-12-20T10:00'))
            .args,
        isNull,
      );
    });

    test('nor may it begin after the last named day', () {
      final result = evidence(
        photoTimes: [DateTime(2026, 12, 20, 1), DateTime(2026, 12, 20, 4)],
      ).assess(call(start: '2026-12-20T01:00', end: '2026-12-20T04:00'));

      expect(result.refusal, contains('do not extend the event'));
    });

    test('a range of days the recording names is taken as one', () {
      final result =
          evidence(
            memos: {recapAt: 'We were at the lake from the 19th to the 21st.'},
            photoTimes: [
              DateTime(2026, 12, 19, 10),
              DateTime(2026, 12, 21, 16),
            ],
          ).assess(
            call(
              start: '2026-12-19T10:00',
              end: '2026-12-21T16:00',
              lastDay: '2026-12-21',
              dateQuote: 'from the 19th to the 21st',
            ),
          );

      expect(result.refusal, isNull);
    });

    test('one photo, or a burst, shows a moment and not a duration', () {
      for (final times in [
        [DateTime(2026, 12, 19, 15, 10)],
        [DateTime(2026, 12, 19, 15, 10), DateTime(2026, 12, 19, 15, 11)],
      ]) {
        expect(
          evidence(
            photoTimes: times,
          ).assess(call(end: '2026-12-19T15:20')).refusal,
          contains('show a moment'),
        );
      }
    });

    test('no trusted photo, no photo suggestion', () {
      expect(evidence(photoTimes: []).assess(call()).args, isNull);
    });
  });

  group('precedence', () {
    test('a later recording replaces a photo suggestion, pending or '
        'decided', () {
      for (final pending in [true, false]) {
        final result =
            evidence(
              memos: {recapAt: recap, correctionAt: correction},
              current: pending
                  ? null
                  : (
                      start: DateTime(2026, 12, 19, 15),
                      end: DateTime(2026, 12, 19, 18, 15),
                    ),
              earlier: [earlier(pending: pending)],
            ).assess(
              call(
                start: '2026-12-19T14:34',
                end: '2026-12-19T18:45',
                startQuote: 'half an hour before the first photo',
                endQuote: 'lasted a little longer',
              ),
            );

        expect(result.refusal, isNull);
        expect(result.args?['startTime'], '2026-12-19T14:34:00.000');
        expect(result.args?['statedAt'], correctionAt.toIso8601String());
      }
    });

    test('photos never replace what the user stated or decided', () {
      for (final before in [
        earlier(start: '2026-12-19T14:00', statedAt: recapAt),
        earlier(start: '2026-12-19T14:00', statedAt: recapAt, pending: false),
        earlier(start: '2026-12-19T14:00', pending: false),
      ]) {
        final result = evidence(earlier: [before]).assess(call());

        expect(result.args, isNull);
        expect(result.refusal, contains('Only a recording made after that'));
      }
    });

    test('an older statement does not replace a newer one', () {
      EventDurationEvidence stated(DateTime at) => evidence(
        memos: {recapAt: timedRecap, correctionAt: correction},
        earlier: [earlier(start: '2026-12-19T14:34', statedAt: at)],
      );
      final older = call(startQuote: 'from three', endQuote: 'half past six');

      expect(stated(correctionAt).assess(older).args, isNull);
      expect(stated(recapAt).assess(older).args, isNull);
    });

    test('more photos may replace a photo suggestion still pending, but the '
        'same one is not made twice', () {
      final fewerPhotos = earlier(end: '2026-12-19T16:40');

      expect(evidence(earlier: [fewerPhotos]).assess(call()).refusal, isNull);
      expect(
        evidence(earlier: [earlier()])
            .assess(call(start: '2026-12-19T15:04', end: '2026-12-19T18:12'))
            .refusal,
        contains('already has this time, or it awaits'),
      );
    });

    test('an event without a duration does not already have a short one', () {
      final created = DateTime(2026, 12, 19, 15, 15);
      final result = evidence(
        photoTimes: [
          DateTime(2026, 12, 19, 15),
          DateTime(2026, 12, 19, 15, 30),
        ],
        current: (start: created, end: created),
      ).assess(call(end: '2026-12-19T15:30'));

      expect(result.refusal, isNull);
    });

    test('the time the event already has is not suggested', () {
      final result = evidence(
        current: (
          start: DateTime(2026, 12, 19, 15),
          end: DateTime(2026, 12, 19, 18, 20),
        ),
      ).assess(call());

      expect(result.refusal, contains('already has this time'));
    });
  });

  test('missing, zoned or reversed times and an empty rationale are '
      'refused', () {
    for (final (args, message) in [
      (<String, dynamic>{}, 'are required'),
      (call(start: '2026-12-19T15:00Z'), 'are required'),
      (call(end: '2026-12-19'), 'are required'),
      (call(firstDay: 'Saturday'), 'are required'),
      (call(end: '2026-12-19T15:00'), 'must be after'),
      (call(rationale: ' '), '"rationale" is required'),
    ]) {
      final result = evidence().assess(args);
      expect(result.args, isNull);
      expect(result.refusal, contains(message));
    }
  });

  group('load', () {
    const agentId = 'agent-1';
    const eventId = 'event-1';
    late MockJournalRepository journalRepository;
    late MockAgentRepository agentRepository;

    Metadata meta(String id, {DateTime? deletedAt}) => Metadata(
      id: id,
      createdAt: recapAt,
      updatedAt: recapAt,
      dateFrom: recapAt,
      dateTo: recapAt,
      deletedAt: deletedAt,
    );

    JournalEntity photo(String id, {DateTime? gps, DateTime? deletedAt}) =>
        JournalEntity.journalImage(
          meta: meta(id, deletedAt: deletedAt),
          data: ImageData(
            // A camera-roll time on the day, whether taken or only saved.
            capturedAt: DateTime(2026, 12, 19, 17),
            imageId: id,
            imageFile: '$id.jpg',
            imageDirectory: '/images/',
            gpsTimestamp: gps,
          ),
        );

    JournalEntity memo(String id, String? text) => JournalEntity.journalAudio(
      meta: meta(id),
      data: AudioData(
        dateFrom: recapAt,
        dateTo: recapAt,
        audioFile: '$id.m4a',
        audioDirectory: '/audio/',
        duration: const Duration(seconds: 30),
      ),
      entryText: text == null ? null : EntryText(plainText: text),
    );

    ChangeItem item({
      String toolName = EventAgentToolNames.suggestEventDuration,
      ChangeItemStatus status = ChangeItemStatus.pending,
    }) => ChangeItem(
      toolName: toolName,
      args: {
        'startTime': '2026-12-19T15:00:00.000',
        'endTime': '2026-12-19T18:15:00.000',
        'rationale': 'x',
        'statedAt': recapAt.toIso8601String(),
      },
      humanSummary: 'x',
      status: status,
    );

    setUp(() {
      journalRepository = MockJournalRepository();
      agentRepository = MockAgentRepository();
      when(() => journalRepository.getJournalEntityById(eventId)).thenAnswer(
        (_) async => JournalEntity.event(
          meta: meta(eventId),
          data: const EventData(
            title: 'Birthday',
            stars: 0,
            status: EventStatus.completed,
          ),
        ),
      );
      when(
        () => journalRepository.getLinkedEntities(linkedTo: eventId),
      ).thenAnswer(
        (_) async => [
          photo('camera', gps: DateTime.utc(2026, 12, 19, 14, 4)),
          // A screenshot, a picture saved from a chat, and a photo imported
          // before GPS times were read: no satellite time, so no evidence.
          photo('screenshot'),
          photo('IMG-20261219-WA0007'),
          photo(
            'deleted',
            gps: DateTime.utc(2026, 12, 19, 20),
            deletedAt: recapAt,
          ),
          memo('memo', recap),
          memo('untranscribed', null),
        ],
      );
      when(
        () => agentRepository.getPendingChangeSets(
          agentId,
          taskId: eventId,
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => [
          makeTestChangeSet(
            id: 'set-1',
            taskId: eventId,
            items: [
              item(toolName: EventAgentToolNames.suggestNote),
              item(status: ChangeItemStatus.confirmed),
              item(),
            ],
          ),
        ],
      );
      when(
        () => agentRepository.getChangeDecisions(
          agentId,
          taskId: eventId,
          limit: any(named: 'limit'),
        ),
      ).thenAnswer(
        (_) async => [
          for (final verdict in [
            ChangeDecisionVerdict.rejected,
            ChangeDecisionVerdict.retracted,
          ])
            AgentDomainEntity.changeDecision(
              id: verdict.name,
              agentId: agentId,
              changeSetId: 'set-0',
              itemIndex: 0,
              toolName: EventAgentToolNames.suggestEventDuration,
              verdict: verdict,
              taskId: eventId,
              args: const {'startTime': '2026-12-19T12:00:00.000'},
              createdAt: recapAt,
              vectorClock: null,
            ) as ChangeDecisionEntity,
        ],
      );
    });

    Future<EventDurationEvidence> load() => EventDurationEvidence.load(
      journalRepository: journalRepository,
      agentRepository: agentRepository,
      agentId: agentId,
      eventId: eventId,
    );

    test('only a photo with a GPS time counts, in local time', () async {
      final loaded = await load();

      expect(loaded.photoTimes, [
        DateTime.utc(2026, 12, 19, 14, 4).toLocal(),
      ]);
      expect(loaded.photoTimes.single.isUtc, isFalse);
    });

    test('reads the transcribed memos and the time the event has', () async {
      final loaded = await load();

      expect(loaded.recordings, [(at: recapAt, text: recap)]);
      expect(loaded.current, (start: recapAt, end: recapAt));
    });

    test('earlier suggestions are the pending and the decided ones, and only '
        'the pending one can be replaced', () async {
      final loaded = await load();

      expect(loaded.earlier, [
        (
          start: DateTime(2026, 12, 19, 15),
          end: DateTime(2026, 12, 19, 18, 15),
          statedAt: recapAt,
          pending: true,
        ),
        (
          start: DateTime(2026, 12, 19, 12),
          end: null,
          statedAt: null,
          pending: false,
        ),
      ]);
      expect(loaded.pendingItems.single.key, 'set-1:2');
    });
  });
}
