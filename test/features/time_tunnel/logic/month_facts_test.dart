import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/agents/query/query_source_access.dart';
import 'package:lotti/features/time_tunnel/logic/month_facts.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_month.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

import '../../../test_data/test_data.dart';
import '../test_utils.dart';

void main() {
  final november = DateTime(2026, 11);

  JournalEntity entry(String id, {bool? private, String? categoryId}) =>
      testTextEntry.copyWith(
        meta: testTextEntry.meta.copyWith(
          id: id,
          private: private,
          categoryId: categoryId,
        ),
      );

  TunnelAbout person(String id, String name) => (
    filter: TunnelFilter(TunnelFilterKind.person, id),
    name: name,
    color: null,
  );

  TunnelMoment event(
    String id,
    int day, {
    String? body,
    bool byAgent = false,
    String? report,
    List<TunnelAbout> about = const [],
    double weight = 0.5,
  }) => TunnelMoment(
    id: id,
    at: DateTime(2026, 11, day),
    title: 'The $id',
    cue: 'An agent wrote this line.',
    weight: weight,
    body: body,
    isBodyByAgent: byAgent,
    about: about,
    report: report == null
        ? null
        : (
            document: TaskDocumentEntry(
              meta: testTextEntry.meta.copyWith(id: '$id-report'),
              data: const TaskDocumentData(title: ''),
            ),
            title: '',
            text: report,
          ),
  );

  TunnelMoment said(
    String id,
    int day, {
    String? subjectId,
    String name = '',
    JournalAudio? recording,
  }) => TunnelMoment(
    id: id,
    at: DateTime(2026, 11, day),
    title: '',
    cue: '',
    weight: 0,
    checkIn: TunnelCheckIn(
      kind: TunnelCheckInKind.person,
      name: name,
      subjectId: subjectId,
      path: '',
      summary: 'A summary.',
      ownWords: 'Words of $id.',
      recording: recording,
    ),
  );

  /// All that [month] is told from is there, and open but for [closed].
  QueryAccessSnapshot access(
    TunnelMonth month, {
    Set<String> closed = const {},
    Set<String> gone = const {},
    Map<String, CategoryDefinition> categories = const {},
    Map<String, String> categoryOf = const {},
  }) => QueryAccessSnapshot(
    // The user's own switch does not open a chapter to private entries.
    showPrivate: true,
    categories: categories,
    entries: {
      for (final id in monthFactIds(month))
        if (!gone.contains(id))
          id: entry(
            id,
            private: closed.contains(id),
            categoryId: categoryOf[id],
          ),
    },
  );

  TunnelMonth monthOf(List<TunnelMoment> moments) =>
      TunnelMonth(november, moments, const []);

  test('tells the memories from the first day to the last, with who was there '
      'and what the user confirmed or wrote about them', () {
    final month = monthOf([
      event('feast', 11, byAgent: true, body: 'A photo of a fish.'),
      event(
        'seals',
        5,
        report: 'Eleven\nseals.',
        about: [person('pebble', 'Pebble'), person('krill', 'Krill')],
      ),
      event('snow', 29, body: 'Wrong boots.'),
      said('talk', 6, subjectId: 'krill', name: 'Krill'),
      said('evening', 7),
      TunnelMoment(
        id: 'shelf',
        at: DateTime(2026, 11, 15),
        title: 'Ice shelf',
        cue: 'An agent wrote this line.',
        weight: 1,
        isSummary: true,
        summaryKind: TunnelCurrentKind.trip,
      ),
    ]);
    expect(monthFacts(month, access(month), time: const {}, withWords: true), [
      '- Thursday 5: Event: The seals, with Pebble, Krill. Eleven seals.',
      '- Friday 6: They said something about Krill. Words of talk.',
      '- Saturday 7: They said something. Words of evening.',
      // Nothing an agent wrote, which can be what is on a photo.
      '- Wednesday 11: Event: The feast',
      '- Sunday 15: Ended: Ice shelf',
      '- Sunday 29: Event: The snow. Wrong boots.',
    ]);
  });

  test('an imported post goes to no model, neither its words nor its id', () {
    final post = penguinPost('post', DateTime(2026, 11, 8));
    final month = monthOf([
      event('feast', 11),
      TunnelMoment(
        id: post.id,
        at: post.at,
        title: post.checkIn.words!,
        cue: '',
        weight: 0,
        checkIn: post.checkIn,
      ),
    ]);
    expect(month.others.single.id, 'post');
    expect(monthFactIds(month), {'feast'});
    expect(
      monthFacts(month, access(month), time: const {}, withWords: true).single,
      contains('The feast'),
    );
  });

  test('without words it is names and days alone', () {
    final month = monthOf([
      event('seals', 5, report: 'Eleven seals.'),
      said('evening', 7),
    ]);
    expect(monthFacts(month, access(month), time: const {}, withWords: false), [
      '- Thursday 5: Event: The seals',
      '- Saturday 7: They said something',
    ]);
  });

  test('leaves out what is private or gone, whatever the app shows', () {
    final recording = penguinRecording(
      'recording',
      DateTime(2026, 11, 9),
      'Hush.',
    );
    final month = monthOf([
      event(
        'seals',
        5,
        report: 'With Krill.',
        about: [person('pebble', 'Pebble'), person('krill', 'Krill')],
      ),
      event('feast', 11),
      event('snow', 29),
      said('goal', 6, subjectId: 'a-goal', name: 'A goal'),
      said('spoken', 9, recording: recording),
    ]);
    expect(
      monthFacts(
        month,
        access(
          month,
          closed: {'krill', 'feast', 'a-goal', 'recording', 'seals-report'},
          gone: {'snow'},
        ),
        time: const {},
        withWords: true,
      ),
      ['- Thursday 5: Event: The seals, with Pebble'],
    );
  });

  test('leaves out what was made quiet since the month was read', () {
    final month = monthOf([event('seals', 5), event('feast', 11)]);
    final open = access(month);
    open.entries['feast'] = open.entries['feast']!.copyWith(
      meta: open.entries['feast']!.meta.copyWith(
        memoryMark: MemoryMark.quiet,
      ),
    );
    expect(monthFacts(month, open, time: const {}, withWords: true), [
      '- Thursday 5: Event: The seals',
    ]);
  });

  test('leaves out private categories, their entries and their time', () {
    CategoryDefinition definition(String id, {required bool private}) =>
        categoryMindfulness.copyWith(
          id: id,
          name: id == 'colony' ? 'Colony' : 'Choir',
          private: private,
        );
    final month = monthOf(
      [event('seals', 5), event('feast', 11)],
    );
    expect(
      monthFacts(
        month,
        access(
          month,
          categories: {
            'hidden': definition('hidden', private: true),
            'colony': definition('colony', private: false),
            'choir': definition('choir', private: false),
          },
          categoryOf: {'seals': 'colony', 'feast': 'hidden'},
        ),
        time: const {'choir': 7200, 'hidden': 90000, 'colony': 36000},
        withWords: true,
      ),
      [
        '- Thursday 5: Event: The seals',
        '- Tracked time: Colony 10 h, Choir 2 h',
      ],
    );
  });

  test('of a full month it is told the strongest memories', () {
    final month = monthOf([
      for (var it = 0; it < 300; it++)
        event('event-$it', 1 + it % 28, weight: it / 300),
    ]);
    final facts = monthFacts(
      month,
      access(month),
      time: const {},
      withWords: true,
    );
    expect(facts, hasLength(40));
    expect(facts.where((it) => it.endsWith('event-299')), hasLength(1));
    expect(facts.where((it) => it.endsWith('event-259')), isEmpty);
  });

  test('a long text is cut', () {
    final month = monthOf([event('seals', 5, body: 'x' * 1000)]);
    expect(
      monthFacts(month, access(month), time: const {}, withWords: true).single,
      endsWith('x…'),
    );
  });

  test('the notes are what was typed and said, in order, but for private '
      'ones and those in a private category', () {
    JournalEntity note(
      String text,
      int day, {
      bool? private,
      String? categoryId,
    }) => testTextEntry.copyWith(
      meta: testTextEntry.meta.copyWith(
        id: text,
        dateFrom: DateTime(2026, 12, day),
        private: private,
        categoryId: categoryId,
      ),
      entryText: EntryText(plainText: text),
    );
    expect(
      monthNotes(
        [
          note('Second.', 3),
          note('Hush.', 1, private: true),
          note('First.', 2),
          note('Moved.', 3, categoryId: 'hidden'),
          note('  ', 4),
          testAudioEntryWithTranscripts.copyWith(
            meta: testAudioEntryWithTranscripts.meta.copyWith(
              dateFrom: DateTime(2026, 12, 5),
            ),
            entryText: null,
          ),
          testTask,
        ],
        QueryAccessSnapshot(
          showPrivate: true,
          categories: {
            'hidden': categoryMindfulness.copyWith(id: 'hidden', private: true),
            categoryMindfulness.id: categoryMindfulness.copyWith(
              private: false,
            ),
          },
          entries: const {},
        ),
      ),
      [
        'First.',
        'Second.',
        testAudioEntryWithTranscripts.data.transcripts!.last.transcript.trim(),
      ],
    );
  });
}
