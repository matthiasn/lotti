import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/supported_language.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/agents/workflow/event_people_directory.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/ai/services/skill_inference_runner.dart';
import 'package:lotti/features/ai/util/ai_error_utils.dart';
import 'package:lotti/features/ai/util/image_ai_responses.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/events/logic/chapter_draft.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/logic/services/metadata_service.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:uuid/uuid.dart';

/// Something recorded at an event that has words a chapter can be written
/// from: a voice memo with its transcript, a note, a photo with a caption or
/// an analysis. `isSpoken` tells a voice memo or note from a photo.
typedef ChapterMaterial = ({
  String id,
  DateTime at,
  DateTime createdAt,
  bool isSpoken,
  String text,
});

/// What an event has to write from, in the order it happened, and how many of
/// its private entries are left out because the event itself is not private.
typedef EventMaterial = ({List<ChapterMaterial> entries, int withheld});

/// Why no chapter was written.
enum ChapterWriteProblem {
  /// No model is set up for the event's category.
  noModel,

  /// Nothing was recorded that a chapter does not tell already.
  nothingNew,

  /// The chapter was changed or sealed while the model was writing.
  changed,

  /// The call or the storing failed.
  failed,
}

/// The chapter that was written, or why none was; `detail` is the provider's
/// own word on a failed call.
typedef ChapterWriteResult = ({
  String? documentId,
  ChapterWriteProblem? problem,
  String? detail,
});

/// Writes the chapters about an event from what the user recorded there
/// (ADR 0217), and works later recordings into one that is not sealed yet.
///
/// Only the user starts it. Each call reads the event anew, asks the model
/// once, and stores the answer as the agent's version of the document, each
/// sentence with the entries it rests on. A sealed chapter is never written to;
/// what was recorded since goes into a chapter of its own.
class ChapterWriter {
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

  /// What [event] has to write from. A private entry is left out of an event
  /// that is not private itself, as its chapter would show what the entry hides.
  Future<EventMaterial> materialOf(JournalEvent event) async {
    final linked = [
      for (final entry in await _journal.getLinkedEntities(
        linkedTo: event.meta.id,
      ))
        if (entry.meta.deletedAt == null &&
            (entry is JournalAudio ||
                entry is JournalEntry ||
                entry is JournalImage))
          entry,
    ];
    final isPrivate = event.meta.private ?? false;
    final readable = [
      for (final entry in linked)
        if (isPrivate || !(entry.meta.private ?? false)) entry,
    ];
    final analyses = await fetchAiResponsesForImages(
      getBulkLinkedEntities: _journal.getBulkLinkedEntities,
      linkedEntities: readable,
    );
    final entries = [
      for (final entry in readable) ?_material(entry, analyses[entry.meta.id]),
    ]..sort((a, b) => a.at.compareTo(b.at));
    return (entries: entries, withheld: linked.length - readable.length);
  }

  /// Writes a new chapter about [eventId] from everything its [earlier] ones,
  /// all sealed, were not written from.
  Future<ChapterWriteResult> write(
    String eventId, {
    List<TaskDocumentEntry> earlier = const [],
  }) => _guarded(eventId, (event, profile) async {
    final isPrivate = event.meta.private ?? false;
    final told = <TaskDocumentVersionData>[];
    final read = <String>{};
    for (final chapter in earlier) {
      final version = (await _documents.currentVersion(chapter))?.data;
      if (version == null) continue;
      read.addAll(version.sourceIds ?? const []);
      // One written while the event was private stays out, as its sources do.
      if (isPrivate || !(chapter.meta.private ?? false)) told.add(version);
    }
    final fresh = await _unread(event, read);
    if (fresh.isEmpty) return _problem(ChapterWriteProblem.nothingNew);
    final sources = await _sources(event, fresh);
    final input = _versionInput();
    final answer = await _runner.writeEventChapter(
      profile: profile,
      event: event,
      sources: [
        _languageLine(event),
        for (final version in told) _earlier(version.markdown),
        ..._rendered(sources),
      ].join('\n\n'),
      output: _output(input),
    );
    final text = parseChapter(answer, sources);
    if (text == null) return _problem(ChapterWriteProblem.failed);
    final document = await _documents.create(
      taskId: eventId,
      title: event.data.title,
    );
    if (document == null) return _problem(ChapterWriteProblem.failed);
    final result = await _store(
      document,
      text,
      base: null,
      readIds: [for (final entry in fresh) entry.id],
      input: input,
    );
    if (result.problem != null) await _documents.delete(document.id);
    return result;
  });

  /// Works what was recorded since into the unsealed chapter [documentId].
  Future<ChapterWriteResult> addTo(String eventId, String documentId) =>
      _guarded(eventId, (stored, profile) async {
        final document = await _documents.document(documentId);
        final version = document == null
            ? null
            : await _documents.currentVersion(document);
        if (document == null || version == null || document.data.seal != null) {
          return _problem(ChapterWriteProblem.changed);
        }
        // A chapter from before the event was private does not hide what is.
        final event = stored.copyWith(
          meta: stored.meta.copyWith(
            private:
                (stored.meta.private ?? false) &&
                (document.meta.private ?? false),
          ),
        );
        final read = version.data.sourceIds ?? const <String>[];
        final fresh = await _unread(event, {
          ...read,
          // What another chapter tells is not told again in this one.
          for (final other in await _documents.forTask(eventId))
            if (other.id != documentId)
              ...?(await _documents.currentVersion(other))?.data.sourceIds,
        });
        if (fresh.isEmpty) return _problem(ChapterWriteProblem.nothingNew);
        final sources = await _sources(event, fresh);
        final input = _versionInput();
        final current = (
          markdown: version.data.markdown,
          passages: version.data.passages ?? const <DocumentPassage>[],
        );
        final answer = await _runner.writeEventChapter(
          profile: profile,
          event: event,
          sources: [
            _languageLine(event),
            '<chapter>\n${numberedChapter(current)}\n</chapter>',
            ..._rendered(sources),
          ].join('\n\n'),
          output: _output(input),
        );
        final text = reviseChapter(current, answer, sources);
        if (text == null) return _problem(ChapterWriteProblem.failed);
        return _store(
          document,
          text,
          base: version.id,
          readIds: [...read, for (final entry in fresh) entry.id],
          input: input,
        );
      });

  Future<ChapterWriteResult> _guarded(
    String eventId,
    Future<ChapterWriteResult> Function(JournalEvent, ResolvedProfile) write,
  ) async {
    try {
      final event = await _journal.getJournalEntityById(eventId);
      if (event is! JournalEvent) return _problem(ChapterWriteProblem.failed);
      final profile = await _resolveProfile(eventId);
      if (profile == null) return _problem(ChapterWriteProblem.noModel);
      return await write(event, profile);
    } catch (error, stackTrace) {
      _logger.error(
        LogDomain.ai,
        error,
        message: 'Failed to write the chapter about an event',
        stackTrace: stackTrace,
        subDomain: 'chapterWriter',
      );
      return (
        documentId: null,
        problem: ChapterWriteProblem.failed,
        detail: AiErrorUtils.providerMessage(error),
      );
    }
  }

  Future<ChapterWriteResult> _store(
    TaskDocumentEntry document,
    ChapterText text, {
    required String? base,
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
      uuidV5Input: input,
    );
    return switch (result.status) {
      TaskDocumentWriteStatus.written => (
        documentId: document.id,
        problem: null,
        detail: null,
      ),
      TaskDocumentWriteStatus.stale ||
      TaskDocumentWriteStatus.missing => _problem(ChapterWriteProblem.changed),
      TaskDocumentWriteStatus.failed => _problem(ChapterWriteProblem.failed),
    };
  }

  Future<List<ChapterMaterial>> _unread(
    JournalEvent event,
    Set<String> read,
  ) async => [
    for (final entry in (await materialOf(event)).entries)
      if (!read.contains(entry.id)) entry,
  ];

  /// The numbered sources of a call: the event's own facts first, so that a
  /// sentence on when it was and who was there names them.
  Future<List<ChapterSource>> _sources(
    JournalEvent event,
    List<ChapterMaterial> material,
  ) async => [
    (id: event.meta.id, text: await _facts(event)),
    for (final entry in material) (id: entry.id, text: entry.text),
  ];

  Future<String> _facts(JournalEvent event) async {
    final personIds = await eventPersonLinkSources(_journal, event.meta.id);
    final withheld = !(event.meta.private ?? false);
    final names = [
      if (personIds.isNotEmpty)
        for (final person in await _journal.getJournalEntitiesByIds(personIds))
          if (person is RelationshipEntry &&
              person.meta.deletedAt == null &&
              !(withheld && (person.meta.private ?? false)))
            if (person.data.nickname?.trim() case final nickname?
                when nickname.isNotEmpty)
              '${person.data.title} ($nickname)'
            else
              person.data.title,
    ]..sort();
    return [
      'The event itself: ${event.data.title}',
      'From ${_time(event.meta.dateFrom)} to ${_time(event.meta.dateTo)}',
      if (names.isNotEmpty) 'With: ${names.join(', ')}',
    ].join('\n');
  }

  static ChapterMaterial? _material(
    JournalEntity entry,
    List<AiResponseEntry>? responses,
  ) {
    final words = entry.entryText?.plainText.trim() ?? '';
    final (kind, at, text) = switch (entry) {
      JournalAudio(:final data) => (
        'Voice memo',
        data.dateFrom,
        words.isEmpty
            ? data.transcripts?.lastOrNull?.transcript.trim() ?? ''
            : words,
      ),
      JournalImage(:final data) => (
        'Photo',
        data.gpsTimestamp?.toLocal() ?? data.capturedAt,
        [
          if (words.isNotEmpty) 'Caption: $words',
          if (_seen(responses) case final seen?) 'It shows: $seen',
        ].join('\n'),
      ),
      _ => ('Note', entry.meta.dateFrom, words),
    };
    if (text.isEmpty) return null;
    return (
      id: entry.meta.id,
      at: at,
      createdAt: entry.meta.createdAt,
      isSpoken: entry is! JournalImage,
      text: '$kind, ${_time(at)}:\n$text',
    );
  }

  /// What the newest analysis of a photo saw in it, in short where it says so.
  static String? _seen(List<AiResponseEntry>? responses) {
    final data = responses
        ?.where((it) => it.data.type == AiResponseType.imageAnalysis)
        .lastOrNull
        ?.data;
    return [
      data?.tldr,
      data?.oneLiner,
      data?.response,
    ].map((it) => it?.trim() ?? '').where((it) => it.isNotEmpty).firstOrNull;
  }

  static Iterable<String> _rendered(List<ChapterSource> sources) =>
      sources.indexed.map(
        (it) => '<source number="${it.$1 + 1}">\n${it.$2.text}\n</source>',
      );

  static String _languageLine(JournalEvent event) {
    final code = event.data.languageCode?.trim() ?? '';
    if (code.isEmpty) {
      return 'Language: the one the voice memos are spoken in, else the one '
          'the notes are written in.';
    }
    return 'Language: ${SupportedLanguage.fromCode(code)?.name ?? code}';
  }

  /// The weekday helps with "on Sunday"; the names stay English, as the model
  /// writes them in the chapter's language.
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

  static String _earlier(String markdown) =>
      '<earlier_chapter note="already told, do not tell it again">\n'
      '$markdown\n</earlier_chapter>';

  static String _versionInput() => 'event-chapter|${const Uuid().v4()}';

  /// The version a call will be, known before it is stored so that the usage
  /// is attributed to it.
  static AiArtifactReference _output(String input) => AiArtifactReference(
    type: AiArtifactType.journalEntry,
    id: MetadataService.deterministicId(input),
  );

  static ChapterWriteResult _problem(ChapterWriteProblem problem) =>
      (documentId: null, problem: problem, detail: null);
}
