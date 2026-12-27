import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/social_post_data.dart';
import 'package:lotti/features/social_import/model/social_export.dart';
import 'package:lotti/features/social_import/service/social_import_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/services/metadata_service.dart';
import 'package:lotti/utils/file_utils.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:lotti/utils/video_utils.dart';
import 'package:path/path.dart' as p;

import '../../../helpers/fallbacks.dart';
import '../../../helpers/real_journal_persistence.dart';
import '../social_export_fixtures.dart';

final _day = DateTime(2012, 3, 15, 10);

SocialExportMedia _photo(
  String name, {
  String extension = 'jpg',
  DateTime? at,
}) => SocialExportMedia(
  key: name,
  path: 'posts/media/$name.$extension',
  at: at ?? _day,
);

/// A journal that takes no entry in [refused].
class _RefusingPersistenceLogic extends PersistenceLogic {
  new() : super(services: buildPersistenceServices());

  final refused = <String>{};

  /// Runs right before a link is written on its own.
  Future<void> Function(String fromId, String toId)? beforeLink;

  @override
  Future<bool> createLink({
    required String fromId,
    required String toId,
    bool collapsed = false,
    bool hidden = false,
    EntryLinkType linkType = EntryLinkType.basic,
    Future<bool> Function()? precondition,
  }) async {
    await beforeLink?.call(fromId, toId);
    return super.createLink(
      fromId: fromId,
      toId: toId,
      collapsed: collapsed,
      hidden: hidden,
      linkType: linkType,
      precondition: precondition,
    );
  }

  /// Runs right before an entry is written.
  Future<void> Function(JournalEntity entry)? beforeWrite;

  /// Runs once, after an entry was read to be changed and before that is
  /// written.
  Future<void> Function()? meanwhile;

  @override
  Future<bool?> updateDbEntity(
    JournalEntity journalEntity, {
    String? linkedId,
    bool enqueueSync = true,
    Future<void> Function()? beforeNotify,
    Future<bool> Function()? precondition,
  }) async {
    final first = meanwhile;
    meanwhile = null;
    await first?.call();
    if (refused.contains(journalEntity.meta.id)) return null;
    return super.updateDbEntity(
      journalEntity,
      linkedId: linkedId,
      enqueueSync: enqueueSync,
      beforeNotify: beforeNotify,
      precondition: precondition,
    );
  }

  @override
  Future<bool?> createDbEntity(
    JournalEntity journalEntity, {
    bool shouldAddGeolocation = true,
    bool enqueueSync = true,
    String? linkedId,
    bool linkCollapsed = false,
    Future<bool> Function()? precondition,
  }) async {
    await beforeWrite?.call(journalEntity);
    return !refused.contains(journalEntity.meta.id) &&
        (await super.createDbEntity(
              journalEntity,
              shouldAddGeolocation: shouldAddGeolocation,
              enqueueSync: enqueueSync,
              linkedId: linkedId,
              linkCollapsed: linkCollapsed,
              precondition: precondition,
            ) ??
            false);
  }
}

SocialExportPost _post(
  String key, {
  List<SocialExportMedia> media = const [],
  SocialPlatform platform = SocialPlatform.facebook,
  Geolocation? place,
}) => SocialExportPost(
  place: place,
  key: key,
  at: _day,
  text: 'Post $key',
  data: SocialPostData(platform: platform),
  media: media,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final real = RealJournalPersistence();
  late Directory folder;
  late SocialImportService service;
  late _RefusingPersistenceLogic journal;

  setUpAll(registerAllFallbackValues);

  setUp(() async {
    await real.setUp(
      persistenceLogic: () => journal = _RefusingPersistenceLogic(),
    );
    folder = Directory.systemTemp.createTempSync('social_import');
    service = SocialImportService(
      db: real.journalDb,
      persistence: real.persistenceLogic,
      readVideo: (path) async => const Duration(seconds: 8),
      toJpeg: (source, target) async {
        final picture = File(source).readAsStringSync();
        if (picture.contains('broken')) return false;
        if (picture.contains('full')) {
          throw const FileSystemException('No space left on device');
        }
        File(target).writeAsStringSync('jpeg of $picture');
        return true;
      },
    );
  });

  tearDown(() async {
    await real.tearDown();
    folder.deleteSync(recursive: true);
  });

  String zipOf(List<String> photos) => writeZip(folder, 'export.zip', {
    for (final name in photos) 'posts/media/$name': name.codeUnits,
  });

  Future<SocialImportResult> store(
    List<SocialExportPost> posts, {
    List<String>? zips,
    String? categoryId,
    bool Function()? isCancelled,
    void Function(int done, SocialImportResult soFar)? onProgress,
    Set<String>? counted,
  }) => service.store(
    posts,
    archivePaths: zips ?? [zipOf(const [])],
    counted: counted ?? {},
    categoryId: categoryId,
    isCancelled: isCancelled,
    onProgress: onProgress,
  );

  Future<List<JournalEntity>> entries(String type) async =>
      real.journalDb.getJournalEntities(
        types: [type],
        starredStatuses: const [true, false],
        privateStatuses: const [true, false],
        flaggedStatuses: const [0, 1],
        ids: null,
      );

  test('a post is stored at its own date with its photo linked', () async {
    final result = await store(
      [
        _post('1', media: [_photo('ice')]),
      ],
      zips: [
        zipOf(['ice.jpg']),
      ],
      categoryId: 'memories',
    );

    expect((result.posts, result.photos, result.failed), (1, 1, 0));
    final post = (await entries('SocialPost')).single as SocialPostEntry;
    expect(post.meta.dateFrom, _day);
    expect(post.meta.categoryId, 'memories');
    expect(post.entryText?.plainText, 'Post 1\n');

    final image =
        (await real.journalDb.getLinkedEntities(post.meta.id)).single
            as JournalImage;
    // Agents read a photo's text, and imported posts go to none.
    expect(image.entryText, isNull);
    expect(image.meta.categoryId, 'memories');
    expect(File(getFullImagePath(image)).readAsStringSync(), 'ice.jpg');
  });

  test('posts of the same second on two platforms are two posts', () async {
    final posts = [
      for (final platform in [
        SocialPlatform.facebook,
        SocialPlatform.instagram,
      ])
        _post('1', platform: platform),
    ];
    await store(posts);

    expect(await entries('SocialPost'), hasLength(2));
    expect((await service.plan(posts)).known, 2);
  });

  test('a second import adds only what is new', () async {
    final zips = [
      zipOf(['ice.jpg', 'snow.jpg']),
    ];
    await store([
      _post('1', media: [_photo('ice')]),
    ], zips: zips);

    final again = await store([
      _post('1', media: [_photo('ice'), _photo('snow')]),
      _post('2'),
    ], zips: zips);

    expect((again.posts, again.photos), (1, 1));
    expect(await entries('SocialPost'), hasLength(2));
    expect(await entries('JournalImage'), hasLength(2));
  });

  test('what the user wrote since stays as they wrote it', () async {
    await store([_post('1')]);
    final post = (await entries('SocialPost')).single;
    await real.persistenceLogic.updateEntity(
      post.meta.id,
      (stored) => stored.copyWith(meta: stored.meta.copyWith(starred: true)),
    );

    await store([_post('1')]);

    expect((await entries('SocialPost')).single.meta.starred, isTrue);
  });

  test(
    'a post the user deleted does not come back, nor do its photos',
    () async {
      final zips = [
        zipOf(['ice.jpg', 'snow.jpg']),
      ];
      await store([
        _post('1', media: [_photo('ice')]),
      ], zips: zips);
      final post = (await entries('SocialPost')).single;
      await real.journalRepository().deleteJournalEntity(post.meta.id);

      final again = await store([
        _post('1', media: [_photo('ice'), _photo('snow')]),
      ], zips: zips);

      expect((again.posts, again.photos, again.missing), (0, 0, 0));
      expect(await entries('SocialPost'), isEmpty);
    },
  );

  test('says what it had to leave out, and stores the rest', () async {
    final result = await store(
      [
        _post(
          '1',
          media: [
            _photo('gone'),
            _photo('broken', extension: 'avif'),
            _photo('odd', extension: 'psd'),
            _photo('ice'),
          ],
        ),
      ],
      zips: [
        zipOf(['broken.avif', 'odd.psd', 'ice.jpg']),
      ],
    );

    expect((result.posts, result.photos), (1, 1));
    expect((result.missing, result.unreadable, result.failed), (1, 2, 0));
    final post = (await entries('SocialPost')).single as SocialPostEntry;
    expect(post.data.mediaIds, hasLength(4));
  });

  test('what the journal does not take is counted, and comes with the next '
      'import', () async {
    final posts = [
      _post('1', media: [_photo('ice')]),
      _post('2'),
    ];
    final zips = [
      zipOf(['ice.jpg']),
    ];
    final photo = MetadataService.deterministicId('social:facebook:media:ice');
    journal.refused.addAll([SocialImportService.postIdOf(posts[1]), photo]);

    final first = await store(posts, zips: zips);
    expect((first.posts, first.photos, first.failed), (1, 0, 2));

    journal.refused.clear();
    final second = await store(posts, zips: zips);
    expect((second.posts, second.photos, second.failed), (1, 1, 0));
  });

  test('a photo that cannot be written stops the import', () async {
    final posts = [
      _post('1', media: [_photo('ice')]),
    ];
    final zips = [
      zipOf(['ice.jpg']),
    ];
    await store(posts, zips: zips);
    final image = (await entries('JournalImage')).single as JournalImage;
    // Something else is in its place, and the journal has forgotten it.
    final file = File(getFullImagePath(image))..deleteSync();
    Directory('${file.path}/inside').createSync(recursive: true);
    await real.journalDb.customStatement('DELETE FROM journal');

    await expectLater(
      store(posts, zips: zips),
      throwsA(isA<FileSystemException>()),
    );
    expect(await entries('SocialPost'), isEmpty);
  });

  test('an import that breaks off says what it had stored', () async {
    final reported = <SocialImportResult>[];

    await expectLater(
      store(
        [
          _post('1', media: [_photo('ice')]),
          _post('2', media: [_photo('full', extension: 'avif')]),
        ],
        zips: [
          zipOf(['ice.jpg', 'full.avif']),
        ],
        onProgress: (_, soFar) => reported.add(soFar),
      ),
      throwsA(isA<FileSystemException>()),
    );

    expect((reported.last.posts, reported.last.photos), (2, 1));
  });

  test('stops between two photos of a post, and the next import adds the '
      'rest', () async {
    final names = ['ice', 'snow', 'seal'];
    final posts = [
      _post('1', media: [for (final name in names) _photo(name)]),
    ];
    final zips = [
      zipOf([for (final name in names) '$name.jpg']),
    ];
    var stopped = false;
    journal.beforeWrite = (entry) async => stopped = entry is JournalImage;
    Iterable<File> files() =>
        Directory(p.join(getDocumentsDirectory().path, 'images'))
            .listSync(recursive: true)
            .whereType<File>()
            .where((it) => it.path.endsWith('.jpg'));

    final first = await store(posts, zips: zips, isCancelled: () => stopped);

    expect((first.posts, first.photos, first.cancelled), (1, 1, true));
    // What was unpacked for nothing is gone again.
    expect(files(), hasLength(1));

    final second = await store(posts, zips: zips);

    expect((second.posts, second.photos, second.cancelled), (0, 2, false));
    expect(files(), hasLength(3));
    expect(
      await real.journalDb.getLinkedEntities(
        SocialImportService.postIdOf(posts.single),
      ),
      hasLength(3),
    );
  });

  test('a photo two days share is found where its entry says', () async {
    await store(
      [
        _post('1', media: [_photo('ice')]),
        _post('2', media: [_photo('ice', at: DateTime(2013))]),
      ],
      zips: [
        zipOf(['ice.jpg']),
      ],
    );

    final image = (await entries('JournalImage')).single as JournalImage;
    expect(File(getFullImagePath(image)).existsSync(), isTrue);
  });

  test(
    'an entry whose deletion syncs during the import stays deleted',
    () async {
      final posts = [_post('1'), _post('2')];
      final gone = SocialImportService.postIdOf(posts.first);
      journal.beforeWrite = (entry) async {
        if (entry.meta.id != gone) return;
        await real.journalDb.updateJournalEntity(
          entry.copyWith(meta: entry.meta.copyWith(deletedAt: _day)),
        );
      };

      await store(posts);

      expect(
        (await entries('SocialPost')).map((it) => it.meta.id),
        [SocialImportService.postIdOf(posts.last)],
      );
    },
  );

  test('a photo an album has gained counts as part of its post', () async {
    final zips = [
      zipOf(['ice.jpg', 'snow.jpg']),
    ];
    await store([
      _post('1', media: [_photo('ice')]),
    ], zips: zips);
    final before = (await entries('SocialPost')).single as SocialPostEntry;
    await real.persistenceLogic.updateDbEntity(
      before.copyWith(
        meta: await real.persistenceLogic.updateMetadata(before.meta),
        entryText: const EntryText(plainText: 'My own words'),
        data: before.data.copyWith(likes: 12),
      ),
    );

    await store([
      _post('1', media: [_photo('ice'), _photo('snow')]),
    ], zips: zips);

    final after = (await entries('SocialPost')).single as SocialPostEntry;
    expect(after.data.mediaIds, hasLength(2));
    expect(after.data.mediaIds.first, before.data.mediaIds.single);
    expect(after.entryText?.plainText, 'My own words');
    expect(after.data.likes, 12);
  });

  test('a post from before learns how exact its place is, once', () async {
    Geolocation nuuk([double? accuracy]) => Geolocation(
      createdAt: _day,
      latitude: 64.18,
      longitude: -51.72,
      geohashString: 'nuuk',
      accuracy: accuracy,
    );
    Future<Geolocation?> stored() async =>
        (await entries('SocialPost')).single.geolocation;

    await store([_post('1', place: nuuk())]);
    expect(await stored(), nuuk());
    // The size of another town says nothing about this one.
    await store([
      _post('1', place: nuuk(30000).copyWith(latitude: 40.71)),
    ]);
    expect(await stored(), nuuk());
    await store([_post('1', place: nuuk(1400))]);
    expect(await stored(), nuuk(1400));
    await store([_post('1', place: nuuk(9000))]);
    expect(await stored(), nuuk(1400));
  });

  test('what the user writes while an album grows is kept', () async {
    final zips = [
      zipOf(['ice.jpg', 'snow.jpg']),
    ];
    await store([
      _post('1', media: [_photo('ice')]),
    ], zips: zips);
    final before = (await entries('SocialPost')).single as SocialPostEntry;
    journal.meanwhile = () async => real.persistenceLogic.updateDbEntity(
      before.copyWith(
        meta: await real.persistenceLogic.updateMetadata(before.meta),
        entryText: const EntryText(plainText: 'My own words'),
      ),
    );

    await store([
      _post('1', media: [_photo('ice'), _photo('snow')]),
    ], zips: zips);

    final after = (await entries('SocialPost')).single as SocialPostEntry;
    expect(after.data.mediaIds, hasLength(2));
    expect(after.entryText?.plainText, 'My own words');
  });

  test('an album that could not be changed is told, and made whole by the '
      'next import', () async {
    final zips = [
      zipOf(['ice.jpg', 'snow.jpg']),
    ];
    final grown = [
      _post('1', media: [_photo('ice'), _photo('snow')]),
    ];
    await store([
      _post('1', media: [_photo('ice')]),
    ], zips: zips);
    final id = SocialImportService.postIdOf(grown.single);
    Future<int> photos() async =>
        ((await real.journalDb.journalEntityById(id))! as SocialPostEntry)
            .data
            .mediaIds
            .length;

    journal.refused.add(id);
    expect((await store(grown, zips: zips)).failed, 1);
    expect(await photos(), 1);

    journal.refused.clear();
    expect((await store(grown, zips: zips)).failed, 0);
    expect(await photos(), 2);
  });

  test('a photo Flutter cannot show everywhere becomes a JPEG', () async {
    await store(
      [
        _post('1', media: [_photo('ice', extension: 'avif')]),
      ],
      zips: [
        zipOf(['ice.avif']),
      ],
    );

    final image = (await entries('JournalImage')).single as JournalImage;
    final file = File(getFullImagePath(image));
    expect(image.data.imageFile, endsWith('.jpg'));
    expect(file.readAsStringSync(), 'jpeg of ice.avif');
    expect(file.parent.listSync().whereType<File>(), hasLength(1));
  });

  test('a video is an entry of its own, with its length', () async {
    final result = await store(
      [
        _post('1', media: [_photo('seal', extension: 'mp4')]),
      ],
      zips: [
        zipOf(['seal.mp4']),
      ],
    );

    expect((result.photos, result.videos), (0, 1));
    final video = (await entries('JournalVideo')).single as JournalVideo;
    expect(video.data.duration, const Duration(seconds: 8));
    expect(File(getFullVideoPath(video)).readAsStringSync(), 'seal.mp4');
    final post = (await entries('SocialPost')).single as SocialPostEntry;
    expect(post.data.mediaIds, [video.meta.id]);
  });

  test('a photo that posts share is stored once and shown in each', () async {
    final zips = [
      zipOf(['ice.jpg']),
    ];
    final result = await store([
      _post('1', media: [_photo('ice')]),
      _post('2', media: [_photo('ice')]),
    ], zips: zips);
    expect(result.photos, 1);

    await store([
      _post('3', media: [_photo('ice')]),
    ], zips: zips);

    expect(await entries('JournalImage'), hasLength(1));
    for (final post in await entries('SocialPost')) {
      expect(
        await real.journalDb.getLinkedEntities(post.meta.id),
        hasLength(1),
      );
    }
  });

  test('a photo that posts far apart share is counted once', () async {
    // More posts than are stored at a time lie between the two.
    final posts = [
      _post('0', media: [_photo('ice')]),
      for (var i = 1; i <= 50; i++) _post('$i'),
      _post('51', media: [_photo('ice')]),
    ];
    await store(posts);

    final result = await store(
      posts,
      zips: [
        zipOf(['ice.jpg']),
      ],
    );

    expect(result.photos, 1);
    expect(
      await real.journalDb.getLinkedEntities(
        SocialImportService.postIdOf(posts.last),
      ),
      hasLength(1),
    );
  });

  test('a photo that a deleted post shares goes to the other one', () async {
    final posts = [
      _post('1', media: [_photo('ice')]),
      _post('2', media: [_photo('ice')]),
    ];
    // Both without the photo, which is in a later ZIP.
    await store(posts);
    final gone = SocialImportService.postIdOf(
      posts[0],
    );
    final kept = SocialImportService.postIdOf(
      posts[1],
    );
    await real.journalRepository().deleteJournalEntity(gone);

    await store(
      posts,
      zips: [
        zipOf(['ice.jpg']),
      ],
    );

    expect(await real.journalDb.getLinkedEntities(gone), isEmpty);
    expect(await real.journalDb.getLinkedEntities(kept), hasLength(1));
  });

  test('a ZIP that went away stops the import', () async {
    await expectLater(
      store(
        [
          _post('1', media: [_photo('ice')]),
        ],
        zips: ['${folder.path}/gone.zip'],
      ),
      throwsA(isA<Exception>()),
    );
  });

  group('an import that broke off before a photo was part of its post', () {
    final posts = [
      _post('1', media: [_photo('ice'), _photo('snow')]),
    ];
    final postId = SocialImportService.postIdOf(posts.single);
    final photoId = MetadataService.deterministicId(
      'social:facebook:media:ice',
    );
    late List<String> zips;

    setUp(() async {
      zips = [
        zipOf(['ice.jpg', 'snow.jpg']),
      ];
      await store(posts, zips: zips);
      expect((await service.plan(posts)).newPhotos, 0);
    });

    Future<Iterable<String>> attached() async =>
        (await real.journalDb.getLinkedEntities(postId)).map((it) => it.id);

    test('is told in the preview, and made whole', () async {
      await real.journalDb.customStatement(
        "DELETE FROM linked_entries WHERE to_id = '$photoId'",
      );
      expect((await service.plan(posts)).newPhotos, 1);

      final result = await store(posts, zips: zips);

      expect((result.posts, result.photos, result.failed), (0, 1, 0));
      expect(await attached(), contains(photoId));
      expect((await service.plan(posts)).newPhotos, 0);
    });

    test('is told when only its number of photos is short', () async {
      await real.persistenceLogic.updateEntity(postId, (post) {
        final it = post as SocialPostEntry;
        return it.copyWith(
          data: it.data.copyWith(mediaIds: [it.data.mediaIds.last]),
        );
      });
      expect((await service.plan(posts)).newPhotos, 1);

      expect((await store(posts, zips: zips)).photos, 1);
      expect((await service.plan(posts)).newPhotos, 0);
    });

    test('leaves out what the user removed, also while it runs', () async {
      final link = (await real.journalDb.linksForEntryIdsBidirectional({
        postId,
      })).firstWhere((it) => it.toId == photoId);
      await real.journalDb.customStatement(
        "DELETE FROM linked_entries WHERE to_id = '$photoId'",
      );
      // The removal arrives from another device after the import has looked.
      journal.beforeLink = (_, _) async {
        await real.journalDb.upsertEntryLink(link);
        await real.journalRepository().removeLink(
          fromId: postId,
          toId: photoId,
        );
      };

      expect((await store(posts, zips: zips)).photos, 0);
      expect(await attached(), isNot(contains(photoId)));
      expect((await service.plan(posts)).newPhotos, 0);
    });
  });

  group('while another device syncs', () {
    final posts = [
      _post('1', media: [_photo('ice'), _photo('snow')]),
    ];
    final postId = SocialImportService.postIdOf(posts.single);

    List<File> files() =>
        Directory(p.join(getDocumentsDirectory().path, 'images'))
            .listSync(recursive: true)
            .whereType<File>()
            .where((it) => !it.path.endsWith('.json'))
            .toList();

    test('a post deleted there gets no more photos, and one it shares goes to '
        'the other post', () async {
      final other = _post('2', media: [_photo('snow')]);
      journal.beforeWrite = (entry) async {
        if (entry is! JournalImage) return;
        await real.journalRepository().deleteJournalEntity(postId);
      };

      final result = await store(
        [...posts, other],
        zips: [
          zipOf(['ice.jpg', 'snow.jpg']),
        ],
      );

      expect((result.photos, result.failed), (1, 1));
      expect(
        await real.journalDb.getLinkedEntities(
          SocialImportService.postIdOf(other),
        ),
        hasLength(1),
      );
      expect(files(), hasLength(1));
    });

    for (final (extension, stored) in [('jpg', 'jpg'), ('avif', 'jpg')]) {
      test('a photo file it sent stays as it is ($extension)', () async {
        final zips = [
          zipOf(['ice.$extension']),
        ];
        final post = _post(
          '1',
          media: [_photo('ice', extension: extension)],
        );
        await store([post], zips: zips);
        final image = (await entries('JournalImage')).single as JournalImage;
        final file = File(getFullImagePath(image))
          ..writeAsStringSync('from the phone');
        expect(file.path, endsWith('.$stored'));
        await real.journalDb.customStatement('DELETE FROM journal');

        // Its entry arrives first, so the import's own is refused.
        journal.refused.add(image.meta.id);
        expect((await store([post], zips: zips)).failed, 1);
        expect(file.readAsStringSync(), 'from the phone');

        journal.refused.clear();
        expect((await store([post], zips: zips)).photos, 1);
        expect(file.readAsStringSync(), 'from the phone');
        expect(files(), hasLength(1));
      });
    }

    test('an empty file, as a crash leaves it, is replaced', () async {
      final zips = [
        zipOf(['ice.jpg']),
      ];
      final post = _post('1', media: [_photo('ice')]);
      await store([post], zips: zips);
      final file = files().single..writeAsStringSync('');
      await real.journalDb.customStatement('DELETE FROM journal');

      await store([post], zips: zips);

      expect(file.readAsStringSync(), 'ice.jpg');
    });
  });

  test('plans what is new, what is here and what was deleted', () async {
    final zips = [
      zipOf(['ice.jpg', 'snow.jpg', 'seal.mp4']),
    ];
    await store([
      _post('1', media: [_photo('ice')]),
      _post('2'),
    ], zips: zips);
    final second = (await entries('SocialPost')).firstWhere(
      (it) => it.entryText!.plainText.startsWith('Post 2'),
    );
    await real.journalRepository().deleteJournalEntity(second.meta.id);

    final plan = await service.plan([
      _post('1', media: [_photo('ice'), _photo('snow')]),
      _post('2', media: [_photo('gone')]),
      _post(
        '3',
        media: [
          _photo('snow'),
          _photo('seal', extension: 'mp4'),
        ],
      ),
    ]);

    expect((plan.newPosts, plan.known, plan.deleted), (1, 1, 1));
    expect((plan.newPhotos, plan.newVideos), (1, 1));
  });

  test('a photo that arrives with a later ZIP is added to its post', () async {
    final posts = [
      _post('1', media: [_photo('ice')]),
    ];
    await store(posts);

    final later = await store(
      posts,
      zips: [
        zipOf(['ice.jpg']),
      ],
    );

    expect((later.posts, later.photos), (0, 1));
    final post = (await entries('SocialPost')).single;
    expect(await real.journalDb.getLinkedEntities(post.meta.id), hasLength(1));
  });

  test('a shared photo from a later ZIP is added to every post that names '
      'it, and a link the user removed stays removed', () async {
    final posts = [
      // Far enough apart to be unpacked separately.
      for (var i = 0; i < 60; i++)
        _post('$i', media: [if (i == 0 || i == 1 || i == 59) _photo('ice')]),
    ];
    Future<List<int>> linked() async => [
      for (final i in [0, 1, 59])
        (await real.journalDb.getLinkedEntities(
          SocialImportService.postIdOf(posts[i]),
        )).length,
    ];
    await store(posts);
    expect(await linked(), [0, 0, 0]);

    final zips = [
      zipOf(['ice.jpg']),
    ];
    // Stopped before the last post, then gone on with.
    var done = 0;
    final counted = <String>{};
    final stopped = await store(
      posts,
      zips: zips,
      counted: counted,
      onProgress: (stored, _) => done = stored,
      isCancelled: () => done == 59,
    );
    expect(await linked(), [1, 1, 0]);
    final rest = await store(posts, zips: zips, counted: counted);
    expect((stopped.photos, rest.photos), (1, 0));
    expect(await linked(), [1, 1, 1]);

    final photo = (await entries('JournalImage')).single.meta.id;
    await real.journalRepository().removeLink(
      fromId: SocialImportService.postIdOf(posts[1]),
      toId: photo,
    );
    await store(posts, zips: zips);
    expect(await linked(), [1, 0, 1]);
  });

  test(
    'cancelling keeps what is stored, and the next import goes on',
    () async {
      final posts = [for (var i = 0; i < 120; i++) _post('$i')];
      final seen = <int>[];

      final first = await store(
        posts,
        onProgress: (done, _) => seen.add(done),
        isCancelled: () => seen.length == 7,
      );
      expect((first.posts, first.cancelled, seen.length), (7, true, 7));

      final second = await store(
        posts,
        onProgress: (done, _) => seen.add(done),
      );
      expect((second.posts, second.cancelled), (113, false));
      expect(seen.last, 120);
      expect(await entries('SocialPost'), hasLength(120));
    },
  );
}
