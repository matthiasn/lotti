import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/widgets/modal/sheet_pages.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

import '../../test_utils/material_ui_finders.dart';
import '../../widget_test_utils.dart';

final Finder _sheets = find.byWidgetPredicate((w) => w is WoltModalSheet);

/// Pumps a host page and returns a context to open sheets from.
Future<BuildContext> _host(WidgetTester tester) async {
  late BuildContext hostContext;
  await tester.pumpWidget(
    makeTestableWidgetNoScroll(
      Builder(
        builder: (context) {
          hostContext = context;
          return const SizedBox.expand();
        },
      ),
    ),
  );
  return hostContext;
}

/// A page of [choices]: each is a button that answers with itself.
Widget _choices(ValueChanged<String> done, List<String> choices) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    for (final choice in choices)
      TextButton(onPressed: () => done(choice), child: Text(choice)),
  ],
);

void main() {
  testWidgets('outside a sheet, push opens a sheet of its own and completes '
      'with the choice', (tester) async {
    final context = await _host(tester);
    final result = SheetPages.push<String>(
      context: context,
      title: 'Colour',
      builder: (_, done) => _choices(done, ['Teal', 'Amber']),
    );
    await tester.pumpAndSettle();
    expect(_sheets, findsOneWidget);
    expect(find.text('Colour'), findsOneWidget);

    await tester.tap(find.text('Amber'));
    await tester.pumpAndSettle();
    expect(await result, 'Amber');
    expect(_sheets, findsNothing);
  });

  group('inside a sheet', () {
    /// Opens a sheet whose first page has a field that pushes the next page,
    /// and keeps the field's answers in [answers].
    Future<({Future<void> sheet})> openSheet(
      WidgetTester tester,
      List<String?> answers, {
      VoidCallback? onClosed,
      bool nested = false,
    }) async {
      final context = await _host(tester);
      final sheet = SheetPages.show<void>(
        context: context,
        title: 'Form',
        onClosed: onClosed,
        builder: (pageContext, _) => TextButton(
          onPressed: () async => answers.add(
            await SheetPages.push<String>(
              context: pageContext,
              title: 'Provider',
              builder: (providerContext, done) => nested
                  // A choice on the page after answers this page's question.
                  ? TextButton(
                      onPressed: () => SheetPages.push<String>(
                        context: providerContext,
                        title: 'Model',
                        builder: (_, _) => _choices(done, ['Large']),
                      ),
                      child: const Text('Mistral'),
                    )
                  : _choices(done, ['Teal']),
            ),
          ),
          child: const Text('field'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('field'));
      await tester.pumpAndSettle();
      return (sheet: sheet);
    }

    testWidgets('push slides the next page into the same sheet, and the '
        'choice brings the first page back', (tester) async {
      final answers = <String?>[];
      await openSheet(tester, answers);
      expect(_sheets, findsOneWidget);
      expect(find.text('Provider'), findsOneWidget);
      expect(find.text('field'), findsNothing);

      await tester.tap(find.text('Teal'));
      await tester.pumpAndSettle();
      expect(answers, ['Teal']);
      expect(find.text('field'), findsOneWidget);
      expect(_sheets, findsOneWidget);
    });

    testWidgets('the back arrow brings the first page back and answers null', (
      tester,
    ) async {
      final answers = <String?>[];
      await openSheet(tester, answers);

      await tester.tap(findMaterialTooltip('Back'));
      await tester.pumpAndSettle();
      expect(answers, [null]);
      expect(find.text('field'), findsOneWidget);
    });

    testWidgets('Escape steps back a page rather than closing the sheet', (
      tester,
    ) async {
      final answers = <String?>[];
      await openSheet(tester, answers);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(answers, [null]);
      expect(find.text('field'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_sheets, findsNothing);
    });

    testWidgets('a choice two pages on answers the first push and returns '
        'to the first page', (tester) async {
      final answers = <String?>[];
      await openSheet(tester, answers, nested: true);
      await tester.tap(find.text('Mistral'));
      await tester.pumpAndSettle();
      expect(find.text('Model'), findsOneWidget);

      // Back from the third page shows the second, with nothing answered.
      await tester.tap(findMaterialTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Mistral'), findsOneWidget);
      expect(answers, isEmpty);

      await tester.tap(find.text('Mistral'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Large'));
      await tester.pumpAndSettle();
      expect(answers, ['Large']);
      expect(find.text('field'), findsOneWidget);
    });

    testWidgets('a resize keeps the later page and its answer', (
      tester,
    ) async {
      final answers = <String?>[];
      await openSheet(tester, answers);

      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpAndSettle();
      expect(find.text('Provider'), findsOneWidget);

      await tester.tap(find.text('Teal'));
      await tester.pumpAndSettle();
      expect(answers, ['Teal']);
    });

    /// Opens a form sheet whose field pushes [page], with an action bar.
    Future<void> openWithBar(
      WidgetTester tester, {
      required SheetPageBuilder<String> page,
      required SheetPageBuilder<String> bar,
      List<String?>? answers,
    }) async {
      final context = await _host(tester);
      unawaited(
        SheetPages.show<void>(
          context: context,
          title: 'Form',
          stickyActionBarBuilder: (_, _) => const Text('form bar'),
          builder: (pageContext, _) => TextButton(
            onPressed: () async {
              final answer = await SheetPages.push<String>(
                context: pageContext,
                title: 'Colour',
                stickyActionBarBuilder: bar,
                builder: page,
              );
              answers?.add(answer);
            },
            child: const Text('field'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('field'));
      await tester.pumpAndSettle();
    }

    testWidgets('each page has its own action bar, which can answer', (
      tester,
    ) async {
      final answers = <String?>[];
      await openWithBar(
        tester,
        answers: answers,
        page: (_, _) => const Text('wheel'),
        bar: (_, done) => _choices(done, ['Apply']),
      );
      expect(find.text('form bar'), findsNothing);

      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();
      expect(answers, ['Apply']);
      expect(find.text('Apply'), findsNothing);
      expect(find.text('form bar'), findsOneWidget);
    });

    testWidgets('an answer that arrives after the user went back moves '
        'nothing', (tester) async {
      final answers = <String?>[];
      late ValueChanged<String> answer;
      await openWithBar(
        tester,
        answers: answers,
        page: (_, done) {
          answer = done;
          return const Text('saving');
        },
        bar: (_, _) => const SizedBox.shrink(),
      );
      await tester.tap(findMaterialTooltip('Back'));
      await tester.pumpAndSettle();
      final stale = answer;
      await tester.tap(find.text('field'));
      await tester.pumpAndSettle();

      stale('too late');
      await tester.pumpAndSettle();
      // The page opened since is still in front and unanswered.
      expect(find.text('saving'), findsOneWidget);
      expect(answers, [null]);
    });

    testWidgets('an answer given as the sheet closes leaves its page in '
        'front', (tester) async {
      final answers = <String?>[];
      await openWithBar(
        tester,
        answers: answers,
        page: (context, done) => TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            done('Teal');
          },
          child: const Text('Teal'),
        ),
        bar: (_, _) => const SizedBox.shrink(),
      );
      await tester.tap(find.text('Teal'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Teal'), findsOneWidget);
      expect(find.text('field'), findsNothing);

      await tester.pumpAndSettle();
      expect(answers, ['Teal']);
      expect(_sheets, findsNothing);
    });

    testWidgets('closing the sheet on a later page answers null and runs '
        'onClosed once the sheet is gone', (tester) async {
      final answers = <String?>[];
      var closed = 0;
      final (:sheet) = await openSheet(
        tester,
        answers,
        onClosed: () => closed++,
      );

      await tester.tap(findMaterialTooltip('Close'));
      await tester.pumpAndSettle();
      await sheet;
      expect(_sheets, findsNothing);
      expect(answers, [null]);
      expect(closed, 1);
    });
  });
}
