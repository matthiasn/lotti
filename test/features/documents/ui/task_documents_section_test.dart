import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai/state/profile_automation_providers.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/new_document_sheet.dart';
import 'package:lotti/features/documents/ui/task_document_page.dart';
import 'package:lotti/features/documents/ui/task_documents_section.dart';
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

  Future<void> pump(
    WidgetTester tester, {
    TaskDocumentEntry? first,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        const TaskDocumentsSection(taskId: taskId),
        overrides: [
          taskDocumentRepositoryProvider.overrideWithValue(repository),
          taskDocumentsProvider(taskId).overrideWith(
            (ref) => [first ?? withVersion, empty],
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
    'lays out as the linked-tasks and pull-request cards: the title step4 '
    'under the card edge, rows edge to edge and square, the hairline flush '
    'between them',
    (tester) async {
      await withClock(Clock.fixed(taskDocFixtureEpoch), () => pump(tester));

      final step4 = tester
          .element(find.byType(TaskDocumentsSection))
          .designTokens
          .spacing
          .step4;
      final card = tester.getRect(find.byType(DesignSystemSectionCard));
      final title = tester.getRect(find.byKey(TaskDocumentsSectionKeys.title));
      expect(title.top - card.top, step4);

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

      final rows = tester.widgetList<DesignSystemListItem>(
        find.byType(DesignSystemListItem),
      );
      expect(rows.map((row) => row.borderRadius), everyElement(isNull));
    },
  );

  IconData? iconOf(WidgetTester tester, String documentId) => tester
      .widget<Icon>(find.byKey(TaskDocumentsSectionKeys.icon(documentId)))
      .icon;

  testWidgets(
    'lists each document with its version and age, or that it has no text '
    'yet, and offers Copy only where there is text',
    (tester) async {
      await withClock(
        // Two hours after the fixture version was written.
        Clock.fixed(taskDocFixtureEpoch.add(const Duration(hours: 2))),
        () => pump(tester),
      );

      expect(find.byKey(TaskDocumentsSectionKeys.title), findsOneWidget);
      expect(find.text('Documents'), findsOneWidget);
      expect(find.text('Launch brief'), findsOneWidget);
      expect(find.text('v3 · 2 h ago'), findsOneWidget);
      // Written by hand: a page, in the row's own grey.
      expect(iconOf(tester, 'doc-brief'), LottiIcons.description);
      expect(
        tester
            .widget<DesignSystemListItem>(
              find.byKey(TaskDocumentsSectionKeys.row('doc-brief')),
            )
            .subtitleEmphasis,
        tester
            .element(find.byType(TaskDocumentsSection))
            .designTokens
            .colors
            .text
            .mediumEmphasis,
      );
      expect(find.text('Roll-call summary'), findsOneWidget);
      expect(find.text('No text yet'), findsOneWidget);
      expect(
        find.byKey(TaskDocumentsSectionKeys.copy('doc-brief')),
        findsOneWidget,
      );
      expect(
        find.byKey(TaskDocumentsSectionKeys.copy('doc-empty')),
        findsNothing,
      );
    },
  );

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

      expect(find.text('v3 · Written by the agent · 2 h ago'), findsOneWidget);
      expect(find.text('v3 · 2 h ago'), findsNothing);
      // The agent's spark marks the row; the empty one stays a page.
      expect(iconOf(tester, 'doc-brief'), LottiIcons.aiSpark);
      expect(iconOf(tester, 'doc-empty'), LottiIcons.description);
    },
  );

  testWidgets(
    "a skill's one-liner says what the document is, in place of when it was "
    'written',
    (tester) async {
      current = version3.copyWith(
        data: version3.data.copyWith(
          author: TaskDocumentAuthor.agent,
          oneLiner: 'Who answered the roll-call.',
        ),
      );
      await pump(tester);
      await tester.pump();

      expect(find.text('Who answered the roll-call.'), findsOneWidget);
      expect(find.textContaining('Written by the agent'), findsNothing);
      // A sentence or two: room for three lines, not one cut-off line.
      expect(
        tester
            .widget<DesignSystemListItem>(
              find.byKey(TaskDocumentsSectionKeys.row('doc-brief')),
            )
            .subtitleMaxLines,
        3,
      );
      // In the agent's violet, as every AI-written one-liner reads.
      final row = tester.element(find.byType(TaskDocumentsSection));
      expect(
        tester
            .widget<DesignSystemListItem>(
              find.byKey(TaskDocumentsSectionKeys.row('doc-brief')),
            )
            .subtitleEmphasis,
        row.designTokens.colors.aiCard.accent,
      );
      expect(iconOf(tester, 'doc-brief'), LottiIcons.aiSpark);
    },
  );

  testWidgets(
    'a version written by hand shows what was said of it afterwards, as a '
    "skill's one-liner shows, under the page a hand-written version keeps",
    (tester) async {
      final described = withVersion.copyWith(
        data: withVersion.data.copyWith(
          description: const TaskDocumentDescription(
            versionId: 'version-3',
            oneLiner: 'Who answered the roll-call.',
          ),
        ),
      );
      when(
        () => repository.currentVersion(described),
      ).thenAnswer((_) async => current);

      await withClock(
        Clock.fixed(taskDocFixtureEpoch.add(const Duration(hours: 2))),
        () async {
          await pump(tester, first: described);
          await tester.pump();
        },
      );

      expect(find.text('Who answered the roll-call.'), findsOneWidget);
      expect(find.text('v3 · 2 h ago'), findsNothing);
      expect(iconOf(tester, 'doc-brief'), LottiIcons.description);
    },
  );

  testWidgets(
    'what was said of the text before an edit is not shown for the version '
    'the document shows now',
    (tester) async {
      final edited = withVersion.copyWith(
        data: withVersion.data.copyWith(
          description: const TaskDocumentDescription(
            versionId: 'version-2',
            oneLiner: 'Who answered the roll-call.',
          ),
        ),
      );
      when(
        () => repository.currentVersion(edited),
      ).thenAnswer((_) async => current);

      await withClock(
        Clock.fixed(taskDocFixtureEpoch.add(const Duration(hours: 2))),
        () async {
          await pump(tester, first: edited);
          await tester.pump();
        },
      );

      expect(find.text('Who answered the roll-call.'), findsNothing);
      expect(find.text('v3 · 2 h ago'), findsOneWidget);
    },
  );

  testWidgets(
    'a one-liner that only repeats the title is not shown: the row says '
    'when the version was written instead',
    (tester) async {
      current = version3.copyWith(
        data: version3.data.copyWith(
          author: TaskDocumentAuthor.agent,
          oneLiner: 'Launch brief.',
        ),
      );
      await withClock(
        Clock.fixed(taskDocFixtureEpoch.add(const Duration(hours: 2))),
        () async {
          await pump(tester);
          await tester.pump();
        },
      );

      expect(find.text('Launch brief.'), findsNothing);
      expect(find.text('v3 · Written by the agent · 2 h ago'), findsOneWidget);
      expect(
        tester
            .widget<DesignSystemListItem>(
              find.byKey(TaskDocumentsSectionKeys.row('doc-brief')),
            )
            .subtitleMaxLines,
        1,
      );
    },
  );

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

  testWidgets(
    "Copy puts the current version's markdown on the clipboard and says so",
    (tester) async {
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text'] as String);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pump(tester);

      await tester.tap(find.byKey(TaskDocumentsSectionKeys.copy('doc-brief')));
      await tester.pump();

      expect(copied, ['# Launch brief\n\nAll 37 penguins present.']);
      expect(find.text('Markdown copied'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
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
