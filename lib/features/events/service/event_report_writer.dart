import 'dart:math' as math;

import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/supported_language.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/agents/workflow/event_people_directory.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/services/skill_inference_runner.dart';
import 'package:lotti/features/ai/util/ai_error_utils.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/events/logic/event_report_draft.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/logic/services/metadata_service.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:uuid/uuid.dart';

/// What the user said or wrote about an event: a voice memo with its
/// transcript, or a note. A photo is neither, and no report tells what is on it.
typedef EventReportMaterial = ({
  String id,
  DateTime at,
  String text,
});

/// What an event has to write from, in the order it was said, how many of its
/// private entries are left out because its report is not private, and whether
/// it has a report with a text already, be it hidden as private.
typedef EventMaterial = ({
  List<EventReportMaterial> entries,
  int withheld,
  bool hasReport,
});

/// Why no report was written.
enum EventReportWriteProblem {
  /// No model is set up for the event's category.
  noModel,

  /// Nothing was recorded that the report does not tell already.
  nothingNew,

  /// The report was changed or closed while the model was writing.
  changed,

  /// The call or the storing failed.
  failed,
}

/// The report that was written, or why none was; `detail` is the provider's
/// own word on a failed call.
typedef EventReportWriteResult = ({
  String? documentId,
  EventReportWriteProblem? problem,
  String? detail,
});

/// Writes the report on an event from what the user says about it (ADR 0221),
/// and changes it by what they say while reading it.
///
/// Only the user starts it. Each call reads the event anew, asks the model
/// once, and stores the answer as the agent's version of the document, each
/// sentence with the entries it rests on.
class EventReportWriter {
  new({
    required this._runner,
    required this._documents,
    required this._journal,
    required this._resolveProfile,
    required this._logger,
  });

  final SkillInferenceRunner _runner;
  final TaskDocumentRepository _documents;
  final JournalRepository _journal;
  final Future<ResolvedProfile?> Function(String eventId) _resolveProfile;
  final DomainLogger _logger;

  /// What [event] has to write from. A private entry is left out of a report
  /// that is not private itself, as that would show what the entry hides: the
  /// report is as private as the event was when it was written first.
  /// While private entries are hidden in the app they are not counted either,
  /// as the count would say that they exist.
  Future<EventMaterial> materialOf(JournalEvent event) async {
    final held = await _journal.getLinkedEntities(linkedTo: event.meta.id);
    final linked = [
      for (final entry in held)
        if (entry.meta.deletedAt == null &&
            (entry is JournalAudio || entry is JournalEntry))
          if (_material(entry) case final material?)
            (isPrivate: entry.meta.private ?? false, material: material),
    ];
    final report = await _documents.reportOf(event.meta.id);
    final hasReport = report?.data.current != null;
    final isPrivate =
        (report == null ? event : _asPrivateAs(event, report)).meta.private ??
        false;
    final entries = [
      for (final it in linked)
        if (isPrivate || !it.isPrivate) it.material,
    ]..sort((a, b) => a.at.compareTo(b.at));
    return (
      entries: entries,
      withheld: linked.length - entries.length,
      hasReport: hasReport,
    );
  }

  /// Writes the report on [eventId] from the last thing the user said about it:
  /// it holds what they chose to say, and is about as long. The model does not
  /// see what else they recorded, so none of it can end up in there.
  Future<EventReportWriteResult> write(String eventId) => _guarded(eventId, (
    stored,
    profile,
  ) async {
    // One without a text yet is there already when storing that failed.
    final report = await _documents.reportOf(eventId);
    final event = report == null ? stored : _asPrivateAs(stored, report);
    final held = await materialOf(event);
    if (held.hasReport) return _problem(EventReportWriteProblem.changed);
    final material = held.entries;
    if (material.isEmpty) return _problem(EventReportWriteProblem.nothingNew);
    final said = [material.last];
    final people = await _people(event);
    final sources = _sources(event, people, said);
    final input = _versionInput();
    final answer = await _runner.writeEventReport(
      profile: profile,
      event: event,
      sources: [
        ..._rendered(sources, said: said),
        _languageLine(event, orElse: 'the same as in <said>'),
        'Length: ${_wordsFor(_words(said.single.text))} words at most.',
      ].join('\n\n'),
      output: _output(input),
    );
    final text = parseEventReport(answer, sources);
    if (text == null) return _problem(EventReportWriteProblem.failed);
    if (!await _mayStillShow(event, people, said)) {
      return _problem(EventReportWriteProblem.changed);
    }
    final document = await _documents.createReport(
      eventId: eventId,
      title: event.data.title,
    );
    if (document == null) return _problem(EventReportWriteProblem.failed);
    // The event can still be opened to others until the report is there, which
    // is then as open.
    if ((event.meta.private ?? false) && !(document.meta.private ?? false)) {
      return _problem(EventReportWriteProblem.changed);
    }
    return _store(
      document,
      text,
      base: null,
      overClosing: null,
      readIds: [for (final entry in material) entry.id],
      input: input,
    );
  });

  /// Works what the user said since into report [documentId]. A closed one is open
  /// again with that, until the user confirms the new version.
  ///
  /// That is what they want changed in it, or have to add; what they said before
  /// is there to be asked for. With [only], nothing but those entries is worked
  /// in, and the others stay for later.
  Future<EventReportWriteResult> addTo(
    String eventId,
    String documentId, {
    Set<String>? only,
  }) => _guarded(eventId, (stored, profile) async {
    final document = await _documents.document(documentId);
    final version = document == null
        ? null
        : await _documents.currentVersion(document);
    if (document == null || version == null) {
      return _problem(EventReportWriteProblem.changed);
    }
    final event = _asPrivateAs(stored, document);
    final read = version.data.sourceIds ?? const <String>[];
    final material = (await materialOf(event)).entries;
    final fresh = [
      for (final entry in material)
        if (!read.contains(entry.id) &&
            (only == null || only.contains(entry.id)))
          entry,
    ];
    if (fresh.isEmpty) return _problem(EventReportWriteProblem.nothingNew);
    final people = await _people(event);
    final used = [
      for (final entry in material)
        if (read.contains(entry.id)) entry,
      ...fresh,
    ];
    final sources = _sources(event, people, used);
    final input = _versionInput();
    final current = (
      markdown: version.data.markdown,
      passages: version.data.passages ?? const <DocumentPassage>[],
    );
    final length = _words(current.markdown);
    final told = fresh.fold(0, (sum, it) => sum + _words(it.text));
    final limit =
        'Length: the report has $length words now. Asked to be shorter, it has '
        '${length ~/ 2} at most, or fewer if they say so. Else it has '
        '${length + _wordsFor(told)} at most, and only gets longer by what '
        'they tell or ask for.';
    final answer = await _runner.writeEventReport(
      profile: profile,
      event: event,
      sources: [
        '<report>\n${numberedEventReport(current)}\n</report>',
        ..._rendered(sources, said: fresh),
        _languageLine(event, orElse: 'the same as in <report>'),
        limit,
      ].join('\n\n'),
      output: _output(input),
    );
    final text = parseEventReport(
      answer,
      sources,
      current: current,
    );
    if (text == null) return _problem(EventReportWriteProblem.failed);
    // The same text again is nothing the user should have to confirm.
    if (document.data.isClosed && text.markdown == current.markdown) {
      return _problem(EventReportWriteProblem.nothingNew);
    }
    if (!await _mayStillShow(event, people, used, document.id)) {
      return _problem(EventReportWriteProblem.changed);
    }
    return _store(
      document,
      text,
      base: version.id,
      overClosing: document.data.closing,
      readIds: [...read, for (final entry in fresh) entry.id],
      input: input,
    );
  });

  /// [event] as private as its report [document] is: one from before the event
  /// was private does not hide what is.
  static JournalEvent _asPrivateAs(
    JournalEvent event,
    TaskDocumentEntry document,
  ) => event.copyWith(
    meta: event.meta.copyWith(
      private:
          (event.meta.private ?? false) && (document.meta.private ?? false),
    ),
  );

  /// Whether what the model read of [event] may still stand in its report
  /// [documentId]: the call takes a while, and an entry or a person can be made private or
  /// deleted, or the event be opened to others, before the answer is there.
  Future<bool> _mayStillShow(
    JournalEvent event,
    Map<String, String> people,
    List<EventReportMaterial> material, [
    String? documentId,
  ]) async {
    final stored = await _journal.getJournalEntityById(event.meta.id);
    final document = documentId == null
        ? null
        : await _documents.document(documentId);
    if (stored is! JournalEvent || documentId != null && document == null) {
      return false;
    }
    final now = document == null ? stored : _asPrivateAs(stored, document);
    if ((event.meta.private ?? false) && !(now.meta.private ?? false)) {
      return false;
    }
    final readable = {
      for (final entry in (await materialOf(now)).entries) entry.id,
      ...(await _people(now)).keys,
    };
    return readable.containsAll([
      for (final entry in material) entry.id,
      ...people.keys,
    ]);
  }

  Future<EventReportWriteResult> _guarded(
    String eventId,
    Future<EventReportWriteResult> Function(JournalEvent, ResolvedProfile)
    write,
  ) async {
    try {
      final event = await _journal.getJournalEntityById(eventId);
      if (event is! JournalEvent) {
        return _problem(EventReportWriteProblem.failed);
      }
      final profile = await _resolveProfile(eventId);
      if (profile == null) return _problem(EventReportWriteProblem.noModel);
      return await write(event, profile);
    } catch (error, stackTrace) {
      _logger.error(
        LogDomain.ai,
        error,
        message: 'Failed to write the report about an event',
        stackTrace: stackTrace,
        subDomain: 'eventReportWriter',
      );
      return (
        documentId: null,
        problem: EventReportWriteProblem.failed,
        detail: AiErrorUtils.providerMessage(error),
      );
    }
  }

  Future<EventReportWriteResult> _store(
    TaskDocumentEntry document,
    EventReportText text, {
    required String? base,
    required TaskDocumentClosing? overClosing,
    required List<String> readIds,
    required String input,
  }) async {
    final result = await _documents.writeVersion(
      documentId: document.id,
      markdown: text.markdown,
      author: TaskDocumentAuthor.agent,
      baseVersionId: base,
      passages: text.passages,
      sourceIds: readIds,
      overClosing: overClosing,
      uuidV5Input: input,
    );
    return switch (result.status) {
      TaskDocumentWriteStatus.written => (
        documentId: document.id,
        problem: null,
        detail: null,
      ),
      TaskDocumentWriteStatus.stale || TaskDocumentWriteStatus.missing =>
        _problem(EventReportWriteProblem.changed),
      TaskDocumentWriteStatus.failed => _problem(
        EventReportWriteProblem.failed,
      ),
    };
  }

  /// The numbered sources of a call: the event's own facts first, so that a
  /// sentence on when it was and who was there names them.
  List<EventReportSource> _sources(
    JournalEvent event,
    Map<String, String> people,
    List<EventReportMaterial> material,
  ) => [
    (id: event.meta.id, text: _facts(event, people)),
    for (final entry in material)
      (id: entry.id, text: '${_time(entry.at)}:\n${entry.text}'),
  ];

  /// The names of who was at [event], by their ids, without those who are
  /// private where it is not.
  Future<Map<String, String>> _people(JournalEvent event) async {
    final ids = await eventPersonLinkSources(_journal, event.meta.id);
    final withheld = !(event.meta.private ?? false);
    return {
      if (ids.isNotEmpty)
        for (final person in await _journal.getJournalEntitiesByIds(ids))
          if (person is RelationshipEntry &&
              person.meta.deletedAt == null &&
              !(withheld && (person.meta.private ?? false)))
            person.meta.id: switch (person.data.nickname?.trim()) {
              final nickname? when nickname.isNotEmpty =>
                '${person.data.title} ($nickname)',
              _ => person.data.title,
            },
    };
  }

  String _facts(JournalEvent event, Map<String, String> people) {
    final names = people.values.toList()..sort();
    return [
      'The event itself: ${event.data.title}',
      'From ${_time(event.meta.dateFrom)} to ${_time(event.meta.dateTo)}',
      if (names.isNotEmpty) 'With: ${names.join(', ')}',
    ].join('\n');
  }

  static EventReportMaterial? _material(JournalEntity entry) {
    final words = entry.entryText?.plainText.trim() ?? '';
    final (at, text) = switch (entry) {
      JournalAudio(:final data) => (
        data.dateFrom,
        words.isEmpty
            ? data.transcripts?.lastOrNull?.transcript.trim() ?? ''
            : words,
      ),
      _ => (entry.meta.dateFrom, words),
    };
    return text.isEmpty ? null : (id: entry.meta.id, at: at, text: text);
  }

  /// How many words a report has at most that is made of [said] words: a few
  /// more than were said, and less and less of it the longer they talked.
  static int _wordsFor(int said) => math.min(said + 20, 50 + said ~/ 5);

  static int _words(String text) => RegExp(r'\S+').allMatches(text).length;

  static Iterable<String> _rendered(
    List<EventReportSource> sources, {
    required List<EventReportMaterial> said,
  }) => sources.indexed.map((it) {
    final (index, source) = it;
    final tag = said.any((entry) => entry.id == source.id) ? 'said' : 'source';
    return '<$tag number="${index + 1}">\n${source.text}\n</$tag>';
  });

  static String _languageLine(JournalEvent event, {required String orElse}) {
    final code = event.data.languageCode?.trim() ?? '';
    if (code.isEmpty) {
      return 'Language: $orElse';
    }
    return 'Language: ${SupportedLanguage.fromCode(code)?.name ?? code}';
  }

  /// The weekday helps with "on Sunday"; the names stay English, as the model
  /// writes them in the report's language.
  static String _time(DateTime time) =>
      '${_weekdays[time.weekday - 1]} '
      '${time.toIso8601String().substring(0, 16).replaceFirst('T', ' ')}';

  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static String _versionInput() => 'event-report|${const Uuid().v4()}';

  /// The version a call will be, known before it is stored so that the usage
  /// is attributed to it.
  static AiArtifactReference _output(String input) => AiArtifactReference(
    type: AiArtifactType.journalEntry,
    id: MetadataService.deterministicId(input),
  );

  static EventReportWriteResult _problem(EventReportWriteProblem problem) =>
      (documentId: null, problem: problem, detail: null);
}
