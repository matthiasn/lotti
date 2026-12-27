import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/logic/video_import.dart';
import 'package:lotti/utils/video_utils.dart';

import '../helpers/fallbacks.dart';
import '../helpers/real_journal_persistence.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final day = DateTime(2024, 3, 15, 10, 30);
  final real = RealJournalPersistence();
  late Directory folder;

  setUpAll(registerAllFallbackValues);

  setUp(() async {
    await real.setUp();
    folder = Directory.systemTemp.createTempSync('video_import');
  });

  tearDown(() async {
    await real.tearDown();
    folder.deleteSync(recursive: true);
  });

  File file(String name) => File('${folder.path}/$name')
    ..writeAsBytesSync(const [1, 2, 3])
    ..setLastModifiedSync(day);

  Future<Duration?> facts(String path) async => const Duration(seconds: 8);

  Future<List<JournalVideo>> stored() async =>
      (await real.journalDb.getJournalEntities(
        types: const ['JournalVideo'],
        starredStatuses: const [true, false],
        privateStatuses: const [true, false],
        flaggedStatuses: [for (final f in EntryFlag.values) f.index],
        ids: null,
      )).cast<JournalVideo>();

  test(
    'a video is copied, dated by its file and linked to its entry',
    () async {
      final note = JournalEntry(
        meta: _anyVideo(day).meta.copyWith(id: 'note'),
        entryText: const EntryText(plainText: 'The fjord'),
      );
      await real.persistenceLogic.createDbEntity(note);

      final imported = <String>[];
      final count = await importVideoXFiles(
        [XFile(file('Clip.MP4').path)],
        linkedId: note.meta.id,
        onImported: (id) async => imported.add(id),
        readFacts: facts,
      );

      expect(count, 1);
      final video = (await stored()).single;
      expect(imported, [video.meta.id]);
      expect(video.data.capturedAt, day);
      expect(video.meta.dateFrom, day);
      expect(video.data.duration, const Duration(seconds: 8));
      expect(video.data.videoDirectory, '/videos/2024-03-15/');
      expect(File(getFullVideoPath(video)).readAsBytesSync(), [1, 2, 3]);
      final linked = await real.journalDb.getLinkedEntities(note.meta.id);
      expect(linked.map((e) => e.meta.id), [video.meta.id]);
    },
  );

  test('the same video again keeps the one entry', () async {
    final files = [XFile(file('clip.mov').path)];

    await importVideoXFiles(files, readFacts: facts);
    await importVideoXFiles(files, readFacts: facts);

    expect(await stored(), hasLength(1));
  });

  test(
    'other files are left alone, a missing one does not stop the rest',
    () async {
      final count = await importVideoXFiles([
        XFile(file('notes.txt').path),
        XFile('${folder.path}/gone.mp4'),
        XFile(file('clip.webm').path),
      ], readFacts: facts);

      expect(count, 1);
      expect((await stored()).single.data.videoFile, endsWith('.webm'));
    },
  );

  test('a video that could not be stored leaves no file behind', () async {
    final video = await importVideoFile(
      file('clip.mp4'),
      key: 'clip',
      capturedAt: day,
      readFacts: (_) => throw const FileSystemException('no space'),
    );

    expect(video, isNull);
    expect(await stored(), isEmpty);
    final videos = Directory(
      '${getFullVideoPath(_anyVideo(day)).split('/videos/').first}/videos',
    );
    expect(
      videos.existsSync()
          ? videos.listSync(recursive: true).whereType<File>()
          : const <File>[],
      isEmpty,
    );
  });
}

JournalVideo _anyVideo(DateTime day) => JournalVideo(
  meta: Metadata(
    id: 'any',
    createdAt: day,
    updatedAt: day,
    dateFrom: day,
    dateTo: day,
  ),
  data: VideoData(
    capturedAt: day,
    videoFile: 'any.mp4',
    videoDirectory: '/videos/x/',
  ),
);
