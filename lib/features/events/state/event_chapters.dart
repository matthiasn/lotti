import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/ai/services/skill_inference_runner.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/events/service/chapter_writer.dart';
import 'package:lotti/features/journal/state/entry_controller.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/providers/update_notifications_providers.dart';

final Provider<ChapterWriter> chapterWriterProvider = Provider<ChapterWriter>(
  (ref) => ChapterWriter(
    runner: ref.watch(skillInferenceRunnerProvider),
    documents: ref.watch(taskDocumentRepositoryProvider),
    journal: ref.watch(journalRepositoryProvider),
    resolveProfile: (eventId) =>
        ref.read(profileAutomationResolverProvider).resolveForSubject(eventId),
    logger: ref.watch(domainLoggerProvider),
  ),
  name: 'chapterWriterProvider',
);

/// The chapters about an event (ADR 0217) — every document it holds, once it
/// has a text — in the order they were sealed, the one still open last.
final ProviderFamily<List<TaskDocumentEntry>, String> eventChaptersProvider =
    Provider.autoDispose.family<List<TaskDocumentEntry>, String>(
      (ref, eventId) => inChapterOrder(
        ref.watch(taskDocumentsProvider(eventId)),
      ),
      name: 'eventChaptersProvider',
    );

/// [documents] that have a text, sealed ones first by the date of their seal.
List<TaskDocumentEntry> inChapterOrder(Iterable<TaskDocumentEntry> documents) =>
    [
      for (final document in documents)
        if (document.data.current != null) document,
    ]..sort((a, b) {
      final (sealedA, sealedB) = (a.data.seal, b.data.seal);
      if ((sealedA == null) != (sealedB == null)) {
        return sealedA == null ? 1 : -1;
      }
      final byDate = (sealedA?.sealedAt ?? a.meta.createdAt).compareTo(
        sealedB?.sealedAt ?? b.meta.createdAt,
      );
      return byDate != 0 ? byDate : a.meta.id.compareTo(b.meta.id);
    });

/// What an event has to write a chapter from, read again when an entry is
/// added to it or changes, a transcript or a photo's analysis lands. A future,
/// so what is shown stays while it is read again.
final FutureProviderFamily<EventMaterial, String> eventMaterialProvider =
    FutureProvider.autoDispose.family<EventMaterial, String>((
      ref,
      eventId,
    ) async {
      final photoIds = {
        for (final entry in ref.watch(
          resolvedOutgoingLinkedEntriesProvider(eventId),
        ))
          if (entry is JournalImage) entry.meta.id,
      };
      // An analysis names its photo when it lands. One subscription, as an event
      // can have hundreds of them; before the read, so none is missed.
      final subscription = ref
          .watch(updateNotificationsProvider)
          .updateStream
          .listen((ids) {
            if (ids.any(photoIds.contains)) ref.invalidateSelf();
          });
      ref.onDispose(subscription.cancel);
      final event = ref.watch(entryControllerProvider(eventId)).value?.entry;
      if (event is! JournalEvent) {
        return (entries: const <ChapterMaterial>[], withheld: 0);
      }
      return ref.watch(chapterWriterProvider).materialOf(event);
    }, name: 'eventMaterialProvider');

/// What of an event's material none of its chapters was written from: what the
/// open one can still take in, or the next one tells. Null until the material and
/// every chapter are read, as nothing is known to be missing before.
final ProviderFamily<List<ChapterMaterial>?, String> eventUntoldProvider =
    Provider.autoDispose.family<List<ChapterMaterial>?, String>((
      ref,
      eventId,
    ) {
      final told = <String>{};
      var isRead = true;
      for (final chapter in ref.watch(eventChaptersProvider(eventId))) {
        final version = ref.watch(
          taskDocumentCurrentVersionProvider((
            taskId: eventId,
            documentId: chapter.id,
          )),
        );
        isRead &= version.hasValue;
        told.addAll([...?version.value?.data.sourceIds]);
      }
      final material = ref.watch(eventMaterialProvider(eventId)).value;
      if (material == null || !isRead) return null;
      return [
        for (final entry in material.entries)
          if (!told.contains(entry.id)) entry,
      ];
    }, name: 'eventUntoldProvider');

/// Whether a chapter about the event is being written, and what came of the
/// last try.
typedef ChapterWriting = ({
  bool isWriting,
  ChapterWriteProblem? problem,
  String? detail,
});

/// Runs the writing of an event's chapters, one at a time, so a second tap or
/// the chapter's page over the event's does not start a second one. It goes on
/// when the page is left.
final NotifierProviderFamily<ChapterWritingController, ChapterWriting, String>
chapterWritingProvider = NotifierProvider.autoDispose
    .family<ChapterWritingController, ChapterWriting, String>(
      ChapterWritingController.new,
      name: 'chapterWritingProvider',
    );

class ChapterWritingController extends Notifier<ChapterWriting> {
  new(this._eventId);

  final String _eventId;

  static const ChapterWriting _idle = (
    isWriting: false,
    problem: null,
    detail: null,
  );

  @override
  ChapterWriting build() => _idle;

  /// Writes a new chapter; the id of the document it is, or null when none was
  /// written.
  Future<String?> write() => _run(
    (writer) => writer.write(
      _eventId,
      earlier: ref.read(eventChaptersProvider(_eventId)),
    ),
  );

  /// Works what was recorded since into chapter [documentId].
  Future<void> addTo(String documentId) =>
      _run((writer) => writer.addTo(_eventId, documentId));

  Future<String?> _run(
    Future<ChapterWriteResult> Function(ChapterWriter writer) write,
  ) async {
    if (state.isWriting) return null;
    final link = ref.keepAlive();
    try {
      state = (isWriting: true, problem: null, detail: null);
      final result = await write(ref.read(chapterWriterProvider));
      state = (
        isWriting: false,
        problem: result.problem,
        detail: result.detail,
      );
      return result.documentId;
    } finally {
      link.close();
    }
  }
}
