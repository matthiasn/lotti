import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glados/glados.dart' as glados;
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/features/journal/ui/widgets/list_cards/card_wrapper_widget.dart';
import 'package:lotti/features/journal/ui/widgets/list_cards/journal_card.dart';
import 'package:lotti/features/journal/ui/widgets/list_cards/journal_image_card.dart';
import 'package:lotti/features/journal/ui/widgets/video_thumbnail.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/services/time_service.dart';
import 'package:lotti/widgets/cards/modern_base_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as p;

import '../../../../../helpers/fake_video.dart';
import '../../../../../mocks/mocks.dart';
import '../../../../../test_helper.dart';
import '../../../../../widget_test_utils.dart';

void main() {
  late JournalEntry testJournalEntry;
  late Task testTask;
  late JournalEvent testEvent;
  late JournalImage testImage;
  late MockEntitiesCacheService mockEntitiesCacheService;
  late RecordingMockNavService mockNavService;
  late MockTimeService mockTimeService;
  late Directory mockDirectory;

  setUp(() {
    mockEntitiesCacheService = MockEntitiesCacheService();
    mockNavService = RecordingMockNavService();
    mockTimeService = MockTimeService();
    // Create and register mock directory for image tests
    final tempDir = Directory.systemTemp.createTempSync('card_wrapper_test');
    mockDirectory = tempDir;

    // Register mock services
    getIt
      ..registerSingleton<EntitiesCacheService>(mockEntitiesCacheService)
      ..registerSingleton<TimeService>(mockTimeService)
      ..registerSingleton<NavService>(mockNavService)
      ..registerSingleton<Directory>(mockDirectory);

    when(() => mockTimeService.linkedFrom).thenReturn(null);
    when(mockTimeService.getStream).thenAnswer((_) => Stream.value(null));
    when(
      () => mockEntitiesCacheService.getCategoryById(any()),
    ).thenReturn(null);
    when(
      () => mockEntitiesCacheService.getCategoryById('test-category-id'),
    ).thenReturn(
      CategoryDefinition(
        id: 'test-category-id',
        createdAt: DateTime(2024, 1, 15, 12),
        updatedAt: DateTime(2024, 1, 15, 12),
        name: 'Test Category',
        vectorClock: null,
        private: false,
        active: true,
        color: '#FF0000',
      ),
    );

    // Create test data with fixed dates (never use DateTime.now() in tests)
    final now = DateTime(2024, 1, 15, 12);
    const categoryId = 'test-category-id';
    const entryId = 'test-entry-id';
    const taskId = 'test-task-id';
    const eventId = 'test-event-id';
    const imageId = 'test-image-id';

    // Create a journal entry for testing
    final metadata = Metadata(
      id: entryId,
      createdAt: now,
      updatedAt: now,
      dateFrom: now,
      dateTo: now.add(const Duration(hours: 1)),
      categoryId: categoryId,
      starred: true,
    );

    const entryText = EntryText(
      plainText: 'Test Journal Entry',
      markdown: 'Test Journal Entry',
    );

    testJournalEntry = JournalEntry(
      meta: metadata,
      entryText: entryText,
    );

    // Create a task for testing
    final taskMetadata = Metadata(
      id: taskId,
      createdAt: now,
      updatedAt: now,
      dateFrom: now,
      dateTo: now.add(const Duration(hours: 1)),
      categoryId: categoryId,
    );

    final taskStatus = TaskStatus.open(
      id: 'status-id',
      createdAt: now,
      utcOffset: now.timeZoneOffset.inMinutes,
    );

    final taskData = TaskData(
      status: taskStatus,
      dateFrom: now,
      dateTo: now.add(const Duration(hours: 1)),
      statusHistory: [],
      title: 'Test Task Title',
    );

    testTask = Task(
      meta: taskMetadata,
      data: taskData,
      entryText: entryText,
    );

    // Create an event for testing
    final eventMetadata = Metadata(
      id: eventId,
      createdAt: now,
      updatedAt: now,
      dateFrom: now,
      dateTo: now.add(const Duration(hours: 1)),
      categoryId: categoryId,
    );

    const eventData = EventData(
      title: 'Test Event Title',
      status: EventStatus.tentative,
      stars: 3.5,
    );

    testEvent = JournalEvent(
      meta: eventMetadata,
      data: eventData,
      entryText: entryText,
    );

    // Create a journal image for testing
    final imageMetadata = Metadata(
      id: imageId,
      createdAt: now,
      updatedAt: now,
      dateFrom: now,
      dateTo: now.add(const Duration(hours: 1)),
      categoryId: categoryId,
    );

    final imageData = ImageData(
      capturedAt: now,
      imageId: 'image-uuid',
      imageFile: 'test-image.jpg',
      imageDirectory: '/images/2023-01-01/',
    );

    testImage = JournalImage(
      meta: imageMetadata,
      data: imageData,
      entryText: entryText,
    );

    // Create directory structure for image
    Directory(
      p.join(mockDirectory.path, 'images', '2023-01-01'),
    ).createSync(recursive: true);

    // Create mock image file
    final filePath = p.join(
      mockDirectory.path,
      'images',
      '2023-01-01',
      'test-image.jpg',
    );
    File(filePath).createSync();

    // Ensure ThemingController dependencies are registered
    ensureThemingServicesRegistered();
  });

  tearDown(() async {
    // Reset all registered services
    await getIt.reset();

    // Clean up temporary filesystem
    try {
      mockDirectory.deleteSync(recursive: true);
    } catch (_) {}
  });

  group('CardWrapperWidget', () {
    testWidgets('renders ModernJournalImageCard for JournalImage entity', (
      WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(
        RiverpodWidgetTestBench(
          child: CardWrapperWidget(item: testImage),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Assert
      expect(find.byType(ModernJournalImageCard), findsOneWidget);
      expect(find.byType(ModernJournalCard), findsNothing);
    });

    testWidgets('a video gets the same card, titled as a video', (
      tester,
    ) async {
      await tester.pumpWidget(
        RiverpodWidgetTestBench(
          child: CardWrapperWidget(item: testVideo('fjord')),
        ),
      );
      // Lets the file watcher's bounded poll run out: the file is not here.
      await tester.pump(const Duration(seconds: 3));

      expect(find.byType(ModernJournalImageCard), findsOneWidget);
      expect(find.byType(VideoThumbnail), findsOneWidget);
      expect(find.text('Video'), findsOneWidget);
      expect(find.text('00:08'), findsOneWidget);
    });

    testWidgets('renders a Task through the shared ModernJournalCard '
        'anatomy (title, date, priority/status chips)', (
      WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(
        RiverpodWidgetTestBench(
          child: CardWrapperWidget(item: testTask),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Assert — tasks share the feed's card anatomy instead of a bespoke
      // task card, so the mixed list keeps one scanning rhythm.
      expect(find.byType(ModernJournalCard), findsOneWidget);
      expect(find.byType(ModernJournalImageCard), findsNothing);
      expect(find.text(testTask.data.title), findsOneWidget);
    });

    testWidgets('renders ModernJournalCard for JournalEntry entity', (
      WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(
        RiverpodWidgetTestBench(
          child: CardWrapperWidget(item: testJournalEntry),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Assert
      expect(find.byType(ModernJournalCard), findsOneWidget);
      expect(find.byType(ModernJournalImageCard), findsNothing);
    });

    testWidgets('renders ModernJournalCard for JournalEvent entity', (
      WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(
        RiverpodWidgetTestBench(
          child: CardWrapperWidget(item: testEvent),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Assert
      expect(find.byType(ModernJournalCard), findsOneWidget);
      expect(find.byType(ModernJournalImageCard), findsNothing);
    });

    testWidgets('shows distance badge when vectorDistance is provided', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        RiverpodWidgetTestBench(
          child: CardWrapperWidget(
            item: testTask,
            vectorDistance: 0.42,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      // Badge is present and shows the formatted distance
      expect(find.byKey(const Key('distanceBadge')), findsOneWidget);
      expect(find.text('0.42'), findsOneWidget);
      // Badge is wrapped in IgnorePointer so taps pass through to the card
      final ignorePointers = tester
          .widgetList<IgnorePointer>(
            find.ancestor(
              of: find.byKey(const Key('distanceBadge')),
              matching: find.byType(IgnorePointer),
            ),
          )
          .where((ip) => ip.ignoring)
          .toList();
      expect(ignorePointers, hasLength(1));
      // The card is still rendered
      expect(find.byType(ModernJournalCard), findsOneWidget);
    });

    testWidgets('does not show distance badge when vectorDistance is null', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        RiverpodWidgetTestBench(
          child: CardWrapperWidget(item: testTask),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      // Badge widget should not be in the tree
      expect(find.byKey(const Key('distanceBadge')), findsNothing);
      // Card still renders
      expect(find.byType(ModernJournalCard), findsOneWidget);
    });

    // One badge test per color band, including the band boundaries.
    for (final (distance, expectedColor, label) in [
      (0.15, Colors.green, 'green for strong matches (d < 0.3)'),
      (0.3, Colors.orange.shade700, 'orange at the 0.3 boundary'),
      (0.45, Colors.orange.shade700, 'orange for 0.3 <= d < 0.6'),
      (0.6, Colors.deepOrange, 'deepOrange at the 0.6 boundary'),
      (0.7, Colors.deepOrange, 'deepOrange for 0.6 <= d < 0.8'),
      (0.8, Colors.red, 'red at the 0.8 boundary'),
      (0.95, Colors.red, 'red for weak matches (d >= 0.8)'),
    ]) {
      testWidgets('distance badge uses $label', (tester) async {
        await tester.pumpWidget(
          RiverpodWidgetTestBench(
            child: CardWrapperWidget(
              item: testTask,
              vectorDistance: distance,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        final badgeFinder = find.byKey(const Key('distanceBadge'));
        expect(badgeFinder, findsOneWidget);
        expect(find.text(distance.toStringAsFixed(2)), findsOneWidget);
        // The colored Container is the badge's single decorated descendant.
        // Asserting exactly one guards the finder against silently picking the
        // wrong Container if _DistanceBadge ever gains a wrapper layer; the
        // colour→band mapping itself is exhaustively pinned by the
        // colorForVectorDistance property test below.
        final containerFinder = find.descendant(
          of: badgeFinder,
          matching: find.byType(Container),
        );
        expect(containerFinder, findsOneWidget, reason: 'd=$distance');
        final container = tester.widget<Container>(containerFinder);
        final decoration = container.decoration! as BoxDecoration;
        expect(decoration.color, expectedColor, reason: 'd=$distance');
      });
    }
  });

  group('CardWrapperWidget desktop selection', () {
    const desktopMediaQuery = MediaQueryData(size: Size(1280, 800));
    late ValueNotifier<String?> selectedEntryId;

    setUp(() {
      selectedEntryId = ValueNotifier<String?>(null);
      when(
        () => mockNavService.desktopSelectedEntryId,
      ).thenReturn(selectedEntryId);
    });

    tearDown(() => selectedEntryId.dispose());

    bool selectedIn(WidgetTester tester, Type cardType) => tester
        .widget<ModernBaseCard>(
          find.descendant(
            of: find.byType(cardType),
            matching: find.byType(ModernBaseCard),
          ),
        )
        .selected;

    testWidgets('selection moves between text and image rows and clears', (
      tester,
    ) async {
      selectedEntryId.value = testJournalEntry.meta.id;
      await tester.pumpWidget(
        RiverpodWidgetTestBench(
          mediaQueryData: desktopMediaQuery,
          child: Column(
            children: [
              CardWrapperWidget(item: testJournalEntry),
              CardWrapperWidget(item: testImage),
            ],
          ),
        ),
      );
      await tester.pump();

      void expectSelection({required bool text, required bool image}) {
        expect(selectedIn(tester, ModernJournalCard), text);
        expect(selectedIn(tester, ModernJournalImageCard), image);
      }

      expectSelection(text: true, image: false);
      selectedEntryId.value = testImage.meta.id;
      await tester.pump();
      expectSelection(text: false, image: true);
      selectedEntryId.value = null;
      await tester.pump();
      expectSelection(text: false, image: false);
    });

    testWidgets('below the desktop breakpoint no row tracks selection', (
      tester,
    ) async {
      selectedEntryId.value = testJournalEntry.meta.id;
      await tester.pumpWidget(
        RiverpodWidgetTestBench(
          // Default bench media query is phone-sized.
          child: CardWrapperWidget(item: testJournalEntry),
        ),
      );
      await tester.pump();

      expect(selectedIn(tester, ModernJournalCard), isFalse);
    });

    for (final isTask in [true, false]) {
      testWidgets(
        '${isTask ? 'tasks' : 'events'} open in their own tab and stay unselected',
        (tester) async {
          final item = isTask ? testTask : testEvent;
          selectedEntryId.value = item.meta.id;
          await tester.pumpWidget(
            RiverpodWidgetTestBench(
              mediaQueryData: desktopMediaQuery,
              child: CardWrapperWidget(item: item),
            ),
          );
          await tester.pump();

          expect(selectedIn(tester, ModernJournalCard), isFalse);
          expect(find.byType(ValueListenableBuilder<String?>), findsNothing);
        },
      );
    }
  });

  group('colorForVectorDistance — properties', () {
    glados.Glados<int>(
      glados.any.intInRange(0, 1201),
      glados.ExploreConfig(numRuns: 120),
    ).test(
      'every distance maps to exactly the threshold-banded color',
      (permille) {
        final d = permille / 1000;
        final color = colorForVectorDistance(d);

        // Oracle: the four-band threshold spec.
        final expected = d < 0.3
            ? Colors.green
            : d < 0.6
            ? Colors.orange.shade700
            : d < 0.8
            ? Colors.deepOrange
            : Colors.red;
        expect(color, expected, reason: 'd=$d');

        // Membership: never anything outside the four badge colors.
        expect(
          [Colors.green, Colors.orange.shade700, Colors.deepOrange, Colors.red],
          contains(color),
        );
      },
      tags: 'glados',
    );
  });
}
