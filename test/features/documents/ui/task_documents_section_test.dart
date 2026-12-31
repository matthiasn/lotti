import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/chips/ds_edge_pill.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/new_document_sheet.dart';
import 'package:lotti/features/documents/ui/task_document_page.dart';
import 'package:lotti/features/documents/ui/task_documents_section.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../classes/task_document_fixtures.dart';
import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  const taskId = 'task-1';
  late MockTaskDocumentRepository repository;
  late MockNavService navService;
  late ValueNotifier<({String taskId, String documentId})?> openDocument;
  late MockAiConfigRepository aiConfigRepository;

  final withVersion = taskDocumentEntry(
    clock: {'a': 1},
    id: 'doc-brief',
    title: 'Launch brief',
    current: taskDocumentRef(3, id: 'version-3'),
  );
  final empty = taskDocumentEntry(
    clock: {'a': 1},
    id: 'doc-empty',
    title: 'Roll-call summary',
  );
  final version3 = taskDocumentVersionEntry(
    number: 3,
    id: 'version-3',
    documentId: 'doc-brief',
    markdown: '# Launch brief\n\nAll 37 penguins present.',
  );

  late TaskDocumentVersionEntry current;

  setUp(() {
    aiConfigRepository = MockAiConfigRepository();
    when(
      () => aiConfigRepository.watchConfigsByType(any()),
    ).thenAnswer((_) => Stream.value(const []));
    openDocument = ValueNotifier(null);
    addTearDown(openDocument.dispose);
    navService = MockNavService();
    when(() => navService.desktopTaskDocument).thenReturn(openDocument);
    repository = MockTaskDocumentRepository();
    current = version3;
    when(() => repository.currentVersion(withVersion)).thenAnswer(
      (_) async => current,
    );
    when(() => repository.currentVersion(empty)).thenAnswer((_) async => null);
    when(() => repository.document('doc-brief')).thenAnswer(
      (_) async => withVersion,
    );
  });

  /// [document] created at [at], in the reader's own time.
  TaskDocumentEntry createdAt(TaskDocumentEntry document, DateTime at) =>
      document.copyWith(meta: document.meta.copyWith(createdAt: at));

  String summaryOf(WidgetTester tester, String documentId) => tester
      .widget<Text>(find.byKey(TaskDocumentsSectionKeys.summary(documentId)))
      .data!;

  Color? summaryInk(WidgetTester tester, String documentId) => tester
      .widget<Text>(find.byKey(TaskDocumentsSectionKeys.summary(documentId)))
      .style
      ?.color;

  Future<void> pump(
    WidgetTester tester, {
    TaskDocumentEntry? first,
    List<TaskDocumentEntry>? documents,
    MediaQueryData? mediaQueryData,
    Locale? locale,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        const TaskDocumentsSection(taskId: taskId),
        mediaQueryData: mediaQueryData,
        locale: locale,
        overrides: [
          navServiceProvider.overrideWithValue(navService),
          taskDocumentRepositoryProvider.overrideWithValue(repository),
          taskDocumentModelProvider((
            versionId: version3.id,
            modelId: 'glm-5',
          )).overrideWith((ref) async => 'GLM 5'),
          taskDocumentsProvider(taskId).overrideWith(
            (ref) => documents ?? [first ?? withVersion, empty],
          ),
          // What the writing-skill sheet reads when it opens.
          documentSkillsProvider.overrideWith((ref) => Stream.value(const [])),
          subjectProfileIdProvider.overrideWith((ref, id) async => null),
          aiConfigRepositoryProvider.overrideWithValue(aiConfigRepository),
        ],
      ),
    );
    await tester.pump();
  }

  testWidgets(
    'rows run edge to edge, the hairline flush between them, and the title '
    'stands clear of the pill on the border',
    (tester) async {
      await withClock(Clock.fixed(taskDocFixtureEpoch), () => pump(tester));

      final card = tester.getRect(find.byType(DesignSystemSectionCard));
      final title = tester.getRect(find.text('Launch brief'));
      expect(title.top - card.top, greaterThanOrEqualTo(DsPill.height / 2));

      final first = tester.getRect(
        find.byKey(TaskDocumentsSectionKeys.row(withVersion.id)),
      );
      final divider = tester.getRect(find.byType(DesignSystemDivider));
      final second = tester.getRect(
        find.byKey(TaskDocumentsSectionKeys.row(empty.id)),
      );
      for (final rect in [first, divider, second]) {
        expect(rect.left, card.left);
        expect(rect.right, card.right);
      }
      expect(divider.top, first.bottom);
      expect(second.top, divider.bottom);
      expect(first.top, card.top);
      expect(second.bottom, card.bottom);
    },
  );

  group('a pointed-at or focused row', () {
    BoxDecoration decorationOf(WidgetTester tester, String documentId) =>
        tester
                .widget<Ink>(
                  find.descendant(
                    of: find.byKey(TaskDocumentsSectionKeys.row(documentId)),
                    matching: find.byType(Ink),
                  ),
                )
                .decoration!
            as BoxDecoration;

    DsTokens tokensOf(WidgetTester tester) =>
        tester.element(find.byType(TaskDocumentsSection)).designTokens;

    testWidgets(
      'fills the card of a single document up to its top border, and nothing '
      'moves however often the pointer comes and goes',
      (tester) async {
        await pump(tester, documents: [withVersion]);
        final row = find.byKey(TaskDocumentsSectionKeys.row(withVersion.id));
        List<Rect> rects() => [
          tester.getRect(find.byType(DesignSystemSectionCard)),
          tester.getRect(row),
          tester.getRect(find.text('Launch brief')),
          tester.getRect(find.byKey(TaskDocumentsSectionKeys.add)),
        ];
        final atRest = rects();
        expect(atRest[1], atRest[0], reason: 'the row is the whole card');

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        for (var i = 0; i < 3; i++) {
          await mouse.moveTo(tester.getCenter(row));
          await tester.pump();
          expect(
            decorationOf(tester, withVersion.id).color,
            tokensOf(tester).colors.surface.hover,
          );
          expect(rects(), atRest);

          await mouse.moveTo(Offset.zero);
          await tester.pump();
          expect(
            decorationOf(tester, withVersion.id).color,
            Colors.transparent,
          );
          expect(rects(), atRest);
        }
      },
    );

    testWidgets('is marked while its document is open beside the task, and no '
        'other row is', (tester) async {
      await pump(
        tester,
        mediaQueryData: const MediaQueryData(size: Size(1280, 800)),
      );
      DesignSystemListItem row(String id) => tester.widget(
        find.byKey(TaskDocumentsSectionKeys.row(id)),
      );
      expect(row(withVersion.id).activated, isFalse);

      openDocument.value = (taskId: taskId, documentId: withVersion.id);
      await tester.pump();
      expect(row(withVersion.id).activated, isTrue);
      expect(row(withVersion.id).selected, isTrue);
      expect(row(empty.id).activated, isFalse);

      openDocument.value = null;
      await tester.pump();
      expect(row(withVersion.id).activated, isFalse);
    });

    testWidgets("rounds its focus border to the card's corners it reaches", (
      tester,
    ) async {
      await pump(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      final corner = Radius.circular(tokensOf(tester).radii.l);
      final first = decorationOf(tester, withVersion.id);
      expect(
        first.border!.top.color,
        tokensOf(tester).colors.interactive.enabled,
      );
      expect(first.borderRadius, BorderRadius.vertical(top: corner));
      expect(
        decorationOf(tester, empty.id).borderRadius,
        BorderRadius.vertical(bottom: corner),
      );
    });

    testWidgets('keeps square top corners under a pill inside the card', (
      tester,
    ) async {
      await pump(
        tester,
        documents: [withVersion],
        mediaQueryData: const MediaQueryData(textScaler: TextScaler.linear(2)),
      );

      expect(
        decorationOf(tester, withVersion.id).borderRadius,
        BorderRadius.vertical(
          bottom: Radius.circular(tokensOf(tester).radii.l),
        ),
      );
    });
  });

  IconData? iconOf(WidgetTester tester, String documentId) => tester
      .widget<Icon>(find.byKey(TaskDocumentsSectionKeys.icon(documentId)))
      .icon;

  testWidgets(
    'a document that was never edited shows when it was created and how its '
    'text begins, and claims no edit',
    (tester) async {
      final fresh = createdAt(
        withVersion.copyWith(
          data: withVersion.data.copyWith(
            current: taskDocumentRef(1, id: 'version-3'),
          ),
        ),
        DateTime(2026, 3, 12, 9, 5),
      );
      when(
        () => repository.currentVersion(fresh),
      ).thenAnswer((_) async => version3);
      await pump(tester, documents: [fresh]);
      await tester.pump();

      expect(find.text('Launch brief'), findsOneWidget);
      expect(find.text('Created 3/12/2026, 9:05\u202fAM'), findsOneWidget);
      // Its own first heading only repeats the title.
      expect(summaryOf(tester, 'doc-brief'), 'All 37 penguins present.');
      expect(find.textContaining('Edited'), findsNothing);
      expect(find.textContaining('v1'), findsNothing);
      // Written by hand: a page, in the row's own grey.
      expect(iconOf(tester, 'doc-brief'), LottiIcons.description);
      expect(
        summaryInk(tester, 'doc-brief'),
        tester
            .element(find.byType(TaskDocumentsSection))
            .designTokens
            .colors
            .text
            .mediumEmphasis,
      );
    },
  );

  testWidgets(
    'an edited document names the edit as such beside its creation date, '
    'and one without a text says so',
    (tester) async {
      await withClock(
        // Twelve minutes after the fixture version was written.
        Clock.fixed(taskDocFixtureEpoch.add(const Duration(minutes: 12))),
        () => pump(
          tester,
          documents: [
            createdAt(withVersion, DateTime(2026, 3, 12, 9, 5)),
            createdAt(empty, DateTime(2026, 3, 13, 9, 5)),
          ],
        ),
      );

      expect(find.text('Created 3/12/2026, 9:05\u202fAM'), findsOneWidget);
      expect(find.text('v3 · Edited 12 min ago'), findsOneWidget);

      expect(summaryOf(tester, 'doc-empty'), 'No text yet');
      expect(find.text('Created 3/13/2026, 9:05\u202fAM'), findsOneWidget);
    },
  );

  testWidgets(
    'two documents created in the same minute stand in the order they were '
    'created, whichever was edited last',
    (tester) async {
      // Listed first and edited since; the other was created 20 s later.
      final older = createdAt(withVersion, DateTime(2026, 3, 12, 9, 5, 10));
      final newer = createdAt(empty, DateTime(2026, 3, 12, 9, 5, 30));
      await pump(tester, documents: [older, newer]);

      expect(find.text('Created 3/12/2026, 9:05\u202fAM'), findsNWidgets(2));
      expect(
        tester
            .getTopLeft(find.byKey(TaskDocumentsSectionKeys.row(older.id)))
            .dy,
        lessThan(
          tester
              .getTopLeft(find.byKey(TaskDocumentsSectionKeys.row(newer.id)))
              .dy,
        ),
      );
    },
  );

  testWidgets('the row names the model that wrote the version', (tester) async {
    current = version3.copyWith(
      data: version3.data.copyWith(
        author: TaskDocumentAuthor.agent,
        modelId: 'glm-5',
      ),
    );
    await withClock(
      Clock.fixed(taskDocFixtureEpoch.add(const Duration(hours: 2))),
      () async {
        await pump(tester);
        // The version is read after the first frame, its model after that.
        await tester.pump();
        await tester.pump();
      },
    );

    expect(find.text('v3 · Edited 2 h ago · Written by GLM 5'), findsOneWidget);
  });

  testWidgets(
    'a version the agent wrote says so on its row, since nobody was asked '
    'before it landed',
    (tester) async {
      current = version3.copyWith(
        data: version3.data.copyWith(author: TaskDocumentAuthor.agent),
      );
      await withClock(
        Clock.fixed(taskDocFixtureEpoch.add(const Duration(hours: 2))),
        () async {
          await pump(tester);
          // The version's author is read after the first frame.
          await tester.pump();
        },
      );

      expect(
        find.text('v3 · Edited 2 h ago · Written by the agent'),
        findsOneWidget,
      );
      // The agent's spark marks the row; the empty one stays a page.
      expect(iconOf(tester, 'doc-brief'), LottiIcons.aiSpark);
      expect(iconOf(tester, 'doc-empty'), LottiIcons.description);
    },
  );

  group('the summary', () {
    Future<void> pumpDescribed(
      WidgetTester tester, {
      TaskDocumentVersionData Function(TaskDocumentVersionData)? version,
      TaskDocumentDescription? description,
    }) async {
      current = version3.copyWith(
        data: version?.call(version3.data) ?? version3.data,
      );
      final document = withVersion.copyWith(
        data: withVersion.data.copyWith(description: description),
      );
      when(
        () => repository.currentVersion(document),
      ).thenAnswer((_) async => current);
      await pump(tester, first: document);
      await tester.pump();
    }

    testWidgets(
      "is a skill's one-liner, in the agent's violet, beside when the "
      'document was created',
      (tester) async {
        await pumpDescribed(
          tester,
          version: (data) => data.copyWith(
            author: TaskDocumentAuthor.agent,
            oneLiner: 'Who answered the roll-call.',
            summary: 'A longer summary.',
          ),
        );

        expect(summaryOf(tester, 'doc-brief'), 'Who answered the roll-call.');
        expect(
          summaryInk(tester, 'doc-brief'),
          tester
              .element(find.byType(TaskDocumentsSection))
              .designTokens
              .colors
              .aiCard
              .accent,
        );
        expect(
          find.byKey(TaskDocumentsSectionKeys.created('doc-brief')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'is what was said afterwards of a version written by hand, under the '
      'page a hand-written version keeps',
      (tester) async {
        await pumpDescribed(
          tester,
          description: const TaskDocumentDescription(
            versionId: 'version-3',
            oneLiner: 'Who answered the roll-call.',
          ),
        );

        expect(summaryOf(tester, 'doc-brief'), 'Who answered the roll-call.');
        expect(iconOf(tester, 'doc-brief'), LottiIcons.description);
      },
    );

    testWidgets(
      'is the written summary where the one-liner only repeats the title',
      (tester) async {
        await pumpDescribed(
          tester,
          version: (data) => data.copyWith(
            oneLiner: 'Launch brief.',
            summary: ' Everyone was there. ',
          ),
        );

        expect(summaryOf(tester, 'doc-brief'), 'Everyone was there.');
      },
    );

    testWidgets(
      'is how the text begins where all that was said is blank, repeats the '
      'title or is about the text before an edit',
      (tester) async {
        await pumpDescribed(
          tester,
          version: (data) =>
              data.copyWith(oneLiner: 'Launch brief.', summary: '  '),
          description: const TaskDocumentDescription(
            versionId: 'version-2',
            oneLiner: 'Who answered the roll-call.',
          ),
        );

        expect(summaryOf(tester, 'doc-brief'), 'All 37 penguins present.');
      },
    );

    testWidgets('says there is no text where the version holds no words', (
      tester,
    ) async {
      await pumpDescribed(
        tester,
        version: (data) => data.copyWith(markdown: ' \n\n---\n'),
      );

      expect(summaryOf(tester, 'doc-brief'), 'No text yet');
    });

    testWidgets(
      'says the text is not on this device where the version has not synced '
      'yet, and the creation date still shows',
      (tester) async {
        final read = Completer<TaskDocumentVersionEntry?>();
        when(
          () => repository.currentVersion(withVersion),
        ).thenAnswer((_) => read.future);
        await pump(tester);
        // Not before the read answered: the line is held, with no claim.
        expect(summaryOf(tester, 'doc-brief'), isEmpty);

        read.complete();
        await tester.pump();
        await tester.pump();

        expect(
          summaryOf(tester, 'doc-brief'),
          'The text isn’t available on this device yet',
        );
        expect(
          find.byKey(TaskDocumentsSectionKeys.created('doc-brief')),
          findsOneWidget,
        );
      },
    );
  });

  group('the New document pill', () {
    testWidgets(
      "straddles the card's top border with a full tap target, all of it "
      'inside the section',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await pump(tester);

        final section = tester.getRect(find.byType(TaskDocumentsSection));
        final card = tester.getRect(find.byType(DesignSystemSectionCard));
        final pill = tester.getRect(find.byKey(TaskDocumentsSectionKeys.add));
        expect(pill.center.dy, card.top);
        expect(pill.height, TapTargets.compact);
        expect(pill.top, greaterThanOrEqualTo(section.top));
        expect(pill.right, lessThan(card.right));
        expect(find.bySemanticsLabel('New document'), findsOneWidget);

        // The half above the border answers too.
        await tester.tapAt(pill.topCenter + const Offset(0, 1));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.byType(NewDocumentSheet), findsOneWidget);
        semantics.dispose();
      },
    );

    testWidgets('moves inside the card for large text', (tester) async {
      await pump(
        tester,
        mediaQueryData: const MediaQueryData(textScaler: TextScaler.linear(2)),
      );

      final card = tester.getRect(find.byType(DesignSystemSectionCard));
      final pill = tester.getRect(find.byKey(TaskDocumentsSectionKeys.add));
      expect(pill.top, greaterThan(card.top));
      expect(tester.takeException(), isNull);
    });
  });

  for (final (:width, :scale, :locale) in [
    (width: 280.0, scale: 1.0, locale: const Locale('en')),
    (width: 320.0, scale: 1.3, locale: const Locale('de')),
    (width: 360.0, scale: 2.0, locale: const Locale('fr')),
    (width: 1200.0, scale: 1.0, locale: const Locale('en')),
  ]) {
    testWidgets(
      'long titles and summaries stay inside a $width wide card at ${scale}x '
      '(${locale.languageCode}), clear of the pill, the creation date whole',
      (tester) async {
        await tester.binding.setSurfaceSize(Size(width, 1600));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final long = withVersion.copyWith(
          data: withVersion.data.copyWith(
            title: 'Launch brief for the whole colony ' * 4,
          ),
        );
        when(() => repository.currentVersion(long)).thenAnswer(
          (_) async => version3.copyWith(
            data: version3.data.copyWith(
              author: TaskDocumentAuthor.agent,
              oneLiner: 'Every penguin answered the roll-call. ' * 20,
            ),
          ),
        );
        await pump(
          tester,
          documents: [long, empty],
          mediaQueryData: MediaQueryData(textScaler: TextScaler.linear(scale)),
          locale: locale,
        );
        await tester.pump();

        expect(tester.takeException(), isNull);
        final card = tester.getRect(find.byType(DesignSystemSectionCard));
        final add = tester.getRect(find.byKey(TaskDocumentsSectionKeys.add));
        final title = tester.getRect(find.text(long.data.title));
        // The painted pill, not its larger tap target.
        final pill = tester.getRect(
          find.descendant(
            of: find.byType(DsEdgePill),
            matching: find.byType(DecoratedBox),
          ),
        );
        expect(add.left, greaterThanOrEqualTo(card.left));
        expect(add.right, lessThanOrEqualTo(card.right));
        expect(pill.overlaps(title), isFalse);

        final created = find.byKey(TaskDocumentsSectionKeys.created(long.id));
        expect(tester.widget<Text>(created).maxLines, isNull);
        final date = tester.getRect(created);
        final summary = tester.getRect(
          find.byKey(TaskDocumentsSectionKeys.summary(long.id)),
        );
        for (final words in [date, summary]) {
          expect(words.left, greaterThanOrEqualTo(card.left));
          expect(words.right, lessThanOrEqualTo(card.right));
          expect(words.bottom, lessThanOrEqualTo(card.bottom));
        }
      },
    );
  }

  testWidgets('a row has no controls of its own', (tester) async {
    await pump(tester);

    expect(
      find.descendant(
        of: find.byType(TaskDocumentRow),
        matching: find.byType(DesignSystemIconAction),
      ),
      findsNothing,
    );
  });

  testWidgets(
    'while the next version loads, the row keeps the one-liner it shows',
    (tester) async {
      // The provider holds the version read last while it reads the one the
      // document points at now.
      final earlier = taskDocumentVersionEntry(
        number: 2,
        id: 'version-2',
        documentId: 'doc-brief',
        author: TaskDocumentAuthor.agent,
      );
      current = earlier.copyWith(
        data: earlier.data.copyWith(oneLiner: 'Who answered the roll-call.'),
      );
      await pump(tester);
      await tester.pump();

      expect(find.text('Who answered the roll-call.'), findsOneWidget);
    },
  );

  testWidgets('tapping a document opens its page', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(TaskDocumentsSectionKeys.row('doc-brief')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final page = tester.widget<TaskDocumentPage>(
      find.byType(TaskDocumentPage),
    );
    expect(page.taskId, taskId);
    expect(page.documentId, 'doc-brief');
  });

  testWidgets('the plus is the one way in: it opens the new-document sheet '
      'for the task', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(TaskDocumentsSectionKeys.add));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('New document'), findsWidgets);
    expect(
      tester.widget<NewDocumentSheet>(find.byType(NewDocumentSheet)).taskId,
      taskId,
    );
  });
}
