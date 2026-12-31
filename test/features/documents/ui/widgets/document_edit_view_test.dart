import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/state/document_editing.dart';
import 'package:lotti/features/documents/ui/task_document_page.dart';
import 'package:lotti/features/documents/ui/widgets/document_edit_view.dart';
import 'package:lotti/features/documents/ui/widgets/markdown_text_field.dart';
import 'package:lotti/widgets/app_bar/title_app_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fallbacks.dart';
import '../document_flow_bench.dart';

void main() {
  setUpAll(registerAllFallbackValues);

  late DocumentFlowBench bench;

  Finder field(Key key) =>
      find.descendant(of: find.byKey(key), matching: find.byType(EditableText));

  Future<void> edit(WidgetTester tester, {bool isNew = false}) async {
    bench = DocumentFlowBench();
    if (isNew) bench.versions['letter'] = [];
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(bench.build());
    await tester.pumpAndSettle();
    bench
        .container(tester)
        .read(documentEditingProvider.notifier)
        .open(DocumentFlowBench.letterKey, isNew: isNew);
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String words) =>
      tester.enterText(field(DocumentEditViewKeys.text), words);

  Future<void> tap(WidgetTester tester, Key key) async {
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
  }

  int versions() => bench.versions['letter']!.length;

  testWidgets('Done with nothing changed writes nothing', (tester) async {
    await edit(tester);
    await tap(tester, DocumentEditViewKeys.done);
    expect(find.byType(DocumentEditView), findsNothing);
    expect(versions(), 1);
  });

  testWidgets('a new title is saved with the text', (tester) async {
    await edit(tester);
    await tester.enterText(field(DocumentEditViewKeys.title), 'To the keeper');
    await type(tester, 'Warm again.');
    await tap(tester, DocumentEditViewKeys.done);
    expect(bench.titles['letter'], 'To the keeper');
    expect(bench.versions['letter']!.last.data.markdown, 'Warm again.');
    expect(versions(), 2);
  });

  testWidgets('Cancel leaves at once when nothing changed, and asks before it '
      'throws words away', (tester) async {
    await edit(tester);
    await tap(tester, DocumentEditViewKeys.cancel);
    expect(find.byType(DocumentEditView), findsNothing);

    await edit(tester);
    await type(tester, 'Half a thought');
    await tap(tester, DocumentEditViewKeys.cancel);
    expect(find.text('Discard your changes?'), findsOneWidget);
    await tester.tap(find.text('Cancel').last);
    await tester.pumpAndSettle();
    expect(find.text('Half a thought'), findsOneWidget);

    await tap(tester, DocumentEditViewKeys.cancel);
    await tester.tap(find.text('Discard').last);
    await tester.pumpAndSettle();
    expect(find.byType(DocumentEditView), findsNothing);
    expect(versions(), 1);
  });

  testWidgets('a document that moved on is refused once, and Done again keeps '
      'the words over the newer version', (tester) async {
    await edit(tester);
    await type(tester, 'Mine.');
    bench.write('letter', 'From another device.');
    await tester.pumpAndSettle();

    await tap(tester, DocumentEditViewKeys.done);
    expect(find.byType(DocumentEditView), findsOneWidget);
    expect(find.text('Mine.'), findsOneWidget);
    expect(versions(), 2);

    await tap(tester, DocumentEditViewKeys.done);
    expect(find.byType(DocumentEditView), findsNothing);
    expect(bench.versions['letter']!.last.data.markdown, 'Mine.');
    expect(versions(), 3);
  });

  testWidgets('a save that failed keeps the words on the page', (tester) async {
    await edit(tester);
    await type(tester, 'Mine.');
    when(
      () => bench.repository.writeVersion(
        documentId: any(named: 'documentId'),
        markdown: any(named: 'markdown'),
        author: TaskDocumentAuthor.user,
        baseVersionId: any(named: 'baseVersionId'),
        title: any(named: 'title'),
      ),
    ).thenThrow(StateError('disk full'));

    await tap(tester, DocumentEditViewKeys.done);

    expect(find.text('Mine.'), findsOneWidget);
    expect(find.byType(DocumentEditView), findsOneWidget);
    expect(
      tester.widget<PopScope<void>>(find.byType(PopScope<void>).last).canPop,
      isFalse,
    );
  });

  /// Holds the next write until the returned one is completed.
  Completer<void> holdWrite() {
    final gate = Completer<void>();
    when(
      () => bench.repository.writeVersion(
        documentId: any(named: 'documentId'),
        markdown: any(named: 'markdown'),
        author: TaskDocumentAuthor.user,
        baseVersionId: any(named: 'baseVersionId'),
        title: any(named: 'title'),
      ),
    ).thenAnswer((call) async {
      await gate.future;
      return (
        status: TaskDocumentWriteStatus.written,
        version: bench.write(
          'letter',
          call.namedArguments[#markdown] as String,
        ),
      );
    });
    return gate;
  }

  testWidgets('while Done is saving nothing more can be typed', (tester) async {
    await edit(tester);
    await type(tester, 'Mine.');
    final gate = holdWrite();
    await tester.tap(find.byKey(DocumentEditViewKeys.done));
    await tester.pump();
    for (final key in [
      DocumentEditViewKeys.title,
      DocumentEditViewKeys.text,
    ]) {
      expect(tester.widget<PageTextField>(find.byKey(key)).enabled, isFalse);
    }
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(DocumentEditView), findsNothing);
  });

  testWidgets('taken away while Done is saving, it is written once, and '
      'another document stays open', (tester) async {
    await edit(tester);
    final editing = bench
        .container(tester)
        .read(documentEditingProvider.notifier);
    await type(tester, 'Mine.');
    final gate = holdWrite();
    await tester.tap(find.byKey(DocumentEditViewKeys.done));
    await tester.pump();
    editing.open((taskId: DocumentFlowBench.taskId, documentId: 'note'));
    await tester.pump();
    gate.complete();
    await tester.pumpAndSettle();

    expect(versions(), 2);
    expect(
      bench
          .container(tester)
          .read(documentEditingProvider)
          ?.document
          .documentId,
      'note',
    );
  });

  testWidgets('starts from the title the document has by now', (tester) async {
    bench = DocumentFlowBench();
    final opened = Completer<TaskDocumentEntry?>();
    await tester.pumpWidget(bench.build());
    await tester.pumpAndSettle();
    when(
      () => bench.repository.document('letter'),
    ).thenAnswer((_) => opened.future);
    bench
        .container(tester)
        .read(documentEditingProvider.notifier)
        .open(DocumentFlowBench.letterKey);
    await tester.pump();
    final now = bench.document('letter')!;
    opened.complete(
      now.copyWith(data: now.data.copyWith(title: 'Renamed elsewhere')),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<EditableText>(field(DocumentEditViewKeys.title))
          .controller
          .text,
      'Renamed elsewhere',
    );
    await tap(tester, DocumentEditViewKeys.done);
    expect(versions(), 1);
  });

  for (final isStale in [false, true]) {
    testWidgets('a page taken away keeps what was typed'
        '${isStale ? ', also over a version that arrived meanwhile' : ''}', (
      tester,
    ) async {
      await edit(tester);
      await type(tester, 'Half a thought');
      if (isStale) bench.write('letter', 'From another device.');
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      expect(
        bench.versions['letter']!.last.data.markdown,
        'Half a thought',
      );
      expect(versions(), isStale ? 3 : 2);
    });
  }

  group('a document made to be written by hand', () {
    testWidgets('left empty, is taken away again', (tester) async {
      await edit(tester, isNew: true);
      expect(find.byType(BackWidget), findsNothing);
      await tap(tester, DocumentEditViewKeys.done);
      expect(bench.versions.containsKey('letter'), isFalse);
    });

    testWidgets('nothing can be typed while an empty one is taken away', (
      tester,
    ) async {
      await edit(tester, isNew: true);
      final gone = Completer<bool>();
      when(() => bench.repository.delete(any())).thenAnswer((_) => gone.future);
      await tester.tap(find.byKey(DocumentEditViewKeys.done));
      await tester.pump();
      PageTextField text() =>
          tester.widget(find.byKey(DocumentEditViewKeys.text));
      expect(text().enabled, isFalse);
      gone.complete(false);
      await tester.pumpAndSettle();
      expect(text().enabled, isTrue);
    });

    for (final isThrown in [false, true]) {
      testWidgets('left empty and not taken away, stays open and says so, '
          '${isThrown ? 'thrown' : 'refused'}', (
        tester,
      ) async {
        await edit(tester, isNew: true);
        when(
          () => bench.repository.delete(any()),
        ).thenAnswer(
          (_) async => isThrown ? throw StateError('disk full') : false,
        );
        await tap(tester, DocumentEditViewKeys.cancel);
        expect(find.byType(DocumentEditView), findsOneWidget);
        expect(
          find.text("Couldn't delete the entry — try again"),
          findsOneWidget,
        );
        final done = tester.widget<PageTextField>(
          find.byKey(DocumentEditViewKeys.text),
        );
        expect(done.enabled, isTrue);
      });
    }

    testWidgets('without a title is called after its first line', (
      tester,
    ) async {
      await edit(tester, isNew: true);
      await type(tester, '## Fish **order**\n\nFour crates.');
      await tap(tester, DocumentEditViewKeys.done);
      expect(bench.titles['letter'], 'Fish order');
      expect(find.byType(TaskDocumentPage), findsOneWidget);
    });
  });
}
