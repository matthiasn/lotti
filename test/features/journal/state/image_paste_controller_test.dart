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

import '../../../helpers/fake_image_compress_platform.dart';
import '../../../helpers/path_provider.dart';
import '../../../helpers/target_platform.dart';
import '../../../mocks/mocks.dart';

final _png = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A]);
final _jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0, 0]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  Uint8List? clipboardBytes;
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
    clipboardBytes = null;
    mockImageAnalysisTrigger = MockAutomaticImageAnalysisTrigger();

    when(
      () => mockImageAnalysisTrigger.triggerAutomaticImageAnalysis(
        imageEntryId: any(named: 'imageEntryId'),
        linkedTaskId: any(named: 'linkedTaskId'),
      ),
    ).thenAnswer((_) async {});

    container = ProviderContainer(
      overrides: [
        clipboardImageReaderProvider.overrideWithValue(
          () async => clipboardBytes,
        ),
        automaticImageAnalysisTriggerProvider.overrideWithValue(
          mockImageAnalysisTrigger,
        ),
      ],
    );
    addTearDown(container.dispose);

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

  ImagePasteController controller() => container.read(
    imagePasteControllerProvider((
      linkedFromId: 'testLink',
      categoryId: 'testCategory',
    )).notifier,
  );

  /// The image entry the paste wrote, linked to `testLink`.
  JournalImage writtenImage() =>
      verify(
            () => mockPersistenceLogic.createDbEntity(
              captureAny(that: isA<JournalImage>()),
              linkedId: 'testLink',
              shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
              enqueueSync: any(named: 'enqueueSync'),
            ),
          ).captured.single
          as JournalImage;

  group('ImagePasteController', () {
    test('build is false while the clipboard holds no image', () async {
      final result = await container.read(
        imagePasteControllerProvider((
          linkedFromId: null,
          categoryId: null,
        )).future,
      );

      expect(result, isFalse);
    });

    test('build is true when the clipboard holds an image', () async {
      clipboardBytes = _png;

      final result = await container.read(
        imagePasteControllerProvider((
          linkedFromId: null,
          categoryId: null,
        )).future,
      );

      expect(result, isTrue);
    });

    test('paste stores a PNG as png, linked and analysed', () async {
      clipboardBytes = _png;

      await controller().paste();
      await pumpEventQueue();

      expect(writtenImage().data.imageFile, endsWith('.png'));
      verify(
        () => mockImageAnalysisTrigger.triggerAutomaticImageAnalysis(
          imageEntryId: any(named: 'imageEntryId'),
          linkedTaskId: 'testLink',
        ),
      ).called(1);
    });

    test('paste stores a JPEG as jpg', () async {
      clipboardBytes = _jpeg;

      await controller().paste();
      await pumpEventQueue();

      expect(writtenImage().data.imageFile, endsWith('.jpg'));
    });

    test('paste stores a HEIC image as JPEG where the platform converts '
        'it', () async {
      await withTargetPlatform(TargetPlatform.macOS, () async {
        clipboardBytes = Uint8List.fromList([
          0, 0, 0, 24, ...'ftypheic'.codeUnits, 0, 0, 0, 0, //
        ]);

        await withFakeImageCompressPlatform(controller().paste);
        await pumpEventQueue();

        expect(writtenImage().data.imageFile, endsWith('.jpg'));
      });
    });

    // A host whose pictures are analysed on another subject's terms — a
    // check-in, on its person's — hands its own trigger to the paste.
    test('paste hands the image to the given trigger instead of the '
        'automatic one', () async {
      clipboardBytes = _png;
      final hostTrigger = MockAutomaticImageAnalysisTrigger();
      when(
        () => hostTrigger.triggerAutomaticImageAnalysis(
          imageEntryId: any(named: 'imageEntryId'),
          linkedTaskId: any(named: 'linkedTaskId'),
        ),
      ).thenAnswer((_) async {});

      await controller().paste(analysisTrigger: hostTrigger);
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

    test('paste writes nothing when the clipboard holds no image', () async {
      clipboardBytes = Uint8List.fromList([1, 2, 3]);

      await controller().paste();
      await pumpEventQueue();

      verifyNever(
        () => mockPersistenceLogic.createDbEntity(
          any(),
          linkedId: any(named: 'linkedId'),
          shouldAddGeolocation: any(named: 'shouldAddGeolocation'),
          enqueueSync: any(named: 'enqueueSync'),
        ),
      );
    });

    test('paste surfaces errors from the clipboard read', () async {
      final failing = ProviderContainer(
        overrides: [
          clipboardImageReaderProvider.overrideWithValue(
            () => Future.error(StateError('clipboard read failed')),
          ),
        ],
      );
      addTearDown(failing.dispose);

      await expectLater(
        failing
            .read(
              imagePasteControllerProvider((
                linkedFromId: 'testLink',
                categoryId: null,
              )).notifier,
            )
            .paste(),
        throwsA(isA<StateError>()),
      );
    });
  });
}
