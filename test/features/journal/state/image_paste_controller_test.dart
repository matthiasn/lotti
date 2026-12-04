// ignore_for_file: unnecessary_lambdas

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/database/fts5_db.dart';
import 'package:lotti/features/ai/helpers/automatic_image_analysis_trigger.dart';
import 'package:lotti/features/journal/repository/clipboard_repository.dart';
import 'package:lotti/features/journal/state/image_paste_controller.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/services/db_notification.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/services/notification_service.dart';
import 'package:lotti/services/outbox_service.dart';
import 'package:lotti/services/time_service.dart';
import 'package:lotti/services/vector_clock_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod/riverpod.dart';
import 'package:super_clipboard/super_clipboard.dart';

import '../../../helpers/fake_image_compress_platform.dart';
import '../../../helpers/path_provider.dart';
import '../../../helpers/target_platform.dart';
import '../../../mocks/mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late MockSystemClipboard mockClipboard;
  late MockClipboardReader mockReader;
  late MockClipboardDataReader mockItem;
  late MockDataReaderFile mockFile;
  late MockPersistenceLogic mockPersistenceLogic;
  late MockDomainLogger mockLoggingService;
  late MockAutomaticImageAnalysisTrigger mockImageAnalysisTrigger;

  setUpAll(() async {
    // Isolate all registrations in a dedicated scope for this file
    getIt.pushNewScope();
    setFakeDocumentsPath();

    // Mocktail fallback for typed argument matchers
    registerFallbackValue(FakeJournalImage());

    // Clear any existing registrations to avoid conflicts with other tests
    if (getIt.isRegistered<Directory>()) {
      await getIt.unregister<Directory>();
    }
    if (getIt.isRegistered<JournalDb>()) {
      await getIt.unregister<JournalDb>();
    }
    if (getIt.isRegistered<Fts5Db>()) {
      await getIt.unregister<Fts5Db>();
    }
    if (getIt.isRegistered<PersistenceLogic>()) {
      await getIt.unregister<PersistenceLogic>();
    }
    if (getIt.isRegistered<VectorClockService>()) {
      await getIt.unregister<VectorClockService>();
    }
    if (getIt.isRegistered<UpdateNotifications>()) {
      await getIt.unregister<UpdateNotifications>();
    }
    if (getIt.isRegistered<OutboxService>()) {
      await getIt.unregister<OutboxService>();
    }
    if (getIt.isRegistered<NotificationService>()) {
      await getIt.unregister<NotificationService>();
    }
    if (getIt.isRegistered<TimeService>()) {
      await getIt.unregister<TimeService>();
    }
    if (getIt.isRegistered<DomainLogger>()) {
      await getIt.unregister<DomainLogger>();
    }

    // Create and keep references to mocks we need to stub
    mockPersistenceLogic = MockPersistenceLogic();
    mockLoggingService = MockDomainLogger();

    // Register all required mock services
    getIt
      ..registerSingleton<Directory>(await getApplicationDocumentsDirectory())
      ..registerSingleton<JournalDb>(MockJournalDb())
      ..registerSingleton<Fts5Db>(MockFts5Db())
      ..registerSingleton<PersistenceLogic>(mockPersistenceLogic)
      ..registerSingleton<VectorClockService>(MockVectorClockService())
      ..registerSingleton<UpdateNotifications>(MockUpdateNotifications())
      ..registerSingleton<OutboxService>(MockOutboxService())
      ..registerSingleton<NotificationService>(MockNotificationService())
      ..registerSingleton<TimeService>(MockTimeService())
      ..registerSingleton<DomainLogger>(mockLoggingService);
  });

  tearDownAll(() async {
    // Pop the scope and dispose resources
    await getIt.resetScope();
    await getIt.popScope();
    // Clean up GetIt registrations
    if (getIt.isRegistered<Directory>()) {
      await getIt.unregister<Directory>();
    }
    if (getIt.isRegistered<JournalDb>()) {
      await getIt.unregister<JournalDb>();
    }
    if (getIt.isRegistered<Fts5Db>()) {
      await getIt.unregister<Fts5Db>();
    }
    if (getIt.isRegistered<PersistenceLogic>()) {
      await getIt.unregister<PersistenceLogic>();
    }
    if (getIt.isRegistered<VectorClockService>()) {
      await getIt.unregister<VectorClockService>();
    }
    if (getIt.isRegistered<UpdateNotifications>()) {
      await getIt.unregister<UpdateNotifications>();
    }
    if (getIt.isRegistered<OutboxService>()) {
      await getIt.unregister<OutboxService>();
    }
    if (getIt.isRegistered<NotificationService>()) {
      await getIt.unregister<NotificationService>();
    }
    if (getIt.isRegistered<TimeService>()) {
      await getIt.unregister<TimeService>();
    }
    if (getIt.isRegistered<DomainLogger>()) {
      await getIt.unregister<DomainLogger>();
    }
  });

  setUp(() {
    // Created once in setUpAll with its stubs; the entities one test creates
    // must not be captured by another's verify, whatever the test order.
    clearInteractions(mockPersistenceLogic);
    mockClipboard = MockSystemClipboard();
    mockReader = MockClipboardReader();
    mockItem = MockClipboardDataReader();
    mockFile = MockDataReaderFile();
    mockImageAnalysisTrigger = MockAutomaticImageAnalysisTrigger();

    // Setup default mock behavior for image analysis trigger
    when(
      () => mockImageAnalysisTrigger.triggerAutomaticImageAnalysis(
        imageEntryId: any(named: 'imageEntryId'),
        linkedTaskId: any(named: 'linkedTaskId'),
      ),
    ).thenAnswer((_) async {});

    container = ProviderContainer(
      overrides: [
        clipboardRepositoryProvider.overrideWithValue(mockClipboard),
        automaticImageAnalysisTriggerProvider.overrideWithValue(
          mockImageAnalysisTrigger,
        ),
      ],
    );

    when(() => mockClipboard.read()).thenAnswer((_) async => mockReader);
    // Mock the items list to contain a single item for most tests
    when(() => mockReader.items).thenReturn([mockItem]);

    // Stub persistence logic used by JournalRepository.createImageEntry
    when(
      () => mockPersistenceLogic.createMetadata(
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
        uuidV5Input: any(named: 'uuidV5Input'),
        flag: any(named: 'flag'),
        categoryId: any(named: 'categoryId'),
      ),
    ).thenAnswer((_) async {
      final testDate = DateTime(2024, 3, 15, 10, 30);
      return Metadata(
        id: 'meta-id',
        createdAt: testDate,
        updatedAt: testDate,
        dateFrom: testDate,
        dateTo: testDate,
      );
    });

    when(
      () => mockPersistenceLogic.createDbEntity(
        any<JournalImage>(that: isA<JournalImage>()),
        linkedId: any(named: 'linkedId'),
        shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
        enqueueSync: any(named: 'enqueueSync'),
      ),
    ).thenAnswer((_) async => true);

    // Silence logging side effects
    when(
      () => mockLoggingService.error(
        any<LogDomain>(),
        any<Object>(),
        stackTrace: any<StackTrace?>(named: 'stackTrace'),
        subDomain: any<String?>(named: 'subDomain'),
      ),
    ).thenAnswer((_) async {});
  });

  group('ImagePasteController', () {
    test('build returns false when clipboard is null', () async {
      final container = ProviderContainer(
        overrides: [
          clipboardRepositoryProvider.overrideWithValue(null),
        ],
      );

      final result = await container.read(
        imagePasteControllerProvider((
          linkedFromId: null,
          categoryId: null,
        )).future,
      );

      expect(result, false);
    });

    test('build returns true when PNG is available', () async {
      when(() => mockItem.canProvide(Formats.png)).thenReturn(true);
      when(() => mockItem.canProvide(Formats.jpeg)).thenReturn(false);

      final result = await container.read(
        imagePasteControllerProvider((
          linkedFromId: null,
          categoryId: null,
        )).future,
      );

      expect(result, true);
    });

    test('build returns true when JPEG is available', () async {
      when(() => mockItem.canProvide(Formats.png)).thenReturn(false);
      when(() => mockItem.canProvide(Formats.jpeg)).thenReturn(true);

      final result = await container.read(
        imagePasteControllerProvider((
          linkedFromId: null,
          categoryId: null,
        )).future,
      );

      expect(result, true);
    });

    for (final scenario in [
      (format: Formats.heic, name: 'HEIC'),
      (format: Formats.heif, name: 'HEIF'),
    ]) {
      test('build returns true when ${scenario.name} is available', () async {
        await withTargetPlatform(
          TargetPlatform.macOS,
          () async {
            when(() => mockItem.canProvide(Formats.jpeg)).thenReturn(false);
            when(() => mockItem.canProvide(Formats.png)).thenReturn(false);
            when(
              () => mockItem.canProvide(Formats.heic),
            ).thenReturn(scenario.format == Formats.heic);
            when(
              () => mockItem.canProvide(Formats.heif),
            ).thenReturn(scenario.format == Formats.heif);

            final result = await container.read(
              imagePasteControllerProvider((
                linkedFromId: null,
                categoryId: null,
              )).future,
            );

            expect(result, true);
          },
        );
      });
    }

    test('build ignores HEIC-only clipboard data on Linux', () async {
      await withTargetPlatform(
        TargetPlatform.linux,
        () async {
          when(() => mockItem.canProvide(Formats.jpeg)).thenReturn(false);
          when(() => mockItem.canProvide(Formats.png)).thenReturn(false);

          final result = await container.read(
            imagePasteControllerProvider((
              linkedFromId: null,
              categoryId: null,
            )).future,
          );

          expect(result, false);
          verifyNever(() => mockItem.canProvide(Formats.heic));
          verifyNever(() => mockItem.canProvide(Formats.heif));
        },
      );
    });

    test('paste handles PNG data correctly', () async {
      when(() => mockItem.canProvide(Formats.png)).thenReturn(true);
      when(() => mockItem.canProvide(Formats.jpeg)).thenReturn(false);

      when(
        () => mockItem.getFile(
          Formats.png,
          any(),
          onError: any(named: 'onError'),
        ),
      ).thenAnswer((invocation) {
        final callback =
            invocation.positionalArguments[1] as void Function(DataReaderFile);
        callback(mockFile);
        return null;
      });

      when(
        () => mockFile.readAll(),
      ).thenAnswer((_) async => Uint8List.fromList([1, 2, 3]));

      final controller = container.read(
        imagePasteControllerProvider((
          linkedFromId: 'testLink',
          categoryId: 'testCategory',
        )).notifier,
      );

      await controller.paste();

      // Ensure async work triggered by paste completes to avoid interactions
      // with tearDown/other suites that may reset GetIt.
      await pumpEventQueue();

      verify(
        () => mockItem.getFile(
          Formats.png,
          any(),
          onError: any(named: 'onError'),
        ),
      ).called(1);
      verify(() => mockFile.readAll()).called(1);
    });

    // A host whose pictures are analysed on another subject's terms — a
    // check-in, on its person's — hands its own trigger to the paste.
    test('paste hands each image to the given trigger instead of the '
        'automatic one', () async {
      when(() => mockItem.canProvide(Formats.png)).thenReturn(true);
      when(() => mockItem.canProvide(Formats.jpeg)).thenReturn(false);
      when(
        () => mockItem.getFile(
          Formats.png,
          any(),
          onError: any(named: 'onError'),
        ),
      ).thenAnswer((invocation) {
        final callback =
            invocation.positionalArguments[1] as void Function(DataReaderFile);
        callback(mockFile);
        return null;
      });
      when(
        () => mockFile.readAll(),
      ).thenAnswer((_) async => Uint8List.fromList([1, 2, 3]));
      final hostTrigger = MockAutomaticImageAnalysisTrigger();
      when(
        () => hostTrigger.triggerAutomaticImageAnalysis(
          imageEntryId: any(named: 'imageEntryId'),
          linkedTaskId: any(named: 'linkedTaskId'),
        ),
      ).thenAnswer((_) async {});

      await container
          .read(
            imagePasteControllerProvider((
              linkedFromId: 'testLink',
              categoryId: 'testCategory',
            )).notifier,
          )
          .paste(analysisTrigger: hostTrigger);
      await pumpEventQueue();

      verify(
        () => hostTrigger.triggerAutomaticImageAnalysis(
          imageEntryId: any(named: 'imageEntryId'),
          linkedTaskId: 'testLink',
        ),
      ).called(1);
      verifyNever(
        () => mockImageAnalysisTrigger.triggerAutomaticImageAnalysis(
          imageEntryId: any(named: 'imageEntryId'),
          linkedTaskId: any(named: 'linkedTaskId'),
        ),
      );
    });

    test('paste handles JPEG data correctly', () async {
      when(() => mockItem.canProvide(Formats.png)).thenReturn(false);
      when(() => mockItem.canProvide(Formats.jpeg)).thenReturn(true);

      when(
        () => mockItem.getFile(
          Formats.jpeg,
          any(),
          onError: any(named: 'onError'),
        ),
      ).thenAnswer((
        invocation,
      ) {
        final callback =
            invocation.positionalArguments[1] as void Function(DataReaderFile);
        callback(mockFile);
        return null;
      });

      when(
        () => mockFile.readAll(),
      ).thenAnswer((_) async => Uint8List.fromList([1, 2, 3]));

      final controller = container.read(
        imagePasteControllerProvider((
          linkedFromId: 'testLink',
          categoryId: 'testCategory',
        )).notifier,
      );

      await controller.paste();

      // Ensure any pending async completes before expectations/teardown
      await pumpEventQueue();

      verify(
        () => mockItem.getFile(
          Formats.jpeg,
          any(),
          onError: any(named: 'onError'),
        ),
      ).called(1);
      verify(() => mockFile.readAll()).called(1);
    });

    for (final scenario in [
      (format: Formats.heic, name: 'HEIC'),
      (format: Formats.heif, name: 'HEIF'),
    ]) {
      test('paste handles ${scenario.name} data as stored JPEG', () async {
        await withTargetPlatform(
          TargetPlatform.macOS,
          () async {
            clearInteractions(mockPersistenceLogic);
            when(() => mockItem.canProvide(Formats.jpeg)).thenReturn(false);
            when(() => mockItem.canProvide(Formats.png)).thenReturn(false);
            when(
              () => mockItem.canProvide(Formats.heic),
            ).thenReturn(scenario.format == Formats.heic);
            when(
              () => mockItem.canProvide(Formats.heif),
            ).thenReturn(scenario.format == Formats.heif);

            when(
              () => mockItem.getFile(
                scenario.format,
                any(),
                onError: any(named: 'onError'),
              ),
            ).thenAnswer((invocation) {
              final callback =
                  invocation.positionalArguments[1]
                      as void Function(DataReaderFile);
              callback(mockFile);
              return null;
            });

            when(
              () => mockFile.readAll(),
            ).thenAnswer((_) async => Uint8List.fromList([1, 2, 3]));

            final controller = container.read(
              imagePasteControllerProvider((
                linkedFromId: 'testLink',
                categoryId: 'testCategory',
              )).notifier,
            );

            await withFakeImageCompressPlatform(controller.paste);
            await pumpEventQueue();

            final capturedImage =
                verify(
                      () => mockPersistenceLogic.createDbEntity(
                        captureAny(that: isA<JournalImage>()),
                        linkedId: 'testLink',
                        shouldAddGeolocation: any(
                          named: 'shouldAddGeolocation',
                        ),
                        enqueueSync: any(named: 'enqueueSync'),
                      ),
                    ).captured.single
                    as JournalImage;

            expect(capturedImage.data.imageFile, endsWith('.jpg'));
            verify(
              () => mockItem.getFile(
                scenario.format,
                any(),
                onError: any(named: 'onError'),
              ),
            ).called(1);
            verify(() => mockFile.readAll()).called(1);
          },
        );
      });
    }

    test('paste skips HEIC-only clipboard data on Linux', () async {
      await withTargetPlatform(
        TargetPlatform.linux,
        () async {
          when(() => mockItem.canProvide(Formats.jpeg)).thenReturn(false);
          when(() => mockItem.canProvide(Formats.png)).thenReturn(false);

          final controller = container.read(
            imagePasteControllerProvider((
              linkedFromId: 'testLink',
              categoryId: 'testCategory',
            )).notifier,
          );

          await controller.paste();
          await pumpEventQueue();

          verifyNever(() => mockItem.canProvide(Formats.heic));
          verifyNever(() => mockItem.canProvide(Formats.heif));
          verifyNever(
            () =>
                mockItem.getFile(any(), any(), onError: any(named: 'onError')),
          );
        },
      );
    });

    test('paste surfaces errors from clipboard file reads', () async {
      when(() => mockItem.canProvide(Formats.png)).thenReturn(false);
      when(() => mockItem.canProvide(Formats.jpeg)).thenReturn(true);

      when(
        () => mockItem.getFile(
          Formats.jpeg,
          any(),
          onError: any(named: 'onError'),
        ),
      ).thenAnswer((
        invocation,
      ) {
        final callback =
            invocation.positionalArguments[1] as void Function(DataReaderFile);
        callback(mockFile);
        return null;
      });

      when(
        () => mockFile.readAll(),
      ).thenThrow(StateError('clipboard read failed'));

      final controller = container.read(
        imagePasteControllerProvider((
          linkedFromId: 'testLink',
          categoryId: 'testCategory',
        )).notifier,
      );

      await expectLater(controller.paste(), throwsA(isA<StateError>()));
    });

    test(
      'paste handles only PNG when both PNG and JPEG are available',
      () async {
        when(() => mockItem.canProvide(Formats.png)).thenReturn(true);
        when(() => mockItem.canProvide(Formats.jpeg)).thenReturn(true);

        when(
          () => mockItem.getFile(
            Formats.png,
            any(),
            onError: any(named: 'onError'),
          ),
        ).thenAnswer((
          invocation,
        ) {
          final callback =
              invocation.positionalArguments[1]
                  as void Function(DataReaderFile);
          callback(mockFile);
          return null;
        });

        when(
          () => mockFile.readAll(),
        ).thenAnswer((_) async => Uint8List.fromList([1, 2, 3]));

        final controller = container.read(
          imagePasteControllerProvider((
            linkedFromId: 'testLink',
            categoryId: 'testCategory',
          )).notifier,
        );

        await controller.paste();

        // Ensure any pending async completes before expectations/teardown
        await pumpEventQueue();

        final capturedImage =
            verify(
                  () => mockPersistenceLogic.createDbEntity(
                    captureAny(that: isA<JournalImage>()),
                    linkedId: 'testLink',
                    shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
                    enqueueSync: any(named: 'enqueueSync'),
                  ),
                ).captured.single
                as JournalImage;

        expect(capturedImage.data.imageFile, endsWith('.png'));
        verify(
          () => mockItem.getFile(
            Formats.png,
            any(),
            onError: any(named: 'onError'),
          ),
        ).called(1);
        verify(() => mockFile.readAll()).called(1);
        verifyNever(
          () => mockItem.getFile(
            Formats.jpeg,
            any(),
            onError: any(named: 'onError'),
          ),
        );
      },
    );

    test('paste handles multiple clipboard items (3 JPEG images)', () async {
      // Create 3 mock items
      final mockItem1 = MockClipboardDataReader();
      final mockItem2 = MockClipboardDataReader();
      final mockItem3 = MockClipboardDataReader();
      final mockFile1 = MockDataReaderFile();
      final mockFile2 = MockDataReaderFile();
      final mockFile3 = MockDataReaderFile();

      // Override the items list with 3 items
      final mockItems = [mockItem1, mockItem2, mockItem3];
      final mockFiles = [mockFile1, mockFile2, mockFile3];
      when(() => mockReader.items).thenReturn(mockItems);

      // Set up each item and file
      for (var i = 0; i < mockItems.length; i++) {
        final item = mockItems[i];
        final file = mockFiles[i];
        when(() => item.canProvide(Formats.jpeg)).thenReturn(true);
        when(() => item.canProvide(Formats.png)).thenReturn(false);
        when(
          () =>
              item.getFile(Formats.jpeg, any(), onError: any(named: 'onError')),
        ).thenAnswer((invocation) {
          final callback =
              invocation.positionalArguments[1]
                  as void Function(DataReaderFile);
          callback(file);
          return null;
        });
        when(() => file.readAll()).thenAnswer(
          (_) async => Uint8List.fromList([i * 3 + 1, i * 3 + 2, i * 3 + 3]),
        );
      }

      final controller = container.read(
        imagePasteControllerProvider((
          linkedFromId: 'testLink',
          categoryId: 'testCategory',
        )).notifier,
      );

      await controller.paste();
      await pumpEventQueue();

      // Verify all 3 items were processed
      verify(
        () => mockItem1.getFile(
          Formats.jpeg,
          any(),
          onError: any(named: 'onError'),
        ),
      ).called(1);
      verify(
        () => mockItem2.getFile(
          Formats.jpeg,
          any(),
          onError: any(named: 'onError'),
        ),
      ).called(1);
      verify(
        () => mockItem3.getFile(
          Formats.jpeg,
          any(),
          onError: any(named: 'onError'),
        ),
      ).called(1);
      verify(() => mockFile1.readAll()).called(1);
      verify(() => mockFile2.readAll()).called(1);
      verify(() => mockFile3.readAll()).called(1);
    });

    test('paste handles mixed formats (2 items: PNG + JPEG)', () async {
      final mockItem1 = MockClipboardDataReader();
      final mockItem2 = MockClipboardDataReader();
      final mockFile1 = MockDataReaderFile();
      final mockFile2 = MockDataReaderFile();

      when(() => mockReader.items).thenReturn([mockItem1, mockItem2]);

      // First item is PNG only
      when(() => mockItem1.canProvide(Formats.png)).thenReturn(true);
      when(() => mockItem1.canProvide(Formats.jpeg)).thenReturn(false);

      // Second item is JPEG only
      when(() => mockItem2.canProvide(Formats.jpeg)).thenReturn(true);
      when(() => mockItem2.canProvide(Formats.png)).thenReturn(false);

      when(
        () => mockItem1.getFile(
          Formats.png,
          any(),
          onError: any(named: 'onError'),
        ),
      ).thenAnswer((
        invocation,
      ) {
        final callback =
            invocation.positionalArguments[1] as void Function(DataReaderFile);
        callback(mockFile1);
        return null;
      });

      when(
        () => mockItem2.getFile(
          Formats.jpeg,
          any(),
          onError: any(named: 'onError'),
        ),
      ).thenAnswer((
        invocation,
      ) {
        final callback =
            invocation.positionalArguments[1] as void Function(DataReaderFile);
        callback(mockFile2);
        return null;
      });

      when(
        () => mockFile1.readAll(),
      ).thenAnswer((_) async => Uint8List.fromList([1, 2, 3]));
      when(
        () => mockFile2.readAll(),
      ).thenAnswer((_) async => Uint8List.fromList([4, 5, 6]));

      final controller = container.read(
        imagePasteControllerProvider((
          linkedFromId: 'testLink',
          categoryId: 'testCategory',
        )).notifier,
      );

      await controller.paste();
      await pumpEventQueue();

      verify(
        () => mockItem1.getFile(
          Formats.png,
          any(),
          onError: any(named: 'onError'),
        ),
      ).called(1);
      verify(
        () => mockItem2.getFile(
          Formats.jpeg,
          any(),
          onError: any(named: 'onError'),
        ),
      ).called(1);
      verify(() => mockFile1.readAll()).called(1);
      verify(() => mockFile2.readAll()).called(1);
    });

    test('paste handles empty items list gracefully', () async {
      when(() => mockReader.items).thenReturn([]);

      final controller = container.read(
        imagePasteControllerProvider((
          linkedFromId: 'testLink',
          categoryId: 'testCategory',
        )).notifier,
      );

      // Should complete without errors
      await controller.paste();
      await pumpEventQueue();

      // No getFile calls should occur
      verifyNever(
        () => mockItem.getFile(any(), any(), onError: any(named: 'onError')),
      );
    });

    test('paste skips items with no supported formats', () async {
      final mockItem1 = MockClipboardDataReader();
      final mockItem2 = MockClipboardDataReader();

      when(() => mockReader.items).thenReturn([mockItem1, mockItem2]);

      // Both items have no supported formats
      when(() => mockItem1.canProvide(Formats.png)).thenReturn(false);
      when(() => mockItem1.canProvide(Formats.jpeg)).thenReturn(false);
      when(() => mockItem1.canProvide(Formats.heic)).thenReturn(false);
      when(() => mockItem1.canProvide(Formats.heif)).thenReturn(false);
      when(() => mockItem2.canProvide(Formats.png)).thenReturn(false);
      when(() => mockItem2.canProvide(Formats.jpeg)).thenReturn(false);
      when(() => mockItem2.canProvide(Formats.heic)).thenReturn(false);
      when(() => mockItem2.canProvide(Formats.heif)).thenReturn(false);

      final controller = container.read(
        imagePasteControllerProvider((
          linkedFromId: 'testLink',
          categoryId: 'testCategory',
        )).notifier,
      );

      await controller.paste();
      await pumpEventQueue();

      // No getFile calls should occur
      verifyNever(
        () => mockItem1.getFile(any(), any(), onError: any(named: 'onError')),
      );
      verifyNever(
        () => mockItem2.getFile(any(), any(), onError: any(named: 'onError')),
      );
    });
  });
}
