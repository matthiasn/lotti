import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/documents/ui/task_document_editor.dart';
import 'package:lotti/features/events/service/chapter_writer.dart';
import 'package:lotti/features/events/ui/pages/chapter_page.dart';
import 'package:lotti/features/events/ui/widgets/event_chapters_section.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../classes/task_document_fixtures.dart';
import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../chapter_fixtures.dart';

void main() {
  setUpAll(() {
    registerAllFallbackValues();
    registerFallbackValue(chapterDocument(chapterVersion()));
  });

  late MockTaskDocumentRepository repository;
  late MockChapterWriter writer;
  late MockNavService navigation;
  late List<String> routes;
  late String route;

  setUp(() {
    repository = MockTaskDocumentRepository();
    writer = MockChapterWriter();
    navigation = MockNavService();
    route = '/events/$chapterEventId';
    when(() => navigation.currentPath).thenAnswer((_) => route);
    routes = [];
    beamToNamedOverride = routes.add;
    addTearDown(() => beamToNamedOverride = null);
  });

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> pump(
    WidgetTester tester, {
    List<TaskDocumentEntry> chapters = const [],
    List<TaskDocumentVersionEntry> versions = const [],
    EventMaterial? material,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        EventChaptersSection(event: chapterEvent),
        overrides: chapterOverrides(
          repository: repository,
          writer: writer,
          navigation: navigation,
          documents: chapters,
          versions: versions,
          material: material,
        ),
      ),
    );
    await settle(tester);
  }

  void answer(ChapterWriteResult result) => when(
    () => writer.write(any(), earlier: any(named: 'earlier')),
  ).thenAnswer((_) async => result);

  group('before the first chapter', () {
    testWidgets('it can be written from the recordings, and opens', (
      tester,
    ) async {
      answer((documentId: 'new', problem: null, detail: null));
      await pump(tester);
      // No heading over a section that has nothing in it yet.
      expect(find.text('Chapters'), findsNothing);

      await tester.tap(find.byKey(EventChaptersSection.writeKey));
      await settle(tester);
      expect(routes, [chapterRoute(chapterEventId, 'new')]);
    });

    testWidgets('a chapter that is ready after the user left does not pull '
        'them back', (tester) async {
      when(
        () => writer.write(any(), earlier: any(named: 'earlier')),
      ).thenAnswer((_) async {
        route = '/tasks';
        return (documentId: 'new', problem: null, detail: null);
      });
      await pump(tester);
      await tester.tap(find.byKey(EventChaptersSection.writeKey));
      await settle(tester);
      expect(routes, isEmpty);
    });

    testWidgets('without a model it says so and leaves writing by hand', (
      tester,
    ) async {
      answer((
        documentId: null,
        problem: ChapterWriteProblem.noModel,
        detail: null,
      ));
      await pump(tester);
      await tester.tap(find.byKey(EventChaptersSection.writeKey));
      await settle(tester);

      expect(find.textContaining('No AI model is set up'), findsOneWidget);
      expect(find.byKey(EventChaptersSection.writeByHandKey), findsOneWidget);
      expect(routes, isEmpty);
    });

    testWidgets('with nothing recorded only the hand is offered, and what '
        'stays out is said', (tester) async {
      await pump(tester, material: (entries: const [], withheld: 2));

      expect(find.byKey(EventChaptersSection.writeKey), findsNothing);
      expect(find.byKey(EventChaptersSection.writeByHandKey), findsOneWidget);
      expect(find.textContaining('2 private entries stay out'), findsOneWidget);
    });
  });

  group('writing it by hand', () {
    final empty = taskDocumentEntry(
      clock: const {'a': 1},
      id: chapterDocumentId,
      title: chapterEvent.data.title,
    );

    Future<void> openAndLeave(WidgetTester tester) async {
      when(
        () => repository.create(
          taskId: any(named: 'taskId'),
          title: any(named: 'title'),
        ),
      ).thenAnswer((_) async => empty);
      when(() => repository.delete(any())).thenAnswer((_) async => true);
      when(
        () => repository.currentVersion(any()),
      ).thenAnswer((_) async => null);
      await pump(tester);
      await tester.tap(find.byKey(EventChaptersSection.writeByHandKey));
      await settle(tester);
      expect(find.text('Edit chapter'), findsOneWidget);
      expect(find.byType(TaskDocumentEditor), findsOneWidget);
      await tester.binding.handlePopRoute();
      await settle(tester);
    }

    testWidgets('one that cannot be made says so', (tester) async {
      when(
        () => repository.create(
          taskId: any(named: 'taskId'),
          title: any(named: 'title'),
        ),
      ).thenAnswer((_) async => null);
      await pump(tester);
      await tester.tap(find.byKey(EventChaptersSection.writeByHandKey));
      await settle(tester);

      expect(find.text("That didn't save — please try again."), findsOneWidget);
      expect(find.byType(TaskDocumentEditor), findsNothing);
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('one left empty is taken away again', (tester) async {
      when(() => repository.document(any())).thenAnswer((_) async => empty);
      await openAndLeave(tester);

      verify(() => repository.delete(chapterDocumentId)).called(1);
      expect(routes, isEmpty);
    });

    testWidgets('one with a text opens', (tester) async {
      when(
        () => repository.document(any()),
      ).thenAnswer((_) async => chapterDocument(chapterVersion()));
      await openAndLeave(tester);

      verifyNever(() => repository.delete(any()));
      expect(routes, [chapterRoute(chapterEventId, chapterDocumentId)]);
    });
  });

  group('with chapters', () {
    testWidgets('a draft says what is still to check, and no other is '
        'offered', (tester) async {
      await pump(
        tester,
        chapters: [chapterDocument(chapterVersion())],
        versions: [chapterVersion()],
        material: (entries: [chapterMaterial('later')], withheld: 0),
      );

      expect(find.text('Draft · 1 sentence to check'), findsOneWidget);
      expect(find.textContaining('We lined up on the ice pad'), findsOneWidget);
      // The page already says the event's name.
      expect(find.text(chapterEvent.data.title), findsNothing);
      expect(find.byKey(EventChaptersSection.writeKey), findsNothing);
      expect(find.byKey(EventChaptersSection.newKey), findsNothing);

      await tester.tap(find.text('Draft · 1 sentence to check'));
      expect(routes, [chapterRoute(chapterEventId, chapterDocumentId)]);
    });

    testWidgets('a sealed one names its date and its own title, and can be '
        'followed by hand', (tester) async {
      await pump(
        tester,
        chapters: [
          chapterDocument(
            chapterVersion(),
            sealedNumber: 1,
            title: 'The countdown',
          ),
        ],
        versions: [chapterVersion()],
      );

      expect(find.text('Sealed on Mar 16, 2026'), findsOneWidget);
      expect(find.text('The countdown'), findsOneWidget);
      expect(find.byKey(EventChaptersSection.newKey), findsOneWidget);
      // Everything recorded is told, so there is nothing to offer.
      expect(find.byKey(EventChaptersSection.writeKey), findsNothing);
    });

    testWidgets('something recorded since offers the next one', (tester) async {
      await pump(
        tester,
        chapters: [chapterDocument(chapterVersion(), sealedNumber: 1)],
        versions: [chapterVersion()],
        material: (
          entries: [
            chapterMaterial(chapterMemo.meta.id),
            chapterMaterial('later'),
          ],
          withheld: 0,
        ),
      );

      expect(find.text('1 new entry since your last chapter.'), findsOneWidget);
      expect(find.byKey(EventChaptersSection.writeKey), findsOneWidget);
    });
  });
}
