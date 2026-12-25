import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/task_document_merge.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/events/service/event_report_writer.dart';
import 'package:lotti/features/events/state/event_report.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/providers/service_providers.dart';

import '../../classes/task_document_fixtures.dart';
import '../../helpers/fake_entry_controller.dart';
import '../../helpers/stub_audio_recorder_controller.dart';
import '../../mocks/mocks.dart';
import '../../test_data/test_data.dart';

/// A launch-day rehearsal of the penguins that is over, on the day the
/// document fixtures are written.
final JournalEvent eventReportEvent = testRehearsalEvent.copyWith(
  meta: testRehearsalEvent.meta.copyWith(
    dateFrom: DateTime(2026, 3, 15, 9),
    dateTo: DateTime(2026, 3, 15, 11),
  ),
  data: testRehearsalEvent.data.copyWith(status: EventStatus.completed),
);

final String eventReportEventId = eventReportEvent.meta.id;

const eventReportDocumentId = '7d2a7d4f-0b5e-4c9f-9a1b-2e3f4a5b6c7d';

final JournalAudio eventReportMemo = testAudioEntryWithTranscripts.copyWith(
  meta: testAudioEntryWithTranscripts.meta.copyWith(
    id: '8e3b8e5a-1c6f-4dab-8b2c-3f4a5b6c7d8e',
  ),
  data: testAudioEntryWithTranscripts.data.copyWith(
    dateFrom: DateTime(2026, 3, 15, 12, 40),
  ),
  entryText: const EntryText(
    plainText: 'So we lined up at nine, thirty-seven of us, on the ice pad.',
  ),
);

/// The three sentences of the draft: from the event and the memo, from
/// nothing, from the memo.
final eventReportPassages = [
  DocumentPassage(
    text: 'We lined up on the ice pad at nine, all 37 of us.',
    sourceIds: [eventReportEventId, eventReportMemo.meta.id],
  ),
  const DocumentPassage(text: 'It was the coldest morning of the year.'),
  DocumentPassage(
    text:
        'When the countdown reached zero nobody waddled, and I was so '
        'proud of them that I forgot to stop the clock.',
    sourceIds: [eventReportMemo.meta.id],
  ),
];

String eventReportText(List<DocumentPassage> passages) =>
    '${passages[0].text} ${passages[1].text}\n\n${passages[2].text}';

TaskDocumentVersionEntry eventReportVersion({
  int number = 1,
  String? markdown,
  List<DocumentPassage>? passages,
  List<String>? sourceIds,
  TaskDocumentAuthor author = TaskDocumentAuthor.agent,
}) {
  final version = taskDocumentVersionEntry(
    number: number,
    id: 'report-version-$number',
    documentId: eventReportDocumentId,
    markdown: markdown ?? eventReportText(eventReportPassages),
    author: author,
    baseVersionId: number == 1 ? null : 'report-version-${number - 1}',
    writtenSecond: number * 60,
  );
  return version.copyWith(
    data: version.data.copyWith(
      passages: passages ?? eventReportPassages,
      sourceIds: sourceIds ?? [eventReportEventId, eventReportMemo.meta.id],
    ),
  );
}

/// The report showing [version], closed with version [closedNumber] when
/// given.
TaskDocumentEntry eventReportDocument(
  TaskDocumentVersionEntry version, {
  int? closedNumber,
  String? title,
  String id = eventReportDocumentId,
}) => taskDocumentEntry(
  clock: const {'a': 1},
  id: id,
  title: title ?? eventReportEvent.data.title,
  current: version.ref,
  closings: closedNumber == null
      ? null
      : [
          TaskDocumentClosing(
            versionId: 'report-version-$closedNumber',
            title: title ?? eventReportEvent.data.title,
            closedAt: DateTime(2026, 3, 16, 20),
          ),
        ],
);

EventReportMaterial eventReportMaterial(String id) => (
  id: id,
  at: DateTime(2026, 3, 15, 13),
  text: 'What was said.',
);

/// Everything the report surfaces read, with [versions] newest first.
List<Override> eventReportOverrides({
  required TaskDocumentRepository repository,
  required List<TaskDocumentEntry> documents,
  required List<TaskDocumentVersionEntry> versions,
  required EventReportWriter writer,
  EventMaterial? material,
  EventMaterial Function(Ref ref)? readMaterial,
  FakeEntryController Function()? event,
  MockNavService? navigation,
  List<JournalEntity>? linked,
}) => [
  taskDocumentRepositoryProvider.overrideWithValue(repository),
  eventReportWriterProvider.overrideWithValue(writer),
  taskDocumentsProvider(eventReportEventId).overrideWith(
    (ref) => [...documents],
  ),
  if (documents.isEmpty)
    taskDocumentGoneProvider((
      taskId: eventReportEventId,
      documentId: eventReportDocumentId,
    )).overrideWith((ref) => true),
  for (final document in documents) ...[
    taskDocumentGoneProvider((
      taskId: eventReportEventId,
      documentId: document.id,
    )).overrideWith((ref) => false),
    taskDocumentCurrentVersionProvider((
      taskId: eventReportEventId,
      documentId: document.id,
    )).overrideWith(
      (ref) async => versions
          .where((it) => it.id == document.data.current?.id)
          .firstOrNull,
    ),
    taskDocumentVersionsProvider((
      taskId: eventReportEventId,
      documentId: document.id,
    )).overrideWith((ref) async => versions),
  ],
  eventMaterialProvider(eventReportEventId).overrideWith(
    (ref) async =>
        readMaterial?.call(ref) ??
        material ??
        (
          entries: [eventReportMaterial(eventReportMemo.meta.id)],
          withheld: 0,
          hasReport: documents.isNotEmpty,
        ),
  ),
  entryControllerProvider(eventReportEventId).overrideWith(
    event ?? () => FakeEntryController(eventReportEvent),
  ),
  resolvedOutgoingLinkedEntriesProvider(
    eventReportEventId,
  ).overrideWithValue(linked ?? [eventReportMemo]),
  for (final entry in [...?linked, if (linked == null) eventReportMemo])
    entryControllerProvider(entry.meta.id).overrideWith(
      () => FakeEntryController(entry),
    ),
  audioRecorderControllerProvider.overrideWith(
    StubAudioRecorderController.new,
  ),
  if (navigation != null) navServiceProvider.overrideWithValue(navigation),
];
