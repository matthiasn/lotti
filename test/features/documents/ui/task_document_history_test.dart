import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/task_document_merge.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_modal_action_bar.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/state/document_review_providers.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_history.dart';
import 'package:lotti/features/documents/ui/widgets/document_lines_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../classes/task_document_fixtures.dart';
import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  const key = (taskId: 'task-1', documentId: 'doc-brief');
  late MockTaskDocumentRepository repository;

  final v1 = taskDocumentVersionEntry(
    id: 'version-1',
    documentId: 'doc-brief',
    markdown: 'The first draft.',
  );
  final v2 = taskDocumentVersionEntry(
    number: 2,
    id: 'version-2',
    documentId: 'doc-brief',
    baseVersionId: 'version-1',
    author: TaskDocumentAuthor.agent,
    markdown: 'The second draft.',
  );
  final document = taskDocumentEntry(
    clock: {'a': 1},
    id: 'doc-brief',
    current: v2.ref,
  );

  void stubRestore(TaskDocumentWriteStatus status) => when(
    () => repository.restore(
      versionId: any(named: 'versionId'),
      baseVersionId: any(named: 'baseVersionId'),
    ),
  ).thenAnswer((_) async => (status: status, version: null));

  /// The versions the sheet lists; a test swaps them to move the history on.
  late List<TaskDocumentVersionEntry> listed;

  setUp(() {
    repository = MockTaskDocumentRepository();
    stubRestore(TaskDocumentWriteStatus.written);
    listed = [v2, v1];
  });

  /// When the fixtures were written, on this machine's clock.
  final writtenAt = DateFormat(
    'M/d/yyyy, h:mm\u202fa',
  ).format(taskDocFixtureEpoch.toLocal());

  /// A widget test two hours after the fixtures were written, for as long
  /// as it runs — every rebuild reads the same "2 h ago".
  void testAtTwoHours(
    String description,
    Future<void> Function(WidgetTester tester) body,
  ) => testWidgets(
    description,
    (tester) => withClock(
      Clock.fixed(taskDocFixtureEpoch.add(const Duration(hours: 2))),
      () => body(tester),
    ),
  );

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> openHistory(
    WidgetTester tester, {
    bool documentGone = false,
    TaskDocumentEntry? shown,
    bool isWide = false,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetWithScaffold(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => unawaited(showTaskDocumentHistory(context, key)),
            child: const Text('open'),
          ),
        ),
        mediaQueryData: isWide
            ? const MediaQueryData(size: Size(1400, 900))
            : null,
        overrides: [
          taskDocumentRepositoryProvider.overrideWithValue(repository),
          taskDocumentModelProvider((
            versionId: 'version-2',
            modelId: 'glm-5',
          )).overrideWith(
            (ref) async => (name: 'GLM 5', runsOnThisDevice: null),
          ),
          taskDocumentProvider(
            key,
          ).overrideWith((ref) => documentGone ? null : (shown ?? document)),
          taskDocumentVersionsProvider(
            key,
          ).overrideWith((ref) async => listed),
        ],
      ),
    );
    await tester.tap(find.text('open'));
    await settle(tester);
  }

  Future<void> openVersion(WidgetTester tester, String versionId) async {
    await tester.tap(find.byKey(TaskDocumentHistoryKeys.row(versionId)));
    await settle(tester);
  }

  /// Who wrote the open version, and when.
  String openVersionLine(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(TaskDocumentHistoryKeys.author)).data!;

  /// The second version's text, what it changed marked in it.
  final secondDraft = find.textContaining('second', findRichText: true);

  DesignSystemButton button(WidgetTester tester, Key key) =>
      tester.widget<DesignSystemButton>(find.byKey(key));

  group('the list', () {
    testAtTwoHours('lists the versions newest first', (tester) async {
      await openHistory(tester);

      // Which version, and what it did, lead each row.
      final newer = tester.getTopLeft(find.text('1 paragraph rewritten')).dy;
      final older = tester.getTopLeft(find.text('First version')).dy;
      expect(newer, lessThan(older));
    });

    testAtTwoHours('says who wrote each version, and exactly when, under it', (
      tester,
    ) async {
      await openHistory(tester);

      expect(
        find.descendant(
          of: find.byKey(TaskDocumentHistoryKeys.row('version-2')),
          matching: find.text(
            'Written by a model that was not recorded · $writtenAt',
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(TaskDocumentHistoryKeys.row('version-1')),
          matching: find.text('Written by you · $writtenAt'),
        ),
        findsOneWidget,
      );
    });

    testAtTwoHours('names the model that wrote a version, in the list and once '
        'opened', (tester) async {
      listed = [
        v2.copyWith(data: v2.data.copyWith(modelId: 'glm-5')),
        v1,
      ];
      await openHistory(tester);
      // The name is looked up once the rows are there.
      await tester.pump();

      expect(find.text('Written by GLM 5 · $writtenAt'), findsOneWidget);
      expect(find.text('Written by you · $writtenAt'), findsOneWidget);
      await tester.tap(find.byKey(TaskDocumentHistoryKeys.row('version-2')));
      await settle(tester);
      expect(openVersionLine(tester), 'Written by GLM 5 · $writtenAt');
    });

    testAtTwoHours('marks the version the document shows, and only it', (
      tester,
    ) async {
      await openHistory(tester);

      expect(find.text('Current'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(TaskDocumentHistoryKeys.row('version-2')),
          matching: find.byKey(TaskDocumentHistoryKeys.current),
        ),
        findsOneWidget,
      );
    });

    testAtTwoHours('a document that is gone marks no version as current', (
      tester,
    ) async {
      await openHistory(tester, documentGone: true);

      expect(find.byKey(TaskDocumentHistoryKeys.current), findsNothing);
      expect(
        find.byKey(TaskDocumentHistoryKeys.row('version-1')),
        findsOneWidget,
      );
    });

    testAtTwoHours('shows no version, and no way back, until one is opened', (
      tester,
    ) async {
      await openHistory(tester);

      expect(find.byKey(TaskDocumentHistoryKeys.author), findsNothing);
      expect(find.byKey(TaskDocumentHistoryKeys.back), findsNothing);
    });

    testAtTwoHours("puts the agent's versions under its spark, and keeps the "
        "user's on the same text edge without one", (tester) async {
      await openHistory(tester);

      expect(
        find.byKey(TaskDocumentHistoryKeys.agentMark('version-2')),
        findsOneWidget,
      );
      expect(
        find.byKey(TaskDocumentHistoryKeys.agentMark('version-1')),
        findsNothing,
      );
      expect(find.byIcon(LottiIcons.aiSpark), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('First version')).dx,
        tester.getTopLeft(find.text('1 paragraph rewritten')).dx,
      );
    });

    testAtTwoHours('pins no action while only the list is on show', (
      tester,
    ) async {
      await openHistory(tester);

      expect(find.byType(DesignSystemModalActionBar), findsNothing);
      expect(find.byKey(TaskDocumentHistoryKeys.restore), findsNothing);
      expect(find.byKey(TaskDocumentHistoryKeys.review), findsNothing);
    });
  });

  group('opening a version', () {
    testAtTwoHours('shows its text in the History sheet itself, in place of '
        'the list — nothing is stacked over the sheet', (tester) async {
      await openHistory(tester);
      await openVersion(tester, 'version-1');

      expect(find.text('The first draft.'), findsOneWidget);
      expect(
        find.byKey(TaskDocumentHistoryKeys.row('version-1')),
        findsNothing,
      );
      expect(
        find.byKey(TaskDocumentHistoryKeys.row('version-2')),
        findsNothing,
      );
      // One History, one sheet: the version is inside it.
      expect(find.byType(TaskDocumentHistory), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(TaskDocumentHistory),
          matching: find.text('The first draft.'),
        ),
        findsOneWidget,
      );
      expect(find.text('Versions'), findsOneWidget);
      // Set at the size the page sets the text.
      expect(
        tester.getSize(find.text('The first draft.')).height,
        tester
            .element(find.byType(TaskDocumentHistory))
            .designTokens
            .typography
            .lineHeight
            .bodySmall,
      );
    });

    testAtTwoHours('says what the version did, who wrote it and when, and '
        'marks the change in its text', (
      tester,
    ) async {
      await openHistory(tester);
      await openVersion(tester, 'version-2');

      expect(find.text('1 paragraph rewritten'), findsOneWidget);
      expect(
        openVersionLine(tester),
        'Written by a model that was not recorded · $writtenAt',
      );
      final line = tester
          .widget<DocumentLinesView>(find.byType(DocumentLinesView))
          .lines
          .single;
      expect(line.isChanged, isTrue);
      expect(line.source, 'The second draft.');
    });

    testAtTwoHours('back returns to the list, and another version can be '
        'opened from it', (tester) async {
      await openHistory(tester);
      await openVersion(tester, 'version-1');

      await tester.tap(find.byKey(TaskDocumentHistoryKeys.back));
      await settle(tester);

      expect(find.text('The first draft.'), findsNothing);
      expect(
        find.byKey(TaskDocumentHistoryKeys.row('version-1')),
        findsOneWidget,
      );
      expect(find.byType(TaskDocumentHistory), findsOneWidget);
      expect(find.byKey(TaskDocumentHistoryKeys.restore), findsNothing);

      await openVersion(tester, 'version-2');
      expect(secondDraft, findsOneWidget);
      expect(openVersionLine(tester), startsWith('Written by a model'));
    });

    testAtTwoHours("the way back is in the sheet's own bar, opposite its "
        'close, under the platform tooltip', (tester) async {
      await openHistory(tester);
      await openVersion(tester, 'version-1');

      expect(
        find.descendant(
          of: find.byKey(TaskDocumentHistoryKeys.back),
          matching: find.byTooltip('Back'),
        ),
        findsOneWidget,
      );
      // Not in the content, where it would scroll away with the text.
      expect(
        find.descendant(
          of: find.byType(TaskDocumentHistory),
          matching: find.byTooltip('Back'),
        ),
        findsNothing,
      );
      final back = tester.getRect(find.byKey(TaskDocumentHistoryKeys.back));
      final title = tester.getRect(find.text('Versions'));
      expect(back.right, lessThan(title.left));
      expect(back.center.dy, moreOrLessEquals(title.center.dy, epsilon: 8));
    });

    testAtTwoHours("the version's line and its text share one leading edge", (
      tester,
    ) async {
      await openHistory(tester);
      await openVersion(tester, 'version-1');

      expect(
        tester.getRect(find.byKey(TaskDocumentHistoryKeys.author)).left,
        moreOrLessEquals(
          tester.getRect(find.text('The first draft.')).left,
          epsilon: 1,
        ),
      );
    });

    testAtTwoHours("the system's back steps to the list instead of closing "
        'the sheet', (tester) async {
      await openHistory(tester);
      await openVersion(tester, 'version-1');

      await tester.binding.handlePopRoute();
      await settle(tester);

      expect(find.text('The first draft.'), findsNothing);
      expect(find.byType(TaskDocumentHistory), findsOneWidget);
      expect(
        find.byKey(TaskDocumentHistoryKeys.row('version-1')),
        findsOneWidget,
      );
    });

    testAtTwoHours("from the list, the system's back closes the sheet", (
      tester,
    ) async {
      await openHistory(tester);
      await openVersion(tester, 'version-1');
      await tester.binding.handlePopRoute();
      await settle(tester);

      await tester.binding.handlePopRoute();
      await settle(tester);

      expect(find.byType(TaskDocumentHistory), findsNothing);
      expect(find.text('open'), findsOneWidget);
    });

    testAtTwoHours('a version that goes away while open gives its place '
        'back to the list', (tester) async {
      await openHistory(tester);
      await openVersion(tester, 'version-1');
      final container = ProviderScope.containerOf(
        tester.element(find.byType(TaskDocumentHistory)),
      );

      listed = [v2];
      container.invalidate(taskDocumentVersionsProvider(key));
      await settle(tester);
      // One more frame: the sheet's bar hears that nothing is open now.
      await tester.pump();

      expect(find.text('The first draft.'), findsNothing);
      expect(find.byKey(TaskDocumentHistoryKeys.back), findsNothing);
      // Its actions leave the bar with it.
      expect(find.byKey(TaskDocumentHistoryKeys.restore), findsNothing);
      expect(
        find.byKey(TaskDocumentHistoryKeys.row('version-2')),
        findsOneWidget,
      );
      expect(
        find.byKey(TaskDocumentHistoryKeys.row('version-1')),
        findsNothing,
      );
    });

    testAtTwoHours('a version that joins the list while another is open '
        'leaves the open one on screen', (tester) async {
      await openHistory(tester);
      await openVersion(tester, 'version-1');
      final container = ProviderScope.containerOf(
        tester.element(find.byType(TaskDocumentHistory)),
      );

      listed = [
        taskDocumentVersionEntry(
          number: 3,
          id: 'version-3',
          documentId: 'doc-brief',
          markdown: 'The third draft.',
        ),
        v2,
        v1,
      ];
      container.invalidate(taskDocumentVersionsProvider(key));
      await settle(tester);

      expect(find.text('The first draft.'), findsOneWidget);
      expect(openVersionLine(tester), startsWith('Written by you'));
    });
  });

  group('scrolling', () {
    /// Thirty versions, each long enough to scroll, in a short window.
    Future<void> openLongHistory(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(400, 500)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      listed = [
        for (var n = 30; n >= 1; n--)
          taskDocumentVersionEntry(
            number: n,
            id: 'version-$n',
            documentId: 'doc-brief',
            baseVersionId: n == 1 ? null : 'version-${n - 1}',
            markdown: [
              'Draft $n opens here.',
              for (var line = 0; line < 30; line++) 'Line $line of draft $n.',
            ].join('\n\n'),
          ),
      ];
      await openHistory(
        tester,
        shown: taskDocumentEntry(
          clock: {'a': 1},
          id: 'doc-brief',
          current: taskDocumentRef(30),
        ),
      );
    }

    ScrollPosition position(WidgetTester tester) => Scrollable.of(
      tester.element(find.byType(TaskDocumentHistory)),
    ).position;

    /// Scrolls the list until the row of version [n] is on screen.
    Future<void> scrollToRow(WidgetTester tester, int n) async {
      await tester.scrollUntilVisible(
        find.byKey(TaskDocumentHistoryKeys.row('version-$n')),
        200,
        scrollable: find
            .ancestor(
              of: find.byType(TaskDocumentHistory),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await settle(tester);
    }

    testAtTwoHours('a version opened from far down the list starts at its '
        'top, under its version line', (tester) async {
      await openLongHistory(tester);
      await scrollToRow(tester, 3);
      expect(position(tester).pixels, greaterThan(0));

      await openVersion(tester, 'version-3');

      expect(position(tester).pixels, 0);
      expect(
        find.textContaining('opens here', findRichText: true).hitTestable(),
        findsOneWidget,
      );
      expect(
        find.byKey(TaskDocumentHistoryKeys.author).hitTestable(),
        findsOneWidget,
      );
    });

    testAtTwoHours('back returns the list to where it was left, not to the '
        "version's own scroll position", (tester) async {
      await openLongHistory(tester);
      await scrollToRow(tester, 3);
      final left = position(tester).pixels;
      await openVersion(tester, 'version-3');
      position(tester).jumpTo(position(tester).maxScrollExtent);
      await settle(tester);

      await tester.tap(find.byKey(TaskDocumentHistoryKeys.back));
      await settle(tester);
      await tester.pump();

      expect(position(tester).pixels, left);
      expect(
        find.byKey(TaskDocumentHistoryKeys.row('version-3')).hitTestable(),
        findsOneWidget,
      );
    });

    testAtTwoHours('a version opened from the top of the list leaves the '
        'list at its top on the way back', (tester) async {
      await openLongHistory(tester);
      await openVersion(tester, 'version-30');
      position(tester).jumpTo(position(tester).maxScrollExtent);
      await settle(tester);

      await tester.tap(find.byKey(TaskDocumentHistoryKeys.back));
      await settle(tester);
      await tester.pump();

      expect(position(tester).pixels, 0);
    });
  });

  group('outside a scrolling sheet', () {
    late ValueNotifier<String?> open;

    /// The history on its own, in a column that does not scroll.
    Future<void> pumpAlone(WidgetTester tester) async {
      open = ValueNotifier<String?>(null);
      addTearDown(open.dispose);
      await tester.pumpWidget(
        makeTestableWidgetNoScroll(
          Material(
            child: Column(
              children: [TaskDocumentHistory(documentKey: key, open: open)],
            ),
          ),
          overrides: [
            taskDocumentRepositoryProvider.overrideWithValue(repository),
            taskDocumentProvider(key).overrideWith((ref) => document),
            taskDocumentVersionsProvider(
              key,
            ).overrideWith((ref) async => listed),
          ],
        ),
      );
      await settle(tester);
    }

    testAtTwoHours('opening a version and going back work with nothing to '
        'scroll', (tester) async {
      await pumpAlone(tester);

      open.value = 'version-1';
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('The first draft.'), findsOneWidget);

      open.value = null;
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(
        find.byKey(TaskDocumentHistoryKeys.row('version-1')),
        findsOneWidget,
      );
    });

    testAtTwoHours('the open version can change straight to another', (
      tester,
    ) async {
      await pumpAlone(tester);
      open.value = 'version-1';
      await settle(tester);

      open.value = 'version-2';
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(secondDraft, findsOneWidget);
      expect(find.text('The first draft.'), findsNothing);
    });
  });

  group('the pinned actions', () {
    testAtTwoHours('an older version written over another has Restore, the '
        'filled button under the undo mark, and a quiet Show side by side', (
      tester,
    ) async {
      final v3 = taskDocumentVersionEntry(
        number: 3,
        id: 'version-3',
        documentId: 'doc-brief',
        baseVersionId: 'version-2',
        markdown: 'The third draft.',
      );
      listed = [v3, v2, v1];
      await openHistory(
        tester,
        isWide: true,
        shown: taskDocumentEntry(
          clock: {'a': 1},
          id: 'doc-brief',
          current: v3.ref,
        ),
      );
      await openVersion(tester, 'version-2');

      final restore = button(tester, TaskDocumentHistoryKeys.restore);
      expect(restore.label, 'Go back to this version');
      expect(restore.variant, DesignSystemButtonVariant.primary);
      expect(restore.leadingIcon, LottiIcons.undo);
      final review = button(tester, TaskDocumentHistoryKeys.review);
      expect(review.variant, DesignSystemButtonVariant.tertiary);
      // A chevron: it leads somewhere. The compare mark means "rewritten".
      expect(review.trailingIcon, LottiIcons.chevronRight);
      expect(review.leadingIcon, isNull);
      // Review leads, Restore ends the bar.
      expect(
        tester.getCenter(find.byKey(TaskDocumentHistoryKeys.review)).dx,
        lessThan(
          tester.getCenter(find.byKey(TaskDocumentHistoryKeys.restore)).dx,
        ),
      );
    });

    testAtTwoHours("they sit in the sheet's action bar, under the "
        "version's text, not at its end", (tester) async {
      await openHistory(tester);
      await openVersion(tester, 'version-1');

      expect(
        find.ancestor(
          of: find.byKey(TaskDocumentHistoryKeys.restore),
          matching: find.byType(DesignSystemModalActionBar),
        ),
        findsOneWidget,
      );
      expect(
        find.ancestor(
          of: find.byKey(TaskDocumentHistoryKeys.restore),
          matching: find.byType(TaskDocumentHistory),
        ),
        findsNothing,
      );
      expect(
        tester.getTopLeft(find.byKey(TaskDocumentHistoryKeys.restore)).dy,
        greaterThan(tester.getBottomLeft(find.text('The first draft.')).dy),
      );
    });

    testAtTwoHours('a first version that is not current has Restore alone', (
      tester,
    ) async {
      await openHistory(tester);
      await openVersion(tester, 'version-1');

      expect(find.byKey(TaskDocumentHistoryKeys.restore), findsOneWidget);
      expect(find.byKey(TaskDocumentHistoryKeys.review), findsNothing);
    });

    testAtTwoHours('the current version, written over another, has Review '
        'changes alone', (tester) async {
      await openHistory(tester, isWide: true);
      await openVersion(tester, 'version-2');

      expect(find.byKey(TaskDocumentHistoryKeys.review), findsOneWidget);
      expect(find.byKey(TaskDocumentHistoryKeys.restore), findsNothing);
    });

    testAtTwoHours('a window without the room for two columns offers no side '
        'by side: the text has the changes marked', (tester) async {
      await openHistory(tester);
      await openVersion(tester, 'version-2');

      expect(find.byKey(TaskDocumentHistoryKeys.review), findsNothing);
      expect(find.byType(DocumentLinesView), findsOneWidget);
    });

    testAtTwoHours('a first version that is also the current one has '
        'nothing to restore or compare: its row does not open, and shows '
        'no chevron', (tester) async {
      listed = [v1];
      await openHistory(
        tester,
        shown: taskDocumentEntry(
          clock: {'a': 1},
          id: 'doc-brief',
          current: v1.ref,
        ),
      );

      final row = find.byKey(TaskDocumentHistoryKeys.row('version-1'));
      expect(
        find.descendant(
          of: row,
          matching: find.byIcon(LottiIcons.chevronRight),
        ),
        findsNothing,
      );
      await tester.tap(row);
      await settle(tester);

      expect(find.text('The first draft.'), findsNothing);
      expect(row, findsOneWidget);
      expect(find.byType(DesignSystemModalActionBar), findsNothing);
    });

    testAtTwoHours('every row that opens carries a chevron', (tester) async {
      await openHistory(tester);

      for (final id in ['version-1', 'version-2']) {
        expect(
          find.descendant(
            of: find.byKey(TaskDocumentHistoryKeys.row(id)),
            matching: find.byIcon(LottiIcons.chevronRight),
          ),
          findsOneWidget,
        );
      }
    });

    testAtTwoHours('the text ends clear of the bar: room is kept under it '
        'for exactly the bar', (tester) async {
      await openHistory(tester);
      await openVersion(tester, 'version-1');
      await settle(tester);

      final bar = tester.getRect(find.byType(DesignSystemModalActionBar));
      expect(
        tester.getRect(find.text('The first draft.')).bottom,
        lessThanOrEqualTo(bar.top),
      );
    });
  });

  group('Show side by side', () {
    testAtTwoHours('a first version has nothing to compare with', (
      tester,
    ) async {
      await openHistory(tester);
      await openVersion(tester, 'version-1');

      expect(find.byKey(TaskDocumentHistoryKeys.review), findsNothing);
    });

    testAtTwoHours('a version written over another opens its review on the '
        'page', (tester) async {
      await openHistory(tester, isWide: true);
      await openVersion(tester, 'version-2');
      final container = ProviderScope.containerOf(
        tester.element(find.byType(TaskDocumentHistory)),
      );

      await tester.tap(find.byKey(TaskDocumentHistoryKeys.review));
      await settle(tester);

      expect(container.read(documentReviewOpenProvider('task-1')), (
        taskId: 'task-1',
        documentId: 'doc-brief',
        versionId: 'version-2',
      ));
    });

    testAtTwoHours('closes the History sheet in one step, onto what opened '
        'it', (tester) async {
      await openHistory(tester, isWide: true);
      await openVersion(tester, 'version-2');

      await tester.tap(find.byKey(TaskDocumentHistoryKeys.review));
      await settle(tester);

      expect(find.byType(TaskDocumentHistory), findsNothing);
      expect(secondDraft, findsNothing);
      // The launcher under the sheet is still there: one pop, not two.
      expect(find.text('open'), findsOneWidget);
    });
  });

  group('Restore', () {
    Future<void> restore(WidgetTester tester) async {
      await tester.tap(find.byKey(TaskDocumentHistoryKeys.restore));
      await tester.pump();
    }

    testAtTwoHours('the version the document shows offers no restore', (
      tester,
    ) async {
      await openHistory(tester);
      await openVersion(tester, 'version-2');

      expect(secondDraft, findsOneWidget);
      expect(find.byKey(TaskDocumentHistoryKeys.restore), findsNothing);
    });

    testAtTwoHours('an older version is written over the version on show', (
      tester,
    ) async {
      await openHistory(tester);
      await openVersion(tester, 'version-1');

      await restore(tester);

      verify(
        () => repository.restore(
          versionId: 'version-1',
          baseVersionId: 'version-2',
        ),
      ).called(1);
      await tester.pump(const Duration(seconds: 4));
    });

    testAtTwoHours('a restore of a document that is gone names no version '
        'to write over', (tester) async {
      await openHistory(tester, documentGone: true);
      await openVersion(tester, 'version-1');

      await restore(tester);

      verify(
        () => repository.restore(
          versionId: 'version-1',
          baseVersionId: null,
        ),
      ).called(1);
      await tester.pump(const Duration(seconds: 4));
    });

    testAtTwoHours('a restore that was written says so and closes the sheet '
        'in one step, onto what opened it', (tester) async {
      await openHistory(tester);
      await openVersion(tester, 'version-1');

      await restore(tester);
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Version restored'), findsWidgets);
      expect(find.byType(TaskDocumentHistory), findsNothing);
      expect(find.text('open'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
    });

    testAtTwoHours('a restore refused because a newer version arrived says '
        'so and keeps the version open', (tester) async {
      stubRestore(TaskDocumentWriteStatus.stale);
      await openHistory(tester);
      await openVersion(tester, 'version-1');

      await restore(tester);

      expect(
        find.text(
          'A newer version arrived meanwhile. Look at it, then restore again.',
        ),
        findsWidgets,
      );
      expect(find.text('The first draft.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
    });

    for (final status in [
      TaskDocumentWriteStatus.missing,
      TaskDocumentWriteStatus.failed,
    ]) {
      testAtTwoHours('a restore that comes back ${status.name} says to try '
          'again and keeps the version open', (tester) async {
        stubRestore(status);
        await openHistory(tester);
        await openVersion(tester, 'version-1');

        await restore(tester);

        expect(
          find.text("That didn't save — please try again."),
          findsWidgets,
        );
        expect(find.text('The first draft.'), findsOneWidget);
        await tester.pump(const Duration(seconds: 4));
      });
    }

    /// Starts a restore of the open version that [pending] finishes.
    Future<Completer<TaskDocumentWriteResult>> startSlowRestore(
      WidgetTester tester,
    ) async {
      final pending = Completer<TaskDocumentWriteResult>();
      when(
        () => repository.restore(
          versionId: any(named: 'versionId'),
          baseVersionId: any(named: 'baseVersionId'),
        ),
      ).thenAnswer((_) => pending.future);
      await restore(tester);
      return pending;
    }

    const written = (status: TaskDocumentWriteStatus.written, version: null);

    testAtTwoHours('a restore that finishes after the user opened another '
        'version says so, and leaves that version open', (tester) async {
      final v3 = taskDocumentVersionEntry(
        number: 3,
        id: 'version-3',
        documentId: 'doc-brief',
        baseVersionId: 'version-2',
        markdown: 'The third draft.',
      );
      listed = [v3, v2, v1];
      await openHistory(
        tester,
        shown: taskDocumentEntry(
          clock: {'a': 1},
          id: 'doc-brief',
          current: v3.ref,
        ),
      );
      await openVersion(tester, 'version-1');
      final pending = await startSlowRestore(tester);

      await tester.tap(find.byKey(TaskDocumentHistoryKeys.back));
      await settle(tester);
      await openVersion(tester, 'version-2');
      pending.complete(written);
      await settle(tester);

      expect(find.text('Version restored'), findsWidgets);
      expect(find.byType(TaskDocumentHistory), findsOneWidget);
      expect(secondDraft, findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });

    testAtTwoHours('a restore that finishes after the user went back to '
        'the list says so, and leaves the list open', (tester) async {
      await openHistory(tester);
      await openVersion(tester, 'version-1');
      final pending = await startSlowRestore(tester);

      await tester.tap(find.byKey(TaskDocumentHistoryKeys.back));
      await settle(tester);
      pending.complete(written);
      await settle(tester);

      expect(find.text('Version restored'), findsWidgets);
      expect(find.byType(TaskDocumentHistory), findsOneWidget);
      expect(
        find.byKey(TaskDocumentHistoryKeys.row('version-1')),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 5));
    });

    testAtTwoHours('a sheet closed while the restore runs still says how '
        'it went, and closes nothing more', (tester) async {
      final pending = Completer<TaskDocumentWriteResult>();
      when(
        () => repository.restore(
          versionId: any(named: 'versionId'),
          baseVersionId: any(named: 'baseVersionId'),
        ),
      ).thenAnswer((_) => pending.future);
      await openHistory(tester);
      await openVersion(tester, 'version-1');
      await restore(tester);

      Navigator.of(tester.element(find.text('The first draft.'))).pop();
      await settle(tester);
      pending.complete((
        status: TaskDocumentWriteStatus.written,
        version: null,
      ));
      await settle(tester);

      expect(find.text('Version restored'), findsOneWidget);
      // What opened the sheet is still there: nothing under it was popped.
      expect(find.text('open'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });
  });
}
