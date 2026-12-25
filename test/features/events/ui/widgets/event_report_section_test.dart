import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/ui/task_document_editor.dart';
import 'package:lotti/features/events/service/event_report_writer.dart';
import 'package:lotti/features/events/ui/pages/event_report_page.dart';
import 'package:lotti/features/events/ui/widgets/event_report_section.dart';
import 'package:lotti/features/journal/ui/create/entry_creation_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../classes/task_document_fixtures.dart';
import '../../../../helpers/fallbacks.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../event_report_fixtures.dart';

void main() {
  setUpAll(() {
    registerAllFallbackValues();
    registerFallbackValue(eventReportDocument(eventReportVersion()));
  });

  late MockTaskDocumentRepository repository;
  late MockEventReportWriter writer;
  late MockNavService navigation;
  late MockEntryCreationService creation;
  late List<String> routes;
  late String route;

  setUp(() {
    repository = MockTaskDocumentRepository();
    writer = MockEventReportWriter();
    navigation = MockNavService();
    creation = MockEntryCreationService();
    when(
      () => creation.startRecording(
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
      ),
    ).thenAnswer((_) async => 'answer');
    route = '/events/$eventReportEventId';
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
    TaskDocumentEntry? report,
    List<TaskDocumentVersionEntry> versions = const [],
    EventMaterial? material,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        EventReportSection(event: eventReportEvent),
        overrides: eventReportOverrides(
          repository: repository,
          writer: writer,
          navigation: navigation,
          documents: [?report],
          versions: versions,
          material: material,
        ),
      ),
    );
    await settle(tester);
  }

  void answer(EventReportWriteResult result) => when(
    () => writer.write(any()),
  ).thenAnswer((_) async => result);

  group('before there is one', () {
    testWidgets('it asks how the event was, and writes the report from the '
        'answer once that has a transcript', (tester) async {
      answer((documentId: 'new', problem: null, detail: null));
      final said = StateProvider((_) => false);
      await tester.pumpWidget(
        makeTestableWidgetWithScaffold(
          EventReportSection(event: eventReportEvent),
          overrides: [
            entryCreationServiceProvider.overrideWithValue(creation),
            ...eventReportOverrides(
              repository: repository,
              writer: writer,
              navigation: navigation,
              documents: const [],
              versions: const [],
              readMaterial: (ref) => (
                entries: [
                  eventReportMaterial('earlier'),
                  if (ref.watch(said)) eventReportMaterial('answer'),
                ],
                withheld: 0,
                hasReport: false,
              ),
            ),
          ],
        ),
      );
      await settle(tester);
      await tester.tap(find.byKey(EventReportSection.sayKey));
      await settle(tester);
      verify(
        () => creation.startRecording(
          linkedId: eventReportEventId,
          categoryId: eventReportEvent.meta.categoryId,
        ),
      ).called(1);
      verifyNever(() => writer.write(any()));

      ProviderScope.containerOf(
        tester.element(find.byType(EventReportSection)),
      ).read(said.notifier).state = true;
      await settle(tester);

      verify(() => writer.write(eventReportEventId)).called(1);
      expect(routes, [eventReportRoute(eventReportEventId, 'new')]);
    });

    testWidgets('it can be written from what was said last, and opens', (
      tester,
    ) async {
      answer((documentId: 'new', problem: null, detail: null));
      await pump(tester);
      // No heading over a section that has nothing in it yet.
      expect(find.text('Report'), findsNothing);

      await tester.tap(find.byKey(EventReportSection.writeKey));
      await settle(tester);
      expect(routes, [eventReportRoute(eventReportEventId, 'new')]);
    });

    testWidgets('a report that is ready after the user left does not pull '
        'them back', (tester) async {
      when(
        () => writer.write(any()),
      ).thenAnswer((_) async {
        route = '/tasks';
        return (documentId: 'new', problem: null, detail: null);
      });
      await pump(tester);
      await tester.tap(find.byKey(EventReportSection.writeKey));
      await settle(tester);
      expect(routes, isEmpty);
    });

    testWidgets('a report that is still on its way is not offered to be '
        'written', (tester) async {
      await pump(
        tester,
        material: (
          entries: [eventReportMaterial('memo')],
          withheld: 0,
          hasReport: true,
        ),
      );
      expect(find.byKey(EventReportSection.writeKey), findsNothing);
      expect(find.byKey(EventReportSection.writeByHandKey), findsNothing);
    });

    testWidgets('without a model it says so and leaves writing by hand', (
      tester,
    ) async {
      answer((
        documentId: null,
        problem: EventReportWriteProblem.noModel,
        detail: null,
      ));
      await pump(tester);
      await tester.tap(find.byKey(EventReportSection.writeKey));
      await settle(tester);

      expect(find.textContaining('No AI model is set up'), findsOneWidget);
      expect(find.byKey(EventReportSection.writeByHandKey), findsOneWidget);
      expect(routes, isEmpty);
    });

    testWidgets('with nothing said yet only saying or writing it is offered, '
        'and what stays out is said', (tester) async {
      await pump(
        tester,
        material: (entries: const [], withheld: 2, hasReport: false),
      );

      expect(find.byKey(EventReportSection.writeKey), findsNothing);
      expect(find.byKey(EventReportSection.sayKey), findsOneWidget);
      expect(find.byKey(EventReportSection.writeByHandKey), findsOneWidget);
      expect(find.textContaining('2 private entries stay out'), findsOneWidget);
    });
  });

  group('writing it by hand', () {
    final empty = taskDocumentEntry(
      clock: const {'a': 1},
      id: eventReportDocumentId,
      title: eventReportEvent.data.title,
    );
    late TaskDocumentEntry? made;
    late TaskDocumentWriteStatus status;

    setUp(() {
      made = empty;
      status = TaskDocumentWriteStatus.written;
      when(
        () => repository.createReport(
          eventId: any(named: 'eventId'),
          title: any(named: 'title'),
        ),
      ).thenAnswer((_) async => made);
      when(
        () => repository.writeVersion(
          documentId: any(named: 'documentId'),
          markdown: any(named: 'markdown'),
          author: any(named: 'author'),
          baseVersionId: any(named: 'baseVersionId'),
          title: any(named: 'title'),
        ),
      ).thenAnswer((_) async => (status: status, version: null));
      when(
        () => repository.document(any()),
      ).thenAnswer((_) async => eventReportDocument(eventReportVersion()));
    });

    Future<void> open(WidgetTester tester) async {
      await pump(tester);
      await tester.tap(find.byKey(EventReportSection.writeByHandKey));
      await settle(tester);
      expect(find.text('Edit the report'), findsOneWidget);
    }

    Future<void> save(WidgetTester tester) async {
      await tester.enterText(
        find.descendant(
          of: find.byKey(TaskDocumentEditorKeys.textField),
          matching: find.byType(EditableText),
        ),
        'We lined up at ten.',
      );
      await tester.pump();
      await tester.ensureVisible(find.byKey(TaskDocumentEditorKeys.save));
      await tester.pump();
      await tester.tap(find.byKey(TaskDocumentEditorKeys.save));
      await settle(tester);
    }

    testWidgets('stores nothing before there is a text', (tester) async {
      await open(tester);
      await tester.ensureVisible(find.byKey(TaskDocumentEditorKeys.save));
      await tester.pump();
      await tester.tap(find.byKey(TaskDocumentEditorKeys.save));
      await settle(tester);
      expect(find.byType(TaskDocumentEditor), findsOneWidget);
      await tester.binding.handlePopRoute();
      await settle(tester);

      verifyNever(
        () => repository.createReport(
          eventId: any(named: 'eventId'),
          title: any(named: 'title'),
        ),
      );
      expect(routes, isEmpty);
    });

    testWidgets('one with a text is stored under the name of its event, and '
        'opens', (tester) async {
      await open(tester);
      await save(tester);

      verify(
        () => repository.createReport(
          eventId: eventReportEventId,
          title: eventReportEvent.data.title,
        ),
      ).called(1);
      verify(
        () => repository.writeVersion(
          documentId: eventReportDocumentId,
          markdown: 'We lined up at ten.',
          author: TaskDocumentAuthor.user,
          baseVersionId: null,
        ),
      ).called(1);
      expect(routes, [
        eventReportRoute(eventReportEventId, eventReportDocumentId),
      ]);
    });

    testWidgets('one that is stored after the user went elsewhere does not '
        'pull them back', (tester) async {
      when(() => repository.document(any())).thenAnswer((_) async {
        route = '/tasks';
        return eventReportDocument(eventReportVersion());
      });
      await open(tester);
      await save(tester);

      expect(routes, isEmpty);
    });

    testWidgets('one that cannot be made says so and keeps the text', (
      tester,
    ) async {
      made = null;
      await open(tester);
      await save(tester);

      expect(find.text("That didn't save — please try again."), findsOneWidget);
      expect(find.text('We lined up at ten.'), findsOneWidget);
      expect(routes, isEmpty);
    });
  });

  group('with a report', () {
    testWidgets('a draft says what is still to check, and no other is '
        'offered', (tester) async {
      await pump(
        tester,
        report: eventReportDocument(eventReportVersion()),
        versions: [eventReportVersion()],
      );

      expect(find.text('Report'), findsOneWidget);
      expect(find.text('Draft · 1 sentence to check'), findsOneWidget);
      expect(find.textContaining('We lined up on the ice pad'), findsOneWidget);
      // The page already says the event's name.
      expect(find.text(eventReportEvent.data.title), findsNothing);
      expect(find.byKey(EventReportSection.writeKey), findsNothing);
      expect(find.byKey(EventReportSection.writeByHandKey), findsNothing);

      await tester.tap(find.text('Draft · 1 sentence to check'));
      expect(routes, [
        eventReportRoute(eventReportEventId, eventReportDocumentId),
      ]);
    });

    testWidgets('a closed one says since when, its own title, and what is not '
        'in it', (tester) async {
      await pump(
        tester,
        report: eventReportDocument(
          eventReportVersion(),
          closedNumber: 1,
          title: 'The countdown',
        ),
        versions: [eventReportVersion()],
        material: (
          entries: [
            eventReportMaterial(eventReportMemo.meta.id),
            eventReportMaterial('later'),
          ],
          withheld: 0,
          hasReport: true,
        ),
      );

      expect(find.text('Closed on Mar 16, 2026'), findsOneWidget);
      expect(find.text('The countdown'), findsOneWidget);
      expect(find.text("1 entry isn't in here yet."), findsOneWidget);
      expect(find.byKey(EventReportSection.writeKey), findsNothing);
    });

    testWidgets('one that was changed since it was closed says so', (
      tester,
    ) async {
      final changed = eventReportVersion(number: 2);
      await pump(
        tester,
        report: eventReportDocument(changed, closedNumber: 1),
        versions: [changed],
      );

      expect(
        find.text(
          'Closed on Mar 16, 2026, changed since · 1 sentence to check',
        ),
        findsOneWidget,
      );
    });
  });
}
