import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

/// The sealed chapters among the entries [linked] to each event, the newest
/// seal first, with the text each shows now.
Future<Map<String, List<TunnelChapter>>> readTunnelChapters(
  JournalDb db,
  Map<String, List<JournalEntity>> linked,
) async {
  final sealed = {
    for (final MapEntry(:key, :value) in linked.entries)
      if ([
            for (final entry in value)
              if (entry is TaskDocumentEntry && entry.data.seal != null) entry,
          ]
          case final chapters when chapters.isNotEmpty)
        key: chapters,
  };
  if (sealed.isEmpty) return const {};
  final texts = {
    for (final entry in await db.getJournalEntitiesForIdsUnordered({
      for (final chapters in sealed.values)
        for (final chapter in chapters) ?chapter.data.current?.id,
    }))
      if (entry is TaskDocumentVersionEntry)
        entry.meta.id: entry.data.markdown.trim(),
  };
  return {
    for (final MapEntry(:key, :value) in sealed.entries)
      key:
          [
            for (final chapter in value)
              if (texts[chapter.data.current?.id] case final text?
                  when text.isNotEmpty)
                (document: chapter, text: text),
          ]..sort((a, b) {
            final byDate = b.document.data.seal!.sealedAt.compareTo(
              a.document.data.seal!.sealedAt,
            );
            return byDate != 0
                ? byDate
                : a.document.meta.id.compareTo(b.document.meta.id);
          }),
  };
}

/// Reads all there is about one event, whenever it was: what was recorded on the
/// way to it, there, and since, each at its own date, and every sealed chapter
/// at the date it was sealed (ADR 0217).
class TunnelStoryReader {
  const new({required this._db, required this._photoOnDevice});

  final JournalDb _db;

  /// Where a photo is on this device, or null.
  final String? Function(JournalImage image) _photoOnDevice;

  /// The story of the event [eventId], or null when there is none to see.
  Future<TunnelStory?> read(String eventId) async {
    final event = (await _db.getJournalEntitiesForIdsUnordered({
      eventId,
    })).whereType<JournalEvent>().firstOrNull;
    if (event == null) return null;
    final linked = await _db.getBulkLinkedEntities({eventId});
    final entries = linked[eventId] ?? const <JournalEntity>[];
    final chapters = await readTunnelChapters(_db, linked);
    final lines = await _oneLiners({
      for (final entry in entries)
        if (entry is JournalAudio || entry is JournalImage) entry.meta.id,
    });
    final title = event.data.title;

    TunnelCheckInSource source(
      JournalEntity entry, {
      required TunnelCheckInKind kind,
      required DateTime at,
      String? summary,
      String? words,
      String? photoPath,
    }) => TunnelCheckInSource(
      id: entry.meta.id,
      at: at,
      photoPath: photoPath,
      checkIn: TunnelCheckIn(
        kind: kind,
        name: title,
        path: kind == TunnelCheckInKind.chapter
            ? '/events/$eventId/chapters/${entry.meta.id}'
            : '/events/$eventId/entries/${entry.meta.id}',
        summary: summary,
        ownWords: words,
        recording: entry is JournalAudio ? entry : null,
        canMark: false,
      ),
    );

    return (
      eventId: eventId,
      title: title,
      sources: [
        for (final (:document, :text)
            in chapters[eventId] ?? const <TunnelChapter>[])
          source(
            document,
            kind: TunnelCheckInKind.chapter,
            at: document.data.seal!.sealedAt.toLocal(),
            // Named only where that says more than the event does.
            summary: _text(document.data.title) == title.trim()
                ? null
                : _text(document.data.title),
            words: text,
          ),
        for (final entry in entries)
          if (entry is JournalAudio)
            source(
              entry,
              kind: TunnelCheckInKind.recording,
              at: entry.data.dateFrom,
              summary: lines[entry.meta.id],
              words: _text(entry.entryText?.plainText),
            )
          else if (entry is JournalImage)
            source(
              entry,
              kind: TunnelCheckInKind.photo,
              at: entry.data.capturedAt,
              summary: lines[entry.meta.id],
              words: _text(entry.entryText?.plainText),
              photoPath: _photoOnDevice(entry),
            )
          // One that only tracks time says nothing.
          else if (entry is JournalEntry &&
              _text(entry.entryText?.plainText) != null)
            source(
              entry,
              kind: TunnelCheckInKind.note,
              at: entry.meta.dateFrom,
              words: _text(entry.entryText?.plainText),
            ),
      ],
    );
  }

  /// The one line the newest analysis or summary of each of [ids] has.
  Future<Map<String, String>> _oneLiners(Set<String> ids) async {
    final linked = await _db.getBulkLinkedEntities(ids);
    return {
      for (final MapEntry(:key, :value) in linked.entries)
        if (([
                  for (final entry in value)
                    if (entry is AiResponseEntry &&
                        (entry.data.type == AiResponseType.audioSummary ||
                            entry.data.type == AiResponseType.imageAnalysis))
                      entry,
                ]..sort((a, b) => b.meta.dateFrom.compareTo(a.meta.dateFrom)))
                .firstOrNull
                ?.data
                .oneLiner
            case final line? when line.trim().isNotEmpty)
          key: line.trim(),
    };
  }

  static String? _text(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
