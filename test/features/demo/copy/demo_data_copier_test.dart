import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai/skill_assignment.dart';
import 'package:lotti/classes/ai/skill_type.dart';
import 'package:lotti/classes/checklist_data.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/vector_clock.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/state/consts.dart';
import 'package:lotti/features/demo/copy/demo_data_copier.dart';
import 'package:lotti/features/demo/seed/demo_seed_manifest.dart';
import 'package:lotti/features/profiles/service/world_handle.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;

import '../../../helpers/entity_factories.dart';
import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(registerAllFallbackValues);

  late Directory sourceRoot;
  late Directory targetRoot;
  late Directory stagingDir;
  late WorldHandle source;

  final created = DateTime(2026, 7, 20, 9, 30);

  setUp(() {
    sourceRoot = Directory.systemTemp.createTempSync('lotti_copier_src_');
    targetRoot = Directory.systemTemp.createTempSync('lotti_copier_dst_');
    stagingDir = Directory.systemTemp.createTempSync('lotti_copier_stage_');
    getIt.registerSingleton<EntitiesCacheService>(MockEntitiesCacheService());
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (MethodCall methodCall) async {
            throw PlatformException(code: 'forbidden');
          },
        );
    source = WorldHandle.open(sourceRoot);
  });

  tearDown(() async {
    await source.close();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        );
    await getIt.reset();
    for (final dir in [sourceRoot, targetRoot, stagingDir]) {
      if (dir.existsSync()) {
        await dir.delete(recursive: true);
      }
    }
  });

  /// Deterministic id factory: new-1, new-2, ...
  String Function() sequentialIds() {
    var counter = 0;
    return () => 'new-${++counter}';
  }

  Future<void> seedSourceWorld() async {
    await source.writeEntityDefinition(
      CategoryDefinition(
        id: 'cat-1',
        createdAt: created,
        updatedAt: created,
        name: 'Penguin Ops',
        vectorClock: null,
        private: false,
        active: true,
      ),
    );

    final task = TestTaskFactory.create(
      id: 'task-1',
      title: 'My mission',
      createdAt: created,
      dateFrom: created,
      dateTo: created,
      categoryId: 'cat-1',
      checklistIds: ['check-1'],
    );
    final checklist = Checklist(
      meta: TestMetadataFactory.create(id: 'check-1', createdAt: created),
      data: const ChecklistData(
        title: 'Steps',
        linkedChecklistItems: ['item-1'],
        linkedTasks: ['task-1'],
      ),
    );
    final item = ChecklistItem(
      meta: TestMetadataFactory.create(id: 'item-1', createdAt: created),
      data: TestChecklistItemFactory.create(
        title: 'Step one',
        linkedChecklists: ['check-1'],
        id: 'item-1',
      ),
    );
    final note = JournalEntry(
      meta: TestMetadataFactory.create(id: 'note-1', createdAt: created),
      entryText: const EntryText(plainText: 'Attached note'),
    );
    final image = JournalImage(
      meta: TestMetadataFactory.create(id: 'img-1', createdAt: created),
      data: ImageData(
        capturedAt: created,
        imageId: 'image-id-1',
        imageFile: 'img-1.jpg',
        imageDirectory: '/images/2026-07-20/',
      ),
    );
    File(p.join(sourceRoot.path, 'images', '2026-07-20', 'img-1.jpg'))
      ..createSync(recursive: true)
      ..writeAsBytesSync([1, 2, 3, 4]);

    for (final entity in [task, checklist, item, note, image]) {
      await source.writeJournalEntity(entity);
    }
    await source.writeEntryLink(
      EntryLink.basic(
        id: 'link-note',
        fromId: 'task-1',
        toId: 'note-1',
        createdAt: created,
        updatedAt: created,
        vectorClock: null,
      ),
    );
    await source.writeEntryLink(
      EntryLink.basic(
        id: 'link-img',
        fromId: 'task-1',
        toId: 'img-1',
        createdAt: created,
        updatedAt: created,
        vectorClock: null,
      ),
    );
  }

  group('prepare', () {
    test('builds a fully remapped closure: fresh ids, preserved dates, '
        'remapped checklist wiring and links, staged media', () async {
      await seedSourceWorld();
      final copier = DemoDataCopier(newId: sequentialIds());

      final plan = await copier.prepare(
        selectedIds: {'task-1'},
        sourceDb: source.journalDb,
        sourceRoot: sourceRoot,
        stagingDir: stagingDir,
      );

      // The whole closure travelled: task + checklist + item + note + image.
      expect(plan.entities, hasLength(5));
      final newIds = plan.entities.map((e) => e.meta.id).toSet();
      expect(newIds, hasLength(5));
      expect(
        newIds.intersection({'task-1', 'check-1', 'item-1', 'note-1', 'img-1'}),
        isEmpty,
        reason: 'every member gets a fresh id',
      );

      final task = plan.entities.whereType<Task>().single;
      final checklist = plan.entities.whereType<Checklist>().single;
      final item = plan.entities.whereType<ChecklistItem>().single;
      final image = plan.entities.whereType<JournalImage>().single;

      // Checklist wiring is remapped consistently.
      expect(task.data.checklistIds, [checklist.meta.id]);
      expect(checklist.data.linkedChecklistItems, [item.meta.id]);
      expect(checklist.data.linkedTasks, [task.meta.id]);
      expect(item.data.linkedChecklists, [checklist.meta.id]);
      expect(item.data.id, item.meta.id, reason: 'inner data id remapped too');

      // Dates preserved, vector clock cleared, category reference kept.
      for (final entity in plan.entities) {
        expect(entity.meta.createdAt, created, reason: entity.meta.id);
        expect(entity.meta.dateFrom, created);
        expect(entity.meta.vectorClock, isNull);
      }
      expect(task.categoryId, 'cat-1');

      // Insertion order: items before checklists before tasks.
      final order = plan.entities.toList();
      expect(order.indexOf(item), lessThan(order.indexOf(checklist)));
      expect(order.indexOf(checklist), lessThan(order.indexOf(task)));

      // Links remapped to the fresh ids, keeping their (basic) semantics.
      expect(plan.links, hasLength(2));
      for (final link in plan.links) {
        expect(link.fromId, task.meta.id);
        expect(newIds, contains(link.toId));
        expect(link.linkType, EntryLinkType.basic);
        expect(link.collapsed, isFalse);
      }

      // Media staged under the new name, bytes intact, target rewritten.
      expect(image.data.imageDirectory, demoImportMediaDirectory);
      expect(image.data.imageFile, '${image.meta.id}.jpg');
      final staged = plan.media.single;
      expect(staged.relativeTarget, '/demo_import/${image.meta.id}.jpg');
      expect(staged.stagedFile.readAsBytesSync(), [1, 2, 3, 4]);

      // Referenced category definition travels with its ORIGINAL id.
      expect(
        plan.definitions.whereType<CategoryDefinition>().single.id,
        'cat-1',
      );

      // The demo side is untouched: original rows still there, unchanged.
      final originalTask = await source.journalDb.journalEntityById('task-1');
      expect(
        originalTask!.maybeMap(
          task: (t) => t.data.checklistIds,
          orElse: () => null,
        ),
        ['check-1'],
      );
      expect(
        File(
          p.join(sourceRoot.path, 'images', '2026-07-20', 'img-1.jpg'),
        ).existsSync(),
        isTrue,
      );
    });

    test(
      'a media entity whose source file is gone keeps its ORIGINAL path '
      'instead of pointing at a demo_import file nothing will create',
      () async {
        await seedSourceWorld();
        // The file was cleaned up externally after the row was written.
        File(
          p.join(sourceRoot.path, 'images', '2026-07-20', 'img-1.jpg'),
        ).deleteSync();
        final copier = DemoDataCopier(newId: sequentialIds());

        final plan = await copier.prepare(
          selectedIds: {'task-1'},
          sourceDb: source.journalDb,
          sourceRoot: sourceRoot,
          stagingDir: stagingDir,
        );

        final image = plan.entities.whereType<JournalImage>().single;
        expect(plan.media, isEmpty, reason: 'nothing was staged');
        expect(
          image.data.imageDirectory,
          '/images/2026-07-20/',
          reason:
              'rewriting to demo_import would claim an imported file that '
              'was never imported',
        );
        expect(image.data.imageFile, 'img-1.jpg');
        expect(
          image.data.imageDirectory,
          isNot(demoImportMediaDirectory),
        );
      },
    );

    test('typed links keep their relationship semantics and collapsed flag '
        'through the plan', () async {
      await seedSourceWorld();
      final blocker = TestTaskFactory.create(
        id: 'task-2',
        title: 'Blocking mission',
        createdAt: created,
        dateFrom: created,
        dateTo: created,
      );
      await source.writeJournalEntity(blocker);
      await source.writeEntryLink(
        EntryLink.blocks(
          id: 'link-blocks',
          fromId: 'task-2',
          toId: 'task-1',
          createdAt: created,
          updatedAt: created,
          vectorClock: null,
          collapsed: true,
        ),
      );
      final copier = DemoDataCopier(newId: sequentialIds());

      final plan = await copier.prepare(
        selectedIds: {'task-1', 'task-2'},
        sourceDb: source.journalDb,
        sourceRoot: sourceRoot,
        stagingDir: stagingDir,
      );

      final blocks = plan.links.singleWhere(
        (link) => link.linkType == EntryLinkType.blocks,
      );
      expect(blocks.collapsed, isTrue);
      final tasksById = {
        for (final task in plan.entities.whereType<Task>())
          task.data.title: task.meta.id,
      };
      expect(blocks.fromId, tasksById['Blocking mission']);
      expect(blocks.toId, tasksById['My mission']);
    });

    test('cover art travels with its task: the image joins the closure and '
        'the coverArtId is remapped; a non-traveling id is dropped', () async {
      await seedSourceWorld();
      // Task whose cover image is referenced ONLY via coverArtId (no link).
      final coverImage = JournalImage(
        meta: TestMetadataFactory.create(id: 'cover-1', createdAt: created),
        data: ImageData(
          capturedAt: created,
          imageId: 'cover-image-id',
          imageFile: 'cover-1.jpg',
          imageDirectory: '/images/2026-07-20/',
        ),
      );
      final coveredBase = TestTaskFactory.create(
        id: 'task-covered',
        title: 'Covered mission',
        createdAt: created,
        dateFrom: created,
        dateTo: created,
      );
      final covered = coveredBase.copyWith(
        data: coveredBase.data.copyWith(coverArtId: 'cover-1'),
      );
      // Task whose coverArtId points at a SEEDED image — it must not carry
      // a dangling demo-world id into the real journal.
      final danglingBase = TestTaskFactory.create(
        id: 'task-dangling',
        title: 'Dangling mission',
        createdAt: created,
        dateFrom: created,
        dateTo: created,
      );
      final dangling = danglingBase.copyWith(
        data: danglingBase.data.copyWith(coverArtId: 'seeded-cover'),
      );
      await source.writeJournalEntity(coverImage);
      await source.writeJournalEntity(covered);
      await source.writeJournalEntity(dangling);
      await DemoSeedManifest(
        seedVersion: demoSeedVersion,
        seededAt: created.toUtc(),
        localeTag: 'en',
        seededJournalIds: const ['seeded-cover'],
        seededDefinitionIds: const [],
        seededAiConfigIds: const [],
      ).write(sourceRoot);
      final copier = DemoDataCopier(newId: sequentialIds());

      final plan = await copier.prepare(
        selectedIds: {'task-covered', 'task-dangling'},
        sourceDb: source.journalDb,
        sourceRoot: sourceRoot,
        stagingDir: stagingDir,
      );

      final image = plan.entities.whereType<JournalImage>().single;
      final byTitle = {
        for (final task in plan.entities.whereType<Task>())
          task.data.title: task,
      };
      expect(
        byTitle['Covered mission']!.data.coverArtId,
        image.meta.id,
        reason: 'the cover image traveled and the reference was remapped',
      );
      expect(
        byTitle['Dangling mission']!.data.coverArtId,
        isNull,
        reason: 'a seeded cover id must not dangle into the real world',
      );
    });

    test('a hidden link crosses hidden: the flag travels in the plan and is '
        'passed through to createLink on apply', () async {
      await seedSourceWorld();
      final hiddenNote = JournalEntry(
        meta: TestMetadataFactory.create(id: 'note-hidden', createdAt: created),
        entryText: const EntryText(plainText: 'Tucked away'),
      );
      await source.writeJournalEntity(hiddenNote);
      await source.writeEntryLink(
        EntryLink.basic(
          id: 'link-hidden',
          fromId: 'task-1',
          toId: 'note-hidden',
          createdAt: created,
          updatedAt: created,
          vectorClock: null,
          hidden: true,
        ),
      );
      final copier = DemoDataCopier(newId: sequentialIds());

      final plan = await copier.prepare(
        selectedIds: {'task-1'},
        sourceDb: source.journalDb,
        sourceRoot: sourceRoot,
        stagingDir: stagingDir,
      );

      final hiddenTarget = plan.entities
          .whereType<JournalEntry>()
          .singleWhere((entry) => entry.entryText?.plainText == 'Tucked away')
          .meta
          .id;
      final hiddenLink = plan.links.singleWhere(
        (link) => link.toId == hiddenTarget,
      );
      expect(hiddenLink.hidden, isTrue);
      expect(
        plan.links.where((link) => link.hidden),
        hasLength(1),
        reason: 'the ordinary links must not become hidden',
      );

      final persistence = MockPersistenceLogic();
      final targetDb = MockJournalDb();
      when(() => targetDb.getCategoryById(any())).thenAnswer((_) async => null);
      when(
        () => persistence.upsertEntityDefinition(any()),
      ).thenAnswer((_) async => 1);
      when(() => persistence.updateMetadata(any())).thenAnswer(
        (invocation) async => invocation.positionalArguments.first as Metadata,
      );
      when(
        () => persistence.createDbEntity(
          any(),
          shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
        ),
      ).thenAnswer((_) async => true);
      when(
        () => persistence.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          linkType: any(named: 'linkType'),
          collapsed: any(named: 'collapsed'),
          hidden: any(named: 'hidden'),
        ),
      ).thenAnswer((_) async => true);

      await copier.apply(
        plan,
        persistence: persistence,
        targetJournalDb: targetDb,
        targetRoot: targetRoot,
      );

      verify(
        () => persistence.createLink(
          fromId: any(named: 'fromId'),
          toId: hiddenTarget,
          linkType: any(named: 'linkType'),
          collapsed: any(named: 'collapsed'),
          hidden: true,
        ),
      ).called(1);
    });

    test('seeded ids cut the closure off (a note linked from a selected task '
        'but listed in the manifest stays behind)', () async {
      await seedSourceWorld();
      await DemoSeedManifest(
        seedVersion: demoSeedVersion,
        seededAt: created.toUtc(),
        localeTag: 'en',
        seededJournalIds: const ['note-1'],
        seededDefinitionIds: const [],
        seededAiConfigIds: const [],
      ).write(sourceRoot);
      final copier = DemoDataCopier(newId: sequentialIds());

      final plan = await copier.prepare(
        selectedIds: {'task-1'},
        sourceDb: source.journalDb,
        sourceRoot: sourceRoot,
        stagingDir: stagingDir,
      );

      expect(plan.entities.whereType<JournalEntry>(), isEmpty);
      // The link into the excluded note is dropped with it.
      expect(plan.links, hasLength(1));
    });
  });

  group('prepare defaults', () {
    test('the default id factory issues fresh UUIDs and the default staging '
        'directory lands in the OS temp dir', () async {
      await seedSourceWorld();
      final copier = DemoDataCopier();

      final plan = await copier.prepare(
        selectedIds: {'task-1'},
        sourceDb: source.journalDb,
        sourceRoot: sourceRoot,
      );
      final staging = plan.media.single.stagedFile.parent;
      addTearDown(() => staging.delete(recursive: true));

      final uuidPattern = RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
      );
      for (final entity in plan.entities) {
        expect(
          entity.meta.id,
          matches(uuidPattern),
          reason: 'default remapping must issue v4 UUIDs',
        );
      }
      expect(
        plan.entities.map((entity) => entity.meta.id),
        isNot(contains('task-1')),
      );
      expect(plan.media.single.stagedFile.existsSync(), isTrue);
      expect(p.basename(staging.path), startsWith('lotti_demo_copy_'));
    });
  });

  group('audio media', () {
    test('audio recordings travel like images: bytes staged under the new '
        'id, directory rewritten to the demo import path', () async {
      final audio = JournalAudio(
        meta: TestMetadataFactory.create(id: 'audio-1', createdAt: created),
        data: AudioData(
          dateFrom: created,
          dateTo: created,
          audioFile: 'note.m4a',
          audioDirectory: '/audio/2026-07-20/',
          duration: const Duration(seconds: 3),
        ),
      );
      File(p.join(sourceRoot.path, 'audio', '2026-07-20', 'note.m4a'))
        ..createSync(recursive: true)
        ..writeAsBytesSync([9, 8, 7]);
      await source.writeJournalEntity(audio);

      final copier = DemoDataCopier(newId: sequentialIds());
      final plan = await copier.prepare(
        selectedIds: {'audio-1'},
        sourceDb: source.journalDb,
        sourceRoot: sourceRoot,
        stagingDir: stagingDir,
      );

      final copied = plan.entities.whereType<JournalAudio>().single;
      expect(copied.meta.id, 'new-1');
      expect(copied.data.audioDirectory, demoImportMediaDirectory);
      expect(
        copied.data.audioFile,
        'new-1.m4a',
        reason: 'fresh name derived from the new id, extension kept',
      );
      final staged = plan.media.single;
      expect(staged.relativeTarget, '${demoImportMediaDirectory}new-1.m4a');
      expect(staged.stagedFile.readAsBytesSync(), [9, 8, 7]);
    });
  });

  group('apply', () {
    test('label definitions referenced by the copies are upserted when '
        'absent and left alone when present', () async {
      LabelDefinition label(String id) => LabelDefinition(
        id: id,
        name: 'Label $id',
        color: '#1F9CF5',
        createdAt: created,
        updatedAt: created,
        vectorClock: null,
        private: false,
      );
      final plan = DemoCopyPlan(
        entities: const [],
        links: const [],
        definitions: [label('label-new'), label('label-old')],
        media: const [],
      );
      final persistence = MockPersistenceLogic();
      final targetDb = MockJournalDb();
      when(
        () => targetDb.getLabelDefinitionById('label-new'),
      ).thenAnswer((_) async => null);
      when(
        () => targetDb.getLabelDefinitionById('label-old'),
      ).thenAnswer((_) async => label('label-old'));
      when(
        () => persistence.upsertEntityDefinition(any()),
      ).thenAnswer((_) async => 1);

      await DemoDataCopier(newId: sequentialIds()).apply(
        plan,
        persistence: persistence,
        targetJournalDb: targetDb,
        targetRoot: targetRoot,
      );

      final upserted = verify(
        () => persistence.upsertEntityDefinition(captureAny()),
      ).captured;
      expect(
        upserted.map((definition) => (definition as EntityDefinition).id),
        ['label-new'],
        reason: 'an existing label must never be clobbered by a re-copy',
      );
    });

    test('moves media, upserts absent definitions, writes entities through '
        'PersistenceLogic with fresh clocks, then recreates links', () async {
      await seedSourceWorld();
      final copier = DemoDataCopier(newId: sequentialIds());
      final plan = await copier.prepare(
        selectedIds: {'task-1'},
        sourceDb: source.journalDb,
        sourceRoot: sourceRoot,
        stagingDir: stagingDir,
      );

      final persistence = MockPersistenceLogic();
      final targetDb = MockJournalDb();
      when(() => targetDb.getCategoryById(any())).thenAnswer((_) async => null);
      when(
        () => persistence.upsertEntityDefinition(any()),
      ).thenAnswer((_) async => 1);
      when(() => persistence.updateMetadata(any())).thenAnswer((invocation) {
        final meta = invocation.positionalArguments.first as Metadata;
        return Future.syncValue(
          meta.copyWith(vectorClock: const VectorClock({'real-host': 7})),
        );
      });
      final mediaPresentAtInsert = <String, bool>{};
      when(
        () => persistence.createDbEntity(
          any(),
          shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
        ),
      ).thenAnswer((invocation) async {
        final entity = invocation.positionalArguments.first as JournalEntity;
        if (entity is JournalImage) {
          // The media contract: bytes are in place BEFORE the entity lands.
          mediaPresentAtInsert[entity.meta.id] = File(
            '${targetRoot.path}${entity.data.imageDirectory}'
            '${entity.data.imageFile}',
          ).existsSync();
        }
        return true;
      });
      when(
        () => persistence.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          linkType: any(named: 'linkType'),
          collapsed: any(named: 'collapsed'),
        ),
      ).thenAnswer((_) async => true);

      final copied = await copier.apply(
        plan,
        persistence: persistence,
        targetJournalDb: targetDb,
        targetRoot: targetRoot,
      );

      expect(copied, 5);

      // Media landed under the real root and was present before the insert.
      final image = plan.entities.whereType<JournalImage>().single;
      final targetFile = File(
        '${targetRoot.path}/demo_import/${image.meta.id}.jpg',
      );
      expect(targetFile.readAsBytesSync(), [1, 2, 3, 4]);
      expect(mediaPresentAtInsert[image.meta.id], isTrue);

      // Definitions were checked against the target and upserted through
      // the production (sync-enqueueing) path.
      final upserted = verify(
        () => persistence.upsertEntityDefinition(captureAny()),
      ).captured;
      expect(upserted.map((d) => (d as EntityDefinition).id), ['cat-1']);

      // Every entity got a fresh real-world vector clock and preserved dates.
      final written = verify(
        () => persistence.createDbEntity(
          captureAny(),
          shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
        ),
      ).captured.cast<JournalEntity>();
      expect(written, hasLength(5));
      for (final entity in written) {
        expect(
          entity.meta.vectorClock,
          const VectorClock({'real-host': 7}),
          reason: 'clock stamped via PersistenceLogic.updateMetadata',
        );
        expect(entity.meta.createdAt, created);
        expect(entity.meta.dateFrom, created);
      }

      // Links recreated for the remapped pairs.
      final linkCalls = verify(
        () => persistence.createLink(
          fromId: captureAny(named: 'fromId'),
          toId: captureAny(named: 'toId'),
          linkType: any(named: 'linkType'),
          collapsed: any(named: 'collapsed'),
        ),
      ).captured;
      expect(linkCalls, hasLength(4)); // 2 links x (fromId, toId)
    });

    test(
      'indexes every written entity in the target FTS5 index (createDbEntity '
      'never does), and an index failure does not abort the copy',
      () async {
        await seedSourceWorld();
        final copier = DemoDataCopier(newId: sequentialIds());
        final plan = await copier.prepare(
          selectedIds: {'task-1'},
          sourceDb: source.journalDb,
          sourceRoot: sourceRoot,
          stagingDir: stagingDir,
        );

        final persistence = MockPersistenceLogic();
        final targetDb = MockJournalDb();
        final targetFts = MockFts5Db();
        when(
          () => targetDb.getCategoryById(any()),
        ).thenAnswer((_) async => null);
        when(
          () => persistence.upsertEntityDefinition(any()),
        ).thenAnswer((_) async => 1);
        when(() => persistence.updateMetadata(any())).thenAnswer(
          (invocation) async =>
              invocation.positionalArguments.first as Metadata,
        );
        when(
          () => persistence.createDbEntity(
            any(),
            shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
          ),
        ).thenAnswer((_) async => true);
        when(
          () => persistence.createLink(
            fromId: any(named: 'fromId'),
            toId: any(named: 'toId'),
            linkType: any(named: 'linkType'),
            collapsed: any(named: 'collapsed'),
          ),
        ).thenAnswer((_) async => true);
        // The task's index write fails; everything else succeeds.
        when(() => targetFts.indexEntities(any())).thenAnswer((
          invocation,
        ) async {
          final batch = invocation.positionalArguments.first as List;
          if (batch.single is Task) throw StateError('fts locked');
        });

        final copied = await copier.apply(
          plan,
          persistence: persistence,
          targetJournalDb: targetDb,
          targetRoot: targetRoot,
          targetFts: targetFts,
        );

        expect(copied, 5, reason: 'the FTS failure must not abort the copy');
        final indexed = verify(
          () => targetFts.indexEntities(captureAny()),
        ).captured.expand((batch) => batch as List<JournalEntity>);
        expect(
          indexed.map((entity) => entity.meta.id).toSet(),
          plan.entities.map((entity) => entity.meta.id).toSet(),
          reason: 'every applied entity is offered to the FTS index',
        );
      },
    );

    test('an already-present definition is NOT overwritten (idempotent '
        're-copy keeps real-world edits)', () async {
      await seedSourceWorld();
      final copier = DemoDataCopier(newId: sequentialIds());
      final plan = await copier.prepare(
        selectedIds: {'task-1'},
        sourceDb: source.journalDb,
        sourceRoot: sourceRoot,
        stagingDir: stagingDir,
      );

      final persistence = MockPersistenceLogic();
      final targetDb = MockJournalDb();
      when(() => targetDb.getCategoryById('cat-1')).thenAnswer(
        (_) async => CategoryDefinition(
          id: 'cat-1',
          createdAt: created,
          updatedAt: created,
          name: 'Renamed in real world',
          vectorClock: null,
          private: false,
          active: true,
        ),
      );
      when(() => persistence.updateMetadata(any())).thenAnswer(
        (invocation) async => invocation.positionalArguments.first as Metadata,
      );
      when(
        () => persistence.createDbEntity(
          any(),
          shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
        ),
      ).thenAnswer((_) async => true);
      when(
        () => persistence.createLink(
          fromId: any(named: 'fromId'),
          toId: any(named: 'toId'),
          linkType: any(named: 'linkType'),
          collapsed: any(named: 'collapsed'),
        ),
      ).thenAnswer((_) async => true);

      await copier.apply(
        plan,
        persistence: persistence,
        targetJournalDb: targetDb,
        targetRoot: targetRoot,
      );

      verifyNever(() => persistence.upsertEntityDefinition(any()));
    });
  });

  group('AI setup copy', () {
    AiConfig provider(String id) => AiConfig.inferenceProvider(
      id: id,
      baseUrl: 'https://example.test',
      apiKey: 'key-$id',
      name: 'Provider $id',
      createdAt: created,
      inferenceProviderType: InferenceProviderType.gemini,
    );

    AiConfig model(String id, String providerId) => AiConfig.model(
      id: id,
      name: 'Model $id',
      providerModelId: 'wire-$id',
      inferenceProviderId: providerId,
      createdAt: created,
      inputModalities: const [Modality.text],
      outputModalities: const [Modality.text],
      isReasoningModel: false,
    );

    AiConfig profile(
      String id,
      String thinkingModelId,
      List<String> skillIds, {
      String? imageRecognitionModelId,
      String? chatModelId,
      String? audioPostProcessingModelId,
      String? speechModelId,
    }) => AiConfig.inferenceProfile(
      id: id,
      name: 'Profile $id',
      createdAt: created,
      thinkingModelId: thinkingModelId,
      imageRecognitionModelId: imageRecognitionModelId,
      chatModelId: chatModelId,
      audioPostProcessingModelId: audioPostProcessingModelId,
      speechModelId: speechModelId,
      skillAssignments: [
        for (final skillId in skillIds)
          SkillAssignment(skillId: skillId, automate: true),
      ],
    );

    AiConfig skill(String id) => AiConfig.skill(
      id: id,
      name: 'Skill $id',
      createdAt: created,
      skillType: SkillType.transcription,
      requiredInputModalities: const [Modality.text],
      systemInstructions: 'sys',
      userInstructions: 'user',
    );

    /// Seeds fixture + user AI configs and the manifest listing the fixtures.
    Future<void> seedAiConfigs() async {
      for (final config in [
        provider('fixture-provider'),
        provider('user-provider'),
        model('fixture-model', 'fixture-provider'),
        // Auto-backfilled against a FICTIONAL provider: not in the manifest,
        // but bound to a fixture — must never travel.
        model('backfill-model', 'fixture-provider'),
        model('user-model', 'user-provider'),
        profile('fixture-profile', 'fixture-model', const []),
        // User profile whose optional image slot references a FICTIONAL
        // model and whose assignments include a seeded skill — both must be
        // pruned on the crossing.
        profile(
          'user-profile',
          'user-model',
          const ['user-skill', 'seeded-skill'],
          imageRecognitionModelId: 'fixture-model',
          chatModelId: 'fixture-model',
          audioPostProcessingModelId: 'fixture-model',
          speechModelId: 'fixture-model',
        ),
        // User profile whose REQUIRED thinking slot is a fictional model:
        // it would arrive fundamentally broken, so it must stay behind
        // even though an optional slot references a carried model.
        profile(
          'broken-thinking-profile',
          'fixture-model',
          const [],
          imageRecognitionModelId: 'user-model',
        ),
        skill('seeded-skill'),
        skill('user-skill'),
      ]) {
        await source.writeAiConfig(config);
      }
      await DemoSeedManifest(
        seedVersion: demoSeedVersion,
        seededAt: created.toUtc(),
        localeTag: 'en',
        seededJournalIds: const [],
        seededDefinitionIds: const [],
        seededAiConfigIds: const [
          'fixture-provider',
          'fixture-model',
          'fixture-profile',
          'seeded-skill',
        ],
      ).write(sourceRoot);
    }

    test('prepare carries the selected provider with its models, referencing '
        'profiles and their skills — SAME ids, fixtures excluded even when '
        'selected', () async {
      await seedAiConfigs();
      final copier = DemoDataCopier(newId: sequentialIds());

      final plan = await copier.prepare(
        selectedIds: {},
        // The fixture id is selected too — it must be dropped, not carried.
        selectedAiProviderIds: {'user-provider', 'fixture-provider'},
        sourceDb: source.journalDb,
        sourceAiConfigs: AiConfigRepository(source.aiConfigDb),
        sourceRoot: sourceRoot,
        stagingDir: stagingDir,
      );

      expect(plan.entities, isEmpty);
      expect(
        plan.aiConfigs.map((config) => config.id),
        ['user-provider', 'user-model', 'user-profile', 'user-skill'],
        reason:
            'original ids preserved, insertion order providers → models → '
            'profiles → skills; the seeded skill assignment, the model '
            'backfilled onto a fixture provider, and the profile whose '
            'required thinking slot is a fixture model all stay behind',
      );
      final carriedProfile = plan.aiConfigs
          .whereType<AiConfigInferenceProfile>()
          .single;
      expect(carriedProfile.chatModelId, isNull);
      expect(carriedProfile.audioPostProcessingModelId, isNull);
      expect(carriedProfile.speechModelId, isNull);
      expect(
        carriedProfile.imageRecognitionModelId,
        isNull,
        reason:
            'an optional slot referencing a non-traveling model is cleared, '
            'never left dangling into the demo world',
      );
      expect(
        carriedProfile.skillAssignments.map((a) => a.skillId),
        ['user-skill'],
        reason: 'assignments pointing at seeded fixture skills are pruned',
      );
      expect(plan.isEmpty, isFalse);
    });

    test('prepare without an AI selection carries no AI configs', () async {
      await seedAiConfigs();
      final copier = DemoDataCopier(newId: sequentialIds());

      final plan = await copier.prepare(
        selectedIds: {},
        sourceDb: source.journalDb,
        sourceAiConfigs: AiConfigRepository(source.aiConfigDb),
        sourceRoot: sourceRoot,
        stagingDir: stagingDir,
      );

      expect(plan.aiConfigs, isEmpty);
      expect(plan.isEmpty, isTrue);
    });

    test('apply writes AI configs with their original ids and skips any id '
        'already present in the real world — a tombstoned skill is neither '
        'resurrected nor left assigned on the copied profile', () async {
      await seedAiConfigs();
      final copier = DemoDataCopier(newId: sequentialIds());
      final plan = await copier.prepare(
        selectedIds: {},
        selectedAiProviderIds: {'user-provider'},
        sourceDb: source.journalDb,
        sourceAiConfigs: AiConfigRepository(source.aiConfigDb),
        sourceRoot: sourceRoot,
        stagingDir: stagingDir,
      );

      final persistence = MockPersistenceLogic();
      final targetDb = MockJournalDb();
      final targetAi = MockAiConfigRepository();
      // The skill was deleted in the real world: its tombstone must win.
      when(
        () => targetAi.getConfigById(
          any(),
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((invocation) async {
        final id = invocation.positionalArguments.first as String;
        return id == 'user-skill'
            ? skill('user-skill').copyWith(deletedAt: created)
            : null;
      });
      when(() => targetAi.saveConfig(any())).thenAnswer((_) async {});

      final copied = await copier.apply(
        plan,
        persistence: persistence,
        targetJournalDb: targetDb,
        targetRoot: targetRoot,
        targetAiConfigs: targetAi,
      );

      final saved = verify(
        () => targetAi.saveConfig(captureAny()),
      ).captured.cast<AiConfig>();
      expect(
        saved.map((config) => config.id),
        ['user-provider', 'user-model', 'user-profile'],
        reason: 'the tombstoned skill is never resurrected',
      );
      expect(
        saved.whereType<AiConfigInferenceProfile>().single.skillAssignments,
        isEmpty,
        reason:
            'the assignment pointing at the target-tombstoned skill must be '
            'pruned — the saved profile may only reference configs that are '
            'live in the target',
      );
      // Existence checks used includeDeleted so tombstones read as present.
      verify(
        () => targetAi.getConfigById('user-skill', includeDeleted: true),
      ).called(1);
      expect(copied, 3);
    });

    test('a dependency tombstoned in the TARGET takes its carried dependents '
        'down with it: dead model → dead profile → orphaned skill', () async {
      await seedAiConfigs();
      final logger = MockDomainLogger();
      getIt.registerSingleton<DomainLogger>(logger);
      final copier = DemoDataCopier(newId: sequentialIds());
      final plan = await copier.prepare(
        selectedIds: {},
        selectedAiProviderIds: {'user-provider'},
        sourceDb: source.journalDb,
        sourceAiConfigs: AiConfigRepository(source.aiConfigDb),
        sourceRoot: sourceRoot,
        stagingDir: stagingDir,
      );

      final persistence = MockPersistenceLogic();
      final targetDb = MockJournalDb();
      final targetAi = MockAiConfigRepository();
      // The real world once had (and deleted) the model the carried profile
      // thinks with.
      when(
        () => targetAi.getConfigById(
          any(),
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((invocation) async {
        final id = invocation.positionalArguments.first as String;
        return id == 'user-model'
            ? model('user-model', 'user-provider').copyWith(deletedAt: created)
            : null;
      });
      when(() => targetAi.saveConfig(any())).thenAnswer((_) async {});

      final copied = await copier.apply(
        plan,
        persistence: persistence,
        targetJournalDb: targetDb,
        targetRoot: targetRoot,
        targetAiConfigs: targetAi,
      );

      final saved = verify(
        () => targetAi.saveConfig(captureAny()),
      ).captured.cast<AiConfig>();
      expect(
        saved.map((config) => config.id),
        ['user-provider'],
        reason:
            'the model is tombstoned in the target, so the profile that '
            'thinks with it and the skill only that profile assigned must '
            'both stay behind — copied configs may never point at deleted '
            'dependencies',
      );
      expect(copied, 1);
      verify(
        () => logger.log(
          LogDomain.general,
          any(that: contains('dropping copied profile user-profile')),
          subDomain: 'demoDataCopier',
        ),
      ).called(1);
    });

    /// Prepares the user-provider AI plan and applies it against a target
    /// whose existing configs are [existingInTarget]; returns the saved ids.
    Future<List<String>> applyAgainstTarget(
      Map<String, AiConfig> existingInTarget,
    ) async {
      await seedAiConfigs();
      final copier = DemoDataCopier(newId: sequentialIds());
      final plan = await copier.prepare(
        selectedIds: {},
        selectedAiProviderIds: {'user-provider'},
        sourceDb: source.journalDb,
        sourceAiConfigs: AiConfigRepository(source.aiConfigDb),
        sourceRoot: sourceRoot,
        stagingDir: stagingDir,
      );
      final targetAi = MockAiConfigRepository();
      when(
        () => targetAi.getConfigById(
          any(),
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer(
        (invocation) async =>
            existingInTarget[invocation.positionalArguments.first as String],
      );
      final savedIds = <String>[];
      when(() => targetAi.saveConfig(any())).thenAnswer(
        (invocation) async => savedIds.add(
          (invocation.positionalArguments.first as AiConfig).id,
        ),
      );

      await copier.apply(
        plan,
        persistence: MockPersistenceLogic(),
        targetJournalDb: MockJournalDb(),
        targetRoot: targetRoot,
        targetAiConfigs: targetAi,
      );

      return savedIds;
    }

    test('a provider tombstoned in the TARGET drops every carried model on '
        'it, and the profile thinking with that model with them', () async {
      final logger = MockDomainLogger();
      getIt.registerSingleton<DomainLogger>(logger);

      final savedIds = await applyAgainstTarget({
        'user-provider': provider(
          'user-provider',
        ).copyWith(deletedAt: created),
      });

      expect(savedIds, isEmpty);
      verify(
        () => logger.log(
          LogDomain.general,
          any(
            that: contains(
              'dropping copied model user-model: its provider user-provider '
              'is deleted in the target',
            ),
          ),
          subDomain: 'demoDataCopier',
        ),
      ).called(1);
    });

    test('a target with none of the carried ids receives the whole carried '
        'set in dependency order, optional model slots still pointing at '
        'models that made it', () async {
      await seedAiConfigs();
      // A second user profile whose optional chat slot uses a carried model.
      await source.writeAiConfig(
        profile(
          'user-chat-profile',
          'user-model',
          const [],
          chatModelId: 'user-model',
          audioPostProcessingModelId: 'user-model',
        ),
      );
      final copier = DemoDataCopier(newId: sequentialIds());
      final plan = await copier.prepare(
        selectedIds: {},
        selectedAiProviderIds: {'user-provider'},
        sourceDb: source.journalDb,
        sourceAiConfigs: AiConfigRepository(source.aiConfigDb),
        sourceRoot: sourceRoot,
        stagingDir: stagingDir,
      );
      final targetAi = MockAiConfigRepository();
      when(
        () => targetAi.getConfigById(
          any(),
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((_) async => null);
      final saved = <AiConfig>[];
      when(() => targetAi.saveConfig(any())).thenAnswer(
        (invocation) async =>
            saved.add(invocation.positionalArguments.first as AiConfig),
      );

      await copier.apply(
        plan,
        persistence: MockPersistenceLogic(),
        targetJournalDb: MockJournalDb(),
        targetRoot: targetRoot,
        targetAiConfigs: targetAi,
      );

      // The copier promises tiers — providers, then models, then profiles,
      // then skills — and nothing about the order *within* a tier. Both
      // profiles here carry the same `created`, and `configsByType` is
      // ORDER BY created_at DESC, so which of two tied rows comes back
      // first is SQLite's choice: this asserted one permutation of that tie
      // and failed on CI the day it broke the other way.
      final savedIds = saved.map((config) => config.id).toList();
      int at(String id) => savedIds.indexOf(id);
      expect(savedIds, hasLength(5));
      expect(savedIds.toSet(), {
        'user-provider',
        'user-model',
        'user-profile',
        'user-chat-profile',
        'user-skill',
      });
      expect(at('user-provider'), lessThan(at('user-model')));
      expect(at('user-model'), lessThan(at('user-profile')));
      expect(at('user-model'), lessThan(at('user-chat-profile')));
      expect(at('user-profile'), lessThan(at('user-skill')));
      expect(at('user-chat-profile'), lessThan(at('user-skill')));
      final chatProfile = saved
          .whereType<AiConfigInferenceProfile>()
          .singleWhere((config) => config.id == 'user-chat-profile');
      expect(chatProfile.chatModelId, 'user-model');
      expect(chatProfile.audioPostProcessingModelId, 'user-model');
    });

    test('a profile already live in the TARGET is not re-saved, but the '
        'carried skill it assigns still travels', () async {
      final savedIds = await applyAgainstTarget({
        'user-profile': profile('user-profile', 'user-model', const [
          'user-skill',
        ]),
      });

      expect(savedIds, ['user-provider', 'user-model', 'user-skill']);
    });

    test('task profileId and category defaultProfileId survive only when the '
        'referenced profile is usable in the target — carried, or already '
        'present there', () async {
      await seedAiConfigs();
      await source.writeEntityDefinition(
        CategoryDefinition(
          id: 'cat-wired',
          createdAt: created,
          updatedAt: created,
          name: 'Wired Ops',
          vectorClock: null,
          private: false,
          active: true,
          defaultProfileId: 'user-profile',
        ),
      );
      await source.writeEntityDefinition(
        CategoryDefinition(
          id: 'cat-dangling',
          createdAt: created,
          updatedAt: created,
          name: 'Dangling Ops',
          vectorClock: null,
          private: false,
          active: true,
          defaultProfileId: 'demo-only-profile',
        ),
      );
      Task taskWithProfile(String id, String? categoryId, String profileId) {
        final base = TestTaskFactory.create(
          id: id,
          title: 'Task $id',
          createdAt: created,
          dateFrom: created,
          dateTo: created,
          categoryId: categoryId,
        );
        return base.copyWith(data: base.data.copyWith(profileId: profileId));
      }

      await source.writeJournalEntity(
        taskWithProfile('task-carried', 'cat-wired', 'user-profile'),
      );
      await source.writeJournalEntity(
        taskWithProfile('task-dangling', 'cat-dangling', 'demo-only-profile'),
      );
      await source.writeJournalEntity(
        taskWithProfile('task-bundled', null, 'bundled-profile'),
      );
      final copier = DemoDataCopier(newId: sequentialIds());

      final plan = await copier.prepare(
        selectedIds: {'task-carried', 'task-dangling', 'task-bundled'},
        selectedAiProviderIds: {'user-provider'},
        sourceDb: source.journalDb,
        sourceAiConfigs: AiConfigRepository(source.aiConfigDb),
        sourceRoot: sourceRoot,
        stagingDir: stagingDir,
      );

      final persistence = MockPersistenceLogic();
      final targetDb = MockJournalDb();
      final targetAi = MockAiConfigRepository();
      when(() => targetDb.getCategoryById(any())).thenAnswer((_) async => null);
      when(
        () => persistence.upsertEntityDefinition(any()),
      ).thenAnswer((_) async => 1);
      when(() => persistence.updateMetadata(any())).thenAnswer(
        (invocation) async => invocation.positionalArguments.first as Metadata,
      );
      when(
        () => persistence.createDbEntity(
          any(),
          shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
        ),
      ).thenAnswer((_) async => true);
      // 'bundled-profile' is live in the target (the user connected the same
      // provider in the real world); everything else is absent.
      when(
        () => targetAi.getConfigById(
          any(),
          includeDeleted: any(named: 'includeDeleted'),
        ),
      ).thenAnswer((invocation) async {
        final id = invocation.positionalArguments.first as String;
        return id == 'bundled-profile'
            ? profile('bundled-profile', 'bundled-model', const [])
            : null;
      });
      when(() => targetAi.saveConfig(any())).thenAnswer((_) async {});

      await copier.apply(
        plan,
        persistence: persistence,
        targetJournalDb: targetDb,
        targetRoot: targetRoot,
        targetAiConfigs: targetAi,
      );

      final writtenByTitle = {
        for (final task in verify(
          () => persistence.createDbEntity(
            captureAny(),
            shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
          ),
        ).captured.cast<JournalEntity>().whereType<Task>())
          task.data.title: task,
      };
      expect(
        writtenByTitle['Task task-carried']!.data.profileId,
        'user-profile',
        reason: 'the profile travels in the same plan, so the wiring holds',
      );
      expect(
        writtenByTitle['Task task-dangling']!.data.profileId,
        isNull,
        reason:
            'the demo-only profile does not land in the target, so the '
            'reference must be cleared instead of resolving to nothing',
      );
      expect(
        writtenByTitle['Task task-bundled']!.data.profileId,
        'bundled-profile',
        reason: 'a profile already live in the target stays referenced',
      );

      final upsertedByName = {
        for (final definition in verify(
          () => persistence.upsertEntityDefinition(captureAny()),
        ).captured.cast<EntityDefinition>().whereType<CategoryDefinition>())
          definition.name: definition,
      };
      expect(
        upsertedByName['Wired Ops']!.defaultProfileId,
        'user-profile',
      );
      expect(
        upsertedByName['Dangling Ops']!.defaultProfileId,
        isNull,
        reason:
            'a copied category must not default to a profile the target '
            'does not have',
      );
    });

    test('apply throws when a plan carries AI configs but no target '
        'repository was provided', () async {
      await seedAiConfigs();
      final copier = DemoDataCopier(newId: sequentialIds());
      final plan = await copier.prepare(
        selectedIds: {},
        selectedAiProviderIds: {'user-provider'},
        sourceDb: source.journalDb,
        sourceAiConfigs: AiConfigRepository(source.aiConfigDb),
        sourceRoot: sourceRoot,
        stagingDir: stagingDir,
      );

      await expectLater(
        copier.apply(
          plan,
          persistence: MockPersistenceLogic(),
          targetJournalDb: MockJournalDb(),
          targetRoot: targetRoot,
        ),
        throwsArgumentError,
      );
    });
  });
}
