import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/query_chat_models.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/classes/task_document_merge.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/state/task_agent_providers.dart';
import 'package:lotti/features/agents/ui/query/query_ask_button.dart';
import 'package:lotti/features/agents/ui/query/query_companion.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/components/dividers/design_system_divider.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/logic/markdown_block_diff.dart';
import 'package:lotti/features/documents/state/document_review_providers.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/task_document_editor.dart';
import 'package:lotti/features/documents/ui/task_document_history.dart';
import 'package:lotti/features/documents/ui/task_document_page.dart';
import 'package:lotti/features/documents/ui/widgets/document_review_view.dart';
import 'package:lotti/features/documents/ui/widgets/task_document_read_aloud.dart';
import 'package:lotti/features/documents/ui/widgets/task_document_version_line.dart';
import 'package:lotti/features/journal/ui/pages/entry_details_page.dart';
import 'package:lotti/features/tts/model/tts_playback_state.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/features/tts/state/tts_playback_controller.dart';
import 'package:lotti/features/tts/ui/widgets/tts_play_button.dart';
import 'package:lotti/utils/consts.dart';
import 'package:lotti/widgets/app_bar/title_app_bar.dart' show BackWidget;
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:mocktail/mocktail.dart';

import '../../../classes/task_document_fixtures.dart';
import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../test_utils/screenshot_harness.dart';
import '../../../widget_test_utils.dart';
import '../../tts/test_utils.dart';

void main() {
  setUpAll(() async {
    registerAllFallbackValues();
    // The bar and the notice are asserted by width, so the fonts are the
    // ones that ship — whichever test file ran before this one.
    await loadAppFonts();
  });

  const key = (taskId: 'task-1', documentId: 'doc-brief');
  late MockTaskDocumentRepository repository;
  late RecordingTtsPlayback voice;
  // A version that takes the place of the one on show, mid-test.
  TaskDocumentVersionEntry? next;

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
  // The same text as the user's own, for a page with nothing to announce.
  final byHand = version.copyWith(
    data: version.data.copyWith(author: TaskDocumentAuthor.user),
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
    next = null;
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
    MarkdownBlockDiffStats? reviewStats,
    Locale? locale,
    double? textScale,
    bool readAloud = false,
    bool reading = false,
    Future<void>? stopping,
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
                (ref) async => doc?.data.current == null
                    ? null
                    : (next ?? current ?? version),
              ),
              taskDocumentVersionsProvider(key).overrideWith(
                (ref) async => [version],
              ),
              queryChatEnabledProvider.overrideWithValue(chat),
              // Read aloud as the user set it, with the on-device voice of
              // a task that has no agent; the companion stays off.
              configFlagProvider.overrideWith(
                (ref, flagName) => Stream.value(
                  flagName == enableAiSummaryTtsFlag && readAloud,
                ),
              ),
              ttsEngineProvider.overrideWithValue(FakeTtsEngine()),
              ttsPlaybackControllerProvider.overrideWith(
                () => voice = RecordingTtsPlayback(
                  stopping: stopping,
                  reading
                      ? const TtsPlaybackState(
                          status: TtsPlaybackStatus.playing,
                          sourceId: 'task-document:doc-brief',
                          duration: Duration(seconds: 10),
                          position: Duration(seconds: 4),
                        )
                      : const TtsPlaybackState(),
                ),
              ),
              taskAgentProvider.overrideWith((ref, id) async => null),
              // The agent's version as a review that changed this much,
              // whatever its two texts would add up to.
              if (reviewStats != null)
                documentReviewSnapshotProvider((
                  taskId: key.taskId,
                  documentId: key.documentId,
                  versionId: version.id,
                )).overrideWith(
                  (ref) async => DocumentReviewSnapshot(
                    version: version,
                    baseVersion: first,
                    pairs: const [],
                    stats: reviewStats,
                  ),
                ),
            ],
          ),
        );
        await tester.pump();
        // The read-aloud waits for the task's agent, read a frame later.
        if (readAloud) await tester.pump();
      },
    );
  }

  bool enabled(WidgetTester tester, Key key) =>
      tester.widget<DesignSystemButton>(find.byKey(key)).onPressed != null;

  testWidgets(
    'shows the title, where the version came from and its rendered text',
    (tester) async {
      await pump(tester);

      expect(find.text('Launch brief for Mission Control'), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(TaskDocumentVersionLineKeys.author))
            .data,
        'Written by the agent · 2 h ago',
      );
      expect(
        tester
            .widget<DsPill>(find.byKey(TaskDocumentVersionLineKeys.tag))
            .label,
        'v2',
      );
      expect(find.text('All 37 penguins present.'), findsOneWidget);
      expect(enabled(tester, TaskDocumentPageKeys.copy), isTrue);
      expect(enabled(tester, TaskDocumentPageKeys.history), isTrue);
    },
  );

  testWidgets(
    'a document with no text yet says so, and has nothing to copy or look '
    'back on',
    (tester) async {
      await pump(tester, shown: empty);

      expect(find.text('No text yet'), findsOneWidget);
      expect(find.byType(TaskDocumentVersionLine), findsNothing);
      expect(enabled(tester, TaskDocumentPageKeys.copy), isFalse);
      expect(enabled(tester, TaskDocumentPageKeys.history), isFalse);
      expect(enabled(tester, TaskDocumentPageKeys.edit), isTrue);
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

  testWidgets('Edit ends a read of the document before its editor covers '
      'the page', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(TaskDocumentPageKeys.edit));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(voice.stopped, ['task-document:doc-brief']);
    expect(find.byType(TaskDocumentEditor), findsOneWidget);
  });

  testWidgets('Edit opens the editor on this document', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(TaskDocumentPageKeys.edit));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final editor = tester.widget<TaskDocumentEditor>(
      find.byType(TaskDocumentEditor),
    );
    expect(editor.document, document);
    expect(editor.taskId, key.taskId);
  });

  testWidgets('Copy puts the version on show on the clipboard', (
    tester,
  ) async {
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

    await tester.tap(find.byKey(TaskDocumentPageKeys.copy));
    await tester.pump();

    expect(copied, ['# Launch brief\n\nAll 37 penguins present.']);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('History lists the versions', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(TaskDocumentPageKeys.history));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(TaskDocumentHistory), findsOneWidget);
    expect(find.byKey(TaskDocumentHistoryKeys.current), findsOneWidget);
  });

  testWidgets(
    'Delete asks first; confirmed, it deletes the document and leaves the '
    'page',
    (tester) async {
      var closed = 0;
      await pump(tester, onClose: () => closed++);

      await tester.tap(find.byKey(TaskDocumentPageKeys.delete));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byKey(confirmationModalKey), findsOneWidget);
      expect(find.text('Delete this document?'), findsOneWidget);

      await tester.tap(find.text('Delete').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      verify(() => repository.delete('doc-brief')).called(1);
      expect(closed, 1);
      // A deleted document is not read on: its own read is stopped, no
      // other.
      expect(voice.stopped, ['task-document:doc-brief']);
    },
  );

  testWidgets('a confirmed delete still deletes when the page closes while '
      'the voice is stopping', (tester) async {
    final stopping = Completer<void>();
    await pump(tester, stopping: stopping.future);

    await tester.tap(find.byKey(TaskDocumentPageKeys.delete));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Delete').last);
    await tester.pump();
    expect(voice.stopped, ['task-document:doc-brief']);

    // The page goes while the stop is still under way.
    await tester.pumpWidget(const SizedBox.shrink());
    stopping.complete();
    await tester.pump();

    verify(() => repository.delete('doc-brief')).called(1);
  });

  testWidgets('pushed without onClose, a confirmed delete pops back to '
      'where the page was opened from', (tester) async {
    await pump(tester, pushed: true);
    await tester.tap(find.text('Open the document'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(TaskDocumentPageKeys.delete));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();

    verify(() => repository.delete('doc-brief')).called(1);
    expect(find.byType(TaskDocumentPage), findsNothing);
    expect(find.text('Open the document'), findsOneWidget);
  });

  testWidgets('Delete cancelled deletes nothing and stays', (tester) async {
    var closed = 0;
    await pump(tester, onClose: () => closed++);

    await tester.tap(find.byKey(TaskDocumentPageKeys.delete));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    verifyNever(() => repository.delete(any()));
    expect(closed, 0);
    expect(voice.stopped, isEmpty);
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

  for (final chat in [false, true]) {
    testWidgets('offers no Ask of its own, with the task chat '
        '${chat ? 'on' : 'off'}: Edit, Copy and History are its actions', (
      tester,
    ) async {
      await pump(tester, chat: chat);
      expect(find.byType(QueryAskButton), findsNothing);
      expect(find.text('Ask about this task'), findsNothing);
      expect(find.byKey(TaskDocumentPageKeys.edit), findsOneWidget);
      expect(find.byKey(TaskDocumentPageKeys.copy), findsOneWidget);
      expect(find.byKey(TaskDocumentPageKeys.history), findsOneWidget);
    });
  }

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

  group('read aloud', () {
    const title = 'Launch brief for Mission Control';

    testWidgets('on a wide page it stands beside the title, in words, on '
        'the trailing edge of the column and centred on the title', (
      tester,
    ) async {
      await pump(tester, readAloud: true, width: 1200);
      await tester.pump();

      final readAloud = tester.widget<TaskDocumentReadAloud>(
        find.byType(TaskDocumentReadAloud),
      );
      expect(readAloud.taskId, key.taskId);
      expect(readAloud.documentId, key.documentId);
      expect(readAloud.title, title);
      expect(readAloud.markdown, version.data.markdown);
      expect(readAloud.labelled, isTrue);
      expect(find.text('Read document aloud'), findsOneWidget);

      final control = tester.getRect(find.byType(TtsPlayButton));
      final heading = tester.getRect(find.text(title));
      // On the title's first line, however many it runs to.
      final style = tester
          .element(find.text(title))
          .designTokens
          .typography
          .styles
          .heading
          .heading2;
      expect(
        control.center.dy,
        moreOrLessEquals(heading.top + style.fontSize! * style.height! / 2),
      );
      // Where the notice under it ends: one edge for the whole column.
      expect(
        control.right,
        tester.getRect(find.byKey(TaskDocumentPageKeys.notice)).right,
      );
      // The version line keeps the whole width under them.
      expect(
        tester.getRect(find.byType(TaskDocumentVersionLine)).top,
        greaterThanOrEqualTo(control.bottom),
      );
    });

    testWidgets('where the text is larger than the control, the control '
        "drops to the centre of the title's first line", (tester) async {
      await pump(tester, readAloud: true, width: 2400, textScale: 3);
      await tester.pump();

      final control = tester.getRect(find.byType(TtsPlayButton));
      final heading = tester.getRect(find.text(title));
      expect(control.top, greaterThan(heading.top));
      expect(tester.takeException(), isNull);
    });

    testWidgets('on a phone the title keeps the whole width, and it stands '
        'beside the version line, centred on it, without words', (
      tester,
    ) async {
      await pump(tester, readAloud: true, width: 390);
      await tester.pump();

      expect(
        tester
            .widget<TaskDocumentReadAloud>(
              find.byType(TaskDocumentReadAloud),
            )
            .labelled,
        isFalse,
      );
      expect(find.text('Read document aloud'), findsNothing);
      final control = tester.getRect(find.byType(TtsPlayButton));
      final heading = tester.getRect(find.text(title));
      final line = tester.getRect(find.byType(TaskDocumentVersionLine));
      // One line: nothing beside the title to take its measure.
      expect(heading.bottom, lessThanOrEqualTo(control.top));
      expect(control.center.dy, moreOrLessEquals(line.center.dy));
      expect(line.right, lessThanOrEqualTo(control.left));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a large text size folds a mid-width page to the phone '
        'layout, as it folds the bar: the pair under the version line, in '
        'words', (tester) async {
      await pump(tester, readAloud: true, width: 700, textScale: 1.5);
      await tester.pump();

      expect(
        tester
            .widget<TaskDocumentReadAloud>(
              find.byType(TaskDocumentReadAloud),
            )
            .labelled,
        isTrue,
      );
      expect(
        tester.getRect(find.byType(TtsPlayButton)).top,
        greaterThanOrEqualTo(
          tester.getRect(find.byType(TaskDocumentVersionLine)).bottom,
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('on a phone at the default size the pair keeps one gap from '
        'the version line, and takes no more of its width', (
      tester,
    ) async {
      await pump(tester, readAloud: true, width: 390);
      await tester.pump();

      final pair = tester.getRect(find.byType(TaskDocumentReadAloud));
      final line = tester.getRect(find.byType(TaskDocumentVersionLine));
      final spacing = tester
          .element(find.byType(TaskDocumentReadAloud))
          .designTokens
          .spacing;
      // One gap, the pair's own, and no more: the line keeps every
      // pixel it can, so "Written by the agent · 30 min ago" stays one line
      // on a phone.
      expect(pair.left, line.right);
      expect(
        tester.getRect(find.byType(TtsPlayButton)).left - line.right,
        spacing.step4,
      );
    });

    testWidgets('shows no control while it is switched off, and takes no '
        'room in the header', (tester) async {
      await pump(tester, width: 1200);
      await tester.pump();

      expect(find.byType(TtsPlayButton), findsNothing);
      expect(tester.getSize(find.byType(TaskDocumentReadAloud)), Size.zero);
    });

    group('the way to stop, in the bar', () {
      Finder barStop() => find.byKey(TaskDocumentReadAloudKeys.barStop);

      testWidgets('is absent while nothing is read', (tester) async {
        await pump(tester, readAloud: true);
        await tester.pump();

        expect(barStop(), findsNothing);
      });

      testWidgets('on a wide bar it leads the actions as a labelled button, '
          'and stops the read', (tester) async {
        await pump(tester, readAloud: true, reading: true, width: 1200);
        await tester.pump();

        expect(tester.widget(barStop()), isA<DesignSystemButton>());
        expect(
          tester.getRect(barStop()).right,
          lessThanOrEqualTo(
            tester.getRect(find.byKey(TaskDocumentPageKeys.delete)).left,
          ),
        );
        await tester.tap(barStop());
        await tester.pump();

        expect(voice.stopped, ['task-document:doc-brief']);
      });

      testWidgets('on a phone it leads the icons as the control itself', (
        tester,
      ) async {
        await pump(tester, readAloud: true, reading: true, width: 390);
        await tester.pump();

        expect(tester.widget(barStop()), isA<DesignSystemIconAction>());
        expect(
          tester.getRect(barStop()).right,
          lessThan(
            tester.getRect(find.byKey(TaskDocumentPageKeys.delete)).left,
          ),
        );
      });

      testWidgets('stays in a review, before its way out, where the '
          "title's control is gone", (tester) async {
        await pump(
          tester,
          readAloud: true,
          reading: true,
          initialReview: (
            taskId: key.taskId,
            documentId: key.documentId,
            versionId: version.id,
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.byType(TaskDocumentReadAloud), findsNothing);
        expect(
          tester.getRect(barStop()).right,
          lessThanOrEqualTo(
            tester.getRect(find.byKey(TaskDocumentPageKeys.closeReview)).left,
          ),
        );
      });
    });

    testWidgets('at a large text size on a phone the version line keeps the '
        'whole width, and the pair takes a row of its own on the trailing '
        'edge', (tester) async {
      await pump(tester, readAloud: true, width: 390, textScale: 1.5);
      await tester.pump();

      final line = tester.getRect(find.byType(TaskDocumentVersionLine));
      final control = tester.getRect(find.byType(TtsPlayButton));
      expect(control.top, greaterThanOrEqualTo(line.bottom));
      expect(
        control.right,
        moreOrLessEquals(
          tester.getRect(find.byKey(TaskDocumentPageKeys.notice)).right,
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('another version taking the place of the one on show ends '
        "the read: its words are no longer the document's", (tester) async {
      await pump(tester, readAloud: true, current: byHand);
      await tester.pump();
      expect(voice.stopped, isEmpty);

      next = first;
      ProviderScope.containerOf(
        tester.element(find.byType(TaskDocumentPage)),
      ).invalidate(taskDocumentCurrentVersionProvider(key));
      await tester.pump();
      await tester.pump();

      expect(voice.stopped, ['task-document:doc-brief']);
    });

    testWidgets('the first version arriving ends nothing', (tester) async {
      await pump(tester, readAloud: true);
      await tester.pump();

      expect(voice.stopped, isEmpty);
    });

    testWidgets("leaving the page ends this document's read, and no other", (
      tester,
    ) async {
      await pump(tester, readAloud: true);
      expect(voice.stopped, isEmpty);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      expect(voice.stopped, ['task-document:doc-brief']);
    });

    testWidgets('a document with no text yet has nothing to read', (
      tester,
    ) async {
      await pump(tester, shown: empty, readAloud: true);

      expect(find.byType(TaskDocumentReadAloud), findsNothing);
    });
  });

  group('the bar', () {
    // In the order they stand.
    const actions = [
      TaskDocumentPageKeys.delete,
      TaskDocumentPageKeys.copy,
      TaskDocumentPageKeys.history,
      TaskDocumentPageKeys.edit,
    ];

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

    testWidgets('orders the actions Delete, Copy, History, then Edit last: '
        'the final one farthest from the common one', (tester) async {
      await pump(tester);

      final lefts = [
        for (final action in actions) tester.getTopLeft(find.byKey(action)).dx,
      ];
      expect(lefts, orderedEquals([...lefts]..sort()));
      expect(lefts.toSet(), hasLength(actions.length));
    });

    testWidgets('on a wide pane the actions end on the trailing edge of the '
        'reading measure, over the text, not in the far corner', (
      tester,
    ) async {
      await pump(tester, width: 1400);

      final measure = tester.getRect(find.byKey(TaskDocumentPageKeys.notice));
      final edit = tester.getRect(find.byKey(TaskDocumentPageKeys.edit));
      expect(edit.right, moreOrLessEquals(measure.right, epsilon: 1));
      expect(
        tester.getRect(find.byKey(TaskDocumentPageKeys.delete)).left,
        greaterThan(measure.left),
      );
      // The way back stays on the pane's own leading edge.
      expect(
        tester.getRect(find.byType(BackWidget)).right,
        lessThan(measure.left),
      );
    });

    testWidgets("Edit is the bar's one accent: Copy and History are quiet "
        'at the wide width, as their icons are at the narrow one', (
      tester,
    ) async {
      await pump(tester, width: 1400);

      for (final action in [
        TaskDocumentPageKeys.delete,
        TaskDocumentPageKeys.copy,
        TaskDocumentPageKeys.history,
      ]) {
        expect(
          tester.widget<DesignSystemButton>(find.byKey(action)).variant,
          DesignSystemButtonVariant.quiet,
        );
      }
      expect(
        tester
            .widget<DesignSystemButton>(find.byKey(TaskDocumentPageKeys.edit))
            .variant,
        DesignSystemButtonVariant.primary,
      );
    });

    testWidgets('on a wide pane Copy and History are labelled buttons', (
      tester,
    ) async {
      await pump(tester, width: 1400);

      for (final (action, label) in [
        (TaskDocumentPageKeys.copy, 'Copy'),
        (TaskDocumentPageKeys.history, 'History'),
      ]) {
        final button = tester.widget<DesignSystemButton>(find.byKey(action));
        expect(button.label, label);
      }
    });

    group('on a pane narrower than the header fold', () {
      // Just under kPageHeaderFoldWidth.
      const narrow = kPageHeaderFoldWidth - 1;

      testWidgets('Copy and History are icons that keep their names as '
          'tooltips', (tester) async {
        await pump(tester, width: narrow);

        for (final (action, tooltip) in [
          (TaskDocumentPageKeys.copy, 'Copy markdown'),
          (TaskDocumentPageKeys.history, 'History'),
        ]) {
          expect(
            tester.widget<DesignSystemIconAction>(find.byKey(action)).tooltip,
            tooltip,
          );
        }
        expect(find.text('Copy'), findsNothing);
      });

      testWidgets('Edit keeps its label, and everything still fits one row '
          'beside the way back', (tester) async {
        await pump(tester, width: 360);

        expect(find.text('Edit'), findsOneWidget);
        expect(tester.takeException(), isNull);
        final back = tester.getRect(find.byType(BackWidget));
        expect(
          tester.getRect(find.byKey(TaskDocumentPageKeys.delete)).left,
          greaterThanOrEqualTo(back.right),
        );
        expect(
          tester.getRect(find.byKey(TaskDocumentPageKeys.edit)).right,
          lessThanOrEqualTo(360),
        );
      });

      testWidgets('the History icon opens the history', (tester) async {
        await pump(tester, width: narrow);

        await tester.tap(find.byKey(TaskDocumentPageKeys.history));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.byType(TaskDocumentHistory), findsOneWidget);
      });

      testWidgets('a document with no text yet has nothing to copy or look '
          'back on', (tester) async {
        await pump(tester, shown: empty, width: narrow);

        for (final action in [
          TaskDocumentPageKeys.copy,
          TaskDocumentPageKeys.history,
        ]) {
          expect(
            tester.widget<DesignSystemIconAction>(find.byKey(action)).onPressed,
            isNull,
          );
        }
      });

      testWidgets('exactly at the fold the labels are back', (tester) async {
        await pump(tester, width: kPageHeaderFoldWidth);

        expect(
          tester.widget(find.byKey(TaskDocumentPageKeys.copy)),
          isA<DesignSystemButton>(),
        );
      });
    });

    group('in a pane narrower than its window', () {
      testWidgets('the fold follows the pane, not the window: a narrow pane '
          'in a wide window shows the icons', (tester) async {
        await pump(tester, width: 1400, paneWidth: kPageHeaderFoldWidth - 1);

        for (final action in [
          TaskDocumentPageKeys.copy,
          TaskDocumentPageKeys.history,
        ]) {
          expect(
            tester.widget(find.byKey(action)),
            isA<DesignSystemIconAction>(),
          );
        }
      });

      testWidgets('the actions stay clear of the way back and inside the '
          'pane', (tester) async {
        await pump(tester, width: 1400, paneWidth: 360);

        expect(tester.takeException(), isNull);
        final pane = tester.getRect(find.byType(TaskDocumentPage));
        expect(
          tester.getRect(find.byKey(TaskDocumentPageKeys.delete)).left,
          greaterThanOrEqualTo(tester.getRect(find.byType(BackWidget)).right),
        );
        expect(
          tester.getRect(find.byKey(TaskDocumentPageKeys.edit)).right,
          lessThanOrEqualTo(pane.right),
        );
      });

      testWidgets('a pane at the fold in a wide window keeps the labels', (
        tester,
      ) async {
        await pump(tester, width: 1400, paneWidth: kPageHeaderFoldWidth);

        expect(
          tester.widget(find.byKey(TaskDocumentPageKeys.copy)),
          isA<DesignSystemButton>(),
        );
      });
    });

    group('the lane beside the way back', () {
      /// The actions, leading edge to trailing edge.
      Rect lane(WidgetTester tester) => tester
          .getRect(find.byKey(TaskDocumentPageKeys.delete))
          .expandToInclude(
            tester.getRect(find.byKey(TaskDocumentPageKeys.edit)),
          );

      for (final (name, width, scale, locale) in const [
        ('at the fold with enlarged text and Swedish labels', 520.0, 1.5, 'sv'),
        ('a 300 px pane with German labels', 300.0, 1.0, 'de'),
        (
          'a 300 px pane with enlarged text and German labels',
          300.0,
          1.5,
          'de',
        ),
        ('a 280 px pane at twice the text size', 280.0, 2.0, 'en'),
      ]) {
        testWidgets('$name: the actions stay clear of the way back and '
            'inside the pane', (tester) async {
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
          expect(lane(tester).left, greaterThanOrEqualTo(back.right));
          expect(lane(tester).right, lessThanOrEqualTo(pane.right));
          // In one row with the way back.
          expect(
            lane(tester).center.dy,
            moreOrLessEquals(back.center.dy, epsilon: 2),
          );
        });
      }

      testWidgets('larger text needs the room sooner: a pane that holds the '
          'labels at the usual size folds to icons at 1.5×', (tester) async {
        await pump(tester, width: 1400, paneWidth: 600);
        expect(
          tester.widget(find.byKey(TaskDocumentPageKeys.copy)),
          isA<DesignSystemButton>(),
        );

        await pump(tester, width: 1400, paneWidth: 600, textScale: 1.5);
        expect(
          tester.widget(find.byKey(TaskDocumentPageKeys.copy)),
          isA<DesignSystemIconAction>(),
        );
      });

      /// How wide Edit is drawn, over how wide it was laid out: 1 when it
      /// is shown at its own size.
      double drawnScale(WidgetTester tester) {
        final edit = find.byKey(TaskDocumentPageKeys.edit);
        return tester.getRect(edit).width /
            tester.renderObject<RenderBox>(edit).size.width;
      }

      testWidgets('where the actions fit they are shown at full size, not '
          'scaled', (tester) async {
        await pump(tester, width: 1400);

        expect(drawnScale(tester), 1.0);
      });

      testWidgets('where even the icon row is too wide, it is scaled to the '
          'lane rather than cut off', (tester) async {
        await pump(tester, width: 1400, paneWidth: 200, textScale: 3);

        expect(tester.takeException(), isNull);
        expect(drawnScale(tester), lessThan(1.0));
      });
    });

    testWidgets('on a wide pane Delete is labelled like its neighbours, and '
        'quiet: the confirmation carries the warning', (tester) async {
      await pump(tester, width: 1400);

      final delete = tester.widget<DesignSystemButton>(
        find.byKey(TaskDocumentPageKeys.delete),
      );
      expect(delete.label, 'Delete');
      expect(delete.variant, DesignSystemButtonVariant.quiet);
      expect(delete.leadingIcon, LottiIcons.delete);
    });

    testWidgets('on a narrow pane Delete is a neutral icon under its name, '
        'set further from Copy than Copy is from History', (tester) async {
      await pump(tester, width: 360);

      final delete = tester.widget<DesignSystemIconAction>(
        find.byKey(TaskDocumentPageKeys.delete),
      );
      expect(delete.tone, isNull);
      expect(delete.tooltip, 'Delete');
      final deleteRect = tester.getRect(
        find.byKey(TaskDocumentPageKeys.delete),
      );
      final copy = tester.getRect(find.byKey(TaskDocumentPageKeys.copy));
      final history = tester.getRect(find.byKey(TaskDocumentPageKeys.history));
      expect(
        copy.left - deleteRect.right,
        greaterThan(history.left - copy.right),
      );
    });

    testWidgets('Edit stands a step apart from the quiet actions before it', (
      tester,
    ) async {
      await pump(tester, width: 1400);

      final tokens = tester.element(find.byType(TaskDocumentPage)).designTokens;
      expect(
        tester.getRect(find.byKey(TaskDocumentPageKeys.edit)).left -
            tester.getRect(find.byKey(TaskDocumentPageKeys.history)).right,
        tokens.spacing.step3,
      );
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

  group("reviewing the agent's version", () {
    const reviewKey = (
      taskId: 'task-1',
      documentId: 'doc-brief',
      versionId: 'version-2',
    );

    testWidgets('a version the user wrote is not announced', (tester) async {
      await pump(tester, current: byHand);

      expect(find.byKey(TaskDocumentPageKeys.review), findsNothing);
      expect(find.byKey(TaskDocumentPageKeys.notice), findsNothing);
      expect(find.text('The agent wrote this version'), findsNothing);
    });

    testWidgets('a document with no text has nothing to announce', (
      tester,
    ) async {
      await pump(tester, shown: empty);

      expect(find.byKey(TaskDocumentPageKeys.review), findsNothing);
    });

    testWidgets("the notice lays the agent's version beside the one before "
        'it, and closing the review returns to reading', (tester) async {
      await pump(tester);

      expect(find.text('The agent wrote this version'), findsOneWidget);
      await tester.tap(find.byKey(TaskDocumentPageKeys.review));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final review = tester.widget<DocumentReviewView>(
        find.byType(DocumentReviewView),
      );
      expect(review.reviewKey, reviewKey);
      expect(review.title, 'Launch brief for Mission Control');
      expect(find.byKey(TaskDocumentPageKeys.edit), findsNothing);

      await tester.tap(find.byKey(TaskDocumentPageKeys.closeReview));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(DocumentReviewView), findsNothing);
      expect(find.byKey(TaskDocumentPageKeys.edit), findsOneWidget);
    });

    Text summary(WidgetTester tester) =>
        tester.widget<Text>(find.byKey(TaskDocumentPageKeys.noticeSummary));

    // The agent's version with its own line on what it changed.
    final summarised = version.copyWith(
      data: version.data.copyWith(
        changeSummary: '  Corrected the head count.  ',
      ),
    );

    testWidgets("the notice says what the version did in the agent's own "
        'words, trimmed, where it left a summary', (tester) async {
      await pump(tester, current: summarised);
      await tester.pump();

      expect(summary(tester).data, 'Corrected the head count.');
      expect(find.text('The agent wrote this version'), findsNothing);
    });

    testWidgets("the summary is the version's own: it shows at once, "
        'without waiting for the two versions to be read', (tester) async {
      final pending = Completer<TaskDocumentVersionEntry?>();
      when(
        () => repository.version('version-2'),
      ).thenAnswer((_) => pending.future);
      await pump(tester, current: summarised);

      expect(summary(tester).data, 'Corrected the head count.');
      expect(find.byKey(TaskDocumentPageKeys.noticeCounts), findsNothing);
      pending.complete(summarised);
      await tester.pump();
    });

    testWidgets('the summary stays when the earlier version cannot be read '
        'at all', (tester) async {
      when(
        () => repository.version('version-2'),
      ).thenAnswer((_) async => throw Exception('unreadable'));
      await pump(tester, current: summarised);
      await tester.pump();

      expect(summary(tester).data, 'Corrected the head count.');
      expect(find.byKey(TaskDocumentPageKeys.noticeCounts), findsNothing);
    });

    testWidgets('a summary of blanks only counts as none', (tester) async {
      await pump(
        tester,
        current: version.copyWith(
          data: version.data.copyWith(changeSummary: '   '),
        ),
      );

      expect(summary(tester).data, 'The agent wrote this version');
    });

    testWidgets("while a newer version loads, the agent's version stays on "
        'screen with its notice: the head moving on does not take it away', (
      tester,
    ) async {
      // The document already names v3; its text has not arrived, so the
      // page still shows v2.
      await pump(
        tester,
        shown: taskDocumentEntry(
          clock: {'a': 2},
          id: 'doc-brief',
          title: 'Launch brief for Mission Control',
          current: taskDocumentRef(3),
        ),
        current: summarised,
      );
      await tester.pump();

      expect(find.text('All 37 penguins present.'), findsOneWidget);
      expect(find.byKey(TaskDocumentPageKeys.notice), findsOneWidget);
      expect(summary(tester).data, 'Corrected the head count.');
      expect(find.byKey(TaskDocumentPageKeys.review), findsOneWidget);
    });

    testWidgets('a version the agent left no summary for says the plain '
        'fact', (tester) async {
      await pump(tester);
      await tester.pump();

      expect(summary(tester).data, 'The agent wrote this version');
    });

    testWidgets('a long summary is held to two lines beside the button, and '
        'given four where the notice is narrow', (tester) async {
      await pump(tester, width: 1400);
      expect(summary(tester).maxLines, 2);
      expect(summary(tester).overflow, TextOverflow.ellipsis);

      await pump(tester, width: 1400, paneWidth: 360);
      expect(summary(tester).maxLines, 4);
    });

    testWidgets("the summary is set as the review's header sets it, so "
        'opening the review does not restyle it', (tester) async {
      await pump(tester);

      final tokens = tester.element(find.byType(TaskDocumentPage)).designTokens;
      expect(
        summary(tester).style?.fontSize,
        tokens.typography.styles.body.bodyMedium.fontSize,
      );
    });

    testWidgets('the notice says how much the agent changed, as a sentence '
        'under the summary — no pills on the violet card', (tester) async {
      await pump(tester);
      await tester.pump();

      // "All 36…" became "All 37…": one block rewritten.
      expect(
        tester.widget<Text>(find.byKey(TaskDocumentPageKeys.noticeCounts)).data,
        '0 added, 0 removed, 1 rewritten',
      );
      expect(
        tester.getTopLeft(find.byKey(TaskDocumentPageKeys.noticeCounts)).dy,
        greaterThan(
          tester.getTopLeft(find.byKey(TaskDocumentPageKeys.noticeSummary)).dy,
        ),
      );
      expect(
        find.descendant(
          of: find.byKey(TaskDocumentPageKeys.notice),
          matching: find.byType(DsPill),
        ),
        findsNothing,
      );
    });

    testWidgets('the counts are quieter than the summary they follow', (
      tester,
    ) async {
      await pump(tester);
      await tester.pump();

      final colors = tester
          .element(find.byType(TaskDocumentPage))
          .designTokens
          .colors;
      expect(summary(tester).style?.color, colors.text.highEmphasis);
      expect(
        tester
            .widget<Text>(find.byKey(TaskDocumentPageKeys.noticeCounts))
            .style
            ?.color,
        colors.text.mediumEmphasis,
      );
    });

    testWidgets('until the two versions are read the notice stands with the '
        'plain fact and no counts, its button already live', (tester) async {
      final pending = Completer<TaskDocumentVersionEntry?>();
      when(
        () => repository.version('version-2'),
      ).thenAnswer((_) => pending.future);
      await pump(tester);

      expect(summary(tester).data, 'The agent wrote this version');
      expect(find.byKey(TaskDocumentPageKeys.noticeCounts), findsNothing);
      expect(enabled(tester, TaskDocumentPageKeys.review), isTrue);

      pending.complete(version);
      await tester.pump();
      await tester.pump();
      expect(find.byKey(TaskDocumentPageKeys.noticeCounts), findsOneWidget);
    });

    testWidgets('the whole notice opens the review, not just its button', (
      tester,
    ) async {
      await pump(tester);
      await tester.pump();

      await tester.tap(find.byKey(TaskDocumentPageKeys.noticeSummary));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        tester
            .widget<DocumentReviewView>(find.byType(DocumentReviewView))
            .reviewKey,
        reviewKey,
      );
    });

    testWidgets('Review changes is a quiet text button that closes with a '
        'chevron, as it does in History', (tester) async {
      await pump(tester);

      final button = tester.widget<DesignSystemButton>(
        find.byKey(TaskDocumentPageKeys.review),
      );
      expect(button.variant, DesignSystemButtonVariant.tertiary);
      // A chevron: it leads somewhere. The compare mark means "rewritten".
      expect(button.trailingIcon, LottiIcons.chevronRight);
      expect(button.leadingIcon, isNull);
      expect(button.label, 'Review changes');
    });

    testWidgets('where the notice is wide enough, the button stands beside '
        'the words', (tester) async {
      await pump(tester, width: 1400);
      await tester.pump();

      final words = tester.getRect(
        find.byKey(TaskDocumentPageKeys.noticeSummary),
      );
      final button = tester.getRect(find.byKey(TaskDocumentPageKeys.review));
      expect(button.left, greaterThan(words.right));
      expect(button.top, lessThan(words.bottom));
    });

    for (final width in [360.0, 300.0]) {
      testWidgets('in a ${width.toInt()} px pane the notice is two rows: '
          'the summary, then the counts with the button on their trailing '
          'edge, and nothing overflows', (tester) async {
        await pump(
          tester,
          width: 1400,
          paneWidth: width,
          reviewStats: const MarkdownBlockDiffStats(
            added: 128,
            removed: 64,
            rewritten: 256,
          ),
        );
        await tester.pump();

        expect(tester.takeException(), isNull);
        final notice = tester.getRect(find.byKey(TaskDocumentPageKeys.notice));
        final words = tester.getRect(
          find.byKey(TaskDocumentPageKeys.noticeSummary),
        );
        final counts = tester.getRect(
          find.byKey(TaskDocumentPageKeys.noticeCounts),
        );
        final button = tester.getRect(find.byKey(TaskDocumentPageKeys.review));
        expect(button.top, greaterThanOrEqualTo(words.bottom));
        expect(counts.top, greaterThanOrEqualTo(words.bottom));
        // One row: the counts lead it, the button ends it.
        expect(counts.right, lessThanOrEqualTo(button.left));
        expect(
          button.center.dy,
          moreOrLessEquals(counts.center.dy, epsilon: 1),
        );
        expect(button.right, lessThanOrEqualTo(notice.right));
        // The counts start under the summary, past the spark.
        expect(counts.left, moreOrLessEquals(words.left, epsilon: 1));
      });
    }

    testWidgets('a narrow notice with no counts yet keeps the button on '
        'the trailing edge of its second row', (tester) async {
      final pending = Completer<TaskDocumentVersionEntry?>();
      when(
        () => repository.version('version-2'),
      ).thenAnswer((_) => pending.future);
      await pump(tester, width: 1400, paneWidth: 360);

      expect(tester.takeException(), isNull);
      final notice = tester.getRect(find.byKey(TaskDocumentPageKeys.notice));
      final button = tester.getRect(find.byKey(TaskDocumentPageKeys.review));
      expect(button.center.dx, greaterThan(notice.center.dx));
      expect(
        button.top,
        greaterThanOrEqualTo(
          tester.getRect(find.byKey(TaskDocumentPageKeys.noticeSummary)).bottom,
        ),
      );
      pending.complete(version);
      await tester.pump();
    });

    group('at a large text size', () {
      Future<void> pumpLarge(WidgetTester tester, {double paneWidth = 402}) {
        tester.platformDispatcher.textScaleFactorTestValue = 1.5;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        return pump(tester, width: 1400, paneWidth: paneWidth);
      }

      testWidgets('a narrow notice gives the counts a row of their own, the '
          'button under them on the trailing edge, instead of squeezing '
          'them to a word a line', (tester) async {
        await pumpLarge(tester);
        await tester.pump();

        expect(tester.takeException(), isNull);
        final notice = tester.getRect(find.byKey(TaskDocumentPageKeys.notice));
        final counts = tester.getRect(
          find.byKey(TaskDocumentPageKeys.noticeCounts),
        );
        final button = tester.getRect(find.byKey(TaskDocumentPageKeys.review));
        expect(button.top, greaterThanOrEqualTo(counts.bottom));
        expect(button.center.dx, greaterThan(notice.center.dx));
        // The whole sentence on one line.
        final oneLine = tester
            .element(find.byType(TaskDocumentPage))
            .designTokens
            .typography
            .styles
            .body
            .bodySmall;
        expect(
          counts.height,
          lessThan(2 * oneLine.fontSize! * oneLine.height! * 1.5),
        );
      });

      testWidgets('the bar still fits one row beside the way back', (
        tester,
      ) async {
        await pumpLarge(tester);

        expect(tester.takeException(), isNull);
        final back = tester.getRect(find.byType(BackWidget));
        expect(
          tester.getRect(find.byKey(TaskDocumentPageKeys.delete)).left,
          greaterThanOrEqualTo(back.right),
        );
        expect(
          tester.getRect(find.byKey(TaskDocumentPageKeys.edit)).center.dy,
          moreOrLessEquals(back.center.dy, epsilon: 1),
        );
      });

      testWidgets('a wide notice keeps the button beside the words', (
        tester,
      ) async {
        await pumpLarge(tester, paneWidth: 1400);
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(find.byKey(TaskDocumentPageKeys.review)).left,
          greaterThan(
            tester.getRect(find.byKey(TaskDocumentPageKeys.noticeCounts)).right,
          ),
        );
        expect(summary(tester).maxLines, 2);
      });
    });

    testWidgets('the notice is the last thing above the text: no rule is '
        'drawn between them', (tester) async {
      await pump(tester);

      expect(
        find.descendant(
          of: find.byType(TaskDocumentPage),
          matching: find.byType(DesignSystemDivider),
        ),
        findsNothing,
      );
      expect(
        tester.getRect(find.text('All 37 penguins present.')).top,
        greaterThan(
          tester.getRect(find.byKey(TaskDocumentPageKeys.notice)).bottom,
        ),
      );
    });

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
        TaskDocumentPageKeys.copy,
        TaskDocumentPageKeys.history,
        TaskDocumentPageKeys.edit,
        TaskDocumentPageKeys.delete,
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

    testWidgets('nothing waits for a decision: Edit stays the one filled '
        'button on the page', (tester) async {
      await pump(tester);

      expect(
        tester
            .widgetList<DesignSystemButton>(find.byType(DesignSystemButton))
            .where(
              (button) => button.variant == DesignSystemButtonVariant.primary,
            )
            .map((button) => button.label),
        ['Edit'],
      );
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
  });
}
