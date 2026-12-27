import 'package:collection/collection.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/agents/query/query_source_access.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_depth.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_month.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

/// The most memories the biographer is told about; the strongest come first.
const int _mostMemories = 40;

/// How much of what was written or said about one memory it is told.
const int _mostLetters = 700;

/// How many categories the time is given for.
const int _mostTimes = 6;

/// The entries [month] is told from, whose access has to be read before
/// [monthFacts].
Set<String> monthFactIds(TunnelMonth month) => {
  for (final it in _memoriesOf(month)) ...[
    it.id,
    ?it.report?.document.meta.id,
    ?it.checkIn?.recording?.meta.id,
    ?it.checkIn?.subjectId,
    for (final about in it.about) about.filter.id,
  ],
};

/// Whether [id] may be told: an entry, or a category. [access] decides without
/// the user's switch, and a memory made quiet is not told either.
bool isOpenToBiographer(String id, QueryAccessSnapshot access) {
  final open = _withoutPrivate(access);
  return access.categories.containsKey(id)
      ? open.allowsCategory(id)
      : switch (open.entries[id]) {
          final entry? =>
            open.allowsEntry(entry) &&
                entry.meta.memoryMark != MemoryMark.quiet,
          null => false,
        };
}

/// What the biographer knows about [month]: one line for each memory, in order,
/// and where the time went, from the seconds of each category in [time].
///
/// What was written or said about a memory at the time is in here only
/// [withWords]. It helps to ask a good question, but a chapter is made of what
/// the user says now, and a model that sees the rest works it in.
///
/// A chapter is not private, so [access] decides without the user's switch:
/// nothing private is in here, nor anything of a private category or with a
/// private person. Quiet memories are not in a [TunnelMonth] at all. What an
/// agent wrote about an event is left out, as it may tell what is on a photo;
/// the report the user confirmed is theirs.
List<String> monthFacts(
  TunnelMonth month,
  QueryAccessSnapshot access, {
  required Map<String, int> time,
  required bool withWords,
}) {
  bool allows(String id) => isOpenToBiographer(id, access);
  // A check-in is about its goal or its person and its recording as a whole.
  bool isOpen(TunnelMoment it) => [
    it.id,
    ?it.checkIn?.subjectId,
    ?it.checkIn?.recording?.meta.id,
  ].every(allows);

  final memories = _memoriesOf(month)
      .where(isOpen)
      .sorted((a, b) => tunnelMomentRank(b).compareTo(tunnelMomentRank(a)))
      .take(_mostMemories)
      .sortedBy((it) => it.at);
  String told(TunnelMoment it) {
    final people = [
      for (final about in it.about)
        if (about.filter.kind == TunnelFilterKind.person &&
            allows(about.filter.id))
          about.name,
    ].join(', ');
    final report = it.report;
    final (what, words) = switch (it.checkIn) {
      final checkIn? => (
        checkIn.subjectId == null
            ? 'They said something'
            : 'They said something about ${checkIn.name}',
        checkIn.quote ?? checkIn.ownWords ?? checkIn.summary,
      ),
      null when it.isSummary => ('Ended: ${it.title}', null),
      null => (
        [
          'Event: ${it.title}',
          if (people.isNotEmpty) 'with $people',
        ].join(', '),
        report != null && allows(report.document.meta.id)
            ? report.text
            : it.isBodyByAgent
            ? null
            : it.body,
      ),
    };
    return [
      '- ${monthDay(it.at)}: $what',
      if (withWords && words != null && words.trim().isNotEmpty) _short(words),
    ].join('. ');
  }

  final times = time.entries
      .where((it) => allows(it.key))
      .sorted((a, b) => b.value.compareTo(a.value))
      .take(_mostTimes)
      .map(
        (it) =>
            '${access.categories[it.key]!.name} '
            '${(it.value / 3600).round()} h',
      );
  return [
    for (final it in memories) told(it),
    if (times.isNotEmpty) '- Tracked time: ${times.join(', ')}',
  ];
}

/// [access] as it is while nothing private shows.
QueryAccessSnapshot _withoutPrivate(QueryAccessSnapshot access) =>
    QueryAccessSnapshot(
      showPrivate: false,
      categories: access.categories,
      entries: access.entries,
      lockdown: access.lockdown,
    );

/// What the user wrote or said about the month themselves, in order. What is
/// private stays out, as in [monthFacts], also by its category.
List<String> monthNotes(
  Iterable<JournalEntity> linked,
  QueryAccessSnapshot access,
) => [
  for (final it in linked.sortedBy((it) => it.meta.dateFrom))
    if ((it is JournalEntry || it is JournalAudio) &&
        _withoutPrivate(access).allowsEntry(it))
      if (_wordsOf(it) case final words when words.isNotEmpty) words,
];

String _wordsOf(JournalEntity note) {
  final words = note.entryText?.plainText.trim() ?? '';
  return words.isEmpty && note is JournalAudio
      ? note.data.transcripts?.lastOrNull?.transcript.trim() ?? ''
      : words;
}

/// A person's summary is an agent's account of how things are now, and imported
/// posts go to no model: they hold what other people are called and said.
Iterable<TunnelMoment> _memoriesOf(TunnelMonth month) => [
  ?month.hero,
  ...month.events,
  ?month.ended,
  ?month.voice,
  ...month.others,
].where((it) => !it.isPerson && it.checkIn?.isPost != true);

String _short(String words) {
  final line = words.replaceAll(RegExp(r'\s+'), ' ').trim();
  return line.length <= _mostLetters
      ? line
      : '${line.substring(0, _mostLetters)}…';
}

/// The weekday helps with "on Sunday". The names stay English: the model writes
/// them in the chapter's language.
String monthDay(DateTime day) => '${_weekdays[day.weekday - 1]} ${day.day}';

const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
