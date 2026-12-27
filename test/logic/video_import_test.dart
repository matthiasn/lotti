import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/video_import.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/video_utils.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/fallbacks.dart';
import '../helpers/real_journal_persistence.dart';
import '../mocks/mocks.dart';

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

  VideoImporter importer({
    JournalDb? db,
    VideoFactsReader? readFacts,
    PersistenceLogic? persistence,
  }) => VideoImporter(
    db: db ?? real.journalDb,
    persistence: persistence ?? real.persistenceLogic,
    logger: getIt<DomainLogger>(),
    readFacts: readFacts ?? (_) async => const Duration(seconds: 8),
  );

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
      final count = await importer().importXFiles(
        [XFile(file('Clip.MP4').path)],
        linkedId: note.meta.id,
        onImported: (id) async => imported.add(id),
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

    await importer().importXFiles(files);
    await importer().importXFiles(files);

    expect(await stored(), hasLength(1));
  });

  test(
    'other files are left alone, a missing one does not stop the rest',
    () async {
      final count = await importer().importXFiles([
        XFile(file('notes.txt').path),
        XFile('${folder.path}/gone.mp4'),
        XFile(file('clip.webm').path),
      ]);

      expect(count, 1);
      expect((await stored()).single.data.videoFile, endsWith('.webm'));
    },
  );

  test('a video that could not be stored leaves no file behind', () async {
    final video =
        await importer(
          readFacts: (_) => throw const FileSystemException('no space'),
        ).importFile(
          file('clip.mp4'),
          key: 'clip',
          capturedAt: day,
        );

    expect(video, isNull);
    expect(await stored(), isEmpty);
    expect(videoFiles(day), isEmpty);
  });

  for (final (label, entryStored, canLookUp) in [
    ('an entry the journal did not take is no success, no file', false, true),
    ('a failed link is no success, the entry keeps its file', true, true),
    ('the file stays when the journal cannot be asked', true, false),
  ]) {
    test(
      label,
      () async {
        final unreadable = MockJournalDb();
        when(
          () => unreadable.journalEntityById(any()),
        ).thenAnswer((_) async => throw StateError('locked'));
        final persistence = MockPersistenceLogic();
        when(
          () => persistence.createMetadata(
            dateFrom: day,
            dateTo: day,
            uuidV5Input: any(named: 'uuidV5Input'),
            flag: EntryFlag.import,
          ),
        ).thenAnswer((_) async => _anyVideo(day).meta);
        when(
          () => persistence.createDbEntity(
            any(),
            linkedId: 'note',
            shouldAddGeolocation: false,
          ),
        ).thenAnswer((call) async {
          if (entryStored) {
            await real.journalDb.updateJournalEntity(
              call.positionalArguments.first as JournalEntity,
            );
          }
          return null;
        });
        final imported = <String>[];

        final count =
            await importer(
              db: canLookUp ? null : unreadable,
              persistence: persistence,
            ).importXFiles(
              [XFile(file('clip.mp4').path)],
              linkedId: 'note',
              onImported: (id) async => imported.add(id),
            );

        expect(count, 0);
        expect(imported, isEmpty);
        expect(videoFiles(day), hasLength(entryStored ? 1 : 0));
      },
    );
  }
}

List<File> videoFiles(DateTime day) {
  final videos = Directory(
    '${getFullVideoPath(_anyVideo(day)).split('/videos/').first}/videos',
  );
  return videos.existsSync()
      ? videos.listSync(recursive: true).whereType<File>().toList()
      : [];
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
