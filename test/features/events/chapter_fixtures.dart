import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/task_document_merge.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/events/service/chapter_writer.dart';
import 'package:lotti/features/events/state/event_chapters.dart';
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
final JournalEvent chapterEvent = testRehearsalEvent.copyWith(
  meta: testRehearsalEvent.meta.copyWith(
    dateFrom: DateTime(2026, 3, 15, 9),
    dateTo: DateTime(2026, 3, 15, 11),
  ),
  data: testRehearsalEvent.data.copyWith(status: EventStatus.completed),
);

final String chapterEventId = chapterEvent.meta.id;

const chapterDocumentId = '7d2a7d4f-0b5e-4c9f-9a1b-2e3f4a5b6c7d';

final JournalAudio chapterMemo = testAudioEntryWithTranscripts.copyWith(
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
final chapterPassages = [
  DocumentPassage(
    text: 'We lined up on the ice pad at nine, all 37 of us.',
    sourceIds: [chapterEventId, chapterMemo.meta.id],
  ),
  const DocumentPassage(text: 'It was the coldest morning of the year.'),
  DocumentPassage(
    text:
        'When the countdown reached zero nobody waddled, and I was so '
        'proud of them that I forgot to stop the clock.',
    sourceIds: [chapterMemo.meta.id],
  ),
];

String chapterText(List<DocumentPassage> passages) =>
    '${passages[0].text} ${passages[1].text}\n\n${passages[2].text}';

TaskDocumentVersionEntry chapterVersion({
  int number = 1,
  String? markdown,
  List<DocumentPassage>? passages,
  List<String>? sourceIds,
  TaskDocumentAuthor author = TaskDocumentAuthor.agent,
}) {
  final version = taskDocumentVersionEntry(
    number: number,
    id: 'chapter-version-$number',
    documentId: chapterDocumentId,
    markdown: markdown ?? chapterText(chapterPassages),
    author: author,
    baseVersionId: number == 1 ? null : 'chapter-version-${number - 1}',
    writtenSecond: number * 60,
  );
  return version.copyWith(
    data: version.data.copyWith(
      passages: passages ?? chapterPassages,
      sourceIds: sourceIds ?? [chapterEventId, chapterMemo.meta.id],
    ),
  );
}

/// The chapter showing [version], sealed with version [sealedNumber] when
/// given.
TaskDocumentEntry chapterDocument(
  TaskDocumentVersionEntry version, {
  int? sealedNumber,
  String? title,
  String id = chapterDocumentId,
}) => taskDocumentEntry(
  clock: const {'a': 1},
  id: id,
  title: title ?? chapterEvent.data.title,
  current: version.ref,
  seal: sealedNumber == null
      ? null
      : TaskDocumentSeal(
          versionId: 'chapter-version-$sealedNumber',
          sealedAt: DateTime(2026, 3, 16, 20),
        ),
);

ChapterMaterial chapterMaterial(
  String id, {
  bool isSpoken = true,
  DateTime? createdAt,
}) => (
  id: id,
  at: DateTime(2026, 3, 15, 13),
  createdAt: createdAt ?? DateTime(2026, 3, 15, 13),
  isSpoken: isSpoken,
  text: 'What was said.',
);

/// Everything the chapter surfaces read, with [versions] newest first.
List<Override> chapterOverrides({
  required TaskDocumentRepository repository,
  required List<TaskDocumentEntry> documents,
  required List<TaskDocumentVersionEntry> versions,
  required ChapterWriter writer,
  EventMaterial? material,
  FakeEntryController Function()? event,
  MockNavService? navigation,
  List<JournalEntity>? linked,
}) => [
  taskDocumentRepositoryProvider.overrideWithValue(repository),
  chapterWriterProvider.overrideWithValue(writer),
  taskDocumentsProvider(chapterEventId).overrideWith((ref) => documents),
  for (final document in documents) ...[
    taskDocumentGoneProvider((
      taskId: chapterEventId,
      documentId: document.id,
    )).overrideWith((ref) => false),
    taskDocumentCurrentVersionProvider((
      taskId: chapterEventId,
      documentId: document.id,
    )).overrideWith(
      (ref) async => versions
          .where((it) => it.id == document.data.current?.id)
          .firstOrNull,
    ),
    taskDocumentVersionsProvider((
      taskId: chapterEventId,
      documentId: document.id,
    )).overrideWith((ref) async => versions),
  ],
  eventMaterialProvider(chapterEventId).overrideWith(
    (ref) async =>
        material ??
        (entries: [chapterMaterial(chapterMemo.meta.id)], withheld: 0),
  ),
  entryControllerProvider(chapterEventId).overrideWith(
    event ?? () => FakeEntryController(chapterEvent),
  ),
  resolvedOutgoingLinkedEntriesProvider(
    chapterEventId,
  ).overrideWithValue(linked ?? [chapterMemo]),
  audioRecorderControllerProvider.overrideWith(
    StubAudioRecorderController.new,
  ),
  if (navigation != null) navServiceProvider.overrideWithValue(navigation),
];
