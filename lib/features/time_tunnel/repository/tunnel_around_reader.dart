import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_check_in.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_sources.dart';
import 'package:lotti/features/time_tunnel/model/tunnel_year.dart';

/// The closed report among the entries [linked] to each event, with the text the
/// user confirmed last. What was written after that is theirs to confirm first.
Future<Map<String, TunnelReport>> readTunnelReports(
  JournalDb db,
  Map<String, List<JournalEntity>> linked,
) async {
  final closed = {
    for (final MapEntry(:key, :value) in linked.entries)
      // Of two, which a device can hold for a moment, the newer one.
      key:
          ?([
                for (final entry in value)
                  if (entry is TaskDocumentEntry && entry.data.closing != null)
                    entry,
              ]..sort((a, b) => b.meta.createdAt.compareTo(a.meta.createdAt)))
              .firstOrNull,
  };
  if (closed.isEmpty) return const {};
  final texts = {
    for (final entry in await db.getJournalEntitiesForIdsUnordered({
      for (final report in closed.values) report.data.closing!.versionId,
    }))
      if (entry is TaskDocumentVersionEntry)
        entry.meta.id: entry.data.markdown.trim(),
  };
  return {
    for (final MapEntry(:key, value: report) in closed.entries)
      if (texts[report.data.closing!.versionId] case final text?
          when text.isNotEmpty)
        key: (
          document: report,
          title: await _confirmedTitle(db, report),
          text: text,
        ),
  };
}

/// The title of [report] as it was closed: a version names one only when it
/// brought it.
Future<String> _confirmedTitle(JournalDb db, TaskDocumentEntry report) async {
  final shown = report.data.title.trim();
  if (report.data.isClosed) return shown;
  final versions = await db.getTaskDocumentVersions(report.meta.id);
  final closed = versions.indexWhere(
    (version) => version.meta.id == report.data.closing!.versionId,
  );
  if (closed < 0 ||
      versions.take(closed).every((it) => it.data.title == null)) {
    return shown;
  }
  return versions
          .skip(closed)
          .map((it) => it.data.title)
          .nonNulls
          .firstOrNull
          ?.trim() ??
      '';
}

/// Reads all there is about one event, whenever it was: what was recorded on the
/// way to it, there, and since, each at its own date, and its report at the date it
/// was closed (ADR 0217).
class TunnelAroundReader {
  const new({required this._db, required this._photoOnDevice});

  final JournalDb _db;

  /// Where a photo is on this device, or null.
  final String? Function(JournalImage image) _photoOnDevice;

  /// What there is about the event [eventId], or null when there is none to see.
  Future<TunnelAround?> read(String eventId) async {
    final event = (await _db.getJournalEntitiesForIdsUnordered({
      eventId,
    })).whereType<JournalEvent>().firstOrNull;
    if (event == null) return null;
    final linked = await _db.getBulkLinkedEntities({eventId});
    final entries = linked[eventId] ?? const <JournalEntity>[];
    final report = (await readTunnelReports(_db, linked))[eventId];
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
        path: kind == TunnelCheckInKind.report
            ? '/events/$eventId/report/${entry.meta.id}'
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
        if (report case (:final document, title: final name, :final text))
          source(
            document,
            kind: TunnelCheckInKind.report,
            at: document.data.closing!.closedAt.toLocal(),
            // Named only where that says more than the event does.
            summary: name == title.trim() ? null : _text(name),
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
