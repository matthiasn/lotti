import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/transcript_correction.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/proposal_row_widgets_part.dart';
import 'package:lotti/features/agents/ui/transcript_correction_rows.dart';
import 'package:lotti/features/design_system/components/spinners/design_system_spinner.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../test_data/transcript_corrections.dart';
import '../../../widget_test_utils.dart';

void main() {
  final corrections = correctedRecording().pendingCorrections;
  late List<(String, bool)> decisions;

  setUp(() => decisions = []);

  Future<void> pump(
    WidgetTester tester, {
    List<TranscriptCorrection>? pending,
    bool summaryWaits = false,
    Future<void> Function()? gate,
  }) => tester.pumpWidget(
    makeTestableWidgetWithScaffold(
      TranscriptCorrectionRows(
        pending: [
          for (final correction in pending ?? corrections)
            (correction: correction, transcript: correctedRecordingWords),
        ],
        summaryWaits: summaryWaits,
        onDecide: (correction, {required accept}) async {
          decisions.add((correction.id, accept));
          await gate?.call();
        },
      ),
    ),
  );

  Finder button(String id, IconData icon) => find.descendant(
    of: find.byKey(ValueKey('transcript-correction-$id')),
    matching: find.byIcon(icon),
  );

  testWidgets('shows each correction with what was heard, what would replace '
      'it and the words around it', (tester) async {
    await pump(tester);

    expect(find.text('Did I hear these right?'), findsOneWidget);
    expect(find.text('Vanja → Wanja'), findsOneWidget);
    expect(find.text('Opus 5.6 → Opus 4.5'), findsOneWidget);
    expect(find.text(correctedRecordingWords), findsNWidgets(2));
    expect(find.byType(RowActions), findsNWidgets(2));
  });

  testWidgets('says that the summary waits only when it does', (tester) async {
    await pump(tester);
    expect(find.textContaining('summary waits'), findsNothing);

    await pump(tester, summaryWaits: true);
    expect(find.textContaining('summary waits'), findsOneWidget);
  });

  testWidgets('each row decides for itself, and only once while the decision '
      'is stored', (tester) async {
    final stored = Completer<void>();
    await pump(tester, gate: () => stored.future);

    await tester.tap(button('version', LottiIcons.close));
    await tester.pump();

    expect(decisions, [('version', false)]);
    // Its buttons are gone meanwhile; the other row's are not.
    expect(find.byType(DesignSystemSpinner), findsOneWidget);
    expect(button('version', LottiIcons.close), findsNothing);
    await tester.tap(button('name', LottiIcons.confirm));
    await tester.pump();
    expect(decisions, [('version', false), ('name', true)]);

    stored.complete();
    await tester.pump();
    expect(find.byType(DesignSystemSpinner), findsNothing);
  });

  testWidgets('is nothing at all without a pending correction', (tester) async {
    await pump(tester, pending: const []);

    expect(tester.getSize(find.byType(TranscriptCorrectionRows)), Size.zero);
  });

  group('transcriptExcerpt', () {
    test('cuts long words between words and marks the cut', () {
      final before = 'before ' * 20;
      final after = ' after' * 20;
      final transcript = '${before}Opus 5.6$after';
      final excerpt = transcriptExcerpt(
        transcript,
        TranscriptCorrection(
          id: 'c',
          heard: 'Opus 5.6',
          term: 'Opus 4.5',
          offsets: [before.length],
        ),
      );

      expect(excerpt, startsWith('…before '));
      expect(excerpt, contains(' Opus 5.6 '));
      expect(excerpt, endsWith(' after…'));
      expect(excerpt.length, lessThan(100));
    });

    test('leaves out a sentence mark where it cuts', () {
      expect(
        transcriptExcerpt(
          'Opus it is, for the whole review of it all. Then the longer part.',
          const TranscriptCorrection(
            id: 'c',
            heard: 'Opus',
            term: 'Opal',
            offsets: [0],
          ),
        ),
        'Opus it is, for the whole review of it all…',
      );
    });

    test('keeps the words in question whole when nothing around them can '
        'be cut', () {
      final transcript = '${'x' * 80}Opus${'y' * 80}';

      expect(
        transcriptExcerpt(
          transcript,
          const TranscriptCorrection(
            id: 'c',
            heard: 'Opus',
            term: 'Opal',
            offsets: [80],
          ),
        ),
        '…Opus…',
      );
    });
  });
}
