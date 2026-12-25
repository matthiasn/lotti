import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_link.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/goal_criterion.dart';
import 'package:lotti/classes/goal_data.dart';
import 'package:lotti/classes/goal_window.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/goals/model/goal_checkin_summary.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';
import 'package:lotti/features/time_tunnel/repository/tunnel_check_in_reader.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/entity_factories.dart';
import '../../../helpers/fallbacks.dart';
import '../../../helpers/real_journal_persistence.dart';
import '../../../mocks/mocks.dart';
import '../test_utils.dart';

final _from = DateTime(2025, 12, 23);
final _to = DateTime(2026, 12, 22);
final _day = DateTime(2026, 12, 16, 21);

Metadata _meta(String id, DateTime at, {MemoryMark? mark}) => Metadata(
  id: id,
  createdAt: at,
  updatedAt: at,
  dateFrom: at,
  dateTo: at,
  memoryMark: mark,
);

JournalEntity _goal(String id) => JournalEntity.goal(
  meta: _meta(id, DateTime(2026)),
  data: GoalData(
    title: 'Ice journal',
    statement: 'Write about the ice.',
    criteria: const GoalCriterion.habit(
      criterionId: 'c',
      habitId: 'h',
      targetCount: 5,
      window: GoalWindow.rollingDays(count: 7),
    ),
    specVersion: 1,
    specVersionId: '$id:spec-v1',
  ),
);

JournalEntity _typed(String id, DateTime at, String text) =>
    JournalEntity.journalEntry(
      meta: _meta(id, at),
      entryText: EntryText(plainText: text),
    );

CheckInEntry _met(
  String id,
  String personId,
  DateTime at, {
  String? text,
  CheckInSentiment? sentiment,
}) => JournalEntity.checkIn(
  meta: _meta(id, at),
  data: CheckInData(
    relationshipId: personId,
    interactionType: CheckInInteractionType.call,
    sentiment: sentiment,
  ),
  entryText: text == null ? null : EntryText(plainText: text),
) as CheckInEntry;

AiResponseEntry _line(String id, String oneLiner, DateTime at) {
  final entry = TestAiResponseFactory.create(
    id: id,
    type: AiResponseType.audioSummary,
    dateFrom: at,
  );
  return entry.copyWith(data: entry.data.copyWith(oneLiner: oneLiner));
}

Geolocation _located(DateTime at, double latitude) => Geolocation(
  createdAt: at,
  latitude: latitude,
  longitude: 30,
  geohashString: '',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(registerAllFallbackValues);

  final bench = RealJournalPersistence();
  late MockAgentRepository agents;
  late Map<String, AgentDomainEntity> stored;
  var links = 0;

  setUp(() async {
    await bench.setUp();
    agents = MockAgentRepository();
    stored = {};
    when(
      () => agents.getLinksToMultiple(any(), type: AgentLinkTypes.agentGoal),
    ).thenAnswer(
      (_) async => {
        'goal': [
          AgentLink.agentGoal(
            id: 'l',
            fromId: 'coach',
            toId: 'goal',
            createdAt: DateTime(2026),
            updatedAt: DateTime(2026),
            vectorClock: null,
          ),
        ],
      },
    );
    when(() => agents.getEntitiesByIds(any())).thenAnswer((invocation) async {
      final ids = invocation.positionalArguments.single as Iterable<String>;
      return {for (final id in ids) id: ?stored[id]};
    });
  });
  tearDown(bench.tearDown);

  Future<void> save(JournalEntity entity, {String? under}) async {
    await bench.journalDb.updateJournalEntity(entity);
    if (under == null) return;
    await bench.journalDb.upsertEntryLink(
      EntryLink.basic(
        id: 'link-${links++}',
        fromId: under,
        toId: entity.meta.id,
        createdAt: _day,
        updatedAt: _day,
        vectorClock: null,
      ),
    );
  }

  Future<Map<String, TunnelCheckInSource>> read({
    List<CheckInEntry> withPeople = const [],
    Map<String, String> names = const {},
  }) async {
    final all = await TunnelCheckInReader(
      db: bench.journalDb,
      agents: agents,
    ).read(from: _from, to: _to, withPeople: withPeople, names: names);
    final byId = {for (final source in all) source.id: source};
    // Each is there once.
    expect(all, hasLength(byId.length));
    return byId;
  }

  void coachWrote(String entryId, String happened) =>
      stored['goal_checkin_summary:coach:$entryId:payload'] =
          AgentDomainEntity.agentMessagePayload(
            id: 'goal_checkin_summary:coach:$entryId:payload',
            agentId: 'coach',
            createdAt: _day,
            vectorClock: null,
            content: GoalCheckInSummary(
              id: 'goal_checkin_summary:coach:$entryId',
              sourceEntryId: entryId,
              recordedAt: _day,
              whatHappened: happened,
            ).toContent(),
          );

  void plannerWrote(String dayId, String text) =>
      stored['day_agent_summary:$dayId'] = AgentDomainEntity.daySummary(
        id: 'day_agent_summary:$dayId',
        agentId: 'planner',
        dayId: dayId,
        text: text,
        createdAt: _day,
        updatedAt: _day,
        vectorClock: null,
      );

  test('an empty year has none', () async {
    expect(await read(), isEmpty);
  });

  group('on a goal', () {
    setUp(() => save(_goal('goal')));

    test(
      'are the recordings and the notes, with the way back to each',
      () async {
        await save(
          penguinRecording('spoken', _day, 'It snowed.', quote: 'It snowed.'),
          under: 'goal',
        );
        await save(_typed('note', _day, ' Too much krill. '), under: 'goal');
        await save(_typed('empty', _day, '  '), under: 'goal');
        await save(_typed('loose', _day, 'On no goal at all.'));

        final all = await read();
        expect(all.keys, unorderedEquals(['spoken', 'note']));
        final spoken = all['spoken']!.checkIn;
        expect(spoken.kind, TunnelCheckInKind.goal);
        expect(spoken.name, 'Ice journal');
        expect(spoken.subjectId, 'goal');
        expect(spoken.path, '/goals/details/coach/entries/spoken');
        expect(spoken.quote, 'It snowed.');
        expect(all['spoken']!.at, _day);
        final note = all['note']!.checkIn;
        expect(note.recording, isNull);
        expect(note.words, 'Too much krill.');
      },
    );

    test(
      'have the line of the recording, else what their coach noted',
      () async {
        for (final id in ['both', 'coached', 'plain']) {
          await save(penguinRecording(id, _day, 'All of it.'), under: 'goal');
        }
        await save(_line('old', 'An older line.', _day), under: 'both');
        await save(
          _line('new', 'The line.', _day.add(const Duration(hours: 1))),
          under: 'both',
        );
        coachWrote('both', 'What the coach noted.');
        coachWrote('coached', 'What the coach noted.');

        final all = await read();
        expect(all['both']!.checkIn.summary, 'The line.');
        expect(all['coached']!.checkIn.summary, 'What the coach noted.');
        expect(all['plain']!.checkIn.summary, isNull);
        expect(all['plain']!.checkIn.words, 'All of it.');
      },
    );

    test('lie on the day they are about, and only those of the year', () async {
      JournalAudio about(String id, DateTime madeAt, DateTime day) {
        final audio = penguinRecording(id, madeAt, 'All of it.');
        return audio.copyWith(
          data: audio.data.copyWith(referencedDay: day),
        );
      }

      await save(
        about('later', _day, DateTime(2026, 12, 13)),
        under: 'goal',
      );
      await save(
        about('before', DateTime(2025, 12, 24), DateTime(2025, 12, 20)),
        under: 'goal',
      );
      await save(
        penguinRecording('old', DateTime(2025, 6), 'Long ago.'),
        under: 'goal',
      );

      final all = await read();
      expect(all.keys, ['later']);
      expect(all['later']!.at, DateTime(2026, 12, 13, 12));
    });

    test('belong to one year where one ends an hour off midnight', () async {
      // In Europe the clocks changed between these two dates in one year, and
      // had not yet in the other.
      final edge = DateTime(2027, 10, 30).subtract(const Duration(days: 364));
      final day = DateTime(2026, 10, 30);
      final backfilled = penguinRecording('filed', _day, 'All of it.');
      await save(
        backfilled.copyWith(
          data: backfilled.data.copyWith(referencedDay: day),
        ),
        under: 'goal',
      );
      for (final (id, minutes) in [('late', 30), ('early', -30)]) {
        await save(
          _typed(id, edge.add(Duration(minutes: minutes)), 'A line.'),
          under: 'goal',
        );
      }
      for (final at in [day, DateTime(2026, 10, 29), DateTime(2026, 10, 31)]) {
        final date = at.toIso8601String().substring(0, 10);
        plannerWrote('dayplan-$date', 'About it.');
      }
      final reader = TunnelCheckInReader(db: bench.journalDb, agents: agents);
      Future<List<TunnelCheckInSource>> between(DateTime from, DateTime to) =>
          reader.read(
            from: from,
            to: to,
            withPeople: const [],
            names: const {},
          );

      const year = Duration(days: 364);
      final last = await between(edge, edge.add(year));
      final before = await between(edge.subtract(year), edge);
      for (final it in last) {
        expect(it.at.isBefore(edge), isFalse, reason: it.id);
      }
      for (final it in before) {
        expect(it.at.isBefore(edge), isTrue, reason: it.id);
      }
      expect(
        [
          for (final it in [...last, ...before]) it.id,
        ],
        unorderedEquals([
          'filed',
          'late',
          'early',
          'day_agent_summary:dayplan-2026-10-29',
          'day_agent_summary:dayplan-2026-10-30',
          'day_agent_summary:dayplan-2026-10-31',
        ]),
      );
    });

    test('carry the mark of the owner', () async {
      final audio = penguinRecording('spoken', _day, 'It snowed.');
      await save(
        audio.copyWith(
          meta: audio.meta.copyWith(memoryMark: MemoryMark.mattered),
        ),
        under: 'goal',
      );
      expect((await read())['spoken']!.mark, TunnelMark.mattered);
    });

    test('lead to the entry itself while the goal has no coach', () async {
      when(
        () => agents.getLinksToMultiple(any(), type: AgentLinkTypes.agentGoal),
      ).thenAnswer((_) async => {});
      await save(penguinRecording('spoken', _day, 'Yes.'), under: 'goal');
      expect((await read())['spoken']!.checkIn.path, '/journal/spoken');
    });

    test('filed under two goals are one light', () async {
      await save(_goal('second'));
      await save(penguinRecording('spoken', _day, 'Yes.'), under: 'goal');
      await save(penguinRecording('spoken', _day, 'Yes.'), under: 'second');
      expect(await read(), hasLength(1));
    });
  });

  group('with a person', () {
    test(
      'are those where something was said, the newest recording speaking for '
      'it',
      () async {
        final spoken = _met(
          'spoken',
          'flaps',
          _day,
          sentiment: CheckInSentiment.strained,
        );
        final typed = _met('typed', 'flaps', _day, text: 'He plays accordion.');
        // Its note is what the agent made of the recording.
        final filed = _met('filed', 'flaps', _day, text: 'Plans for the ice.');
        await save(
          penguinRecording('call', _day, 'He wants to see the ice shelf.'),
          under: 'filed',
        );
        // Nobody has written down what this one says.
        final unheard = _met('unheard', 'flaps', _day, text: 'A long walk.');
        await save(penguinRecording('walk', _day, ''), under: 'unheard');
        final ticked = _met('ticked', 'flaps', _day);
        final hidden = _met('hidden', 'secret', _day, text: 'Hush.');
        final old = _met('old', 'flaps', DateTime(2025, 6), text: 'Long ago.');
        for (final it in [
          spoken,
          typed,
          filed,
          unheard,
          ticked,
          hidden,
          old,
        ]) {
          await save(it);
        }
        await save(
          penguinRecording('first', _day, 'First try.'),
          under: 'spoken',
        );
        await save(
          penguinRecording(
            'second',
            _day.add(const Duration(minutes: 5)),
            'We did not agree about the shuttle.',
          ),
          under: 'spoken',
        );
        await save(_line('line', 'A hard talk.', _day), under: 'second');

        final all = await read(
          withPeople: [spoken, typed, filed, unheard, ticked, hidden, old],
          names: {'flaps': 'Sir Flaps-a-Lot'},
        );
        expect(
          all.keys,
          unorderedEquals(['spoken', 'typed', 'filed', 'unheard']),
        );
        final said = all['spoken']!;
        expect(said.personId, 'flaps');
        expect(said.sentiment, CheckInSentiment.strained);
        expect(said.checkIn.kind, TunnelCheckInKind.person);
        expect(said.checkIn.name, 'Sir Flaps-a-Lot');
        expect(said.checkIn.path, '/people/flaps/check-ins/spoken');
        expect(said.checkIn.subjectId, 'flaps');
        expect(said.checkIn.recording!.meta.id, 'second');
        expect(said.checkIn.ownWords, 'We did not agree about the shuttle.');
        expect(said.checkIn.summary, 'A hard talk.');
        expect(all['typed']!.checkIn.words, 'He plays accordion.');
        final call = all['filed']!.checkIn;
        expect(call.ownWords, 'He wants to see the ice shelf.');
        expect(call.summary, 'Plans for the ice.');
        final walk = all['unheard']!.checkIn;
        expect(walk.ownWords, 'A long walk.');
        expect(walk.summary, isNull);
      },
    );
  });

  group('about a day', () {
    test("have the owner's recording with the planner's summary, and lie on "
        'that day', () async {
      await save(
        penguinRecording('early', _day, 'The drill went well.'),
        under: 'dayplan-2026-12-16',
      );
      await save(
        penguinRecording(
          'late',
          _day.add(const Duration(hours: 5)),
          'Then soup.',
          quote: 'Then soup.',
        ),
        under: 'dayplan-2026-12-16',
      );
      plannerWrote('dayplan-2026-12-16', 'A drill, then soup.');

      final only = (await read()).values.single;
      // The one with a best moment speaks for the day.
      expect(only.id, 'late');
      expect(only.at, DateTime(2026, 12, 16, 20));
      expect(only.staysLight, isFalse);
      expect(only.checkIn.kind, TunnelCheckInKind.day);
      expect(only.checkIn.path, '/calendar/plan/2026-12-16');
      expect(only.checkIn.summary, 'A drill, then soup.');
      expect(only.checkIn.ownWords, 'Then soup.');
      expect(only.checkIn.canMark, isTrue);
    });

    test('that only the planner summed up stay a light that has no entry to '
        'mark', () async {
      plannerWrote('dayplan-2026-12-18', 'Airlock drill, then soup.');
      plannerWrote('dayplan-2026-12-17', '  ');

      final only = (await read()).values.single;
      expect(only.at, DateTime(2026, 12, 18, 20));
      expect(only.staysLight, isTrue);
      expect(only.checkIn.summary, 'Airlock drill, then soup.');
      expect(only.checkIn.recording, isNull);
      expect(only.checkIn.canMark, isFalse);
    });
  });

  test('know where they were said, unless that was on another day', () async {
    await save(_goal('goal'));
    final spoken = penguinRecording('spoken', _day, 'It snowed.');
    await save(
      spoken.copyWith(geolocation: _located(_day, 1)),
      under: 'goal',
    );
    // Said on the 16th about the 13th.
    await save(
      spoken.copyWith(
        meta: spoken.meta.copyWith(id: 'later'),
        data: spoken.data.copyWith(referencedDay: DateTime(2026, 12, 13)),
        geolocation: _located(_day, 2),
      ),
      under: 'goal',
    );
    await save(_typed('nowhere', _day, 'Too much krill.'), under: 'goal');
    await save(
      penguinRecording('day', _day, 'A long day.').copyWith(
        geolocation: _located(_day, 3),
      ),
      under: 'dayplan-2026-12-16',
    );
    // The recording says where a talk was, else the check-in itself.
    final call = _met('call', 'pebble', _day, text: 'She is well.');
    final visit = _met('visit', 'pebble', _day);
    await save(
      penguinRecording('memo', _day, 'We talked.').copyWith(
        geolocation: _located(_day, 5),
      ),
      under: 'visit',
    );

    final all = await read(
      withPeople: [
        call.copyWith(geolocation: _located(_day, 4)),
        visit.copyWith(geolocation: _located(_day, 6)),
      ],
      names: {'pebble': 'Pebble'},
    );
    expect(
      {for (final it in all.values) it.id: it.place?.latitude},
      {
        'spoken': 1,
        'later': null,
        'nowhere': null,
        'day': 3,
        'call': 4,
        'visit': 5,
      },
    );
  });

  test('reading asks for nothing to be written', () async {
    await save(_goal('goal'));
    await save(
      penguinRecording(
        'spoken',
        _day,
        'It snowed.',
      ).copyWith(entryText: const EntryText(plainText: 'It snowed.')),
      under: 'goal',
    );
    final before = await bench.journalDb.journalEntityById('spoken');
    await read();
    expect(await bench.journalDb.journalEntityById('spoken'), before);
    verify(
      () => agents.getLinksToMultiple(any(), type: any(named: 'type')),
    ).called(1);
    verify(() => agents.getEntitiesByIds(any())).called(greaterThan(0));
    verifyNoMoreInteractions(agents);
  });
}
