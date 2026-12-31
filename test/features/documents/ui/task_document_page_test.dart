import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/task_document_merge.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/query/query_chat_controller.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/summary_read_aloud_button.dart';
import 'package:lotti/features/agents/ui/query/query_companion.dart';
import 'package:lotti/features/ai/ui/widgets/model_choice.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/chat_input/design_system_chat_input.dart';
import 'package:lotti/features/design_system/components/context_menus/design_system_context_menu_button.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/state/document_editing.dart';
import 'package:lotti/features/documents/state/document_review_providers.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_history.dart';
import 'package:lotti/features/documents/ui/task_document_page.dart';
import 'package:lotti/features/documents/ui/task_documents_section.dart';
import 'package:lotti/features/documents/ui/widgets/document_ask_bar.dart';
import 'package:lotti/features/documents/ui/widgets/document_edit_view.dart';
import 'package:lotti/features/documents/ui/widgets/document_lines_view.dart';
import 'package:lotti/features/documents/ui/widgets/document_review_view.dart';
import 'package:lotti/features/journal/ui/pages/entry_details_page.dart';
import 'package:lotti/features/journal/ui/widgets/editor/editor_styles.dart';
import 'package:lotti/features/tts/state/tts_audio_player.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/features/tts/state/tts_model_repository.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/widgets/app_bar/title_app_bar.dart' show BackWidget;
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../classes/task_document_fixtures.dart';
import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_helper.dart';
import '../../../test_utils/screenshot_harness.dart';
import '../../../widget_test_utils.dart';
import '../../tts/test_utils.dart';
import 'document_flow_bench.dart';

void main() {
  setUpAll(() async {
    registerAllFallbackValues();
    // The bar and the notice are asserted by width, so the fonts are the
    // ones that ship — whichever test file ran before this one.
    await loadAppFonts();
  });

  const key = (taskId: 'task-1', documentId: 'doc-brief');
  late MockTaskDocumentRepository repository;

  final first = taskDocumentVersionEntry(
    id: 'version-1',
    documentId: 'doc-brief',
    markdown: '# Launch brief\n\nAll 36 penguins present.',
  );
  // The agent's version, written over the first.
  final version = taskDocumentVersionEntry(
    number: 2,
    id: 'version-2',
    documentId: 'doc-brief',
    markdown: '# Launch brief\n\nAll 37 penguins present.',
    author: TaskDocumentAuthor.agent,
    baseVersionId: 'version-1',
  );
  final document = taskDocumentEntry(
    clock: {'a': 1},
    id: 'doc-brief',
    title: 'Launch brief for Mission Control',
    current: version.ref,
  );
  final empty = taskDocumentEntry(
    clock: {'a': 1},
    id: 'doc-brief',
    title: 'Roll-call summary',
  );

  setUp(() {
    repository = MockTaskDocumentRepository();
    when(() => repository.delete(any())).thenAnswer((_) async => true);
    when(() => repository.document(any())).thenAnswer((_) async => document);
    when(
      () => repository.currentVersion(document),
    ).thenAnswer((_) async => version);
    when(() => repository.version(any())).thenAnswer((_) async => null);
    when(
      () => repository.version('version-1'),
    ).thenAnswer((_) async => first);
    when(
      () => repository.version('version-2'),
    ).thenAnswer((_) async => version);
  });

  Future<void> pump(
    WidgetTester tester, {
    TaskDocumentEntry? shown,
    bool gone = false,
    bool loading = false,
    VoidCallback? onClose,
    bool chat = false,
    DocumentReviewKey? initialReview,
    VoidCallback? onInitialReviewOpened,
    TaskDocumentVersionEntry? current,
    bool pushed = false,
    double? width,
    double? paneWidth,
    Locale? locale,
    double? textScale,
    bool beside = false,
  }) async {
    if (textScale != null) {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }
    if (width != null) {
      tester.view
        ..physicalSize = Size(width, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    final doc = gone || loading ? null : (shown ?? document);
    final Widget document0 = TaskDocumentPage(
      taskId: key.taskId,
      documentId: key.documentId,
      onClose: onClose,
      isBesideTask: beside,
      initialReview: initialReview,
      onInitialReviewOpened: onInitialReviewOpened,
    );
    // A pane: the page narrower than the window it is in, as beside the
    // desktop task list.
    final page = paneWidth == null
        ? document0
        : Align(
            alignment: Alignment.centerRight,
            child: SizedBox(width: paneWidth, child: document0),
          );
    await withClock(
      Clock.fixed(taskDocFixtureEpoch.add(const Duration(hours: 2))),
      () async {
        await tester.pumpWidget(
          makeTestableWidgetNoScroll(
            // Pushed: a launcher under the page, which it was pushed from.
            pushed
                ? Builder(
                    builder: (context) => TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => page),
                      ),
                      child: const Text('Open the document'),
                    ),
                  )
                : page,
            locale: locale,
            overrides: [
              taskDocumentRepositoryProvider.overrideWithValue(repository),
              taskDocumentProvider(key).overrideWith((ref) => doc),
              taskDocumentGoneProvider(key).overrideWith((ref) => gone),
              taskDocumentCurrentVersionProvider(key).overrideWith(
                (ref) async =>
                    doc?.data.current == null ? null : (current ?? version),
              ),
              taskDocumentVersionsProvider(key).overrideWith(
                (ref) async => [version],
              ),
              taskDocumentAuthorsProvider(key).overrideWith(
                (ref) async => (
                  isWrittenByUser: false,
                  writer: (name: 'GLM 5', runsOnThisDevice: false),
                  isChangedByModel: false,
                  changer: null,
                  isEditedByUser: false,
                  stayedOnThisDevice: false,
                ),
              ),
              queryChatEnabledProvider.overrideWithValue(chat),
            ],
          ),
        );
        await tester.pump();
      },
    );
  }

  /// Opens the rest of what can be done with the document.
  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(find.byKey(TaskDocumentPageKeys.menu));
    await tester.pumpAndSettle();
  }

  Future<void> tapInMenu(WidgetTester tester, Key action) async {
    await openMenu(tester);
    await tester.tap(find.byKey(action));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'shows the title, who the document is from and its rendered text',
    (tester) async {
      await pump(tester);

      expect(find.text('Launch brief for Mission Control'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(TaskDocumentPageKeys.byline),
          matching: find.text(
            'Written by GLM 5 · 2\u00a0h\u00a0ago',
          ),
        ),
        findsOneWidget,
      );
      expect(find.text('All 37 penguins present.'), findsOneWidget);
    },
  );

  testWidgets(
    'a document with no text yet says so, and has nothing to copy or look '
    'back on',
    (tester) async {
      await pump(tester, shown: empty);

      expect(find.text('No text yet'), findsOneWidget);
      expect(find.byKey(TaskDocumentPageKeys.byline), findsNothing);
      expect(find.byKey(TaskDocumentPageKeys.edit), findsOneWidget);
      await openMenu(tester);
      expect(find.byKey(TaskDocumentPageKeys.copyMarkdown), findsNothing);
      expect(find.byKey(TaskDocumentPageKeys.history), findsNothing);
      expect(find.byKey(TaskDocumentPageKeys.delete), findsOneWidget);
    },
  );

  testWidgets('a document deleted while open says so', (tester) async {
    await pump(tester, gone: true);

    expect(find.text('This document was deleted.'), findsOneWidget);
    expect(find.byKey(TaskDocumentPageKeys.edit), findsNothing);
  });

  testWidgets('a document not read yet is not called deleted: the page '
      'shows nothing of it until it is', (tester) async {
    await pump(tester, loading: true);

    expect(find.text('This document was deleted.'), findsNothing);
    expect(find.byKey(TaskDocumentPageKeys.edit), findsNothing);
    expect(find.byType(BackWidget), findsOneWidget);
  });

  testWidgets('Copy as Markdown puts the text on the clipboard as it is '
      'stored, Copy text without its signs', (tester) async {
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
    final asking = version.copyWith(
      data: version.data.copyWith(
        markdown: '## Count\n\n> [!question] Who counts the **chicks**?',
      ),
    );
    await pump(tester, current: asking);

    await tapInMenu(tester, TaskDocumentPageKeys.copyMarkdown);
    await tapInMenu(tester, TaskDocumentPageKeys.copyText);

    expect(copied.first, asking.data.markdown);
    expect(copied.last, contains('Who counts the chicks?'));
    expect(copied.last, isNot(contains('[!question]')));
    expect(copied.last, isNot(contains('#')));
    await tester.pump(const Duration(seconds: 3));
  });

  for (final (name, open) in <(String, Future<void> Function(WidgetTester))>[
    (
      'who the document is from',
      (tester) => tester.tap(find.byKey(TaskDocumentPageKeys.byline)),
    ),
    (
      'Versions in the menu',
      (tester) => tapInMenu(tester, TaskDocumentPageKeys.history),
    ),
  ]) {
    testWidgets('$name opens the versions', (tester) async {
      await pump(tester);

      await open(tester);
      await tester.pumpAndSettle();

      expect(find.byType(TaskDocumentHistory), findsOneWidget);
      expect(find.byKey(TaskDocumentHistoryKeys.current), findsOneWidget);
    });
  }

  testWidgets(
    'Delete asks first; confirmed, it deletes the document and leaves the '
    'page',
    (tester) async {
      var closed = 0;
      await pump(tester, onClose: () => closed++);

      await tapInMenu(tester, TaskDocumentPageKeys.delete);
      expect(find.byKey(confirmationModalKey), findsOneWidget);
      expect(find.text('Delete this document?'), findsOneWidget);

      await tester.tap(find.text('Delete').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      verify(() => repository.delete('doc-brief')).called(1);
      expect(closed, 1);
    },
  );

  testWidgets('a delete that did not work stays on the page and says so', (
    tester,
  ) async {
    when(() => repository.delete(any())).thenAnswer((_) async => false);
    var closed = 0;
    await pump(tester, onClose: () => closed++);

    await tapInMenu(tester, TaskDocumentPageKeys.delete);
    await tester.tap(find.text('Delete').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(closed, 0);
    expect(
      find.text("Couldn't delete the entry — try again"),
      findsOneWidget,
    );
  });

  testWidgets('pushed without onClose, a confirmed delete pops back to '
      'where the page was opened from', (tester) async {
    await pump(tester, pushed: true);
    await tester.tap(find.text('Open the document'));
    await tester.pumpAndSettle();

    await tapInMenu(tester, TaskDocumentPageKeys.delete);
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();

    verify(() => repository.delete('doc-brief')).called(1);
    expect(find.byType(TaskDocumentPage), findsNothing);
    expect(find.text('Open the document'), findsOneWidget);
  });

  testWidgets('Delete cancelled deletes nothing and stays', (tester) async {
    var closed = 0;
    await pump(tester, onClose: () => closed++);

    await tapInMenu(tester, TaskDocumentPageKeys.delete);
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    verifyNever(() => repository.delete(any()));
    expect(closed, 0);
  });

  testWidgets('the back arrow leaves through onClose when given', (
    tester,
  ) async {
    var closed = 0;
    await pump(tester, onClose: () => closed++);

    await tester.tap(find.byType(BackWidget));
    await tester.pump();

    expect(closed, 1);
  });

  testWidgets('pushed without onClose, the back arrow pops back to where it '
      'was opened from', (tester) async {
    await pump(tester, pushed: true);
    await tester.tap(find.text('Open the document'));
    await tester.pumpAndSettle();
    expect(find.byType(TaskDocumentPage), findsOneWidget);

    await tester.tap(find.byType(BackWidget));
    await tester.pumpAndSettle();

    expect(find.byType(TaskDocumentPage), findsNothing);
    expect(find.text('Open the document'), findsOneWidget);
  });

  testWidgets("the task's chat opens an entry as its details page, without "
      'a back button of its own', (tester) async {
    await pump(tester, chat: true);

    final entry = tester
        .widget<QueryCompanion>(find.byType(QueryCompanion))
        .entryViewBuilder('entry-7');

    expect(entry, isA<EntryDetailsPage>());
    expect((entry as EntryDetailsPage).itemId, 'entry-7');
    expect(entry.showBackButton, isFalse);
  });

  testWidgets("the page sits inside its task's chat companion, so a chat "
      'opened on the task page stays beside the document', (tester) async {
    await pump(tester, chat: true);
    const scope = QueryScope(kind: QueryScopeKind.task, id: 'task-1');
    final companion = find.byWidgetPredicate(
      (widget) => widget is QueryCompanion && widget.scope == scope,
    );
    expect(companion, findsOneWidget);
    expect(
      find.descendant(
        of: companion,
        matching: find.byKey(TaskDocumentPageKeys.edit),
      ),
      findsOneWidget,
    );
  });

  group("the text is set as a text entry in the task's timeline", () {
    final described = version.copyWith(
      data: version.data.copyWith(
        markdown:
            '# Roll-call\n\nAll 37 penguins present.\n\n'
            '## Next steps\n\n### Heaters\n\n- Check the ice floe',
      ),
    );

    /// The style [words] are painted in, whichever span of a text holds them.
    TextStyle styleOf(WidgetTester tester, String words) {
      TextStyle? found;
      for (final text in tester.widgetList<RichText>(find.byType(RichText))) {
        void visit(InlineSpan span, TextStyle inherited) {
          if (span is! TextSpan) return;
          final style = inherited.merge(span.style);
          if (span.text?.contains(words) ?? false) found ??= style;
          for (final child in span.children ?? const <InlineSpan>[]) {
            visit(child, style);
          }
        }

        visit(text.text, const TextStyle());
      }
      return found!;
    }

    testWidgets(
      'its body in the timeline style, its headings a step above it',
      (
        tester,
      ) async {
        await pump(tester, current: described);
        await tester.pump();

        final context = tester.element(find.byType(TaskDocumentPage));
        final timeline = customEditorStyles(
          themeData: Theme.of(context),
          tokens: context.designTokens,
        );
        final entry = timeline.paragraph!.style;
        for (final words in [
          'All 37 penguins present.',
          'Check the ice floe',
        ]) {
          final style = styleOf(tester, words);
          expect(style.fontSize, entry.fontSize, reason: words);
          expect(style.height, entry.height, reason: words);
          expect(
            style.color,
            context.designTokens.colors.text.highEmphasis,
            reason: words,
          );
        }

        final h1 = styleOf(tester, 'Roll-call').fontSize!;
        final h2 = styleOf(tester, 'Next steps').fontSize!;
        final h3 = styleOf(tester, 'Heaters');
        expect(h1, greaterThan(h2));
        expect(h2, greaterThan(entry.fontSize!));
        expect(h3.fontSize, entry.fontSize);
        expect(h3.fontWeight!.value, greaterThan(entry.fontWeight!.value));
      },
    );
  });

  group('the bar', () {
    const actions = [TaskDocumentPageKeys.edit, TaskDocumentPageKeys.menu];

    testWidgets('holds the way back and the actions in one row, above the '
        'title', (tester) async {
      await pump(tester);

      final back = tester.getCenter(find.byType(BackWidget)).dy;
      final title = tester.getTopLeft(
        find.text('Launch brief for Mission Control'),
      );
      for (final action in actions) {
        final rect = tester.getRect(find.byKey(action));
        expect(rect.center.dy, moreOrLessEquals(back, epsilon: 1));
        expect(rect.bottom, lessThanOrEqualTo(title.dy));
      }
    });

    testWidgets('on a wide pane the actions end on the trailing edge of the '
        'reading measure, over the text, not in the far corner', (
      tester,
    ) async {
      await pump(tester, width: 1400);

      expect(
        tester.getRect(find.byKey(TaskDocumentPageKeys.menu)).right,
        moreOrLessEquals((1400 + kProseMeasureWidth) / 2, epsilon: 1),
      );
      // The way back stays on the pane's own leading edge.
      expect(
        tester.getRect(find.byType(BackWidget)).right,
        lessThan((1400 - kProseMeasureWidth) / 2),
      );
    });

    testWidgets('copying has an icon of its own where there is room, and is in '
        'the menu where the pane is narrow, whatever the window', (
      tester,
    ) async {
      await pump(tester, width: 1400, paneWidth: kPageHeaderFoldWidth);
      expect(find.byKey(TaskDocumentPageKeys.copy), findsOneWidget);

      await pump(tester, width: 1400, paneWidth: kPageHeaderFoldWidth - 1);
      expect(find.byKey(TaskDocumentPageKeys.copy), findsNothing);
      await openMenu(tester);
      expect(find.byKey(TaskDocumentPageKeys.copyMarkdown), findsOneWidget);
    });

    testWidgets('Delete is the last in the menu, in the colour of a loss', (
      tester,
    ) async {
      await pump(tester);
      await openMenu(tester);

      final items = tester
          .widget<DesignSystemContextMenuButton>(
            find.byKey(TaskDocumentPageKeys.menu),
          )
          .items;
      expect(items.last.label, 'Delete');
      expect(items.last.isDestructive, isTrue);
      expect(items.where((item) => item.isDestructive), hasLength(1));
    });

    for (final (name, width, scale, locale) in const [
      ('a phone', 360.0, 1.0, 'en'),
      ('a 300 px pane with German labels', 300.0, 1.0, 'de'),
      ('a 300 px pane with enlarged text and German labels', 300.0, 1.5, 'de'),
      ('a 280 px pane at twice the text size', 280.0, 2.0, 'en'),
      ('a 200 px pane at three times the text size', 200.0, 3.0, 'en'),
    ]) {
      testWidgets('$name: the actions stay clear of the way back and inside '
          'the pane', (tester) async {
        await pump(
          tester,
          width: 1400,
          paneWidth: width,
          textScale: scale,
          locale: Locale(locale),
        );

        expect(tester.takeException(), isNull);
        final pane = tester.getRect(find.byType(TaskDocumentPage));
        final back = tester.getRect(find.byType(BackWidget));
        final edit = tester.getRect(find.byKey(TaskDocumentPageKeys.edit));
        final menu = tester.getRect(find.byKey(TaskDocumentPageKeys.menu));
        expect(edit.left, greaterThanOrEqualTo(back.right));
        expect(menu.right, lessThanOrEqualTo(pane.right));
        expect(edit.center.dy, moreOrLessEquals(back.center.dy, epsilon: 2));
      });
    }

    group('beside the task', () {
      final close = find.byKey(TaskDocumentPageKeys.close);

      testWidgets(
        'has a × after the actions in place of the way back, which closes '
        'the document',
        (tester) async {
          var closed = 0;
          await pump(
            tester,
            width: 1400,
            paneWidth: 632,
            beside: true,
            onClose: () => closed++,
          );

          expect(find.byType(BackWidget), findsNothing);
          expect(
            tester.widget<DesignSystemIconAction>(close).tooltip,
            'Close document',
          );
          expect(
            tester.getRect(close).left,
            greaterThanOrEqualTo(
              tester.getRect(find.byKey(TaskDocumentPageKeys.menu)).right,
            ),
          );
          await tester.tap(close);
          expect(closed, 1);
        },
      );

      testWidgets('at its narrowest, with enlarged text and German labels, '
          'keeps the × and every action inside the pane', (tester) async {
        await pump(
          tester,
          width: 1400,
          paneWidth: 440,
          beside: true,
          textScale: 1.5,
          locale: const Locale('de'),
        );

        expect(tester.takeException(), isNull);
        final pane = tester.getRect(find.byType(TaskDocumentPage));
        expect(tester.getRect(close).right, lessThanOrEqualTo(pane.right));
        expect(
          tester.getRect(find.byKey(TaskDocumentPageKeys.edit)).left,
          greaterThanOrEqualTo(pane.left),
        );
      });

      testWidgets('a document that is gone can still be closed', (
        tester,
      ) async {
        await pump(
          tester,
          width: 1400,
          paneWidth: 632,
          beside: true,
          gone: true,
        );

        final pane = tester.getRect(find.byType(TaskDocumentPage));
        expect(tester.getRect(close).center.dx, greaterThan(pane.right - 48));
        for (final action in actions) {
          expect(find.byKey(action), findsNothing);
        }
      });

      testWidgets('a review keeps its own way back', (tester) async {
        await pump(
          tester,
          width: 1400,
          beside: true,
          initialReview: (
            taskId: key.taskId,
            documentId: key.documentId,
            versionId: 'version-2',
          ),
        );
        await tester.pump();

        expect(close, findsNothing);
        expect(find.byType(BackWidget), findsOneWidget);
      });
    });

    for (final (state, gone, loading) in [
      ('a deleted document', true, false),
      ('a document not read yet', false, true),
    ]) {
      testWidgets('$state has the way back alone, and none of the actions', (
        tester,
      ) async {
        await pump(tester, gone: gone, loading: loading);

        expect(find.byType(BackWidget), findsOneWidget);
        for (final action in actions) {
          expect(find.byKey(action), findsNothing);
        }
      });
    }
  });

  group('reviewing a version', () {
    const reviewKey = (
      taskId: 'task-1',
      documentId: 'doc-brief',
      versionId: 'version-2',
    );

    testWidgets('while reviewing, the bar holds the way back and one '
        "labelled way out, and none of the document's actions", (
      tester,
    ) async {
      await pump(tester, initialReview: reviewKey);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(DocumentReviewView), findsOneWidget);
      expect(find.byType(BackWidget), findsOneWidget);
      final close = tester.widget<DesignSystemButton>(
        find.byKey(TaskDocumentPageKeys.closeReview),
      );
      expect(close.label, 'Close review');
      expect(close.variant, DesignSystemButtonVariant.tertiary);
      expect(find.text('Close review'), findsOneWidget);
      for (final action in [
        TaskDocumentPageKeys.edit,
        TaskDocumentPageKeys.menu,
      ]) {
        expect(find.byKey(action), findsNothing);
      }
    });

    for (final width in [1400.0, 360.0]) {
      testWidgets('Close review keeps its label in a ${width.toInt()} px '
          'pane, on the bar beside the way back', (tester) async {
        await pump(tester, initialReview: reviewKey, width: width);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(tester.takeException(), isNull);
        final close = tester.getRect(
          find.byKey(TaskDocumentPageKeys.closeReview),
        );
        final back = tester.getRect(find.byType(BackWidget));
        expect(close.center.dy, moreOrLessEquals(back.center.dy, epsilon: 1));
        expect(close.left, greaterThan(back.right));
        expect(close.right, lessThanOrEqualTo(width));
      });
    }

    testWidgets('on a wide pane Close review ends on the trailing edge of '
        "the review's column", (tester) async {
      await pump(tester, initialReview: reviewKey, width: 1400);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // The column is kDetailContentMaxWidth, centred in the pane.
      expect(
        tester.getRect(find.byKey(TaskDocumentPageKeys.closeReview)).right,
        moreOrLessEquals((1400 + kDetailContentMaxWidth) / 2, epsilon: 1),
      );
    });

    testWidgets('Close review returns to reading', (tester) async {
      await pump(tester, initialReview: reviewKey);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.byKey(TaskDocumentPageKeys.closeReview));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(DocumentReviewView), findsNothing);
      expect(find.byKey(TaskDocumentPageKeys.closeReview), findsNothing);
      expect(find.byKey(TaskDocumentPageKeys.edit), findsOneWidget);
    });

    testWidgets('a review left open on a document deleted meanwhile is '
        'over: the page says the document is gone, and the review is '
        'cleared', (tester) async {
      await pump(tester, gone: true);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(TaskDocumentPage)),
      );
      container
          .read(documentReviewOpenProvider('task-1').notifier)
          .open(reviewKey);
      await tester.pump();
      await tester.pump();

      expect(find.byType(DocumentReviewView), findsNothing);
      expect(find.text('This document was deleted.'), findsOneWidget);
      expect(container.read(documentReviewOpenProvider('task-1')), isNull);
    });

    testWidgets('a version handed in by the review route stays asked for '
        'while its document is still being read', (tester) async {
      await pump(tester, loading: true, initialReview: reviewKey);
      await tester.pump();
      await tester.pump();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(TaskDocumentPage)),
      );
      expect(container.read(documentReviewOpenProvider('task-1')), reviewKey);
      expect(find.text('This document was deleted.'), findsNothing);
    });

    testWidgets('a version handed in by the review route opens as the page '
        'appears, and the route hears so', (tester) async {
      var heard = 0;
      await pump(
        tester,
        initialReview: reviewKey,
        onInitialReviewOpened: () => heard++,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(DocumentReviewView), findsOneWidget);
      expect(heard, 1);
    });

    testWidgets('a version the review route asks for later, on a page '
        'already open, opens then', (tester) async {
      var heard = 0;
      await pump(tester, onInitialReviewOpened: () => heard++);
      expect(find.byType(DocumentReviewView), findsNothing);

      await pump(
        tester,
        initialReview: reviewKey,
        onInitialReviewOpened: () => heard++,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(DocumentReviewView), findsOneWidget);
      expect(heard, 1);
    });

    testWidgets("a version of another document is not this page's to open", (
      tester,
    ) async {
      var heard = 0;
      await pump(
        tester,
        initialReview: (
          taskId: 'task-1',
          documentId: 'doc-other',
          versionId: 'version-2',
        ),
        onInitialReviewOpened: () => heard++,
      );
      await tester.pump();

      expect(find.byType(DocumentReviewView), findsNothing);
      expect(heard, 0);
    });

    testWidgets('while reviewing, back closes the review onto the text '
        'instead of leaving the page', (tester) async {
      var left = 0;
      await pump(
        tester,
        initialReview: reviewKey,
        onClose: () => left++,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(DocumentReviewView), findsOneWidget);
      expect(
        tester.widget<PopScope<void>>(find.byType(PopScope<void>)).canPop,
        isFalse,
      );

      await tester.tap(find.byType(BackWidget));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(DocumentReviewView), findsNothing);
      expect(left, 0);
      expect(
        tester.widget<PopScope<void>>(find.byType(PopScope<void>)).canPop,
        isTrue,
      );
    });

    testWidgets('while reviewing, the system back closes the review too, and '
        'the page stays', (tester) async {
      var left = 0;
      await pump(
        tester,
        initialReview: reviewKey,
        onClose: () => left++,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(DocumentReviewView), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(DocumentReviewView), findsNothing);
      expect(find.byType(TaskDocumentPage), findsOneWidget);
      expect(left, 0);
    });

    testWidgets('back leaves the chat that lies over the review first, and '
        'then the review', (tester) async {
      await pump(tester, initialReview: reviewKey, chat: true, width: 390);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      const scope = QueryScope(kind: QueryScopeKind.task, id: 'task-1');
      final container = ProviderScope.containerOf(
        tester.element(find.byType(TaskDocumentPage)),
      );
      container.read(queryPaneOpenProvider(scope).notifier).open = true;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(container.read(queryPaneOpenProvider(scope)), isFalse);
      expect(find.byType(DocumentReviewView), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(DocumentReviewView), findsNothing);
      expect(find.byType(TaskDocumentPage), findsOneWidget);
    });
  });

  group('talked about and changed in place', () {
    late DocumentFlowBench bench;

    Future<void> show(
      WidgetTester tester,
      DocumentFlowBench shown, {
      Size size = const Size(402, 874),
    }) async {
      bench = shown;
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(bench.build(size: size));
      await tester.pumpAndSettle();
    }

    Finder marked() => find.byWidgetPredicate(
      (widget) =>
          widget is DocumentLinesView &&
          widget.lines.any((line) => line.isChanged),
    );

    testWidgets('a version that arrives while the page is open is marked in '
        'the text, with what it did and Undo, which takes it back', (
      tester,
    ) async {
      await show(tester, DocumentFlowBench());
      expect(marked(), findsNothing);
      expect(find.byKey(TaskDocumentPageKeys.change), findsNothing);

      bench.write(
        'letter',
        bench.versions['letter']!.last.data.markdown.replaceFirst(
          'Warm regards',
          'Kind regards',
        ),
        author: TaskDocumentAuthor.agent,
        changeSummary: 'It closes more formally.',
      );
      await tester.pumpAndSettle();

      expect(marked(), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(TaskDocumentPageKeys.change),
          matching: find.text('It closes more formally.'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(TaskDocumentPageKeys.undoChange));
      await tester.pumpAndSettle();

      final versions = bench.versions['letter']!;
      expect(versions, hasLength(3));
      expect(versions.last.data.markdown, versions.first.data.markdown);
      // Going back is not a change to look at.
      expect(marked(), findsNothing);
      expect(find.byKey(TaskDocumentPageKeys.change), findsNothing);
    });

    testWidgets('closing it takes the marks away and writes nothing', (
      tester,
    ) async {
      await show(tester, DocumentFlowBench(isChanged: true));
      bench.showChange(tester);
      await tester.pumpAndSettle();
      expect(marked(), findsOneWidget);

      await tester.tap(find.byKey(TaskDocumentPageKeys.dismissChange));
      await tester.pumpAndSettle();

      expect(marked(), findsNothing);
      expect(find.byKey(TaskDocumentPageKeys.change), findsNothing);
      expect(bench.versions['letter'], hasLength(2));
    });

    testWidgets('leaving the page lets go of the marks: it opens unmarked '
        'again', (tester) async {
      await show(
        tester,
        DocumentFlowBench(showsSection: true, isChanged: true),
      );
      final container = bench.container(tester);
      await tester.tap(find.byKey(TaskDocumentsSectionKeys.row('letter')));
      await tester.pumpAndSettle();
      bench.showChange(tester);
      await tester.pumpAndSettle();
      expect(marked(), findsOneWidget);

      await tester.tap(find.byType(BackWidget));
      await tester.pumpAndSettle();

      expect(container.read(documentChangeShownProvider), isNull);
      await tester.tap(find.byKey(TaskDocumentsSectionKeys.row('letter')));
      await tester.pumpAndSettle();
      expect(find.byType(DocumentLinesView), findsOneWidget);
      expect(marked(), findsNothing);
    });

    testWidgets("Decide opens the document's chat on the open question", (
      tester,
    ) async {
      await show(tester, DocumentFlowBench());

      await tester.tap(find.text('Decide'));
      await tester.pumpAndSettle();

      expect(bench.calls.first, 'about letter');
      expect(bench.calls.last, startsWith('send '));
      expect(bench.calls.last, contains('Who lets the electrician in'));
      expect(
        bench
            .container(tester)
            .read(
              queryPaneOpenProvider(DocumentFlowBench.scope),
            ),
        isTrue,
      );
    });

    testWidgets('Decide while the chat is answering waits in its field', (
      tester,
    ) async {
      await show(tester, DocumentFlowBench());
      final answer = Completer<QueryTurnStatus>();
      bench.answer = () => answer.future;
      final provider = queryChatControllerProvider(
        DocumentFlowBench.chatKey,
      );
      final container = bench.container(tester);
      unawaited(container.read(provider.notifier).send('chat', text: 'First'));
      await tester.pump();

      await tester.tap(find.text('Decide'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(bench.calls.last, 'about letter');
      expect(
        container.read(provider).local('chat').draft,
        contains('Who lets the electrician in'),
      );
      answer.complete(QueryTurnStatus.idle);
      await tester.pumpAndSettle();
    });

    testWidgets('words that led to nothing are in the field again after '
        'editing', (tester) async {
      await show(tester, DocumentFlowBench());
      final answer = Completer<QueryTurnStatus>();
      bench.answer = () => answer.future;
      Finder field() => find.descendant(
        of: find.byKey(DocumentAskBarKeys.field),
        matching: find.byType(EditableText),
      );
      await tester.enterText(field(), 'Make it shorter');
      await tester.pump();
      tester
          .widget<DesignSystemChatInput>(find.byType(DesignSystemChatInput))
          .onSend!();
      await tester.pump();
      await tester.tap(find.byKey(TaskDocumentPageKeys.edit));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(DocumentAskBarKeys.field), findsNothing);

      answer.complete(QueryTurnStatus.failed);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(DocumentEditViewKeys.cancel));
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(field()).controller.text,
        'Make it shorter',
      );
    });

    testWidgets("the chat icon opens the document's own chat, saying nothing", (
      tester,
    ) async {
      await show(tester, DocumentFlowBench());

      await tester.tap(find.byKey(TaskDocumentPageKeys.chat));
      await tester.pumpAndSettle();

      expect(bench.calls, ['about letter']);
    });

    testWidgets('while the chat stands beside the page it is the one place to '
        'ask', (tester) async {
      await show(
        tester,
        DocumentFlowBench(isChatOpen: true, chat: DocumentFlowBench.changed),
        size: const Size(1440, 900),
      );

      expect(find.byType(DocumentAskBar), findsNothing);
      expect(find.byKey(TaskDocumentPageKeys.chat), findsNothing);
      expect(find.byKey(TaskDocumentPageKeys.edit), findsOneWidget);
    });

    testWidgets('without an agent on the task nothing can be asked, and the '
        'document is still read and edited', (tester) async {
      await show(tester, DocumentFlowBench(hasAgent: false));

      expect(find.byType(DocumentAskBar), findsNothing);
      expect(find.byKey(TaskDocumentPageKeys.chat), findsNothing);
      expect(find.byKey(TaskDocumentPageKeys.edit), findsOneWidget);
    });

    testWidgets('Edit turns the page itself into the editor, and Done returns '
        'to reading with the new text', (tester) async {
      await show(tester, DocumentFlowBench());
      final title = tester.getTopLeft(find.text('Letter to the keeper'));

      await tester.tap(find.byKey(TaskDocumentPageKeys.edit));
      await tester.pumpAndSettle();
      expect(find.byType(DocumentEditView), findsOneWidget);
      // The words stay where they were read.
      expect(
        (tester.getTopLeft(find.text('Letter to the keeper')) - title).distance,
        lessThan(3),
      );

      await tester.enterText(
        find.descendant(
          of: find.byKey(DocumentEditViewKeys.text),
          matching: find.byType(EditableText),
        ),
        'All is warm again.',
      );
      await tester.tap(find.byKey(DocumentEditViewKeys.done));
      await tester.pumpAndSettle();

      expect(find.byType(DocumentEditView), findsNothing);
      final written = bench.versions['letter']!.last;
      expect(written.data.markdown, 'All is warm again.');
      expect(written.data.author, TaskDocumentAuthor.user);
    });

    testWidgets('a tapped line can be edited right there: the cursor starts '
        'at its end', (tester) async {
      await show(tester, DocumentFlowBench());
      await tester.tap(find.byKey(DocumentLinesKeys.line(1)));
      await tester.pumpAndSettle();
      // The line has its own Edit; the bar's steps aside.
      expect(find.byKey(TaskDocumentPageKeys.edit), findsNothing);

      await tester.tap(find.byKey(DocumentAskBarKeys.editLine));
      await tester.pumpAndSettle();

      final field = tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(DocumentEditViewKeys.text),
          matching: find.byType(EditableText),
        ),
      );
      final text = field.controller.text;
      expect(
        text.substring(0, field.controller.selection.baseOffset),
        endsWith('the water is at 2\u00a0°C.'),
      );
      expect(field.focusNode.hasFocus, isTrue);
    });

    testWidgets('shown another document in its place, the page keeps no words '
        'meant for the last one', (tester) async {
      final shown = ValueNotifier('letter');
      addTearDown(shown.dispose);
      bench = DocumentFlowBench();
      await tester.pumpWidget(
        RiverpodWidgetTestBench(
          overrides: bench.overrides(),
          child: ValueListenableBuilder(
            valueListenable: shown,
            builder: (_, id, _) => TaskDocumentPage(
              taskId: DocumentFlowBench.taskId,
              documentId: id,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      TextEditingController words() =>
          tester.widget<DocumentAskBar>(find.byType(DocumentAskBar)).words;
      await tester.tap(find.byKey(DocumentLinesKeys.line(0)));
      words().text = 'Make it shorter';
      await tester.pumpAndSettle();
      expect(find.byKey(DocumentAskBarKeys.editLine), findsOneWidget);

      shown.value = 'note';
      await tester.pumpAndSettle();

      expect(find.textContaining('Four crates of herring'), findsOneWidget);
      expect(words().text, isEmpty);
      expect(find.byKey(DocumentAskBarKeys.editLine), findsNothing);
    });

    testWidgets('a system back with nothing typed returns to reading', (
      tester,
    ) async {
      await show(tester, DocumentFlowBench());
      await tester.tap(find.byKey(TaskDocumentPageKeys.edit));
      await tester.pumpAndSettle();
      expect(find.byType(DocumentEditView), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(DocumentEditView), findsNothing);
      expect(find.byType(DocumentLinesView), findsOneWidget);
      expect(bench.versions['letter'], hasLength(1));
    });

    for (final (status, message) in [
      (
        TaskDocumentWriteStatus.stale,
        'The document has changed since. Go back in Versions instead.',
      ),
      (
        TaskDocumentWriteStatus.failed,
        "That didn't save — please try again.",
      ),
    ]) {
      testWidgets('an Undo that ends ${status.name} says so and leaves the '
          'change', (tester) async {
        await show(tester, DocumentFlowBench(isChanged: true));
        when(
          () => bench.repository.restore(
            versionId: any(named: 'versionId'),
            baseVersionId: any(named: 'baseVersionId'),
          ),
        ).thenAnswer((_) async => (status: status, version: null));
        bench.showChange(tester);
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(TaskDocumentPageKeys.undoChange));
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text(message), findsOneWidget);
        expect(marked(), findsOneWidget);
        await tester.pump(const Duration(seconds: 10));
        await tester.pumpAndSettle();
      });
    }

    testWidgets('another model can be picked to answer, and the usual one '
        'again', (tester) async {
      await show(tester, DocumentFlowBench());
      when(
        () => bench.settings.saveSettingsItem(any(), any()),
      ).thenAnswer((_) async => 1);
      when(
        () => bench.settings.removeSettingsItem(any()),
      ).thenAnswer((_) async {});

      Future<void> pick(String id) async {
        await tester.tap(find.byKey(ModelChoiceKeys.line));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ModelChoiceKeys.model(id)));
        await tester.pumpAndSettle();
      }

      await pick('qwen-local');
      verify(
        () => bench.settings.saveSettingsItem(any(), 'qwen-local'),
      ).called(1);

      await pick('mistral-large-4');
      verify(() => bench.settings.removeSettingsItem(any())).called(1);
    });

    testWidgets('a version made in the chat is listed with what was asked for, '
        'without the line it pointed at', (tester) async {
      await show(
        tester,
        DocumentFlowBench(isChanged: true, chat: DocumentFlowBench.changed),
      );
      await tapInMenu(tester, TaskDocumentPageKeys.history);

      expect(
        find.textContaining('You asked: “Make that two, by Friday”'),
        findsOneWidget,
      );
    });

    testWidgets('it is read aloud from the menu, without the signs of an open '
        'question, and can be stopped on the bar', (tester) async {
      final player = FakeTtsAudioPlayer();
      addTearDown(player.dispose);
      final engine = FakeTtsEngine();
      bench = DocumentFlowBench();
      tester.view
        ..physicalSize = const Size(402, 874)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        bench.build(
          extra: [
            configFlagProvider.overrideWith(
              (ref, flag) => Stream.value(flag == enableAiSummaryTtsFlag),
            ),
            ttsEngineProvider.overrideWithValue(engine),
            ttsAudioPlayerProvider.overrideWithValue(player),
            ttsModelRepositoryProvider.overrideWithValue(
              FakeTtsModelRepository(),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SummaryReadAloudButton), findsNothing);

      await tapInMenu(tester, TaskDocumentPageKeys.readAloud);

      final spoken = engine.calls.map((call) => call.text).join(' ');
      expect(spoken, contains('Dear keeper'));
      expect(spoken, contains('Who lets the electrician in'));
      expect(spoken, isNot(contains('!question')));
      expect(find.byType(SummaryReadAloudButton), findsOneWidget);
    });
  });
}
