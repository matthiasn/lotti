import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/state/document_review_providers.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_editor.dart';
import 'package:lotti/features/documents/ui/task_document_history.dart';
import 'package:lotti/features/documents/ui/task_document_page.dart';
import 'package:lotti/features/documents/ui/widgets/document_review_view.dart';
import 'package:lotti/features/events/service/event_report_writer.dart';
import 'package:lotti/features/events/state/event_report.dart';
import 'package:lotti/features/events/ui/pages/event_report_page.dart';
import 'package:lotti/features/events/ui/widgets/event_report_closing_sheet.dart';
import 'package:lotti/features/events/ui/widgets/event_report_prose.dart';
import 'package:lotti/features/events/ui/widgets/event_report_sentence_sheet.dart';
import 'package:lotti/features/journal/ui/create/entry_creation_service.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../classes/task_document_fixtures.dart';
import '../../../../helpers/fake_entry_controller.dart';
import '../../../../helpers/fallbacks.dart';
import '../../../../helpers/stub_audio_recorder_controller.dart';
import '../../../../mocks/mocks.dart';
import '../../../../widget_test_utils.dart';
import '../../event_report_fixtures.dart';

void main() {
  setUpAll(() {
    registerAllFallbackValues();
    registerFallbackValue((EventData data) => null as EventData?);
    registerFallbackValue(eventReportDocument(eventReportVersion()));
  });

  late MockTaskDocumentRepository repository;
  late MockEventReportWriter writer;
  late MockEntryCreationService creation;
  late MockJournalRepository journal;

  /// The event as stored, which a sync can change under the page.
  late EventData stored;
  late List<EventData?> completions;
  late List<String> routes;

  setUp(() async {
    await setUpTestGetIt(
      additionalSetup: () => getIt
        ..registerSingleton<PersistenceLogic>(MockPersistenceLogic())
        ..registerSingleton<EditorStateService>(MockEditorStateService()),
    );
    repository = MockTaskDocumentRepository();
    writer = MockEventReportWriter();
    creation = MockEntryCreationService();
    journal = MockJournalRepository();
    stored = eventReportEvent.data.copyWith(status: EventStatus.planned);
    completions = [];
    routes = [];
    beamToNamedOverride = routes.add;
    when(
      () => writer.addTo(any(), any(), only: any(named: 'only')),
    ).thenAnswer((_) async => (documentId: null, problem: null, detail: null));
    when(
      () => repository.writeVersion(
        documentId: any(named: 'documentId'),
        markdown: any(named: 'markdown'),
        author: any(named: 'author'),
        baseVersionId: any(named: 'baseVersionId'),
        passages: any(named: 'passages'),
      ),
    ).thenAnswer(
      (_) async => (status: TaskDocumentWriteStatus.written, version: null),
    );
    when(
      () => repository.close(
        documentId: any(named: 'documentId'),
        versionId: any(named: 'versionId'),
      ),
    ).thenAnswer((_) async => TaskDocumentWriteStatus.written);
    when(() => repository.delete(any())).thenAnswer((_) async => true);
    when(() => journal.changeEventData(eventReportEventId, any())).thenAnswer((
      call,
    ) async {
      final change =
          call.positionalArguments[1] as EventData? Function(EventData);
      completions.add(change(stored));
      return true;
    });
  });

  tearDown(() async {
    beamToNamedOverride = null;
    await tearDownTestGetIt();
  });

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<ProviderContainer> pump(
    WidgetTester tester, {
    required List<TaskDocumentVersionEntry> versions,
    int? closedNumber,
    List<TaskDocumentEntry>? documents,
    EventMaterial? material,
    DateTime? now,
    JournalEvent? event,
    Size size = const Size(500, 1200),
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await withClock(
      Clock.fixed(now ?? taskDocFixtureEpoch.add(const Duration(hours: 2))),
      () => tester.pumpWidget(
        ProviderScope(
          overrides: [
            entryCreationServiceProvider.overrideWithValue(creation),
            journalRepositoryProvider.overrideWithValue(journal),
            ...eventReportOverrides(
              repository: repository,
              writer: writer,
              documents:
                  documents ??
                  [
                    eventReportDocument(
                      versions.first,
                      closedNumber: closedNumber,
                    ),
                  ],
              versions: versions,
              material: material,
              event: () => FakeEntryController(event ?? eventReportEvent),
            ),
          ],
          child: makeTestableWidget2(
            EventReportPage(
              eventId: eventReportEventId,
              documentId: eventReportDocumentId,
            ),
            mediaQueryData: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(textScale),
            ),
          ),
        ),
      ),
    );
    await settle(tester);
    return ProviderScope.containerOf(
      tester.element(find.byType(EventReportPage)),
    );
  }

  Future<void> tapSentence(WidgetTester tester, int index) async {
    await tester.tapOnText(
      find.textRange.ofSubstring(
        eventReportPassages[index].text.split(' ').take(4).join(' '),
      ),
    );
    await settle(tester);
  }

  void endTake(ProviderContainer container, String id) => (container.read(
    audioRecorderControllerProvider.notifier,
  ) as StubAudioRecorderController).endTake(id);

  /// What the last write stored: its text and what is known of its sentences.
  (String, List<DocumentPassage>) written() {
    final captured = verify(
      () => repository.writeVersion(
        documentId: eventReportDocumentId,
        markdown: captureAny(named: 'markdown'),
        author: TaskDocumentAuthor.user,
        baseVersionId: 'report-version-1',
        passages: captureAny(named: 'passages'),
      ),
    ).captured;
    return (captured[0] as String, captured[1] as List<DocumentPassage>);
  }

  group('a draft', () {
    testWidgets('tints the one sentence nothing recorded says, and asks to '
        'look at it', (tester) async {
      await pump(tester, versions: [eventReportVersion()]);

      expect(find.text('Report · Draft'), findsOneWidget);
      expect(find.textContaining('Say what should change'), findsOneWidget);
      expect(
        find.textContaining("1 sentence doesn't come from anything"),
        findsOneWidget,
      );
      final tokens = tester.element(find.byType(EventReportPage)).designTokens;
      final tinted = <String>[];
      for (final text in tester.widgetList<RichText>(find.byType(RichText))) {
        text.text.visitChildren((span) {
          if (span is TextSpan &&
              span.style?.backgroundColor == tokens.colors.aiCard.accentSoft) {
            tinted.add(span.text!);
          }
          return true;
        });
      }
      expect(tinted, [eventReportPassages[1].text]);
    });

    testWidgets('a sentence opens the recording it rests on, over the '
        'report', (tester) async {
      await pump(tester, versions: [eventReportVersion()]);
      await tapSentence(tester, 0);

      expect(find.text('Where this comes from'), findsOneWidget);
      expect(find.text('The event itself'), findsOneWidget);
      // It has a source, so there is nothing to keep.
      expect(find.text('Keep it'), findsNothing);

      await tester.tap(
        find.byKey(ValueKey('report-source-${eventReportMemo.meta.id}')),
      );
      await settle(tester);
      expect(routes, [
        '${eventReportRoute(eventReportEventId, eventReportDocumentId)}/entries/${eventReportMemo.meta.id}',
      ]);
    });

    testWidgets('the line that counts them leads to the first one without a '
        'source, which is read out as such', (tester) async {
      await pump(tester, versions: [eventReportVersion()]);
      expect(
        find.semantics.byLabel(
          RegExp(
            '${RegExp.escape(eventReportPassages[1].text)} '
            r'\(Nothing you recorded says this\.\)',
          ),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(EventReportPage.unsourcedKey));
      await settle(tester);

      expect(find.byType(EventReportSentence), findsOneWidget);
      expect(find.text('Nothing you recorded says this.'), findsOneWidget);
    });

    testWidgets('keeping a sentence stores that the user stands for it', (
      tester,
    ) async {
      await pump(tester, versions: [eventReportVersion()]);
      await tapSentence(tester, 1);
      expect(find.text('Nothing you recorded says this.'), findsOneWidget);
      await tester.tap(find.text('Keep it'));
      await settle(tester);

      final (text, passages) = written();
      expect(text, eventReportText(eventReportPassages));
      expect(passages, [
        eventReportPassages[0],
        eventReportPassages[1].copyWith(confirmed: true),
        eventReportPassages[2],
      ]);
    });

    testWidgets("changing a sentence stores the new words as the user's own", (
      tester,
    ) async {
      await pump(tester, versions: [eventReportVersion()]);
      await tapSentence(tester, 1);
      await tester.tap(find.text('Change'));
      await settle(tester);
      await tester.enterText(
        find.descendant(
          of: find.byKey(EventReportSentence.fieldKey),
          matching: find.byType(EditableText),
        ),
        'It was mild for once.',
      );
      await tester.tap(find.text('Save'));
      await settle(tester);

      final (text, passages) = written();
      expect(
        text,
        eventReportText(eventReportPassages).replaceFirst(
          eventReportPassages[1].text,
          'It was mild for once.',
        ),
      );
      expect(passages, [eventReportPassages[0], eventReportPassages[2]]);
    });

    testWidgets('removing a sentence takes it out', (tester) async {
      await pump(tester, versions: [eventReportVersion()]);
      await tapSentence(tester, 1);
      await tester.tap(find.text('Remove'));
      await settle(tester);

      expect(written().$1, isNot(contains('coldest')));
    });

    testWidgets('a write that lost to another one says so', (tester) async {
      when(
        () => repository.writeVersion(
          documentId: any(named: 'documentId'),
          markdown: any(named: 'markdown'),
          author: any(named: 'author'),
          baseVersionId: any(named: 'baseVersionId'),
          passages: any(named: 'passages'),
        ),
      ).thenAnswer(
        (_) async => (status: TaskDocumentWriteStatus.stale, version: null),
      );
      await pump(tester, versions: [eventReportVersion()]);
      await tapSentence(tester, 1);
      await tester.tap(find.text('Keep it'));
      await settle(tester);

      expect(
        find.text('The report changed in the meantime. Try again.'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('what was recorded since is offered, and added on tap', (
      tester,
    ) async {
      await pump(
        tester,
        versions: [eventReportVersion()],
        material: (
          entries: [
            eventReportMaterial(eventReportMemo.meta.id),
            eventReportMaterial('photo'),
          ],
          withheld: 0,
          hasReport: true,
        ),
      );

      expect(find.text("1 entry isn't in here yet."), findsOneWidget);
      verifyNever(() => writer.addTo(any(), any(), only: any(named: 'only')));
      await tester.tap(find.byKey(EventReportPage.addKey));
      await settle(tester);
      verify(() => writer.addTo(eventReportEventId, eventReportDocumentId))
          .called(1);
    });

    testWidgets('what is said while the page is open goes in by itself, once', (
      tester,
    ) async {
      final container = await pump(
        tester,
        versions: [eventReportVersion()],
        material: (
          entries: [
            eventReportMaterial(eventReportMemo.meta.id),
            eventReportMaterial('just-said'),
            eventReportMaterial('synced'),
          ],
          withheld: 0,
          hasReport: true,
        ),
      );

      // Nothing recorded elsewhere is sent without a tap, however new.
      verifyNever(() => writer.addTo(any(), any(), only: any(named: 'only')));
      endTake(container, 'just-said');
      await settle(tester);

      verify(
        () => writer.addTo(
          eventReportEventId,
          eventReportDocumentId,
          only: {'just-said'},
        ),
      ).called(1);
      // The page builds again with the memo still outside, as after a
      // failure: the button is there, but it does not try on its own again.
      container.invalidate(eventMaterialProvider(eventReportEventId));
      await settle(tester);
      verifyNever(() => writer.addTo(any(), any(), only: any(named: 'only')));
      expect(find.byKey(EventReportPage.addKey), findsOneWidget);
    });

    testWidgets('what went in on a tap does not go in by itself afterwards', (
      tester,
    ) async {
      final documents = [
        eventReportDocument(eventReportVersion(), closedNumber: 1),
      ];
      final container = await pump(
        tester,
        versions: [eventReportVersion()],
        documents: documents,
        material: (
          entries: [eventReportMaterial('later')],
          withheld: 0,
          hasReport: true,
        ),
      );
      endTake(container, 'later');
      await settle(tester);
      await tester.tap(find.byKey(EventReportPage.addKey));
      await settle(tester);
      // Open again, with the entry still counted as outside for a moment.
      documents[0] = eventReportDocument(eventReportVersion());
      container.invalidate(taskDocumentsProvider(eventReportEventId));
      await settle(tester);
      expect(find.text('Report · Draft'), findsOneWidget);
      expect(find.byKey(EventReportPage.addKey), findsOneWidget);

      verify(
        () => writer.addTo(any(), any(), only: any(named: 'only')),
      ).called(1);
    });

    testWidgets('an open one says how many private entries stay out', (
      tester,
    ) async {
      for (final closedNumber in [null, 1]) {
        await pump(
          tester,
          versions: [eventReportVersion()],
          closedNumber: closedNumber,
          material: (entries: const [], withheld: 1, hasReport: true),
        );
        expect(
          find.textContaining('1 private entry stays out'),
          closedNumber == null ? findsOneWidget : findsNothing,
        );
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets("a failed try shows the provider's own words", (tester) async {
      when(() => writer.addTo(any(), any(), only: any(named: 'only')))
          .thenAnswer(
            (_) async => (
              documentId: null,
              problem: EventReportWriteProblem.failed,
              detail: 'Out of credit',
            ),
          );
      await pump(
        tester,
        versions: [eventReportVersion()],
        material: (
          entries: [eventReportMaterial('later')],
          withheld: 0,
          hasReport: true,
        ),
      );
      await tester.tap(find.byKey(EventReportPage.addKey));
      await settle(tester);

      expect(find.text('Out of credit'), findsOneWidget);
    });
  });

  group('closing', () {
    testWidgets('takes the version on show and rates the event', (
      tester,
    ) async {
      await pump(tester, versions: [eventReportVersion()]);
      await tester.tap(find.byKey(EventReportPage.closeKey));
      await settle(tester);

      // What is still open is said, but does not stand in the way.
      expect(find.text('1 sentence to check'), findsOneWidget);
      await tester.tap(find.text('First time'));
      await tester.tap(find.text('Deeply'));
      await tester.pump();
      await tester.tap(find.byKey(EventReportClosing.closeKey));
      await settle(tester);

      verify(
        () => repository.close(
          documentId: eventReportDocumentId,
          versionId: 'report-version-1',
        ),
      ).called(1);
      expect(completions, [
        stored.copyWith(
          status: EventStatus.completed,
          novelty: EventNovelty.firstTime,
          intensity: EventIntensity.deep,
        ),
      ]);
    });

    testWidgets(
      'completes the event as stored also with no question answered',
      (
        tester,
      ) async {
        await pump(tester, versions: [eventReportVersion()]);
        // Synced while the page was open.
        stored = stored.copyWith(
          title: 'Renamed elsewhere',
          novelty: EventNovelty.different,
          intensity: EventIntensity.deep,
        );
        await tester.tap(find.byKey(EventReportPage.closeKey));
        await settle(tester);
        await tester.tap(find.byKey(EventReportClosing.closeKey));
        await settle(tester);

        expect(completions, [stored.copyWith(status: EventStatus.completed)]);
      },
    );

    testWidgets('writes nothing to an event that is completed already', (
      tester,
    ) async {
      stored = stored.copyWith(status: EventStatus.completed);
      await pump(tester, versions: [eventReportVersion()]);
      await tester.tap(find.byKey(EventReportPage.closeKey));
      await settle(tester);
      await tester.tap(find.byKey(EventReportClosing.closeKey));
      await settle(tester);

      expect(completions, [null]);
    });

    testWidgets('a report that changed meanwhile is not closed, and the '
        'event is not completed', (tester) async {
      when(
        () => repository.close(
          documentId: any(named: 'documentId'),
          versionId: any(named: 'versionId'),
        ),
      ).thenAnswer((_) async => TaskDocumentWriteStatus.stale);
      await pump(tester, versions: [eventReportVersion()]);
      await tester.tap(find.byKey(EventReportPage.closeKey));
      await settle(tester);
      await tester.tap(find.text('Deeply'));
      await tester.pump();
      await tester.tap(find.byKey(EventReportClosing.closeKey));
      await settle(tester);

      expect(completions, isEmpty);
      expect(
        find.text('The report changed in the meantime. Try again.'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('a completion that is not stored is said', (tester) async {
      when(
        () => journal.changeEventData(any(), any()),
      ).thenAnswer((_) async => false);
      await pump(tester, versions: [eventReportVersion()]);
      await tester.tap(find.byKey(EventReportPage.closeKey));
      await settle(tester);
      await tester.tap(find.text('Deeply'));
      await tester.pump();
      await tester.tap(find.byKey(EventReportClosing.closeKey));
      await settle(tester);

      expect(find.text("That didn't save — please try again."), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('leaving the sheet closes nothing', (tester) async {
      await pump(tester, versions: [eventReportVersion()]);
      await tester.tap(find.byKey(EventReportPage.closeKey));
      await settle(tester);
      await tester.binding.handlePopRoute();
      await settle(tester);

      verifyNever(
        () => repository.close(
          documentId: any(named: 'documentId'),
          versionId: any(named: 'versionId'),
        ),
      );
    });
  });

  group('a closed report', () {
    testWidgets(
      'shows its date, tints nothing, and takes in only what is asked for',
      (
        tester,
      ) async {
        final container = await pump(
          tester,
          versions: [eventReportVersion()],
          closedNumber: 1,
          material: (
            entries: [
              eventReportMaterial('later'),
            ],
            withheld: 0,
            hasReport: true,
          ),
        );

        expect(find.text('Report · Closed on Mar 16, 2026'), findsOneWidget);
        expect(find.text('Report · Draft'), findsNothing);
        expect(find.byKey(EventReportPage.closeKey), findsNothing);
        expect(find.byKey(EventReportPage.recordKey), findsNothing);
        expect(find.byKey(EventReportPage.showClosedKey), findsNothing);
        endTake(container, 'later');
        await settle(tester);
        verifyNever(() => writer.addTo(any(), any(), only: any(named: 'only')));

        // There is no button to say it into.
        expect(find.textContaining('Say what should change'), findsNothing);

        await tester.tap(find.byKey(EventReportPage.addKey));
        await settle(tester);
        verify(() => writer.addTo(eventReportEventId, eventReportDocumentId))
            .called(1);
      },
    );

    testWidgets('changed since, it says so, opens the text that was closed and '
        'can be closed again', (tester) async {
      await pump(
        tester,
        versions: [
          eventReportVersion(
            number: 2,
            markdown: 'We lined up at ten.',
            passages: const [],
            author: TaskDocumentAuthor.user,
          ),
          eventReportVersion(),
        ],
        closedNumber: 1,
      );
      expect(
        find.text('Report · Closed on Mar 16, 2026, changed since'),
        findsOneWidget,
      );
      expect(find.text('We lined up at ten.'), findsOneWidget);
      expect(find.byKey(EventReportPage.closeKey), findsOneWidget);

      await tester.tap(find.byKey(EventReportPage.showClosedKey));
      await settle(tester);
      expect(
        find.descendant(
          of: find.byType(TaskDocumentHistory),
          matching: find.textContaining('coldest morning', findRichText: true),
        ),
        findsWidgets,
      );

      await tester.tap(find.byKey(TaskDocumentHistoryKeys.back));
      await settle(tester);
      // The history marks which version was closed.
      expect(
        find.descendant(
          of: find.byKey(TaskDocumentHistoryKeys.row('report-version-1')),
          matching: find.byKey(TaskDocumentHistoryKeys.closed),
        ),
        findsOneWidget,
      );
      expect(find.byKey(TaskDocumentHistoryKeys.closed), findsOneWidget);
    });

    testWidgets('can still be edited', (tester) async {
      when(
        () => repository.document(any()),
      ).thenAnswer((_) async => eventReportDocument(eventReportVersion()));
      when(
        () => repository.currentVersion(any()),
      ).thenAnswer((_) async => eventReportVersion());
      await pump(tester, versions: [eventReportVersion()], closedNumber: 1);
      await tester.tap(find.byKey(TaskDocumentPageKeys.edit));
      await settle(tester);

      expect(find.text('Edit the report'), findsOneWidget);
      expect(find.byKey(TaskDocumentEditorKeys.textField), findsOneWidget);
    });
  });

  testWidgets('a version can be compared here, without a chat to ask in', (
    tester,
  ) async {
    final container = await pump(
      tester,
      versions: [eventReportVersion(number: 2), eventReportVersion()],
    );
    void compare() => container
        .read(documentReviewOpenProvider(eventReportEventId).notifier)
        .open((
          taskId: eventReportEventId,
          documentId: eventReportDocumentId,
          versionId: 'report-version-2',
        ));
    compare();
    await settle(tester);

    expect(
      tester
          .widget<DocumentReviewView>(find.byType(DocumentReviewView))
          .hasAgentChat,
      isFalse,
    );
    await tester.tap(find.byKey(TaskDocumentPageKeys.closeReview));
    await settle(tester);
    expect(find.byType(DocumentReviewView), findsNothing);

    // The system's own way back leads to the report as well.
    compare();
    await settle(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(DocumentReviewView), findsNothing);
    expect(find.byType(EventReportPage), findsOneWidget);
  });

  testWidgets('its state fits a small phone with large text', (tester) async {
    for (final closedNumber in [null, 1]) {
      await pump(
        tester,
        versions: [eventReportVersion(number: 2), eventReportVersion()],
        closedNumber: closedNumber,
        size: const Size(320, 1200),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('the event it rests on opens the event', (tester) async {
    await pump(tester, versions: [eventReportVersion()]);
    await tapSentence(tester, 0);
    await tester.tap(find.text('The event itself'));
    await settle(tester);
    expect(routes, ['/events/$eventReportEventId']);
  });

  testWidgets('its mic records for the event, in its category', (tester) async {
    when(
      () => creation.startRecording(
        linkedId: any(named: 'linkedId'),
        categoryId: any(named: 'categoryId'),
      ),
    ).thenAnswer((_) async => null);
    await pump(tester, versions: [eventReportVersion()]);
    await tester.tap(find.byKey(EventReportPage.recordKey));
    await settle(tester);
    verify(
      () => creation.startRecording(
        linkedId: eventReportEventId,
        categoryId: eventReportEvent.meta.categoryId,
      ),
    ).called(1);
  });

  Future<void> tapInMenu(WidgetTester tester, Key key) async {
    await tester.tap(find.byKey(TaskDocumentPageKeys.menu));
    await settle(tester);
    await tester.tap(find.byKey(key));
  }

  testWidgets('its text is copied, and its history opens', (tester) async {
    final copied = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await pump(tester, versions: [eventReportVersion()]);
    await tapInMenu(tester, TaskDocumentPageKeys.copyMarkdown);
    await settle(tester);
    expect(copied, [eventReportText(eventReportPassages)]);

    await tapInMenu(tester, TaskDocumentPageKeys.history);
    await settle(tester);
    expect(find.byType(TaskDocumentHistory), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('one that was deleted says so', (tester) async {
    await pump(tester, versions: [eventReportVersion()], documents: const []);
    expect(find.text('This report was deleted.'), findsOneWidget);
  });

  testWidgets('it says when something is being added, and keeps its text', (
    tester,
  ) async {
    final adding = Completer<EventReportWriteResult>();
    when(
      () => writer.addTo(any(), any(), only: any(named: 'only')),
    ).thenAnswer((_) => adding.future);
    await pump(
      tester,
      versions: [eventReportVersion()],
      material: (
        entries: [eventReportMaterial('later')],
        withheld: 0,
        hasReport: true,
      ),
    );
    await tester.tap(find.byKey(EventReportPage.addKey));
    await tester.pump();
    expect(find.text('Changing the report…'), findsOneWidget);
    expect(find.byKey(EventReportPage.addKey), findsNothing);
    expect(find.byType(EventReportProse), findsOneWidget);

    adding.complete((documentId: null, problem: null, detail: null));
    await settle(tester);
    expect(find.text('Changing the report…'), findsNothing);
  });

  testWidgets('deleting asks first, naming what stays', (tester) async {
    await pump(tester, versions: [eventReportVersion()]);
    await tapInMenu(tester, TaskDocumentPageKeys.delete);
    await settle(tester);
    expect(find.text('Delete this report?'), findsOneWidget);
    verifyNever(() => repository.delete(any()));

    await tester.tap(find.text('Delete').last);
    await settle(tester);
    verify(() => repository.delete(eventReportDocumentId)).called(1);
  });

  testWidgets('one that could not be deleted stays open and says so', (
    tester,
  ) async {
    when(() => repository.delete(any())).thenAnswer((_) async => false);
    await pump(tester, versions: [eventReportVersion()]);
    await tapInMenu(tester, TaskDocumentPageKeys.delete);
    await settle(tester);
    await tester.tap(find.text('Delete').last);
    await settle(tester);

    expect(find.text("Couldn't delete the entry — try again"), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });
}
