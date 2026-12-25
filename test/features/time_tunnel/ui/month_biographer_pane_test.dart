import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/design_system/components/chat_input/design_system_chat_input.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/time_tunnel/logic/tunnel_month.dart';
import 'package:lotti/features/time_tunnel/service/month_biographer.dart';
import 'package:lotti/features/time_tunnel/state/month_biographer_providers.dart';
import 'package:lotti/features/time_tunnel/ui/month_biographer_pane.dart';
import 'package:lotti/features/time_tunnel/ui/tunnel_month_chapter_section.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fallbacks.dart';
import '../../../mocks/mocks.dart';
import '../../../widget_test_utils.dart';
import '../biographer_fixtures.dart';

void main() {
  final month = TunnelMonth(biographerMonth, const [], const []);
  const words = (
    languageCode: 'en',
    monthName: 'November 2026',
    writeNow: 'Write it now',
    shorter: 'Make it shorter',
    ready: 'This is how it could read.',
  );
  late MockMonthBiographer biographer;
  late MockTaskDocumentRepository documents;
  late int closed;
  MonthChapter? chapter;

  setUpAll(() {
    registerAllFallbackValues();
    registerFallbackValue(month);
    registerFallbackValue(words);
  });
  setUp(() async {
    biographer = MockMonthBiographer();
    when(() => biographer.open(any(), any())).thenAnswer((_) async {});
    when(() => biographer.say(any(), any(), any())).thenAnswer((_) async {});
    documents = MockTaskDocumentRepository();
    closed = 0;
    chapter = null;
    await setUpTestGetIt();
  });
  tearDown(tearDownTestGetIt);

  Future<void> pump(
    WidgetTester tester, {
    List<AgentChatMessage> chat = const [],
    bool isBeside = false,
  }) async {
    await tester.pumpWidget(
      makeTestableWidgetNoScroll(
        Scaffold(
          body: MonthBiographerPane(
            month: month,
            isBeside: isBeside,
            onClose: () => closed++,
          ),
        ),
        overrides: biographerOverrides(
          biographer: biographer,
          documents: documents,
          chapter: () => chapter,
          chat: chat,
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();
  }

  testWidgets('lets the biographer begin as it opens, and closes', (
    tester,
  ) async {
    await pump(tester);
    verify(() => biographer.open(month, words)).called(1);
    expect(find.text('Your chapter on November 2026'), findsOneWidget);
    // It covers the page, whose own X is right above it.
    await tester.tap(find.byTooltip('Back'));
    expect(closed, 1);
    await tester.pumpWidget(const SizedBox());
    await pump(tester, isBeside: true);
    await tester.tap(find.byTooltip('Close'));
    expect(closed, 2);
  });

  testWidgets('sends what is typed or tapped', (tester) async {
    await pump(
      tester,
      chat: [
        biographerTurn(
          'one',
          'What about the concert?',
          replies: [words.writeNow],
        ),
      ],
    );
    expect(find.text('What about the concert?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Cold feet.');
    await tester.pump();
    await tester.tap(find.byKey(DesignSystemChatInputKeys.send));
    await tester.pump();
    verify(() => biographer.say(month, 'Cold feet.', words)).called(1);
    await tester.tap(find.text('Write it now'));
    await tester.pump();
    verify(() => biographer.say(month, 'Write it now', words)).called(1);
  });

  testWidgets('the chapter stands under the last reply alone, as it reads now, '
      'and is confirmed there', (tester) async {
    chapter = penguinChapter('Eleven seals.');
    when(
      () => documents.close(
        documentId: any(named: 'documentId'),
        versionId: any(named: 'versionId'),
      ),
    ).thenAnswer((_) async => TaskDocumentWriteStatus.written);
    await pump(
      tester,
      chat: [
        biographerTurn('one', 'Here.', chapters: ['chapter']),
        biographerTurn('two', 'Shorter', byUser: true),
        biographerTurn('three', 'And now.', chapters: ['chapter']),
      ],
    );
    expect(find.byType(MonthChapterView), findsOneWidget);
    expect(find.text('Eleven seals.'), findsOneWidget);
    await tester.tap(find.text('Confirm'));
    await tester.pump();
    verify(
      () => documents.close(documentId: 'chapter', versionId: 'version-2'),
    ).called(1);
  });

  testWidgets('leaves the chapter to the page beside it', (tester) async {
    chapter = penguinChapter('Eleven seals.');
    await pump(
      tester,
      isBeside: true,
      chat: [
        biographerTurn('one', 'Here.', chapters: ['chapter']),
      ],
    );
    expect(find.text('Here.'), findsOneWidget);
    expect(find.byType(MonthChapterView), findsNothing);
  });

  testWidgets('asks what should be different in a chapter written by hand', (
    tester,
  ) async {
    chapter = penguinChapter('Eleven seals.');
    await pump(tester);
    expect(
      find.text('What should be different in the chapter?'),
      findsOneWidget,
    );
  });

  for (final (problem, cause, message) in [
    (
      MonthBiographerProblem.noModel,
      null,
      'No AI model is set up. Choose one in the settings, or write the '
          'chapter yourself.',
    ),
    (
      MonthBiographerProblem.changed,
      null,
      'Something changed in the meantime. Try again.',
    ),
    (
      MonthBiographerProblem.failed,
      StateError('x'),
      "That didn't work. Try again.",
    ),
  ]) {
    testWidgets('says why there is no answer: ${problem.name}', (
      tester,
    ) async {
      when(() => biographer.open(any(), any())).thenAnswer(
        (_) async => throw MonthBiographerException(problem, cause: cause),
      );
      await pump(tester);
      expect(find.text(message), findsOneWidget);
      final answer = Completer<void>();
      when(
        () => biographer.open(any(), any()),
      ).thenAnswer((_) => answer.future);
      await tester.tap(find.text('Try Again'));
      await tester.pump();
      expect(find.text(message), findsNothing);
      answer.complete();
      await tester.pump();
    });
  }
}
