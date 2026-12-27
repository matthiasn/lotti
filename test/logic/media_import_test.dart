import 'dart:io';

import 'package:cross_file/cross_file.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/media_import.dart';
import 'package:lotti/logic/repositories/speech_repository.dart';
import 'package:lotti/logic/video_import.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/video_utils.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as path;

import '../helpers/fake_image_compress_platform.dart';
import '../helpers/fallbacks.dart';
import '../helpers/real_journal_persistence.dart';
import '../helpers/target_platform.dart';
import '../mocks/mocks.dart';
import '../test_data/test_data.dart';

enum _GeneratedMediaKind {
  jpg,
  jpeg,
  png,
  heic,
  heif,
  m4a,
  txt,
  markdown,
  noExtension,
}

class _GeneratedMediaFile {
  const new({
    required this.kind,
    required this.seed,
    required this.uppercaseExtension,
  });

  final _GeneratedMediaKind kind;
  final int seed;
  final bool uppercaseExtension;

  bool get isImage => switch (kind) {
    _GeneratedMediaKind.jpg ||
    _GeneratedMediaKind.jpeg ||
    _GeneratedMediaKind.png ||
    _GeneratedMediaKind.heic ||
    _GeneratedMediaKind.heif => true,
    _ => false,
  };

  bool get isAudio => kind == _GeneratedMediaKind.m4a;

  String get filename {
    final extension = _extension;
    if (extension == null) return 'generated_$seed';
    final normalizedExtension = uppercaseExtension
        ? extension.toUpperCase()
        : extension;
    return 'generated_$seed.$normalizedExtension';
  }

  String? get _extension => switch (kind) {
    _GeneratedMediaKind.jpg => 'jpg',
    _GeneratedMediaKind.jpeg => 'jpeg',
    _GeneratedMediaKind.png => 'png',
    _GeneratedMediaKind.heic => 'heic',
    _GeneratedMediaKind.heif => 'heif',
    _GeneratedMediaKind.m4a => 'm4a',
    _GeneratedMediaKind.txt => 'txt',
    _GeneratedMediaKind.markdown => 'md',
    _GeneratedMediaKind.noExtension => null,
  };

  @override
  String toString() {
    return '_GeneratedMediaFile('
        'kind: $kind, '
        'seed: $seed, '
        'uppercaseExtension: $uppercaseExtension)';
  }
}

class _GeneratedMediaDropScenario {
  const new({required this.files});

  final List<_GeneratedMediaFile> files;

  @override
  String toString() {
    return '_GeneratedMediaDropScenario(files: $files)';
  }
}

extension _AnyGeneratedMediaDropScenario on glados.Any {
  glados.Generator<_GeneratedMediaKind> get mediaKind =>
      glados.AnyUtils(this).choose(_GeneratedMediaKind.values);

  glados.Generator<_GeneratedMediaFile> get mediaFile =>
      glados.CombinableAny(this).combine3(
        mediaKind,
        glados.IntAnys(this).intInRange(0, 100000),
        glados.AnyUtils(this).choose([false, true]),
        (
          _GeneratedMediaKind kind,
          int seed,
          bool uppercaseExtension,
        ) => _GeneratedMediaFile(
          kind: kind,
          seed: seed,
          uppercaseExtension: uppercaseExtension,
        ),
      );

  glados.Generator<_GeneratedMediaDropScenario> get mediaDropScenario =>
      glados.ListAnys(this)
          .listWithLengthInRange(0, 8, mediaFile)
          .map((files) => _GeneratedMediaDropScenario(files: files));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(registerAllFallbackValues);

  final journal = RealJournalPersistence();
  late Directory tempDir;
  late SpeechRepository speech;
  late MockAutomaticImageAnalysisTrigger trigger;
  const duration = Duration(seconds: 23, milliseconds: 456);
  final modified = DateTime(2025, 6, 12, 14, 30);

  setUp(() async {
    await journal.setUp();
    tempDir = await Directory.systemTemp.createTemp('media_import_test_');
    getIt.pushNewScope(
      init: (scope) => scope.registerSingleton<Directory>(tempDir),
    );
    speech = SpeechRepository(
      persistenceLogic: journal.persistenceLogic,
      journalDb: journal.journalDb,
      domainLogger: getIt<DomainLogger>(),
    );
    trigger = MockAutomaticImageAnalysisTrigger();
    when(
      () => trigger.triggerAutomaticImageAnalysis(
        imageEntryId: any(named: 'imageEntryId'),
        linkedTaskId: any(named: 'linkedTaskId'),
      ),
    ).thenAnswer((_) async {});
  });

  tearDown(() async {
    await getIt.popScope();
    await journal.tearDown();
    await tempDir.delete(recursive: true);
  });

  Future<XFile> source(
    String name,
    String content, {
    DateTime? timestamp,
  }) async {
    final file = File(path.join(tempDir.path, name));
    await file.writeAsString(content);
    await file.setLastModified(timestamp ?? modified);
    return XFile(file.path);
  }

  // A fresh parent isolates each generated drop. Using a different parent
  // category makes a missing explicit category observable despite inheritance.
  var nextTask = 0;
  Future<List<JournalEntity>> drop(
    List<XFile> files, {
    String? categoryId,
  }) async {
    final taskId = 'drop-${nextTask++}';
    final task = testTask.copyWith(
      meta: testTask.meta.copyWith(id: taskId, categoryId: 'parent-category'),
    );
    expect(await journal.persistenceLogic.createDbEntity(task), isTrue);
    final before = await journal.journalDb.getJournalCount();

    await handleDroppedMediaFiles(
      files,
      linkedId: taskId,
      categoryId: categoryId,
      speechRepository: speech,
      domainLogger: getIt<DomainLogger>(),
      videoImporter: VideoImporter(
        db: journal.journalDb,
        persistence: journal.persistenceLogic,
        logger: getIt<DomainLogger>(),
        readFacts: (_) async => duration,
      ),
      audioMetadataReader: (_) async => duration,
      analysisTrigger: trigger,
    );

    final linked = await journal.journalDb.getLinkedEntities(taskId);
    expect(
      await journal.journalDb.getJournalCount(),
      before + linked.length,
      reason: 'Every imported entry must be linked to the receiving task',
    );
    for (final entry in linked) {
      expect(entry.meta.categoryId, categoryId ?? 'parent-category');
      expect(entry.meta.flag, EntryFlag.import);
    }

    // Consume every expected analysis and reject extra calls for audio,
    // ignored files, or another task.
    for (final image in linked.whereType<JournalImage>()) {
      verify(
        () => trigger.triggerAutomaticImageAnalysis(
          imageEntryId: image.id,
          linkedTaskId: taskId,
        ),
      ).called(1);
    }
    verifyNoMoreInteractions(trigger);
    return linked;
  }

  group('handleDroppedMediaFiles', () {
    test('a mixed drop preserves every file, their dates and the explicit category', () async {
      final linked = await drop([
        await source('voice.M4A', 'audio content'),
        await source('notes.txt', 'ignore me'),
        await source('photo.PNG', 'image content'),
        await source('clip.MOV', 'video content'),
      ], categoryId: 'drop-category');

      expect(linked, hasLength(3));
      final video = linked.whereType<JournalVideo>().single;
      expect(video.data.duration, duration);
      expect(
        await File(getFullVideoPath(video)).readAsString(),
        'video content',
      );
      final image = linked.whereType<JournalImage>().single;
      final audio = linked.whereType<JournalAudio>().single;
      expect(image.data.capturedAt, modified);
      expect(image.data.imageFile, endsWith('.png'));
      expect(audio.data.duration, duration);
      expect(audio.meta.dateFrom, modified);
      expect(audio.meta.dateTo, modified.add(duration));
      final imageFile = File(
        '${tempDir.path}${image.data.imageDirectory}${image.data.imageFile}',
      );
      final audioFile = File(
        '${tempDir.path}${audio.data.audioDirectory}${audio.data.audioFile}',
      );
      expect(await imageFile.readAsString(), 'image content');
      expect(await audioFile.readAsString(), 'audio content');
    });

    for (final extension in ['jpg', 'jpeg', 'png']) {
      test(
        'a lone .$extension inherits the task category and triggers analysis',
        () async {
          final linked = await drop([
            await source('photo.$extension', 'image'),
          ]);
          final image = linked.single as JournalImage;
          expect(image.data.imageFile, endsWith('.$extension'));
        },
      );
    }

    test('a lone recording keeps its measured duration without triggering image analysis', () async {
      final linked = await drop([await source('voice.m4a', 'recording')]);
      expect((linked.single as JournalAudio).data.duration, duration);
    });

    for (final extension in ['HEIC', 'HEIF']) {
      test('macOS converts a .$extension drop to JPEG', () async {
        final file = await source('photo.$extension', 'image');
        final linked = await withTargetPlatform(
          TargetPlatform.macOS,
          () => withFakeImageCompressPlatform(() => drop([file])),
        );
        expect(
          (linked.single as JournalImage).data.imageFile,
          endsWith('.jpg'),
        );
      });

      test('Linux skips .$extension but still imports a recording', () async {
        final files = [
          await source('photo.$extension', 'unsupported'),
          await source('voice.m4a', 'recording'),
        ];
        final linked = await withTargetPlatform(
          TargetPlatform.linux,
          () => drop(files),
        );
        expect(linked.single, isA<JournalAudio>());
      });
    }

    test('unsupported files create no entries or analyses', () async {
      expect(await drop([await source('notes.txt', 'text')]), isEmpty);
    });

    glados.Glados(
      glados.any.mediaDropScenario,
      glados.ExploreConfig(),
    ).test('a generated drop links every supported file exactly once', (
      scenario,
    ) async {
      final files = <XFile>[];
      final expectedImages = <(DateTime, String)>[];
      for (final (index, file) in scenario.files.indexed) {
        // Distinguish inputs even when several share the same extension.
        final timestamp = modified.add(Duration(seconds: index));
        files.add(
          await source(
            '$index-${file.filename}',
            'content-$index',
            timestamp: timestamp,
          ),
        );
        if (file.isImage) {
          final extension = switch (file.kind) {
            _GeneratedMediaKind.heic || _GeneratedMediaKind.heif => '.jpg',
            _ => '.${file.kind.name}',
          };
          expectedImages.add((timestamp, extension));
        }
      }

      final linked = await withTargetPlatform(
        TargetPlatform.macOS,
        () => withFakeImageCompressPlatform(
          () => drop(files, categoryId: 'generated'),
        ),
      );
      expect(
        linked.whereType<JournalImage>().map(
          (image) =>
              (image.data.capturedAt, path.extension(image.data.imageFile)),
        ),
        unorderedEquals(expectedImages),
        reason: '$scenario',
      );
      final recordings = linked.whereType<JournalAudio>();
      expect(
        await Future.wait(
          recordings.map(
            (audio) => File(
              '${tempDir.path}${audio.data.audioDirectory}${audio.data.audioFile}',
            ).readAsString(),
          ),
        ),
        unorderedEquals([
          for (final (index, file) in scenario.files.indexed)
            if (file.isAudio) 'content-$index',
        ]),
        reason: '$scenario',
      );
    }, tags: 'glados');
  });
}
