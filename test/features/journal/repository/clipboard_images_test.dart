import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/journal/repository/clipboard_images.dart';
import 'package:lotti/features/journal/repository/clipboard_repository.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fake_image_compress_platform.dart';
import '../../../helpers/fallbacks.dart';
import '../../../helpers/target_platform.dart';
import '../../../helpers/test_get_it.dart';
import '../../../mocks/mocks.dart';

final _png = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A]);
final _jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0, 0]);
final _bmp = Uint8List.fromList(img.encodeBmp(img.Image(width: 2, height: 2)));

/// An ISO base media file header with major [brand], as HEIC/HEIF carry.
Uint8List _isoMedia(String brand) =>
    Uint8List.fromList([0, 0, 0, 24, ...'ftyp'.codeUnits, ...brand.codeUnits]);

ClipboardImageReader _holding(Uint8List? bytes) =>
    () async => bytes;

void main() {
  setUpAll(registerAllFallbackValues);

  group('clipboardImageFormatOf', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('reads PNG, JPEG and BMP from their magic bytes', () {
      expect(clipboardImageFormatOf(_png), 'png');
      expect(clipboardImageFormatOf(_jpeg), 'jpg');
      expect(clipboardImageFormatOf(_bmp), 'bmp');
    });

    test('rejects bytes that are no image the import accepts', () {
      expect(clipboardImageFormatOf(Uint8List(0)), isNull);
      expect(
        clipboardImageFormatOf(Uint8List.fromList('GIF89a'.codeUnits)),
        isNull,
      );
    });

    test('reads HEIC and HEIF brands where the platform converts them', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(clipboardImageFormatOf(_isoMedia('heic')), 'heic');
      expect(clipboardImageFormatOf(_isoMedia('mif1')), 'heif');
      expect(clipboardImageFormatOf(_isoMedia('mp42')), isNull);
    });

    test('refuses HEIC where the platform cannot convert it', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      expect(clipboardImageFormatOf(_isoMedia('heic')), isNull);
    });
  });

  group('readClipboardImage', () {
    test('hands PNG and JPEG bytes through unchanged', () async {
      expect(await readClipboardImage(_holding(_png)), (
        data: _png,
        extension: 'png',
      ));
      expect(await readClipboardImage(_holding(_jpeg)), (
        data: _jpeg,
        extension: 'jpg',
      ));
    });

    test('re-encodes a Windows BMP as PNG', () async {
      final image = await readClipboardImage(_holding(_bmp));
      expect(image?.extension, 'png');
      expect(clipboardImageFormatOf(image!.data), 'png');
      expect(img.decodePng(image.data)?.width, 2);
    });

    test('is null for an empty clipboard or an unaccepted format', () async {
      expect(await readClipboardImage(_holding(null)), isNull);
      expect(
        await readClipboardImage(_holding(Uint8List.fromList([1, 2, 3]))),
        isNull,
      );
    });
  });

  group('importClipboardImage', () {
    late Directory documents;
    late MockPersistenceLogic persistenceLogic;

    setUp(() async {
      documents = Directory.systemTemp.createTempSync('clipboard_images_');
      persistenceLogic = MockPersistenceLogic();
      await setUpTestGetIt(
        additionalSetup: () {
          getIt
            ..registerSingleton<Directory>(documents)
            ..registerSingleton<PersistenceLogic>(persistenceLogic);
        },
      );
      when(
        () => persistenceLogic.createMetadata(
          dateFrom: any(named: 'dateFrom'),
          dateTo: any(named: 'dateTo'),
          uuidV5Input: any(named: 'uuidV5Input'),
          flag: any(named: 'flag'),
          categoryId: any(named: 'categoryId'),
        ),
      ).thenAnswer((invocation) async {
        final at = DateTime(2026, 9, 19, 10);
        return Metadata(
          id: 'pasted-image',
          createdAt: at,
          updatedAt: at,
          dateFrom: at,
          dateTo: at,
          categoryId: invocation.namedArguments[#categoryId] as String?,
        );
      });
      when(
        () => persistenceLogic.createDbEntity(
          any(),
          linkedId: any(named: 'linkedId'),
          shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
          linkCollapsed: any(named: 'linkCollapsed'),
        ),
      ).thenAnswer((_) async => true);
    });

    tearDown(() async {
      await tearDownTestGetIt();
      documents.deleteSync(recursive: true);
    });

    test('imports the image, linked collapsed in the given category, '
        'and returns the new entry', () async {
      final imported = await importClipboardImage(
        _holding(_png),
        linkedId: 'task-1',
        categoryId: 'cat-1',
        linkCollapsed: true,
      );

      expect(imported, (id: 'pasted-image', created: true));
      final written =
          verify(
                () => persistenceLogic.createDbEntity(
                  captureAny(),
                  linkedId: 'task-1',
                  shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
                  linkCollapsed: true,
                ),
              ).captured.single
              as JournalImage;
      expect(written.meta.categoryId, 'cat-1');
      expect(written.data.imageFile, endsWith('.png'));
    });

    /// The image entry the import wrote.
    JournalImage written() =>
        verify(
              () => persistenceLogic.createDbEntity(
                captureAny(),
                linkedId: 'person-1',
                shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
              ),
            ).captured.single
            as JournalImage;

    test('stores a JPEG as jpg, and runs the given analysis on the new '
        'entry', () async {
      final trigger = MockAutomaticImageAnalysisTrigger();
      when(
        () => trigger.triggerAutomaticImageAnalysis(
          imageEntryId: any(named: 'imageEntryId'),
          linkedTaskId: any(named: 'linkedTaskId'),
        ),
      ).thenAnswer((_) async {});

      await importClipboardImage(
        _holding(_jpeg),
        linkedId: 'person-1',
        analysisTrigger: trigger,
      );
      await pumpEventQueue();

      expect(written().data.imageFile, endsWith('.jpg'));
      verify(
        () => trigger.triggerAutomaticImageAnalysis(
          imageEntryId: 'pasted-image',
          linkedTaskId: 'person-1',
        ),
      ).called(1);
    });

    test(
      'stores a HEIC image as JPEG where the platform converts it',
      () async {
        await withTargetPlatform(TargetPlatform.macOS, () async {
          await withFakeImageCompressPlatform(
            () => importClipboardImage(
              _holding(
                Uint8List.fromList([..._isoMedia('heic'), 0, 0, 0, 0]),
              ),
              linkedId: 'person-1',
            ),
          );

          expect(written().data.imageFile, endsWith('.jpg'));
        });
      },
    );

    test('returns null without importing when the clipboard holds no '
        'image', () async {
      for (final bytes in [null, Uint8List.fromList('text'.codeUnits)]) {
        expect(
          await importClipboardImage(_holding(bytes), linkedId: 'task-1'),
          isNull,
        );
      }
      verifyNever(
        () => persistenceLogic.createDbEntity(
          any(),
          linkedId: any(named: 'linkedId'),
          shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
          linkCollapsed: any(named: 'linkCollapsed'),
        ),
      );
    });
  });
}
