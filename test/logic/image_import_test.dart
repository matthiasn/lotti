import 'dart:io';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:file_selector_platform_interface/file_selector_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/ai_attribution.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/image_import.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/notification_service.dart';
import 'package:lotti/services/time_service.dart';
import 'package:lotti/services/vector_clock_service.dart';
import 'package:lotti/themes/legacy_material_bridge.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../helpers/fake_image_compress_platform.dart';
import '../helpers/fallbacks.dart';
import '../helpers/path_provider.dart';
import '../helpers/target_platform.dart';
import '../helpers/test_get_it.dart';
import '../mocks/mocks.dart';

// ---------------------------------------------------------------------------
// Top-level fakes / helpers used by the canonical tests
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// Shared JPEG builder helpers (used by multiple groups below)
// ---------------------------------------------------------------------------

/// Creates a minimal JPEG with basic structure for testing
Uint8List _createMinimalJpegWithExif() {
  return Uint8List.fromList([
    // JPEG SOI (Start of Image) marker
    0xFF, 0xD8,
    // APP1 (EXIF) marker
    0xFF, 0xE1,
    // Length of APP1 segment (2 bytes, big-endian)
    0x00, 0x20, // 32 bytes
    // EXIF identifier
    0x45, 0x78, 0x69, 0x66, 0x00, 0x00, // "Exif\0\0"
    // TIFF header - little endian
    0x49, 0x49, 0x2A, 0x00,
    // Offset to first IFD
    0x08, 0x00, 0x00, 0x00,
    // Padding to meet declared length
    ...List.filled(16, 0x00),
    // JPEG EOI (End of Image) marker
    0xFF, 0xD9,
  ]);
}

/// Minimal JPEG metadata with byte-correct TIFF-relative GPS offsets.
/// Magnitudes are 37° 46′ 29.64″ and 122° 25′ 9.84″; no personal image is used.
Uint8List _createJpegWithGpsExif({
  required String latitudeRef,
  required String longitudeRef,
}) {
  final tiff = ByteData(128);
  void uint16(int offset, int value) =>
      tiff.setUint16(offset, value, Endian.little);
  void uint32(int offset, int value) =>
      tiff.setUint32(offset, value, Endian.little);
  void entry(int offset, int tag, int type, int count, int value) {
    uint16(offset, tag);
    uint16(offset + 2, type);
    uint32(offset + 4, count);
    uint32(offset + 8, value);
  }

  uint16(0, 0x4949); // Little-endian TIFF.
  uint16(2, 42);
  uint32(4, 8); // IFD0 immediately follows the header.
  uint16(8, 1);
  entry(10, 0x8825, 4, 1, 26); // GPS IFD follows IFD0's zero next pointer.
  uint16(26, 4);
  entry(28, 1, 2, 2, latitudeRef.codeUnitAt(0));
  entry(40, 2, 5, 3, 80); // Three latitude rationals after the GPS IFD.
  entry(52, 3, 2, 2, longitudeRef.codeUnitAt(0));
  entry(64, 4, 5, 3, 104); // Three longitude rationals after latitude.
  final rationals = [
    (37, 1),
    (46, 1),
    (2964, 100),
    (122, 1),
    (25, 1),
    (984, 100),
  ];
  for (var index = 0; index < rationals.length; index++) {
    uint32(80 + index * 8, rationals[index].$1);
    uint32(84 + index * 8, rationals[index].$2);
  }

  final app1Length = 2 + 6 + tiff.lengthInBytes;
  return Uint8List.fromList([
    0xff, 0xd8, // JPEG SOI.
    0xff, 0xe1, app1Length >> 8, app1Length & 0xff,
    ...'Exif'.codeUnits, 0, 0,
    ...tiff.buffer.asUint8List(),
    0xff, 0xd9,
  ]);
}

/// Byte-correct JPEG whose GPS block holds only a satellite clock:
/// 2026-12-19 14:04:31 UTC, and no location.
Uint8List _createJpegWithGpsClock() {
  final tiff = ByteData(104);
  void uint16(int offset, int value) =>
      tiff.setUint16(offset, value, Endian.little);
  void uint32(int offset, int value) =>
      tiff.setUint32(offset, value, Endian.little);
  void entry(int offset, int tag, int type, int count, int value) {
    uint16(offset, tag);
    uint16(offset + 2, type);
    uint32(offset + 4, count);
    uint32(offset + 8, value);
  }

  uint16(0, 0x4949);
  uint16(2, 42);
  uint32(4, 8);
  uint16(8, 1);
  entry(10, 0x8825, 4, 1, 26);
  uint16(26, 2);
  entry(28, 7, 5, 3, 56); // GPSTimeStamp: three rationals.
  entry(40, 0x1d, 2, 11, 80); // GPSDateStamp: ASCII.
  for (final (index, value) in [14, 4, 31].indexed) {
    uint32(56 + index * 8, value);
    uint32(60 + index * 8, 1);
  }
  for (final (index, unit) in '2026:12:19'.codeUnits.indexed) {
    tiff.setUint8(80 + index, unit);
  }

  final app1Length = 2 + 6 + tiff.lengthInBytes;
  return Uint8List.fromList([
    0xff, 0xd8, //
    0xff, 0xe1, app1Length >> 8, app1Length & 0xff,
    ...'Exif'.codeUnits, 0, 0,
    ...tiff.buffer.asUint8List(),
    0xff, 0xd9,
  ]);
}

/// Builds a byte-correct JPEG with TIFF-relative timestamp offsets.
Uint8List buildExifJpegWithDateTime(
  String dateTime, {
  String? originalDateTime,
}) {
  List<int> uint32(int value) => [
    for (var shift = 0; shift < 32; shift += 8) (value >> shift) & 0xff,
  ];
  final value = [...dateTime.codeUnits, 0];
  final original = originalDateTime == null
      ? null
      : [...originalDateTime.codeUnits, 0];
  final valueOffset = original == null ? 26 : 38;
  final exifOffset = valueOffset + value.length;
  final tiff = <int>[
    0x49,
    0x49,
    0x2a,
    0,
    8,
    0,
    0,
    0,
    if (original == null) 1 else 2,
    0,
    0x32,
    0x01,
    2,
    0,
    ...uint32(value.length),
    ...uint32(valueOffset),
    if (original != null) ...[
      0x69,
      0x87,
      4,
      0,
      ...uint32(1),
      ...uint32(exifOffset),
    ],
    ...uint32(0),
    ...value,
    if (original != null) ...[
      1,
      0,
      0x03,
      0x90,
      2,
      0,
      ...uint32(original.length),
      ...uint32(exifOffset + 18),
      ...uint32(0),
      ...original,
    ],
  ];
  final app1Length = 2 + 6 + tiff.length;
  return Uint8List.fromList([
    0xff,
    0xd8,
    0xff,
    0xe1,
    app1Length >> 8,
    app1Length & 0xff,
    0x45,
    0x78,
    0x69,
    0x66,
    0,
    0,
    ...tiff,
    0xff,
    0xd9,
  ]);
}

Uint8List _createHeifBytes({required bool hasAlpha}) {
  return Uint8List.fromList([
    ...'\u0000\u0000\u0000\u0018ftypheic\u0000\u0000\u0000\u0000'.codeUnits,
    ...'\u0000\u0000\u0000\u0008meta'.codeUnits,
    if (hasAlpha)
      ...'\u0000\u0000\u0000\u0028auxC'
              'urn:mpeg:hevc:2015:auxid:1\u0000'
          .codeUnits,
  ]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // ---------------------------------------------------------------------------
  // Canonical tests (originally in image_import_test.dart)
  // ---------------------------------------------------------------------------

  group('canonical', () {
    late MockDomainLogger mockDomainLogger;
    late MockPersistenceLogic mockPersistenceLogic;
    late Directory tempDir;

    setUpAll(registerAllFallbackValues);

    setUp(() async {
      mockDomainLogger = MockDomainLogger();
      mockPersistenceLogic = MockPersistenceLogic();
      tempDir = await Directory.systemTemp.createTemp('image_import_test_');

      await setUpTestGetIt();
      getIt.pushNewScope(
        init: (scope) {
          scope
            ..registerSingleton<DomainLogger>(mockDomainLogger)
            ..registerSingleton<PersistenceLogic>(mockPersistenceLogic)
            ..registerSingleton<Directory>(tempDir);
        },
      );

      when(
        () => mockPersistenceLogic.createMetadata(
          dateFrom: any(named: 'dateFrom'),
          dateTo: any(named: 'dateTo'),
          uuidV5Input: any(named: 'uuidV5Input'),
          categoryId: any(named: 'categoryId'),
          flag: any(named: 'flag'),
        ),
      ).thenAnswer(
        (_) async => Metadata(
          id: 'test-id',
          createdAt: DateTime(2024, 3, 15),
          updatedAt: DateTime(2024, 3, 15),
          dateFrom: DateTime(2024, 3, 15),
          dateTo: DateTime(2024, 3, 15),
        ),
      );

      when(
        () => mockPersistenceLogic.createDbEntity(
          any(that: isA<JournalImage>()),
          linkedId: any(named: 'linkedId'),
          shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
          enqueueSync: any(named: 'enqueueSync'),
          linkCollapsed: any(named: 'linkCollapsed'),
        ),
      ).thenAnswer((_) async => true);
    });

    tearDown(() async {
      await getIt.popScope();
      await tearDownTestGetIt();
      await tempDir.delete(recursive: true);
    });

    File storedImage(JournalImage image) => File(
      path.join(
        tempDir.path,
        image.data.imageDirectory.replaceFirst('/', ''),
        image.data.imageFile,
      ),
    );

    JournalImage writtenImage({String? linkedId, bool collapsed = false}) =>
        verify(
              () => mockPersistenceLogic.createDbEntity(
                captureAny(that: isA<JournalImage>()),
                linkedId: linkedId,
                shouldAddGeolocation: false,
                linkCollapsed: collapsed,
              ),
            ).captured.single
            as JournalImage;

    void expectImportMetadata(JournalImage image, {String? categoryId}) {
      verify(
        () => mockPersistenceLogic.createMetadata(
          dateFrom: image.data.capturedAt,
          dateTo: image.data.capturedAt,
          uuidV5Input: any(named: 'uuidV5Input'),
          flag: EntryFlag.import,
          categoryId: categoryId,
        ),
      ).called(1);
    }

    Future<File> createTestImageFile(String filename, int sizeBytes) async {
      final file = File(path.join(tempDir.path, filename));
      final handle = await file.open(mode: FileMode.write);
      try {
        await handle.truncate(sizeBytes);
      } finally {
        await handle.close();
      }
      return file;
    }

    group('ImageImportConstants', () {
      test('defines supported extensions', () {
        expect(
          ImageImportConstants.supportedExtensionsForPlatform(
            TargetPlatform.macOS,
          ),
          containsAll(['jpg', 'jpeg', 'png', 'heic', 'heif']),
        );
        expect(
          ImageImportConstants.supportedExtensionsForPlatform(
            TargetPlatform.macOS,
          ),
          hasLength(5),
        );
        expect(
          ImageImportConstants.supportedExtensionsForPlatform(
            TargetPlatform.linux,
          ),
          containsAll(['jpg', 'jpeg', 'png']),
        );
        expect(
          ImageImportConstants.supportedExtensionsForPlatform(
            TargetPlatform.linux,
          ),
          isNot(contains('heic')),
        );
        expect(
          ImageImportConstants.supportedExtensionsForPlatform(
            TargetPlatform.linux,
          ),
          isNot(contains('heif')),
        );
      });

      test('defines reasonable file size limit', () {
        expect(ImageImportConstants.maxFileSizeBytes, equals(50 * 1024 * 1024));
      });

      test('defines directory prefix', () {
        expect(ImageImportConstants.directoryPrefix, equals('/images/'));
      });
    });

    group('sourceExtensionForAssetFile', () {
      test(
        'returns null for assets without identifiable image extension',
        () async {
          final asset = MockAssetEntity();
          final file = File(path.join(tempDir.path, 'opaque_asset'));

          when(() => asset.mimeType).thenReturn(null);
          when(() => asset.titleAsync).thenAnswer((_) async => 'opaque_asset');

          final extension = await sourceExtensionForAssetFile(asset, file);

          expect(extension, isNull);
        },
      );
    });

    group('importPastedImages', () {
      test('detects HEIF alpha auxiliary image metadata', () {
        expect(
          heifContainsAlphaAuxiliaryImage(_createHeifBytes(hasAlpha: true)),
          isTrue,
        );
        expect(
          heifContainsAlphaAuxiliaryImage(_createHeifBytes(hasAlpha: false)),
          isFalse,
        );
      });

      test('rejects images exceeding size limit', () async {
        final oversizedData = Uint8List(
          ImageImportConstants.maxFileSizeBytes + 1,
        );

        final result = await importPastedImages(
          data: oversizedData,
          fileExtension: 'png',
          linkedId: 'test-id',
          categoryId: 'category-id',
        );

        expect(result, isNull);
        verifyZeroInteractions(mockPersistenceLogic);
        expect(tempDir.listSync(), isEmpty);
        verify(
          () => mockDomainLogger.error(
            LogDomain.ai,
            any<Object>(that: contains('too large')),
            subDomain: 'importPastedImages',
          ),
        ).called(1);
      });

      for (final inserted in [true, false]) {
        test(
          'paste reports created=$inserted and only analyzes a new image',
          () async {
            final trigger = MockAutomaticImageAnalysisTrigger();
            when(
              () => trigger.triggerAutomaticImageAnalysis(
                imageEntryId: any(named: 'imageEntryId'),
                linkedTaskId: any(named: 'linkedTaskId'),
              ),
            ).thenAnswer((_) async {});
            when(
              () => mockPersistenceLogic.createDbEntity(
                any(that: isA<JournalImage>()),
                linkedId: 'linked-123',
                shouldAddGeolocation: false,
              ),
            ).thenAnswer((_) async => inserted);

            final bytes = Uint8List.fromList([0x89, 0x50, 0x4e, 0x47, 42]);
            final result = await importPastedImages(
              data: bytes,
              fileExtension: 'png',
              linkedId: 'linked-123',
              categoryId: 'cat-456',
              analysisTrigger: trigger,
            );
            final image = writtenImage(linkedId: 'linked-123');
            expect(result, (id: image.id, created: inserted));
            expectImportMetadata(image, categoryId: 'cat-456');
            expect(
              await storedImage(image).readAsBytes(),
              orderedEquals(bytes),
            );
            if (inserted) {
              verify(
                () => trigger.triggerAutomaticImageAnalysis(
                  imageEntryId: image.id,
                  linkedTaskId: 'linked-123',
                ),
              ).called(1);
            }
            verifyNoMoreInteractions(trigger);
          },
        );
      }

      test(
        'returns the entry it created, linked collapsed when asked',
        () async {
          final imported = await importPastedImages(
            data: Uint8List.fromList(List<int>.filled(300, 0xCC)),
            fileExtension: 'png',
            linkedId: 'task-9',
            linkCollapsed: true,
          );

          expect(imported, (id: 'test-id', created: true));
          verify(
            () => mockPersistenceLogic.createDbEntity(
              any(that: isA<JournalImage>()),
              linkedId: 'task-9',
              shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
              linkCollapsed: true,
            ),
          ).called(1);
        },
      );

      test('a standalone paste has no parent or category', () async {
        final result = await importPastedImages(
          data: Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xD9]),
          fileExtension: 'jpg',
        );
        final image = writtenImage();
        expect(result, (id: image.id, created: true));
        expectImportMetadata(image);
      });

      test('normalizes pasted image extension before storage', () async {
        final validData = Uint8List.fromList(List<int>.filled(200, 0xBB));

        await importPastedImages(data: validData, fileExtension: 'PNG');

        final capturedImage =
            verify(
                  () => mockPersistenceLogic.createDbEntity(
                    captureAny(that: isA<JournalImage>()),
                    linkedId: any(named: 'linkedId'),
                    shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
                    enqueueSync: any(named: 'enqueueSync'),
                  ),
                ).captured.single
                as JournalImage;

        expect(capturedImage.data.imageFile, endsWith('.png'));
        expect(capturedImage.data.imageFile, isNot(endsWith('.PNG')));
      });

      test('stores pasted PNG bytes without converting them', () async {
        final pngData = Uint8List.fromList([
          0x89,
          0x50,
          0x4E,
          0x47,
          0x0D,
          0x0A,
          0x1A,
          0x0A,
          0x10,
          0x20,
          0x30,
          0x40,
        ]);

        await importPastedImages(data: pngData, fileExtension: 'png');

        final capturedImage =
            verify(
                  () => mockPersistenceLogic.createDbEntity(
                    captureAny(that: isA<JournalImage>()),
                    linkedId: any(named: 'linkedId'),
                    shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
                    enqueueSync: any(named: 'enqueueSync'),
                  ),
                ).captured.single
                as JournalImage;
        final storedFile = File(
          '${tempDir.path}'
          '${capturedImage.data.imageDirectory}'
          '${capturedImage.data.imageFile}',
        );

        expect(capturedImage.data.imageFile, endsWith('.png'));
        expect(storedFile.readAsBytesSync(), equals(pngData));
      });

      test('converts pasted HEIC data to stored JPEG', () async {
        final heicData = Uint8List.fromList(List<int>.filled(200, 0xCC));

        await withTargetPlatform(
          TargetPlatform.macOS,
          () => withFakeImageCompressPlatform(
            () => importPastedImages(data: heicData, fileExtension: 'heic'),
          ),
        );

        final capturedImage =
            verify(
                  () => mockPersistenceLogic.createDbEntity(
                    captureAny(that: isA<JournalImage>()),
                    linkedId: any(named: 'linkedId'),
                    shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
                    enqueueSync: any(named: 'enqueueSync'),
                  ),
                ).captured.single
                as JournalImage;

        expect(capturedImage.data.imageFile, endsWith('.jpg'));
        expect(
          File(
            '${tempDir.path}'
            '${capturedImage.data.imageDirectory}'
            '${capturedImage.data.imageFile}',
          ).existsSync(),
          isTrue,
        );
      });

      test('converts pasted HEIC data with alpha to stored PNG', () async {
        final heicData = _createHeifBytes(hasAlpha: true);

        await withTargetPlatform(
          TargetPlatform.macOS,
          () => withFakeImageCompressPlatform(
            () => importPastedImages(data: heicData, fileExtension: 'heic'),
          ),
        );

        final capturedImage =
            verify(
                  () => mockPersistenceLogic.createDbEntity(
                    captureAny(that: isA<JournalImage>()),
                    linkedId: any(named: 'linkedId'),
                    shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
                    enqueueSync: any(named: 'enqueueSync'),
                  ),
                ).captured.single
                as JournalImage;
        final storedBytes = File(
          '${tempDir.path}'
          '${capturedImage.data.imageDirectory}'
          '${capturedImage.data.imageFile}',
        ).readAsBytesSync();

        expect(capturedImage.data.imageFile, endsWith('.png'));
        expect(
          storedBytes.take(8),
          equals([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]),
        );
      });
    });

    group('importImageXFiles returns what it created', () {
      test('hands back the id of the entry it created, so a caller can '
          'reference the image it just imported', () async {
        final testFile = await createTestImageFile('avatar.jpg', 1024);

        final created = await importImageXFiles([XFile(testFile.path)]);

        final entry =
            verify(
                  () => mockPersistenceLogic.createDbEntity(
                    captureAny(that: isA<JournalImage>()),
                    linkedId: any(named: 'linkedId'),
                    shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
                    enqueueSync: any(named: 'enqueueSync'),
                  ),
                ).captured.single
                as JournalImage;
        expect(
          created,
          [entry.meta.id],
          reason:
              'the id returned is the entry id an avatar would store, '
              'not the ImageData.imageId',
        );
      });

      test('returns the ids in file order', () async {
        // One id per file, so a reversed or shuffled result cannot pass.
        var minted = 0;
        when(
          () => mockPersistenceLogic.createMetadata(
            dateFrom: any(named: 'dateFrom'),
            dateTo: any(named: 'dateTo'),
            uuidV5Input: any(named: 'uuidV5Input'),
            categoryId: any(named: 'categoryId'),
            flag: any(named: 'flag'),
          ),
        ).thenAnswer(
          (_) async => Metadata(
            id: 'entry-${++minted}',
            createdAt: DateTime(2024, 3, 15),
            updatedAt: DateTime(2024, 3, 15),
            dateFrom: DateTime(2024, 3, 15),
            dateTo: DateTime(2024, 3, 15),
          ),
        );
        final first = await createTestImageFile('one.jpg', 1024);
        final second = await createTestImageFile('two.png', 1024);

        final created = await importImageXFiles([
          XFile(first.path),
          XFile(second.path),
        ]);

        final entries = verify(
          () => mockPersistenceLogic.createDbEntity(
            captureAny(that: isA<JournalImage>()),
            linkedId: any(named: 'linkedId'),
            shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
            enqueueSync: any(named: 'enqueueSync'),
          ),
        ).captured.cast<JournalImage>();
        expect(created, ['entry-1', 'entry-2']);
        expect(
          entries.map((entry) => entry.meta.id),
          ['entry-1', 'entry-2'],
          reason: 'the first file is written first',
        );
        expect(entries.first.data.imageFile, endsWith('.jpg'));
        expect(entries.last.data.imageFile, endsWith('.png'));
      });

      test(
        'a skipped file contributes no id rather than a null hole',
        () async {
          final good = await createTestImageFile('good.jpg', 1024);
          final unsupported = File(path.join(tempDir.path, 'notes.txt'));
          await unsupported.create(recursive: true);
          await unsupported.writeAsString('not an image');

          final created = await importImageXFiles([
            XFile(unsupported.path),
            XFile(good.path),
            XFile('/nonexistent/path/missing.jpg'),
          ]);

          expect(
            created,
            hasLength(1),
            reason:
                'an unsupported file and an unreadable one are both skipped, '
                'and the batch still reports the one that landed',
          );
        },
      );
    });

    group('importDroppedImages', () {
      for (final extension in ['JPG', 'PNG']) {
        test(
          'a dropped $extension keeps its bytes, category and task link',
          () async {
            final source = File(path.join(tempDir.path, 'photo.$extension'));
            final bytes = Uint8List.fromList(
              List.generate(256, (index) => index),
            );
            await source.writeAsBytes(bytes);
            final created = await importImageXFiles(
              [XFile(source.path)],
              linkedId: 'parent-123',
              categoryId: 'cat-456',
            );

            final image = writtenImage(linkedId: 'parent-123');
            expect(created, [image.id]);
            expectImportMetadata(image, categoryId: 'cat-456');
            expect(
              image.data.imageFile,
              endsWith('.${extension.toLowerCase()}'),
            );
            expect(
              await storedImage(image).readAsBytes(),
              orderedEquals(bytes),
            );
            expect(await source.readAsBytes(), orderedEquals(bytes));
          },
        );
      }

      test('copies dropped PNG bytes without converting them', () async {
        final pngData = Uint8List.fromList([
          0x89,
          0x50,
          0x4E,
          0x47,
          0x0D,
          0x0A,
          0x1A,
          0x0A,
          0xAA,
          0xBB,
          0xCC,
        ]);
        final testFile = File(path.join(tempDir.path, 'transparent.png'));
        await testFile.create(recursive: true);
        await testFile.writeAsBytes(pngData);

        await importImageXFiles([XFile(testFile.path)]);

        final capturedImage =
            verify(
                  () => mockPersistenceLogic.createDbEntity(
                    captureAny(that: isA<JournalImage>()),
                    linkedId: any(named: 'linkedId'),
                    shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
                    enqueueSync: any(named: 'enqueueSync'),
                  ),
                ).captured.single
                as JournalImage;
        final storedFile = File(
          '${tempDir.path}'
          '${capturedImage.data.imageDirectory}'
          '${capturedImage.data.imageFile}',
        );

        expect(capturedImage.data.imageFile, endsWith('.png'));
        expect(storedFile.readAsBytesSync(), equals(pngData));
      });

      test('converts dropped HEIC file to stored JPEG', () async {
        final testFile = await createTestImageFile('screenshot.HEIC', 1024);

        await withTargetPlatform(
          TargetPlatform.macOS,
          () => withFakeImageCompressPlatform(
            () => importImageXFiles([XFile(testFile.path)]),
          ),
        );

        final capturedImage =
            verify(
                  () => mockPersistenceLogic.createDbEntity(
                    captureAny(that: isA<JournalImage>()),
                    linkedId: any(named: 'linkedId'),
                    shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
                    enqueueSync: any(named: 'enqueueSync'),
                  ),
                ).captured.single
                as JournalImage;

        expect(capturedImage.data.imageFile, endsWith('.jpg'));
        expect(capturedImage.data.imageFile, isNot(endsWith('.HEIC')));
      });

      test('converts dropped HEIC file with alpha to stored PNG', () async {
        final testFile = File(path.join(tempDir.path, 'screenshot.heic'));
        await testFile.create(recursive: true);
        await testFile.writeAsBytes(_createHeifBytes(hasAlpha: true));

        await withTargetPlatform(
          TargetPlatform.macOS,
          () => withFakeImageCompressPlatform(
            () => importImageXFiles([XFile(testFile.path)]),
          ),
        );

        final capturedImage =
            verify(
                  () => mockPersistenceLogic.createDbEntity(
                    captureAny(that: isA<JournalImage>()),
                    linkedId: any(named: 'linkedId'),
                    shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
                    enqueueSync: any(named: 'enqueueSync'),
                  ),
                ).captured.single
                as JournalImage;

        expect(capturedImage.data.imageFile, endsWith('.png'));
        expect(capturedImage.data.imageFile, isNot(endsWith('.heic')));
      });

      test('skips HEIC files on Linux before conversion', () async {
        final testFile = await createTestImageFile('screenshot.heic', 1024);

        await withTargetPlatform(
          TargetPlatform.linux,
          () => withFakeImageCompressPlatform(
            () => importImageXFiles([XFile(testFile.path)]),
          ),
        );

        verifyNever(
          () => mockPersistenceLogic.createDbEntity(
            any(that: isA<JournalImage>()),
            linkedId: any(named: 'linkedId'),
            shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
            enqueueSync: any(named: 'enqueueSync'),
          ),
        );
      });

      test('skips non-image file silently', () async {
        final testFile = await createTestImageFile('test.txt', 1024);
        expect(await importImageXFiles([XFile(testFile.path)]), isEmpty);
        verifyZeroInteractions(mockDomainLogger);
        verifyZeroInteractions(mockPersistenceLogic);
        expect(tempDir.listSync().single.path, testFile.path);
      });

      test('logs error for file exceeding size limit', () async {
        const largeSize = ImageImportConstants.maxFileSizeBytes + 1;
        final testFile = await createTestImageFile('large.jpg', largeSize);
        expect(await importImageXFiles([XFile(testFile.path)]), isEmpty);
        verifyZeroInteractions(mockPersistenceLogic);
        expect(tempDir.listSync().single.path, testFile.path);

        verify(
          () => mockDomainLogger.error(
            LogDomain.ai,
            any<Object>(that: contains('too large')),
            subDomain: 'importDroppedImages',
          ),
        ).called(1);
      });

      test(
        'dates the entry from EXIF capture time, not the drop time',
        () async {
          // A dropped file is streamed into a fresh temp file, so its mtime is
          // the drop time. The entry must instead carry the photo's original
          // capture time read from EXIF.
          final file = File(path.join(tempDir.path, 'photo.jpg'));
          await file.writeAsBytes(
            buildExifJpegWithDateTime('2024:01:15 10:20:30'),
          );
          // Make the mtime clearly different from the EXIF time so a regression
          // that falls back to mtime (the old bug) would be caught.
          await file.setLastModified(DateTime(2025, 6, 1, 8));

          await importImageXFiles([XFile(file.path)]);

          final captured = verify(
            () => mockPersistenceLogic.createMetadata(
              dateFrom: captureAny(named: 'dateFrom'),
              dateTo: captureAny(named: 'dateTo'),
              uuidV5Input: any(named: 'uuidV5Input'),
              categoryId: any(named: 'categoryId'),
              flag: any(named: 'flag'),
            ),
          ).captured;

          expect(captured[0], DateTime(2024, 1, 15, 10, 20, 30));
          expect(captured[1], DateTime(2024, 1, 15, 10, 20, 30));
        },
      );

      test(
        'falls back to the file modified time when EXIF has no timestamp',
        () async {
          // A plain (EXIF-less) image keeps the previous behaviour: the entry is
          // dated from the file's modified time, not DateTime.now().
          final file = await createTestImageFile('plain.jpg', 1024);
          final modified = DateTime(2025, 6, 1, 8, 30, 15);
          await file.setLastModified(modified);

          await importImageXFiles([XFile(file.path)]);

          final captured = verify(
            () => mockPersistenceLogic.createMetadata(
              dateFrom: captureAny(named: 'dateFrom'),
              dateTo: captureAny(named: 'dateTo'),
              uuidV5Input: any(named: 'uuidV5Input'),
              categoryId: any(named: 'categoryId'),
              flag: any(named: 'flag'),
            ),
          ).captured;

          expect(captured[0], modified);
          expect(captured[1], modified);
        },
      );

      test(
        'a missing image is logged and only the following image is returned',
        () async {
          final good = await createTestImageFile('good.jpg', 1024);
          final created = await importImageXFiles([
            XFile(path.join(tempDir.path, 'missing.jpg')),
            XFile(good.path),
          ]);
          final image = writtenImage();
          expect(created, [image.id]);
          expect(
            await storedImage(image).readAsBytes(),
            orderedEquals(await good.readAsBytes()),
          );
          verify(
            () => mockDomainLogger.error(
              LogDomain.ai,
              any(that: isA<FileSystemException>()),
              stackTrace: any(named: 'stackTrace', that: isNotNull),
              subDomain: 'importDroppedImages',
            ),
          ).called(1);
        },
      );
    });

    group('importImagePickerFiles', () {
      test('imports the files returned by the desktop file picker', () async {
        final testFile = await createTestImageFile('picked.jpg', 1024);

        final original = FileSelectorPlatform.instance;
        final fakeSelector = FakeFileSelectorPlatform()
          ..filesToReturn = [XFile(testFile.path)];
        FileSelectorPlatform.instance = fakeSelector;
        addTearDown(() => FileSelectorPlatform.instance = original);

        await importImagePickerFiles(
          linkedId: 'parent-123',
          categoryId: 'cat-456',
        );

        // A non-empty picker result must flow through importImageXFiles,
        // creating the linked image entry with the passed ids.
        verify(
          () => mockPersistenceLogic.createDbEntity(
            any(that: isA<JournalImage>()),
            linkedId: 'parent-123',
            shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
            enqueueSync: any(named: 'enqueueSync'),
          ),
        ).called(1);
      });

      test('does nothing when the picker returns no files', () async {
        final original = FileSelectorPlatform.instance;
        FileSelectorPlatform.instance = FakeFileSelectorPlatform();
        addTearDown(() => FileSelectorPlatform.instance = original);

        await importImagePickerFiles();

        verifyNever(
          () => mockPersistenceLogic.createDbEntity(
            any(that: isA<JournalImage>()),
            linkedId: any(named: 'linkedId'),
            shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
            enqueueSync: any(named: 'enqueueSync'),
          ),
        );
      });

      test('includes HEIC and HEIF in the picker on macOS', () async {
        final original = FileSelectorPlatform.instance;
        final fakeSelector = FakeFileSelectorPlatform();
        FileSelectorPlatform.instance = fakeSelector;
        addTearDown(() => FileSelectorPlatform.instance = original);

        await withTargetPlatform(TargetPlatform.macOS, importImagePickerFiles);

        expect(
          fakeSelector.lastAcceptedTypeGroups?.single.extensions,
          containsAll(['jpg', 'jpeg', 'png', 'heic', 'heif']),
        );
      });

      test('omits HEIC and HEIF from the picker on Linux', () async {
        final original = FileSelectorPlatform.instance;
        final fakeSelector = FakeFileSelectorPlatform();
        FileSelectorPlatform.instance = fakeSelector;
        addTearDown(() => FileSelectorPlatform.instance = original);

        await withTargetPlatform(TargetPlatform.linux, importImagePickerFiles);

        expect(
          fakeSelector.lastAcceptedTypeGroups?.single.extensions,
          containsAll(['jpg', 'jpeg', 'png']),
        );
        expect(
          fakeSelector.lastAcceptedTypeGroups?.single.extensions,
          isNot(contains('heic')),
        );
        expect(
          fakeSelector.lastAcceptedTypeGroups?.single.extensions,
          isNot(contains('heif')),
        );
      });
    });

    group('importGeneratedImageBytes', () {
      test('rejects images exceeding size limit', () async {
        final oversizedData = Uint8List(
          ImageImportConstants.maxFileSizeBytes + 1,
        );

        final result = await importGeneratedImageBytes(
          data: oversizedData,
          fileExtension: 'png',
          linkedId: 'test-id',
        );

        expect(result, isNull);
        verifyZeroInteractions(mockPersistenceLogic);
        expect(tempDir.listSync(), isEmpty);
        verify(
          () => mockDomainLogger.error(
            LogDomain.ai,
            any<Object>(that: contains('too large')),
            subDomain: 'importGeneratedImageBytes',
          ),
        ).called(1);
      });

      test(
        'generated artwork keeps its identity, attribution and collapsed link',
        () async {
          final bytes = Uint8List.fromList([0x89, 0x50, 0x4e, 0x47, 0xAB]);
          final attribution = fallbackAiWorkAttribution.copyWith(
            workType: AiWorkType.imageGeneration,
          );

          final result = await importGeneratedImageBytes(
            data: bytes,
            fileExtension: 'png',
            linkedId: 'linked-task-id',
            categoryId: 'cat-id',
            imageId: 'cover-art',
            aiAttribution: attribution,
          );

          final image = writtenImage(
            linkedId: 'linked-task-id',
            collapsed: true,
          );
          expect(result, image.id);
          expect(image.data.imageId, 'cover-art');
          expect(image.data.imageFile, 'cover-art.png');
          expect(image.data.aiAttribution, attribution);
          expectImportMetadata(image, categoryId: 'cat-id');
          expect(await storedImage(image).readAsBytes(), orderedEquals(bytes));
        },
      );

      test(
        'a rejected write logs the failure and returns no entry ID',
        () async {
          final failure = Exception('DB error');
          when(
            () => mockPersistenceLogic.createDbEntity(
              any(that: isA<JournalImage>()),
              linkedId: 'linked-id',
              shouldAddGeolocation: false,
              linkCollapsed: true,
            ),
          ).thenAnswer((_) async => throw failure);

          final result = await importGeneratedImageBytes(
            data: Uint8List.fromList([0xCC]),
            fileExtension: 'png',
            linkedId: 'linked-id',
          );

          expect(result, isNull);
          final image = writtenImage(linkedId: 'linked-id', collapsed: true);
          expect(image.data.imageId, isNotEmpty);
          expect(image.data.imageFile, '${image.data.imageId}.png');
          verify(
            () => mockDomainLogger.error(
              LogDomain.persistence,
              failure,
              stackTrace: any(named: 'stackTrace', that: isNotNull),
              subDomain: 'createImageEntry',
            ),
          ).called(1);
        },
      );
    });

    group('extractGpsCoordinates', () {
      test('returns null for empty data', () async {
        final result = await extractGpsCoordinates(
          Uint8List(0),
          DateTime(2024, 3, 15),
        );
        expect(result, isNull);
      });

      test('returns null for non-image data', () async {
        final result = await extractGpsCoordinates(
          Uint8List.fromList([0, 1, 2, 3, 4]),
          DateTime(2024, 3, 15),
        );
        expect(result, isNull);
      });
    });

    group('createAnalysisCallback', () {
      late MockAutomaticImageAnalysisTrigger mockTrigger;

      setUp(() {
        mockTrigger = MockAutomaticImageAnalysisTrigger();

        when(
          () => mockTrigger.triggerAutomaticImageAnalysis(
            imageEntryId: any(named: 'imageEntryId'),
            linkedTaskId: any(named: 'linkedTaskId'),
          ),
        ).thenAnswer((_) async {});
      });

      test('returns null when analysisTrigger is null', () {
        final callback = createAnalysisCallback(null, 'linked');
        expect(callback, isNull);
      });

      test('callback triggers analysis with correct parameters', () {
        final callback = createAnalysisCallback(mockTrigger, 'linked-456');

        final testEntity = JournalImage(
          meta: Metadata(
            id: 'image-789',
            createdAt: DateTime(2024),
            updatedAt: DateTime(2024),
            dateFrom: DateTime(2024),
            dateTo: DateTime(2024),
          ),
          data: ImageData(
            imageId: 'img-id',
            imageFile: 'test.jpg',
            imageDirectory: '/images/2024/',
            capturedAt: DateTime(2024),
          ),
        );

        callback!(testEntity);

        verify(
          () => mockTrigger.triggerAutomaticImageAnalysis(
            imageEntryId: 'image-789',
            linkedTaskId: 'linked-456',
          ),
        ).called(1);
      });

      test('callback works with null linkedId', () {
        final callback = createAnalysisCallback(mockTrigger, null);

        final testEntity = JournalImage(
          meta: Metadata(
            id: 'image-abc',
            createdAt: DateTime(2024),
            updatedAt: DateTime(2024),
            dateFrom: DateTime(2024),
            dateTo: DateTime(2024),
          ),
          data: ImageData(
            imageId: 'img-id',
            imageFile: 'test.jpg',
            imageDirectory: '/images/2024/',
            capturedAt: DateTime(2024),
          ),
        );

        callback!(testEntity);

        verify(
          () => mockTrigger.triggerAutomaticImageAnalysis(
            imageEntryId: 'image-abc',
          ),
        ).called(1);
      });
    }); // end createAnalysisCallback group
    group('EXIF timestamp persistence', () {
      final fallback = DateTime(2024, 6, 10, 12);

      Future<void> expectImportedImage(
        Uint8List bytes, {
        required DateTime capturedAt,
        DateTime? gpsTimestamp,
        String extension = 'jpg',
      }) async {
        await withClock(
          Clock.fixed(fallback),
          () => importPastedImages(
            data: bytes,
            fileExtension: extension,
            linkedId: 'parent-task',
            categoryId: 'photos',
          ),
        );

        final image =
            verify(
                  () => mockPersistenceLogic.createDbEntity(
                    captureAny(that: isA<JournalImage>()),
                    linkedId: 'parent-task',
                    shouldAddGeolocation: false,
                    // Verify the optional argument passed by production.
                    // ignore: avoid_redundant_argument_values
                    linkCollapsed: false,
                  ),
                ).captured.single
                as JournalImage;
        expect(image.data.capturedAt, capturedAt);
        expect(image.data.gpsTimestamp, gpsTimestamp);
        expect(image.data.imageFile, endsWith('.${extension.toLowerCase()}'));
        expect(image.data.geolocation, isNull);
        verify(
          () => mockPersistenceLogic.createMetadata(
            dateFrom: capturedAt,
            dateTo: capturedAt,
            uuidV5Input: any(named: 'uuidV5Input'),
            categoryId: 'photos',
            flag: EntryFlag.import,
          ),
        ).called(1);
        final file = File(
          path.join(
            tempDir.path,
            image.data.imageDirectory.replaceFirst(RegExp('^/'), ''),
            image.data.imageFile,
          ),
        );
        expect(await file.readAsBytes(), orderedEquals(bytes));
      }

      test(
        'prefers DateTimeOriginal over the image modification timestamp',
        () async {
          await expectImportedImage(
            buildExifJpegWithDateTime(
              '2023:12:25 14:30:45',
              originalDateTime: '2024:01:15 10:20:30',
            ),
            capturedAt: DateTime(2024, 1, 15, 10, 20, 30),
          );
        },
      );

      test(
        "keeps the satellite clock's time beside the capture time",
        () async {
          await expectImportedImage(
            _createJpegWithGpsClock(),
            capturedAt: fallback,
            gpsTimestamp: DateTime.utc(2026, 12, 19, 14, 4, 31),
          );
        },
      );

      test('uses Image DateTime when DateTimeOriginal is absent', () async {
        await expectImportedImage(
          buildExifJpegWithDateTime('2022:06:10 08:15:22'),
          capturedAt: DateTime(2022, 6, 10, 8, 15, 22),
        );
      });

      for (final (name, bytes) in [
        ('malformed date', buildExifJpegWithDateTime('not-a-date')),
        ('date only', buildExifJpegWithDateTime('2024:01:15')),
        ('no EXIF', Uint8List.fromList([0xff, 0xd8, 0xff, 0xd9])),
        ('empty data', Uint8List(0)),
        ('truncated TIFF', _createMinimalJpegWithExif()),
        (
          'invalid EXIF header',
          Uint8List.fromList([
            0xff,
            0xd8,
            0xff,
            0xe1,
            0,
            8,
            0x45,
            0x78,
            0x69,
            0x66,
            0xff,
            0xd9,
          ]),
        ),
      ]) {
        test('persists $name with the fallback timestamp', () async {
          await expectImportedImage(bytes, capturedAt: fallback);
        });
      }

      for (final extension in ['jpg', 'jpeg', 'JPG', 'JPEG', 'png', 'PNG']) {
        test('preserves clipboard bytes for $extension', () async {
          await expectImportedImage(
            Uint8List.fromList([0xff, 0xd8, 0xff, 0xd9]),
            capturedAt: fallback,
            extension: extension,
          );
        });
      }

      test('persists an image exactly at the size limit', () async {
        await expectImportedImage(
          Uint8List(ImageImportConstants.maxFileSizeBytes),
          capturedAt: fallback,
        );
      });
    });
  }); // end canonical group

  // ---------------------------------------------------------------------------
  // GPS tests (originally in image_import_gps_test.dart)
  // ---------------------------------------------------------------------------

  group('gps_tests', () {
    setUpAll(() async {
      getIt.pushNewScope();
      setFakeDocumentsPath();

      // Register mock services
      getIt
        ..registerSingleton<Directory>(await getApplicationDocumentsDirectory())
        ..registerSingleton<JournalDb>(MockJournalDb())
        ..registerSingleton<Fts5Db>(MockFts5Db())
        ..registerSingleton<PersistenceLogic>(MockPersistenceLogic())
        ..registerSingleton<VectorClockService>(MockVectorClockService())
        ..registerSingleton<UpdateNotifications>(MockUpdateNotifications())
        ..registerSingleton<NotificationService>(MockNotificationService())
        ..registerSingleton<TimeService>(MockTimeService())
        ..registerSingleton<DomainLogger>(MockDomainLogger());
    });

    tearDownAll(() async {
      await getIt.resetScope();
      await getIt.popScope();
    });

    group('extractGpsCoordinates Integration Tests', () {
      test(
        'handles minimal EXIF structure without GPS returning null',
        () async {
          // Minimal EXIF structure that lacks proper GPS data
          final jpegWithGps = Uint8List.fromList([
            0xFF, 0xD8, // SOI
            0xFF, 0xE1, // APP1 marker
            0x00, 0x0E, // APP1 length
            0x45, 0x78, 0x69, 0x66, 0x00, 0x00, // "Exif\0\0"
            // Minimal TIFF header
            0x49, 0x49, 0x2A, 0x00,
            0xFF, 0xD9, // EOI
          ]);

          // The EXIF library may not parse our incomplete hand-crafted data correctly
          final result = await extractGpsCoordinates(
            jpegWithGps,
            DateTime(2024, 1, 15, 10, 20, 30),
          );

          // Minimal structure without GPS data should return null
          expect(result, isNull);
        },
      );

      for (final (latitudeRef, longitudeRef, latitude, longitude, geohash) in [
        ('N', 'W', 37.7749, -122.4194, '9q8yyk8ytpxr'),
        ('S', 'E', -37.7749, 122.4194, 'q9r11er16b28'),
      ]) {
        test('extracts exact GPS coordinates from valid JPEG metadata '
            '$latitudeRef/$longitudeRef', () async {
          final jpegWithGps = _createJpegWithGpsExif(
            latitudeRef: latitudeRef,
            longitudeRef: longitudeRef,
          );
          final timestamp = DateTime(2024, 1, 15, 10, 20, 30);

          final result = await extractGpsCoordinates(jpegWithGps, timestamp);

          expect(result, isNotNull);
          expect(result!.latitude, closeTo(latitude, 1e-8));
          expect(result.longitude, closeTo(longitude, 1e-8));
          expect(result.geohashString, geohash);
          expect(result.createdAt, timestamp);
        });
      }

      test('returns null for image without GPS EXIF data', () async {
        // Minimal JPEG without GPS
        final jpegNoGps = Uint8List.fromList([
          0xFF, 0xD8, // SOI
          0xFF, 0xD9, // EOI
        ]);

        final result = await extractGpsCoordinates(
          jpegNoGps,
          DateTime(2024, 1, 15, 10, 20, 30),
        );

        expect(result, isNull);
      });

      test('returns null for corrupted EXIF data', () async {
        final corruptedData = Uint8List.fromList([
          0xFF, 0xD8, // JPEG start
          0xFF, 0xE1, // APP1 marker
          0x00, 0x10, // Length
          0x45, 0x78, 0x69, 0x66, 0x00, 0x00, // "Exif\0\0"
          // Garbage data
          ...List.generate(20, (i) => i % 256),
          0xFF, 0xD9, // EOI
        ]);

        final result = await extractGpsCoordinates(
          corruptedData,
          DateTime(2024, 1, 15, 10, 20, 30),
        );

        expect(result, isNull);
      });

      test('handles EXIF parsing failures gracefully', () async {
        // This test verifies that EXIF parsing failures return null gracefully
        final invalidData = Uint8List.fromList([
          0xFF, 0xD8, // SOI
          0xFF, 0xE1, // APP1
          0x00, 0x08, // Very short length
          0x45, 0x78, // Incomplete "Exif"
          0xFF, 0xD9, // EOI
        ]);

        final result = await extractGpsCoordinates(
          invalidData,
          DateTime(2024, 1, 15, 10, 20, 30),
        );

        // Should return null without throwing
        expect(result, isNull);
      });

      test('returns null for empty data', () async {
        final emptyData = Uint8List.fromList([]);

        final result = await extractGpsCoordinates(
          emptyData,
          DateTime(2024, 1, 15, 10, 20, 30),
        );

        expect(result, isNull);
      });
    });
  });

  // ---------------------------------------------------------------------------
  // EXIF/GPS integration tests (originally in image_import_exif_gps_integration_test.dart)
  // ---------------------------------------------------------------------------

  group('exif_gps_integration', () {
    late MockDomainLogger mockLoggingServiceIntegration;

    setUpAll(() {
      registerFallbackValue(StackTrace.current);
      registerFallbackValue(Exception('test'));
    });

    setUp(() {
      mockLoggingServiceIntegration = MockDomainLogger();
      getIt.allowReassignment = true;

      if (getIt.isRegistered<DomainLogger>()) {
        getIt.unregister<DomainLogger>();
      }

      getIt.registerSingleton<DomainLogger>(mockLoggingServiceIntegration);

      when(
        () => mockLoggingServiceIntegration.error(
          any<LogDomain>(),
          any<Object>(),
          stackTrace: any<StackTrace>(named: 'stackTrace'),
          subDomain: any<String>(named: 'subDomain'),
        ),
      ).thenAnswer((_) async {});
    });

    group('extractGpsCoordinates - Success Paths Coverage', () {
      test('covers exception handling in extractGpsCoordinates', () async {
        // Invalid JPEG data to trigger exception path
        final invalidData = Uint8List.fromList([0x00, 0x01, 0x02]);

        final result = await extractGpsCoordinates(
          invalidData,
          DateTime(2024, 3, 15, 10, 30),
        );

        // Should return null (lines 393-401)
        // Exception is logged internally but we can't easily verify it
        // since readExifFromBytes catches the error
        expect(result, isNull);
      });
    });

    group('Edge Cases for Complete Coverage', () {
      test('handles empty EXIF data', () async {
        // Minimal JPEG without EXIF
        final minimalJpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xD9]);

        final result = await extractGpsCoordinates(
          minimalJpeg,
          DateTime(2024, 3, 15, 10, 30),
        );

        expect(result, isNull);
      });
    });

    tearDown(() {
      if (getIt.isRegistered<DomainLogger>()) {
        getIt.unregister<DomainLogger>();
      }
    });
  });

  // ---------------------------------------------------------------------------
  // Widget tests (originally in image_import_widget_test.dart)
  // ---------------------------------------------------------------------------

  group('widget_tests', () {
    late MockDomainLogger mockLoggingServiceWidget;
    late Directory tempDirWidget;

    setUpAll(() async {
      getIt.pushNewScope();
      setFakeDocumentsPath();

      mockLoggingServiceWidget = MockDomainLogger();

      // Register mock services
      getIt
        ..registerSingleton<Directory>(await getApplicationDocumentsDirectory())
        ..registerSingleton<JournalDb>(MockJournalDb())
        ..registerSingleton<Fts5Db>(MockFts5Db())
        ..registerSingleton<PersistenceLogic>(MockPersistenceLogic())
        ..registerSingleton<VectorClockService>(MockVectorClockService())
        ..registerSingleton<UpdateNotifications>(MockUpdateNotifications())
        ..registerSingleton<NotificationService>(MockNotificationService())
        ..registerSingleton<TimeService>(MockTimeService())
        ..registerSingleton<DomainLogger>(mockLoggingServiceWidget);

      // Create temp directory for file operations
      tempDirWidget = await Directory.systemTemp.createTemp('lotti_test_');
    });

    tearDownAll(() async {
      await getIt.resetScope();
      await getIt.popScope();
      // Clean up temp directory
      if (tempDirWidget.existsSync()) {
        await tempDirWidget.delete(recursive: true);
      }
    });

    setUp(() {
      // Silence logging side effects
      when(
        () => mockLoggingServiceWidget.error(
          any<LogDomain>(),
          any<Object>(),
          stackTrace: any<StackTrace?>(named: 'stackTrace'),
          subDomain: any<String?>(named: 'subDomain'),
        ),
      ).thenAnswer((_) async {});
    });

    group('importImageAssets — gallery permission', () {
      const photoManager = MethodChannel('com.fluttercandies/photo_manager');
      // PermissionState indices, as the plugin sends them.
      const denied = 2;
      const authorized = 3;
      const limited = 4;

      /// Answers the permission request with [permission] and an empty
      /// gallery, and returns the names of the plugin calls as they arrive.
      List<String> stubPhotoManager(WidgetTester tester, int permission) {
        final calls = <String>[];
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          photoManager,
          (call) async {
            calls.add(call.method);
            return switch (call.method) {
              'requestPermissionExtend' => permission,
              'getAssetPathList' => <String, dynamic>{
                'data': <Map<dynamic, dynamic>>[],
              },
              _ => null,
            };
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            photoManager,
            null,
          ),
        );
        return calls;
      }

      Future<void> tapImport(
        WidgetTester tester, {
        int imports = 1,
        Future<void> Function(String entryId)? onExisting,
      }) async {
        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            home: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => Future.wait([
                  for (var i = 0; i < imports; i++)
                    importImageAssets(
                      context,
                      linkedId: 'task-1',
                      categoryId: 'category-1',
                      onExisting: onExisting,
                    ),
                ]),
                child: const Text('Pick'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Pick'));
        await tester.pumpAndSettle();
      }

      testWidgets('a refused permission never loads the gallery', (
        tester,
      ) async {
        final calls = stubPhotoManager(tester, denied);
        final existing = <String>[];

        await tapImport(tester, onExisting: (id) async => existing.add(id));

        expect(calls, ['requestPermissionExtend']);
        expect(existing, isEmpty);
      });

      for (final (name, permission) in [
        ('full access', authorized),
        ('limited access', limited),
      ]) {
        testWidgets('$name loads the gallery', (tester) async {
          final calls = stubPhotoManager(tester, permission);

          await tapImport(tester);

          expect(calls.first, 'requestPermissionExtend');
          expect(calls, contains('getAssetPathList'));
        });
      }

      testWidgets('a widget gone by the time permission arrives opens no '
          'gallery', (tester) async {
        final calls = stubPhotoManager(tester, authorized);
        late BuildContext savedContext;
        await tester.pumpWidget(
          MaterialApp(
            builder: LegacyMaterialBridge.builder,
            home: Builder(
              builder: (context) {
                savedContext = context;
                return const SizedBox();
              },
            ),
          ),
        );
        await tester.pumpWidget(const SizedBox());

        await importImageAssets(savedContext);

        expect(calls, ['requestPermissionExtend']);
      });

      testWidgets('each of several imports started together asks for '
          'permission itself', (tester) async {
        final calls = stubPhotoManager(tester, denied);

        await tapImport(tester, imports: 3);

        expect(calls, List.filled(3, 'requestPermissionExtend'));
      });
    });
  });
}
